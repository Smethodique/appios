import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/growth_alert_l10n.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/growth_measurement.dart';
import 'package:medcin_app/domain/models/growth_payload.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:medcin_app/presentation/screens/children/growth_edit_sheet.dart';
import 'package:medcin_app/presentation/widgets/empty_state.dart';
import 'package:medcin_app/utils/formatters.dart';

// Nassreddin — courbes de croissance réelles (P3/P15/P50/P85/P97) tirées du
// backend, identiques à l'admin, avec bannière d'alerte, sélecteur de vue et
// note de référence. Remplace les courbes normalisées de who_percentiles.dart.

class GrowthScreen extends StatefulWidget {
  final Child child;
  const GrowthScreen({super.key, required this.child});

  int get childId => child.id;

  @override
  State<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends State<GrowthScreen> {
  GrowthPayload? _payload;
  bool _loading = true;
  String? _error;
  String _currentView = '0-36m';

  // Vues du graphe (identiques à l'admin).
  static final List<GrowthView> _allViews = [
    GrowthView(key: '0-36m', label: '0–36 mois'),
    GrowthView(key: '0-5y', label: '0–5 ans'),
    GrowthView(key: '5-16y', label: '5–16 ans'),
    GrowthView(key: '0-16y', label: '0–16 ans'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? view}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final payload = await ChildRepository.growthDataFull(
        widget.childId,
        view: view ?? _currentView,
      );
      if (mounted) {
        setState(() {
          _payload = payload;
          _currentView = payload.view.isNotEmpty ? payload.view : _currentView;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? get _birthDate => widget.child.birthDate;

  /// Dernière valeur affichable pour un indicateur.
  GrowthSeriesPoint? _last(String indicator) =>
      _payload?.lastPointFor(indicator);

  /// Courbe de référence pour un indicateur.
  GrowthCurve? _curve(String indicator) => _payload?.curveFor(indicator);

  bool _hasSeries(String indicator) =>
      _payload?.seriesFor(indicator).isNotEmpty == true;

  /// Z-score de la dernière mesure pour un indicateur.
  String _lastZ(String indicator) {
    final p = _last(indicator);
    final z = p?.z;
    return z == null ? '—' : z.toStringAsFixed(1);
  }

  /// Centile de la dernière mesure pour un indicateur.
  String _lastPercentile(String indicator) {
    final p = _last(indicator);
    final percentile = p?.percentile;
    return percentile == null ? '—' : percentile.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      floatingActionButton: !_loading && _hasAnySeries
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await showGrowthSheet(context, childId: widget.child.id);
                if (saved == true) _load();
              },
              backgroundColor: AppColors.amber,
              foregroundColor: AppColors.onAmber,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.kidAddMeasure,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.sage,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 90),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_error!,
                          style: const TextStyle(color: AppColors.danger)),
                    ),
                  if (_hasAnySeries) _summaryCard(),
                  if (!_hasRef) _noProfileNotice(),
                  // Bannière d'alerte de croissance (triage / PC).
                  if (_alertEntries(context.l10n).isNotEmpty) _alertBanner(),
                  // Sélecteur de vue.
                  if (_hasAnySeries) _viewSelector(),
                  // Nassreddin — empty state avec la prochaine étape.
                  if (!_hasAnySeries)
                    EmptyState(
                      icon: Icons.monitor_weight_rounded,
                      title: l10n.noMeasureYet,
                      body: l10n.kidNoMeasureBody,
                      actionLabel: l10n.kidAddFirstMeasure,
                      onAction: () async {
                        final saved = await showGrowthSheet(context, childId: widget.child.id);
                        if (saved == true) _load();
                      },
                    )
                  else if (_itemsCount < 2)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          l10n.kidNeedTwoMeasures,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    ),
                  if (_hasSeries('weight')) _weightChart(),
                  if (_hasSeries('height')) _heightChart(),
                  if (_hasSeries('bmi')) _bmiChart(),
                  if (_hasSeries('head')) _headChart(),
                  if (_payload != null && _payload!.measurements.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: Text(l10n.kidMeasureHistory,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sageText)),
                    ),
                  ..._payload?.measurements.reversed.map((m) => _measureCard(m)).toList() ??
                      const [],
                ],
              ),
            ),
    );
  }

  bool get _hasAnySeries =>
      ['weight', 'height', 'bmi', 'head'].any(_hasSeries);

  bool get _hasRef =>
      _birthDate != null && widget.child.gender != null;

  int get _itemsCount => _payload?.measurements.length ?? 0;

  static const _levelOrder = <String, int>{
    'critical': 4,
    'required': 3,
    'warning': 2,
    'advised': 1,
    'normal': 0,
  };

  String? _worstLevel(String? a, String? b) {
    if (a == null) return b;
    if (b == null) return a;
    return (_levelOrder[a] ?? 0) >= (_levelOrder[b] ?? 0) ? a : b;
  }

  String _localizedLevel(AppLocalizations l10n, String? level) =>
      growthLevelLabel(l10n, level) ?? level ?? '';

  String _triageLabel(AppLocalizations l10n, GrowthTriage triage) =>
      growthTriageLabel(l10n, triage.code) ?? triage.label;

  String _triageMessage(AppLocalizations l10n, GrowthTriage triage) =>
      growthTriageMessage(l10n, triage.code) ?? triage.label;

  String _indicatorLabel(AppLocalizations l10n, String indicator) {
    switch (indicator) {
      case 'weight':
        return l10n.kidWeight;
      case 'height':
        return l10n.kidHeight;
      case 'bmi':
        return l10n.kidBmi;
      case 'head':
        return l10n.kidHeadShort;
      default:
        return indicator;
    }
  }

  ({String title, String message})? _pcEntry(
      AppLocalizations l10n, GrowthPcAlert? pc) {
    if (pc == null || !pc.isAbnormal) return null;
    final critical = pc.level == 'critical';
    return (
      title: critical ? l10n.growthPcCriticalLabel : l10n.growthPcWarningLabel,
      message: critical ? l10n.growthPcCriticalMsg : l10n.growthPcWarningMsg,
    );
  }

  List<({String title, String message})> _entriesForEvaluation(
      AppLocalizations l10n, GrowthEvaluation ev) {
    final entries = <({String title, String message})>[];
    if (ev.readOnly) return entries;
    final triage = ev.triage;
    if (triage != null && triage.isAbnormal) {
      entries.add((
        title: _triageLabel(l10n, triage),
        message: _triageMessage(l10n, triage),
      ));
    }
    final pcEntry = _pcEntry(l10n, ev.pcAlert);
    if (pcEntry != null) entries.add(pcEntry);
    for (final warning in ev.warnings) {
      final indicator = _indicatorLabel(l10n, warning.indicator);
      entries.add((
        title: '${l10n.growthAlertTitle} · $indicator',
        message: l10n.growthBandShiftMsg(indicator),
      ));
    }
    return entries;
  }

  String? _evaluationLevel(GrowthEvaluation? ev) {
    if (ev == null || ev.readOnly) return null;
    String? level;
    if (ev.triage != null && ev.triage!.isAbnormal) {
      level = _worstLevel(level, ev.triage!.level);
    }
    if (ev.pcAlert != null && ev.pcAlert!.isAbnormal) {
      level = _worstLevel(level, ev.pcAlert!.level ?? 'warning');
    }
    for (final warning in ev.warnings) {
      level = _worstLevel(level, warning.level);
    }
    return level;
  }

  /// Dernière mesure anormale (triage, PC ou glissement de bande).
  MapEntry<GrowthMeasurement, GrowthEvaluation>? get _latestAbnormal {
    final payload = _payload;
    if (payload == null) return null;
    for (final m in payload.measurements.reversed) {
      final ev = payload.evaluationFor(m.id);
      if (ev != null && ev.isAbnormal) return MapEntry(m, ev);
    }
    return null;
  }

  /// Blocs localisés de la bannière d'alerte (dernière mesure anormale).
  List<({String title, String message})> _alertEntries(
      AppLocalizations l10n) {
    final latest = _latestAbnormal;
    if (latest != null) {
      return _entriesForEvaluation(l10n, latest.value);
    }
    if (_payload?.evaluations.isNotEmpty == true) {
      return const [];
    }
    // Repli si le backend ne renvoie pas les évaluations par mesure.
    final entries = <({String title, String message})>[];
    final triage = _payload?.triage;
    if (triage != null && triage.isAbnormal) {
      entries.add((
        title: _triageLabel(l10n, triage),
        message: _triageMessage(l10n, triage),
      ));
    }
    final pcEntry = _pcEntry(l10n, _payload?.pcAlert);
    if (pcEntry != null) entries.add(pcEntry);
    return entries;
  }

  String? _alertLevel() {
    final latest = _latestAbnormal;
    if (latest != null) {
      return _evaluationLevel(latest.value);
    }
    if (_payload?.evaluations.isNotEmpty == true) return null;
    final triage = _payload?.triage;
    final triageLevel = triage != null && triage.isAbnormal
        ? triage.level
        : null;
    final pc = _payload?.pcAlert;
    final pcLevel = pc != null && pc.isAbnormal ? (pc.level ?? 'warning') : null;
    return _worstLevel(triageLevel, pcLevel);
  }

  Color _alertColor(String? level) {
    switch (level) {
      case 'critical':
        return AppColors.danger;
      case 'warning':
        return AppColors.amberText;
      case 'required':
      case 'advised':
        return AppColors.sageText;
      default:
        return AppColors.textMuted;
    }
  }

  Color _alertTint(String? level) {
    switch (level) {
      case 'critical':
        return AppColors.dangerTint;
      case 'warning':
        return AppColors.amberTint;
      case 'required':
      case 'advised':
        return AppColors.sageTint;
      default:
        return AppColors.textMuted.withValues(alpha: 0.12);
    }
  }

  Widget _noProfileNotice() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Text(
        context.l10n.kidWhoNeedsProfile,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
    );
  }

  Widget _alertBanner() {
    final l10n = context.l10n;
    final entries = _alertEntries(l10n);
    final level = _alertLevel();
    final color = _alertColor(level);
    final levelLabel = _localizedLevel(l10n, level);
    final latest = _latestAbnormal;
    final date = latest?.key.measuredAt != null
        ? Formatters.date(latest!.key.measuredAt)
        : null;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _alertTint(level),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_rounded, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.growthAlertTitle,
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 13),
                      ),
                    ),
                    if (levelLabel.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          levelLabel,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 11),
                        ),
                      ),
                  ],
                ),
                if (date != null && date.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.growthMeasureOfDate(date),
                    style: TextStyle(
                        color: color.withValues(alpha: 0.85),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600),
                  ),
                ],
                for (final entry in entries) ...[
                  const SizedBox(height: 8),
                  Text(entry.title,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5)),
                  const SizedBox(height: 2),
                  Text(entry.message,
                      style: TextStyle(
                          color: color, fontSize: 12.5, height: 1.35)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard() {
    final l10n = context.l10n;
    final last = _payload?.measurements.last;
    if (last == null) return const SizedBox.shrink();
    final vitals = <Widget>[
      if (last.temperature != null)
        _summaryItem(last.temperature, '°C', l10n.kidTemperature, decimals: 1),
      if (last.oxygenSaturation != null)
        _summaryItem(last.oxygenSaturation, '%', 'SpO₂', decimals: 0),
      if (last.bloodPressure != null && last.bloodPressure!.isNotEmpty)
        _vitalText(last.bloodPressure!, l10n.kidBloodPressureShort),
    ];
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sage,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _summaryItem(last.weight, l10n.unitKg, l10n.kidWeight),
              _summaryItem(last.height, l10n.unitCm, l10n.kidHeight),
              _summaryItem(last.headCircumference, l10n.unitCm, l10n.kidHeadCircumference),
              _summaryItem(last.bmi, '', l10n.kidBmi),
            ],
          ),
          if (vitals.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(height: 1, color: Colors.white24),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: vitals,
            ),
          ],
        ],
      ),
    );
  }

  Widget _vitalText(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 3),
        Text(label,
            style: const TextStyle(color: AppColors.sageTint, fontSize: 10.5)),
      ],
    );
  }

  Widget _summaryItem(double? value, String unit, String label,
      {int decimals = 1}) {
    return Column(
      children: [
        Text(
            value == null
                ? '—'
                // Nassreddin — Arabic units (كغ، سم) read better after a space.
                : '${value.toStringAsFixed(decimals)}${LocaleController.instance.isArabic && unit.isNotEmpty && unit != '%' && unit != '°C' ? ' ' : ''}$unit',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 3),
        Text(label,
            style: const TextStyle(color: AppColors.sageTint, fontSize: 10.5)),
      ],
    );
  }

  // ── Sélecteur de vue ──
  Widget _viewSelector() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _allViews.map((v) {
          final active = _currentView == v.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(v.label,
                  style: TextStyle(
                      color: active ? Colors.white : AppColors.textSecondary,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 12.5)),
              selected: active,
              onSelected: (_) => _load(view: v.key),
              backgroundColor: Colors.white,
              selectedColor: AppColors.sage,
              checkmarkColor: Colors.white,
              side: BorderSide(
                  color: active ? AppColors.sage : AppColors.border,
                  width: 1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Graphiques ──
  Widget _weightChart() => _indicatorChart(
        key: 'weight',
        title: context.l10n.kidWeightKg,
        unit: context.l10n.unitKg,
        color: AppColors.sage,
        refNote: 'Courbe 0–16 ans (table fournie · 11–16 ans : GCEP) · Z-score OMS 0–10 ans',
      );
  Widget _heightChart() => _indicatorChart(
        key: 'height',
        title: context.l10n.kidHeightCm,
        unit: context.l10n.unitCm,
        color: AppColors.sage,
        refNote: 'Référence OMS 0–16 ans',
      );
  Widget _bmiChart() => _indicatorChart(
        key: 'bmi',
        title: context.l10n.kidBmi,
        unit: '',
        color: AppColors.sage,
        refNote: 'Référence OMS 0–16 ans',
      );
  Widget _headChart() {
    final from = _payload?.range.firstOrNull ?? 0;
    final hide = from >= 60;
    return _indicatorChart(
      key: 'head',
      title: context.l10n.kidHeadCm,
      unit: context.l10n.unitCm,
      color: AppColors.amber,
      refNote: hide
          ? 'Pas de référence OMS à cet âge (PC : 0–5 ans uniquement)'
          : 'Référence OMS 0–5 ans',
      hideReference: hide,
    );
  }

  Widget _indicatorChart({
    required String key,
    required String title,
    required String unit,
    required Color color,
    required String refNote,
    bool hideReference = false,
  }) {
    final series = _payload!.seriesFor(key);
    final curve = _curve(key);
    final from = _payload!.range.firstOrNull ?? 0;
    final to = _payload!.range.lastOrNull ?? 192;
    final l10n = context.l10n;

    final last = _last(key);
    final showRef = curve != null && !hideReference && curve.points.isNotEmpty;

    // Points des courbes de référence.
    final p3 = <FlSpot>[];
    final p15 = <FlSpot>[];
    final p50 = <FlSpot>[];
    final p85 = <FlSpot>[];
    final p97 = <FlSpot>[];
    if (showRef) {
      for (final pt in curve.points) {
        if (pt.months < from - 1e-6 || pt.months > to + 1e-6) continue;
        p3.add(FlSpot(pt.months, pt.p3() ?? 0));
        p15.add(FlSpot(pt.months, pt.p15() ?? 0));
        p50.add(FlSpot(pt.months, pt.p50() ?? 0));
        p85.add(FlSpot(pt.months, pt.p85() ?? 0));
        p97.add(FlSpot(pt.months, pt.p97() ?? 0));
      }
    }

    // Points de l'enfant (trajectoire), dans l'ordre des mesures.
    final child = <FlSpot>[];
    final labelsByX = <String, String>{};
    for (final pt in series) {
      if (pt.months < from - 1e-6 || pt.months > to + 1e-6) continue;
      child.add(FlSpot(pt.months, pt.value));
      labelsByX[pt.months.toStringAsFixed(3)] =
          '${Formatters.date(pt.measuredAt ?? '')} · ${pt.value.toStringAsFixed(2)} $unit';
    }

    // Borne Y : bornes de référence + valeurs de l'enfant.
    double axisMin = 0, axisMax = 10;
    final ys = <double>[];
    if (showRef) {
      for (final pt in curve.points) {
        if (pt.months < from - 1e-6 || pt.months > to + 1e-6) continue;
        ys.add(pt.p3() ?? 0);
        ys.add(pt.p97() ?? 0);
      }
    }
    for (final pt in child) {
      ys.add(pt.y);
    }
    if (ys.isNotEmpty) {
      axisMin = ys.reduce(math.min);
      axisMax = ys.reduce(math.max);
      final pad = (axisMax - axisMin).abs() * 0.10 + 1;
      axisMin = math.max(0, axisMin - pad);
      axisMax = axisMax + pad;
    }
    if (axisMax - axisMin < 1e-6) axisMax = axisMin + 5;

    final maxDataX = child.fold<double>(0, (mx, p) => p.x > mx ? p.x : mx);
    final maxX = math.max(maxDataX + 0.5, to > 0 ? to : 1.0);
    final xInterval = maxX <= 6 ? 1.0 : (maxX / 6).ceilToDouble().clamp(1.0, 24.0);
    final ySpan = axisMax - axisMin;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sageText)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          last == null
                              ? 'Aucune mesure'
                              : '${last.value.toStringAsFixed(2)} $unit  ·  Z ${_lastZ(key)}  ·  P${_lastPercentile(key)}',
                          style: TextStyle(
                              color: color.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5),
                        ),
                        const SizedBox(width: 6),
                        if (last != null && !last.hasReference)
                          Text(
                            'pas de référence',
                            style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10.5,
                                fontStyle: FontStyle.italic),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(refNote,
                        style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
              if (curve != null && curve.source != null && curve.source!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sageTint.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.sage.withValues(alpha: 0.4)),
                  ),
                  child: Text(curve.source!,
                      style: const TextStyle(
                          color: AppColors.sageText,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 230,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: maxX,
                minY: axisMin,
                maxY: axisMax,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: ySpan / 5,
                  getDrawingHorizontalLine: (v) => const FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      getTitlesWidget: (v, meta) => Text(
                        ySpan > 30 ? v.toStringAsFixed(0) : v.toStringAsFixed(1),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: xInterval,
                      getTitlesWidget: (v, meta) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.kidMonthsShort(v.round()),
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                        ),
                      ),
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: AppColors.sage,
                    getTooltipItems: (tools) => tools.map((tool) {
                      final key = tool.x.toStringAsFixed(3);
                      final label = labelsByX[key] ??
                          '${l10n.kidMonthsShort(tool.x.round())} · ${tool.y.toStringAsFixed(1)} $unit';
                      return LineTooltipItem(label,
                          const TextStyle(color: Colors.white, fontSize: 12));
                    }).toList(),
                  ),
                ),
                betweenBarsData: (showRef && p3.isNotEmpty && p97.isNotEmpty)
                    ? [
                        BetweenBarsData(
                          fromIndex: 0,
                          toIndex: 4,
                          color: AppColors.textMuted.withValues(alpha: 0.10),
                        ),
                        BetweenBarsData(
                          fromIndex: 1,
                          toIndex: 3,
                          color: AppColors.textMuted.withValues(alpha: 0.06),
                        ),
                      ]
                    : const [],
                lineBarsData: [
                  if (showRef) _curveBar(p97, AppColors.textMuted),
                  if (showRef) _curveBar(p85, AppColors.textMuted),
                  if (showRef) _curveBar(p50, AppColors.textMuted),
                  if (showRef) _curveBar(p15, AppColors.textMuted),
                  if (showRef) _curveBar(p3, AppColors.textMuted),
                  LineChartBarData(
                    spots: child.isEmpty ? const [FlSpot(0, 0)] : child,
                    color: color,
                    barWidth: 3,
                    isCurved: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 4.5,
                        color: color,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 4,
            children: [
              _LegendDot(color: color, label: l10n.kidChild),
              if (showRef) ...[
                _LegendDot(color: AppColors.textMuted, label: l10n.kidP3P97Band),
                _LegendDot(color: AppColors.textMuted, label: l10n.kidWhoPercentiles, dashed: true),
              ],
            ],
          ),
        ],
      ),
    );
  }

  LineChartBarData _curveBar(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots.isEmpty ? const [FlSpot(0, 0)] : spots,
      color: color.withValues(alpha: 0.55),
      barWidth: 1.2,
      isCurved: true,
      dashArray: [4, 4],
      dotData: const FlDotData(show: false),
    );
  }

  Widget _measureCard(GrowthMeasurement m) {
    final l10n = context.l10n;
    final evaluation = _payload?.evaluationFor(m.id);
    final entries = evaluation == null
        ? const <({String title, String message})>[]
        : _entriesForEvaluation(l10n, evaluation);
    final level = _evaluationLevel(evaluation);
    final color = _alertColor(level);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: entries.isNotEmpty
            ? Border.all(color: color.withValues(alpha: 0.45))
            : null,
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.monitor_weight_rounded,
                    color: AppColors.sage),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Formatters.date(m.measuredAt),
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5)),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (m.weight != null)
                          '${m.weight!.toStringAsFixed(2)} ${l10n.unitKg}',
                        if (m.height != null)
                          '${m.height!.toStringAsFixed(2)} ${l10n.unitCm}',
                        if (m.headCircumference != null)
                          '${l10n.kidHeadShort} ${m.headCircumference!.toStringAsFixed(2)} ${l10n.unitCm}',
                        if (m.temperature != null)
                          '${m.temperature!.toStringAsFixed(1)}°C',
                        if (m.oxygenSaturation != null)
                          'SpO₂ ${m.oxygenSaturation!.toStringAsFixed(0)}%',
                        if (m.bloodPressure != null &&
                            m.bloodPressure!.isNotEmpty)
                          '${l10n.kidBloodPressureAbbr} ${m.bloodPressure}',
                        if (m.bmi != null)
                          '${l10n.kidBmi} ${m.bmi!.toStringAsFixed(1)}',
                      ].join(' · '),
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _alertTint(level),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: color, size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(entry.title,
                                    style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(entry.message,
                                    style: TextStyle(
                                        color: color,
                                        fontSize: 12,
                                        height: 1.35)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

extension _RangeFirstLast on List<double> {
  double? get firstOrNull => isEmpty ? null : first;
  double? get lastOrNull => isEmpty ? null : last;
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;
  const _LegendDot({required this.color, required this.label, this.dashed = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dashed ? 14 : 10,
          height: dashed ? 3 : 10,
          decoration: BoxDecoration(
            color: dashed ? Colors.transparent : color,
            shape: dashed ? BoxShape.rectangle : BoxShape.circle,
            border: dashed ? Border.all(color: color) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}
