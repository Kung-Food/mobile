import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/kitchens/ask_server_fit.dart';
import 'package:kung_food/data/kitchens/household_mapping.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/domain/sign_out_outcome.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kitchen_repository.g.dart';

/// Gives the repository of servers, accounts and kitchens.
@Riverpod(keepAlive: true)
KitchenRepository kitchenRepository(Ref ref) => KitchenRepository(
  ref.watch(kitchenStoreProvider),
  ref.watch(signInSessionsProvider),
);

/// The servers, accounts and kitchens of this phone.
class KitchenRepository {
  KitchenRepository(this._store, this._sessions);

  final KitchenStore _store;
  final SignInSessions _sessions;

  Future<void>? _refreshing;
  int _choices = 0;

  /// A number that changes with each switch and sign-out, so that an answer
  /// asked for before one does not change what is open.
  int get choiceNumber => _choices;

  Stream<KitchenList> watchKitchens() => _store.watchKitchens();

  /// Gives the list as it is, reading its file the first time.
  Future<KitchenList> readKitchens() => _store.readKitchens();

  Future<void> openKitchen(Kitchen kitchen) async {
    _choices++;
    await _store.changeKitchens((list) => list.openKitchen(kitchen));
  }

  /// Adds an account that has just signed in, and opens its kitchen unless
  /// the person has chosen something since [choiceNumberThen].
  Future<void> addSignedIn(
    Account account, {
    required int choiceNumberThen,
  }) async {
    await _store.changeKitchens(
      (list) =>
          list.addSignedIn(account, mayOpen: _choices == choiceNumberThen),
    );
  }

  /// Notes that a listed account is signed in.
  Future<void> markSignedIn(ServerAddress server, String accountId) =>
      _store.changeKitchens((list) => list.markSignedIn(server, accountId));

  /// Asks each server what it is, and which households its account has.
  /// Nothing changes for one that cannot be asked.
  Future<void> refreshServers() =>
      _refreshing ??= _refreshAll().whenComplete(() => _refreshing = null);

  Future<void> _refreshAll() async {
    final list = await _store.readKitchens();
    await Future.wait([
      for (final account in list.accounts) _refreshAccount(account),
    ]);
  }

  Future<void> _refreshAccount(Account account) async {
    final server = account.server;
    final key = TokenStore.buildKey(server, account.id);
    final generation = _sessions.locks.readGeneration(key);

    /// Makes a change unless the sign-in was replaced or ended meanwhile.
    Future<void> changeUnlessReplaced(
      KitchenList Function(KitchenList) change,
    ) => _store.changeKitchens(
      (list) => _sessions.locks.readGeneration(key) == generation
          ? change(list)
          : list,
    );

    final (:fit, failure: _) = await askServerFit(_sessions.client, server);
    if (fit == null) return;
    await changeUnlessReplaced(
      (list) => list.replaceFit(server, account.id, fit),
    );
    if (fit != ServerFit.works || account.isSignedOut) return;

    final api = Api(
      _sessions.openClient(server, account.id),
      baseUrl: Uri.parse(server.origin),
    );
    final answer = await askServer(() => api.households.listHouseholds());
    if (answer case Answered(:final value)) {
      await changeUnlessReplaced(
        (list) =>
            list.replaceHouseholds(server, account.id, mapHouseholds(value)),
      );
    }
  }

  /// Ends a sign-in on the server and takes the account off the phone, also
  /// when the server cannot be told.
  Future<SignOutOutcome> signOut(ServerAddress server, String accountId) {
    _choices++;
    final key = TokenStore.buildKey(server, accountId);
    final locks = _sessions.locks;
    locks.noteSignOut(key);
    // After a renewal that is running, so that the newest token is revoked.
    return locks.runAlone(key, () async {
      final tokens = await _sessions.tokens.readTokens(key);
      final account = (await _store.readKitchens()).findAccount(
        server,
        accountId,
      );
      // A sign-in that still waits would bring the account back.
      if ((await _sessions.tokens.readSigningIn())?.server == server) {
        await _sessions.tokens.deleteSigningIn();
      }
      // With tokens that cannot be read, the server cannot be told.
      final isTold = tokens == null
          ? account?.isSignedOut ?? true
          : await _sessions.oauth.revokeToken(server, tokens.refresh);
      await _sessions.tokens.deleteTokens(key);
      await _store.changeKitchens(
        (list) => list.removeAccount(server, accountId),
      );
      locks.advanceGeneration(key);
      return isTold ? const SignedOut() : SignedOutHereOnly(server.host);
    });
  }
}
