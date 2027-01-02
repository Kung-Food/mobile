import 'package:kung_food/domain/anchor_scaling.dart';
import 'package:kung_food/domain/pan_reading.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/kitchen/anchor_scale.dart';
import 'package:kung_food/kitchen/pan_scale.dart';

/// Works out the scale from the recipe's pan to yours, both as typed.
ScalingResult computePanScaling(String recipeText, String yoursText) {
  final recipe = readPan(recipeText);
  if (yoursText.trim().isEmpty) {
    return recipe != null || recipeText.trim().isEmpty
        ? const ScalingIdle()
        : const ScalingInvalid();
  }
  final yours = readPan(yoursText);
  final factor = recipe == null || yours == null
      ? null
      : PanScale.calculateFactor(recipe, yours);
  if (factor == null) return const ScalingInvalid();
  if (!isWithinScaleLimits(factor)) return const ScalingOutOfRange();
  return ScalingReady(factor, AnchorScale.offerMultiplier(factor));
}
