import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/recipe_order.dart';

import '../../support/fake_recipe.dart';
import '../../support/recipe_phone.dart';

void main() {
  late RecipePhone recipes;
  late Kitchen flat;
  late RecipeRepository repository;

  setUp(() async {
    recipes = RecipePhone();
    addTearDown(() => recipes.data.dispose());
    flat = await recipes.signIn();
    recipes.phone.home.recipes['flat'] = [
      FakeRecipe('step', title: 'Bake', steps: ['Add the tomato.']),
      FakeRecipe('note', title: 'Alpha', notes: ['Good with tomatoes']),
      FakeRecipe('line', title: 'Soup', ingredients: ['400 g tomatoes']),
      FakeRecipe('tag', title: 'Salad', tags: ['Tomato']),
      FakeRecipe('title', title: 'Tomato tart'),
      FakeRecipe('spread', title: 'Lemon cake', ingredients: ['1 chicken egg']),
      FakeRecipe('brulee', title: 'Crème brûlée'),
      FakeRecipe(
        'both',
        title: 'Roast',
        ingredients: ['1 chicken'],
        steps: ['Rub the chicken with lemon.'],
      ),
    ];
    await recipes.phone.readRepository(recipes.data).refreshServers();
    await recipes.sync(flat);
    repository = await recipes.readRepository(flat);
  });

  Future<List<String>> search(String typed) async => [
    for (final hit in await repository.watchSearch(typed).first) hit.recipeId,
  ];

  test('a word is found in the name, a tag, an ingredient, a note and a step, '
      'the name first, and a row says what found it', () async {
    final hits = await repository.watchSearch('tomatoes').first;

    expect(
      [for (final hit in hits) (hit.recipeId, hit.match?.kind)],
      [
        ('title', MatchKind.title),
        ('tag', MatchKind.tag),
        ('line', MatchKind.ingredient),
        ('note', MatchKind.note),
        ('step', MatchKind.step),
      ],
    );
    expect(hits[2].match?.text, '400 g tomatoes');
  });

  test('every word must be found, wherever each is, after those with both in '
      'one line', () async {
    final hits = await repository.watchSearch('lemon chicken').first;

    expect(
      [for (final hit in hits) (hit.recipeId, hit.match?.text)],
      [('both', 'Rub the chicken with lemon.'), ('spread', null)],
    );
  });

  test(
    'case and accents do not matter, and a part of a word is found',
    () async {
      expect(await search('CREME BRULEE'), ['brulee']);
      expect(await search('brûl'), ['brulee']);
      expect(await search('mato tart'), ['title']);
      expect(await search('%'), isEmpty);
      expect(await search('turnip'), isEmpty);
    },
  );

  test('what a search found follows the copy', () async {
    final found = <int>[];
    final watching = repository
        .watchSearch('tomato')
        .listen((hits) => found.add(hits.length));
    addTearDown(watching.cancel);
    await pumpEventQueue();
    recipes.phone.home.recipes['flat']!.removeWhere(
      (recipe) => recipe.id != 'tag',
    );

    await recipes.sync(flat);
    await pumpEventQueue();

    expect((found.first, found.last), (5, 1));
  });

  test(
    'the order chosen is still the order after the app is started again',
    () async {
      expect(await repository.watchOrder().first, RecipeOrder.nameAscending);

      await repository.keepOrder(RecipeOrder.quickest);
      recipes.restart();

      final again = await recipes.readRepository(flat);
      expect(await again.watchOrder().first, RecipeOrder.quickest);
    },
  );

  test('the usual order can be chosen again after another', () async {
    await repository.keepOrder(RecipeOrder.quickest);

    await repository.keepOrder(RecipeOrder.nameAscending);

    expect(await repository.watchOrder().first, RecipeOrder.nameAscending);
  });

  test('a recipe of the list has what its item says', () async {
    recipes.phone.home.recipes['flat'] = [
      FakeRecipe(
        'full',
        tags: ['Dinner'],
        totalMinutes: 25,
        lastCookedOn: '2026-12-31',
        photoVersion: 'v1',
        cookbookIds: ['winter'],
      ),
    ];
    recipes.phone.home.cookbooks['flat'] = [('winter', 'Winter')];
    await recipes.sync(flat);

    final entry = (await recipes.readRecipes(flat)).values.single;

    expect(
      (
        entry.tags.single,
        entry.totalMinutes,
        entry.lastCookedOn,
        entry.photoVersion,
        entry.cookbookIds.single,
      ),
      ('Dinner', 25, DateTime.utc(2026, 12, 31), 'v1', 'winter'),
    );
    final cookbook = (await repository.watchCookbooks().first).single;
    expect((cookbook.id, cookbook.name), ('winter', 'Winter'));
  });

  test('an open list shows the new name of a changed recipe', () async {
    final titles = <String>[];
    final watching = repository.watchCopy().listen(
      (copy) => titles.add(
        copy.recipes.singleWhere((entry) => entry.id == 'tag').title,
      ),
    );
    addTearDown(watching.cancel);
    await pumpEventQueue();
    recipes.phone.home.recipes['flat']!
            .singleWhere((recipe) => recipe.id == 'tag')
            .title =
        'Slaw';

    await recipes.sync(flat);
    await pumpEventQueue();

    expect((titles.first, titles.last), ('Salad', 'Slaw'));
  });

  test(
    'the photo of a version is read until it is there, and then no more',
    () {
      recipes.phone.home.recipes['flat'] = [
        FakeRecipe('a', photoVersion: 'v1'),
      ];
      return expectLater(
        recipes
            .sync(flat)
            .then((_) => repository.watchPhoto('a', 'v1'))
            .asStream()
            .asyncExpand((photos) => photos),
        emitsInOrder([isNotNull, emitsDone]),
      );
    },
  );

  test('a kept item that cannot be read is left out alone', () async {
    recipes.phone.home.cookbooks['flat'] = [('a', 'Autumn'), ('w', 'Winter')];
    await recipes.sync(flat);
    for (final database in recipes.phone.databases.databases.values) {
      database.execute(
        "UPDATE recipe_copies SET listing = '{}' WHERE id = 'tag'",
      );
      database.execute(
        "UPDATE cookbook_copies SET listing = '[1]' WHERE id = 'a'",
      );
    }
    recipes.restart();

    final again = await recipes.readRepository(flat);

    expect((await again.watchCopy().first).recipes, hasLength(7));
    expect((await again.watchCookbooks().first).single.name, 'Winter');
  });

  test('cookbooks come in the order of the server, and cookbooks and progress '
      'are of their own household', () async {
    recipes.phone.home.households = {
      'flat': ('Flat', false),
      'cabin': ('Cabin', false),
    };
    await recipes.phone.readRepository(recipes.data).refreshServers();
    recipes.phone.home.cookbooks['flat'] = [('z', 'Winter'), ('a', 'Autumn')];
    recipes.phone.home.cookbooks['cabin'] = [('c', 'Cabin food')];
    recipes.phone.home.recipes['cabin'] = [FakeRecipe('stew')];
    final cabin = Kitchen(
      server: flat.server,
      accountId: flat.accountId,
      householdId: 'cabin',
    );
    await recipes.sync(flat);
    await recipes.sync(cabin);

    expect(
      [for (final book in await repository.watchCookbooks().first) book.name],
      ['Winter', 'Autumn'],
    );
    final progress = await repository.watchCopy().first;
    expect((progress.kept, progress.total), (8, 8));
    final other = await recipes.readRepository(cabin);
    expect((await other.watchCopy().first).kept, 1);
  });
}
