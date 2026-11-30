import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/probability_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_theory_p1.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

const revised = <String, String>{
  'M-PR-01': '확률1 (사건과 경우의 수)',
  'M-PR-03': '확률2 (합의 법칙)',
  'M-PR-04': '확률3 (곱의 법칙)',
  'M-PR-05': '확률4 (한 줄로 세우기)',
  'M-PR-18': '확률5 (숫자 카드로 수 만들기)',
  'M-PR-06': '확률6 (대표 뽑기)',
  'M-PR-19': '확률7 (색칠하는 방법)',
  'M-PR-07': '확률8 (확률의 뜻과 성질)',
  'M-PR-10': '확률9 (어떤 사건이 일어나지 않을 확률)',
  'M-PR-11': '확률10 (사건 A 또는 B가 일어날 확률)',
  'M-PR-14': '확률11 (두 사건이 동시에 일어날 확률)',
  'M-PR-16': '확률12 (연속하여 꺼내는 경우의 확률)',
  'M-PR-15': '확률13 (경우의 수와 확률 종합 [기본 모의])',
  'M-PR-17': '확률14 (기댓값 — 실생활의 평균 [심화])',
};

void main() {
  group('확률 재구성 1~14단원', () {
    test('디스패처가 주 레벨만 가로채고 제목이 Word 번호와 같다', () {
      for (final entry in revised.entries) {
        expect(ProbabilityTheoryP1.handles(entry.key), isTrue, reason: entry.key);
        expect(ProbabilityFixedP1.handles(entry.key), isTrue, reason: entry.key);
        expect(ProbabilityTheoryP1.titleFor(entry.key), entry.value, reason: entry.key);
      }
      for (final absorbed in ['M-PR-02', 'M-PR-08', 'M-PR-09', 'M-PR-12', 'M-PR-13']) {
        expect(ProbabilityTheoryP1.handles(absorbed), isFalse, reason: absorbed);
        expect(ProbabilityFixedP1.handles(absorbed), isFalse, reason: absorbed);
      }
    });

    test('각 단원 개념은 대화 7쪽과 개념이해 12문항, 총정리를 가진다', () {
      for (final id in revised.keys) {
        final pages = ProbabilityTheoryP1.pagesFor(id);
        var chats = 0;
        var ox = 0;
        var mc = 0;
        var hasSummary = false;
        for (final page in pages) {
          expect(page.contains(r'\frac'), isFalse, reason: id);
          if (TheoryChatPage.looksLike(page)) {
            chats++;
            final parsed = TheoryChatPage.tryParse(page);
            expect(parsed, isNotNull, reason: id);
            if (parsed!.title.contains('전체 개념 총정리')) hasSummary = true;
          } else if (TheoryMcPage.looksLike(page)) {
            final parsed = TheoryMcPage.tryParse(page);
            expect(parsed, isNotNull, reason: id);
            if (parsed!.options.length == 2) {
              ox++;
            } else {
              mc++;
              expect(parsed.options.length, 5, reason: id);
            }
          }
        }
        expect(chats, 7, reason: id);
        expect(ox, 4, reason: id);
        expect(mc, 8, reason: id);
        expect(hasSummary, isTrue, reason: id);
      }
    });

    test('각 단원 고정 문항 28개, 생성기는 20개의 서로 다른 문항을 준다', () {
      var seed = 20261117;
      for (final id in revised.keys) {
        final all = ProbabilityFixedP1.forLevel(id);
        expect(all.length, 28, reason: id);
        var shorts = 0;
        for (final p in all) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(p.explanation.trim(), isNotEmpty, reason: id);
          expect(p.question.contains(r'\frac'), isFalse, reason: id);
          expect(p.explanation.contains(r'\frac'), isFalse, reason: id);
          expect(p.question.contains('^'), isFalse, reason: id);
          if (int.tryParse(p.answer) == null || !p.question.contains('\n1. ')) {
            shorts++;
          } else {
            expect(p.answer, '1', reason: '$id ${p.question}');
          }
        }
        expect(shorts, 3, reason: id);

        final gen = MiddleProbabilityProblemGenerator(random: Random(seed));
        seed++;
        final problems = gen.generate(id, 20);
        expect(problems.length, 20, reason: id);
        expect(problems.map((p) => p.question).toSet().length, 20, reason: id);
      }
    });
  });
}
