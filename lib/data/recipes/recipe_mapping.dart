import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_verdict.dart';
import 'package:kung_food/domain/verdict_kind.dart';

/// Makes the recipe of the domain of an item of the server's recipe list.
RecipeEntry mapRecipeEntry(RecipeListItem item) {
  final photo = item.photo;
  return RecipeEntry(
    id: item.id,
    title: item.title,
    tags: item.tags,
    createdAt: item.createdAt,
    updatedAt: item.updatedAt,
    lastViewedAt: item.lastViewedAt,
    lastCookedOn: switch (item.lastCookedOn) {
      null => null,
      final day => parseDay(day),
    },
    totalMinutes: item.totalMinutes,
    verdicts: [
      for (final verdict in item.verdicts ?? const <RecipeListVerdictDetail>[])
        if (mapVerdictKind(verdict.verdict) case final kind?)
          RecipeVerdict(
            eaterId: verdict.eaterId,
            eaterName: verdict.eaterName,
            kind: kind,
          ),
    ],
    cookbookIds: {...?item.cookbookIds},
    photoVersion: photo?.state == PhotoState.ready ? photo?.version : null,
  );
}

/// Reads a day of the server, such as "2026-12-20", as its midnight UTC.
DateTime parseDay(String day) => DateTime.parse('${day}T00:00:00Z');

/// Gives the verdict, or null for one a newer server has.
VerdictKind? mapVerdictKind(CookLogVerdictKind kind) => switch (kind) {
  CookLogVerdictKind.loved => VerdictKind.loved,
  CookLogVerdictKind.liked => VerdictKind.liked,
  CookLogVerdictKind.tolerated => VerdictKind.tolerated,
  CookLogVerdictKind.refused => VerdictKind.refused,
  _ => null,
};
