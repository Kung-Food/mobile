import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit_system.dart';

/// A unit of volume or mass. [toBase] is the exact factor to millilitres or
/// grams.
class Unit {
  Unit._(this.code, this.dimension, this.system, this.toBase);

  Unit._volume(String code, UnitSystem system, Rational toBase)
    : this._(code, Dimension.volume, system, toBase);

  Unit._mass(String code, UnitSystem system, Rational toBase)
    : this._(code, Dimension.mass, system, toBase);

  final String code;
  final Dimension dimension;
  final UnitSystem system;
  final Rational toBase;

  // 1 US gallon is 231 cubic inches and 1 inch is 2.54 cm.
  static final _gallonMl = Rational.fromInts(3785411784, 1000000);
  static final _poundGrams = Rational.fromInts(45359237, 100000);

  static final gallon = Unit._volume('gal', UnitSystem.us, _gallonMl);
  static final quart = Unit._volume('qt', UnitSystem.us, _splitGallon(4));
  static final pint = Unit._volume('pt', UnitSystem.us, _splitGallon(8));
  static final cup = Unit._volume('cup', UnitSystem.us, _splitGallon(16));
  static final fluidOunce = Unit._volume(
    'floz',
    UnitSystem.us,
    _splitGallon(128),
  );
  static final tablespoon = Unit._volume(
    'tbsp',
    UnitSystem.us,
    _splitGallon(256),
  );
  static final teaspoon = Unit._volume('tsp', UnitSystem.us, _splitGallon(768));
  static final usLegalCup = Unit._volume(
    'cup-us-legal',
    UnitSystem.us,
    Rational.fromInts(240),
  );

  static final milliliter = Unit._volume('ml', UnitSystem.metric, Rational.one);
  static final liter = Unit._volume(
    'l',
    UnitSystem.metric,
    Rational.fromInts(1000),
  );
  static final metricCup = Unit._volume(
    'cup-metric',
    UnitSystem.metric,
    Rational.fromInts(250),
  );

  static final gram = Unit._mass('g', UnitSystem.metric, Rational.one);
  static final kilogram = Unit._mass(
    'kg',
    UnitSystem.metric,
    Rational.fromInts(1000),
  );
  static final ounce = Unit._mass(
    'oz',
    UnitSystem.us,
    _poundGrams.divideBy(Rational.fromInts(16)),
  );
  static final pound = Unit._mass('lb', UnitSystem.us, _poundGrams);

  static final List<Unit> all = List.unmodifiable([
    teaspoon,
    tablespoon,
    fluidOunce,
    cup,
    pint,
    quart,
    gallon,
    usLegalCup,
    milliliter,
    liter,
    metricCup,
    gram,
    kilogram,
    ounce,
    pound,
  ]);

  static final _byCode = {for (final unit in all) unit.code: unit};

  static Unit? find(String code) => _byCode[code];

  static Rational _splitGallon(int parts) =>
      _gallonMl.divideBy(Rational.fromInts(parts));
}
