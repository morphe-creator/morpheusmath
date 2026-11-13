import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

void main() {
  test('M-IRR-01 무리수 정의 개념이 유리수·무리수를 가른다', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-01'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-01');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('유리수') && j.contains('무리수'), isTrue);
    expect(j.contains('분수'), isTrue);
    expect(j.contains('완전제곱수'), isTrue);
    expect(j.contains('근삿값') || j.contains('3.14'), isTrue);
    expect(j.contains('2√3') || j.contains('√12'), isTrue);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-01').contains('무리수'),
      isTrue,
    );
  });

  test('M-IRR-02 제곱근 용어 비교 개념', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-02'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-02');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('의 제곱근'), isTrue);
    expect(j.contains('√a') || j.contains('√9'), isTrue);
    expect(j.contains('3') && (j.contains('−3') || j.contains('-3')), isTrue);
    expect(j.contains('0의 제곱근'), isTrue);
    expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-02').contains('제곱근'),
      isTrue,
    );
  });

  test('M-IRR-01 문항 해설이 dual이고 보기 번호가 섞인다', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-01', 16);
    expect(ps.length, 16);
    expect(ps.map((p) => p.question).toSet().length, 16);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.question.contains('\n1. '), isTrue);
      final idx = int.parse(p.answer);
      expect(idx, inInclusiveRange(1, 4));
    }
    expect(ps.map((p) => p.answer).toSet().length, greaterThan(1));
    final j = ps.map((p) => p.question).join('\n');
    expect(j.contains('22/7') || j.contains('유리수인 것') || j.contains('무리수의 뜻'), isTrue);
  });

  test('M-IRR-02 에 ~의 제곱근과 √a의 값 비교가 있다', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-02', 21);
    expect(ps.length, 21);
    final j = ps.map((p) => p.question).join('\n');
    expect(j.contains('의 제곱근'), isTrue);
    expect(j.contains('√'), isTrue);
    expect(ps.any((p) => p.question.contains('모두 고른')), isTrue);
    expect(ps.any((p) => p.question.contains('0의 제곱근')), isTrue);
    expect(ps.any((p) => p.question.startsWith('√')), isTrue);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(RegExp(r'√[가-힣]').hasMatch(p.question), isFalse);
    }
  });

  test('M-IRR-03 제곱근 간단화 DualPane', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-03'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-03');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('3√2') || j.contains('√18'), isTrue);
    expect(j.contains('완전제곱수'), isTrue);
    expect(j.contains('소인수분해'), isTrue);
    expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-03').contains('간단화'),
      isTrue,
    );
  });

  test('M-IRR-03 정수·계수√ 직접입력과 객관식', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-03', 18);
    expect(ps.length, 18);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => p.answer.contains('√')), isTrue);
    expect(ps.any((p) => int.tryParse(p.answer) != null), isTrue);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(RegExp(r'√[가-힣]').hasMatch(p.question), isFalse);
    }
  });

  test('M-IRR-04 무리수 덧셈 DualPane', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-04'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-04');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('7√3') || j.contains('같은'), isTrue);
    expect(j.contains('√a+√b') || j.contains('합칠'), isTrue);
    expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-04').contains('덧셈'),
      isTrue,
    );
  });

  test('M-IRR-04 같은 근호 직접입력과 3항 객관식', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-04', 18);
    expect(ps.length, 18);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => p.answer.contains('√')), isTrue);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(RegExp(r'√[가-힣]').hasMatch(p.question), isFalse);
    }
  });

  test('M-IRR-05 무리수 곱셈 DualPane', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-05'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-05');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('√a×√b') || j.contains('√(ab)'), isTrue);
    expect(j.contains('계수'), isTrue);
    expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-05').contains('곱셈'),
      isTrue,
    );
  });

  test('M-IRR-05 정수·근호 곱과 다시 간단화 객관식', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-05', 18);
    expect(ps.length, 18);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => int.tryParse(p.answer) != null), isTrue);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(RegExp(r'√[가-힣]').hasMatch(p.question), isFalse);
    }
  });

  test('M-IRR-06 혼합 계산 DualPane', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-06'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-06');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('분배') || j.contains('전개'), isTrue);
    expect(j.contains('켤레'), isTrue);
    expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-06').contains('혼합'),
      isTrue,
    );
  });

  test('M-IRR-06 켤레 정수와 전개 객관식', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-06', 18);
    expect(ps.length, 18);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    expect(
      ps.any((p) =>
          !p.question.contains('\n1.') && int.tryParse(p.answer) != null),
      isTrue,
    );
    expect(
      ps.any((p) => p.question.contains('\n1.') && p.question.contains('√')),
      isTrue,
    );
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(RegExp(r'√[가-힣]').hasMatch(p.question), isFalse);
    }
  });

  test('M-IRR-07 분모 유리화 DualPane', () {
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-07'), isTrue);
    final pages = MiddleIrrationalTheoryPages.pagesFor('M-IRR-07');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('유리화'), isTrue);
    expect(j.contains('켤레'), isTrue);
    expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse);
    expect(
      MiddleIrrationalTheoryPages.headerTitle('M-IRR-07').contains('유리화'),
      isTrue,
    );
  });

  test('M-IRR-07 한 근호·켤레 유리화는 객관식', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-07', 18);
    expect(ps.length, 18);
    for (final p in ps) {
      expect(p.question.contains('\n1.'), isTrue);
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(RegExp(r'√[가-힣]').hasMatch(p.question), isFalse);
    }
    final j = ps.map((p) => p.question).join('\n');
    expect(j.contains('켤레') || j.contains('유리화'), isTrue);
  });

  test('±3 과 3, -3 을 같은 답으로 본다', () {
    expect(plusMinusPairEqual('±3', '3, -3'), isTrue);
    expect(plusMinusPairEqual('±3', '-3, 3'), isTrue);
    expect(plusMinusPairEqual('±4', '4, −4'), isTrue);
    expect(plusMinusPairEqual('±3', '3'), isFalse);
    expect(numericAnswersEqual('±5', '5, -5'), isTrue);
  });
}
