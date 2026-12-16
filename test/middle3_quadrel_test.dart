import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'mid3_qfn_verify.dart';
import 'mid3_test_kit.dart';
import 'mid3_unit_checks.dart';

// 중3 심화 이차함수와 이차방정식의 관계: x절편 = 실근, 판별식과 교점의 개수, 포물선과 직선, 허수 맛보기.
void main() {
  mid3UnitChecks(
    unitId: 'm3-quadrel',
    title: '이차함수와 이차방정식의 관계 (심화)',
    treeIds: const ['중3-이차관계-01', '중3-이차관계-02', '중3-이차관계-03', '중3-이차관계-04'],
    appliedId: '중3-이차관계-응용',
    codes: const ['9수02-22'],
    legacy: const {'M-FN-21', 'M-QUAD-23', 'M-FN-26', 'M-FN-22', 'M-QUAD-11', 'M-FN-45', 'M-FN-46'},
    prereqLabels: const ['중3 이차함수와 그 그래프', '중3 이차방정식'],
    internalCode: 'M3-QREL',
    verify: verifyQfn,
    requireTypedRadical: false,
  );

  test('복소수 계산기: i^{2} = −1, √{−k} = √{k}i', () {
    expect(CCalc.eval('i^{2}').near(const Cx(-1, 0)), isTrue);
    expect(CCalc.eval('√{−9}').near(const Cx(0, 3)), isTrue);
    expect(CCalc.eval('√{−4} × √{−9}').near(const Cx(-6, 0)), isTrue);
    expect(CCalc.eval('x^{2} − 2x + 5', {'x': const Cx(1, 2)}).near(const Cx(0, 0)), isTrue);
  });

  test('허수 맛보기 문항: 허근 보기는 두 근을 모두 담고, 실근 보기 · 한 근 보기는 틀린다', () {
    final p = ElemProblem(prompt: '이차방정식 x^{2} + 9 = 0의 해를 i를 써서 나타낸 것은?', answer: 'x = ±3i', explanation: '', choices: const ['x = ±3i', 'x = ±3', 'x = 3i']);
    expect(verifyQfn(p), isNull);
    expect(qfnOk(p, 'x = 3i'), isFalse);
    expect(qfnOk(p, 'x = ±3'), isFalse);
  });

  test('교점 그림: 포물선과 직선이 함께 있고 표시한 점이 두 그래프 위에 있다', () {
    var both = 0;
    for (final (_, p) in unit9('m3-quadrel', 2)) {
      final f = p.figure;
      if (f is ElemPlaneFigure && f.lines.isNotEmpty && f.parabolas.isNotEmpty) {
        both++;
        expect(planeFigureProblem(f), isNull);
      }
    }
    expect(both, greaterThan(20));
  });

  test('심화 단원은 이차함수 단원 뒤에 오고, 근과 계수의 관계(M-QUAD-13)는 어느 단원에도 잇지 않는다', () {
    final ids = ElemCourses.forGrade(9)!.units.map((u) => u.id).toList();
    expect(ids.indexOf('m3-quadrel'), ids.indexOf('m3-quadfn') + 1);
    final linked = {for (final u in ElemCourses.forGrade(9)!.units) for (final t in u.allTrees) ...t.legacyLevelIds};
    expect(linked.contains('M-QUAD-13'), isFalse);
    final bad = <String>[];
    for (final (s, p) in unit9('m3-quadrel', 2)) {
      if (RegExp(r'두 근의 합|두 근의 곱|근과 계수').hasMatch('${p.prompt} ${p.explanation}')) bad.add('${s.id} ${p.prompt}');
    }
    expect(bad, isEmpty, reason: bad.take(5).join('\n'));
  });

  test('그래프 그림: 문항의 22% 이상에 그래프가 붙고, 트리마다 그래프 문항이 있다', () {
    final u = ElemCourses.forGrade(9)!.units.firstWhere((u) => u.id == 'm3-quadrel');
    final (share, per) = graphShare(u, 40);
    expect(share, greaterThanOrEqualTo(0.22));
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
}
