import 'dart:convert';
import 'dart:math';

import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/oauth_client.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/api/token_answer.dart';
import 'package:kung_food/data/api/token_pair.dart';
import 'package:kung_food/data/kitchens/ask_server_fit.dart';
import 'package:kung_food/data/kitchens/household_mapping.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/data/sign_in/bearer_client.dart';
import 'package:kung_food/data/sign_in/sign_in_attempt.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/address_reading.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/platform/channel_sign_in_sheet.dart';
import 'package:kung_food/platform/device_phone_name.dart';
import 'package:kung_food/platform/device_secure_store.dart';
import 'package:kung_food/platform/phone_name.dart';
import 'package:kung_food/platform/secure_read.dart';
import 'package:kung_food/platform/secure_store.dart';
import 'package:kung_food/platform/sheet_answer.dart';
import 'package:kung_food/platform/sign_in_sheet.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_in_repository.g.dart';

/// Gives the repository that signs in.
@Riverpod(keepAlive: true)
SignInRepository signInRepository(Ref ref) => SignInRepository(
  kitchens: ref.watch(kitchenRepositoryProvider),
  sessions: ref.watch(signInSessionsProvider),
  secrets: ref.watch(secureStoreProvider),
  sheet: ref.watch(signInSheetProvider),
  phoneName: ref.watch(phoneNameProvider),
);

/// Connects to a server and signs in there, on the server's own page.
class SignInRepository {
  SignInRepository({
    required this._kitchens,
    required this._sessions,
    required this._secrets,
    required this._sheet,
    required this._phoneName,
  });

  /// Where the attempt is kept, as the phone may stop the app meanwhile.
  static const attemptKey = 'attempt';

  /// An answer that comes later than this after its page opened is dropped.
  static const _attemptLife = Duration(days: 1);

  final KitchenRepository _kitchens;
  final SignInSessions _sessions;
  final SecureStore _secrets;
  final SignInSheet _sheet;
  final PhoneName _phoneName;
  final Random _random = Random.secure();

  bool _isSigningIn = false;
  Future<ConnectOutcome?>? _resuming;

  /// The servers that the resume signed in to.
  final Set<ServerAddress> _resumed = {};

  /// Reads the address, asks what is there, and signs in, unless [isWanted]
  /// says the person has left when the server has answered.
  Future<ConnectOutcome> connect(
    String typed, {
    required bool Function() isWanted,
  }) async {
    switch (readServerAddress(typed)) {
      case AddressNotHttps():
        return const ConnectNotHttps();
      case AddressNotValid():
        return const ConnectNotAnAddress();
      case AddressRead(:final address):
        return connectTo(address, isWanted: isWanted);
    }
  }

  /// Signs in to a server whose address is known.
  Future<ConnectOutcome> connectTo(
    ServerAddress server, {
    required bool Function() isWanted,
  }) async {
    final (:fit, :failure) = await askServerFit(_sessions.client, server);
    if (failure != null) return failure;
    if (fit == ServerFit.serverTooOld) return ConnectServerTooOld(server.host);
    if (fit == ServerFit.appTooOld) return ConnectAppTooOld(server.host);
    // One that is being taken up is waited for, not refused without a word.
    if (_resuming case final resuming?) {
      try {
        await resuming;
      } on Object {
        // Whoever took it up says so.
      }
      // The screen may not have been rebuilt yet, so [isWanted] is not enough.
      if (_resumed.contains(server) || !isWanted()) {
        return const ConnectCancelled();
      }
    }
    // A second sign-in would put its attempt in place of the first one's.
    if (_isSigningIn) return const ConnectCancelled();
    return _signInAlone(() => _showPage(server, isWanted));
  }

  /// Runs [work] as the one sign-in there is.
  Future<T> _signInAlone<T>(Future<T> Function() work) async {
    _isSigningIn = true;
    try {
      return await work();
    } finally {
      _isSigningIn = false;
    }
  }

  /// Takes up a sign-in that the app was stopped in: one whose code was
  /// exchanged, or an answer that came meanwhile. Null when there is nothing
  /// to say.
  Future<ConnectOutcome?> resumeSignIn() =>
      _resuming ??= _takeUpSignIn().whenComplete(() => _resuming = null);

  Future<ConnectOutcome?> _takeUpSignIn() async {
    _resumed.clear();
    // The page that is open takes its own answer.
    if (_isSigningIn) return null;
    // Before anything is read, so that no sign-out goes unseen.
    final mark = _sessions.locks.takeMark();
    // The list is read first: on a new install that empties the secure store.
    await _kitchens.readKitchens();
    final choices = _kitchens.choiceNumber;
    final waiting = await _sessions.tokens.readSigningIn();
    ConnectOutcome? waited;
    if (waiting != null) {
      final (:server, :tokens) = waiting;
      final kept = await _findKeptAccount(server, tokens.refresh);
      if (kept == null) {
        waited = await _signInAlone(
          () => _finishWaiting(server, tokens, mark: mark, choices: choices),
        );
      } else {
        await _dropSigningIn();
        await _kitchens.markSignedIn(server, kept.id);
        _resumed.add(server);
      }
    }
    // A page's answer may be for another server than the pair that waited.
    final redirect = await _sheet.takeRedirect();
    final answered = redirect == null
        ? null
        : await _signInAlone(() => _finishSignIn(redirect, choices));
    return answered ?? waited;
  }

