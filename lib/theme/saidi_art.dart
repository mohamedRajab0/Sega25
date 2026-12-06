import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'design_tokens.dart';

/// Paints a subtle Sa'idi kilim lattice. Kept low-contrast so text stays king.
class SaidiPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;
  final double spacing;

  const SaidiPatternPainter({
    this.color = SegaTokens.gold,
    this.opacity = 0.05,
    this.spacing = 54,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = color.withAlpha((opacity * 255).round());

    final step = spacing;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        final offset = ((y / step).round().isEven) ? 0.0 : step / 2;
        final cx = x + offset;
        final path = Path()
          ..moveTo(cx, y - step * 0.22)
          ..lineTo(cx + step * 0.22, y)
          ..lineTo(cx, y + step * 0.22)
          ..lineTo(cx - step * 0.22, y)
          ..close();
        canvas.drawPath(path, line);
      }
    }

    // A woven band along the top and bottom edges.
    final bandPaint = Paint()
      ..color = color.withAlpha((opacity * 1.8 * 255).round())
      ..style = PaintingStyle.fill;
    const bandHeight = 7.0;
    final triangles = (size.width / 18).ceil() + 2;
    for (int i = 0; i < triangles; i++) {
      final x = i * 18.0;
      final top = Path()
        ..moveTo(x, 0)
        ..lineTo(x + 9, bandHeight)
        ..lineTo(x + 18, 0)
        ..close();
      final bottom = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + 9, size.height - bandHeight)
        ..lineTo(x + 18, size.height)
        ..close();
      canvas.drawPath(top, bandPaint);
      canvas.drawPath(bottom, bandPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SaidiPatternPainter oldDelegate) =>
      oldDelegate.opacity != opacity ||
      oldDelegate.spacing != spacing ||
      oldDelegate.color != color;
}

/// Palm, felucca and mud-brick silhouettes along the bottom of a screen.
class SaidiHorizonPainter extends CustomPainter {
  final Color color;
  final double opacity;

