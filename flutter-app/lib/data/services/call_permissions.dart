// Nassreddin — the app needs the camera and the microphone for every video
// call and live. This service centralises the permission prompts so the app
// asks once at launch and again before joining a call if the parent declined.

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

abstract final class CallPermissions {
  static const String _askedKey = 'call_permissions_asked_v1';

  /// First launch after install (or after this feature ships): ask for camera
  /// and microphone like the notification prompt does. Later launches stay
  /// quiet; the call screen still asks again if access is missing.
  static Future<void> requestAtLaunch() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_askedKey) ?? false) return;
    } catch (_) {
      // Storage failure: fall through and ask anyway.
    }
    await request();
    try {
      await prefs?.setBool(_askedKey, true);
    } catch (_) {
      // Asking again next launch is harmless.
    }
  }

  /// Asks for camera and microphone access. Safe to call on every launch:
  /// already-granted permissions return immediately without a prompt.
  static Future<bool> request() async {
    try {
      final statuses =
          await [Permission.camera, Permission.microphone].request();
      return statuses.values.every((status) => status.isGranted);
    } catch (_) {
      return false;
    }
  }

  /// Requests the two permissions and, when they were refused for good, offers
  /// a shortcut to the system settings so the parent can still join a call.
  static Future<bool> ensure(BuildContext context) async {
    if (await request()) return true;
    if (!context.mounted) return false;

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Caméra et micro requis'),
        content: const Text(
          'Pour passer ou recevoir un appel vidéo, autorisez la caméra et le '
          'microphone dans les réglages de votre téléphone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Plus tard'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sage,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ouvrir les réglages'),
          ),
        ],
      ),
    );
    if (openSettings == true) await openAppSettings();
    return false;
  }
}
