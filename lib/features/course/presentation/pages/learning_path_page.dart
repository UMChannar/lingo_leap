import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_bloc.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_event.dart';
import 'package:lingo_leap/features/course/presentation/pages/learning_path_screen.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';

class LearningPathPage extends StatelessWidget {
  const LearningPathPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PathBloc>(
          create: (_) => sl<PathBloc>()..add(const PathSubscriptionRequested()),
        ),
        BlocProvider<ProgressCubit>(
          create: (_) => sl<ProgressCubit>()..start(),
        ),
      ],
      child: const LearningPathScreen(),
    );
  }
}
