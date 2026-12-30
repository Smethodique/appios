// Modèle du payload complet renvoyé par `GET /api/children/{id}/growth-data`.
// Il reprend les clés existantes (measurements, warnings, triage, pc_alert,
// disclaimer, evaluations) et ajoute les courbes de référence, les séries de
// mesures, les plages de vue et la vue active, identiques à l'admin.

import 'package:medcin_app/domain/models/growth_measurement.dart';

class GrowthPayload {
  final List<GrowthMeasurement> measurements;
  final List<String> warnings;
  final Map<String, List<GrowthSeriesPoint>> series;
  final Map<String, GrowthCurve> curves;
  final List<GrowthView> views;
  final String view;
  final String defaultView;
  final List<double> range;
  final GrowthTriage? triage;
  final GrowthPcAlert? pcAlert;
  final String disclaimer;
  final Map<int, GrowthEvaluation> evaluations;

  GrowthPayload({
    required this.measurements,
    required this.warnings,
    required this.series,
    required this.curves,
    required this.views,
    required this.view,
    required this.defaultView,
    required this.range,
    this.triage,
    this.pcAlert,
    required this.disclaimer,
    this.evaluations = const {},
  });

  factory GrowthPayload.fromJson(Map<String, dynamic> json) {
    final seriesMap = (json['series'] as Map? ?? <String, dynamic>{})
        .cast<String, dynamic>();
    final curvesMap = (json['curves'] as Map? ?? <String, dynamic>{})
        .cast<String, dynamic>();

    return GrowthPayload(
      measurements: (json['measurements'] as List? ?? [])
          .map((e) => GrowthMeasurement.fromJson(e.cast<String, dynamic>()))
          .toList(),
      warnings: (json['warnings'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      series: Map<String, List<GrowthSeriesPoint>>.fromEntries(
        seriesMap.entries.map((e) => MapEntry(
              e.key,
              (e.value as List? ?? [])
                  .map((p) => GrowthSeriesPoint.fromJson(p.cast<String, dynamic>()))
                  .toList(),
            )),
      ),
      curves: Map<String, GrowthCurve>.fromEntries(
        curvesMap.entries.map((e) => MapEntry(
              e.key,
              GrowthCurve.fromJson(e.key, e.value.cast<String, dynamic>()),
            )),
      ),
      views: (json['views'] as List? ?? [])
          .map((e) => GrowthView.fromJson(e.cast<String, dynamic>()))
          .toList(),
      view: json['view'] ?? '',
      defaultView: json['default_view'] ?? '',
      range: (json['range'] as List? ?? [])
          .map((e) => (e is num) ? e.toDouble() : double.tryParse(e.toString()) ?? 0)
          .toList(),
      triage: json['triage'] != null
          ? GrowthTriage.fromJson(json['triage'].cast<String, dynamic>())
          : null,
      pcAlert: json['pc_alert'] != null
          ? GrowthPcAlert.fromJson(json['pc_alert'].cast<String, dynamic>())
          : null,
      disclaimer: json['disclaimer'] ?? '',
      evaluations: Map<int, GrowthEvaluation>.fromEntries(
        ((json['evaluations'] as Map?) ?? const <String, dynamic>{})
            .cast<String, dynamic>()
            .entries
            .map((e) {
          final id = int.tryParse(e.key);
          final value = e.value;
          if (id == null || value is! Map) return null;
          return MapEntry(
            id,
            GrowthEvaluation.fromJson(value.cast<String, dynamic>()),
          );
        }).whereType<MapEntry<int, GrowthEvaluation>>(),
      ),
    );
  }

  GrowthEvaluation? evaluationFor(int measurementId) =>
      evaluations[measurementId];

  /// Points de série pour un indicateur, triés par âge (mois).
  List<GrowthSeriesPoint> seriesFor(String indicator) =>
      series[indicator] ?? const [];

  /// Courbe de référence pour un indicateur.
  GrowthCurve? curveFor(String indicator) => curves[indicator];

  /// Dernière mesure pour un indicateur (valeur, Z, centile), si elle existe.
  GrowthSeriesPoint? lastPointFor(String indicator) {
    final pts = seriesFor(indicator);
    return pts.isEmpty ? null : pts.last;
  }
}

class GrowthCurve {
  final String indicator;
  final String sex;
  final double fromMonths;
  final double toMonths;
  final String? source;
  final List<GrowthCurvePoint> points;

  GrowthCurve({
    required this.indicator,
    required this.sex,
    required this.fromMonths,
    required this.toMonths,
    this.source,
    required this.points,
  });

  factory GrowthCurve.fromJson(String indicator, Map<String, dynamic> json) {
    return GrowthCurve(
      indicator: indicator,
      sex: json['sex'] ?? '',
      fromMonths: _num(json['from_months']),
      toMonths: _num(json['to_months']),
      source: json['source'],
      points: (json['points'] as List? ?? [])
          .map((e) => GrowthCurvePoint.fromJson(e.cast<String, dynamic>()))
          .toList(),
    );
  }
}

class GrowthCurvePoint {
  final double months;
  final Map<String, double> values; // p3, p15, p50, p85, p97

  GrowthCurvePoint({
    required this.months,
    required this.values,
  });

  factory GrowthCurvePoint.fromJson(Map<String, dynamic> json) {
    return GrowthCurvePoint(
      months: _num(json['months']),
      values: Map<String, double>.fromEntries(
        (json['values'] as Map? ?? <String, dynamic>{})
            .cast<String, dynamic>()
            .entries
            .map((e) => MapEntry(e.key, _num(e.value))),
      ),
    );
  }

  double? p3() => values['p3'];
  double? p15() => values['p15'];
  double? p50() => values['p50'];
  double? p85() => values['p85'];
  double? p97() => values['p97'];
}

class GrowthSeriesPoint {
  final int id;
  final double months;
  final String? measuredAt;
  final bool readOnly;
  final double value;
  final double? z;
  final double? percentile;
  final bool hasReference;
  final String? message;
  final GrowthTriage? triage;

  // Taille uniquement.
  final double? rawValue;
  final bool? adjusted;
  final double? adjustmentCm;
  final String? position;

  GrowthSeriesPoint({
    required this.id,
    required this.months,
    this.measuredAt,
    required this.readOnly,
    required this.value,
    this.z,
    this.percentile,
    required this.hasReference,
    this.message,
    this.triage,
    this.rawValue,
    this.adjusted,
    this.adjustmentCm,
    this.position,
  });

  factory GrowthSeriesPoint.fromJson(Map<String, dynamic> json) {
    return GrowthSeriesPoint(
      id: (json['id'] as num?)?.toInt() ?? 0,
      months: _num(json['months']),
      measuredAt: json['measured_at']?.toString(),
      readOnly: json['read_only'] ?? false,
      value: _num(json['value']),
      z: json['z'] == null ? null : _num(json['z']),
      percentile: json['percentile'] == null ? null : _num(json['percentile']),
      hasReference: json['has_reference'] ?? false,
      message: json['message']?.toString(),
      triage: json['triage'] != null
          ? GrowthTriage.fromJson(json['triage'].cast<String, dynamic>())
          : null,
      rawValue: json['raw_value'] == null ? null : _num(json['raw_value']),
      adjusted: json['adjusted'] == null ? null : json['adjusted'] as bool,
      adjustmentCm: json['adjustment_cm'] == null
          ? null
          : _num(json['adjustment_cm']),
      position: json['position']?.toString(),
    );
  }
}

class GrowthTriage {
  final String code;
  final String level;
  final String? levelLabel;
  final String label;
  final bool held;
  final String? rule;

  GrowthTriage({
    required this.code,
    required this.level,
    this.levelLabel,
    required this.label,
    required this.held,
    this.rule,
  });

  factory GrowthTriage.fromJson(Map<String, dynamic> json) {
    return GrowthTriage(
      code: json['code'] ?? '',
      level: json['level'] ?? '',
      levelLabel: json['level_label'],
      label: json['label'] ?? '',
      held: json['held'] ?? false,
      rule: json['rule'],
    );
  }

  bool get isAbnormal =>
      level != 'normal' && level != 'read_only' && code != 'normal';
}

class GrowthPcAlert {
  final String? level;
  final String label;
  final String? message;

  GrowthPcAlert({this.level, required this.label, this.message});

  factory GrowthPcAlert.fromJson(Map<String, dynamic> json) {
    return GrowthPcAlert(
      level: json['level'],
      label: json['label'] ?? '',
      message: json['message']?.toString(),
    );
  }

  bool get isAbnormal =>
      level != null || label.isNotEmpty || (message?.isNotEmpty ?? false);
}

class GrowthShiftWarning {
  final String code;
  final String level;
  final String indicator;
  final String label;
  final String message;

  GrowthShiftWarning({
    required this.code,
    required this.level,
    required this.indicator,
    required this.label,
    required this.message,
  });

  factory GrowthShiftWarning.fromJson(Map<String, dynamic> json) {
    return GrowthShiftWarning(
      code: json['code']?.toString() ?? '',
      level: json['level']?.toString() ?? 'warning',
      indicator: json['indicator']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
    );
  }
}

class GrowthEvaluation {
  final bool readOnly;
  final GrowthTriage? triage;
  final GrowthPcAlert? pcAlert;
  final List<GrowthShiftWarning> warnings;

  GrowthEvaluation({
    required this.readOnly,
    this.triage,
    this.pcAlert,
    this.warnings = const [],
  });

  factory GrowthEvaluation.fromJson(Map<String, dynamic> json) {
    final pcRaw = json['pc_alert'];
    return GrowthEvaluation(
      readOnly: json['read_only'] == true,
      triage: json['triage'] != null
          ? GrowthTriage.fromJson(
              (json['triage'] as Map).cast<String, dynamic>())
          : null,
      pcAlert: pcRaw is Map
          ? GrowthPcAlert.fromJson(pcRaw.cast<String, dynamic>())
          : null,
      warnings: (json['warnings'] as List? ?? const [])
          .whereType<Map>()
          .map((e) =>
              GrowthShiftWarning.fromJson(e.cast<String, dynamic>()))
          .toList(),
    );
  }

  bool get isAbnormal {
    if (readOnly) return false;
    final triageAbnormal = triage?.isAbnormal ?? false;
    final pcAbnormal = pcAlert?.isAbnormal ?? false;
    return triageAbnormal || pcAbnormal || warnings.isNotEmpty;
  }
}

class GrowthView {
  final String key;
  final String label;

  GrowthView({required this.key, required this.label});

  factory GrowthView.fromJson(Map<String, dynamic> json) {
    return GrowthView(key: json['key'] ?? '', label: json['label'] ?? '');
  }
}

double _num(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().replaceAll(',', '.')) ?? 0.0;
}
