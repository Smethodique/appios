import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/domain/models/appointment.dart';
import 'package:medcin_app/presentation/screens/appointments/appointment_request_screen.dart';

class _ChildrenAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString(
      jsonEncode({
        'data': [
          {
            'id': 1,
            'first_name': 'Nour',
            'last_name': 'Alaoui',
            'validated': true,
          }
        ],
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

bool _clientReady = false;

void main() {
  test('a cabinet appointment is billed 400 DH', () {
    final a = Appointment.fromJson({
      'id': 1,
      'child_id': 2,
      'child_name': 'Nour Alaoui',
      'type': 'consultation',
      'mode': 'cabinet',
      'price_dh': 400,
      'status': 'pending',
    });

    expect(a.isCabinet, isTrue);
    expect(a.modeLabel, 'Au cabinet');
    expect(a.priceDh, 400);
  });

  test('an online appointment keeps 500 DH', () {
    final a = Appointment.fromJson({
      'id': 3,
      'child_id': 2,
      'child_name': 'Nour Alaoui',
      'type': 'consultation',
      'status': 'pending',
    });

    expect(a.isCabinet, isFalse);
    expect(a.modeLabel, 'En ligne');
    expect(a.priceDh, 500);
  });

  test('a cabinet appointment without price still costs 400 DH', () {
    final a = Appointment.fromJson({
      'id': 4,
      'child_id': 2,
      'child_name': 'Nour Alaoui',
      'type': 'consultation',
      'mode': 'cabinet',
      'status': 'pending',
    });

    expect(a.priceDh, 400);
  });

  testWidgets('choosing the cabinet switches the price to 400 DH',
      (tester) async {
    if (!_clientReady) {
      ApiClient.instance.init(
        tokenReader: () => null,
        onTokenRefreshed: (_) async {},
        onSessionExpired: () async {},
      );
      _clientReady = true;
    }
    ApiClient.instance.dio.httpClientAdapter = _ChildrenAdapter();

    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const AppointmentRequestScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Lieu du rendez-vous'), findsOneWidget);
    expect(find.text('Accueil du nouveau-né et prise en charge'), findsOneWidget);
    expect(find.text('استقبال المولود والاعتناء به'), findsNothing);
    expect(find.text('En ligne'), findsOneWidget);
    expect(find.text('Au cabinet'), findsOneWidget);
    expect(find.text('Payer 500 DH · En ligne'), findsOneWidget);

    await tester.tap(find.text('Au cabinet'));
    await tester.pumpAndSettle();

    expect(find.text('Payer 400 DH · Au cabinet'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('En ligne'));
    await tester.pumpAndSettle();

    expect(find.text('Payer 500 DH · En ligne'), findsOneWidget);
  });

  test('appointment types follow the selected language', () async {
    addTearDown(() async {
      await LocaleController.instance.setLocale(const Locale('fr'));
    });

    final appointment = Appointment.fromJson({
      'id': 10,
      'child_id': 2,
      'child_name': 'Nour Alaoui',
      'type': 'المساعدة على الرضاعة الطبيعية',
      'status': 'pending',
    });

    await LocaleController.instance.setLocale(const Locale('ar'));
    expect(appointment.displayType, 'المساعدة على الرضاعة الطبيعية');
    expect(
      Appointment.localizedType('التبول اللارادي'),
      'التبول اللاإرادي',
    );

    await LocaleController.instance.setLocale(const Locale('fr'));
    expect(appointment.displayType, "Aide à l'allaitement maternel");
    expect(
      Appointment.localizedType('التبول اللارادي'),
      'Énurésie (pipi au lit)',
    );
  });
}
