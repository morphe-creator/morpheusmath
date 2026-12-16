// 문제 그림에는 문제 글에 주어진 것만, 풀이 단서는 채점 뒤 해설 그림으로 (2026-11-30).
// 보조선 · 수선 · 나눈 삼각형 · 중간 길이 · 외접원/내접원 · 정리의 직각 표시는 문제 그림에서 빼고 solutionFigure 로 옮겼다.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';

import 'elementary_upper_kit.dart';
import 'mid2_geo_test_kit.dart' show geoFigureProblem;

const _geoUnits = {'m1-geo', 'm1-construct', 'm1-plane', 'm2-triangle', 'm2-quad', 'm2-similar', 'm2-pyth', 'm3-trig', 'm3-circle', 'm3-radical'};

Iterable<(ElemTree, ElemStage, ElemProblem)> _all() sync* {
  for (var g = 7; g <= 9; g++) {
    for (final u in ElemCourses.forGrade(g)!.units.where((u) => _geoUnits.contains(u.id))) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          for (var seed = 0; seed < 4; seed++) {
            for (final p in s.buildSet(Random(seed * 13 + 5), count: 30)) {
              yield (t, s, p);
            }
          }
        }
      }
    }
  }
}

ElemTree _tree(int grade, String id) => ElemCourses.forGrade(grade)!.units.expand((u) => u.allTrees).firstWhere((t) => t.id == id);

List<ElemProblem> _set(int grade, String id, String title) {
  final s = _tree(grade, id).stages.firstWhere((s) => s.title == title);
  return [for (var seed = 0; seed < 6; seed++) ...s.buildSet(Random(seed), count: 30)];
}

/// 그림에 쓰인 대문자 점 이름(이름표가 보이는 점).
Set<String> _named(ElemGeoFigure f) => {for (final (n, _, _) in f.points) if (RegExp(r'^[A-Z]').hasMatch(n)) n};

