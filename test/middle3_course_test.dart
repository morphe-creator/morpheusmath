import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';

import 'elementary_upper_kit.dart';

// 중3(grade 9) 과정 구조: 2단원씩 만든다(지금은 1학기 제곱근과 실수 · 근호를 포함한 식의 계산 · 다항식의 곱셈과 인수분해 · 이차방정식 ·
// 이차함수와 그 그래프 · 심화 이차함수와 이차방정식의 관계, 2학기 삼각비 · 원의 성질 · 통계).
void main() {
  test('중3 과정 구조: grade 9, 중3-… ID, 초등·중1·중2 ID와 겹치지 않음', () {
    final course = ElemCourses.forGrade(9)!;
    expect(course.grade, 9);
    expect(ElemCourses.middleGrades, [7, 8, 9]);
    expect(elemCourseTitle(9), '중3 수학');
    expect(course.units.map((u) => u.id), ['m3-root', 'm3-radical', 'm3-factor', 'm3-quadeq', 'm3-quadfn', 'm3-quadrel', 'm3-trig', 'm3-circle', 'm3-stat']);
    expect(course.units.map((u) => u.term), [1, 1, 1, 1, 1, 1, 2, 2, 2]);
    final mine = {for (final u in course.units) for (final t in u.allTrees) t.id};
    expect(mine.every((id) => id.startsWith('중3-')), isTrue);
    final others = {
      for (var g = 1; g <= 8; g++)
        for (final u in ElemCourses.forGrade(g)!.units) for (final t in u.allTrees) t.id
    };
    expect(mine.intersection(others), isEmpty);
    final stageIds = [for (final u in course.units) for (final t in u.allTrees) for (final s in t.stages) s.id];
    expect(stageIds.toSet().length, stageIds.length);
  });

  test('중3 기존 레벨 연결: 모두 있는 레벨이고 implemented, M-GEO-82(잠금)는 연결하지 않음', () {
    final real = {for (final l in allSkillLevels) l.id: l};
    final linked = <String>[];
    for (final u in ElemCourses.forGrade(9)!.units) {
      for (final t in u.allTrees) {
        for (final id in t.legacyLevelIds) {
          expect(real.containsKey(id), isTrue, reason: '${t.id} → $id');
          expect(real[id]?.implemented, isTrue, reason: '${t.id} → $id');
          linked.add(id);
        }
      }
    }
    expect(linked.toSet().length, linked.length);
    expect(linked, isNot(contains('M-GEO-82')));
    expect(real['M-GEO-82']?.implemented, isFalse);
    expect(linked.toSet(), containsAll(['M-IRR-01', 'M-IRR-02', 'M-IRR-03', 'M-IRR-04', 'M-IRR-05', 'M-IRR-06', 'M-IRR-07', 'M-IRR-08', 'M-IRR-09', 'M-IRR-10', 'M-IRR-11', 'M-IRR-12', 'M-IRR-13', 'M-IRR-14', 'M-GEO-67']));
    // 곱셈공식 · 인수분해: M-POLY-12~23 중 근과 계수의 관계를 쓰는 20만 빼고 모두.
    expect(linked.toSet(), containsAll([for (final n in [12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23]) 'M-POLY-$n']));
    // 이차방정식: 근과 계수의 관계(13)만 빼고 모두. 판별식(11) · 포물선과 x절편(23)은 심화 단원, 최고점(21) · 최대·최소 활용(24)은 이차함수 단원.
    expect(linked.toSet(), containsAll([for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28]) 'M-QUAD-${n.toString().padLeft(2, '0')}']));
    // 이차함수: M-FN-12~28 · 38 · 43~46 중 정의역이 제한된 최대·최소(24, 고1 범위)만 빼고 모두.
    expect(linked.toSet(), containsAll([for (final n in [12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 25, 26, 27, 28, 38, 43, 44, 45, 46]) 'M-FN-$n']));
    // 통계: 분산 · 표준편차 · 비교 · 산점도(M-ST-07~10). 평균 · 중앙값(05 · 06)은 중1 대푯값 트리에 이미 연결.
    expect(linked.toSet(), containsAll(['M-ST-07', 'M-ST-08', 'M-ST-09', 'M-ST-10']));
    // 삼각비(37 · 38 · 77 · 78) · 원의 성질(47~51 · 79 · 26): 모두.
    expect(linked.toSet(), containsAll([for (final n in [26, 36, 37, 38, 47, 48, 49, 50, 51, 77, 78, 79]) 'M-GEO-$n']));
    for (final id in ['M-POLY-20', 'M-QUAD-13', 'M-FN-24']) {
      expect(linked, isNot(contains(id)), reason: id);
    }
  });

  test('중3 선수 단원: 다른 학년 단원 이름으로 안내', () {
    expect(ElemPrereqMap.lowerOf('m3-root').map((e) => e.label), ['중2 피타고라스 정리', '중2 유리수와 순환소수']);
    expect(ElemPrereqMap.lowerOf('m3-radical').map((e) => e.label), ['중3 제곱근과 실수', '중2 식의 계산']);
    expect(ElemPrereqMap.lowerOf('m3-factor').map((e) => e.label), ['중2 식의 계산', '중3 근호를 포함한 식의 계산']);
    expect(ElemPrereqMap.lowerOf('m3-quadeq').map((e) => e.label), ['중3 다항식의 곱셈과 인수분해', '중3 제곱근과 실수', '중1 일차방정식']);
    expect(ElemPrereqMap.lowerOf('m3-quadfn').map((e) => e.label), ['중2 일차함수와 그래프', '중3 이차방정식']);
    expect(ElemPrereqMap.lowerOf('m3-quadrel').map((e) => e.label), ['중3 이차함수와 그 그래프', '중3 이차방정식']);
    expect(ElemPrereqMap.lowerOf('m3-trig').map((e) => e.label), ['중2 도형의 닮음', '중2 피타고라스 정리', '중3 근호를 포함한 식의 계산']);
    expect(ElemPrereqMap.lowerOf('m3-circle').map((e) => e.label), ['중1 평면도형과 입체도형', '중2 삼각형의 성질', '중2 피타고라스 정리']);
    expect(ElemPrereqMap.lowerOf('m3-stat').map((e) => e.label), ['중1 통계', '중3 제곱근과 실수']);
  });

  testWidgets('중등 수학학습소 입구: 중1·중2·중3이 모두 열리고 중3을 누르면 중3 수학', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(const MidLabEntryScreen(enableSound: false)));
    await tester.pumpAndSettle();
    expect(find.text('중3 · 준비 중'), findsNothing);
    final m3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('mid-lab-grade-3')));
    expect(m3.onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('mid-lab-grade-3')));
    await tester.pumpAndSettle();
    expect(find.textContaining('중3 수학'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
