import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/i18n/child_warning_l10n.dart';
import 'package:medcin_app/l10n/app_localizations.dart';

void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('translates dossier warnings to Arabic', () {
    expect(localizedChildWarning(ar, 'Poids élevé'), ar.medWeightHigh);
    expect(localizedChildWarning(ar, 'Poids bas'), ar.medWeightLow);
    expect(localizedChildWarning(ar, 'Allergie sévère'), ar.medAllergySevere);
    expect(localizedChildWarning(ar, 'Allergie déclarée'),
        ar.medAllergyDeclared);
    expect(localizedChildWarning(ar, 'Poids élevé'), 'وزن مرتفع');
  });

  test('translates dossier warnings to French', () {
    expect(localizedChildWarning(fr, 'Poids élevé'), fr.medWeightHigh);
    expect(localizedChildWarning(fr, 'Allergie déclarée'),
        fr.medAllergyDeclared);
  });

  test('translates growth and band shift warnings', () {
    expect(localizedChildWarning(ar, 'Hyper-croissance'),
        ar.growthTriageHyperLabel);
    expect(
      localizedChildWarning(ar, 'Poids : glissement de 2 bande(s) (bande 1 → 3)'),
      ar.growthBandShiftMsg(ar.kidWeight),
    );
    expect(localizedChildWarning(ar, 'Périmètre crânien supérieur à la norme'),
        ar.growthPcWarningMsg);
  });

  test('detects allergy warnings', () {
    expect(isAllergyWarning('Allergie sévère'), isTrue);
    expect(isAllergyWarning('Allergie déclarée'), isTrue);
    expect(isAllergyWarning('Poids bas'), isFalse);
  });
}
