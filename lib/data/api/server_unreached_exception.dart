/// No whole answer came from a server.
class ServerUnreachedException implements Exception {
  const ServerUnreachedException(
    this.cause, {
    this.isCertificateUntrusted = false,
  });

  final String cause;
  final bool isCertificateUntrusted;

  @override
  String toString() => 'ServerUnreachedException: $cause';
}
