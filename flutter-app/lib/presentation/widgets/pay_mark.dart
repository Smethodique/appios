// Nassreddin — small "paiement sécurisé" mark shown under every payment
// button (rendezvous, abonnements, ateliers). The seal is plain Flutter (lock
// emoji + label) so it stays crisp and easy to tweak; only the card-network
// logos below come from the vector artwork.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

class PayMark extends StatelessWidget {
  const PayMark({super.key, this.height = 64});

  /// Height of the whole mark: label line + card-network logos.
  final double height;

  @override
  Widget build(BuildContext context) {
    final labelSize = height * 0.19;
    final networksHeight = height * 0.32;

    return Semantics(
      label: 'Paiement sécurisé',
      container: true,
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              // Opaque white so the logos keep full contrast on the gradient
              // plan cards instead of picking up a green tint.
              color: AppColors.surface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Emoji glyphs ignore TextStyle.color, so tint the glyph
                    // itself: srcIn keeps its alpha and paints it brand green.
                    ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        AppColors.sageDeep,
                        BlendMode.srcIn,
                      ),
                      child: Text(
                        '🔒',
                        style: TextStyle(fontSize: labelSize * 0.9),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Paiement sécurisé',
                      style: TextStyle(
                        fontSize: labelSize,
                        fontWeight: FontWeight.w600,
                        color: AppColors.sageText,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.07),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SvgPicture.asset(
                    'assets/images/pay_networks.svg',
                    height: networksHeight,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
