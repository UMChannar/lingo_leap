import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.title,
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      icon: Icons.error_outline_rounded,
      title: title,
      message: message,
      action: AppButton(label: context.l10n.commonRetry, onPressed: onRetry),
    );
  }
}
