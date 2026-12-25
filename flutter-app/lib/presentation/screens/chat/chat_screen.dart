import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
// Nassreddin — shared dome header.
import 'package:medcin_app/presentation/widgets/dome_header.dart';
import 'package:medcin_app/presentation/widgets/primary_button.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/domain/models/chat.dart';
import 'package:medcin_app/data/services/chat_service.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class ChatScreen extends StatefulWidget {
  final ChatUser peer;
  const ChatScreen({super.key, required this.peer});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  bool _closed = false;
  StreamSubscription? _sub;

  ChatService get _svc => ChatService.instance;

  bool get _lockedForMe => _closed && !_svc.isDoctor;

  @override
  void initState() {
    super.initState();
    _closed = widget.peer.closed;
    _load();
    _refreshState();
    _svc.ensureConnected();
    _sub = _svc.incoming.listen((msg) {
      if (msg.senderId == widget.peer.id && mounted) {
        setState(() => _messages.add(msg));
        _scrollBottom();
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final msgs = await _svc.fetchMessages(widget.peer.id);
      if (mounted) setState(() => _messages = msgs);
      _scrollBottom();
    } catch (e) {
      debugPrint('load messages: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refreshState() async {
    try {
      final closed = await _svc.fetchConversationClosed(widget.peer.id);
      if (mounted && closed != _closed) {
        setState(() => _closed = closed);
      }
    } catch (e) {
      debugPrint('conversation state: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    final l10n = context.l10n;
    if (_lockedForMe) {
      _showError(l10n.bkChatClosedByDoctor);
      return;
    }
    setState(() => _sending = true);
    _controller.clear();
    try {
      final m = await _svc.sendMessage(widget.peer.id, text);
      if (mounted) {
        setState(() => _messages.add(m));
        _scrollBottom();
      }
    } on ApiException catch (e) {
      _controller.text = text;
      final closedByDoctor = e.code == 'conversation_closed' ||
          (e.statusCode == 403 &&
              e.message.toLowerCase().contains('fermée par le médecin'));
      if (closedByDoctor) {
        if (mounted) setState(() => _closed = true);
        _showError(e.message.isNotEmpty
            ? e.message
            : l10n.bkChatWasClosed);
      } else {
        _showError(e.message.trim().isNotEmpty
            ? e.message
            : l10n.bkSendFailed);
      }
    } catch (_) {
      _controller.text = text;
      _showError(l10n.bkSendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _time(String? iso) {
    if (iso == null) return '';
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final myId = _svc.myId;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — dome header with the peer name and the connection pill;
      // the message list and composer below are unchanged.
      body: Column(
        children: [
          DomeHeader(
            title: widget.peer.name,
            subtitle: _lockedForMe
                ? context.l10n.bkConversationClosed
                : context.l10n.bkYourDoctor,
            showBack: true,
            actions: [
              GestureDetector(
                onTap: () => _svc.ensureConnected(),
                child: ValueListenableBuilder<String>(
                  valueListenable: _svc.connectionStatus,
                  builder: (_, status, __) {
                    final connected = status == 'connected';
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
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
                              color:
                                  connected ? AppColors.amber : Colors.white54,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                              connected
                                  ? context.l10n.bkConnected
                                  : context.l10n.bkOffline,
                              style: AppTypography.sans(11,
                                  weight: FontWeight.w800,
                                  color: Colors.white)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.sage))
                : _messages.isEmpty
                    ? Center(
                        child: Text(context.l10n.bkStartConversation,
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(14),
                        itemCount: _messages.length,
                        itemBuilder: (context, i) =>
                            _bubble(_messages[i], myId),
                      ),
          ),
          if (_lockedForMe)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline_rounded,
                      size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.bkChatClosedBanner,
                      style: AppTypography.sans(12.5,
                          color: AppColors.textSecondary, height: 1.35),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) => _send(),
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: context.l10n.bkMessageHint,
                        hintStyle: const TextStyle(color: AppColors.border),
                        filled: true,
                        fillColor: AppColors.canvas,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                    style: primaryIconButtonStyle(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage m, int? myId) {
    final mine = m.isMine(myId ?? -1);
    // Nassreddin — direction-aware: my messages sit on the end side (right in
    // French, left in Arabic), the tail corner follows.
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: mine ? AppColors.sage : Colors.white,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(16),
            topEnd: const Radius.circular(16),
            bottomStart: Radius.circular(mine ? 16 : 4),
            bottomEnd: Radius.circular(mine ? 4 : 16),
          ),
          border: mine ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              m.content,
              style: TextStyle(
                color: mine ? Colors.white : AppColors.sageText,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _time(m.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: mine ? Colors.white70 : AppColors.border,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
