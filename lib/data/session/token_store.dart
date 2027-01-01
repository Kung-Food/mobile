import 'dart:convert';

import 'package:kung_food/data/api/token_pair.dart';
import 'package:kung_food/domain/address_reading.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/platform/secure_read.dart';
import 'package:kung_food/platform/secure_store.dart';

/// A pair as it is kept in one of an account's two slots.
typedef _Kept = ({String slot, int number, TokenPair tokens});

/// The tokens in the secure store. An account has two slots, and a new pair is
/// stored whole in one before the other is emptied: the iPhone plugin
/// overwrites by deleting first.
class TokenStore {
  TokenStore(this._store);

  /// Where a new pair waits while its account is asked for.
  static const signingInKey = 'signing-in';

  static const _slots = ['a', 'b'];

  final SecureStore _store;

  /// Makes the name of an account's tokens.
  static String buildKey(ServerAddress server, String accountId) =>
      'tokens|${server.origin}|$accountId';

  /// Reads the newest pair, or null when there is none that can be read.
  Future<TokenPair?> readTokens(String key) async =>
      (await _readNewest(key))?.tokens;

  Future<void> writeTokens(String key, TokenPair tokens) async {
    final newest = await _readNewest(key);
    final slot = newest?.slot == _buildSlot(key, 0)
        ? _buildSlot(key, 1)
        : _buildSlot(key, 0);
    await _store.delete(slot);
    await _store.write(
      slot,
      jsonEncode({..._encodeTokens(tokens), 'n': (newest?.number ?? 0) + 1}),
    );
    if (newest == null) return;
    try {
      await _store.delete(newest.slot);
    } on Exception {
      // The new pair is stored and wins; the next write deletes this one.
    }
  }

  Future<void> deleteTokens(String key) async {
    try {
      await _store.delete(_buildSlot(key, 0));
    } finally {
      await _store.delete(_buildSlot(key, 1));
    }
  }

  /// Keeps the pair of a sign-in whose account is still to be asked for.
  Future<void> writeSigningIn(ServerAddress server, TokenPair tokens) =>
      _store.write(
        signingInKey,
        jsonEncode({..._encodeTokens(tokens), 'server': server.origin}),
      );

  Future<({ServerAddress server, TokenPair tokens})?> readSigningIn() async {
    final json = await _readObject(signingInKey);
    final tokens = _decodeTokens(json);
    if (json?['server'] case final String origin when tokens != null) {
      if (readServerAddress(origin) case AddressRead(:final address)) {
        return (server: address, tokens: tokens);
      }
    }
    return null;
  }

  Future<void> deleteSigningIn() => _store.delete(signingInKey);

  String _buildSlot(String key, int index) => '$key|${_slots[index]}';

  Future<_Kept?> _readNewest(String key) async {
    _Kept? newest;
    for (var index = 0; index < _slots.length; index++) {
      final slot = _buildSlot(key, index);
      final json = await _readObject(slot);
      final tokens = _decodeTokens(json);
      if (json?['n'] case final int number
          when tokens != null && number > (newest?.number ?? 0)) {
        newest = (slot: slot, number: number, tokens: tokens);
      }
    }
    return newest;
  }

  /// Reads the JSON under a key, or null when there is none that can be read.
  Future<Map<String, Object?>?> _readObject(String key) async {
    if (await _store.read(key) case SecureValue(:final text?)) {
      try {
        final value = jsonDecode(text);
        return value is Map<String, Object?> ? value : null;
      } on FormatException {
        // Its message would quote the tokens.
        return null;
      }
    }
    return null;
  }

  Map<String, Object> _encodeTokens(TokenPair tokens) => {
    'access': tokens.access,
    'refresh': tokens.refresh,
    'expires': tokens.expiresAt.millisecondsSinceEpoch,
  };

  TokenPair? _decodeTokens(Map<String, Object?>? json) {
    if (json case {
      'access': final String access,
      'refresh': final String refresh,
      'expires': final int expires,
    }) {
      return TokenPair(
        access: access,
        refresh: refresh,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expires),
      );
    }
    return null;
  }
}
