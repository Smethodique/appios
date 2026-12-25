import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/presentation/screens/doctor/doctor_appointments_screen.dart';

/// Serves the two appointments the doctor list asks for: one in-person
/// request waiting for approval, one confirmed online visit.
class _AppointmentsAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final soon = DateTime.now().add(const Duration(days: 2));
    final raw = '${soon.year.toString().padLeft(4, '0')}-'
        '${soon.month.toString().padLeft(2, '0')}-'
        '${soon.day.toString().padLeft(2, '0')}T11:00';
    return ResponseBody.fromString(
      jsonEncode({
        'appointments': [
          {
            'id': 11,
            'child_id': 1,
            'child_name': 'Nour Alaoui',
            'parent_name': 'Sara Alaoui',
            'type': 'consultation',
            'mode': 'cabinet',
            'mode_label': 'Au cabinet',
            'price_dh': 400,
            'reason': 'Toux persistante',
            'scheduled_at_raw': raw,
            'duration': 15,
            'status': 'pending',
          },
          {
            'id': 12,
            'child_id': 2,
            'child_name': 'Adam Alaoui',
            'parent_name': 'Sara Alaoui',
            'type': 'consultation',
            'mode': 'online',
            'mode_label': 'En ligne',
            'price_dh': 500,
            'scheduled_at_raw': raw,
            'duration': 15,
            'status': 'confirmed',
          },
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

void _prepareClient() {
  if (!_clientReady) {
    ApiClient.instance.init(
      tokenReader: () => null,
      onTokenRefreshed: (_) async {},
      onSessionExpired: () async {},
    );
    _clientReady = true;
  }
  ApiClient.instance.dio.httpClientAdapter = _AppointmentsAdapter();
}

void main() {
  testWidgets('the doctor sees a cabinet visit on the request', (tester) async {
    _prepareClient();

    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const DoctorAppointmentsScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('AU CABINET · 400 DH'), findsOneWidget);
    expect(find.text('Le parent vient au cabinet'), findsOneWidget);
    expect(find.text('SUR PLACE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an online visit is labelled as a video consultation',
      (tester) async {
    _prepareClient();

    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const DoctorAppointmentsScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('EN LIGNE · 500 DH'), findsOneWidget);
    expect(find.text('Consultation vidéo à distance'), findsOneWidget);
  });

  testWidgets('the confirmation sheet repeats the place', (tester) async {
    _prepareClient();

    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const DoctorAppointmentsScreen(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirmer').first);
    await tester.pumpAndSettle();

    expect(find.text('Confirmer le rendez-vous'), findsOneWidget);
    // Once on the sheet, once on the card behind it.
    expect(find.text('AU CABINET · 400 DH'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Confirmer').last);
    await tester.pumpAndSettle();
  });
}
