import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/person.dart';
import 'package:kung_food/features/shared/kept_recipes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'person_colours.g.dart';

/// Gives everyone with a verdict on a recipe of the kitchen, by name.
@riverpod
List<Person> recipePeople(Ref ref, Kitchen kitchen) =>
    listPeople(ref.watch(keptCopyProvider(kitchen)).value?.recipes ?? const []);

/// Gives each person's colour, by eater id.
@riverpod
Map<String, int> personColours(Ref ref, Kitchen kitchen) {
  final people = ref.watch(recipePeopleProvider(kitchen));
  return {
    for (final person in people) person.id: chooseTone(people, person.id),
  };
}
