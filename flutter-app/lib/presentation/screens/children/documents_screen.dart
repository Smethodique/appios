import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
// Nassreddin — empty state + add sheet.
import 'package:medcin_app/presentation/screens/children/document_upload_sheet.dart';
import 'package:medcin_app/presentation/widgets/empty_state.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/document_repository.dart';
import 'package:medcin_app/data/services/document_downloader.dart';
import 'package:medcin_app/domain/models/medcin_document.dart';
import 'package:medcin_app/presentation/screens/pdf_view_screen.dart';
import 'package:medcin_app/utils/formatters.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class DocumentsScreen extends StatefulWidget {
  final int childId;
  const DocumentsScreen({super.key, required this.childId});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  List<MedcinDocument> _docs = [];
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
      final docs = await DocumentRepository.list(childId: widget.childId);
      docs.sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));
      if (mounted) setState(() => _docs = docs);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _view(MedcinDocument doc) async {
    final l10n = context.l10n;
    try {
      if (doc.isPdf) {
        if (!mounted) return;
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PdfViewScreen(
            title: doc.title,
            loader: () => DocumentRepository.download(doc.id),
          ),
        ));
      } else if (doc.isImage) {
        final bytes = await DocumentRepository.download(doc.id);
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: InteractiveViewer(
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.kidFilePreviewUnsupported)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.kidErrorDetail('$e'))));
      }
    }
  }

  Future<void> _download(MedcinDocument doc) async {
    final l10n = context.l10n;
    try {
      await DocumentDownloader.downloadAndOpen(
        '${DocumentRepository.downloadEndpoint}/${doc.id}/download',
        doc.originalName ?? 'document_${doc.id}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.kidDownloadDone)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.kidDownloadFailed('$e'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — owner: the add action must stay once entries exist (they
      // are added many times a year); the empty state keeps its own button.
      floatingActionButton: !_loading && (_docs.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await showDocumentUploadSheet(context, childId: widget.childId);
                if (saved == true) _load();
              },
              backgroundColor: AppColors.amber,
              foregroundColor: AppColors.onAmber,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.kidAddDocument, style: const TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.sage,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 90, top: 8),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_error!,
                          style: const TextStyle(color: AppColors.danger)),
                    ),
                  // Nassreddin — empty state with the next step.
                  if (_docs.isEmpty)
                    EmptyState(
                      icon: Icons.folder_rounded,
                      title: context.l10n.kidNoDocuments,
                      body: context.l10n.kidNoDocumentsBody,
                      actionLabel: context.l10n.kidAddDocument,
                      onAction: () async {
                        final saved = await showDocumentUploadSheet(context, childId: widget.childId);
                        if (saved == true) _load();
                      },
                    ),
                  ..._docs.map(_docCard),
                ],
              ),
            ),
    );
  }

  Widget _docCard(MedcinDocument doc) {
    final icon = doc.isPdf
        ? Icons.picture_as_pdf_rounded
        : doc.isImage
            ? Icons.image_rounded
            : Icons.insert_drive_file_rounded;
    final color = doc.isPdf
        ? AppColors.danger
        : doc.isImage
            ? AppColors.sage
            : AppColors.sage;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: InkWell(
        onTap: () => _view(doc),
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doc.title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14.5)),
                  const SizedBox(height: 3),
                  Text(
                    '${doc.typeLabel} · ${doc.originalName ?? ''} · ${Formatters.fileSize(doc.size)}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l10n.kidDownload,
              onPressed: () => _download(doc),
              icon: const Icon(Icons.download_rounded,
                  color: AppColors.sage, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}