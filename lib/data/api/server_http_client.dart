import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/server_refused_exception.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';
import 'package:kung_food/platform/phone_http_client.dart';
import 'package:kung_food/platform/untrusted_certificate_exception.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'server_http_client.g.dart';

/// Gives the client that the app asks every server with.
@Riverpod(keepAlive: true)
ServerHttpClient serverHttpClient(Ref ref) =>
    ServerHttpClient(ref.watch(phoneHttpClientProvider));

/// Sends the app's requests to a server: marks each as the app's, follows no
/// redirect, reads the whole answer within [timeLimit], and throws when there
/// is none or it is no success. A success whose body cannot be read is a
/// [FormatException], and a request that cannot be written a [StateError].
class ServerHttpClient extends http.BaseClient {
  ServerHttpClient(this._inner, {this.timeLimit = const Duration(seconds: 20)});

  final http.Client _inner;
  final Duration timeLimit;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final givingUp = Completer<void>();
    final http.StreamedResponse response;
    final Uint8List body;
    try {
      (response, body) = await _readAnswer(
        _guardRequest(request, givingUp.future),
        givingUp.future,
      ).timeout(timeLimit);
    } on TimeoutException {
      givingUp.complete();
      throw ServerUnreachedException('No answer within $timeLimit.');
    } on UntrustedCertificateException catch (error) {
      throw ServerUnreachedException(
        error.message,
        isCertificateUntrusted: true,
      );
    } on http.ClientException catch (error) {
      throw ServerUnreachedException(error.message);
    } on SocketException catch (error) {
      throw ServerUnreachedException('$error');
    } on HttpException catch (error) {
      throw ServerUnreachedException('$error');
    } on TlsException catch (error) {
      // A failed handshake is not made a ClientException.
      throw ServerUnreachedException('$error');
    }

    if (!_isSuccess(response.statusCode)) {
      throw ServerRefusedException(
        response.statusCode,
        utf8.decode(body, allowMalformed: true),
      );
    }
    return http.StreamedResponse(
      http.ByteStream.fromBytes(body),
      response.statusCode,
      contentLength: body.length,
      request: request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();

  bool _isSuccess(int status) => status >= 200 && status <= 299;

  /// Makes the request to send in place of another: with the app's header, no
  /// redirects, and aborted when given up.
  http.BaseRequest _guardRequest(
    http.BaseRequest original,
    Future<void> givingUp,
  ) {
    final abortTrigger = Future.any([
      givingUp,
      if (original case http.Abortable(:final abortTrigger?)) abortTrigger,
    ]);
    final http.BaseRequest guarded;
    if (original is http.Request) {
      // Kept whole: cupertino_http streams any other request, and a streamed
      // body cannot be sent again when the server asks for it.
      original.finalize();
      guarded = http.AbortableRequest(
        original.method,
        original.url,
        abortTrigger: abortTrigger,
      )..bodyBytes = original.bodyBytes;
      guarded.headers.addAll(original.headers);
    } else {
      guarded = _StreamedCopy(original, abortTrigger);
    }
    return guarded
      ..headers['X-KF-Request'] = '1'
      ..persistentConnection = original.persistentConnection
      ..followRedirects = false;
  }

  /// Reads the headers and the whole body, and stops reading when given up.
  Future<(http.StreamedResponse, Uint8List)> _readAnswer(
    http.BaseRequest request,
    Future<void> givingUp,
  ) async {
    final http.StreamedResponse response;
    try {
      response = await _inner.send(request);
    } on FormatException {
      // dart:io puts the header it refuses, such as the token, in the message.
      throw StateError('The request could not be written.');
    } on ArgumentError catch (error) {
      // package:http refuses a status below 100. An address it cannot ask is
      // an ArgumentError too, and is ours.
      if (!'${error.message}'.startsWith('Invalid status code ')) rethrow;
      throw ServerUnreachedException('${error.message}');
    }
    final body = BytesBuilder(copy: false);
    final reading = response.stream.listen(body.add, cancelOnError: true);
    final read = reading.asFuture<void>();
    // For a client that does not abort: nothing else would end the reading.
    unawaited(givingUp.then((_) => reading.cancel()));
    try {
      await read;
    } on FormatException {
      // A refusal is known by its status, whatever its body.
      if (_isSuccess(response.statusCode)) rethrow;
      return (response, Uint8List(0));
    }
    return (response, body.takeBytes());
  }
}

/// A request with files or a streamed body, sent from the original's stream.
class _StreamedCopy extends http.BaseRequest with http.Abortable {
  _StreamedCopy(http.BaseRequest original, this.abortTrigger)
    : super(original.method, original.url) {
    // Before the headers: a request with files adds one when it is finalized.
    _body = original.finalize();
    headers.addAll(original.headers);
    contentLength = original.contentLength;
  }

  @override
  final Future<void> abortTrigger;

  late final http.ByteStream _body;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return _body;
  }
}
