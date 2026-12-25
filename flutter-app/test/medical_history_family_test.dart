import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/presentation/screens/children/medical_history_screen.dart';

/// Serves the medical-history payload the Antécédents tab asks for.
class _HistoryAdapter implements HttpClientAdapter {
  _HistoryAdapter(this.parentAntecedents);

  final Map<String, List<String>> parentAntecedents;
  final List<dynamic> patchedBodies = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.method == 'PATCH') {
      patchedBodies.add(options.data);
    }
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

Future<_HistoryAdapter> _pumpScreen(
    WidgetTester tester, Map<String, List<String>> saved) async {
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
  final adapter = _HistoryAdapter(saved);
  ApiClient.instance.dio.httpClientAdapter = adapter;

  await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.light(),
    home: const MedicalHistoryScreen(childId: 1),
  ));
  await tester.pumpAndSettle();
  return adapter;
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
  testWidgets('saved family antecedents show Maman and Papa as read-only chips',
      (tester) async {
    await _pumpScreen(tester, {
      'maman': ['Hypertension (tension)'],
      'papa': ['Diabète'],
    });

    expect(find.text('Antécédents familiaux'), findsOneWidget);
    expect(find.text('Modifier'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
    expect(find.text('Maman'), findsOneWidget);
    expect(find.text('Papa'), findsOneWidget);

    await _hoverAll(tester, [
      find.text('Antécédents familiaux'),
      find.text('Modifier'),
      find.text('Maman'),
      find.text('Papa'),
      find.text('Hypertension (tension)'),
      find.text('Diabète'),
    ]);
  });

  testWidgets('the editor lets the user switch between Maman and Papa',
      (tester) async {
    final adapter = await _pumpScreen(tester, {
      'maman': ['Hypertension (tension)'],
      'papa': <String>[],
    });

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();

    expect(find.byType(FilterChip), findsWidgets);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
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

    await tester.tap(find.byKey(const ValueKey('family-parent-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('family-parent-option-papa')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Diabète'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(adapter.patchedBodies, isNotEmpty);
    final body = adapter.patchedBodies.last as Map;
    expect(body['parent_antecedents'], {
      'maman': ['Hypertension (tension)'],
      'papa': ['Diabète'],
    });
  });

  testWidgets('a child without family history opens the editor',
      (tester) async {
    await _pumpScreen(tester, {'maman': <String>[], 'papa': <String>[]});

    expect(find.byType(FilterChip), findsWidgets);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    expect(find.text('Modifier'), findsNothing);
    expect(find.text('Enregistrer'), findsOneWidget);
    expect(find.text('Maman'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('family-parent-dropdown')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('family-parent-option-papa')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('family-parent-option-papa')));
    await tester.pumpAndSettle();
    expect(find.text('Papa'), findsOneWidget);

    await _hoverAll(tester, [
      find.text('Aucune'),
      find.text('Enregistrer'),
      find.byType(TextField),
    ]);
  });

  testWidgets('"Aucune" for both parents reads as no family history',
      (tester) async {
    await _pumpScreen(tester, {
      'maman': ['Aucune'],
      'papa': ['Aucune'],
    });

    expect(find.text('Aucun antécédent déclaré.'), findsNWidgets(2));
    expect(find.byType(FilterChip), findsNothing);
  });

  testWidgets('an empty parent is shown as not filled', (tester) async {
    await _pumpScreen(tester, {
      'maman': ['Diabète'],
      'papa': <String>[],
    });

    expect(find.text('Maman'), findsOneWidget);
    expect(find.text('Papa'), findsOneWidget);
    expect(find.text('Non renseigné'), findsOneWidget);
  });
}
