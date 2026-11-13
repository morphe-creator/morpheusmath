import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/domain/polynomial_graph_lab.dart';

void main() {
  group('계수 입력 읽기', () {
    test('정수·소수·분수를 읽는다', () {
      expect(parseGraphLabCoefficient('2').value, 2);
      expect(parseGraphLabCoefficient('-0.5').value, -0.5);
      expect(parseGraphLabCoefficient(' .25 ').value, 0.25);
      expect(parseGraphLabCoefficient('+3').value, 3);
      expect(parseGraphLabCoefficient('3/4').value, 0.75);
      expect(parseGraphLabCoefficient('-1/2').value, -0.5);
      expect(parseGraphLabCoefficient('−1/2').value, -0.5, reason: '유니코드 마이너스');
      expect(parseGraphLabCoefficient('- 1 / 2').value, -0.5);
      expect(parseGraphLabCoefficient('(−1/2)').value, -0.5);
      expect(parseGraphLabCoefficient('1/3').value, closeTo(1 / 3, 1e-12));
    });

    test('잘못된 입력은 안내 문구로 막는다', () {
      for (final bad in ['', '   ', 'abc', '1/', '/2', '1/2/3', '--1', '1..5', '2x']) {
        final r = parseGraphLabCoefficient(bad);
        expect(r.ok, isFalse, reason: '"$bad"');
        expect(r.error, isNotEmpty, reason: '"$bad"');
      }
      expect(parseGraphLabCoefficient('1/0').error, contains('분모'));
      expect(parseGraphLabCoefficient('1/').error, contains('분모'));
      expect(parseGraphLabCoefficient('abc').error, contains('분수'));
      expect(parseGraphLabCoefficient('21').error, contains('20'));
      expect(parseGraphLabCoefficient('-20.5').ok, isFalse);
      expect(parseGraphLabCoefficient('20').value, 20);
    });

    test('최고차항 0은 막고 나머지 계수의 0은 받는다', () {
      for (final zero in ['0', '0.0', '-0', '0/5']) {
        final r = parseGraphLabCoefficient(
          zero,
          mustBeNonZero: true,
          zeroMessage: '최고차항은 0이 될 수 없어요.',
        );
        expect(r.ok, isFalse, reason: zero);
        expect(r.error, '최고차항은 0이 될 수 없어요.');
      }
      expect(parseGraphLabCoefficient('0').value, 0);
    });
  });

  group('식 표기', () {
    test('graphLabExactNum은 직접 입력한 수를 잘라 먹지 않는다', () {
      expect(graphLabExactNum(2), '2');
      expect(graphLabExactNum(0.5), '0.5');
      expect(graphLabExactNum(-0.25), '−1/4');
      expect(graphLabExactNum(1 / 3), '1/3');
      expect(graphLabExactNum(-2 / 3), '−2/3');
      expect(graphLabExactNum(5 / 3), '5/3');
      expect(graphLabExactNum(0.35), '0.35');
      expect(graphLabExactNum(0.1), '0.1');
      expect(graphLabExactNum(1.414213), '1.414');
    });

    test('다항식은 위첨자로 쓰고 1과 0 항을 줄인다', () {
      expect(graphLabPolyBody([1, 0, -3, 2]), 'x³ − 3x + 2');
      expect(graphLabPolyBody([-1, 0, 0, 0]), '−x³');
      expect(graphLabPolyBody([1, 0, -2, 0, 0]), 'x⁴ − 2x²');
      expect(graphLabPolyBody([2, -1, 0, 1, -4]), '2x⁴ − x³ + x − 4');
      expect(graphLabPolyBody([1 / 3, 0, 0, 0]), '(1/3)x³');
      expect(graphLabPolyBody([-0.5, 0, 1 / 4, 0]), '−0.5x³ + (1/4)x');
      expect(graphLabPolyBody([0, 0, 0]), '0');
      expect(graphLabPolyBody([1, 0, -3, 2]), isNot(contains('^')));
    });

    test('삼차·사차 식에도 같은 표기를 쓴다', () {
      const cubic = GraphLabParams(a: 1, b: -3);
      expect(cubic.equation(GraphLabKind.cubic), 'y = x³ − 3x²');
      const frac = GraphLabParams(a: 1, c: 1 / 3);
      expect(frac.equation(GraphLabKind.cubic), 'y = x³ + (1/3)x');
      const quartic = GraphLabParams(a: 1, c: -2);
      expect(quartic.equation(GraphLabKind.quartic), 'y = x⁴ − 2x²');
      const full = GraphLabParams(a: -1, b: 2, c: 0, d: 1, e: -4);
      expect(full.equation(GraphLabKind.quartic), 'y = −x⁴ + 2x³ + x − 4');
    });
  });

  group('도함수와 극값', () {
    test('도함수 계수', () {
      expect(graphLabPolyDerivative([1, 0, -3, 2]), [3, 0, -3]);
      expect(graphLabPolyDerivative([1, 0, -2, 0, 0]), [4, 0, -4, 0]);
      expect(graphLabPolyBody(graphLabPolyDerivative([1, 0, -3, 2])), '3x² − 3');
    });

    test('실근: 중근과 서로 다른 근', () {
      final r = graphLabPolyRealRoots([1, 0, -3, 2]);
      expect(r.length, 2);
      expect(r[0], closeTo(-2, 1e-7));
      expect(r[1], closeTo(1, 1e-7));
      expect(graphLabPolyRealRoots([1, 0, 1]), isEmpty);
      expect(graphLabPolyRealRoots([4, 0, -4, 0]).length, 3);
    });

    test('삼차 x³ − 3x : 극대 (−1, 2), 극소 (1, −2)', () {
      final e = graphLabExtrema([1, 0, -3, 0]);
      expect(e.length, 2);
      expect(e[0].x, closeTo(-1, 1e-7));
      expect(e[0].y, closeTo(2, 1e-7));
      expect(e[0].isMax, isTrue);
      expect(e[1].x, closeTo(1, 1e-7));
      expect(e[1].y, closeTo(-2, 1e-7));
      expect(e[1].isMax, isFalse);
    });

    test('a가 음수면 극대·극소 순서가 바뀐다', () {
      final e = graphLabExtrema([-1, 0, 3, 0]);
      expect(e.length, 2);
      expect(e[0].isMax, isFalse);
      expect(e[1].isMax, isTrue);
    });

    test('x³ 는 f′(0)=0 이어도 극값이 없다', () {
      expect(graphLabExtrema([1, 0, 0, 0]), isEmpty);
      expect(graphLabPolyRealRoots([3, 0, 0]).length, 1);
      final lines = graphLabDerivativeLines([1, 0, 0, 0]).join('\n');
      expect(lines, contains('부호가 바뀌지 않아'));
    });

    test('실근이 없는 도함수는 늘 증가한다', () {
      expect(graphLabExtrema([1, 0, 3, 0]), isEmpty);
      final lines = graphLabDerivativeLines([1, 0, 3, 0]).join('\n');
      expect(lines, contains('늘 증가'));
    });

    test('사차 x⁴ − 2x² 는 W꼴: 극소 둘, 극대 하나', () {
      final e = graphLabExtrema([1, 0, -2, 0, 0]);
      expect(e.map((p) => p.isMax), [false, true, false]);
      expect(e[0].x, closeTo(-1, 1e-7));
      expect(e[1].x, closeTo(0, 1e-7));
      expect(e[2].x, closeTo(1, 1e-7));
      expect(e[0].y, closeTo(-1, 1e-7));
      expect(e[1].y, closeTo(0, 1e-7));
    });

    test('사차 x⁴ + 2x² 는 극소 하나뿐', () {
      final e = graphLabExtrema([1, 0, 2, 0, 0]);
      expect(e.length, 1);
      expect(e.single.isMax, isFalse);
      expect(e.single.x, closeTo(0, 1e-7));
    });

    test('4x⁴ − x³ 처럼 비대칭이어도 부호 변화만 극값으로 센다', () {
      // f′ = 16x³ − 3x² = x²(16x − 3): x=0 은 중근(부호 불변), x=3/16 만 극소.
      final e = graphLabExtrema([4, -1, 0, 0, 0]);
      expect(e.length, 1);
      expect(e.single.isMax, isFalse);
      expect(e.single.x, closeTo(3 / 16, 1e-7));
    });

    test('변곡점의 x좌표', () {
      expect(graphLabInflectionXs([1, -3, 0, 0]).single, closeTo(1, 1e-7));
      expect(graphLabInflectionXs([1, 0, 0, 0]).single, closeTo(0, 1e-7));
      expect(graphLabInflectionXs([1, 0, -2, 0, 0]).length, 2);
    });

    test('설명 줄: 도함수 식, 극대·극소 점, 변곡점 용어 안내', () {
      final lines = graphLabDerivativeLines([1, 0, -3, 0]);
      final text = lines.join('\n');
      expect(lines.first, contains('f′(x) = 3x² − 3'));
      expect(text, contains('극대'));
      expect(text, contains('(−1, 2)'));
      expect(text, contains('극소'));
      expect(text, contains('(1, −2)'));
      expect(text, contains('변곡점'));
      expect(text, contains('교과서 용어는 아니지만'));
      expect(text, isNot(contains('^')));
    });
  });

  group('사차함수 연구소 모델', () {
    test('값·계수·시작식', () {
      const p = GraphLabParams(a: 1, c: -2);
      expect(p.eval(GraphLabKind.quartic, 2), 8);
      expect(p.eval(GraphLabKind.quartic, 1), -1);
      expect(p.polyCoeffs(GraphLabKind.quartic), [1, 0, -2, 0, 0]);
      expect(p.polyCoeffs(GraphLabKind.cubic), [1, 0, -2, 0]);
      expect(p.polyCoeffs(GraphLabKind.linear), isEmpty);
      final open = graphLabOpening(GraphLabKind.quartic);
      expect(open, p);
      expect(open.equation(GraphLabKind.quartic), 'y = x⁴ − 2x²');
      expect(GraphLabKind.quartic.titleKo, '사차함수 연구소');
      expect(GraphLabKindX.polynomials, contains(GraphLabKind.quartic));
      expect(
        graphLabForm(GraphLabKind.quartic, open),
        'y = ax⁴ + bx³ + cx² + dx + e',
      );
    });

    test('e가 같은지 비교와 copyWith에 들어간다', () {
      const p = GraphLabParams(a: 1);
      expect(p.copyWith(e: 2).e, 2);
      expect(p.copyWith(e: 2) == p, isFalse);
      expect(p.copyWith(e: 2) == const GraphLabParams(a: 1, e: 2), isTrue);
    });

    test('a = 0 이면 사차함수가 아니라고 알려 준다', () {
      const p = GraphLabParams(a: 0, c: -2);
      expect(p.insights(GraphLabKind.quartic).join('\n'), contains('사차함수가 아닙니다'));
    });

    test('예측 문제 6개가 있고 규칙을 지킨다', () {
      final bank = graphPredictBank(GraphLabKind.quartic);
      expect(bank.map((e) => e.id), ['F1', 'F2', 'F3', 'F4', 'F5', 'F6']);
      for (final item in bank) {
        expect(item.kind, GraphLabKind.quartic);
        expect(item.choices.length, 3);
        expect(item.prompt, startsWith('이 기본형에서'));
        expect(item.because, isNot(contains('^')));
      }
    });

    test('예측 문제의 정답은 실제 계산과 맞는다', () {
      final f2 = graphPredictBank(GraphLabKind.quartic)[1];
      final e2 = graphLabExtrema(f2.after.polyCoeffs(GraphLabKind.quartic));
      expect(e2.map((p) => p.isMax), [false, true, false]);
      final f5 = graphPredictBank(GraphLabKind.quartic)[4];
      final e5 = graphLabExtrema(f5.after.polyCoeffs(GraphLabKind.quartic));
      expect(e5.length, 1);
      final f4 = graphPredictBank(GraphLabKind.quartic)[3];
      final e4 = graphLabExtrema(f4.after.polyCoeffs(GraphLabKind.quartic));
      expect(e4.length, 3);
      expect(e4.first.y, lessThan(e4.last.y), reason: '왼쪽 극소가 더 깊다');
    });
  });
}
