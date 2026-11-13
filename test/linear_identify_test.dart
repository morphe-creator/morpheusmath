import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

void main() {
  group('M-FN-05 일차함수 구분', () {
    test('개념이 DualPane 6페이지이다', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-05');
      expect(pages.length, greaterThanOrEqualTo(6));
      for (final p in pages.where((p) => !p.startsWith('__DIAGRAM:'))) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('ax+b') || j.contains('ax + b'), isTrue);
      expect(j.contains('정리'), isTrue);
      expect(j.contains('반비례'), isTrue);
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle(
          'M-FN-05',
        ).contains('식을 정리해서'),
        isTrue,
      );
    });

    test('객관식 20문항 생성·번호 답·4보기 DualPane', () {
      final gen = FunctionProblemGenerator();
      final problems = gen.generate('M-FN-05', 20);
      expect(problems.length, 20);
      for (final p in problems) {
        expect(p.functionExtras?.kind, FunctionQuizKind.linearIdentify);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.question, contains('1.'));
        expect(p.question, contains('4.'));
        final dual = DualPaneText.tryParse(p.explanation);
        expect(dual, isNotNull, reason: p.question);
        expect(
          p.explanation.contains('정답: ${p.answer}'),
          isTrue,
          reason: p.explanation,
        );
        expect(
          RegExp(r'정답 [1-4]\.').hasMatch(p.explanation),
          isFalse,
          reason: p.explanation,
        );
        expect(
          p.explanation.contains('중심과 직선'),
          isFalse,
          reason: p.explanation,
        );
        expect(p.explanation.contains('라디안'), isFalse);
      }
      final slots = problems
          .where((p) => p.question.contains('일차함수인 것은'))
          .map((p) => p.answer)
          .toSet();
      expect(slots.length, greaterThanOrEqualTo(2));
    });

    test('질문 유형이 식 정리·정비례·반비례를 섞는다', () {
      final gen = FunctionProblemGenerator();
      final problems = gen.generate('M-FN-05', 16);
      final blob = problems.map((p) => p.question).join('\n');
      expect(blob.contains('일차함수인 것은'), isTrue);
      expect(blob.contains('정비례'), isTrue);
      expect(blob.contains('/x') || blob.contains('반비례'), isTrue);
    });

    test('스펙 예시가 은행에 포함', () {
      final gen = FunctionProblemGenerator();
      final allQ = gen
          .generate('M-FN-05', 40)
          .map((p) => p.question)
          .join('\n');
      expect(allQ, contains('y=−2x+5'));
      expect(allQ, contains('y=12/x'));
      expect(allQ, contains('y=x²+4x−(x²+1)'));
      expect(allQ, contains('y=3x+4'));
    });

    test('표준 생성기를 거쳐도 고등 원-직선 거리 팁이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-FN-05', 16);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(
          p.explanation.contains('중심과 직선'),
          isFalse,
          reason: p.explanation,
        );
        expect(p.explanation.contains('거리 공식'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('라디안'), isFalse);
        expect(
          p.explanation.contains('정답: ${p.answer}'),
          isTrue,
          reason: p.explanation,
        );
      }
    });
  });
}
