// Nassreddin — notifications screen reshaped to the DrImane design: forest
// header with back and "Tout lire", one bubble-row card per notification with
// an icon bubble coloured by type, unread rows highlighted. Loading and
// mark-as-read logic are unchanged.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/growth_alert_l10n.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/presentation/screens/main_shell.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';

class AppNotification {
  final int id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final String createdAt;
  final Map<String, dynamic> data;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
    this.data = const {},
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      read: json['read_at'] != null,
      createdAt: json['created_at'] ?? '',
      data: _parseData(json['data']),
    );
  }

  static Map<String, dynamic> _parseData(dynamic raw) {
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}
    }
    return const {};
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.get(ApiConfig.notificationsEndpoint);
      final list = data['notifications'] as List? ?? [];
      setState(() {
        _items = list.map((j) => AppNotification.fromJson(j as Map<String, dynamic>)).toList();
        _loading = false;
      });
      MainShell.notificationRefreshTick.value++;
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _markRead(AppNotification n) async {
    await ApiService.post('/notifications/${n.id}/read', body: {});
    _load();
  }

  Future<void> _markAll() async {
    await ApiService.post('/notifications/read-all', body: {});
    _load();
  }

  IconData _icon(String type) {
    if (type.contains('vaccine')) return Icons.vaccines;
    if (type.contains('appointment')) return Icons.event;
    if (type.contains('growth')) return Icons.show_chart_rounded;
    if (type.contains('live')) return Icons.live_tv;
    if (type.contains('subscription')) return Icons.card_membership;
    return Icons.notifications;
  }

  /// Each notification family gets one gradient, so the list scans by colour.
  Gradient _gradient(String type) {
    if (type.contains('vaccine')) return AppGradients.sage;
    if (type.contains('appointment')) return AppGradients.amber;
    if (type.contains('growth')) return AppGradients.sage;
    if (type.contains('live')) return AppGradients.tan;
    if (type.contains('subscription')) return AppGradients.amber;
    return AppGradients.sage;
  }

  Color _iconColor(String type) =>
      (type.contains('appointment') || type.contains('subscription') || type.contains('live'))
          ? AppColors.forest
          : Colors.white;

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.read).length;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          DomeHeader(
            title: context.l10n.cntNotificationsTitle,
            subtitle: unread == 0 ? context.l10n.cntAllRead : context.l10n.cntUnreadNotifications(unread),
            showBack: true,
            actions: [
              if (unread > 0)
                RoundHeaderButton(icon: Icons.done_all_rounded, onTap: _markAll),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
                : _items.isEmpty
                    ? _empty()
                    : RefreshIndicator(
                        color: AppColors.sage,
                        onRefresh: _load,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 18, AppSpacing.gutter, 28),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (context, i) => _row(_items[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconBubble(icon: Icons.notifications_none_rounded, size: 64),
            const SizedBox(height: 16),
            Text(context.l10n.cntNoNotifications, style: AppTypography.display(18)),
            const SizedBox(height: 6),
            Text(context.l10n.cntNotificationsEmptyBody,
                textAlign: TextAlign.center,
                style: AppTypography.sans(13, color: AppColors.textSecondary, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _row(AppNotification n) {
    var title = n.title;
    var body = n.body;
    if (n.type.contains('growth') && n.data.isNotEmpty) {
      final localized = localizedGrowthNotification(
        context.l10n,
        data: n.data,
        fallbackTitle: n.title,
        fallbackBody: n.body,
      );
      if (localized != null) {
        title = localized.title;
        body = localized.body;
      }
    }
    return BubbleTile(
      leading: IconBubble(icon: _icon(n.type), gradient: _gradient(n.type), iconColor: _iconColor(n.type)),
      title: title,
      subtitle: body.isEmpty ? n.createdAt : body,
      highlighted: !n.read,
      trailing: n.read
          ? null
          : Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(color: AppColors.amber, shape: BoxShape.circle),
            ),
      onTap: () => _markRead(n),
    );
  }
}
