import 'package:kung_food/domain/cook_note.dart';
import 'package:kung_food/domain/recipe_verdict.dart';

/// What the cook log of a recipe comes to.
class CookSummary {
  const CookSummary({
    required this.lastCookedOn,
    required this.timesCooked,
    this.verdicts = const [],
    this.lastNote,
  });

  /// The day, at midnight UTC.
  final DateTime lastCookedOn;

  final int timesCooked;
  final List<RecipeVerdict> verdicts;
  final CookNote? lastNote;

  /// Whether [lastNote] is of the latest cook.
  bool get isNoteFromLastCook => lastNote?.cookedOn == lastCookedOn;
}
