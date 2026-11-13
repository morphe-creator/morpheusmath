import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_sequence_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/kind_explanation_style.dart';

void main() {
  group('KindExplanationStyle', () {
    test('(옵트인) polishRight: 해라 종결을 습니다체로', () {
      expect(
        KindExplanationStyle.polishRight('다항식은 항의 합이다.\n같은 차수만 더한다.'),
        '다항식은 항의 합입니다.\n같은 차수만 더합니다.',
      );
      expect(
        KindExplanationStyle.polishRight('계수가 아니다. 안 써도 된다.'),
        '계수가 아닙니다. 안 써도 됩니다.',
      );
      expect(
        KindExplanationStyle.polishRight('이미 연속입니다. 함숫값과 같습니다.'),
        '이미 연속입니다. 함숫값과 같습니다.',
      );
    });

    test('대화 표지를 걷어 낸다', () {
      final out = KindExplanationStyle.polishRight(
        '쉬운 말: 같은 단위만 더한다.\n대화. 3x² + 5x².\n같이 풀어 보자.',
      );
      expect(out.contains('쉬운 말:'), isFalse);
      expect(out.contains('대화.'), isFalse);
      expect(out.contains('봅시다'), isTrue);
      expect(out.contains('더합니다'), isTrue);
    });
  });

  group('DualPaneText.encode 기본값은 말투를 바꾸지 않는다', () {
    test('tidyRight는 표지만 걷고 반말·해라체를 그대로 둔다', () {
      final out = KindExplanationStyle.tidyRight(
        '쉬운 말: 같은 단위만 더한다.\n대화. 3x² + 5x².\n같이 풀어 보자.',
      );
      expect(out.contains('쉬운 말:'), isFalse);
      expect(out.contains('대화.'), isFalse);
      expect(out.contains('보자'), isTrue);
      expect(out.contains('봅시다'), isFalse);
      expect(out.contains('더한다'), isTrue);
      expect(out.contains('더합니다'), isFalse);
      expect(KindExplanationStyle.tidyRight('여긴 아님.\n\n\n그냥 쓰면 안 됨.'),
          '여긴 아니야.\n\n그냥 쓰면 안 돼.');
    });

    test('기본 encode는 반말 유지, polish: true일 때만 습니다체', () {
      final plain = DualPaneText.tryParse(
        DualPaneText.encode('L', '이건 판별식이야.\n「문제 시작」으로 연습해 보자.'),
      )!;
      expect(plain.right, '이건 판별식이야.\n「문제 시작」으로 연습해 보자.');
      final kind = DualPaneText.tryParse(
        DualPaneText.encode('L', '같이 풀어 보자.', polish: true),
      )!;
      expect(kind.right, '같이 풀어 봅시다.');
      final raw = DualPaneText.tryParse(
        DualPaneText.encode('L', '  정의. 그대로  ', polish: false),
      )!;
      expect(raw.right, '정의. 그대로');
    });

    final added = RegExp(r'(봅시다|둡시다)');

    void expectNoAddedFormal(String id, List<String> pages) {
      var dual = 0;
      for (final p in pages) {
        if (p.startsWith('__DIAGRAM:')) continue;
        final pane = DualPaneText.tryParse(p);
        expect(pane, isNotNull, reason: id);
        dual++;
        expect(added.hasMatch(pane!.right), isFalse, reason: id);
      }
      expect(dual, greaterThan(0), reason: id);
    }

    test('고등 개념 페이지 오른쪽에 변환기가 존댓말을 덧붙이지 않는다', () {
      for (final id in [
        'H-POLY-01',
        'H-POLY-02',
        'H-POLY-03',
        'H-POLY-04',
        'H-POLY-05',
        'H-POLY-08',
      ]) {
        expectNoAddedFormal(id, HighPolynomialTheoryPages.pagesFor(id));
      }
      expectNoAddedFormal('H-PE-01', HighPermutationTheoryPages.pagesFor('H-PE-01'));
      expectNoAddedFormal('H-CB-01', HighCombinationTheoryPages.pagesFor('H-CB-01'));
      expectNoAddedFormal(
          'H-PR-01', HighCountingProbabilityTheoryPages.pagesFor('H-PR-01'));
      expectNoAddedFormal('SEQ-01', HighSequenceTheoryPages.pagesFor('SEQ-01'));
      expectNoAddedFormal('H-FN-01', HighFunctionTheoryPages.pagesFor('H-FN-01'));
    });
  });
}
