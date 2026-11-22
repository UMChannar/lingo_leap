import 'package:flutter/material.dart';

@immutable
class UnitPalette {
  const UnitPalette({
    required this.fill,
    required this.shadow,
    required this.label,
    required this.guideButton,
    required this.guideButtonBorder,
    required this.halo,
    required this.bubbleText,
  });

  final Color fill;
  final Color shadow;
  final Color label;
  final Color guideButton;
  final Color guideButtonBorder;
  final Color halo;
  final Color bubbleText;

  static UnitPalette lerp(UnitPalette a, UnitPalette b, double t) {
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return UnitPalette(
      fill: mix(a.fill, b.fill),
      shadow: mix(a.shadow, b.shadow),
      label: mix(a.label, b.label),
      guideButton: mix(a.guideButton, b.guideButton),
      guideButtonBorder: mix(a.guideButtonBorder, b.guideButtonBorder),
      halo: mix(a.halo, b.halo),
      bubbleText: mix(a.bubbleText, b.bubbleText),
    );
  }
}
