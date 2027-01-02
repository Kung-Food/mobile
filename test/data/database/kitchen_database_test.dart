import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:sqlite3/sqlite3.dart';

const _versionOne = '''
CREATE TABLE "recipe_copies" ("household" TEXT NOT NULL, "id" TEXT NOT NULL, "stamp" TEXT NOT NULL, "listing" TEXT NOT NULL, "recipe" TEXT NOT NULL, PRIMARY KEY ("household", "id"));
CREATE TABLE "recipe_lines" ("household" TEXT NOT NULL, "recipe" TEXT NOT NULL, "position" INTEGER NOT NULL, "kind" TEXT NOT NULL, "text" TEXT NOT NULL, "folded" TEXT NOT NULL, PRIMARY KEY ("household", "recipe", "position"), FOREIGN KEY (household, recipe) REFERENCES recipe_copies (household, id) ON DELETE CASCADE);
CREATE TABLE "recipe_photos" ("household" TEXT NOT NULL, "recipe" TEXT NOT NULL, "version" TEXT NOT NULL, "bytes" BLOB NOT NULL, PRIMARY KEY ("household", "recipe"), FOREIGN KEY (household, recipe) REFERENCES recipe_copies (household, id) ON DELETE CASCADE);
CREATE TABLE "cookbook_copies" ("household" TEXT NOT NULL, "id" TEXT NOT NULL, "position" INTEGER NOT NULL, "listing" TEXT NOT NULL, PRIMARY KEY ("household", "id"));
CREATE TABLE "recipe_syncs" ("household" TEXT NOT NULL, "total" INTEGER NOT NULL, "left_out" INTEGER NOT NULL DEFAULT 0, "synced_at" INTEGER NULL, "app_level" INTEGER NOT NULL, PRIMARY KEY ("household"));
CREATE TABLE "list_choices" ("household" TEXT NOT NULL, "recipe_order" TEXT NULL, PRIMARY KEY ("household"));
INSERT INTO recipe_copies VALUES ('flat', 'soup', 's1', '{"listing":1}', '{"recipe":1}');
INSERT INTO recipe_lines VALUES ('flat', 'soup', 0, 'title', 'Soup', 'soup');
INSERT INTO recipe_photos VALUES ('flat', 'soup', 'v1', x'0102');
INSERT INTO cookbook_copies VALUES ('flat', 'winter', 0, '{}');
INSERT INTO recipe_syncs VALUES ('flat', 1, 0, 1767225600, 2);
INSERT INTO list_choices VALUES ('flat', 'quickest');
PRAGMA user_version = 1;
''';

void main() {
  test('an upgrade cut off before its version number is done the next '
      'time', () async {
    final folder = await Directory.systemTemp.createTemp('upgrade');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/kitchen.sqlite');
    sqlite3.open(file.path)
      ..execute(_versionOne)
      ..execute('ALTER TABLE "list_choices" ADD COLUMN "amount_view" TEXT NULL')
      ..close();
    final database = KitchenDatabase(NativeDatabase(file));
    addTearDown(database.close);

    final rows = await database
        .customSelect('SELECT * FROM list_choices')
        .get();

    expect(rows.single.data['recipe_order'], 'quickest');
  });

  test('close ends while a watcher is paused', () async {
    final database = KitchenDatabase(NativeDatabase.memory());
    final watcher = database
        .customSelect('SELECT 1', readsFrom: {database.recipeCopies})
        .watch()
        .listen((_) {});
    addTearDown(watcher.cancel);
    await pumpEventQueue();
    watcher.pause();

    await database.close().timeout(const Duration(seconds: 5));

    await expectLater(
      database.customSelect('SELECT 1').get(),
      throwsA(anything),
    );
  });

  test('a database of version 1 is upgraded with its rows intact', () async {
    final folder = await Directory.systemTemp.createTemp('upgrade');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/kitchen.sqlite');
    sqlite3.open(file.path)
      ..execute(_versionOne)
      ..close();

    final database = KitchenDatabase(NativeDatabase(file));
    addTearDown(database.close);

    Future<List<Map<String, Object?>>> read(String sql) async => [
      for (final row in await database.customSelect(sql).get()) row.data,
    ];
    for (final table in [
      'recipe_copies',
      'recipe_lines',
      'recipe_photos',
      'cookbook_copies',
      'recipe_syncs',
    ]) {
      expect(await read('SELECT * FROM $table'), hasLength(1), reason: table);
    }
    expect(await read('SELECT * FROM list_choices'), [
      {'household': 'flat', 'recipe_order': 'quickest', 'amount_view': null},
    ]);
    await database.customStatement(
      "INSERT INTO recipe_choices VALUES ('flat', 'soup', '3/2', 'us')",
    );
    await database.customStatement(
      "INSERT INTO large_photos VALUES ('flat', 'soup', 'v1', x'01', 1)",
    );
    await database.customStatement('DELETE FROM recipe_copies');
    expect(await read('SELECT * FROM recipe_choices'), isEmpty);
    expect(await read('SELECT * FROM large_photos'), isEmpty);
  });
}
