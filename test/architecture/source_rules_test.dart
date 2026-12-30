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
    'a forbidden export': (
      'domain/item.dart',
      "export 'package:kung_food/data/pantry.dart';",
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
    'a domain file that imports Flutter': (
      'domain/item.dart',
      "import 'package:flutter/foundation.dart';",
    ),
    'a domain file that reads files': ('domain/item.dart', "import 'dart:io';"),
    'a package no rule names': (
      'data/pantry/pantry_repository.dart',
      "import 'package:dio/dio.dart';",
    ),
    "Riverpod's legacy providers": (
      'features/pantry/pantry_state.dart',
      "import 'package:flutter_riverpod/legacy.dart';",
    ),
    "Riverpod's experimental storage": (
      'features/pantry/pantry_state.dart',
      "import 'package:flutter_riverpod/experimental/persist.dart';",
    ),
    'a folder no rule names': ('helpers/dates.dart', ''),
    'a file beside main.dart': ('dates.dart', ''),
    'a file in features outside a feature': ('features/dates.dart', ''),
    'a double in the Kitchen': ('kitchen/amount.dart', 'double? total;'),
    'a decimal literal in the Kitchen': (
      'kitchen/amount.dart',
      'final half = 0.5;',
    ),
    'a division in the Kitchen': (
      'kitchen/amount.dart',
      'final half = BigInt.one / BigInt.two;',
    ),
    'a ProviderScope in a feature': (
      'features/pantry/pantry_screen.dart',
      'final scope = ProviderScope(child: child);',
    ),
    'a provider written by hand': (
      'data/pantry/pantry_repository.dart',
      'final pantry = StreamProvider.autoDispose((ref) => const Stream.empty());',
    ),
    'the time read in a feature': (
      'features/pantry/pantry_state.dart',
      'final today = DateTime.now();',
    ),
    'the time read by a shorthand': (
      'domain/item.dart',
      'final DateTime today = .now();',
    ),
  };
  for (final MapEntry(key: name, value: (path, content)) in refused.entries) {
    test('refuses $name', () {
      expect(findBrokenRules({path: content}), [startsWith(path)]);
    });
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
    'whole division, comments and words in the Kitchen': (
      'kitchen/amount.dart',
      '/// Not a double: 1/2 is kept as a ratio.\n'
          "final half = '1/2 or 0.5';\n"
          'final whole = 7 ~/ 2;',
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
