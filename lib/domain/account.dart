import 'package:kung_food/domain/household.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';

/// An account on a server, signed in on this phone or signed out since.
class Account {
  const Account({
    required this.server,
    required this.id,
    required this.email,
    required this.households,
    this.isSignedOut = false,
    this.fit = ServerFit.works,
  });

  final ServerAddress server;
  final String id;
  final String email;
  final List<Household> households;
  final bool isSignedOut;

  /// What the server's API levels were when it last answered.
  final ServerFit fit;

  /// Says whether this is the account [accountId] on [server].
  bool isAccount(ServerAddress server, String accountId) =>
      this.server == server && id == accountId;

  /// Makes the account with something changed.
  Account copyWith({
    List<Household>? households,
    bool? isSignedOut,
    ServerFit? fit,
  }) => Account(
    server: server,
    id: id,
    email: email,
    households: households ?? this.households,
    isSignedOut: isSignedOut ?? this.isSignedOut,
    fit: fit ?? this.fit,
  );
}
