import 'package:medcin_app/domain/models/video.dart';

const Map<String, String> _searchDiacritics = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'á': 'a',
  'ã': 'a',
  'å': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'œ': 'oe',
  'æ': 'ae',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ú': 'u',
  'ÿ': 'y',
  // Arabic: hamza forms, taa marbuta and alif maqsura match their plain letter.
  'أ': 'ا',
  'إ': 'ا',
  'آ': 'ا',
  'ة': 'ه',
  'ى': 'ي',
  'ـ': '',
};

/// Lowercases, removes French accents and punctuation so "fièvre" matches
/// "fievre" and "0-3 ans" matches "0 3".
String normalizeVideoSearch(String input) {
  final buffer = StringBuffer();
  for (final char in input.toLowerCase().split('')) {
    buffer.write(_searchDiacritics[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'[^a-z0-9\u0621-\u064A\u0660-\u0669]+'), ' ').trim();
}

/// Searches videos by title, description, category and age range.
///
/// Every word of the query must match somewhere (AND semantics). Results are
/// ranked: exact/title starts first, then title words, category, age and
/// description. Ties keep the server order.
List<Video> searchVideos(List<Video> videos, String query) {
  final normalizedQuery = normalizeVideoSearch(query);
  if (normalizedQuery.isEmpty) return List<Video>.of(videos);

  final tokens = normalizedQuery
      .split(' ')
      .where((token) => token.isNotEmpty)
      .toList(growable: false);

  final ranked = <_RankedVideo>[];
  for (var index = 0; index < videos.length; index++) {
    final video = videos[index];
    final title = normalizeVideoSearch(video.title);
    final category = normalizeVideoSearch(video.category ?? '');
    final ageRange = normalizeVideoSearch(video.ageRange ?? '');
    final description = normalizeVideoSearch(video.description ?? '');
    final haystack = '$title $category $ageRange $description';

    if (!tokens.every(haystack.contains)) continue;

    var score = 0;
    if (title == normalizedQuery) score += 120;
    if (title.startsWith(normalizedQuery)) score += 60;
    final titleWords = title.split(' ').where((word) => word.isNotEmpty);
    for (final token in tokens) {
      if (title.contains(token)) score += 30;
      if (titleWords.any((word) => word.startsWith(token))) score += 12;
      if (category.contains(token)) score += 16;
      if (ageRange.contains(token)) score += 10;
      if (description.contains(token)) score += 6;
    }

    ranked.add(_RankedVideo(video, index, score));
  }

  ranked.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : a.index.compareTo(b.index);
  });
  return ranked.map((entry) => entry.video).toList(growable: false);
}

class _RankedVideo {
  final Video video;
  final int index;
  final int score;

  const _RankedVideo(this.video, this.index, this.score);
}
