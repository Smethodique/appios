import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/data/services/offline_file_service.dart';
import 'package:medcin_app/domain/models/guide.dart';
import 'package:medcin_app/presentation/screens/pdf_view_screen.dart';
import 'package:url_launcher/url_launcher.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  List<Guide> _guides = [];
  final Set<int> _downloaded = {};
  final Map<int, double> _progress = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _guides.isEmpty;
      _error = null;
    });
    try {
      final response = await ApiService.get(ApiConfig.freePdfsEndpoint);
      final list = response['guides'] as List? ?? [];
      final guides = list
          .map((j) => Guide.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
      final downloaded = <int>{};
      if (!kIsWeb) {
        for (final g in guides) {
          if (await OfflineFileService.tracked(
                  OfflineFileService.pdfKey, g.id) !=
              null) {
            downloaded.add(g.id);
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _guides = guides;
        _downloaded.addAll(downloaded);
        _loading = false;
      });
    } catch (e) {
      debugPrint('Failed to load guides: $e');
      if (mounted) {
        setState(() {
          // Nassreddin — marker only; the translated text is resolved in build.
          _error = 'load_failed';
          _loading = false;
        });
      }
    }
  }

  String _fileName(Guide guide) {
    final base = guide.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 _-]'), '')
        .trim();
    final safe = base.isEmpty ? 'guide' : base.replaceAll(' ', '_');
    final original =
        guide.originalName?.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '') ?? '';
    return 'guide_${guide.id}_$safe${original.toLowerCase().endsWith('.pdf') ? '' : '.pdf'}';
  }

  Future<void> _download(Guide guide) async {
    final l10n = context.l10n;
    if (kIsWeb) {
      await _open(guide);
      return;
    }
    final url = guide.url;
    if (url == null) return;
    setState(() => _progress[guide.id] = 0);
    var saved = false;
    try {
      final path = await OfflineFileService.downloadPdf(
        url: url,
        fileName: _fileName(guide),
        onProgress: (p) {
          if (mounted) setState(() => _progress[guide.id] = p);
        },
      );
      if (path != null) {
        await OfflineFileService.markTracked(
            OfflineFileService.pdfKey, guide.id, path);
        saved = true;
      }
    } on Exception catch (e) {
      debugPrint('Guide download failed: $e');
    }
    if (mounted) {
      setState(() {
        _progress.remove(guide.id);
        if (saved) _downloaded.add(guide.id);
      });
      if (!saved) _snack(l10n.cntDownloadFailed, error: true);
    }
  }

  Future<void> _open(Guide guide) async {
    final l10n = context.l10n;
    if (kIsWeb) {
      final url = guide.url;
      if (url == null) {
        _snack(l10n.cntLinkUnavailable, error: true);
        return;
      }
      try {
        final ok = await launchUrl(Uri.parse(url),
            mode: LaunchMode.externalApplication);
        if (!ok && mounted)
          _snack(l10n.cntResourceOpenError, error: true);
      } catch (e) {
        if (mounted) _snack(l10n.cntResourceOpenError, error: true);
      }
      return;
    }
    final path =
        await OfflineFileService.tracked(OfflineFileService.pdfKey, guide.id);
    if (path == null) {
      _snack(l10n.cntResourceNotOnDevice, error: true);
      return;
    }
    try {
      final bytes = await OfflineFileService.readBytes(path);
      if (!mounted) return;
      _pushViewer(guide.title, () async => bytes);
    } on Exception {
      if (mounted) _snack(l10n.cntResourceOpenError, error: true);
    }
  }

  void _pushViewer(String title, Future<Uint8List> Function() loader) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfViewScreen(title: title, loader: loader),
      ),
    );
  }

  Future<void> _remove(Guide guide) async {
    if (kIsWeb) return;
    final l10n = context.l10n;
    final path =
        await OfflineFileService.tracked(OfflineFileService.pdfKey, guide.id);
    if (path != null) {
      try {
        await OfflineFileService.deleteFile(path);
      } catch (_) {}
    }
    await OfflineFileService.untrack(OfflineFileService.pdfKey, guide.id);
    if (mounted) {
      setState(() => _downloaded.remove(guide.id));
      _snack(l10n.cntResourceRemoved);
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? AppColors.danger : AppColors.sage,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header; list below unchanged.
      body: Column(children: [
        DomeHeader(
            title: context.l10n.cntResources,
            subtitle: context.l10n.cntGuidesHeaderSubtitle,
            showBack: true),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.sage,
            onRefresh: _load,
            child: _buildBody(),
          ),
        ),
      ]),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
            padding: EdgeInsets.only(top: 120),
            child:
                Center(child: CircularProgressIndicator(color: AppColors.sage)),
          ),
        ],
      );
    }
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),
          const Center(
              child: Icon(Icons.menu_book_rounded,
                  color: AppColors.textMuted, size: 44)),
          const SizedBox(height: 12),
          Center(
              child: Text(context.l10n.cntResourcesLoadError,
                  style: const TextStyle(color: AppColors.textSecondary))),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.l10n.retry),
              style: primaryButtonStyle(),
            ),
          ),
        ],
      );
    }
    if (_guides.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 100),
            child: Center(
                child: Text(context.l10n.cntNoResources,
                    style: const TextStyle(color: AppColors.textMuted))),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _guides.length,
      itemBuilder: (context, index) => _guideCard(_guides[index]),
    );
  }

  Widget _guideCard(Guide guide) {
    final downloading = _progress.containsKey(guide.id);
    final progress = _progress[guide.id] ?? 0;
    final downloaded = kIsWeb || _downloaded.contains(guide.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: () => downloaded ? _open(guide) : _download(guide),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 56,
            height: 72,
            child: guide.thumbnailUrl != null
                ? Image.network(
                    guide.thumbnailUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => _pdfIcon(),
                  )
                : _pdfIcon(),
          ),
        ),
        title: Text(guide.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14.5)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            [
              if (guide.category != null) guide.category!,
              if (guide.ageRange != null) guide.ageRange!,
              guide.sizeDisplay,
            ].join(' · '),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
        ),
        trailing: downloading
            ? SizedBox(
                height: 36,
                width: 36,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const CircularProgressIndicator(
                        strokeWidth: 2.5, color: AppColors.sage),
                    Text('${(progress * 100).round()}%',
                        style: const TextStyle(
                            fontSize: 9, color: AppColors.sageText)),
                  ],
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (downloaded && !kIsWeb)
                    IconButton(
                      tooltip: context.l10n.cntDelete,
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.danger, size: 20),
                      onPressed: () => _remove(guide),
                    ),
                  IconButton(
                    tooltip: downloaded ? context.l10n.cntOpen : context.l10n.cntDownload,
                    icon: Icon(
                      downloaded
                          ? Icons.visibility_rounded
                          : Icons.download_rounded,
                      color: AppColors.sage,
                      size: 24,
                    ),
                    onPressed: () =>
                        downloaded ? _open(guide) : _download(guide),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _pdfIcon() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.forest,
      ),
      child: const Icon(Icons.picture_as_pdf_rounded,
          color: Colors.white, size: 28),
    );
  }
}
