import 'package:flutter/material.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/data/services/workshop_service.dart';
import 'package:medcin_app/domain/models/live_credits.dart';
import 'package:medcin_app/presentation/widgets/live_credit_pill.dart';

void main() {
  test('LiveCredits parses the server summary', () {
    final credits = LiveCredits.fromJson({
      'plan': 'family_plus',
      'quota': 4,
      'used': 1,
      'remaining': 3,
      'resets_at': '2027-01-01T00:00:00+01:00',
    });

    expect(credits.plan, 'family_plus');
    expect(credits.quota, 4);
    expect(credits.used, 1);
    expect(credits.remaining, 3);
    expect(credits.isPaid, isTrue);
    expect(credits.exhausted, isFalse);
    expect(credits.planLabel, 'Family Plus');
    expect(credits.resetsAt, isNotNull);
  });

  test('LiveCredits computes remaining when the server omits it', () {
    final credits = LiveCredits.fromJson({
      'plan': 'family',
      'quota': 2,
      'used': 2,
    });
    expect(credits.remaining, 0);
    expect(credits.exhausted, isTrue);
    expect(credits.planLabel, 'Family');
  });

  test('free plan is never considered paid or exhausted', () {
    final credits = LiveCredits.fromJson({'plan': 'free', 'quota': 0});
    expect(credits.isPaid, isFalse);
    expect(credits.exhausted, isFalse);
  });

  test('WorkshopItem reads plan access fields', () {
    final item = WorkshopItem.fromJson({
      'id': 7,
      'title': 'Atelier sommeil',
      'duration_minutes': 60,
      'price_dh': 120,
      'status': 'scheduled',
      'enrolled': false,
      'purchased': false,
      'credit_used': false,
      'can_use_credit': true,
      'accessible': true,
      'materials': [],
    });

    expect(item.accessible, isTrue);
    expect(item.canUseCredit, isTrue);
    expect(item.purchased, isFalse);
    expect(item.creditUsed, isFalse);
  });

  test('WorkshopItem falls back to enrolled on older servers', () {
    final item = WorkshopItem.fromJson({
      'id': 8,
      'title': 'Atelier nutrition',
      'enrolled': true,
      'materials': [],
    });

    expect(item.purchased, isTrue);
    expect(item.accessible, isTrue);
  });

  testWidgets('LiveCreditPill shows remaining credits and exhausted state',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const Scaffold(
        body: Column(
          children: [
            LiveCreditPill(
              credits: LiveCredits(
                plan: 'family',
                quota: 2,
                used: 1,
                remaining: 1,
              ),
            ),
            LiveCreditPill(
              credits: LiveCredits(
                plan: 'family',
                quota: 2,
                used: 2,
                remaining: 0,
              ),
            ),
          ],
        ),
      ),
    ));

    expect(find.text('Lives restants · Family'), findsNWidgets(2));
    expect(find.text('1 sur 2 disponibles'), findsOneWidget);
    expect(find.text('Compteur épuisé ce mois-ci'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
