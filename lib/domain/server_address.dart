/// The address of a server: its https origin.
class ServerAddress {
  /// Takes a host and port that `readServerAddress` has checked.
  const ServerAddress(this._name, this._port);

  /// The host in small letters, an IPv6 one with its brackets.
  final String _name;
  final int _port;

  /// The host as the words of the app name it, with a port that is not 443.
  String get host => _port == 443 ? _name : '$_name:$_port';

  /// Such as `https://kitchen.example.com`.
  String get origin => 'https://$host';

  /// Makes the address of a path on the server.
  Uri buildUri(String path, [Map<String, String>? query]) =>
      Uri.parse(origin).replace(path: path, queryParameters: query);

  /// Says whether [address] names this origin and nothing under it.
  bool isOriginOf(String address) {
    final uri = Uri.tryParse(address);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.userInfo.isEmpty &&
        (uri.path.isEmpty || uri.path == '/') &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        Uri.parse(origin).authority == uri.authority;
  }

  @override
  bool operator ==(Object other) =>
      other is ServerAddress && other._name == _name && other._port == _port;

  @override
  int get hashCode => Object.hash(_name, _port);

  @override
  String toString() => origin;
}
