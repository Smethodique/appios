import 'dart:typed_data';

import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/domain/models/live_credits.dart';

class WorkshopMaterial {
  final int id;
  final String title;
  final String? mime;
  final String? url;

  const WorkshopMaterial({
    required this.id,
    required this.title,
    this.mime,
    this.url,
  });

  factory WorkshopMaterial.fromJson(Map<String, dynamic> json) {
    return WorkshopMaterial(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? appL10n.bkDocumentFallbackTitle,
      mime: json['mime']?.toString(),
      url: json['url']?.toString(),
    );
  }
}

class WorkshopItem {
  final int id;
  final String title;
  final String? description;
  final String? theme;
  final DateTime? scheduledAt;
  final int durationMinutes;
  final double price;
  final String status;
  final DateTime? doctorStartedAt;
  final String? doctorName;
  final bool enrolled;
  final bool purchased;
  final bool creditUsed;
  final bool canUseCredit;
  final bool accessible;
  final List<WorkshopMaterial> materials;

  const WorkshopItem({
    required this.id,
    required this.title,
    this.description,
    this.theme,
    this.scheduledAt,
    required this.durationMinutes,
    required this.price,
    required this.status,
    this.doctorStartedAt,
    this.doctorName,
    required this.enrolled,
    this.purchased = false,
    this.creditUsed = false,
    this.canUseCredit = false,
    this.accessible = false,
    required this.materials,
  });

  factory WorkshopItem.fromJson(Map<String, dynamic> json) {
    final enrolled = json['enrolled'] == true;
    final purchased =
        json['purchased'] == true || (enrolled && json['credit_used'] != true);
    final creditUsed = json['credit_used'] == true;
    final canUseCredit = json['can_use_credit'] == true;
    final accessible = json['accessible'] == true ||
        enrolled ||
        purchased ||
        creditUsed ||
        canUseCredit;

    return WorkshopItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? appL10n.bkWorkshopFallbackTitle,
      description: json['description']?.toString(),
      theme: json['theme']?.toString(),
      scheduledAt: DateTime.tryParse(json['scheduled_at']?.toString() ?? ''),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 60,
      price: (json['price_dh'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? 'scheduled',
      doctorStartedAt:
          DateTime.tryParse(json['doctor_started_at']?.toString() ?? ''),
      doctorName: json['doctor_name']?.toString(),
      enrolled: enrolled,
      purchased: purchased,
      creditUsed: creditUsed,
      canUseCredit: canUseCredit,
      accessible: accessible,
      materials: ((json['materials'] as List?) ?? [])
          .whereType<Map>()
          .map((m) => WorkshopMaterial.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }
}

class WorkshopCatalog {
  final List<WorkshopItem> workshops;
  final LiveCredits? credits;

  const WorkshopCatalog({required this.workshops, this.credits});
}

class WorkshopService {
  static Future<WorkshopCatalog> fetchCatalog() async {
    final data = await ApiService.get(ApiConfig.workshopsEndpoint);
    final items = (data is Map) ? (data['workshops'] as List?) ?? [] : [];
    final rawCredits = (data is Map) ? data['credits'] : null;
    return WorkshopCatalog(
      workshops: items
          .whereType<Map>()
          .map((e) => WorkshopItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      credits: rawCredits is Map
          ? LiveCredits.fromJson(Map<String, dynamic>.from(rawCredits))
          : null,
    );
  }

  static Future<List<WorkshopItem>> list() async {
    return (await fetchCatalog()).workshops;
  }

  static Future<String> purchase(int workshopId) async {
    final data = await ApiService.post(
      '${ApiConfig.workshopsEndpoint}/$workshopId/purchase',
      body: {'return_url': 'medcinapp://payment'},
    );
    final url = (data is Map) ? data['payment_url']?.toString() : null;
    if (url == null || url.isEmpty) {
      throw Exception(appL10n.bkPaymentLinkUnavailable);
    }
    return url;
  }

  static Future<String> join(int workshopId) async {
    final data = await ApiService.post(
      '${ApiConfig.workshopsEndpoint}/$workshopId/join',
      body: {},
    );
    final url = (data is Map) ? data['prebuilt_url']?.toString() : null;
    if (url == null || url.isEmpty) {
      throw Exception(appL10n.bkWorkshopLinkUnavailable);
    }
    return url;
  }

  static Future<Uint8List> material(int materialId) {
    return ApiService.downloadBytes(
      '${ApiConfig.workshopsEndpoint}/materials/$materialId',
    );
  }
}
