import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  group('H-LIM-01 유리함수 극한', () {
    final gen = HighCalculusProblemGenerator(random: null);

    test('lim_{x→…} f(x) 표기 + f(x) 정의 · 5지선다', () {
      final problems = gen.generate('H-LIM-01', 30);
      expect(problems.length, 30);
      for (final p in problems) {
        expect(p.question, contains('f(x)'));
        expect(p.question, contains('lim_{'));
        // 구 표기 lim (x→ 는 쓰지 않음
        expect(p.question.contains('lim ('), isFalse);
        expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 5));
        expect(p.question, contains('(답: 번호만 1~5)'));
        expect(p.question, contains('5.'));
        expect(p.multipleChoiceGridLayout, isTrue);
        expect(p.explanation, isNotEmpty);
      }
    });

    test('정규화: lim (x→2) → lim_{x→2}', () {
      final n = MathExpressionDisplay.normalizeMathExpression(
        'lim (x→2) f(x)',
      );
      expect(n, contains('lim_{x→2}'));
      expect(n.contains('lim ('), isFalse);
    });

    test('정규화: 우·좌극한은 밑의 a+ / a- (위첨자 아님)', () {
      expect(
        MathExpressionDisplay.normalizeMathExpression('lim (x→1⁺) f(x)'),
        contains('lim_{x→1+}'),
      );
      expect(
        MathExpressionDisplay.normalizeMathExpression('lim_{x→1^{+}} f(x)'),
        contains('lim_{x→1+}'),
      );
      expect(
        MathExpressionDisplay.normalizeMathExpression('lim_{x→a^{-}} f(x)'),
        contains('lim_{x→a-}'),
      );
      expect(
        MathExpressionDisplay.flattenLimitApproach('x→1⁺'),
        'x→1+',
      );
    });

    test('정규화: lim(f+g)는 접근이 아니므로 그대로', () {
      final n = MathExpressionDisplay.normalizeMathExpression(
        'lim(f+g)=A+B',
      );
      expect(n.contains('lim_{f+g}'), isFalse);
      expect(n, contains('lim(f+g)'));
    });
  });

  group('H-LIM-02 좌·우극한 객관식', () {
    final gen = HighCalculusProblemGenerator(random: null);

    test('전부 객관식(번호 답) · lim_{} · f(x) 정의 · 5지', () {
      final problems = gen.generate('H-LIM-02', 24);
      expect(problems.length, 24);
      for (final p in problems) {
        expect(int.tryParse(p.answer), inInclusiveRange(1, 5));
        expect(p.question, contains('(답: 번호만 1~5)'));
        expect(p.question, contains('5.'));
        expect(p.question, contains('f(x)'));
        expect(p.question, contains('lim_{'));
        expect(p.multipleChoiceGridLayout, isTrue);
        expect(
          p.geometryExtras?.kind,
          GeometryDiagramKind.rationalLimitGraph,
        );
      }
    });
  });

  group('H-LIM-03 무리함수 극한 객관식', () {
    final gen = HighCalculusProblemGenerator(random: null);

    test('전부 객관식 5지 · 그래프 extras · f(x) 정의', () {
      final problems = gen.generate('H-LIM-03', 18);
      expect(problems.length, 18);
      for (final p in problems) {
        expect(int.tryParse(p.answer), inInclusiveRange(1, 5));
        expect(p.question, contains('(답: 번호만 1~5)'));
        expect(p.question, contains('5.'));
        expect(p.question, contains('f(x)'));
        expect(p.multipleChoiceGridLayout, isTrue);
        expect(
          p.geometryExtras?.kind,
          GeometryDiagramKind.rationalLimitGraph,
        );
      }
    });
  });

  group('H-LIM 객관식 그래프 extras 전 레벨', () {
    final gen = HighCalculusProblemGenerator(random: null);

    test('H-LIM-01~12 객관식 번호 답 · 그래프 있는 레벨은 extras', () {
      // 09 다항∞·10 0/0·11 ∞−∞·12 0·∞: 그래프 없이 5지선다
      const withGraph = {
        'H-LIM-01',
        'H-LIM-02',
        'H-LIM-03',
        'H-LIM-05',
        'H-LIM-06',
        'H-LIM-07',
        'H-LIM-08',
      };
      const noGraphFive = {
        'H-LIM-09',
        'H-LIM-10',
        'H-LIM-11',
        'H-LIM-12',
      };
      for (var n = 1; n <= 12; n++) {
        final id = 'H-LIM-${n.toString().padLeft(2, '0')}';
        final problems = gen.generate(id, 6);
        expect(problems, isNotEmpty, reason: id);
        for (final p in problems) {
          final ans = int.tryParse(p.answer);
          expect(ans, isNotNull, reason: '$id answer=${p.answer}');
          expect(ans, greaterThanOrEqualTo(1), reason: id);
          // 04는 4지, 그 외 극한은 최대 5지
          expect(ans, lessThanOrEqualTo(5), reason: id);
          if (withGraph.contains(id)) {
            expect(
              p.geometryExtras?.kind,
              GeometryDiagramKind.rationalLimitGraph,
              reason: id,
            );
          }
          if (noGraphFive.contains(id)) {
            expect(p.geometryExtras, isNull, reason: '$id 그래프 없음');
            expect(p.question, contains('(답: 번호만 1~5)'));
            expect(p.multipleChoiceGridLayout, isTrue);
          }
        }
      }
    });
  });
}
