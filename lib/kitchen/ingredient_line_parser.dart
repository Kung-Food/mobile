import 'package:kung_food/kitchen/parsed_ingredient_line.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

/// A number read from a line, up to [end]. A zero denominator is not [isValid].
typedef _Reading = ({Rational value, int end, bool isValid});

/// Reads one free-text ingredient line into an exact quantity, unit, food and
/// note. Never throws.
abstract final class IngredientLineParser {
  static final _whitespace = RegExp(r'[\s\x85\ufeff]+', unicode: true);
  static final _substance = RegExp(r'[\p{L}\p{N}]', unicode: true);

  static final _glyphs = {
    '½': Rational.fromInts(1, 2),
    '⅓': Rational.fromInts(1, 3),
    '⅔': Rational.fromInts(2, 3),
    '¼': Rational.fromInts(1, 4),
    '¾': Rational.fromInts(3, 4),
    '⅕': Rational.fromInts(1, 5),
    '⅖': Rational.fromInts(2, 5),
    '⅗': Rational.fromInts(3, 5),
    '⅘': Rational.fromInts(4, 5),
    '⅙': Rational.fromInts(1, 6),
    '⅚': Rational.fromInts(5, 6),
    '⅛': Rational.fromInts(1, 8),
    '⅜': Rational.fromInts(3, 8),
    '⅝': Rational.fromInts(5, 8),
    '⅞': Rational.fromInts(7, 8),
  };

  static final Map<String, Unit> _aliases = {
    for (final (unit, names) in [
      (Unit.cup, 'cup cups c C'),
      (Unit.tablespoon, 'tbsp tbsps tablespoon tablespoons tbs tbl T'),
      (Unit.teaspoon, 'tsp tsps teaspoon teaspoons t'),
      (Unit.fluidOunce, 'floz'),
      (Unit.pint, 'pt pint pints'),
      (Unit.quart, 'qt quart quarts'),
      (Unit.gallon, 'gal gallon gallons'),
      (Unit.milliliter, 'ml milliliter milliliters millilitre millilitres'),
      (Unit.liter, 'l L liter liters litre litres'),
      (Unit.gram, 'g gm gram grams'),
      (Unit.kilogram, 'kg kilogram kilograms'),
      (Unit.ounce, 'oz ounce ounces'),
      (Unit.pound, 'lb lbs pound pounds'),
    ])
      for (final name in names.split(' ')) name: unit,
  };

  static const _packageWords = {
    'can', 'cans', 'jar', 'jars', 'package', 'packages', 'pkg', 'pkgs', //
    'bottle', 'bottles', 'box', 'boxes', 'bag', 'bags', 'carton', 'cartons', //
    'tin', 'tins',
  };

  static ParsedIngredientLine parse(String text) =>
      _parseLine(text, _normalizeAmounts(text)) ?? ParsedIngredientLine(text);

  /// The exact amount a text says on its own ("1 1/2", "½", "2.5"), or null
  /// when it is anything else, a zero denominator included.
  static Rational? parseAmount(String text) {
    final line = _normalizeAmounts(text);
    final reading = _readNumber(line, 0);
    return reading != null && reading.isValid && reading.end == line.length
        ? reading.value
        : null;
  }

  /// The unit a name stands for, as a line reads it ("cups", "fl oz"), or null.
  static Unit? findUnit(String name) {
    final line = _normalizeSpaces(name);
    if (line.isEmpty) return null;
    final (unit, end) = _readUnit(line, 0);
    return end == line.length ? unit : null;
  }

  static String _normalizeSpaces(String text) =>
      text.replaceAll(_whitespace, ' ').trim();

  static String _normalizeAmounts(String text) =>
      _normalizeSpaces(text.replaceAll('⁄', '/'));

