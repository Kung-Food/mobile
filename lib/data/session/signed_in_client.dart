import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/server_refused_exception.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';
import 'package:kung_food/data/session/access_answer.dart';
import 'package:kung_food/data/session/sign_in_session.dart';

/// Sends requests with a sign-in's token, on a `ServerHttpClient`, and only
/// to the server the token came from. After a 401 it renews and sends the
/// request once more.
class SignedInClient extends http.BaseClient {
  SignedInClient(this._session, this._inner);

  final SignInSession _session;

  /// Not closed with this client: every sign-in shares it.
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.origin != Uri.parse(_session.server.origin).origin) {
      throw StateError('A token goes only to the server it came from.');
    }
    final token = _requireToken(await _session.readAccess());
    try {
      return await _inner.send(_addToken(request, token));
    } on ServerRefusedException catch (refusal) {
      if (refusal.status != 401) rethrow;
      final renewed = _requireToken(await _session.renewRefusedAccess(token));
      // A body that is a stream or files can be read only once.
      if (request is! http.Request) rethrow;
      return _inner.send(_addToken(request, renewed));
    }
  }

  /// Gives the token, or throws what a caller makes the right answer of.
  String _requireToken(AccessAnswer answer) => switch (answer) {
    AccessGiven(:final token) => token,
    AccessEnded() => throw const ServerRefusedException(401, ''),
    AccessNotRenewed() => throw const ServerUnreachedException(
      'The sign-in could not be renewed.',
    ),
  };

  /// Makes the request to send: a copy of a whole one, so that it can be sent
  /// again.
  http.BaseRequest _addToken(http.BaseRequest request, String token) {
    var sent = request;
    if (request is http.Request) {
      sent =
          http.AbortableRequest(
              request.method,
              request.url,
              abortTrigger: request is http.Abortable
                  ? (request as http.Abortable).abortTrigger
                  : null,
            )
            ..bodyBytes = request.bodyBytes
            ..headers.addAll(request.headers);
    }
    return sent
      ..followRedirects = false
      ..headers['Authorization'] = 'Bearer $token';
  }
}
