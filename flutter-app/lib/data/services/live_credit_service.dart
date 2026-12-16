import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/domain/models/live_credits.dart';

class LiveCreditService {
  /// Returns the monthly live credit counter, or null when the endpoint is
  /// unreachable (the screens keep working without the badge).
  static Future<LiveCredits?> fetch() async {
    try {
      final data = await ApiService.get('/live-credits');
      final raw = (data is Map) ? data['credits'] : null;
      if (raw is Map) {
        return LiveCredits.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (_) {
      // Optional badge: ignore network errors.
    }
    return null;
  }
}
