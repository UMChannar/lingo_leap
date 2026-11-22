import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_footer.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_step_body.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  void _goBack(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    if (cubit.state.step.isFirst) {
      context.go(Routes.welcome);
    } else {
      cubit.previousStep();
    }
  }

  Future<void> _pickCustomTime(BuildContext context) async {
    final cubit = context.read<OnboardingCubit>();
    final current = cubit.state.reminderTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) return;
    cubit.selectReminderTime(
      ReminderTime(hour: picked.hour, minute: picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack(context);
      },
      child: BlocListener<OnboardingCubit, OnboardingState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          switch (state.status) {
            case OnboardingStatus.success:
              context.read<OnboardingStatusCubit>().check();
            case OnboardingStatus.failure:
              final message = state.failure?.message;
              if (message != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(message)));
              }
            case OnboardingStatus.initial:
            case OnboardingStatus.loading:
              break;
          }
        },
        child: Scaffold(
          body: SafeArea(
            child: BlocBuilder<OnboardingCubit, OnboardingState>(
              builder: (context, state) {
                return Column(
                  children: [
                    OnboardingHeader(
                      step: state.step,
                      onBack: () => _goBack(context),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: AppMotion.transition,
                        // The default layout centres the step vertically;
                        // the design pins it to the top under the header.
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [...previous, ?current],
                        ),
                        child: OnboardingStepBody(
                          key: ValueKey(state.step),
                          state: state,
                          cubit: cubit,
                          onPickCustomTime: () => _pickCustomTime(context),
                        ),
                      ),
                    ),
                    OnboardingFooter(
                      step: state.step,
                      canContinue: state.canContinue,
                      isSubmitting: state.status == OnboardingStatus.loading,
                      onContinue: cubit.nextStep,
                      onSubmit: (enabled) =>
                          cubit.submit(remindersEnabled: enabled),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
