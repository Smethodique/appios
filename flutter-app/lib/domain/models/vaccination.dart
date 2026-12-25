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

  String get statusLabel {
    final l10n = appL10n;
    if (status == 'done') return l10n.kidScheduleDone;
    if (status == 'overdue') return l10n.kidScheduleOverdue;
    if (status == 'due') return l10n.kidScheduleDue;
    return month <= 0 ? l10n.kidScheduleAtBirth : l10n.kidScheduleInMonths(month);
  }
}