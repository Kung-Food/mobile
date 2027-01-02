import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/household.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';

/// The accounts on this phone and the kitchen that is open.
class KitchenList {
  const KitchenList({this.accounts = const [], this.open});

  final List<Account> accounts;

  /// Null when the person has a kitchen to choose.
  final Kitchen? open;

  /// Finds an account, or null.
  Account? findAccount(ServerAddress server, String accountId) {
    for (final account in accounts) {
      if (account.isAccount(server, accountId)) return account;
    }
    return null;
  }

  /// Finds the household of a kitchen, or null.
  Household? findHousehold(Kitchen kitchen) {
    final account = findAccount(kitchen.server, kitchen.accountId);
    for (final household in account?.households ?? const <Household>[]) {
      if (household.id == kitchen.householdId) return household;
    }
    return null;
  }

  /// Says whether a kitchen is one that is synced: listed, signed in, on a
  /// server that fits, and not suspended.
  bool isDue(Kitchen kitchen) {
    final account = findAccount(kitchen.server, kitchen.accountId);
    return account != null &&
        !account.isSignedOut &&
        account.fit == ServerFit.works &&
        findHousehold(kitchen)?.isSuspended == false;
  }

  /// Lists the kitchens that are synced, the open one first.
  List<Kitchen> listDueKitchens() {
    final due = [
      for (final account in accounts)
        for (final household in account.households)
          Kitchen(
            server: account.server,
            accountId: account.id,
            householdId: household.id,
          ),
    ].where(isDue).toList();
    if (due.remove(open)) due.insert(0, open!);
    return due;
  }

  /// Opens a kitchen that is listed and not suspended.
  KitchenList openKitchen(Kitchen kitchen) =>
      _canOpen(kitchen) ? KitchenList(accounts: accounts, open: kitchen) : this;

  /// Adds an account that has signed in, or puts it in place of itself. With
  /// [mayOpen], a new account's one household that can be opened is; with
  /// more, the person chooses. An open kitchen stays open for an account that
  /// was listed, or one with nothing to open.
  KitchenList addSignedIn(Account signedIn, {required bool mayOpen}) {
    final isThere = findAccount(signedIn.server, signedIn.id) != null;
    final list = KitchenList(
      accounts: [
        for (final account in accounts)
          account.isAccount(signedIn.server, signedIn.id) ? signedIn : account,
        if (!isThere) signedIn,
      ],
      open: open,
    )._closeUnlessOpenable();
    final openable = [
      for (final household in signedIn.households)
        if (!household.isSuspended) household,
    ];
    final isStaying = list.open != null && (isThere || openable.isEmpty);
    if (!mayOpen || isStaying) return list;
    return KitchenList(
      accounts: list.accounts,
      open: openable.length == 1
          ? Kitchen(
              server: signedIn.server,
              accountId: signedIn.id,
              householdId: openable.single.id,
            )
          : null,
    );
  }

  /// Takes the households the server now gives an account.
  KitchenList replaceHouseholds(
    ServerAddress server,
    String accountId,
    List<Household> households,
  ) => _changeAccount(
    server,
    accountId,
    (account) => account.copyWith(households: households),
  )._closeUnlessOpenable();

  /// Takes what the server's levels now say.
  KitchenList replaceFit(
    ServerAddress server,
    String accountId,
    ServerFit fit,
  ) => _changeAccount(
    server,
    accountId,
    (account) => account.copyWith(fit: fit),
  );

  /// Notes that the sign-in of an account has ended.
  KitchenList markSignedOut(ServerAddress server, String accountId) =>
      _changeAccount(
        server,
        accountId,
        (account) => account.copyWith(isSignedOut: true),
      );

  /// Notes that an account is signed in again, and leaves what is open.
  KitchenList markSignedIn(ServerAddress server, String accountId) =>
      _changeAccount(
        server,
        accountId,
        (account) => account.copyWith(isSignedOut: false),
      );

  /// Takes an account and its kitchens off the phone.
  KitchenList removeAccount(ServerAddress server, String accountId) =>
      KitchenList(
        accounts: [
          for (final account in accounts)
            if (!account.isAccount(server, accountId)) account,
        ],
        open: open,
      )._closeUnlessOpenable();

  bool _canOpen(Kitchen kitchen) =>
      findHousehold(kitchen)?.isSuspended == false;

  KitchenList _closeUnlessOpenable() {
    final current = open;
    return current == null || _canOpen(current)
        ? this
        : KitchenList(accounts: accounts);
  }

  KitchenList _changeAccount(
    ServerAddress server,
    String accountId,
    Account Function(Account) change,
  ) => KitchenList(
    accounts: [
      for (final account in accounts)
        account.isAccount(server, accountId) ? change(account) : account,
    ],
    open: open,
  );
}
