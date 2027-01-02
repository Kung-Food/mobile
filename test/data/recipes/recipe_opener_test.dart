import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/recipes/recipe_opener.dart';
import 'package:kung_food/domain/kitchen.dart';

import '../../support/fake_recipe.dart';
import '../../support/recipe_phone.dart';

const _path = '/api/households/flat/recipes';
const _photo = '$_path/soup/photo/1280.webp';
const _view = '$_path/soup/view';

void main() {
  late RecipePhone recipes;
  late Kitchen flat;
  late FakeRecipe soup;

  setUp(() async {
    recipes = RecipePhone();
    addTearDown(() => recipes.data.dispose());
    flat = await recipes.signIn();
    soup = FakeRecipe(
      'soup',
      photoVersion: 'v1',
      photoEdges: [320, 1280, 2000],
    );
    recipes.phone.home.recipes['flat'] = [soup];
    await recipes.sync(flat);
    recipes.phone.home.requests.clear();
  });

  RecipeOpener readOpener() => recipes.data.read(recipeOpenerProvider);

  Future<void> open([String id = 'soup']) => readOpener().openRecipe(flat, id);

  /// Reads the kept large photo as the text the fake server made it of.
  Future<String?> readLargePhoto([
    String id = 'soup',
    String version = 'v1',
  ]) async {
    final repository = await recipes.readRepository(flat);
    final bytes = await repository.watchLargePhoto(id, version).first;
    return bytes == null ? null : utf8.decode(bytes).substring(12);
  }

  List<String> listPhotoRequests() => [
    for (final request in recipes.phone.home.requests)
      if (request.path.contains('/photo/')) request.path,
  ];

  Future<void> signOut() => recipes.phone
      .readRepository(recipes.data)
      .signOut(flat.server, flat.accountId);

  test('opening records the view and keeps the first large photo of at least '
      '1280', () async {
    await open();

    expect(recipes.phone.home.viewed, ['soup']);
    expect(listPhotoRequests(), [_photo]);
    expect(await readLargePhoto(), 'v1 1280.webp');
  });

  test('with no size of 1280 the largest is taken', () async {
    soup.photoEdges = [320, 640];
    await recipes.sync(flat);

    await open();

    expect(await readLargePhoto(), 'v1 640.webp');
  });

  test('a photo that is kept is not asked for again', () async {
    await open();

    await open();

    expect(listPhotoRequests(), [_photo]);
    expect(recipes.phone.home.viewed, ['soup', 'soup']);
  });

  test('two opens at once fetch the photo once', () async {
    await Future.wait([open(), open()]);

    expect(listPhotoRequests(), [_photo]);
  });

  test('the photo does not wait for the view, nor the view for the '
      'photo', () async {
    for (final held in [_view, _photo]) {
      late Future<void> opening;
      final hold = await recipes.holdAt(held, () => opening = open());
      await pumpEventQueue();

      if (held == _view) {
        expect(await readLargePhoto(), isNotNull);
      } else {
        expect(recipes.phone.home.viewed, contains('soup'));
      }
      hold.complete();
      await opening;
      soup.photoVersion = 'v2';
      await recipes.sync(flat);
    }
  });

  for (final status in [401, 404, 500]) {
    test('a $status to both fails nothing and keeps no photo', () async {
      recipes.phone.home.intercept = (request) =>
          request.path == _view || request.path == _photo
          ? http.Response('', status)
          : null;

      await open();

      expect(await readLargePhoto(), isNull);
    });
  }

  test('what is no WebP, as the page of a Wi-Fi, is not kept', () async {
    recipes.phone.home.intercept = (request) =>
        request.path == _photo ? http.Response('<html>', 200) : null;

    await open();

    expect(await readLargePhoto(), isNull);
  });

  test('a kitchen that is not to be synced asks nothing', () async {
    recipes.phone.home.households = {'flat': ('Flat', true)};
    await recipes.phone.readRepository(recipes.data).refreshServers();
    recipes.phone.home.requests.clear();

    await open();

    expect(recipes.phone.home.requests, isEmpty);
  });

  test('a recipe with no photo records the view alone', () async {
    soup.photoVersion = null;
    await recipes.sync(flat);
    recipes.phone.home.requests.clear();

    await open();

    expect([for (final it in recipes.phone.home.requests) it.path], [_view]);
  });

  test('a changed photo takes the kept large one away', () async {
    await open();
    soup.photoVersion = 'v2';

    await recipes.sync(flat);

    expect(await readLargePhoto(), isNull);
  });

  test('a photo that a sync changes while it comes is not kept', () async {
    late Future<void> opening;
    final hold = await recipes.holdAt(_photo, () => opening = open());
    soup.photoVersion = 'v2';
    await recipes.sync(flat);
    hold.complete();
    await opening;

    expect(await readLargePhoto(), isNull);
    expect(await readLargePhoto('soup', 'v2'), isNull);
  });

  test('several who ask for one photo make one request', () async {
    late Future<void> opening;
    final hold = await recipes.holdAt(_photo, () => opening = open());
    final asked = [
      for (var at = 0; at < 3; at++) readOpener().copyLargePhoto(flat, 'soup'),
    ];
    hold.complete();
    await Future.wait([opening, ...asked]);

    expect(listPhotoRequests(), [_photo]);
  });

  test('a pull that joins the fetch of a photo that changed meanwhile asks '
      'for the new one', () async {
    late Future<void> opening;
    final hold = await recipes.holdAt(_photo, () => opening = open());
    soup.photoVersion = 'v2';
    await recipes.sync(flat);
    final pulled = readOpener().copyLargePhoto(flat, 'soup');
    hold.complete();
    await opening;
    await pulled;

    expect(await readLargePhoto('soup', 'v2'), 'v2 1280.webp');
  });

  test('a household suspended while the photo comes keeps none', () async {
    late Future<void> opening;
    final hold = await recipes.holdAt(_photo, () => opening = open());
    recipes.phone.home.households = {'flat': ('Flat', true)};
    await recipes.phone.readRepository(recipes.data).refreshServers();
    hold.complete();
    await opening;

    expect(await readLargePhoto(), isNull);
  });

  test('a database replaced while the photo comes gets nothing, and nothing '
      'fails', () async {
    late Future<void> opening;
    final hold = await recipes.holdAt(_photo, () => opening = open());
    final databases = recipes.data.read(kitchenDatabasesProvider);
    await databases.replaceDatabase(
      flat.server,
      flat.accountId,
      await databases.openDatabase(flat.server, flat.accountId),
    );
    hold.complete();
    await opening;

    expect(await readLargePhoto(), isNull);
  });

  group('a sign-out in the middle of opening writes nothing', () {
    for (final held in [_view, _photo]) {
      test('while $held is asked', () async {
        late Future<void> opening;
        final hold = await recipes.holdAt(held, () => opening = open());

        await signOut();
        hold.complete();
        await opening;

        expect(recipes.phone.databases.databases, isEmpty);
      });
    }

    test('whenever in the sign-out the recipe is opened', () async {
      for (var turns = 0; turns < 100; turns++) {
        final leaving = signOut();
        for (var turn = 0; turn < turns; turn++) {
          await null;
        }
        await Future.wait([leaving, open()]);

        expect(recipes.phone.databases.databases, isEmpty, reason: '$turns');
        flat = await recipes.signIn();
        await recipes.sync(flat);
      }
    });

    test('whenever in the opening the sign-out comes', () async {
      for (var turns = 0; turns < 100; turns++) {
        final opening = open();
        for (var turn = 0; turn < turns; turn++) {
          await null;
        }
        await Future.wait([signOut(), opening]);

        expect(recipes.phone.databases.databases, isEmpty, reason: '$turns');
        flat = await recipes.signIn();
        await recipes.sync(flat);
      }
    });
  });

  test('the 100 large photos opened last are kept', () async {
    recipes.phone.home.recipes['flat'] = [
      for (var at = 0; at < 102; at++) FakeRecipe('$at', photoVersion: 'v1'),
    ];
    await recipes.sync(flat);
    Future<void> openLater(int at) async {
      recipes.phone.clock.advance(const Duration(seconds: 2));
      await open('$at');
    }

    for (var at = 0; at < 100; at++) {
      await openLater(at);
    }
    await openLater(0);
    await openLater(100);

    expect(await readLargePhoto('0'), isNotNull);
    expect(await readLargePhoto('1'), isNull);
    for (var at = 2; at <= 100; at++) {
      expect(await readLargePhoto('$at'), isNotNull, reason: '$at');
    }

    recipes.phone.clock.advance(const Duration(days: -1));
    await open('101');

    expect(await readLargePhoto('101'), isNotNull);
  });
}
