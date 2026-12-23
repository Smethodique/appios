import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/medical_history.dart';

void main() {
  test('Child keeps family antecedents split by Maman and Papa', () {
    final child = Child.fromJson({
      'id': 7,
      'first_name': 'Nour',
      'last_name': 'Alaoui',
      'parent_antecedents': {
        'maman': ['Diabète'],
        'papa': ['Hypertension (tension)', 'Aucune'],
      },
    });

    expect(child.antecedentsFor('maman'), ['Diabète']);
    expect(child.antecedentsFor('papa'), ['Hypertension (tension)']);
  });

  test('Child accepts a comma separated legacy value', () {
    final child = Child.fromJson({
      'id': 8,
      'first_name': 'Yassine',
      'last_name': 'Alaoui',
      'parent_antecedents': 'Diabète, Asthme',
    });

    expect(child.antecedentsFor('maman'), ['Diabète', 'Asthme']);
    expect(child.antecedentsFor('papa'), isEmpty);
  });

  test('Child assigns a legacy list to the declared parent link', () {
    final child = Child.fromJson({
      'id': 8,
      'first_name': 'Yassine',
      'last_name': 'Alaoui',
      'relationship': 'papa',
      'parent_antecedents': ['Asthme'],
    });

    expect(child.antecedentsFor('maman'), isEmpty);
    expect(child.antecedentsFor('papa'), ['Asthme']);
  });

  test('MedicalHistory exposes the child and its family history', () {
    final history = MedicalHistory.fromJson({
      'child': {
        'id': 9,
        'first_name': 'Salma',
        'last_name': 'Alaoui',
        'parent_antecedents': {
          'maman': ['Aucune'],
          'papa': ['Asthme'],
        },
      },
      'antecedents': [],
    });

    expect(history.child?.antecedentsFor('maman'), ['Aucune']);
    expect(history.child?.antecedentsFor('papa'), ['Asthme']);
  });
}
