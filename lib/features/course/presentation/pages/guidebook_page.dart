import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_cubit.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_state.dart';
import 'package:lingo_leap/features/course/presentation/widgets/guidebook_close_button.dart';
import 'package:lingo_leap/features/course/presentation/widgets/guidebook_content.dart';

class GuidebookPage extends StatelessWidget {
  const GuidebookPage({required this.unitId, super.key});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<GuidebookCubit>()..load(unitId),
      child: Scaffold(
        body: BlocBuilder<GuidebookCubit, GuidebookState>(
          builder: (context, state) {
            if (state.status == GuidebookStatus.success) {
              return GuidebookContent(
                guidebook: state.guidebook!,
                onPlayPhrase: (phrase) =>
                    context.read<GuidebookCubit>().speakPhrase(phrase),
              );
            }
            return SafeArea(
              child: Column(
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GuidebookCloseButton(),
                  ),
                  Expanded(
                    child: state.status == GuidebookStatus.failure
                        ? ErrorView(
                            title: l10n.guidebookErrorTitle,
                            message: state.failure?.message ?? '',
                            onRetry: () =>
                                context.read<GuidebookCubit>().load(unitId),
                          )
                        : LoadingView(semanticsLabel: l10n.commonLoading),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
