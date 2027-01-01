import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_display.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/unit_system.dart';

/// Shows a scaled line by its [ScaleMode].
abstract final class ScaleModeDisplay {
  static DisplayedQuantity display(
    Quantity quantity,
    Rational factor,
    ScaleMode mode,
    UnitSystem view, [
    Rational? tolerance,
  ]) {
    if (factor != Rational.one) {
      if (mode == ScaleMode.toTaste) return const DisplayedQuantity.toTaste();
      if (mode == ScaleMode.fixed) {
        return QuantityDisplay.display(quantity, view, tolerance);
      }
    }
    final scaled = quantity.scale(factor);
    return _displayDiscrete(scaled, factor, mode) ??
        QuantityDisplay.display(scaled, view, tolerance);
  }

  /// Whether seasoning was scaled up, and so should be tasted.
  static bool shouldTasteAndAdjust(
    Quantity quantity,
    Rational factor,
    ScaleMode mode,
  ) =>
      mode == ScaleMode.sublinear &&
      factor > Rational.one &&
      _hasAmount(quantity);

  /// Whether a fixed line is shown as written although the recipe is scaled.
  static bool isNotScaled(Quantity quantity, Rational factor, ScaleMode mode) =>
      mode == ScaleMode.fixed && factor != Rational.one && _hasAmount(quantity);

  static bool _hasAmount(Quantity quantity) =>
      quantity.kind != QuantityKind.toTaste &&
      (quantity.hi ?? quantity.lo).sign > 0;

  /// A discrete count scaled to a fraction, as the whole numbers around it;
  /// null for every other line.
  static DisplayedQuantity? _displayDiscrete(
    Quantity scaled,
    Rational factor,
    ScaleMode mode,
  ) {
    final highEnd = scaled.hi ?? scaled.lo;
    if (mode != ScaleMode.discrete ||
        factor == Rational.one ||
        scaled.unit != null ||
        scaled.kind == QuantityKind.toTaste ||
        (_isWhole(scaled.lo) && _isWhole(highEnd))) {
      return null;
    }
    final floor = Rational(RationalRounding.floor(scaled.lo), BigInt.one);
    final low = _isWhole(scaled.lo)
        ? scaled.lo
        : floor < Rational.one
        ? Rational.one
        : floor;
    final high = _isWhole(highEnd)
        ? highEnd
        : Rational(RationalRounding.ceil(highEnd), BigInt.one);
    return low == high
        ? DisplayedQuantity(QuantityKind.exact, _showWhole(low))
        : DisplayedQuantity(
            QuantityKind.range,
            _showWhole(low),
            _showWhole(high),
          );
  }

  static bool _isWhole(Rational amount) => amount.denominator == BigInt.one;

  static DisplayAmount _showWhole(Rational amount) => DisplayAmount(
    DisplayForm.measure,
    [DisplayTerm(amount, null)],
    isExact: true,
  );
}
