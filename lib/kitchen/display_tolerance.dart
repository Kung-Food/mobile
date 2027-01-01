import 'package:kung_food/kitchen/rational.dart';

/// The largest relative error a shown measure may have.
abstract final class DisplayTolerance {
  static final standard = Rational.fromInts(1, 20);

  /// For leavening and spices.
  static final strict = Rational.fromInts(3, 100);
}
