import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  test('종합 교점의 정답을 원래 식으로 독립 검산한다', () {
    // H-FN-30은 새 은행이라 "f(x)=ax−b의 그래프와 직선 y=x의 교점의 x좌표" 문항으로 검산한다.
    final slopes = <int>{};
    for (var seed = 0; seed < 30; seed++) {
      final problems = HighFunctionProblemGenerator(
        random: Random(seed),
      ).generate('H-FN-30', 60);
      for (final p in problems) {
        final options = RegExp(
          r'^\d+\. (.+)$',
          multiLine: true,
        ).allMatches(p.question).map((m) => m[1]!).toList();
        final intersection = RegExp(
          r'^f\(x\)=(\d+)x−(\d+)의 그래프와 직선 y=x의 교점의 x좌표는\?',
        ).firstMatch(p.question.split('\n').first);
        if (intersection == null) continue;
        final slope = int.parse(intersection[1]!);
        final intercept = int.parse(intersection[2]!);
        slopes.add(slope);
        expect(
          double.parse(options[int.parse(p.answer) - 1].replaceAll('−', '-')),
          closeTo(intercept / (slope - 1), 1e-9),
          reason: p.question,
        );
      }
    }
    expect(slopes.length, greaterThanOrEqualTo(2), reason: '$slopes');
  });
  test('예제 수와 문항 다양성 및 OX의 2·1·2 배치를 확인한다', () {
    // 23~25는 개념 예제가 늘어난 현재 쪽수(11·8·8)로 맞춘다.
    const counts = {23: 11, 24: 8, 25: 8, 26: 13, 27: 11, 28: 6, 29: 6, 30: 9};
    for (final entry in counts.entries) {
      final pages = HighFunctionTheoryPages.pagesFor('H-FN-${entry.key}');
      final examples = pages
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .where((p) => p.badge.startsWith('유형별 예제 · '))
          .toList();
      expect(examples.length, entry.value);
      expect(
        examples
            .map((p) => p.stem.replaceFirst(RegExp(r'^유형[^:]+:'), ''))
            .toSet()
            .length,
        entry.value,
      );
      if (entry.key < 26) continue;
      final oxIndices = <int>[
        for (var i = 0; i < pages.length; i++)
          if (TheoryMcPage.tryParse(pages[i])?.badge == 'OX') i,
      ];
      expect(oxIndices.length, 5);
      expect(oxIndices[1], oxIndices[0] + 1);
      expect(oxIndices[2] - oxIndices[1], greaterThan(1));
      expect(oxIndices[3] - oxIndices[2], greaterThan(1));
      expect(oxIndices[4], oxIndices[3] + 1);
      expect(
        pages[oxIndices[3] - 1],
        contains(entry.key == 30 ? '【2-2.' : '【3-2.'),
      );
    }
  });
}
