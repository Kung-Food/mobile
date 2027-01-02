import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/database/device_database_files.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/server_address.dart';

import '../../support/failing_database_files.dart';
import '../../support/memory_database_files.dart';
import '../../support/noted_file.dart';

void main() {
  const server = ServerAddress('home.example.com', 443);
  final account = Account(
    server: server,
    id: 'sam',
    email: 'sam@example.com',
    households: const [],
  );

  group('on files', () {
    late Directory folder;
    late KitchenDatabases databases;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('kitchens');
      addTearDown(() => folder.delete(recursive: true));
      databases = KitchenDatabases(
        DeviceDatabaseFiles(() async => folder.path),
      );
    });

    List<String> listFiles() =>
        [for (final file in folder.listSync()) file.uri.pathSegments.last]
          ..sort();

    test(
      'a database is named by a hash, and deleting it leaves no file of it',
      () async {
        final database = await databases.openDatabase(server, 'sam');
        await database.recipeDao.writeRecipeOrder('flat', 'quickest');
        final name = KitchenDatabases.buildFileName(server, 'sam');
        expect(name, matches(RegExp(r'^[0-9a-f]{32}\.sqlite$')));
        expect(listFiles(), containsAll([name, '$name-wal']));

        await databases.deleteDatabase(server, 'sam');

        expect(listFiles(), isEmpty);
      },
    );

    test('one opened while it is deleted is a fresh one', () async {
      final first = await databases.openDatabase(server, 'sam');
      await first.recipeDao.writeRecipeOrder('flat', 'quickest');

      final deleting = databases.deleteDatabase(server, 'sam');
      final second = await databases.openDatabase(server, 'sam');
      await deleting;

      expect(await second.recipeDao.watchRecipeOrder('flat').first, isNull);
      await second.close();
    });

    test('a file that is no database is made anew', () async {
      final name = KitchenDatabases.buildFileName(server, 'sam');
      File('${folder.path}/$name').writeAsStringSync('not a database ' * 400);

      final database = await databases.openDatabase(server, 'sam');

      expect(await database.recipeDao.watchRecipeOrder('flat').first, isNull);
      await database.close();
    });

    test('a write that runs when the database closes is waited for', () async {
      final database = await databases.openDatabase(server, 'sam');
      final release = Completer<void>();
      var isClosed = false;
      final writing = database.runIfOpen(() async {
        await release.future;
        return true;
      });
      final closing = database.close().then((_) => isClosed = true);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(isClosed, isFalse);
      release.complete();
      await Future.wait([writing, closing]);
    });

    test('the files beside a database go before it, which goes last', () async {
      final gone = <String>[];

      await IOOverrides.runZoned(
        () =>
            DeviceDatabaseFiles(() async => '/made-up')
                .deleteDatabase('a.sqlite'),
        createFile: (path) => NotedFile(path, gone),
      );

      expect(gone, [
        '/made-up/a.sqlite-wal',
        '/made-up/a.sqlite-shm',
        '/made-up/a.sqlite-journal',
        '/made-up/a.sqlite',
      ]);
    });

    test('a closed database runs no more writes', () async {
      final database = await databases.openDatabase(server, 'sam');
      await databases.deleteDatabase(server, 'sam');

      expect(await database.runIfOpen(() async => true), isNull);
    });
  });

  test('an open that failed closes what it made, and is tried again', () async {
    final files = FailingDatabaseFiles();
    final databases = KitchenDatabases(files);

    await expectLater(databases.openDatabase(server, 'sam'), throwsA(anything));
    expect(files.closed, 1);

    files.isFailing = false;
    final database = await databases.openDatabase(server, 'sam');
    await database.close();
  });

  test(
    'a file of no listed account is deleted, but not one that is open',
    () async {
      final files = MemoryDatabaseFiles();
      final before = KitchenDatabases(files);
      for (final id in ['sam', 'robin']) {
        await before.openDatabase(server, id);
      }
      final now = KitchenDatabases(files);
      await now.openDatabase(server, 'alex');

      await now.deleteUnlisted(() async => [account]);

      expect(files.databases.keys, {
        KitchenDatabases.buildFileName(server, 'sam'),
        KitchenDatabases.buildFileName(server, 'alex'),
      });
    },
  );
  test(
    'an open that fails after a newer one was asked for leaves that one',
    () async {
      final files = MemoryDatabaseFiles()
        ..openFailure = const FileSystemException('Held.');
      final databases = KitchenDatabases(files);
      final first = databases.openDatabase(server, 'sam');
      unawaited(
        first.then<void>((_) {}, onError: (_) => files.openFailure = null),
      );
      final deleting = databases.deleteDatabase(server, 'sam');

      final second = databases.openDatabase(server, 'sam');
      await expectLater(first, throwsA(isA<FileSystemException>()));
      await deleting;
      final opened = await second;

      expect(await databases.openDatabase(server, 'sam'), same(opened));
      await opened.close();
    },
  );

  test('a file that cannot be deleted does not stop the others, and is then '
      'said', () async {
    final files = MemoryDatabaseFiles();
    for (final name in ['a.sqlite', 'b.sqlite', 'c.sqlite']) {
      await files.openDatabase(name);
    }
    files.held.add('a.sqlite');

    await expectLater(
      KitchenDatabases(files).deleteUnlisted(() async => const []),
      throwsA(isA<FileSystemException>()),
    );

    expect(files.databases.keys, ['a.sqlite']);
  });
}
