import 'package:http/http.dart' as http;
import 'package:kung_food/domain/server_address.dart';

/// Sends a new sign-in's token, before there is a session for its account.
class BearerClient extends http.BaseClient {
  BearerClient(this._inner, this._server, this._token);

  final http.Client _inner;
  final ServerAddress _server;
  final String _token;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (request.url.origin != Uri.parse(_server.origin).origin) {
      throw StateError('A token goes only to the server it came from.');
    }
    return _inner.send(
      request
        ..followRedirects = false
        ..headers['Authorization'] = 'Bearer $_token',
    );
  }
}
