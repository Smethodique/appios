import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
// Nassreddin — empty state + add sheet.
import 'package:medcin_app/presentation/screens/children/growth_edit_sheet.dart';
import 'package:medcin_app/presentation/widgets/empty_state.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/growth_measurement.dart';
import 'package:medcin_app/utils/formatters.dart';
import 'package:medcin_app/utils/who_percentiles.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class GrowthScreen extends StatefulWidget {
  final Child child;
  const GrowthScreen({super.key, required this.child});

  int get childId => child.id;

  @override
  State<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends State<GrowthScreen> {
  List<GrowthMeasurement> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ChildRepository.growthData(widget.childId);
      items.sort((a, b) {
        final da = a.measuredDateTime;
        final db = b.measuredDateTime;
        if (da == null || db == null) return 0;
        return da.compareTo(db);
      });
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  DateTime? get _birthDate {
    final s = widget.child.birthDate;
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  double _ageMonths(DateTime measuredAt) {
    final birth = _birthDate;
    if (birth == null) return -1;
    final months = (measuredAt.year - birth.year) * 12 +
        (measuredAt.month - birth.month) +
        (measuredAt.day - birth.day) / 30.44;
    return months < 0 ? 0 : months;
  }

  bool get _hasRef => _birthDate != null && widget.child.gender != null;

  WhoReference get _ref => WhoReference.forGender(widget.child.gender);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — owner: the add action must stay once entries exist (they
      // are added many times a year); the empty state keeps its own button.
      floatingActionButton: !_loading && (_items.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await showGrowthSheet(context, childId: widget.child.id);
                if (saved == true) _load();
              },
              backgroundColor: AppColors.amber,
              foregroundColor: AppColors.onAmber,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.kidAddMeasure, style: const TextStyle(fontWeight: FontWeight.w800)),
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
                  if (_items.isNotEmpty) _summaryCard(),
                  if (!_hasRef)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Text(
                        context.l10n.kidWhoNeedsProfile,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ),
                  // Nassreddin — empty state with the next step.
                  if (_items.isEmpty)
                    EmptyState(
                      icon: Icons.monitor_weight_rounded,
                      title: context.l10n.noMeasureYet,
                      body: context.l10n.kidNoMeasureBody,
                      actionLabel: context.l10n.kidAddFirstMeasure,
                      onAction: () async {
                        final saved = await showGrowthSheet(context, childId: widget.child.id);
                        if (saved == true) _load();
                      },
                    )
                  else if (_items.length < 2)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          context.l10n.kidNeedTwoMeasures,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    ),
                  if (_hasWeight(_items)) _weightChart(),
                  if (_hasHeight(_items)) _heightChart(),
                  if (_hasHead(_items)) _headChart(),
                  // Nassreddin — no history header over an empty list.
                  if (_items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    child: Text(context.l10n.kidMeasureHistory,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.sageText)),
                  ),
                  ..._items.reversed.map((m) => _measureCard(m)),
                ],
              ),
            ),
    );
  }

  Widget _summaryCard() {
    final l10n = context.l10n;
    final last = _items.last;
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

  bool _hasWeight(List<GrowthMeasurement> items) =>
      items.where((m) => m.weight != null).length >= 2;
  bool _hasHeight(List<GrowthMeasurement> items) =>
      items.where((m) => m.height != null).length >= 2;
  bool _hasHead(List<GrowthMeasurement> items) =>
      items.where((m) => m.headCircumference != null).length >= 2;

  Widget _weightChart() {
    return _metricChartCard(
      title: context.l10n.kidWeightKg,
      dataColor: AppColors.sage,
      metric: 0,
      unit: context.l10n.unitKg,
      yPadding: 2,
      points: _items
          .where((m) => m.weight != null)
          .map((m) => (
                x: _hasRef
                    ? _ageMonths(m.measuredDateTime!)
                    : _indexOf(m).toDouble(),
                y: m.weight!,
                label:
                    '${Formatters.date(m.measuredAt)} · ${m.weight!.toStringAsFixed(1)} ${context.l10n.unitKg}',
              ))
          .toList(),
    );
  }

  Widget _heightChart() {
    return _metricChartCard(
      title: context.l10n.kidHeightCm,
      dataColor: AppColors.sage,
      metric: 1,
      unit: context.l10n.unitCm,
      yPadding: 5,
      points: _items
          .where((m) => m.height != null)
          .map((m) => (
                x: _hasRef
                    ? _ageMonths(m.measuredDateTime!)
                    : _indexOf(m).toDouble(),
                y: m.height!,
                label:
                    '${Formatters.date(m.measuredAt)} · ${m.height!.toStringAsFixed(1)} ${context.l10n.unitCm}',
              ))
          .toList(),
    );
  }

  Widget _headChart() {
    return _metricChartCard(
      title: context.l10n.kidHeadCm,
      dataColor: AppColors.amber,
      metric: 0,
      unit: context.l10n.unitCm,
      yPadding: 2,
      showWho: false,
      points: _items
          .where((m) => m.headCircumference != null)
          .map((m) => (
                x: _hasRef
                    ? _ageMonths(m.measuredDateTime!)
                    : _indexOf(m).toDouble(),
                y: m.headCircumference!,
                label:
                    '${Formatters.date(m.measuredAt)} · ${m.headCircumference!.toStringAsFixed(1)} ${context.l10n.unitCm}',
              ))
          .toList(),
    );
  }

  int _indexOf(GrowthMeasurement m) => _items.indexOf(m);

  Widget _metricChartCard({
    required String title,
    required Color dataColor,
    required int metric,
    required String unit,
    required double yPadding,
    required List<({double x, double y, String label})> points,
    bool showWho = true,
  }) {
    final ys = points.map((p) => p.y).toList();
    double axisMin;
    double axisMax;
    if (points.length == 1) {
      axisMin = points.first.y - yPadding;
      axisMax = points.first.y + yPadding;
    } else {
      axisMin = ys.reduce(math.min) - yPadding;
      axisMax = ys.reduce(math.max) + yPadding;
    }
    if (axisMin < 0) axisMin = 0;
    if (points.isEmpty) {
      axisMin = 0;
      axisMax = 10;
    }
    if (axisMax - axisMin < 1e-6) axisMax = axisMin + yPadding * 2;

    final maxDataX =
        points.fold<double>(0, (mx, p) => p.x > mx ? p.x : mx);
    final maxX = (math.max(maxDataX + 0.5, 1.0) * 100).round() / 100;

    final who = (_hasRef && showWho) ? _ref : null;
    final p3 = who == null
        ? const <FlSpot>[]
        : _whoCurve(
            metric: metric,
            pick: (a) => who.p3At(metric, a),
            upToX: maxX,
            axisMin: axisMin,
            axisMax: axisMax);
    final p50 = who == null
        ? const <FlSpot>[]
        : _whoCurve(
            metric: metric,
            pick: (a) => who.p50At(metric, a),
            upToX: maxX,
            axisMin: axisMin,
            axisMax: axisMax);
    final p97 = who == null
        ? const <FlSpot>[]
        : _whoCurve(
            metric: metric,
            pick: (a) => who.p97At(metric, a),
            upToX: maxX,
            axisMin: axisMin,
            axisMax: axisMax);

    final xInterval =
        maxX <= 6 ? 1.0 : (maxX / 6).ceilToDouble().clamp(1.0, 24.0);
    final ySpan = axisMax - axisMin;
    final labelsByX = <String, String>{
      for (final p in points) p.x.toStringAsFixed(3): p.label,
    };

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
          Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.sageText)),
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
                          context.l10n.kidMonthsShort((v).round()),
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                        ),
                      ),
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: AppColors.sage,
                    getTooltipItems: (tool) => tool.map((s) {
                      final key = s.x.toStringAsFixed(3);
                      final label = labelsByX[key] ??
                          '${context.l10n.kidMonthsShort(s.x.round())} · ${s.y.toStringAsFixed(1)} $unit';
                      return LineTooltipItem(label,
                          const TextStyle(color: Colors.white, fontSize: 12));
                    }).toList(),
                  ),
                ),
                betweenBarsData: p3.isEmpty || p97.isEmpty
                    ? const []
                    : [
                        BetweenBarsData(
                          fromIndex: 0,
                          toIndex: 1,
                          color: AppColors.textMuted.withValues(alpha: 0.08),
                        ),
                      ],
                lineBarsData: [
                  _whoBar(p97, AppColors.textMuted),
                  _whoBar(p3, AppColors.textMuted),
                  LineChartBarData(
                    spots: p50.isEmpty ? const [FlSpot(0, 0)] : p50,
                    color: AppColors.textMuted.withValues(alpha: 0.6),
                    barWidth: 1.6,
                    isCurved: true,
                    dashArray: [8, 5],
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: points.isEmpty
                        ? const [FlSpot(0, 0)]
                        : points.map((p) => FlSpot(p.x, p.y)).toList(),
                    color: dataColor,
                    barWidth: 3,
                    isCurved: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 4.5,
                        color: dataColor,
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
              _LegendDot(color: dataColor, label: context.l10n.kidChild),
              if (showWho)
                _LegendDot(
                    color: AppColors.textMuted,
                    label: context.l10n.kidWhoPercentiles,
                    dashed: true),
            ],
          ),
        ],
      ),
    );
  }

  List<FlSpot> _whoCurve({
    required int metric,
    required double Function(double age) pick,
    required double upToX,
    required double axisMin,
    required double axisMax,
  }) {
    final spots = <FlSpot>[];
    final end = math.min(upToX, 24.0);
    final step = end > 12 ? 0.5 : 0.25;
    for (var a = 0.0; a <= end + 1e-6; a += step) {
      final who = _ref;
      final p3 = who.p3At(metric, a);
      final p97 = who.p97At(metric, a);
      spots.add(FlSpot(a, _mapWho(pick(a), p3, p97, axisMin, axisMax)));
    }
    return spots;
  }

  double _mapWho(double v, double p3, double p97, double axisMin, double axisMax) {
    final span = p97 - p3;
    if (span <= 0) return (axisMin + axisMax) / 2;
    final t = ((v - p3) / span).clamp(0.0, 1.0);
    return axisMin + t * (axisMax - axisMin);
  }

  LineChartBarData _whoBar(List<FlSpot> spots, Color color) {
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.sage.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.monitor_weight_rounded, color: AppColors.sage),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Formatters.date(m.measuredAt),
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14.5)),
                const SizedBox(height: 3),
                Text(
                  [
                    if (m.weight != null) '${m.weight!.toStringAsFixed(2)} ${l10n.unitKg}',
                    if (m.height != null) '${m.height!.toStringAsFixed(2)} ${l10n.unitCm}',
                    if (m.headCircumference != null)
                      '${l10n.kidHeadShort} ${m.headCircumference!.toStringAsFixed(2)} ${l10n.unitCm}',
                    if (m.temperature != null)
                      '${m.temperature!.toStringAsFixed(1)}°C',
                    if (m.oxygenSaturation != null)
                      'SpO₂ ${m.oxygenSaturation!.toStringAsFixed(0)}%',
                    if (m.bloodPressure != null &&
                        m.bloodPressure!.isNotEmpty)
                      '${l10n.kidBloodPressureAbbr} ${m.bloodPressure}',
                    if (m.bmi != null) '${l10n.kidBmi} ${m.bmi!.toStringAsFixed(1)}',
                  ].join(' · '),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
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