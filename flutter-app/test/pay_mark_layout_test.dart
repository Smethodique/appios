import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/presentation/widgets/pay_mark.dart';

void main() {
  testWidgets('pay mark shows the coded seal and the network logos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 280, child: PayMark()),
          ),
        ),
      ),
    );

    // Let the vector asset decode, then lay out again.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Paiement sécurisé'), findsOneWidget);
    expect(find.text('🔒'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);

    // The vector asset exists in the bundle and decodes.
    final picture = await tester.runAsync(
      () => vg.loadPicture(
        const SvgAssetLoader('assets/images/pay_networks.svg'),
        null,
      ),
    );
    expect(picture, isNotNull);
    expect(picture!.size.width, greaterThan(0));
    expect(picture.size.height, greaterThan(0));
    picture.picture.dispose();

    // The badge stays inside the 280 px card, and is compact.
    final card = tester.getSize(
      find
          .descendant(
            of: find.byType(PayMark),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(card.width, lessThanOrEqualTo(280));
    expect(card.height, greaterThan(40));
    expect(card.height, lessThanOrEqualTo(90));
  });
}
