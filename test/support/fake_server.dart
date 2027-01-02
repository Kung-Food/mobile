import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kung_food/platform/untrusted_certificate_exception.dart';

import 'fake_clock.dart';
import 'fake_recipe.dart';
import 'fake_sign_in.dart';
import 'sent_request.dart';

/// A Kung Food server as far as the app asks one: its level, its sign-in with
/// the renewal table of ADR 0678, the account and its households.
class FakeServer {
  FakeServer(this.host, this.clock);

  /// With a port when it is not 443.
  final String host;
  final FakeClock clock;

  late String accountId = 'account-of-$host';
  String email = 'sam@example.com';
  String product = 'kung-food';
  int apiLevel = 2;
  int oldestAppLevel = 1;

  /// The households of the account, by id: a name, and whether suspended.
  Map<String, (String, bool)> households = {'flat': ('Flat', false)};

  /// The recipes of each household, the last saved first.
  final Map<String, List<FakeRecipe>> recipes = {};

  /// The ids of the recipes recorded as opened, in order.
  final List<String> viewed = [];

  /// The cookbooks of each household: id and name.
  final Map<String, List<(String, String)>> cookbooks = {};

  bool isUnreachable = false;
  bool isUntrusted = false;

  /// Answers in place of the server, when it gives an answer.
  http.Response? Function(SentRequest request)? intercept;

  /// A path whose next answer is made, and then waits for this.
  final Map<String, Completer<void>> holds = {};

  /// A path whose next answer is lost after the server has done its part.
  final Set<String> losses = {};

  final List<SentRequest> requests = [];
  final List<FakeSignIn> signIns = [];
  final Map<String, (FakeSignIn, DateTime)> _accessTokens = {};
  final Map<String, FakeSignIn> _refreshTokens = {};
  final Map<String, String> _challengeOfCode = {};
  int _last = 0;

  String get origin => 'https://$host';

  /// Lists the requests to a path.
  List<SentRequest> listRequests(String path) => [
    for (final request in requests)
      if (request.path == path) request,
  ];

  /// Lists the renewals that were sent.
  List<SentRequest> listRenewals() => [
    for (final request in listRequests('/oauth/token'))
      if (request.form['grant_type'] == 'refresh_token') request,
  ];

  /// Ends every sign-in, as the account page does.
  void endSignIns() {
    for (final signIn in signIns) {
      signIn.isEnded = true;
    }
  }

  /// Plays the person allowing the app: gives the address the page goes to.
  Uri allow(Uri page) {
    final code = 'code-${++_last}-$host';
    _challengeOfCode[code] = page.queryParameters['code_challenge']!;
    return Uri.parse(page.queryParameters['redirect_uri']!).replace(
      queryParameters: {
        'code': code,
        'state': page.queryParameters['state']!,
        'iss': '$origin/',
      },
    );
  }

  /// Answers one request.
  Future<http.Response> answer(SentRequest request) async {
    requests.add(request);
    if (isUntrusted) throw UntrustedCertificateException(request.url);
    if (isUnreachable) throw http.ClientException('No connection.');
    final response = intercept?.call(request) ?? _route(request);
    if (losses.remove(request.path)) {
      throw http.ClientException('The answer was lost.');
    }
    final hold = holds.remove(request.path);
    if (hold != null) await hold.future;
    return response;
  }

  http.Response _route(SentRequest request) {
    switch ((request.method, request.path)) {
      case ('GET', '/api/server'):
        return _answerJson({
          'product': product,
          'apiLevel': apiLevel,
          'oldestAppLevel': oldestAppLevel,
        });
      case ('POST', '/oauth/token'):
        return _answerToken(request.form);
      case ('POST', '/oauth/revoke'):
        _refreshTokens[request.form['token']]?.isEnded = true;
        return http.Response('', 200);
    }
    final access = _accessTokens[request.token];
    if (access == null || access.$1.isEnded || !access.$2.isAfter(clock.time)) {
      return _answerJson({'title': 'Nobody is signed in.'}, status: 401);
    }
    switch ((request.method, request.path)) {
      case ('GET', '/api/auth/me'):
        return _answerJson({
          'id': accountId,
          'email': email,
          'displayName': 'Sam',
          'isInstanceAdmin': false,
          'startPage': 'Tonight',
        });
      case ('GET', '/api/households'):
        return _answerHouseholds();
      case ('POST', '/api/households'):
        if (households.isEmpty) households = {'new': ('My kitchen', false)};
        return _answerHouseholds();
    }
    return _routeHousehold(request);
  }

