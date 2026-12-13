import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/presentation/screens/children/medical_history_screen.dart';

/// Serves the medical-history payload the Antécédents tab asks for.
class _HistoryAdapter implements HttpClientAdapter {
  _HistoryAdapter(this.parentAntecedents);

  final List<String> parentAntecedents;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString(
      jsonEncode({
        'child': {
          'id': 1,
          'first_name': 'Nour',
          'last_name': 'Alaoui',
          'parent_antecedents': parentAntecedents,
        },
        'antecedents': [],
        'consultations': [],
        'prescriptions': [],
        'treatments': [],
        'allergies': [],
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

Future<void> _pumpScreen(WidgetTester tester, List<String> saved) async {
  // `ApiClient.dio` is a `late final` field: initialise it once, then only
  // swap the adapter before each payload.
  if (!_clientReady) {
    ApiClient.instance.init(
      tokenReader: () => null,
      onTokenRefreshed: (_) async {},
      onSessionExpired: () async {},
    );
    _clientReady = true;
  }
  ApiClient.instance.dio.httpClientAdapter = _HistoryAdapter(saved);

  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: const MedicalHistoryScreen(childId: 1),
  ));
  await tester.pumpAndSettle();
}

/// The app theme gives buttons an infinite minimum width (full width). A
/// button placed in a Row then fails layout, and every later hover throws
/// "Cannot hit test a render box with no size".
Future<void> _hoverAll(WidgetTester tester, List<Finder> finders) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();

  for (final finder in finders) {
    await gesture.moveTo(tester.getCenter(finder));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  testWidgets('saved family antecedents show as read-only chips',
      (tester) async {
    await _pumpScreen(tester, ['Hypertension (tension)', 'Diabète']);

    expect(find.text('Antécédents du parent'), findsOneWidget);
    expect(find.text('Modifier'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);

    await _hoverAll(tester, [
      find.text('Antécédents du parent'),
      find.text('Modifier'),
      find.text('Hypertension (tension)'),
      find.text('Diabète'),
    ]);
  });

  testWidgets('the editor lays out and can be hovered', (tester) async {
    await _pumpScreen(tester, ['Hypertension (tension)']);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();

    expect(find.byType(FilterChip), findsWidgets);
    expect(find.text('Enregistrer'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);

    await _hoverAll(tester, [
      find.text('Aucune'),
      find.text('Cancer'),
      find.text('Enregistrer'),
      find.text('Annuler'),
      find.byType(TextField),
      find.text('Ajouter'),
    ]);
  });

  testWidgets('a child without family history opens the editor',
      (tester) async {
    await _pumpScreen(tester, const []);

    expect(find.byType(FilterChip), findsWidgets);
    expect(find.text('Modifier'), findsNothing);
    expect(find.text('Enregistrer'), findsOneWidget);

    await _hoverAll(tester, [
      find.text('Aucune'),
      find.text('Enregistrer'),
      find.byType(TextField),
    ]);
  });

  testWidgets('"Aucune" alone reads as no family history', (tester) async {
    await _pumpScreen(tester, ['Aucune']);

    expect(find.text('Aucun antécédent familial déclaré.'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
  });
}
