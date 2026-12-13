import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/medical_history.dart';

void main() {
  test('Child keeps the parent antecedents list', () {
    final child = Child.fromJson({
      'id': 7,
      'first_name': 'Nour',
      'last_name': 'Alaoui',
      'parent_antecedents': ['Hypertension (tension)', 'Aucune'],
    });

    expect(child.parentAntecedents, ['Hypertension (tension)', 'Aucune']);
  });

  test('Child accepts a comma separated legacy value', () {
    final child = Child.fromJson({
      'id': 8,
      'first_name': 'Yassine',
      'last_name': 'Alaoui',
      'parent_antecedents': 'Diabète, Asthme',
    });

    expect(child.parentAntecedents, ['Diabète', 'Asthme']);
  });

  test('MedicalHistory exposes the child and its family history', () {
    final history = MedicalHistory.fromJson({
      'child': {
        'id': 9,
        'first_name': 'Salma',
        'last_name': 'Alaoui',
        'parent_antecedents': ['Aucune'],
      },
      'antecedents': [],
    });

    expect(history.child?.parentAntecedents, ['Aucune']);
  });
}
