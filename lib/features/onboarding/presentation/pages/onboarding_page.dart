import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_view.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (_) => sl<OnboardingCubit>(),
      child: const OnboardingView(),
    );
  }
}
