import 'dart:io';

import 'package:cronet_http/cronet_http.dart';
import 'package:cupertino_http/cupertino_http.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/platform/untrusted_certificate_exception.dart';
import 'package:objective_c/objective_c.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'phone_http_client.g.dart';

/// Gives the client on the phone's own network libraries.
@Riverpod(keepAlive: true)
http.Client phoneHttpClient(Ref ref) {
  final client = PhoneHttpClient.openForThisPhone();
  ref.onDispose(client.close);
  return client;
}

/// Sends through the phone's network library, which trusts the certificates
/// the phone trusts. It keeps no cookies and caches nothing.
class PhoneHttpClient extends http.BaseClient {
  PhoneHttpClient(this._inner);

  factory PhoneHttpClient.openForThisPhone() {
    if (Platform.isAndroid) {
      return PhoneHttpClient(
        CronetClient.fromCronetEngine(
          CronetEngine.build(cacheMode: CacheMode.disabled),
          closeEngine: true,
        ),
      );
    }
    final configuration =
        URLSessionConfiguration.ephemeralSessionConfiguration()
          ..httpShouldSetCookies = false
          ..httpCookieAcceptPolicy =
              NSHTTPCookieAcceptPolicy.NSHTTPCookieAcceptPolicyNever
          ..requestCachePolicy =
              NSURLRequestCachePolicy.NSURLRequestReloadIgnoringLocalCacheData
          ..cache = null;
    return PhoneHttpClient(
      CupertinoClient.fromSessionConfiguration(configuration),
    );
  }

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      return await _inner.send(request);
    } on NSErrorClientException catch (error) {
      // NSURLError: untrusted, bad date, unknown root, not yet valid.
      final code = error.error.code;
      if (code < -1204 || code > -1201) rethrow;
      throw UntrustedCertificateException(request.url);
    } on NetworkException catch (error) {
      // Chromium's net errors from -200 to -219 are the certificate's.
      final code = error.cronetInternalErrorCode;
      if (code < -219 || code > -200) rethrow;
      throw UntrustedCertificateException(request.url);
    }
  }

  @override
  void close() => _inner.close();
}
