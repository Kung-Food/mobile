import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/api/server_http_client.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';

import '../../support/answer_client.dart';

const _account = {
  'id': '7f1c',
  'email': 'ada@example.test',
  'displayName': 'Ada',
  'isInstanceAdmin': false,
  'startPage': 'Recipes',
};

Api _openApi(http.Client inner) => Api(
  ServerHttpClient(inner),
  baseUrl: Uri.parse('https://kitchen.example.test'),
);

Future<ServerAnswer<AccountSummary>> _askForAccount(
  String body, {
  int status = 200,
}) => askServer(
  _openApi(AnswerClient(body, status: status)).auth.getSignedInAccount,
);

void main() {
  test('a success that is understood is Answered', () async {
    final answer = await _askForAccount(jsonEncode(_account));

    final account = (answer as Answered<AccountSummary>).value;
    expect(account.displayName, 'Ada');
    expect(account.startPage, StartPage.recipes);
  });

  test('a value and a field the app does not know are Answered, and can be '
      'read', () async {
    final answer = await _askForAccount(
      jsonEncode({..._account, 'startPage': 'Pantry', 'nickname': 'Al'}),
    );

    final account = (answer as Answered<AccountSummary>).value;
    expect(account.startPage.toJson(), 'Pantry');
    expect(account.startPage, isA<StartPageUnknown>());
    expect(account.additionalProperties['nickname'], 'Al');
  });

  test('a list of households is Answered', () async {
    final api = _openApi(
      AnswerClient(
        jsonEncode([
          {
            'id': 'h1',
            'name': 'Home',
            'role': 'Owner',
            'members': <Object?>[],
            'suspended': false,
          },
        ]),
      ),
    );

    final answer = await askServer(api.households.listHouseholds);

    expect(
      (answer as Answered<List<HouseholdDetail>>).value.single.name,
      'Home',
    );
  });

  test('a refusal is Refused with its problem', () async {
    final answer = await _askForAccount(
      '{"type": "urn:kungfood:problem:household-suspended", '
      '"title": "Suspended", "until": "May"}',
      status: 403,
    );

    final problem = (answer as Refused<AccountSummary>).problem;
    expect(problem.status, 403);
    expect(problem.type, 'urn:kungfood:problem:household-suspended');
    expect(problem.members['until'], 'May');
  });

  for (final (name, body) in [
    ('in HTML', '<h1>Bad gateway</h1>'),
    ('with no body', ''),
  ]) {
    test('a refusal $name is Refused with its status', () async {
      final answer = await _askForAccount(body, status: 502);

      final problem = (answer as Refused<AccountSummary>).problem;
      expect(problem.status, 502);
      expect(problem.type, isNull);
    });
  }

  final notUnderstood = {
    'a page of HTML': '<html><body>Sign in to the Wi-Fi ada</body></html>',
    'nothing': '',
    'a list where an object belongs': '["ada@example.test"]',
    'an answer without a field that must be there': jsonEncode(
      {..._account}..remove('email'),
    ),
    'a field of another type': jsonEncode({..._account, 'email': 42}),
    'no value from a list of values': jsonEncode(
      {..._account}..remove('startPage'),
    ),
    'a number for a list of values': jsonEncode({..._account, 'startPage': 3}),
  };
  for (final MapEntry(key: name, value: body) in notUnderstood.entries) {
    test('$name with status 200 is Not understood', () async {
      final answer = await _askForAccount(body);

      final reason = (answer as NotUnderstood<AccountSummary>).reason;
      expect(reason, isNotEmpty);
      expect(reason, isNot(contains('ada')));
    });
  }

  test(
    'the reason does not hold a value that is in no list of values',
    () async {
      final answer = await _askForAccount(
        jsonEncode({..._account, 'startPage': 987654321}),
      );

      final reason = (answer as NotUnderstood<AccountSummary>).reason;
      expect(reason, contains('StartPage'));
      expect(reason, isNot(contains('987654321')));
    },
  );

  test('a success with another status than the document has is Not '
      'understood', () async {
    final answer = await _askForAccount('', status: 204);

    final reason = (answer as NotUnderstood<AccountSummary>).reason;
    expect(reason, contains('204'));
    expect(reason, isNot(contains('kitchen.example.test')));
  });

  for (final status in [200, 503]) {
    test('a body that is not the gzip it says, with status $status', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response
          ..statusCode = status
          ..headers.set('content-encoding', 'gzip')
          ..write('plain ada');
        await request.response.close();
      });
      final client = ServerHttpClient(http.Client());
      addTearDown(client.close);
      final api = Api(
        client,
        baseUrl: Uri.parse('http://127.0.0.1:${server.port}'),
      );

      final answer = await askServer(api.auth.getSignedInAccount);

      if (status == 200) {
        final reason = (answer as NotUnderstood<AccountSummary>).reason;
        expect(reason, isNot(contains('ada')));
      } else {
        expect((answer as Refused<AccountSummary>).problem.status, status);
      }
    });
  }

  // What the decoder throws for schemas the two operations do not reach.
  for (final message in [
    'Missing required property: amount',
    'Expected a string discriminator: kind',
    'Expected a JSON value.',
  ]) {
    test('"$message" from the decoder is Not understood', () async {
      final answer = await askServer<void>(
        () async => throw ArgumentError(message),
      );

      expect((answer as NotUnderstood<void>).reason, message);
    });
  }

  test('no connection is Not reached', () async {
    final answer = await askServer(
      _openApi(_NoNetworkClient()).auth.getSignedInAccount,
    );

    expect(answer, isA<NotReached<AccountSummary>>());
    expect((answer as NotReached).isCertificateUntrusted, isFalse);
  });

  test(
    'a certificate that is not trusted is Not reached, and says so',
    () async {
      final answer = await askServer<void>(
        () async => throw const ServerUnreachedException(
          'The certificate is not trusted.',
          isCertificateUntrusted: true,
        ),
      );

      expect((answer as NotReached).isCertificateUntrusted, isTrue);
    },
  );

  final bugs = <String, Error>{
    'a wrong state': StateError('ours'),
    'a wrong argument': ArgumentError('Invalid path segment.'),
    'a wrong named argument': ArgumentError.value('', 'householdId', 'Empty'),
    'an index out of range': RangeError.index(2, <int>[]),
  };
  for (final MapEntry(key: name, value: bug) in bugs.entries) {
    test('$name in our own code is still thrown', () async {
      await expectLater(
        askServer<void>(() async => throw bug),
        throwsA(same(bug)),
      );
    });
  }
}

/// Fails every request, as with no network.
class _NoNetworkClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      throw http.ClientException('Connection refused', request.url);
}
