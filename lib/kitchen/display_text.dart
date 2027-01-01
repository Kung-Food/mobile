import 'package:kung_food/kitchen/count_names.dart';
import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';
import 'package:kung_food/kitchen/unit.dart';

/// Writes a shown quantity as words and fraction glyphs.
abstract final class DisplayText {
  static final _glyphs = {
    Rational.fromInts(1, 2): '½',
    Rational.fromInts(1, 3): '⅓',
    Rational.fromInts(2, 3): '⅔',
    Rational.fromInts(1, 4): '¼',
    Rational.fromInts(3, 4): '¾',
    Rational.fromInts(1, 8): '⅛',
    Rational.fromInts(3, 8): '⅜',
    Rational.fromInts(5, 8): '⅝',
    Rational.fromInts(7, 8): '⅞',
  };

  static String render(DisplayedQuantity shown, CountNames? names) {
    final low = shown.low;
    if (shown.kind == QuantityKind.toTaste || low == null) return 'to taste';
    final high = shown.high;
    var text = high == null
        ? _renderAmount(low)
        : '${_renderLowEnd(low, high)} to ${_renderAmount(high)}';
    if (names != null && _isCount(low)) {
      final last = (high ?? low).terms.first.amount;
      final isOne = last.sign > 0 && last <= Rational.one;
      text = '$text ${isOne ? names.singular : names.plural}';
    }
    return shown.kind == QuantityKind.approximate ? 'about $text' : text;
  }

  static bool _isCount(DisplayAmount amount) =>
      amount.terms.length == 1 && amount.terms.single.unit == null;

  static String _renderAmount(DisplayAmount amount) =>
      amount.form == DisplayForm.pinch
      ? 'a pinch'
      : amount.terms.map(_renderTerm).join(' + ');

  /// The low end without its unit, when both ends are one term in one unit.
  static String _renderLowEnd(DisplayAmount low, DisplayAmount high) =>
      _isOneMeasure(low) &&
          _isOneMeasure(high) &&
          low.terms.single.unit == high.terms.single.unit
      ? _formatAmount(low.terms.single)
      : _renderAmount(low);

  static bool _isOneMeasure(DisplayAmount amount) =>
      amount.form == DisplayForm.measure && amount.terms.length == 1;

  static String _renderTerm(DisplayTerm term) => term.unit == null
      ? _formatAmount(term)
      : '${_formatAmount(term)} ${_formatUnitName(term)}';

  static String _formatUnitName(DisplayTerm term) => switch (term.unit!.code) {
    'cup' when term.amount > Rational.one => 'cups',
    'ml' => 'mL',
    'l' => 'L',
    final code => code,
  };

  static String _formatAmount(DisplayTerm term) =>
      term.unit == Unit.liter || term.unit == Unit.kilogram
      ? _formatDecimal(term.amount)
      : _formatFraction(term.amount);

  static String _formatDecimal(Rational amount) {
    final whole = RationalRounding.floor(amount);
    final thousandths =
        (amount - Rational(whole, BigInt.one)) * Rational.fromInts(1000);
    if (thousandths.denominator != BigInt.one) {
      throw ArgumentError.value(amount, 'amount', 'has over three decimals');
    }
    final digits = '${thousandths.numerator}'
        .padLeft(3, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return digits.isEmpty ? '$whole' : '$whole.$digits';
  }

  static String _formatFraction(Rational amount) {
    final whole = amount.numerator ~/ amount.denominator;
    final remainder = amount - Rational(whole, BigInt.one);
    if (remainder.sign == 0) return '$whole';
    final glyph = _glyphs[remainder];
    if (glyph == null) {
      throw ArgumentError.value(amount, 'amount', 'has no fraction glyph');
    }
    return whole == BigInt.zero ? glyph : '$whole$glyph';
  }
}
