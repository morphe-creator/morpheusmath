import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

void main() {
  test('수학 숙제 진도는 학년·영역·세부 레벨 계층으로 구성된다', () {
    final roots = HomeworkCurriculumTrees.mathTree();

    expect(
      roots.map((node) => node.titleKo),
      containsAll(<String>['초등', '중등', '고등']),
    );
    expect(roots, isNotEmpty);

    final leafIds = <String>[];
    for (final grade in roots) {
      expect(grade.children, isNotEmpty, reason: grade.titleKo);
      for (final area in grade.children) {
        expect(
          area.children,
          isNotEmpty,
          reason: '${grade.titleKo} · ${area.titleKo}',
        );
        expect(area.leafIds, isNotEmpty);
        leafIds.addAll(area.leafIds);
      }
    }

    expect(leafIds, isNotEmpty);
    expect(leafIds.toSet().length, leafIds.length);
  });

  test('수학 학년 노드는 하위 모든 세부 진도를 포함한다', () {
    final roots = HomeworkCurriculumTrees.mathTree();

    for (final grade in roots) {
      final expected = [
        for (final area in grade.children) ...area.leafIds,
      ];
      expect(grade.leafIds, expected);
      expect(grade.leafIds, isNotEmpty, reason: grade.titleKo);
    }
  });
}
