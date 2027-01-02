import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

/// How a weight on hand reaches a line written as a count or a volume.
sealed class WeightBridge {
  const WeightBridge();
}

/// No weight is on hand, or the line is a weight itself.
final class NoBridge extends WeightBridge {
  const NoBridge();
}

/// The line's own weight, and how it reads in the chosen unit.
final class LineWeightBridge extends WeightBridge {
  const LineWeightBridge(this.grams, this.text, {required this.isEstimate});

  final Rational grams;
  final String text;
  final bool isEstimate;
}

/// What one of the line's measure weighs has to be asked for.
final class AskedWeightBridge extends WeightBridge {
  const AskedWeightBridge(this.per);

  /// The line's unit, null for a count.
  final Unit? per;
}
