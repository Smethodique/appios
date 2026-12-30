import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/i18n/growth_alert_l10n.dart';
import 'package:medcin_app/domain/models/growth_payload.dart';
import 'package:medcin_app/l10n/app_localizations.dart';

void main() {
  test('localizedGrowthNotification renders Arabic critical alert', () {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    final loc = localizedGrowthNotification(
      l10n,
      data: {
        'code': 'hyper_croissance',
        'level': 'critical',
        'child_name': 'Yassine',
      },
      fallbackTitle: 'Hyper-croissance',
      fallbackBody: 'ancien message',
    );

    expect(loc, isNotNull);
    expect(loc!.title, contains(l10n.growthTriageHyperLabel));
    expect(loc.title, contains(l10n.growthLevelCritical));
    expect(loc.body, contains('Yassine'));
    expect(loc.body, contains(l10n.growthTriageHyperMsg));
    expect(loc.title, isNot(contains('CRITICAL')));
    expect(loc.title, isNot(contains('Hyper-croissance')));
  });

  test('localizedGrowthNotification renders French friendly wording', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    final loc = localizedGrowthNotification(
      l10n,
      data: {
        'code': 'hyper_croissance',
        'level': 'critical',
        'child_name': 'Yassine',
      },
      fallbackTitle: 'Hyper-croissance',
      fallbackBody: 'ancien message',
    );

    expect(loc, isNotNull);
    expect(loc!.title, contains(l10n.growthTriageHyperLabel));
    expect(loc.title, contains(l10n.growthLevelCritical));
    expect(loc.body, contains('Yassine'));
    expect(loc.body, contains('Pas d’inquiétude'));
  });

  test('localizedGrowthNotification falls back on unknown code', () {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    final loc = localizedGrowthNotification(
      l10n,
      data: {'code': 'unknown', 'level': 'warning'},
      fallbackTitle: 'Titre',
      fallbackBody: 'Corps',
    );
    expect(loc, isNull);
  });

  test('does not expose raw level label', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    expect(growthLevelLabel(l10n, 'critical'), l10n.growthLevelCritical);
    expect(growthLevelLabel(l10n, 'critical'), isNot('CRITICAL'));
  });

  test('GrowthEvaluation detects abnormal measurements', () {
    final payload = GrowthPayload.fromJson({
      'evaluations': {
        '1': {
          'read_only': false,
          'triage': {'code': 'normal', 'level': 'normal', 'label': 'Normal'},
          'pc_alert': {'level': null, 'label': null, 'message': null},
          'warnings': [],
        },
        '2': {
          'read_only': false,
          'triage': {
            'code': 'hyper_croissance',
            'level': 'critical',
            'label': 'Hyper-croissance',
          },
          'pc_alert': {'level': null, 'label': null, 'message': null},
          'warnings': [],
        },
      },
    });

    expect(payload.evaluationFor(1)?.isAbnormal, isFalse);
    expect(payload.evaluationFor(2)?.isAbnormal, isTrue);
    expect(payload.evaluationFor(2)?.triage?.code, 'hyper_croissance');
  });

  test('GrowthEvaluation flags head alert and band shift', () {
    final payload = GrowthPayload.fromJson({
      'evaluations': {
        '3': {
          'read_only': false,
          'triage': {'code': 'normal', 'level': 'normal', 'label': 'Normal'},
          'pc_alert': {'level': 'warning', 'label': 'Alerte PC', 'message': 'x'},
          'warnings': [],
        },
        '4': {
          'read_only': false,
          'triage': {'code': 'normal', 'level': 'normal', 'label': 'Normal'},
          'pc_alert': {'level': null, 'label': null, 'message': null},
          'warnings': [
            {
              'code': 'band_shift',
              'level': 'warning',
              'indicator': 'weight',
              'label': 'Poids',
              'message': 'glissement',
            }
          ],
        },
      },
    });

    expect(payload.evaluationFor(3)?.isAbnormal, isTrue);
    expect(payload.evaluationFor(3)?.pcAlert?.isAbnormal, isTrue);
    expect(payload.evaluationFor(4)?.isAbnormal, isTrue);
    expect(payload.evaluationFor(4)?.warnings.single.indicator, 'weight');
  });
}
