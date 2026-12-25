import 'dart:ui';
import 'package:flutter/material.dart';
// Nassreddin — shared forest logo mark.
import 'package:medcin_app/presentation/widgets/app_logo.dart';
import 'package:medcin_app/presentation/widgets/doctor_card.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/presentation/widgets/language_switch.dart';
import 'package:go_router/go_router.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/presentation/providers/auth_provider.dart';
import 'package:medcin_app/presentation/screens/legal_screen.dart';
import 'package:medcin_app/presentation/screens/privacy_policy_screen.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false, _hide = true;
  bool _unverified = false;
  bool _resending = false;
  String? _errorMsg;

  late final AnimationController _orb =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))
        ..repeat(reverse: true);
  late final Animation<double> _move = Tween(begin: 0.0, end: 1.0)
      .animate(CurvedAnimation(parent: _orb, curve: Curves.easeInOut));

  void _showError(String msg) {
    setState(() => _errorMsg = msg);
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _errorMsg = null);
    });
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) {
      final e = _email.text, p = _pass.text;
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          _formKey.currentState!.reset();
          _email.text = e;
          _pass.text = p;
          setState(() {});
        }
      });
      return;
    }
    final auth = AuthProvider.instance;
    final l10n = context.l10n;
    setState(() => _loading = true);
    try {
      await auth.login(_email.text.trim(), _pass.text);
      if (mounted) {
        context.go(auth.isDoctor ? '/doctor-home' : '/');
      }
    } on ApiException catch (e) {
      if (e.statusCode == 422 && e.errors.containsKey('email')) {
        setState(() => _unverified = true);
        _showError(l10n.checkYourEmail);
        return;
      }
      _showError(e.message == 'CSRF token mismatch.'
          ? l10n.invalidCredentials
          : e.message);
    } on Exception {
      _showError(l10n.serverConnectionError);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _resendVerification() async {
    final l10n = context.l10n;
    setState(() => _resending = true);
    try {
      await ApiService.post(
        ApiConfig.emailVerifyResend,
        body: {'email': _email.text.trim()},
      );
      _showError(l10n.verificationResent);
    } on ApiException catch (e) {
      _showError(e.message);
    } on Exception {
      _showError(l10n.networkErrorRetry);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  void dispose() {
    _orb.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String l, String requiredMsg,
          IconData ic, bool pwd, TextInputType t) =>
      TextFormField(
        controller: c,
        obscureText: pwd && _hide,
        keyboardType: t,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          labelText: l,
          labelStyle: const TextStyle(color: AppColors.textMuted),
          floatingLabelStyle: const TextStyle(
              color: AppColors.sageText, fontWeight: FontWeight.w600),
          prefixIcon:
              Icon(ic, color: AppColors.sage.withValues(alpha: 0.6), size: 20),
          suffixIcon: pwd
              ? IconButton(
                  icon: Icon(
                      _hide
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      size: 20,
                      color: AppColors.textMuted),
                  onPressed: () => setState(() => _hide = !_hide))
              : null,
          filled: true,
          fillColor: AppColors.recess.withValues(alpha: 0.8),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: AppColors.sage, width: 1.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          errorStyle: const TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w700,
              fontSize: 13),
        ),
        validator: (v) => v?.isEmpty == true ? requiredMsg : null,
      );

  Widget _legalLink(BuildContext context, String label, LegalDoc? doc) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) =>
            doc == null ? const PrivacyPolicyScreen() : LegalScreen(doc: doc),
      )),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.sageText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.sageLight,
          ),
        ),
      ),
    );
  }

  Widget _legalDot() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 1),
        child: Text('·',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
      );

  // Nassreddin — the legal entry point: general conditions and privacy are
  // linked from the login page itself (owner's request 2026-12-11).
  Widget _legalNote(BuildContext context) {
    return Column(children: [
      Text(
        context.l10n.legalAcceptNote,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _legalLink(context, context.l10n.termsLink, LegalDoc.terms),
          _legalDot(),
          _legalLink(context, context.l10n.privacyLink, null),
        ],
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(children: [
        AnimatedBuilder(
            animation: _move,
            builder: (_, __) => Stack(children: [
                  Positioned(
                      top: -120 + _move.value * 40,
                      right: -100 + _move.value * 20,
                      child: Container(
                          width: 420,
                          height: 420,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(colors: [
                                AppColors.glowSage,
                                Colors.transparent
                              ])))),
                  Positioned(
                      bottom: -80 - _move.value * 30,
                      left: -60 - _move.value * 25,
                      child: Container(
                          width: 320,
                          height: 320,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(colors: [
                                AppColors.glowAmber,
                                Colors.transparent
                              ])))),
                ])),
        SafeArea(
            child: Center(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 30),
                    child: Form(
                        key: _formKey,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          // Room for the language switch above the logo.
                          const SizedBox(height: 44),
                          // Nassreddin — forest mark instead of the brown logo square.
                          const AppLogoMark(size: 110, radius: 26),
                          const SizedBox(height: 20),
                          // Nassreddin — warmer, child-centred headline (owner's request 2026-11-28).
                          Text(context.l10n.loginHeadline,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.sageText,
                                  height: 1.2)),
                          const SizedBox(height: 12),
                          Text(context.l10n.loginTagline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  // Arabic letters must stay joined: no tracking.
                                  letterSpacing:
                                      LocaleController.instance.isArabic ? 0 : 0.8,
                                  height: 1.5)),
                          const SizedBox(height: 38),
                          if (_errorMsg != null)
                            Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 14),
                                decoration: BoxDecoration(
                                    color: AppColors.danger,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                          color: AppColors.danger
                                              .withValues(alpha: 0.3),
                                          blurRadius: 20)
                                    ]),
                                child: Column(children: [
                                  Row(children: [
                                    const Icon(Icons.error_outline,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Text(_errorMsg!,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14)))
                                  ]),
                                  if (_unverified)
                                    Align(
                                      alignment: AlignmentDirectional.centerStart,
                                      child: TextButton.icon(
                                        onPressed: _resending
                                            ? null
                                            : _resendVerification,
                                        icon: _resending
                                            ? const SizedBox(
                                                height: 14,
                                                width: 14,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white))
                                            : const Icon(Icons.refresh_rounded,
                                                size: 16, color: Colors.white),
                                        label: Text(
                                            _resending
                                                ? context.l10n.sending
                                                : context.l10n.resendVerificationLink,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600)),
                                      ),
                                    ),
                                ])),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(32),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.6)),
                                    boxShadow: [
                                      BoxShadow(
                                          color: AppColors.forest
                                              .withValues(alpha: 0.06),
                                          blurRadius: 40,
                                          offset: const Offset(0, 15))
                                    ]),
                                child: Column(children: [
                                  _field(
                                      _email,
                                      context.l10n.fieldEmail,
                                      context.l10n.emailRequired,
                                      Icons.mail_outline_rounded,
                                      false,
                                      TextInputType.emailAddress),
                                  const SizedBox(height: 16),
                                  _field(
                                      _pass,
                                      context.l10n.fieldPassword,
                                      context.l10n.passwordRequired,
                                      Icons.lock_outline_rounded,
                                      true,
                                      TextInputType.text),
                                  const SizedBox(height: 8),
                                  Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.lock,
                                                  size: 12,
                                                  color: AppColors.sage),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                // Nassreddin — the lock is already the Icon on the left; emoji doubled it.
                                                child: Text(context.l10n.dataEncrypted,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        color: AppColors
                                                            .textMuted)),
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                            onPressed: () => context
                                                .go('/auth/forgot-password'),
                                            child: Text(
                                                context.l10n.forgotPasswordLink,
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color:
                                                        AppColors.sageText))),
                                      ]),
                                  const SizedBox(height: 18),
                                  Container(
                                      decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(30)),
                                          gradient: AppGradients.button,
                                          boxShadow: AppShadows.button),
                                      child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                              onTap: _loading ? null : _login,
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                              child: Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          vertical: 15),
                                                  child: Center(
                                                      child: _loading
                                                          ? const SizedBox(
                                                              height: 20,
                                                              width: 20,
                                                              child: CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      2.5,
                                                                  color: Colors
                                                                      .white))
                                                          : Text(context.l10n.loginButton, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white))))))),
                                  const SizedBox(height: 16),
                                ]),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _legalNote(context),
                          const SizedBox(height: 24),
                          // Nassreddin — the doctor's presence: photo and a personal line.
                          const DoctorWelcome(),
                          const SizedBox(height: 18),
                          TextButton(
                              onPressed: () => context.go('/auth/register'),
                              child: RichText(
                                  text: TextSpan(
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 14),
                                      children: [
                                    TextSpan(text: context.l10n.noAccount),
                                    TextSpan(
                                        text: context.l10n.createAccount,
                                        style: const TextStyle(
                                            color: AppColors.sageText,
                                            fontWeight: FontWeight.w700))
                                  ]))),
                        ]))))),
        // Nassreddin — Français / العربية switch, top corner (end side, so it
        // moves to the left in Arabic). Last child: drawn above the scroll
        // view, so it receives the tap.
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + 10,
          end: 14,
          child: const LanguageSwitch(compact: true),
        ),
      ]),
    );
  }
}
