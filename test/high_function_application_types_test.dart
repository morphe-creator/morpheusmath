import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';

void main() {
  const expectedMarkers = <String, List<String>>{
    // H-FN-26·27은 Word 이식(2026-11-10) 뒤 새 은행이라 constant_function_practice_test,
    // identity_function_practice_test가 맡는다.
    // H-FN-28~30도 Word 이식(2026-11-10) 뒤 새 은행이라 *_function_practice_test가 맡고,
    // 여기서는 보기 구조와 정답 위치만 본다.
    'H-FN-28': ['(g∘f)', '(f∘f)', 'h(x)'],
    'H-FN-29': ['f⁻¹(', '일대일대응 f', '그래프'],
    'H-FN-30': ['(g∘f)⁻¹', 'y=x', 'f∘g=g∘f'],
  };

  for (final entry in expectedMarkers.entries) {
    test('${entry.key} 응용·심화 유형은 생성되고 정답이 보기 안에 있다', () {
      final problems = HighFunctionProblemGenerator(
        random: Random(20261030),
      ).generate(entry.key, 60);
      final matched = <String>{};

      for (final marker in entry.value) {
        final candidates = problems.where(
          (problem) => problem.question.contains(marker),
        );
        expect(candidates, isNotEmpty, reason: '$entry.key: $marker');
        matched.add(marker);
      }

      for (final problem in problems) {
        final choices = RegExp(r'^\d+\. (.+)$', multiLine: true)
            .allMatches(problem.question)
            .map((match) => match.group(1)!.trim())
            .toList();
        expect(choices.length, inInclusiveRange(3, 5));
        expect(problem.answer, isNotEmpty);
        expect(
          int.tryParse(problem.answer),
          isNotNull,
          reason: '${entry.key}: ${problem.question}',
        );
        final answerIndex = int.parse(problem.answer) - 1;
        expect(
          answerIndex,
          inInclusiveRange(0, choices.length - 1),
          reason: '${entry.key}: ${problem.question}',
        );
        expect(
          choices[answerIndex],
          isNotEmpty,
          reason: '${entry.key}: ${problem.question}',
        );
        expect(
          choices.toSet().length,
          choices.length,
          reason: '${entry.key}: 보기 중복 — ${problem.question}',
        );
        expect(
          choices[answerIndex],
          isNot(equals('')),
          reason: '${entry.key}: ${problem.question}',
        );
        expect(problem.explanation, contains('야'));
      }

      expect(matched, hasLength(entry.value.length));
    });
  }
}
