// Nassreddin — small "paiement sécurisé" mark shown under every payment
// button (rendezvous, abonnements, ateliers). One shared widget keeps the
// size, spacing and alignment identical across screens.

import 'package:flutter/material.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

class PayMark extends StatelessWidget {
  const PayMark({super.key, this.height = 160});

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
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            // Opaque white so the logos keep full contrast on the gradient
            // plan cards instead of picking up a green tint.
            color: AppColors.surface,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: AppColors.border),
          ),
          child: Image.asset(
            'assets/images/pay.png',
            height: height,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
