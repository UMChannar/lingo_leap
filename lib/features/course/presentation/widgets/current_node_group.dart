import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';
import 'package:lingo_leap/features/course/domain/entities/path_node.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_metrics.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_node_button.dart';
import 'package:lingo_leap/features/course/presentation/widgets/start_bubble.dart';

/// The current node with its halo and a bobbing START bubble above it.
class CurrentNodeGroup extends StatefulWidget {
  const CurrentNodeGroup({
    required this.node,
    required this.palette,
    this.onPressed,
    super.key,
  });

  final PathNode node;
  final UnitPalette palette;
  final VoidCallback? onPressed;

  static const double _bobDistance = 4;
  static const double _haloGrowth = 0.06;

  @override
  State<CurrentNodeGroup> createState() => _CurrentNodeGroupState();
}

class _CurrentNodeGroupState extends State<CurrentNodeGroup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    final total = AppMotion.pulseStep * 2 + AppMotion.pulseHold;
    _controller = AnimationController(vsync: this, duration: total);
    _pulse = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: AppMotion.pulseStep.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: AppMotion.pulseStep.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(0),
        weight: AppMotion.pulseHold.inMilliseconds.toDouble(),
      ),
    ]).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -CurrentNodeGroup._bobDistance * _pulse.value),
            child: child,
          ),
          child: StartBubble(
            palette: widget.palette,
            isStarted: widget.node.isStarted,
          ),
        ),
        const SizedBox(height: PathMetrics.bubbleGap),
        SizedBox(
          width: PathMetrics.haloWidth,
          height: PathMetrics.haloHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) => Transform.scale(
                    scale: 1 + CurrentNodeGroup._haloGrowth * _pulse.value,
                    child: child,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.palette.halo,
                      borderRadius: BorderRadius.circular(
                        PathMetrics.haloRadius,
                      ),
                    ),
                  ),
                ),
              ),
              // Offset by the press-depth so the node face, not its shadow,
              // is centred inside the halo.
              Padding(
                padding: const EdgeInsets.only(top: AppDepth.node),
                child: PathNodeButton(
                  node: widget.node,
                  palette: widget.palette,
                  onPressed: widget.onPressed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
