import 'package:medcin_app/core/i18n/l10n_ext.dart';

class LiveCredits {
  final String plan;
  final int quota;
  final int used;
  final int remaining;
  final DateTime? resetsAt;

  const LiveCredits({
    required this.plan,
    required this.quota,
    required this.used,
    required this.remaining,
    this.resetsAt,
  });

  factory LiveCredits.fromJson(Map<String, dynamic> json) {
    final quota = (json['quota'] as num?)?.toInt() ?? 0;
    final used = (json['used'] as num?)?.toInt() ?? 0;
    final fallback = quota - used;
    final remaining =
        (json['remaining'] as num?)?.toInt() ?? (fallback < 0 ? 0 : fallback);

    return LiveCredits(
      plan: json['plan']?.toString() ?? 'free',
      quota: quota < 0 ? 0 : quota,
      used: used < 0 ? 0 : used,
      remaining: remaining < 0 ? 0 : remaining,
      resetsAt: DateTime.tryParse(json['resets_at']?.toString() ?? ''),
    );
  }

  /// Family and Family Plus are the only plans with a monthly live counter.
  bool get isPaid => plan == 'family' || plan == 'family_plus';

  bool get exhausted => isPaid && remaining <= 0;

  String get planLabel {
    switch (plan) {
      case 'family_plus':
        return 'Family Plus';
      case 'family':
        return 'Family';
      default:
        return appL10n.bkPlanFree;
    }
  }
}
