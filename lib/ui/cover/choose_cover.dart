import 'package:kung_food/ui/generated/cover_drawings.dart';
import 'package:unorm_dart/unorm_dart.dart';

final Map<String, String> _drawingsByWord = {
  for (final MapEntry(key: drawing, value: list) in coverWords.entries)
    for (final word in list.split(' ')) word: drawing,
};

/// The drawing and colour of the cover of a recipe with no photo: the same for
/// the same title as in the web app.
({String drawing, String colour}) chooseCover(String title) {
  final plain = _lowerAsJavaScript(
    nfd(title).replaceAll(RegExp(r'\p{M}', unicode: true), ''),
  );
  for (final word in plain.split(RegExp('[^a-z]+'))) {
    for (final singular in _listSingulars(word)) {
      if (_drawingsByWord[singular] case final drawing?) {
        return (drawing: drawing, colour: drawing);
      }
    }
  }
  // RegExp's \s is what JavaScript trims; String.trim takes more.
  final hash = _hashText(
    _lowerAsJavaScript(title.replaceAll(RegExp(r'^\s+|\s+$'), '')),
  );
  return (
    drawing: hash.isOdd ? 'pot' : 'plate',
    colour: coverBorrowedColours[(hash >>> 1) % coverBorrowedColours.length],
  );
}

/// Lists the word and what it may be the plain plural of.
List<String> _listSingulars(String word) => [
  word,
  word.replaceFirst(RegExp(r's$'), ''),
  word.replaceFirst(RegExp(r'es$'), ''),
  word.replaceFirst(RegExp(r'ies$'), 'y'),
];

/// Lowers text by Unicode's full rules, as JavaScript does: Dart's
/// `toLowerCase` has neither the final sigma nor the two letters of a
/// dotted capital I.
String _lowerAsJavaScript(String text) => text
    .replaceAll(
      RegExp(
        r'(?<=\p{Cased}\p{Case_Ignorable}*)Σ(?!\p{Case_Ignorable}*\p{Cased})',
        unicode: true,
      ),
      'ς',
    )
    .replaceAll('İ', 'i̇')
    .toLowerCase();

/// Hashes the UTF-16 units of the text with 32-bit FNV-1a.
int _hashText(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
