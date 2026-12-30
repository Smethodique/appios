// Nassreddin — "Profil" tab reshaped to the DrImane design: forest header,
// amber avatar block, the email-verification banner, then one menu card with
// bubble rows (Messages with unread badge, Mon abonnement, Déconnexion).
// Every destination and the resend-verification flow are unchanged.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/presentation/widgets/language_switch.dart';
import 'package:medcin_app/presentation/widgets/permissions_card.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/data/services/chat_service.dart';
import 'package:medcin_app/presentation/providers/auth_provider.dart';
import 'package:medcin_app/presentation/screens/email_verification_screen.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';
// Nassreddin — mailto link of the support footer.
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initial(String name) {
    final t = name.trim();
    return t.isEmpty ? '?' : t[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthProvider.instance;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          DomeHeader(title: l10n.profileTitle, subtitle: l10n.profileSubtitle),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 18, AppSpacing.gutter, 110),
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppGradients.amber,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: AppShadows.disc,
                    ),
                    child: Text(_initial(auth.displayName), style: AppTypography.display(34, color: AppColors.onAmber)),
                  ),
                  const SizedBox(height: 14),
                  Text(auth.displayName, style: AppTypography.display(21), textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(auth.displayEmail, style: AppTypography.sans(13, color: AppColors.textMuted)),
                  if (auth.isDoctor) ...[
                    const SizedBox(height: 8),
                    StatusPill.ok(l10n.roleDoctor),
                  ],
                  if (!auth.isVerified) ...[
                    const SizedBox(height: 18),
                    const _EmailVerifyBanner(),
                  ],
                  const SizedBox(height: 22),
                  ValueListenableBuilder<int>(
                    valueListenable: ChatService.instance.totalUnread,
                    builder: (context, unread, _) => Column(
                      children: [
                        BubbleTile(
                          leading: const IconBubble(icon: Icons.chat_bubble_rounded),
                          title: l10n.messagesTitle,
                          subtitle: unread > 0 ? l10n.unreadCount(unread) : l10n.messagesSubtitle,
                          trailing: unread > 0
                              ? StatusPill.amber(unread > 99 ? '99+' : '$unread')
                              : const Icon(Icons.chevron_right_rounded, color: AppColors.border),
                          // Navigate to the real Messages branch instead of
                          // pushing a page on top of the profile branch: the
                          // profile must stay reachable from the bottom tabs.
                          onTap: () => context.go('/messages'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        BubbleTile(
                          leading: const IconBubble(
                              icon: Icons.workspace_premium_rounded,
                              gradient: AppGradients.amber,
                              iconColor: AppColors.onAmber),
                          title: l10n.mySubscription,
                          subtitle: l10n.mySubscriptionSubtitle,
                          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.border),
                          // Same for Abonnement: switch branch, no extra route
                          // stacked above the profile screen.
                          onTap: () => context.go('/subscription'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        // Nassreddin — Français / العربية switch (Dec 2026).
                        BubbleTile(
                          leading: const IconBubble(icon: Icons.translate_rounded),
                          title: l10n.languageTitle,
                          trailing: const LanguageSwitch(compact: true),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        BubbleTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(color: AppColors.dangerTint, borderRadius: BorderRadius.circular(15)),
                            child: const Icon(Icons.logout_rounded, color: AppColors.danger, size: 22),
                          ),
                          title: l10n.logout,
                          subtitle: l10n.logoutSubtitle,
                          onTap: () async {
                            await AuthProvider.instance.logout();
                          },
                        ),
                      ],
                    ),
                  ),
                  // Nassreddin — notifications / camera / microphone switches (Dec 2026).
                  const SizedBox(height: 22),
                  const PermissionsCard(),
                  // Nassreddin — support footer asked by the owner (2026-11-28):
                  // one line, tappable e-mail that opens the mail app.
                  const SizedBox(height: 28),
                  const _SupportFooter(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmailVerifyBanner extends StatefulWidget {
  const _EmailVerifyBanner();
  @override
  State<_EmailVerifyBanner> createState() => _EmailVerifyBannerState();
}

class _EmailVerifyBannerState extends State<_EmailVerifyBanner> {
  bool _busy = false;

  Future<void> _resend() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ApiService.post(ApiConfig.emailResend);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(
          content: Text(l10n.verificationEmailResent),
          behavior: SnackBarBehavior.floating,
        ));
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningTint,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBubble(
              icon: Icons.mark_email_unread_rounded, gradient: AppGradients.amber, iconColor: AppColors.onAmber, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.emailNotVerified, style: AppTypography.sans(14, weight: FontWeight.w800, color: AppColors.warning)),
                const SizedBox(height: 3),
                Text(context.l10n.emailNotVerifiedBody,
                    style: AppTypography.sans(12, color: AppColors.warning, height: 1.4)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => EmailVerificationScreen(email: AuthProvider.instance.displayEmail))),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.forest,
                      ),
                      child: Text(context.l10n.verifyNow),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _resend,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.warning,
                      ),
                      child: Text(_busy ? context.l10n.sending : context.l10n.resendLink),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Nassreddin — "any issue or question → contact@…" line at the bottom of the
// profile. The address is the tappable part; it opens the default mail app.
class _SupportFooter extends StatelessWidget {
  const _SupportFooter();

  static const String _email = 'contact@drimaneelmakhloufi.com';

  Future<void> _mail() async {
    final uri = Uri(scheme: 'mailto', path: _email, queryParameters: {'subject': 'Dr. imane – question'});
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          context.l10n.supportQuestion,
          textAlign: TextAlign.center,
          style: AppTypography.sans(12.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: _mail,
          borderRadius: AppRadius.pillAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              context.l10n.supportWriteUs(_email),
              textAlign: TextAlign.center,
              style: AppTypography.sans(12.5, weight: FontWeight.w800, color: AppColors.sageText)
                  .copyWith(decoration: TextDecoration.underline, decorationColor: AppColors.sageText),
            ),
          ),
        ),
      ],
    );
  }
}
