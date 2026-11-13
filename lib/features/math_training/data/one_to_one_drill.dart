import 'dart:math';

import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/one_to_one_practice.dart';

/// 함수2에서 숫자만 바꿔도 같은 판정이 유지되는 연습.
/// 통과용 60문항은 [OneToOneBank]에 두고, 여기 문항은 통과에 넣지 않는다.
class OneToOneDrill {
  OneToOneDrill._();

  static const _minus = '−';

  static List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) {
    final requested = OneToOnePractice.parseTypeIds(typeId);
    final ids = requested
        .where(OneToOnePractice.drillSourceIds.contains)
        .toList();
    final use = requested.isEmpty ? OneToOnePractice.drillSourceIds : ids;
    if (count <= 0 || use.isEmpty) return const [];
    final each = count ~/ use.length;
    final extra = count % use.length;
    final made = <MathProblem>[];
    for (var i = 0; i < use.length; i++) {
      made.addAll(_make(use[i], each + (i < extra ? 1 : 0), random));
    }
    return FunctionDefinitionBank.arrange(made, random);
  }

  static MathProblem? meaningPair(int x1, int x2, int value) {
    if (x1 == x2 || x1 < 0 || x2 < 0 || x1 > 9 || x2 > 9) return null;
    if (value < 0 || value > 9) return null;
    if ((x1 == 2 && x2 == 5 || x1 == 5 && x2 == 2) && value == 7) {
      return null;
    }
    final lo = x1 < x2 ? x1 : x2;
    final hi = x1 < x2 ? x2 : x1;
    return _item(
      typeId: 'meaning',
      stem:
          'f(${_n(lo)})=${_n(value)}, f(${_n(hi)})=${_n(value)}이고 '
          '${_n(lo)}≠${_n(hi)}${_banmalYa(_n(hi))}. 이 함수가 일대일이 아닌 이유로 옳은 것은?',
      options: [
        '서로 다른 x의 함숫값이 같아서',
        '함숫값이 ${_n(value)}${_iga(value)}라서',
        '함수가 아니어서',
        '공역을 다 채우지 못해서',
        '그래프가 곡선이라서',
      ],
      left: 'f(${_n(lo)})=f(${_n(hi)})',
      right:
          'f(${_n(lo)})=${_n(value)}, f(${_n(hi)})=${_n(value)}${_banmalYa(_n(value))}. '
          '${_n(lo)}${_gwa(lo)} ${_n(hi)}${_eun(hi)} 다른 x인데 함숫값이 같아. '
          '그래서 일대일이 아니야. 함숫값이 ${_n(value)}${_iga(value)}라는 사실만으로 '
          '일대일이 아닌 것은 아니야.',
    );
  }

  static MathProblem? arrowSameY(
    int x1,
    int x2,
    int x3,
    int shared,
    int other,
  ) {
    final xs = [x1, x2, x3];
    if (xs.toSet().length != 3 || xs.any((x) => x < 0 || x > 9)) return null;
    if (shared == other || shared < 0 || other < 0 || shared > 9 || other > 9) {
      return null;
    }
    xs.sort();
    return _item(
      typeId: 'arrow',
      stem:
          '화살표가 ${_n(xs[0])}→${_n(shared)}, ${_n(xs[1])}→${_n(shared)}, '
          '${_n(xs[2])}→${_n(other)}이고, 각 x의 화살표는 하나야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '함수이지만 일대일은 아니다. ${_n(shared)}${_eul(shared)} 두 x가 골랐다',
        '함수이고 일대일함수이다',
        '함수가 아니다. ${_n(shared)}${_iga(shared)} 두 번 나왔다',
        '함수가 아니다. 화살표가 x마다 하나다',
        '일대일이지만 함수는 아니다',
      ],
      left: '${_n(xs[0])}${_gwa(xs[0])} ${_n(xs[1])}의 값이 같아',
      right:
          '화살표는 x마다 하나야. 그래서 함수야. '
          '다만 f(${_n(xs[0])})=${_n(shared)}, f(${_n(xs[1])})=${_n(shared)}이고 '
          '${_n(xs[0])}≠${_n(xs[1])}${_ira(xs[1])} 일대일은 아니야.',
    );
  }

  static MathProblem? arrowTwoValues(int x, int y1, int y2, int x2, int y3) {
    if (x == x2 || x < 0 || x2 < 0 || x > 9 || x2 > 9) return null;
    if (y1 == y2 || y1 < 0 || y2 < 0 || y3 < 0 || y1 > 9 || y2 > 9 || y3 > 9) {
      return null;
    }
    if (x == 1 && y1 == 2 && y2 == 5 && x2 == 2 && y3 == 5) return null;
    return _item(
      typeId: 'arrow',
      stem:
          '화살표가 ${_n(x)}→${_n(y1)}, ${_n(x)}→${_n(y2)}, '
          '${_n(x2)}→${_n(y3)}${_banmalYa(_n(y3))}. 이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '함수가 아니다. x=${_n(x)}의 값이 둘이다',
        '함수이지만 일대일은 아니다',
        '함수이고 일대일함수이다',
        '함수이다. ${_n(y2)}${_iga(y2)} 두 번 나와도 된다',
        '일대일함수이다. 화살표가 세 개이다',
      ],
      left: 'x=${_n(x)}에서 화살표가 둘',
      right:
          'x=${_n(x)}에서 ${_n(y1)}${_euro(y1)}도 가고 ${_n(y2)}${_euro(y2)}도 가. '
          '한 x의 값이 둘이야. 그래서 함수가 아니야. '
          '함수가 아니므로 일대일함수도 아니야.',
    );
  }

  static MathProblem? arrowDistinct(
    int x1,
    int x2,
    int x3,
    int y1,
    int y2,
    int y3,
  ) {
    final xs = [x1, x2, x3];
    final ys = [y1, y2, y3];
    if (xs.toSet().length != 3 || ys.toSet().length != 3) return null;
    if (xs.any((n) => n < 0 || n > 9) || ys.any((n) => n < 0 || n > 9)) {
      return null;
    }
    final order = [0, 1, 2]..sort((a, b) => xs[a].compareTo(xs[b]));
    final sx = [for (final i in order) xs[i]];
    final sy = [for (final i in order) ys[i]];
    if (sx[0] == 1 &&
        sx[1] == 2 &&
        sx[2] == 3 &&
        sy[0] == 4 &&
        sy[1] == 5 &&
        sy[2] == 6) {
      return null;
    }
    return _item(
      typeId: 'arrow',
      stem:
          '화살표가 ${_n(sx[0])}→${_n(sy[0])}, ${_n(sx[1])}→${_n(sy[1])}, '
          '${_n(sx[2])}→${_n(sy[2])}이고, 각 x의 화살표는 하나야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '함수이고 일대일함수이다. y가 서로 다르다',
        '함수이지만 일대일은 아니다',
        '함수가 아니다. y가 셋이다',
        '함수가 아니다. x가 셋이다',
        '일대일이지만 함수는 아니다',
      ],
      left: 'y가 ${_n(sy[0])}, ${_n(sy[1])}, ${_n(sy[2])}${_euro(sy[2])} 서로 다름',
      right:
          'x는 ${_n(sx[0])}, ${_n(sx[1])}, ${_n(sx[2])}${_euro(sx[2])} 서로 다르고 '
          '값은 하나씩이야. '
          'y는 ${_n(sy[0])}, ${_n(sy[1])}, ${_n(sy[2])}${_euro(sy[2])} 서로 달라. '
          '그래서 함수이고 일대일함수야.',
    );
  }

  static MathProblem? lineMeetsOnce(int a, int b, int x) {
    if (a == 0 || a < -5 || a > 5 || b < -4 || b > 6 || x < -4 || x > 6) {
      return null;
    }
    if (a == -3 && b == 2) return null;
    final y = a * x + b;
    return _item(
      typeId: 'hline',
      stem:
          '실수 전체에서 f(x)=${_lin(a, b)}의 그래프와 가로선 y=${_n(y)}에 대한 '
          '설명으로 옳은 것은?',
      options: [
        'x=${_n(x)}에서 한 번만 만나므로 일대일함수이다',
        '가로선과 두 번 만나므로 일대일이 아니다',
        '기울기가 0이라 일대일이 아니다',
        '만나는 점이 있어 함수가 아니다',
        '공역을 다 채워야 일대일이다',
      ],
      left: '기울기 ${_n(a)}${_eun(a)} 0이 아님',
      right:
          'f(${_n(x)})=${_n(y)}${_banmalYa(_n(y))}. 기울기가 0이 아닌 일차식은 가로선과 한 번만 만나. '
          '그래서 일대일함수야.',
    );
  }

  static MathProblem? constantOverlap(int c) {
    if (c < 1 || c > 8 || c == 4) return null;
    return _item(
      typeId: 'hline',
      stem:
          '실수 전체에서 f(x)=${_n(c)}의 그래프와 가로선 y=${_n(c)}에 대한 '
          '설명으로 옳은 것은?',
      options: [
        '가로선과 겹치므로 함수이지만 일대일은 아니다',
        '가로선과 한 번만 만나므로 일대일함수이다',
        '겹치므로 함수가 아니다',
        '기울기가 0이 아니라서 일대일이다',
        '함숫값이 ${_n(c)}${_iga(c)}라서 일대일이다',
      ],
      left: 'f(0)=f(1)=${_n(c)}',
      right:
          'f(0)=${_n(c)}, f(1)=${_n(c)}${_banmalYa(_n(c))}. 가로선 y=${_n(c)}${_gwa(c)} 그래프가 겹쳐. '
          '서로 다른 x의 함숫값이 같아 일대일이 아니야. '
          '세로선은 한 번만 만나므로 함수야.',
    );
  }

  static MathProblem? parabolaMeets(int h, int gap) {
    if (gap < 1 || gap > 3 || h < -3 || h > 5) return null;
    if (h == 1 && gap == 1) return null;
    final leftX = h - gap;
    final rightX = h + gap;
    final y = gap * gap;
    final square = _square(h);
    return _item(
      typeId: 'hline',
      stem:
          'y=$square과 가로선 y=${_n(y)}${_iga(y)} 만나는 점에 대한 '
          '설명으로 옳은 것은?',
      options: [
        'x=${_n(leftX)}${_gwa(leftX)} x=${_n(rightX)}에서 만나므로 일대일이 아니다',
        '한 점에서만 만나므로 일대일함수이다',
        '두 점에서 만나므로 함수가 아니다',
        '꼭짓점이 있어 일대일함수이다',
        '함숫값이 ${_n(y)}${_iga(y)}라서 일대일이다',
      ],
      left: 'x=${_n(leftX)}, x=${_n(rightX)}',
      right:
          'x=${_n(leftX)}이면 $square=${_n(y)}이고, '
          'x=${_n(rightX)}에서도 ${_n(y)}${_banmalYa(_n(y))}. '
          '가로선이 두 점에서 만나므로 일대일이 아니야. '
          '세로선은 한 번만 만나므로 함수야.',
    );
  }

  static MathProblem? linearReason(int a, int b) {
    if (a == 0 || a < -5 || a > 5 || b < -4 || b > 6) return null;
    if (a == -2 && b == 5) return null;
    final f1 = a + b;
    final f2 = 2 * a + b;
    final formula = _lin(a, b);
    return _item(
      typeId: 'expr',
      stem:
          '실수 전체에서 f(x)=$formula${_afterFormula(formula)} '
          '일대일함수인 이유로 옳은 것은?',
      options: [
        '기울기가 0이 아니라서',
        '함숫값이 항상 양수라서',
        '그래프가 곡선이라서',
        '공역을 다 채워야 해서',
        '정의역이 실수 전체라서',
      ],
      left: 'f(1)=${_n(f1)}, f(2)=${_n(f2)}',
      right:
          'f(1)=${_n(f1)}, f(2)=${_n(f2)}${_banmalYa(_n(f2))}. '
          '기울기 ${_n(a)}${_eun(a)} 0이 아니므로 x가 다르면 함숫값도 달라. '
          '그래서 일대일함수야.',
    );
  }

  static MathProblem? absoluteReason(int center, int distance) {
    if (center < 1 || center > 7 || distance < 1 || distance > 4) return null;
    if (center == 3 && distance == 1) return null;
    final leftX = center - distance;
    final rightX = center + distance;
    return _item(
      typeId: 'expr',
      stem: '실수 전체에서 f(x)=|x${_shift(center)}|이 일대일이 아닌 이유로 옳은 것은?',
      options: [
        'f(${_n(leftX)})${_gwa(leftX)} f(${_n(rightX)})${_iga(rightX)} ${_n(distance)}${_copulaGi(distance)} 때문이다',
        '절대값이 있어 함수가 아니기 때문이다',
        '함숫값이 0 이상이기 때문이다',
        '그래프가 직선이기 때문이다',
        '정의역이 실수 전체이기 때문이다',
      ],
      left: 'f(${_n(leftX)})=f(${_n(rightX)})=${_n(distance)}',
      right:
          'f(${_n(leftX)})=${_n(distance)}, f(${_n(rightX)})=${_n(distance)}${_banmalYa(_n(distance))}. '
          '${_n(leftX)}${_gwa(leftX)} ${_n(rightX)}${_eun(rightX)} 다른 x인데 함숫값이 같아. '
          '그래서 일대일이 아니야.',
    );
  }

  static MathProblem? squareReason(int h) {
    if (h < -3 || h > 6 || h == 2) return null;
    final leftX = h - 1;
    final rightX = h + 1;
    final square = _square(h);
    return _item(
      typeId: 'expr',
      stem: '실수 전체에서 f(x)=$square이 일대일이 아닌 이유로 옳은 것은?',
      options: [
        'f(${_n(leftX)})${_gwa(leftX)} f(${_n(rightX)})${_iga(rightX)} 1${_copulaGi(1)} 때문이다',
        '제곱이라 함수가 아니기 때문이다',
        '함숫값이 0 이상이기 때문이다',
        '꼭짓점이 하나이기 때문이다',
        '정의역이 실수 전체이기 때문이다',
      ],
      left: 'f(${_n(leftX)})=f(${_n(rightX)})=1',
      right:
          'f(${_n(leftX)})=1, f(${_n(rightX)})=1이야. '
          '${_n(leftX)}${_gwa(leftX)} ${_n(rightX)}${_eun(rightX)} 다른 x인데 함숫값이 같아. '
          '그래서 일대일이 아니야.',
    );
  }

  static MathProblem? constantReason(int c) {
    if (c < 1 || c > 8 || c == 4 || c == 6) return null;
    return _item(
      typeId: 'expr',
      stem: '실수 전체에서 f(x)=${_n(c)}에 대한 설명으로 옳은 것은?',
      options: [
        '함수이지만 일대일함수는 아니다',
        '일대일함수이다. 식이 있다',
        '함수가 아니다. 상수이다',
        '계속 증가하므로 일대일이다',
        '함숫값이 ${_n(c)}${_iga(c)}라서 일대일이다',
      ],
      left: 'f(0)=f(1)=${_n(c)}',
      right:
          'f(0)=${_n(c)}, f(1)=${_n(c)}${_banmalYa(_n(c))}. x마다 값은 하나이므로 함수야. '
          '서로 다른 x의 함숫값이 같아 일대일은 아니야.',
    );
  }

  static MathProblem? rayOneToOne(int k) {
    if (k < 1 || k > 5) return null;
    return _item(
      typeId: 'domain',
      stem: 'f(x)=x²이고 정의역이 x≥${_n(k)}일 때, 이 함수에 대한 설명으로 옳은 것은?',
      options: [
        '일대일함수이다. ${_n(-k)}${_eun(-k)} 정의역에 없다',
        '일대일이 아니다. 제곱이라서',
        '함수가 아니다. 제곱이라서',
        '일대일이 아니다. f(0)=0이라서',
        '공역을 다 채워야 일대일이다',
      ],
      left: '${_n(-k)}${_eun(-k)} 범위 밖',
      right:
          'x≥${_n(k)}에서는 x가 커지면 x²도 커져. '
          '같은 제곱값을 내는 ${_n(-k)}${_eun(-k)} 이 범위 밖에 있어. '
          '그래서 일대일함수야.',
    );
  }

  static MathProblem? rayNot(int k) {
    if (k > -1 || k < -5 || k == -2) return null;
    final twin = -k;
    final value = k * k;
    return _item(
      typeId: 'domain',
      stem: 'f(x)=x²이고 정의역이 x≥${_n(k)}일 때, 이 함수에 대한 설명으로 옳은 것은?',
      options: [
        '일대일이 아니다. f(${_n(k)})=f(${_n(twin)})=${_n(value)}이고 ${_n(twin)}${_eun(twin)} 정의역에 있다',
        '일대일함수이다. 왼쪽이 잘려서',
        '함수가 아니다. 같은 값이 둘이라서',
        '일대일함수이다. 함숫값이 ${_n(value)}${_iga(value)}라서',
        '정의역이 실수가 아니라서 함수가 아니다',
      ],
      left: 'f(${_n(k)})=f(${_n(twin)})',
      right:
          'f(${_n(k)})=${_n(value)}, f(${_n(twin)})=${_n(value)}${_banmalYa(_n(value))}. '
          '${_n(twin)}${_eun(twin)} x≥${_n(k)}에 들어 있어. '
          '서로 다른 x의 함숫값이 같아 일대일이 아니야. '
          '값은 하나씩이라 함수야.',
    );
  }

  static MathProblem? decreasingInterval(int k) {
    if (k < 2 || k > 4) return null;
    final value = k * k;
    return _item(
      typeId: 'domain',
      stem: 'f(x)=x²이고 정의역이 ${_n(-k)}≤x≤0일 때, 이 함수에 대한 설명으로 옳은 것은?',
      options: [
        '일대일함수이다. 이 구간에서 x가 커지면 y는 줄어든다',
        '일대일이 아니다. 제곱이라서',
        '함수가 아니다. 구간이라서',
        '일대일이 아니다. 함숫값이 ${_n(value)}${_iga(value)}라서',
        '공역을 다 채워야 일대일이다',
      ],
      left: 'f(${_n(-k)})=${_n(value)}, f(0)=0',
      right:
          'f(${_n(-k)})=${_n(value)}, f(0)=0이야. '
          '이 구간에서 x가 커지면 x²은 줄어들어. '
          '${_n(k)}${_eun(k)} 정의역에 없어. 그래서 일대일함수야.',
    );
  }

  static MathProblem? increasingReason(int a, int b) {
    if (a < 1 || a > 5 || b < -4 || b > 6) return null;
    final f0 = b;
    final f1 = a + b;
    final formula = _lin(a, b);
    return _item(
      typeId: 'mono',
      stem:
          '실수 전체에서 f(x)=$formula${_afterFormula(formula)} '
          '일대일인 이유로 옳은 것은?',
      options: [
        'x가 커지면 함숫값도 커져서',
        '함숫값이 양수라서',
        '그래프가 직선이라서',
        '공역을 다 채워서',
        '정의역이 실수 전체라서',
      ],
      left: 'f(0)=${_n(f0)}, f(1)=${_n(f1)}',
      right:
          'f(0)=${_n(f0)}, f(1)=${_n(f1)}${_banmalYa(_n(f1))}. '
          '기울기 ${_n(a)}${_eun(a)} 양수야. '
          '정의역에서 계속 증가하므로 일대일이야. '
          '기울기 공식을 구하지 않아도 값이 한 방향으로 커지는지 보면 돼.',
    );
  }

  static MathProblem? decreasingReason(int a, int b) {
    if (a > -1 || a < -5 || b < -4 || b > 6) return null;
    if (a == -2 && b == 1) return null;
    if (a == -1 && b == 0) return null;
    final f0 = b;
    final f1 = a + b;
    final formula = _lin(a, b);
    return _item(
      typeId: 'mono',
      stem:
          '실수 전체에서 f(x)=$formula${_afterFormula(formula)} '
          '일대일인 이유로 옳은 것은?',
      options: [
        'x가 커지면 함숫값이 줄어들어서',
        '기울기가 음수라서 함수가 아니다',
        '함숫값이 음수라서',
        '그래프가 직선이라서',
        '계속 증가해서',
      ],
      left: 'f(0)=${_n(f0)}, f(1)=${_n(f1)}',
      right:
          'f(0)=${_n(f0)}, f(1)=${_n(f1)}${_banmalYa(_n(f1))}. f(1)이 f(0)보다 작아. '
          '정의역에서 계속 감소하므로 일대일이야.',
    );
  }

  static List<MathProblem> _make(String typeId, int count, Random random) {
    final made = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (made.length < count && guard < 400) {
      guard++;
      final item = _variant(typeId, random);
      if (item == null) continue;
      if (!seen.add(item.question)) continue;
      made.add(item);
    }
    return made;
  }

  static MathProblem? _variant(String typeId, Random random) {
    switch (typeId) {
      case 'meaning':
        final xs = _distinctInts(random, 2, 0, 8);
        return meaningPair(xs[0], xs[1], random.nextInt(8));
      case 'arrow':
        final xs = _distinctInts(random, 3, 0, 8);
        switch (random.nextInt(3)) {
          case 0:
            final ys = _distinctInts(random, 3, 0, 9);
            return arrowDistinct(xs[0], xs[1], xs[2], ys[0], ys[1], ys[2]);
          case 1:
            final shared = random.nextInt(8);
            var other = (shared + 3) % 8;
            return arrowSameY(xs[0], xs[1], xs[2], shared, other);
          default:
            final y1 = random.nextInt(7);
            var y2 = (y1 + 2) % 7;
            if (y2 == y1) y2 = (y1 + 1) % 7;
            final y3 = (y1 + 4) % 8;
            return arrowTwoValues(xs[0], y1, y2, xs[1], y3);
        }
      case 'hline':
        switch (random.nextInt(3)) {
          case 0:
            return lineMeetsOnce(
              _nonzero(random, -4, 4),
              random.nextInt(7) - 3,
              random.nextInt(7) - 3,
            );
          case 1:
            return constantOverlap(1 + random.nextInt(8));
          default:
            return parabolaMeets(random.nextInt(7) - 2, 1 + random.nextInt(3));
        }
      case 'expr':
        switch (random.nextInt(4)) {
          case 0:
            return linearReason(_nonzero(random, -5, 5), random.nextInt(7) - 3);
          case 1:
            return absoluteReason(1 + random.nextInt(6), 1 + random.nextInt(3));
          case 2:
            return squareReason(random.nextInt(8) - 2);
          default:
            return constantReason(1 + random.nextInt(8));
        }
      case 'domain':
        switch (random.nextInt(3)) {
          case 0:
            return rayOneToOne(1 + random.nextInt(4));
          case 1:
            return rayNot(-1 - random.nextInt(4));
          default:
            return decreasingInterval(2 + random.nextInt(3));
        }
      case 'mono':
        if (random.nextBool()) {
          return increasingReason(1 + random.nextInt(5), random.nextInt(7) - 3);
        }
        return decreasingReason(-1 - random.nextInt(4), random.nextInt(7) - 3);
      default:
        return null;
    }
  }

  static MathProblem? _item({
    required String typeId,
    required String stem,
    required List<String> options,
    required String left,
    required String right,
  }) {
    if (options.length != 5 || options.toSet().length != 5) return null;
    const banned = '단사|전사|전단사|onto|대응 기계|입력|출력|수평선|도함수|상자의 말|항등함수|일대일대응';
    final packed = '$stem\n$left\n$right\n${options.join('\n')}';
    if (RegExp(banned).hasMatch(packed)) return null;
    final buf = StringBuffer(stem.trimRight())
      ..writeln()
      ..writeln('(답: 번호만 1~5)');
    for (var i = 0; i < options.length; i++) {
      buf.writeln('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '1',
      explanation: DualPaneText.encode(left, right, polish: false),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      practiceTypeId: 'drill:$typeId',
    );
  }

  static int _nonzero(Random random, int min, int max) {
    var value = min + random.nextInt(max - min + 1);
    if (value == 0) value = min == 0 ? 1 : min;
    return value;
  }

  static List<int> _distinctInts(Random random, int count, int min, int max) {
    final pool = [for (var n = min; n <= max; n++) n]..shuffle(random);
    return pool.take(count).toList();
  }

  static String _n(int value) => value < 0 ? '$_minus${-value}' : '$value';

  static String _signed(int value) {
    if (value == 0) return '';
    if (value > 0) return '+$value';
    return '$_minus${-value}';
  }

  static String _shift(int h) => _signed(-h);

  static String _lin(int a, int b) {
    final slope = switch (a) {
      1 => 'x',
      -1 => '${_minus}x',
      _ => '${_n(a)}x',
    };
    return '$slope${_signed(b)}';
  }

  static String _square(int h) => h == 0 ? 'x²' : '(x${_shift(h)})²';

  static String _afterFormula(String formula) {
    final last = formula.substring(formula.length - 1);
    if (RegExp(r'[0-9]').hasMatch(last)) return _iga(int.parse(last));
    return '가';
  }

  static bool _batchim(int n) {
    final abs = n.abs();
    if (abs % 10 == 0) return true;
    return const {1, 3, 6, 7, 8}.contains(abs % 10);
  }

  static String _iga(int n) => _batchim(n) ? '이' : '가';

  static String _copulaGi(int n) => _batchim(n) ? '이기' : '기';

  static String _ira(int n) => _batchim(n) ? '이라' : '라';

  static String _eul(int n) => _batchim(n) ? '을' : '를';

  static String _gwa(int n) => _batchim(n) ? '과' : '와';

  static String _eun(int n) => _batchim(n) ? '은' : '는';

  static String _euro(int n) {
    final abs = n.abs();
    if (abs % 10 == 0 || abs % 10 == 3 || abs % 10 == 6) return '으로';
    return '로';
  }
}

String _banmalYa(String text) {
  final t = text.trimRight();
  if (t.isEmpty) return '이야';
  final c = t.codeUnitAt(t.length - 1);
  if (c >= 0xAC00 && c <= 0xD7A3) return (c - 0xAC00) % 28 == 0 ? '야' : '이야';
  final ch = t[t.length - 1].toLowerCase();
  if ('0136781lmnr'.contains(ch)) return '이야';
  return '야';
}