  /// The parts of a [line] with its spaces made plain, or null.
  static ParsedIngredientLine? _parseLine(String original, String line) {
    Quantity? quantity;
    var end = 0;
    final first = _readNumber(line, 0);
    if (first != null) {
      if (!first.isValid) return null;
      end = first.end;
      _Reading? second;
      final afterSeparator = _findRangeSeparatorEnd(line, end);
      final high = afterSeparator == null
          ? null
          : _readNumber(line, afterSeparator);
      if (high != null) {
        if (!high.isValid || high.value < first.value) return null;
        second = high;
        end = high.end;
      }
      if (second == null &&
          end + 1 < line.length &&
          line[end] == '-' &&
          _isLetter(line, end + 1)) {
        // A size such as "2-inch", which is part of the food.
        end = 0;
      } else {
        final (unit, unitEnd) = _readUnit(line, end);
        end = unitEnd;
        quantity = second == null
            ? Quantity.exact(first.value, unit)
            : Quantity.range(first.value, second.value, unit);
      }
    }

    var rest = _stripLeadingOf(line.substring(end).trim());
    String? leadingNote;
    final pack = quantity != null && quantity.unit == null
        ? _readPack(rest)
        : null;
    if (pack != null) {
      (leadingNote, rest) = pack;
    } else if (rest.startsWith('(')) {
      final close = rest.indexOf(')');
      leadingNote = rest.substring(1, close < 0 ? rest.length : close).trim();
      rest = close < 0 ? '' : rest.substring(close + 1).trim();
      final word = _readLeadingWord(rest);
      if (_isPackageWord(word)) {
        leadingNote = leadingNote.isEmpty ? word : '$leadingNote $word';
        rest = _stripLeadingOf(rest.substring(word.length).trim());
      }
    }

    var (food, trailingNote) = _splitFoodAndNote(rest);
    if (food.toLowerCase().endsWith(' to taste')) {
      trailingNote = _joinNotes(food.substring(food.length - 8), trailingNote);
      food = food.substring(0, food.length - 9).trim();
    }
    if (!_substance.hasMatch(food) || '-–—'.contains(food[0])) {
      return null;
    }
    return ParsedIngredientLine(
      original,
      quantity: quantity,
      food: food,
      note: _joinNotes(leadingNote, trailingNote),
    );
  }

  /// Reads a pack size after a count ("x 400g tins") as a note, never
  /// multiplied.
  static (String, String)? _readPack(String rest) {
    if (rest.length < 3 || !'xX×'.contains(rest[0])) return null;
    final start = rest[1] == ' ' ? 2 : 1;
    final size = _readNumber(rest, start);
    if (size == null || !size.isValid) return null;
    final (unit, end) = _readUnit(rest, size.end);
    if (unit == null) return null;
    var note = rest.substring(start, end);
    var after = rest.substring(end).trim();
    final word = _readLeadingWord(after);
    if (_isPackageWord(word)) {
      note = '$note $word';
      after = _stripLeadingOf(after.substring(word.length).trim());
    }
    return (note, after);
  }

  static bool _isPackageWord(String word) =>
      _packageWords.contains(word.toLowerCase());

  static (String, String?) _splitFoodAndNote(String text) {
    final at = text.indexOf(RegExp('[,(]'));
    if (at < 0) return (text, null);
    final food = text.substring(0, at).trim();
    if (text[at] == ',') {
      return (food, _joinNotes(text.substring(at + 1).trim(), null));
    }
    final close = text.indexOf(')', at);
    final inner = text
        .substring(at + 1, close < 0 ? text.length : close)
        .trim();
    var after = close < 0 ? '' : text.substring(close + 1).trim();
    while (after.startsWith(',')) {
      after = after.substring(1);
    }
    return (food, _joinNotes(inner, after.trim()));
  }

  static String? _joinNotes(String? first, String? second) {
    final hasFirst = first != null && first.isNotEmpty;
    final hasSecond = second != null && second.isNotEmpty;
    if (hasFirst && hasSecond) return '$first, $second';
    return hasFirst
        ? first
        : hasSecond
        ? second
        : null;
  }

  static String _stripLeadingOf(String text) =>
      text.toLowerCase().startsWith('of ') ? text.substring(3).trim() : text;

  static String _readLeadingWord(String text) {
    var length = 0;
    while (length < text.length && _isLetter(text, length)) {
      length++;
    }
    return text.substring(0, length);
  }

  static int? _findRangeSeparatorEnd(String line, int from) {
    var at = from;
    if (at < line.length && line[at] == ' ') at++;
    if (at < line.length && '-–—'.contains(line[at])) {
      at++;
      return at < line.length && line[at] == ' ' ? at + 1 : at;
    }
    final isWord =
        at == from + 1 &&
        at + 3 <= line.length &&
        line.substring(at, at + 3).toLowerCase() == 'to ';
    return isWord ? at + 3 : null;
  }

  /// The unit written at [from], and where it ends; no unit leaves [from].
  static (Unit?, int) _readUnit(String line, int from) {
    final start = from < line.length && line[from] == ' ' ? from + 1 : from;
    final (token, end) = _readToken(line, start);
    if (token.isEmpty) return (null, from);
    final lower = token.toLowerCase();
    if ((lower == 'fl' || lower == 'fluid') &&
        end < line.length &&
        line[end] == ' ') {
      final (next, nextEnd) = _readToken(line, end + 1);
      if (const {'oz', 'ounce', 'ounces'}.contains(next.toLowerCase())) {
        return (Unit.fluidOunce, nextEnd);
      }
    }
    // The case of one letter matters: T is a tablespoon, t a teaspoon.
    final unit = _aliases[token.length == 1 ? token : lower];
    return unit == null ? (null, from) : (unit, end);
  }

