import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/platform/channel_screen_wake.dart';

const _channel = MethodChannel('dev.kungfood.app/screen');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the phone is asked to keep the screen on, and to let it sleep',
    () async {
      final asked = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            asked.add(call.method);
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, null),
      );

      await const ChannelScreenWake().keepOn();
      await const ChannelScreenWake().letSleep();

      expect(asked, ['keepOn', 'letSleep']);
    },
  );
}
