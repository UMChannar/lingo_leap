import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<BlocProvider<dynamic>> providers = const [],
    Size surfaceSize = const Size(400, 900),
    double textScale = 1.0,
    bool disableAnimations = true,
    ThemeData? theme,
  }) async {
    view.physicalSize = surfaceSize;
    view.devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = textScale;
    platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: disableAnimations);
    addTearDown(() {
      view.reset();
      platformDispatcher.clearTextScaleFactorTestValue();
      platformDispatcher.clearAccessibilityFeaturesTestValue();
    });

    Widget home = widget;
    if (providers.isNotEmpty) {
      home = MultiBlocProvider(providers: providers, child: widget);
    }
    await pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
    await pumpAndSettle();
  }
}
