/// A request a fake server was sent.
class SentRequest {
  const SentRequest(this.method, this.url, this.headers, this.body);

  final String method;
  final Uri url;
  final Map<String, String> headers;
  final String body;

  String get path => url.path;

  /// The bearer token, or null.
  String? get token => headers['Authorization']?.substring('Bearer '.length);

  /// The fields of a form.
  Map<String, String> get form => Uri.splitQueryString(body);
}
