import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<BlocProvider<dynamic>> providers = const [],
  }) async {
    view.physicalSize = const Size(400, 900);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);

    Widget home = widget;
    if (providers.isNotEmpty) {
      home = MultiBlocProvider(providers: providers, child: widget);
    }
    await pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
    await pumpAndSettle();
  }
}
