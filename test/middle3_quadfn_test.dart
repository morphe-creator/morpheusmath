import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_graph_recall.dart';

import 'mid3_qfn_verify.dart';
import 'mid3_test_kit.dart';
import 'mid3_unit_checks.dart';

// 중3 이차함수와 그 그래프: 화면 글의 함수식에서 계수를 직접 읽어 꼭짓점 · 축 · 최댓값 등을 다시 구해 정답 · 보기를 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-quadfn',
    title: '이차함수와 그 그래프',
    treeIds: const ['중3-이차함수-01', '중3-이차함수-02', '중3-이차함수-03', '중3-이차함수-04'],
    appliedId: '중3-이차함수-응용',
    codes: const ['9수02-21', '9수02-22'],
    legacy: const {
      'M-FN-12', 'M-FN-13', 'M-FN-14', 'M-FN-16', 'M-FN-17', 'M-FN-18', 'M-FN-44', 'M-FN-19', 'M-FN-20', 'M-FN-15', 'M-FN-43', //
      'M-FN-23', 'M-FN-25', 'M-FN-27', 'M-FN-28', 'M-FN-38', 'M-QUAD-21', 'M-QUAD-24',
    },
    prereqLabels: const ['중2 일차함수와 그래프', '중3 이차방정식'],
    internalCode: 'M3-QFN',
    verify: verifyQfn,
    requireTypedRadical: false,
  );

  test('그래프 그림: 포물선마다 꼭짓점 · 축 · 절편 이름표가 실제 값과 맞고, 그림 문항이 단계마다 있다', () {
    var withPlane = 0, labelled = 0;
    for (final (_, p) in unit9('m3-quadfn', 2)) {
      for (final f in [p.figure, ...?p.choiceFigures]) {
        if (f is! ElemPlaneFigure) continue;
        withPlane++;
        expect(f.parabolas, isNotEmpty);
        if (f.parabolas.any((c) => c.vertexLabel != null || c.axisLabel != null || c.yIntLabel != null || c.xIntLabels.isNotEmpty)) labelled++;
      }
    }
    expect(withPlane, greaterThan(50));
    expect(labelled, greaterThan(30));
  });

  test('원고 그림 글 para= 를 포물선으로 읽는다(꼭짓점 · 축 · 절편 이름표)', () {
    final f = ElemConceptFigures.lookup('plane:6,para=1:2:-3:vaxy') as ElemPlaneFigure;
    final c = f.parabolas.single;
    expect([c.a, c.p, c.q], [1, 2, -3]);
    expect(c.vertexLabel, '(2, −3)');
    expect(c.axisLabel, 'x = 2');
    expect(c.yIntLabel, '(0, 1)');
    expect(c.xIntercepts.length, 2);
    expect(c.xIntLabels.length, 2);
    final g = ElemConceptFigures.lookup('plane:5,para=1:1:-4:xy') as ElemPlaneFigure;
    expect(g.parabolas.single.xIntLabels, ['(−1, 0)', '(3, 0)']);
    expect(planeFigureProblem(g), isNull);
    final h = ElemConceptFigures.lookup('plane:5,para=1/2:0:0') as ElemPlaneFigure;
    expect(h.parabolas.single.a, 0.5);
    expect(elemFigureKey(f) == elemFigureKey(g), isFalse);
  });

  test('이차함수 읽기: 거듭제곱 · 꼭짓점 좌표 · 범위', () {
    expect(elemSpeechText('y = 2(x − 3)^{2} + 5'), contains('제곱'));
    expect(elemSpeechText('(3, −5)'), isNot(contains('−')));
    expect(elemSpeechText('x > −2'), isNot(contains('>')));
  });

  test('그래프 그림: 문항의 30% 이상에 그래프가 붙고, 트리마다 그래프 문항이 있다', () {
    final u = ElemCourses.forGrade(9)!.units.firstWhere((u) => u.id == 'm3-quadfn');
    final (share, per) = graphShare(u, 40);
    expect(share, greaterThanOrEqualTo(0.3));
    for (final e in per.entries) {
      expect(e.value, greaterThan(0), reason: e.key);
    }
  });

  test('검산기: 문제의 함수와 다른 그래프 · 좌표와 다른 이름표는 잡아낸다', () {
    const good = ElemPlaneFigure(range: 5, parabolas: [ElemParabola(1, 1, -2)], points: [('(3, 2)', 3, 2)]);
    const wrong = ElemPlaneFigure(range: 5, parabolas: [ElemParabola(1, -1, -2)]);
    const badLabel = ElemPlaneFigure(range: 5, parabolas: [ElemParabola(1, 1, -2)], points: [('(3, 5)', 3, 2)]);
    expect(graphMatchesPrompt('이차함수 y = (x − 1)^{2} − 2의 그래프의 축은?', good), isNull);
    expect(graphMatchesPrompt('이차함수 y = (x − 1)^{2} − 2의 그래프의 축은?', wrong), isNotNull);
    expect(planeFigureProblem(good), isNull);
    expect(planeFigureProblem(badLabel), isNotNull);
  });

  test('그래프 다시 보기: 그래프가 안 보이면 직전 그래프를, 보이면 단추 없음 · 그래프 문제 단추 이름은 「그래프」', () {
    final t = ElemCourses.forGrade(9)!.units.expand((u) => u.trees).firstWhere((t) => t.id == '중3-이차함수-01');
    final track = t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first.steps;
    final s1 = track.indexWhere((s) => s.title == '이차함수의 뜻');
    final s3 = track.indexWhere((s) => s.title == 'y = x^{2}의 그래프');
    final s5 = track.indexWhere((s) => s.title.startsWith('왜 그런지'));
    final g3 = track[s3].beats.first.figure;
    expect(elemIsGraph(g3), isTrue);
    expect(elemGraphRecall(track, s1, 0, shown: null), isNull); // 앞에 그래프가 없다
    expect(elemGraphRecall(track, s3, 0, shown: g3), isNull); // 그래프가 보이는 중
    expect(identical(elemGraphRecall(track, s3, 0, shown: null), g3), isTrue); // 답한 뒤 채움 줄이 그림을 가림
    final prev = elemGraphRecall(track, s5, 0, shown: null); // 그림 없는 첫 장면 → 앞 Step 그래프
    expect(identical(prev, track[s5 - 1].beats.last.figure), isTrue);
    expect(elemShownFigure('choice', stepFigure: g3, boardFigure: g3), isNull);
    expect(elemShownFigure('infographic', stepFigure: g3, boardFigure: null), same(g3));
    expect(elemFigureTabLabel(g3), '그래프');
    // 표는 [문제 | 자료](중3 통계에서 넓힘), 그림이 없으면 '도형'.
    expect(elemFigureTabLabel(track[s1].beats.first.figure), '자료');
    expect(elemFigureTabLabel(null), '도형');
  });
}
