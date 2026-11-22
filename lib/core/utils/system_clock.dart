import 'package:lingo_leap/core/utils/clock.dart';

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}
