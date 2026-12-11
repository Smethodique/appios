import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/utils/full_name.dart';

void main() {
  test('a complete name needs a first name and a last name', () {
    expect(FullName.isComplete('Imane El Makhloufi'), isTrue);
    expect(FullName.isComplete('Imane'), isFalse);
    expect(FullName.isComplete('   '), isFalse);
  });

  test('repeated spaces are folded into a single space', () {
    expect(
        FullName.normalize('  Imane   El  Makhloufi '), 'Imane El Makhloufi');
    expect(FullName.normalize('Imane'), 'Imane');
    expect(FullName.normalize('   '), isEmpty);
  });

  test('a name typed with several first names is still complete', () {
    expect(FullName.parts('Imane Nour El Makhloufi'),
        ['Imane', 'Nour', 'El', 'Makhloufi']);
    expect(FullName.isComplete('Imane Nour El Makhloufi'), isTrue);
  });
}
