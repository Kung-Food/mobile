/// What came of syncing a kitchen.
sealed class SyncOutcome {
  const SyncOutcome();
}

final class SyncCompleted extends SyncOutcome {
  const SyncCompleted();
}

/// Nothing was due, or the kitchen is not to be synced any more.
final class SyncNotNeeded extends SyncOutcome {
  const SyncNotNeeded();
}

/// No connection, or no whole answer in time.
final class SyncNotReached extends SyncOutcome {
  const SyncNotReached(this.host);

  final String host;
}

/// The server answered, and did not give what was asked.
final class SyncRefused extends SyncOutcome {
  const SyncRefused(this.host);

  final String host;
}

/// The phone could not keep what came, as when it is full.
final class SyncNotKept extends SyncOutcome {
  const SyncNotKept();
}
