import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/presentation/widgets/pay_mark.dart';

void main() {
  testWidgets('pay mark loads both SVGs and fits a narrow card', (tester) async {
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

    // Let the vector assets decode, then lay out again.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SvgPicture), findsNWidgets(2));

    // Both vector assets exist in the bundle and decode.
    for (final asset in const [
      'assets/images/pay_seal.svg',
      'assets/images/pay_networks.svg',
    ]) {
      final picture = await tester.runAsync(
        () => vg.loadPicture(SvgAssetLoader(asset), null),
      );
      expect(picture, isNotNull);
      expect(picture!.size.width, greaterThan(0));
      expect(picture.size.height, greaterThan(0));
      picture.picture.dispose();
    }

    // The badge stays inside the 280 px card, and is tall enough to be seen.
    final card = tester.getSize(
      find.descendant(
        of: find.byType(PayMark),
        matching: find.byType(Container),
      ).first,
    );
    expect(card.width, lessThanOrEqualTo(280));
    expect(card.height, greaterThan(150));
    expect(card.height, lessThanOrEqualTo(260));

    final svgSizes = find
        .byType(SvgPicture)
        .evaluate()
        .map((element) => tester.getSize(find.byWidget(element.widget)))
        .toList();
    // Seal is the taller one, the card networks the wider one.
    expect(svgSizes[0].height, greaterThan(svgSizes[1].height));
  });
}
