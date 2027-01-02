import 'package:kung_food/kitchen/scale_mode.dart';

/// Finds a line's scale mode from what its note says the line is for, else from
/// its food. Fixed wins when both match.
abstract final class LineScaleModeResolver {
  static final _more = _matchWords('more|extra');

  static final _fixedPhrases = _matchWords(
    'for greasing|to grease|for the pan|for the tin|for the dish|for frying|'
    'for deep frying|for deep-frying|for shallow frying|for shallow-frying|'
    'for dusting|for the work surface|for rolling out',
  );

  static final _toTastePhrases = _matchWords(
    'for serving|to serve|for garnish|to garnish|for garnishing|'
    'for sprinkling|for finishing|to finish',
  );

  static ScaleMode resolveScaleMode(ScaleMode foodMode, String? note) {
    if (note == null) return foodMode;
    final text = note.toLowerCase();
    if (_more.hasMatch(text)) return foodMode;
    if (_fixedPhrases.hasMatch(text)) return ScaleMode.fixed;
    return _toTastePhrases.hasMatch(text) ? ScaleMode.toTaste : foodMode;
  }

  /// Matches one of the alternatives as whole words.
  static RegExp _matchWords(String alternatives) => RegExp(
    '(?<![\\p{L}\\p{N}_])(?:$alternatives)(?![\\p{L}\\p{N}_])',
    unicode: true,
  );
}
