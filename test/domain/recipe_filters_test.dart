import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/domain/verdict_kind.dart';

import '../support/build_entry.dart';

void main() {
  final soup = buildEntry(
    'Soup',
    minutes: 30,
    cooked: '2026-12-01',
    tags: ['Dinner', 'Crème'],
    cookbooks: {'winter'},
    verdicts: {'Sam': VerdictKind.loved, 'Robin': VerdictKind.liked},
  );
  final stew = buildEntry(
    'Stew',
    minutes: 60,
    tags: ['dinner'],
    cookbooks: {'winter', 'best'},
    verdicts: {'Sam': VerdictKind.liked, 'Robin': VerdictKind.tolerated},
  );
  final cake = buildEntry('Cake', tags: ['Baking']);
  final all = [soup, stew, cake];

  List<String> filter(RecipeFilters filters) =>
      listTitles(filters.filterRecipes(all));

  test('no filter keeps every recipe, and counts none on', () {
    expect(filter(const RecipeFilters()), ['Soup', 'Stew', 'Cake']);
    expect(const RecipeFilters().countOn, 0);
  });

  test('liked by takes recipes that all of those chosen liked or loved', () {
    expect(filter(const RecipeFilters(liked: {'id-Sam'})), ['Soup', 'Stew']);
    expect(filter(const RecipeFilters(liked: {'id-Sam', 'id-Robin'})), [
      'Soup',
    ]);
  });

  test('a time limit leaves out longer ones and ones with no time', () {
    expect(filter(const RecipeFilters(maxMinutes: 30)), ['Soup']);
    expect(filter(const RecipeFilters(maxMinutes: 60)), ['Soup', 'Stew']);
  });

  test('never cooked, cookbook and tags narrow the list together', () {
    expect(filter(const RecipeFilters(isNeverCooked: true)), ['Stew', 'Cake']);
    expect(filter(const RecipeFilters(cookbookId: 'winter')), ['Soup', 'Stew']);
    expect(filter(const RecipeFilters(tags: ['DINNER'])), ['Soup', 'Stew']);
    expect(filter(const RecipeFilters(tags: ['dinner', 'creme'])), ['Soup']);
    expect(filter(const RecipeFilters(isNeverCooked: true, tags: ['dinner'])), [
      'Stew',
    ]);
  });

  test('each filter on is counted, and each person and tag', () {
    const filters = RecipeFilters(
      liked: {'id-Sam', 'id-Robin'},
      maxMinutes: 30,
      isNeverCooked: true,
      cookbookId: 'winter',
      tags: ['dinner'],
    );
    expect(filters.countOn, 6);
  });

  test('a cookbook counts what it would show in place of the chosen one', () {
    const filters = RecipeFilters(cookbookId: 'best', maxMinutes: 60);
    expect(filters.countByCookbook(all), {'winter': 2, 'best': 1});
  });

  test('a tag counts what it would show on top of what is chosen', () {
    const filters = RecipeFilters(maxMinutes: 30);
    expect(filters.countByTag(all, ['Dinner', 'Baking', 'crème']), {
      'dinner': 1,
      'baking': 0,
      'creme': 1,
    });
  });

  test('a person and a tag are toggled, and at most 10 tags are chosen', () {
    var filters = const RecipeFilters().toggleLiked('a').toggleTag('Crème');
    expect(filters.liked, {'a'});
    expect(filters.toggleTag('creme').tags, isEmpty);
    expect(filters.toggleLiked('a').liked, isEmpty);
    for (var at = 0; at < 12; at++) {
      filters = filters.toggleTag('tag $at');
    }
    expect(filters.tags, hasLength(10));
  });

  test('one filter changes and the others stay', () {
    const filters = RecipeFilters(maxMinutes: 30, cookbookId: 'best');
    final changed = filters.changeNeverCooked(true).changeMaxMinutes(null);
    expect(
      (changed.maxMinutes, changed.cookbookId, changed.isNeverCooked),
      (null, 'best', true),
    );
    expect(changed.changeCookbook(null).cookbookId, isNull);
  });
}
