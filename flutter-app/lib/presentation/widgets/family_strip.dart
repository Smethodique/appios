// Nassreddin — new file. "Votre famille" card on Home: next appointment,
// vaccines to plan and the last growth measure, each row tappable. Shows
// pulsing placeholders while Home gathers the data (premium follow-up,
// 2026-11-28).

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/app_dates.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/domain/models/appointment.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/growth_measurement.dart';
import 'package:medcin_app/presentation/widgets/skeleton.dart';

/// What Home managed to gather; every field is optional on purpose.
class FamilyGlance {
  final Appointment? nextAppointment;
  final int vaccinesDue;
  final Child? vaccinesChild;
  final GrowthMeasurement? lastMeasure;
  final Child? measureChild;

  const FamilyGlance({
    this.nextAppointment,
    this.vaccinesDue = 0,
    this.vaccinesChild,
    this.lastMeasure,
    this.measureChild,
  });
}

class FamilyStrip extends StatelessWidget {
  /// `null` while loading.
  final FamilyGlance? data;
  final VoidCallback onAppointments;
  final VoidCallback onVaccines;
  final VoidCallback onGrowth;

  const FamilyStrip({
    super.key,
    required this.data,
    required this.onAppointments,
    required this.onVaccines,
    required this.onGrowth,
  });


  static String when(DateTime d, {bool time = true}) {
    final l = d.toLocal();
    final day = '${AppDates.weekday(l.weekday)} ${l.day} ${AppDates.month(l.month)}';
    if (!time) return day;
    final hh = l.hour.toString().padLeft(2, '0');
    final mm = l.minute.toString().padLeft(2, '0');
    return '$day · $hh:$mm';
  }

  static String _num(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final d = data;
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(gradient: AppGradients.tile, borderRadius: AppRadius.lgAll, boxShadow: AppShadows.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(l10n.familyTitle, style: AppTypography.display(15)),
          ),
          if (d == null)
            SkeletonPulse(child: Column(children: [_skeletonRow(), _divider(), _skeletonRow(), _divider(), _skeletonRow()]))
          else ...[
            _row(
              icon: Icons.calendar_month_rounded,
              gradient: AppGradients.amber,
              iconColor: AppColors.onAmber,
              label: l10n.nextAppointment,
              value: d.nextAppointment?.scheduledAt == null
                  ? l10n.noAppointment
                  : '${when(d.nextAppointment!.scheduledAt!)} · ${d.nextAppointment!.childName}',
              cta: d.nextAppointment == null ? l10n.tourRdvTitle : null,
              onTap: onAppointments,
            ),
            _divider(),
            _row(
              icon: Icons.vaccines_rounded,
              gradient: AppGradients.sage,
              iconColor: Colors.white,
              label: l10n.vaccinesLabel,
              value: d.vaccinesDue == 0
                  ? (d.vaccinesChild == null ? l10n.recordToComplete : l10n.vaccinesUpToDate)
                  : '${l10n.vaccinesDueCount(d.vaccinesDue)}${d.vaccinesChild == null ? '' : ' · ${d.vaccinesChild!.firstName}'}',
              cta: d.vaccinesDue == 0 && d.vaccinesChild == null ? l10n.seeRecord : null,
              onTap: onVaccines,
            ),
            _divider(),
            _row(
              icon: Icons.monitor_weight_rounded,
              gradient: AppGradients.tan,
              iconColor: AppColors.forest,
              label: l10n.lastMeasure,
              value: d.lastMeasure == null ? l10n.noMeasureYet : _measureText(context, d.lastMeasure!, d.measureChild),
              cta: d.lastMeasure == null ? l10n.addFirstMeasure : null,
              onTap: onGrowth,
            ),
          ],
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  String _measureText(BuildContext context, GrowthMeasurement m, Child? c) {
    final l10n = context.l10n;
    final parts = <String>[
      if (m.weight != null) '${_num(m.weight!)} ${l10n.unitKg}',
      if (m.height != null) '${_num(m.height!)} ${l10n.unitCm}',
    ];
    final at = DateTime.tryParse(m.measuredAt);
    final tail = [if (c != null) c.firstName, if (at != null) when(at, time: false)].join(l10n.listSeparator);
    return [parts.join(' · '), if (tail.isNotEmpty) tail].join(' — ');
  }

  Widget _divider() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Divider(height: 1, thickness: 1, color: AppColors.recess),
      );

  Widget _skeletonRow() => const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(children: [
          SkeletonBox(width: 38, height: 38, radius: 13),
          SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SkeletonBox(width: 110, height: 10),
              SizedBox(height: 7),
              SkeletonBox(width: 170, height: 12),
            ]),
          ),
        ]),
      );

  Widget _row({
    required IconData icon,
    required Gradient gradient,
    required Color iconColor,
    required String label,
    required String value,
    String? cta,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypography.sans(10.5, weight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.3)),
                  const SizedBox(height: 1),
                  Text(value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sans(13, weight: FontWeight.w800, color: AppColors.textPrimary, height: 1.3)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (cta != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: const BoxDecoration(color: AppColors.amber, borderRadius: AppRadius.pillAll),
                child: Text(cta, style: AppTypography.sans(10.5, weight: FontWeight.w800, color: AppColors.onAmber)),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: AppColors.border, size: 22),
          ],
        ),
      ),
    );
  }
}
