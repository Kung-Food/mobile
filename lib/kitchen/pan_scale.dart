import 'package:kung_food/kitchen/pan.dart';
import 'package:kung_food/kitchen/pan_shape.dart';
import 'package:kung_food/kitchen/pan_unit.dart';
import 'package:kung_food/kitchen/rational.dart';

/// Scaling a recipe to another pan, by their areas.
abstract final class PanScale {
  // Off by under one part in ten million, and it cancels out between two round
  // pans.
  static final _pi = Rational.fromInts(355, 113);

  static final _centimetresPerInch = Rational.fromInts(254, 100);

  /// The area of your pan over the recipe's; null when either has a size of
  /// zero or less.
  static Rational? calculateFactor(Pan recipe, Pan yours) =>
      _hasSize(recipe) && _hasSize(yours)
      ? _calculateArea(yours).divideBy(_calculateArea(recipe))
      : null;

  static bool _hasSize(Pan pan) => pan.width.sign > 0 && pan.length.sign > 0;

  static Rational _calculateArea(Pan pan) {
    final across = pan.shape == PanShape.round
        ? (_pi * pan.width * pan.width).divideBy(Rational.fromInts(4))
        : pan.width * pan.length;
    final length = pan.unit == PanUnit.inch
        ? _centimetresPerInch
        : Rational.one;
    return across * length * length;
  }
}
