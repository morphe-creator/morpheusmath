import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  final mGeo = middleGeometrySkillLevels
      .where((l) => l.id.startsWith('M-GEO-'))
      .toList();
  final byId = {for (final l in mGeo) l.id: l};

  test('point-line-plane tree is sequential Lv1..14', () {
    expect(middlePointLinePlaneLevelIds.length, 14);
    for (var i = 0; i < middlePointLinePlaneLevelIds.length; i++) {
      final id = middlePointLinePlaneLevelIds[i];
      final level = byId[id];
      expect(level, isNotNull, reason: id);
      expect(id, 'M-GEO-${(i + 1).toString().padLeft(2, '0')}', reason: id);
      expect(level!.levelNumber, i + 1, reason: id);
      expect(middleGeometryDisplayLevel(id), i + 1, reason: id);
      expect(level.titleKo.startsWith('기본도형${i + 1}'), isTrue, reason: id);
    }
  });

  test('triangle 합동 units live at M-GEO-58~61 after 점선면', () {
    expect(middleTriangleLevelIds.take(4).toList(), [
      'M-GEO-58',
      'M-GEO-59',
      'M-GEO-60',
      'M-GEO-61',
    ]);
    expect(middleTriangleLevelIds[4], 'M-GEO-15');
  });

  test('triangle tree is sequential Lv1..36', () {
    // 82·83(심화)은 2026-11-12 뒤에 붙였다. 기존 Lv1..34 번호는 그대로다.
    expect(middleTriangleLevelIds.length, 36);
    for (var i = 0; i < middleTriangleLevelIds.length; i++) {
      final id = middleTriangleLevelIds[i];
      final level = byId[id];
      expect(level, isNotNull, reason: id);
      expect(level!.levelNumber, i + 1, reason: id);
      expect(middleGeometryDisplayLevel(id), i + 1, reason: id);
      expect(level.titleKo.startsWith('삼각형${i + 1}'), isTrue, reason: id);
    }
  });

  test('quadrilateral tree is sequential Lv1..9', () {
    expect(middleQuadrilateralLevelIds.length, 9);
    for (var i = 0; i < middleQuadrilateralLevelIds.length; i++) {
      final id = middleQuadrilateralLevelIds[i];
      final level = byId[id]!;
      expect(level.levelNumber, i + 1);
      expect(level.titleKo.startsWith('사각형${i + 1}'), isTrue);
    }
  });

  test('circle tree keeps 원1..원7 and appends 원10', () {
    expect(middleCircleLevelIds.length, 8);
    for (var i = 0; i < 7; i++) {
      final id = middleCircleLevelIds[i];
      final level = byId[id]!;
      expect(level.levelNumber, i + 1);
      expect(level.titleKo.startsWith('원${i + 1}'), isTrue);
    }
    final chord = byId['M-GEO-79']!;
    expect(middleCircleLevelIds.last, 'M-GEO-79');
    expect(chord.levelNumber, 10);
    expect(chord.titleKo.startsWith('원10'), isTrue);
    expect(middleGeometryDisplayLevel('M-GEO-79'), 8);
  });

  test('solid tree is sequential Lv1..8 and separate from quadrilateral', () {
    expect(middleSolidLevelIds.length, 8);
    final quadSection = geometrySkillTreeSections.firstWhere(
      (s) => s.branch == GeometrySkillBranch.quadrilateral,
    );
    final solidSection = geometrySkillTreeSections.firstWhere(
      (s) => s.branch == GeometrySkillBranch.solid,
    );
    for (final id in middleSolidLevelIds) {
      expect(quadSection.levelIds.contains(id), isFalse, reason: id);
      expect(solidSection.levelIds.contains(id), isTrue, reason: id);
      expect(byId[id]!.titleKo.startsWith('입체'), isTrue, reason: id);
    }
  });

  test('geometry tree sections only list existing middle levels for M-GEO', () {
    for (final section in geometrySkillTreeSections) {
      for (final id in section.levelIds) {
        if (!id.startsWith('M-GEO-')) continue;
        expect(
          byId.containsKey(id),
          isTrue,
          reason: 'tree lists missing level $id in ${section.branch}',
        );
      }
    }
  });

  test('all middle geo levels have gradeBand middle and implemented', () {
    // 개정 Word만 반영하고 앱 이식 전인 단원. 이식하면 이 목록에서 뺀다.
    const pendingPort = {'M-GEO-82', 'M-GEO-83'};
    for (final l in mGeo) {
      expect(l.gradeBand, GradeBand.middle);
      expect(l.implemented, !pendingPort.contains(l.id), reason: l.id);
    }
  });
}