  /// Answers what is asked of one household.
  http.Response _routeHousehold(SentRequest request) {
    final parts = request.url.pathSegments;
    final isViewing =
        request.method == 'PUT' && parts.length == 6 && parts[5] == 'view';
    if ((request.method != 'GET' && !isViewing) ||
        parts.length < 4 ||
        !households.containsKey(parts[2])) {
      return http.Response('Not found', 404);
    }
    if (isViewing) {
      viewed.add(parts[4]);
      return _answerJson({'lastViewedAt': clock.time.toIso8601String()});
    }
    final kept = recipes[parts[2]] ?? const <FakeRecipe>[];
    switch (parts.sublist(3)) {
      case ['recipes', 'stamps']:
        return _answerJson([
          for (final recipe in kept)
            {'id': recipe.id, 'stamp': _stampRecipe(recipe)},
        ]);
      case ['recipes', 'copies']:
        final ids = request.url.queryParametersAll['id'] ?? const [];
        if (ids.length > 50) {
          return _answerJson({'title': 'Too many.'}, status: 400);
        }
        return _answerJson([
          for (final id in ids)
            for (final recipe in kept)
              if (recipe.id == id)
                {
                  'id': id,
                  'stamp': _stampRecipe(recipe),
                  'recipe': recipe.buildDetail(),
                  'listing': recipe.buildListing(),
                },
        ]);
      case ['cookbooks']:
        return _answerJson([
          for (final (id, name) in cookbooks[parts[2]] ?? const [])
            {
              'id': id,
              'name': name,
              'recipeCount': 0,
              'colour': 'Green',
              'sharedWith': <String>[],
            },
        ]);
      case ['recipes', final id, 'photo', final variant]:
        for (final recipe in kept) {
          if (recipe.id == id && recipe.photoVersion != null) {
            return http.Response.bytes(
              buildPhotoBytes('${recipe.photoVersion} $variant'),
              200,
              headers: {'content-type': 'image/webp'},
            );
          }
        }
    }
    return http.Response('Not found', 404);
  }

  /// Makes what stands for a WebP image of [content].
  static List<int> buildPhotoBytes(String content) =>
      utf8.encode('RIFF0000WEBP$content');

  /// The same as long as the recipe's copy is.
  String _stampRecipe(FakeRecipe recipe) =>
      '${Object.hash(jsonEncode(recipe.buildDetail()), jsonEncode(recipe.buildListing()))}';

  http.Response _answerToken(Map<String, String> form) {
    if (form['grant_type'] == 'authorization_code') {
      if (_challengeOfCode.remove(form['code']) == null) return _refuseGrant();
      final signIn = FakeSignIn();
      signIns.add(signIn);
      return _givePair(signIn, givenFor: null);
    }
    final presented = form['refresh_token']!;
    final signIn = _refreshTokens[presented];
    if (signIn == null || signIn.isEnded) return _refuseGrant();
    final isUsedLast = presented == signIn.usedLast;
    if (!isUsedLast && signIn.givenFor[presented] != signIn.usedLast) {
      final replaced = signIn.replacedAt[presented];
      if (replaced == null ||
          clock.time.difference(replaced) > const Duration(seconds: 30)) {
        signIn.isEnded = true;
      }
      return _refuseGrant();
    }
    if (!isUsedLast) {
      if (signIn.usedLast case final before?) {
        signIn.replacedAt[before] = clock.time;
      }
      signIn.usedLast = presented;
    }
    return _givePair(signIn, givenFor: presented);
  }

  http.Response _givePair(FakeSignIn signIn, {required String? givenFor}) {
    final access = 'access-${++_last}-$host';
    final refresh = 'refresh-$_last-$host';
    _accessTokens[access] = (signIn, clock.time.add(const Duration(hours: 1)));
    _refreshTokens[refresh] = signIn;
    signIn.givenFor[refresh] = givenFor;
    return _answerJson({
      'access_token': access,
      'refresh_token': refresh,
      'expires_in': 3600,
    });
  }

  http.Response _refuseGrant() =>
      _answerJson({'error': 'invalid_grant'}, status: 400);

  http.Response _answerHouseholds() => _answerJson([
    for (final MapEntry(key: id, value: (name, isSuspended))
        in households.entries)
      {
        'id': id,
        'name': name,
        'role': 'Owner',
        'members': <Object>[],
        'suspended': isSuspended,
      },
  ]);

  http.Response _answerJson(Object body, {int status = 200}) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}
