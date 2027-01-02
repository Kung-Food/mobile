import 'package:kung_food/domain/food_conflict.dart';
import 'package:kung_food/domain/search_words.dart';

/// One food that some people do not eat, for one reason.
class FoodWarning {
  const FoodWarning({
    required this.foodName,
    required this.eaterNames,
    required this.isAllergy,
  });

  final String foodName;
  final List<String> eaterNames;
  final bool isAllergy;
}

/// Gives one warning for each food and reason, allergies first, then by food,
/// with its eaters by name.
List<FoodWarning> listFoodWarnings(List<FoodConflict> conflicts) {
  final groups = <(bool, String), List<FoodConflict>>{};
  for (final conflict in conflicts) {
    (groups[(conflict.isAllergy, conflict.food)] ??= []).add(conflict);
  }
  int compareByName(String a, String b) =>
      foldForSearch(a).compareTo(foldForSearch(b));
  return [
    for (final group in groups.values)
      FoodWarning(
        foodName: group.first.foodName,
        eaterNames: [for (final conflict in group) conflict.eaterName]
          ..sort(compareByName),
        isAllergy: group.first.isAllergy,
      ),
  ]..sort(
    (a, b) => a.isAllergy == b.isAllergy
        ? compareByName(a.foodName, b.foodName)
        : a.isAllergy
        ? -1
        : 1,
  );
}
