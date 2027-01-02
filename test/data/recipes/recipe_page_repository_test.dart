import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/kept_recipe.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/scale_choice.dart';
import 'package:kung_food/kitchen/rational.dart';

import '../../support/fake_recipe.dart';
import '../../support/recipe_phone.dart';

void main() {
  late RecipePhone recipes;
  late Kitchen flat;
  late RecipeRepository repository;
  late FakeRecipe soup;

  setUp(() async {
    recipes = RecipePhone();
    addTearDown(() => recipes.data.dispose());
    flat = await recipes.signIn();
    soup = FakeRecipe('soup', title: 'Soup', cookbookIds: ['w', 'a']);
    recipes.phone.home.recipes['flat'] = [soup, FakeRecipe('stew')];
    await recipes.sync(flat);
    repository = await recipes.readRepository(flat);
  });

  Future<ScaleChoice> readChoice(String id) => repository.watchChoice(id).first;

  void writeSql(String sql) {
    for (final database in recipes.phone.databases.databases.values) {
      database.execute(sql);
    }
  }

  test('a recipe that is watched follows the copy, and is decoded only when '
      'its stamp changes', () async {
    final seen = <KeptRecipe>[];
    final watching = repository.watchRecipe('soup').listen(seen.add);
    addTearDown(watching.cancel);
    await pumpEventQueue();

    recipes.phone.home.recipes['flat']![1].title = 'Changed';
    await recipes.sync(flat);
    await pumpEventQueue();
    expect(seen, hasLength(1));

    soup.title = 'Better soup';
    await recipes.sync(flat);
    await pumpEventQueue();
    recipes.phone.home.recipes['flat']!.remove(soup);
    await recipes.sync(flat);
    await pumpEventQueue();

    expect(
      [
        for (final kept in seen)
          switch (kept) {
            RecipeKept(:final recipe) => recipe.title,
            RecipeUnreadable() => 'unreadable',
            RecipeNotKept() => 'not kept',
          },
      ],
      ['Soup', 'Better soup', 'not kept'],
    );
  });

  test(
    'a recipe this app cannot read keeps its title when it has one',
    () async {
      writeSql("UPDATE recipe_copies SET recipe = '{}' WHERE id = 'soup'");
      writeSql(
        "UPDATE recipe_copies SET recipe = '[]', listing = '[]' "
        "WHERE id = 'stew'",
      );

      final unread = await repository.watchRecipe('soup').first;
      final nameless = await repository.watchRecipe('stew').first;

      expect((unread as RecipeUnreadable).title, 'Soup');
      expect((nameless as RecipeUnreadable).title, isNull);
      expect(await repository.watchRecipe('none').first, isA<RecipeNotKept>());
    },
  );

  test(
    'the cookbooks of a recipe are named in the order of the server',
    () async {
      recipes.phone.home.cookbooks['flat'] = [
        ('a', 'Autumn'),
        ('x', 'Other'),
        ('w', 'Winter'),
      ];
      await recipes.sync(flat);

      expect(await repository.watchCookbookNames('soup').first, [
        'Autumn',
        'Winter',
      ]);
      expect(await repository.watchCookbookNames('stew').first, isEmpty);
    },
  );

  group('the choice for a recipe', () {
    final half = Rational.fromInts(1, 2);
    final usual = ScaleChoice(Rational.one, AmountView.us);

    test(
      'is 1 in US units until one is made, and stays after a restart',
      () async {
        expect(await readChoice('soup'), usual);

        await repository.keepChoice('soup', scale: half);
        await repository.keepChoice('soup', view: AmountView.metric);
        recipes.restart();
        repository = await recipes.readRepository(flat);

        expect(await readChoice('soup'), ScaleChoice(half, AmountView.metric));
      },
    );

    test('of units is where a recipe with none starts, at 1', () async {
      await repository.keepOrder(RecipeOrder.newest);

      await repository.keepChoice('soup', view: AmountView.grams);

      expect(
        await readChoice('stew'),
        ScaleChoice(Rational.one, AmountView.grams),
      );
      expect(await repository.watchOrder().first, RecipeOrder.newest);
      await repository.keepOrder(RecipeOrder.quickest);
      expect((await readChoice('stew')).view, AmountView.grams);
    });

    test('of a scale alone keeps the units it was shown in', () async {
      await repository.keepChoice('soup', scale: half);

      await repository.keepChoice('stew', view: AmountView.metric);

      expect(await readChoice('soup'), ScaleChoice(half, AmountView.us));
    });

    test('is still there after the recipe is copied again', () async {
      await repository.keepChoice('soup', scale: half);
      soup.title = 'Better soup';

      await recipes.sync(flat);

      expect((await readChoice('soup')).scale, half);
    });

    test(
      'goes with its recipe, and none is kept for one that is gone',
      () async {
        await repository.keepChoice('soup', scale: half);
        final seen = <Rational>[];
        final watching = repository
            .watchChoice('soup')
            .listen((choice) => seen.add(choice.scale));
        addTearDown(watching.cancel);
        await pumpEventQueue();
        recipes.phone.home.recipes['flat']!.remove(soup);

        await recipes.sync(flat);
        await repository.keepChoice('soup', scale: half);
        await pumpEventQueue();

        expect((seen.first, seen.last), (half, Rational.one));
      },
    );

    test('of a scale that does not read, or is not above zero, is 1', () async {
      await repository.keepChoice('soup', view: AmountView.ounces);
      for (final scale in ['0', '-1', '1/0', 'twice']) {
        writeSql("UPDATE recipe_choices SET scale = '$scale'");

        expect(
          await readChoice('soup'),
          ScaleChoice(Rational.one, AmountView.ounces),
          reason: scale,
        );
      }
    });

    test('goes with a household the account has left', () async {
      await repository.keepChoice('soup', scale: half, view: AmountView.grams);
      recipes.phone.home.households = {'other': ('Other', false)};

      await recipes.phone.readRepository(recipes.data).refreshServers();

      expect(await readChoice('soup'), usual);
    });

    test('is dropped after a sign-out', () async {
      await recipes.phone
          .readRepository(recipes.data)
          .signOut(flat.server, flat.accountId);

      await repository.keepChoice('soup', scale: half);

      expect(recipes.phone.databases.databases, isEmpty);
    });
  });
}
