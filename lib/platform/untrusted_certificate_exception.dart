import 'package:http/http.dart' as http;

/// The phone does not trust the certificate a server showed.
class UntrustedCertificateException extends http.ClientException {
  UntrustedCertificateException([Uri? uri])
    : super('The certificate is not trusted.', uri);
}
