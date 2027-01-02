import 'package:kung_food/kitchen/pan.dart';
import 'package:kung_food/kitchen/pan_shape.dart';
import 'package:kung_food/kitchen/pan_unit.dart';
import 'package:kung_food/kitchen/rational.dart';

const _number = r'\d+(?:\.\d+)?(?:\s+\d+/\d+)?|\d+/\d+';
const _unit = r'(?:\s*-?\s*(?:(inch(?:es)?|in|cm)(?![a-z])|["″”]))?';
const _by = r'\s*(?:x|×|-?\s*by\s*-?)\s*';
const _single = '($_number)$_unit';
const _rectangle = '($_number)$_unit$_by($_number)$_unit';
const _shape = r'(?:\s+(round|square))?';

final _typedRectangle = RegExp('^$_rectangle\$', caseSensitive: false);
final _typedSingle = RegExp('^$_single$_shape\$', caseSensitive: false);
final _sizeInSentence = RegExp(
  r'(?<![\d./])(?:'
  '$_rectangle|$_single'
  r')(?![\d])',
  caseSensitive: false,
);
final _panWords = RegExp(
  r'^(?:\s*\([^)]*\))?((?:[\s-]+[a-z]+){0,4}?)[\s-]+'
  r'(?:pan|tin|dish|skillet|plate|springform)\b',
  caseSensitive: false,
);
const _notReadWords = {
  'bundt',
  'tube',
  'ring',
  'muffin',
  'cup',
  'cups',
  'cupcake',
  'mini',
  'quart',
  'quarts',
};
final _sentenceEnds = RegExp(r'(?<=[.!?])\s+');
final _wordEnds = RegExp(r'[\s-]+');
final _mixedNumber = RegExp(r'^(?:(\d+)\s+)?(\d+)/(\d+)$');

/// Reads a typed pan such as `9x13`, `8 in square` or `23 cm round`; a size
/// alone is round, and no unit is inches. Gives null for anything else.
Pan? readPan(String text) {
  final value = text.trim();
  if (_typedRectangle.firstMatch(value) case final match?) {
    return _buildRectangle(match[1]!, match[3]!, match[4] ?? match[2]);
  }
  final match = _typedSingle.firstMatch(value);
  if (match == null) return null;
  return _buildEven(
    match[1]!,
    match[2],
    isSquare: match[3]?.toLowerCase() == 'square',
  );
}

/// Finds the first pan that a step names, or null.
Pan? findPanInSteps(Iterable<String> steps) {
  for (final step in steps) {
    for (final sentence in step.split(_sentenceEnds)) {
      if (_findPanInSentence(sentence) case final pan?) return pan;
    }
  }
  return null;
}

/// Writes a pan the one way a field is filled with.
String formatPanInput(Pan pan) {
  final width = formatPanNumber(pan.width);
  final unit = pan.unit == PanUnit.inch ? 'in' : 'cm';
  return pan.shape == PanShape.rectangle
      ? '${width}x${formatPanNumber(pan.length)} $unit'
      : '$width $unit ${pan.shape.name}';
}

/// Writes a size of a pan as a decimal, or else a mixed number.
String formatPanNumber(Rational value) {
  final Rational(:numerator, :denominator) = value;
  if (denominator == BigInt.one) return '$numerator';
  for (var places = 1; places <= 6; places++) {
    final scaled = numerator * BigInt.from(10).pow(places);
    if (scaled % denominator == BigInt.zero) {
      final digits = '${scaled ~/ denominator}'.padLeft(places + 1, '0');
      final point = digits.length - places;
      return '${digits.substring(0, point)}.${digits.substring(point)}';
    }
  }
  final whole = numerator ~/ denominator;
  return whole == BigInt.zero
      ? '$numerator/$denominator'
      : '$whole ${numerator % denominator}/$denominator';
}

/// Reads a number of a size, null for a zero denominator or for a number that
/// is both a decimal and a fraction.
Rational? _parseSize(String text) {
  if (_mixedNumber.firstMatch(text) case final match?) {
    final bottom = BigInt.parse(match[3]!);
    return bottom == BigInt.zero
        ? null
        : Rational(
            BigInt.parse(match[1] ?? '0') * bottom + BigInt.parse(match[2]!),
            bottom,
          );
  }
  final parts = text.split('.');
  final places = parts.length > 1 ? parts[1] : '';
  final digits = BigInt.tryParse('${parts.first}$places');
  return digits == null
      ? null
      : Rational(digits, BigInt.from(10).pow(places.length));
}

PanUnit _parseUnit(String? code) =>
    code?.toLowerCase() == 'cm' ? PanUnit.centimetre : PanUnit.inch;

/// Makes a pan with two sides, a square one when they are equal.
Pan? _buildRectangle(String first, String second, String? code) {
  final width = _parseSize(first);
  final length = _parseSize(second);
  if (width == null || length == null) return null;
  if (width.sign <= 0 || length.sign <= 0) return null;
  return width == length
      ? Pan.square(width, _parseUnit(code))
      : Pan.rectangle(width, length, _parseUnit(code));
}

/// Makes a pan with one size.
Pan? _buildEven(String text, String? code, {required bool isSquare}) {
  final size = _parseSize(text);
  if (size == null || size.sign <= 0) return null;
  return isSquare
      ? Pan.square(size, _parseUnit(code))
      : Pan.round(size, _parseUnit(code));
}

/// Finds a size with a word for a pan after it.
Pan? _findPanInSentence(String sentence) {
  for (final match in _sizeInSentence.allMatches(sentence)) {
    final tail = _panWords.firstMatch(sentence.substring(match.end));
    if (tail == null) continue;
    final words = tail[1]!
        .toLowerCase()
        .split(_wordEnds)
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.any(_notReadWords.contains)) continue;
    if (match[3] case final length?) {
      final pan = _buildRectangle(match[1]!, length, match[4] ?? match[2]);
      if (pan != null) return pan;
      continue;
    }
    // A size with no unit needs its shape next, and a loaf pan two sizes.
    final code = match[6];
    final first = words.firstOrNull;
    if (code == null && first != 'round' && first != 'square') continue;
    if (words.contains('loaf')) continue;
    final shape = words
        .where((word) => word == 'round' || word == 'square')
        .firstOrNull;
    final pan = _buildEven(match[5]!, code, isSquare: shape == 'square');
    if (pan != null) return pan;
  }
  return null;
}
