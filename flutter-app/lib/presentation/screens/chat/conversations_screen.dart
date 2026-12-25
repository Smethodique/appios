// Nassreddin — "Messages" tab reshaped to the DrImane design: forest header
// with the connection status, conversations as bubble-row cards with an
// initials avatar, date and an amber unread pill. Realtime subscription,
// refresh and navigation are unchanged.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:go_router/go_router.dart';
import 'package:medcin_app/presentation/widgets/empty_state.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/domain/models/chat.dart';
import 'package:medcin_app/presentation/screens/chat/chat_screen.dart';
import 'package:medcin_app/data/services/chat_service.dart';
import 'package:medcin_app/presentation/widgets/bubble_tile.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';

class ConversationsScreen extends StatefulWidget {
  final bool showBack;
  const ConversationsScreen({super.key, this.showBack = false});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  List<ChatUser> _convs = [];
  bool _loading = true;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _refresh();
    _sub = ChatService.instance.incoming.listen((_) => _refresh());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final convs = await ChatService.instance.fetchConversations();
      if (mounted) setState(() => _convs = convs);
    } catch (e) {
      debugPrint('conversations: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(ChatUser peer) async {
    ChatService.instance.setActivePeer(peer.id);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(peer: peer)),
    );
    ChatService.instance.setActivePeer(null);
    _refresh();
  }

  String _fmtTime(String? iso) {
    if (iso == null) return '';
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  String _initials(String name) =>
      name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();

  /// Connection pill in the header; tapping it reconnects and refreshes.
  Widget _statusChip() {
    return ValueListenableBuilder<String>(
      valueListenable: ChatService.instance.connectionStatus,
      builder: (_, status, __) {
        final connected = status == 'connected';
        return InkWell(
          onTap: () {
            ChatService.instance.ensureConnected();
            _refresh();
          },
          borderRadius: AppRadius.pillAll,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: AppRadius.pillAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: connected ? AppColors.amber : Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 6),
                Text(connected ? context.l10n.bkConnected : context.l10n.bkOffline,
                    style: AppTypography.sans(11, weight: FontWeight.w800, color: Colors.white)),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          DomeHeader(
            title: context.l10n.bkMessagingTitle,
            subtitle: context.l10n.messagesSubtitle,
            showBack: widget.showBack ? true : null,
            // Opened from the profile: the arrow must land on the profile tab,
            // not on a previous router entry (the bottom shell keeps branches).
            onBack: widget.showBack ? () => context.go('/profile') : null,
            actions: [_statusChip()],
          ),
          ValueListenableBuilder<String?>(
            valueListenable: ChatService.instance.lastError,
            builder: (_, err, __) {
              if (err == null || ChatService.instance.connectionStatus.value == 'connected') {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 14, AppSpacing.gutter, 0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      ChatService.instance.lastError.value = null;
                      ChatService.instance.ensureConnected();
                      _refresh();
                    },
                    borderRadius: AppRadius.mdAll,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: const BoxDecoration(color: AppColors.dangerTint, borderRadius: AppRadius.mdAll),
                      child: Row(
                        children: [
                          const Icon(Icons.wifi_off_rounded, size: 16, color: AppColors.danger),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.l10n.bkRealtimeUnavailable(err),
                              style: AppTypography.sans(12, color: AppColors.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
                : _convs.isEmpty
                    ? _empty()
                    : RefreshIndicator(
                        color: AppColors.sage,
                        onRefresh: _refresh,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 18, AppSpacing.gutter, 110),
                          itemCount: _convs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, i) => _row(_convs[i]),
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
        // Nassreddin — empty state; the doctor opens conversations, so no action.
        child: EmptyState(
          icon: Icons.chat_bubble_outline_rounded,
          title: context.l10n.bkNoConversations,
          // Owner: only the doctor opens a conversation, so no action here.
          body: context.l10n.bkNoConversationsBody,
        ),
      ),
    );
  }

  Widget _row(ChatUser c) {
    final unread = c.unread > 0;
    return BubbleTile(
      leading: InitialsAvatar(_initials(c.name)),
      title: c.name,
      subtitle: c.last ?? '—',
      highlighted: unread,
      onTap: () => _open(c),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_fmtTime(c.lastAt), style: AppTypography.sans(10.5, color: AppColors.textMuted)),
          if (c.closed) ...[
            const SizedBox(height: 4),
            Text(context.l10n.bkConversationClosedShort,
                style: AppTypography.sans(10.5,
                    weight: FontWeight.w700, color: AppColors.textMuted)),
          ],
          if (unread) ...[
            const SizedBox(height: 5),
            StatusPill.amber(c.unread > 99 ? '99+' : '${c.unread}'),
          ],
        ],
      ),
    );
  }
}
