// Nassreddin — "Abonnement" tab reshaped to the DrImane design: forest header,
// current/free plan as a lead card, plan cards with a Fredoka price and an
// amber highlight on the subscribed plan, invoices as bubble rows. Loading,
// subscription, payment polling and cancellation logic are unchanged.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// Nassreddin — payment confirmation screen.
import 'package:medcin_app/presentation/screens/payment_success_screen.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/data/services/payment_service.dart';
import 'package:medcin_app/domain/models/subscription.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';
// Nassreddin — payment mark under the pay button.
import 'package:medcin_app/presentation/widgets/pay_mark.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionScreen extends StatefulWidget {
  final bool showBack;
  const SubscriptionScreen({super.key, this.showBack = false});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Subscription? _current;
  List<Plan> _plans = [];
  List<Map<String, dynamic>> _invoices = [];
  final Map<String, int> _selectedDuration = {};
  bool _loading = true;
  String? _subscribingPlan;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _refreshTimer = Timer.periodic(ApiService.pollInterval(), (_) {
      if (ApiService.isAppActive) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  /// Prefer the 3-month tier when the server offers it; otherwise keep the
  /// first tier. This makes "3 mois" the default instead of "1 mois".
  static int _defaultDuration(Plan plan) {
    for (final tier in plan.tiers) {
      if (tier.durationMonths == 3) return tier.durationMonths;
    }
    return plan.tiers.isNotEmpty ? plan.tiers.first.durationMonths : 1;
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    try {
      final subData = await ApiService.get(ApiConfig.subscriptionsEndpoint);
      final plansData = await ApiService.get(ApiConfig.plansEndpoint);
      final invoicesData = await ApiService.get(ApiConfig.invoicesEndpoint);
      if (!mounted) return;
      setState(() {
        _current = subData['current'] != null
            ? Subscription.fromJson(subData['current'])
            : null;
        final plansList = plansData is Map ? plansData['plans'] : null;
        _plans = (plansList as List? ?? [])
            .map((j) => Plan.fromJson(j as Map<String, dynamic>))
            .toList();
        for (final p in _plans) {
          _selectedDuration.putIfAbsent(p.key, () => _defaultDuration(p));
        }
        _invoices = (invoicesData as List? ?? [])
            .map((j) => j as Map<String, dynamic>)
            .toList();
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (!silent && mounted) setState(() => _loading = false);
    }
  }

  Future<void> _subscribe(Plan plan, PlanTier tier) async {
    setState(() => _subscribingPlan = plan.key);
    try {
      final data = await ApiService.post(
        ApiConfig.subscribeEndpoint,
        body: {
          'plan': plan.key,
          'duration_months': tier.durationMonths,
          'return_url': 'medcinapp://payment',
        },
      );
      final paymentUrl = data['payment_url'] as String?;
      if (paymentUrl == null) {
        throw ApiException(message: 'URL de paiement manquante', statusCode: 0);
      }
      if (!mounted) return;
      final launched = await launchUrl(
        Uri.parse(paymentUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      setState(() => _subscribingPlan = null);
      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir la page de paiement.')),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paiement lancé — vérification automatique.')),
      );
      final reference = PaymentService.referenceFromUrl(paymentUrl);
      if (reference != null) {
        unawaited(PaymentService.waitUntilFinished(reference).then((status) async {
          if (!mounted) return;
          if (status == 'paid') {
            // Nassreddin — full-screen confirmation instead of a snackbar.
            await PaymentSuccessScreen.show(context,
                title: 'Abonnement activé',
                message: 'Paiement accepté. Les lives et le contenu Premium sont débloqués pour votre famille.');
          }
          await _load();
        }));
      }
      return;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _subscribingPlan = null);
    }
  }

  Future<void> _cancel() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Résilier ?'),
        content: const Text('Votre abonnement restera actif jusqu\'à la fin de la période.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Non')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Oui')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.post(ApiConfig.cancelSubscriptionEndpoint);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final planName = _current == null
        ? 'Plan Gratuit'
        : (_plans.where((p) => p.key == _current!.plan).firstOrNull?.name ?? _current!.plan);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          DomeHeader(
            title: 'Mon abonnement',
            subtitle: planName,
            showBack: widget.showBack ? true : null,
            // Opened from the profile: always return to the profile tab.
            onBack: widget.showBack ? () => context.go('/profile') : null,
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
                : RefreshIndicator(
                    color: AppColors.sage,
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 18, AppSpacing.gutter, 110),
                      children: [
                        if (_error != null) _errorCard(),
                        if (_current != null) _currentCard() else _freeCard(),
                        const SizedBox(height: AppSpacing.lg),
                        _sectionLabel('Plans'),
                        const SizedBox(height: AppSpacing.xs),
                        ..._plans.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: _planCard(p),
                            )),
                        if (_invoices.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          _sectionLabel('Factures'),
                          const SizedBox(height: AppSpacing.xs),
                          ..._invoices.map((inv) => Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                                child: _invoiceCard(inv),
                              )),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text.toUpperCase(),
        style: AppTypography.sans(10.5, weight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 1.2),
      );

  Widget _errorCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: const BoxDecoration(color: AppColors.dangerTint, borderRadius: AppRadius.mdAll),
      child: Text(_error!, style: AppTypography.sans(13, color: AppColors.danger)),
    );
  }

  /// Dark forest lead card, same as the Premium tile on the home screen.
  Widget _leadCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppGradients.lead,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.raised,
      ),
      // Nassreddin — plain card: the decorative circle was removed on the
      // owner's request (2026-11-28), same as the headers.
      child: child,
    );
  }

  Widget _freeCard() {
    return _leadCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.amber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: AppColors.amber, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Plan Gratuit', style: AppTypography.display(16, color: Colors.white)),
                const SizedBox(height: 2),
                Text('Passez à Family pour débloquer tous les avantages.',
                    style: AppTypography.sans(11.5, color: Colors.white.withValues(alpha: 0.8), height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _currentCard() {
    final plan = _plans.where((p) => p.key == _current!.plan).firstOrNull;
    final expires = _current!.endsAt != null ? DateFormat('dd/MM/yyyy').format(_current!.endsAt!) : '-';
    return _leadCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(gradient: AppGradients.amber, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.verified_rounded, color: AppColors.forest, size: 22),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan?.name ?? _current!.plan, style: AppTypography.display(17, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text('Expire le $expires',
                        style: AppTypography.sans(11.5, color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
              ),
              const StatusPill.amber('Actif'),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _cancel,
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Résilier'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: 0.85),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _planCard(Plan plan) {
    final isCurrent = _current?.plan == plan.key;
    final selected = _selectedDuration[plan.key] ?? _defaultDuration(plan);
    final tier = plan.tiers.firstWhere(
      (t) => t.durationMonths == selected,
      orElse: () => plan.tiers.first,
    );
    final busy = _subscribingPlan == plan.key;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isCurrent ? null : AppGradients.tile,
        color: isCurrent ? AppColors.amberTint : null,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: isCurrent ? AppColors.amber : Colors.transparent, width: 1.5),
        boxShadow: isCurrent ? null : AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.name, style: AppTypography.display(17)),
                    if (plan.livesPerMonth > 0)
                      Text('${plan.livesPerMonth} live${plan.livesPerMonth > 1 ? 's' : ''} par mois',
                          style: AppTypography.sans(11.5, color: AppColors.textMuted)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${tier.priceDh.toStringAsFixed(0)} MAD',
                      style: AppTypography.display(18, color: AppColors.tanText)),
                  Text(tier.label, style: AppTypography.sans(10.5, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
          if (plan.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(plan.description, style: AppTypography.sans(13, color: AppColors.textSecondary, height: 1.45)),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: plan.tiers.map((t) {
              final active = t.durationMonths == selected;
              return ChoiceChip(
                label: Text(t.label),
                selected: active,
                onSelected: (_) => setState(() => _selectedDuration[plan.key] = t.durationMonths),
                showCheckmark: false,
                selectedColor: AppColors.forest,
                backgroundColor: AppColors.surface,
                side: BorderSide(color: active ? AppColors.forest : AppColors.border),
                labelStyle: AppTypography.sans(12, weight: FontWeight.w800,
                    color: active ? Colors.white : AppColors.textSecondary),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          ...plan.features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_rounded, size: 15, color: AppColors.success),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(f, style: AppTypography.sans(12.5, color: AppColors.textSecondary))),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: isCurrent
                ? OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.verified_rounded, size: 18),
                    label: const Text('Abonnement actif'),
                    style: OutlinedButton.styleFrom(
                      disabledForegroundColor: AppColors.forest,
                      side: const BorderSide(color: AppColors.amber, width: 1.5),
                      minimumSize: const Size.fromHeight(48),
                    ),
                  )
                : Opacity(
                    opacity: busy ? 0.78 : 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppGradients.button,
                        borderRadius: AppRadius.mdAll,
                        boxShadow: AppShadows.button,
                      ),
                      child: ElevatedButton(
                        onPressed: busy ? null : () => _subscribe(plan, tier),
                        clipBehavior: Clip.antiAlias,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
                          surfaceTintColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                          minimumSize: const Size.fromHeight(48),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                          textStyle: AppTypography.sans(
                            15.5,
                            weight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                        child: busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('S\'abonner'),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                      ),
                    ),
                  ),
          ),
          // Nassreddin — payment mark under the CTA (not on the active plan).
          if (!isCurrent) ...[
            const SizedBox(height: 8),
            const PayMark(),
          ],
        ],
      ),
    );
  }

  Widget _invoiceCard(Map<String, dynamic> invoice) {
    return BubbleTile(
      leading: const IconBubble(icon: Icons.receipt_long_rounded, size: 40),
      title: 'Facture #${invoice['id']}',
      subtitle: '${invoice['issued_at'] ?? ''}',
      trailing: Text('${invoice['amount']} MAD',
          style: AppTypography.sans(13, weight: FontWeight.w800, color: AppColors.tanText)),
    );
  }
}
