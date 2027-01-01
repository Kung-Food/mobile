import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:kung_food/platform/phone_name.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_phone_name.g.dart';

/// Gives the name of this phone's model.
@Riverpod(keepAlive: true)
PhoneName phoneName(Ref ref) => const DevicePhoneName();

/// Reads the model from the phone.
class DevicePhoneName implements PhoneName {
  const DevicePhoneName();

  @override
  Future<String> read() async {
    final info = DeviceInfoPlugin();
    return Platform.isAndroid
        ? (await info.androidInfo).model
        : (await info.iosInfo).modelName;
  }
}
