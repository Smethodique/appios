import 'package:medcin_app/core/i18n/l10n_ext.dart';

class Appointment {
  final int id;
  final int childId;
  final String childName;
  final String? parentName;
  final String type;

  /// Where the consultation happens: `online` (video) or `cabinet`.
  final String mode;

  /// Price billed for this appointment, in dirhams (400 at the cabinet,
  /// 500 online unless the server says otherwise).
  final int priceDh;
  final String? reason;
  final String? notes;
  final DateTime? scheduledAt;
  final int duration;
  final String status;

  Appointment({
    required this.id,
    required this.childId,
    required this.childName,
    this.parentName,
    required this.type,
    this.mode = 'online',
    this.priceDh = 500,
    this.reason,
    this.notes,
    this.scheduledAt,
    required this.duration,
    required this.status,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final raw = json['scheduled_at_raw'];
    final mode = (json['mode'] ?? 'online').toString();
    return Appointment(
      id: json['id'] ?? 0,
      childId: json['child_id'] ?? 0,
      childName: (json['child_name'] ?? '').toString().trim(),
      parentName: json['parent_name'],
      type: json['type'] ?? 'consultation',
      mode: mode,
      priceDh: (json['price_dh'] as num?)?.toInt() ??
          (mode == 'cabinet' ? 400 : 500),
      reason: json['reason'],
      notes: json['notes'],
      scheduledAt:
          raw is String && raw.isNotEmpty ? DateTime.tryParse(raw) : null,
      duration: json['duration'] ?? 30,
      status: json['status'] ?? 'pending',
    );
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';

  /// True when the parent booked an in-person consultation (400 DH).
  bool get isCabinet => mode == 'cabinet';

  String get modeLabel =>
      isCabinet ? appL10n.bkModeCabinet : appL10n.bkModeOnline;

  String get displayType => localizedType(type);

  /// Translates the stored appointment type into the app's selected
  /// language. The Arabic values are the canonical keys sent to the API;
  /// legacy code keys stay supported for older appointments.
  static String localizedType(String type) {
    switch (type.trim()) {
      case 'vaccin':
        return appL10n.bkTypeVaccine;
      case 'mesure':
        return appL10n.bkTypeMeasure;
      case 'coaching':
        return appL10n.bkTypeCoaching;
      case 'autre':
        return appL10n.bkTypeOther;
      case 'consultation':
        return appL10n.bkTypeConsultation;
      case 'استقبال المولود والاعتناء به':
        return appL10n.bkTypeNewborn;
      case 'المساعدة على الرضاعة الطبيعية':
        return appL10n.bkTypeBreastfeeding;
      case 'القبض والنقوة اللارادية':
      case 'القبض والنقوة اللاإرادية':
        return appL10n.bkTypeConstipation;
      case 'تأخر النمو':
        return appL10n.bkTypeGrowthDelay;
      case 'التبول اللارادي':
      case 'التبول اللاإرادي':
        return appL10n.bkTypeEnuresis;
      case 'تأخر الكلام':
        return appL10n.bkTypeSpeechDelay;
      case 'التنوع الغذائي':
        return appL10n.bkTypeFoodDiversity;
      case 'طيف التوحد':
        return appL10n.bkTypeAutism;
      case 'فقدان الشهية والتغذية':
        return appL10n.bkTypeAppetite;
      case 'جلسات استماع للأمهات المرهقات':
        return appL10n.bkTypeMothersGroup;
      default:
        return type;
    }
  }
}
