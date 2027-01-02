import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_display.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';
import 'package:kung_food/kitchen/unit_system.dart';

final _typedServings = RegExp(r'^\s*(\d{1,6})(?:\.(\d{1,3}))?\s*$');

/// Reads typed servings, a whole or decimal number of at least 1, or gives
/// null.
Rational? readServings(String text) {
  final match = _typedServings.firstMatch(text);
  if (match == null) return null;
  final decimals = match[2] ?? '';
  final servings = Rational(
    BigInt.parse('${match[1]}$decimals'),
    BigInt.from(10).pow(decimals.length),
  );
  return servings >= Rational.one ? servings : null;
}

/// Gives the next whole number of servings up (1) or down (-1), or null when
/// that would be below 1.
Rational? stepServings(Rational servings, int direction) {
  final whole = Rational(RationalRounding.floor(servings), BigInt.one);
  final next = direction > 0
      ? whole + Rational.one
      : whole == servings
      ? whole - Rational.one
      : whole;
  return next >= Rational.one ? next : null;
}

/// Writes servings for their field, rounded as counts are, to at most three
/// decimals.
String formatServingsInput(Rational servings) {
  final shown = QuantityDisplay.display(
    Quantity.exact(servings),
    UnitSystem.us,
  ).low!.terms.first.amount;
  final whole = RationalRounding.floor(shown);
  final thousandth = Rational.fromInts(1, 1000);
  final part = RationalRounding.roundToNearest(
    shown - Rational(whole, BigInt.one),
    thousandth,
  ).divideBy(thousandth).numerator;
  if (part == BigInt.zero) return '$whole';
  final digits = '$part'.padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '');
  return '$whole.$digits';
}
