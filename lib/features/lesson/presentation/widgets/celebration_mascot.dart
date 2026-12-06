import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';

class CelebrationMascot extends StatefulWidget {
  const CelebrationMascot({super.key});

  @override
  State<CelebrationMascot> createState() => _CelebrationMascotState();
}

class _CelebrationMascotState extends State<CelebrationMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final game = context.gameColors;
    final palette = [colors.primary, game.streak, game.gem, game.heart];

    return SizedBox(
      width: 200,
      height: 148,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final bounce = math.sin(t * math.pi * 2) * (1 - t) * 14;
          final scale = 0.85 + 0.15 * Curves.elasticOut.transform(t);
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(200, 148),
                painter: _ConfettiBurstPainter(progress: t, palette: palette),
              ),
              Transform.translate(
                offset: Offset(0, -bounce.abs()),
                child: Transform.scale(scale: scale, child: child),
              ),
            ],
          );
        },
        child: const HopMascot(
          width: 120,
          gaze: HopGaze.center,
          showCheeks: true,
        ),
      ),
    );
  }
}

class _ConfettiBurstPainter extends CustomPainter {
  const _ConfettiBurstPainter({required this.progress, required this.palette});

  final double progress;
  final List<Color> palette;

  static const int _particleCount = 14;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.02 || progress >= 0.98) return;
    final center = Offset(size.width / 2, size.height / 2);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final ease = Curves.easeOutCubic.transform(progress);

    for (var i = 0; i < _particleCount; i++) {
      final angle = (i / _particleCount) * math.pi * 2 - math.pi / 2;
      final radius = 42 + ease * (i.isEven ? 52 : 38);
      final pos = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius + progress * 14,
      );
      final paint = Paint()
        ..color = palette[i % palette.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      if (i.isEven) {
        canvas.drawCircle(pos, 4.5, paint);
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle + progress * 3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4, -2.5, 8, 5),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
