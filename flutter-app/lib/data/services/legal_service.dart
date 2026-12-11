import 'dart:convert';

import 'package:medcin_app/core/network/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One block of a legal text: a `## Title` line and the paragraph under it.
class LegalSection {
  final String title;
  final String body;

  const LegalSection(this.title, this.body);
}

/// A legal document as the app displays it.
class LegalDocument {
  final String slug;
  final String title;
  final String subtitle;
  final String body;
  final DateTime? updatedAt;

  const LegalDocument({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.body,
    this.updatedAt,
  });

  factory LegalDocument.fromJson(String slug, Map<dynamic, dynamic> json) {
    final raw = json['updated_at'];
    return LegalDocument(
      slug: slug,
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      updatedAt: raw is String ? DateTime.tryParse(raw) : null,
    );
  }

  /// The text edited by the doctor, or a fallback when the server is offline.
  LegalDocument mergeOnto(LegalDocument fallback) {
    return LegalDocument(
      slug: slug,
      title: title.trim().isEmpty ? fallback.title : title,
      subtitle: subtitle.trim().isEmpty ? fallback.subtitle : subtitle,
      body: body.trim().isEmpty ? fallback.body : body,
      updatedAt: updatedAt,
    );
  }

  List<LegalSection> get sections => LegalService.parseSections(body);
}

/// Fetches the legal texts published from the doctor's dashboard.
///
/// The last downloaded copy is cached, so a parent who opens the page offline
/// still reads the same text instead of an empty screen.
class LegalService {
  static const String _cachePrefix = 'legal_doc_v2_';

  static Future<LegalDocument?> load(String slug) async {
    final prefs = await SharedPreferences.getInstance();
    LegalDocument? cached;
    final raw = prefs.getString('$_cachePrefix$slug');
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw);
        if (map is Map) cached = LegalDocument.fromJson(slug, map);
      } catch (_) {
        // Corrupted cache: ignore it, the server copy wins anyway.
      }
    }

    try {
      final response = await ApiService.get('/legal/$slug');
      final data = response is Map ? response['data'] : null;
      if (data is Map) {
        final doc = LegalDocument.fromJson(slug, data);
        if (doc.body.trim().isNotEmpty) {
          await prefs.setString(
            '$_cachePrefix$slug',
            jsonEncode({
              'title': doc.title,
              'subtitle': doc.subtitle,
              'body': doc.body,
              'updated_at': doc.updatedAt?.toIso8601String(),
            }),
          );
          return doc;
        }
      }
    } catch (_) {
      // Offline or server error: use the cached or bundled text.
    }

    return cached;
  }

  /// Splits `## Title` blocks into sections. Lines before the first heading
  /// are kept as one untitled section so nothing is lost.
  static List<LegalSection> parseSections(String body) {
    final sections = <LegalSection>[];
    final buffer = <String>[];
    String? title;

    void flush() {
      final text = buffer.join('\n').trim();
      if (text.isNotEmpty) {
        sections.add(LegalSection(title ?? '', text));
      }
      buffer.clear();
    }

    for (final line in body.replaceAll('\r\n', '\n').split('\n')) {
      if (line.startsWith('## ')) {
        flush();
        title = line.substring(3).trim();
      } else {
        buffer.add(line);
      }
    }
    flush();

    return sections;
  }
}
