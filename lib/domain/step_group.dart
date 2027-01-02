import 'package:kung_food/domain/recipe_step.dart';

/// Steps that belong together.
class StepGroup {
  const StepGroup({this.name, this.steps = const []});

  final String? name;
  final List<RecipeStep> steps;
}
