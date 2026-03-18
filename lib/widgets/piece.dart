import 'package:flutter/material.dart';

class EnhancedGamePiece extends StatefulWidget {
  final Color color;
  final double diameter;
  final bool selected;
  final bool glowing;
  final double animationValue;

  const EnhancedGamePiece({
    super.key,
    required this.color,
    required this.diameter,
    this.selected = false,
    this.glowing = false,
    this.animationValue = 1.0,
  });

  @override
  @override
  State<EnhancedGamePiece> createState() => _EnhancedGamePieceState();
}

class _EnhancedGamePieceState extends State<EnhancedGamePiece>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.diameter,
      height: widget.diameter,
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          final glowOpacity = widget.glowing
              ? _glowAnimation.value
              : (widget.selected ? 0.8 : 0.4);
          final blurRadius = (widget.glowing
                  ? 20 * _glowAnimation.value
                  : (widget.selected ? 15 : 10))
              .toDouble();
          final spreadRadius = (widget.glowing
                  ? 8 * _glowAnimation.value
                  : (widget.selected ? 5 : 3))
              .toDouble();
          return Stack(children: [
            if (widget.selected || widget.glowing)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color
                            .withAlpha((glowOpacity * 0.85 * 255).round()),
                        blurRadius: blurRadius,
                        spreadRadius: spreadRadius,
                      ),
                    ],
                  ),
                ),
              ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.28, -0.36),
                    radius: 1.05,
                    colors: [
                      Color.lerp(widget.color, Colors.white, 0.45)!,
                      widget.color,
                      Colors.black.withAlpha((0.14 * 255).round()),
                    ],
                    stops: const [0.0, 0.72, 1.0],
                  ),
                  border: Border.all(
                    color: Theme.of(context).primaryColor.withAlpha(
                        ((widget.selected ? 0.95 : 0.12) * 255).round()),
                    width: widget.selected ? 2.6 : 1.2,
                  ),
                ),
              ),
            ),
            Positioned(
                left: widget.diameter * 0.15,
                top: widget.diameter * 0.1,
                child: Container(
                  width: widget.diameter * 0.35,
                  height: widget.diameter * 0.2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.white.withAlpha((0.9 * 255).round()),
                      Colors.white.withAlpha((0.2 * 255).round())
                    ]),
                    borderRadius: BorderRadius.circular(widget.diameter * 0.1),
                  ),
                )),
            if (widget.selected)
              Positioned.fill(
                  child: DecoratedBox(
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: const Color(0xFFFFC857), width: 2)),
              )),
          ]);
        },
      ),
    );
  }
}
