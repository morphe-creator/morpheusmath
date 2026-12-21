// 중1 · 중2 기약분수 답 문항 검사 (2026-11-30).
// 정비례 · 반비례 · x절편 · 닮음비 대응변 · 평행선 길이에 섞은 분수 답을 화면 글의 수로 직접 다시 계산하고,
// 분모 범위 · 약분 · 섞인 비율 · 숫자판(분수 칸) 입력을 확인한다. 확률은 원래 분수 답이라 약분만 확인한다.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

import 'elementary_upper_kit.dart';

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

ElemTree _tree(int grade, String id) => ElemCourses.forGrade(grade)!.units.expand((u) => u.allTrees).firstWhere((t) => t.id == id);

int _i(String s) => int.parse(s.replaceAll('−', '-'));

/// 답 문자열 → (분자, 분모). 분모는 양수.
(int, int) _ans(String a) {
  final m = RegExp(r'^(-?\d+)(?:/(\d+))?$').firstMatch(a)!;
  return (int.parse(m[1]!), m[2] == null ? 1 : int.parse(m[2]!));
}

/// 화면 글의 수로 다시 계산한 값(분자, 분모). 이 검사 대상 꼴이 아니면 null.
(int, int)? _recompute(String q) {
  RegExpMatch? m(String re) => RegExp(re).firstMatch(q);
  RegExpMatch? x;
  if ((x = m(r'^y가 x에 정비례하고 x = (\d+)일 때 y = (−?\d+)(?:이에요|예요)\. x = (\d+)일 때 y의 값은\?$')) != null) {
    return (_i(x![2]!) * _i(x[3]!), _i(x[1]!));
  }
  if ((x = m(r'^y가 x에 반비례하고 x = (\d+)일 때 y = (\d+)(?:이에요|예요)\. x = (\d+)일 때 y의 값은\?$')) != null) {
    return (_i(x![1]!) * _i(x[2]!), _i(x[3]!));
  }
  if ((x = m(r'^일차함수 y = (−?)(\d*)x(?: ([+−]) (\d+))?의 그래프의 x절편은\?$')) != null) {
    final a = (x![1] == '−' ? -1 : 1) * (x[2]!.isEmpty ? 1 : int.parse(x[2]!));
    final b = x[3] == null ? 0 : (x[3] == '−' ? -1 : 1) * int.parse(x[4]!);
    return (-b, a);
  }
  if ((x = m(r'^△ABC ∽ △DEF이고 닮음비가 (\d+) : (\d+)일 때, AB = (\d+) cm이면 DE의 길이는')) != null) {
    return (_i(x![3]!) * _i(x[2]!), _i(x[1]!));
  }
  if ((x = m(r'AB = (\d+) cm, BC = (\d+) cm, DE = (\d+) cm일 때, EF의 길이는')) != null) {
    return (_i(x![2]!) * _i(x[3]!), _i(x[1]!));
  }
  return null;
}

const _targets = [
  (7, '중1-좌표-02', 6),
  (7, '중1-좌표-03', 12),
  (8, '중2-일차함수-02', 4),
  (8, '중2-닮음-01', 4),
  (8, '중2-닮음-03', 9),
];

