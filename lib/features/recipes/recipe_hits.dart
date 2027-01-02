import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/search_hit.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_hits.g.dart';

/// Gives what the typed text finds, with the text it is the answer to. The
/// hits are null with no search.
@riverpod
Stream<({String term, List<SearchHit>? hits})> recipeHits(
  Ref ref,
  Kitchen kitchen,
) async* {
  final term = ref.watch(
    recipeChoicesProvider(kitchen).select((choice) => choice.term),
  );
  if (term.isEmpty) {
    yield (term: term, hits: null);
    return;
  }
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchSearch(term).map((hits) => (term: term, hits: hits));
}