  const SaidiHorizonPainter({
    this.color = const Color(0xFF07050C),
    this.opacity = 0.75,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withAlpha((opacity * 255).round());
    final w = size.width;
    final h = size.height;

    // Distant mud-brick skyline with domes.
    final skyline = Path()..moveTo(0, h);
    skyline.lineTo(0, h * 0.90);
    skyline.lineTo(w * 0.10, h * 0.90);
    skyline.lineTo(w * 0.10, h * 0.86);
    skyline.arcTo(
      Rect.fromCircle(center: Offset(w * 0.14, h * 0.86), radius: w * 0.045),
      math.pi,
      math.pi,
      false,
    );
    skyline.lineTo(w * 0.18, h * 0.90);
    skyline.lineTo(w * 0.30, h * 0.90);
    skyline.lineTo(w * 0.30, h * 0.83);
    skyline.lineTo(w * 0.34, h * 0.83);
    skyline.lineTo(w * 0.34, h * 0.90);
    skyline.lineTo(w * 0.55, h * 0.90);
    skyline.lineTo(w * 0.55, h * 0.87);
    skyline.lineTo(w * 0.64, h * 0.87);
    skyline.lineTo(w * 0.64, h * 0.90);
    skyline.lineTo(w * 0.78, h * 0.90);
    skyline.lineTo(w * 0.78, h * 0.84);
    skyline.arcTo(
      Rect.fromCircle(center: Offset(w * 0.82, h * 0.84), radius: w * 0.04),
      math.pi,
      math.pi,
      false,
    );
    skyline.lineTo(w, h * 0.90);
    skyline.lineTo(w, h);
    skyline.close();
    canvas.drawPath(skyline, paint);

    // Palm trees at both bottom corners.
    _palm(canvas, paint, Offset(w * 0.09, h), w * 0.20, 1);
    _palm(canvas, paint, Offset(w * 0.93, h), w * 0.17, -1);

    // A small felucca sail on the horizon.
    final sail = Path()
      ..moveTo(w * 0.66, h * 0.84)
      ..lineTo(w * 0.70, h * 0.74)
      ..lineTo(w * 0.72, h * 0.84)
      ..close();
    canvas.drawPath(sail, paint);
  }

  void _palm(Canvas canvas, Paint paint, Offset origin, double height, int dir) {
    final trunk = Path()
      ..moveTo(origin.dx, origin.dy)
      ..cubicTo(
        origin.dx - dir * height * 0.08,
        origin.dy - height * 0.35,
        origin.dx + dir * height * 0.10,
        origin.dy - height * 0.65,
        origin.dx + dir * height * 0.05,
        origin.dy - height,
      )
      ..lineTo(origin.dx + dir * height * 0.12, origin.dy - height * 0.98)
      ..cubicTo(
        origin.dx + dir * height * 0.17,
        origin.dy - height * 0.65,
        origin.dx - dir * height * 0.02,
        origin.dy - height * 0.35,
        origin.dx + dir * height * 0.06,
        origin.dy,
      )
      ..close();
    canvas.drawPath(trunk, paint);

    final crown = Offset(origin.dx + dir * height * 0.06, origin.dy - height);
    for (int i = 0; i < 6; i++) {
      final angle = -math.pi * 0.92 + i * (math.pi * 0.32);
      final tip = Offset(
        crown.dx + math.cos(angle) * height * 0.42,
        crown.dy + math.sin(angle) * height * 0.30,
      );
      final control = Offset(
        crown.dx + math.cos(angle) * height * 0.22,
        crown.dy + math.sin(angle) * height * 0.22 - height * 0.08,
      );
      final frond = Path()
        ..moveTo(crown.dx, crown.dy)
        ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(
          control.dx,
          control.dy + height * 0.045,
          crown.dx,
          crown.dy + height * 0.012,
        )
        ..close();
      canvas.drawPath(frond, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SaidiHorizonPainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.color != color;
}

/// Full-screen Sa'idi backdrop used by the menu, lobby and game screens.
class SaidiBackdrop extends StatelessWidget {
  final Widget child;
  final bool horizon;
  final bool showMoon;
  final double patternOpacity;

  const SaidiBackdrop({
    super.key,
    required this.child,
    this.horizon = true,
    this.showMoon = true,
    this.patternOpacity = 0.045,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: SegaTokens.nightGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showMoon)
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      SegaTokens.gold.withAlpha(34),
                      SegaTokens.gold.withAlpha(10),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          CustomPaint(
            painter: SaidiPatternPainter(opacity: patternOpacity),
          ),
          if (horizon)
            Positioned.fill(
              child: CustomPaint(painter: const SaidiHorizonPainter()),
            ),
          child,
        ],
      ),
    );
  }
}

/// The master Sega 25 emblem: a woven kilim ring around a 5×5 board.
class SegaEmblem extends StatelessWidget {
  final double size;
  final bool glow;

