import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/core/search/video_search.dart';
import 'package:medcin_app/domain/models/guide.dart';
import 'package:medcin_app/domain/models/video.dart';
import 'package:medcin_app/presentation/screens/pdf_view_screen.dart';
import 'package:medcin_app/presentation/screens/video_player_screen.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/presentation/widgets/video_thumb.dart';
import 'package:medcin_app/presentation/widgets/pressable.dart';
import 'package:medcin_app/presentation/widgets/skeleton.dart';
import 'package:medcin_app/presentation/widgets/video_search.dart';
import 'package:url_launcher/url_launcher.dart';

// Nassreddin — restyled 2026-11-28 (owner): DomeHeader + pill tabs, token cards,
// forest poster, skeletons, whole-card tap. Data logic unchanged; file formatted.

class PublicContentScreen extends StatefulWidget {
  const PublicContentScreen({super.key});

  @override
  State<PublicContentScreen> createState() => _PublicContentScreenState();
}

class _PublicContentScreenState extends State<PublicContentScreen> {
  List<Video> _videos = [];
  List<Guide> _guides = [];
  bool _loading = true;
  String? _error;
  int _tab = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final videosData = await ApiService.get(ApiConfig.freeVideosEndpoint);
      final guidesData = await ApiService.get(ApiConfig.freePdfsEndpoint);
      final videos = (videosData['videos'] as List? ?? [])
          .map((j) => Video.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
      final guides = (guidesData['guides'] as List? ?? [])
          .map((j) => Guide.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
      if (!mounted) return;
      setState(() {
        _videos = videos;
        _guides = guides;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Failed to load public content: $e');
      if (mounted) {
        setState(() {
          // Nassreddin — marker only; the translated text is resolved in build.
          _error = 'load_failed';
          _loading = false;
        });
      }
    }
  }

  void _watchVideo(Video video) {
    if (video.videoUrl == null || video.videoUrl!.isEmpty) {
      _snack(context.l10n.cntVideoUnavailable, error: true);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          videoId: video.id,
          title: video.title,
          videoUrl: video.videoUrl,
          category: video.category,
          ageRange: video.ageRange,
          description: video.description,
        ),
      ),
    );
  }

