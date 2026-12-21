import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';

void main() {
  test('M-GEO-45 compares one condition before old practice', () {
    for (var seed = 0; seed < 40; seed++) {
      final bank = MiddleGeometryProblemGenerator(
        random: Random(seed),
      ).generate('M-GEO-45', 14);
      expect(bank, hasLength(14));
      expect(bank.map((p) => p.question).toSet(), hasLength(14));
      final half = int.parse(
        RegExp(r'AO=OC=(\d+)cm').firstMatch(bank.first.question)!.group(1)!,
      );
      const levels = ['기본', '응용', '심화'];
      for (var i = 0; i < 3; i++) {
        final p = bank[i];
        expect(p.question, contains('대각선 조건 비교 · ${levels[i]}'));
        expect(p.question, contains('AC=BD=${2 * half}cm'));
        expect(p.question, contains('AO=OC=${half}cm'));
        expect(
          parseHorongHint(
            solutionHintForProblem(
              problem: p,
              levelId: 'M-GEO-45',
              problemIndex: i,
            ),
          ),
          hasLength(4),
        );
        final selected = p.question.split('\n')[1 + int.parse(p.answer)];
        expect(
          selected,
          matches(
            RegExp(
              r'^\d+\. ' +
                  RegExp.escape(
                    ['${half}cm', '정사각형', 'O가 BD의 중점이 아니므로 평행사변형이 아니다.'][i],
                  ) +
                  r'$',
            ),
          ),
        );
      }
      final ratio = RegExp(
        r'BO=(\d+)cm, OD=(\d+)cm',
      ).firstMatch(bank[2].question)!;
      final bo = int.parse(ratio.group(1)!);
      final od = int.parse(ratio.group(2)!);
      expect(bo + od, 2 * half);
      expect(bo, isNot(od));
      expect(bank.skip(3).every((p) => p.geometryExtras != null), isTrue);
    }
  });
}
