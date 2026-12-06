import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';
import '../theme/design_tokens.dart';
import '../theme/saidi_art.dart';

/// Bottom-sheet chat used inside an online match.
class ChatSheet extends StatefulWidget {
  final String roomId;
  final String senderId;
  final String senderName;

  /// `red` or `gold`.
  final String color;

  const ChatSheet({
    super.key,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    required this.color,
  });

  @override
  State<ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<ChatSheet> {
  final ChatService _chat = ChatService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  StreamSubscription<List<ChatMessage>>? _subscription;
  List<ChatMessage> _messages = const [];
  bool _loading = true;
  bool _sending = false;
  String? _error;
  DateTime? _lastSentAt;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _subscription?.cancel();
    _loading = true;
    _error = null;
    _subscription = _chat.watchMessages(widget.roomId).listen(
      (messages) {
        if (!mounted) return;
        final wasNearNewest = !_scrollController.hasClients ||
            _scrollController.offset < 120;
        final latestIsMine =
            messages.isNotEmpty && _isMine(messages.last);
        setState(() {
          _messages = messages;
          _loading = false;
          _error = null;
        });
        if (wasNearNewest || latestIsMine) _scrollToNewest();
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      },
    );
  }

  bool _isMine(ChatMessage message) {
    if (message.senderId.isNotEmpty && message.senderId == widget.senderId) {
      return true;
    }
    return message.senderId.isEmpty &&
        message.senderName == widget.senderName;
  }

  void _scrollToNewest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    // Small client-side throttle to avoid accidental double taps.
    final now = DateTime.now();
    if (_lastSentAt != null &&
        now.difference(_lastSentAt!) < const Duration(milliseconds: 500)) {
      return;
    }
    _lastSentAt = now;

    setState(() => _sending = true);
    try {
      final sent = await _chat.sendMessage(
        roomId: widget.roomId,
        senderId: widget.senderId,
        senderName: widget.senderName,
        text: text,
        color: widget.color,
      );
      if (!mounted) return;
      if (sent) {
        _controller.clear();
        _scrollToNewest();
      }
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.messageFailed)),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final sheetHeight = (media.size.height * 0.80)
        .clamp(360.0, media.size.height - media.padding.top - 24);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        height: sheetHeight,
        decoration: BoxDecoration(
          color: const Color(0xFF160F1D),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          border: const Border(
            top: BorderSide(color: SegaTokens.gold, width: 1.6),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(140),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: const SaidiPatternPainter(opacity: 0.03),
                ),
              ),
            ),
            Column(
              children: [
                _buildHeader(context, l10n),
                Divider(
                    height: 1, thickness: 1, color: SegaTokens.gold.withAlpha(40)),
                Expanded(child: _buildMessages(l10n)),
                _buildComposer(l10n),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final accent = widget.color == 'red'
        ? SegaTokens.playerRed
        : SegaTokens.playerGold;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withAlpha(24),
              shape: BoxShape.circle,
              border: Border.all(color: accent.withAlpha(90)),
            ),
            child: Icon(Icons.forum_outlined, color: accent, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chat,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    color: SegaTokens.goldLight,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  widget.senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: SegaTokens.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: SegaTokens.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages(AppLocalizations l10n) {
    if (_loading && _messages.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
            color: SegaTokens.gold, strokeWidth: 2.2),
      );
    }
    if (_error != null && _messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: SegaTokens.textMuted),
          ),
        ),
      );
    }
    if (_messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SegaEmblem(size: 64, glow: false),
              const SizedBox(height: 12),
              Text(
                l10n.noMessages,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: SegaTokens.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[_messages.length - 1 - index];
        return _MessageBubble(
          message: message,
          isMine: _isMine(message),
        );
      },
    );
  }

  Widget _buildComposer(AppLocalizations l10n) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1323),
          border: Border(
            top: BorderSide(color: SegaTokens.gold.withAlpha(30)),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                minLines: 1,
                maxLines: 3,
                maxLength: ChatService.maxMessageLength,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                style: const TextStyle(
                    color: SegaTokens.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: l10n.chatHint,
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFF120D18),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: SegaTokens.gold, width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 46,
              height: 46,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: SegaTokens.brassGradient,
                  boxShadow: [
                    BoxShadow(
                      color: SegaTokens.gold.withAlpha(45),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  tooltip: l10n.send,
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: SegaTokens.textOnGold,
                          ),
                        )
                      : const Icon(Icons.send,
                          size: 20, color: SegaTokens.textOnGold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMine;

  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    final accent = message.color == 'red'
        ? SegaTokens.playerRed
        : SegaTokens.playerGold;
    final time = message.createdAt == null
        ? ''
        : MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(message.createdAt!.toLocal()),
            alwaysUse24HourFormat:
                MediaQuery.of(context).alwaysUse24HourFormat,
          );

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 7),
        decoration: BoxDecoration(
          color: isMine
              ? accent.withAlpha(26)
              : const Color(0xFF241A2C),
          border: Border.all(
            color: isMine ? accent.withAlpha(100) : Colors.white12,
          ),
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(14),
            topEnd: const Radius.circular(14),
            bottomStart: Radius.circular(isMine ? 14 : 3),
            bottomEnd: Radius.circular(isMine ? 3 : 14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMine)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        message.senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              message.text,
              style: const TextStyle(
                color: SegaTokens.textPrimary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              time,
              style: const TextStyle(
                  color: SegaTokens.textMuted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
