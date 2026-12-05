// 중등 사회 단원 문제 DB(마무리 · 개념별 연습) 검사 · 화면 동작.
// - DB 충분성: 마무리 ≥ 20(권장 30) · 유형 균형(5지선다 ≥ 12 · ㄱㄴㄷ ≥ 4 · 주관식 ≥ 2) · 개념마다 ≥ 3
// - 개념별 연습 5~6(O/X 3~4 · 5지선다 2), 마무리와 겹침 없음
// - 뽑기: 바로 전 세트와 겹치지 않음 · 문항 수 팝업(10 · 15 · 20, DB 보다 큰 수는 못 고름) · 별은 정답률
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_quiz.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  final banks = <String, MidSocQuizBank>{};
  for (final id in ['ms1-01', 'ms1-02', 'ms1-03', 'ms1-05', 'ms1-06', 'ms1-07', 'ms1-09', 'ms2-10', 'ms2-03', 'ms2-04', 'ms1-04', 'ms2-08', 'ms2-05', 'ms1-08', 'ms2-09', 'ms2-07', 'ms1-10', 'ms2-01', 'ms2-02', 'ms2-06']) {
    final s = midSocMathStyleFor(id)!;
    final q = s.nodes.where((n) => n.kind == MidSocMathKind.quiz).toList();
    if (q.isNotEmpty) banks[id] = q.first.bank!();
  }

  test('마무리 노드가 있는 단원(지금 1-02 · 1-03 부터) · wrap 바로 앞', () {
    expect(banks.keys, containsAll(['ms1-01', 'ms1-02', 'ms1-03', 'ms1-05', 'ms1-06', 'ms1-07', 'ms1-09', 'ms2-10', 'ms2-03', 'ms2-04', 'ms1-04', 'ms2-08', 'ms2-05', 'ms1-08', 'ms2-09', 'ms2-07', 'ms1-10', 'ms2-01', 'ms2-02', 'ms2-06']), reason: '완성 19단원 모두 문제 DB');
    for (final id in banks.keys) {
      final n = midSocMathStyleFor(id)!.nodes;
      final qi = n.indexWhere((x) => x.kind == MidSocMathKind.quiz);
      expect(n[qi + 1].kind, MidSocMathKind.wrap, reason: id);
      for (var i = 0; i < n.length; i++) {
        if (n[i].kind == MidSocMathKind.practice) expect(n[i - 1].kind, MidSocMathKind.concept, reason: '$id 개념 바로 뒤');
      }
    }
  });

  for (final e in banks.entries) {
    group('${e.key} 문제 DB', () {
      final b = e.value;
      test('충분성 · 유형 균형 · 개념 분포', () {
        final f = b.finals;
        expect(f.length, greaterThanOrEqualTo(20));
        int c(MidSocQuizType t) => f.where((q) => q.type == t).length;
        expect(c(MidSocQuizType.choice), greaterThanOrEqualTo(12));
        expect(c(MidSocQuizType.abc), greaterThanOrEqualTo(4));
        expect(c(MidSocQuizType.short), greaterThanOrEqualTo(2));
        expect(c(MidSocQuizType.ox), 0, reason: 'O/X 는 개념별 연습에서만');
        final concepts = f.map((q) => q.concept).toSet();
        for (final k in concepts) {
          expect(f.where((q) => q.concept == k).length, greaterThanOrEqualTo(3), reason: k);
        }
      });
      test('문항 꼴: 보기 5 · ㄱㄴㄷ 정답 꼴 · 주관식 비슷한 답 · 해설 · id 겹침 없음', () {
        final ids = <String>{};
        for (final q in b.items) {
          expect(ids.add(q.id), isTrue, reason: q.id);
          expect(q.explain.length, greaterThanOrEqualTo(12), reason: q.id);
          switch (q.type) {
            case MidSocQuizType.choice:
              expect(q.choices.toSet().length, 5, reason: q.id);
              expect(q.answer, inInclusiveRange(0, 4));
            case MidSocQuizType.abc:
              expect(q.abc.length, 3);
              expect(midSocAbcAnswer([for (final a in q.abc) a.truth]), q.answer, reason: q.id);
            case MidSocQuizType.short:
              expect(q.accept, isNotEmpty);
              expect(q.isRight(text: ' ${q.accept.first} '), isTrue);
              expect(q.isRight(text: '모르겠어요'), isFalse);
            case MidSocQuizType.ox:
              expect(q.use, 'practice');
          }
        }
      });
      test('개념별 연습 5~6(O/X 3~4 · 선다 2) · 마무리와 같은 문항 없음', () {
        final finals = b.finals.map((q) => q.question).toSet();
        final concepts = b.items.where((q) => q.use == 'practice').map((q) => q.concept).toSet();
        for (final k in concepts) {
          final p = b.practice(k);
          expect(p.length, inInclusiveRange(5, 6), reason: k);
          expect(p.where((q) => q.type == MidSocQuizType.ox).length, inInclusiveRange(3, 4));
          expect(p.where((q) => q.type == MidSocQuizType.choice).length, 2);
          for (final q in p) {
            expect(finals.contains(q.question), isFalse, reason: q.id);
          }
        }
      });
      test('뽑기: 10 · 15 · 20 · 바로 전 세트와 겹치지 않음 · ㄱㄴㄷ 2~3 · 주관식 1~2(10문항)', () {
        for (var seed = 0; seed < 20; seed++) {
          final r = Random(seed);
          final a = midSocPickFinal(b.finals, 10, rng: r);
          expect(a.length, 10);
          expect(a.map((q) => q.id).toSet().length, 10);
          expect(a.where((q) => q.type == MidSocQuizType.abc).length, inInclusiveRange(2, 3));
          expect(a.where((q) => q.type == MidSocQuizType.short).length, inInclusiveRange(1, 2));
          final bb = midSocPickFinal(b.finals, 10, avoid: a.map((q) => q.id).toSet(), rng: r);
          expect(bb.map((q) => q.id).toSet().intersection(a.map((q) => q.id).toSet()), isEmpty);
          if (b.finals.length >= 20) expect(midSocPickFinal(b.finals, 20, rng: r).length, 20);
        }
      });
    });
  }

  test('별은 문항 수와 상관없이 정답률', () {
    expect(midSocQuizStars(10, 10), 3);
    expect(midSocQuizStars(20, 20), 3);
    expect(midSocQuizStars(8, 10), 2);
    expect(midSocQuizStars(16, 20), 2);
    expect(midSocQuizStars(12, 15), 2);
    expect(midSocQuizStars(7, 10), 1);
  });

  testWidgets('화면: 팝업으로 10문항 고르기 → 다 풀면 별 · 다시 풀기는 같은 팝업, 작은 DB 는 큰 수 못 고름', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final b = banks['ms1-02']!;
    int? got;
    await t.pumpWidget(MaterialApp(home: MidSocQuizScreen(title: '마무리', unitId: 'ms1-02', bank: b, accent: 0xFF2E6B4F, seed: 1, onFinished: (s) => got = s)));
    await _settle(t);
    expect(find.byKey(const ValueKey('msoc-quiz-count')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('msoc-quiz-count-10')));
    await _settle(t);
    for (var i = 0; i < 10; i++) {
      if (find.byKey(const ValueKey('msoc-quiz-input')).evaluate().isNotEmpty) {
        await t.enterText(find.byKey(const ValueKey('msoc-quiz-input')), '모름');
      } else {
        // 두 번 터치로 확정: 객관식 · O/X 에는 「확인」 단추가 없다.
        expect(find.byKey(const ValueKey('msoc-quiz-check')), findsNothing);
        await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-0')));
        await t.pump();
        await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-0')));
      }
      await t.pump();
      if (find.byKey(const ValueKey('msoc-quiz-input')).evaluate().isNotEmpty) {
        await t.tap(find.byKey(const ValueKey('msoc-quiz-check')));
      }
      await _settle(t);
      expect(find.byKey(const ValueKey('msoc-quiz-feedback')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('msoc-quiz-next')));
      await _settle(t);
    }
    expect(find.byKey(const ValueKey('msoc-quiz-stars')), findsOneWidget);
    expect(got, isNotNull);
    await t.tap(find.byKey(const ValueKey('msoc-quiz-again')));
    await _settle(t);
    expect(find.byKey(const ValueKey('msoc-quiz-count')), findsOneWidget);
    expect(t.takeException(), isNull);

    final small = MidSocQuizBank(unitId: 'x', items: b.finals.take(12).toList());
    await t.pumpWidget(MaterialApp(key: UniqueKey(), home: MidSocQuizScreen(title: '마무리', unitId: 'x', bank: small, accent: 0xFF2E6B4F, onFinished: (_) {})));
    await _settle(t);
    final w15 = t.widget(find.byKey(const ValueKey('msoc-quiz-count-15')));
    expect((w15 as dynamic).onTap, isNull);
  });

  testWidgets('두 번 터치 확정: 첫 터치는 강조 + 안내, 다른 보기는 선택만 옮김, 같은 보기를 다시 누르면 채점 · 안내는 처음 3번만', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final b = banks['ms1-02']!;
    final choice = b.finals.firstWhere((q) => q.type == MidSocQuizType.choice);
    final one = MidSocQuizBank(unitId: 'x', items: [for (var k = 0; k < 5; k++) choice]);
    await t.pumpWidget(MaterialApp(home: MidSocQuizScreen(title: '마무리', unitId: 'x', bank: one, accent: 0xFF2E6B4F, seed: 1, initialCount: 5, onFinished: (_) {})));
    await _settle(t);
    var hints = 0;
    for (var round = 0; round < 5; round++) {
      expect(find.byKey(const ValueKey('msoc-quiz-check')), findsNothing, reason: '객관식은 확인 단추 없음');
      expect(find.byKey(const ValueKey('msoc-quiz-hint')), findsNothing);
      await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-1')));
      await _settle(t);
      expect(find.byKey(const ValueKey('msoc-quiz-feedback')), findsNothing, reason: '첫 터치는 채점하지 않음');
      final shown = find.byKey(const ValueKey('msoc-quiz-hint')).evaluate().isNotEmpty;
      if (shown) hints++;
      expect(shown, round < 3, reason: '안내는 처음 3번만');
      await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-2')));
      await _settle(t);
      expect(find.byKey(const ValueKey('msoc-quiz-feedback')), findsNothing, reason: '다른 보기를 누르면 선택만 옮김');
      await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-2')));
      await _settle(t);
      expect(find.byKey(const ValueKey('msoc-quiz-feedback')), findsOneWidget, reason: '같은 보기를 다시 누르면 확정');
      expect(find.byKey(const ValueKey('msoc-quiz-hint')), findsNothing);
      await t.tap(find.byKey(const ValueKey('msoc-quiz-next')));
      await _settle(t);
    }
    expect(hints, 3);
    expect((await SharedPreferences.getInstance()).getInt('mid_soc_quiz_double_tap_hint_count'), 3);
    expect(t.takeException(), isNull);
  });

  testWidgets('O/X 도 두 번 터치로 확정', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final b = banks['ms1-07']!;
    final ox = MidSocQuizBank(unitId: 'x', items: b.items.where((q) => q.type == MidSocQuizType.ox).take(2).toList());
    await t.pumpWidget(MaterialApp(home: MidSocQuizScreen(title: '연습', unitId: 'x', bank: ox, concept: ox.items.first.concept, accent: 0xFF2E6B4F, seed: 1, onFinished: (_) {})));
    await _settle(t);
    expect(find.byKey(const ValueKey('msoc-quiz-check')), findsNothing);
    await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-0')));
    await _settle(t);
    expect(find.byKey(const ValueKey('msoc-quiz-feedback')), findsNothing);
    expect(find.byKey(const ValueKey('msoc-quiz-hint')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('msoc-quiz-choice-0')));
    await _settle(t);
    expect(find.byKey(const ValueKey('msoc-quiz-feedback')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
