import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/server_http_client.dart';
import 'package:kung_food/data/api/server_refused_exception.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';
import 'package:kung_food/data/api/token_answer.dart';
import 'package:kung_food/data/api/token_pair.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/platform/clock.dart';

/// The two calls of a server's OAuth that the API document does not have.
class OAuthClient {
  OAuthClient(this._client, this._clock);

  /// The id the server knows the app by.
  static const clientId = 'kungfood-app';

  /// Where the sign-in page sends its answer.
  static const redirectUri = 'dev.kungfood.app:/signed-in';

  final ServerHttpClient _client;
  final Clock _clock;

  /// Exchanges the code of a sign-in for its first tokens.
  Future<TokenAnswer> exchangeCode(
    ServerAddress server, {
    required String code,
    required String verifier,
  }) => _askForTokens(server, {
    'grant_type': 'authorization_code',
    'code': code,
    'redirect_uri': redirectUri,
    'client_id': clientId,
    'code_verifier': verifier,
    'resource': '${server.origin}/api',
  });

  /// Renews a sign-in with its refresh token.
  Future<TokenAnswer> renewTokens(ServerAddress server, String refresh) =>
      _askForTokens(server, {
        'grant_type': 'refresh_token',
        'refresh_token': refresh,
        'client_id': clientId,
        'resource': '${server.origin}/api',
      });

  /// Ends a sign-in by its refresh token; false when the server was not told.
  Future<bool> revokeToken(ServerAddress server, String refresh) async {
    try {
      await _client.post(
        server.buildUri('/oauth/revoke'),
        body: {'token': refresh, 'client_id': clientId},
      );
      return true;
    } on ServerRefusedException {
      return false;
    } on ServerUnreachedException {
      return false;
    } on FormatException {
      return false;
    }
  }

  Future<TokenAnswer> _askForTokens(
    ServerAddress server,
    Map<String, String> form,
  ) async {
    final asked = _clock.now();
    final http.Response response;
    try {
      response = await _client.post(
        server.buildUri('/oauth/token'),
        body: form,
      );
    } on ServerRefusedException catch (refusal) {
      final isEnded =
          refusal.status == 400 &&
          _readObject(refusal.body)?['error'] == 'invalid_grant';
      return isEnded ? const GrantRefused() : const TokensNotGiven();
    } on ServerUnreachedException {
      return const TokensNotGiven();
    } on FormatException {
      return const TokensNotGiven();
    }
    final answer = _readObject(
      utf8.decode(response.bodyBytes, allowMalformed: true),
    );
    if (answer case {
      'access_token': final String access,
      'refresh_token': final String refresh,
    }) {
      final seconds = switch (answer['expires_in']) {
        final int seconds => seconds,
        _ => 3600,
      };
      return TokensGiven(
        TokenPair(
          access: access,
          refresh: refresh,
          expiresAt: asked.add(Duration(seconds: seconds)),
        ),
      );
    }
    return const TokensNotGiven();
  }

  /// Reads a JSON object, or null; its errors would quote the tokens.
  Map<String, Object?>? _readObject(String body) {
    try {
      final value = jsonDecode(body);
      return value is Map<String, Object?> ? value : null;
    } on FormatException {
      return null;
    }
  }
}
