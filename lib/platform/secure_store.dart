import 'package:kung_food/platform/secure_read.dart';

/// Keeps secrets in the phone's Keychain or behind its Keystore.
abstract interface class SecureStore {
  Future<SecureRead> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  Future<void> deleteAll();
}
