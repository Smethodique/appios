// Nassreddin — "Mes enfants" tab reshaped to the DrImane design: forest
// header with the add action, one bubble-row card per child, dashed "add"
// card at the end. Data loading, age computation, warnings and navigation are
// unchanged from the original.

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/child_warning_l10n.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/presentation/screens/children/child_dashboard_screen.dart';
import 'package:medcin_app/presentation/screens/children/child_form_screen.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key});

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  List<Child> _children = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final children = await ChildRepository.list();
      if (mounted) setState(() => _children = children);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAdd() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ChildFormScreen()),
    );
    if (created == true) await _load();
  }

  Future<void> _openChild(Child child) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ChildDashboardScreen(child: child)),
    );
    if (changed == true) await _load();
  }

  String _age(Child c) {
    final l10n = context.l10n;
    final label = c.ageLabel;
    final days = c.ageDays;
    if (label != null && label.isNotEmpty) {
      if (label.contains('jour') || days == null) return label;
      return '$label · ${l10n.kidTotalDays(days)}';
    }
    final b = c.birthDate;
    if (b == null || b.isEmpty) return '';
    final parsed = DateTime.tryParse(b);
    if (parsed == null) return '';
    final daysOld = DateTime.now().difference(parsed).inDays;
    if (daysOld < 30) {
      return l10n.kidAgeDays(daysOld);
    }
    var months = (DateTime.now().year - parsed.year) * 12 +
        (DateTime.now().month - parsed.month);
    if (DateTime.now().day < parsed.day) months -= 1;
    final main = months < 12
        ? l10n.kidAgeMonths(months)
        : l10n.kidAgeYears(months ~/ 12);
    return '$main · ${l10n.kidTotalDays(daysOld)}';
  }

  Widget _warningChip(String warning) {
    final l10n = context.l10n;
    final allergy = isAllergyWarning(warning);
    final label = localizedChildWarning(l10n, warning);
    final color = allergy ? AppColors.danger : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(allergy ? Icons.warning_amber_rounded : Icons.monitor_weight_rounded, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: AppTypography.sans(10, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _children.isEmpty
        ? context.l10n.kidOneRecordPerChild
        : context.l10n.kidRecordsCount(_children.length);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          DomeHeader(
            title: context.l10n.kidMyChildren,
            subtitle: subtitle,
            actions: [RoundHeaderButton(icon: Icons.add_rounded, onTap: _openAdd, primary: true)],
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
                        if (_error != null) _message(_error!, error: true),
                        if (_children.isEmpty && _error == null)
                          _message(context.l10n.kidNoChildren),
                        for (final child in _children) ...[
                          _childCard(child),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        _addCard(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _message(String text, {bool error = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 40, 8, 28),
      child: Column(
        children: [
          Icon(error ? Icons.error_outline_rounded : Icons.child_care_rounded,
              color: error ? AppColors.danger : AppColors.sage, size: 56),
          const SizedBox(height: 14),
          Text(text,
              textAlign: TextAlign.center,
              style: AppTypography.sans(13.5, color: error ? AppColors.danger : AppColors.textSecondary, height: 1.5)),
        ],
      ),
    );
  }

  Widget _avatar(Child child) {
    final initial = child.firstName.isNotEmpty ? child.firstName[0].toUpperCase() : '?';
    Widget fallback = InitialsAvatar(initial, size: 52);
    Widget? photo;
    if (child.photoBytes != null) {
      photo = Image.memory(child.photoBytes!, width: 52, height: 52, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback);
    } else if (child.hasPhoto) {
      photo = Image.network(child.photo!, width: 52, height: 52, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback);
    }
    if (photo == null) return fallback;
    return ClipRRect(borderRadius: BorderRadius.circular(18), child: SizedBox(width: 52, height: 52, child: photo));
  }

  Widget _childCard(Child child) {
    final age = _age(child);
    return BubbleTile(
      leading: _avatar(child),
      title: child.fullName,
      subtitle: '${child.displayGender}${age.isEmpty ? '' : ' · $age'}',
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          child.validated ? StatusPill.ok(context.l10n.kidValidated) : StatusPill.warn(context.l10n.kidPending),
          const SizedBox(height: 6),
          const Icon(Icons.chevron_right_rounded, color: AppColors.border, size: 20),
        ],
      ),
      below: child.dossierWarnings.isEmpty
          ? null
          : Wrap(spacing: 6, runSpacing: 4, children: child.dossierWarnings.map(_warningChip).toList()),
      onTap: () => _openChild(child),
    );
  }

  Widget _addCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openAdd,
        borderRadius: AppRadius.lgAll,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const IconBubble(icon: Icons.add_rounded, size: 36, gradient: AppGradients.amber, iconColor: AppColors.onAmber),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.kidAddChild, style: AppTypography.sans(14, weight: FontWeight.w800)),
                  Text(context.l10n.kidCreateRecord, style: AppTypography.sans(11.5, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
