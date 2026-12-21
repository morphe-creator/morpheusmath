// 분수 답 채점 정책 · 「(기약분수로)」 · 글자 크기 끝 단추 검사 (2026-11-30).
// 초1~4: 값이 같으면 약분 전 분수도 정답 + 「약분하면 더 좋아요」 안내.
// 초5 이상 · 중등: 정답 꼴(기약분수)만 정답 + 값이 같으면 「약분해서 기약분수로」 안내.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';

import 'elementary_upper_kit.dart';

const _p34 = ElemProblem(prompt: '□는?', answer: '3/4', explanation: 'e');

/// 학년 [grade] 에서 첫 문항이 분수 답인 (트리, 단계, 시드). [noNote] 면 문제 글에 「기약분수」가 없는 것만.
(ElemTree, int, int)? _firstFraction(int grade, {bool noNote = false}) {
  for (final t in ElemCourses.forGrade(grade)!.units.expand((u) => u.trees)) {
    for (var i = 0; i < t.stages.length; i++) {
      for (var seed = 0; seed < 30; seed++) {
        final p = t.stages[i].buildSet(Random(seed), count: 10).first;
        final v = ElemFractionPolicy.value(p.answer);
        if (!p.isFraction || v == null || v.$1 == 0 || v.$1.abs() * 2 >= 1000 || v.$2 * 2 >= 1000) continue;
        if (ElemFractionPolicy.unreduced(p.answer) || (noNote && p.prompt.contains('기약분수'))) continue;
        return (t, i, seed);
      }
    }
  }
  return null;
}

String _doubled(String answer) {
  final v = ElemFractionPolicy.value(answer)!;
  return '${v.$1 * 2}/${v.$2 * 2}';
}

Future<ElemProblem> _answerDoubled(WidgetTester tester, (ElemTree, int, int) at) async {
  final (tree, idx, seed) = at;
  final p = tree.stages[idx].buildSet(Random(seed), count: 10).first;
  SharedPreferences.setMockInitialValues({});
  final store = await ElemProgressStore.open();
  await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
    key: UniqueKey(),
    tree: tree,
    stageIndex: idx,
    random: Random(seed),
    store: store,
    enableSound: false,
    questionCount: 10,
    autoAdvance: const Duration(seconds: 30),
  )));
  await tester.pumpAndSettle();
  for (final ch in _doubled(p.answer).split('')) {
    await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
  await tester.pump();
  expect(tester.takeException(), isNull);
  return p;
}

