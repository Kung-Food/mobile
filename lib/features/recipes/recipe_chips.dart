import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/features/recipes/shown_recipes.dart';
import 'package:kung_food/features/shared/cooking_words.dart';
import 'package:kung_food/features/shared/kept_recipes.dart';
import 'package:kung_food/features/shared/person_colours.dart';
import 'package:kung_food/ui/app_chip.dart';

/// A chip for each filter that is on and for an order that is not the usual
/// one. A tap takes it away.
class RecipeChips extends ConsumerWidget {
  const RecipeChips(this.kitchen, {super.key});

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownRecipesProvider(kitchen));
    if (shown == null) return const SizedBox.shrink();
    final filters = shown.filters;
    final people = ref.watch(recipePeopleProvider(kitchen));
    final cookbooks = ref.watch(keptCookbooksProvider(kitchen)).value;
    // What a tap takes away is taken from all that is chosen, which keeps what
    // is not in force now.
    final chosen = ref.watch(
      recipeChoicesProvider(kitchen).select((choice) => choice.filters),
    );
    AppChip buildChip(String label, RecipeFilters without) => AppChip(
      label: label,
      isRemovable: true,
      onTap: () async => ref
          .read(recipeChoicesProvider(kitchen).notifier)
          .changeFilters(without),
    );
    // The usual order is by name, and by best match for a search.
    final usual = shown.term.isEmpty ? RecipeOrder.nameAscending : null;

    final chips = [
      for (final id in filters.liked)
        buildChip(
          'Liked by ${people.singleWhere((person) => person.id == id).name}',
          chosen.toggleLiked(id),
        ),
      if (filters.maxMinutes case final minutes?)
        buildChip(
          '${describeMinutes(minutes)} or less',
          chosen.changeMaxMinutes(null),
        ),
      if (filters.isNeverCooked)
        buildChip('Never cooked', chosen.changeNeverCooked(false)),
      if (filters.cookbookId case final id?)
        buildChip(
          cookbooks?.where((cookbook) => cookbook.id == id).firstOrNull?.name ??
              'Cookbook',
          chosen.changeCookbook(null),
        ),
      for (final tag in filters.tags) buildChip(tag, chosen.toggleTag(tag)),
      if (shown.order != usual)
        AppChip(
          label: describeOrder(shown.order),
          isRemovable: true,
          onTap: () => ref
              .read(recipeChoicesProvider(kitchen).notifier)
              .chooseOrder(usual),
        ),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(spacing: 8, runSpacing: 4, children: chips),
    );
  }
}
