import 'package:kung_food/domain/server_address.dart';

/// A household on a server, as one account sees it.
class Kitchen {
  const Kitchen({
    required this.server,
    required this.accountId,
    required this.householdId,
  });

  final ServerAddress server;
  final String accountId;
  final String householdId;

  @override
  bool operator ==(Object other) =>
      other is Kitchen &&
      other.server == server &&
      other.accountId == accountId &&
      other.householdId == householdId;

  @override
  int get hashCode => Object.hash(server, accountId, householdId);
}
