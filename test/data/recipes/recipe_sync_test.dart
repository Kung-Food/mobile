import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/domain/kept_copy.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/domain/sign_out_outcome.dart';
import 'package:kung_food/domain/sync_outcome.dart';

import '../../support/fake_recipe.dart';
import '../../support/fake_server.dart';
import '../../support/recipe_phone.dart';

void main() {
  late RecipePhone recipes;
  late Kitchen flat;
  const path = '/api/households/flat';

  setUp(() async {
    recipes = RecipePhone();
    addTearDown(() => recipes.data.dispose());
    flat = await recipes.signIn();
  });

  FakeServer findHome() => recipes.phone.home;

  Future<KitchenDatabase> openDatabase() => recipes.data
      .read(kitchenDatabasesProvider)
      .openDatabase(flat.server, flat.accountId);

  Future<KeptCopy> readProgress() async =>
      (await recipes.readRepository(flat)).watchCopy().first;

  Future<List<int>?> readPhoto(String id, String version) async =>
      (await recipes.readRepository(flat)).watchPhoto(id, version).first;

  int countPhotoRequests() => findHome().requests
      .where((request) => request.path.contains('/photo/'))
      .length;

  Future<int> countKeptPhotos() async {
    final database = await openDatabase();
    return (await database.select(database.recipePhotos).get()).length;
  }

  test('every recipe comes, the newest saved first, and the list fills while '
      'they come', () async {
    recipes.addRecipes(120);
    final repository = await recipes.readRepository(flat);
    final sizes = <int>[];
    final watching = repository.watchCopy().listen(
      (copy) => sizes.add(copy.kept),
    );
    addTearDown(watching.cancel);

    expect(await recipes.sync(flat), isA<SyncCompleted>());
    await pumpEventQueue();

    expect(recipes.listCopiedIds().map((ids) => ids.length), [
      25,
      25,
      25,
      25,
      20,
    ]);
    expect(recipes.listCopiedIds().first.first, '0');
    expect(sizes, containsAllInOrder([25, 50, 75, 100, 120]));
    final progress = await readProgress();
    expect((progress.kept, progress.total, progress.isWhole), (120, 120, true));
  });

  test(
    'a copy is the JSON of the server, also what this app does not know',
    () async {
      recipes.addRecipes(1);
      await recipes.sync(flat);

      final row = await (await openDatabase())
          .select((await openDatabase()).recipeCopies)
          .getSingle();

      expect(jsonDecode(row.listing), containsPair('addedLater', isNotNull));
      expect(jsonDecode(row.recipe), containsPair('addedLater', isNotNull));
    },
  );

  test('only a changed recipe is fetched again, and a deleted one goes with '
      'its photo', () async {
    recipes.addRecipes(3, hasPhoto: true);
    await recipes.sync(flat);
    expect(
      await readPhoto('1', 'v1'),
      FakeServer.buildPhotoBytes('v1 320.webp'),
    );
    findHome().requests.clear();
    findHome().recipes['flat']![0].title = 'Changed';
    findHome().recipes['flat']!.removeAt(1);

    await recipes.sync(flat);

    expect(recipes.listCopiedIds(), [
      ['0'],
    ]);
    final kept = await recipes.readRecipes(flat);
    expect(kept.keys, unorderedEquals(['0', '2']));
    expect(kept['0']!.title, 'Changed');
    expect(await readPhoto('1', 'v1'), isNull);
    expect(await readPhoto('0', 'v1'), isNotNull);
    expect(findHome().listRequests('$path/recipes/0/photo/320.webp'), isEmpty);
  });

  test('a replaced photo is fetched and the old one goes', () async {
    recipes.addRecipes(1, hasPhoto: true);
    await recipes.sync(flat);
    findHome().recipes['flat']!.single.photoVersion = 'v2';

    await recipes.sync(flat);

    expect(await readPhoto('0', 'v1'), isNull);
    expect(
      await readPhoto('0', 'v2'),
      FakeServer.buildPhotoBytes('v2 320.webp'),
    );
    final request = findHome()
        .listRequests('$path/recipes/0/photo/320.webp')
        .last;
    expect(request.url.queryParameters['v'], 'v2');
  });

  test(
    'a refused photo, or what is no image, is left for the next sync',
    () async {
      recipes.addRecipes(2, hasPhoto: true);
      findHome().intercept = (request) => switch (request.path) {
        '$path/recipes/0/photo/320.webp' => http.Response('', 404),
        '$path/recipes/1/photo/320.webp' => http.Response('<html>', 200),
        _ => null,
      };

      expect(await recipes.sync(flat), isA<SyncCompleted>());
      expect(await readPhoto('0', 'v1'), isNull);
      expect(await readPhoto('1', 'v1'), isNull);

      findHome().intercept = null;
      await recipes.sync(flat);
      expect(await readPhoto('0', 'v1'), isNotNull);
      expect(await readPhoto('1', 'v1'), isNotNull);
    },
  );

  test('a photo that is not reached stops more being asked, also when one '
      'asked beside it is answered', () async {
    recipes.addRecipes(20, hasPhoto: true);
    findHome().intercept = (request) =>
        request.path == '$path/recipes/0/photo/320.webp'
        ? throw http.ClientException('No connection.')
        : null;

    expect(await recipes.sync(flat), isA<SyncCompleted>());

    expect(
      findHome().requests.where((request) => request.path.contains('/photo/')),
      hasLength(4),
    );
  });

  test(
    'a photo of a recipe that is gone from the copy is not written',
    () async {
      recipes.addRecipes(1, hasPhoto: true);
      late Future<SyncOutcome> syncing;
      final hold = await recipes.holdAt(
        '$path/recipes/0/photo/320.webp',
        () => syncing = recipes.sync(flat),
      );
      await (await openDatabase()).recipeDao.deleteRecipes('flat', ['0']);
      hold.complete();

      expect(await syncing, isA<SyncCompleted>());
    },
  );

  for (final (step, after) in [
    ('/recipes/stamps', 0),
    ('/recipes/copies', 0),
    ('/recipes/copies', 1),
    ('/cookbooks', 0),
    ('/photo/320.webp', 30),
  ]) {
    test(
      'a sync cut off at $step after $after goes on with what is missing',
      () async {
        recipes.addRecipes(60, hasPhoto: true);
        findHome().cookbooks['flat'] = [('winter', 'Winter')];
        recipes.loseSignalAt(step, after: after);

        expect(
          await recipes.sync(flat),
          step.startsWith('/photo')
              ? isA<SyncCompleted>()
              : isA<SyncNotReached>(),
        );
        final keptBefore = (await recipes.readRecipes(flat)).length;
        recipes.findSignal();
        findHome().requests.clear();
        expect(await recipes.sync(flat), isA<SyncCompleted>());

        expect(
          recipes.listCopiedIds().expand((ids) => ids).length,
          60 - keptBefore,
        );
        expect(await recipes.readRecipes(flat), hasLength(60));
        for (var at = 0; at < 60; at++) {
          expect(await readPhoto('$at', 'v1'), isNotNull);
        }
        if (step.startsWith('/photo')) {
          expect(
            findHome().requests.where(
              (request) => request.path.contains('/photo/'),
            ),
            hasLength(lessThan(60)),
          );
        }
      },
    );
  }

  test('an app of a later API level reads every recipe again, and the old copy '
      'shows until it has', () async {
    recipes.addRecipes(60);
    await recipes.sync(flat);
    // As an app written for the level before left it.
    await (await openDatabase()).recipeDao.writeSync(
      RecipeSyncRow(
        household: 'flat',
        total: 60,
        leftOut: 0,
        syncedAt: recipes.phone.clock.time,
        appLevel: ServerFit.appLevel - 1,
      ),
    );
    findHome().requests.clear();
    recipes.loseSignalAt('/recipes/copies', after: 1);

    // Not skipped, though it was synced just now.
    await recipes.readSyncer().syncAll();

    expect(await recipes.readRecipes(flat), hasLength(60));
    expect((await readProgress()).isWhole, isTrue);
    recipes.findSignal();
    findHome().requests.clear();
    await recipes.sync(flat);
    expect(recipes.listCopiedIds().expand((ids) => ids), hasLength(35));
  });

  test('a recipe deleted between the stamps and its copy is left for the next '
      'sync', () async {
    recipes.addRecipes(2);
    late Future<SyncOutcome> syncing;
    final hold = await recipes.holdAt(
      '$path/recipes/stamps',
      () => syncing = recipes.sync(flat),
    );
    findHome().recipes['flat']!.removeAt(1);
    hold.complete();

    expect(await syncing, isA<SyncCompleted>());
    expect(await recipes.readRecipes(flat), hasLength(1));
    await recipes.sync(flat);
    expect((await readProgress()).total, 1);
  });

  for (final (what, answered) in [
    ('the stamps', '/recipes/stamps'),
    ('the copies', '/recipes/copies'),
    ('the cookbooks', '/cookbooks'),
  ]) {
    test(
      'an answer to $what that is not understood writes nothing of it',
      () async {
        recipes.addRecipes(1);
        findHome().cookbooks['flat'] = [('winter', 'Winter')];
        await recipes.sync(flat);
        findHome().recipes['flat']!.single.title = 'Changed';
        findHome().intercept = (request) => request.path.endsWith(answered)
            ? http.Response('[{"nothing": true}]', 200)
            : null;

        expect(
          await recipes.sync(flat),
          answered == '/recipes/stamps'
              ? isA<SyncRefused>()
              : isA<SyncCompleted>(),
        );

        final kept = await recipes.readRecipes(flat);
        expect(
          kept['0']!.title,
          answered == '/cookbooks' ? 'Changed' : 'Recipe 0',
        );
        final repository = await recipes.readRepository(flat);
        expect((await repository.watchCookbooks().first).single.name, 'Winter');
      },
    );
  }

  test(
    'a refusal and no signal are told apart, and the copy is not whole',
    () async {
      findHome().intercept = (request) =>
          request.path.endsWith('/recipes/stamps')
          ? http.Response('', 500)
          : null;
      final refused = await recipes.sync(flat);
      findHome()
        ..intercept = null
        ..isUnreachable = true;
      final notReached = await recipes.sync(flat);

      expect((refused as SyncRefused).host, 'home.example.com');
      expect((notReached as SyncNotReached).host, 'home.example.com');
      expect((await readProgress()).isWhole, isFalse);
    },
  );

  for (final status in [401, 403, 408, 429, 503]) {
    test('a photo answered with $status stops the photos until the next sync, '
        'and the sync did not fail', () async {
      recipes.addRecipes(20, hasPhoto: true);
      findHome().intercept = (request) =>
          request.path.contains('/photo/') ? http.Response('', status) : null;

      expect(await recipes.sync(flat), isA<SyncCompleted>());

      expect(countPhotoRequests(), lessThan(20));
    });
  }

  test('photos come in the order of their names', () async {
    findHome().recipes['flat'] = [
      for (final title in ['Tacos', 'apple crumble', 'Éclairs', 'Zebra cake'])
        FakeRecipe(title, photoVersion: 'v1'),
    ];

    await recipes.sync(flat);

    expect(
      [
        for (final request in findHome().requests)
          if (request.path.contains('/photo/'))
            Uri.decodeComponent(request.path.split('/')[5]),
      ],
      ['apple crumble', 'Éclairs', 'Tacos', 'Zebra cake'],
    );
  });

  test('a photo that is refused otherwise is skipped alone', () async {
    recipes.addRecipes(20, hasPhoto: true);
    findHome().intercept = (request) =>
        request.path.contains('/photo/') ? http.Response('', 404) : null;

    expect(await recipes.sync(flat), isA<SyncCompleted>());

    expect(countPhotoRequests(), 20);
  });

  /// Answers the copies as this app cannot read them, when one asked for is
  /// among [ids].
  void garbleCopies(bool Function(List<String> ids) isGarbled) {
    findHome().intercept = (request) {
      final ids = request.url.queryParametersAll['id'];
      return ids != null && isGarbled(ids)
          ? http.Response('[{"nothing": true}]', 200)
          : null;
    };
  }

  test(
    'a recipe that is not understood is left out alone and counted, the rest '
    'comes, and it is asked for again',
    () async {
      recipes.addRecipes(30);
      garbleCopies((ids) => ids.contains('3'));

      expect(await recipes.sync(flat), isA<SyncCompleted>());

      var copy = await readProgress();
      expect((copy.kept, copy.isWhole, copy.leftOut), (29, true, 1));
      expect(await recipes.readRecipes(flat), isNot(contains('3')));

      findHome().intercept = null;
      findHome().requests.clear();
      await recipes.sync(flat);

      expect(recipes.listCopiedIds(), [
        ['3'],
      ]);
      copy = await readProgress();
      expect((copy.kept, copy.leftOut), (30, 0));
    },
  );

  test('a recipe whose older version is still shown counts as one that could '
      'not be read', () async {
    recipes.addRecipes(2);
    await recipes.sync(flat);
    findHome().recipes['flat']![1].title = 'Changed';
    garbleCopies((ids) => ids.contains('1'));

    await recipes.sync(flat);

    final copy = await readProgress();
    expect((copy.kept, copy.leftOut), (2, 1));
  });

  test('a full batch of which none is understood stops the sync', () async {
    recipes.addRecipes(60);
    garbleCopies((ids) => true);

    expect(await recipes.sync(flat), isA<SyncRefused>());

    expect(recipes.listCopiedIds(), hasLength(1 + 25));
    expect((await readProgress()).isWhole, isFalse);
  });

  test('recipes that cannot be read do not stop later syncs', () async {
    recipes.addRecipes(100);
    garbleCopies((ids) => ids.map(int.parse).any((id) => id >= 30 && id < 60));
    await recipes.sync(flat);
    await recipes.sync(flat);
    findHome().recipes['flat']!.last.title = 'Changed';
    findHome().cookbooks['flat'] = [('winter', 'Winter')];

    expect(await recipes.sync(flat), isA<SyncCompleted>());

    expect((await recipes.readRecipes(flat))['99']!.title, 'Changed');
    final repository = await recipes.readRepository(flat);
    expect(await repository.watchCookbooks().first, hasLength(1));
    expect((await readProgress()).leftOut, 30);
  });

  test('how many could not be read stays when the next sync is cut off after '
      'the stamps', () async {
    recipes.addRecipes(3);
    garbleCopies((ids) => ids.contains('1'));
    await recipes.sync(flat);
    recipes.loseSignalAt('/recipes/copies');

    expect(await recipes.sync(flat), isA<SyncNotReached>());

    expect((await readProgress()).leftOut, 1);
  });

  test('a photo that the server always fails at holds back no other', () async {
    recipes.addRecipes(60, hasPhoto: true);
    findHome().intercept = (request) =>
        request.path == '$path/recipes/0/photo/320.webp'
        ? http.Response('', 500)
        : null;

    await recipes.sync(flat);

    expect(await countKeptPhotos(), 59);
  });

  test('a server that fails at every photo is soon left alone', () async {
    recipes.addRecipes(60, hasPhoto: true);
    findHome().intercept = (request) =>
        request.path.contains('/photo/') ? http.Response('', 503) : null;

    await recipes.sync(flat);

    expect(countPhotoRequests(), lessThan(10));
  });

  test(
    'no signal while recipes are asked for one by one stops the sync',
    () async {
      recipes.addRecipes(10);
      findHome().intercept = (request) {
        final ids = request.url.queryParametersAll['id'];
        if (ids == null) return null;
        if (ids.length > 1) return http.Response('[{"nothing": true}]', 200);
        if (ids.single == '3') throw http.ClientException('No connection.');
        return null;
      };

      expect(await recipes.sync(flat), isA<SyncNotReached>());

      expect(recipes.listCopiedIds(), hasLength(1 + 4));
      expect((await readProgress()).isWhole, isFalse);
    },
  );

  test(
    'cookbooks that are refused are no failure, and are asked for again',
    () async {
      recipes.addRecipes(1);
      findHome().cookbooks['flat'] = [('winter', 'Winter')];
      findHome().intercept = (request) =>
          request.path.endsWith('/cookbooks') ? http.Response('', 500) : null;

      expect(await recipes.sync(flat), isA<SyncCompleted>());
      expect((await readProgress()).isWhole, isTrue);

      findHome().intercept = null;
      await recipes.sync(flat);
      final repository = await recipes.readRepository(flat);
      expect(await repository.watchCookbooks().first, hasLength(1));
    },
  );

  test(
    'a cookbook that an answer has twice is kept once, as the last',
    () async {
      findHome().cookbooks['flat'] = [('winter', 'Winter'), ('winter', 'Snow')];

      expect(await recipes.sync(flat), isA<SyncCompleted>());

      final repository = await recipes.readRepository(flat);
      expect((await repository.watchCookbooks().first).single.name, 'Snow');
    },
  );

  for (final (what, version) in [
    ('has none any more', null),
    ('is new', 'v2'),
  ]) {
    test('the kept photo goes when the photo of its recipe $what', () async {
      recipes.addRecipes(1, hasPhoto: true);
      await recipes.sync(flat);
      findHome().recipes['flat']!.single.photoVersion = version;
      // So that no new photo takes the place of the old one.
      findHome().intercept = (request) =>
          request.path.contains('/photo/') ? http.Response('', 404) : null;

      await recipes.sync(flat);

      expect(await countKeptPhotos(), 0);
    });
  }

  test('a photo that arrives for an old version is not written', () async {
    recipes.addRecipes(1, hasPhoto: true);
    late Future<SyncOutcome> syncing;
    final hold = await recipes.holdAt(
      '$path/recipes/0/photo/320.webp',
      () => syncing = recipes.sync(flat),
    );
    final database = await openDatabase();
    await database.customStatement(
      "UPDATE recipe_copies SET listing = replace(listing, '\"v1\"', '\"v2\"')",
    );
    hold.complete();
    await syncing;

    expect(await countKeptPhotos(), 0);
  });

  test('a photo still processing is not asked for', () async {
    findHome().recipes['flat'] = [
      FakeRecipe('0', photoVersion: 'v1', photoState: 'Processing'),
    ];

    await recipes.sync(flat);

    expect(countPhotoRequests(), 0);
  });

  test('with no size of 320 or more the largest is taken', () async {
    findHome().recipes['flat'] = [
      FakeRecipe('0', photoVersion: 'v1', photoEdges: [80, 160]),
    ];

    await recipes.sync(flat);

    expect(
      await readPhoto('0', 'v1'),
      FakeServer.buildPhotoBytes('v1 160.webp'),
    );
  });

  test('a sign-out that cannot delete the file signs out all the same, and the '
      'next start deletes it', () async {
    await recipes.sync(flat);
    recipes.phone.databases.isStuck = true;
    final repository = recipes.phone.readRepository(recipes.data);

    final outcome = await repository.signOut(flat.server, flat.accountId);

    expect(outcome, isA<SignedOut>());
    recipes.phone.databases.isStuck = false;
    recipes.restart();
    await recipes.phone.readRepository(recipes.data).deleteStaleDatabases();
    expect(recipes.phone.databases.databases, isEmpty);
  });

  group('a sign-out in the middle of a sync leaves nothing of the account', () {
    for (final held in [
      '$path/recipes/stamps',
      '$path/recipes/copies',
      '$path/cookbooks',
      '$path/recipes/0/photo/320.webp',
    ]) {
      test('while $held is asked', () async {
        recipes.addRecipes(1, hasPhoto: true);
        late Future<SyncOutcome> syncing;
        final hold = await recipes.holdAt(
          held,
          () => syncing = recipes.sync(flat),
        );

        await recipes.phone
            .readRepository(recipes.data)
            .signOut(flat.server, flat.accountId);
        hold.complete();

        expect(
          await syncing,
          held.contains('/photo/')
              ? isA<SyncCompleted>()
              : isA<SyncNotNeeded>(),
        );
        expect(recipes.phone.databases.databases, isEmpty);
      });
    }

    test('while the households are asked', () async {
      await recipes.sync(flat);
      final repository = recipes.phone.readRepository(recipes.data);
      late Future<void> refreshing;
      final hold = await recipes.holdAt(
        '/api/households',
        () => refreshing = repository.refreshServers(),
      );

      await repository.signOut(flat.server, flat.accountId);
      hold.complete();
      await refreshing;

      expect(recipes.phone.databases.databases, isEmpty);
    });

    test('and before anything is asked', () async {
      recipes.addRecipes(1);
      final syncing = recipes.sync(flat);
      final leaving = recipes.phone
          .readRepository(recipes.data)
          .signOut(flat.server, flat.accountId);

      await Future.wait([syncing, leaving]);

      expect(recipes.phone.databases.databases, isEmpty);
    });

    test('whenever in the sign-out the sync is asked for', () async {
      for (var turns = 0; turns < 200; turns++) {
        final leaving = recipes.phone
            .readRepository(recipes.data)
            .signOut(flat.server, flat.accountId);
        for (var turn = 0; turn < turns; turn++) {
          await null;
        }
        await Future.wait([leaving, recipes.sync(flat)]);

        expect(recipes.phone.databases.databases, isEmpty, reason: '$turns');
        flat = await recipes.signIn();
      }
    });

    test('and a new sign-in starts a fresh copy', () async {
      recipes.addRecipes(1);
      await recipes.sync(flat);
      await recipes.phone
          .readRepository(recipes.data)
          .signOut(flat.server, flat.accountId);

      flat = await recipes.signIn();

      expect(await recipes.readRecipes(flat), isEmpty);
    });
  });

  group('after a switch of kitchen during a sync', () {
    for (final held in [
      '$path/recipes/stamps',
      '$path/recipes/copies',
      '$path/cookbooks',
      '$path/recipes/0/photo/320.webp',
    ]) {
      test('while $held is asked, its recipes land in their own', () async {
        findHome().households = {
          'flat': ('Flat', false),
          'cabin': ('Cabin', false),
        };
        await recipes.phone.readRepository(recipes.data).refreshServers();
        recipes.addRecipes(1, hasPhoto: true);
        final cabin = Kitchen(
          server: flat.server,
          accountId: flat.accountId,
          householdId: 'cabin',
        );
        late Future<SyncOutcome> syncing;
        final hold = await recipes.holdAt(
          held,
          () => syncing = recipes.sync(flat),
        );

        await recipes.phone.readRepository(recipes.data).openKitchen(cabin);
        hold.complete();

        expect(await syncing, isA<SyncCompleted>());
        expect(await recipes.readRecipes(flat), hasLength(1));
        expect(await recipes.readRecipes(cabin), isEmpty);
      });
    }
  });

  group('a household the account is no longer in', () {
    test('has its recipes and cookbooks go from the phone', () async {
      recipes.addRecipes(2, hasPhoto: true);
      findHome().cookbooks['flat'] = [('winter', 'Winter')];
      await recipes.sync(flat);
      final repository = await recipes.readRepository(flat);
      await repository.keepOrder(RecipeOrder.newest);
      findHome().households = {'other': ('Other', false)};

      await recipes.phone.readRepository(recipes.data).refreshServers();

      expect(await recipes.readRecipes(flat), isEmpty);
      expect(await repository.watchCookbooks().first, isEmpty);
      expect(await readPhoto('0', 'v1'), isNull);
      expect((await readProgress()).isWhole, isFalse);
      expect(await repository.watchOrder().first, RecipeOrder.nameAscending);
    });

    test('has nothing written by a sync that runs', () async {
      recipes.addRecipes(2);
      late Future<SyncOutcome> syncing;
      final hold = await recipes.holdAt(
        '$path/recipes/copies',
        () => syncing = recipes.sync(flat),
      );
      findHome().households = {'other': ('Other', false)};
      await recipes.phone.readRepository(recipes.data).refreshServers();
      hold.complete();

      expect(await syncing, isA<SyncNotNeeded>());
      expect(await recipes.readRecipes(flat), isEmpty);
    });
  });
}
