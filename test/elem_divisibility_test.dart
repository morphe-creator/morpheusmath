import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'elementary_upper_kit.dart';

void main() {
  test('초5 약수와 배수 보충학습은 본편 화면 수에 넣지 않는다', () {
    final lessons = ElemConceptMarkdown.parseDocument(File('docs/elementary_concepts/g5-factor.md').readAsStringSync());
    final first = lessons.firstWhere((l) => l.treeId == '초5-약배-01');
    expect(first.toScreens(), hasLength(8));
    expect(first.plan!.steps.length, 8);
    expect(first.plan!.supplements, hasLength(4));
    expect(first.plan!.supplementAfter, 5);
    expect(first.plan!.supplements.every((s) => s.isSupplement), isTrue);
    expect(first.plan!.steps.every((s) => !s.isSupplement), isTrue);
    expect(first.plan!.supplements.last.beats.any((b) => b.prompt?.answer == '1'), isTrue);
    expect(unitG5ScreensUnchanged(), isTrue);
  });

  test('중1 소수 개념에 짧은 보충학습이 붙는다', () {
    final lessons = ElemConceptMarkdown.parseDocument(File('docs/elementary_concepts/m1-prime.md').readAsStringSync());
    final first = lessons.firstWhere((l) => l.treeId == '중1-소인-01');
    expect(first.plan!.supplements, hasLength(2));
    expect(first.plan!.supplementAfter, 6);
    expect(first.toScreens().length, first.plan!.steps.length);
    expect(first.plan!.supplements[0].beats.any((b) => b.prompt?.answer == '2'), isTrue);
    expect(first.plan!.supplements[1].beats.any((b) => b.prompt?.answer == '3'), isTrue);
  });

  test('배수 판정 연습 답을 직접 나누어 확인한다', () {
    expect(elemBlankDigit('52□4', 3), 1);
    expect(elemBlankDigit('5□2', 9), 2);
    expect(elemBlankDigit('3□6', 12), 3);
    expect(5214 % 3, 0);
    expect(522 % 9, 0);
    expect(336 % 12, 0);
    final r = Random(20261129);
    for (var i = 0; i < 80; i++) {
      _assertComputed(elemDivisibilityPractice(r, i));
      _assertComputed(elemDivisibilityPractice(r, i, middle: true));
    }
    final g5 = ElemCourses.forGrade(5)!.units.firstWhere((u) => u.id == 'g5-factor').trees.first.stages.first;
    final m1 = ElemCourses.forGrade(7)!.units.firstWhere((u) => u.id == 'm1-prime').trees.first.stages.first;
    for (final p in [...g5.buildSet(Random(7), count: 40), ...m1.buildSet(Random(11), count: 40)]) {
      expect(p.isCorrect(p.answer), isTrue, reason: p.prompt + ' => ' + p.answer);
    }
  });

  testWidgets('약수와 배수 Step 5부터 보충학습 단추가 열려 본편으로 돌아온다', (tester) async {
    await setLandscape(tester);
    final plan = ElemConceptMarkdown.parseDocument(File('docs/elementary_concepts/g5-factor.md').readAsStringSync())
        .firstWhere((l) => l.treeId == '초5-약배-01')
        .plan!;
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '약수와 배수', plan: plan)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-concept-supplement')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('elem-step-chip-5')));
    await tester.tap(find.byKey(const ValueKey('elem-step-chip-5')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-concept-supplement')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-concept-supplement')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-page-supplement')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-supplement-banner')), findsOneWidget);
    expect(find.text('보충학습'), findsWidgets);
    expect(find.byKey(const ValueKey('elem-concept-main')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-concept-main')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-page-supplement')), findsNothing);
    expect(find.byKey(const ValueKey('elem-concept-supplement')), findsOneWidget);
  });
}

bool unitG5ScreensUnchanged() {
  final tree = ElemCourses.forGrade(5)!.units.firstWhere((u) => u.id == 'g5-factor').trees.first;
  return tree.id == '초5-약배-01' && tree.screens.length == 8;
}

void _assertComputed(ElemProblem p) {
  expect(p.isCorrect(p.answer), isTrue, reason: '${p.prompt} => ${p.answer}');
  final ox = RegExp(r'^(\d+)은 (\d+)의 배수일까요').firstMatch(p.prompt);
  if (ox != null) {
    final n = int.parse(ox[1]!), d = int.parse(ox[2]!);
    expect(p.answer, n % d == 0 ? 'O' : 'X', reason: p.prompt);
    return;
  }
  final ch = RegExp(r'^다음 중 (\d+)의 배수인 것은').firstMatch(p.prompt);
  if (ch != null) {
    final d = int.parse(ch[1]!);
    expect(int.parse(p.answer) % d, 0, reason: p.prompt);
    for (final c in p.choices!) {
      if (c != p.answer) expect(int.parse(c) % d, isNot(0), reason: '$c vs $d');
    }
    return;
  }
  final blank = RegExp(r'^(.+?)이 (\d+)의 배수가 되도록').firstMatch(p.prompt);
  expect(blank, isNotNull, reason: 'unexpected prompt: ${p.prompt}');
  final t0 = blank![1]!, d = int.parse(blank[2]!);
  final n = int.parse(t0.replaceAll('□', p.answer));
  expect(n % d, 0, reason: p.prompt);
  final largest = p.prompt.contains('가장 큰');
  expect(int.parse(p.answer), elemBlankDigit(t0, d, largest: largest), reason: p.prompt);
}
