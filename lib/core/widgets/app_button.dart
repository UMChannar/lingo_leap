import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;

  static const double _surfaceHeight = 54;
  static const double _textHeight = 48;
  static const double _spinnerSize = 22;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !isLoading;
    final action = enabled ? onPressed : null;

    if (variant == AppButtonVariant.text) {
      return SizedBox(
        width: double.infinity,
        height: _textHeight,
        child: TextButton(
          onPressed: action,
          style: TextButton.styleFrom(
            foregroundColor: context.gameColors.link,
            disabledForegroundColor: colors.outline,
            textStyle: context.textTheme.labelLarge,
          ),
          child: Text(label),
        ),
      );
    }

    final isPrimary = variant == AppButtonVariant.primary;
    final Color face;
    final Color shadow;
    final Color? border;
    final Color textColor;
    if (!enabled && !isLoading) {
      face = colors.outlineVariant;
      shadow = colors.outlineVariant;
      border = null;
      textColor = colors.outline;
    } else if (isPrimary) {
      face = colors.primary;
      shadow = context.gameColors.primaryShadow;
      border = null;
      textColor = colors.onPrimary;
    } else {
      face = colors.surface;
      shadow = colors.outlineVariant;
      border = colors.outlineVariant;
      textColor = context.gameColors.link;
    }

    return AppPressable(
      color: face,
      shadowColor: shadow,
      borderColor: border,
      depth: AppDepth.button,
      radius: AppRadius.l,
      onPressed: action,
      semanticLabel: label,
      child: SizedBox(
        height: _surfaceHeight,
        width: double.infinity,
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: _spinnerSize,
                  height: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: textColor,
                  ),
                )
              : ExcludeSemantics(
                  child: Text(
                    label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: textColor,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
