import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:kung_food/domain/address_reading.dart';
import 'package:kung_food/domain/server_address.dart';

/// A sign-in that has opened its page and waits for the answer.
class SignInAttempt {
  const SignInAttempt({
    required this.server,
    required this.state,
    required this.verifier,
    required this.startedAt,
  });

  /// Reads a kept attempt, or gives null.
  static SignInAttempt? decode(String text) {
    try {
      if (jsonDecode(text) case {
        'server': final String server,
        'state': final String state,
        'verifier': final String verifier,
        'startedAt': final int startedAt,
      }) {
        if (readServerAddress(server) case AddressRead(:final address)) {
          return SignInAttempt(
            server: address,
            state: state,
            verifier: verifier,
            startedAt: DateTime.fromMillisecondsSinceEpoch(startedAt),
          );
        }
      }
    } on FormatException {
      // Its message would quote the verifier.
      return null;
    }
    return null;
  }

  final ServerAddress server;
  final String state;
  final String verifier;
  final DateTime startedAt;

  /// The PKCE challenge of the verifier, by S256.
  String get challenge => base64Url
      .encode(sha256.convert(ascii.encode(verifier)).bytes)
      .replaceAll('=', '');

  String encode() => jsonEncode({
    'server': server.origin,
    'state': state,
    'verifier': verifier,
    'startedAt': startedAt.millisecondsSinceEpoch,
  });
}
