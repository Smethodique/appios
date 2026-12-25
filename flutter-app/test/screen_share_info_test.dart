import 'package:flutter/material.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/presentation/widgets/screen_share_info.dart';

void main() {
  testWidgets('the doctor is told screen sharing needs a computer',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => ScreenShareInfo.show(ctx),
            child: const Text('Partager'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Partager'));
    await tester.pumpAndSettle();

    expect(find.text('Partager ton écran'), findsOneWidget);
    expect(find.textContaining('Share screen'), findsOneWidget);
    expect(find.textContaining('/admin/lives'), findsOneWidget);
    expect(find.textContaining('Les parents ne voient pas ce bouton'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the panel address is absolute', () {
    final url = ScreenShareInfo.adminUrl;
    expect(url.startsWith('http'), isTrue);
    expect(url.endsWith('/admin/lives'), isTrue);
  });
}
