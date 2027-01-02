/// A food of a recipe that a person does not eat.
class FoodConflict {
  const FoodConflict({
    required this.eaterName,
    required this.food,
    required this.foodName,
    required this.isAllergy,
  });

  final String eaterName;

  /// The food's id.
  final String food;

  final String foodName;
  final bool isAllergy;
}
