import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

/// An exact amount, a range of amounts or to taste. Without a [unit] it is a
/// count. No amount is below zero.
class Quantity {
  const Quantity._(this.kind, this.lo, this.hi, this.unit);

  factory Quantity.exact(Rational amount, [Unit? unit]) =>
      Quantity._(QuantityKind.exact, _ensureNonNegative(amount), null, unit);

  factory Quantity.approximate(Rational amount, [Unit? unit]) => Quantity._(
    QuantityKind.approximate,
    _ensureNonNegative(amount),
    null,
    unit,
  );

  /// Refuses a high end below the low end.
  factory Quantity.range(Rational lo, Rational hi, [Unit? unit]) {
    _ensureNonNegative(lo);
    if (hi < lo) {
      throw ArgumentError.value(hi, 'hi', 'is below the low end of the range');
    }
    return Quantity._(QuantityKind.range, lo, hi, unit);
  }

  factory Quantity.toTaste() =>
      Quantity._(QuantityKind.toTaste, Rational.zero, null, null);

  final QuantityKind kind;

  /// The amount, or the low end of a range.
  final Rational lo;

  /// The high end of a range only.
  final Rational? hi;

  final Unit? unit;

  Dimension get dimension => unit?.dimension ?? Dimension.count;

  /// The amounts times [factor], which may not be below zero.
  Quantity scale(Rational factor) {
    if (factor.sign < 0) {
      throw ArgumentError.value(factor, 'factor', 'is negative');
    }
    return kind == QuantityKind.toTaste ? this : _multiply(factor, unit);
  }

  /// The same amount in another unit of the same dimension.
  Quantity convertTo(Unit target) {
    final from = unit;
    if (kind == QuantityKind.toTaste || from?.dimension != target.dimension) {
      throw ArgumentError.value(
        target.code,
        'target',
        'is not a unit this quantity converts to',
      );
    }
    return _multiply(from!.toBase.divideBy(target.toBase), target);
  }

  Quantity _multiply(Rational factor, Unit? unit) {
    final high = hi;
    return Quantity._(
      kind,
      lo * factor,
      high == null ? null : high * factor,
      unit,
    );
  }

  static Rational _ensureNonNegative(Rational amount) {
    if (amount.sign < 0) {
      throw ArgumentError.value(amount, 'amount', 'is negative');
    }
    return amount;
  }

  @override
  bool operator ==(Object other) =>
      other is Quantity &&
      other.kind == kind &&
      other.lo == lo &&
      other.hi == hi &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(kind, lo, hi, unit);
}
