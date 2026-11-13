import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';

void main() {
  test('중등 도형 레벨이 새 중1 평면도형·입체도형 줄기에 배치된다', () {
    for (var n = 1; n <= 14; n++) {
      final id = 'M-GEO-${n.toString().padLeft(2, '0')}';
      final placement = curriculumPlacementFor(id);
      expect(placement?.course, '중1 수학', reason: id);
      expect(placement?.unit, '기본 도형 · 작도', reason: id);
    }

    for (final id in ['M-GEO-58', 'M-GEO-59', 'M-GEO-60', 'M-GEO-61']) {
      final placement = curriculumPlacementFor(id);
      expect(placement?.course, '중2 수학', reason: id);
      expect(placement?.unit, '삼각형의 성질 · 합동', reason: id);
    }

    final circle = curriculumPlacementFor('M-GEO-64');
    expect(circle?.unit, '평면도형의 성질');
    expect(circle?.course, '중1 수학');

    final diagonals = curriculumPlacementFor('M-GEO-65');
    expect(diagonals?.course, '중1 수학');
    expect(diagonals?.unit, '평면도형의 성질');

    final solids = curriculumPlacementFor('M-GEO-68');
    expect(solids?.course, '중1 수학');
    expect(solids?.unit, '입체도형의 성질');
  });
}
