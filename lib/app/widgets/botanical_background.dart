import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A living botanical conservatory backdrop with dappled sunlight orbs
/// and smoothly drifting, color-morphing translucent plant leaves.
class BotanicalGlassBackground extends StatefulWidget {
  final Widget child;
  final int leafCount;
  final bool intense;

  const BotanicalGlassBackground({
    super.key,
    required this.child,
    this.leafCount = 12,
    this.intense = false,
  });

  @override
  State<BotanicalGlassBackground> createState() =>
      _BotanicalGlassBackgroundState();
}

class _BotanicalGlassBackgroundState extends State<BotanicalGlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_LeafParticle> _leaves;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();

    final rng = math.Random(42);
    _leaves = List.generate(widget.leafCount, (i) {
      return _LeafParticle(
        xFraction: (i + 0.5) / widget.leafCount + (rng.nextDouble() - 0.5) * 0.08,
        yOffset: rng.nextDouble(),
        size: 20.0 + rng.nextDouble() * 34.0,
        swayAmplitude: 18.0 + rng.nextDouble() * 28.0,
        swayFreq: 1.0 + rng.nextInt(2).toDouble(),
        speed: 0.45 + rng.nextDouble() * 0.75,
        phase: rng.nextDouble() * math.pi * 2,
        colorIndex: i,
        aspect: 0.48 + rng.nextDouble() * 0.22,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark
        ? AppColors.leafAnimationColorsDark
        : AppColors.leafAnimationColorsLight;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base living conservatory gradient
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: isDark
                ? AppColors.darkCanvasGradient
                : AppColors.lightCanvasGradient,
          ),
        ),

        // Animated ambient orbs + color-morphing botanical leaves
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _BotanicalLeafPainter(
                  progress: _controller.value,
                  leaves: _leaves,
                  palette: palette,
                  isDark: isDark,
                  intense: widget.intense,
                ),
                size: Size.infinite,
              );
            },
          ),
        ),

        // Foreground app content
        widget.child,
      ],
    );
  }
}

class _LeafParticle {
  final double xFraction;
  final double yOffset;
  final double size;
  final double swayAmplitude;
  final double swayFreq;
  final double speed;
  final double phase;
  final int colorIndex;
  final double aspect;

  const _LeafParticle({
    required this.xFraction,
    required this.yOffset,
    required this.size,
    required this.swayAmplitude,
    required this.swayFreq,
    required this.speed,
    required this.phase,
    required this.colorIndex,
    required this.aspect,
  });
}

class _BotanicalLeafPainter extends CustomPainter {
  final double progress;
  final List<_LeafParticle> leaves;
  final List<Color> palette;
  final bool isDark;
  final bool intense;

