import 'package:medcin_app/core/i18n/l10n_ext.dart';

class Vaccination {
  final int id;
  final int childId;
  final String vaccineName;
  final String? scheduledDate;
  final String? administeredDate;
  final String status;
  final int? administeredBy;

  Vaccination({
    required this.id,
    required this.childId,
    required this.vaccineName,
    this.scheduledDate,
    this.administeredDate,
    required this.status,
    this.administeredBy,
  });

  factory Vaccination.fromJson(Map<String, dynamic> json) {
    return Vaccination(
      id: json['id'] ?? 0,
      childId: json['child_id'] ?? 0,
      vaccineName: json['vaccine_name'] ?? '',
      scheduledDate: json['scheduled_date'],
      administeredDate: json['administered_date'],
      status: json['status'] ?? 'scheduled',
      administeredBy: (json['administered_by'] as num?)?.toInt(),
    );
  }

  bool get isScheduled => status == 'scheduled';
  bool get isAdministered => status == 'administered';
  bool get isMissed => status == 'missed';

  DateTime? get scheduledDateTime {
    final s = scheduledDate;
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  DateTime? get administeredDateTime {
    final s = administeredDate;
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  String get statusLabel {
    switch (status) {
      case 'administered':
        return appL10n.kidVaxAdministered;
      case 'missed':
        return appL10n.kidVaxMissed;
      default:
        return appL10n.kidVaxScheduled;
    }
  }
}

class VaccineScheduleItem {
  final String vaccine;
  final String dose;
  final String age;
  final int month;
  final String? dueDate;
  final String status;

  const VaccineScheduleItem({
    required this.vaccine,
    required this.dose,
    required this.age,
    required this.month,
    this.dueDate,
    required this.status,
  });

  factory VaccineScheduleItem.fromJson(Map<String, dynamic> json) {
    return VaccineScheduleItem(
      vaccine: json['vaccine'] ?? '',
      dose: json['dose'] ?? '',
      age: json['age'] ?? '',
      month: (json['month'] as num?)?.toInt() ?? 0,
      dueDate: json['due_date'],
      status: json['status'] ?? 'upcoming',
    );
  }

  bool get isDone => status == 'done';
  bool get isOverdue => status == 'overdue';
  bool get isDue => status == 'due';
  bool get isUpcoming => status == 'upcoming';

  DateTime? get dueDateTime {
    final d = dueDate;
    if (d == null || d.isEmpty) return null;
    return DateTime.tryParse(d);
  }

  String get statusLabel {
    final l10n = appL10n;
    if (status == 'done') return l10n.kidScheduleDone;
    if (status == 'overdue') return l10n.kidScheduleOverdue;
    if (status == 'due') return l10n.kidScheduleDue;
    return month <= 0 ? l10n.kidScheduleAtBirth : l10n.kidScheduleInMonths(month);
  }
}

/// Keeps only the vaccines relevant to the child's current age: those already
/// given, due now, or overdue. Far-future schedule items (upcoming for an
/// older age) are hidden.
List<VaccineScheduleItem> ageCompatibleSchedule(
    List<VaccineScheduleItem> schedule) {
  return schedule
      .where((s) => s.isDone || s.isDue || s.isOverdue)
      .toList();
}

/// Vaccines split into the three lists shown on the vaccinations screen.
class VaccineScheduleBuckets {
  /// "À faire ce mois-ci": not given yet, due in the current calendar month.
  final List<VaccineScheduleItem> dueThisMonth;

  /// "En retard": not given yet and past due (or flagged overdue by backend).
  final List<VaccineScheduleItem> overdue;

  /// "Déjà administrés".
  final List<VaccineScheduleItem> done;

  const VaccineScheduleBuckets({
    required this.dueThisMonth,
    required this.overdue,
    required this.done,
  });

  bool get isEmpty => dueThisMonth.isEmpty && overdue.isEmpty && done.isEmpty;
}

/// Splits the schedule into:
/// - done vaccines;
/// - vaccines to do **this month only**: a not-given vaccine whose due date
///   is in the current calendar month (even if the backend still labels it
///   upcoming before the exact day), and never beyond its due month;
/// - vaccines overdue because their due month is already past.
VaccineScheduleBuckets groupVaccineSchedule(
  List<VaccineScheduleItem> schedule, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final dueThisMonth = <VaccineScheduleItem>[];
  final overdue = <VaccineScheduleItem>[];
  final done = <VaccineScheduleItem>[];

  for (final s in schedule) {
    if (s.isDone) {
      done.add(s);
      continue;
    }
    if (s.isOverdue) {
      overdue.add(s);
      continue;
    }

    final due = s.dueDateTime;
    if (due != null) {
      final sameMonth = due.year == today.year && due.month == today.month;
      final beforeMonth = due.year < today.year ||
          (due.year == today.year && due.month < today.month);
      if (sameMonth) {
        if (s.isDue || s.isUpcoming) dueThisMonth.add(s);
      } else if (beforeMonth) {
        if (s.isDue) overdue.add(s);
      }
      // A due date in a future month is not part of this month's list.
    } else if (s.isDue) {
      dueThisMonth.add(s);
    }
  }

  return VaccineScheduleBuckets(
    dueThisMonth: dueThisMonth,
    overdue: overdue,
    done: done,
  );
}

/// Canonical record name stored for a schedule item toggled from the mobile
/// app. The backend matches this exact "Vaccin · Dose" string first, so any
/// dose can be marked done independently of the others.
String vaccinationScheduleRecordName(VaccineScheduleItem item) =>
    '${item.vaccine} · ${item.dose}';

String _normalizeVaccineText(String value) => value.toLowerCase().trim();

const Map<String, List<String>> _vaccineGroups = {
  'bcg': ['bcg'],
  'hep': ['hépatite'],
  'dtchib': ['dtchib'],
  'vpo': ['vpo', 'oral'],
  'vpi': ['vpi', 'injectable'],
  'pneumo': ['pneumo'],
  'rota': ['rota'],
  'ror': ['ror', 'rougeole'],
  'dtpolio': ['dt polio', 't polio'],
};

/// Vaccine family used by the backend to map legacy records (plain name)
/// to the schedule.
String? vaccineGroup(String name) {
  final lower = _normalizeVaccineText(name);
  for (final entry in _vaccineGroups.entries) {
    for (final key in entry.value) {
      if (lower.contains(key)) return entry.key;
    }
  }
  return null;
}

bool vaccinationMatchesScheduleItem(VaccineScheduleItem item, Vaccination v) {
  final canonical = _normalizeVaccineText(vaccinationScheduleRecordName(item));
  if (_normalizeVaccineText(v.vaccineName) == canonical) return true;
  final group = vaccineGroup(item.vaccine);
  if (group == null) {
    return _normalizeVaccineText(v.vaccineName) ==
        _normalizeVaccineText(item.vaccine);
  }
  return vaccineGroup(v.vaccineName) == group;
}

/// Finds the vaccination record matching a schedule item, preferring the
/// exact "Vaccin · Dose" record. `administered` optionally filters by status.
Vaccination? findVaccinationForScheduleItem(
  VaccineScheduleItem item,
  List<Vaccination> vaccinations, {
  bool? administered,
}) {
  final canonical = _normalizeVaccineText(vaccinationScheduleRecordName(item));
  final exact = vaccinations
      .where((v) =>
          _normalizeVaccineText(v.vaccineName) == canonical &&
          (administered == null || v.isAdministered == administered))
      .toList();
  if (exact.isNotEmpty) return exact.last;

  final candidates = vaccinations
      .where((v) =>
          (administered == null || v.isAdministered == administered) &&
          vaccinationMatchesScheduleItem(item, v))
      .toList();
  return candidates.isEmpty ? null : candidates.last;
}