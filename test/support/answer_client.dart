import 'dart:convert';

import 'package:http/http.dart' as http;

/// Gives every request the same answer, and keeps the requests it was given.
class AnswerClient extends http.BaseClient {
  AnswerClient(this.body, {this.status = 200, this.headers = const {}});

  final String body;
  final int status;
  final Map<String, String> headers;
  final requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    return http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      status,
      headers: headers,
    );
  }
}
