import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

void main() {
  final course = ElemCourses.forGrade(1)!;

  test('초1은 1학기 5단원, 2학기 6단원(경기 2024 순서)', () {
    expect(course.unitsForTerm(1).map((u) => u.title).toList(),
        ['9까지의 수', '여러 가지 모양', '덧셈과 뺄셈', '비교하기', '50까지의 수']);
    expect(course.unitsForTerm(2).map((u) => u.title).toList(),
        ['100까지의 수', '덧셈과 뺄셈(1)', '모양과 시각', '덧셈과 뺄셈(2)', '규칙 찾기', '덧셈과 뺄셈(3)']);
    expect(ElemCourses.readyGrades.take(2), [1, 2]);
  });

  test('덧셈과 뺄셈 8트리가 권장순으로 들어 있다', () {
    final ids = [
      for (final u in course.units)
        if (u.title.startsWith('덧셈과 뺄셈'))
          for (final t in u.trees) t.id,
    ];
    expect(ids, [for (var i = 1; i <= 8; i++) '초1-덧뺄-0$i']);
  });

  test('모든 대단원에 1순환 트리와 2순환(응용·심화) 트리가 있다', () {
    for (final u in course.units) {
      expect(u.trees, isNotEmpty, reason: u.title);
      expect(u.trees.every((t) => t.cycle == ElemCycle.foundation), isTrue, reason: u.title);
      expect(u.applied.cycle, ElemCycle.applied, reason: u.title);
      expect(u.treesFor(ElemCycle.applied), [u.applied]);
      // 2순환은 다시 강의하지 않고 짧은 떠올리기만.
      expect(u.applied.screens.length, lessThanOrEqualTo(2), reason: u.title);
      expect(u.applied.stages.length, 5, reason: u.title);
      expect(u.applied.stages.every((s) => s.kind == ElemStageKind.applied), isTrue);
      for (final t in u.trees) {
        expect(t.screens.length, inInclusiveRange(3, 8), reason: t.id);
        expect(t.stages.first.kind, ElemStageKind.compute, reason: t.id);
        expect(t.achievementCodes, isNotEmpty);
      }
    }
  });

  test('단계 ID와 유형 ID는 겹치지 않는다', () {
    final stageIds = <String>{};
    final typeIds = <String>{};
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          expect(stageIds.add(s.id), isTrue, reason: s.id);
          expect(typeIds.add(s.typeId), isTrue, reason: s.typeId);
          expect(s.questionCount, 10);
          expect(s.passCorrect, 9);
        }
      }
    }
  });

  test('파일럿 모으기와 가르기: 사양 7화면과 예제 4개', () {
    final t = tree1GatherSplit;
    expect(t.screens.length, 7);
    expect(t.screens.first.lines.single.text, '간식을 모으고 나눌 때 쓰는 배움이에요.');
    expect(t.screens[1].lines.map((l) => l.text), ['과자 3개와 2개를 모으면요?', '모두 5개가 돼요.']);
    expect(t.screens[1].lines.first.kind, ElemLineKind.student);
    expect(t.screens[1].lines.last.kind, ElemLineKind.teacher);
    expect(t.screens[2].lines.last.kind, ElemLineKind.why);
    expect(t.screens[5].lines.map((l) => l.kind), [ElemLineKind.core, ElemLineKind.remember]);
    expect(t.screens[6].check!.reveal, '4하고 3을 모으면 7대예요.');
    expect(t.examples.length, 4);
    expect(t.examples[3].check!.choices, ['6 − 2', '6 + 2', '2 − 6', '2 + 6']);
    expect(t.stages.map((s) => s.kind), [
      ElemStageKind.compute,
      ElemStageKind.wordPicture,
      ElemStageKind.wordHint,
      ElemStageKind.wordText,
    ]);
    expect(t.stages.skip(1).map((s) => s.seconds), [8, 10, 12]);
  });

  test('모든 단계가 깔끔한 문항 10개를 만든다(여러 시드)', () {
    final bad = RegExp(r'\(는\)|\(를\)|\(가\)|\(이\)|은\(|null|NaN');
    for (var seed = 0; seed < 25; seed++) {
      final r = Random(seed);
      for (final u in course.units) {
        for (final t in u.allTrees) {
          for (final s in t.stages) {
            final set = s.buildSet(r);
            expect(set.length, 10, reason: s.id);
            for (final p in set) {
              expect(bad.hasMatch(p.prompt), isFalse, reason: '${s.id}: ${p.prompt}');
              expect(bad.hasMatch(p.explanation), isFalse, reason: '${s.id}: ${p.explanation}');
              expect(p.explanation.trim(), isNotEmpty);
              if (p.isChoice) {
                expect(p.choices, contains(p.answer), reason: '${s.id}: ${p.prompt}');
                expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id}: ${p.choices}');
                expect(p.choices!.length, inInclusiveRange(2, 4));
              } else {
                final v = int.tryParse(p.answer);
                expect(v, isNotNull, reason: '${s.id}: ${p.answer}');
                expect(v, inInclusiveRange(0, 100), reason: '${s.id}: ${p.prompt} = ${p.answer}');
              }
              if (s.kind == ElemStageKind.wordText) {
                expect(p.figure, isNull, reason: '문장만 단계에는 그림이 없다: ${s.id}');
              }
              if (s.kind == ElemStageKind.wordPicture) {
                expect(p.figure, isNotNull, reason: '그림 단계에는 그림이 있다: ${s.id}');
              }
            }
          }
        }
      }
    }
  });

  test('모으기·가르기 연산은 9 이하 자연수만 쓴다', () {
    final s = tree1GatherSplit.stages.first;
    for (var seed = 0; seed < 30; seed++) {
      for (final p in s.buildSet(Random(seed))) {
        final nums = RegExp(r'\d+').allMatches(p.prompt).map((m) => int.parse(m.group(0)!));
        expect(nums.every((n) => n >= 1 && n <= 9), isTrue, reason: p.prompt);
        expect(int.parse(p.answer), inInclusiveRange(1, 9));
      }
    }
  });

  test('받아올림·받아내림 트리는 정말 받아올림·받아내림이 있다', () {
    for (var seed = 0; seed < 40; seed++) {
      final r = Random(seed);
      final (a, b) = carryPair(r);
      expect(a + b, inInclusiveRange(11, 18));
      expect(a, lessThanOrEqualTo(9));
      expect(b, lessThanOrEqualTo(9));
      final (c, d) = borrowPair(r);
      expect(c, inInclusiveRange(11, 18));
      expect(d, greaterThan(c % 10));
      expect(d, lessThanOrEqualTo(9));
      final (e, f) = noCarryPair(r);
      expect(e % 10 + f % 10, lessThan(10));
      expect(e + f, lessThan(100));
      final (g, h) = noBorrowPair(r);
      expect(g % 10, greaterThanOrEqualTo(h % 10));
      expect(g, greaterThan(h));
    }
  });

  test('식 고르기 보기: 정답 하나, 덧셈은 a+b 와 b+a 를 같이 두지 않는다', () {
    for (var seed = 0; seed < 30; seed++) {
      final r = Random(seed);
      final a = rnd(r, 1, 8);
      final b = rnd(r, 1, 9 - a);
      final add = exprChoices(r, a, b, add: true);
      expect(add, contains(plus(a, b)));
      if (a != b) expect(add, isNot(contains(plus(b, a))));
      expect(add.length, 4);
      final big = a + b;
      final sub = exprChoices(r, big, b, add: false);
      expect(sub, contains(minus(big, b)));
      expect(sub.length, 4);
    }
  });

  test('통과 기준: 10문항 중 9개 + 평균 시간', () {
    final s = tree1GatherSplit.stages[1]; // 8초
    expect(ElemPassPolicy.judge(correct: 9, total: 10, averageSeconds: 7.9, stage: s), ElemVerdict.passed);
    expect(ElemPassPolicy.judge(correct: 10, total: 10, averageSeconds: 9, stage: s), ElemVerdict.accurateButSlow);
    expect(ElemPassPolicy.judge(correct: 8, total: 10, averageSeconds: 3, stage: s), ElemVerdict.retry);
    expect(
      ElemPassPolicy.judge(correct: 4, total: 10, averageSeconds: 3, stage: tree1GatherSplit.stages[2], hasLowerStage: true),
      ElemVerdict.stepDown,
    );
  });

  test('조사 고르기', () {
    expect(yeyo('7개'), '7개예요');
    expect(yeyo('5명'), '5명이에요');
    expect(waGwa(3), '3과');
    expect(waGwa(2), '2와');
    expect(eunNeun(10), '10은');
    expect(eunNeun(5), '5는');
    expect(euro(3), '3으로');
    expect(euro(7), '7로');
    expect(euro(4), '4로');
    expect(eulReul('사탕'), '사탕을');
    expect(iGa('귤'), '귤이');
  });
}
