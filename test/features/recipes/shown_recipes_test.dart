import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/cookbook_entry.dart';
import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/features/recipes/kept_recipes.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:kung_food/features/recipes/shown_recipes.dart';

import '../../support/fake_recipe.dart';
import '../../support/recipe_phone.dart';

void main() {
  test(
    'cookbooks not read yet do not take a chosen cookbook out of force',
    () async {
      final recipes = RecipePhone();
      final flat = await recipes.signIn();
      recipes.phone.home.recipes['flat'] = [
        FakeRecipe('in', cookbookIds: ['winter']),
        FakeRecipe('out'),
      ];
      await recipes.sync(flat);
      final unread = StreamController<List<CookbookEntry>>();
      final data = ProviderContainer(
        overrides: [
          ...recipes.phone.overrides,
          keptCookbooksProvider(flat).overrideWith((ref) => unread.stream),
        ],
      );
      addTearDown(data.dispose);
      final shown = data.listen(shownRecipesProvider(flat), (_, _) {});
      data.listen(recipeChoicesProvider(flat), (_, _) {});
      data
          .read(recipeChoicesProvider(flat).notifier)
          .changeFilters(const RecipeFilters(cookbookId: 'winter'));

      while (shown.read() == null) {
        await pumpEventQueue();
      }

      expect(shown.read()!.rows.map((recipe) => recipe.id), ['in']);
    },
  );
}