void main() {
  test('학년 기준: 초1~4만 약분 전 분수를 받는다', () {
    expect([for (var g = 1; g <= 9; g++) ElemFractionPolicy.lenient(g)], [true, true, true, true, false, false, false, false, false]);
    expect(ElemFractionPolicy.lenient(null), isFalse);
  });

  test('채점: 정답 꼴은 언제나 정답, 값만 같은 약분 전 분수는 초1~4만 정답', () {
    for (final g in [3, 4]) {
      expect(ElemFractionPolicy.accepts(grade: g, problem: _p34, input: '6/8'), isTrue);
      expect(ElemFractionPolicy.accepts(grade: g, problem: _p34, input: '3/4'), isTrue);
      expect(ElemFractionPolicy.accepts(grade: g, problem: _p34, input: '5/8'), isFalse);
    }
    for (final g in [5, 6, 7, 8, 9]) {
      expect(ElemFractionPolicy.accepts(grade: g, problem: _p34, input: '6/8'), isFalse);
      expect(ElemFractionPolicy.accepts(grade: g, problem: _p34, input: '3/4'), isTrue);
    }
    const neg = ElemProblem(prompt: 'q', answer: '-2/3', explanation: 'e', signed: true);
    expect(ElemFractionPolicy.accepts(grade: 4, problem: neg, input: '-4/6'), isTrue);
    expect(ElemFractionPolicy.accepts(grade: 4, problem: neg, input: '4/6'), isFalse);
    // 초3~4 데이터는 약분 전 꼴로 저장된 답(예: 1/4 + 1/4 = 2/4)이 있어, 약분한 답도 받는다.
    const g4 = ElemProblem(prompt: '1/4 + 1/4 = ?', answer: '2/4', explanation: 'e');
    expect(ElemFractionPolicy.accepts(grade: 4, problem: g4, input: '1/2'), isTrue);
    // 저장된 답이 약분 전 꼴이면(초5 응용 일부) 고학년도 기약분수를 받는다. 약분 전 다른 꼴은 받지 않는다.
    expect(ElemFractionPolicy.accepts(grade: 5, problem: g4, input: '1/2'), isTrue);
    expect(ElemFractionPolicy.accepts(grade: 5, problem: g4, input: '3/6'), isFalse);
    const mixed = ElemProblem(prompt: 'q', answer: '1 1/2', explanation: 'e');
    expect(ElemFractionPolicy.accepts(grade: 4, problem: mixed, input: '6/4'), isTrue);
    expect(ElemFractionPolicy.accepts(grade: 4, problem: mixed, input: '3/2'), isTrue, reason: '초1~4는 값이 같으면 정답');
    expect(ElemFractionPolicy.accepts(grade: 6, problem: mixed, input: '3/2'), isFalse, reason: '고학년은 정답 꼴만');
  });

  test('안내 문구', () {
    expect(ElemFractionPolicy.feedbackHint(grade: 4, problem: _p34, input: '6/8', correct: true), '약분하면 더 좋아요 ({6/8} → {3/4})');
    expect(ElemFractionPolicy.feedbackHint(grade: 8, problem: _p34, input: '6/8', correct: false), '값은 같아요. 약분해서 기약분수로 써야 해요 ({6/8} → {3/4})');
    expect(ElemFractionPolicy.feedbackHint(grade: 5, problem: _p34, input: '6/8', correct: false), contains('약분해서 기약분수로'));
    expect(ElemFractionPolicy.feedbackHint(grade: 8, problem: _p34, input: '5/8', correct: false), isNull);
    expect(ElemFractionPolicy.feedbackHint(grade: 4, problem: _p34, input: '3/4', correct: true), isNull);
    const two = ElemProblem(prompt: 'q', answer: '2', explanation: 'e');
    expect(ElemFractionPolicy.feedbackHint(grade: 4, problem: two, input: '4/2', correct: false), isNull, reason: '정수 답 문항은 분수 칸이 없다');
  });

  test('「(기약분수로)」: 분수 답 주관식에만, 한 번만', () {
    expect(ElemFractionPolicy.notedPrompt(_p34), '□는? (기약분수로)');
    const has = ElemProblem(prompt: '0.4를 기약분수로 나타내면?', answer: '2/5', explanation: 'e');
    expect(ElemFractionPolicy.notedPrompt(has), has.prompt);
    const whole = ElemProblem(prompt: 'q', answer: '7', explanation: 'e');
    expect(ElemFractionPolicy.notedPrompt(whole), 'q');
    const choice = ElemProblem(prompt: 'q', answer: '3/4', explanation: 'e', choices: ['3/4', '1/2']);
    expect(ElemFractionPolicy.notedPrompt(choice), 'q');
  });

  testWidgets('초4 분수 답: 약분 전 분수도 맞았어요 + 약분 안내', (tester) async {
    await setLandscape(tester);
    final at = _firstFraction(4) ?? _firstFraction(3);
    expect(at, isNotNull);
    final p = await _answerDoubled(tester, at!);
    expect(find.textContaining('맞았어요', findRichText: true), findsOneWidget, reason: p.prompt);
    expect(find.byKey(const ValueKey('elem-reduce-hint')), findsOneWidget);
    expect(find.textContaining('(기약분수로)', findRichText: true), findsNothing, reason: '초등 화면에는 붙이지 않는다');
  });

  testWidgets('초5 분수 답: 약분 전 분수는 오답 + 약분 안내', (tester) async {
    await setLandscape(tester);
    final at = _firstFraction(5);
    expect(at, isNotNull);
    final p = await _answerDoubled(tester, at!);
    expect(find.textContaining('정답은', findRichText: true), findsOneWidget, reason: p.prompt);
    expect(find.byKey(const ValueKey('elem-reduce-hint')), findsOneWidget);
  });

  testWidgets('중2 분수 답: 문제 끝에 (기약분수로), 약분 전 분수는 오답 + 안내', (tester) async {
    await setLandscape(tester);
    final at = _firstFraction(8, noNote: true);
    expect(at, isNotNull);
    final p = await _answerDoubled(tester, at!);
    expect(find.text('${p.prompt} (기약분수로)', findRichText: true), findsOneWidget);
    // 풀이는 문제 칸 안에서 스크롤해 볼 수 있다.
    final scroll = find.descendant(of: find.byKey(const ValueKey('elem-problem-question')), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.byKey(const ValueKey('elem-reduce-hint')), 80, scrollable: scroll);
    expect(find.byKey(const ValueKey('elem-reduce-hint')), findsOneWidget);
    expect(find.textContaining('약분해서 기약분수로', findRichText: true), findsOneWidget);
  });

  testWidgets('글자 크기 끝(1.6 · 0.7)에 닿으면 그쪽 단추는 흐리고 눌리지 않는다', (tester) async {
    await setLandscape(tester);
    final tree = ElemCourses.forGrade(8)!.units.expand((u) => u.allTrees).firstWhere((t) => t.id == '중2-닮음-01');
    InkWell ink(String k) => tester.widget<InkWell>(find.descendant(of: find.byKey(ValueKey(k)), matching: find.byType(InkWell)));
    Color glyph(String k) => tester.widget<Text>(find.descendant(of: find.byKey(ValueKey(k)), matching: find.byType(Text))).style!.color!;
    for (final (v, off, on) in const [(1.6, 'elem-scale-left-up', 'elem-scale-left-down'), (0.7, 'elem-scale-left-down', 'elem-scale-left-up')]) {
      SharedPreferences.setMockInitialValues({ElemTextScale.leftKey: v});
      final store = await ElemProgressStore.open();
      await tester.pumpWidget(elemTestApp(ElemPracticeScreen(key: UniqueKey(), tree: tree, stageIndex: 0, random: Random(1), store: store, enableSound: false, questionCount: 10)));
      await tester.pumpAndSettle();
      expect(ink(off).onTap, isNull, reason: '$v $off');
      expect(ink(on).onTap, isNotNull, reason: '$v $on');
      expect(glyph(off).a, lessThan(0.5), reason: '흐리게');
      expect(glyph(on).a, 1.0);
      await tester.tap(find.byKey(ValueKey(off)), warnIfMissed: false);
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble(ElemTextScale.leftKey), v);
      final enabled = find.byKey(ValueKey(on));
      expect(enabled.hitTestable(), findsOneWidget);
      await tester.tap(enabled);
      await tester.pumpAndSettle();
      expect(prefs.getDouble(ElemTextScale.leftKey), v == 0.7 ? 0.85 : 1.4);
    }
  });
}