void main() {
  test('해설 그림이 붙은 문항: 두 그림 모두 실제 모양과 표시가 맞고, 문제 그림의 이름표 점은 모두 무언가에 쓰인다', () {
    var withSol = 0;
    final trees = <String>{};
    for (final (t, s, p) in _all()) {
      final f = p.figure, sol = p.solutionFigure;
      if (sol == null) continue;
      withSol++;
      trees.add(t.id);
      expect(f, isNotNull, reason: '${s.id} ${p.prompt}');
      if (sol is ElemGeoFigure) expect(geoFigureProblem(sol), isNull, reason: '해설 ${s.id} ${p.prompt}');
      if (f is ElemGeoFigure) expect(geoFigureProblem(f), isNull, reason: '문제 ${s.id} ${p.prompt}');
    }
    expect(withSol, greaterThan(300));
    expect(trees, containsAll(['중2-피타고라스-03', '중2-피타고라스-04', '중2-피타고라스-응용', '중2-삼각형-03', '중2-삼각형-04', '중2-사각형-02', '중2-닮음-04', '중3-원의성질-01', '중3-원의성질-02', '중3-원의성질-03', '중3-삼각비-04']));
  });

  test('문제 그림의 수 표시는 문제 글에 있는 수뿐(구하는 값 · 중간 계산 값이 그림에 없다)', () {
    for (final (_, s, p) in _all()) {
      final f = p.figure;
      if (f is! ElemGeoFigure || p.prompt.contains('그림')) continue;
      final given = {for (final m in RegExp(r'\d+').allMatches(p.prompt)) m[0]!};
      // 글에 수가 하나도 없으면(예: △ABC ≡ △FDE 대응 값) 그림이 곧 주어진 조건이다.
      if (given.isEmpty) continue;
      for (final l in [for (final x in f.sideLabels) x.$3, for (final x in f.angles) x.$4]) {
        for (final m in RegExp(r'\d+').allMatches(l)) {
          expect(given, contains(m[0]), reason: '${s.id} 「${p.prompt}」 그림 표시 $l');
        }
      }
    }
  });

  test('피타고라스: 글에 없는 수선 · 대각선 · 교점은 문제 그림에 없고 해설 그림에 있다', () {
    final iso = _set(8, '중2-피타고라스-03', '직사각형 · 이등변삼각형 · 마름모');
    final area = iso.firstWhere((p) => p.prompt.contains('이등변삼각형 ABC의 넓이'));
    final f = area.figure! as ElemGeoFigure, sol = area.solutionFigure! as ElemGeoFigure;
    expect(_named(f), isNot(contains('H')));
    expect(f.dashed, isEmpty);
    expect(sol.dashed, contains(('A', 'H')));
    final rh = iso.firstWhere((p) => p.prompt.contains('마름모'));
    expect((rh.figure! as ElemGeoFigure).rightAngles, isEmpty);
    expect(_named(rh.figure! as ElemGeoFigure), isNot(contains('O')));
    expect((rh.solutionFigure! as ElemGeoFigure).rightAngles, isNotEmpty);

    final trap = _set(8, '중2-피타고라스-03', '사다리꼴과 생활 속 길이').firstWhere((p) => p.prompt.contains('∠B = 90°인 사다리꼴'));
    expect(_named(trap.figure! as ElemGeoFigure), isNot(contains('H')));
    final mix = _tree(8, '중2-피타고라스-응용').stages.firstWhere((s) => s.title == '여러 번 쓰는 피타고라스 정리').buildSet(Random(1), count: 8).first;
    expect((mix.figure! as ElemGeoFigure).dashed, isEmpty, reason: '보조선 AC 는 해설에만');
    expect((mix.solutionFigure! as ElemGeoFigure).dashed, contains(('A', 'C')));

    // 최단 거리: 펼친 그림은 풀이 → 문제는 겨냥도(원기둥 · 직육면체).
    final path = _set(8, '중2-피타고라스-04', '최단 거리');
    for (final p in path.where((p) => p.prompt.contains('원기둥'))) {
      expect(p.figure, isA<ElemSolidFigure>());
      expect(p.solutionFigure, isA<ElemGeoFigure>());
    }
    final boxPath = path.firstWhere((p) => p.prompt.contains('모서리 BF'));
    expect((boxPath.figure! as ElemGeoFigure).dashed, isNot(contains(('A', 'G'))));
    final refl = path.firstWhere((p) => p.prompt.contains('직선 l'));
    expect(_named(refl.figure! as ElemGeoFigure), isNot(contains('C')), reason: '대칭점 C 는 해설에만');
  });

  test('외심 · 내심: 글에 없는 외접원 · 내접원 · 보조선은 문제 그림에 없다', () {
    for (final p in [..._set(8, '중2-삼각형-03', '외심과 각의 크기'), ..._set(8, '중2-삼각형-04', '내심과 각의 크기')]) {
      final f = p.figure! as ElemGeoFigure;
      if (!p.prompt.contains('외접원') && !p.prompt.contains('내접원')) expect(f.circles, isEmpty, reason: p.prompt);
    }
    final split = _set(8, '중2-삼각형-04', '내접원과 길이 · 넓이').where((p) => p.prompt.contains('둘레의 길이가'));
    for (final p in split) {
      expect((p.figure! as ElemGeoFigure).dashed, isEmpty, reason: '세 삼각형으로 나누는 IA · IB · IC 는 해설에만');
    }
  });

  test('원의 성질: 접선의 직각 · 반원의 직각 · 현 끝까지의 반지름은 문제 그림에 없다', () {
    final chord = _set(9, '중3-원의성질-01', '현의 길이 · 반지름 · 거리').where((p) => !p.prompt.contains('M') && p.prompt.contains('현 AB와 중심'));
    expect(chord, isNotEmpty);
    for (final p in chord) {
      final f = p.figure! as ElemGeoFigure;
      expect(f.segments, isNot(contains(('O', 'A'))), reason: p.prompt);
      expect(_named(f), isNot(contains('M')));
    }
    for (final p in _set(9, '중3-원의성질-02', '접선의 길이 · 두 접선이 이루는 각').where((p) => p.prompt.contains('접선'))) {
      expect((p.figure! as ElemGeoFigure).rightAngles, isEmpty, reason: p.prompt);
      expect(p.solutionFigure, isNotNull);
    }
    final semi = _set(9, '중3-원의성질-03', '중심각과 원주각 · 반원 · 호의 길이').where((p) => p.prompt.contains('지름'));
    for (final p in semi) {
      expect((p.figure! as ElemGeoFigure).rightAngles, isEmpty, reason: p.prompt);
    }
  });

  testWidgets('중등 문제 화면: 해설 그림은 채점 전에는 없고, 채점 뒤 풀이 아래에 보인다', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final tree = _tree(8, '중2-피타고라스-03');
    final idx = tree.stages.indexWhere((s) => s.title == '사다리꼴과 생활 속 길이');
    // 화면과 같은 Random(seed)로 첫 문항이 해설 그림이 있는 숫자 문항인 seed 를 고른다.
    var seed = 0;
    late ElemProblem first;
    for (; seed < 200; seed++) {
      first = tree.stages[idx].buildSet(Random(seed)).first;
      if (first.solutionFigure != null && !first.isChoice && RegExp(r'^[\d./]+$').hasMatch(first.answer)) break;
    }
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
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('elem-solution-figure')), findsNothing);
    for (final ch in first.answer.split('')) {
      await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    // 풀이 칸은 스크롤 목록 안이라 화면 밖일 수 있다 → 끌어 올려 보이게 한다.
    final list = find.descendant(of: find.byKey(const ValueKey('elem-problem-view-question')), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.byKey(const ValueKey('elem-feedback')), 120, scrollable: list);
    expect(find.byKey(const ValueKey('elem-feedback')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('elem-solution-figure')), 120, scrollable: list);
    expect(find.byKey(const ValueKey('elem-solution-figure')), findsOneWidget, reason: first.prompt);
    expect(find.descendant(of: find.byKey(const ValueKey('elem-solution-figure')), matching: find.byType(ElemFigureView)), findsOneWidget);
  });
}
