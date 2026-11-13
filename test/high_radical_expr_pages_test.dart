import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_chat_view.dart';

void main() {
  final pages = HighFunctionTheoryPages.pagesFor('H-FN-12');
  final chats = [
    for (final p in pages)
      if (TheoryChatPage.looksLike(p)) TheoryChatPage.tryParse(p)!,
  ];
  final mcs = [
    for (final p in pages)
      if (TheoryMcPage.looksLike(p)) TheoryMcPage.tryParse(p)!,
  ];

  test('H-FN-12: 대화 8쪽 + 개념이해 12문항, 대화 2~3쌍마다 요점', () {
    expect(chats.length, 8);
    expect(mcs.length, 12);
    expect(pages.length, 20);
    for (final c in chats) {
      final s = c.turns.where((t) => t.kind == TheoryChatTurnKind.student).length;
      final t = c.turns.where((t) => t.kind == TheoryChatTurnKind.teacher).length;
      expect(s, inInclusiveRange(2, 3), reason: c.title);
      expect(t, s, reason: c.title);
      expect(c.turns.last.kind, TheoryChatTurnKind.key, reason: c.title);
    }
    // 대화쪽 다음에는 개념이해 문항이 1~2개 이어진다.
    for (var i = 0; i < pages.length; i++) {
      if (!TheoryChatPage.looksLike(pages[i])) continue;
      var n = 0;
      for (var j = i + 1; j < pages.length && TheoryMcPage.looksLike(pages[j]); j++) {
        n++;
      }
      expect(n, inInclusiveRange(1, 2), reason: 'page $i');
    }
  });

  test('H-FN-12: 문항 정답 위치와 보기', () {
    final pos = <int>{};
    for (final m in mcs) {
      expect(m.options.length == 2 || m.options.length == 4, isTrue);
      expect(m.correctIndex, inInclusiveRange(0, m.options.length - 1));
      expect(m.options.toSet().length, m.options.length, reason: m.stem);
      if (m.options.length == 4) pos.add(m.correctIndex);
      expect(m.explanation.trim(), isNotEmpty);
    }
    expect(pos.length, 4, reason: '객관식 정답 위치가 고르게 퍼져야 함');
  });

  test('H-FN-12: 왜 그럴까 카드·그림 파일·표기 점검', () {
    final whys = chats.expand((c) => c.turns).where((t) => t.kind == TheoryChatTurnKind.why);
    expect(whys.length, greaterThanOrEqualTo(2));
    final figs = chats.expand((c) => c.turns).where((t) => t.kind == TheoryChatTurnKind.figure);
    expect(figs.length, 3);
    for (final f in figs) {
      expect(f.title.startsWith('asset:assets/image/math_theory/hfn12_fig'), isTrue);
      expect(File(f.title.substring('asset:'.length)).existsSync(), isTrue, reason: f.title);
    }
    final all = pages.join('\n');
    expect(all.contains('=='), isFalse);
    expect(all.contains('√('), isTrue);
    expect(RegExp(r'\d-\d').hasMatch(all), isFalse);
    expect(all.contains('0 이상'), isTrue);
    expect(all.contains('|x|'), isTrue);
  });

  test('H-FN-12: 유형 선택이 생성기에 전달된다', () {
    final gen = MathProblemGenerator();
    final dom = gen.generate('H-FN-12', 12, typeId: 'rad_domain');
    expect(dom.length, 12);
    for (final p in dom) {
      expect(p.question.contains('실수'), isTrue, reason: p.question);
    }
    final all = gen.generate('H-FN-12', 12);
    expect(all.map((p) => p.question).toSet().length, 12);
    expect(all.any((p) => p.question.contains('무리식')), isTrue);
    expect(all.any((p) => p.question.contains('실수가')), isTrue);
    expect(all.any((p) => p.question.contains('x=') && p.question.contains('값을 구하시오')), isTrue);
  });

  for (final w in [340.0, 420.0, 800.0]) {
    testWidgets('H-FN-12 대화쪽 8장이 폭 $w에서 오버플로 없이 그려지고 왜 카드가 펼쳐진다', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = Size(w, 760);
      addTearDown(tester.view.reset);
      for (final c in chats) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              backgroundColor: const Color(0xFF2F4F3E),
              body: TheoryChatView(page: c),
            ),
          ),
        );
        await tester.pump();
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
          await tester.pump();
        }
        final why = find.textContaining('왜 그럴까?');
        if (why.evaluate().isNotEmpty) {
          await tester.tap(why.first);
          await tester.pump();
        }
        expect(tester.takeException(), isNull, reason: '${c.title} w=$w');
      }
    });
  }
}
