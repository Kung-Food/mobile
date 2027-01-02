import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Keeps the body of the answer it passes on, so that what the server said can
/// be kept as it came. It is for one request.
class BodyKeepingClient extends http.BaseClient {
  BodyKeepingClient(this._inner);

  /// Not closed with this client.
  final http.Client _inner;

  Uint8List? _body;

  /// Reads the body of the answer as JSON, once the answer is in.
  Object? decodeBody() => jsonDecode(utf8.decode(_body!));

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _inner.send(request);
    final body = _body = await response.stream.toBytes();
    return http.StreamedResponse(
      http.ByteStream.fromBytes(body),
      response.statusCode,
      contentLength: body.length,
      request: response.request,
      headers: response.headers,
    );
  }
}
