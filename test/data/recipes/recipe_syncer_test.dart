import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/database/device_database_files.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/domain/sync_status.dart';
import 'package:sqlite3/common.dart';

import '../../support/damaged_database_files.dart';
import '../../support/fake_recipe.dart';
import '../../support/recipe_phone.dart';

void main() {
  late RecipePhone recipes;
  late Kitchen flat;

  setUp(() async {
    recipes = RecipePhone();
    addTearDown(() => recipes.data.dispose());
    flat = await recipes.signIn();
  });

  Kitchen buildHomeKitchen(String household) => Kitchen(
    server: flat.server,
    accountId: flat.accountId,
    householdId: household,
  );

  Future<void> refresh() =>
      recipes.phone.readRepository(recipes.data).refreshServers();

  Future<void> open(Kitchen kitchen) =>
      recipes.phone.readRepository(recipes.data).openKitchen(kitchen);

  /// Lists the households whose stamps were asked, in order.
  List<String> listSynced() => [
    for (final request in recipes.phone.home.requests)
      if (request.path.endsWith('/recipes/stamps')) request.url.pathSegments[2],
  ];

  Future<void> addHouseholds() async {
    recipes.phone.home.households = {
      'a': ('A', false),
      'b': ('B', false),
      'c': ('C', false),
      'shut': ('Shut', true),
    };
    await refresh();
  }

  test(
    'two kitchens on two servers keep their own recipes with no signal',
    () async {
      final cabinServer = recipes.phone.network.findServer('cabin.example.com')
        ..households = {'shed': ('Shed', false)};
      cabinServer.recipes['shed'] = [FakeRecipe('stew', title: 'Stew')];
      recipes.phone.home.recipes['flat'] = [FakeRecipe('soup', title: 'Soup')];
      final shed = await recipes.signIn('cabin.example.com');

      await recipes.readSyncer().syncAll();
      recipes.phone.home.isUnreachable = true;
      cabinServer.isUnreachable = true;
      recipes.restart();

      expect((await recipes.readRecipes(flat)).keys, ['soup']);
      expect((await recipes.readRecipes(shed)).keys, ['stew']);
    },
  );

  test('every kitchen is synced one after another, the open one first, and one '
      'opened meanwhile next', () async {
    await addHouseholds();
    await open(buildHomeKitchen('b'));
    recipes.phone.home.requests.clear();
    late Future<void> syncing;
    final hold = await recipes.holdAt(
      '/api/households/b/recipes/stamps',
      () => syncing = recipes.readSyncer().syncAll(),
    );
    expect(listSynced(), ['b']);

    await open(buildHomeKitchen('c'));
    unawaited(recipes.readSyncer().syncAll());
    hold.complete();
    await syncing;

    expect(listSynced(), ['b', 'c', 'a']);
  });

  test('a second request joins the sync that runs', () async {
    late Future<SyncOutcome> first;
    final hold = await recipes.holdAt(
      '/api/households/flat/recipes/stamps',
      () => first = recipes.sync(flat),
    );
    final second = recipes.sync(flat);
    hold.complete();

    expect(await second, same(await first));
    expect(listSynced(), ['flat']);
  });

  test(
    'a kitchen synced within the last minute is left, unless a person asks',
    () async {
      final syncer = recipes.readSyncer();
      await syncer.syncAll();
      await syncer.syncAll();
      expect(listSynced(), hasLength(1));

      await recipes.sync(flat);
      expect(listSynced(), hasLength(2));

      recipes.phone.clock.advance(const Duration(seconds: 61));
      await syncer.syncAll();
      expect(listSynced(), hasLength(3));

      recipes.phone.clock.advance(const Duration(days: -1));
      await syncer.syncAll();
      expect(listSynced(), hasLength(4));
    },
  );

  test(
    'asked for all again while it runs, it goes through them once more',
    () async {
      recipes.phone.home.intercept = (request) =>
          request.path.endsWith('/recipes/stamps')
          ? http.Response('', 500)
          : null;
      late Future<void> syncing;
      final hold = await recipes.holdAt(
        '/api/households/flat/recipes/stamps',
        () => syncing = recipes.readSyncer().syncAll(),
      );
      recipes.phone.home.intercept = null;
      final again = recipes.readSyncer().syncAll();
      hold.complete();
      await Future.wait([syncing, again]);

      expect(listSynced(), ['flat', 'flat']);
    },
  );

  test('one pulled while it is looked at is synced all the same', () async {
    await recipes.sync(flat);
    // The pull comes at every moment of the look, one after another.
    for (var turns = 0; turns < 60; turns++) {
      final background = recipes.readSyncer().syncAll();
      for (var turn = 0; turn < turns; turn++) {
        await null;
      }

      expect(await recipes.sync(flat), isA<SyncCompleted>(), reason: '$turns');
      await background;
    }
  });

  test('a sync that cannot keep what came says so, and throws', () async {
    await recipes.sync(flat);
    recipes.fillPhone('flat');
    recipes.addRecipes(1);

    await expectLater(recipes.sync(flat), throwsA(anything));

    final status = await recipes.readSyncer().watchStatus(flat).first;
    expect(status.isRunning, isFalse);
    expect(status.last, isA<SyncNotKept>());
  });

  test('a kitchen whose sync throws does not stop the others', () async {
    await addHouseholds();
    await open(buildHomeKitchen('a'));
    await recipes.readRecipes(buildHomeKitchen('a'));
    recipes.fillPhone('a');
    for (final household in ['a', 'b', 'c']) {
      recipes.phone.home.recipes[household] = [FakeRecipe(household)];
    }
    recipes.phone.home.requests.clear();

    await expectLater(recipes.readSyncer().syncAll(), throwsA(anything));

    expect(listSynced(), ['a', 'b', 'c']);
    expect(await recipes.readRecipes(buildHomeKitchen('c')), hasLength(1));
  });

  test(
    'how the last sync failed stays when a later one was not needed',
    () async {
      recipes.phone.home.intercept = (request) =>
          request.path.endsWith('/recipes/stamps')
          ? http.Response('', 500)
          : null;
      await recipes.sync(flat);
      recipes.phone.home.intercept = null;
      late Future<SyncOutcome> syncing;
      final hold = await recipes.holdAt(
        '/api/households/flat/recipes/stamps',
        () => syncing = recipes.sync(flat),
      );
      recipes.phone.home.households = {'flat': ('Flat', true)};
      await refresh();
      hold.complete();

      expect(await syncing, isA<SyncNotNeeded>());
      final status = await recipes.readSyncer().watchStatus(flat).first;
      expect(status.last, isA<SyncRefused>());
    },
  );

  for (final (why, change) in <(String, void Function(RecipePhone))>[
    ('is signed out', (recipes) => recipes.phone.home.endSignIns()),
    (
      'needs a newer app',
      (recipes) => recipes.phone.home
        ..apiLevel = 3
        ..oldestAppLevel = 3,
    ),
    (
      'is suspended',
      (recipes) => recipes.phone.home.households = {'flat': ('Flat', true)},
    ),
  ]) {
    test('a kitchen that $why is not synced', () async {
      change(recipes);
      await refresh();

      expect(await recipes.sync(flat), isA<SyncNotNeeded>());
      expect(listSynced(), isEmpty);
    });
  }

  test('what a sync does is told while it runs, and how it ended', () async {
    final statuses = <SyncStatus>[];
    final watching = recipes
        .readSyncer()
        .watchStatus(flat)
        .listen(statuses.add);
    addTearDown(watching.cancel);
    recipes.phone.home.isUnreachable = true;

    await recipes.sync(flat);
    await pumpEventQueue();

    expect(
      [for (final status in statuses) status.isRunning],
      [false, true, false],
    );
    expect(statuses.last.last, isA<SyncNotReached>());
  });
  Future<void> syncAsTheAppDoes() async {
    await recipes.readSyncer().syncAll();
    await recipes.readSyncer().fetchPhotos();
  }

  test('a pull while a photo is awaited gives what was added meanwhile, and '
      'ends before the photo', () async {
    recipes.addRecipes(1, hasPhoto: true);
    late Future<SyncOutcome> first;
    final hold = await recipes.holdAt(
      '/api/households/flat/recipes/0/photo/320.webp',
      () => first = recipes.sync(flat),
    );
    recipes.addRecipes(2, hasPhoto: true);

    final outcome = await recipes
        .readSyncer()
        .syncKitchen(flat)
        .timeout(const Duration(seconds: 2));

    expect(outcome, isA<SyncCompleted>());
    expect(await recipes.readRecipes(flat), hasLength(2));
    hold.complete();
    await first;
  });

  test('a kitchen opened while photos of another are awaited gets its recipes, '
      'and its photos come before the rest', () async {
    recipes.phone.home.households = {
      'flat': ('Flat', false),
      'cabin': ('Cabin', false),
    };
    await refresh();
    recipes.addRecipes(20, hasPhoto: true);
    final holds = <Completer<void>>[];
    for (var at = 0; at < 20; at++) {
      final hold = Completer<void>();
      recipes
              .phone
              .home
              .holds['/api/households/flat/recipes/$at/photo/320.webp'] =
          hold;
      holds.add(hold);
    }
    List<String> listPhotos() => [
      for (final request in recipes.phone.home.requests)
        if (request.path.contains('/photo/')) request.url.pathSegments[2],
    ];
    final first = syncAsTheAppDoes();
    while (listPhotos().length < 4) {
      await pumpEventQueue();
    }
    recipes.phone.home.recipes['cabin'] = [
      FakeRecipe('stew', photoVersion: 'v1'),
    ];
    await open(buildHomeKitchen('cabin'));
    recipes.phone.clock.advance(const Duration(minutes: 2));

    final opened = recipes.readSyncer().syncAll();
    await opened.timeout(const Duration(seconds: 2));
    expect(await recipes.readRecipes(buildHomeKitchen('cabin')), hasLength(1));
    final photos = recipes.readSyncer().fetchPhotos();
    for (final hold in holds) {
      hold.complete();
    }
    await Future.wait([first, photos]);

    expect(listPhotos(), hasLength(21));
    expect(listPhotos().indexOf('cabin'), 4);
  });

  test('a sync that joined one which was not needed runs its own', () async {
    recipes.addRecipes(1);
    late Future<void> syncing;
    final hold = await recipes.holdAt(
      '/api/households/flat/recipes/stamps',
      () => syncing = recipes.readSyncer().syncAll(),
    );
    await recipes.phone
        .readRepository(recipes.data)
        .signOut(flat.server, flat.accountId);
    flat = await recipes.signIn();

    final joined = recipes.readSyncer().syncKitchen(flat, isAsked: false);
    hold.complete();

    expect(await joined, isA<SyncCompleted>());
    expect(await recipes.readRecipes(flat), hasLength(1));
    await syncing;
  });

  group('a database damaged past its first pages', () {
    late Directory folder;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('damaged');
      addTearDown(() => folder.delete(recursive: true));
      recipes.phone.databaseFiles = DeviceDatabaseFiles(
        () async => folder.path,
      );
      recipes.restart();
    });

    Future<void> damageDatabase() async {
      final database = await recipes.data
          .read(kitchenDatabasesProvider)
          .openDatabase(flat.server, flat.accountId);
      await database.close();
      recipes.restart();
      final name = KitchenDatabases.buildFileName(flat.server, flat.accountId);
      final file = File('${folder.path}/$name');
      final bytes = file.readAsBytesSync();
      bytes.fillRange(2 * 4096, bytes.length, 0x5a);
      file.writeAsBytesSync(bytes);
    }

    /// Overwrites the one page that holds the chosen orders, which no sync
    /// reads.
    Future<void> damageChosenOrders() async {
      final database = await recipes.data
          .read(kitchenDatabasesProvider)
          .openDatabase(flat.server, flat.accountId);
      final root = await database
          .customSelect(
            "SELECT rootpage FROM sqlite_master WHERE name = 'list_choices'",
          )
          .map((row) => row.read<int>('rootpage'))
          .getSingle();
      await database.close();
      recipes.restart();
      final name = KitchenDatabases.buildFileName(flat.server, flat.accountId);
      final file = File('${folder.path}/$name');
      final bytes = file.readAsBytesSync();
      bytes.fillRange((root - 1) * 4096, root * 4096, 0x5a);
      file.writeAsBytesSync(bytes);
    }

    Future<RecipeOrder> readOrder() async =>
        (await recipes.readRepository(flat)).watchOrder().first;

    test('in a table no sync reads is replaced by a repair', () async {
      recipes.addRecipes(3);
      await recipes.sync(flat);
      await (await recipes.readRepository(flat)).keepOrder(RecipeOrder.newest);
      await damageChosenOrders();
      await expectLater(readOrder(), throwsA(anything));

      expect(
        await recipes.readSyncer().repairKitchen(flat),
        isA<SyncCompleted>(),
      );

      expect(await readOrder(), RecipeOrder.nameAscending);
      expect(await recipes.readRecipes(flat), hasLength(3));
    });

    test('is left as it is by a repair with no signal', () async {
      recipes.addRecipes(3);
      await recipes.sync(flat);
      await (await recipes.readRepository(flat)).keepOrder(RecipeOrder.newest);
      await damageChosenOrders();
      recipes.phone.home.isUnreachable = true;

      expect(
        await recipes.readSyncer().repairKitchen(flat),
        isA<SyncNotReached>(),
      );

      expect(await recipes.readRecipes(flat), hasLength(3));
    });

    test('is deleted by a sync, which fills the new one, and whoever had the '
        'old one has the new', () async {
      recipes.addRecipes(100);
      await recipes.sync(flat);
      await damageDatabase();
      final watching = recipes.data.listen(
        recipeRepositoryProvider(flat),
        (_, _) {},
      );
      addTearDown(watching.close);
      await recipes.readRepository(flat);

      expect(await recipes.sync(flat), isA<SyncCompleted>());
      await pumpEventQueue();

      expect(await recipes.readRecipes(flat), hasLength(100));
    });
  });
  test('damage that comes back after the replacement is thrown', () async {
    final files = DamagedDatabaseFiles();
    recipes.phone.databaseFiles = files;
    recipes.restart();

    await expectLater(
      recipes.readSyncer().syncKitchen(flat),
      throwsA(isA<SqliteException>()),
    );

    expect(files.opened, 2);
  });

  test('photos that cannot be kept for one kitchen do not stop those of the '
      'next', () async {
    recipes.phone.home.households = {'a': ('A', false), 'b': ('B', false)};
    await refresh();
    await open(buildHomeKitchen('a'));
    for (final household in ['a', 'b']) {
      recipes.phone.home.recipes[household] = [
        FakeRecipe(household, photoVersion: 'v1'),
      ];
    }
    await recipes.readSyncer().syncAll();
    for (final database in recipes.phone.databases.databases.values) {
      database.execute(
        'CREATE TRIGGER full BEFORE INSERT ON recipe_photos '
        "WHEN NEW.household = 'a' "
        "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
      );
    }

    await expectLater(recipes.readSyncer().fetchPhotos(), throwsA(anything));

    final kept = await recipes.readRepository(buildHomeKitchen('b'));
    expect(await kept.watchPhoto('b', 'v1').first, isNotNull);
  });

  test('a kitchen opened while the first copy of another runs gets its recipes '
      'before that goes on', () async {
    recipes.phone.home.households = {
      'flat': ('Flat', false),
      'cabin': ('Cabin', false),
    };
    await refresh();
    recipes.addRecipes(1);
    recipes.phone.home.recipes['cabin'] = [FakeRecipe('stew')];
    await open(buildHomeKitchen('flat'));
    late Future<void> syncing;
    final hold = await recipes.holdAt(
      '/api/households/flat/recipes/copies',
      () => syncing = recipes.readSyncer().syncAll(),
    );

    await open(buildHomeKitchen('cabin'));
    var isOver = false;
    final both = recipes.readSyncer().syncAll().whenComplete(
      () => isOver = true,
    );
    final cabin = await recipes.readRepository(buildHomeKitchen('cabin'));
    await cabin
        .watchCopy()
        .firstWhere((copy) => copy.kept == 1)
        .timeout(const Duration(seconds: 2));

    expect(await recipes.readRecipes(flat), isEmpty);
    expect(isOver, isFalse);
    hold.complete();
    await Future.wait([syncing, both]);
  });
}
