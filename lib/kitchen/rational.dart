/// An exact fraction, always in lowest terms with its denominator above zero.
class Rational implements Comparable<Rational> {
  /// Refuses a zero denominator.
  factory Rational(BigInt numerator, BigInt denominator) {
    if (denominator == BigInt.zero) {
      throw ArgumentError.value(denominator, 'denominator', 'is zero');
    }
    final divisor = numerator.gcd(denominator);
    final signed = denominator.isNegative ? -divisor : divisor;
    return Rational._(numerator ~/ signed, denominator ~/ signed);
  }

  /// A fraction of two small whole numbers, such as a measure of the kitchen.
  factory Rational.fromInts(int numerator, [int denominator = 1]) =>
      Rational(BigInt.from(numerator), BigInt.from(denominator));

  const Rational._(this.numerator, this.denominator);

  static final zero = Rational.fromInts(0);
  static final one = Rational.fromInts(1);

  final BigInt numerator;
  final BigInt denominator;

  int get sign => numerator.sign;

  Rational operator +(Rational other) => Rational(
    numerator * other.denominator + other.numerator * denominator,
    denominator * other.denominator,
  );

  Rational operator -(Rational other) => Rational(
    numerator * other.denominator - other.numerator * denominator,
    denominator * other.denominator,
  );

  Rational operator *(Rational other) =>
      Rational(numerator * other.numerator, denominator * other.denominator);

  /// The quotient. Refuses a divisor of zero.
  Rational divideBy(Rational other) =>
      Rational(numerator * other.denominator, denominator * other.numerator);

  bool operator <(Rational other) => compareTo(other) < 0;

  bool operator <=(Rational other) => compareTo(other) <= 0;

  bool operator >(Rational other) => compareTo(other) > 0;

  bool operator >=(Rational other) => compareTo(other) >= 0;

  @override
  int compareTo(Rational other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  @override
  bool operator ==(Object other) =>
      other is Rational &&
      other.numerator == numerator &&
      other.denominator == denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  @override
  String toString() =>
      denominator == BigInt.one ? '$numerator' : '$numerator/$denominator';
}
