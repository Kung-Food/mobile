import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/recipe_verdict.dart';
import 'package:kung_food/domain/verdict_kind.dart';
import 'package:kung_food/features/shared/cooking_words.dart';
import 'package:kung_food/ui/app_verdict.dart';
import 'package:kung_food/ui/app_verdict_mark.dart';

/// Marks what each person thought of a recipe, each in their colour by eater
/// id.
List<Widget> buildVerdictMarks(
  List<RecipeVerdict> verdicts,
  Map<String, int> tones,
) => [
  for (final verdict in verdicts)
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
];
