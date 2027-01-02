import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/verdict_kind.dart';
import 'package:kung_food/features/recipes/recipe_picture.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/ui/app_picture_row.dart';
import 'package:kung_food/ui/app_verdict.dart';
import 'package:kung_food/ui/app_verdict_mark.dart';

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
    marks: [
      for (final verdict in recipe.verdicts)
        AppVerdictMark(
          name: verdict.eaterName,
          tone: tones[verdict.eaterId] ?? 0,
          verdict: switch (verdict.kind) {
            VerdictKind.loved => AppVerdict.loved,
            VerdictKind.liked => AppVerdict.liked,
            VerdictKind.tolerated => AppVerdict.tolerated,
            VerdictKind.refused => AppVerdict.refused,
          },
          readAs: describeVerdict(verdict.eaterName, verdict.kind),
        ),
    ],
    onOpen: onOpen,
  );
}
