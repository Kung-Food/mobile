import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/food_conflict.dart';
import 'package:kung_food/domain/food_warning.dart';

void main() {
  FoodConflict conflict(String eater, String food, {required bool isAllergy}) =>
      FoodConflict(
        eaterName: eater,
        food: food.toLowerCase(),
        foodName: food,
        isAllergy: isAllergy,
      );

  List<(bool, String, String)> list(List<FoodConflict> conflicts) => [
    for (final warning in listFoodWarnings(conflicts))
      (warning.isAllergy, warning.foodName, warning.eaterNames.join(',')),
  ];

  test('allergies come first, then foods by name, whatever order they came '
      'in', () {
    expect(
      list([
        conflict('Robin', 'Mushroom', isAllergy: false),
        conflict('Sam', 'Soy', isAllergy: true),
        conflict('Ada', 'Olive', isAllergy: false),
        conflict('Sam', 'Egg', isAllergy: true),
      ]),
      [
        (true, 'Egg', 'Sam'),
        (true, 'Soy', 'Sam'),
        (false, 'Mushroom', 'Robin'),
        (false, 'Olive', 'Ada'),
      ],
    );
  });

  test('the people of one food and reason share a warning, by name', () {
    expect(
      list([
        conflict('Sam', 'Peanut', isAllergy: true),
        conflict('robin', 'Peanut', isAllergy: true),
        conflict('Ada', 'Peanut', isAllergy: true),
        conflict('Robin', 'Peanut', isAllergy: false),
      ]),
      [(true, 'Peanut', 'Ada,robin,Sam'), (false, 'Peanut', 'Robin')],
    );
  });
}
