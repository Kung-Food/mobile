import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/address_reading.dart';
import 'package:kung_food/domain/household.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:kung_food/domain/server_address.dart';

final ServerAddress _home =
    (readServerAddress('home.example.com') as AddressRead).address;
final ServerAddress _cabin =
    (readServerAddress('cabin.example.com') as AddressRead).address;

const _flat = Household(id: 'flat', name: 'Flat');
const _shed = Household(id: 'shed', name: 'Shed');
const _closed = Household(id: 'closed', name: 'Closed', isSuspended: true);

Account _account(
  List<Household> households, {
  ServerAddress? server,
  String id = 'sam',
}) => Account(
  server: server ?? _home,
  id: id,
  email: 'sam@example.com',
  households: households,
);

Kitchen _kitchen(Account account, Household household) => Kitchen(
  server: account.server,
  accountId: account.id,
  householdId: household.id,
);

void main() {
  test('kitchens of the same server, account and household are equal', () {
    expect(_kitchen(_account([_flat]), _flat), _kitchen(_account([]), _flat));
    expect(
      _kitchen(_account([_flat], server: _cabin), _flat),
      isNot(_kitchen(_account([_flat]), _flat)),
    );
  });

  test('a sign-in opens the one household that can be opened', () {
    final account = _account([_flat, _closed]);

    final list = const KitchenList().addSignedIn(account, mayOpen: true);

    expect(list.open, _kitchen(account, _flat));
  });

  test('a sign-in with more households leaves the choice to the person', () {
    final other = _account([_flat], server: _cabin);
    final before = const KitchenList().addSignedIn(other, mayOpen: true);

    final list = before.addSignedIn(_account([_flat, _shed]), mayOpen: true);

    expect(list.open, isNull);
    expect(list.accounts, hasLength(2));
  });

  test('a sign-in again keeps the open kitchen and adds no second account', () {
    final account = _account([_flat, _shed]);
    final before = const KitchenList()
        .addSignedIn(account, mayOpen: true)
        .openKitchen(_kitchen(account, _shed))
        .markSignedOut(_home, 'sam');

    final list = before.addSignedIn(account, mayOpen: true);

    expect(list.accounts.single.isSignedOut, isFalse);
    expect(list.open, _kitchen(account, _shed));
  });

  test('signing in again to another account does not move the person', () {
    final home = _account([_flat]);
    final cabin = _account([_shed], server: _cabin);
    final before = const KitchenList()
        .addSignedIn(home, mayOpen: true)
        .addSignedIn(cabin, mayOpen: true);

    final list = before.addSignedIn(home, mayOpen: true);

    expect(list.open, _kitchen(cabin, _shed));
  });

  test('a new account with nothing to open leaves what is open', () {
    final home = _account([_flat]);
    final before = const KitchenList().addSignedIn(home, mayOpen: true);

    final list = before.addSignedIn(
      _account([_closed], server: _cabin),
      mayOpen: true,
    );

    expect(list.open, _kitchen(home, _flat));
  });

  test('a sign-in that may not open a kitchen leaves what is open', () {
    final home = _account([_flat]);
    final before = const KitchenList().addSignedIn(home, mayOpen: true);

    final list = before.addSignedIn(
      _account([_shed], server: _cabin),
      mayOpen: false,
    );

    expect(list.open, _kitchen(home, _flat));
  });

  test('a suspended or unknown household is not opened', () {
    final account = _account([_flat, _closed]);
    final list = const KitchenList().addSignedIn(account, mayOpen: true);

    expect(list.openKitchen(_kitchen(account, _closed)).open, list.open);
    expect(list.openKitchen(_kitchen(account, _shed)).open, list.open);
  });

  test('a signed-out account keeps its kitchens, which can be opened', () {
    final account = _account([_flat, _shed]);
    final list = const KitchenList()
        .addSignedIn(account, mayOpen: true)
        .markSignedOut(_home, 'sam')
        .openKitchen(_kitchen(account, _shed));

    expect(list.accounts.single.households, hasLength(2));
    expect(list.open, _kitchen(account, _shed));
  });

  for (final (name, households) in [
    ('is gone', [_shed]),
    (
      'is suspended',
      [const Household(id: 'flat', name: 'F', isSuspended: true)],
    ),
  ]) {
    test('when the open kitchen $name none is open', () {
      final list = const KitchenList()
          .addSignedIn(_account([_flat]), mayOpen: true)
          .replaceHouseholds(_home, 'sam', households);

      expect(list.open, isNull);
    });
  }

  test('new households do not change which kitchen is open', () {
    final account = _account([_flat]);
    final list = const KitchenList()
        .addSignedIn(account, mayOpen: true)
        .replaceHouseholds(_home, 'sam', [_shed, _flat]);

    expect(list.open, _kitchen(account, _flat));
  });

  test('removing an account leaves the other as it was', () {
    final home = _account([_flat]);
    final cabin = _account([_shed], server: _cabin);
    final both = const KitchenList()
        .addSignedIn(home, mayOpen: true)
        .addSignedIn(cabin, mayOpen: true);

    final withoutHome = both.removeAccount(_home, 'sam');
    final withoutCabin = both.removeAccount(_cabin, 'sam');

    expect(withoutHome.accounts, [same(cabin)]);
    expect(withoutHome.open, _kitchen(cabin, _shed));
    expect(withoutCabin.accounts, [same(home)]);
    expect(withoutCabin.open, isNull);
  });
}
