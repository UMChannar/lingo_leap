import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';

void main() {
  test('notify delivers the set of changed tables', () async {
    final notifier = DbChangeNotifier();
    addTearDown(notifier.dispose);
    final future = notifier.changes.first;
    notifier.notify({'units', 'lessons'});
    expect(await future, {'units', 'lessons'});
  });

  test('every listener receives each event', () async {
    final notifier = DbChangeNotifier();
    addTearDown(notifier.dispose);
    final a = notifier.changes.first;
    final b = notifier.changes.first;
    notifier.notify({'units'});
    expect(await a, {'units'});
    expect(await b, {'units'});
  });

  test('notify after dispose is ignored and does not throw', () async {
    final notifier = DbChangeNotifier();
    final events = <Set<String>>[];
    final done = notifier.changes.listen(events.add).asFuture<void>();
    await notifier.dispose();
    await done;
    expect(() => notifier.notify({'units'}), returnsNormally);
    expect(events, isEmpty);
  });
}
