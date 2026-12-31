/// A server answered with a status that is no success.
class ServerRefusedException implements Exception {
  const ServerRefusedException(this.status, this.body);

  final int status;
  final String body;

  @override
  String toString() => 'ServerRefusedException: status $status';
}