  /// Finds the listed account that this refresh token is stored for.
  Future<Account?> _findKeptAccount(
    ServerAddress server,
    String refresh,
  ) async {
    for (final account in (await _kitchens.readKitchens()).accounts) {
      if (account.server != server) continue;
      final key = TokenStore.buildKey(server, account.id);
      final stored = await _sessions.tokens.readTokens(key);
      if (stored?.refresh == refresh) return account;
    }
    return null;
  }

  /// Finishes a sign-in whose pair still waits. Null keeps it for the next
  /// start, as the server could not be asked.
  Future<ConnectOutcome?> _finishWaiting(
    ServerAddress server,
    TokenPair waiting, {
    required int mark,
    required int choices,
  }) async {
    var tokens = waiting;
    if (tokens.isEnding(_sessions.clock.now())) {
      switch (await _sessions.oauth.renewTokens(server, tokens.refresh)) {
        case TokensGiven(tokens: final renewed):
          // Kept before it is used.
          await _sessions.tokens.writeSigningIn(server, renewed);
          tokens = renewed;
          // A sign-out meanwhile found only the pair before this one.
          if (_sessions.locks.isAnySignedOutSince(
            TokenStore.buildKey(server, ''),
            mark,
          )) {
            await _dropSigningIn();
            await _sessions.oauth.revokeToken(server, renewed.refresh);
            return null;
          }
        case GrantRefused():
          await _dropSigningIn();
          return const ConnectDidNotFinish();
        case TokensNotGiven():
          return null;
      }
    }
    final (:account, :isWaiting) = await _readAccount(server, tokens);
    if (isWaiting) return null;
    return _finishAccount(
      account,
      server,
      tokens,
      mark: mark,
      choices: choices,
      isResumed: true,
    );
  }

  Future<ConnectOutcome> _showPage(
    ServerAddress server,
    bool Function() isWanted,
  ) async {
    final choices = _kitchens.choiceNumber;
    await _kitchens.readKitchens();
    final attempt = SignInAttempt(
      server: server,
      state: _makeSecret(),
      verifier: _makeSecret(),
      startedAt: _sessions.clock.now(),
    );
    final name = await _phoneName.read();
    if (!isWanted()) return const ConnectCancelled();
    await _secrets.write(attemptKey, attempt.encode());
    final answer = await _sheet.open(_buildPageAddress(attempt, name));
    switch (answer) {
      case SheetRedirected(:final address):
        return await _finishSignIn(address, choices) ??
            const ConnectDidNotFinish();
      case SheetCancelled() || SheetBusy():
        await _secrets.delete(attemptKey);
        return const ConnectCancelled();
      case SheetFailed():
        await _secrets.delete(attemptKey);
        return const ConnectDidNotFinish();
    }
  }

  /// Makes 32 random bytes as text.
  String _makeSecret() => base64Url
      .encode([for (var i = 0; i < 32; i++) _random.nextInt(256)])
      .replaceAll('=', '');

  Uri _buildPageAddress(SignInAttempt attempt, String phoneName) {
    final query = {
      'response_type': 'code',
      'client_id': OAuthClient.clientId,
      'redirect_uri': OAuthClient.redirectUri,
      'code_challenge': attempt.challenge,
      'code_challenge_method': 'S256',
      'scope': 'offline_access',
      'state': attempt.state,
      'resource': '${attempt.server.origin}/api',
      'phone_name': phoneName,
    };
    final text = [
      for (final MapEntry(:key, :value) in query.entries)
        '$key=${Uri.encodeComponent(value)}',
    ].join('&');
    return Uri.parse('${attempt.server.origin}/oauth/authorize?$text');
  }

  /// Takes the kept attempt, which an answer can use once.
  Future<SignInAttempt?> _takeAttempt() async {
    final read = await _secrets.read(attemptKey);
    await _secrets.delete(attemptKey);
    if (read case SecureValue(:final text?)) {
      final attempt = SignInAttempt.decode(text);
      if (attempt != null &&
          _sessions.clock.now().difference(attempt.startedAt) < _attemptLife) {
        return attempt;
      }
    }
    return null;
  }

