import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/address_reading.dart';
import 'package:kung_food/domain/server_address.dart';

void main() {
  const read = {
    'kitchen.example.com': 'https://kitchen.example.com',
    '  Kitchen.Example.com/recipes  ': 'https://kitchen.example.com',
    'HTTPS://Kitchen.Example.com:443/a?b=c#d': 'https://kitchen.example.com',
    'https://kitchen.example.com/': 'https://kitchen.example.com',
    'kitchen.example.com:8443/plan': 'https://kitchen.example.com:8443',
    'localhost:8443': 'https://localhost:8443',
    '192.168.1.20': 'https://192.168.1.20',
    '[::1]:8443': 'https://[::1]:8443',
    'xn--kche-0ra.example.com': 'https://xn--kche-0ra.example.com',
  };
  for (final MapEntry(key: typed, value: origin) in read.entries) {
    test('reads "$typed" as $origin', () {
      final reading = readServerAddress(typed);
      expect((reading as AddressRead).address.origin, origin);
    });
  }

  for (final typed in [
    'http://kitchen.example.com',
    ' HTTP://kitchen.example.com ',
  ]) {
    test('refuses "$typed" for not being https', () {
      expect(readServerAddress(typed), isA<AddressNotHttps>());
    });
  }

  for (final typed in [
    '',
    '   ',
    'https://',
    '/recipes',
    'sam@kitchen.example.com',
    'https://sam:secret@kitchen.example.com',
    'kitchen example.com',
    'küche.example.com',
    'kitchen_1.example.com',
    'kitchen..example.com',
    '-kitchen.example.com',
    'kitchen.example.com:0',
    'kitchen.example.com:70000',
    'kitchen.example.com:',
    'kitchen.example.com:port',
    'ftp://kitchen.example.com',
    'kitchen.example.com%2f',
    r'kitchen.example.com\recipes',
    '[nonsense]',
    '[::1',
  ]) {
    test('says "$typed" is not an address', () {
      expect(readServerAddress(typed), isA<AddressNotValid>());
    });
  }

  test('the host of the words is with its port only when it is not 443', () {
    ServerAddress parse(String typed) =>
        (readServerAddress(typed) as AddressRead).address;

    expect(parse('kitchen.example.com').host, 'kitchen.example.com');
    expect(parse('kitchen.example.com:8443').host, 'kitchen.example.com:8443');
    expect(parse('A.example.com'), parse('https://a.example.com:443/x'));
  });

  test('knows an address that names the same origin', () {
    final address =
        (readServerAddress('kitchen.example.com') as AddressRead).address;

    expect(address.isOriginOf('https://kitchen.example.com/'), isTrue);
    expect(address.isOriginOf('https://Kitchen.example.com:443'), isTrue);
    for (final other in [
      'https://other.example.com/',
      'https://kitchen.example.com:8443/',
      'http://kitchen.example.com/',
      'https://kitchen.example.com/elsewhere',
      'https://kitchen.example.com/?a=b',
      'kitchen.example.com',
      '',
    ]) {
      expect(address.isOriginOf(other), isFalse, reason: other);
    }
  });
}
