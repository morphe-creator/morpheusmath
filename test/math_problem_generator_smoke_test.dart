import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  final generator = MathProblemGenerator();

  /// 대표 레벨 — 초등·중등·도형·함수·방정식
  const smokeLevelIds = [
    'add_01',
    'sub_01',
    'mul_02',
    'div_02',
    'E-QUAD-01',
    'E-TRM-05',
    'E-CIR-01',
    'E-SOL-01',
    'M-DIVM-01', // 소인수분해
    'M-DIVM-02', // 약수의 뜻
    'H-POLY-01', // 다항식의 뜻
    'H-POLY-09', // 인수분해 1
    'H-POLY-13', // 미정계수법 2
    'H-POLY-14', // 나머지정리
    'H-POLY-15', // 나머지정리 2 (이차·일차 나머지)
    'H-POLY-17', // 조립제법
    'H-POLY-20', // 3차 미정계수
    'M-DIVM-08',
    // M-DIVM-10 없음: 자연수의 구분은 M-DIVM-01로 옮김 (middle_divisor_levels.dart)
    'M-DIVM-13', // 공약수 나열·개수
    'M-DIVM-14', // 두 수의 최대공약수
    'M-DIVM-15', // 소인수분해로 최대공약수
    'M-DIVM-19', // 최대공약수 연산 종합
    'M-DIVM-22', // 공배수 나열·개수
    'M-DIVM-24', // 소인수분해로 최소공배수
    'M-DIVM-26', // 최대공약수·최소공배수 관계
    'M-DIVM-27', // 통분
    'M-DIVM-29', // 최소공배수 연산 종합
    'M-POLY-06',
    'M-POLY-07',
    'M-POLY-08',
    'M-POLY-09',
    'M-ADD-01',
    'M-EQ-01',
    'M-EQ-04',
    'M-EQ-05',
    'M-EQ-06',
    'M-EQ-07',
    'M-EQ-08',
    'M-EQ-09',
    'M-EQ-10',
    'M-EQ-11',
    'M-EQ-12',
    'M-EQ-13',
    'M-FN-01',
    'H-EQ-06',
    'E-EX-01',
    'E-EX-20',
    'E-INEQ-01',
    'E-INEQ-04',
    'E-INEQ-05',
    'E-INEQ-07',
    'E-EQ-01',
    'E-EQ-07',
    'E-RT-01',
    'E-PCT-04',
  ];

  group('MathProblemGenerator smoke', () {
    for (final levelId in smokeLevelIds) {
      test('$levelId generates non-empty problems with answers', () {
        final level = findSkillLevel(levelId);
        expect(level, isNotNull, reason: 'level $levelId must exist');
        expect(level!.implemented, isTrue);

        final problems = generator.generate(levelId, 5);
        expect(problems, isNotEmpty, reason: '$levelId should produce problems');
        for (final p in problems) {
          expect(p.question.trim(), isNotEmpty);
          expect(p.answer.trim(), isNotEmpty);
        }
      });
    }

    test('모든 구현된 중등 레벨은 문제 생성과 고유 저장 키를 갖는다', () {
      final middle = allSkillLevels
          .where((level) =>
              level.gradeBand == GradeBand.middle && level.implemented)
          .toList();
      final ids = middle.map((level) => level.id).toList();

      expect(middle, isNotEmpty);
      expect(ids.toSet().length, ids.length,
          reason: '중등 레벨 ID가 중복되면 점수 기록이 서로 덮어써질 수 있다');

      for (final level in middle) {
        expect(findSkillLevel(level.id), isNotNull,
            reason: '${level.id} must resolve from the same ID used for saving');
        final problems = generator.generate(level.id, 1);
        expect(problems, isNotEmpty,
            reason: '${level.id} should produce a recordable quiz session');
      }
    });
  });
}
