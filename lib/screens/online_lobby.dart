import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/enums.dart';
import '../providers/account_provider.dart';
import '../providers/game_provider.dart';
import '../services/growth_analytics.dart';
import '../services/invite_service.dart';
import '../services/online_service.dart';
import '../theme/design_tokens.dart';
import '../theme/saidi_art.dart';
import 'game_screen.dart';

class OnlineLobbyScreen extends StatefulWidget {
  /// Invite code captured from a shared link, prefilled in the join field.
  final String? initialCode;

  /// When true the lobby joins [initialCode] immediately after the first frame.
  final bool autoJoin;

  /// When true quick match starts automatically after the first frame.
  ///
  /// Used by the "Play now" button so a new player lands in a match with a
  /// single tap.
  final bool autoQuickMatch;

  const OnlineLobbyScreen({
    super.key,
    this.initialCode,
    this.autoJoin = false,
    this.autoQuickMatch = false,
  });

  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _busy = false;

  bool get _fromInvite => widget.initialCode != null;

  @override
  void initState() {
    super.initState();
    final code = InviteService.normalizeCode(widget.initialCode);
    if (code != null) {
      _codeController.text = code;
      if (widget.autoJoin) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _joinRoom();
        });
      }
    } else if (widget.autoQuickMatch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _quickMatch();
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _playerName(AccountProvider account, AppLocalizations l10n) {
    final raw = account.cloudUser?.displayName ?? account.account?.name ?? '';
    return raw.trim().isEmpty ? l10n.guest : raw.trim();
  }

  String _playerId(AccountProvider account) {
    return account.userId ??
        'guest-${DateTime.now().millisecondsSinceEpoch}-${identityHashCode(this)}';
  }

  int _playerRating(AccountProvider account) {
    final value = account.account?.stats['rating'];
    return value is int ? value : 1200;
  }

  String _errorMessage(Object error, AppLocalizations l10n) {
    if (error is OnlineException) {
      switch (error.code) {
        case OnlineErrorCode.roomNotFound:
          return l10n.roomNotFound;
        case OnlineErrorCode.roomFull:
          return l10n.roomFull;
        case OnlineErrorCode.cannotJoinOwn:
          return l10n.cannotJoinOwn;
        case OnlineErrorCode.unavailable:
          return l10n.error;
      }
    }
    return l10n.error;
  }

  void _showError(Object error) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_errorMessage(error, l10n))),
    );
  }

  Future<void> _quickMatch() async {
    if (_busy) return;
    setState(() => _busy = true);
    GrowthAnalytics.instance.log(
      'quick_match_started',
      data: {'source': widget.autoQuickMatch ? 'play_now' : 'lobby'},
    );
    try {
      final l10n = AppLocalizations.of(context);
      final account = context.read<AccountProvider>();
      final game = context.read<GameProvider>();
      final outcome = await game.quickMatch(
        playerId: _playerId(account),
        playerName: _playerName(account, l10n),
        playerPhoto: account.account?.profilePath,
        playerRating: _playerRating(account),
      );
      GrowthAnalytics.instance.log(
        outcome == QuickMatchOutcome.joined
            ? 'quick_match_joined'
            : 'quick_match_created',
        data: {'code': game.roomId},
      );
      if (outcome == QuickMatchOutcome.created) {
        GrowthAnalytics.instance.log(
          'room_created',
          data: {'code': game.roomId, 'visibility': 'public'},
        );
      }
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const GameScreen(mode: GameMode.online),
        ),
      );
    } catch (error) {
      GrowthAnalytics.instance.log(
        'quick_match_failed',
        data: {
          'error': error is OnlineException ? error.code.name : 'unknown',
        },
      );
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createRoom() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final l10n = AppLocalizations.of(context);
      final account = context.read<AccountProvider>();
      final game = context.read<GameProvider>();
      final roomId = await game.createOnlineRoom(
        hostId: _playerId(account),
        hostName: _playerName(account, l10n),
        hostPhoto: account.account?.profilePath,
        hostRating: _playerRating(account),
      );
      GrowthAnalytics.instance.log(
        'room_created',
        data: {'code': roomId, 'visibility': 'private'},
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const GameScreen(mode: GameMode.online),
        ),
      );
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinRoom() async {
    var id = _codeController.text.replaceAll(RegExp(r'\s+'), '').trim();
    // New room codes are six uppercase characters; accepting lowercase input
    // saves players from retyping after autocorrect changes the case.
    if (id.length == 6) id = id.toUpperCase();
    if (id.isEmpty) {
      _showError(
          const OnlineException(OnlineErrorCode.roomNotFound));
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final l10n = AppLocalizations.of(context);
      final account = context.read<AccountProvider>();
      final game = context.read<GameProvider>();
      await game.joinOnlineRoom(
        id,
        guestId: _playerId(account),
        guestName: _playerName(account, l10n),
        guestPhoto: account.account?.profilePath,
        guestRating: _playerRating(account),
      );
      InviteService.onJoined();
      GrowthAnalytics.instance.log(
        _fromInvite ? 'invite_join_success' : 'room_joined',
        data: {'code': id},
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const GameScreen(mode: GameMode.online),
        ),
      );
    } catch (error) {
      GrowthAnalytics.instance.log(
        _fromInvite ? 'invite_join_failed' : 'join_failed',
        data: {
          'code': id,
          'error': error is OnlineException ? error.code.name : 'unknown',
        },
      );
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pasteCode() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty || !mounted) return;
    _codeController.text = text;
    _codeController.selection =
        TextSelection.collapsed(offset: _codeController.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.playOnline),
        actions: [
          IconButton(
            tooltip: l10n.instructions,
            onPressed: () => _showOnlineHelp(context, l10n),
            icon: const Icon(Icons.help_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SaidiBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 58, 18, 26),
            children: [
              const Center(
                child: SegaLogo(emblemSize: 104, showTagline: false),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onlineHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SegaTokens.textSecondary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    minHeight: 3,
                    color: SegaTokens.gold,
                    backgroundColor: Color(0xFF2A2030),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SaidiCard(
                accent: SegaTokens.nileLight,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      Icons.bolt,
                      l10n.quickMatch,
                      SegaTokens.nileLight,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.quickMatchHint,
                      style: const TextStyle(
                        color: SegaTokens.textMuted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SaidiButton(
                      label: _busy
                          ? l10n.quickMatchSearching
                          : l10n.quickMatch,
                      icon: Icons.flash_on,
                      color: SegaTokens.nileLight,
                      foreground: const Color(0xFF06201E),
                      onPressed: _busy ? null : _quickMatch,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SaidiCard(
                accent: SegaTokens.gold,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      Icons.add_circle_outline,
                      l10n.privateRoom,
                      SegaTokens.gold,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.onlineWaitingBody,
                      style: const TextStyle(
                        color: SegaTokens.textMuted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SaidiButton(
                      label: l10n.createGame,
                      icon: Icons.add,
                      onPressed: _busy ? null : _createRoom,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SaidiCard(
                accent: SegaTokens.nileLight,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(
                      Icons.login,
                      l10n.joinGame,
                      SegaTokens.nileLight,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _codeController,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      maxLength: 6,
                      buildCounter: (context,
                              {required currentLength,
                              required isFocused,
                              maxLength}) =>
                          null,
                      onSubmitted: (_) => _joinRoom(),
                      style: const TextStyle(
                        color: SegaTokens.textPrimary,
                        fontSize: 15,
                        letterSpacing: 2.4,
                        fontFamily: 'monospace',
                        fontFamilyFallback: ['Courier New', 'Roboto Mono'],
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.enterGameId,
                        prefixIcon: const Icon(Icons.key_outlined,
                            color: SegaTokens.textMuted, size: 20),
                        suffixIcon: IconButton(
                          tooltip: l10n.copy,
                          onPressed: _pasteCode,
                          icon: const Icon(Icons.content_paste,
                              color: SegaTokens.nileLight, size: 19),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SaidiButton(
                      label: l10n.join,
                      icon: Icons.login,
                      color: SegaTokens.nileLight,
                      foreground: const Color(0xFF06201E),
                      onPressed: _busy ? null : _joinRoom,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline,
                      color: SegaTokens.textMuted, size: 13),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      l10n.onlineFooter,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: SegaTokens.textMuted,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.brandFooter,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SegaTokens.textMuted,
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title, Color accent) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: accent.withAlpha(24),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withAlpha(80)),
          ),
          child: Icon(icon, color: accent, size: 17),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: SegaTokens.goldLight,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  void _showOnlineHelp(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SegaEmblem(size: 72, glow: false),
              const SizedBox(height: 10),
              Text(
                l10n.playOnline,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: SegaTokens.goldLight,
                ),
              ),
              const SizedBox(height: 10),
              const SaidiDivider(width: 140),
              const SizedBox(height: 10),
              Text(
                l10n.onlineHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SegaTokens.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.onlineFooter,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SegaTokens.textMuted,
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
