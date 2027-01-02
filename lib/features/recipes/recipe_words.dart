import 'package:kung_food/domain/kept_copy.dart';
import 'package:kung_food/domain/list_status.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/domain/time_since.dart';
import 'package:kung_food/domain/verdict_kind.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Says a recipe's time and when it was last cooked, as its row does.
String describeRecipeLine(RecipeEntry recipe, {required DateTime today}) {
  final cooked = switch (recipe.lastCookedOn) {
    null => 'never cooked',
    final date => 'cooked ${describeTimeSince(measureTimeSince(date, today))}',
  };
  return switch (recipe.totalMinutes) {
    null => '${cooked[0].toUpperCase()}${cooked.substring(1)}',
    final minutes => '${describeMinutes(minutes)} · $cooked',
  };
}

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
  SinceDate(:final date) =>
    'on ${date.day} ${_months[date.month - 1]} ${date.year}',
};

/// Says what a search or the filters show, as the web does.
String describeListStatus(ListStatus status) => switch (status) {
  SearchStatus(:final term, shown: 0, :final isFiltered) =>
    'No recipes match "$term"${isFiltered ? ' with these filters' : ''}.',
  SearchStatus(:final term, shown: 1) => '1 recipe matches "$term".',
  SearchStatus(:final term, :final shown) => '$shown recipes match "$term".',
  FilteredStatus(shown: 0) => 'No recipes match these filters.',
  FilteredStatus(:final shown, :final total) =>
    '$shown of $total ${total == 1 ? 'recipe' : 'recipes'}.',
};

/// Names an order; none is the order a search is found in.
String describeOrder(RecipeOrder? order) => switch (order) {
  null => 'Best match',
  RecipeOrder.nameAscending => 'Name A–Z',
  RecipeOrder.nameDescending => 'Name Z–A',
  RecipeOrder.newest => 'Newest added',
  RecipeOrder.edited => 'Recently edited',
  RecipeOrder.viewed => 'Recently viewed',
  RecipeOrder.notCooked => 'Not cooked lately',
  RecipeOrder.cooked => 'Recently cooked',
  RecipeOrder.liked => 'Best liked',
  RecipeOrder.quickest => 'Quickest',
};

/// Says what a person thought, for a screen reader.
String describeVerdict(String name, VerdictKind verdict) =>
    '$name ${verdict.name} it';

/// Says where a search found a recipe.
String describeMatch(RecipeMatch match) {
  final part = switch (match.kind) {
    MatchKind.title => 'Name',
    MatchKind.tag => 'Tag',
    MatchKind.ingredient => 'Ingredient',
    MatchKind.note => 'Note',
    MatchKind.step => 'Step',
  };
  return '$part: ${match.text}';
}

/// Says how many recipes the filters leave.
String describeShowCount(int shown) =>
    'Show $shown ${shown == 1 ? 'recipe' : 'recipes'}';

/// Names a time to cook within; null is any.
String describeTimeLimit(int? minutes) =>
    minutes == null ? 'Any time' : describeMinutes(minutes);

/// Says how many recipes the last sync could not read.
String describeLeftOut(int count) =>
    '$count ${count == 1 ? 'recipe' : 'recipes'} could not be read.';

/// Says how far the first copy is.
String describeCopyProgress(KeptCopy progress) => progress.total == 0
    ? 'Getting your recipes…'
    : 'Getting your recipes: ${progress.kept} of ${progress.total}.';

/// Says why a sync got no recipes, null when it did not fail.
String? describeSyncFailure(SyncOutcome? outcome) => switch (outcome) {
  SyncNotReached(:final host) => 'Could not reach $host.',
  SyncRefused(:final host) => '$host did not give your recipes.',
  SyncNotKept() => 'Could not keep your recipes on this phone. It may be full.',
  SyncCompleted() || SyncNotNeeded() || null => null,
};
