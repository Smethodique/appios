// Nassreddin — new file. Empty state with a next step: icon bubble, title,
// one line of why it matters and an amber action (premium follow-up,
// 2026-11-28).

import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  /// Plus by default; pass an arrow when the action navigates instead of adding.
  final IconData actionIcon;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.add_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBubble(icon: icon, size: 60),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: AppTypography.display(17)),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: AppTypography.sans(13, color: AppColors.textSecondary, height: 1.5)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon, size: 18),
              label: Text(actionLabel!),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: AppColors.onAmber,
                textStyle: AppTypography.sans(13.5, weight: FontWeight.w800),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
