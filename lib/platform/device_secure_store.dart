import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kung_food/platform/secure_read.dart';
import 'package:kung_food/platform/secure_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_secure_store.g.dart';

/// Gives the secure store of the phone.
@Riverpod(keepAlive: true)
SecureStore secureStore(Ref ref) => const DeviceSecureStore();

/// The phone's secure store. On iPhone what it keeps is readable after the
/// first unlock, and never leaves this phone.
class DeviceSecureStore implements SecureStore {
  const DeviceSecureStore();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    aOptions: AndroidOptions(resetOnError: false),
  );

  /// What Android says when the key cannot read. Its other Keystore errors
  /// may pass. `Failed to unwrap key` alone is said for all of them; with the
  /// unknown error, -1000, it is what a damaged key gives.
  static final _lostKey = RegExp(
    'BadPaddingException|AEADBadTagException|'
    'KeyPermanentlyInvalidatedException|'
    r'Failed to unwrap key[^]*Keystore code: -1000\b',
  );

  @override
  Future<SecureRead> read(String key) async {
    try {
      return SecureValue(await _storage.read(key: key));
    } on PlatformException catch (error) {
      if (!_isKeyLost(error)) rethrow;
      return const SecureKeyLost();
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException catch (error) {
      if (!_isKeyLost(error)) rethrow;
      // Nothing kept can be read any more, so nothing is lost by this.
      await deleteAll();
      await _storage.write(key: key, value: value);
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on PlatformException catch (error) {
      if (!_isKeyLost(error)) rethrow;
      await deleteAll();
    }
  }

  /// Resets the store only where the key is gone: the plugin keeps the options
  /// of its first call as long as the process lives.
  @override
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } on PlatformException catch (error) {
      if (!_isKeyLost(error)) rethrow;
      await _storage.deleteAll(aOptions: const AndroidOptions());
    }
  }

  bool _isKeyLost(PlatformException error) =>
      _lostKey.hasMatch('${error.message} ${error.details}');
}
