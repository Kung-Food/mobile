import 'dart:convert';

import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/address_reading.dart';
import 'package:kung_food/domain/household.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';

const _version = 1;

/// Writes the list as the file has it. It holds no secret.
List<int> encodeKitchens(KitchenList list) => utf8.encode(
  jsonEncode({
    'version': _version,
    'open': switch (list.open) {
      null => null,
      final open => {
        'server': open.server.origin,
        'account': open.accountId,
        'household': open.householdId,
      },
    },
    'accounts': [
      for (final account in list.accounts)
        {
          'server': account.server.origin,
          'id': account.id,
          'email': account.email,
          'signedOut': account.isSignedOut,
          'fit': account.fit.name,
          'households': [
            for (final household in account.households)
              {
                'id': household.id,
                'name': household.name,
                'suspended': household.isSuspended,
              },
          ],
        },
    ],
  }),
);

/// Reads the file, or gives null when it cannot be read as ours.
KitchenList? decodeKitchens(List<int> bytes) {
  try {
    if (jsonDecode(utf8.decode(bytes)) case {
      'version': _version,
      'open': final Object? open,
      'accounts': final List<Object?> accounts,
    }) {
      return KitchenList(
        accounts: [for (final account in accounts) _decodeAccount(account)],
        open: open == null ? null : _decodeKitchen(open),
      );
    }
  } on FormatException {
    return null;
  }
  return null;
}

Kitchen _decodeKitchen(Object? value) {
  if (value case {
    'server': final String server,
    'account': final String account,
    'household': final String household,
  }) {
    return Kitchen(
      server: _decodeServer(server),
      accountId: account,
      householdId: household,
    );
  }
  throw const FormatException('Not a kitchen.');
}

Account _decodeAccount(Object? value) {
  if (value case {
    'server': final String server,
    'id': final String id,
    'email': final String email,
    'signedOut': final bool isSignedOut,
    'fit': final String fit,
    'households': final List<Object?> households,
  }) {
    return Account(
      server: _decodeServer(server),
      id: id,
      email: email,
      isSignedOut: isSignedOut,
      fit: ServerFit.values.firstWhere(
        (known) => known.name == fit,
        orElse: () => throw const FormatException('Not a fit.'),
      ),
      households: [
        for (final household in households) _decodeHousehold(household),
      ],
    );
  }
  throw const FormatException('Not an account.');
}

Household _decodeHousehold(Object? value) {
  if (value case {
    'id': final String id,
    'name': final String name,
    'suspended': final bool isSuspended,
  }) {
    return Household(id: id, name: name, isSuspended: isSuspended);
  }
  throw const FormatException('Not a household.');
}

ServerAddress _decodeServer(String origin) =>
    switch (readServerAddress(origin)) {
      AddressRead(:final address) => address,
      _ => throw const FormatException('Not a server.'),
    };
