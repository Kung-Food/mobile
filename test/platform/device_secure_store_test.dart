import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/platform/device_secure_store.dart';
import 'package:kung_food/platform/secure_read.dart';

const _passing = [
  'java.security.InvalidKeyException: Keystore operation failed',
  'java.security.UnrecoverableKeyException: Failed to obtain information '
      'about key',
  'java.security.InvalidKeyException: Failed to unwrap key\n'
      'Caused by: javax.crypto.IllegalBlockSizeException\n'
      'Caused by: android.security.KeyStoreException: Secure hardware '
      'communication failed (internal Keystore code: -49)',
  'java.security.InvalidKeyException: Keystore operation failed\n'
      'Caused by: android.security.KeyStoreException: Unknown error '
      '(internal Keystore code: -1000)',
];
const _lost = [
  'javax.crypto.BadPaddingException: error:1e000065',
  'javax.crypto.AEADBadTagException',
  'android.security.keystore.KeyPermanentlyInvalidatedException',
  'java.security.InvalidKeyException: Failed to unwrap key\n'
      'Caused by: javax.crypto.BadPaddingException',
  // What a damaged key gives on the emulator.
  'java.security.InvalidKeyException: Failed to unwrap key\n'
      'Caused by: javax.crypto.IllegalBlockSizeException\n'
      'Caused by: android.security.KeyStoreException: Unknown error '
      '(internal Keystore code: -1000)',
];

void main() {
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const store = DeviceSecureStore();
  late List<MethodCall> calls;

  /// Makes the plugin fail with [details] when [fails] says so.
  void failWith(String details, bool Function(MethodCall) fails) {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (fails(call)) {
            throw PlatformException(
              code: 'Exception encountered',
              message: call.method,
              details: details,
            );
          }
          return null;
        });
  }

  List<String> listMethods() => [for (final call in calls) call.method];

  bool isReset(MethodCall call) =>
      ((call.arguments as Map)['options'] as Map)['resetOnError'] == 'true';

  setUp(() => calls = []);

  for (final details in _passing) {
    test('a passing error is thrown and deletes nothing: $details', () async {
      failWith(details, (_) => true);

      await expectLater(store.read('a'), throwsA(isA<PlatformException>()));
      await expectLater(
        store.write('a', 'b'),
        throwsA(isA<PlatformException>()),
      );
      await expectLater(store.delete('a'), throwsA(isA<PlatformException>()));

      expect(listMethods(), ['read', 'write', 'delete']);
    });
  }

  for (final details in _lost) {
    test('a lost key is said, and reading deletes nothing: $details', () async {
      failWith(details, (_) => true);

      expect(await store.read('a'), isA<SecureKeyLost>());

      expect(listMethods(), ['read']);
    });
  }

  /// Fails the first call of [method] with a lost key.
  void loseKeyOnce(String method) {
    var isLost = true;
    failWith(_lost.first, (call) {
      if (call.method != method || !isLost) return false;
      isLost = false;
      return true;
    });
  }

  test('writing with a lost key resets the store, then writes', () async {
    loseKeyOnce('write');

    await store.write('a', 'b');

    expect(listMethods(), ['write', 'deleteAll', 'write']);
  });

  test('deleting with a lost key resets the store', () async {
    loseKeyOnce('delete');

    await store.delete('a');

    expect(listMethods(), ['delete', 'deleteAll']);
  });

  test(
    'everything is deleted with the usual options, without a reset',
    () async {
      failWith('', (_) => false);

      await store.deleteAll();

      expect(calls.map(isReset), [false]);
    },
  );

  test('only a lost key resets the store', () async {
    failWith(_lost.first, (call) => !isReset(call));

    await store.deleteAll();

    expect(calls.map(isReset), [false, true]);
  });

  test('a passing error does not reset the store', () async {
    failWith(_passing.first, (_) => true);

    await expectLater(store.deleteAll(), throwsA(isA<PlatformException>()));

    expect(calls.map(isReset), [false]);
  });
}
