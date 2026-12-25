import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
// Nassreddin — shared forest logo mark.
import 'package:medcin_app/presentation/widgets/app_logo.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header; content below unchanged.
      body: Column(children: [
        DomeHeader(title: context.l10n.cntHowToTitle, subtitle: context.l10n.cntHowToSubtitle, showBack: true),
        Expanded(child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Nassreddin — forest mark instead of the brown logo.
          const Center(child: AppLogoMark(size: 72, radius: 18)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              context.l10n.cntHowToIntro,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.55),
            ),
          ),
          _section(context.l10n.cntHowToStep1Title, context.l10n.cntHowToStep1Body),
          _section(context.l10n.cntHowToStep2Title, context.l10n.cntHowToStep2Body),
          _section(context.l10n.cntHowToStep3Title, context.l10n.cntHowToStep3Body),
          _section(context.l10n.cntHowToStep4Title, context.l10n.cntHowToStep4Body),
          _section(context.l10n.cntHowToStep5Title, context.l10n.cntHowToStep5Body),
          _section(context.l10n.cntHowToStep6Title, context.l10n.cntHowToStep6Body),
          _section(context.l10n.cntHowToStep7Title, context.l10n.cntHowToStep7Body),
          _section(context.l10n.cntHowToStep8Title, context.l10n.cntHowToStep8Body),
          _section(context.l10n.cntHowToStep9Title, context.l10n.cntHowToStep9Body),
          _section(context.l10n.cntHowToStep10Title, context.l10n.cntHowToStep10Body),
          const SizedBox(height: 8),
          Text(
            context.l10n.cntHowToFooter,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
        ),
      ]),
    );
  }

  Widget _section(String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: AppColors.forest, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.55)),
        ],
      ),
    );
  }
}
