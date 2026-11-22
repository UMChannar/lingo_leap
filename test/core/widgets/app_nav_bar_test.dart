import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/widgets/app_nav_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows four labelled tabs and marks only the current one', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      Scaffold(
        bottomNavigationBar: AppNavBar(currentIndex: 1, onSelected: (_) {}),
      ),
    );

    for (final label in ['Learn', 'Practice', 'Leagues', 'Profile']) {
      expect(find.text(label), findsOneWidget);
    }
    bool isSelected(String label) => tester
        .getSemantics(find.bySemanticsLabel(label))
        .getSemanticsData()
        .flagsCollection
        .isSelected
        .toBoolOrNull()!;

    expect(isSelected('Practice'), isTrue);
    expect(isSelected('Learn'), isFalse);
    expect(isSelected('Leagues'), isFalse);
    expect(isSelected('Profile'), isFalse);
    handle.dispose();
  });

  testWidgets('tapping a tab reports its index', (tester) async {
    final selected = <int>[];
    await tester.pumpApp(
      Scaffold(
        bottomNavigationBar: AppNavBar(
          currentIndex: 0,
          onSelected: selected.add,
        ),
      ),
    );

    await tester.tap(find.text('Leagues'));
    await tester.tap(find.text('Profile'));
    await tester.tap(find.text('Learn'));

    expect(selected, [2, 3, 0]);
  });

  testWidgets('each tab is at least 48dp tall', (tester) async {
    await tester.pumpApp(
      Scaffold(
        bottomNavigationBar: AppNavBar(currentIndex: 0, onSelected: (_) {}),
      ),
    );
    final size = tester.getSize(find.text('Practice').first);
    expect(size.height, greaterThan(0));
    final item = tester.getSize(
      find
          .ancestor(of: find.text('Practice'), matching: find.byType(Container))
          .first,
    );
    expect(item.height, greaterThanOrEqualTo(48));
  });
}
