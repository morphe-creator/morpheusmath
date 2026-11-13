import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  group('2022 공통수학2 트리', () {
    test('집합 H-SET-01~08 · 명제 H-PROP-01~10 등록', () {
      expect(highSetSkillLevels.length, 8);
      expect(highPropositionSkillLevels.length, 10);
      for (var n = 1; n <= 8; n++) {
        final setId = 'H-SET-${n.toString().padLeft(2, '0')}';
        expect(findSkillLevel(setId), isNotNull, reason: setId);
        expect(findSkillLevel(setId)!.category, OperationCategory.sets);
        expect(findSkillLevel(setId)!.gradeBand, GradeBand.high);
        expect(findSkillLevel(setId)!.tab, MathSkillTab.sets);
      }
      for (var n = 1; n <= 10; n++) {
        final propId = 'H-PROP-${n.toString().padLeft(2, '0')}';
        expect(findSkillLevel(propId), isNotNull, reason: propId);
        expect(findSkillLevel(propId)!.category, OperationCategory.proposition);
        expect(findSkillLevel(propId)!.tab, MathSkillTab.sets);
      }
    });

    test('외분(H-GEO-30·31)이 평면좌표 줄기에 유지', () {
      final plane = highGeometrySkillTreeSections
          .firstWhere((s) => s.branch == GeometrySkillBranch.pointLinePlane)
          .levelIds;
      expect(plane, contains('H-GEO-66')); // 내분 기본1 수직선
      expect(plane, contains('H-GEO-28')); // 내분 기본2 좌표
      expect(plane, contains('H-GEO-30')); // 외분 기본
      expect(plane, contains('H-GEO-31')); // 외분 응용
      final i66 = plane.indexOf('H-GEO-66');
      final i28 = plane.indexOf('H-GEO-28');
      final i30 = plane.indexOf('H-GEO-30');
      expect(i66, lessThan(i28), reason: '내분 기본1 다음 기본2');
      expect(i30, greaterThan(i28), reason: '외분은 내분 다음에');
    });

    test('도형의 방정식 학습 순서: 좌표→직선→원→이동', () {
      final plane = highGeometrySkillTreeSections
          .firstWhere((s) => s.branch == GeometrySkillBranch.pointLinePlane)
          .levelIds;
      int idx(String id) => plane.indexOf(id);
      expect(idx('H-GEO-22'), lessThan(idx('H-GEO-32'))); // 거리 < 중점
      expect(idx('H-GEO-32'), lessThan(idx('H-GEO-66'))); // 중점 < 내분1
      expect(idx('H-GEO-66'), lessThan(idx('H-GEO-28'))); // 내분1 < 내분2
      expect(idx('H-GEO-49'), lessThan(idx('H-GEO-46'))); // 접선 < 두 원
      expect(idx('H-GEO-55'), lessThan(idx('H-GEO-40'))); // 직선 < 원
      expect(idx('H-GEO-40'), lessThan(idx('H-GEO-50'))); // 원 < 이동
      expect(plane, containsAll(['H-GEO-55', 'H-GEO-56', 'H-GEO-57', 'H-GEO-58', 'H-GEO-59', 'H-GEO-60']));
    });

    test('직선·원·이동 신규 레벨 allSkillLevels 존재', () {
      for (final id in [
        'H-GEO-55',
        'H-GEO-56',
        'H-GEO-57',
        'H-GEO-58',
        'H-GEO-59',
        'H-GEO-60',
      ]) {
        final lv = findSkillLevel(id);
        expect(lv, isNotNull, reason: id);
        expect(lv!.gradeBand, GradeBand.high);
      }
      expect(findSkillLevel('H-GEO-55')!.category, OperationCategory.lineEquation);
      expect(findSkillLevel('H-GEO-40')!.category, OperationCategory.circleGeometry);
      expect(findSkillLevel('H-GEO-50')!.category, OperationCategory.figureMotion);
      expect(findSkillLevel('H-GEO-22')!.category, OperationCategory.planeCoordinate);
    });

    test('고등 도형 표시 Lv는 줄기 안 1부터', () {
      expect(highGeometryDisplayLevel('H-GEO-22'), 1);
      expect(highGeometryDisplayLevel('H-GEO-01'), 1); // 삼각함수 줄기 첫
      expect(highGeometryDisplayLevel('H-GEO-55'), isNotNull);
    });

    test('집합 탭에 집합·명제 줄기가 보인다', () {
      expect(setsOperationCategories, contains(OperationCategory.sets));
      expect(setsOperationCategories, contains(OperationCategory.proposition));
      expect(
        setsOperationCategories.indexOf(OperationCategory.proposition),
        greaterThan(setsOperationCategories.indexOf(OperationCategory.sets)),
      );
      expect(numbersOperationCategories, isNot(contains(OperationCategory.sets)));
      final highSets = highLevelsForTab(MathSkillTab.sets);
      expect(highSets.any((l) => l.id == 'H-SET-01'), isTrue);
      expect(highSets.any((l) => l.id == 'H-PROP-01'), isTrue);
    });

    test('함수 공수2 필수 id 맵 비어 있지 않음', () {
      expect(commonMath2FunctionGeneralIds, isNotEmpty);
      expect(commonMath2RationalIds, isNotEmpty);
      expect(commonMath2RadicalIds, isNotEmpty);
      for (final id in commonMath2FunctionGeneralIds) {
        expect(findSkillLevel(id), isNotNull, reason: id);
      }
    });
  });
}
