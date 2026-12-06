import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// A carved Sa'idi stone token.
///
/// The shape is a polished disc with a brass inner ring and a small woven
/// diamond, so red and gold pieces read clearly even on a busy kilim board.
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
    );
    _glowAnimation = Tween<double>(begin: 0.55, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _updateAnimationState();
  }

  @override
  void didUpdateWidget(covariant EnhancedGamePiece oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.glowing != widget.glowing) _updateAnimationState();
  }

  void _updateAnimationState() {
    if (widget.glowing) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      if (_controller.isAnimating) _controller.stop();
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diameter;
    return SizedBox(
      width: d,
      height: d,
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          final glowOpacity = widget.glowing
              ? _glowAnimation.value
              : (widget.selected ? 0.85 : 0.0);
          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.selected || widget.glowing)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withAlpha(
                              (glowOpacity * 0.75 * 255).round()),
                          blurRadius: d * (widget.glowing
                              ? 0.36 * _glowAnimation.value
                              : 0.28),
                          spreadRadius: d * (widget.glowing
                              ? 0.14 * _glowAnimation.value
                              : 0.08),
                        ),
                      ],
                    ),
                  ),
                ),
              // Drop shadow under the stone.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(110),
                        blurRadius: d * 0.10,
                        offset: Offset(0, d * 0.055),
                      ),
                    ],
                  ),
                ),
              ),
              // Stone body.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.32, -0.42),
                      radius: 1.08,
                      colors: [
                        Color.lerp(widget.color, Colors.white, 0.52)!,
                        widget.color,
                        Color.lerp(widget.color, Colors.black, 0.34)!,
                      ],
                      stops: const [0.0, 0.66, 1.0],
                    ),
                    border: Border.all(
                      color: widget.selected
                          ? SegaTokens.selection
                          : Colors.black.withAlpha(90),
                      width: widget.selected ? d * 0.055 : d * 0.022,
                    ),
                  ),
                ),
              ),
              // Inner brass ring.
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(d * 0.17),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: SegaTokens.goldLight.withAlpha(
                            widget.selected ? 200 : 120),
                        width: d * 0.016,
                      ),
                    ),
                  ),
                ),
              ),
              // Woven diamond mark.
              Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: d * 0.17,
                  height: d * 0.17,
                  decoration: BoxDecoration(
                    color: SegaTokens.goldLight.withAlpha(
                        widget.selected ? 220 : 150),
                    borderRadius: BorderRadius.circular(d * 0.02),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(50),
                        blurRadius: d * 0.02,
                      ),
                    ],
                  ),
                ),
              ),
              // Glossy highlight.
              Positioned(
                left: d * 0.18,
                top: d * 0.11,
                child: Container(
                  width: d * 0.30,
                  height: d * 0.15,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withAlpha(190),
                        Colors.white.withAlpha(20),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(d * 0.1),
                  ),
                ),
              ),
              if (widget.selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: SegaTokens.selection.withAlpha(220),
                        width: d * 0.035,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
