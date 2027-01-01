import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/oauth_client.dart';
import 'package:kung_food/data/api/server_http_client.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/session/sign_in_locks.dart';
import 'package:kung_food/data/session/sign_in_session.dart';
import 'package:kung_food/data/session/signed_in_client.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/platform/clock.dart';
import 'package:kung_food/platform/device_clock.dart';
import 'package:kung_food/platform/device_secure_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_in_sessions.g.dart';

/// Gives the sign-ins, kept while the app lives.
@Riverpod(keepAlive: true)
SignInSessions signInSessions(Ref ref) => SignInSessions(
  client: ref.watch(serverHttpClientProvider),
  tokens: TokenStore(ref.watch(secureStoreProvider)),
  clock: ref.watch(clockProvider),
  store: ref.watch(kitchenStoreProvider),
);

/// The one session of each account, and what they all share.
class SignInSessions {
  SignInSessions({
    required this.client,
    required this.tokens,
    required this.clock,
    required this._store,
  }) : oauth = OAuthClient(client, clock);

  final ServerHttpClient client;
  final TokenStore tokens;
  final Clock clock;
  final OAuthClient oauth;
  final SignInLocks locks = SignInLocks();
  final KitchenStore _store;
  final Map<String, SignInSession> _sessions = {};

  /// Finds the session of an account, making it the first time.
  SignInSession findSession(ServerAddress server, String accountId) =>
      _sessions.putIfAbsent(
        TokenStore.buildKey(server, accountId),
        () => SignInSession(
          server: server,
          accountId: accountId,
          tokens: tokens,
          locks: locks,
          oauth: oauth,
          clock: clock,
          onEnded: () => _store.changeKitchens(
            (list) => list.markSignedOut(server, accountId),
          ),
        ),
      );

  /// Makes the client a repository of this account is given.
  http.Client openClient(ServerAddress server, String accountId) =>
      SignedInClient(findSession(server, accountId), client);
}