  /// Makes a sign-in of the page's answer. Null when no attempt waits for it.
  Future<ConnectOutcome?> _finishSignIn(Uri redirect, int choices) async {
    final attempt = await _takeAttempt();
    if (attempt == null) return null;
    final Map<String, String> answer;
    try {
      answer = redirect.queryParameters;
    } on FormatException {
      return const ConnectDidNotFinish();
    }
    final server = attempt.server;
    final issuer = answer['iss'];
    if (!'$redirect'.startsWith('${OAuthClient.redirectUri}?') ||
        answer['state'] != attempt.state ||
        (issuer != null && !server.isOriginOf(issuer))) {
      return const ConnectDidNotFinish();
    }
    // The person said no on the page, which is cancelling.
    if (answer['error'] == 'access_denied') return const ConnectCancelled();
    final code = answer['code'];
    if (code == null) return const ConnectDidNotFinish();

    final mark = _sessions.locks.takeMark();
    final given = await _sessions.oauth.exchangeCode(
      server,
      code: code,
      verifier: attempt.verifier,
    );
    if (given is! TokensGiven) return const ConnectDidNotFinish();
    final tokens = given.tokens;
    Account? account;
    try {
      // Kept before the access token is used.
      await _sessions.tokens.writeSigningIn(server, tokens);
      account = (await _readAccount(server, tokens)).account;
    } on Exception {
      // The secure store failed: what the person is told.
    }
    return _finishAccount(
      account,
      server,
      tokens,
      mark: mark,
      choices: choices,
    );
  }

  /// Keeps an exchanged sign-in with its account, or revokes it when there is
  /// none or it cannot be stored.
  Future<ConnectOutcome> _finishAccount(
    Account? account,
    ServerAddress server,
    TokenPair tokens, {
    required int mark,
    required int choices,
    bool isResumed = false,
  }) async {
    if (account != null) {
      try {
        await _keepSignIn(
          account,
          tokens,
          mark: mark,
          choices: choices,
          isResumed: isResumed,
        );
        _resumed.add(server);
        return const ConnectSignedIn();
      } on Exception {
        // The secure store or the file failed: what the person is told.
      }
    }
    await _dropSigningIn();
    await _sessions.oauth.revokeToken(server, tokens.refresh);
    return const ConnectDidNotFinish();
  }

  /// Deletes the pair that waits. One that stays is looked at again.
  Future<void> _dropSigningIn() async {
    try {
      await _sessions.tokens.deleteSigningIn();
    } on Exception {
      // The next start finds it stored, or asks the server about it.
    }
  }

  /// Reads the account and its households, starting one when it has none.
  /// [isWaiting] says that the server has not refused the tokens.
  Future<({Account? account, bool isWaiting})> _readAccount(
    ServerAddress server,
    TokenPair tokens,
  ) async {
    final api = Api(
      BearerClient(_sessions.client, server, tokens.access),
      baseUrl: Uri.parse(server.origin),
    );
    final me = await askServer(() => api.auth.getSignedInAccount());
    if (me is! Answered) {
      return (account: null, isWaiting: _isToBeAskedAgain(me));
    }
    var households = await askServer(() => api.households.listHouseholds());
    if (households case Answered(value: final list) when list.isEmpty) {
      households = await askServer(() => api.households.startHouseholdIfNone());
    }
    if ((me, households) case (
      Answered(value: final signedIn),
      Answered(value: final list),
    )) {
      final account = Account(
        server: server,
        id: signedIn.id,
        email: signedIn.email,
        households: mapHouseholds(list),
      );
      return (account: account, isWaiting: false);
    }
    return (account: null, isWaiting: _isToBeAskedAgain(households));
  }

  /// Says whether an answer leaves the pair to wait: only 401 and 403 are the
  /// server's word on it.
  bool _isToBeAskedAgain(ServerAnswer<Object?> answer) => switch (answer) {
    Refused(:final problem) => problem.status != 401 && problem.status != 403,
    _ => true,
  };

  /// Puts the new tokens in place of those the account had, which are revoked
  /// unless the sign-in is taken up later.
  Future<void> _keepSignIn(
    Account account,
    TokenPair tokens, {
    required int mark,
    required int choices,
    required bool isResumed,
  }) {
    final key = TokenStore.buildKey(account.server, account.id);
    final locks = _sessions.locks;
    return locks.runAlone(key, () async {
      // Signed out since this began: nothing of it may be kept.
      if (locks.isSignedOutSince(key, mark)) {
        await _dropSigningIn();
        await _sessions.oauth.revokeToken(account.server, tokens.refresh);
        return;
      }
      final before = await _sessions.tokens.readTokens(key);
      await _sessions.tokens.writeTokens(key, tokens);
      locks.advanceGeneration(key);
      try {
        await _kitchens.addSignedIn(account, choiceNumberThen: choices);
      } on Exception {
        // The new sign-in is revoked, so the one there was goes back.
        before == null
            ? await _sessions.tokens.deleteTokens(key)
            : await _sessions.tokens.writeTokens(key, before);
        rethrow;
      }
      // A revoke ends a whole sign-in, so nothing that could be it may wait.
      await _dropSigningIn();
      // Taken up later, the one there was may be this one, renewed.
      if (before != null && !isResumed) {
        await _sessions.oauth.revokeToken(account.server, before.refresh);
      }
    });
  }
}
