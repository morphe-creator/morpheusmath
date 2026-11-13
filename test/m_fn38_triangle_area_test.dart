import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_quadratic_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('M-FN-38 스킬트리 표시 Lv22', () {
    expect(middleQuadraticFunctionLevelIds.contains('M-FN-38'), isTrue);
    expect(middleFunctionDisplayLevel('M-FN-38'), 22);
  });

  test('M-FN-38 생성·객관식·정답 범위', () {
    final ps = gen.generate('M-FN-38', 30);
    expect(ps.length, 30);
    final stems = <String>{};
    for (final p in ps) {
      expect(multipleChoiceOptionCount(p), 4, reason: p.question);
      final ans = int.parse(p.answer);
      expect(ans, inInclusiveRange(1, 4));
      final opts = p.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
          .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
          .toList();
      expect(opts.length, 4, reason: p.question);
      expect(opts.toSet().length, 4, reason: '중복 보기\n${p.question}');
      // 정답이 보기 목록에 있음
      expect(opts[ans - 1], isNotEmpty);
      stems.add(p.question.split('\n').first);
      // 그래프 또는 점이 있으면 오른탭
      if (functionQuizHasVisualGraphData(p)) {
        expect(functionGraphShowsOnRightTab(p), isTrue);
      }
    }
    expect(stems.length, greaterThanOrEqualTo(8), reason: '다양성 ${stems.length}');
  });

  test('M-FN-38 두 x절편+y절편 넓이 샘플 검증', () {
    // y=(x+2)(x-4)=x²-2x-8 → 절편 -2,4 y0=-8 → ½*6*8=24
    final ps = gen.generate('M-FN-38', 60);
    // 형식에 따라 다를 수 있음 — 넓이 24 가 정답인 문항 존재 여부
    final with24 = ps.where((p) {
      final opts = p.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
          .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
          .toList();
      final ans = int.parse(p.answer);
      return opts[ans - 1] == '24';
    });
    expect(with24, isNotEmpty, reason: 'area 24 sample expected in pool');
  });

  test('M-FN-38 개념 정리', () {
    expect(MiddleFunctionQuadraticTheoryPages.hasTheory('M-FN-38'), isTrue);
    final pages = MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-38');
    // 2026-10-23 개편: 4쪽 → 핵심정리·예제·검산 3쪽으로 합침. 쪽수 대신 내용을 확인한다.
    expect(pages.length, greaterThanOrEqualTo(3));
    final text = pages.join();
    for (final key in ['밑변', '높이', '절댓값', '검산', '예)']) {
      expect(text.contains(key), isTrue, reason: key);
    }
    expect(text.contains('½') || text.contains('1/2') || text.contains('넓이'), isTrue);
    expect(text.contains('x절편') || text.contains('절편'), isTrue);
    expect(
      MiddleFunctionQuadraticTheoryPages.headerTitle('M-FN-38'),
      contains('삼각형'),
    );
  });
}
