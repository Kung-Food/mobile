import 'package:kung_food/platform/clock.dart';

/// A clock that moves only when told.
class FakeClock implements Clock {
  DateTime time = DateTime(2027, 1, 1, 12);

  @override
  DateTime now() => time;

  void advance(Duration by) => time = time.add(by);
}
