import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/probability_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_theory_p1.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_chat_view.dart';

void main() {
  group('확률1 임시 미리보기', () {
    test('M-PR-01 이론 쪽 구성', () {
      expect(ProbabilityTheoryP1.handles('M-PR-01'), isTrue);
      expect(ProbabilityTheoryP1.handles('M-PR-02'), isFalse);
      expect(ProbabilityTheoryP1.titleFor('M-PR-01'), '확률1 (사건과 경우의 수)');
      final pages = ProbabilityTheoryP1.pagesFor('M-PR-01');
      var chats = 0;
      var ox = 0;
      var mc = 0;
      var hasSummary = false;
      var hasPopup = false;
      for (final page in pages) {
        if (TheoryChatPage.looksLike(page)) {
          chats++;
          final parsed = TheoryChatPage.tryParse(page);
          expect(parsed, isNotNull);
          expect(parsed!.turns, isNotEmpty);
          if (parsed.title.contains('전체 개념 총정리')) hasSummary = true;
          for (final turn in parsed.turns) {
            if (turn.kind == TheoryChatTurnKind.figure &&
                turn.title.startsWith('popup:')) {
              hasPopup = true;
            }
            expect(page.contains('^'), isFalse);
          }
        } else if (TheoryMcPage.looksLike(page)) {
          final parsed = TheoryMcPage.tryParse(page);
          expect(parsed, isNotNull);
          if (parsed!.options.length == 2) {
            ox++;
          } else {
            mc++;
            expect(parsed.options.length, 5);
          }
        }
      }
      expect(chats, 7);
      expect(ox, 4);
      expect(mc, 8);
      expect(hasSummary, isTrue);
      expect(hasPopup, isTrue);
    });

    test('M-PR-01 고정 문항 28개와 도형 4개', () {
      final all = ProbabilityFixedP1.forLevel('M-PR-01');
      expect(all.length, 28);
      var shorts = 0;
      var popups = 0;
      for (final p in all) {
        expect(p.question.trim(), isNotEmpty);
        expect(p.answer.trim(), isNotEmpty);
        expect(p.explanation.trim(), isNotEmpty);
        expect(p.question.contains('^'), isFalse);
        expect(p.explanation.contains('^'), isFalse);
        expect(p.practiceTypeId, isNotNull);
        if (p.popupFigureRef != null) popups++;
        if (int.tryParse(p.answer) == null ||
            !p.question.contains('\n1. ')) {
          shorts++;
        } else {
          expect(p.answer, '1');
        }
      }
      expect(shorts, 3);
      expect(popups, 4);
    });

    test('생성기는 20개의 서로 다른 문항을 돌려 준다', () {
      final gen = MiddleProbabilityProblemGenerator(random: Random(20261117));
      final problems = gen.generate('M-PR-01', 20);
      expect(problems.length, 20);
      expect(problems.map((p) => p.question).toSet().length, 20);
      for (final p in problems) {
        expect(p.answer.trim(), isNotEmpty);
        expect(p.explanation.trim(), isNotEmpty);
      }
    });
  });

  testWidgets('개념 대화의 도형 보기 버튼이 팝업을 연다', (tester) async {
    final page = TheoryChatPage.tryParse(
      ProbabilityTheoryP1.pagesFor('M-PR-01').firstWhere(
        (p) => p.contains('<<<FIG>>>popup:'),
      ),
    );
    expect(page, isNotNull);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(420, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF2F4F3E),
          body: TheoryChatView(page: page!),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('도형 보기'), findsOneWidget);
    await tester.tap(find.text('도형 보기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('도형 보기'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
