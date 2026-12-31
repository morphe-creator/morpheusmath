// 중1 도형 단원(기본 도형 · 작도와 합동 · 평면도형과 입체도형) 그림 문항 검사 (2026-11-30).
// 합동: 두 삼각형 그림에서 대응을 찾아야 풀리고, 문장에 답이 없다. 그림의 길이 · 각 · 표시는 실제 모양과 맞는다.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';

import 'elementary_upper_kit.dart';
import 'mid2_geo_test_kit.dart' show geoFigureProblem, len, angAt;

ElemTree _tree(String id) => ElemCourses.forGrade(7)!.units.expand((u) => u.allTrees).firstWhere((t) => t.id == id);

Iterable<(ElemStage, ElemProblem)> _problems(List<String> unitIds, int seeds) sync* {
  for (final u in ElemCourses.forGrade(7)!.units.where((u) => unitIds.contains(u.id))) {
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (var seed = 0; seed < seeds; seed++) {
          for (final p in s.buildSet(Random(seed * 17 + 1), count: 30)) {
            yield (s, p);
          }
        }
      }
    }
  }
}

/// '△ABC ≡ △XYZ' 에서 꼭짓점 대응.
Map<String, String>? _corr(String prompt) {
  final m = RegExp(r'△ABC ≡ △([DEF]{3})').firstMatch(prompt);
  if (m == null) return null;
  final r = m[1]!;
  final out = {'A': r[0], 'B': r[1], 'C': r[2]};
  return {...out, for (final e in out.entries) e.value: e.key};
}

