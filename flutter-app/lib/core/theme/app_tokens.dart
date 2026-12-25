// Nassreddin — new file. Design tokens for the DrImane redesign (November 2026).
// Single source of truth for colour, spacing, radius and shadow. Screens read
// from here instead of writing `Color(0x...)` inline, so a palette change is a
// one-file change. `app_theme.dart` assembles these into ThemeData.

import 'package:flutter/material.dart';

/// Colour roles. Named by purpose, never by appearance.
///
/// Nassreddin — December 2026 palette (owner's reference image): teal
/// identity, navy ink, pale blue tints, orange as the single "tap me" colour.
/// The token NAMES are kept from the first palette so the ~700 references and
/// the developer's ongoing work keep compiling; only the values changed:
///   forest* = navy (ink, headings, dark surfaces)
///   sage*   = teal (header, nav bar, buttons, icons)
///   tan*    = steel blue (secondary accent)
///   amber*  = orange (call to action, active tab), white ink: see [onAmber].
abstract final class AppColors {
  // ---------------------------------------------------------------- canvas
  /// Scaffold background.
  static const Color canvas = Color(0xFFEEF6F8);

  /// Cards, sheets, dialogs, app bars.
  static const Color surface = Color(0xFFFFFFFF);

  /// Recessed fills: text fields, inert chips, table stripes.
  static const Color recess = Color(0xFFE1EFF2);

  /// Hairline dividers and outlines.
  static const Color border = Color(0xFFC6DFE4);

  // ---------------------------------------------------------------- forest
  /// The identity green. Header dome, navigation bar, headings, text ink.
  static const Color forest = Color(0xFF104658);

  /// Lighter forest, top of the header gradient.
  static const Color forestLight = Color(0xFF1A5A6E);

  /// Darkest forest, bottom of the navigation bar gradient.
  static const Color forestDeep = Color(0xFF0B3443);

  // ---------------------------------------------------------------- sage
  /// Buttons and icon fills. White on sage is 3.3:1 — fine for icons and for
  /// bold button labels, never for body text (use [sageText] for text).
  static const Color sage = Color(0xFF0093A0);
  static const Color sageLight = Color(0xFF3FB1BC);
  static const Color sageDeep = Color(0xFF007A86);
  static const Color sageTint = Color(0xFFD9EFF2);

  /// Sage as text, darkened so it reads on the canvas (5.6:1).
  static const Color sageText = Color(0xFF00717C);

  // ---------------------------------------------------------------- tan
  static const Color tan = Color(0xFF5E9BB0);
  static const Color tanLight = Color(0xFF8DBDCC);
  static const Color tanDeep = Color(0xFF3F7F96);
  static const Color tanTint = Color(0xFFE0EEF3);

  /// Tan as text (prices, emphasis) — darkened to pass on the canvas.
  static const Color tanText = Color(0xFF2D6478);

  // ---------------------------------------------------------------- amber
  /// The action highlight: Rendez-vous disc, active tab disc, play buttons,
  /// calendar selection. Always carries [forest] ink on top (7.3:1).
  static const Color amber = Color(0xFFFF3F00);
  static const Color amberLight = Color(0xFFFF6B3D);
  static const Color amberDeep = Color(0xFFE63900);
  static const Color amberTint = Color(0xFFFFE6DC);

  /// Amber as text on light surfaces.
  static const Color amberText = Color(0xFFB23000);

  /// Ink on top of [amber]. Orange takes white, as in the brand reference
  /// (the old yellow amber took [forest] ink).
  static const Color onAmber = Color(0xFFFFFFFF);

  // ---------------------------------------------------------------- text
  static const Color textPrimary = forest;
  static const Color textSecondary = Color(0xFF3A5F6E);
  static const Color textMuted = Color(0xFF567884);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ---------------------------------------------------------------- status
  static const Color success = Color(0xFF3E6B4B);
  static const Color successTint = Color(0xFFDCEBDF);
  static const Color warning = Color(0xFF8A5E10);
  static const Color warningTint = Color(0xFFF7EBCD);
  static const Color danger = Color(0xFFA8321F);
  static const Color dangerTint = Color(0xFFF7DAD4);

  // ---------------------------------------------------------------- decorative glows
  // Const so they can live inside const RadialGradients (login / splash orbs).
  static const Color glowSage = Color(0x4D3FB1BC);
  static const Color glowSageSoft = Color(0x333FB1BC);
  static const Color glowAmber = Color(0x40FF6B3D);
  static const Color glowAmberSoft = Color(0x33FF6B3D);

  // ---------------------------------------------------------------- doctor side
  // Nassreddin — the doctor screens keep their dark stage; untouched by the
  // redesign. These two exist so the dark theme has named values.
  static const Color stage = Color(0xFF0A0F1D);
  static const Color stageRaised = Color(0xFF0F172A);
}

/// Two-stop gradients used for discs, bubbles and the header.
abstract final class AppGradients {
  static const LinearGradient header = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    // Nassreddin — teal header (December 2026 palette); was forestLight → forest.
    colors: [Color(0xFF12A6B3), AppColors.sageDeep],
  );
  static const LinearGradient navBar = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0093A0), Color(0xFF006E79)],
  );
  static const LinearGradient sage = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.sageLight, AppColors.sageDeep],
  );
  static const LinearGradient amber = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.amberLight, AppColors.amberDeep],
  );
  static const LinearGradient tan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.tanLight, AppColors.tanDeep],
  );
  /// Main call-to-action button (Se connecter, subscribe): the orange of the
  /// December 2026 palette, white label on top.
  static const LinearGradient button = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5A24), AppColors.amberDeep],
  );
  /// Dark forest lead card (home "Contenu Premium", subscription status).
  static const LinearGradient lead = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A5A6E), Color(0xFF104658)],
  );
  static const LinearGradient tile = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF0F7F9)],
  );
}

/// 4pt spacing scale.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double gutter = 20;
}

/// Corner radii. One radius for cards (22) so nothing competes.
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(xl));
}

/// Shadows: always a low-alpha forest, never a saturated colour.
abstract final class AppShadows {
  static final List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.forest.withValues(alpha: 0.07),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
  ];
  static final List<BoxShadow> disc = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.22),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
  static final List<BoxShadow> raised = [
    BoxShadow(
      color: AppColors.forest.withValues(alpha: 0.12),
      blurRadius: 28,
      offset: const Offset(0, 10),
    ),
  ];
  /// Soft orange glow under the main call-to-action button.
  static final List<BoxShadow> button = [
    BoxShadow(
      color: AppColors.amber.withValues(alpha: 0.28),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
