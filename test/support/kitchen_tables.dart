import 'dart:convert';
import 'dart:io';

import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

import 'table_set.dart';

const _fixtures = 'server_files/src/fixtures/kitchen';

const _lineModes = 'line-modes.json';

const displayTables = TableSet('');
const parseTables = TableSet('parse');
const scaleModeTables = TableSet('scale-modes', _isNotLineModes);
const lineModeTables = TableSet('scale-modes', _isLineModes);
const weightViewTables = TableSet('weight-view');
const servingsTables = TableSet('servings');
const panTables = TableSet('pan');
const anchorTables = TableSet('anchor');

/// Every table the app's tests run. A test reads its rows through one of these.
const runTables = [
  displayTables,
  parseTables,
  scaleModeTables,
  lineModeTables,
  weightViewTables,
  servingsTables,
  panTables,
  anchorTables,
];

bool _isLineModes(String fileName) => fileName == _lineModes;

bool _isNotLineModes(String fileName) => fileName != _lineModes;

/// Lists every file of the Kitchen's fixtures, by its path from their folder.
List<String> listFixtureFiles() => [
  for (final entry in Directory(_fixtures).listSync(recursive: true))
    if (entry is File)
      entry.path.substring(_fixtures.length + 1).replaceAll(r'\', '/'),
]..sort();

/// Reads the rows of every table of [tables]. Finding none is an error, since
/// a test file would then pass without a test.
List<Map<String, Object?>> readRows(TableSet tables) {
  final rows = [
    for (final path in listFixtureFiles())
      if (tables.holds(path))
        ...((jsonDecode(File('$_fixtures/$path').readAsStringSync())
                    as Map<String, Object?>)['rows']!
                as List<Object?>)
            .cast<Map<String, Object?>>(),
  ];
  if (rows.isEmpty) {
    throw StateError('No rows in $_fixtures/${tables.folder}.');
  }
  return rows;
}

/// Reads a whole number written as text or as a JSON integer.
BigInt parseInteger(Object? value) => BigInt.parse('$value');

/// Reads a fraction written as `n` over `d`.
Rational parseFraction(Object? fraction) {
  final parts = fraction! as Map<String, Object?>;
  return Rational(parseInteger(parts['n']), parseInteger(parts['d']));
}

/// Reads a fraction that may be missing.
Rational? parseOptionalFraction(Object? fraction) =>
    fraction == null ? null : parseFraction(fraction);

/// Finds the unit of a code, which a row must spell as the engine does.
Unit? parseUnit(Object? code) =>
    code == null ? null : Unit.find(code as String)!;

/// Reads a quantity as a row writes its input.
Quantity parseQuantity(Object? input) {
  final row = input! as Map<String, Object?>;
  final kind = row['kind']! as String;
  if (kind == 'toTaste') return Quantity.toTaste();
  final unit = parseUnit(row['unit']);
  final amount = parseFraction(row['amount']);
  return switch (kind) {
    'exact' => Quantity.exact(amount, unit),
    'approximate' => Quantity.approximate(amount, unit),
    'range' => Quantity.range(amount, parseFraction(row['to']), unit),
    _ => throw StateError('Unknown quantity kind $kind.'),
  };
}
