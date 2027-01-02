import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_rules.dart';

void main() {
  test('lib keeps the rules of doc/architecture.md', () {
    final sources = {
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          file.path.substring('lib/'.length): file.readAsStringSync(),
    };

    expect(sources, contains('main.dart'));
    expect(findBrokenRules(sources), isEmpty);
  });

  const refused = {
    'a feature that imports another feature': (
      'features/pantry/pantry_screen.dart',
      "import 'package:kung_food/features/shopping/shopping_list.dart';",
    ),
    'the same by a relative address': (
      'features/pantry/pantry_screen.dart',
      "import '../shopping/shopping_list.dart';",
    ),
    'a feature that imports the database': (
      'features/pantry/pantry_screen.dart',
      "import 'package:kung_food/data/database/database.dart';",
    ),
    'a feature that imports the API client': (
      'features/pantry/pantry_screen.dart',
      "import 'package:kung_food/data/api/client.dart';",
    ),
    'an app file that imports the database': (
      'app/routes.dart',
      "import 'package:kung_food/data/database/database.dart';",
    ),
    'a forbidden import behind a condition': (
      'domain/item.dart',
      "import 'package:kung_food/kitchen/amount.dart' "
          "if (dart.library.io) 'package:kung_food/data/pantry.dart';",
    ),
    'data beside the database that imports Drift': (
      'data/pantry/pantry_repository.dart',
      "import 'package:drift/drift.dart';",
    ),
    'data that imports a feature': (
      'data/pantry/pantry_repository.dart',
      "import 'package:kung_food/features/pantry/pantry_screen.dart';",
    ),
    'look that imports data': (
      'ui/app_button.dart',
      "import 'package:kung_food/data/pantry/pantry_repository.dart';",
    ),
    'a feature that imports material_ui': (
      'features/pantry/pantry_screen.dart',
      "import 'package:material_ui/material_ui.dart';",
    ),
    'a feature that imports the icon package': (
      'features/pantry/pantry_screen.dart',
      "import 'package:lucide_icons_flutter/lucide_icons.dart';",
    ),
    'a domain file that imports Flutter': (
      'domain/item.dart',
      "import 'package:flutter/foundation.dart';",
    ),
    'a domain file that reads files': ('domain/item.dart', "import 'dart:io';"),
    'a package no rule names': (
      'data/pantry/pantry_repository.dart',
      "import 'package:dio/dio.dart';",
    ),
    'a domain file that asks the server': (
      'domain/item.dart',
      "import 'package:http/http.dart';",
    ),
    'a feature that asks the server itself': (
      'features/pantry/pantry_screen.dart',
      "import 'package:http/http.dart';",
    ),
    "Riverpod's legacy providers": (
      'features/pantry/pantry_state.dart',
      "import 'package:flutter_riverpod/legacy.dart';",
    ),
    "Riverpod's experimental storage": (
      'features/pantry/pantry_state.dart',
      "import 'package:flutter_riverpod/experimental/persist.dart';",
    ),
    'any export, since it hides where a name comes from': (
      'ui/look.dart',
      "export 'package:material_ui/material_ui.dart';",
    ),
    'a part that is not generated': (
      'features/pantry/pantry_screen.dart',
      "part '../shopping/shopping_list.dart';",
    ),
    'a folder no rule names': ('helpers/dates.dart', ''),
    'a file beside main.dart': ('dates.dart', ''),
    'a file in features outside a feature': ('features/dates.dart', ''),
  };
  for (final MapEntry(key: name, value: (path, content)) in refused.entries) {
    test('refuses $name', () {
      expect(findBrokenRules({path: content}), [startsWith(path)]);
    });
  }

  const refusedCode = {
    'kitchen/amount.dart': [
      'double? total;',
      'num? total;',
      'final half = 0.5;',
      'final half = BigInt.one / BigInt.two;',
      'void halve(dynamic total) => total /= 2;',
      'final total = BigInt.one.toDouble();',
      'final total = 1.roundToDouble();',
    ],
    'features/pantry/pantry_screen.dart': [
      'final scope = ProviderScope(child: child);',
      'final scope = UncontrolledProviderScope(container: container);',
      'final container = ProviderContainer();',
      'final today = DateTime.now();',
      'final readToday = DateTime.now;',
      'final today = DateTime.timestamp();',
      'final readToday = DateTime.timestamp;',
      'final DateTime today = .now();',
      'DateTime readToday() { return .timestamp(); }',
      'void tapSave() => save().ignore();',
      'void tapSave() => pending?.ignore();',
      'final saving = save()..ignore();',
      'final today = TimeOfDay.now();',
    ],
    'data/database/shopping_items.dart': [
      'final addedAt = dateTime().withDefault(currentDateAndTime);',
      'final addedOn = dateTime().withDefault(currentDate);',
    ],
    'data/pantry/pantry_repository.dart': [
      'final pantry = Provider((ref) => 1);',
      'final pantry = FutureProvider((ref) async => 1);',
      'final pantry = StreamProvider.autoDispose((ref) => stream);',
      'final pantry = NotifierProvider(Pantry.new);',
      'final pantry = AsyncNotifierProvider(Pantry.new);',
      'final pantry = StreamNotifierProvider(Pantry.new);',
    ],
  };
  for (final MapEntry(key: path, value: codes) in refusedCode.entries) {
    for (final code in codes) {
      test('refuses `$code` in $path', () {
        expect(findBrokenRules({path: code}), [startsWith('$path:1: ')]);
      });
    }
  }

  const allowed = {
    'a feature that uses its own files, shared ones and a repository': (
      'features/pantry/pantry_screen.dart',
      "import 'package:flutter/widgets.dart';\n"
          "import 'package:kung_food/data/pantry/pantry_repository.dart';\n"
          "import 'package:kung_food/features/pantry/pantry_row.dart';\n"
          "import 'package:kung_food/features/shared/food_name.dart';",
    ),
    'a repository that uses the database': (
      'data/pantry/pantry_repository.dart',
      "import 'package:kung_food/data/database/database.dart';",
    ),
    'the database using Drift': (
      'data/database/kitchen_database.dart',
      "import 'package:drift/drift.dart';\n"
          "import 'package:drift/native.dart';",
    ),
    'whole division, comments and words in the Kitchen': (
      'kitchen/amount.dart',
      '/// Not a double: 1/2 is kept as a ratio.\n'
          "final half = '1/2 or 0.5';\n"
          r"String write(BigInt n, BigInt d) => '$n/$d';"
          '\n'
          'final whole = 7 ~/ 2;',
    ),
    'the time asked of our own clock, and a value named now': (
      'features/pantry/pantry_state.dart',
      'final today = ref.read(deviceClockProvider).now();\n'
          'final when = When.now;',
    ),
    'the exports and parts of the generated API client': (
      'data/api/generated/client.dart',
      "export 'recipe.dart';\npart 'client.freezed.dart';",
    ),
    'a parameter named currentDate': (
      'domain/item.dart',
      'bool isOld(DateTime currentDate) => true;',
    ),
    'its own generated part': (
      'data/pantry/pantry_repository.dart',
      "part 'pantry_repository.g.dart';",
    ),
    'the look using the packages it draws with': (
      'ui/app_icon.dart',
      "import 'package:lucide_icons_flutter/lucide_icons.dart';\n"
          "import 'package:path_parsing/path_parsing.dart';\n"
          "import 'package:unorm_dart/unorm_dart.dart';",
    ),
    'the time read in platform': (
      'platform/device_clock.dart',
      'DateTime readTime() => DateTime.now();',
    ),
  };
  for (final MapEntry(key: name, value: (path, content)) in allowed.entries) {
    test('allows $name', () {
      expect(findBrokenRules({path: content}), isEmpty);
    });
  }
}