  const SegaEmblem({super.key, this.size = 120, this.glow = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _EmblemPainter(glow: glow),
      ),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  final bool glow;

  _EmblemPainter({required this.glow});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final r = radius * 0.92;

    if (glow) {
      final glowPaint = Paint()
        ..color = SegaTokens.gold.withAlpha(40)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawCircle(center, r * 0.98, glowPaint);
    }

    // Outer night disc.
    canvas.drawCircle(
      center,
      r,
      Paint()..color = const Color(0xFF151020),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.035
        ..color = SegaTokens.goldDark,
    );

    // Kilim ring band.
    final bandRadius = r * 0.86;
    canvas.drawCircle(
      center,
      bandRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.115
        ..color = const Color(0xFF241627),
    );

    const segments = 24;
    final colors = [
      SegaTokens.crimson,
      SegaTokens.gold,
      SegaTokens.nile,
      SegaTokens.terracotta,
    ];
    for (int i = 0; i < segments; i++) {
      final angle = (math.pi * 2 / segments) * i;
      final paint = Paint()
        ..color = colors[i % colors.length].withAlpha(i.isEven ? 235 : 190)
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final diamond = Path()
        ..moveTo(0, -bandRadius - r * 0.052)
        ..lineTo(r * 0.036, -bandRadius)
        ..lineTo(0, -bandRadius + r * 0.052)
        ..lineTo(-r * 0.036, -bandRadius)
        ..close();
      canvas.drawPath(diamond, paint);
      canvas.restore();
    }
    canvas.drawCircle(
      center,
      bandRadius + r * 0.062,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = SegaTokens.gold.withAlpha(180),
    );
    canvas.drawCircle(
      center,
      bandRadius - r * 0.062,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = SegaTokens.gold.withAlpha(150),
    );

    // Palm fronds fanning behind the board.
    for (int i = 0; i < 7; i++) {
      final angle = math.pi * 1.08 + i * (math.pi * 0.14);
      final tip = Offset(
        center.dx + math.cos(angle) * r * 0.74,
        center.dy + math.sin(angle) * r * 0.62,
      );
      final frond = Path()
        ..moveTo(center.dx, center.dy - r * 0.08)
        ..quadraticBezierTo(
          center.dx + math.cos(angle) * r * 0.38,
          center.dy + math.sin(angle) * r * 0.46,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          center.dx + math.cos(angle) * r * 0.42,
          center.dy + math.sin(angle) * r * 0.30,
          center.dx,
          center.dy - r * 0.02,
        )
        ..close();
      canvas.drawPath(
        frond,
        Paint()..color = SegaTokens.gold.withAlpha(40),
      );
    }

    // Wooden board.
    final boardSide = size.shortestSide * 0.57;
    final boardRect = Rect.fromCenter(
      center: center,
      width: boardSide,
      height: boardSide,
    );
    final boardRRect =
        RRect.fromRectAndRadius(boardRect, Radius.circular(boardSide * 0.07));

    canvas.drawRRect(
      boardRRect.shift(Offset(0, boardSide * 0.025)),
      Paint()
        ..color = Colors.black.withAlpha(120)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawRRect(
      boardRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B4027), Color(0xFF3B2317), Color(0xFF24140D)],
        ).createShader(boardRect),
    );
    canvas.drawRRect(
      boardRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = boardSide * 0.022
        ..color = SegaTokens.gold,
    );
    canvas.drawRRect(
      boardRRect.deflate(boardSide * 0.035),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = SegaTokens.goldLight.withAlpha(120),
    );

    // 5×5 brass grid.
    final inner = boardRect.deflate(boardSide * 0.085);
    final linePaint = Paint()
      ..color = SegaTokens.goldLight.withAlpha(150)
      ..strokeWidth = math.max(0.8, boardSide * 0.007);
    for (int i = 1; i < 5; i++) {
      final t = i / 5;
      final x = inner.left + inner.width * t;
      final y = inner.top + inner.height * t;
      canvas.drawLine(Offset(x, inner.top), Offset(x, inner.bottom), linePaint);
      canvas.drawLine(Offset(inner.left, y), Offset(inner.right, y), linePaint);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner, Radius.circular(boardSide * 0.03)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = linePaint.strokeWidth
        ..color = SegaTokens.goldLight.withAlpha(110),
    );

