import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/verdict_kind.dart';

/// The orders of the list, as the sort sheet has them.
enum RecipeOrder {
  nameAscending,
  nameDescending,
  newest,
  edited,
  viewed,
  notCooked,
  cooked,
  liked,
  quickest,
}

/// Sorts recipes; equal ones are by name.
List<RecipeEntry> sortRecipes(List<RecipeEntry> recipes, RecipeOrder order) =>
    [...recipes]..sort((a, b) {
      final first = _compare(a, b, order);
      return first != 0 ? first : a.compareByName(b);
    });

int _compare(RecipeEntry a, RecipeEntry b, RecipeOrder order) =>
    switch (order) {
      RecipeOrder.nameAscending => 0,
      RecipeOrder.nameDescending => b.compareByName(a),
      RecipeOrder.newest => b.createdAt.compareTo(a.createdAt),
      RecipeOrder.edited => (b.updatedAt ?? b.createdAt).compareTo(
        a.updatedAt ?? a.createdAt,
      ),
      RecipeOrder.viewed => _compareAbsentLast(
        a.lastViewedAt,
        b.lastViewedAt,
        (x, y) => y.compareTo(x),
      ),
      RecipeOrder.notCooked => _compareAbsentLast(
        a.lastCookedOn,
        b.lastCookedOn,
        (x, y) => x.compareTo(y),
      ),
      RecipeOrder.cooked => _compareAbsentLast(
        a.lastCookedOn,
        b.lastCookedOn,
        (x, y) => y.compareTo(x),
      ),
      RecipeOrder.liked => _sumPoints(b).compareTo(_sumPoints(a)),
      RecipeOrder.quickest => _compareAbsentLast(
        a.totalMinutes,
        b.totalMinutes,
        (x, y) => x.compareTo(y),
      ),
    };

/// Compares two values, one that is absent going last.
int _compareAbsentLast<T>(T? a, T? b, int Function(T, T) compare) {
  if (a != null && b != null) return compare(a, b);
  if (a == null && b == null) return 0;
  return a == null ? 1 : -1;
}

/// Sums the verdicts by the week planner's points.
int _sumPoints(RecipeEntry recipe) => recipe.verdicts.fold(
  0,
  (sum, verdict) =>
      sum +
      switch (verdict.kind) {
        VerdictKind.loved => 3,
        VerdictKind.liked => 2,
        VerdictKind.tolerated => 0,
        VerdictKind.refused => -8,
      },
);
