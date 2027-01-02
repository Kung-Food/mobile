import 'package:kung_food/domain/sync_outcome.dart';

/// Whether a kitchen is being synced, and how the last sync ended.
class SyncStatus {
  const SyncStatus({this.isRunning = false, this.last});

  final bool isRunning;

  /// Null until a sync has done something.
  final SyncOutcome? last;
}
