/// Small parser for the single "Nom complet" field.
///
/// Parents type their first name and last name in one box. A complete name
/// therefore needs at least two words separated by a space; extra spaces are
/// collapsed before the name is sent to the server.
class FullName {
  const FullName._();

  /// The words of [raw], ignoring leading, trailing and repeated spaces.
  static List<String> parts(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const <String>[];
    return trimmed
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
  }

  /// True when the parent typed at least a first name and a last name.
  static bool isComplete(String raw) => parts(raw).length >= 2;

  /// Keeps every letter as typed, but removes the extra spaces.
  static String normalize(String raw) => parts(raw).join(' ');
}
