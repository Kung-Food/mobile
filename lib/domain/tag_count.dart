import 'package:kung_food/domain/recipe_entry.dart';

/// A tag of the household and how many recipes have it.
class TagCount {
  const TagCount(this.label, this.count);

  final String label;
  final int count;
}

/// Counts the tags of the recipes, most used first, each as its newest recipe
/// writes it.
List<TagCount> countTags(List<RecipeEntry> recipes) {
  final found = <String, ({String label, DateTime createdAt, int count})>{};
  for (final recipe in recipes) {
    for (final (at, label) in recipe.tags.indexed) {
      final key = recipe.tagKeys[at];
      final seen = found[key];
      final isNewer = seen == null || recipe.createdAt.isAfter(seen.createdAt);
      found[key] = (
        label: isNewer ? label : seen.label,
        createdAt: isNewer ? recipe.createdAt : seen.createdAt,
        count: (seen?.count ?? 0) + 1,
      );
    }
  }
  final sorted = found.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.count.compareTo(a.value.count);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return [
    for (final MapEntry(:value) in sorted) TagCount(value.label, value.count),
  ];
}
