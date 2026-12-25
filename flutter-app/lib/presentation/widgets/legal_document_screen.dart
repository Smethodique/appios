import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/services/legal_service.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';

/// Shared viewer for the legal texts. It shows the bundled text immediately,
/// then replaces it with the version edited in the doctor's dashboard.
/// Pull down to reload after the doctor saves a change.
class LegalDocumentScreen extends StatefulWidget {
  final LegalDocument document;

  const LegalDocumentScreen({super.key, required this.document});

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  LegalDocument? _remote;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Nassreddin — the dashboard edits the French text only: in Arabic, keep
    // the bundled Arabic translation instead of replacing it with French.
    if (LocaleController.instance.isArabic) return;
    final remote = await LegalService.load(widget.document.slug);
    if (!mounted || remote == null) return;
    setState(() => _remote = remote.mergeOnto(widget.document));
  }

  String _date(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final doc = _remote ?? widget.document;
    final sections = doc.sections;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(children: [
        DomeHeader(
          title: doc.title,
          subtitle: doc.subtitle,
          showBack: true,
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.sageText,
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                ...sections.map((s) => _section(s.title, s.body)),
                const SizedBox(height: 4),
                Text(
                  doc.updatedAt == null
                      ? context.l10n.cntLegalLastUpdatedDefault
                      : context.l10n.cntLegalUpdatedOn(_date(doc.updatedAt!)),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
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
        color: AppColors.surface,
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
          if (title.isNotEmpty) ...[
            Text(title,
                style: const TextStyle(
                    color: AppColors.sageText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
          ],
          Text(body,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.55)),
        ],
      ),
    );
  }
}
