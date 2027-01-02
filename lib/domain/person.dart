import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/search_words.dart';

/// Someone with a verdict on a recipe.
class Person {
  const Person({required this.id, required this.name});

  final String id;
  final String name;
}

/// How many colours people have.
const personTones = 6;

/// Lists everyone with a verdict on some recipe, by name.
List<Person> listPeople(List<RecipeEntry> recipes) {
  final names = {
    for (final recipe in recipes)
      for (final verdict in recipe.verdicts) verdict.eaterId: verdict.eaterName,
  };
  return [
    for (final MapEntry(key: id, value: name) in names.entries)
      Person(id: id, name: name),
  ]..sort((a, b) {
    final byName = foldForSearch(a.name).compareTo(foldForSearch(b.name));
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });
}

/// Chooses a person's colour: their place among the people's ids, going round
/// the colours.
int chooseTone(List<Person> people, String id) {
  final ids = [for (final person in people) person.id]..sort();
  final place = ids.indexOf(id);
  return place < 0 ? 0 : place % personTones;
}