    // Stones in a balanced opening position.
    final cell = inner.width / 5;
    final stoneRadius = cell * 0.29;
    final redCells = [(0, 0), (0, 2), (0, 4), (1, 1), (1, 3)];
    final goldCells = [(4, 0), (4, 2), (4, 4), (3, 1), (3, 3)];
    for (final c in redCells) {
      _stone(canvas, inner, c, cell, stoneRadius, SegaTokens.crimson,
          SegaTokens.crimsonLight);
    }
    for (final c in goldCells) {
      _stone(canvas, inner, c, cell, stoneRadius, SegaTokens.goldDark,
          SegaTokens.goldLight);
    }
  }

  void _stone(Canvas canvas, Rect inner, (int, int) cell, double cellSize,
      double stoneRadius, Color dark, Color light) {
    final cx = inner.left + (cell.$2 + 0.5) * cellSize;
    final cy = inner.top + (cell.$1 + 0.5) * cellSize;
    final center = Offset(cx, cy);
    canvas.drawCircle(
      center + Offset(0, stoneRadius * 0.22),
      stoneRadius,
      Paint()..color = Colors.black.withAlpha(95),
    );
    canvas.drawCircle(
      center,
      stoneRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.05,
          colors: [light, dark, dark.withAlpha(220)],
          stops: const [0.0, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: stoneRadius)),
    );
    canvas.drawCircle(
      center,
      stoneRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white.withAlpha(55),
    );
    canvas.drawCircle(
      center + Offset(-stoneRadius * 0.3, -stoneRadius * 0.34),
      stoneRadius * 0.22,
      Paint()..color = Colors.white.withAlpha(120),
    );
  }

  @override
  bool shouldRepaint(covariant _EmblemPainter oldDelegate) =>
      oldDelegate.glow != glow;
}

/// Emblem + Arabic wordmark lockup.
class SegaLogo extends StatelessWidget {
  final double emblemSize;
  final bool showTagline;
  final double? wordmarkSize;
  final Color? wordmarkColor;

  const SegaLogo({
    super.key,
    this.emblemSize = 132,
    this.showTagline = true,
    this.wordmarkSize,
    this.wordmarkColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegaEmblem(size: emblemSize),
        SizedBox(height: emblemSize * 0.10),
        Text(
          l10n.appName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'ArefRuqaa',
            fontSize: wordmarkSize ?? emblemSize * 0.30,
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: wordmarkColor ?? SegaTokens.goldLight,
            shadows: [
              Shadow(
                color: SegaTokens.gold.withAlpha(90),
                blurRadius: 18,
              ),
              const Shadow(color: Colors.black54, offset: Offset(0, 2)),
            ],
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 7),
          Text(
            l10n.brandTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: SegaTokens.sand,
            ),
          ),
        ],
      ],
    );
  }
}

/// Carved-plaster card with a woven gold edge.
class SaidiCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? accent;
  final double radius;

  const SaidiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.accent,
    this.radius = SegaTokens.r18,
  });

  @override
  Widget build(BuildContext context) {
    final edge = accent ?? SegaTokens.gold;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF241A2C), Color(0xFF170F1E)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: edge.withAlpha(120), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(90),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Primary brass button with a subtle woven edge.
class SaidiButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? foreground;
  final double height;

  const SaidiButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.color,
    this.foreground,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    final base = color ?? SegaTokens.gold;
    final fg = foreground ?? SegaTokens.textOnGold;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SegaTokens.r14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(base, Colors.white, 0.22)!,
              base,
              Color.lerp(base, Colors.black, 0.18)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: base.withAlpha(70),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: fg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SegaTokens.r14),
              side: BorderSide(
                color: Colors.white.withAlpha(onPressed == null ? 10 : 40),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Outline button with a Nile/brass accent.
class SaidiOutlineButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;

  const SaidiOutlineButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? SegaTokens.nileLight;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: BorderSide(color: accent.withAlpha(180), width: 1.4),
          backgroundColor: accent.withAlpha(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SegaTokens.r14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: accent),
              const SizedBox(width: 9),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small woven divider.
class SaidiDivider extends StatelessWidget {
  final double width;
  final Color? color;

  const SaidiDivider({super.key, this.width = 120, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? SegaTokens.gold;
    return SizedBox(
      width: width,
      height: 10,
      child: CustomPaint(painter: _DividerPainter(color: c)),
    );
  }
}

class _DividerPainter extends CustomPainter {
  final Color color;

  _DividerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withAlpha(160);
    final mid = size.height / 2;
    final step = 12.0;
    for (double x = 0; x < size.width; x += step) {
      final path = Path()
        ..moveTo(x, mid)
        ..lineTo(x + step / 2, mid - 3.5)
        ..lineTo(x + step, mid)
        ..lineTo(x + step / 2, mid + 3.5)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DividerPainter oldDelegate) =>
      oldDelegate.color != color;
}
