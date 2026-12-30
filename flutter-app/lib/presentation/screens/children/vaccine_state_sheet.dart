import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/vaccination_repository.dart';
import 'package:medcin_app/domain/models/vaccination.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/utils/formatters.dart';

Future<bool?> showVaccineStateSheet(
  BuildContext context, {
  required int childId,
  required VaccineScheduleItem item,
  required List<Vaccination> vaccinations,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => VaccineStateSheet(
      childId: childId,
      item: item,
      vaccinations: vaccinations,
    ),
  );
}

class VaccineStateSheet extends StatefulWidget {
  final int childId;
  final VaccineScheduleItem item;
  final List<Vaccination> vaccinations;
  const VaccineStateSheet({
    super.key,
    required this.childId,
    required this.item,
    required this.vaccinations,
  });

  @override
  State<VaccineStateSheet> createState() => _VaccineStateSheetState();
}

class _VaccineStateSheetState extends State<VaccineStateSheet> {
  late bool _done;
  late DateTime _date;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _done = widget.item.isDone;
    final record = findVaccinationForScheduleItem(
      widget.item,
      widget.vaccinations,
      administered: true,
    );
    _date = record?.administeredDateTime ?? DateTime.now();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 16),
      lastDate: DateTime.now(),
      initialDate: _date.isAfter(DateTime.now()) ? DateTime.now() : _date,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_done) {
        await VaccinationRepository.setScheduleDone(
          childId: widget.childId,
          item: widget.item,
          vaccinations: widget.vaccinations,
          date: _date,
        );
      } else if (widget.item.isDone) {
        await VaccinationRepository.setScheduleNotDone(
          item: widget.item,
          vaccinations: widget.vaccinations,
        );
      }
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.kidSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = widget.item;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.kidVaccineState,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${s.vaccine} · ${s.dose}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.sageText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              s.age,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.kidVaccineStateHint,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _StateTile(
                    selected: _done,
                    color: AppColors.sage,
                    icon: Icons.check_circle_rounded,
                    label: l10n.kidScheduleDone,
                    hint: l10n.kidVaccineDoneHint,
                    onTap: () => setState(() => _done = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StateTile(
                    selected: !_done,
                    color: AppColors.danger,
                    icon: Icons.cancel_rounded,
                    label: l10n.kidVaccineNotDone,
                    hint: l10n.kidVaccineNotDoneHint,
                    onTap: () => setState(() => _done = false),
                  ),
                ),
              ],
            ),
            if (_done) ...[
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.kidAdministeredDate,
                    filled: true,
                    fillColor: AppColors.recess.withValues(alpha: 0.8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          Formatters.date(
                            '${_date.year.toString().padLeft(4, '0')}-'
                            '${_date.month.toString().padLeft(2, '0')}-'
                            '${_date.day.toString().padLeft(2, '0')}',
                          ),
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                      const Icon(Icons.calendar_today_rounded,
                          size: 18, color: AppColors.sageText),
                    ],
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: primaryButtonStyle(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(l10n.kidSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StateTile extends StatelessWidget {
  final bool selected;
  final Color color;
  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  const _StateTile({
    required this.selected,
    required this.color,
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.12)
              : AppColors.recess.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : AppColors.textMuted),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: selected ? color : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
