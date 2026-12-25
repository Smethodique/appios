// Nassreddin — new file. The forest header shared by the tab screens: the
// same dome the home screen uses, reduced to a title, an optional subtitle, an
// optional back button and round actions. One widget, so the five tabs cannot
// drift apart.

import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

class DomeHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  /// When null, show back automatically if navigator can pop.
  final bool? showBack;
  /// Custom destination for the back arrow (default: Navigator.maybePop).
  final VoidCallback? onBack;
  final List<Widget> actions;

  /// Optional row rendered inside the dome under the title (filters, status).
  final Widget? bottom;

  const DomeHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack,
    this.onBack,
    this.actions = const [],
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, topInset + 10, AppSpacing.gutter, 26),
      decoration: const BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      // Nassreddin — clip on the dome itself, not on the padded content box: the
      // inner ClipRRect rounded the content's own bottom-left corner and cut the
      // first letters of the subtitle ("Votre compte" showed as "tre compte").
      clipBehavior: Clip.antiAlias,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Nassreddin — no decorative circle: plain gradient on the owner's request.
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showBack ?? Navigator.of(context).canPop()) ...[
                    RoundHeaderButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: AppTypography.display(22,
                                color: Colors.white, height: 1.15)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(subtitle!,
                              style: AppTypography.sans(12.5,
                                  color: Colors.white.withValues(alpha: 0.76))),
                        ],
                      ],
                    ),
                  ),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    actions[i],
                  ],
                ],
              ),
              if (bottom != null) ...[
                const SizedBox(height: 14),
                bottom!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Round translucent button used inside the dome (bell, help, back, add).
class RoundHeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  /// Amber fill for the one primary action in a header (e.g. "add child").
  final bool primary;

  const RoundHeaderButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badge = 0,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Badge.count(
        count: badge,
        isLabelVisible: badge > 0,
        backgroundColor: AppColors.amber,
        textColor: AppColors.onAmber,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: primary ? AppGradients.amber : null,
            color: primary ? null : Colors.white.withValues(alpha: 0.14),
          ),
          child: Icon(icon,
              color: primary ? AppColors.onAmber : Colors.white, size: 20),
        ),
      ),
    );
  }
}
