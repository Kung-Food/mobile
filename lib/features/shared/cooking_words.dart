import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/domain/time_since.dart';
import 'package:kung_food/domain/verdict_kind.dart';
import 'package:kung_food/features/shared/day_words.dart';

/// Says "45 min", "1 hr 30 min" or "2 hr".
String describeMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest min';
  return rest == 0 ? '$hours hr' : '$hours hr $rest min';
}

/// Says how long ago a day was.
String describeTimeSince(TimeSince since) => switch (since) {
  SinceToday() => 'today',
  SinceYesterday() => 'yesterday',
  SinceDays(:final days) => '$days days ago',
  SinceWeeks(:final weeks) => '$weeks weeks ago',
  SinceDate(:final date) => 'on ${describeDay(date)}',
};

/// Says what a person thought, for a screen reader.
String describeVerdict(String name, VerdictKind verdict) =>
    '$name ${verdict.name} it';

/// Says why a sync got no recipes, null when it did not fail.
String? describeSyncFailure(SyncOutcome? outcome) => switch (outcome) {
  SyncNotReached(:final host) => 'Could not reach $host.',
  SyncRefused(:final host) => '$host did not give your recipes.',
  SyncNotKept() => 'Could not keep your recipes on this phone. It may be full.',
  SyncCompleted() || SyncNotNeeded() || null => null,
};
