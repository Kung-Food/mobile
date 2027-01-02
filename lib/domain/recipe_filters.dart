import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/tag_key.dart';

/// What the recipe list is narrowed by, apart from the search.
class RecipeFilters {
  const RecipeFilters({
    this.liked = const {},
    this.maxMinutes,
    this.isNeverCooked = false,
    this.cookbookId,
    this.tags = const [],
  });

  static const mostTags = 10;

  /// Eater ids: a recipe must be liked by all of them.
  final Set<String> liked;

  final int? maxMinutes;
  final bool isNeverCooked;
  final String? cookbookId;
  final List<String> tags;

  int get countOn =>
      liked.length +
      tags.length +
      (maxMinutes == null ? 0 : 1) +
      (isNeverCooked ? 1 : 0) +
      (cookbookId == null ? 0 : 1);

  /// Gives the filters in force: without the people and the cookbook that are
  /// not there now. Null [cookbooks] are not read yet.
  RecipeFilters leaveOutGone({
    required Set<String> people,
    required Set<String>? cookbooks,
  }) {
    final isGone =
        cookbooks != null &&
        cookbookId != null &&
        !cookbooks.contains(cookbookId);
    return RecipeFilters(
      liked: liked.intersection(people),
      maxMinutes: maxMinutes,
      isNeverCooked: isNeverCooked,
      cookbookId: isGone ? null : cookbookId,
      tags: tags,
    );
  }

  /// Keeps the recipes that pass every filter, in their order.
  List<RecipeEntry> filterRecipes(List<RecipeEntry> recipes) {
    final keys = [for (final tag in tags) buildTagKey(tag)];
    return [
      for (final recipe in recipes)
        if (_passes(recipe, keys)) recipe,
    ];
  }

  /// Counts what each cookbook would show in place of the chosen one.
  Map<String, int> countByCookbook(List<RecipeEntry> recipes) {
    final counts = <String, int>{};
    for (final recipe in changeCookbook(null).filterRecipes(recipes)) {
      for (final id in recipe.cookbookIds) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Counts what each tag would show on top of what is chosen, by tag key.
  Map<String, int> countByTag(
    List<RecipeEntry> recipes,
    Iterable<String> labels,
  ) {
    final counts = {for (final label in labels) buildTagKey(label): 0};
    for (final recipe in filterRecipes(recipes)) {
      for (final key in recipe.tagKeys.toSet()) {
        if (counts[key] case final count?) counts[key] = count + 1;
      }
    }
    return counts;
  }

  /// Chooses a person, or lets a chosen one go.
  RecipeFilters toggleLiked(String eaterId) => _copy(
    liked: liked.contains(eaterId)
        ? liked.difference({eaterId})
        : {...liked, eaterId},
  );

  /// Chooses a tag up to [mostTags], or lets a chosen one go.
  RecipeFilters toggleTag(String label) {
    final key = buildTagKey(label);
    final others = [
      for (final tag in tags)
        if (buildTagKey(tag) != key) tag,
    ];
    if (others.length < tags.length) return _copy(tags: others);
    return tags.length < mostTags ? _copy(tags: [...tags, label]) : this;
  }

  RecipeFilters changeMaxMinutes(int? minutes) => RecipeFilters(
    liked: liked,
    maxMinutes: minutes,
    isNeverCooked: isNeverCooked,
    cookbookId: cookbookId,
    tags: tags,
  );

  RecipeFilters changeNeverCooked(bool isChosen) =>
      _copy(isNeverCooked: isChosen);

  RecipeFilters changeCookbook(String? id) => RecipeFilters(
    liked: liked,
    maxMinutes: maxMinutes,
    isNeverCooked: isNeverCooked,
    cookbookId: id,
    tags: tags,
  );

  bool _passes(RecipeEntry recipe, List<String> tagKeys) {
    if (!liked.every(recipe.isLikedBy)) return false;
    if (maxMinutes case final most?) {
      final minutes = recipe.totalMinutes;
      if (minutes == null || minutes > most) return false;
    }
    if (isNeverCooked && recipe.lastCookedOn != null) return false;
    if (cookbookId case final id? when !recipe.cookbookIds.contains(id)) {
      return false;
    }
    if (tagKeys.isEmpty) return true;
    return tagKeys.every(recipe.tagKeys.contains);
  }

  RecipeFilters _copy({
    Set<String>? liked,
    bool? isNeverCooked,
    List<String>? tags,
  }) => RecipeFilters(
    liked: liked ?? this.liked,
    maxMinutes: maxMinutes,
    isNeverCooked: isNeverCooked ?? this.isNeverCooked,
    cookbookId: cookbookId,
    tags: tags ?? this.tags,
  );
}
