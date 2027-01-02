import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/cook_note.dart';
import 'package:kung_food/domain/cook_summary.dart';

void main() {
  test('a note is from last time only when it is of the latest cook', () {
    CookSummary summarize(DateTime? noted) => CookSummary(
      lastCookedOn: DateTime.utc(2026, 12, 20),
      timesCooked: 2,
      lastNote: noted == null ? null : CookNote(text: 'Good', cookedOn: noted),
    );

    expect(summarize(DateTime.utc(2026, 12, 20)).isNoteFromLastCook, isTrue);
    expect(summarize(DateTime.utc(2026, 12, 1)).isNoteFromLastCook, isFalse);
    expect(summarize(null).isNoteFromLastCook, isFalse);
  });
}
