import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/server_http_client.dart';
import 'package:kung_food/data/api/server_refused_exception.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';
import 'package:kung_food/platform/untrusted_certificate_exception.dart';

import '../../support/answer_client.dart';

const _limit = Duration(milliseconds: 300);

/// Serves on this machine, and gives the address to ask.
Future<Uri> _serve(Future<void> Function(HttpRequest request) handle) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) => unawaited(handle(request)));
  return Uri.parse('http://127.0.0.1:${server.port}/api/auth/me');
}

/// Makes a client that is closed when the test ends, with the default time
/// limit unless one is given.
ServerHttpClient _openClient({http.Client? inner, Duration? timeLimit}) {
  final base = inner ?? http.Client();
  final client = timeLimit == null
      ? ServerHttpClient(base)
      : ServerHttpClient(base, timeLimit: timeLimit);
  addTearDown(client.close);
  return client;
}

/// Gets an address.
Future<http.Response> _get(
  Uri url, {
  http.Client? inner,
  Duration? timeLimit,
  Map<String, String>? headers,
}) =>
    _openClient(inner: inner, timeLimit: timeLimit).get(url, headers: headers);

final _somewhere = Uri.parse('https://kitchen.example.test/api/auth/me');

void main() {
  test('the time limit is 20 seconds unless another is given', () {
    expect(
      ServerHttpClient(http.Client()).timeLimit,
      const Duration(seconds: 20),
    );
  });

  test(
    'every request says it is from the app and follows no redirect',
    () async {
      final inner = AnswerClient('{}');
      final client = ServerHttpClient(inner);

      await client.get(_somewhere);
      await client.post(_somewhere, body: 'milk');

      for (final sent in inner.requests) {
        expect(sent.headers['X-KF-Request'], '1');
        expect(sent.followRedirects, isFalse);
      }
      expect(inner.requests.map((sent) => sent.method), ['GET', 'POST']);
    },
  );

  test('the request arrives whole, also one with files', () async {
    final arrived = Completer<String>();
    final url = await _serve((request) async {
      final body = await request.expand((part) => part).toList();
      arrived.complete(
        '${request.headers.contentType?.mimeType} ${String.fromCharCodes(body)}',
      );
      await request.response.close();
    });
    final client = ServerHttpClient(http.Client());
    addTearDown(client.close);
    final upload = http.MultipartRequest('POST', url)..fields['name'] = 'soup';

    await client.send(upload);

    final text = await arrived.future;
    expect(text, startsWith('multipart/form-data '));
    expect(text, contains('soup'));
  });

  test('a success comes back with its body', () async {
    final url = await _serve((request) async {
      request.response.write('fine');
      await request.response.close();
    });

    final response = await _get(url);

    expect(response.statusCode, 200);
    expect(response.body, 'fine');
  });

  test('another status is thrown with the whole body', () async {
    final url = await _serve((request) async {
      request.response
        ..statusCode = 409
        ..write('{"type": ')
        ..write('"urn:kungfood:problem:household-suspended"}');
      await request.response.close();
    });

    await expectLater(
      _get(url),
      throwsA(
        isA<ServerRefusedException>()
            .having((refusal) => refusal.status, 'status', 409)
            .having(
              (refusal) => refusal.body,
              'body',
              '{"type": "urn:kungfood:problem:household-suspended"}',
            ),
      ),
    );
  });

  test('a redirect is refused, and no second request is made', () async {
    final asked = <String>[];
    final url = await _serve((request) async {
      asked.add(request.uri.path);
      request.response
        ..statusCode = 302
        ..headers.set('location', '/elsewhere');
      await request.response.close();
    });

    await expectLater(
      _get(url),
      throwsA(
        isA<ServerRefusedException>().having(
          (refusal) => refusal.status,
          'status',
          302,
        ),
      ),
    );
    expect(asked, ['/api/auth/me']);
  });

  final unreached = throwsA(isA<ServerUnreachedException>());

  /// Matches a failure that came before the time limit.
  final brokenOff = throwsA(
    isA<ServerUnreachedException>().having(
      (failure) => failure.cause,
      'cause',
      isNot(contains('No answer within')),
    ),
  );

  test('a port where nothing listens is not reached', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close(force: true);

    await expectLater(_get(Uri.parse('http://127.0.0.1:$port/')), brokenOff);
  });

  test('a server with no TLS where TLS is asked is not reached', () async {
    final url = await _serve((request) => request.response.close());

    await expectLater(_get(url.replace(scheme: 'https')), brokenOff);
  });

  test('a body that is cut off is not reached', () async {
    final url = await _serve((request) async {
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.write('HTTP/1.1 200 OK\r\ncontent-length: 10\r\n\r\nhalf');
      await socket.flush();
      socket.destroy();
    });

    await expectLater(_get(url), brokenOff);
  });

  test('a status that no HTTP answer has is not reached', () async {
    final url = await _serve((request) async {
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.write('HTTP/1.1 20 OK\r\ncontent-length: 0\r\n\r\n');
      await socket.flush();
      socket.destroy();
    });

    await expectLater(_get(url), brokenOff);
  });

  test('an address that cannot be asked is our bug, and is thrown', () async {
    await expectLater(
      _get(Uri.parse('ftp://kitchen.example.test/')),
      throwsArgumentError,
    );
  });

  test('a success that cannot be unpacked is no empty success', () async {
    final url = await _serve((request) async {
      request.response
        ..headers.set('content-encoding', 'gzip')
        ..write('plain');
      await request.response.close();
    });

    await expectLater(_get(url), throwsFormatException);
  });

  test('a body that is no text is passed on byte for byte', () async {
    final inner = AnswerClient('{}');

    await _openClient(inner: inner).post(_somewhere, body: [0xff, 0x00, 0xfe]);

    final sent = inner.requests.single as http.Request;
    expect(sent.bodyBytes, [0xff, 0x00, 0xfe]);
    expect(sent.headers, isNot(contains('content-type')));
  });

  test('a request with a whole body is passed on with a whole body', () async {
    final inner = AnswerClient('{}');

    await _openClient(inner: inner).post(
      _somewhere,
      headers: {'content-type': 'application/json'},
      body: '{"text": "milk"}',
    );

    final sent = inner.requests.single as http.Request;
    expect(sent.bodyBytes, utf8.encode('{"text": "milk"}'));
    expect(sent.headers['content-type'], startsWith('application/json'));
    expect(sent.headers['X-KF-Request'], '1');
    expect(sent.followRedirects, isFalse);
    expect(sent, isA<http.Abortable>());
  });

  for (final (name, value) in [
    ('a line break', 'Bearer secret-token\nx'),
    ('a letter outside ASCII', 'Bearer secret-token-ü'),
  ]) {
    test('a header with $name is our bug, thrown without its value', () async {
      final url = await _serve((request) => request.response.close());

      await expectLater(
        _get(url, headers: {'authorization': value}),
        throwsA(
          isA<StateError>().having(
            (error) => '$error',
            'text',
            isNot(contains('secret-token')),
          ),
        ),
      );
    });
  }

  for (final failure in <IOException>[
    const SocketException('gone'),
    const HttpException('gone'),
    const TlsException('gone'),
  ]) {
    test('a ${failure.runtimeType} from the client is not reached', () async {
      await expectLater(
        _get(_somewhere, inner: _FailingClient(failure)),
        throwsA(
          isA<ServerUnreachedException>().having(
            (unreached) => unreached.isCertificateUntrusted,
            'isCertificateUntrusted',
            isFalse,
          ),
        ),
      );
    });
  }

  test('a certificate the phone does not trust is told apart', () async {
    await expectLater(
      _get(_somewhere, inner: _FailingClient(UntrustedCertificateException())),
      throwsA(
        isA<ServerUnreachedException>().having(
          (unreached) => unreached.isCertificateUntrusted,
          'isCertificateUntrusted',
          isTrue,
        ),
      ),
    );
  });

  test('a file that cannot be read is not the network', () async {
    const failure = FileSystemException('unreadable');

    await expectLater(
      _get(_somewhere, inner: _FailingClient(failure)),
      throwsA(same(failure)),
    );
  });

  test('the headers of a success arrive', () async {
    final url = await _serve((request) async {
      request.response.headers.set('etag', 'v7');
      await request.response.close();
    });

    final response = await _get(url);

    expect(response.headers['etag'], 'v7');
  });

  test('a refusal that is not UTF-8 is still refused', () async {
    final url = await _serve((request) async {
      request.response
        ..statusCode = 500
        ..add([0xff, 0xfe]);
      await request.response.close();
    });

    await expectLater(
      _get(url),
      throwsA(
        isA<ServerRefusedException>().having(
          (refusal) => refusal.status,
          'status',
          500,
        ),
      ),
    );
  });

  test("the caller's own abort trigger still aborts", () async {
    final arrived = Completer<void>();
    final url = await _serve((request) async => arrived.complete());
    final giveUp = Completer<void>();

    final sending = _openClient().send(
      http.AbortableRequest('GET', url, abortTrigger: giveUp.future),
    );
    await arrived.future;
    giveUp.complete();

    await expectLater(sending, brokenOff);
  });

  test('closing it closes the client inside', () {
    final inner = _FailingClient(const SocketException('gone'));

    ServerHttpClient(inner).close();

    expect(inner.isClosed, isTrue);
  });

  test('no answer in time is not reached', () async {
    final url = await _serve((request) => Completer<void>().future);

    await expectLater(_get(url, timeLimit: _limit), unreached);
  });

  test('a body that never ends is not reached, and the connection is '
      'given up', () async {
    final givenUp = Completer<void>();
    final url = await _serve((request) async {
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.write('HTTP/1.1 200 OK\r\ntransfer-encoding: chunked\r\n\r\n');
      // A byte now and then, so that no pause is as long as the limit.
      final trickle = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => socket.write('1\r\nx\r\n'),
      );
      void stop([Object? _]) {
        trickle.cancel();
        if (!givenUp.isCompleted) givenUp.complete();
      }

      socket.listen(null, onDone: stop, onError: stop);
      // Writing to a connection that was given up fails here.
      unawaited(socket.done.then<void>(stop, onError: stop));
    });

    await expectLater(_get(url, timeLimit: _limit), unreached);
    await givenUp.future;
  });

  test('a client that cannot abort still gives up in time, and stops '
      'reading', () async {
    final body = StreamController<List<int>>();
    var cancelled = false;
    body.onCancel = () => cancelled = true;

    await expectLater(
      _get(_somewhere, inner: _DeafClient(body.stream), timeLimit: _limit),
      unreached,
    );
    await pumpEventQueue();
    expect(cancelled, isTrue);
  });

  test('a client that never answers and cannot abort gives up in time', () {
    final inner = _DeafClient(null);

    return expectLater(
      _get(_somewhere, inner: inner, timeLimit: _limit),
      unreached,
    );
  });

  for (final (name, request) in [
    ('a request', http.Request('GET', _somewhere)),
    ('a request with files', http.MultipartRequest('POST', _somewhere)),
  ]) {
    test('$name is aborted at the limit', () async {
      final inner = _DeafClient(null);

      await expectLater(
        _openClient(inner: inner, timeLimit: _limit).send(request),
        unreached,
      );

      await expectLater(
        (inner.request! as http.Abortable).abortTrigger,
        completes,
      );
    });
  }
}

/// Fails every request with what it is given.
class _FailingClient extends http.BaseClient {
  _FailingClient(this.failure);

  final Exception failure;
  bool isClosed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      throw failure;

  @override
  void close() => isClosed = true;
}

/// Ignores the abort trigger, and answers with the body given or not at all.
class _DeafClient extends http.BaseClient {
  _DeafClient(this.body);

  final Stream<List<int>>? body;
  http.BaseRequest? request;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    this.request = request;
    final body = this.body;
    return body == null
        ? Completer<http.StreamedResponse>().future
        : Future.value(http.StreamedResponse(body, 200));
  }
}
