import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:medcin_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (MethodCall call) async => null,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      null,
    );
  });

  Future<void> bootToLogin(WidgetTester tester) async {
    await tester.pumpWidget(const FamilyHealthApp());
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Se connecter'), findsOneWidget);
  }

  Future<void> settle(WidgetTester tester) async {
    // Nassreddin — bundled fonts load asynchronously; let the fonts-changed
    // relayout frame run before the tree is torn down.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('Login page lists the legal documents',
      (WidgetTester tester) async {
    await bootToLogin(tester);

    expect(find.text('En vous connectant, vous acceptez nos conditions :'),
        findsOneWidget);
    expect(find.text('Conditions générales'), findsOneWidget);
    expect(find.text('Paiement & abonnement'), findsOneWidget);
    expect(find.text('Confidentialité'), findsOneWidget);
    expect(find.text('Mentions légales'), findsOneWidget);

    await settle(tester);
  });

  testWidgets('Tapping "Conditions générales" opens the terms',
      (WidgetTester tester) async {
    await bootToLogin(tester);

    await tester.ensureVisible(find.text('Conditions générales'));
    await tester.pump();
    await tester.tap(find.text('Conditions générales'));
    await tester.pumpAndSettle();

    expect(find.text('1. Objet'), findsOneWidget);
    expect(find.text('2. Compte'), findsOneWidget);

    await settle(tester);
  });

  testWidgets('Tapping "Paiement & abonnement" opens the payment terms',
      (WidgetTester tester) async {
    await bootToLogin(tester);

    await tester.ensureVisible(find.text('Paiement & abonnement'));
    await tester.pump();
    await tester.tap(find.text('Paiement & abonnement'));
    await tester.pumpAndSettle();

    expect(find.text('1. Prix'), findsOneWidget);
    expect(find.text('2. Moyens de paiement'), findsOneWidget);

    await settle(tester);
  });
}
