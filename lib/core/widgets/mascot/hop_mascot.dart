import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_painter.dart';

class HopMascot extends StatelessWidget {
  const HopMascot({
    required this.width,
    this.gaze = HopGaze.center,
    this.showCheeks = false,
    this.silhouette = false,
    this.decorative = false,
    super.key,
  });

  final double width;
  final HopGaze gaze;
  final bool showCheeks;
  final bool silhouette;
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    final game = context.gameColors;
    final art = SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: HopPainter.viewBox.width / HopPainter.viewBox.height,
        child: CustomPaint(
          painter: HopPainter(
            gaze: gaze,
            showCheeks: showCheeks,
            silhouette: silhouette,
            bodyColor: game.mascotBody,
            bellyColor: game.mascotBelly,
            cheekColor: game.mascotCheek,
            inkColor: game.mascotInk,
            whiteColor: game.onAccent,
          ),
        ),
      ),
    );
    if (decorative) return ExcludeSemantics(child: art);
    return Semantics(label: context.l10n.mascotLabel, image: true, child: art);
  }
}
