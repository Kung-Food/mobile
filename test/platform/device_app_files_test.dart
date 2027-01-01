import 'dart:collection';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/platform/device_app_files.dart';

void main() {
  test('a folder that could not be made is tried again', () async {
    final support = Directory.systemTemp.createTempSync('kf_files');
    addTearDown(() => support.deleteSync(recursive: true));
    var tries = 0;
    final files = DeviceAppFiles(
      findSupport: () async {
        if (tries++ == 0) throw const FileSystemException('Not yet.');
        return support;
      },
    );
    await expectLater(files.read('a'), throwsA(isA<FileSystemException>()));

    await files.write('a', [1]);

    expect(await files.read('a'), [1]);
  });

  test('a write stopped halfway leaves the old file whole', () async {
    final support = Directory.systemTemp.createTempSync('kf_files');
    addTearDown(() => support.deleteSync(recursive: true));
    final files = DeviceAppFiles(findSupport: () async => support);
    await files.write('a', [1, 2, 3]);

    await expectLater(
      files.write('a', _StoppedBytes()),
      throwsA(isA<StateError>()),
    );

    expect(await files.read('a'), [1, 2, 3]);
  });
}

/// Bytes that cannot all be had, as when the app is stopped while it writes.
class _StoppedBytes extends ListBase<int> {
  @override
  int length = 8;

  @override
  int operator [](int index) => throw StateError('Stopped.');

  @override
  void operator []=(int index, int value) {}
}
