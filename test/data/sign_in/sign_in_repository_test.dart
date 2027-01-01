import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/data/sign_in/sign_in_repository.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/platform/sheet_answer.dart';

import '../../support/test_phone.dart';

void main() {
  late TestPhone phone;
  late ProviderContainer data;

  setUp(() {
    phone = TestPhone();
    data = phone.startData();
    addTearDown(() => data.dispose());
    // Made, so that it can be asked.
    phone.home;
  });

  SignInRepository readSignIn() => data.read(signInRepositoryProvider);

  Future<void> expectNothingSignedIn() async {
    expect((await phone.readKitchens(data)).accounts, isEmpty);
    expect(phone.secrets.values, isEmpty);
  }

  test('a typed address opens the sign-in page of its origin, with what the '
      'server expects', () async {
    final server = phone.network.findServer('kitchen.example.com');

    await readSignIn().connect(
      'Kitchen.Example.com/recipes',
      isWanted: () => true,
    );

    final page = phone.sheet.opened.single;
    expect(page.origin, 'https://kitchen.example.com');
    expect(page.path, '/oauth/authorize');
    final query = page.queryParameters;
    expect(query, {
      'response_type': 'code',
      'client_id': 'kungfood-app',
      'redirect_uri': 'dev.kungfood.app:/signed-in',
      'code_challenge': query['code_challenge'],
      'code_challenge_method': 'S256',
      'scope': 'offline_access',
      'state': query['state'],
      'resource': 'https://kitchen.example.com/api',
      'phone_name': 'Test Phone 1',
    });
    expect(page.query, contains('phone_name=Test%20Phone%201'));
    final exchange = server.listRequests('/oauth/token').single.form;
    expect(
      query['code_challenge'],
      base64Url
          .encode(
            sha256.convert(ascii.encode(exchange['code_verifier']!)).bytes,
          )
          .replaceAll('=', ''),
    );
    expect(exchange, {
      'grant_type': 'authorization_code',
      'code': exchange['code'],
      'redirect_uri': 'dev.kungfood.app:/signed-in',
      'client_id': 'kungfood-app',
      'code_verifier': exchange['code_verifier'],
      'resource': 'https://kitchen.example.com/api',
    });
    expect(server.listRequests('/api/server').single.token, isNull);
  });

  test('each sign-in has a new state and verifier of 32 bytes', () async {
    await readSignIn().connect('home.example.com', isWanted: () => true);
    await readSignIn().connect('home.example.com', isWanted: () => true);

    final states = [
      for (final page in phone.sheet.opened) page.queryParameters['state']!,
    ];
    final verifiers = [
      for (final request in phone.home.listRequests('/oauth/token'))
        request.form['code_verifier']!,
    ];
    expect({...states, ...verifiers}, hasLength(4));
    expect(
      [...states, ...verifiers].map((secret) => secret.length),
      everyElement(43),
    );
  });

  final refusals = <String, (void Function(TestPhone), String, Matcher)>{
    'an http address': (
      (_) {},
      'http://home.example.com',
      isA<ConnectNotHttps>(),
    ),
    'what is no address': ((_) {}, 'my kitchen', isA<ConnectNotAnAddress>()),
    'a host that does not answer': (
      (phone) => phone.home.isUnreachable = true,
      'home.example.com',
      isA<ConnectNotReached>(),
    ),
    'a certificate that is not trusted': (
      (phone) => phone.home.isUntrusted = true,
      'home.example.com',
      isA<ConnectUntrusted>(),
    ),
    'a 502': (
      (phone) => phone.home.intercept = (_) => http.Response('', 502),
      'home.example.com',
      isA<ConnectNotReached>(),
    ),
    'a 404': (
      (phone) => phone.home.intercept = (_) => http.Response('', 404),
      'home.example.com',
      isA<ConnectNotKungFood>(),
    ),
    'another site': (
      (phone) =>
          phone.home.intercept = (_) => http.Response('<html></html>', 200),
      'home.example.com',
      isA<ConnectNotKungFood>(),
    ),
    'another product': (
      (phone) => phone.home.product = 'other',
      'home.example.com',
      isA<ConnectNotKungFood>(),
    ),
    'a server below the level': (
      (phone) => phone.home
        ..apiLevel = 0
        ..oldestAppLevel = 0,
      'home.example.com',
      isA<ConnectServerTooOld>(),
    ),
    'a server above the app': (
      (phone) => phone.home
        ..apiLevel = 2
        ..oldestAppLevel = 2,
      'home.example.com',
      isA<ConnectAppTooOld>(),
    ),
  };
  for (final MapEntry(key: name, value: (arrange, typed, outcome))
      in refusals.entries) {
    test('$name opens no sign-in page', () async {
      arrange(phone);

      expect(await readSignIn().connect(typed, isWanted: () => true), outcome);

      expect(phone.sheet.opened, isEmpty);
      await expectNothingSignedIn();
    });
  }

  test('with one household its kitchen is open', () async {
    expect(await phone.signIn(data), isA<ConnectSignedIn>());

    expect((await phone.readKitchens(data)).open?.householdId, 'flat');
  });

  test('with two households none is open until one is chosen, and the choice '
      'is kept', () async {
    phone.home.households = {'flat': ('Flat', false), 'shed': ('Shed', false)};
    await phone.signIn(data);
    final list = await phone.readKitchens(data);
    expect(list.open, isNull);

    final shed = Kitchen(
      server: list.accounts.single.server,
      accountId: phone.home.accountId,
      householdId: 'shed',
    );
    await phone.readRepository(data).openKitchen(shed);
    data.dispose();
    data = phone.startData();

    expect((await phone.readKitchens(data)).open, shed);
  });

  test('an account with no household has one started', () async {
    phone.home.households = {};

    await phone.signIn(data);

    expect(
      (await phone.readKitchens(data)).accounts.single.households.single.name,
      'My kitchen',
    );
  });

  test('signing in to the same account again renews it, adds no second one and '
      'revokes the sign-in before', () async {
    await phone.signIn(data);
    final before = phone.home.signIns.single;

    await phone.signIn(data);

    expect((await phone.readKitchens(data)).accounts, hasLength(1));
    expect(before.isEnded, isTrue);
    expect(phone.home.signIns.last.isEnded, isFalse);
  });

  test('closing the sheet leaves nothing behind', () async {
    phone.sheet.answer = (_) async => const SheetCancelled();

    expect(await phone.signIn(data), isA<ConnectCancelled>());

    await expectNothingSignedIn();
  });

  test('a sheet that fails says the sign-in did not finish', () async {
    phone.sheet.answer = (_) async => const SheetFailed();

    expect(await phone.signIn(data), isA<ConnectDidNotFinish>());

    await expectNothingSignedIn();
  });

  test('a second sign-in while the page is open does not disturb the '
      'first', () async {
    final page = Completer<SheetAnswer>();
    final opened = Completer<void>();
    phone.sheet.answer = (_) {
      opened.complete();
      return page.future;
    };
    final first = phone.signIn(data);
    await opened.future;

    expect(await phone.signIn(data), isA<ConnectCancelled>());
    page.complete(await phone.allowOnPage(phone.sheet.opened.single));

    expect(await first, isA<ConnectSignedIn>());
    expect(phone.sheet.opened, hasLength(1));
  });

  final badAnswers = <String, Map<String, String?>>{
    'another state': {'state': 'someone-elses'},
    'no state': {'state': null},
    'an issuer of another origin': {'iss': 'https://evil.example.com/'},
    'no code': {'code': null},
    'an error': {'code': null, 'error': 'server_error'},
  };
  for (final MapEntry(key: name, value: changes) in badAnswers.entries) {
    test('an answer with $name signs nothing in', () async {
      phone.sheet.answer = (page) async {
        final good = phone.home.allow(page);
        final query = {...good.queryParameters, ...changes}
          ..removeWhere((_, value) => value == null);
        return SheetRedirected(good.replace(queryParameters: query));
      };

      expect(await phone.signIn(data), isA<ConnectDidNotFinish>());

      expect(phone.home.listRequests('/oauth/token'), isEmpty);
      await expectNothingSignedIn();
    });
  }

  test('saying no on the page is cancelling', () async {
    phone.sheet.answer = (page) async {
      final good = phone.home.allow(page);
      return SheetRedirected(
        good.replace(
          queryParameters: {
            'error': 'access_denied',
            'state': good.queryParameters['state']!,
          },
        ),
      );
    };

    expect(await phone.signIn(data), isA<ConnectCancelled>());
  });

  test('an answer without an issuer is taken', () async {
    phone.sheet.answer = (page) async {
      final good = phone.home.allow(page);
      final query = {...good.queryParameters}..remove('iss');
      return SheetRedirected(good.replace(queryParameters: query));
    };

    expect(await phone.signIn(data), isA<ConnectSignedIn>());
  });

  test('a link opened when no sign-in was started is dropped', () async {
    phone.sheet.keptRedirect = Uri.parse(
      'dev.kungfood.app:/signed-in?code=x&state=y',
    );

    expect(await readSignIn().resumeSignIn(), isNull);

    expect(phone.home.requests, isEmpty);
  });

  /// Stops the app while the page is open, and gives the page's answer.
  Future<Uri> stopWhileSigningIn() async {
    final opened = Completer<Uri>();
    phone.sheet.answer = (page) {
      opened.complete(page);
      return Completer<SheetAnswer>().future;
    };
    unawaited(phone.signIn(data));
    final redirect = phone.home.allow(await opened.future);
    data.dispose();
    data = phone.startData();
    return redirect;
  }

  test('an answer that comes after the app was stopped signs in', () async {
    phone.sheet.keptRedirect = await stopWhileSigningIn();

    expect(await readSignIn().resumeSignIn(), isA<ConnectSignedIn>());

    expect((await phone.readKitchens(data)).open?.householdId, 'flat');
  });

  test('an attempt is used once', () async {
    final redirect = await stopWhileSigningIn();
    phone.sheet.keptRedirect = redirect;
    await readSignIn().resumeSignIn();
    phone.sheet.keptRedirect = redirect;

    expect(await readSignIn().resumeSignIn(), isNull);

    expect(phone.home.listRequests('/oauth/token'), hasLength(1));
  });

  test('an answer a day late is dropped', () async {
    phone.sheet.keptRedirect = await stopWhileSigningIn();
    phone.clock.advance(const Duration(days: 2));

    expect(await readSignIn().resumeSignIn(), isNull);

    await expectNothingSignedIn();
  });

  test('when the account cannot be read the new sign-in is revoked', () async {
    phone.home.intercept = (request) =>
        request.path == '/api/auth/me' ? http.Response('', 503) : null;

    expect(await phone.signIn(data), isA<ConnectDidNotFinish>());

    expect(phone.home.signIns.single.isEnded, isTrue);
    await expectNothingSignedIn();
  });

  test('the new tokens are stored before the access token is used', () async {
    String? storedWhenUsed;
    phone.home.intercept = (request) {
      if (request.path == '/api/auth/me') {
        storedWhenUsed = phone.secrets.values[TokenStore.signingInKey];
      }
      return null;
    };

    await phone.signIn(data);

    expect(storedWhenUsed, contains('refresh-'));
    expect(phone.secrets.values.keys, hasLength(1));
  });

  test('a kitchen chosen while a sign-in finishes stays open', () async {
    await phone.signIn(data);
    final home = (await phone.readKitchens(data)).open!;
    final cabin = phone.network.findServer('cabin.example.com');
    final hold = cabin.holds['/api/households'] = Completer<void>();
    final signingIn = phone.signIn(data, 'cabin.example.com');
    await pumpEventQueue();

    await phone.readRepository(data).openKitchen(home);
    hold.complete();
    await signingIn;

    final list = await phone.readKitchens(data);
    expect(list.accounts, hasLength(2));
    expect(list.open, home);
  });

  test('two servers keep their own tokens, and each request goes to its own '
      'server with them', () async {
    await phone.signIn(data);
    await phone.signIn(data, 'cabin.example.com:8443');
    final cabin = phone.network.findServer('cabin.example.com:8443');
    phone.home.requests.clear();
    cabin.requests.clear();

    await phone.readRepository(data).refreshServers();

    expect(
      phone.home.listRequests('/api/households').single.token,
      endsWith('-home.example.com'),
    );
    expect(
      cabin.listRequests('/api/households').single.token,
      endsWith('-cabin.example.com:8443'),
    );
    final list = await phone.readKitchens(data);
    expect(list.open?.server.host, 'cabin.example.com:8443');
  });

  /// Stops the app while it waits for the account, and starts it again.
  Future<void> stopWhileReadingAccount() async {
    phone.home.holds['/api/auth/me'] = Completer<void>();
    unawaited(phone.signIn(data));
    await pumpEventQueue();
    data.dispose();
    data = phone.startData();
  }

  test('a sign-in stopped after its code was exchanged is finished at the next '
      'start', () async {
    await stopWhileReadingAccount();

    expect(await readSignIn().resumeSignIn(), isA<ConnectSignedIn>());

    expect((await phone.readKitchens(data)).accounts, hasLength(1));
    expect(phone.home.listRequests('/oauth/token'), hasLength(1));
    expect(phone.home.signIns.single.isEnded, isFalse);
    expect(phone.secrets.values.keys, isNot(contains('signing-in')));
  });

  test('and is revoked when its account cannot be read', () async {
    await stopWhileReadingAccount();
    phone.home.intercept = (request) =>
        request.path == '/api/auth/me' ? http.Response('', 403) : null;

    expect(await readSignIn().resumeSignIn(), isA<ConnectDidNotFinish>());

    expect(phone.home.signIns.single.isEnded, isTrue);
    await expectNothingSignedIn();
  });

  test('signing in again stopped before the file was written is finished, and '
      'keeps its sign-in', () async {
    await phone.signIn(data);
    phone.home.endSignIns();
    await phone.readRepository(data).refreshServers();
    phone.files.stopsWrites = true;
    unawaited(phone.signIn(data));
    await pumpEventQueue();
    phone.files.stopsWrites = false;
    data.dispose();
    data = phone.startData();

    expect(await readSignIn().resumeSignIn(), isNull);

    final account = (await phone.readKitchens(data)).accounts.single;
    expect(account.isSignedOut, isFalse);
    expect(phone.home.signIns.last.isEnded, isFalse);
  });

  test('a secure store that fails after the exchange revokes the new sign-in '
      'and lists nothing', () async {
    phone.home.intercept = (request) {
      if (request.path == '/oauth/token') phone.secrets.failsWrites = true;
      return null;
    };

    expect(await phone.signIn(data), isA<ConnectDidNotFinish>());

    expect(phone.home.signIns.single.isEnded, isTrue);
    await expectNothingSignedIn();
  });

  test('a list that cannot be written revokes the new sign-in', () async {
    await phone.readKitchens(data);
    phone.files.failsWritesOf.add('kitchens.json');

    expect(await phone.signIn(data), isA<ConnectDidNotFinish>());

    expect(phone.home.signIns.single.isEnded, isTrue);
    await expectNothingSignedIn();
  });

  test('a list that cannot be written when signing in again keeps the sign-in '
      'there was', () async {
    await phone.signIn(data);
    final before = phone.secrets.listTokenValues().single;
    phone.home.households = {'other': ('Other', false)};
    phone.files.failsWritesOf.add('kitchens.json');

    expect(await phone.signIn(data), isA<ConnectDidNotFinish>());

    expect(phone.home.signIns.first.isEnded, isFalse);
    expect(phone.home.signIns.last.isEnded, isTrue);
    expect(
      phone.secrets.listTokenValues().single,
      contains(RegExp('refresh-[^"]+').firstMatch(before)![0]!),
    );
  });

  test('a page that is no longer wanted does not open, and nothing is '
      'kept', () async {
    final outcome = await readSignIn().connect(
      'home.example.com',
      isWanted: () => false,
    );

    expect(outcome, isA<ConnectCancelled>());
    expect(phone.sheet.opened, isEmpty);
    expect(phone.secrets.values, isEmpty);
  });

  test('a sign-in still asking its server does not refuse another', () async {
    phone.home.holds['/api/server'] = Completer<void>();
    unawaited(phone.signIn(data));
    await pumpEventQueue();

    expect(
      await phone.signIn(data, 'cabin.example.com'),
      isA<ConnectSignedIn>(),
    );
  });

  test('on a new install what the app before kept is emptied before it is '
      'looked at', () async {
    await stopWhileReadingAccount();
    phone.secrets.values['attempt'] = 'left over';
    phone.files.files.clear();
    phone.home.requests.clear();

    expect(await readSignIn().resumeSignIn(), isNull);

    expect(phone.secrets.values, isEmpty);
    expect(phone.home.requests, isEmpty);
  });

  /// Expects the account to be listed as signed in, on a sign-in that lives.
  Future<void> expectSignedIn() async {
    final account = (await phone.readKitchens(data)).accounts.single;
    expect(account.isSignedOut, isFalse);
    expect(phone.home.signIns.last.isEnded, isFalse);
    expect(phone.secrets.values.keys, isNot(contains('signing-in')));
  }

  /// Starts the app's data again.
  void restart() {
    data.dispose();
    data = phone.startData();
  }

  test('an app stopped while the sign-in before is revoked starts signed in, '
      'and revokes nothing of the new one', () async {
    await phone.signIn(data);
    phone.home.holds['/oauth/revoke'] = Completer<void>();
    unawaited(phone.signIn(data));
    await pumpEventQueue();
    restart();
    phone.clock.advance(const Duration(hours: 2));

    await readSignIn().resumeSignIn();

    expect(phone.home.listRequests('/oauth/revoke'), hasLength(1));
    await expectSignedIn();
  });

  test('a sign-in that is no longer to be kept is not waiting while it is '
      'revoked', () async {
    await phone.signIn(data);
    final account = (await phone.readKitchens(data)).accounts.single;
    final exchange = phone.home.holds['/oauth/token'] = Completer<void>();
    unawaited(phone.signIn(data));
    await pumpEventQueue();
    await phone.readRepository(data).signOut(account.server, account.id);
    phone.home.holds['/oauth/revoke'] = Completer<void>();

    exchange.complete();
    await pumpEventQueue();

    expect(phone.home.listRequests('/oauth/revoke'), hasLength(2));
    expect(phone.secrets.values.keys, isNot(contains('signing-in')));
  });

  test('a waiting sign-in whose access token has ended is renewed and '
      'kept', () async {
    await stopWhileReadingAccount();
    phone.clock.advance(const Duration(hours: 2));

    expect(await readSignIn().resumeSignIn(), isA<ConnectSignedIn>());

    expect(phone.home.listRenewals(), hasLength(1));
    await expectSignedIn();
  });

  test('the renewed pair of a waiting sign-in is stored before it is '
      'used', () async {
    await stopWhileReadingAccount();
    phone.clock.advance(const Duration(hours: 2));
    final before = phone.secrets.values['signing-in'];
    phone.home.holds['/api/auth/me'] = Completer<void>();

    unawaited(readSignIn().resumeSignIn());
    await pumpEventQueue();

    expect(phone.secrets.values['signing-in'], isNot(before));
    expect(phone.secrets.values['signing-in'], isNotNull);
  });

  test('a waiting sign-in that the server has ended is dropped', () async {
    await stopWhileReadingAccount();
    phone.clock.advance(const Duration(hours: 2));
    phone.home.endSignIns();

    expect(await readSignIn().resumeSignIn(), isA<ConnectDidNotFinish>());

    await expectNothingSignedIn();
  });

  /// Answers the account with this status.
  void answerAccountWith(int? status) => phone.home.intercept = status == null
      ? null
      : (request) =>
            request.path == '/api/auth/me' ? http.Response('', status) : null;

  final later = <String, void Function(bool)>{
    'a 404 for the account': (isOn) => answerAccountWith(isOn ? 404 : null),
    'a 429 for the account': (isOn) => answerAccountWith(isOn ? 429 : null),
    'no signal': (isOn) => phone.home.isUnreachable = isOn,
    'a 503 for the account': (isOn) => phone.home.intercept = isOn
        ? (request) =>
              request.path == '/api/auth/me' ? http.Response('', 503) : null
        : null,
  };
  for (final MapEntry(key: name, value: arrange) in later.entries) {
    for (final age in [Duration.zero, const Duration(hours: 2)]) {
      test('a sign-in taken up with $name, $age later, is kept for the next '
          'start', () async {
        await stopWhileReadingAccount();
        phone.clock.advance(age);
        arrange(true);

        expect(await readSignIn().resumeSignIn(), isNull);

        expect(phone.home.listRequests('/oauth/revoke'), isEmpty);
        arrange(false);
        restart();
        expect(await readSignIn().resumeSignIn(), isA<ConnectSignedIn>());
        await expectSignedIn();
      });
    }
  }

  test('a sign-in kept and left waiting is not revoked a day later', () async {
    phone.secrets.failsDeleteOf = 'signing-in';
    await phone.signIn(data);
    phone.secrets.failsDeleteOf = null;
    restart();
    phone.clock.advance(const Duration(days: 1));

    expect(await readSignIn().resumeSignIn(), isNull);

    expect(phone.home.listRequests('/oauth/revoke'), isEmpty);
    await expectSignedIn();
  });

  test('a sign-in taken up does not revoke the one there was', () async {
    await phone.signIn(data);
    phone.home.holds['/api/auth/me'] = Completer<void>();
    unawaited(phone.signIn(data));
    await pumpEventQueue();
    restart();

    expect(await readSignIn().resumeSignIn(), isA<ConnectSignedIn>());

    expect(phone.home.listRequests('/oauth/revoke'), isEmpty);
  });

  test('signing in while a sign-in is taken up waits for it, and then opens '
      'its page', () async {
    await stopWhileReadingAccount();
    final account = phone.home.holds['/api/auth/me'] = Completer<void>();
    phone.home.intercept = (request) =>
        request.path == '/api/auth/me' ? http.Response('', 403) : null;
    unawaited(readSignIn().resumeSignIn());
    await pumpEventQueue();
    ConnectOutcome? outcome;
    unawaited(phone.signIn(data, 'cabin.example.com').then((o) => outcome = o));
    await pumpEventQueue();
    expect(outcome, isNull);
    expect(phone.sheet.opened, hasLength(1));

    account.complete();
    await pumpEventQueue();

    expect(outcome, isA<ConnectSignedIn>());
    expect(phone.sheet.opened, hasLength(2));
  });

  /// Stops the app while it signs in to a second server, and starts it again
  /// with the account not yet answered.
  Future<Completer<void>> takeUpCabinBesideHome() async {
    await phone.signIn(data);
    final cabin = phone.network.findServer('cabin.example.com')
      ..households = {'shed': ('Shed', false)};
    cabin.holds['/api/auth/me'] = Completer<void>();
    unawaited(phone.signIn(data, 'cabin.example.com'));
    await pumpEventQueue();
    restart();
    return cabin.holds['/api/auth/me'] = Completer<void>();
  }

  Future<Kitchen> readHomeKitchen() async {
    final account = (await phone.readKitchens(data)).accounts.first;
    return Kitchen(
      server: account.server,
      accountId: account.id,
      householdId: account.households.single.id,
    );
  }

  test('a kitchen chosen while a sign-in is taken up stays open', () async {
    final answer = await takeUpCabinBesideHome();
    final resuming = readSignIn().resumeSignIn();
    await pumpEventQueue();
    final home = await readHomeKitchen();

    await phone.readRepository(data).openKitchen(home);
    answer.complete();
    await resuming;

    expect((await phone.readKitchens(data)).open, home);
  });

  test('a kitchen chosen before a sign-in is taken up does not keep its '
      'kitchen from opening', () async {
    final answer = await takeUpCabinBesideHome();
    await phone.readRepository(data).openKitchen(await readHomeKitchen());
    answer.complete();

    await readSignIn().resumeSignIn();

    expect((await phone.readKitchens(data)).open?.householdId, 'shed');
  });

  test('signing out of another account counts as a choice for a sign-in '
      'that finishes after it', () async {
    await phone.signIn(data);
    final home = (await phone.readKitchens(data)).accounts.single;
    final cabin = phone.network.findServer('cabin.example.com');
    final answer = cabin.holds['/api/auth/me'] = Completer<void>();
    final signingIn = phone.signIn(data, 'cabin.example.com');
    await pumpEventQueue();

    await phone.readRepository(data).signOut(home.server, home.id);
    answer.complete();
    await signingIn;

    expect((await phone.readKitchens(data)).open, isNull);
  });

  test('a sign-in is taken up once, however often it is asked for', () async {
    await stopWhileReadingAccount();

    await Future.wait([
      readSignIn().resumeSignIn(),
      readSignIn().resumeSignIn(),
    ]);

    expect(phone.home.listRequests('/api/auth/me'), hasLength(2));
  });

  test('taking up a sign-in leaves the answer of an open page to it', () async {
    phone.sheet.answer = (_) => Completer<SheetAnswer>().future;
    unawaited(phone.signIn(data));
    await pumpEventQueue();
    final answer = Uri.parse('dev.kungfood.app:/signed-in?code=a&state=b');
    phone.sheet.keptRedirect = answer;

    expect(await readSignIn().resumeSignIn(), isNull);

    expect(phone.sheet.keptRedirect, answer);
  });

  test('a waiting sign-in refused with 401 is revoked', () async {
    await stopWhileReadingAccount();
    answerAccountWith(401);

    expect(await readSignIn().resumeSignIn(), isA<ConnectDidNotFinish>());

    expect(phone.home.signIns.single.isEnded, isTrue);
    await expectNothingSignedIn();
  });

  /// Opens the page of a second server, and stops the app with its answer
  /// not yet taken.
  Future<void> stopWithCabinAnswered() async {
    final cabin = phone.network.findServer('cabin.example.com')
      ..households = {'shed': ('Shed', false)};
    final page = Completer<Uri>();
    final answer = phone.sheet.answer;
    phone.sheet.answer = (address) {
      page.complete(address);
      return Completer<SheetAnswer>().future;
    };
    unawaited(phone.signIn(data, 'cabin.example.com'));
    phone.sheet.keptRedirect = cabin.allow(await page.future);
    phone.sheet.answer = answer;
    restart();
  }

  Future<List<String>> listHosts() async => [
    for (final account in (await phone.readKitchens(data)).accounts)
      account.server.host,
  ];

  test('a sign-in that cannot be taken up yet does not hide the answer of '
      'a page', () async {
    await stopWhileReadingAccount();
    phone.home.isUnreachable = true;
    await stopWithCabinAnswered();

    expect(await readSignIn().resumeSignIn(), isA<ConnectSignedIn>());

    expect(await listHosts(), ['cabin.example.com']);
  });

  test('after a sign-in that was already kept the answer of a page is still '
      'taken', () async {
    phone.secrets.failsDeleteOf = 'signing-in';
    await phone.signIn(data);
    phone.secrets.failsDeleteOf = null;
    await stopWithCabinAnswered();

    await readSignIn().resumeSignIn();

    expect(await listHosts(), ['home.example.com', 'cabin.example.com']);
  });

  test('signing out while a waiting pair is renewed revokes it', () async {
    await phone.signIn(data);
    final account = (await phone.readKitchens(data)).accounts.single;
    await stopWhileReadingAccount();
    phone.clock.advance(const Duration(hours: 2));
    final renewal = phone.home.holds['/oauth/token'] = Completer<void>();
    final resuming = readSignIn().resumeSignIn();
    await pumpEventQueue();
    await phone.readRepository(data).signOut(account.server, account.id);
    answerAccountWith(503);

    renewal.complete();
    await resuming;

    expect(phone.secrets.values, isEmpty);
    expect(phone.home.signIns.last.isEnded, isTrue);
    answerAccountWith(null);
    restart();
    await readSignIn().resumeSignIn();
    expect(await listHosts(), isEmpty);
  });

  test('signing out at any moment of taking up a sign-in keeps the account '
      'away', () async {
    for (var turns = 0; turns < 60; turns++) {
      phone = TestPhone()..home;
      data = phone.startData();
      addTearDown(data.dispose);
      await phone.signIn(data);
      final account = (await phone.readKitchens(data)).accounts.single;
      await stopWhileReadingAccount();
      await phone.readKitchens(data);
      final resuming = readSignIn().resumeSignIn();
      for (var i = 0; i < turns; i++) {
        await Future<void>.microtask(() {});
      }

      await phone.readRepository(data).signOut(account.server, account.id);
      await resuming;

      expect(await listHosts(), isEmpty, reason: 'after $turns turns');
    }
  });

  test('Continue for another server while a sign-in is taken up opens its '
      'page', () async {
    await stopWhileReadingAccount();
    final account = phone.home.holds['/api/auth/me'] = Completer<void>();
    unawaited(readSignIn().resumeSignIn());
    await pumpEventQueue();
    final tap = phone.signIn(data, 'cabin.example.com');
    await pumpEventQueue();

    account.complete();

    expect(await tap, isA<ConnectSignedIn>());
    expect(phone.sheet.opened, hasLength(2));
  });

  test(
    'Continue for the server that is taken up opens no second page',
    () async {
      await stopWhileReadingAccount();
      final account = phone.home.holds['/api/auth/me'] = Completer<void>();
      unawaited(readSignIn().resumeSignIn());
      await pumpEventQueue();
      final tap = phone.signIn(data);
      await pumpEventQueue();

      account.complete();

      expect(await tap, isA<ConnectCancelled>());
      expect(phone.sheet.opened, hasLength(1));
    },
  );

  test('a sign-in that cannot be taken up does not stop Continue', () async {
    await stopWhileReadingAccount();
    phone.clock.advance(const Duration(hours: 2));
    final renewal = phone.home.holds['/oauth/token'] = Completer<void>();
    phone.secrets.failsWritesOf = 'signing-in';
    final resuming = expectLater(
      readSignIn().resumeSignIn(),
      throwsA(isA<PlatformException>()),
    );
    await pumpEventQueue();
    phone.sheet.answer = (page) {
      phone.secrets.failsWritesOf = null;
      return phone.allowOnPage(page);
    };
    final tap = phone.signIn(data, 'cabin.example.com');
    await pumpEventQueue();

    renewal.complete();
    await resuming;

    expect(await tap, isA<ConnectSignedIn>());
  });
}
