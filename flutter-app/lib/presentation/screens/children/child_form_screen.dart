import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
import 'package:medcin_app/domain/models/child.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class ChildFormScreen extends StatefulWidget {
  final Child? initial;
  const ChildFormScreen({super.key, this.initial});

  bool get isEditing => initial != null;

  @override
  State<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends State<ChildFormScreen> {
  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  DateTime? _birth;
  String? _gender;
  String? _bloodType;
  String? _photo;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    if (c != null) {
      _first.text = c.firstName;
      _last.text = c.lastName;
      _birth = DateTime.tryParse(c.birthDate ?? '');
      _gender = c.gender;
      _bloodType = c.bloodGroup;
      _photo = c.hasPhoto ? c.photo : null;
    }
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 18),
      lastDate: now,
      initialDate: _birth ?? now.subtract(const Duration(days: 365)),
      helpText: context.l10n.medBirthDate,
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _pickPhoto() async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.sage),
              title: Text(l10n.medPickFromGallery,
                  style: const TextStyle(color: Colors.black, fontSize: 14)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_camera_rounded, color: AppColors.sage),
              title: Text(l10n.medTakePhoto,
                  style: const TextStyle(color: Colors.black, fontSize: 14)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 900,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = 'data:image/jpeg;base64,${base64Encode(bytes)}');
    } catch (_) {
      if (mounted) {
        setState(() => _error = l10n.medImageLoadError);
      }
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    if (_birth == null) {
      setState(() => _error = l10n.medBirthDateRequired);
      return;
    }
    if (_gender == null) {
      setState(() => _error = l10n.medSelectGenderError);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final params = (
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        birthDate: _fmt(_birth!),
        gender: _gender!,
        bloodGroup: _bloodType,
        photo: _photo,
      );
      if (_editing) {
        final updated = await ChildRepository.update(
          widget.initial!.id,
          firstName: params.firstName,
          lastName: params.lastName,
          birthDate: params.birthDate,
          gender: params.gender,
          bloodGroup: params.bloodGroup,
          photo: params.photo,
        );
        if (mounted) Navigator.of(context).pop(updated);
      } else {
        await ChildRepository.create(
          firstName: params.firstName,
          lastName: params.lastName,
          birthDate: params.birthDate,
          gender: params.gender,
          bloodGroup: params.bloodGroup,
          photo: params.photo,
        );
        // Nassreddin — saved: a firm tick before the sheet closes.
        HapticFeedback.mediumImpact();
        if (mounted) Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = _editing
            ? l10n.medUpdateError
            : l10n.medCreateError);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(_editing ? l10n.medEditChild : l10n.medNewChild,
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: _photoPicker()),
            const SizedBox(height: 20),
            TextFormField(
              controller: _first,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: _dec(l10n.medFirstName),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.medFirstNameRequired : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _last,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: _dec(l10n.medLastName),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.medLastNameRequired : null,
            ),
            const SizedBox(height: 22),
            InkWell(
              onTap: _editing ? null : _pickBirth,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: _dec(l10n.medBirthDate,
                    suffix: _editing
                        ? null
                        : const Icon(Icons.calendar_month_rounded,
                            color: AppColors.sage)),
                child: Text(
                  _birth == null ? l10n.medSelectDate : _fmt(_birth!),
                  style: TextStyle(
                      color: _birth == null
                          ? AppColors.textMuted
                          : AppColors.textPrimary),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _fieldLabel(l10n.medGender),
            DropdownButtonFormField<String>(
              initialValue: _gender,
              decoration: _dropdownDec(),
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              selectedItemBuilder: (context) => [
                Text(l10n.medBoy,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 14)),
                Text(l10n.medGirl,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 14)),
              ],
              hint: Text(l10n.medSelectGender,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 14)),
              dropdownColor: AppColors.surface,
              isExpanded: true,
              itemHeight: 48,
              items: [
                DropdownMenuItem(
                    value: 'male',
                    child: Text(l10n.medBoy,
                        style: const TextStyle(color: AppColors.textPrimary))),
                DropdownMenuItem(
                    value: 'female',
                    child: Text(l10n.medGirl,
                        style: const TextStyle(color: AppColors.textPrimary))),
              ],
              onChanged: (v) => setState(() => _gender = v),
            ),
            const SizedBox(height: 20),
            _fieldLabel(l10n.medBloodGroupOptional),
            DropdownButtonFormField<String>(
              initialValue: _bloodType,
              decoration: _dropdownDec(),
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              selectedItemBuilder: (context) => _bloodTypes
                  .map((b) => Text(b,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 14)))
                  .toList(),
              hint: Text(l10n.medSelectBloodGroup,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 14)),
              dropdownColor: AppColors.surface,
              isExpanded: true,
              itemHeight: 48,
              items: _bloodTypes
                  .map((b) => DropdownMenuItem(
                      value: b,
                      child: Text(b,
                          style:
                              const TextStyle(color: AppColors.textPrimary))))
                  .toList(),
              onChanged: (v) => setState(() => _bloodType = v),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!,
                  style: const TextStyle(
                      color: AppColors.danger, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                    : const Icon(Icons.check_rounded, size: 20),
                label: Text(_saving
                    ? (_editing ? l10n.medSaving : l10n.medCreating)
                    : (_editing ? l10n.medSave : l10n.medCreateProfile)),
                style: primaryButtonStyle(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (!_editing)
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.hourglass_top_rounded,
                        color: AppColors.warning, size: 16),
                    const SizedBox(width: 6),
                    Text(l10n.medDoctorValidationRequired,
                        style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker() {
    final photo = _photo;
    Widget child;
    if (photo == null) {
      child = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_a_photo_rounded, color: AppColors.sage, size: 30),
          const SizedBox(height: 6),
          Text(context.l10n.medPhoto,
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      );
    } else if (photo.contains('data:image')) {
      child = ClipOval(
        child: Image.memory(
          _decodePhoto(photo),
          fit: BoxFit.cover,
          width: 116,
          height: 116,
          errorBuilder: (context, error, stack) =>
              const Icon(Icons.person_rounded, color: AppColors.sage, size: 40),
        ),
      );
    } else {
      child = ClipOval(
        child: Image.network(
          photo,
          fit: BoxFit.cover,
          width: 116,
          height: 116,
          errorBuilder: (context, error, stack) =>
              const Icon(Icons.person_rounded, color: AppColors.sage, size: 40),
        ),
      );
    }
    return GestureDetector(
      onTap: _pickPhoto,
      child: Stack(
        children: [
          Container(
            width: 116,
            height: 116,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.sage.withValues(alpha: 0.1),
              border: Border.all(color: AppColors.sage, width: 2),
            ),
            child: child,
          ),
          PositionedDirectional(
            end: 2,
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.sage,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Uint8List _decodePhoto(String dataUri) {
    try {
      return Uint8List.fromList(
          base64Decode(dataUri.substring(dataUri.indexOf(',') + 1)));
    } catch (_) {
      return Uint8List(0);
    }
  }

  InputDecoration _dec(String label, {Widget? suffix}) {
    const labelColor = AppColors.textSecondary;
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: labelColor),
      floatingLabelStyle: const TextStyle(color: AppColors.sageText),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.sage, width: 1.5)),
    );
  }

  /// Label drawn above the field instead of inside it. InputDecorator cannot
  /// reliably float a label on a dropdown, which made it sit on top of the
  /// selected value; keeping them separate removes the overlap completely.
  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  /// Brown dropdown field with white text and no internal label.
  // Nassreddin — light field like the text inputs above: the forest fill
  // clashed with the white fields and its white items were unreadable on the
  // white menu (seen on web, 2026-11-28).
  InputDecoration _dropdownDec() {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide.none,
    );
    return const InputDecoration(
      hintStyle: TextStyle(color: AppColors.textSecondary),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: AppColors.sage, width: 1.5),
      ),
    );
  }
}
