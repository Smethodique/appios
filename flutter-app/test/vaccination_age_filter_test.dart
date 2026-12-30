import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/domain/models/vaccination.dart';

void main() {
  test('ageCompatibleSchedule hides future items and keeps current ones', () {
    const items = [
      VaccineScheduleItem(
        vaccine: 'BCG',
        dose: 'Unique',
        age: 'Naissance',
        month: 0,
        status: 'done',
      ),
      VaccineScheduleItem(
        vaccine: 'DTCHib',
        dose: '1ère dose',
        age: '2 mois',
        month: 2,
        status: 'due',
      ),
      VaccineScheduleItem(
        vaccine: 'ROR',
        dose: '1ère dose',
        age: '12 mois',
        month: 12,
        status: 'overdue',
      ),
      VaccineScheduleItem(
        vaccine: 'DT Polio',
        dose: 'Rappel',
        age: '5-6 ans',
        month: 66,
        status: 'upcoming',
      ),
      VaccineScheduleItem(
        vaccine: 'dT Polio',
        dose: 'Rappel',
        age: '11-12 ans',
        month: 138,
        status: 'upcoming',
      ),
    ];

    final visible = ageCompatibleSchedule(items);

    expect(visible.map((e) => e.vaccine), ['BCG', 'DTCHib', 'ROR']);
    expect(visible.any((e) => e.isUpcoming), isFalse);
  });

  test('ageCompatibleSchedule returns empty when everything is upcoming', () {
    const items = [
      VaccineScheduleItem(
        vaccine: 'dT Polio',
        dose: 'Rappel',
        age: '11-12 ans',
        month: 138,
        status: 'upcoming',
      ),
    ];

    expect(ageCompatibleSchedule(items), isEmpty);
  });

  test('groupVaccineSchedule keeps only this month in dueThisMonth', () {
    final items = [
      const VaccineScheduleItem(
        vaccine: 'BCG',
        dose: 'Unique',
        age: 'Naissance',
        month: 0,
        dueDate: '2025-09-18',
        status: 'done',
      ),
      const VaccineScheduleItem(
        vaccine: 'DTCHib',
        dose: '2ème dose',
        age: '4 mois',
        month: 4,
        dueDate: '2026-12-10',
        status: 'due',
      ),
      const VaccineScheduleItem(
        vaccine: 'Pneumocoque',
        dose: '1ère dose',
        age: '2 mois',
        month: 2,
        dueDate: '2026-11-10',
        status: 'due',
      ),
      const VaccineScheduleItem(
        vaccine: 'ROR',
        dose: '1ère dose',
        age: '12 mois',
        month: 12,
        dueDate: '2026-10-10',
        status: 'overdue',
      ),
      const VaccineScheduleItem(
        vaccine: 'VPI',
        dose: '1ère dose',
        age: '2 mois',
        month: 2,
        dueDate: '2026-12-25',
        status: 'upcoming',
      ),
      const VaccineScheduleItem(
        vaccine: 'DT Polio',
        dose: 'Rappel',
        age: '5-6 ans',
        month: 66,
        dueDate: '2031-06-10',
        status: 'upcoming',
      ),
    ];

    final buckets = groupVaccineSchedule(items, now: DateTime(2026, 12, 30));

    expect(buckets.dueThisMonth.map((e) => e.vaccine), ['DTCHib', 'VPI']);
    expect(buckets.overdue.map((e) => e.vaccine),
        ['Pneumocoque', 'ROR']);
    expect(buckets.done.map((e) => e.vaccine), ['BCG']);
    expect(buckets.isEmpty, isFalse);
  });

  test('groupVaccineSchedule marks a due item from a past month overdue',
      () {
    const item = VaccineScheduleItem(
      vaccine: 'DTCHib',
      dose: '1ère dose',
      age: '2 mois',
      month: 2,
      dueDate: '2026-11-20',
      status: 'due',
    );

    final buckets =
        groupVaccineSchedule([item], now: DateTime(2026, 12, 1));

    expect(buckets.dueThisMonth, isEmpty);
    expect(buckets.overdue, [item]);
  });
}
