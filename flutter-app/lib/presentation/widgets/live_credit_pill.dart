import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/domain/models/live_credits.dart';

/// Premium counter shown at the top of the lives and workshops screens for
/// Family / Family Plus members: how many lives remain this month.
class LiveCreditPill extends StatelessWidget {
  final LiveCredits credits;
  final EdgeInsetsGeometry margin;

  const LiveCreditPill({
    super.key,
    required this.credits,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final exhausted = credits.exhausted;
    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: AppGradients.lead,
        borderRadius: AppRadius.lgAll,
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.amber,
            ),
            child: Icon(
              exhausted ? Icons.hourglass_bottom_rounded : Icons.bolt_rounded,
              color: AppColors.onAmber,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.bkLivesRemaining(credits.planLabel),
                  style: AppTypography.sans(
                    12,
                    weight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  exhausted
                      ? context.l10n.bkCounterExhausted
                      : context.l10n
                          .bkCreditsAvailable(credits.remaining, credits.quota),
                  style: AppTypography.display(
                    16,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  exhausted
                      ? context.l10n.bkCreditsExhaustedHint
                      : context.l10n.bkCreditsRuleHint,
                  style: AppTypography.sans(
                    11,
                    weight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.62),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: AppRadius.pillAll,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Text(
              '${credits.remaining}/${credits.quota}',
              style: AppTypography.display(
                15,
                color: AppColors.amber,
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
