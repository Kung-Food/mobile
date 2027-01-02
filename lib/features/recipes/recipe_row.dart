import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/features/shared/recipe_picture.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/features/shared/verdict_marks.dart';
import 'package:kung_food/ui/app_picture_row.dart';

/// One recipe of the list.
class RecipeRow extends StatelessWidget {
  const RecipeRow({
    required this.kitchen,
    required this.recipe,
    required this.today,
    required this.tones,
    required this.onOpen,
    this.match,
    super.key,
  });

  final Kitchen kitchen;
  final RecipeEntry recipe;
  final DateTime today;

  /// Each person's colour, by eater id.
  final Map<String, int> tones;

  final RecipeMatch? match;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => AppPictureRow(
    title: recipe.title,
    picture: RecipePicture(kitchen: kitchen, recipe: recipe),
    lines: [
      describeRecipeLine(recipe, today: today),
      // A match in the name is seen already.
      if (match case final match? when match.kind != MatchKind.title)
        describeMatch(match),
    ],
    marks: buildVerdictMarks(recipe.verdicts, tones),
    onOpen: onOpen,
  );
}
