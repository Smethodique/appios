// Nassreddin — home screen rebuilt for the DrImane redesign (November 2026).
// All data logic is unchanged and kept verbatim: _loadVideos, _checkLiveSessions,
// _filtered, the loading / error / empty states and every destination. What
// changed is the presentation: a forest header dome with the parent greeting,
// three action discs straddling the dome edge, three identical content tiles,
// a category filter rail and a new video card. The "?" button opens the guided
// tour (spotlight_tour.dart), which also runs once on first launch.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/core/search/video_search.dart';
import 'package:medcin_app/core/storage/intro_storage.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/child_repository.dart';
// Nassreddin — upcoming workshops feed the Ateliers tile badge.
import 'package:medcin_app/data/services/workshop_service.dart';
// Nassreddin — family strip data sources.
import 'package:medcin_app/data/repositories/vaccination_repository.dart';
import 'package:medcin_app/data/services/appointment_service.dart';
import 'package:medcin_app/domain/models/appointment.dart';
import 'package:medcin_app/domain/models/child.dart';
import 'package:medcin_app/domain/models/growth_measurement.dart';
import 'package:medcin_app/presentation/screens/children/child_dashboard_screen.dart';
import 'package:medcin_app/presentation/widgets/family_strip.dart';
import 'package:medcin_app/presentation/widgets/pressable.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/presentation/widgets/skeleton.dart';
import 'package:medcin_app/domain/models/video.dart';
import 'package:medcin_app/presentation/providers/auth_provider.dart';
import 'package:medcin_app/presentation/screens/main_shell.dart';
import 'package:medcin_app/presentation/screens/parent/parent_calls_screen.dart';
import 'package:medcin_app/presentation/screens/parent/parent_live_sessions_screen.dart';
import 'package:medcin_app/presentation/screens/parent/parent_workshops_screen.dart';
import 'package:medcin_app/presentation/screens/appointments/parent_appointments_screen.dart';
import 'package:medcin_app/presentation/screens/public_content_screen.dart';
import 'package:medcin_app/presentation/screens/premium_content_screen.dart';
import 'package:medcin_app/presentation/screens/video_player_screen.dart';
import 'package:medcin_app/presentation/widgets/spotlight_tour.dart';
import 'package:medcin_app/presentation/widgets/video_search.dart';
import 'package:medcin_app/presentation/widgets/video_thumb.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Video> _videos = [];
  List<String> _categories = [];
  String? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _loading = true;
  bool _hasLiveSession = false;
  String? _error;
  final ScrollController _scrollController = ScrollController();

  // Nassreddin — the header greets the parent and asks after the children by
  // first name. Loaded once, fail-silent: the header simply shows the tagline
  // if the children list is unavailable.
  List<String> _childNames = const [];
  // Nassreddin — children kept whole for the family strip deep-links.
  List<Child> _children = const [];
  FamilyGlance? _glance; // null while loading

  // Nassreddin — targets for the guided tour.
  final GlobalKey _bellKey = GlobalKey(debugLabel: 'home-bell');
  final GlobalKey _livesKey = GlobalKey(debugLabel: 'home-lives');
  final GlobalKey _rdvKey = GlobalKey(debugLabel: 'home-rdv');
  final GlobalKey _premiumKey = GlobalKey(debugLabel: 'home-premium');
  // Nassreddin — the Ateliers tile has its own tour step now.
  final GlobalKey _ateliersKey = GlobalKey(debugLabel: 'home-ateliers');
  final GlobalKey _familyKey = GlobalKey(debugLabel: 'home-family');
  final GlobalKey _publicKey = GlobalKey(debugLabel: 'home-public');
  // Nassreddin — workshops not ended yet, soonest first; drives the tile badge.
  List<WorkshopItem> _upcomingWorkshops = const [];
  final GlobalKey _chipsKey = GlobalKey(debugLabel: 'home-chips');

  @override
  void initState() {
    super.initState();
    MainShell.homeRefreshTick.addListener(_loadVideos);
    MainShell.liveNotifier.addListener(_onLiveChanged);
    _loadVideos();
    _checkLiveSessions();
    _loadChildren();
    _loadWorkshops();
    // Nassreddin — first launch: open the guide once the first frame has laid
    // out the controls it points at.
    if (!IntroStorage.seen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted) _openTour();
        });
      });
    }
  }

  @override
  void dispose() {
    MainShell.homeRefreshTick.removeListener(_loadVideos);
    MainShell.liveNotifier.removeListener(_onLiveChanged);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onLiveChanged() {
    if (!mounted) return;
    setState(() => _hasLiveSession = MainShell.liveNotifier.value);
  }

  Future<void> _checkLiveSessions() async {
    try {
      final data = await ApiService.get(ApiConfig.liveSessionsEndpoint);
      if (data is Map) {
        final list = data['data'];
        if (list is List) {
          final hasLive = list.any((e) => e is Map && e['status'] == 'live');
          if (mounted) setState(() => _hasLiveSession = hasLive);
          return;
        }
      }
    } catch (_) {}
  }

  Future<void> _loadVideos() async {
    setState(() {
      _loading = _videos.isEmpty;
      _error = null;
    });
    try {
      final response = await ApiService.get(ApiConfig.freeVideosEndpoint);
      final list = response['videos'] as List? ?? [];
      final videos = list
          .map((j) => Video.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
      final categories = <String>{};
      // Show every category from the server, even when it has no videos yet.
      try {
        final categoriesResponse =
            await ApiService.get(ApiConfig.videoCategoriesEndpoint);
        final categoriesList = categoriesResponse['categories'] as List? ?? [];
        for (final c in categoriesList) {
          if (c is String && c.trim().isNotEmpty) categories.add(c.trim());
        }
      } catch (e) {
        debugPrint('Failed to load video categories: $e');
      }
      for (final v in videos) {
        if (v.category != null && v.category!.isNotEmpty)
          categories.add(v.category!);
      }
      if (!mounted) return;
      setState(() {
        _videos = videos;
        _categories = categories.toList()..sort();
        if (_selectedCategory != null &&
            !_categories.contains(_selectedCategory)) {
          _selectedCategory = null;
        }
        _loading = false;
      });
    } catch (e) {
      debugPrint('Failed to load free videos: $e');
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger les vidéos.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadGlance() async {
    final kids = _children.take(4).toList();
    Appointment? nextRdv;
    var vaccinesDue = 0;
    Child? vaccinesChild;
    GrowthMeasurement? lastMeasure;
    Child? measureChild;
    DateTime? lastAt;
    final now = DateTime.now();

    Future<void> rdv() async {
      try {
        final list = await AppointmentService.instance.fetchAppointments();
        final coming = list
            .where((a) =>
                a.scheduledAt != null &&
                a.scheduledAt!.isAfter(now) &&
                (a.status == 'pending' || a.status == 'confirmed'))
            .toList()
          ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
        if (coming.isNotEmpty) nextRdv = coming.first;
      } catch (_) {}
    }

    Future<void> perChild(Child c) async {
      try {
        final v = await VaccinationRepository.childData(c.id);
        final due = v.schedule.where((s) => s.isDue || s.isOverdue).length;
        // Only a child with a schedule counts as "à jour"; none → "Carnet à compléter".
        if (v.schedule.isNotEmpty) vaccinesChild ??= c;
        if (due > 0) {
          if (vaccinesDue == 0) vaccinesChild = c;
          vaccinesDue += due;
        }
      } catch (_) {}
      try {
        final g = await ChildRepository.growthData(c.id);
        for (final m in g) {
          final at = DateTime.tryParse(m.measuredAt);
          if (at != null && (lastAt == null || at.isAfter(lastAt!))) {
            lastAt = at;
            lastMeasure = m;
            measureChild = c;
          }
        }
      } catch (_) {}
    }

    await Future.wait([rdv(), ...kids.map(perChild)]);
    if (!mounted) return;
    setState(() {
      _glance = FamilyGlance(
        nextAppointment: nextRdv,
        vaccinesDue: vaccinesDue,
        vaccinesChild: vaccinesChild,
        lastMeasure: lastMeasure,
        measureChild: measureChild,
      );
    });
  }

  void _openCarnet(Child? child, int tab) {
    if (child == null) {
      context.go('/children');
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ChildDashboardScreen(child: child, initialTab: tab)));
  }

  // Nassreddin — same pattern as _loadChildren: silent on failure, the tile
  // then shows its default subtitle.
  Future<void> _loadWorkshops() async {
    try {
      final items = await WorkshopService.list();
      if (!mounted) return;
      final now = DateTime.now();
      final upcoming = items.where((w) {
        if (w.status == 'ended') return false;
        final at = w.scheduledAt;
        return at == null ||
            at.add(Duration(minutes: w.durationMinutes)).isAfter(now);
      }).toList()
        ..sort((a, b) {
          if (a.scheduledAt == null) return 1;
          if (b.scheduledAt == null) return -1;
          return a.scheduledAt!.compareTo(b.scheduledAt!);
        });
      setState(() => _upcomingWorkshops = upcoming);
    } catch (_) {
      // Tile keeps its default subtitle.
    }
  }

  static const _frMonths = [
    '',
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.'
  ];

  String _workshopWhen(DateTime d) {
    final l = d.toLocal();
    final hh = l.hour.toString().padLeft(2, '0');
    final mm = l.minute.toString().padLeft(2, '0');
    return '${l.day} ${_frMonths[l.month]} · $hh:$mm';
  }

  Future<void> _loadChildren() async {
    try {
      final children = await ChildRepository.list();
      if (!mounted) return;
      setState(() {
        _children = children;
        _childNames = children
            .map((c) => c.firstName.trim())
            .where((n) => n.isNotEmpty)
            // Nassreddin — names arrive as typed ("jihad"); show them capitalised.
            .map((n) => n[0].toUpperCase() + n.substring(1))
            .toList();
      });
    } catch (_) {
      // Header falls back to the tagline.
    }
    // Nassreddin — gather the strip once the children are known; every
    // source fails on its own and the row then shows its empty text.
    await _loadGlance();
  }

  List<Video> get _filtered {
    final searched = searchVideos(_videos, _searchQuery);
    return searched
        .where(
            (v) => _selectedCategory == null || v.category == _selectedCategory)
        .toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _resetVideoFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
    });
  }

  void _openVideo(Video video) {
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

  void _onLogoPressed() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  void _onNotificationsPressed() {
    context.push('/notifications');
  }

  /// Nassreddin — the "?" button. Scrolls to the top so every target is on
  /// screen, then runs the spotlight tour over the live screen.
  void _openTour() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    SpotlightTour.show(
      context,
      steps: [
        TourStep(
            target: _rdvKey,
            title: 'Prendre rendez-vous',
            body:
                'Touchez ce bouton pour choisir un créneau libre et réserver en quelques secondes.'),
        TourStep(
            target: _livesKey,
            title: 'Lives et appels',
            body:
                'Le point lumineux signale un live en cours. Juste à côté, vos appels vidéo avec le médecin.'),
        // Nassreddin — the family strip is the first thing under the discs.
        TourStep(
            target: _familyKey,
            title: 'Votre famille',
            radius: AppRadius.lg + 8,
            body:
                'Prochain rendez-vous, vaccins à prévoir et dernière mesure : l\'essentiel de vos enfants en un coup d\'œil. Touchez une ligne pour y aller.'),
        // Nassreddin — owner: the workshops matter, they get their own step.
        TourStep(
            target: _ateliersKey,
            title: 'Ateliers thématiques',
            radius: AppRadius.lg + 8,
            body:
                'Des sessions en direct que votre médecin ajoute au fil de l\'année. Chaque atelier se réserve séparément, à la date annoncée.'),
        TourStep(
            target: _premiumKey,
            title: 'Contenu Premium',
            radius: AppRadius.lg + 8,
            body:
                'Vidéos exclusives et guides réservés aux familles abonnées, préparés par votre médecin.'),
        // Nassreddin — owner: the free library gets its own step too.
        TourStep(
            target: _publicKey,
            title: 'Contenu public',
            radius: AppRadius.lg + 8,
            body:
                'Vidéos et ressources gratuites pour toute la famille, sans abonnement.'),
        TourStep(
            target: _chipsKey,
            title: 'Vidéos récentes',
            radius: 24,
            body:
                'Filtrez par thème : les vidéos se mettent à jour instantanément.'),
        TourStep(
            target: MainShell.tabEnfantKey,
            title: 'Le carnet de vos enfants',
            radius: 20,
            body:
                'Croissance, vaccins, antécédents et documents — un carnet par enfant, toujours à jour.'),
        TourStep(
            target: MainShell.tabAbonnementKey,
            title: 'Votre formule',
            radius: 20,
            body:
                'Gratuit, Family ou Family Plus : débloquez les lives et le contenu quand vous en avez besoin.'),
        TourStep(
            target: _bellKey,
            title: 'Vos notifications',
            body:
                'Rappels de rendez-vous, vaccins à prévoir et nouveaux documents arrivent ici.'),
      ],
      onFinished: IntroStorage.markSeen,
    );
  }

  // ---------------------------------------------------------------------------
  // Greeting
  // ---------------------------------------------------------------------------

  String get _greeting {
    final hour = DateTime.now().hour;
    final hello = (hour >= 18 || hour < 5) ? 'Bonsoir' : 'Bonjour';
    final full = AuthProvider.instance.user?.name.trim() ?? '';
    final first = full.isEmpty ? '' : full.split(RegExp(r'\s+')).first;
    return first.isEmpty ? hello : '$hello, $first';
  }

  /// Agrees in number: "Comment va Yasmine", "Comment vont Yasmine et Adam".
  String get _question {
    final n = _childNames;
    if (n.isEmpty) return 'Des conseils fiables, à portée de main.';
    if (n.length == 1) return "Comment va ${n.first} aujourd'hui ?";
    final joined = '${n.sublist(0, n.length - 1).join(', ')} et ${n.last}';
    return "Comment vont $joined aujourd'hui ?";
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: RefreshIndicator(
        color: AppColors.sage,
        onRefresh: _loadVideos,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildDome(context),
                  Positioned(
                      left: 26, right: 26, bottom: -34, child: _buildDiscs()),
                ],
              ),
              const SizedBox(height: 34 + 18),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nassreddin — the family strip reacts to the parent's own data.
                    FamilyStrip(
                      key: _familyKey,
                      data: _glance,
                      onAppointments: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ParentAppointmentsScreen()),
                      ),
                      onVaccines: () => _openCarnet(
                          _glance?.vaccinesChild ??
                              (_children.isEmpty ? null : _children.first),
                          1),
                      onGrowth: () => _openCarnet(
                          _glance?.measureChild ??
                              (_children.isEmpty ? null : _children.first),
                          2),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Nassreddin — owner: workshops first, above the content tiles;
                    // an event, not a library, so the tile is green with a live badge.
                    _workshopTile(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ParentWorkshopsScreen()),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _tile(
                      key: _premiumKey,
                      gradient: AppGradients.amber,
                      iconColor: AppColors.forest,
                      icon: Icons.workspace_premium_rounded,
                      title: 'Contenu Premium',
                      subtitle:
                          'Vidéos exclusives et ressources pour votre famille',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const PremiumContentScreen()),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _tile(
                      key: _publicKey,
                      gradient: AppGradients.tan,
                      iconColor: AppColors.forest,
                      icon: Icons.auto_stories_rounded,
                      title: 'Contenu public',
                      subtitle:
                          'Vidéos et ressources gratuites pour votre famille',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const PublicContentScreen()),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                            child: Text('Vidéos récentes',
                                style: AppTypography.display(19))),
                        if (_videos.isNotEmpty &&
                            (_selectedCategory != null ||
                                _searchQuery.trim().isNotEmpty))
                          TextButton(
                            onPressed: _resetVideoFilters,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: AppColors.tanText,
                            ),
                            child: const Text('Réinitialiser'),
                          ),
                      ],
                    ),
                    if (!_loading && _error == null && _videos.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      VideoSearchField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        onClear: _clearSearch,
                        hintText: 'Rechercher une vidéo, un thème…',
                      ),
                      if (_searchQuery.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        VideoSearchStatus(
                          query: _searchQuery,
                          resultCount: _filtered.length,
                          onClear: _clearSearch,
                        ),
                      ],
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    _categoryRail(),
                    const SizedBox(height: AppSpacing.md),
                    _buildVideos(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header dome
  // ---------------------------------------------------------------------------

  Widget _buildDome(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, topInset + 10, AppSpacing.gutter, 46 + 30),
      decoration: const BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Nassreddin — plain gradient: the decorative circles were removed on the
          // owner's request (2026-11-28), no shapes overlapping the dome.
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: _onLogoPressed,
                    borderRadius: BorderRadius.circular(14),
                    // Nassreddin — the real mark, tinted white, no box behind it
                    // (owner's request 2026-11-28). logo_dark.png is the one with alpha.
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Image.asset(
                        'assets/images/logo_dark.png',
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DrImane',
                            style: AppTypography.display(18,
                                color: Colors.white, height: 1.1)),
                        Text('Espace médical familial',
                            style: AppTypography.sans(11,
                                color: Colors.white.withValues(alpha: 0.72))),
                      ],
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: MainShell.unreadNotifier,
                    builder: (context, unread, _) => _roundButton(
                      key: _bellKey,
                      icon: Icons.notifications_outlined,
                      onTap: _onNotificationsPressed,
                      badge: unread,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _roundButton(
                      icon: Icons.help_outline_rounded, onTap: _openTour),
                ],
              ),
              const SizedBox(height: 16),
              Text(_greeting,
                  style: AppTypography.display(23, color: Colors.white)),
              const SizedBox(height: 4),
              Text(_question,
                  style: AppTypography.sans(14,
                      color: Colors.white.withValues(alpha: 0.88))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roundButton(
      {Key? key,
      required IconData icon,
      required VoidCallback onTap,
      int badge = 0}) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Badge.count(
        count: badge,
        isLabelVisible: badge > 0,
        backgroundColor: AppColors.amber,
        textColor: AppColors.forest,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Action discs
  // ---------------------------------------------------------------------------

  Widget _buildDiscs() {
    return Row(
      children: [
        Expanded(
          child: _disc(
            key: _livesKey,
            gradient: AppGradients.sage,
            iconColor: Colors.white,
            icon: Icons.live_tv_rounded,
            label: 'Lives',
            live: _hasLiveSession,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const ParentLiveSessionsScreen()),
            ),
          ),
        ),
        Expanded(
          child: _disc(
            key: _rdvKey,
            gradient: AppGradients.amber,
            iconColor: AppColors.forest,
            icon: Icons.calendar_month_rounded,
            label: 'Rendez-vous',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const ParentAppointmentsScreen()),
            ),
          ),
        ),
        Expanded(
          child: _disc(
            gradient: AppGradients.tan,
            iconColor: AppColors.forest,
            icon: Icons.call_rounded,
            label: 'Appels',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ParentCallsScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _disc({
    Key? key,
    required Gradient gradient,
    required Color iconColor,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool live = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Nassreddin — press feedback (sinks to 97%).
        Pressable(
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              key: key,
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: gradient,
                  boxShadow: AppShadows.disc),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, color: iconColor, size: 28),
                  if (live)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.forest, width: 2.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(label,
            style: AppTypography.sans(12,
                weight: FontWeight.w800, color: AppColors.textSecondary)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Content tiles — one design, stacked
  // ---------------------------------------------------------------------------

  Widget _tile({
    Key? key,
    required Gradient gradient,
    required Color iconColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    // Nassreddin — press feedback around the tile.
    return Pressable(
      child: Material(
        key: key,
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AppGradients.tile,
              borderRadius: AppRadius.lgAll,
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(15)),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.display(15)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: AppTypography.sans(11.5,
                              color: AppColors.textMuted, height: 1.35)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.border, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Nassreddin — Ateliers tile: green card, amber badge only when a workshop is
  // live or upcoming (owner: no price mention). Same height/radius as _tile.
  Widget _workshopTile({required VoidCallback onTap}) {
    final next = _upcomingWorkshops.isEmpty ? null : _upcomingWorkshops.first;
    final live =
        next != null && (next.doctorStartedAt != null || next.status == 'live');
    final String? badge = next == null
        ? null
        : live
            ? 'En direct'
            : (_upcomingWorkshops.length == 1
                ? '1 à venir'
                : '${_upcomingWorkshops.length} à venir');
    final subtitle = next == null
        ? 'Sessions en direct ajoutées par votre médecin'
        : live
            ? '${next.title} · en cours, rejoignez-le'
            : (next.scheduledAt == null
                ? next.title
                : '${next.title} · ${_workshopWhen(next.scheduledAt!)}');
    return Pressable(
      child: Material(
        key: _ateliersKey,
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AppGradients.lead,
              borderRadius: AppRadius.lgAll,
              boxShadow: AppShadows.raised,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.school_rounded,
                      color: AppColors.amber, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text('Ateliers thématiques',
                                style: AppTypography.display(15,
                                    color: Colors.white),
                                overflow: TextOverflow.ellipsis),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: const BoxDecoration(
                                  color: AppColors.amber,
                                  borderRadius: AppRadius.pillAll),
                              child: Text(badge,
                                  style: AppTypography.sans(10,
                                      weight: FontWeight.w800,
                                      color: AppColors.forest)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sans(11.5,
                              color: Colors.white.withValues(alpha: 0.78),
                              height: 1.35)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.white.withValues(alpha: 0.6), size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Category rail — reads the same _categories list the dropdown used
  // ---------------------------------------------------------------------------

  Widget _categoryRail() {
    if (_categories.isEmpty) return SizedBox(key: _chipsKey, height: 0);
    final all = <String?>[null, ..._categories];
    return SizedBox(
      key: _chipsKey,
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: all.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = all[i];
          final selected = cat == _selectedCategory;
          return InkWell(
            onTap: () => setState(() => _selectedCategory = cat),
            borderRadius: AppRadius.pillAll,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected ? AppGradients.sage : null,
                color: selected ? null : AppColors.surface,
                borderRadius: AppRadius.pillAll,
                border: Border.all(
                    color: selected ? Colors.transparent : AppColors.border),
              ),
              child: Text(
                cat ?? 'Toutes',
                style: AppTypography.sans(12,
                    weight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.textSecondary),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Videos — states unchanged, card redesigned
  // ---------------------------------------------------------------------------

  Widget _buildVideos() {
    if (_loading) {
      // Nassreddin — card-shaped placeholders instead of a spinner.
      return const SkeletonVideoGrid(count: 4);
    }
    if (_error != null) {
      return SizedBox(
        height: 260,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_rounded,
                  color: AppColors.textMuted, size: 44),
              const SizedBox(height: 12),
              Text(_error!,
                  style:
                      AppTypography.sans(13.5, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadVideos,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Réessayer'),
                style: primaryButtonStyle(minimumSize: const Size(0, 44)),
              ),
            ],
          ),
        ),
      );
    }
    final filtered = _filtered;
    if (filtered.isEmpty) {
      final query = _searchQuery.trim();
      final hasFilter = query.isNotEmpty || _selectedCategory != null;
      if (!hasFilter) {
        return const VideoSearchEmptyState(
          title: 'Aucune vidéo disponible',
          message: 'Les vidéos publiées apparaîtront ici.',
        );
      }
      return VideoSearchEmptyState(
        title: 'Aucune vidéo trouvée',
        message: query.isNotEmpty
            ? 'Aucune vidéo ne correspond à « $query »${_selectedCategory != null ? ' dans le thème $_selectedCategory' : ''}. Essayez un autre mot-clé.'
            : 'Aucune vidéo dans le thème $_selectedCategory pour le moment.',
        actionLabel: 'Effacer les filtres',
        onAction: _resetVideoFilters,
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 236,
      ),
      itemBuilder: (context, index) => _videoCard(filtered[index]),
    );
  }

  Widget _videoCard(Video video) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.lgAll,
      clipBehavior: Clip.none,
      child: InkWell(
        onTap: () => _openVideo(video),
        borderRadius: AppRadius.lgAll,
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
              borderRadius: AppRadius.lgAll, boxShadow: AppShadows.card),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: SizedBox(
                      height: 96,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          video.posterUrl != null
                              ? Image.network(
                                  video.posterUrl!,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return const ColoredBox(
                                      color: AppColors.recess,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                            color: AppColors.sage,
                                            strokeWidth: 2),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stack) =>
                                      _thumbnailFallback(video),
                                )
                              : _thumbnailFallback(video),
                          if (video.ageRange != null)
                            Positioned(
                              left: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  borderRadius: AppRadius.pillAll,
                                ),
                                child: Text(video.ageRange!,
                                    style: AppTypography.sans(9.5,
                                        weight: FontWeight.w800,
                                        color: AppColors.forest)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sans(13,
                                weight: FontWeight.w800, height: 1.3)),
                        if (video.description != null) ...[
                          const SizedBox(height: 3),
                          Text(video.description!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.sans(11,
                                  color: AppColors.textMuted, height: 1.4)),
                        ],
                        if (video.category != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: const BoxDecoration(
                                color: AppColors.sageTint,
                                borderRadius: AppRadius.pillAll),
                            child: Text(video.category!,
                                style: AppTypography.sans(10.5,
                                    weight: FontWeight.w800,
                                    color: AppColors.sageText)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              // Play button sits on the seam between image and text.
              Positioned(
                right: 10,
                top: 96 - 17,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.amber,
                      boxShadow: AppShadows.disc),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: AppColors.forest, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Nassreddin — shared forest poster (widgets/video_thumb.dart).
  Widget _thumbnailFallback(Video video) => VideoThumbFallback(video: video);
}
