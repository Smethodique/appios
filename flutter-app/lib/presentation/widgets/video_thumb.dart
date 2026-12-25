// Nassreddin — new file. Fallback thumbnail for a video without an image:
// forest gradient, a soft play glyph, the category in amber and a faint mark
// in the corner (the card below already carries the title). Replaces the brown logo and the flat sage/forest blocks that the
// three video lists used (premium follow-up, 2026-11-28).

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/domain/models/video.dart';

class VideoThumbFallback extends StatelessWidget {
  final Video video;

  const VideoThumbFallback({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppGradients.header),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Faint mark, bleeding off the top-end corner (top-right in French).
          PositionedDirectional(
            end: -14,
            top: -10,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'assets/images/logo_dark.png',
                width: 92,
                color: Colors.white,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),
          // Soft bottom shade so the title reads on any gradient stop.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.forestDeep.withValues(alpha: 0.55)],
                  stops: const [0.45, 1],
                ),
              ),
            ),
          ),
          Center(
            child: Icon(Icons.play_circle_outline_rounded,
                color: Colors.white.withValues(alpha: 0.55), size: 40),
          ),
          if (video.category != null && video.category!.isNotEmpty)
            Positioned(
              left: 10,
              bottom: 8,
              right: 10,
              child: Text(
                video.category!.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sans(8.5,
                    weight: FontWeight.w800,
                    color: AppColors.amber,
                    letterSpacing: LocaleController.instance.isArabic ? 0 : 0.8),
              ),
            ),
        ],
      ),
    );
  }
}
