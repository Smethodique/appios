import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:medcin_app/presentation/screens/children/dossier_medical_editable_screen.dart';

class _DossierAdapter implements HttpClientAdapter {
  final List<String> requestedUris = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requestedUris.add(options.uri.toString());
    final path = options.uri.path;
    if (path.endsWith('/medical-history')) {
      return ResponseBody.fromString(
        jsonEncode({
          'child': {
            'id': 1,
            'first_name': 'Nour',
            'last_name': 'Alaoui',
            'parent_antecedents': {'maman': [], 'papa': []},
          },
          'consultations': [],
          'prescriptions': [],
          'treatments': [],
          'allergies': [],
          'observations': [],
          'antecedents': [],
          'documents': [],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (path.endsWith('/growth-data')) {
      return ResponseBody.fromString(
        jsonEncode({'measurements': [], 'warnings': []}),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{}', 404,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
  }

  @override
  void close({bool force = false}) {}
}

bool _clientReady = false;

void main() {
  testWidgets('dossier medical renders history without waiting for growth',
      (tester) async {
    if (!_clientReady) {
      ApiClient.instance.init(
        tokenReader: () => null,
        onTokenRefreshed: (_) async {},
        onSessionExpired: () async {},
      );
      _clientReady = true;
    }
    final adapter = _DossierAdapter();
    ApiClient.instance.dio.httpClientAdapter = adapter;

    final child = Child(
      id: 1,
      firstName: 'Nour',
      lastName: 'Alaoui',
      dossierWarnings: const ['Poids bas'],
    );

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: DossierMedicalScreen(child: child),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Dossier médical · Nour'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('Poids bas'), findsOneWidget);
    expect(
      adapter.requestedUris.any((u) => u.contains('growth-data?lite=1')),
      isTrue,
    );
  });
}
