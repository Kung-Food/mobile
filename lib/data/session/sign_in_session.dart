import 'package:kung_food/data/api/oauth_client.dart';
import 'package:kung_food/data/api/token_answer.dart';
import 'package:kung_food/data/session/access_answer.dart';
import 'package:kung_food/data/session/sign_in_locks.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/platform/clock.dart';

/// The sign-in of one account on one server: gives its access token, renews
/// it here and nowhere else, and ends it.
class SignInSession {
  SignInSession({
    required this.server,
    required String accountId,
    required this._tokens,
    required this._locks,
    required this._oauth,
    required this._clock,
    required this._onEnded,
  }) : _key = TokenStore.buildKey(server, accountId);

  final ServerAddress server;
  final String _key;
  final TokenStore _tokens;
  final SignInLocks _locks;
  final OAuthClient _oauth;
  final Clock _clock;
  final Future<void> Function() _onEnded;

  /// Gives the access token, renewed first when it is about to end.
  Future<AccessAnswer> readAccess() async {
    final tokens = await _tokens.readTokens(_key);
    if (tokens != null && !tokens.isEnding(_clock.now())) {
      return AccessGiven(tokens.access);
    }
    final answer = await _renewAccess(tokens?.access);
    final isStillGood =
        tokens != null && tokens.expiresAt.isAfter(_clock.now());
    return answer is AccessNotRenewed && isStillGood
        ? AccessGiven(tokens.access)
        : answer;
  }

  /// Gives another token after a server refused [refused].
  Future<AccessAnswer> renewRefusedAccess(String refused) =>
      _renewAccess(refused);

  Future<AccessAnswer> _renewAccess(String? stale) =>
      _locks.shareRenewal(_key, () async {
        // Read here: a renewal or a sign-out may have run while this waited.
        final tokens = await _tokens.readTokens(_key);
        if (tokens == null) return _endSignIn();
        if (tokens.access != stale) return AccessGiven(tokens.access);
        switch (await _oauth.renewTokens(server, tokens.refresh)) {
          case TokensGiven(tokens: final renewed):
            // Kept before it is used: when this fails, the old pair stays.
            await _tokens.writeTokens(_key, renewed);
            return AccessGiven(renewed.access);
          case GrantRefused():
            return _endSignIn();
          case TokensNotGiven():
            return const AccessNotRenewed();
        }
      });

  Future<AccessAnswer> _endSignIn() async {
    await _tokens.deleteTokens(_key);
    await _onEnded();
    return const AccessEnded();
  }
}
