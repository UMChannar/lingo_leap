import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/pages/lesson_screen.dart';

class LessonPage extends StatelessWidget {
  const LessonPage({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonBloc>(
      create: (_) => sl<LessonBloc>()..add(LessonStarted(lessonId)),
      child: const LessonScreen(),
    );
  }
}
