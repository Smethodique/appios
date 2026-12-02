// Nassreddin — new file. The DrImane mark as a rounded square: forest gradient
// with the white script, identical to the regenerated app icon. Replaces the
// old brown `logo.png` square on splash and login so the brand mark matches
// the palette everywhere (owner's request, 2026-11-28).

import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

class AppLogoMark extends StatelessWidget {
  final double size;
  final double radius;

  const AppLogoMark({super.key, this.size = 110, this.radius = 26});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.forestLight, AppColors.forestDeep],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      // Same inset as the app icon (150/1024).
      padding: EdgeInsets.all(size * 0.146),
      child: Image.asset(
        'assets/images/logo_dark.png',
        color: Colors.white,
        colorBlendMode: BlendMode.srcIn,
        fit: BoxFit.contain,
      ),
    );
  }
}