void main() {
  test('분수 답 문항: 직접 다시 계산한 값과 같고, 기약 · 분모 범위 · 분자 크기가 깔끔하다', () {
    for (final (g, id, maxDen) in _targets) {
      var frac = 0, whole = 0, checked = 0;
      final bad = <String>[];
      // 분수형을 섞은 첫 연습 단계(compute)만 본다.
      for (final s in [_tree(g, id).stages.first]) {
        for (var seed = 0; seed < 300; seed++) {
          for (final p in s.buildSet(Random(seed * 13 + 5), count: 30)) {
            if (p.isChoice) continue;
            final want = _recompute(p.prompt);
            final (n, d) = _ans(p.answer);
            expect(p.isCorrect(p.answer), isTrue, reason: p.prompt);
            if (d == 1) {
              whole++;
            } else {
              frac++;
              expect(p.isFraction, isTrue, reason: p.answer);
              if (_gcd(n, d) != 1 || d < 2 || d > maxDen || n.abs() > 60) bad.add('$id 지저분 ${p.prompt} => ${p.answer}');
              if (n < 0) expect(p.extraKeys, contains('-'), reason: p.prompt);
            }
            if (want == null) {
              if (d != 1) bad.add('$id 검산 꼴 아님 ${p.prompt}');
              continue;
            }
            checked++;
            if (want.$1 * d != n * want.$2) bad.add('$id ${p.prompt} => ${p.answer} (계산 ${want.$1}/${want.$2})');
          }
        }
      }
      expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(10).join('\n')}');
      // 자연수(정수) 유형을 그대로 두고 분수형을 섞는다.
      expect(frac, greaterThan(300), reason: id);
      expect(whole, greaterThan(frac), reason: id);
      expect(checked, greaterThan(frac), reason: id);
    }
  });

  test('확률 답은 모두 약분된 꼴(0, 1 또는 기약분수)이다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.trees.any((t) => t.id.startsWith('중2-확률')));
    var n = 0;
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (var seed = 0; seed < 60; seed++) {
          for (final p in s.buildSet(Random(seed), count: 30)) {
            if (p.isChoice || !p.answer.contains('/')) continue;
            final (a, b) = _ans(p.answer);
            expect(_gcd(a, b), 1, reason: '${s.id} ${p.prompt} => ${p.answer}');
            expect(a > 0 && a < b, isTrue, reason: '${s.id} ${p.answer}');
            n++;
          }
        }
      }
    }
    expect(n, greaterThan(1000));
  });

  testWidgets('분수 답을 숫자판(분수 칸)으로 입력해 통과한다: 반비례 · 닮음비', (tester) async {
    await setLandscape(tester);
    for (final (g, id) in const [(7, '중1-좌표-03'), (8, '중2-닮음-01')]) {
      final tree = _tree(g, id);
      final idx = tree.stages.indexWhere((s) => s.kind == ElemStageKind.compute);
      final stage = tree.stages[idx];
      final seed = List.generate(60, (s) => s).firstWhere((s) => stage.buildSet(Random(s), count: 10).any((p) => p.isFraction));
      final expected = stage.buildSet(Random(seed), count: 10);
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
        autoAdvance: const Duration(milliseconds: 10),
      )));
      await tester.pumpAndSettle();
      var fractionInputs = 0;
      var scrolledChoices = 0;
      for (final (index, p) in expected.indexed) {
        expect(find.textContaining('${index + 1} / ${expected.length} · 기준'), findsOneWidget,
            reason: '$id: 문제 순서 확인');
        if (p.isChoice) {
          final answerButton =
              find.byKey(ValueKey('elem-choice-${p.choices!.indexOf(p.answer)}'));
          if (answerButton.hitTestable().evaluate().isEmpty) {
            scrolledChoices++;
            await tester.scrollUntilVisible(
              answerButton,
              100,
              scrollable: find
                  .ancestor(of: answerButton, matching: find.byType(Scrollable))
                  .first,
            );
            await tester.pumpAndSettle();
          }
          expect(answerButton.hitTestable(), findsOneWidget, reason: p.prompt);
          await tester.tap(answerButton);
        } else {
          if (p.isFraction) {
            fractionInputs++;
            expect(find.byKey(const ValueKey('elem-frac-bar')), findsOneWidget,
                reason: p.prompt);
          }
          for (final ch in p.answer.split('')) {
            await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
            await tester.pump();
          }
          await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget, reason: id);
      expect(store.passed(stage.id), isTrue, reason: id);
      expect(fractionInputs, greaterThan(0), reason: id);
      // These landscape fixtures exercise the real scrolling path when needed.
      debugPrint('$id: fraction entries $fractionInputs, scrolled answers $scrolledChoices');
    }
  });
}
