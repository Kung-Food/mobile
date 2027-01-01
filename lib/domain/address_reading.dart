import 'package:kung_food/domain/server_address.dart';

/// What came of reading what a person typed as a server's address.
sealed class AddressReading {
  const AddressReading();
}

/// An address the app can ask.
final class AddressRead extends AddressReading {
  const AddressRead(this.address);

  final ServerAddress address;
}

/// An `http://` address.
final class AddressNotHttps extends AddressReading {
  const AddressNotHttps();
}

/// No host, a user name, another scheme, or letters a host cannot have.
final class AddressNotValid extends AddressReading {
  const AddressNotValid();
}

final _scheme = RegExp(r'^([A-Za-z][A-Za-z0-9+.\-]*)://');
final _label = r'[A-Za-z0-9]([A-Za-z0-9\-]*[A-Za-z0-9])?';
final _hostName = RegExp('^$_label(\\.$_label)*\\.?\$');
final _port = RegExp(r'^[0-9]{1,5}$');

/// Reads a typed address, of which only scheme, host and port are kept.
AddressReading readServerAddress(String typed) {
  var rest = typed.trim();
  if (_scheme.firstMatch(rest) case final match?) {
    final scheme = match.group(1)!.toLowerCase();
    if (scheme == 'http') return const AddressNotHttps();
    if (scheme != 'https') return const AddressNotValid();
    rest = rest.substring(match.end);
  }
  final authority = rest.split(RegExp('[/?#]')).first;

  final String host;
  final String? port;
  if (authority.startsWith('[')) {
    final end = authority.indexOf(']');
    if (end < 0) return const AddressNotValid();
    final after = authority.substring(end + 1);
    if (after.isNotEmpty && !after.startsWith(':')) {
      return const AddressNotValid();
    }
    host = authority.substring(0, end + 1);
    port = after.isEmpty ? null : after.substring(1);
    try {
      Uri.parseIPv6Address(authority.substring(1, end));
    } on FormatException {
      return const AddressNotValid();
    }
  } else {
    final parts = authority.split(':');
    if (parts.length > 2 || !_hostName.hasMatch(parts.first)) {
      return const AddressNotValid();
    }
    host = parts.first;
    port = parts.length == 2 ? parts.last : null;
  }

  var number = 443;
  if (port != null) {
    if (!_port.hasMatch(port)) return const AddressNotValid();
    number = int.parse(port);
    if (number < 1 || number > 65535) return const AddressNotValid();
  }
  return AddressRead(ServerAddress(host.toLowerCase(), number));
}
