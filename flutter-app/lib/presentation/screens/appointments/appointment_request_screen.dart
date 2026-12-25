import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
// Nassreddin — payment confirmation screen.
import 'package:medcin_app/presentation/screens/payment_success_screen.dart';
// Nassreddin — payment mark under the pay button.
import 'package:medcin_app/presentation/widgets/pay_mark.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/data/services/appointment_service.dart';
import 'package:medcin_app/data/services/payment_service.dart';
import 'package:medcin_app/domain/models/appointment.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:url_launcher/url_launcher.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class AppointmentRequestScreen extends StatefulWidget {
  const AppointmentRequestScreen({super.key});

  @override
  State<AppointmentRequestScreen> createState() =>
      _AppointmentRequestScreenState();
}

class _AppointmentRequestScreenState extends State<AppointmentRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _message = TextEditingController();

  List<Child> _children = [];
  Child? _child;
  String _type = 'استقبال المولود والاعتناء به';
  String _mode = 'online';
  DateTime? _date;
  String? _slot;
  List<String> _slots = [];
  bool _slotsLoading = false;
  bool _loadingChildren = true;
  bool _sending = false;
  String? _loadError;

  static const _types = [
    'استقبال المولود والاعتناء به',
    'المساعدة على الرضاعة الطبيعية',
    'القبض والنقوة اللارادية',
    'تأخر النمو',
    'التبول اللارادي',
    'تأخر الكلام',
    'التنوع الغذائي',
    'طيف التوحد',
    'فقدان الشهية والتغذية',
    'جلسات استماع للأمهات المرهقات',
  ];

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    try {
      final children = await ChildRepository.list();
      setState(() {
        _children = children;
        _child = children.isNotEmpty ? children.first : null;
        _loadingChildren = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _loadError = e.message;
        _loadingChildren = false;
      });
    } on Exception {
      setState(() {
        _loadError = appL10n.bkLoadError;
        _loadingChildren = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // Nassreddin — initialDate must pass selectableDayPredicate: when "tomorrow"
    // fell on a weekend the picker asserted and never opened (seen 2026-11-28).
    var firstWeekday = now.add(const Duration(days: 1));
    while (firstWeekday.weekday == DateTime.saturday ||
        firstWeekday.weekday == DateTime.sunday) {
      firstWeekday = firstWeekday.add(const Duration(days: 1));
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? firstWeekday,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
      selectableDayPredicate: (day) {
        if (day.weekday == DateTime.saturday ||
            day.weekday == DateTime.sunday) {
          return false;
        }
        return !day.isBefore(DateTime(now.year, now.month, now.day));
      },
      locale: LocaleController.instance.locale,
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _slot = null;
      _slots = [];
      _slotsLoading = true;
    });
    _loadSlots(picked);
  }

  Future<void> _loadSlots(DateTime date) async {
    final l10n = context.l10n;
    try {
      final slots = await AppointmentService.instance
          .availableSlots(childId: _child!.id, date: date);
      if (mounted && _date == date) {
        setState(() {
          _slots = slots;
          _slotsLoading = false;
        });
      }
    } on Exception {
      if (mounted && _date == date) {
        setState(() {
          _slots = [];
          _slotsLoading = false;
        });
        _toast(l10n.bkSlotsLoadError);
      }
    }
  }

  String get _dateLabel => _date == null
      ? context.l10n.bkChooseDate
      : '${_date!.day.toString().padLeft(2, '0')}/${_date!.month.toString().padLeft(2, '0')}/${_date!.year}';

  /// Cabinet visits are billed 400 DH, online consultations 500 DH.
  int get _priceDh => _mode == 'cabinet' ? 400 : 500;

  String get _modeLabel =>
      _mode == 'cabinet' ? context.l10n.bkModeCabinet : context.l10n.bkModeOnline;

  Future<void> _submit() async {
    final l10n = context.l10n;
    final modeLabel = _modeLabel;
    if (_child == null) {
      _toast(l10n.bkSelectChild);
      return;
    }
    if (_date == null || _slot == null) {
      _toast(l10n.bkPickDateAndSlot);
      return;
    }
    final parts = _slot!.split(':');
    final scheduledAt = DateTime(_date!.year, _date!.month, _date!.day,
        int.parse(parts[0]), int.parse(parts[1]));
    if (scheduledAt.isBefore(DateTime.now())) {
      _toast(l10n.bkDateMustBeFuture);
      return;
    }

    setState(() => _sending = true);
    try {
      final data = await AppointmentService.instance.createAppointment(
        childId: _child!.id,
        scheduledAt: scheduledAt,
        type: _type,
        mode: _mode,
        reason: _reason.text.trim(),
        notes: _message.text.trim(),
      );
      final paidAmount = (data['amount'] as num?)?.toInt() ?? _priceDh;
      final paymentUrl = data['payment_url']?.toString();
      if (paymentUrl == null || paymentUrl.isEmpty) {
        throw ApiException(
          message:
              data['message']?.toString() ?? l10n.bkPaymentLinkUnavailable,
          statusCode: 500,
        );
      }
      if (!mounted) return;
      final launched = await launchUrl(
        Uri.parse(paymentUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      setState(() => _sending = false);
      if (!launched) {
        _toast(l10n.bkPaymentPageOpenError);
        return;
      }
      final reference = PaymentService.referenceFromUrl(paymentUrl);
      if (reference != null) {
        unawaited(
            PaymentService.waitUntilFinished(reference).then((status) async {
          if (!mounted) return;
          if (status == 'paid') {
            // Nassreddin — full-screen confirmation, then back to the list.
            await PaymentSuccessScreen.show(context,
                title: l10n.bkAppointmentConfirmedTitle,
                message: l10n.bkAppointmentPaidMessage(paidAmount, modeLabel));
            if (mounted) Navigator.of(context).pop(true);
          }
        }));
      }
      return;
    } on ApiException catch (e) {
      _toast(e.message);
    } on Exception {
      _toast(l10n.serverConnectionError);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration _decoGreen() => InputDecoration(
        filled: true,
        fillColor: AppColors.success,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Colors.white, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      );

  InputDecoration _deco(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textMuted),
        floatingLabelStyle: const TextStyle(
            color: AppColors.sageText, fontWeight: FontWeight.w600),
        filled: true,
        fillColor: AppColors.recess,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.sage, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      );

  Widget _pickerTile(
          {required IconData icon,
          required String label,
          required VoidCallback onTap}) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.recess,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(children: [
              Icon(icon, color: AppColors.sage, size: 20),
              const SizedBox(width: 10),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 14)),
              ),
            ]),
          ),
        ),
      );

  Widget _modeTile({
    required String mode,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _mode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _mode = mode),
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.sage.withValues(alpha: 0.12)
                : AppColors.recess,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.sage : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(icon,
                    size: 20,
                    color: selected ? AppColors.sage : AppColors.textMuted),
                const Spacer(),
                if (selected)
                  const Icon(Icons.check_circle_rounded,
                      size: 16, color: AppColors.sage),
              ]),
              const SizedBox(height: 10),
              Text(title,
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? AppColors.sageText
                          : AppColors.textPrimary)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _reason.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header; the form below is unchanged.
      body: Column(children: [
        DomeHeader(
            title: context.l10n.tourRdvTitle,
            subtitle: context.l10n.bkRequestSubtitle,
            showBack: true),
        Expanded(
          child: _loadingChildren
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.sage))
              : _loadError != null
                  ? Center(child: Text(_loadError!))
                  : _children.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              context.l10n.bkAddChildFirst,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 15),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DropdownButtonFormField<Child>(
                                  initialValue: _child,
                                  decoration: _deco(context.l10n.bkFieldChild),
                                  items: _children
                                      .map((c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c.fullName,
                                              style: const TextStyle(
                                                  color:
                                                      AppColors.textPrimary))))
                                      .toList(),
                                  onChanged: (c) {
                                    setState(() {
                                      _child = c;
                                      _slot = null;
                                    });
                                    if (_date != null) {
                                      setState(() {
                                        _slots = [];
                                        _slotsLoading = true;
                                      });
                                      _loadSlots(_date!);
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                      start: 4, bottom: 8),
                                  child: Text(context.l10n.bkAppointmentType,
                                      style: const TextStyle(
                                          color: AppColors.success,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                ),
                                DropdownButtonFormField<String>(
                                  initialValue: _type,
                                  isExpanded: true,
                                  style: const TextStyle(color: Colors.white),
                                  dropdownColor: AppColors.success,
                                  decoration: _decoGreen(),
                                  items: _types
                                      .map((t) => DropdownMenuItem(
                                          value: t,
                                          child: Text(
                                              Appointment.localizedType(t),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  color: Colors.white))))
                                      .toList(),
                                  onChanged: (t) =>
                                      setState(() => _type = t ?? _types.first),
                                ),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                      start: 4, bottom: 8),
                                  child: Text(context.l10n.bkAppointmentPlace,
                                      style: const TextStyle(
                                          color: AppColors.success,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                ),
                                Row(children: [
                                  _modeTile(
                                    mode: 'online',
                                    icon: Icons.videocam_rounded,
                                    title: context.l10n.bkModeOnline,
                                    subtitle: context.l10n.bkModeOnlineSubtitle,
                                  ),
                                  const SizedBox(width: 12),
                                  _modeTile(
                                    mode: 'cabinet',
                                    icon: Icons.local_hospital_rounded,
                                    title: context.l10n.bkModeCabinet,
                                    subtitle: context.l10n.bkModeCabinetSubtitle,
                                  ),
                                ]),
                                const SizedBox(height: 16),
                                Row(children: [
                                  _pickerTile(
                                      icon: Icons.calendar_month_rounded,
                                      label: _date == null
                                          ? context.l10n.bkChooseDateWeekdays
                                          : _dateLabel,
                                      onTap: _pickDate),
                                ]),
                                if (_date != null) ...[
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      const Icon(Icons.schedule_rounded,
                                          color: AppColors.sage, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          context.l10n.bkAvailableSlots,
                                          style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      if (_slotsLoading)
                                        const SizedBox(
                                            height: 16,
                                            width: 16,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColors.sage)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  if (_slots.isEmpty && !_slotsLoading)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: Text(
                                          context.l10n.bkNoSlotThatDay,
                                          style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13)),
                                    )
                                  else
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: _slots.map((s) {
                                        final selected = _slot == s;
                                        return GestureDetector(
                                          onTap: () =>
                                              setState(() => _slot = s),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 150),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 10),
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? AppColors.sage
                                                  : AppColors.recess,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                  color: selected
                                                      ? AppColors.sage
                                                      : AppColors.border),
                                            ),
                                            child: Text(
                                              s,
                                              style: TextStyle(
                                                color: selected
                                                    ? Colors.white
                                                    : AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                ],
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _reason,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration:
                                      _deco(context.l10n.bkReasonHint),
                                  maxLength: 255,
                                ),
                                TextFormField(
                                  controller: _message,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration:
                                      _deco(context.l10n.bkMessageForDoctor),
                                  maxLines: 4,
                                ),
                                const SizedBox(height: 24),
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _sending ? null : _submit,
                                    borderRadius: BorderRadius.circular(30),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      decoration: BoxDecoration(
                                        color: AppColors.sage,
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Center(
                                        child: _sending
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2.5,
                                                        color: Colors.white))
                                            : Text(
                                                context.l10n.bkPayButton(
                                                    _priceDh, _modeLabel),
                                                style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white)),
                                      ),
                                    ),
                                  ),
                                ),
                                // Nassreddin — payment mark under the CTA.
                                const SizedBox(height: 8),
                                const PayMark(),
                              ],
                            ),
                          ),
                        ),
        ),
      ]),
    );
  }
}
