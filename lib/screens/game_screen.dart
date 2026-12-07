import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../domain/board_utils.dart';
import '../l10n/app_localizations.dart';
import '../models/enums.dart';
import '../providers/account_provider.dart';
import '../providers/game_provider.dart';
import '../services/growth_analytics.dart';
import '../services/invite_service.dart';
import '../theme/design_tokens.dart';
import '../theme/saidi_art.dart';
import '../widgets/board.dart';
import '../widgets/chat_sheet.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;
  final Difficulty? difficulty;
  const GameScreen({super.key, required this.mode, this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final String _guestChatId;
  GameProvider? _game;
  bool _resultShown = false;
  bool _statsRecorded = false;
  bool _leaving = false;
  bool _chatNoticeShown = false;
  bool _gameStartLogged = false;

  @override
  void initState() {
    super.initState();
    _guestChatId =
        'guest-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 20)}';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final gp = context.read<GameProvider>();
      _game = gp;
      if (widget.mode == GameMode.online) {
        gp.setMode(GameMode.online, difficulty: widget.difficulty);
      } else {
        gp.startLocalGame(widget.mode, difficulty: widget.difficulty);
      }
    });
  }

  @override
  void dispose() {
    _game?.stopActiveGame();
    super.dispose();
  }

  String _difficultyName(BuildContext context, Difficulty d) {
    final l10n = AppLocalizations.of(context);
    switch (d) {
      case Difficulty.easy:
        return l10n.easy;
      case Difficulty.medium:
        return l10n.medium;
      case Difficulty.hard:
        return l10n.hard;
      case Difficulty.expert:
        return l10n.expert;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final l10n = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);

    final stageText = gp.s.phase == Phase.placement
        ? l10n.placementPhase
        : gp.s.phase == Phase.play
            ? l10n.playPhase
            : l10n.gameOver;
    final playerText = gp.playerColor == null
        ? ''
        : ' (${l10n.you}: ${gp.playerColor == Player.red ? l10n.red : l10n.gold})';
    final onlineWaiting = gp.isOnline && !gp.roomPlaying;
    final turnText = gp.s.phase == Phase.ended
        ? (gp.s.redWon
            ? '${l10n.red} ${l10n.winsGame}'
            : gp.s.goldWon
                ? '${l10n.gold} ${l10n.winsGame}'
                : l10n.drawGame)
        : onlineWaiting
            ? l10n.waitingOpponentShort
            : '${l10n.turn}: ${gp.s.turn == Player.red ? l10n.red : l10n.gold}$playerText';

    if (gp.s.phase == Phase.ended && !_resultShown) {
      _resultShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showResultDialog(context, gp);
      });
    }
    if (gp.s.phase != Phase.ended) {
      _resultShown = false;
      _statsRecorded = false;
    }
    _logGameStartIfNeeded(gp);
    _recordResultIfNeeded(context, gp);

    if (gp.unreadChat > 0 && !_chatNoticeShown) {
      _chatNoticeShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            backgroundColor: SegaTokens.surfaceAlt,
            duration: const Duration(seconds: 4),
            content: Row(
              children: [
                const Icon(Icons.mark_chat_unread_outlined,
                    color: SegaTokens.gold, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.newChatMessage,
                    style: const TextStyle(color: SegaTokens.textPrimary),
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: l10n.openChat,
              textColor: SegaTokens.gold,
              onPressed: () => _openChat(context, gp),
            ),
          ),
        );
      });
    } else if (gp.unreadChat == 0) {
      _chatNoticeShown = false;
    }

    final canReply = widget.mode == GameMode.singlePlayer &&
        gp.s.phase == Phase.play &&
        gp.s.turn == Player.gold &&
        !gp.aiThinking &&
        !gp.s.extraCaptureMove;

    return PopScope(
      canPop: !gp.isOnline || gp.s.phase == Phase.ended || _leaving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await _askLeave(context);
        if (leave != true) return;
        setState(() => _leaving = true);
        await gp.leaveOnlineRoom();
        if (mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SegaEmblem(size: 30, glow: false),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.appName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            if (canReply)
              IconButton(
                icon: const Icon(Icons.reply),
                tooltip: l10n.replyLastMove,
                onPressed: () => gp.replyToLastMove(),
              ),
            if (widget.mode == GameMode.online &&
                gp.roomId != null &&
                gp.roomPlaying)
              IconButton(
                icon: Badge.count(
                  count: gp.unreadChat,
                  isLabelVisible: gp.unreadChat > 0,
                  backgroundColor: SegaTokens.playerRed,
                  textColor: Colors.white,
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                tooltip: l10n.chat,
                onPressed: () => _openChat(context, gp),
              ),
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: l10n.moveLog,
              onPressed: () => _showLog(context),
            ),
            if (widget.mode == GameMode.online)
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: l10n.leaveMatch,
                onPressed: () async {
                  final leave = await _askLeave(context);
                  if (leave != true) return;
                  setState(() => _leaving = true);
                  await gp.leaveOnlineRoom();
                  if (mounted) Navigator.of(context).pop();
                },
              )
            else
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: l10n.playAgain,
                onPressed: () => gp.startLocalGame(
                  widget.mode,
                  difficulty: widget.difficulty,
                ),
              ),
          ],
        ),
        body: SaidiBackdrop(
          horizon: false,
          patternOpacity: 0.04,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight =
                    constraints.maxHeight - mq.padding.top - mq.padding.bottom;
                final boardSize = min(
                  constraints.maxWidth * 0.94,
                  max(210.0, availableHeight - 236),
                ).clamp(210.0, 540.0);

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 56, 12, 20),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight - 56),
                    child: Column(
                      children: [
                        _statusPanel(context, gp, l10n, stageText, turnText),
                        if (gp.opponentDisconnected) ...[
                          const SizedBox(height: 8),
                          _offlineBanner(l10n),
                        ],
                        const SizedBox(height: 12),
                        if (gp.isOnline && !gp.roomPlaying)
                          _onlineGate(context, gp, l10n, boardSize)
                        else
                          Center(
                            child: SizedBox(
                              width: boardSize,
                              height: boardSize,
                              child: Row(
                                children: [
                                  const Expanded(child: BoardWidget()),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 14,
                                    height: boardSize,
                                    child:
                                        _EvaluationBar(cells: gp.s.cells),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: SaidiCard(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            accent: SegaTokens.nileLight,
                            child: Row(
                              children: [
                                const Icon(Icons.tips_and_updates_outlined,
                                    color: SegaTokens.nileLight, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _hint(context, gp),
                                    style: const TextStyle(
                                      color: SegaTokens.textSecondary,
                                      fontSize: 13,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (gp.isOnline) ...[
                          const SizedBox(height: 10),
                          _playersStrip(context, gp, l10n),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          l10n.brandFooter,
                          style: const TextStyle(
                            color: SegaTokens.textMuted,
                            fontSize: 10.5,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusPanel(BuildContext context, GameProvider gp,
      AppLocalizations l10n, String stageText, String turnText) {
    final turnIsMine = gp.isOnline &&
        gp.roomPlaying &&
        gp.playerColor != null &&
        gp.s.turn == gp.playerColor;
    return SaidiCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      accent: turnIsMine ? SegaTokens.gold : SegaTokens.goldDark,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stageText,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: SegaTokens.goldLight,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      gp.isOnline && gp.s.phase != Phase.ended
                          ? (turnIsMine ? l10n.turnYours : l10n.turnTheirs)
                          : turnText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: turnIsMine
                            ? SegaTokens.nileLight
                            : SegaTokens.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _miniPiece(SegaTokens.playerRed),
                      const SizedBox(width: 5),
                      Text('${12 - gp.s.redPlaced}',
                          style: const TextStyle(
                              color: SegaTokens.textPrimary,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(width: 12),
                      _miniPiece(SegaTokens.playerGold),
                      const SizedBox(width: 5),
                      Text('${12 - gp.s.goldPlaced}',
                          style: const TextStyle(
                              color: SegaTokens.textPrimary,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  if (widget.mode == GameMode.singlePlayer &&
                      widget.difficulty != null)
                    Text(
                      '${l10n.aiLevel}: ${_difficultyName(context, widget.difficulty!)}',
                      style: const TextStyle(
                          color: SegaTokens.textMuted, fontSize: 10.5),
                    ),
                  if (gp.isOnline)
                    Text(
                      gp.opponentOnline
                          ? (l10n.opponent)
                          : l10n.waitingOpponentShort,
                      style: TextStyle(
                        color: gp.opponentOnline
                            ? SegaTokens.nileLight
                            : SegaTokens.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (gp.aiThinking) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: SegaTokens.gold),
                ),
                const SizedBox(width: 8),
                Text(l10n.aiThinking,
                    style: const TextStyle(
                        color: SegaTokens.textSecondary, fontSize: 11.5)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _offlineBanner(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: SegaTokens.warning.withAlpha(24),
        borderRadius: BorderRadius.circular(SegaTokens.r12),
        border: Border.all(color: SegaTokens.warning.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: SegaTokens.gold, size: 17),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '${l10n.opponentOffline} ${l10n.opponentOfflineBody}',
              style: const TextStyle(
                color: SegaTokens.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareRoomInvite(
      BuildContext context, GameProvider gp, AppLocalizations l10n) async {
    final code = gp.roomId;
    if (code == null) return;
    GrowthAnalytics.instance.log('share_room', data: {'code': code});
    final link = InviteService.roomLink(code);
    final text = l10n.inviteMessage(code, link);
    final opened = await InviteService.shareOnWhatsApp(text);
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.linkCopied)),
    );
  }

  Widget _onlineGate(BuildContext context, GameProvider gp,
      AppLocalizations l10n, double boardSize) {
    final waiting = gp.roomWaiting;
    final abandoned = gp.roomAbandoned;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: min(boardSize, 420)),
        child: SaidiCard(
          accent: abandoned ? SegaTokens.error : SegaTokens.gold,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegaEmblem(size: 88, glow: true),
              const SizedBox(height: 14),
              Text(
                abandoned
                    ? l10n.opponentLeft
                    : waiting
                        ? (gp.roomIsPublic
                            ? l10n.publicWaitingTitle
                            : l10n.onlineWaitingTitle)
                        : l10n.onlineJoinedTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: SegaTokens.goldLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                abandoned
                    ? l10n.opponentLeftBody
                    : waiting
                        ? (gp.roomIsPublic
                            ? l10n.publicWaitingBody
                            : l10n.onlineWaitingBody)
                        : l10n.onlineJoinedBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SegaTokens.textSecondary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              if (waiting && gp.roomId != null) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.roomCode,
                  style: const TextStyle(
                      color: SegaTokens.textMuted, fontSize: 11),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  gp.roomId!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SegaTokens.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    letterSpacing: 3.5,
                    fontFamily: 'monospace',
                    fontFamilyFallback: ['Courier New', 'Roboto Mono'],
                  ),
                ),
                const SizedBox(height: 10),
                SaidiButton(
                  label: l10n.shareOnWhatsapp,
                  icon: Icons.chat_bubble_outline,
                  onPressed: () => _shareRoomInvite(context, gp, l10n),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: gp.roomId!));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.copied)),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(l10n.copyCode),
                ),
                const SizedBox(height: 8),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: SegaTokens.gold),
                ),
              ],
              if (abandoned) ...[
                const SizedBox(height: 14),
                SaidiButton(
                  label: l10n.backToLobby,
                  icon: Icons.arrow_back,
                  onPressed: () async {
                    setState(() => _leaving = true);
                    await gp.leaveOnlineRoom();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _playersStrip(
      BuildContext context, GameProvider gp, AppLocalizations l10n) {
    final me = gp.playerName?.trim();
    final opponent = gp.opponentName.trim();
    return Row(
      children: [
        Expanded(
          child: _playerChip(
            name: me == null || me.isEmpty ? l10n.guest : me,
            color: gp.playerColor == Player.gold
                ? SegaTokens.playerGold
                : SegaTokens.playerRed,
            label: '${l10n.youAre} • ${gp.playerColor == Player.gold ? l10n.gold : l10n.red}',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _playerChip(
            name: opponent.isEmpty ? l10n.waitingOpponentShort : opponent,
            color: gp.playerColor == Player.gold
                ? SegaTokens.playerRed
                : SegaTokens.playerGold,
            label: l10n.opponent,
          ),
        ),
      ],
    );
  }

  Widget _playerChip(
      {required String name, required Color color, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        children: [
          _miniPiece(color),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: SegaTokens.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: color, fontSize: 9.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _hint(BuildContext context, GameProvider gp) {
    final l10n = AppLocalizations.of(context);
    if (gp.isOnline && !gp.roomPlaying) {
      return gp.roomAbandoned
          ? l10n.opponentLeft
          : gp.roomIsPublic
              ? l10n.publicWaitingBody
              : l10n.onlineWaitingBody;
    }
    switch (gp.s.phase) {
      case Phase.placement:
        return l10n.hintPlacement;
      case Phase.play:
        if (gp.s.extraCaptureMove) {
          return l10n.hintExtraCapture;
        }
        return l10n.hintPlay;
      case Phase.ended:
        if (gp.s.redWon) return l10n.hintRedWins;
        if (gp.s.goldWon) return l10n.hintGoldWins;
        return l10n.hintDraw;
    }
  }

  void _logGameStartIfNeeded(GameProvider gp) {
    if (_gameStartLogged) return;
    // The host's game screen opens while waiting; only count the match once
    // the opponent has actually joined.
    if (widget.mode == GameMode.online && !gp.roomPlaying) return;
    _gameStartLogged = true;
    final code = gp.isOnline ? gp.roomId : null;
    GrowthAnalytics.instance.log(
      'game_started',
      eventId: code == null ? null : 'game_started_$code',
      data: {
        'mode': widget.mode.name,
        if (widget.difficulty != null) 'difficulty': widget.difficulty!.name,
        if (code != null) 'code': code,
      },
    );
  }

  void _recordResultIfNeeded(BuildContext context, GameProvider gp) {
    if (gp.s.phase != Phase.ended ||
        gp.s.resultRecorded ||
        _statsRecorded) {
      return;
    }
    _statsRecorded = true;
    gp.s.resultRecorded = true;
    final draw = !gp.s.redWon && !gp.s.goldWon;
    final humanWon = gp.playerColor == Player.gold
        ? gp.s.goldWon
        : gp.s.redWon;
    final onlineCode = gp.isOnline ? gp.roomId : null;
    GrowthAnalytics.instance.log(
      'game_finished',
      eventId: onlineCode == null ? null : 'game_finished_$onlineCode',
      data: {
        'mode': widget.mode.name,
        if (onlineCode != null) 'code': onlineCode,
        if (onlineCode != null)
          'winner': draw ? 'draw' : (gp.s.redWon ? 'red' : 'gold'),
        if (onlineCode == null)
          'result': draw
              ? 'draw'
              : widget.mode == GameMode.twoPlayer
                  ? (gp.s.redWon ? 'red' : 'gold')
                  : (humanWon ? 'win' : 'loss'),
        'red': BoardUtils.countPieces(gp.s.cells, 1),
        'gold': BoardUtils.countPieces(gp.s.cells, 2),
      },
    );
    if (widget.mode == GameMode.twoPlayer) return;
    final acc = context.read<AccountProvider>();
    acc.recordGameResult(
      mode: widget.mode,
      difficulty: widget.difficulty,
      humanWon: humanWon,
      draw: draw,
    );
  }

  Future<void> _showResultDialog(
      BuildContext context, GameProvider gp) async {
    final l10n = AppLocalizations.of(context);
    final draw = !gp.s.redWon && !gp.s.goldWon;
    final won = gp.playerColor == Player.gold ? gp.s.goldWon : gp.s.redWon;
    final redCount = BoardUtils.countPieces(gp.s.cells, 1);
    final goldCount = BoardUtils.countPieces(gp.s.cells, 2);
    final title = draw
        ? l10n.drawGame
        : widget.mode == GameMode.twoPlayer
            ? (gp.s.redWon
                ? '${l10n.red} ${l10n.winsGame}'
                : '${l10n.gold} ${l10n.winsGame}')
            : (won ? l10n.win : l10n.loss);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegaEmblem(size: 92, glow: true),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: SegaTokens.goldLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                gp.s.phase == Phase.ended
                    ? '${l10n.red}: $redCount  •  ${l10n.gold}: $goldCount'
                    : '',
                style: const TextStyle(
                    color: SegaTokens.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              SaidiOutlineButton(
                label: l10n.shareResult,
                icon: Icons.share_outlined,
                onPressed: () => _shareResult(
                    dialogContext, l10n, redCount, goldCount),
              ),
              const SizedBox(height: 10),
              if (widget.mode != GameMode.online) ...[
                SaidiButton(
                  label: l10n.playAgain,
                  icon: Icons.refresh,
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    gp.startLocalGame(widget.mode,
                        difficulty: widget.difficulty);
                  },
                ),
                const SizedBox(height: 10),
              ],
              SaidiOutlineButton(
                label: widget.mode == GameMode.online
                    ? l10n.backToLobby
                    : l10n.mainMenu,
                icon: Icons.home_outlined,
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  if (widget.mode == GameMode.online) {
                    setState(() => _leaving = true);
                    gp.leaveOnlineRoom().then((_) {
                      if (context.mounted) Navigator.of(context).pop();
                    });
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareResult(BuildContext context, AppLocalizations l10n,
      int redCount, int goldCount) async {
    GrowthAnalytics.instance.log(
      'share_result',
      data: {
        'mode': widget.mode.name,
        'red': redCount,
        'gold': goldCount,
      },
    );
    final text = l10n.shareResultMessage(
      redCount,
      goldCount,
      InviteService.appLink(
        campaign: 'result_share',
        ref: GrowthAnalytics.instance.installId,
      ),
    );
    final opened = await InviteService.shareOnWhatsApp(text);
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.shareCopied)),
    );
  }

  Future<bool?> _askLeave(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.leaveMatch),
        content: Text(l10n.leaveConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.stay),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.leave,
                style: const TextStyle(color: SegaTokens.error)),
          ),
        ],
      ),
    );
  }

  void _showLog(BuildContext context) {
    final gp = context.read<GameProvider>();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxHeight: 440),
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text(AppLocalizations.of(context).moveLog,
                  style: const TextStyle(
                      color: SegaTokens.goldLight,
                      fontWeight: FontWeight.w800,
                      fontSize: 17)),
              const SizedBox(height: 10),
              const SaidiDivider(width: 100),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  itemCount: gp.s.gameLog.length,
                  itemBuilder: (_, i) {
                    final index = gp.s.gameLog.length - 1 - i;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(gp.s.gameLog[index],
                          style: const TextStyle(
                              color: SegaTokens.textSecondary,
                              fontSize: 12.5)),
                    );
                  },
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context).close),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openChat(BuildContext context, GameProvider gp) {
    final roomId = gp.roomId;
    if (roomId == null) return;
    if (gp.chatOpen) return;
    final l10n = AppLocalizations.of(context);
    final account = context.read<AccountProvider>();
    final rawName =
        gp.playerName ?? account.cloudUser?.displayName ?? account.account?.name ?? '';
    final senderName =
        rawName.trim().isEmpty ? l10n.guest : rawName.trim();
    final senderId = gp.playerId ?? account.userId ?? _guestChatId;
    final color = gp.myColorName;

    gp.setChatOpen(true);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChatSheet(
        roomId: roomId,
        senderId: senderId,
        senderName: senderName,
        color: color,
      ),
    ).whenComplete(() {
      gp.setChatOpen(false);
      gp.markChatRead();
    });
  }

  Widget _miniPiece(Color color) => Container(
        width: 13,
        height: 13,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.35),
            colors: [Color.lerp(color, Colors.white, 0.4)!, color],
          ),
          border: Border.all(color: Colors.white24, width: 0.7),
        ),
      );
}

class _EvaluationBar extends StatelessWidget {
  final List<int> cells;
  const _EvaluationBar({required this.cells});

  @override
  Widget build(BuildContext context) {
    final redCount = cells.where((v) => v == 1).length;
    final goldCount = cells.where((v) => v == 2).length;
    final diff = redCount - goldCount;
    final t = ((diff + 12) / 24).clamp(0.0, 1.0);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: SegaTokens.gold.withAlpha(70)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            SegaTokens.playerRed,
            SegaTokens.crimson,
            const Color(0xFF2A1D2E),
            SegaTokens.goldDark,
            SegaTokens.playerGold,
          ],
          stops: [0.0, 0.30, 0.5, 0.70, 1.0],
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 6,
              offset: const Offset(0, 3))
        ],
      ),
      child: Align(
        alignment: Alignment(0, 1 - (t * 2)),
        child: Container(
          width: 22,
          height: 2.5,
          color: Colors.white.withAlpha(190),
        ),
      ),
    );
  }
}
