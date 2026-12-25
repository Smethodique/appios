// Nassreddin — new file. Dr Imane's presence: a round photo (drop
// `assets/images/doctor.jpg` in; until then forest initials) and a short
// personal line. Used on the login screen and the workshop cards (premium
// follow-up, 2026-11-28).

import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';

class DoctorAvatar extends StatelessWidget {
  final double size;
  const DoctorAvatar({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.header,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/doctor.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Center(
          child: Text('Dr I',
              style: AppTypography.display(size * 0.3, color: Colors.white)),
        ),
      ),
    );
  }
}

/// "Dr Imane El Makhloufi · Pédiatre" with a welcome line underneath.
class DoctorWelcome extends StatelessWidget {
  /// Defaults to the translated welcome line when null.
  final String? message;
  const DoctorWelcome({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final text = message ?? context.l10n.doctorWelcomeMessage;
    return Container(
      // Directional so the photo side follows the reading direction.
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        children: [
          const DoctorAvatar(size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.doctorSignature,
                    style: AppTypography.sans(12, weight: FontWeight.w800, color: AppColors.forest)),
                const SizedBox(height: 2),
                Text(context.l10n.quotedMessage(text),
                    style: AppTypography.sans(12, color: AppColors.textSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
