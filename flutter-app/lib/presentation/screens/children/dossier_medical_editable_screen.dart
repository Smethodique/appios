import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/data/repositories/document_repository.dart';
import 'package:medcin_app/data/services/document_downloader.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/growth_measurement.dart';
import 'package:medcin_app/domain/models/medical_history.dart';
import 'package:medcin_app/presentation/screens/children/add_measure_dialog.dart';
import 'package:medcin_app/presentation/screens/children/document_upload_sheet.dart';
import 'package:medcin_app/presentation/screens/pdf_view_screen.dart';
import 'package:medcin_app/utils/formatters.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

/// Full dossier médical for a parent.
///
/// parent-created entries can be edited/deleted here; doctor-created entries
/// are shown read-only. The doctor can still edit everything in the web admin.
class DossierMedicalScreen extends StatefulWidget {
  final Child child;

  const DossierMedicalScreen({super.key, required this.child});

  @override
  State<DossierMedicalScreen> createState() => _DossierMedicalScreenState();
}

class _DossierMedicalScreenState extends State<DossierMedicalScreen> {
  static const brown = AppColors.sage;
  static const deepBrown = AppColors.forest;
  static const ink = AppColors.textPrimary;
  static const muted = AppColors.textSecondary;
  static const cream = AppColors.canvas;
  static const amber = AppColors.amber;
  static const red = AppColors.danger;

