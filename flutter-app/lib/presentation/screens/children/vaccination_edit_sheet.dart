import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/data/repositories/vaccination_repository.dart';
import 'package:medcin_app/domain/models/vaccination.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

Future<bool?> showVaccinationSheet(
  BuildContext context, {
  required int childId,
  Vaccination? existing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => VaccinationEditSheet(childId: childId, existing: existing),
  );
}

class VaccinationEditSheet extends StatefulWidget {
  final int childId;
  final Vaccination? existing;
  const VaccinationEditSheet({super.key, required this.childId, this.existing});

  @override
  State<VaccinationEditSheet> createState() => _VaccinationEditSheetState();
}

class _VaccinationEditSheetState extends State<VaccinationEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  DateTime? _scheduled;
  DateTime? _administered;
  String _status;
  bool _saving = false;
  String? _error;

  _VaccinationEditSheetState() : _status = 'scheduled';

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.vaccineName ?? '');
    _scheduled = e?.scheduledDateTime;
    _administered = e?.administeredDateTime;
    _status = e?.status ?? 'scheduled';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickScheduled() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 2),
      initialDate: _scheduled ?? DateTime.now(),
    );
    if (picked != null) setState(() => _scheduled = picked);
  }

  Future<void> _pickAdministered() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 16),
      lastDate: DateTime.now(),
      initialDate: _administered ?? DateTime.now(),
    );
    if (picked != null) setState(() => _administered = picked);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final e = widget.existing;
      if (e == null) {
        await VaccinationRepository.create(
          childId: widget.childId,
          vaccineName: _name.text.trim(),
          scheduledDate: _scheduled == null ? null : _fmt(_scheduled!),
          administeredDate: _administered == null ? null : _fmt(_administered!),
          status: _status,
        );
      } else {
        await VaccinationRepository.update(
          e.id,
          vaccineName: _name.text.trim(),
          scheduledDate: _scheduled == null ? null : _fmt(_scheduled!),
          administeredDate: _administered == null ? null : _fmt(_administered!),
          status: _status,
        );
      }
      // Nassreddin — saved: a firm tick before the sheet closes.
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.kidSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  widget.existing == null
                      ? context.l10n.kidNewVaccine
                      : context.l10n.kidEditVaccine,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                decoration: _dec(context.l10n.kidVaccineName),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? context.l10n.kidNameRequired : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: _dec(context.l10n.kidStatus),
                items: [
                  DropdownMenuItem(
                      value: 'scheduled', child: Text(context.l10n.kidVaxScheduled)),
                  DropdownMenuItem(
                      value: 'administered', child: Text(context.l10n.kidVaxAdministered)),
                  DropdownMenuItem(value: 'missed', child: Text(context.l10n.kidVaxMissed)),
                ],
                onChanged: (v) => setState(() => _status = v ?? 'scheduled'),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickScheduled,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: _dec(context.l10n.kidScheduledDate),
                  child: Text(
                    _scheduled == null ? context.l10n.kidNoDate : _fmt(_scheduled!),
                    style: TextStyle(
                        color: _scheduled == null
                            ? AppColors.textMuted
                            : AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickAdministered,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: _dec(context.l10n.kidAdministeredDate),
                  child: Text(
                    _administered == null ? context.l10n.kidNoDate : _fmt(_administered!),
                    style: TextStyle(
                        color: _administered == null
                            ? AppColors.textMuted
                            : AppColors.textPrimary),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: const TextStyle(
                        color: AppColors.danger, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: primaryButtonStyle(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : Text(widget.existing == null
                          ? context.l10n.kidSave
                          : context.l10n.kidUpdate),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.recess.withValues(alpha: 0.8),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.sage, width: 1.5)),
    );
  }
}
