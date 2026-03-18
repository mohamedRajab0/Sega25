import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/enums.dart';
import '../l10n/app_localizations.dart';
import 'piece.dart';

class BoardWidget extends StatefulWidget {
  const BoardWidget({super.key});

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget> {
  // Keep a copy of previous cells to detect which piece moved/was placed.
  List<int> _prevCells = List<int>.filled(25, 0);
  // Replay animation state
  int? _replayFrom;
  int? _replayTo;
  int _lastSeenReplayCounter = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final gp = context.read<GameProvider>();
    // initialize prevCells on first build
    _prevCells = List<int>.from(gp.s.cells);
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final l10n = AppLocalizations.of(context);
    final isArabic = l10n.locale.languageCode == 'ar';
    // If replay requested (counter incremented), schedule a post-frame update
    if (gp.replayCounter != _lastSeenReplayCounter) {
      _lastSeenReplayCounter = gp.replayCounter;
      final from = gp.lastMoveFromIndex;
      final to = gp.lastMoveToIndex;
      if (from != null && to != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _replayFrom = from;
            _replayTo = to;
          });
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (!mounted) return;
            setState(() {
              _replayFrom = null;
              _replayTo = null;
            });
          });
        });
      }
    }

    // detect moved piece between _prevCells and current gp.s.cells
    final moved = _detectMoved(_prevCells, gp.s.cells);
    // update prev for next frame
    _prevCells = List<int>.from(gp.s.cells);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF1A1A1E), Color(0xFF2A2A2E)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFC857), width: 3),
        ),
        child: LayoutBuilder(builder: (context, c) {
          final total = c.biggest.shortestSide - 24;
          const gap = 6.0;
          final cell = (total - gap * 4) / 5;
          return Stack(children: [
            // grid - behind
            CustomPaint(
                size: Size(total, total),
                painter: _GridPainter(isArabic: isArabic)),
            // cells
            for (int r = 0; r < 5; r++)
              for (int cl = 0; cl < 5; cl++)
                Positioned(
                  left: cl * (cell + gap),
                  top: r * (cell + gap),
                  width: cell,
                  height: cell,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => _onTap(context, r * 5 + cl),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        gradient: _cellGradient(gp, r * 5 + cl),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: _cellBorderColor(gp, r * 5 + cl),
                            width: _cellBorderWidth(gp, r * 5 + cl)),
                      ),
                      child: _cellContent(gp, r * 5 + cl),
                    ),
                  ),
                ),
            // pieces - only animate the piece that moved/was placed
            for (int i = 0; i < 25; i++)
              if (gp.s.cells[i] != 0)
                (moved != null && (moved['from'] == i || moved['to'] == i)
                    ? _animatedPiece(context, gp, i, cell, gap)
                    : _staticPiece(context, gp, i, cell, gap)),
            // highlight moves
            for (final i in gp.s.highlightedMoves) _moveDot(i, cell, gap),
            // replay ghost overlay
            if (_replayFrom != null && _replayTo != null)
              _replayGhost(_replayFrom!, _replayTo!, cell, gap, gp),
          ]);
        }),
      ),
    );
  }

  Map<String, int>? _detectMoved(List<int> before, List<int> after) {
    // Look for a single move: one cell reduced (from) and one increased (to)
    int? from;
    int? to;
    for (int i = 0; i < 25; i++) {
      if (before[i] != after[i]) {
        if (before[i] != 0 && after[i] == 0) {
          from = i;
        } else if (before[i] == 0 && after[i] != 0) {
          to = i;
        }
      }
    }
    if (from != null && to != null) return {'from': from, 'to': to};
    // Also handle placement step where only a new piece appears (no from)
    if (from == null && to != null) return {'from': -1, 'to': to};
    return null;
  }

  Widget _staticPiece(
      BuildContext context, GameProvider gp, int i, double cell, double gap) {
    final row = i ~/ 5;
    final col = i % 5;
    final left = col * (cell + gap) + cell * 0.1;
    final top = row * (cell + gap) + cell * 0.1;
    final size = cell * 0.8;
    final isSelected = gp.s.selectedIndex == i;
    final isLastMoved = gp.s.lastMovedIndex == i;
    final color =
        gp.s.cells[i] == 1 ? Colors.redAccent : const Color(0xFFFFC857);

    return Positioned(
      left: left,
      top: top,
      width: size,
      height: size,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: gp.s.phase == Phase.placement ? null : () => gp.selectOrMove(i),
        child: Stack(
          children: [
            if (isLastMoved)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context)
                            .colorScheme
                            .secondary
                            .withAlpha((0.18 * 255).round()),
                        blurRadius: 22,
                        spreadRadius: 4,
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
                animationValue: 1.0),
            if (isLastMoved)
              Positioned(
                top: size * 0.06,
                right: size * 0.06,
                child: Container(
                  width: size * 0.16,
                  height: size * 0.16,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha((0.45 * 255).round()),
                          blurRadius: 8)
                    ],
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _animatedPiece(
      BuildContext context, GameProvider gp, int i, double cell, double gap) {
    final row = i ~/ 5;
    final col = i % 5;
    final left = col * (cell + gap) + cell * 0.1;
    final top = row * (cell + gap) + cell * 0.1;
    final size = cell * 0.8;
    final isSelected = gp.s.selectedIndex == i;
    final isLastMoved = gp.s.lastMovedIndex == i;
    final color =
        gp.s.cells[i] == 1 ? Colors.redAccent : const Color(0xFFFFC857);

    return AnimatedPositioned(
      left: left,
      top: top,
      width: size,
      height: size,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: gp.s.phase == Phase.placement ? null : () => gp.selectOrMove(i),
        child: Stack(
          children: [
            if (isLastMoved)
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOut,
                  builder: (context, t, child) {
                    final base = Theme.of(context).colorScheme.secondary;
                    return Transform.translate(
                      offset: Offset(0, 4 * (1 - t)),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: base.withAlpha((0.18 * t * 255).round()),
                              blurRadius: 22 * t + 6,
                              spreadRadius: 4 * t,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            EnhancedGamePiece(
                color: color,
                diameter: size,
                selected: isSelected,
                glowing: isLastMoved,
                animationValue: 1.0),
            if (isLastMoved)
              Positioned(
                top: size * 0.06,
                right: size * 0.06,
                child: Container(
                  width: size * 0.16,
                  height: size * 0.16,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha((0.45 * 255).round()),
                          blurRadius: 8)
                    ],
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _replayGhost(
      int from, int to, double cell, double gap, GameProvider gp) {
    final fromRow = from ~/ 5;
    final fromCol = from % 5;
    final toRow = to ~/ 5;
    final toCol = to % 5;
    final startLeft = fromCol * (cell + gap) + cell * 0.1;
    final startTop = fromRow * (cell + gap) + cell * 0.1;
    final endLeft = toCol * (cell + gap) + cell * 0.1;
    final endTop = toRow * (cell + gap) + cell * 0.1;
    final size = cell * 0.8;

    // color based on the piece that was at `to` after the move (or before)
    final color =
        gp.s.cells[to] == 1 ? Colors.redAccent : const Color(0xFFFFC857);

    return AnimatedPositioned(
      left: startLeft,
      top: startTop,
      width: size,
      height: size,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 900),
        builder: (context, t, child) {
          final left = startLeft + (endLeft - startLeft) * t;
          final top = startTop + (endTop - startTop) * t;
          return Positioned(
            left: left,
            top: top,
            width: size,
            height: size,
            child: Opacity(
              opacity: 0.85 * (1 - (t - 0.5).abs() * 2),
              child: EnhancedGamePiece(
                  color: color,
                  diameter: size,
                  selected: false,
                  glowing: true,
                  animationValue: 1.0),
            ),
          );
        },
      ),
    );
  }

  void _onTap(BuildContext context, int idx) {
    final gp = context.read<GameProvider>();
    if (gp.mode == GameMode.online &&
        gp.playerColor != null &&
        gp.s.turn != gp.playerColor) {
      return;
    }
    if (gp.mode == GameMode.singlePlayer && gp.s.turn == Player.gold) return;
    if (gp.s.phase == Phase.placement) {
      gp.placeAt(idx);
    } else if (gp.s.phase == Phase.play) {
      gp.selectOrMove(idx);
      gp.ensureTurnHasMoveOrPass();
    }
  }

  Widget _moveDot(int i, double cell, double gap) {
    final row = i ~/ 5;
    final col = i % 5;
    final left = col * (cell + gap) + cell * 0.3;
    final top = row * (cell + gap) + cell * 0.3;
    final size = cell * 0.4;
    return Positioned(
      left: left,
      top: top,
      width: size,
      height: size,
      child: IgnorePointer(
        ignoring: true, // let taps fall through to the cell beneath
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.8, end: 1.2),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: Container(
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context)
                        .colorScheme
                        .secondary
                        .withAlpha((0.9 * 255).round())),
                child: const Icon(Icons.my_location,
                    color: Colors.white, size: 14),
              ),
            );
          },
        ),
      ),
    );
  }

  LinearGradient _cellGradient(GameProvider gp, int index) {
    final r = index ~/ 5;
    final cl = index % 5;
    final isLight = (r + cl) % 2 == 0;
    const baseLight = LinearGradient(
        colors: [Color(0xFF4A4A4E), Color(0xFF3A3A3E)]); // Modern light gray
    const baseDark = LinearGradient(
        colors: [Color(0xFF1A1A1E), Color(0xFF0A0A0E)]); // Deep dark
    final base = isLight ? baseLight : baseDark;

    if (index == GameProvider.middleIndex && gp.s.phase == Phase.placement) {
      return const LinearGradient(
          colors: [Color(0xFF8B0000), Color(0xFF5A0000)]); // Crimson for lock
    }
    if (gp.s.selectedIndex == index) {
      return LinearGradient(colors: [
        Color.fromARGB((0.4 * 255).round(), 0x00, 0xBF, 0xFF),
        Color.fromARGB((0.2 * 255).round(), 0x1E, 0x90, 0xFF)
      ]); // Blue for selection
    }
    if (gp.s.highlightedMoves.contains(index)) {
      return LinearGradient(colors: [
        Color.fromARGB((0.3 * 255).round(), 0x32, 0xCD, 0x32),
        Color.fromARGB((0.1 * 255).round(), 0x22, 0x8B, 0x22)
      ]); // Lime green for moves
    }
    return base;
  }

  Color _cellBorderColor(GameProvider gp, int index) {
    if (gp.s.selectedIndex == index) {
      return const Color(0xFFFFC857);
    }
    if (gp.s.highlightedMoves.contains(index)) {
      return Color.fromARGB((0.6 * 255).round(), 0xFF, 0xC8, 0x57);
    }
    return const Color(0xFF3A3A3E);
  }

  double _cellBorderWidth(GameProvider gp, int index) {
    if (gp.s.selectedIndex == index) {
      return 2.5;
    }
    if (gp.s.highlightedMoves.contains(index)) {
      return 2.0;
    }
    return 1.0;
  }

  Widget _cellContent(GameProvider gp, int index) {
    if (index == GameProvider.middleIndex && gp.s.phase == Phase.placement) {
      return const Center(child: Icon(Icons.lock, color: Colors.red, size: 22));
    }
    return const SizedBox.shrink();
  }
}

class _GridPainter extends CustomPainter {
  final bool isArabic;

  _GridPainter({this.isArabic = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Color.fromARGB((0.25 * 255).round(), 0xFF, 0xC8, 0x57)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final borderPaint = Paint()
      ..color = const Color(0xFFFFC857)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)), borderPaint);
    const gap = 6.0;
    final cell = (size.width - gap * 4) / 5;
    for (int i = 1; i < 5; i++) {
      final x = i * (cell + gap);
      final y = i * (cell + gap);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paintLine);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintLine);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
