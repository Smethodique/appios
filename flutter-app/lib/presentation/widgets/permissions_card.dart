// Nassreddin — new file (Dec 2026). "Autorisations" on the profile screen:
// notifications, camera and microphone, each with a switch showing whether
// access is on. Turning one on asks the system the first time; afterwards
// (or to turn one off) the phone's settings page for the app opens, because
// iOS and Android do not let an app change these by itself. The state is read
// again when the person comes back from the settings.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';

class PermissionsCard extends StatefulWidget {
  const PermissionsCard({super.key});

  @override
  State<PermissionsCard> createState() => _PermissionsCardState();
}

class _PermissionsCardState extends State<PermissionsCard>
    with WidgetsBindingObserver {
  bool _notifications = false;
  bool _camera = false;
  bool _microphone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    OneSignal.Notifications.addPermissionObserver(_onPushPermission);
    _refresh();
  }

  @override
  void dispose() {
    OneSignal.Notifications.removePermissionObserver(_onPushPermission);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the phone settings: show what the person changed there.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _onPushPermission(bool granted) {
    if (mounted) setState(() => _notifications = granted);
  }

  Future<void> _refresh() async {
    bool push = false, cam = false, mic = false;
    try {
      push = OneSignal.Notifications.permission;
    } catch (_) {}
    try {
      cam = await Permission.camera.isGranted;
      mic = await Permission.microphone.isGranted;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _notifications = push;
      _camera = cam;
      _microphone = mic;
    });
  }

  Future<void> _toggleNotifications(bool on) async {
    try {
      if (on && await OneSignal.Notifications.canRequest()) {
        await OneSignal.Notifications.requestPermission(false);
      } else {
        await openAppSettings();
      }
    } catch (_) {}
    await _refresh();
  }

  Future<void> _togglePermission(Permission permission, bool on) async {
    try {
      final status = await permission.status;
      // Never asked yet: the system prompt can still appear.
      if (on && !status.isPermanentlyDenied && !status.isRestricted && !status.isGranted) {
        final result = await permission.request();
        // Refused right away on Android counts as "asked": settings next time.
        if (!result.isGranted && result.isPermanentlyDenied) await openAppSettings();
      } else {
        await openAppSettings();
      }
    } catch (_) {}
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    // Browsers manage these themselves; nothing to show on the web build.
    if (kIsWeb) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
          child: Text(
            l10n.permTitle,
            style: AppTypography.sans(13, weight: FontWeight.w800, color: AppColors.textSecondary),
          ),
        ),
        _row(
          icon: Icons.notifications_active_rounded,
          gradient: AppGradients.amber,
          iconColor: AppColors.onAmber,
          title: l10n.permNotifications,
          subtitle: l10n.permNotificationsHint,
          value: _notifications,
          onChanged: _toggleNotifications,
        ),
        const SizedBox(height: AppSpacing.sm),
        _row(
          icon: Icons.videocam_rounded,
          title: l10n.permCamera,
          subtitle: l10n.permCameraHint,
          value: _camera,
          onChanged: (on) => _togglePermission(Permission.camera, on),
        ),
        const SizedBox(height: AppSpacing.sm),
        _row(
          icon: Icons.mic_rounded,
          title: l10n.permMicrophone,
          subtitle: l10n.permMicrophoneHint,
          value: _microphone,
          onChanged: (on) => _togglePermission(Permission.microphone, on),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 8, 6, 0),
          child: Text(
            l10n.permSettingsNote,
            style: AppTypography.sans(11.5, color: AppColors.textMuted, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _row({
    required IconData icon,
    Gradient gradient = AppGradients.sage,
    Color iconColor = Colors.white,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return BubbleTile(
      leading: IconBubble(icon: icon, gradient: gradient, iconColor: iconColor),
      title: title,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.sage,
      ),
    );
  }
}
