// Nassreddin — shared styling for the app's primary call-to-action buttons.
// It matches the "S'abonner" button on the subscription plans: the same
// deep-forest gradient, white label and soft shadow, so every main action
// reads as one consistent control.

import 'package:flutter/material.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

/// Button style used by every primary action (Se connecter, S'inscrire,
/// Enregistrer, Envoyer, Réessayer, ...).
///
/// Pass [padding], [shape], [minimumSize] or [textStyle] to match the button's
/// original geometry; colour and shadow always come from the shared gradient.
ButtonStyle primaryButtonStyle({
  Size? minimumSize,
  EdgeInsetsGeometry? padding,
  OutlinedBorder? shape,
  TextStyle? textStyle,
}) {
  return ButtonStyle(
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? AppColors.textMuted
          : Colors.white,
    ),
    overlayColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.10)),
    elevation: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled) ? 0 : 4,
    ),
    shadowColor: WidgetStatePropertyAll(
      AppColors.forest.withValues(alpha: 0.30),
    ),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    minimumSize: WidgetStatePropertyAll(
      minimumSize ?? const Size.fromHeight(52),
    ),
    padding: padding == null ? null : WidgetStatePropertyAll(padding),
    shape: shape == null ? null : WidgetStatePropertyAll(shape),
    textStyle: textStyle == null ? null : WidgetStatePropertyAll(textStyle),
    backgroundBuilder: (context, states, child) {
      if (states.contains(WidgetState.disabled)) {
        return ColoredBox(color: AppColors.border, child: child);
      }
      return DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.button),
        child: child,
      );
    },
  );
}

/// Circular variant for filled icon buttons (for example the chat send key).
ButtonStyle primaryIconButtonStyle() {
  return ButtonStyle(
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: const WidgetStatePropertyAll(Colors.white),
    overlayColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.16)),
    elevation: const WidgetStatePropertyAll(0),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    backgroundBuilder: (context, states, child) {
      if (states.contains(WidgetState.disabled)) {
        return ColoredBox(color: AppColors.border, child: child);
      }
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppGradients.button,
          shape: BoxShape.circle,
        ),
        child: child,
      );
    },
  );
}
