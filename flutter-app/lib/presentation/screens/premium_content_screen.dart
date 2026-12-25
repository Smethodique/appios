import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/core/search/video_search.dart';
import 'package:medcin_app/domain/models/guide.dart';
import 'package:medcin_app/domain/models/video.dart';
import 'package:medcin_app/presentation/screens/pdf_view_screen.dart';
import 'package:medcin_app/presentation/screens/subscription_screen.dart';
import 'package:medcin_app/presentation/screens/video_player_screen.dart';
// Nassreddin — shared forest poster, skeleton loader, press feedback.
import 'package:medcin_app/presentation/widgets/video_thumb.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';
import 'package:medcin_app/presentation/widgets/skeleton.dart';
import 'package:medcin_app/presentation/widgets/pressable.dart';
import 'package:medcin_app/presentation/widgets/video_search.dart';
import 'package:url_launcher/url_launcher.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class PremiumContentScreen extends StatefulWidget {
  const PremiumContentScreen({super.key});

  @override
  State<PremiumContentScreen> createState() => _PremiumContentScreenState();
}

class _PremiumContentScreenState extends State<PremiumContentScreen> {
  List<Video> _videos = [];
  List<Guide> _guides = [];
  bool _checking = true;
  bool _loading = true;
  String? _error;
  int _tab = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _init();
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

  Future<void> _init() async {
    final allowed = await _hasActiveSubscription();
    if (!mounted) return;
    if (!allowed) {
      _redirectToSubscription();
      return;
    }
    setState(() => _checking = false);
    await _load();
  }

  Future<bool> _hasActiveSubscription() async {
    try {
      final data = await ApiService.get(ApiConfig.subscriptionsEndpoint);
      return data['current'] != null;
    } catch (e) {
      debugPrint('Subscription check failed: $e');
      return false;
    }
  }

  void _redirectToSubscription() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(context.l10n.cntSubscriptionRequired),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.danger,
      ));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
    );
  }

  Future<void> _load() async {
    final l10n = context.l10n;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final videosData = await ApiService.get(ApiConfig.premiumVideosEndpoint);
      final guidesData = await ApiService.get(ApiConfig.premiumGuidesEndpoint);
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
      debugPrint('Failed to load premium content: $e');
      if (mounted) {
        setState(() {
          _error = l10n.cntPremiumLoadError;
          _loading = false;
        });
      }
    }
  }

  void _watchVideo(Video video) {
    if (video.locked || video.videoUrl == null || video.videoUrl!.isEmpty) {
      _requireUpgrade(
          video.visibility == 'family_plus' ? 'Family Plus' : 'Family');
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
    if (guide.locked || guide.url == null) {
      _requireUpgrade(
          guide.visibility == 'family_plus' ? 'Family Plus' : 'Family');
      return;
    }
    final url = guide.url!;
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

  void _requireUpgrade(String planName) {
    if (!mounted) return;
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.cntLockedTitle),
        content: Text(context.l10n.cntLockedBody(planName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cntLater),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.cntSeeOffers),
          ),
        ],
      ),
    ).then((go) {
      if (go == true && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
        );
      }
    });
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
      // Nassreddin — dome header + pill tabs, same as Contenu public (owner).
      body: Column(
        children: [
          DomeHeader(
            title: context.l10n.premiumTitle,
            subtitle: context.l10n.cntPremiumHeaderSubtitle,
            showBack: true,
            bottom: _tabSelector(),
          ),
          Expanded(
            child: _checking
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.sage))
                : RefreshIndicator(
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
              child: Icon(Icons.lock_outline_rounded,
                  color: AppColors.textMuted, size: 44)),
          const SizedBox(height: 12),
          Center(
              child: Text(_error!,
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
              child: Text(context.l10n.cntNoPremiumVideos,
                  style: const TextStyle(color: AppColors.textMuted))),
        ),
      ];
    }
    if (filtered.isEmpty) {
      return [
        VideoSearchEmptyState(
          title: context.l10n.noVideoFound,
          message: context.l10n.cntNoPremiumMatch(_searchQuery.trim()),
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
          final extent = column * 9 / 16 + 158;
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
              child: Text(context.l10n.cntNoPremiumResources,
                  style: const TextStyle(color: AppColors.textMuted))),
        ),
      ];
    }
    return _guides.map(_guideCard).toList();
  }

  Widget _videoCard(Video video) {
    final locked = video.locked;
    // Nassreddin — the whole card opens the video (or the unlock prompt), as on Home.
    return Pressable(
        child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _watchVideo(video),
            child: Container(
              clipBehavior: Clip.antiAlias,
              // Nassreddin — card radius and shadow from the tokens.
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
                        if (locked)
                          Container(
                            color: Colors.black.withValues(alpha: 0.45),
                            alignment: Alignment.center,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.lock_rounded,
                                  color: Colors.white, size: 28),
                            ),
                          )
                        else
                          Container(
                            alignment: AlignmentDirectional.bottomEnd,
                            padding: const EdgeInsets.all(10),
                            child: const Icon(Icons.play_circle_fill_rounded,
                                color: Colors.white, size: 32),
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
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5)),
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
                              _chip(video.visibility == 'family_plus'
                                  ? 'Family Plus'
                                  : 'Family'),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: locked
                              ? OutlinedButton.icon(
                                  onPressed: () => _watchVideo(video),
                                  icon:
                                      const Icon(Icons.lock_rounded, size: 16),
                                  label: Text(context.l10n.cntUnlock),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.sageText,
                                    side:
                                        const BorderSide(color: AppColors.sage),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                )
                              : FilledButton.icon(
                                  onPressed: () => _watchVideo(video),
                                  icon: const Icon(Icons.play_arrow_rounded,
                                      size: 18),
                                  label: Text(context.l10n.cntWatch),
                                  style: primaryButtonStyle(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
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
    final locked = guide.locked;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      // Nassreddin — card radius and shadow from the tokens.
      decoration: BoxDecoration(
        gradient: AppGradients.tile,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: () => _openGuide(guide),
        leading: SizedBox(
          width: 56,
          height: 70,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: guide.thumbnailUrl != null
                    ? Image.network(
                        guide.thumbnailUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => _guideIcon(),
                      )
                    : _guideIcon(),
              ),
              if (locked)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child:
                        Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                  ),
                ),
            ],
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
        trailing: Icon(
          locked ? Icons.lock_rounded : Icons.chevron_right_rounded,
          color: locked ? AppColors.textMuted : AppColors.sage,
        ),
      ),
    );
  }

  Widget _guideIcon() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.forest,
      ),
      child: const Icon(Icons.picture_as_pdf_rounded,
          color: Colors.white, size: 26),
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
