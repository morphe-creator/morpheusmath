int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final remainder = x % y;
    x = y;
    y = remainder;
  }
  return x == 0 ? 1 : x;
}

/// 미분 생성기와 독립 검산에서 함께 쓰는 기약분수.
class Rational implements Comparable<Rational> {
  Rational(int numerator, [int denominator = 1])
      : assert(denominator != 0),
        numerator = denominator < 0
            ? -numerator ~/ _gcd(numerator, denominator)
            : numerator ~/ _gcd(numerator, denominator),
        denominator = denominator.abs() ~/ _gcd(numerator, denominator);

  final int numerator;
  final int denominator;

  Rational operator +(Rational other) => Rational(
    numerator * other.denominator + other.numerator * denominator,
    denominator * other.denominator,
  );

  Rational operator -(Rational other) => Rational(
    numerator * other.denominator - other.numerator * denominator,
    denominator * other.denominator,
  );

  Rational operator *(Rational other) => Rational(
    numerator * other.numerator,
    denominator * other.denominator,
  );

  Rational operator /(Rational other) {
    if (other.numerator == 0) throw StateError('0으로 나눌 수 없습니다.');
    return Rational(
      numerator * other.denominator,
      denominator * other.numerator,
    );
  }

  Rational operator -() => Rational(-numerator, denominator);

  bool get isInteger => denominator == 1;
  double get value => numerator / denominator;

  @override
  int compareTo(Rational other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  @override
  bool operator ==(Object other) =>
      other is Rational &&
      numerator == other.numerator &&
      denominator == other.denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  @override
  String toString() =>
      denominator == 1 ? '$numerator' : '$numerator/$denominator';
}

/// 상수항부터 차례로 계수를 저장하는 작은 다항식 도구.
class Poly {
  Poly(Iterable<Rational> coefficients)
      : coefficients = _trim(coefficients.toList(growable: false));

  factory Poly.fromInts(Iterable<int> coefficients) =>
      Poly(coefficients.map((value) => Rational(value)));

  final List<Rational> coefficients;

  int get degree => coefficients.length - 1;

  Rational evaluate(Rational x) {
    var value = Rational(0);
    for (final coefficient in coefficients.reversed) {
      value = value * x + coefficient;
    }
    return value;
  }

  Poly derivative() {
    if (coefficients.length <= 1) return Poly.fromInts(const [0]);
    return Poly([
      for (var power = 1; power < coefficients.length; power++)
        coefficients[power] * Rational(power),
    ]);
  }

  List<int> integerRoots({int min = -20, int max = 20}) => [
    for (var x = min; x <= max; x++)
      if (evaluate(Rational(x)).numerator == 0) x,
  ];

  static List<Rational> _trim(List<Rational> source) {
    if (source.isEmpty) return [Rational(0)];
    var last = source.length - 1;
    while (last > 0 && source[last].numerator == 0) {
      last--;
    }
    return List<Rational>.unmodifiable(source.take(last + 1));
  }
}
