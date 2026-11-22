import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';

class AppPressable extends StatefulWidget {
  const AppPressable({
    required this.child,
    required this.color,
    required this.shadowColor,
    required this.depth,
    required this.radius,
    this.borderColor,
    this.onPressed,
    this.semanticLabel,
    this.selected,
    super.key,
  });

  final Widget child;
  final Color color;
  final Color shadowColor;
  final Color? borderColor;
  final double depth;
  final double radius;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final bool? selected;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? widget.depth : 0.0;
    final borderRadius = BorderRadius.circular(widget.radius);
    return Semantics(
      button: _enabled,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: AppMotion.press,
          margin: EdgeInsets.only(top: offset),
          padding: EdgeInsets.only(bottom: widget.depth - offset),
          decoration: BoxDecoration(
            color: widget.shadowColor,
            borderRadius: borderRadius,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: borderRadius,
              border: widget.borderColor == null
                  ? null
                  : Border.all(color: widget.borderColor!, width: 2),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
