import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/domain/models/medical_history.dart';
import 'package:medcin_app/utils/formatters.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class MedicalHistoryScreen extends StatefulWidget {
  final int childId;
  const MedicalHistoryScreen({super.key, required this.childId});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  // Stored values sent to the API: keep them in French. [_conditionLabel]
  // gives the text shown to the parent.
  static const _parentConditions = <String>[
    'Aucune',
    'Hypertension (tension)',
    'Diabète',
    'Asthme',
    'Allergies',
    'Maladie cardiaque',
    'Cholestérol',
    'Maladie rénale',
    'Cancer',
  ];

  static const _familyParents = <String>['maman', 'papa'];

  MedicalHistory? _history;
  bool _loading = true;
  String? _error;
  final Map<String, Set<String>> _familySelected = {
    'maman': <String>{},
    'papa': <String>{},
  };
  final Map<String, List<String>> _familySaved = {
    'maman': <String>[],
    'papa': <String>[],
  };
  final Map<String, TextEditingController> _familyOther = {
    'maman': TextEditingController(),
    'papa': TextEditingController(),
  };
  String _activeFamilyParent = 'maman';
  bool _editingFamily = false;
  bool _savingFamily = false;
  String? _familyError;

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
      final history = await ChildRepository.medicalHistory(widget.childId);
      if (mounted) {
        setState(() {
          _history = history;
          _syncFamily(history);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    for (final controller in _familyOther.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncFamily(MedicalHistory history) {
    final normalized = history.child?.normalizeParentAntecedents ??
        const {'maman': <String>[], 'papa': <String>[]};
    var empty = true;
    for (final parent in _familyParents) {
      final saved = List<String>.from(normalized[parent] ?? const <String>[]);
      _familySaved[parent] = saved;
      _familySelected[parent] = saved.toSet();
      _familyOther[parent]!.clear();
      if (saved.isNotEmpty) empty = false;
    }
    _activeFamilyParent = 'maman';
    _editingFamily = empty;
  }

  List<String> _familyChipOptions(String parent) {
    final options = <String>[..._parentConditions];
    final values = <String>[
      ...?_familySaved[parent],
      ...?_familySelected[parent],
    ];
    for (final value in values) {
      if (value.trim().isNotEmpty && !options.contains(value)) {
        options.add(value);
      }
    }
    return options;
  }

  void _addFamilyDraft() {
    final controller = _familyOther[_activeFamilyParent]!;
    final parts = controller.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty);
    if (parts.isEmpty) return;
    setState(() {
      _familyError = null;
      final selected = _familySelected[_activeFamilyParent]!;
      selected.remove('Aucune');
      selected.addAll(parts);
      controller.clear();
    });
  }

  void _startEditingFamily() {
    setState(() {
      for (final parent in _familyParents) {
        _familySelected[parent]!
          ..clear()
          ..addAll(_familySaved[parent] ?? const <String>[]);
        _familyOther[parent]!.text = '';
      }
      _activeFamilyParent = 'maman';
      _familyError = null;
      _editingFamily = true;
    });
  }

  void _cancelFamily() {
    setState(() {
      _familyError = null;
      _editingFamily = false;
      for (final parent in _familyParents) {
        _familySelected[parent]!
          ..clear()
          ..addAll(_familySaved[parent] ?? const <String>[]);
        _familyOther[parent]!.text = '';
      }
      _activeFamilyParent = 'maman';
    });
  }

  void _toggleFamily(String value, bool selected) {
    setState(() {
      _familyError = null;
      final current = _familySelected[_activeFamilyParent]!;
      if (value == 'Aucune') {
        if (selected) {
          current
            ..clear()
            ..add('Aucune');
          _familyOther[_activeFamilyParent]!.clear();
        } else {
          current.remove('Aucune');
        }
      } else if (selected) {
        current.remove('Aucune');
        current.add(value);
      } else {
        current.remove(value);
      }
    });
  }

  Future<void> _saveFamily() async {
    final l10n = context.l10n;
    final values = <String, List<String>>{};
    for (final parent in _familyParents) {
      final list = <String>[...?_familySelected[parent]];
      for (final extra in _familyOther[parent]!.text.split(',')) {
        final value = extra.trim();
        if (value.isNotEmpty && !list.contains(value)) list.add(value);
      }
      if (list.contains('Aucune') && list.length > 1) {
        list.remove('Aucune');
      }
      values[parent] = list;
    }
    if (!values.values.any((list) => list.isNotEmpty)) {
      setState(() => _familyError = l10n.medFamilyNoneError);
      return;
    }

    setState(() {
      _savingFamily = true;
      _familyError = null;
    });
    try {
      await ChildRepository.updateParentAntecedents(widget.childId, values);
      if (!mounted) return;
      setState(() {
        for (final parent in _familyParents) {
          final saved = List<String>.from(values[parent]!);
          _familySaved[parent] = saved;
          _familySelected[parent] = saved.toSet();
          _familyOther[parent]!.clear();
        }
        _editingFamily = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.medParentAntecedentsSaved),
          backgroundColor: AppColors.sage,
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _familyError = e.toString());
    } finally {
      if (mounted) setState(() => _savingFamily = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.sage))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.sage,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_error!,
                          style: const TextStyle(color: AppColors.danger)),
                    ),
                  _parentAntecedentsCard(),
                  if (_history?.isEmpty ?? true)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 80),
                      child: Center(
                        child: Text(
                          l10n.medHistoryEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    ),
                  if ((_history?.consultations.isNotEmpty ?? false))
                    _section(
                      Icons.medical_information_rounded,
                      l10n.medConsultations,
                      _history!.consultations
                          .map((c) => _EventTile(
                                icon: Icons.favorite_rounded,
                                color: AppColors.sage,
                                date: Formatters.date(c.date),
                                title: _doctor(c.doctorName) ?? l10n.medConsultation,
                                lines: _consultLines(c),
                              ))
                          .toList(),
                    ),
                  if ((_history?.prescriptions.isNotEmpty ?? false))
                    _section(
                      Icons.medication_rounded,
                      l10n.medPrescriptions,
                      _history!.prescriptions
                          .map((p) => _EventTile(
                                icon: Icons.medication_rounded,
                                color: AppColors.sage,
                                date: Formatters.date(p.date),
                                title: l10n.medPrescription,
                                lines: [
                                  if (p.itemsText.isNotEmpty) p.itemsText,
                                  if (_doctor(p.doctorName) != null)
                                    _doctor(p.doctorName)!,
                                ],
                              ))
                          .toList(),
                    ),
                  if ((_history?.treatments.isNotEmpty ?? false))
                    _section(
                      Icons.healing_rounded,
                      l10n.medTreatments,
                      _history!.treatments
                          .map((t) => _EventTile(
                                icon: Icons.healing_rounded,
                                color: AppColors.amber,
                                date: Formatters.date(t.date),
                                title: t.type ?? l10n.medTreatment,
                                lines: [
                                  if (t.plan != null && t.plan!.isNotEmpty)
                                    t.plan!,
                                  if (t.notes != null && t.notes!.isNotEmpty)
                                    t.notes!,
                                  if (_doctor(t.doctorName) != null)
                                    _doctor(t.doctorName)!,
                                ],
                              ))
                          .toList(),
                    ),
                  if ((_history?.allergies.isNotEmpty ?? false))
                    _section(
                      Icons.warning_amber_rounded,
                      l10n.medAllergies,
                      _history!.allergies
                          .map((a) => _EventTile(
                                icon: Icons.warning_amber_rounded,
                                color: AppColors.danger,
                                date: null,
                                title: a.name ?? l10n.medAllergy,
                                lines: [
                                  if (a.severity != null &&
                                      a.severity!.isNotEmpty)
                                    l10n.medSeverityLine(_severityLabel(a.severity!)),
                                  if (a.notes != null && a.notes!.isNotEmpty)
                                    a.notes!,
                                ],
                              ))
                          .toList(),
                    ),
                  if ((_history?.antecedents.isNotEmpty ?? false))
                    _section(
                      Icons.history_rounded,
                      l10n.medChildAntecedents,
                      _history!.antecedents
                          .map((n) => _EventTile(
                                icon: Icons.history_rounded,
                                color: AppColors.sage,
                                date: Formatters.date(n.date),
                                title: l10n.medAntecedent,
                                lines: [
                                  if (n.notes != null && n.notes!.isNotEmpty)
                                    n.notes!,
                                  if (n.authorLabel != null &&
                                      n.authorLabel!.isNotEmpty)
                                    l10n.medDeclaredBy(_authorLabel(n.authorLabel!)),
                                ],
                              ))
                          .toList(),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _parentAntecedentsCard() {
    final l10n = context.l10n;
    final hasSaved = _familyParents.any(
        (parent) => _familySaved[parent]?.isNotEmpty ?? false);
    final editing = _editingFamily || !hasSaved;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.sage.withValues(alpha: 0.22)),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.family_restroom_rounded,
                    color: AppColors.sage, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.medParentAntecedents,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sageText)),
                    const SizedBox(height: 2),
                    Text(
                      editing
                          ? l10n.medFamilyHelpEditing
                          : l10n.medFamilyHelpSaved,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (!editing)
                TextButton.icon(
                  onPressed: _startEditingFamily,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.sageText,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: Text(l10n.medEdit,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (editing) ..._familyEditor() else ..._familySummary(),
        ],
      ),
    );
  }

  String _parentLabel(String parent) {
    final l10n = context.l10n;
    return parent == 'papa' ? l10n.medFather : l10n.medMother;
  }

  IconData _parentIcon(String parent) =>
      parent == 'papa' ? Icons.man_rounded : Icons.woman_rounded;

  Widget _parentBadge(String parent) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: parent == 'papa' ? 0.10 : 0.20),
        borderRadius: BorderRadius.circular(parent == 'papa' ? 9 : 17),
        border: Border.all(color: AppColors.sage.withValues(alpha: 0.28)),
      ),
      child: Icon(_parentIcon(parent), size: 18, color: AppColors.sageText),
    );
  }

  List<Widget> _familySummary() {
    final l10n = context.l10n;
    return _familyParents.map((parent) {
      final list = _familySaved[parent] ?? const <String>[];
      Widget body;
      if (list.isEmpty) {
        body = Text(
          l10n.medNotFilled,
          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
        );
      } else if (list.length == 1 && list.first == 'Aucune') {
        body = Text(
          l10n.medNoParentAntecedent,
          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
        );
      } else {
        body = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: list
              .where((value) => value != 'Aucune')
              .map((value) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                          parent == 'papa' ? 10 : 30),
                      border: Border.all(
                          color: AppColors.sage.withValues(alpha: 0.30)),
                    ),
                    child: Text(
                      _conditionLabel(value),
                      style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.sageText,
                          fontWeight: FontWeight.w600),
                    ),
                  ))
              .toList(),
        );
      }
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.sage
              .withValues(alpha: parent == 'papa' ? 0.05 : 0.09),
          borderRadius:
              BorderRadius.circular(parent == 'papa' ? 12 : 22),
          border: Border.all(
            color: AppColors.sage
                .withValues(alpha: parent == 'papa' ? 0.18 : 0.30),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _parentBadge(parent),
                const SizedBox(width: 10),
                Text(
                  _parentLabel(parent),
                  style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.sageText),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 2),
              child: body,
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _familyEditor() {
    final l10n = context.l10n;
    final options = _familyChipOptions(_activeFamilyParent);
    final selectedSet = _familySelected[_activeFamilyParent]!;
    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.sage.withValues(alpha: 0.08),
              AppColors.sage.withValues(alpha: 0.18),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.sage.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            key: const ValueKey('family-parent-dropdown'),
            value: _activeFamilyParent,
            isExpanded: true,
            itemHeight: 64,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: AppColors.sageText, size: 24),
            selectedItemBuilder: (context) => _familyParents
                .map((parent) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        children: [
                          _parentBadge(parent),
                          const SizedBox(width: 10),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_parentLabel(parent),
                                  style: const TextStyle(
                                      color: AppColors.sageText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800)),
                              Text(l10n.medParentAntecedents,
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ],
                      ),
                    ))
                .toList(),
            items: _familyParents.map((parent) {
              final active = _activeFamilyParent == parent;
              return DropdownMenuItem<String>(
                key: ValueKey('family-parent-option-$parent'),
                value: parent,
                child: Row(
                  children: [
                    _parentBadge(parent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_parentLabel(parent),
                              style: TextStyle(
                                  color: AppColors.sageText,
                                  fontSize: 14,
                                  fontWeight: active
                                      ? FontWeight.w800
                                      : FontWeight.w600)),
                          Text(l10n.medParentAntecedents,
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11)),
                        ],
                      ),
                    ),
                    if (active)
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.sage, size: 18),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _familyError = null;
                _activeFamilyParent = value;
              });
            },
          ),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: options.map((condition) {
          final selected = selectedSet.contains(condition);
          return FilterChip(
            label: Text(_conditionLabel(condition)),
            selected: selected,
            onSelected: (value) => _toggleFamily(condition, value),
            backgroundColor: AppColors.canvas,
            selectedColor: AppColors.sage.withValues(alpha: 0.20),
            checkmarkColor: AppColors.sageText,
            side:
                BorderSide(color: selected ? AppColors.sage : AppColors.border),
            labelStyle: TextStyle(
              fontSize: 12,
              color: selected ? AppColors.sageText : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _familyOther[_activeFamilyParent],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _addFamilyDraft(),
        onChanged: (_) {
          if (_familyError != null) {
            setState(() => _familyError = null);
          }
        },
        decoration: InputDecoration(
          hintText: l10n.medOtherAntecedentHint,
          hintStyle:
              const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.canvas,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          suffixIcon: TextButton(
            onPressed: _addFamilyDraft,
            style: TextButton.styleFrom(foregroundColor: AppColors.sageText),
            child: Text(l10n.medAdd,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      if (_familyError != null) ...[
        const SizedBox(height: 8),
        Text(_familyError!,
            style: const TextStyle(color: AppColors.danger, fontSize: 12)),
      ],
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_familyParents.any(
              (parent) => _familySaved[parent]?.isNotEmpty ?? false)) ...[
            TextButton(
              onPressed: _savingFamily ? null : _cancelFamily,
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary),
              child: Text(l10n.medCancel),
            ),
            const SizedBox(width: 8),
          ],
          FilledButton.icon(
            onPressed: _savingFamily ? null : _saveFamily,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sage,
              foregroundColor: Colors.white,
              // Nassreddin — the app theme makes buttons full width
              // (`Size.fromHeight`), which is an infinite minimum width:
              // inside a Row that breaks layout ("Cannot hit test a render
              // box with no size" on hover). Cap it for this compact row.
              minimumSize: const Size(0, 46),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: _savingFamily
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.check_rounded, size: 18),
            label: Text(l10n.medSave,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ];
  }

  String? _doctor(String? name) {
    if (name == null || name.isEmpty) return null;
    return context.l10n.medDoctorName(name);
  }

  /// Display text for a stored parent condition; free-text entries typed by
  /// the parent are shown as written.
  String _conditionLabel(String value) {
    final l10n = context.l10n;
    switch (value) {
      case 'Aucune':
        return l10n.medCondNone;
      case 'Hypertension (tension)':
        return l10n.medCondHypertension;
      case 'Diabète':
        return l10n.medCondDiabetes;
      case 'Asthme':
        return l10n.medCondAsthma;
      case 'Allergies':
        return l10n.medAllergies;
      case 'Maladie cardiaque':
        return l10n.medCondHeart;
      case 'Cholestérol':
        return l10n.medCondCholesterol;
      case 'Maladie rénale':
        return l10n.medCondKidney;
      case 'Cancer':
        return l10n.medCondCancer;
      default:
        return value;
    }
  }

  /// Display text for the allergy severity value stored by the API.
  String _severityLabel(String value) {
    final l10n = context.l10n;
    switch (value) {
      case 'faible':
        return l10n.medSeverityLow;
      case 'moderee':
        return l10n.medSeverityModerate;
      case 'severe':
        return l10n.medSeveritySevere;
      default:
        return value;
    }
  }

  /// Display text for an `author_label` from the server ('Parent',
  /// 'Médecin' or 'Dr <name>').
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

  List<String> _consultLines(Consultation c) {
    final l10n = context.l10n;
    final lines = <String>[
      if (c.objective != null && c.objective!.isNotEmpty)
        l10n.medExamLine(c.objective!),
      if (c.assessment != null && c.assessment!.isNotEmpty) c.assessment!,
      if (c.notes != null && c.notes!.isNotEmpty) c.notes!,
      if (c.plan != null && c.plan!.isNotEmpty) l10n.medPlanLine(c.plan!),
      if (c.measurements.isNotEmpty)
        l10n.medMeasuresLine(c.measurements.join(' · ')),
      if (c.prescription != null && c.prescription!.isNotEmpty)
        l10n.medPrescriptionLine(c.prescription!),
      if (_doctor(c.doctorName) != null) _doctor(c.doctorName)!,
    ];
    return lines.isEmpty ? [l10n.medConsultation] : lines;
  }

  Widget _section(IconData headerIcon, String title, List<Widget> tiles) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(headerIcon, color: AppColors.sage, size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.sageText)),
            ],
          ),
          const SizedBox(height: 10),
          _Timeline(children: tiles),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final List<Widget> children;
  const _Timeline({required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (var i = 0; i < children.length; i++)
          _timelineRow(
            child: children[i],
            isLast: i == children.length - 1,
          ),
      ],
    );
  }

  Widget _timelineRow({required Widget child, required bool isLast}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 18),
                  decoration: const BoxDecoration(
                    color: AppColors.sage,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: const BoxDecoration(color: AppColors.sage),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String? date;
  final String title;
  final List<String> lines;

  const _EventTile({
    required this.icon,
    required this.color,
    required this.title,
    this.date,
    this.lines = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (date != null && date!.isNotEmpty)
                  Text(date!,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11.5)),
                if (date != null && date!.isNotEmpty) const SizedBox(height: 2),
                Text(title,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  for (final line in lines)
                    if (line.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(line,
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5)),
                      ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
