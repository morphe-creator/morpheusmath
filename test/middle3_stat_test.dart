import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_graph_recall.dart';

import 'mid3_stat_verify.dart';
import 'mid3_unit_checks.dart';

List<ElemConceptStep> _track(String treeId) => ElemCourses.forGrade(treeId.startsWith('중1') ? 7 : 9)!
    .units
    .expand((u) => u.trees)
    .firstWhere((t) => t.id == treeId)
    .screens
    .map((s) => s.lessonPlan)
    .whereType<ElemLessonPlan>()
    .first
    .steps;

// 중3 2학기 통계: 화면 글 · 표 · 상자그림 · 산점도만으로 정답을 다시 구해 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-stat',
    title: '통계',
    term: 2,
    treeIds: const ['중3-통계-01', '중3-통계-02', '중3-통계-03', '중3-통계-04'],
    appliedId: '중3-통계-응용',
    codes: const ['9수04-07', '9수04-08', '9수04-09'],
    legacy: const {'M-ST-07', 'M-ST-08', 'M-ST-10', 'M-ST-09'},
    prereqLabels: const ['중1 통계', '중3 제곱근과 실수'],
    internalCode: 'M3-STAT',
    verify: verifyStat,
    figureCheck: statFigureProblem,
  );

  test('통계 그림 아이디: 산점도 · 상자그림을 원고에서 그대로 만든다', () {
    final sc = ElemConceptFigures.lookup('scatter:x=0~10~1,y=0~10~1,2:3,7:8,xl=공부 시간(시간),yl=점수(점),diag', caption: 'c');
    expect(sc, isA<ElemScatterFigure>());
    sc as ElemScatterFigure;
    expect(sc.points, [(2, 3), (7, 8)]);
    expect([sc.xMin, sc.xMax, sc.xStep, sc.yMin, sc.yMax, sc.yStep], [0, 10, 1, 0, 10, 1]);
    expect([sc.xLabel, sc.yLabel, sc.diagonal], ['공부 시간(시간)', '점수(점)', true]);
    final bx = ElemConceptFigures.lookup('box:40~100~10,1반=50:65:75:85:95,2반=45:60:70:75:90,unit=점');
    expect(bx, isA<ElemBoxPlotFigure>());
    bx as ElemBoxPlotFigure;
    expect(bx.boxes, [('1반', 50, 65, 75, 85, 95), ('2반', 45, 60, 70, 75, 90)]);
    expect([bx.min, bx.max, bx.step, bx.unit, bx.values], [40, 100, 10, '점', true]);
    final one = ElemConceptFigures.lookup('box:0~16~2,1:4:7:10:15,novalue') as ElemBoxPlotFigure;
    expect(one.boxes.single, ('', 1, 4, 7, 10, 15));
    expect(one.values, isFalse);
    // 같은 그림이면 같은 키, 점 하나가 달라도 다른 키.
    expect(elemFigureKey(sc), elemFigureKey(ElemConceptFigures.lookup('scatter:x=0~10~1,y=0~10~1,2:3,7:8,xl=공부 시간(시간),yl=점수(점),diag')));
    expect(elemFigureKey(sc), isNot(elemFigureKey(ElemConceptFigures.lookup('scatter:x=0~10~1,y=0~10~1,2:3,7:9,xl=공부 시간(시간),yl=점수(점),diag'))));
  });

  test('통계 원고 그림: 상자그림의 다섯 수치 · 산점도 점이 원고 글과 맞는다', () {
    final t3 = _track('중3-통계-03');
    final box = [for (final st in t3) for (final b in st.beats) b.figure].whereType<ElemBoxPlotFigure>().toList();
    expect(box.first.boxes.single, ('', 1, 4, 7, 10, 15)); // Step 2 의 자료 1, 3, 5, 6, 8, 9, 11, 15
    for (final f in box) {
      expect(statFigureProblem(ElemProblem(prompt: '', answer: '', explanation: '', figure: f)), isNull);
    }
    final t4 = _track('중3-통계-04');
    final sc = [for (final st in t4) for (final b in st.beats) b.figure].whereType<ElemScatterFigure>().toList();
    expect(sc.length, 6);
    expect(sc.first.points.length, 8); // 학생 8명
    expect(sc.first.points.where((q) => q.$1 == 7).single.$2, 8); // Step 1 물음: 7시간 → 8점
    final s5 = sc[4];
    expect(s5.diagonal, isTrue);
    expect(s5.points.where((q) => q.$2 > q.$1).length, 3); // Step 5 물음 답 3
  });

  test('통계 다시 보기: 문제 단추는 표이면 「자료」, 그래프이면 「그래프」 · 중3 통계 개념 화면에서만 표 · 그래프를 다시 본다', () {
    expect(elemFigureTabLabel(const ElemTableFigure(['a', 'b'], [])), '자료');
    expect(elemFigureTabLabel(const ElemBarGraphFigure(['가'], [1])), '그래프');
    expect(elemFigureTabLabel(const ElemScatterFigure([(1, 1)], xMin: 0, xMax: 2, yMin: 0, yMax: 2)), '그래프');
    expect(elemFigureTabLabel(const ElemBoxPlotFigure([('', 1, 2, 3, 4, 5)], min: 0, max: 5)), '그래프');
    expect(elemFigureTabLabel(null), '도형');
    for (final id in ['중3-통계-01', '중3-통계-02', '중3-통계-03', '중3-통계-04']) {
      final track = _track(id);
      var recalls = 0;
      for (var s = 0; s < track.length; s++) {
        for (var b = 0; b < track[s].beats.length; b++) {
          final r = elemFigureRecall(track, s, b, shown: null, treeId: id);
          if (r == null) continue;
          recalls++;
          expect(elemIsStatFigure(r), isTrue, reason: id);
          expect(elemRecallLabel(r), r is ElemTableFigure ? '자료' : '그래프', reason: id);
          // 그림이 보이는 동안에는 단추가 없다.
          expect(elemFigureRecall(track, s, b, shown: r, treeId: id), isNull);
        }
      }
      expect(recalls, greaterThan(6), reason: '$id 다시 보기 장면');
    }
    // 중1 통계 화면은 그대로(표를 다시 보지 않는다).
    final m1 = _track('중1-통계-01');
    for (var s = 0; s < m1.length; s++) {
      expect(elemFigureRecall(m1, s, 99, shown: null, treeId: '중1-통계-01'), isNull);
    }
  });
}
