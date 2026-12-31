/// No whole answer came from a server.
class ServerUnreachedException implements Exception {
  const ServerUnreachedException(this.cause);

  final String cause;

  @override
  String toString() => 'ServerUnreachedException: $cause';
}
