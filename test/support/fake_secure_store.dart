import 'package:flutter/services.dart';
import 'package:kung_food/platform/secure_read.dart';
import 'package:kung_food/platform/secure_store.dart';

/// A secure store in memory, which overwrites as an iPhone does, and can fail
/// and lose its key.
class FakeSecureStore implements SecureStore {
  final Map<String, String> values = {};

  bool failsWrites = false;
  bool failsDeletes = false;

  /// One key that cannot be written.
  String? failsWritesOf;

  /// One key that cannot be deleted.
  String? failsDeleteOf;

  /// Keys that start with this cannot be read for now.
  String? failsReadsOf;

  /// Keys that are there and cannot be read.
  final Set<String> lostKeys = {};

  /// Lists the values of the keys that hold tokens.
  Iterable<String> listTokenValues() => [
    for (final MapEntry(:key, :value) in values.entries)
      if (key.startsWith('tokens|') || key == 'signing-in') value,
  ];

  /// Lists the keys that hold an account's tokens.
  List<String> listAccountKeys() => [
    for (final key in values.keys)
      if (key.startsWith('tokens|')) key,
  ];

  @override
  Future<SecureRead> read(String key) async {
    if (failsReadsOf case final start? when key.startsWith(start)) {
      throw PlatformException(code: 'busy');
    }
    return lostKeys.contains(key)
        ? const SecureKeyLost()
        : SecureValue(values[key]);
  }

  @override
  Future<void> write(String key, String value) async {
    // The old value goes first: the iPhone plugin deletes and then adds.
    values.remove(key);
    if (failsWrites || key == failsWritesOf) {
      throw PlatformException(code: 'full');
    }
    values[key] = value;
    lostKeys.remove(key);
  }

  @override
  Future<void> delete(String key) async {
    if ((failsDeletes || key == failsDeleteOf) && values.containsKey(key)) {
      throw PlatformException(code: 'locked');
    }
    values.remove(key);
    lostKeys.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    values.clear();
    lostKeys.clear();
  }
}
