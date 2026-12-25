import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/data/repositories/document_repository.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

Future<bool?> showDocumentUploadSheet(
  BuildContext context, {
  required int childId,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    // Nassreddin — root navigator: the scrim must also cover the bottom menu bar.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => DocumentUploadSheet(childId: childId),
  );
}

class DocumentUploadSheet extends StatefulWidget {
  final int childId;
  const DocumentUploadSheet({super.key, required this.childId});

  @override
  State<DocumentUploadSheet> createState() => _DocumentUploadSheetState();
}

class _DocumentUploadSheetState extends State<DocumentUploadSheet> {
  final _title = TextEditingController();
  String _type = 'autre';
  Uint8List? _bytes;
  String? _fileName;
  String _source = 'fichier';
  bool _uploading = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String _typeLabel(String t) {
    final l10n = context.l10n;
    switch (t) {
      case 'ordonnance':
        return l10n.kidDocTypePrescription;
      case 'analyse':
        return l10n.kidDocTypeAnalysis;
      case 'guide':
        return l10n.kidDocTypeResource;
      default:
        return l10n.kidDocTypeDocument;
    }
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty) return;
    final f = files.first;
    final bytes = await f.readAsBytes();
    setState(() {
      _bytes = bytes;
      _fileName = f.name;
      _source = 'fichier';
    });
  }

  Future<void> _pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() {
      _bytes = bytes;
      _fileName = x.name;
      _source = 'photo';
    });
  }

  Future<void> _upload() async {
    final l10n = context.l10n;
    if (_bytes == null) {
      setState(() => _error = l10n.kidPickFileFirst);
      return;
    }
    if (_title.text.trim().isEmpty) {
      setState(() => _error = l10n.kidTitleRequired);
      return;
    }
    setState(() {
      _uploading = true;
      _error = null;
    });
    try {
      await DocumentRepository.upload(
        childId: widget.childId,
        type: _type,
        title: _title.text.trim(),
        bytes: _bytes!,
        fileName: _fileName ?? 'document',
      );
      // Nassreddin — saved: a firm tick before the sheet closes.
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = l10n.kidUploadError('$e'));
    } finally {
      if (mounted) setState(() => _uploading = false);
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.kidAddDocument,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickPhoto,
                    icon: const Icon(Icons.photo_library_rounded),
                    label: Text(context.l10n.kidPhoto),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sageText,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.attach_file_rounded),
                    label: Text(context.l10n.kidFile),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sageText,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_bytes != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.successTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 18, color: AppColors.sage),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_source == 'photo' ? context.l10n.kidSourcePhoto : context.l10n.kidSourceFile} · ${_fileName ?? ''}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.sageText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: _dec(context.l10n.kidDocumentType),
              items: ['ordonnance', 'analyse', 'guide', 'autre']
                  .map((t) =>
                      DropdownMenuItem(value: t, child: Text(_typeLabel(t))))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? 'autre'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              decoration: _dec(context.l10n.kidTitle),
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
              child: ElevatedButton.icon(
                onPressed: _uploading ? null : _upload,
                icon: _uploading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                    : const Icon(Icons.cloud_upload_rounded, size: 20),
                label: Text(_uploading ? context.l10n.kidUploading : context.l10n.kidSend),
                style: primaryButtonStyle(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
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
