// Nassreddin — "paiement sécurisé" mark shown under every payment button
// (rendezvous, abonnements, ateliers). One shared widget keeps the size,
// spacing and alignment identical across screens.
//
// The artwork comes from assets/images/image_aa451c1d.svg (vector trace of the
// secure-payment badge). It is pre-cut into two SVGs so the badge can be
// stacked: the seal on top, the card networks below. Stacking doubles the
// height at the same card width, and being vector it stays sharp at any size.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

class PayMark extends StatelessWidget {
  const PayMark({super.key, this.height = 130});

  /// Rendered height of the whole mark (seal + networks). The width follows
  /// each part's aspect ratio and is capped by the available width.
  final double height;

  @override
  Widget build(BuildContext context) {
    final sealHeight = height * 0.62;
    final networksHeight = height * 0.31;

    return Semantics(
      label: 'Paiement sécurisé',
      image: true,
      child: Align(
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SvgPicture.asset(
                  'assets/images/pay_seal.svg',
                  height: sealHeight,
                  excludeFromSemantics: true,
                ),
              ),
              SizedBox(height: height * 0.055),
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
    );
  }
}
