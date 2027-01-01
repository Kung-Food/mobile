import 'dart:convert';

import 'package:http/http.dart' as http;

import 'fake_clock.dart';
import 'fake_server.dart';
import 'sent_request.dart';

/// The servers a test's phone can reach.
class FakeNetwork extends http.BaseClient {
  FakeNetwork(this.clock);

  final FakeClock clock;
  final Map<String, FakeServer> _servers = {};

  /// Finds a server, making it the first time.
  FakeServer findServer(String host) =>
      _servers.putIfAbsent(host, () => FakeServer(host, clock));

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = utf8.decode(await request.finalize().toBytes());
    final server = _servers[request.url.authority];
    if (server == null) throw http.ClientException('No such host.');
    final response = await server.answer(
      SentRequest(request.method, request.url, Map.of(request.headers), body),
    );
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}
