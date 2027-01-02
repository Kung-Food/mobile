import 'package:unorm_dart/unorm_dart.dart' as unorm;

const _longestSearch = 200;
const _mostWords = 10;

// Only the accents: other marks, such as those of Japanese, are part of a word.
final _accents = RegExp(r'[\u0300-\u036f]');
const _plainLetters = {
  'ø': 'o',
  'ł': 'l',
  'đ': 'd',
  'ð': 'd',
  'þ': 'th',
  'æ': 'ae',
  'œ': 'oe',
  'ß': 'ss',
  'ı': 'i',
  '‘': "'",
  '’': "'",
  '‚': "'",
  '‛': "'",
  '“': '"',
  '”': '"',
  '„': '"',
  '‟': '"',
};
final _unplain = RegExp('[${_plainLetters.keys.join()}]');
final _beyondAscii = RegExp(r'[^\x00-\x7f]');
final _betweenWords = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// Puts a text in lower case, takes its accents off and writes its special
/// letters and quotes plainly.
String foldForSearch(String text) {
  final lower = text.toLowerCase();
  // Most lines, and there are many.
  if (!lower.contains(_beyondAscii)) return lower;
  return unorm
      .nfc(unorm.nfd(lower).replaceAll(_accents, ''))
      .replaceAllMapped(_unplain, (found) => _plainLetters[found[0]]!);
}

/// Splits a typed text into folded words, each with the forms that also find
/// it, so that English plurals are joined.
List<List<String>> splitSearchWords(String typed) {
  final text = typed.length <= _longestSearch
      ? typed
      : typed.substring(0, _longestSearch);
  return [
    for (final word in foldForSearch(
      text,
    ).split(_betweenWords).where((word) => word.isNotEmpty).take(_mostWords))
      _listForms(word),
  ];
}

List<String> _listForms(String word) {
  final length = word.length;
  String cut(int letters) => word.substring(0, length - letters);
  return [
    word,
    if (length >= 4 && word.endsWith('s') && !word.endsWith('ss')) cut(1),
    if (length >= 5 && word.endsWith('es')) cut(2),
    // Not for a short one such as "pies", whose "py" is in many words.
    if (length >= 5 && word.endsWith('ies')) '${cut(3)}y',
    if (word.endsWith('y')) '${cut(1)}ies',
  ];
}
