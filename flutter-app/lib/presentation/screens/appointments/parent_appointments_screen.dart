import 'dart:async';

import 'package:flutter/material.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/data/services/appointment_service.dart';
import 'package:medcin_app/domain/models/appointment.dart';
import 'package:medcin_app/presentation/screens/appointments/appointment_request_screen.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class ParentAppointmentsScreen extends StatefulWidget {
  const ParentAppointmentsScreen({super.key});

  @override
  State<ParentAppointmentsScreen> createState() =>
      _ParentAppointmentsScreenState();
}

class _ParentAppointmentsScreenState extends State<ParentAppointmentsScreen> {
  List<Appointment> _appointments = [];
  bool _loading = true;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _refreshTimer = Timer.periodic(ApiService.pollInterval(), (_) {
      if (ApiService.isAppActive) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final list = await AppointmentService.instance.fetchAppointments();
      if (!mounted) return;
      setState(() {
        _appointments = list;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _error = 'Erreur de chargement.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _cancel(Appointment a) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler la demande ?'),
        content: Text(
            'Annuler la demande de rendez-vous pour ${a.childName} du ${_fmtDate(a)} ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Non')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Oui, annuler',
                  style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final msg = await AppointmentService.instance.cancel(a.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
      _load();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  String _fmtDate(Appointment a) {
    final d = a.scheduledAt;
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} à ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Widget _statusChip(Appointment a) {
    final (label, bg, fg) = switch (a.status) {
      'pending' => ('En attente', AppColors.warningTint, AppColors.amber),
      'confirmed' => ('Confirmé', AppColors.successTint, AppColors.sage),
      'done' => ('Terminé', AppColors.border, AppColors.textMuted),
      _ => ('Annulé', AppColors.dangerTint, AppColors.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style:
              TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _card(Appointment a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      // Nassreddin — card radius and shadow from the tokens.
      decoration: BoxDecoration(
        gradient: AppGradients.tile,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(a.childName,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
          ),
          _statusChip(a),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.calendar_month_rounded,
              size: 16, color: AppColors.sage),
          const SizedBox(width: 6),
          Text(_fmtDate(a),
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(width: 12),
          const Icon(Icons.medical_services_outlined,
              size: 16, color: AppColors.sage),
          const SizedBox(width: 6),
          // Nassreddin — long type labels overflowed the row by 18 px.
          Expanded(
            child: Text(a.displayType,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
          ),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Icon(
              a.isCabinet
                  ? Icons.local_hospital_rounded
                  : Icons.videocam_rounded,
              size: 16,
              color: AppColors.sage),
          const SizedBox(width: 6),
          Text('${a.modeLabel} · ${a.priceDh} DH',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
        ]),
        if (a.reason != null && a.reason!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Motif : ${a.reason}',
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
        ],
        if (a.isPending) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _cancel(a),
              icon: const Icon(Icons.cancel_outlined,
                  size: 16, color: AppColors.danger),
              label: const Text('Annuler la demande',
                  style: TextStyle(color: AppColors.danger, fontSize: 12)),
            ),
          ),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = _appointments.where((a) => a.isPending).toList();
    final others = _appointments.where((a) => !a.isPending).toList();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header; the list body below is unchanged.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AppointmentRequestScreen()),
          );
          if (created == true) _load();
        },
        // Nassreddin — amber = the one "tap me" colour.
        backgroundColor: AppColors.amber,
        foregroundColor: AppColors.forest,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Prendre rendez-vous',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(children: [
        const DomeHeader(
            title: 'Mes rendez-vous',
            subtitle: 'Consultations à venir et passées',
            showBack: true),
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.sage))
              : _error != null
                  ? Center(child: Text(_error!))
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.sage,
                      child: _appointments.isEmpty
                          ? ListView(children: const [
                              SizedBox(height: 160),
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32),
                                  child: Text(
                                    'Aucun rendez-vous pour le moment.\nPrenez rendez-vous avec votre médecin.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 15),
                                  ),
                                ),
                              ),
                            ])
                          : ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                if (pending.isNotEmpty) ...[
                                  const Text('Demandes en attente',
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.sageText)),
                                  const SizedBox(height: 12),
                                  ...pending.map(_card),
                                  const SizedBox(height: 8),
                                ],
                                if (others.isNotEmpty) ...[
                                  const Text('Historique',
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.sageText)),
                                  const SizedBox(height: 12),
                                  ...others.map(_card),
                                ],
                              ],
                            ),
                    ),
        ),
      ]),
    );
  }
}
