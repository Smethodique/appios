// Nassreddin — the app needs the camera and the microphone for every video
// call and live. This service centralises the permission prompts so the app
// asks right before joining a call or live (never at launch), and offers the
// system settings if access was refused for good.

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:medcin_app/core/theme/app_tokens.dart';

abstract final class CallPermissions {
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
        title: Text(ctx.l10n.drCamMicRequired),
        content: Text(ctx.l10n.drCamMicBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.drLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sage,
              foregroundColor: Colors.white,
            ),
            child: Text(ctx.l10n.drOpenSettings),
          ),
        ],
      ),
    );
    if (openSettings == true) await openAppSettings();
    return false;
  }
}
