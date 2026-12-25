import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:go_router/go_router.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/utils/full_name.dart';
import 'package:medcin_app/presentation/providers/auth_provider.dart';
import 'package:medcin_app/presentation/screens/legal_screen.dart';
import 'package:medcin_app/presentation/screens/privacy_policy_screen.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _terms = false;
  bool _submitted = false;
  String? _termsError;
  Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors.remove(field));
    }
  }

  String? _validateName(String? v) {
    final server = _serverErrors['name'];
    if (server != null) return server;
    if (v == null || v.trim().isEmpty) return context.l10n.nameRequired;
    if (!FullName.isComplete(v)) {
      return context.l10n.fullNameRequired;
    }
    return null;
  }

  String? _validateEmail(String? v) {
    final server = _serverErrors['email'];
    if (server != null) return server;
    if (v == null || v.trim().isEmpty) return context.l10n.emailRequired;
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim());
    if (!ok) return context.l10n.invalidEmail;
    return null;
  }

  String? _validatePassword(String? v) {
    final server = _serverErrors['password'];
    if (server != null) return server;
    if (v == null || v.isEmpty) return context.l10n.passwordRequired;
    if (v.length < 8) return context.l10n.passwordMin8;
    return null;
  }

  String? _validateConfirm(String? v) {
    final server = _serverErrors['password_confirmation'];
    if (server != null) return server;
    if (v == null || v.isEmpty) return context.l10n.confirmPasswordPrompt;
    if (v != _pass.text) return context.l10n.passwordsDontMatch;
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _termsError = null;
      _serverErrors = {};
    });
    if (!_formKey.currentState!.validate()) return;
    if (!_terms) {
      setState(
          () => _termsError = context.l10n.mustAcceptTerms);
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthProvider.instance.register(
        name: FullName.normalize(_name.text),
        email: _email.text,
        password: _pass.text,
        confirmation: _confirm.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.registerSuccess),
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      );
      context
          .go('/verify-email?email=${Uri.encodeComponent(_email.text.trim())}');
    } on ApiException catch (e) {
      final mapped = <String, String>{};
      for (final field in [
        'name',
        'email',
        'password',
        'password_confirmation'
      ]) {
        final msg = e.firstErrorFor(field);
        if (msg != null) mapped[field] = msg;
      }
      if (mapped.isNotEmpty) {
        setState(() => _serverErrors = mapped);
        _formKey.currentState!.validate();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.serverConnectionError),
            behavior: SnackBarBehavior.floating,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _d(String h,
      {String? errorText, Widget? suffix, Widget? prefix}) {
    return InputDecoration(
      hintText: h,
      hintStyle: const TextStyle(color: AppColors.textMuted),
      errorText: errorText,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.recess,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.sage, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.sage),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.registerTitle,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.sageText)),
                const SizedBox(height: 4),
                Text(context.l10n.registerSubtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.forest.withValues(alpha: 0.06),
                          blurRadius: 30,
                          offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _name,
                        style: const TextStyle(color: AppColors.textPrimary),
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        decoration: _d(context.l10n.fieldFullName,
                            prefix: const Icon(Icons.person_outline_rounded,
                                color: AppColors.sage, size: 20)),
                        validator: _validateName,
                        onChanged: (_) => _clearServerError('name'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _email,
                        style: const TextStyle(color: AppColors.textPrimary),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _d(context.l10n.fieldEmail,
                            prefix: const Icon(Icons.mail_outline_rounded,
                                color: AppColors.sage, size: 20)),
                        validator: _validateEmail,
                        onChanged: (_) => _clearServerError('email'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _pass,
                        obscureText: _hidePass,
                        style: const TextStyle(color: AppColors.textPrimary),
                        textInputAction: TextInputAction.next,
                        // Nassreddin — shorter hints: the long ones were cut off next to the eye icon at 375pt.
                        decoration: _d(context.l10n.fieldPasswordMin,
                            prefix: const Icon(Icons.lock_outline_rounded,
                                color: AppColors.sage, size: 20),
                            suffix: IconButton(
                              icon: Icon(
                                  _hidePass
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                  size: 20,
                                  color: AppColors.textMuted),
                              onPressed: () =>
                                  setState(() => _hidePass = !_hidePass),
                            )),
                        validator: _validatePassword,
                        onChanged: (_) {
                          _clearServerError('password');
                          if (_confirm.text.isNotEmpty &&
                              _confirm.text != _pass.text) {
                            setState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirm,
                        obscureText: _hideConfirm,
                        style: const TextStyle(color: AppColors.textPrimary),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: _d(context.l10n.fieldConfirmation,
                            prefix: const Icon(Icons.lock_rounded,
                                color: AppColors.sage, size: 20),
                            suffix: IconButton(
                              icon: Icon(
                                  _hideConfirm
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                  size: 20,
                                  color: AppColors.textMuted),
                              onPressed: () =>
                                  setState(() => _hideConfirm = !_hideConfirm),
                            )),
                        validator: _validateConfirm,
                        onChanged: (_) =>
                            _clearServerError('password_confirmation'),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: _terms,
                                onChanged: (v) => setState(() {
                                  _terms = v ?? false;
                                  _termsError = null;
                                }),
                                activeColor: AppColors.sage,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _terms = !_terms;
                                _termsError = null;
                              }),
                              child: Text.rich(
                                TextSpan(
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                      height: 1.45),
                                  // One checkbox for both documents, each one
                                  // a link (same pair as on the login screen).
                                  children: [
                                    TextSpan(text: context.l10n.acceptLegalPrefix),
                                    _legalSpan(context, context.l10n.termsOfUseLink,
                                        () => const LegalScreen(doc: LegalDoc.terms)),
                                    // "and" travels with the second link, so a
                                    // line break never leaves it alone.
                                    _legalSpan(context, context.l10n.privacyPolicy,
                                        () => const PrivacyPolicyScreen(),
                                        prefix: context.l10n.acceptLegalAnd),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_termsError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(_termsError!,
                              style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: primaryButtonStyle(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18)),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : Text(context.l10n.registerButton,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/auth/login'),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                        children: [
                          TextSpan(text: context.l10n.alreadyAccount),
                          TextSpan(
                              text: context.l10n.loginButton,
                              style: const TextStyle(
                                  color: AppColors.sageText,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Underlined teal link inside the acceptance sentence; opens [page].
  InlineSpan _legalSpan(BuildContext context, String label, Widget Function() page,
      {String prefix = ''}) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page())),
        child: Text.rich(
          TextSpan(children: [
            if (prefix.isNotEmpty)
              TextSpan(
                text: prefix,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13, height: 1.45),
              ),
            TextSpan(
              text: label,
              style: const TextStyle(
                color: AppColors.sageText,
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.sageText,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
