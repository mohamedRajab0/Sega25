import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/enums.dart';
import '../providers/game_provider.dart';
import '../theme/design_tokens.dart';
import 'piece.dart';

class BoardWidget extends StatefulWidget {
  const BoardWidget({super.key});

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget> {
  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final l10n = AppLocalizations.of(context);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Semantics(
        label: l10n.appName,
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6B4027), Color(0xFF3B2317), Color(0xFF24140D)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SegaTokens.gold, width: 2.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(120),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: SegaTokens.gold.withAlpha(28),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: LayoutBuilder(builder: (context, c) {
              final total = c.biggest.shortestSide;
              const gap = 5.0;
              final cell = (total - gap * 4) / 5;
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: const _BoardFramePainter()),
                  ),
                  for (int r = 0; r < 5; r++)
                    for (int cl = 0; cl < 5; cl++)
                      Positioned(
                        left: cl * (cell + gap),
                        top: r * (cell + gap),
                        width: cell,
                        height: cell,
                        child: _cell(context, gp, r * 5 + cl, cell),
                      ),
                  for (int i = 0; i < 25; i++)
                    if (gp.s.cells[i] != 0)
                      _piece(context, gp, i, cell, gap),
                  for (final i in gp.s.highlightedMoves)
                    _moveDot(i, cell, gap),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, GameProvider gp, int index, double cell) {
    final selected = gp.s.selectedIndex == index;
    final legal = gp.s.highlightedMoves.contains(index);
    final locked =
        index == GameProvider.middleIndex && gp.s.phase == Phase.placement;
    final r = index ~/ 5;
    final cl = index % 5;
    final light = (r + cl).isEven;

    final Color top;
    final Color bottom;
    if (locked) {
      top = const Color(0xFF6E1A26);
      bottom = const Color(0xFF3E0D16);
    } else if (selected) {
      top = const Color(0xFF1E6F73);
      bottom = const Color(0xFF0E3D42);
    } else if (legal) {
      top = const Color(0xFF4A3A1E);
      bottom = const Color(0xFF2C2112);
    } else if (light) {
      top = const Color(0xFF4A3020);
      bottom = const Color(0xFF332014);
    } else {
      top = const Color(0xFF372217);
      bottom = const Color(0xFF25150E);
    }

    final borderColor = selected
        ? SegaTokens.selection
        : legal
            ? SegaTokens.gold
            : Colors.white.withAlpha(light ? 22 : 12);

    return Semantics(
      button: true,
      selected: selected,
      label: '${index + 1}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTap(context, index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [top, bottom],
            ),
            borderRadius: BorderRadius.circular(cell * 0.16),
            border: Border.all(
              color: borderColor,
              width: selected || legal ? 1.8 : 0.8,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: SegaTokens.selection.withAlpha(90),
                      blurRadius: 10,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
          child: locked
              ? Center(
                  child: Container(
                    padding: EdgeInsets.all(cell * 0.16),
                    decoration: BoxDecoration(
                      color: SegaTokens.gold.withAlpha(28),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: SegaTokens.gold.withAlpha(120)),
                    ),
                    child: Icon(
                      Icons.lock_outline,
                      color: SegaTokens.goldLight,
                      size: cell * 0.32,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _piece(
      BuildContext context, GameProvider gp, int i, double cell, double gap) {
    final row = i ~/ 5;
    final col = i % 5;
    final left = col * (cell + gap) + cell * 0.08;
    final top = row * (cell + gap) + cell * 0.08;
    final size = cell * 0.84;
    final isRed = gp.s.cells[i] == 1;
    final isSelected = gp.s.selectedIndex == i;
    final isLastMoved = gp.s.lastMovedIndex == i;
    final color = isRed ? SegaTokens.playerRed : SegaTokens.playerGold;

    return Positioned(
      left: left,
      top: top,
      width: size,
      height: size,
      child: Semantics(
        label: isRed ? 'red ${i + 1}' : 'gold ${i + 1}',
        selected: isSelected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: gp.s.phase == Phase.placement
              ? null
              : () => gp.selectOrMove(i),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isLastMoved)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: SegaTokens.nileLight.withAlpha(80),
                          blurRadius: 18,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              EnhancedGamePiece(
                color: color,
                diameter: size,
                selected: isSelected,
                glowing: isLastMoved,
                animationValue: 1.0,
              ),
              if (isLastMoved)
                Positioned(
                  top: size * 0.04,
                  right: size * 0.04,
                  child: Container(
                    width: size * 0.19,
                    height: size * 0.19,
                    decoration: BoxDecoration(
                      color: SegaTokens.nile,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: SegaTokens.goldLight.withAlpha(180),
                          width: 0.8),
                    ),
                    child: Icon(Icons.check,
                        color: SegaTokens.parchment, size: size * 0.13),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moveDot(int i, double cell, double gap) {
    final row = i ~/ 5;
    final col = i % 5;
    final left = col * (cell + gap) + cell * 0.31;
    final top = row * (cell + gap) + cell * 0.31;
    final size = cell * 0.38;
    return Positioned(
      left: left,
      top: top,
      width: size,
      height: size,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.82, end: 1.08),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SegaTokens.gold.withAlpha(230),
                border: Border.all(
                    color: SegaTokens.goldLight.withAlpha(220), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: SegaTokens.gold.withAlpha(90),
                    blurRadius: 8,
                  )
                ],
              ),
              child: Icon(Icons.circle,
                  size: size * 0.38, color: SegaTokens.goldDark),
            ),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context, int idx) {
    final gp = context.read<GameProvider>();
    if (gp.s.phase == Phase.ended) return;
    if (gp.isOnline) {
      if (!gp.roomPlaying || gp.roomAbandoned) return;
      if (gp.playerColor == null || gp.s.turn != gp.playerColor) return;
    }
    if (gp.mode == GameMode.singlePlayer && gp.s.turn == Player.gold) return;
    if (gp.s.phase == Phase.placement) {
      gp.placeAt(idx);
    } else if (gp.s.phase == Phase.play) {
      gp.selectOrMove(idx);
    }
  }
}

class _BoardFramePainter extends CustomPainter {
  const _BoardFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Woven kilim frame around the board.
    final band = Paint()
      ..color = SegaTokens.gold.withAlpha(22)
      ..style = PaintingStyle.fill;
    final crimson = Paint()
      ..color = SegaTokens.crimson.withAlpha(55)
      ..style = PaintingStyle.fill;
    final nile = Paint()
      ..color = SegaTokens.nile.withAlpha(45)
      ..style = PaintingStyle.fill;

    const step = 22.0;
    final count = (size.width / step).ceil() + 1;
    for (int i = 0; i < count; i++) {
      final x = i * step;
      final top = Path()
        ..moveTo(x, 0)
        ..lineTo(x + step / 2, 7)
        ..lineTo(x + step, 0)
        ..close();
      final bottom = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + step / 2, size.height - 7)
        ..lineTo(x + step, size.height)
        ..close();
      canvas.drawPath(top, i.isEven ? crimson : nile);
      canvas.drawPath(bottom, i.isEven ? nile : crimson);
      final left = Path()
        ..moveTo(0, x)
        ..lineTo(7, x + step / 2)
        ..lineTo(0, x + step)
        ..close();
      final right = Path()
        ..moveTo(size.width, x)
        ..lineTo(size.width - 7, x + step / 2)
        ..lineTo(size.width, x + step)
        ..close();
      canvas.drawPath(left, i.isEven ? band : crimson);
      canvas.drawPath(right, i.isEven ? crimson : band);
    }

    // Subtle wood grain.
    final grain = Paint()
      ..color = Colors.black.withAlpha(18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (int i = 0; i < 9; i++) {
      final y = size.height * (i + 1) / 10;
      final path = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(size.width * 0.35, y + 4, size.width * 0.62, y)
        ..quadraticBezierTo(size.width * 0.82, y - 3, size.width, y + 2);
      canvas.drawPath(path, grain);
    }

    // Corner diamonds.
    final diamond = Paint()..color = SegaTokens.gold.withAlpha(110);
    for (final c in [
      Offset(12, 12),
      Offset(size.width - 12, 12),
      Offset(12, size.height - 12),
      Offset(size.width - 12, size.height - 12),
    ]) {
      final path = Path()
        ..moveTo(c.dx, c.dy - 5)
        ..lineTo(c.dx + 5, c.dy)
        ..lineTo(c.dx, c.dy + 5)
        ..lineTo(c.dx - 5, c.dy)
        ..close();
      canvas.drawPath(path, diamond);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardFramePainter oldDelegate) => false;
}
