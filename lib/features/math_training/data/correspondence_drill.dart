import 'dart:math';

import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/domain/correspondence_practice.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수3에서 숫자만 바꿔도 같은 판정이 유지되는 연습.
/// 통과용 60문항은 [CorrespondenceBank]에 두고, 여기 문항은 통과에 넣지 않는다.
class CorrespondenceDrill {
  CorrespondenceDrill._();

  static const _minus = '−';

  static List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) {
    final requested = CorrespondencePractice.parseTypeIds(typeId);
    final ids = requested
        .where(CorrespondencePractice.drillSourceIds.contains)
        .toList();
    final use = requested.isEmpty
        ? CorrespondencePractice.drillSourceIds
        : ids;
    if (count <= 0 || use.isEmpty) return const [];
    final each = count ~/ use.length;
    final extra = count % use.length;
    final made = <MathProblem>[];
    for (var i = 0; i < use.length; i++) {
      made.addAll(_make(use[i], each + (i < extra ? 1 : 0), random));
    }
    return FunctionDefinitionBank.arrange(made, random);
  }

  /// 정의역 두 점, 공역 두 점이 빠짐없이 갈라지면 일대일대응이다.
  static MathProblem? filledPair(int x1, int x2, int y1, int y2) {
    if (!_smallDistinct([x1, x2]) || !_smallDistinct([y1, y2])) return null;
    final xs = [x1, x2]..sort();
    final ys = [y1, y2]..sort();
    if (xs[0] == 1 && xs[1] == 2 && ys[0] == 4 && ys[1] == 5) return null;
    final lo = x1 < x2 ? x1 : x2;
    final hi = x1 < x2 ? x2 : x1;
    final yLo = x1 < x2 ? y1 : y2;
    final yHi = x1 < x2 ? y2 : y1;
    final range = '{${_n(ys[0])},${_n(ys[1])}}';
    return _item(
      typeId: 'meaning',
      stem:
          '정의역이 {${_n(xs[0])},${_n(xs[1])}}이고 공역이 $range이며 '
          'f(${_n(lo)})=${_n(yLo)}, f(${_n(hi)})=${_n(yHi)}${_banmalYa(_n(yHi))}. '
          '이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. 치역이 $range이다',
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 공역이 둘이다',
        '치역이 정의역이다',
        '일대일이 아니므로 일대일대응이 아니다',
      ],
      left: '치역 $range = 공역',
      right:
          'f(${_n(lo)})=${_n(yLo)}, f(${_n(hi)})=${_n(yHi)}${_banmalYa(_n(yHi))}. '
          'x마다 값은 하나이고 함숫값이 서로 달라. '
          '치역이 공역과 같으므로 일대일대응이야.',
    );
  }

  /// 일대일이어도 공역에 남은 원소가 있으면 일대일대응이 아니다.
  static MathProblem? missingValue(int x1, int x2, int y1, int y2, int extra) {
    if (!_smallDistinct([x1, x2])) return null;
    if (!_smallDistinct([y1, y2, extra])) return null;
    final xs = [x1, x2]..sort();
    if (xs[0] == 1 &&
        xs[1] == 2 &&
        {y1, y2, extra}.containsAll({4, 5, 6}) &&
        extra == 6) {
      return null;
    }
    final lo = x1 < x2 ? x1 : x2;
    final hi = x1 < x2 ? x2 : x1;
    final yLo = x1 < x2 ? y1 : y2;
    final yHi = x1 < x2 ? y2 : y1;
    final ys = [y1, y2, extra]..sort();
    return _item(
      typeId: 'meaning',
      stem:
          '정의역이 {${_n(xs[0])},${_n(xs[1])}}이고 '
          '공역이 {${_n(ys[0])},${_n(ys[1])},${_n(ys[2])}}이며 '
          'f(${_n(lo)})=${_n(yLo)}, f(${_n(hi)})=${_n(yHi)}${_banmalYa(_n(yHi))}. '
          '이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일함수이지만 일대일대응은 아니다. ${_n(extra)}${_iga(extra)} 치역에 없다',
        '일대일대응이다. y가 서로 다르다',
        '함수가 아니다. ${_n(extra)}${_iga(extra)} 남았다',
        '치역이 공역과 같다',
        '일대일이 아니다. y가 둘이다',
      ],
      left: '${_n(extra)}${_iga(extra)} 치역에 없음',
      right:
          'f(${_n(lo)})=${_n(yLo)}, f(${_n(hi)})=${_n(yHi)}${_banmalYa(_n(yHi))}. '
          '함숫값이 서로 달라 일대일이야. '
          '${_n(extra)}${_eun(extra)} 함숫값으로 나오지 않아. '
          '그래서 일대일대응은 아니야.',
    );
  }

  /// 한 x에서 화살표가 둘이면 함수가 아니다.
  static MathProblem? arrowNotFunction(int x, int y1, int y2, int x2, int y3) {
    if (x == x2 || !_inRange(x) || !_inRange(x2)) return null;
    if (y1 == y2 || !_inRange(y1) || !_inRange(y2) || !_inRange(y3)) {
      return null;
    }
    if (x == 1 && y1 == 2 && y2 == 5 && x2 == 2 && y3 == 5) return null;
    if (x == 1 && y1 == 5 && y2 == 2 && x2 == 2 && y3 == 5) return null;
    return _item(
      typeId: 'arrow',
      stem:
          '화살표가 ${_n(x)}→${_n(y1)}, ${_n(x)}→${_n(y2)}, '
          '${_n(x2)}→${_n(y3)}${_banmalYa(_n(y3))}. 이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '함수가 아니다. x=${_n(x)}의 값이 둘이다',
        '함수이지만 일대일대응은 아니다',
        '함수이고 일대일대응이다',
        '함수이다. ${_n(y2)}${_iga(y2)} 두 번 나와도 된다',
        '일대일대응이다. 화살표가 세 개이다',
      ],
      left: 'x=${_n(x)}에서 화살표가 둘',
      right:
          'x=${_n(x)}에서 ${_n(y1)}${_euro(y1)}도 가고 ${_n(y2)}${_euro(y2)}도 가. '
          '한 x의 값이 둘이야. 그래서 함수가 아니야. '
          '함수가 아니므로 일대일대응도 아니야.',
    );
  }

  /// 기울기가 0이 아닌 일차식은 실수 전체에서 일대일대응이다.
  static MathProblem? linearBijection(int slope, int intercept) {
    if (slope == 0 || slope.abs() > 5 || intercept.abs() > 6) return null;
    const bank = {
      '2,1',
      '-2,5',
      '3,1',
      '5,0',
      '-4,3',
      '-1,0',
      '1,0',
    };
    if (bank.contains('$slope,$intercept')) return null;
    final f1 = slope + intercept;
    final f2 = 2 * slope + intercept;
    final formula = _lin(slope, intercept);
    return _item(
      typeId: 'range',
      stem:
          'f(x)=$formula 를 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. 치역이 실수 전체이다',
        '일대일이지만 치역이 실수 전체가 아니다',
        '함수가 아니다. 기울기가 있다',
        '치역이 {${_n(f1)}}이다',
        '일대일이 아니다. 일차식이다',
      ],
      left: 'f(1)=${_n(f1)}, f(2)=${_n(f2)}',
      right:
          'f(1)=${_n(f1)}, f(2)=${_n(f2)}${_banmalYa(_n(f2))}. '
          '기울기가 0이 아니라 일대일이야. '
          '어떤 실수를 골라도 그 값이 나오는 x가 있어 치역이 실수 전체야. '
          '공역과 같으므로 일대일대응이야.',
    );
  }

  /// 함숫값이 항상 같으면 함수이지만 일대일대응은 아니다.
  static MathProblem? constantNot(int value) {
    if (!_inRange(value) || value == 4 || value == 5 || value == 6) {
      return null;
    }
    return _item(
      typeId: 'expr',
      stem:
          'f(x)=${_n(value)} 를 실수 전체에서 실수 전체로 보낼 때, '
          '이 함수에 대한 설명으로 옳은 것은?',
      options: [
        '함수이지만 일대일대응은 아니다. 치역은 {${_n(value)}}이다',
        '일대일대응이다. 값이 하나로 정해진다',
        '함수가 아니다. 상수이다',
        '치역이 실수 전체이다',
        '일대일함수이다. 값이 하나다',
      ],
      left: 'f(0)=f(1)=${_n(value)}',
      right:
          'f(0)=${_n(value)}, f(1)=${_n(value)}${_banmalYa(_n(value))}. '
          'x마다 값은 하나이므로 함수야. '
          '서로 다른 x의 함숫값이 같고, 치역은 {${_n(value)}}이야. '
          '일대일대응은 아니야.',
    );
  }

  /// x≥h에서 (x−h)²는 0 이상으로 일대일대응이다. h=0인 x²는 고정 문항에 있다.
  static MathProblem? shiftedSquare(int shift) {
    if (shift < 1 || shift > 6) return null;
    final outside = shift - 1;
    return _item(
      typeId: 'codomain',
      stem:
          'f(x)=(x${_shift(shift)})²이고 정의역이 x≥${_n(shift)}, '
          '공역이 0 이상인 실수일 때, 이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. ${_n(outside)}${_eun(outside)} 정의역에 없고 치역이 공역과 같다',
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 정의역을 잘랐다',
        '치역이 실수 전체이다',
        '일대일이 아니다. 제곱이다',
      ],
      left: 'x≥${_n(shift)}에서 증가',
      right:
          '${_n(outside)}${_eun(outside)} 정의역에 없어. '
          '이 범위에서 x가 커지면 함숫값도 커져 일대일이야. '
          '0 이상인 수가 모두 나오므로 치역이 공역과 같아. 일대일대응이야.',
    );
  }

  /// 정의역이 공역보다 적으면 일대일대응이 될 수 없다.
  static MathProblem? countHole(int domainCount, int codomainCount) {
    if (domainCount < 2 ||
        codomainCount < 2 ||
        domainCount > 8 ||
        codomainCount > 8 ||
        domainCount >= codomainCount) {
      return null;
    }
    if ((domainCount == 3 && codomainCount == 4) ||
        (domainCount == 2 && codomainCount == 4)) {
      return null;
    }
    return _item(
      typeId: 'count',
      stem:
          '유한집합에서 정의역의 원소가 ${_n(domainCount)}개, '
          '공역의 원소가 ${_n(codomainCount)}개일 때 옳은 것은?',
      options: [
        '일대일대응이 될 수 없다. 공역의 하나가 반드시 빠진다',
        '함수가 될 수 없다. 개수가 다르다',
        '개수만 다르면 언제나 일대일대응이다',
        '일대일이면 반드시 일대일대응이다',
        '공역이 더 크면 일대일이 될 수 없다',
      ],
      left: '화살표 ${_n(domainCount)}개, 공역 ${_n(codomainCount)}개',
      right:
          '함숫값은 많아야 ${_n(domainCount)}개야. '
          '공역의 원소가 ${_n(codomainCount)}개이면 하나는 함숫값으로 나오지 않아. '
          '그래서 일대일대응이 될 수 없어. 함수는 될 수 있어.',
    );
  }

  static List<MathProblem> _make(String typeId, int count, Random random) {
    final made = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (made.length < count && guard < 500) {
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
        final ys = _distinctInts(random, 3, 0, 9);
        if (random.nextBool()) {
          return filledPair(xs[0], xs[1], ys[0], ys[1]);
        }
        return missingValue(xs[0], xs[1], ys[0], ys[1], ys[2]);
      case 'arrow':
        final xs = _distinctInts(random, 3, 0, 8);
        final ys = _distinctInts(random, 4, 0, 9);
        switch (random.nextInt(3)) {
          case 0:
            return _arrowFill(xs[0], xs[1], xs[2], ys[0], ys[1], ys[2]);
          case 1:
            return _arrowMiss(
              'arrow',
              xs[0],
              xs[1],
              xs[2],
              ys[0],
              ys[1],
              ys[2],
              ys[3],
            );
          default:
            return arrowNotFunction(xs[0], ys[0], ys[1], xs[1], ys[2]);
        }
      case 'range':
        switch (random.nextInt(3)) {
          case 0:
            return linearBijection(
              _nonzero(random, -5, 5),
              random.nextInt(9) - 4,
            );
          case 1:
            return _linearFinite(
              _nonzero(random, -4, 4),
              random.nextInt(7) - 3,
              _distinctInts(random, 3, 0, 6),
            );
          default:
            return _cube(1 + random.nextInt(3));
        }
      case 'expr':
        switch (random.nextInt(3)) {
          case 0:
            return _whyLinear(_nonzero(random, -5, 5), random.nextInt(7) - 3);
          case 1:
            return constantNot(random.nextInt(10));
          default:
            return _translate(random.nextBool() ? 2 + random.nextInt(3) : -2 - random.nextInt(3));
        }
      case 'codomain':
        if (random.nextBool()) {
          return shiftedSquare(1 + random.nextInt(4));
        }
        final xs = _distinctInts(random, 3, 0, 8);
        final ys = _distinctInts(random, 4, 1, 9);
        return _arrowMiss(
          'codomain',
          xs[0],
          xs[1],
          xs[2],
          ys[0],
          ys[1],
          ys[2],
          ys[3],
        );
      case 'count':
        switch (random.nextInt(3)) {
          case 0:
            final small = 2 + random.nextInt(3);
            return countHole(small, small + 2 + random.nextInt(3));
          case 1:
            return _countOverflow(4 + random.nextInt(3), 2 + random.nextInt(2));
          default:
            return _countEqual(2 + random.nextInt(3) * 2);
        }
      default:
        return null;
    }
  }

  static MathProblem? _arrowFill(
    int x1,
    int x2,
    int x3,
    int y1,
    int y2,
    int y3,
  ) {
    if (!_smallDistinct([x1, x2, x3]) || !_smallDistinct([y1, y2, y3])) {
      return null;
    }
    final xs = [x1, x2, x3]..sort();
    final ys = [y1, y2, y3]..sort();
    if (xs.join() == '123' && ys.join() == '456') return null;
    final pairs = [x1, x2, x3].asMap().entries.map((e) {
      final y = [y1, y2, y3][e.key];
      return '${_n(e.value)}→${_n(y)}';
    }).toList();
    final range = '{${_n(ys[0])},${_n(ys[1])},${_n(ys[2])}}';
    return _item(
      typeId: 'arrow',
      stem:
          '정의역 {${_n(xs[0])},${_n(xs[1])},${_n(xs[2])}}, 공역 $range이고 '
          '화살표가 ${pairs.join(', ')}${_banmalYa(pairs.join(', '))}. 각 x의 화살표는 하나야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. 치역이 $range이다',
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. y가 셋이다',
        '치역이 정의역이다',
        '일대일이 아니다. 화살표가 셋이다',
      ],
      left: '치역 $range = 공역',
      right:
          'x는 ${_n(xs[0])}, ${_n(xs[1])}, ${_n(xs[2])}${_euro(xs[2])} 서로 다르고 값은 하나씩이야. '
          'y도 서로 다르므로 일대일이야. '
          '치역이 공역과 같아 일대일대응이야.',
    );
  }

  static MathProblem? _arrowMiss(
    String typeId,
    int x1,
    int x2,
    int x3,
    int y1,
    int y2,
    int y3,
    int extra,
  ) {
    if (!_smallDistinct([x1, x2, x3]) || !_smallDistinct([y1, y2, y3, extra])) {
      return null;
    }
    if ({x1, x2, x3}.containsAll({1, 2, 3}) &&
        {y1, y2, y3}.containsAll({4, 5, 6}) &&
        extra == 7) {
      return null;
    }
    if ({x1, x2, x3}.containsAll({1, 2, 3}) &&
        {y1, y2, y3}.containsAll({4, 5, 7}) &&
        extra == 6) {
      return null;
    }
    final ys = [y1, y2, y3, extra]..sort();
    return _item(
      typeId: typeId,
      stem:
          '화살표 ${_n(x1)}→${_n(y1)}, ${_n(x2)}→${_n(y2)}, ${_n(x3)}→${_n(y3)}에서 '
          '각 x의 화살표는 하나이고 공역이 '
          '{${_n(ys[0])},${_n(ys[1])},${_n(ys[2])},${_n(ys[3])}}일 때, 옳은 것은?',
      options: [
        '일대일은 그대로이고 일대일대응은 아니다. ${_n(extra)}${_iga(extra)} 치역에 없다',
        '공역이 커져도 일대일대응은 그대로이다',
        '함수가 아니게 된다',
        '일대일이 아니게 된다',
        '치역이 공역과 같아진다',
      ],
      left: '${_n(extra)}${_iga(extra)} 치역에 없음',
      right:
          '화살표는 x마다 하나이고 y는 ${_n(y1)}, ${_n(y2)}, ${_n(y3)}${_euro(y3)} 서로 달라. '
          '일대일은 그대로야. '
          '${_n(extra)}${_eun(extra)} 함숫값으로 나오지 않아. '
          '공역만 커져 일대일대응은 아니야.',
    );
  }

  static MathProblem? _linearFinite(int slope, int intercept, List<int> xs) {
    if (slope == 0 || xs.toSet().length != 3) return null;
    xs.sort();
    if (slope == 2 && intercept == 1 && xs.join() == '123') return null;
    final values = [for (final x in xs) slope * x + intercept];
    if (values.toSet().length != 3) return null;
    final shown = values.map(_n).join(', ');
    return _item(
      typeId: 'range',
      stem:
          'f(x)=${_lin(slope, intercept)}이고 정의역이 '
          '{${_n(xs[0])},${_n(xs[1])},${_n(xs[2])}}, 공역이 실수 전체일 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일이지만 일대일대응은 아니다. 치역은 {$shown}이다',
        '일대일대응이다. 일차식이다',
        '함수가 아니다. 정의역이 유한이다',
        '치역이 실수 전체이다',
        '일대일이 아니다. 값이 셋이다',
      ],
      left: '치역 {$shown}',
      right:
          '함숫값은 $shown${_banmalYa(shown)}. 함숫값이 서로 달라 일대일이야. '
          '치역은 공역인 실수 전체와 달라. 일대일대응은 아니야.',
    );
  }

  static MathProblem? _cube(int shift) {
    if (shift < 1 || shift > 4) return null;
    final leftX = shift - 1;
    final rightX = shift + 1;
    return _item(
      typeId: 'range',
      stem:
          'f(x)=(x${_shift(shift)})³을 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. x가 커지면 y도 커지고 치역이 실수 전체이다',
        '곡선이라 일대일대응이 아니다',
        '일대일이지만 음수는 안 나온다',
        '함수가 아니다. 세제곱이다',
        '치역이 0 이상이다',
      ],
      left: 'f(${_n(leftX)})=${_n(-1)}, f(${_n(rightX)})=1',
      right:
          'f(${_n(leftX)})=${_n(-1)}, f(${_n(rightX)})=1이야. '
          'x가 커지면 함숫값도 커져 일대일이야. '
          '음수와 양수가 모두 나오므로 치역이 실수 전체야. 일대일대응이야. '
          '곡선이라는 이유만으로 일대일대응이 아닌 것은 아니야.',
    );
  }

  static MathProblem? _whyLinear(int slope, int intercept) {
    if (slope == 0 || slope.abs() > 5 || intercept.abs() > 5) return null;
    if (slope == -2 && intercept == 5) return null;
    final formula = _lin(slope, intercept);
    final f1 = slope + intercept;
    final f2 = 2 * slope + intercept;
    return _item(
      typeId: 'expr',
      stem:
          'f(x)=$formula 를 실수 전체에서 실수 전체로 보낼 때, '
          '일대일대응인 이유로 옳은 것은?',
      options: [
        '기울기가 0이 아니고 치역이 실수 전체라서',
        '함숫값이 항상 양수라서',
        '그래프가 곡선이라서',
        '공역을 다 채우지 않아도 되어서',
        '정의역이 한 점이라서',
      ],
      left: 'f(1)=${_n(f1)}, f(2)=${_n(f2)}',
      right:
          'f(1)=${_n(f1)}, f(2)=${_n(f2)}${_banmalYa(_n(f2))}. 기울기가 0이 아니라 일대일이야. '
          '일차식의 치역은 실수 전체라 공역과 같아. 일대일대응이야.',
    );
  }

  static MathProblem? _translate(int shift) {
    if (shift == 0 || shift.abs() > 6) return null;
    final f1 = 1 + shift;
    final fNeg = -1 + shift;
    return _item(
      typeId: 'expr',
      stem:
          'f(x)=x${_signed(shift)} 를 실수 전체에서 실수 전체로 보낼 때, '
          '이 함수에 대한 설명으로 옳은 것은?',
      options: [
        '일대일대응이다. 치역이 실수 전체이다',
        '일대일이지만 치역이 0 이상이다',
        '함수가 아니다. 상수항이 있다',
        '치역이 {${_n(f1)}}이다',
        '일대일이 아니다. 함숫값이 옮겨진다',
      ],
      left: 'f(1)=${_n(f1)}, f(${_n(-1)})=${_n(fNeg)}',
      right:
          'f(1)=${_n(f1)}, f(${_n(-1)})=${_n(fNeg)}${_banmalYa(_n(fNeg))}. '
          '서로 다른 x의 함숫값이 달라. '
          '어떤 실수도 그 값에서 ${_n(shift.abs())}만큼 옮겨 나오므로 '
          '치역이 실수 전체야. 일대일대응이야.',
    );
  }

  static MathProblem? _countOverflow(int domainCount, int codomainCount) {
    if (domainCount <= codomainCount || domainCount > 8 || codomainCount < 2) {
      return null;
    }
    if (domainCount == 4 && codomainCount == 3) return null;
    return _item(
      typeId: 'count',
      stem:
          '유한집합에서 정의역의 원소가 ${_n(domainCount)}개, '
          '공역의 원소가 ${_n(codomainCount)}개일 때 옳은 것은?',
      options: [
        '일대일이 될 수 없어 일대일대응도 될 수 없다',
        '함수가 될 수 없다. 개수가 다르다',
        '치역이 공역과 같으면 일대일대응이다',
        '개수가 달라도 일대일대응이 될 수 있다',
        '공역이 더 적으면 치역이 공역보다 크다',
      ],
      left: 'x ${_n(domainCount)}개, 공역 ${_n(codomainCount)}개',
      right:
          'x가 ${_n(domainCount)}개이고 함숫값이 들어갈 자리가 '
          '${_n(codomainCount)}개야. '
          '서로 다른 x 중 적어도 둘은 같은 함숫값을 가져. '
          '일대일이 될 수 없고, 일대일대응도 될 수 없어.',
    );
  }

  static MathProblem? _countEqual(int count) {
    if (count < 2 || count > 8 || count == 3 || count == 5) return null;
    return _item(
      typeId: 'count',
      stem:
          '유한집합에서 정의역과 공역이 각각 ${_n(count)}개이고 '
          '그 함수가 일대일함수일 때, 옳은 것은?',
      options: [
        '일대일이면 치역도 공역과 같아 일대일대응이다',
        '개수가 같아도 일대일대응은 아니다',
        '함수가 아니다. 개수가 같다',
        '치역이 공역보다 크다',
        '일대일이면 공역의 하나가 남는다',
      ],
      left: '개수가 같고 일대일',
      right:
          '일대일이면 함숫값이 ${_n(count)}개로 서로 달라. '
          '공역도 ${_n(count)}개이므로 치역이 공역과 같아. '
          '그래서 일대일대응이야. 개수만 같다고 일대일대응인 것은 아니야.',
    );
  }

  static MathProblem? _item({
    required String typeId,
    required String stem,
    required List<String> options,
    required String left,
    required String right,
  }) {
    if (options.length != 5 || options.toSet().length != 5) return null;
    if (!RegExp(r'(야|어|아|해|돼|와|워|져|봐)\.').hasMatch(right)) return null;
    const banned =
        '단사|전사|전단사|onto|대응 기계|입력|출력|수평선|도함수|상자의 말|항등함수|상수함수|역함수';
    final packed = '$stem\n$left\n$right\n${options.join('\n')}';
    if (RegExp(banned).hasMatch(packed)) return null;
    if (packed.contains('f⁻')) return null;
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

  static bool _inRange(int value) => value >= 0 && value <= 9;

  static bool _smallDistinct(List<int> values) =>
      values.toSet().length == values.length && values.every(_inRange);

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

  static bool _batchim(int n) {
    final abs = n.abs();
    if (abs % 10 == 0) return true;
    return const {1, 3, 6, 7, 8}.contains(abs % 10);
  }

  static String _iga(int n) => _batchim(n) ? '이' : '가';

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