void main() {
  test('그림이 실제 모양과 맞고(각 · 길이 비율 · 같은 표시), 세트마다 30문항이 겹치지 않는다', () {
    var figs = 0;
    for (final (s, p) in _problems(const ['m1-geo', 'm1-construct', 'm1-plane'], 20)) {
      expect(p.isCorrect(p.answer), isTrue, reason: p.prompt);
      final f = p.figure;
      if (f is ElemGeoFigure) {
        expect(geoFigureProblem(f), isNull, reason: '${s.id} ${p.prompt}');
        figs++;
      }
    }
    expect(figs, greaterThan(5000));
    for (final u in ElemCourses.forGrade(7)!.units.where((u) => const ['m1-geo', 'm1-construct', 'm1-plane'].contains(u.id))) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          final set = s.buildSet(Random(3), count: 30);
          expect(set.length, 30, reason: s.id);
          expect(set.map((p) => p.key).toSet().length, 30, reason: s.id);
        }
      }
    }
  });

  test('합동: 모든 문항에 두 삼각형 그림이 있고, 답은 문장이 아니라 그림의 대응에서 나온다', () {
    final con = _tree('중1-작도-03');
    final applied = _tree('중1-작도-응용');
    final stages = [...con.stages, applied.stages.firstWhere((s) => s.title == '합동의 대응')];
    var sides = 0, angles = 0, perims = 0, conds = 0;
    for (final s in stages) {
      for (var seed = 0; seed < 40; seed++) {
        for (final p in s.buildSet(Random(seed), count: 30)) {
          final f = p.figure;
          expect(f, isA<ElemGeoFigure>(), reason: p.prompt);
          final g = f as ElemGeoFigure;
          expect(g.polygon, ['A', 'B', 'C'], reason: p.prompt);
          expect(g.segments.length, 3, reason: p.prompt);
          final pts = {for (final (n, x, y) in g.points) n: (x, y)};
          // 오른쪽 삼각형은 왼쪽과 합동(대응변 길이가 같다)이고, 그대로 옮긴 모양이 아니다.
          final c = _corr(p.prompt) ?? {'A': 'D', 'B': 'E', 'C': 'F'};
          if (_corr(p.prompt) != null) {
            for (final e in const ['AB', 'BC', 'CA']) {
              expect(len(pts[e[0]]!, pts[e[1]]!), closeTo(len(pts[c[e[0]]!]!, pts[c[e[1]]!]!), 1e-2), reason: p.prompt);
            }
          }
          if (p.isChoice) {
            conds++;
            continue;
          }
          // 답이 문장에 그대로 나오지 않는다.
          expect(RegExp('(^|[^0-9])${p.answer}(cm| cm|°)').hasMatch(p.prompt), isFalse, reason: p.prompt);
          final qSide = [for (final (a, b, l) in g.sideLabels) if (l == '?') '$a$b'];
          final qAng = [for (final (a, v, b, l) in g.angles) if (l == '?') (a, v, b)];
          if (qSide.isNotEmpty) {
            final q = qSide.single;
            expect('${len(pts[q[0]]!, pts[q[1]]!).round()}', p.answer, reason: p.prompt);
            final k = '${c[q[0]]}${c[q[1]]}';
            final shown = {for (final (a, b, l) in g.sideLabels) '$a$b': l};
            expect(shown[k] ?? shown[k.split('').reversed.join()], '${p.answer} cm', reason: '대응변에 값이 보인다: ${p.prompt}');
            // 미끼: 다른 길이도 함께 보인다.
            expect(g.sideLabels.where((s) => s.$3.endsWith(' cm')).length, greaterThanOrEqualTo(2), reason: p.prompt);
            sides++;
          } else if (qAng.isNotEmpty) {
            final (a, v, b) = qAng.single;
            expect(angAt(pts[a]!, pts[v]!, pts[b]!), closeTo(double.parse(p.answer), 0.6), reason: p.prompt);
            expect(g.angles.where((x) => x.$4.endsWith('°')).length, 2, reason: p.prompt);
            angles++;
          } else {
            expect(p.prompt, contains('둘레'));
            final ps = [for (final (n, x, y) in g.points) if ('ABC'.contains(n)) (x, y)];
            expect('${(len(ps[0], ps[1]) + len(ps[1], ps[2]) + len(ps[2], ps[0])).round()}', p.answer, reason: p.prompt);
            perims++;
          }
        }
      }
    }
    expect(sides, greaterThan(200));
    expect(angles, greaterThan(200));
    expect(perims, greaterThan(100));
    expect(conds, greaterThan(200));
  });

  test('합동 조건: 그림의 눈금 · 각 표시로 조건을 직접 가려 정답과 맞춘다', () {
    final s = _tree('중1-작도-03').stages.first;
    final seen = <String>{};
    for (var seed = 0; seed < 60; seed++) {
      for (final p in s.buildSet(Random(seed), count: 30).where((p) => p.isChoice)) {
        final g = p.figure as ElemGeoFigure;
        final ticks = {for (final (a, b, k) in g.ticks) if ('ABC'.contains(a) && 'ABC'.contains(b)) '$a$b': k};
        final marks = {for (final (_, v, _, _) in g.angles) if ('ABC'.contains(v)) v};
        expect(g.ticks.length, ticks.length * 2, reason: '두 삼각형에 같은 표시: ${p.prompt}');
        final String kind;
        if (ticks.length == 3 && marks.isEmpty) {
          kind = 'SSS';
        } else if (ticks.length == 2 && marks.length == 1) {
          kind = ticks.keys.every((e) => e.contains(marks.single)) ? 'SAS' : 'SSA';
        } else if (ticks.length == 1 && marks.length == 2) {
          kind = marks.every((v) => ticks.keys.single.contains(v)) ? 'ASA' : 'AAS';
        } else {
          kind = ticks.isEmpty && marks.length == 3 ? 'AAA' : '?';
        }
        if (p.choices!.contains('SSS')) {
          expect(p.answer, kind, reason: p.prompt);
        } else {
          expect(p.answer == '합동이다', const ['SSS', 'SAS', 'ASA'].contains(kind), reason: '$kind ${p.prompt}');
        }
        seen.add(kind);
      }
    }
    expect(seen, containsAll(['SSS', 'SAS', 'ASA', 'SSA', 'AAA']));
  });

  test('기본 도형 · 작도 · 입체: 그림 문항은 그림에서 재거나 읽은 값으로 답이 맞는다', () {
    for (final (s, p) in _problems(const ['m1-geo', 'm1-construct', 'm1-plane'], 10)) {
      final f = p.figure;
      if (f is ElemGeoFigure) {
        final pts = {for (final (n, x, y) in f.points) n: (x, y)};
        final xs = [for (final (a, v, b, l) in f.angles) if (l == 'x') (a, v, b)];
        if (xs.length == 1) {
          final (a, v, b) = xs.single;
          expect(angAt(pts[a]!, pts[v]!, pts[b]!), closeTo(double.parse(p.answer), 0.6), reason: '${s.id} ${p.prompt}');
          expect(p.prompt.contains('${p.answer}°'), isFalse, reason: p.prompt);
        }
      } else if (f is ElemCuboidFigure) {
        int v(String t) => int.parse(t.replaceAll(' cm', ''));
        final w = v(f.w), d = v(f.d), h = v(f.h);
        final want = p.prompt.contains('부피') ? w * d * h : (p.prompt.contains('윗면') ? h : p.prompt.contains('앞면') ? d : w);
        expect(p.answer, '$want', reason: p.prompt);
      }
    }
  });

  test('시간 단축 단계는 예전처럼 그림 없이 낸다', () {
    for (final id in const ['중1-도형-응용', '중1-작도-응용', '중1-평면-응용']) {
      final st = _tree(id).stages.firstWhere((s) => s.title == '시간 단축 도전');
      expect(st.buildSet(Random(1)).every((p) => p.figure == null), isTrue, reason: id);
    }
  });

  testWidgets('합동 · 평행선 그림이 그려지고, 좌우 배치와 오른쪽 그림/연습장 전환이 원문을 보존한다', (tester) async {
    await setLandscape(tester);
    final r = Random(5);
    final con = _tree('중1-작도-03').stages.first.buildSet(r, count: 8);
    final par = _tree('중1-도형-02').stages.first.buildSet(r, count: 8);
    for (final p in [...con, ...par]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 420, height: 300, child: ElemFigureView(p.figure!))))));
      expect(find.byKey(const ValueKey('elem-geo')), findsOneWidget, reason: p.prompt);
      expect(tester.takeException(), isNull, reason: p.prompt);
    }
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final tree = _tree('중1-작도-03');
    await tester.pumpWidget(elemTestApp(ElemPracticeScreen(tree: tree, stageIndex: 0, random: Random(4), store: store, enableSound: false, questionCount: 4)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // 현재 화면은 도형의 좌우 배치를 바꾸며, 오른쪽 도형/연습장 탭은
    // 도형이 오른쪽일 때만 표시한다. 실제 도형 하나와 원문을 보존한다.
    final question = find.byKey(const ValueKey('elem-problem-question'));
    final inline = find.byKey(const ValueKey('elem-problem-inline-figure'));
    final right = find.byKey(const ValueKey('elem-problem-view-figure'));
    final toggle = find.byKey(const ValueKey('elem-figure-place-toggle'));
    final geo = find.byKey(const ValueKey('elem-geo'), skipOffstage: false);
    final padTab = find.byKey(const ValueKey('elem-right-tab-pad'));
    final figureTab = find.byKey(const ValueKey('elem-right-tab-figure'));
    final body = tester.widget<ElemProblemPracticeBody>(find.byType(ElemProblemPracticeBody));
    final original = body.problem;
    final prefs = await SharedPreferences.getInstance();
    final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
    void unchanged() {
      expect(tester.widget<ElemProblemPracticeBody>(find.byType(ElemProblemPracticeBody)).problem, same(original));
      expect(geo, findsOneWidget);
      expect(find.byKey(const ValueKey('elem-solution-figure')), findsNothing);
      expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, before);
      expect(tester.takeException(), isNull);
    }
    void leftFigure() {
      expect(inline, findsOneWidget);
      expect(find.descendant(of: question, matching: geo), findsOneWidget);
      expect(right, findsNothing);
      expect(padTab, findsNothing);
      expect(figureTab, findsNothing);
      expect(find.byKey(const ValueKey('elem-scratch-0')), findsOneWidget);
      unchanged();
    }
    void rightFigure() {
      expect(inline, findsNothing);
      expect(find.descendant(of: question, matching: geo), findsNothing);
      expect(find.descendant(of: right, matching: geo), findsOneWidget);
      expect(padTab, findsOneWidget);
      expect(figureTab, findsOneWidget);
      expect(tester.widget<IndexedStack>(find.descendant(of: find.byKey(const ValueKey('elem-problem-pad-0')), matching: find.byType(IndexedStack))).index, 1);
      unchanged();
    }
    expect(toggle, findsOneWidget);
    if (original.figurePlacement == ElemFigurePlacement.left) {
      leftFigure();
    } else {
      rightFigure();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      leftFigure();
    }
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    rightFigure();
    await tester.tap(padTab);
    await tester.pumpAndSettle();
    // IndexedStack keeps the hidden drawing alive; default finder must not expose it.
    expect(right, findsNothing);
    final hiddenRight = find.byKey(const ValueKey('elem-problem-view-figure'), skipOffstage: false);
    expect(hiddenRight, findsOneWidget);
    expect(tester.widget<IndexedStack>(find.descendant(of: find.byKey(const ValueKey('elem-problem-pad-0')), matching: find.byType(IndexedStack))).index, 0);
    expect(find.byKey(const ValueKey('elem-scratch-0')), findsOneWidget);
    unchanged();
    await tester.tap(figureTab);
    await tester.pumpAndSettle();
    rightFigure();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    leftFigure();
  });
}
