class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, List<String>> errors;
  final String? code;

  ApiException({
    required this.message,
    required this.statusCode,
    this.errors = const {},
    this.code,
  });

  String? firstErrorFor(String field) {
    final list = errors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  @override
  String toString() => message;
}