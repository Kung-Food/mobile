import 'package:kung_food/kitchen/displayed_quantity.dart';

/// A line's amount in the weight view. An estimate from USDA's average weights
/// is marked with a leading "~".
class WeightViewAmount {
  const WeightViewAmount(this.shown, {required this.isEstimate});

  final DisplayedQuantity shown;
  final bool isEstimate;

  String get text => isEstimate ? '~${shown.text}' : shown.text;
}
