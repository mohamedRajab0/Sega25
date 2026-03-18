import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../providers/game_provider.dart';
import '../widgets/board.dart';
import '../providers/account_provider.dart';
import '../l10n/app_localizations.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;
  final Difficulty? difficulty;
  const GameScreen({super.key, required this.mode, this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    // Configure mode once to avoid rebuild loops from setMode inside build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<GameProvider>()
          .setMode(widget.mode, difficulty: widget.difficulty);
    });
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
    final mq = MediaQuery.of(context);
    final availableWidth = mq.size.width;
    final availableHeight = mq.size.height - mq.padding.top - mq.padding.bottom;
    final boardSize =
        min(availableWidth * 0.94, (availableHeight - 220) * 0.94);

    final l10n = AppLocalizations.of(context);
    final stageText = gp.s.phase == Phase.placement
        ? l10n.placementPhase
        : gp.s.phase == Phase.play
            ? l10n.playPhase
            : l10n.gameOver;
    final playerText = gp.playerColor == null
        ? ''
        : ' (${l10n.you}: ${gp.playerColor == Player.red ? l10n.red : l10n.gold})';
    final turnText = gp.s.phase == Phase.ended
        ? (gp.s.redWon
            ? '${l10n.red} ${l10n.winsGame}'
            : gp.s.goldWon
                ? '${l10n.gold} ${l10n.winsGame}'
                : l10n.drawGame)
        : '${l10n.turn}: ${gp.s.turn == Player.red ? l10n.red : l10n.gold}$playerText';

    // Record stats once when game ends
    if (gp.s.phase == Phase.ended && !gp.s.resultRecorded) {
      final acc = context.read<AccountProvider>();
      final draw = !gp.s.redWon && !gp.s.goldWon;
      final humanWon =
          gp.s.redWon; // assume human is red in single-player/local
      acc.recordGameResult(
          mode: widget.mode,
          difficulty: widget.difficulty,
          humanWon: humanWon,
          draw: draw);
      gp.s.resultRecorded = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        backgroundColor: const Color(0xFF1A1A1E),
        foregroundColor: const Color(0xFFFFC857),
        actions: [
          Builder(builder: (context) {
            final gp = context.watch<GameProvider>();
            final canReply = gp.s.lastMovedIndex != null &&
                gp.s.phase == Phase.play &&
                !gp.aiThinking;
            return IconButton(
                icon: const Icon(Icons.reply),
                tooltip: l10n.replyLastMove,
                onPressed: canReply
                    ? () => context.read<GameProvider>().replyToLastMove()
                    : null);
          }),
          IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => gp.newLocalGame()),
          IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => _showLog(context)),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [
            Color(0xFF0A0A0E),
            Color(0xFF1A1A2E),
            Color(0xFF16213E)
          ]),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1A1A1E), Color(0xFF2A2A2E)]),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFFFC857)),
                  ),
                  child: Column(children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(stageText,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFFFC857))),
                                const SizedBox(height: 6),
                                Row(children: [
                                  const Icon(Icons.sync,
                                      size: 16, color: Color(0xFFFFC857)),
                                  const SizedBox(width: 6),
                                  Text(turnText,
                                      style:
                                          const TextStyle(color: Colors.white)),
                                ]),
                              ]),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(children: [
                                  _miniPiece(Colors.redAccent),
                                  const SizedBox(width: 6),
                                  Text('${12 - gp.s.redPlaced}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 14),
                                  _miniPiece(const Color(0xFFFFC857)),
                                  const SizedBox(width: 6),
                                  Text('${12 - gp.s.goldPlaced}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                                ]),
                                const SizedBox(height: 6),
                                if (widget.mode == GameMode.singlePlayer &&
                                    widget.difficulty != null)
                                  Text(
                                      '${l10n.aiLevel}: ${_difficultyName(context, widget.difficulty!)}',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                              ]),
                        ]),
                    if (gp.aiThinking) ...[
                      const SizedBox(height: 8),
                      const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Color(0xFFFFC857))),
                            SizedBox(width: 8),
                          ]),
                      Text(l10n.aiThinking,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              // Board + evaluation bar
              Center(
                child: SizedBox(
                  width: boardSize,
                  height: boardSize,
                  child: Row(
                    children: [
                      const Expanded(child: BoardWidget()),
                      const SizedBox(width: 8),
                      // evaluation bar
                      SizedBox(
                        width: 18,
                        height: boardSize,
                        child: _EvaluationBar(cells: gp.s.cells),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1E)
                          .withAlpha((0.8 * 255).round()),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFFFC857)
                              .withAlpha((0.3 * 255).round()))),
                  child: Text(_hint(context, gp),
                      style: const TextStyle(color: Colors.white70)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _hint(BuildContext context, GameProvider gp) {
    final l10n = AppLocalizations.of(context);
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

  void _showLog(BuildContext context) {
    final gp = context.read<GameProvider>();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1A1A1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 420),
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Text(AppLocalizations.of(context).moveLog,
                style: const TextStyle(
                    color: Color(0xFFFFC857), fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
                child: ListView.builder(
              itemCount: gp.s.gameLog.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(gp.s.gameLog[i],
                    style: const TextStyle(color: Colors.white70)),
              ),
            )),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context).close,
                    style: const TextStyle(color: Colors.grey))),
          ]),
        ),
      ),
    );
  }

  Widget _miniPiece(Color color) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: Colors.white24)),
      );
}

class _EvaluationBar extends StatelessWidget {
  final List<int> cells;
  const _EvaluationBar({required this.cells});

  @override
  Widget build(BuildContext context) {
    final redCount = cells.where((v) => v == 1).length;
    final goldCount = cells.where((v) => v == 2).length;
    final diff = redCount - goldCount; // positive = red advantage
    // Map diff (-12..12) to 0..1
    final t = ((diff + 12) / 24).clamp(0.0, 1.0);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context)
                .colorScheme
                .primary
                .withAlpha((0.95 * 255).round()),
            Colors.transparent,
            Theme.of(context)
                .colorScheme
                .secondary
                .withAlpha((0.95 * 255).round()),
          ],
          stops: [0.0, 0.5 - (t - 0.5).abs(), 1.0],
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha((0.25 * 255).round()),
              blurRadius: 6)
        ],
      ),
      child: Center(
        child: RotatedBox(
          quarterTurns: -1,
          child: Text(
            '${diff > 0 ? '+' : ''}$diff',
            style: const TextStyle(
                color: Colors.white70, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
