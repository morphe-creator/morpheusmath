import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('중등 도형의 모든 연산 유형이 선택 목록에 포함된다', () {
    final available = geometryOperationCategories.toSet();
    final used = middleGeometrySkillLevels.map((level) => level.category).toSet();

    expect(available, containsAll(used));
    expect(
      available,
      containsAll(const {
        OperationCategory.quadrilateral,
        OperationCategory.circleGeometry,
        OperationCategory.solidGeometry,
      }),
    );
  });
}
