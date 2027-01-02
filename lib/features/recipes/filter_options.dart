import 'package:kung_food/domain/cookbook_entry.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/tag_count.dart';
import 'package:kung_food/features/recipes/kept_recipes.dart';
import 'package:kung_food/features/recipes/shown_recipes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'filter_options.g.dart';

/// What can be chosen in the filters, and how many recipes each would show.
class FilterOptions {
  const FilterOptions({
    required this.cookbooks,
    required this.cookbookCounts,
    required this.tags,
    required this.tagCounts,
  });

  final List<CookbookEntry> cookbooks;
  final Map<String, int> cookbookCounts;

  /// Every tag of the household, most used first.
  final List<TagCount> tags;

  /// By tag key.
  final Map<String, int> tagCounts;
}

@riverpod
List<TagCount> householdTags(Ref ref, Kitchen kitchen) =>
    countTags(ref.watch(keptCopyProvider(kitchen)).value?.recipes ?? const []);

@riverpod
FilterOptions filterOptions(Ref ref, Kitchen kitchen) {
  final shown = ref.watch(shownRecipesProvider(kitchen));
  final tags = ref.watch(householdTagsProvider(kitchen));
  return FilterOptions(
    cookbooks: ref.watch(keptCookbooksProvider(kitchen)).value ?? const [],
    cookbookCounts: shown?.filters.countByCookbook(shown.found) ?? const {},
    tags: tags,
    tagCounts:
        shown?.filters.countByTag(shown.found, [
          for (final tag in tags) tag.label,
        ]) ??
        const {},
  );
}