  Future<void> _openGuide(Guide guide) async {
    final l10n = context.l10n;
    final url = guide.url;
    if (url == null) {
      _snack(l10n.cntResourceUnavailable, error: true);
      return;
    }
    if (!mounted) return;
    if (kIsWeb) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } catch (_) {
        _snack(l10n.cntResourceOpenError, error: true);
      }
      return;
    }
    try {
      final response = await ApiClient.instance.dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      if (!mounted) return;
      final bytes = Uint8List.fromList(response.data ?? const []);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              PdfViewScreen(title: guide.title, loader: () async => bytes),
        ),
      );
    } on Exception {
      _snack(l10n.cntResourceOpenError, error: true);
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? AppColors.danger : AppColors.forest,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header + pill tabs like the rest of the app; the tan
      // AppBar did not fit the overall style (owner, 2026-11-28).
      body: Column(
        children: [
          DomeHeader(
            title: context.l10n.publicTitle,
            subtitle: context.l10n.cntPublicHeaderSubtitle,
            showBack: true,
            bottom: _tabSelector(),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.sage,
              onRefresh: _load,
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      // Nassreddin — card-shaped placeholders instead of a spinner.
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [SkeletonVideoGrid(count: 4, extent: 244)],
      );
    }
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),
          const Center(
              child: Icon(Icons.cloud_off_rounded,
                  color: AppColors.textMuted, size: 44)),
          const SizedBox(height: 12),
          Center(
              child: Text(context.l10n.cntPublicLoadError,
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
    final filtered = searchVideos(_videos, _searchQuery);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_tab == 0) ...[
          if (_videos.isNotEmpty) ...[
            VideoSearchField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              onClear: _clearSearch,
              hintText: context.l10n.cntSearchVideoAgeHint,
            ),
            if (_searchQuery.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              VideoSearchStatus(
                query: _searchQuery,
                resultCount: filtered.length,
                onClear: _clearSearch,
              ),
            ],
            const SizedBox(height: 14),
          ],
          ..._buildVideoList(filtered),
        ] else
          ..._buildGuideList(),
      ],
    );
  }

  // Nassreddin — pill tabs inside the dome: white pill = selected.
  Widget _tabSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        children: [
          _tabButton(0, context.l10n.cntVideos, Icons.play_circle_outline_rounded),
          _tabButton(1, context.l10n.cntResources, Icons.menu_book_rounded),
        ],
      ),
    );
  }

  Widget _tabButton(int index, String label, IconData icon) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: AppRadius.pillAll,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 17,
                  color: selected
                      ? AppColors.forest
                      : Colors.white.withValues(alpha: 0.8)),
              const SizedBox(width: 6),
              Text(label,
                  style: AppTypography.sans(13,
                      weight: FontWeight.w800,
                      color: selected
                          ? AppColors.forest
                          : Colors.white.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildVideoList(List<Video> filtered) {
    if (_videos.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 90),
          child: Center(
              child: Text(context.l10n.noVideosTitle,
                  style: const TextStyle(color: AppColors.textMuted))),
        ),
      ];
    }
    if (filtered.isEmpty) {
      return [
        VideoSearchEmptyState(
          title: context.l10n.noVideoFound,
          message: context.l10n.noMatchQuery(_searchQuery.trim()),
          actionLabel: context.l10n.clearSearch,
          onAction: _clearSearch,
        ),
      ];
    }
    return [
      // Nassreddin — card height follows the column width: the 16:9 thumb grows
      // with it, and a fixed extent overflowed by ~186 px on wide screens.
      LayoutBuilder(
        builder: (context, constraints) {
          final column = (constraints.maxWidth - 12) / 2;
          final extent = column * 9 / 16 + 152;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: extent,
            ),
            itemBuilder: (context, index) => _videoCard(filtered[index]),
          );
        },
      ),
    ];
  }

  List<Widget> _buildGuideList() {
    if (_guides.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 90),
          child: Center(
              child: Text(context.l10n.cntNoResources,
                  style: const TextStyle(color: AppColors.textMuted))),
        ),
      ];
    }
    return _guides.map(_guideCard).toList();
  }

  // Nassreddin — card radius/shadow from the tokens, amber play disc, sage CTA.
  Widget _videoCard(Video video) {
    // Nassreddin — the whole card opens the video, as on Home (owner).
    return Pressable(
        child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _watchVideo(video),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: AppGradients.tile,
                borderRadius: AppRadius.lgAll,
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (video.posterUrl != null)
                          Image.network(
                            video.posterUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                _thumbPlaceholder(video),
                          )
                        else
                          _thumbPlaceholder(video),
                        Container(
                          alignment: AlignmentDirectional.bottomEnd,
                          padding: const EdgeInsets.all(10),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppGradients.amber,
                                boxShadow: AppShadows.disc),
                            child: const Icon(Icons.play_arrow_rounded,
                                color: AppColors.onAmber, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.display(14.5, height: 1.2)),
                        const SizedBox(height: 8),
                        if (video.category != null ||
                            video.ageRange != null) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (video.category != null)
                                _chip(video.category!),
                              if (video.ageRange != null)
                                _chip(video.ageRange!),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _watchVideo(video),
                            icon:
                                const Icon(Icons.play_arrow_rounded, size: 18),
                            label: Text(context.l10n.cntWatch),
                            style: primaryButtonStyle(
                              textStyle: AppTypography.sans(13,
                                  weight: FontWeight.w800),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: const RoundedRectangleBorder(
                                  borderRadius: AppRadius.pillAll),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )));
  }

  // Nassreddin — shared forest poster (widgets/video_thumb.dart).
  Widget _thumbPlaceholder(Video video) => VideoThumbFallback(video: video);

  Widget _guideCard(Guide guide) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        gradient: AppGradients.tile,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: ListTile(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: () => _openGuide(guide),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 56,
            height: 70,
            child: guide.thumbnailUrl != null
                ? Image.network(
                    guide.thumbnailUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => _guideIcon(),
                  )
                : _guideIcon(),
          ),
        ),
        title: Text(guide.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.display(14.5, height: 1.2)),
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
        trailing:
            const Icon(Icons.chevron_right_rounded, color: AppColors.border),
      ),
    );
  }

  Widget _guideIcon() {
    return Container(
      decoration: const BoxDecoration(gradient: AppGradients.tan),
      child: const Icon(Icons.picture_as_pdf_rounded,
          color: AppColors.forest, size: 26),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: const BoxDecoration(
        color: AppColors.stage,
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(label,
          style: AppTypography.sans(10.5,
              weight: FontWeight.w800, color: AppColors.sageText)),
    );
  }
}
