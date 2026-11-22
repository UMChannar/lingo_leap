import 'package:flutter/rendering.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';

class HopPainter extends CustomPainter {
  const HopPainter({
    required this.gaze,
    required this.showCheeks,
    required this.silhouette,
    required this.bodyColor,
    required this.bellyColor,
    required this.cheekColor,
    required this.inkColor,
    required this.whiteColor,
  });

  final HopGaze gaze;
  final bool showCheeks;
  final bool silhouette;
  final Color bodyColor;
  final Color bellyColor;
  final Color cheekColor;
  final Color inkColor;
  final Color whiteColor;

  static const Size viewBox = Size(120, 100);

  static const Offset _leftEar = Offset(36, 30);
  static const Offset _rightEar = Offset(84, 30);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / viewBox.width, size.height / viewBox.height);

    final fill = silhouette ? whiteColor : bodyColor;
    final paint = Paint()..color = fill;

    canvas.drawCircle(_leftEar, 17, paint);
    canvas.drawCircle(_rightEar, 17, paint);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(60, 64), width: 96, height: 66),
      paint,
    );

    if (!silhouette) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(60, 74), width: 58, height: 34),
        Paint()..color = bellyColor,
      );
      final eyeWhite = Paint()..color = whiteColor;
      canvas.drawCircle(_leftEar, 10, eyeWhite);
      canvas.drawCircle(_rightEar, 10, eyeWhite);
    }

    final pupilPaint = Paint()..color = inkColor;
    final pupilRadius = silhouette ? 7.0 : 5.0;
    canvas.drawCircle(gaze.leftPupil, pupilRadius, pupilPaint);
    canvas.drawCircle(gaze.rightPupil, pupilRadius, pupilPaint);

    if (!silhouette) {
      if (showCheeks) {
        final cheek = Paint()..color = cheekColor;
        canvas.drawCircle(const Offset(28, 58), 6, cheek);
        canvas.drawCircle(const Offset(92, 58), 6, cheek);
      }
      final mouth = Path()
        ..moveTo(44, 56)
        ..quadraticBezierTo(60, 68, 76, 56);
      canvas.drawPath(
        mouth,
        Paint()
          ..color = inkColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(HopPainter old) =>
      old.gaze != gaze ||
      old.showCheeks != showCheeks ||
      old.silhouette != silhouette ||
      old.bodyColor != bodyColor ||
      old.bellyColor != bellyColor ||
      old.cheekColor != cheekColor ||
      old.inkColor != inkColor ||
      old.whiteColor != whiteColor;
}
