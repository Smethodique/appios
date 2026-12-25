// Nassreddin — new file. The one card shape of the redesign: a white row with
// radius 22, a gradient icon bubble, a Fredoka title and a muted subtitle.
// Used by the Enfant, Messages, Profil and Notifications tabs so every list in
// the app reads the same way as the home screen's content tiles.

import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/pressable.dart';

/// Rounded-square icon container, filled with a palette gradient.
class IconBubble extends StatelessWidget {
  final IconData icon;
  final Gradient gradient;
  final Color iconColor;
  final double size;

  const IconBubble({
    super.key,
    required this.icon,
    this.gradient = AppGradients.sage,
    this.iconColor = Colors.white,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(size * 0.34)),
      child: Icon(icon, color: iconColor, size: size * 0.5),
    );
  }
}

/// White card row: leading bubble/avatar, title, subtitle, optional trailing.
class BubbleTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Soft sage wash for "unread" / highlighted rows.
  final bool highlighted;

  /// Extra content under the subtitle (chips, warnings).
  final Widget? below;

  const BubbleTile({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.highlighted = false,
    this.below,
  });

  @override
  Widget build(BuildContext context) {
    // Nassreddin — press feedback only when the tile is tappable.
    return Pressable(
      enabled: onTap != null,
      child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: highlighted ? null : AppGradients.tile,
            color: highlighted ? AppColors.sageTint : null,
            borderRadius: AppRadius.lgAll,
            boxShadow: highlighted ? null : AppShadows.card,
          ),
          child: Row(
            crossAxisAlignment: below == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.display(15), maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sans(11.5, color: AppColors.textMuted, height: 1.35)),
                    ],
                    if (below != null) ...[const SizedBox(height: 7), below!],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// Small rounded status pill (À jour / En attente / Actif …).
class StatusPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const StatusPill(this.label, {super.key, required this.background, required this.foreground});

  const StatusPill.ok(this.label, {super.key})
      : background = AppColors.successTint,
        foreground = AppColors.success;

  const StatusPill.warn(this.label, {super.key})
      : background = AppColors.warningTint,
        foreground = AppColors.warning;

  const StatusPill.amber(this.label, {super.key})
      : background = AppColors.amber,
        foreground = AppColors.onAmber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: AppRadius.pillAll),
      child: Text(label, style: AppTypography.sans(10.5, weight: FontWeight.w800, color: foreground)),
    );
  }
}

/// Circular initials avatar on a palette gradient.
class InitialsAvatar extends StatelessWidget {
  final String text;
  final Gradient gradient;
  final Color color;
  final double size;

  const InitialsAvatar(
    this.text, {
    super.key,
    this.gradient = AppGradients.sage,
    this.color = Colors.white,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(size * 0.34)),
      child: Text(text, style: AppTypography.display(size * 0.42, color: color)),
    );
  }
}
