import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

List<String> _optionsOf(String question) => question
    .split('\n')
    .where((l) => RegExp(r'^\d+\. ').hasMatch(l.trim()))
    .map((l) => l.replaceFirst(RegExp(r'^\s*\d+\.\s*'), '').trim())
    .toList();

void main() {
  final gen = MathProblemGenerator();

  test('M-ABS-01 개념이 거리·0 이상·거꾸로 찾기를 담는다', () {
    final pages = MiddleNumberTheoryPages.pagesFor('M-ABS-01');
    // 좌우 대화형 개정: 대화쪽 8(개념 6, 긴 개념은 2쪽씩) + 개념이해 문항 19개(OX 6 · 객관식 13) + 정리 1쪽
    expect(pages.length, 28);
    expect(pages.where(TheoryMcPage.looksLike).length, 19);
    expect(pages.where(TheoryChatPage.looksLike).length, 9);
    final j = pages.join();
    expect(j.contains('0에서 떨어진 거리'), isTrue);
    expect(j.contains('항상 양수'), isTrue);
    expect(j.contains('0 이상'), isTrue);
    expect(j.contains('x=4') || j.contains('x=−4') || j.contains('|x|=4'), isTrue);
    expect(j.contains('절댓값이 0인 수는 0 하나뿐'), isTrue);
    expect(MiddleNumberTheoryPages.headerTitle('M-ABS-01').contains('거리'), isTrue);
    for (final p in pages) {
      expect(
        TheoryChatPage.tryParse(p) != null || DualPaneText.tryParse(p) != null,
        isTrue,
      );
    }
  });

  test('M-ABS-01 대화쪽: 학생/선생님 쌍 2~3개마다 요점정리, 원문은 줄이지 않음', () {
    final pages = MiddleNumberTheoryPages.pagesFor('M-ABS-01');
    final chats = pages
        .where(TheoryChatPage.looksLike)
        .map((p) => TheoryChatPage.tryParse(p)!)
        .toList();
    expect(chats.length, 9);
    for (final c in chats.take(8)) {
      final sCount =
          c.turns.where((t) => t.kind == TheoryChatTurnKind.student).length;
      expect(sCount, inInclusiveRange(2, 3), reason: c.title);
      expect(c.turns.last.kind, TheoryChatTurnKind.key, reason: c.title);
      // 대화 직후에는 개념이해 문항이 바로 이어진다
    }
    for (var i = 0; i < pages.length - 1; i++) {
      if (TheoryChatPage.looksLike(pages[i]) && i < pages.length - 2) {
        expect(TheoryMcPage.looksLike(pages[i + 1]), isTrue, reason: 'page $i');
      }
    }
    final all = chats.map((c) => c.toPlainText()).join('\n');
    expect(all.contains('0 하나뿐'), isTrue);
    expect(all.contains('학생:'), isTrue);
    expect(all.contains('선생님:'), isTrue);
    // 핵심 문답 카드는 두 번째 이후가 아니라 개념 6 첫 쪽에 있다
    final core = chats.where(
      (c) => c.turns.any((t) => t.kind == TheoryChatTurnKind.key && t.title.startsWith('★')),
    );
    expect(core.length, 1);
    // 인코드 → 파싱이 되돌려진다
    for (final p in pages.where(TheoryChatPage.looksLike)) {
      final c = TheoryChatPage.tryParse(p)!;
      final again = TheoryChatPage.encode(title: c.title, turns: c.turns);
      expect(TheoryChatPage.tryParse(again)!.turns.length, c.turns.length);
    }
  });

  test('M-ABS-01 20문항이 유형이 섞이고 질문이 고유하다', () {
    final ps = gen.generate('M-ABS-01', 20);
    expect(ps.length, 20);
    expect(ps.map((p) => p.question).toSet().length, 20);
    final mc = ps.where((p) => p.question.contains('\n1. ')).toList();
    final free = ps.where((p) => !p.question.contains('\n1. ')).toList();
    expect(mc.length, greaterThanOrEqualTo(7));
    expect(free.length, greaterThanOrEqualTo(4));
    expect(ps.any((p) => p.question.contains('이유를 가장 바르게')), isTrue);
    expect(ps.any((p) => p.question.contains('항상 참인 것')), isTrue);
    expect(ps.any((p) => p.question.contains('절댓값이') && p.question.contains('인 수')), isTrue);
    expect(ps.any((p) => p.question.contains('절댓값이 더 큰 수')), isTrue);
  });

  test('설명 문항: 정답은 거리 설명, 오답은 바른 이유가 아니다', () {
    final ps = gen.generate('M-ABS-01', 35);
    final meaning = ps.where((p) => p.question.contains('이유를 가장 바르게')).toList();
    expect(meaning, isNotEmpty);
    for (final p in meaning) {
      final opts = _optionsOf(p.question);
      expect(opts.length, 4, reason: p.question);
      final ans = int.parse(p.answer);
      final chosen = opts[ans - 1];
      final nMatch = RegExp(r'\|−(\d+)\|').firstMatch(p.question);
      expect(nMatch, isNotNull, reason: p.question);
      final n = -int.parse(nMatch!.group(1)!);
      expect(
        MathProblemGenerator.absMeaningIsCorrectReason(chosen, n),
        isTrue,
        reason: '정답이 거리 설명이어야 함: $chosen\n${p.question}',
      );
      for (var i = 0; i < opts.length; i++) {
        if (i == ans - 1) continue;
        expect(
          MathProblemGenerator.absMeaningIsCorrectReason(opts[i], n),
          isFalse,
          reason: '오답이 바른 이유로 분류되면 안 됨: ${opts[i]}\n${p.question}',
        );
      }
    }
  });

  test('참·거짓 문항: 정답만 항상 참, 오답은 거짓', () {
    final ps = gen.generate('M-ABS-01', 35);
    final tf = ps.where((p) => p.question.contains('항상 참인 것')).toList();
    expect(tf, isNotEmpty);
    for (final p in tf) {
      final opts = _optionsOf(p.question);
      expect(opts.length, 4);
      final ans = int.parse(p.answer);
      expect(
        MathProblemGenerator.absFactIsAlwaysTrue(opts[ans - 1]),
        isTrue,
        reason: opts[ans - 1],
      );
      for (var i = 0; i < opts.length; i++) {
        if (i == ans - 1) continue;
        expect(
          MathProblemGenerator.absFactIsAlwaysTrue(opts[i]),
          isFalse,
          reason: '거짓이어야 할 보기: ${opts[i]}',
        );
      }
    }
    expect(
      tf.any((p) => p.question.contains('항상 양수')),
      isTrue,
    );
  });

  test('비교 문항의 정답은 절댓값이 아니라 원래 수이다', () {
    final ps = gen.generate('M-ABS-01', 28);
    final cmp = ps.where((p) => p.question.contains('절댓값이 더 큰 수')).toList();
    expect(cmp, isNotEmpty);
    for (final p in cmp) {
      expect(p.question.contains('\n1. '), isFalse);
      final nums = RegExp(r'−?\d+')
          .allMatches(p.question.split('수는?').last)
          .map((m) {
            final t = m.group(0)!;
            return t.startsWith('−') ? -int.parse(t.substring(1)) : int.parse(t);
          })
          .toList();
      expect(nums.length, 2, reason: p.question);
      final expectN = nums[0].abs() > nums[1].abs() ? nums[0] : nums[1];
      expect(int.parse(p.answer), expectN, reason: p.question);
    }
  });

  test('거꾸로 찾기 정답은 ±k를 모두 포함한다', () {
    final ps = gen.generate('M-ABS-01', 28);
    final inv = ps.where((p) => p.question.contains('절댓값이') && p.question.contains('인 수를 모두')).toList();
    expect(inv, isNotEmpty);
    for (final p in inv) {
      final k = int.parse(RegExp(r'절댓값이 (\d+)인').firstMatch(p.question)!.group(1)!);
      final opts = _optionsOf(p.question);
      final chosen = opts[int.parse(p.answer) - 1];
      expect(chosen.contains('$k'), isTrue);
      expect(chosen.contains('−$k') || chosen.contains('-$k'), isTrue);
      expect(chosen.contains('만'), isFalse);
    }
  });

  test('계산 문항 해설이 거리로 설명한다', () {
    final ps = gen.generate('M-ABS-01', 21);
    final calc = ps.where((p) => !p.question.contains('\n1. ')).toList();
    expect(calc, isNotEmpty);
    for (final p in calc) {
      expect(p.explanation.contains('거리') || p.explanation.contains('떨어져'), isTrue);
      expect(p.explanation.contains('부호를 바꾼'), isFalse);
    }
  });
}
