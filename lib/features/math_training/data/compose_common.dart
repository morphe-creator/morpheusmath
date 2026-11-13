import 'package:morpheusmath/features/math_training/data/practice_core.dart';

/// 일차식 f(x)=ax+b. 28~30 생성기가 함께 쓴다.
class Lf {
  const Lf(this.a, this.b);
  final int a;
  final int b;

  int at(int x) => a * x + b;

  String get s => GenKit.lin(a, b);

  /// this∘inner: (this∘inner)(x)=this(inner(x)).
  Lf after(Lf inner) => Lf(a * inner.a, a * inner.b + b);

  /// 역함수의 값. 정수로 떨어질 때만 돌려 준다.
  int? inv(int y) => a != 0 && (y - b) % a == 0 ? (y - b) ~/ a : null;

  /// f⁻¹(x)의 식. 분수는 (x−b)/a 꼴로 쓴다.
  String get invS {
    if (a == 1 || a == -1) return GenKit.lin(a, -b * a);
    if (a > 0) return b == 0 ? 'x/$a' : '(x${GenKit.signed(-b)})/$a';
    return b == 0
        ? '−x/${-a}'
        : '(${GenKit.lin(-1, b)})/${-a}';
  }

  @override
  bool operator ==(Object other) => other is Lf && other.a == a && other.b == b;

  @override
  int get hashCode => a * 1000 + b;
}

String fnLine(String name, Lf f) => '$name(x)=${f.s}';