// Nassreddin — new file. Français / العربية switch, shown on the login screen
// and in Profil. Each language is written in its own script so a person who
// reads only one of them can still find it.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.compact = false});

  /// Smaller pill for the login screen corner.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ctrl = LocaleController.instance;
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Segment(
              label: 'Français',
              selected: !ctrl.isArabic,
              compact: compact,
              onTap: () => ctrl.setLocale(LocaleController.french),
            ),
            _Segment(
              label: 'العربية',
              selected: ctrl.isArabic,
              compact: compact,
              onTap: () => ctrl.setLocale(LocaleController.arabic),
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (selected) return;
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          constraints: BoxConstraints(minHeight: compact ? 34 : 40, minWidth: compact ? 70 : 88),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
          decoration: BoxDecoration(
            color: selected ? AppColors.sage : Colors.transparent,
            borderRadius: AppRadius.pillAll,
          ),
          child: Text(
            label,
            style: AppTypography.sans(
              compact ? 12.5 : 13.5,
              weight: FontWeight.w800,
              color: selected ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
