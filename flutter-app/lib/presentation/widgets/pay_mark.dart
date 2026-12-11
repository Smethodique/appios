// Nassreddin — small "paiement sécurisé" mark shown under every payment
// button (rendezvous, abonnements, ateliers). One shared widget keeps the
// size, spacing and alignment identical across screens.

import 'package:flutter/material.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

class PayMark extends StatelessWidget {
  const PayMark({super.key, this.height = 96});

  /// Rendered height of the wide payment mark. Width follows the aspect ratio.
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Paiement sécurisé',
      image: true,
      child: Align(
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.92),
            borderRadius: AppRadius.pillAll,
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.55),
            ),
          ),
          child: Image.asset(
            'assets/images/pay.png',
            height: height,
            // The source is 1344px wide; decode it small for a 20px mark.
            cacheHeight: 576,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
