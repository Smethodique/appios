import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/domain/models/growth_measurement.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

typedef MeasureLogResult = ({
  GrowthMeasurement measurement,
  List<String> warnings
});

Future<MeasureLogResult?> showAddMeasureDialog(
  BuildContext context, {
  required int childId,
}) {
  return showModalBottomSheet<MeasureLogResult>(
    context: context,
    // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => AddMeasureDialog(childId: childId),
  );
}

class AddMeasureDialog extends StatefulWidget {
  final int childId;
  const AddMeasureDialog({super.key, required this.childId});

  @override
  State<AddMeasureDialog> createState() => _AddMeasureDialogState();
}

class _AddMeasureDialogState extends State<AddMeasureDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _head = TextEditingController();
  final _temp = TextEditingController();
  final _spo2 = TextEditingController();
  final _bp = TextEditingController();
  DateTime? _date;
  bool _saving = false;
  String? _error;

  static const Color _brown = AppColors.sage;
  static const Color _ink = AppColors.textPrimary;
  static const Color _muted = AppColors.textSecondary;
  static const Color _deepBrown = AppColors.forest;
  static const TextStyle _inputStyle =
      TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600);

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
  }

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    _head.dispose();
    _temp.dispose();
    _spo2.dispose();
    _bp.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 16),
      lastDate: DateTime.now(),
      initialDate: _date ?? DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  double? _parse(String? v) {
    final t = (v ?? '').trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await ChildRepository.logMeasure(
        widget.childId,
        weight: _parse(_weight.text),
        height: _parse(_height.text),
        headCircumference: _parse(_head.text),
        temperature: _parse(_temp.text),
        oxygenSaturation: _parse(_spo2.text),
        bloodPressure: _bp.text.trim().isEmpty ? null : _bp.text.trim(),
        measuredAt: _fmt(_date!),
      );
      if (mounted) Navigator.of(context).pop(result);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.kidSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.monitor_weight_rounded,
                        color: AppColors.sage),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(context.l10n.kidNewMeasure,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weight,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: _inputStyle,
                      cursorColor: _brown,
                      decoration: _dec(context.l10n.kidWeightKg),
                      validator: (v) => _validate(v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _height,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: _inputStyle,
                      cursorColor: _brown,
                      decoration: _dec(context.l10n.kidHeightCm),
                      validator: (v) => _validate(v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _head,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: _inputStyle,
                      cursorColor: _brown,
                      decoration: _dec(context.l10n.kidHeadCm),
                      validator: (v) => _validate(v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _temp,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: _inputStyle,
                      cursorColor: _brown,
                      decoration: _dec(context.l10n.kidTemperatureC),
                      validator: (v) => _validate(v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _spo2,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: _inputStyle,
                      cursorColor: _brown,
                      decoration: _dec(context.l10n.kidSpo2Percent),
                      validator: (v) => _validate(v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _bp,
                      textInputAction: TextInputAction.done,
                      style: _inputStyle,
                      cursorColor: _brown,
                      decoration: _dec(context.l10n.kidBloodPressure),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: _dec(context.l10n.kidMeasureDate),
                  baseStyle: _inputStyle,
                  child: Text(_fmt(_date!), style: _inputStyle),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: const TextStyle(
                        color: AppColors.danger, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: primaryButtonStyle(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : Text(context.l10n.kidSave),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validate(String? v) {
    if ((v ?? '').trim().isEmpty) return null;
    return _parse(v) != null ? null : context.l10n.kidInvalidValue;
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _muted, fontSize: 13),
      floatingLabelStyle: const TextStyle(
          color: _deepBrown, fontSize: 13, fontWeight: FontWeight.w700),
      hintStyle: const TextStyle(color: _muted, fontSize: 14),
      filled: true,
      fillColor: AppColors.recess.withValues(alpha: 0.8),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.sage, width: 1.5)),
    );
  }
}
