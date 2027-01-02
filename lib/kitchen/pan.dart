import 'package:kung_food/kitchen/pan_shape.dart';
import 'package:kung_food/kitchen/pan_unit.dart';
import 'package:kung_food/kitchen/rational.dart';

/// A pan by its shape and size. A round pan's width and length are its
/// diameter, a square one's its side.
class Pan {
  const Pan._(this.shape, this.width, this.length, this.unit);

  const Pan.round(Rational diameter, PanUnit unit)
    : this._(PanShape.round, diameter, diameter, unit);

  const Pan.square(Rational side, PanUnit unit)
    : this._(PanShape.square, side, side, unit);

  const Pan.rectangle(Rational width, Rational length, PanUnit unit)
    : this._(PanShape.rectangle, width, length, unit);

  final PanShape shape;
  final Rational width;
  final Rational length;
  final PanUnit unit;
}
