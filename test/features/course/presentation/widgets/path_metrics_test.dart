import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_metrics.dart';

void main() {
  double offset(int unit, int node, {double scale = 1}) =>
      PathMetrics.offsetFor(unitIndex: unit, nodeIndex: node, scale: scale);

  test('even units follow the design offsets', () {
    expect([for (var i = 0; i < 6; i++) offset(0, i)], [0, 58, 84, 56, 0, -56]);
  });

  test('odd units mirror the offsets', () {
    expect(
      [for (var i = 0; i < 6; i++) offset(1, i)],
      [0, -58, -84, -56, 0, 56],
    );
  });

  test('the pattern wraps after 6 nodes', () {
    expect(offset(0, 6), 0);
    expect(offset(0, 7), 58);
    expect(offset(1, 8), -84);
  });

  test('scale shrinks offsets on narrow screens but never grows them', () {
    final narrow = PathMetrics.scaleFor(360);
    expect(narrow, closeTo(360 / 390, 1e-9));
    expect(offset(0, 2, scale: narrow), closeTo(84 * 360 / 390, 1e-9));
    expect(PathMetrics.scaleFor(500), 1);
  });
}
