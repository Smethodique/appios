import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/services/document_downloader.dart';
import 'package:printing/printing.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class PdfViewScreen extends StatefulWidget {
  final String title;
  final Future<Uint8List> Function() loader;
  const PdfViewScreen({super.key, required this.title, required this.loader});

  @override
  State<PdfViewScreen> createState() => _PdfViewScreenState();
}

class _PdfViewScreenState extends State<PdfViewScreen> {
  late final Future<Uint8List> _future;
  bool _openedInBrowser = false;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header; viewer below unchanged.
      body: Column(children: [
        DomeHeader(title: widget.title, showBack: true),
        Expanded(child: FutureBuilder<Uint8List>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.sage),
            );
          }
          if (snapshot.hasError) {
            return _message(
              context.l10n.cntPdfDownloadError,
              snapshot.error.toString(),
            );
          }
          final bytes = snapshot.data;
          if (bytes == null ||
              bytes.length < 8 ||
              String.fromCharCodes(bytes.take(5)) != '%PDF-') {
            return _message(
              context.l10n.cntPdfInvalid,
              context.l10n.cntPdfInvalidHint,
            );
          }

          // On web the `printing` package's pdf.js frequently breaks
          // (getOrInsertComputed). Use the browser's own PDF viewer instead.
          if (kIsWeb && !_openedInBrowser) {
            _openedInBrowser = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              try {
                await DocumentDownloader.openPdfBytes(bytes, widget.title);
              } catch (_) {}
              if (mounted) setState(() {});
            });
            return _message(
              context.l10n.cntPdfOpening,
              context.l10n.cntPdfOpeningHint,
            );
          }
          if (kIsWeb) {
            return _message(
              context.l10n.cntPdfOpened,
              context.l10n.cntPdfOpenedHint,
              reopen: () => DocumentDownloader.openPdfBytes(bytes, widget.title),
            );
          }
          return PdfPreview(
            build: (format) => bytes,
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: true,
            canChangePageFormat: true,
          );
        },
      ),
        ),
      ]),
    );
  }

  Widget _message(String title, String detail, {VoidCallback? reopen}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.picture_as_pdf_rounded,
                color: AppColors.sage, size: 44),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(detail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 20),
            if (reopen != null)
              OutlinedButton.icon(
                onPressed: reopen,
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(context.l10n.cntPdfReopen),
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.sageText),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(context.l10n.cntBack),
              style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.sageText),
            ),
          ],
        ),
      ),
    );
  }
}
