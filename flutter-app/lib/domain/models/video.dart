import 'package:medcin_app/core/i18n/l10n_ext.dart';

class Video {
  final int id;
  final String title;
  final String? description;
  final String? category;
  final String? ageRange;
  final String visibility;
  final int? size;
  final String? thumbnail;
  final String? thumbnailUrl;

  /// Nassreddin — the backend sends its own brown logo as a default thumbnail;
  /// treat that as "no image" so the forest poster shows instead.
  String? get posterUrl {
    final u = thumbnailUrl;
    if (u == null || u.isEmpty) return null;
    final file = u.split('?').first.split('/').last.toLowerCase();
    return file.contains('logo') ? null : u;
  }
  final String? videoUrl;
  final bool locked;

  Video({
    required this.id,
    required this.title,
    this.description,
    this.category,
    this.ageRange,
    required this.visibility,
    this.size,
    this.thumbnail,
    this.thumbnailUrl,
    this.videoUrl,
    this.locked = false,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      category: json['category'],
      ageRange: json['age_range'],
      visibility: json['visibility'] ?? 'public',
      size: json['size'],
      thumbnail: json['thumbnail'],
      thumbnailUrl: json['thumbnail_url'],
      videoUrl: json['video_url'],
      locked: json['locked'] ?? false,
    );
  }

  String get sizeDisplay =>
      size != null
          ? appL10n.cntSizeMb((size! / 1048576).toStringAsFixed(1))
          : '-';

  bool get isFree => visibility == 'public';
  bool get isPremium => visibility == 'family' || visibility == 'family_plus';
}
