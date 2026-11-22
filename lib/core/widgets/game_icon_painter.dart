import 'package:flutter/material.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';

/// Paints the flame, gem and heart on a 24x24 grid, scaled to the canvas.
class GameIconPainter extends CustomPainter {
  const GameIconPainter({
    required this.kind,
    required this.primary,
    required this.secondary,
  });

  final GameIconKind kind;
  final Color primary;

  /// Facet colour, used by the gem only.
  final Color secondary;

  static const double _grid = 24;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _grid, size.height / _grid);
    final fill = Paint()..color = primary;
    switch (kind) {
      case GameIconKind.streak:
        canvas.drawPath(_flame(), fill);
      case GameIconKind.gem:
        canvas.drawPath(_gemTop(), fill);
        canvas.drawPath(_gemFacet(), Paint()..color = secondary);
      case GameIconKind.heart:
        canvas.drawPath(_heart(), fill);
    }
  }

  static Path _flame() {
    return Path()
      ..moveTo(12, 2)
      ..cubicTo(13.2, 6, 18, 8, 18, 13.5)
      ..arcToPoint(const Offset(6, 13.5), radius: const Radius.circular(6))
      ..cubicTo(6, 10.9, 7.3, 9.1, 8.6, 7.9)
      ..cubicTo(8.6, 9.7, 9.5, 10.9, 10.8, 11.5)
      ..cubicTo(10.4, 8, 10, 5, 12, 2)
      ..close();
  }

  static Path _gemTop() {
    return Path()
      ..moveTo(7, 3)
      ..lineTo(17, 3)
      ..lineTo(21, 9)
      ..lineTo(12, 21)
      ..lineTo(3, 9)
      ..close();
  }

  static Path _gemFacet() {
    return Path()
      ..moveTo(3, 9)
      ..lineTo(21, 9)
      ..lineTo(12, 21)
      ..close();
  }

  static Path _heart() {
    return Path()
      ..moveTo(12, 21)
      ..cubicTo(12, 21, 4, 16.2, 4, 10)
      ..arcToPoint(const Offset(12, 7.2), radius: const Radius.circular(4.5))
      ..arcToPoint(const Offset(20, 10), radius: const Radius.circular(4.5))
      ..cubicTo(20, 16.2, 12, 21, 12, 21)
      ..close();
  }

  @override
  bool shouldRepaint(GameIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
