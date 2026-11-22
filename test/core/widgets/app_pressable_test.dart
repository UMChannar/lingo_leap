import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';

void main() {
  Widget host({VoidCallback? onPressed}) => MaterialApp(
    home: AppPressable(
      color: Colors.white,
      shadowColor: Colors.grey,
      depth: 4,
      radius: 8,
      semanticLabel: 'Row',
      onPressed: onPressed,
      child: const SizedBox(width: 100, height: 40),
    ),
  );

  testWidgets('enabled row is announced as a button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(onPressed: () {}));
    final data = tester
        .getSemantics(find.bySemanticsLabel('Row'))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('disabled row is not announced as a button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host());
    final data = tester
        .getSemantics(find.bySemanticsLabel('Row'))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isFalse);
    handle.dispose();
  });
}
