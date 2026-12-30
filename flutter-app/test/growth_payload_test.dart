import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/domain/models/growth_payload.dart';

void main() {
  test('GrowthPayload.parse complete backend payload', () {
    final json = {
      'view': '0-36m',
      'default_view': '0-36m',
      'range': [0, 36],
      'views': [
        {'key': '0-36m', 'label': '0–36 mois'},
        {'key': '5-16y', 'label': '5–16 ans'},
      ],
      'curves': {
        'weight': {
          'indicator': 'weight',
          'sex': 'f',
          'from_months': 0,
          'to_months': 36,
          'source': 'Table de poids 0–16 ans (11–16 ans : GCEP)',
          'points': [
            {
              'months': 0,
              'values': {
                'p3': 2.4,
                'p15': 2.8,
                'p50': 3.2,
                'p85': 3.6,
                'p97': 4.2
              },
            },
            {
              'months': 3,
              'values': {
                'p3': 4.5,
                'p15': 5.0,
                'p50': 5.8,
                'p85': 6.4,
                'p97': 7.5
              },
            },
          ],
        },
      },
      'series': {
        'weight': [
          {
            'id': 1,
            'months': 3,
            'measured_at': '2021-04-01',
            'read_only': false,
            'value': 5.8,
            'z': 0.0,
            'percentile': 50.0,
            'has_reference': true,
            'message': null,
            'triage': {
              'code': 'normal',
              'level': 'normal',
              'level_label': 'Normal',
              'label': 'Normal',
              'held': false,
              'rule': 'normal'
            },
          },
        ],
      },
      'measurements': [
        {
          'id': 1,
          'child_id': 1,
          'weight': '10.2',
          'height': null,
          'head_circumference': null,
          'temperature': null,
          'oxygen_saturation': null,
          'blood_pressure': null,
          'bmi': null,
          'measured_at': '2021-01-15',
          'author_label': 'Parent',
          'can_edit': true,
        },
      ],
      'warnings': [],
      'triage': {
        'code': 'normal',
        'level': 'normal',
        'level_label': 'Normal',
        'label': 'Normal',
        'held': false,
        'rule': 'normal'
      },
      'pc_alert': null,
      'disclaimer': 'Aide à la décision — ne constitue pas un diagnostic.',
      'evaluations': {},
    };

    final payload = GrowthPayload.fromJson(json.cast<String, dynamic>());

    expect(payload.view, '0-36m');
    expect(payload.defaultView, '0-36m');
    expect(payload.range, [0.0, 36.0]);
    expect(payload.views.length, 2);
    expect(payload.views[0].key, '0-36m');
    expect(payload.views[1].key, '5-16y');

    final curve = payload.curves['weight'];
    expect(curve, isNotNull);
    expect(curve!.sex, 'f');
    expect(curve.fromMonths, 0);
    expect(curve.toMonths, 36);
    expect(curve.source, 'Table de poids 0–16 ans (11–16 ans : GCEP)');
    expect(curve.points.length, 2);
    expect(curve.points[0].months, 0);
    expect(curve.points[0].p3(), 2.4);
    expect(curve.points[0].p15(), 2.8);
    expect(curve.points[0].p50(), 3.2);
    expect(curve.points[0].p85(), 3.6);
    expect(curve.points[0].p97(), 4.2);
    expect(curve.points[1].p50(), 5.8);

    final series = payload.seriesFor('weight');
    expect(series.length, 1);
    expect(series[0].id, 1);
    expect(series[0].months, 3);
    expect(series[0].value, 5.8);
    expect(series[0].z, 0.0);
    expect(series[0].percentile, 50.0);
    expect(series[0].hasReference, isTrue);
    expect(series[0].triage, isNotNull);
    expect(series[0].triage!.code, 'normal');
    expect(series[0].triage!.isAbnormal, isFalse);

    final m = payload.measurements.first;
    expect(m.id, 1);
    expect(m.weight, 10.2);
    expect(m.canEdit, isTrue);

    expect(payload.warnings, isEmpty);
    expect(payload.triage, isNotNull);
    expect(payload.triage!.code, 'normal');
    expect(payload.triage!.isAbnormal, isFalse);
    expect(payload.pcAlert, isNull);
    expect(payload.disclaimer, isNotEmpty);
  });

  test('GrowthTriage.isAbnormal detects abnormal levels', () {
    expect(
      GrowthTriage(
        code: 'hyper_croissance',
        level: 'critical',
        label: 'Hyper-croissance',
        held: false,
      ).isAbnormal,
      isTrue,
    );
    expect(
      GrowthTriage(
        code: 'surpoids',
        level: 'warning',
        label: 'Surpoids',
        held: false,
      ).isAbnormal,
      isTrue,
    );
    expect(
      GrowthTriage(
        code: 'normal',
        level: 'normal',
        label: 'Normal',
        held: false,
      ).isAbnormal,
      isFalse,
    );
    expect(
      GrowthTriage(
        code: 'read_only',
        level: 'normal',
        label: 'Lecture seule',
        held: false,
      ).isAbnormal,
      isFalse,
    );
  });

  test('GrowthPayload.lastPointFor returns null without series', () {
    final payload = GrowthPayload.fromJson({
      'view': '0-36m',
      'default_view': '0-36m',
      'range': [0, 36],
      'views': [],
      'curves': {},
      'series': {},
      'measurements': [],
      'warnings': [],
      'triage': null,
      'pc_alert': null,
      'disclaimer': '',
      'evaluations': {},
    }.cast<String, dynamic>());

    expect(payload.lastPointFor('weight'), isNull);
    expect(payload.curveFor('weight'), isNull);
    expect(payload.seriesFor('weight'), isEmpty);
  });
}
