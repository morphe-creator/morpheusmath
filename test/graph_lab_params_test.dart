import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_math_text.dart';

void main() {
  test('a, b, c는 0.5 단위로 움직인다', () {
    final p = const GraphLabParams(a: 1, b: 1, c: 0);
    final next = p.copyWith(a: snapHalf(p.a - 0.5), b: snapHalf(p.b + 0.5));
    expect(next.a, 0.5);
    expect(next.b, 1.5);
    expect(next.equation(GraphLabKind.linear), 'y = 0.5x + 1.5');
  });

  test('계수 a는 ±1/4를 지나고 0.5는 소수로 남는다', () {
    expect(stepGraphLabA(1, -1), 0.5);
    expect(stepGraphLabA(0.5, -1), 0.25);
    expect(stepGraphLabA(0.25, -1), 0);
    expect(stepGraphLabA(0, -1), -0.25);
    expect(stepGraphLabA(-0.25, -1), -0.5);
    expect(stepGraphLabA(-0.5, -1), -1);
    expect(stepGraphLabA(0.5, 1), 1);
    expect(stepGraphLabA(0.25, 1), 0.5);
    expect(stepGraphLabA(-3, -1), -3);
    expect(stepGraphLabA(3, 1), 3);
    expect(graphNum(0.25), '1/4');
    expect(graphNum(-0.25), '−1/4');
    expect(graphNum(0.5), '0.5');
    expect(graphNum(-1.5), '−1.5');
    expect(graphNum(0.75), '3/4');

    const quarter = GraphLabParams(a: 0.25, b: 1);
    expect(quarter.equation(GraphLabKind.linear), 'y = (1/4)x + 1');
    const neg = GraphLabParams(a: -0.25, b: -0.5);
    expect(neg.equation(GraphLabKind.linear), 'y = −(1/4)x − 0.5');
    const rational = GraphLabParams(
      a: 0.25,
      rationalShape: RationalShape.basic,
    );
    expect(rational.equation(GraphLabKind.rational), 'y = (1/4)/x');
  });

  test('0.5 계수는 식에서 1x가 아니라 0.5x로 쓴다', () {
    const p = GraphLabParams(
      a: 0.5,
      b: -0.5,
      c: 1,
      quadShape: QuadraticShape.standard,
    );
    expect(p.equation(GraphLabKind.linear), 'y = 0.5x − 0.5');
    expect(p.equation(GraphLabKind.quadratic), contains('0.5x²'));
  });

  test('유리함수 기본식은 원점 점근선, 점근선식은 p·q로 민다', () {
    const basic = GraphLabParams(a: 2, rationalShape: RationalShape.basic);
    expect(basic.eval(GraphLabKind.rational, 2), 1);
    expect(basic.eval(GraphLabKind.rational, 0).isNaN, isTrue);
    expect(basic.equation(GraphLabKind.rational), 'y = 2/x');

    const moved = GraphLabParams(
      a: 2,
      p: 1,
      q: 3,
      rationalShape: RationalShape.asymptote,
    );
    expect(moved.eval(GraphLabKind.rational, 2), 5);
    expect(moved.eval(GraphLabKind.rational, 1).isNaN, isTrue);
    expect(moved.rationalPole, 1);
    expect(moved.rationalLevel, 3);
    expect(moved.equation(GraphLabKind.rational), contains('x − 1'));
  });

  test('유리함수 일반형은 a, b, c, d로 계산하고 점근선을 구한다', () {
    const general = GraphLabParams(
      a: 1,
      b: 1,
      c: 1,
      d: 2,
      rationalShape: RationalShape.general,
    );
    expect(general.equation(GraphLabKind.rational), 'y = (x + 1)/(x + 2)');
    expect(general.eval(GraphLabKind.rational, 0), closeTo(0.5, 1e-9));
    expect(general.eval(GraphLabKind.rational, -2).isNaN, isTrue);
    expect(general.rationalPole, -2);
    expect(general.rationalLevel, 1);
    expect(
      general.insights(GraphLabKind.rational).join('\n'),
      contains('ad − bc'),
    );
  });

  test('무리함수 시작점식은 (p,q)에서 시작하고, 풀어쓴 식은 정의역을 따른다', () {
    const start = GraphLabParams(
      a: 1,
      p: 2,
      q: -1,
      radicalShape: RadicalShape.start,
    );
    expect(start.eval(GraphLabKind.radical, 2), -1);
    expect(start.eval(GraphLabKind.radical, 1).isNaN, isTrue);
    expect(start.equation(GraphLabKind.radical), contains('√(x − 2)'));

    const expanded = GraphLabParams(
      a: 1,
      b: 1,
      c: 4,
      q: 0,
      radicalShape: RadicalShape.expanded,
    );
    expect(expanded.radicalStartX, -4);
    expect(expanded.eval(GraphLabKind.radical, -4), 0);
    expect(expanded.eval(GraphLabKind.radical, -5).isNaN, isTrue);
  });

  test('유리·무리 예측 문항이 비어 있지 않다', () {
    expect(graphPredictBank(GraphLabKind.rational), isNotEmpty);
    expect(graphPredictBank(GraphLabKind.radical), isNotEmpty);
  });

  test('지수함수는 (0,1)을 지나고, 밑이 ½이면 감소한다', () {
    const p = GraphLabParams(a: 2, shiftShape: ExpLogShape.basic);
    expect(p.eval(GraphLabKind.exponential, 0), closeTo(1, 1e-9));
    expect(p.eval(GraphLabKind.exponential, 2), closeTo(4, 1e-9));
    const half = GraphLabParams(a: 0.5, shiftShape: ExpLogShape.basic);
    expect(half.eval(GraphLabKind.exponential, 1), closeTo(0.5, 1e-9));
    expect(
      half.eval(GraphLabKind.exponential, 2),
      lessThan(half.eval(GraphLabKind.exponential, 1)),
    );
    expect(p.equation(GraphLabKind.exponential), 'y = 2ˣ');
  });

  test('로그함수는 (1,0)을 지나고 x≤0에서 그리지 않는다', () {
    const p = GraphLabParams(a: 2, shiftShape: ExpLogShape.basic);
    expect(p.eval(GraphLabKind.log, 1), closeTo(0, 1e-9));
    expect(p.eval(GraphLabKind.log, 8), closeTo(3, 1e-9));
    expect(p.eval(GraphLabKind.log, 0).isNaN, isTrue);
    expect(p.eval(GraphLabKind.log, -1).isNaN, isTrue);
    final shifted = p.copyWith(p: 3, q: 1, shiftShape: ExpLogShape.shifted);
    expect(shifted.eval(GraphLabKind.log, 3).isNaN, isTrue);
    expect(shifted.eval(GraphLabKind.log, 4), closeTo(1, 1e-9));
    expect(graphPredictBank(GraphLabKind.exponential), isNotEmpty);
    expect(graphPredictBank(GraphLabKind.log), isNotEmpty);
  });

  test('삼각함수 진폭·주기와 tan 점근선', () {
    const s = GraphLabParams(
      a: 2,
      b: 1,
      trigKind: TrigKind.sin,
      trigShape: TrigShape.phase,
    );
    expect(s.eval(GraphLabKind.trig, 0), closeTo(0, 1e-9));
    expect(s.eval(GraphLabKind.trig, math.pi / 2), closeTo(2, 1e-9));
    expect(s.trigPeriodKo, '2π');
    expect(s.equation(GraphLabKind.trig), contains('sin'));

    const t = GraphLabParams(
      a: 1,
      b: 1,
      trigKind: TrigKind.tan,
      trigShape: TrigShape.phase,
    );
    expect(t.eval(GraphLabKind.trig, math.pi / 2).isNaN, isTrue);
    expect(t.tanPoles(-4, 4), isNotEmpty);
    expect(graphPredictBank(GraphLabKind.trig), isNotEmpty);
  });

  test('연구소에 처음 들어가면 허브 미리보기와 같은 식이다', () {
    expect(
      graphLabOpening(GraphLabKind.linear).equation(GraphLabKind.linear),
      'y = x + 1',
    );
    expect(
      graphLabOpening(GraphLabKind.quadratic).quadShape,
      QuadraticShape.vertex,
    );
    expect(graphLabOpening(GraphLabKind.exponential).a, 2);
    expect(graphLabOpening(GraphLabKind.log).a, 2);
    expect(graphLabOpening(GraphLabKind.trig).trigKind, TrigKind.sin);
    expect(graphLabOpening(GraphLabKind.trig).b, 1);
    expect(
      graphLabOpening(GraphLabKind.absolute).equation(GraphLabKind.absolute),
      'y = |x|',
    );
  });

  test('절댓값은 꼭짓점에서 꺾이고 양쪽 기울기가 반대다', () {
    const p = GraphLabParams(a: 2, p: 1, q: -1);
    expect(p.eval(GraphLabKind.absolute, 1), -1);
    expect(p.eval(GraphLabKind.absolute, 3), 3);
    expect(p.eval(GraphLabKind.absolute, 0), 1);
    expect(p.equation(GraphLabKind.absolute), 'y = 2|(x − 1)| − 1');
    expect(p.insights(GraphLabKind.absolute).join('\n'), contains('기울기 −2'));
  });

  test('지수와 로그는 y=x 대칭인 역함수다', () {
    const exp = GraphLabParams(
      a: 2,
      p: 1,
      q: 3,
      shiftShape: ExpLogShape.shifted,
    );
    final inv = exp.inverseCurve(GraphLabKind.exponential)!;
    expect(inv.kind, GraphLabKind.log);
    expect(exp.eval(GraphLabKind.exponential, 2), 5);
    expect(inv.params.eval(GraphLabKind.log, 5), closeTo(2, 1e-9));

    const basic = GraphLabParams(a: 2, shiftShape: ExpLogShape.basic);
    final back = basic.inverseCurve(GraphLabKind.exponential)!;
    expect(back.params.shiftShape, ExpLogShape.basic);
    expect(back.params.eval(GraphLabKind.log, 4), closeTo(2, 1e-9));

    final round = back.params.inverseCurve(GraphLabKind.log)!;
    expect(round.kind, GraphLabKind.exponential);
    expect(round.params.eval(GraphLabKind.exponential, 2), closeTo(4, 1e-9));
  });

  test('삼차 b, 무리의 왼쪽 열림, tan, 풀어쓴 위상, 절댓값 예측이 있다', () {
    String id(GraphLabKind kind, String name) =>
        graphPredictBank(kind).firstWhere((e) => e.id == name).id;
    expect(id(GraphLabKind.cubic, 'C6'), 'C6');
    expect(id(GraphLabKind.radical, 'I6'), 'I6');
    expect(id(GraphLabKind.trig, 'T7'), 'T7');
    expect(id(GraphLabKind.trig, 'T8'), 'T8');
    expect(id(GraphLabKind.trig, 'T9'), 'T9');
    expect(graphPredictBank(GraphLabKind.absolute).map((e) => e.id), [
      'A1',
      'A2',
      'A3',
      'A4',
    ]);
    expect(graphPredictBank(GraphLabKind.circle).map((e) => e.id), [
      'O1',
      'O2',
      'O3',
      'O4',
      'O5',
    ]);
    for (final kind in GraphLabKind.values) {
      for (final item in graphPredictBank(kind)) {
        expect(item.choices.length, greaterThanOrEqualTo(3));
        expect(item.answerIndex, inInclusiveRange(0, item.choices.length - 1));
        expect(item.kind, kind, reason: item.id);
        expect(item.prompt, startsWith('이 기본형에서'));
        expect(graphLabForm(kind, item.before), isNotEmpty);
      }
    }
    const bent = GraphLabParams(a: 1, b: -3);
    expect(
      bent.insights(GraphLabKind.cubic).join('\n'),
      contains('변곡점의 x좌표는 1'),
    );
  });

  test('예측 정답이 혼자 가장 긴 보기인 비율은 연구소마다 30% 이하', () {
    for (final kind in GraphLabKind.values) {
      final items = graphPredictBank(kind);
      var longest = 0;
      for (final item in items) {
        final len = item.choices[item.answerIndex].length;
        final answerIsLongest = item.choices.asMap().entries.every(
          (entry) => entry.key == item.answerIndex || entry.value.length < len,
        );
        if (answerIsLongest) longest++;
      }
      expect(
        longest / items.length,
        lessThanOrEqualTo(0.30),
        reason: '${kind.name} $longest/${items.length}',
      );
    }
  });

  test('기호 분수는 화면에서 슬래시 분수로 읽힌다', () {
    expect(GraphLabMathText.prepare('½ˣ'), '(1/2)ˣ');
    expect(GraphLabMathText.prepare('밑을 ½, 2'), '밑을 1/2, 2');
    expect(GraphLabMathText.prepare('y=½'), 'y=1/2');
    expect(GraphLabMathText.prepare('log_{½}'), 'log_{1/2}');
    expect(GraphLabMathText.prepare('y = 1/x'), 'y = 1/x');
  });

  test('원의 방정식은 표준형과 일반형을 오간다', () {
    final open = graphLabOpening(GraphLabKind.circle);
    expect(open.equation(GraphLabKind.circle), 'x² + y² = 4');
    expect(open.eval(GraphLabKind.circle, 0), 2);
    expect(open.eval(GraphLabKind.circle, 2), 0);
    expect(open.eval(GraphLabKind.circle, 3).isNaN, isTrue);
    expect(graphLabForm(GraphLabKind.circle, open), '(x − p)² + (y − q)² = r²');

    final general = open.asCircleGeneralFromStandard;
    expect(general.equation(GraphLabKind.circle), 'x² + y² − 4 = 0');
    expect(general.circleGeometry!.cx, 0);
    expect(general.circleGeometry!.r, 2);
    final back = general.asCircleStandardFromGeneral;
    expect(back.equation(GraphLabKind.circle), 'x² + y² = 4');

    const moved = GraphLabParams(
      a: -2,
      b: 0,
      c: -4,
      circleShape: CircleShape.general,
    );
    expect(moved.circleGeometry!.cx, 1);
    expect(moved.circleGeometry!.r, closeTo(math.sqrt(5), 1e-9));
    expect(moved.eval(GraphLabKind.circle, 1), closeTo(math.sqrt(5), 1e-9));

    const empty = GraphLabParams(
      a: 0,
      b: 0,
      c: 2,
      circleShape: CircleShape.general,
    );
    expect(empty.circleGeometry, isNull);
    expect(empty.eval(GraphLabKind.circle, 0).isNaN, isTrue);
    expect(
      empty.asCircleStandardFromGeneral.equation(GraphLabKind.circle),
      'x² + y² = 4',
    );
  });
}
