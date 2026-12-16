import 'package:flutter/material.dart';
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

  MedicalHistory? _history;
  bool _loading = true;
  String? _error;
  final Set<String> _familySelected = <String>{};
  final TextEditingController _familyOther = TextEditingController();
  List<String> _familySaved = <String>[];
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
    _familyOther.dispose();
    super.dispose();
  }

  void _syncFamily(MedicalHistory history) {
    _familySelected.clear();
    final saved = <String>[];
    for (final raw in history.child?.parentAntecedents ?? const <String>[]) {
      final value = raw.trim();
      if (value.isEmpty) continue;
      saved.add(value);
      _familySelected.add(value);
    }
    _familyOther.text = '';
    _familySaved = saved;
    _editingFamily = saved.isEmpty;
  }

  List<String> get _familyChipOptions {
    final options = <String>[..._parentConditions];
    for (final value in [..._familySaved, ..._familySelected]) {
      if (value.trim().isNotEmpty && !options.contains(value)) {
        options.add(value);
      }
    }
    return options;
  }

  void _addFamilyDraft() {
    final parts = _familyOther.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty);
    if (parts.isEmpty) return;
    setState(() {
      _familyError = null;
      _familySelected.remove('Aucune');
      _familySelected.addAll(parts);
      _familyOther.clear();
    });
  }

  void _startEditingFamily() {
    setState(() {
      _familySelected
        ..clear()
        ..addAll(_familySaved);
      _familyOther.text = '';
      _familyError = null;
      _editingFamily = true;
    });
  }

  void _cancelFamily() {
    setState(() {
      _familyError = null;
      _editingFamily = false;
      _familySelected
        ..clear()
        ..addAll(_familySaved);
      _familyOther.text = '';
    });
  }

  void _toggleFamily(String value, bool selected) {
    setState(() {
      _familyError = null;
      if (value == 'Aucune') {
        if (selected) {
          _familySelected
            ..clear()
            ..add('Aucune');
          _familyOther.clear();
        } else {
          _familySelected.remove('Aucune');
        }
      } else if (selected) {
        _familySelected.remove('Aucune');
        _familySelected.add(value);
      } else {
        _familySelected.remove(value);
      }
    });
  }

  Future<void> _saveFamily() async {
    final values = <String>[..._familySelected];
    for (final extra in _familyOther.text.split(',')) {
      final value = extra.trim();
      if (value.isNotEmpty && !values.contains(value)) values.add(value);
    }
    if (values.contains('Aucune') && values.length > 1) {
      values.remove('Aucune');
    }
    if (values.isEmpty) {
      setState(() =>
          _familyError = "Coche « Aucune » si le parent n'a aucun antécédent.");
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
        _familySaved = List<String>.from(values);
        _familySelected
          ..clear()
          ..addAll(values);
        _familyOther.clear();
        _editingFamily = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Antécédents du parent enregistrés.'),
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
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(
                        child: Text(
                          'Aucun antécédent médical pour le moment.\nLes consultations, ordonnances et allergies apparaîtront ici.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    ),
                  if ((_history?.consultations.isNotEmpty ?? false))
                    _section(
                      Icons.medical_information_rounded,
                      'Consultations',
                      _history!.consultations
                          .map((c) => _EventTile(
                                icon: Icons.favorite_rounded,
                                color: AppColors.sage,
                                date: Formatters.date(c.date),
                                title: _doctor(c.doctorName) ?? 'Consultation',
                                lines: _consultLines(c),
                              ))
                          .toList(),
                    ),
                  if ((_history?.prescriptions.isNotEmpty ?? false))
                    _section(
                      Icons.medication_rounded,
                      'Ordonnances',
                      _history!.prescriptions
                          .map((p) => _EventTile(
                                icon: Icons.medication_rounded,
                                color: AppColors.sage,
                                date: Formatters.date(p.date),
                                title:
                                    'Prescription${p.itemsText.isNotEmpty ? '' : ''}',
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
                      'Traitements',
                      _history!.treatments
                          .map((t) => _EventTile(
                                icon: Icons.healing_rounded,
                                color: AppColors.amber,
                                date: Formatters.date(t.date),
                                title: t.type ?? 'Traitement',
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
                      'Allergies',
                      _history!.allergies
                          .map((a) => _EventTile(
                                icon: Icons.warning_amber_rounded,
                                color: AppColors.danger,
                                date: null,
                                title: a.name ?? 'Allergie',
                                lines: [
                                  if (a.severity != null &&
                                      a.severity!.isNotEmpty)
                                    'Sévérité : ${a.severity}',
                                  if (a.notes != null && a.notes!.isNotEmpty)
                                    a.notes!,
                                ],
                              ))
                          .toList(),
                    ),
                  if ((_history?.antecedents.isNotEmpty ?? false))
                    _section(
                      Icons.history_rounded,
                      "Antécédents de l'enfant",
                      _history!.antecedents
                          .map((n) => _EventTile(
                                icon: Icons.history_rounded,
                                color: AppColors.sage,
                                date: Formatters.date(n.date),
                                title: 'Antécédent',
                                lines: [
                                  if (n.notes != null && n.notes!.isNotEmpty)
                                    n.notes!,
                                  if (n.authorLabel != null &&
                                      n.authorLabel!.isNotEmpty)
                                    'Déclaré par ${n.authorLabel}',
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
    final editing = _editingFamily || _familySaved.isEmpty;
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
                    const Text('Antécédents du parent',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sageText)),
                    const SizedBox(height: 2),
                    Text(
                      editing
                          ? 'Coche les antécédents présents dans la famille. Coche « Aucune » si rien.'
                          : 'Antécédents enregistrés pour la famille.',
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
                  label: const Text('Modifier',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (editing) ..._familyEditor() else ..._familySummary(),
        ],
      ),
    );
  }

  List<Widget> _familySummary() {
    if (_familySaved.length == 1 && _familySaved.first == 'Aucune') {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.sage.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Aucun antécédent familial déclaré.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ];
    }

    final items = _familySaved.where((value) => value != 'Aucune').toList();
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items
            .map((value) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.sage.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: AppColors.sage.withValues(alpha: 0.30)),
                  ),
                  child: Text(
                    value,
                    style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.sageText,
                        fontWeight: FontWeight.w600),
                  ),
                ))
            .toList(),
      ),
    ];
  }

  List<Widget> _familyEditor() {
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _familyChipOptions.map((condition) {
          final selected = _familySelected.contains(condition);
          return FilterChip(
            label: Text(condition),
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
        controller: _familyOther,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _addFamilyDraft(),
        onChanged: (_) {
          if (_familyError != null) {
            setState(() => _familyError = null);
          }
        },
        decoration: InputDecoration(
          hintText: 'Autre antécédent (facultatif)',
          hintStyle:
              const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.canvas,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          suffixIcon: TextButton(
            onPressed: _addFamilyDraft,
            style: TextButton.styleFrom(foregroundColor: AppColors.sageText),
            child: const Text('Ajouter',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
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
          if (_familySaved.isNotEmpty) ...[
            TextButton(
              onPressed: _savingFamily ? null : _cancelFamily,
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary),
              child: const Text('Annuler'),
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
            label: const Text('Enregistrer',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ];
  }

  String? _doctor(String? name) {
    if (name == null || name.isEmpty) return null;
    return 'Dr $name';
  }

  List<String> _consultLines(Consultation c) {
    final lines = <String>[
      if (c.objective != null && c.objective!.isNotEmpty)
        'Examen : ${c.objective}',
      if (c.assessment != null && c.assessment!.isNotEmpty) c.assessment!,
      if (c.notes != null && c.notes!.isNotEmpty) c.notes!,
      if (c.plan != null && c.plan!.isNotEmpty) 'Plan : ${c.plan}',
      if (c.measurements.isNotEmpty)
        'Mesures : ${c.measurements.join(' · ')}',
      if (c.prescription != null && c.prescription!.isNotEmpty)
        'Ordonnance : ${c.prescription}',
      if (_doctor(c.doctorName) != null) _doctor(c.doctorName)!,
    ];
    return lines.isEmpty ? ['Consultation'] : lines;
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