  _BotanicalLeafPainter({
    required this.progress,
    required this.leaves,
    required this.palette,
    required this.isDark,
    required this.intense,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * math.pi * 2;

    // 1. Dappled sunlight / mist orbs that gently breathe & color-shift
    _drawOrb(
      canvas,
      Offset(
        size.width * (0.16 + 0.06 * math.sin(t)),
        size.height * (0.12 + 0.04 * math.cos(t)),
      ),
      size.width * 0.48,
      Color.lerp(palette[1], palette[3], (math.sin(t) + 1) / 2)!
          .withValues(alpha: isDark ? 0.14 : 0.24),
    );
    _drawOrb(
      canvas,
      Offset(
        size.width * (0.86 + 0.05 * math.cos(t * 0.8)),
        size.height * (0.36 + 0.06 * math.sin(t * 0.8)),
      ),
      size.width * 0.44,
      Color.lerp(palette[2], palette[4], (math.cos(t) + 1) / 2)!
          .withValues(alpha: isDark ? 0.13 : 0.20),
    );
    _drawOrb(
      canvas,
      Offset(
        size.width * (0.28 + 0.08 * math.sin(t * 0.7 + 1.2)),
        size.height * (0.82 + 0.05 * math.cos(t * 0.7)),
      ),
      size.width * 0.52,
      Color.lerp(palette[0], palette[1], (math.sin(t + 1.5) + 1) / 2)!
          .withValues(alpha: isDark ? 0.15 : 0.18),
    );

    // 2. Corner botanical canopy silhouettes (gently swaying leaves at top corners)
    _drawCanopyFrond(
      canvas,
      const Offset(-12, 18),
      baseAngle: 0.45 + 0.06 * math.sin(t),
      length: 115,
      color: Color.lerp(palette[0], palette[2], (math.sin(t) + 1) / 2)!
          .withValues(alpha: isDark ? 0.18 : 0.14),
    );
    _drawCanopyFrond(
      canvas,
      Offset(size.width + 10, 40),
      baseAngle: math.pi - 0.52 + 0.05 * math.cos(t),
      length: 105,
      color: Color.lerp(palette[1], palette[3], (math.cos(t) + 1) / 2)!
          .withValues(alpha: isDark ? 0.16 : 0.13),
    );

    // 3. Drifting, color-morphing translucent leaves
    for (final leaf in leaves) {
      final cycle = (leaf.yOffset + progress * leaf.speed) % 1.0;
      final y = -leaf.size + cycle * (size.height + leaf.size * 2.2);
      final sway = math.sin(t * leaf.swayFreq + leaf.phase) * leaf.swayAmplitude;
      final x = (leaf.xFraction * size.width) + sway;

      // Smooth leaf color animation cycling through natural botanical shades
      final colorPos = (leaf.colorIndex + progress * palette.length) % palette.length;
      final idxA = colorPos.floor() % palette.length;
      final idxB = (idxA + 1) % palette.length;
      final frac = colorPos - colorPos.floor();
      final leafColor = Color.lerp(palette[idxA], palette[idxB], frac)!;

      // Fade smoothly at top & bottom edges
      final edgeAlpha =
          (math.sin(cycle * math.pi)).clamp(0.0, 1.0);
      final baseAlpha = intense
          ? (isDark ? 0.28 : 0.26)
          : (isDark ? 0.17 : 0.16);
      final alpha = baseAlpha * edgeAlpha;

      final angle = math.sin(t * leaf.swayFreq + leaf.phase) * 0.55 +
          (leaf.colorIndex.isEven ? 0.4 : -0.4);

      _drawLeaf(
        canvas,
        Offset(x, y),
        leaf.size,
        leaf.aspect,
        angle,
        leafColor.withValues(alpha: alpha),
      );
    }
  }

  void _drawOrb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _drawCanopyFrond(
    Canvas canvas,
    Offset origin, {
    required double baseAngle,
    required double length,
    required Color color,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(baseAngle);
    _drawLeafPath(canvas, length, 0.42, color);
    canvas.rotate(0.32);
    _drawLeafPath(canvas, length * 0.72, 0.46, color.withValues(alpha: color.a * 0.75));
    canvas.restore();
  }

  void _drawLeaf(
    Canvas canvas,
    Offset center,
    double length,
    double aspect,
    double angle,
    Color color,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    _drawLeafPath(canvas, length, aspect, color);
    canvas.restore();
  }

  void _drawLeafPath(Canvas canvas, double length, double aspect, Color color) {
    final w = length * aspect;
    final path = Path()
      ..moveTo(0, -length * 0.5)
      ..cubicTo(w, -length * 0.22, w * 0.9, length * 0.25, 0, length * 0.5)
      ..cubicTo(-w * 0.9, length * 0.25, -w, -length * 0.22, 0, -length * 0.5)
      ..close();

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Delicate midrib vein
    final veinPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF0F4C30))
          .withValues(alpha: (color.a * 0.55).clamp(0.0, 1.0))
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, -length * 0.42),
      Offset(0, length * 0.46),
      veinPaint,
    );
    // Two subtle lateral veins
    canvas.drawLine(
      Offset(0, -length * 0.1),
      Offset(w * 0.45, -length * 0.22),
      veinPaint,
    );
    canvas.drawLine(
      Offset(0, length * 0.08),
      Offset(-w * 0.45, -length * 0.04),
      veinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BotanicalLeafPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
