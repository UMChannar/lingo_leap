import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';

class GuidebookCloseButton extends StatelessWidget {
  const GuidebookCloseButton({this.color, super.key});

  final Color? color;

  static const double _size = 44;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.pop(),
      tooltip: context.l10n.guidebookClose,
      constraints: const BoxConstraints.tightFor(width: _size, height: _size),
      icon: Icon(Icons.close_rounded, color: color),
    );
  }
}
