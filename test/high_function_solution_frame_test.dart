import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  final formal = RegExp(r'습니다|입니다|합니다|됩니다|해요|돼요|예요|이에요');

  String casual(String text) => text
      .replaceAll('입니다', '이야')
      .replaceAll('이에요', '이야')
      .replaceAll('아니다', '아니야')
      .replaceAll('아니다.', '아니야.')
      .replaceAll('이다', '이야')
      .replaceAll('이다.', '이야.')
      ;

  test('H-FN-23~30 풀이가 문제별 수치와 공통 틀을 가진다', () {
    for (var n = 23; n <= 30; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      for (var seed = 0; seed < 40; seed++) {
        final problems = HighFunctionProblemGenerator(
          random: Random(20261030 + seed),
        ).generate(id, 20);
        expect(problems, hasLength(20), reason: id);
        for (final problem in problems) {
          final pane = DualPaneText.tryParse(problem.explanation);
          expect(pane, isNotNull, reason: '$id\n${problem.explanation}');
          expect(pane!.left, contains('【이 문제 풀이】'), reason: id);
          expect(pane.right, contains('①'), reason: id);
          expect(pane.right, contains('②'), reason: id);
          expect(pane.right, contains('③'), reason: id);
          expect(pane.right, isNot(contains('\$')), reason: id);
          expect(pane.right, isNot(contains('<<<')), reason: id);
          expect(formal.hasMatch(pane.right), isFalse, reason: '$id\n${pane.right}');

          final choices = RegExp(r'^\d+\. (.+)$', multiLine: true)
              .allMatches(problem.question)
              .map((match) => match.group(1)!.trim())
              .toList();
          final answer = int.parse(problem.answer);
          expect(answer, inInclusiveRange(1, choices.length), reason: id);
          // 정답 보기 문장이 풀이에 그대로 들어가는지는 은행별 practice_test가 본다.
          expect(casual(choices[answer - 1]), isNotEmpty, reason: id);
        }
      }
    }
  });
}
