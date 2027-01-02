import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_verdict.dart';
import 'package:kung_food/domain/verdict_kind.dart';

/// Makes a recipe of the list, named for its title, with what a test says.
RecipeEntry buildEntry(
  String title, {
  String? id,
  List<String> tags = const [],
  String created = '2026-01-01',
  String? updated,
  String? viewed,
  String? cooked,
  int? minutes,
  Map<String, VerdictKind> verdicts = const {},
  Set<String> cookbooks = const {},
}) => RecipeEntry(
  id: id ?? title,
  title: title,
  tags: tags,
  createdAt: DateTime.parse('${created}T00:00:00Z'),
  updatedAt: updated == null ? null : DateTime.parse('${updated}T00:00:00Z'),
  lastViewedAt: viewed == null ? null : DateTime.parse('${viewed}T00:00:00Z'),
  lastCookedOn: cooked == null ? null : DateTime.parse('${cooked}T00:00:00Z'),
  totalMinutes: minutes,
  verdicts: [
    for (final MapEntry(key: name, value: kind) in verdicts.entries)
      RecipeVerdict(eaterId: 'id-$name', eaterName: name, kind: kind),
  ],
  cookbookIds: cookbooks,
);

/// Gives the names of recipes, in their order.
List<String> listTitles(List<RecipeEntry> recipes) => [
  for (final recipe in recipes) recipe.title,
];
