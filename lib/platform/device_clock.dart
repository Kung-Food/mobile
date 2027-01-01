import 'package:kung_food/platform/clock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_clock.g.dart';

/// Gives the clock of the phone.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const DeviceClock();

/// The phone's own clock.
class DeviceClock implements Clock {
  const DeviceClock();

  @override
  DateTime now() => DateTime.now();
}
