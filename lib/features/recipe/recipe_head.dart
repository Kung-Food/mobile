import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/food_warning.dart';
import 'package:kung_food/domain/recipe.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/features/shared/verdict_marks.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_notice.dart';
import 'package:kung_food/ui/app_text.dart';

/// What stands under the title: the facts, what was thought, the warnings and
/// the note from last time.
class RecipeHead extends StatelessWidget {
  const RecipeHead({
    required this.recipe,
    required this.factor,
    required this.today,
    required this.tones,
    super.key,
  });

  final Recipe recipe;
  final Rational factor;
  final DateTime today;

  /// Each person's colour, by eater id.
  final Map<String, int> tones;

  @override
  Widget build(BuildContext context) {
    final text = AppText.read(context);
    final facts = describeRecipeFacts(recipe, factor, today: today);
    final cooked = recipe.cookSummary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (facts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(facts, style: text.muted),
          ),
        if (cooked != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              runSpacing: 6,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: buildVerdictMarks(cooked.verdicts, tones),
                ),
                Text(
                  describeTimesCooked(cooked.timesCooked),
                  style: text.strongBody,
                ),
              ],
            ),
          ),
        for (final warning in listFoodWarnings(recipe.foodConflicts))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AppNotice(
              describeFoodWarning(warning),
              isCaution: !warning.isAllergy,
            ),
          ),
        if (cooked != null)
          if (cooked.lastNote case final note?) ...[
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppLook.readColors(context).line),
                ),
              ),
              child: const SizedBox(height: 14),
            ),
            Text(
              describeNoteHeading(cooked, today: today),
              style: text.strongBody.copyWith(
                fontSize: 14,
                color: AppLook.readColors(context).link,
              ),
            ),
            Text(note.text, style: text.body),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
