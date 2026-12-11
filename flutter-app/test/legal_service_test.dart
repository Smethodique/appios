import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/data/legal_defaults.dart';
import 'package:medcin_app/data/services/legal_service.dart';

void main() {
  test('splits the dashboard format into titled sections', () {
    final sections = LegalService.parseSections(
      '## 1. Objet\nPremier paragraphe.\n\n## 2. Compte\nDeuxième paragraphe.\nSuite.',
    );

    expect(sections, hasLength(2));
    expect(sections[0].title, '1. Objet');
    expect(sections[0].body, 'Premier paragraphe.');
    expect(sections[1].title, '2. Compte');
    expect(sections[1].body, 'Deuxième paragraphe.\nSuite.');
  });

  test('keeps text written before the first heading', () {
    final sections = LegalService.parseSections('Préambule.\n## 1. Objet\nCorps.');

    expect(sections, hasLength(2));
    expect(sections[0].title, isEmpty);
    expect(sections[0].body, 'Préambule.');
    expect(sections[1].title, '1. Objet');
  });

  test('bundled texts parse into their sections', () {
    expect(LegalDefaults.terms.sections, hasLength(12));
    expect(LegalDefaults.privacy.sections, hasLength(10));
  });

  test('server text keeps the bundled title when it is empty', () {
    final remote = LegalDocument.fromJson('terms', {
      'title': '',
      'subtitle': 'Sous-titre saisi',
      'body': '## 1. Objet\nTexte modifié.',
      'updated_at': '2026-12-11T10:30:00+00:00',
    });
    final merged = remote.mergeOnto(LegalDefaults.terms);

    expect(merged.title, 'Conditions générales');
    expect(merged.subtitle, 'Sous-titre saisi');
    expect(merged.sections.single.body, 'Texte modifié.');
    expect(merged.updatedAt, isNotNull);
  });
}
