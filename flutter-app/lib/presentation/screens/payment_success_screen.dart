// Nassreddin — new file. Full-screen confirmation shown once a payment is
// reported paid (workshop, appointment, subscription): amber check that
// springs in, what was paid, one button back (premium follow-up, 2026-11-28).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final String title;
  final String message;
  /// Defaults to "Continuer" in the selected language.
  final String? buttonLabel;

  const PaymentSuccessScreen({
    super.key,
    required this.title,
    required this.message,
    this.buttonLabel,
  });

  /// Pushes the screen on the root navigator so it covers the menu bar.
  static Future<void> show(BuildContext context,
      {required String title, required String message, String? buttonLabel}) {
    HapticFeedback.mediumImpact();
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, __, ___) =>
            PaymentSuccessScreen(title: title, message: message, buttonLabel: buttonLabel),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disc = CurvedAnimation(parent: _c, curve: const Interval(0, 0.6, curve: Curves.easeOutBack));
    final text = CurvedAnimation(parent: _c, curve: const Interval(0.4, 1, curve: Curves.easeOut));
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.header),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
            child: Column(
              children: [
                const Spacer(),
                ScaleTransition(
                  scale: disc,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.amber, boxShadow: AppShadows.disc),
                    child: const Icon(Icons.check_rounded, color: AppColors.onAmber, size: 60),
                  ),
                ),
                const SizedBox(height: 28),
                FadeTransition(
                  opacity: text,
                  child: Column(
                    children: [
                      Text(widget.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.display(24, color: Colors.white, height: 1.15)),
                      const SizedBox(height: 10),
                      Text(widget.message,
                          textAlign: TextAlign.center,
                          style: AppTypography.sans(14, color: Colors.white.withValues(alpha: 0.82), height: 1.5)),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.amber,
                      foregroundColor: AppColors.onAmber,
                      textStyle: AppTypography.sans(15, weight: FontWeight.w800),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
                    ),
                    child: Text(widget.buttonLabel ?? context.l10n.bkContinue),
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
