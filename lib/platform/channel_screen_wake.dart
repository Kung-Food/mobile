import 'package:flutter/services.dart';
import 'package:kung_food/platform/screen_wake.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'channel_screen_wake.g.dart';

/// Gives the screen of the phone.
@Riverpod(keepAlive: true)
ScreenWake screenWake(Ref ref) => const ChannelScreenWake();

/// The screen, as our own Swift and Kotlin hold it on.
class ChannelScreenWake implements ScreenWake {
  const ChannelScreenWake();

  static const _channel = MethodChannel('dev.kungfood.app/screen');

  @override
  Future<void> keepOn() => _channel.invokeMethod('keepOn');

  @override
  Future<void> letSleep() => _channel.invokeMethod('letSleep');
}