  static (String, int) _readToken(String line, int start) {
    var end = start;
    while (end < line.length && _isLetter(line, end)) {
      end++;
    }
    final token = line.substring(start, end);
    if (end < line.length && line[end] == '.') end++;
    return end == line.length || ' ,('.contains(line[end])
        ? (token, end)
        : ('', start);
  }

  static _Reading? _readNumber(String text, int start) {
    final whole = _readDigits(text, start);
    final at = start + whole.length;
    if (whole.isEmpty) {
      final glyph = _findGlyph(text, at);
      if (glyph != null) return _readIfTerminated(text, glyph, at + 1);
      final point = _readDecimalPoint(text, at);
      return point == null
          ? null
          : _readIfTerminated(text, _parseDecimal('', point.digits), point.end);
    }

    final wholeValue = Rational(BigInt.parse(whole), BigInt.one);
    if (at < text.length && text[at] == '-') {
      final hyphenGlyph = _findGlyph(text, at + 1);
      if (hyphenGlyph != null) {
        final mixed = _readIfTerminated(text, wholeValue + hyphenGlyph, at + 2);
        if (mixed != null) return mixed;
      } else {
        final part = _readFraction(text, at + 1);
        if (part != null && part.isValid && part.value < Rational.one) {
          final mixed = _readIfTerminated(
            text,
            wholeValue + part.value,
            part.end,
          );
          if (mixed != null) return mixed;
        }
      }
    }
    final glyphAt = at < text.length && text[at] == ' ' ? at + 1 : at;
    final glyph = _findGlyph(text, glyphAt);
    if (glyph != null) {
      final mixed = _readIfTerminated(text, wholeValue + glyph, glyphAt + 1);
      if (mixed != null) return mixed;
    }
    if (at < text.length && text[at] == ' ') {
      final part = _readFraction(text, at + 1);
      if (part != null) {
        return part.isValid
            ? _readIfTerminated(text, wholeValue + part.value, part.end)
            : part;
      }
    }
    if (at < text.length && text[at] == '/') {
      final simple = _readFraction(text, start);
      if (simple != null) {
        return simple.isValid
            ? _readIfTerminated(text, simple.value, simple.end)
            : simple;
      }
    }
    final point = _readDecimalPoint(text, at);
    if (point != null) {
      final number = _readIfTerminated(
        text,
        _parseDecimal(whole, point.digits),
        point.end,
      );
      if (number != null) return number;
    }
    return _readIfTerminated(text, wholeValue, at);
  }

  /// The number, unless a digit or a slash follows it.
  static _Reading? _readIfTerminated(String text, Rational value, int end) =>
      end < text.length && (_isDigit(text, end) || text[end] == '/')
      ? null
      : (value: value, end: end, isValid: true);

  static _Reading? _readFraction(String text, int start) {
    final numerator = _readDigits(text, start);
    final slash = start + numerator.length;
    if (numerator.isEmpty || slash >= text.length || text[slash] != '/') {
      return null;
    }
    final denominator = _readDigits(text, slash + 1);
    if (denominator.isEmpty) return null;
    final divisor = BigInt.parse(denominator);
    final end = slash + 1 + denominator.length;
    return divisor == BigInt.zero
        ? (value: Rational.zero, end: end, isValid: false)
        : (
            value: Rational(BigInt.parse(numerator), divisor),
            end: end,
            isValid: true,
          );
  }

  static ({String digits, int end})? _readDecimalPoint(String text, int at) {
    if (at >= text.length || text[at] != '.') return null;
    final digits = _readDigits(text, at + 1);
    return digits.isEmpty
        ? null
        : (digits: digits, end: at + 1 + digits.length);
  }

  static Rational _parseDecimal(String whole, String fraction) => Rational(
    BigInt.parse('$whole$fraction'),
    BigInt.from(10).pow(fraction.length),
  );

  static String _readDigits(String text, int start) {
    var end = start;
    while (end < text.length && _isDigit(text, end)) {
      end++;
    }
    return text.substring(start, end);
  }

  static Rational? _findGlyph(String text, int at) =>
      at < text.length ? _glyphs[text[at]] : null;

  /// Whether an ASCII digit stands at [at].
  static bool _isDigit(String text, int at) {
    final unit = text.codeUnitAt(at);
    return unit >= 0x30 && unit <= 0x39;
  }

  /// Whether an ASCII letter stands at [at].
  static bool _isLetter(String text, int at) {
    final unit = text.codeUnitAt(at) | 0x20;
    return unit >= 0x61 && unit <= 0x7a;
  }
}
