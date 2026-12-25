// Nassreddin — "paiement sécurisé" mark shown under every payment button
// (rendezvous, abonnements, ateliers).
// Dec 2026: redrawn as one soft pill in the design system (teal lock, label,
// hairline divider, card-network logos on the same line) instead of a white
// boxed block that read as a pasted image. The logos still come from the
// vector artwork (Visa · Mastercard · CMI).

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

class PayMark extends StatelessWidget {
  const PayMark({super.key, this.height = 34});

  /// Height of the pill.
  final double height;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.bkSecurePayment;
    final logosHeight = height * 0.46;

    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.center,
          // Never wider than its card: shrinks as a whole on narrow screens.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              height: height,
              padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 14, 0),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: AppRadius.pillAll,
                border: Border.all(color: AppColors.sageTint),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: height - 10,
                    height: height - 10,
                    decoration: const BoxDecoration(
                      color: AppColors.sageTint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      size: height * 0.38,
                      color: AppColors.sageDeep,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: AppTypography.sans(
                      height * 0.34,
                      weight: FontWeight.w800,
                      color: AppColors.sageText,
                      height: 1.1,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: height * 0.42,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: AppColors.border,
                  ),
                  SvgPicture.asset(
                    'assets/images/pay_networks.svg',
                    height: logosHeight,
                    excludeFromSemantics: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
