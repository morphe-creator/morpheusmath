import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

void main() {
  group('HighGeometryExplanation', () {
    test('build 표준 상세 골격', () {
      final e = HighGeometryExplanation.build(
        formula: 'S = ½ab sin C',
        formulaMeaning: '삼각형의 넓이, C는 끼인각',
        steps: ['두 변·끼인각 확인', 'sin C 대입', '계산'],
        solutionSteps:
            '① 두 변과 끼인각을 확인합니다.\n'
            '② sin 30°=1/2.\n'
            '③ ½×5×8×½=10.',
        tips: [
          '두 변과 각은 끼인각 관계여야 합니다.',
          '아니면 사인·코사인법칙으로 변을 구한 뒤 적용합니다.',
        ],
        note: '“밑변×높이÷2”에서 높이 = b sin C 와 같습니다.',
      );
      final dual = DualPaneText.tryParse(e);
      expect(dual, isNotNull);
      expect(dual!.left, contains('【적용공식】'));
      expect(dual.left, contains('【풀이 순서】'));
      expect(dual.right, contains('【상세 해설】'));
      expect(dual.right, contains('[적용공식]'));
      expect(dual.right, contains('S = ½ab sin C'));
      expect(dual.right, isNot(contains('【쉽게 따라하기】')));
      expect(dual.right, contains('【이 문제 풀이】'));
      expect(dual.right, contains('【주의사항&팁】'));
      expect(dual.right, contains('※'));
    });

    test('ensureDual 평문 → 표준 골격', () {
      final e = HighGeometryExplanation.ensureDual(
        '중점 M = ((x1+x2)/2, (y1+y2)/2) = (3, 5).\n'
        '가로·세로 평균을 구하면 됩니다.',
      );
      final dual = DualPaneText.tryParse(e);
      expect(dual, isNotNull);
      expect(dual!.left, contains('【적용공식】'));
      expect(dual.right, contains('[적용공식]'));
      expect(dual.right, contains('【이 문제 풀이】'));
    });

    test('이미 표준 상세면 본문 유지·공식만 보강', () {
      final original = DualPaneText.encode(
        '【적용공식】\nm₂ = −1/m₁\n【풀이 순서】\n1. m 확인',
        '【상세 해설】 수포자도 따라가기\n'
        '【쉽게 따라하기】\n'
        '① 조건을 적습니다.\n'
        '【이 문제 풀이】\n'
        '① 수직이면 곱이 −1입니다.',
      );
      final dual = DualPaneText.tryParse(
        HighGeometryExplanation.ensureDual(original),
      );
      expect(dual, isNotNull);
      expect(dual!.right, contains('[적용공식]'));
      expect(dual.right, contains('m₂ = −1/m₁'));
      expect(dual.right, contains('수직이면 곱이 −1'));
      expect(dual.right, isNot(contains('【쉽게 따라하기】')));
    });
  });

  group('HighGeometryProblemGenerator', () {
    test('생성 해설이 적용공식·상세 골격을 따른다', () {
      final gen = HighGeometryProblemGenerator(random: null);
      final problems = gen.generate('H-GEO-36', 3);
      expect(problems, isNotEmpty);
      for (final p in problems) {
        final dual = DualPaneText.tryParse(p.explanation);
        expect(dual, isNotNull, reason: p.question);
        expect(
          dual!.left.contains('【적용공식】') || dual.left.contains('【공식】'),
          isTrue,
        );
        expect(
          dual.right.contains('[적용공식]') ||
              dual.right.contains('【적용공식】') ||
              dual.right.contains('【이 문제 풀이】'),
          isTrue,
          reason: p.explanation,
        );
      }
    });
  });

  group('전체 생성기 공통 적용', () {
    test('applyWhereAppropriate 는 짧은 해설은 유지', () {
      final short = MathProblem(
        question: '1+1',
        answer: '2',
        explanation: 'OK',
      );
      final out = HighGeometryExplanation.applyWhereAppropriate([short]);
      expect(out.single.explanation, 'OK');
    });

    test('applyWhereAppropriate 는 일반 해설에 골격을 입힘', () {
      final p = MathProblem(
        question: '중점',
        answer: '(3,5)',
        explanation:
            'M = ((1+5)/2, (2+8)/2) = (3,5)\n'
            '가로·세로 평균을 구한다.',
      );
      final out = HighGeometryExplanation.applyWhereAppropriate([p]).single;
      expect(out.explanation, contains('[적용공식]'));
      expect(out.explanation, contains('【이 문제 풀이】'));
    });
  });
}
