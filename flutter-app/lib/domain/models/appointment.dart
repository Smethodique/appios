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

  String get modeLabel => isCabinet ? 'Au cabinet' : 'En ligne';

  String get displayType {
    switch (type) {
      case 'vaccin':
        return 'Vaccin';
      case 'mesure':
        return 'Mesure';
      case 'coaching':
        return 'Coaching';
      case 'autre':
        return 'Autre';
      case 'consultation':
        return 'Consultation';
      default:
        return type;
    }
  }
}
