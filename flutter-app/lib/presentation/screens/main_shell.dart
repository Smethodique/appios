import 'dart:async';
import 'package:medcin_app/presentation/router/app_router.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/presentation/widgets/notch_nav_bar.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/data/services/chat_service.dart';
import 'package:medcin_app/presentation/screens/parent/incoming_call_screen.dart';

class MainShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  const MainShell({super.key, required this.navigationShell});

  static final ValueNotifier<int> homeRefreshTick = ValueNotifier<int>(0);
  static final ValueNotifier<int> notificationRefreshTick =
      ValueNotifier<int>(0);
  static final ValueNotifier<int> unreadNotifier = ValueNotifier<int>(0);
  static final ValueNotifier<bool> liveNotifier = ValueNotifier<bool>(false);

  // Nassreddin — the guided tour points at these two tabs.
  static final GlobalKey tabEnfantKey = GlobalKey(debugLabel: 'tab-enfant');
  static final GlobalKey tabAbonnementKey = GlobalKey(debugLabel: 'tab-abonnement');

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  StreamSubscription<Map<String, dynamic>>? _callSub;
  Timer? _unreadTimer;

  @override
  void initState() {
    super.initState();
    ChatService.instance.init();
    MainShell.notificationRefreshTick.addListener(_refreshPulse);
    _listenForCalls();
    _refreshPulse();
    _unreadTimer = Timer.periodic(ApiService.pollInterval(), (_) {
      if (ApiService.isAppActive) _refreshPulse();
    });
  }

  @override
  void dispose() {
    _unreadTimer?.cancel();
    MainShell.notificationRefreshTick.removeListener(_refreshPulse);
    _callSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshPulse() async {
    try {
      final data = await ApiService.get(ApiConfig.pulseEndpoint);
      if (data is! Map) return;
      final unread = data['unread'];
      MainShell.unreadNotifier.value = (unread as num?)?.toInt() ?? 0;
      MainShell.liveNotifier.value = data['has_live'] == true;
    } catch (_) {}
  }

  void _listenForCalls() {
    _callSub = ChatService.instance.callInvited.listen((callData) {
      if (!mounted) return;
      final doctorName = callData['doctor_name'] as String? ?? 'Docteur';
      final roomUrl = callData['url'] as String? ?? '';
      final roomName = callData['room_name'] as String? ?? '';
      if (roomUrl.isEmpty || roomName.isEmpty) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => IncomingCallScreen(
            doctorName: doctorName,
            roomUrl: roomUrl,
            roomName: roomName,
          ),
        ),
      );
    });
  }

  void _selectTab(int index) {
    // Nassreddin — a tick under the finger on each tab change.
    HapticFeedback.selectionClick();
    if (index == 0 && index != widget.navigationShell.currentIndex) {
      MainShell.homeRefreshTick.value++;
    }
    if (index != widget.navigationShell.currentIndex) {
      MainShell.notificationRefreshTick.value++;
    }
    // Nassreddin — the open tab tapped again: back to its first page, closing
    // sub-pages such as "Appels du Médecin" (they are pushed with Navigator).
    if (index == widget.navigationShell.currentIndex) {
      shellBranchKeys[index].currentState?.popUntil((route) => route.isFirst);
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Nassreddin — the flat BottomNavigationBar (with a full-opacity brand
    // shadow that painted a brown band) is replaced by the notch menu of the
    // redesign. Tab order and routing are unchanged; labels are now French.
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: widget.navigationShell,
      bottomNavigationBar: NotchNavBar(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: _selectTab,
        items: [
          NotchNavItem(icon: Icons.home_rounded, label: context.l10n.navHome),
          NotchNavItem(icon: Icons.child_care_rounded, label: context.l10n.navChild, key: MainShell.tabEnfantKey),
          NotchNavItem(icon: Icons.workspace_premium_rounded, label: context.l10n.navSubscription, key: MainShell.tabAbonnementKey),
          NotchNavItem(icon: Icons.chat_bubble_rounded, label: context.l10n.navMessages),
          NotchNavItem(icon: Icons.person_rounded, label: context.l10n.navProfile),
        ],
      ),
    );
  }
}