  MedicalHistory? _history;
  List<GrowthMeasurement> _measures = [];
  List<String> _warnings = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ChildRepository.dossier(widget.child.id),
        ChildRepository.growthDataDetailed(widget.child.id),
      ]);
      final growth = results[1] as ({
        List<GrowthMeasurement> measurements,
        List<String> warnings
      });
      if (!mounted) return;
      setState(() {
        _history = results[0] as MedicalHistory;
        _measures = growth.measurements;
        _warnings = growth.warnings;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted)
        setState(() => _error = l10n.medDossierLoadError);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _run(Future<void> Function() action, String message) async {
    final l10n = context.l10n;
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: deepBrown),
        );
      }
      // A refresh failure must not turn a successful save into an "error".
      if (!mounted) return;
      try {
        await _load();
      } catch (_) {}
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(l10n.medGenericError(' $e')),
              backgroundColor: red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = _history;
    final allWarnings = <String>[
      ...widget.child.dossierWarnings,
      ..._warnings
          .where((w) => w.startsWith('Poids'))
          .map((w) => w.contains('au-dessus') ? 'Poids élevé' : 'Poids bas'),
    ];

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        // Nassreddin — forest like the carnet it opens from (was sage).
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: Text(l10n.medDossierTitle(widget.child.firstName),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: l10n.medRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: brown))
          : RefreshIndicator(
              onRefresh: _load,
              color: brown,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  if (_error != null) _errorCard(_error!),
                  if (allWarnings.isNotEmpty) _warningBanner(allWarnings),
                  if (history?.child?.normalizeParentAntecedents.values
                          .any((list) => list.isNotEmpty) ??
                      false)
                    _familyCard(history!.child!.normalizeParentAntecedents),
                  if (history == null) Padding(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child: Center(
                          child: Text(l10n.medDossierUnavailable,
                              style: const TextStyle(color: muted))),
                    )
                  else ...[
                    _section(
                      icon: Icons.warning_amber_rounded,
                      title: l10n.medAllergies,
                      addLabel: l10n.medAddAllergy,
                      onAdd: () => _showAllergySheet(),
                      tiles: history.allergies
                          .map(
                            (a) => _entryTile(
                              icon: Icons.warning_amber_rounded,
                              iconColor: red,
                              title: a.name ?? l10n.medAllergy,
                              subtitle: [
                                if (a.severity != null &&
                                    a.severity!.isNotEmpty)
                                  l10n.medSeverityLine(
                                      _severityLabel(a.severity!)),
                                if (a.notes != null && a.notes!.isNotEmpty)
                                  a.notes!,
                              ],
                              author: a.authorLabel,
                              canEdit: a.canEdit,
                              onEdit: () => _showAllergySheet(allergy: a),
                              onDelete: () => _run(
                                  () => ChildRepository.deleteAllergy(a.id),
                                  l10n.medAllergyDeleted),
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoAllergy,
                    ),
                    _section(
                      icon: Icons.note_alt_rounded,
                      title: l10n.medObservations,
                      addLabel: l10n.medAddObservation,
                      onAdd: () => _showNoteSheet(type: 'observation'),
                      tiles: history.observations
                          .map(
                            (n) => _entryTile(
                              icon: Icons.note_alt_rounded,
                              iconColor: deepBrown,
                              title: Formatters.date(n.date),
                              subtitle: [n.notes ?? ''],
                              author: n.authorLabel,
                              canEdit: n.canEdit,
                              onEdit: () => _showNoteSheet(entry: n),
                              onDelete: () => _run(
                                  () => ChildRepository.deleteNote(n.id),
                                  l10n.medObservationDeleted),
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoObservation,
                    ),
                    _section(
                      icon: Icons.history_rounded,
                      title: l10n.medAntecedents,
                      addLabel: l10n.medAddAntecedent,
                      onAdd: () => _showNoteSheet(type: 'antecedent'),
                      tiles: history.antecedents
                          .map(
                            (n) => _entryTile(
                              icon: Icons.history_rounded,
                              iconColor: deepBrown,
                              title: Formatters.date(n.date),
                              subtitle: [n.notes ?? ''],
                              author: n.authorLabel,
                              canEdit: n.canEdit,
                              onEdit: () => _showNoteSheet(entry: n),
                              onDelete: () => _run(
                                  () => ChildRepository.deleteNote(n.id),
                                  l10n.medAntecedentDeleted),
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoAntecedent,
                    ),
                    _section(
                      icon: Icons.monitor_weight_rounded,
                      title: l10n.medMeasures,
                      addLabel: l10n.medAddMeasure,
                      onAdd: () async {
                        final result = await showAddMeasureDialog(context,
                            childId: widget.child.id);
                        if (result != null) await _load();
                      },
                      tiles: _measures.reversed
                          .map(
                            (m) => _entryTile(
                              icon: Icons.monitor_weight_rounded,
                              iconColor: brown,
                              title: Formatters.date(m.measuredAt),
                              subtitle: [
                                if (m.weight != null)
                                  l10n.medMeasureWeight( '${m.weight}'),
                                if (m.height != null)
                                  l10n.medMeasureHeight( '${m.height}'),
                                if (m.headCircumference != null)
                                  l10n.medMeasureHead(
                                  ' ${m.headCircumference}'),
                                if (m.temperature != null)
                                  l10n.medTemperatureLine(
                                  ' ${m.temperature}'),
                                if (m.oxygenSaturation != null)
                                  l10n.medMeasureSpo2(
                                  ' ${m.oxygenSaturation}'),
                                if (m.bloodPressure != null &&
                                    m.bloodPressure!.isNotEmpty)
                                  l10n.medMeasureBp(m.bloodPressure!),
                              ],
                              author: m.authorLabel,
                              canEdit: m.canEdit,
                              onEdit: () => _showMeasureSheet(m),
                              onDelete: () => _run(
                                  () => ChildRepository.deleteMeasure(m.id),
                                  l10n.medMeasureDeleted),
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoMeasure,
                    ),
                    _section(
                      icon: Icons.folder_rounded,
                      title: l10n.medDocuments,
                      addLabel: l10n.medAddDocument,
                      onAdd: () async {
                        final uploaded = await showDocumentUploadSheet(context,
                            childId: widget.child.id);
                        if (uploaded == true) await _load();
                      },
                      tiles: history.documents
                          .map(
                            (d) => _entryTile(
                              icon: Icons.description_rounded,
                              iconColor: AppColors.sageText,
                              title: d.title ?? l10n.medDocument,
                              subtitle: [
                                d.type ?? '',
                                Formatters.date(d.date),
                              ],
                              author: d.authorLabel,
                              canEdit: d.canEdit,
                              onOpen: () => _openDocument(d),
                              onDelete: () => _run(
                                  () => DocumentRepository.delete(d.id),
                                  l10n.medDocumentDeleted),
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoDocument,
                    ),
                    _section(
                      icon: Icons.medical_information_rounded,
                      title: l10n.medConsultationsDoctor,
                      tiles: history.consultations
                          .map(
                            (c) => _entryTile(
                              icon: Icons.monitor_heart_rounded,
                              iconColor: brown,
                              title: Formatters.dateTime(c.date),
                              subtitle: [
                                _authorLabel(
                                c.authorLabel ?? 'Médecin'),
                                if (c.objective != null &&
                                    c.objective!.isNotEmpty)
                                  l10n.medExamLine(c.objective!),
                                if (c.assessment != null &&
                                    c.assessment!.isNotEmpty)
                                  l10n.medDiagnosisLine(c.assessment!),
                                if (c.plan != null && c.plan!.isNotEmpty)
                                  l10n.medPlanLine(c.plan!),
                                if (c.measurements.isNotEmpty)
                                  l10n.medMeasuresLine(c.measurements.join(' · ')),
                                if (c.prescription != null &&
                                    c.prescription!.isNotEmpty)
                                  l10n.medPrescriptionLine(c.prescription!),
                              ],
                              locked: true,
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoConsultation,
                    ),
                    _section(
                      icon: Icons.medication_rounded,
                      title: l10n.medPrescriptionsDoctor,
                      tiles: history.prescriptions
                          .map(
                            (p) => _entryTile(
                              icon: Icons.medication_rounded,
                              iconColor: AppColors.sageText,
                              title: Formatters.dateTime(p.date),
                              subtitle: [
                                _authorLabel(
                                p.authorLabel ?? 'Médecin'),
                                if (p.itemsText.isNotEmpty) p.itemsText,
                              ],
                              locked: true,
                            ),
                          )
                          .toList(),
                      empty: l10n.medNoPrescription,
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  void _openDocument(DossierDocument doc) {
    if (doc.isImage) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _ImageView(
            title: doc.title ?? context.l10n.medImage,
            loader: () => DocumentRepository.download(doc.id),
          ),
        ),
      );
      return;
    }
    if (doc.isPdf) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PdfViewScreen(
            title: doc.title ?? context.l10n.medDocument,
            loader: () => DocumentRepository.download(doc.id),
          ),
        ),
      );
      return;
    }
    _run(
      () => DocumentDownloader.downloadAndOpen(
        '${DocumentRepository.downloadEndpoint}/${doc.id}/download',
        doc.originalName ?? doc.title ?? 'document',
      ),
      context.l10n.medDownloadStarted,
    );
  }

  Widget _errorCard(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: const TextStyle(color: red, fontSize: 13)),
    );
  }

  Widget _warningBanner(List<String> warnings) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: amber.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const
              Icon(Icons.warning_amber_rounded, color: amber, size: 18),
              const
              SizedBox(width: 8),
              Text(context.l10n.medAttentionPoints,
                  style: const TextStyle(
                      color: amber, fontSize: 14, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          ...warnings.map(
            (w) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('• ${_warningLabel(w)}',
                  style: const TextStyle(color: ink, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _familyCard(Map<String, List<String>> antecedents) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.sage.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const
              Icon(Icons.family_restroom_rounded,
                  color: AppColors.sage, size: 18),
              const
              SizedBox(width: 8),
              Text(l10n.medParentAntecedents,
                  style: const TextStyle(
                      color: AppColors.sageText,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          ...['maman', 'papa'].map((parent) {
            final list = antecedents[parent] ?? const <String>[];
            final label = parent == 'papa' ? l10n.medFather : l10n.medMother;
            final text = list.isEmpty
                ? l10n.medNotFilled
                : (list.length == 1 && list.first == 'Aucune')
                    ? l10n.medNoParentAntecedent
                    : list.where((value) => value != 'Aucune').join(' · ');
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 82,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(parent == 'papa' ? 8 : 16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            parent == 'papa'
                                ? Icons.man_rounded
                                : Icons.woman_rounded,
                            size: 13,
                            color: AppColors.sageText),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.sageText,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(color: ink, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    String? addLabel,
    VoidCallback? onAdd,
    required List<Widget> tiles,
    String? empty,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: brown.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: brown, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: ink, fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              if (addLabel != null && onAdd != null)
                // Nassreddin — short label: the long one squeezed the title into
                // a mid-word wrap ("Observation / s") at phone width.
                Tooltip(
                  message: addLabel,
                  child: TextButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(context.l10n.medAdd,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                    style: TextButton.styleFrom(foregroundColor: deepBrown),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (tiles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(empty ?? context.l10n.medNoData,
                  style: const TextStyle(color: muted, fontSize: 12)),
            )
          else
            ...tiles,
        ],
      ),
    );
  }

  Widget _entryTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<String> subtitle,
    String? author,
    bool canEdit = false,
    bool locked = false,
    VoidCallback? onEdit,
    Future<void> Function()? onDelete,
    VoidCallback? onOpen,
  }) {
    final isParent = author == null || author.toLowerCase() == 'parent';
    // If the server omits/stales `can_edit`, a parent-authored (or unlabelled
    // legacy) entry is still editable by that parent. Doctor entries stay locked.
    final editable = !locked && (canEdit || isParent);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                ...subtitle.where((s) => s.isNotEmpty).map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(s,
                            maxLines: 3,
                            style: const TextStyle(color: muted, fontSize: 12)),
                      ),
                    ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: isParent
                            ? amber.withValues(alpha: 0.12)
                            : brown.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        locked
                            ? '🔒 ${_authorLabel(author ?? 'Médecin')}'
                            : _authorLabel (author ?? 'Parent'),
                        style: TextStyle(
                            color: isParent ? amber : deepBrown,
                            fontSize: 10,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (locked) Padding(
                        padding: const EdgeInsetsDirectional.only(start: 6),
                        child: Text(context.l10n.medNotEditable,
                            style: const TextStyle(color: muted, fontSize: 10)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (editable) ...[
            if (onOpen != null)
              IconButton(
                tooltip: context.l10n.medOpen,
                icon: const Icon(Icons.visibility_rounded,
                    size: 18, color: brown),
                onPressed: onOpen,
              ),
            if (onEdit != null)
              IconButton(
                tooltip: context.l10n.medEdit,
                icon: const Icon(Icons.edit_rounded, size: 18, color: brown),
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                tooltip: context.l10n.medDelete,
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 18, color: red),
                onPressed: () => _confirmDelete(onDelete),
              ),
          ] else if (onOpen != null)
            IconButton(
              tooltip: context.l10n.medOpen,
              icon:
                  const Icon(Icons.visibility_rounded, size: 18, color: brown),
              onPressed: onOpen,
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Future<void> Function() onDelete) async {
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.medDeleteConfirmTitle),
        content: Text(dialogContext.l10n.medDeleteConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogContext.l10n.medCancel)),
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogContext.l10n.medDelete, style: const TextStyle(color: red))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // Await the request so the real server error is shown instead of silently
    // dropping the future when the screen is rebuilt.
    await onDelete();
  }

  Future<void> _showAllergySheet({AllergyItem? allergy}) async {
    final l10n = context.l10n;
    final name = TextEditingController(text: allergy?.name ?? '');
    final notes = TextEditingController(text: allergy?.notes ?? '');
    var severity = allergy?.severity ?? 'faible';
    final saved = await showModalBottomSheet<bool>(
      context: context,
      // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 20),
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  allergy == null
                      ? l10n.medAddAllergy
                      : l10n.medEditAllergy,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 14),
              _field(name, l10n.medAllergyName, Icons.warning_amber_rounded),
              const SizedBox(height: 10), Text(l10n.medSeverity,
                  style: const TextStyle(
                      color: muted, fontSize: 12, fontWeight: FontWeight.w700)),
              Wrap(
                spacing: 8,
                children: ['faible', 'moderee', 'severe']
                    .map(
                      (s) => ChoiceChip(
                        label: Text(_severityLabel(s)),
                        selected: severity == s,
                        onSelected: (_) => setSheetState(() => severity = s),
                        selectedColor: brown.withValues(alpha: 0.2),
                        labelStyle: TextStyle(
                            color: severity == s ? deepBrown : muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              _field(notes, l10n.medNotesOptional, Icons.notes_rounded),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(true),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(context.l10n.medSave),
                  style: primaryButtonStyle(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved != true) return;
    if (name.text.trim().isEmpty) return;
    await _run(
      () => allergy == null
          ? ChildRepository.addAllergy(widget.child.id,
              name: name.text.trim(),
              severity: severity,
              notes: notes.text.trim())
          : ChildRepository.updateAllergy(allergy.id,
              name: name.text.trim(),
              severity: severity,
              notes: notes.text.trim()),
      allergy == null ? l10n.medAllergyAdded : l10n.medAllergyUpdated,
    );
  }

  Future<void> _showNoteSheet(
      {String type = 'observation', DossierEntry? entry}) async {
    final l10n = context.l10n;
    final notes = TextEditingController(text: entry?.notes ?? '');
    DateTime date = DateTime.tryParse(entry?.date ?? '') ?? DateTime.now();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 20),
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  entry == null
                      ? (type == 'antecedent'
                          ? l10n.medAddAntecedent
                          : l10n.medAddObservation)
                      : (entry.type == 'antecedent'
                          ? l10n.medEditAntecedent
                          : l10n.medEditObservation),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_rounded, color: brown),
                title: Text('${date.day}/${date.month}/${date.year}',
                    style: const TextStyle(
                        color: ink, fontSize: 13, fontWeight: FontWeight.w700)),
                trailing: TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setSheetState(() => date = picked);
                    },
                    child: Text(context.l10n.medChange)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: notes,
                maxLines: 5,
                style: const TextStyle(color: ink, fontSize: 14),
                cursorColor: brown,
                decoration: InputDecoration(
                  labelText: l10n.medDescription,
                  labelStyle: const TextStyle(color: muted, fontSize: 13),
                  floatingLabelStyle:
                      const TextStyle(color: deepBrown, fontSize: 13),
                  filled: true,
                  fillColor: cream,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(true),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(context.l10n.medSave),
                  style: primaryButtonStyle(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved != true || notes.text.trim().isEmpty) return;
    final iso = date.toIso8601String();
    await _run(
      () => entry == null
          ? ChildRepository.addNote(widget.child.id,
              type: type, notes: notes.text.trim(), date: iso)
          : ChildRepository.updateNote(entry.id,
              notes: notes.text.trim(), date: iso),
      entry == null ? l10n.medNoteAdded : l10n.medNoteUpdated,
    );
  }

  Future<void> _showMeasureSheet(GrowthMeasurement measure) async {
    final l10n = context.l10n;
    final weight =
        TextEditingController(text: measure.weight?.toString() ?? '');
    final height =
        TextEditingController(text: measure.height?.toString() ?? '');
    final head = TextEditingController(
        text: measure.headCircumference?.toString() ?? '');
    final temp =
        TextEditingController(text: measure.temperature?.toString() ?? '');
    final spo2 = TextEditingController(
        text: measure.oxygenSaturation?.toString() ?? '');
    final bp = TextEditingController(text: measure.bloodPressure ?? '');
    DateTime date = measure.measuredDateTime ?? DateTime.now();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 20),
        child: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setSheetState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.medEditMeasure,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                          weight, l10n.medWeightKg, Icons.monitor_weight_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field(
                          height, l10n.medHeightCm, Icons.straighten_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _field(head, l10n.medHeadCm,
                          Icons.straighten_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field(
                          temp, l10n.medTempC, Icons.thermostat_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                          spo2, l10n.medSpo2, Icons.air_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field(bp, l10n.medBloodPressure,
                          Icons.favorite_border_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const Icon(Icons.calendar_month_rounded, color: brown),
                  title: Text('${date.day}/${date.month}/${date.year}',
                      style: const TextStyle(
                          color: ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                  trailing: TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setSheetState(() => date = picked);
                      },
                      child: Text(context.l10n.medChange)),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(context.l10n.medSave),
                    style: primaryButtonStyle(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (saved != true) return;
    await _run(
      () => ChildRepository.updateMeasure(
        measure.id,
        weight: double.tryParse(weight.text.replaceAll(',', '.')),
        height: double.tryParse(height.text.replaceAll(',', '.')),
        headCircumference: double.tryParse(head.text.replaceAll(',', '.')),
        temperature: double.tryParse(temp.text.replaceAll(',', '.')),
        oxygenSaturation: double.tryParse(spo2.text.replaceAll(',', '.')),
        bloodPressure: bp.text.trim().isEmpty ? null : bp.text.trim(),
        measuredAt: date.toIso8601String(),
      ),
      l10n.medMeasureUpdated,
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: ink, fontSize: 14),
      cursorColor: brown,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: muted, fontSize: 13),
        floatingLabelStyle: const TextStyle(color: deepBrown, fontSize: 13),
        prefixIcon: Icon(icon, color: brown, size: 18),
        filled: true,
        fillColor: cream,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
      ),
    );
  }

  String _severityLabel(String value) {
    final l10n = context.l10n;
    switch (value) {
      case 'moderee':
        return l10n.medSeverityModerate;
      case 'severe':
        return l10n.medSeveritySevere;
      case 'faible':
        return l10n.medSeverityLow;
      default:
        // Unknown server value: show it as received.
        return value.isEmpty ? l10n.medSeverityLow : value;
    }
  }

  /// Display text for an `author_label` sent by the server ('Parent',
  /// 'Médecin' or 'Dr <name>'). The raw value is still used for comparisons.
  String _authorLabel(String author) {
    final l10n = context.l10n;
    final lower = author.toLowerCase();
    if (lower == 'parent') return l10n.medAuthorParent;
    if (lower == 'médecin' || lower == 'medecin') return l10n.medAuthorDoctor;
    if (author.startsWith('Dr ')) {
      return l10n.medDoctorName(author.substring(3));
    }
    return author;
  }

  /// Display text for the French warning flags sent by the server.
  String _warningLabel(String warning) {
    final l10n = context.l10n;
    switch (warning) {
      case 'Poids élevé':
        return l10n.medWeightHigh;
      case 'Poids bas':
        return l10n.medWeightLow;
      case 'Allergie sévère':
        return l10n.medAllergySevere;
      case 'Allergie déclarée':
        return l10n.medAllergyDeclared;
      default:
        return warning;
    }
  }
}

class _ImageView extends StatelessWidget {
  final String title;
  final Future<Uint8List> Function() loader;
  const _ImageView({required this.title, required this.loader});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.stage,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.sageText,
        title: Text(title, overflow: TextOverflow.ellipsis),
      ),
      body: FutureBuilder<Uint8List>(
        future: loader(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.sage));
          }
          if (snapshot.hasError ||
              snapshot.data == null ||
              snapshot.data!.isEmpty) {
            return Center(
              child: Text(context.l10n.medImageError,
                  style: const TextStyle(color: Colors.white70)),
            );
          }
          return InteractiveViewer(
            child: Center(child: Image.memory(snapshot.data!)),
          );
        },
      ),
    );
  }
}
