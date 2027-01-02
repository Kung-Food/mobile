import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/kitchen/rational.dart';

/// The scale and units a recipe is shown in.
class ScaleChoice {
  const ScaleChoice(this.scale, this.view);

  /// Above zero.
  final Rational scale;

  final AmountView view;

  @override
  bool operator ==(Object other) =>
      other is ScaleChoice && other.scale == scale && other.view == view;

  @override
  int get hashCode => Object.hash(scale, view);

  @override
  String toString() => '$scale ${view.name}';
}

final _keptScale = RegExp(r'^([1-9]\d{0,29})(?:/([1-9]\d{0,29}))?$');

/// Reads a kept scale, such as "3/2", or gives null for one that does not read
/// or is not above zero.
Rational? readScale(String text) {
  final match = _keptScale.firstMatch(text);
  return match == null
      ? null
      : Rational(BigInt.parse(match[1]!), BigInt.parse(match[2] ?? '1'));
}
