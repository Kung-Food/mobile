import 'package:kung_food/kitchen/rational.dart';

/// What the typed entries of a way to scale come to.
sealed class ScalingResult {
  const ScalingResult();
}

/// Nothing to say yet.
final class ScalingIdle extends ScalingResult {
  const ScalingIdle();
}

/// The amount or a pan does not read.
final class ScalingInvalid extends ScalingResult {
  const ScalingInvalid();
}

/// What one weighs does not read.
final class ScalingInvalidEach extends ScalingResult {
  const ScalingInvalidEach();
}

/// Past 100 times the recipe, or under a hundredth of it.
final class ScalingOutOfRange extends ScalingResult {
  const ScalingOutOfRange();
}

/// A factor to scale by, and a simple multiplier close to it to offer.
final class ScalingReady extends ScalingResult {
  const ScalingReady(this.factor, [this.offer]);

  final Rational factor;
  final Rational? offer;

  @override
  bool operator ==(Object other) =>
      other is ScalingReady && other.factor == factor && other.offer == offer;

  @override
  int get hashCode => Object.hash(factor, offer);

  @override
  String toString() => 'ready $factor, offer $offer';
}
