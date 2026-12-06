import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class SpanishTextInputBox extends StatefulWidget {
  const SpanishTextInputBox({
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;

  static const List<String> _accentChars = [
    'á',
    'é',
    'í',
    'ó',
    'ú',
    'ñ',
    '¿',
    '¡',
  ];

  @override
  State<SpanishTextInputBox> createState() => _SpanishTextInputBoxState();
}

class _SpanishTextInputBoxState extends State<SpanishTextInputBox> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant SpanishTextInputBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insertChar(String char) {
    final text = _controller.text;
    final selection = _controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final updated = text.replaceRange(start, end, char);
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + char.length),
    );
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: widget.enabled,
          minLines: 3,
          maxLines: 5,
          textInputAction: TextInputAction.done,
          onChanged: widget.onChanged,
          onSubmitted: (_) => widget.onSubmitted?.call(),
          style: textTheme.bodyLarge?.copyWith(color: colors.onSurface),
          decoration: InputDecoration(
            hintText: l10n.lessonTypeHint,
            hintStyle: textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            filled: true,
            fillColor: colors.surfaceContainerLow,
            contentPadding: const EdgeInsets.all(AppSpacing.l),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              borderSide: BorderSide(color: colors.outlineVariant, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              borderSide: BorderSide(color: colors.outlineVariant, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              borderSide: BorderSide(color: colors.outlineVariant, width: 2),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final char in SpanishTextInputBox._accentChars)
              OutlinedButton(
                onPressed: widget.enabled ? () => _insertChar(char) : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m,
                    vertical: AppSpacing.xs,
                  ),
                  side: BorderSide(color: colors.outlineVariant, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.tile),
                  ),
                ),
                child: Text(
                  char,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
