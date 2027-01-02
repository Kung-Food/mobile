import 'package:flutter_test/flutter_test.dart';

import '../support/kitchen_tables.dart';

/// Tables of what only the server works out.
const _serverFolders = ['shopping', 'sub-recipe', 'weights', 'nutrition'];

void main() {
  test('every table is run here or is the server\'s own', () {
    final unrun = [
      for (final path in listFixtureFiles())
        if (path != 'README.md' &&
            !runTables.any((tables) => tables.holds(path)) &&
            !_serverFolders.any((folder) => path.startsWith('$folder/')))
          path,
    ];

    expect(unrun, isEmpty);
  });

  test('every folder named as the server\'s own is there', () {
    final files = listFixtureFiles();
    final missing = [
      for (final folder in _serverFolders)
        if (!files.any((path) => path.startsWith('$folder/'))) folder,
    ];

    expect(missing, isEmpty);
  });
}
