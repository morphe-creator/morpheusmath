import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  test('함수 탭 줄기는 좌표평면 → 일차함수 → 이차함수', () {
    expect(
      functionOperationCategories.take(3).toList(),
      [
        OperationCategory.coordinatePlane,
        OperationCategory.linearFunction,
        OperationCategory.quadraticFunction,
      ],
    );
  });

  test('중등 함수 레벨 배열은 좌표 → 일차 한 덩어리 → 이차', () {
    expect(
      middleFunctionSkillLevels.map((l) => l.id).toList(),
      [
        ...middleCoordinatePlaneLevelIds,
        ...middleLinearFunctionLevelIds,
        ...middleQuadraticFunctionLevelIds,
      ],
    );
    expect(
      middleFunctionSkillLevels.map((l) => l.category).toSet().toList(),
      [
        OperationCategory.coordinatePlane,
        OperationCategory.linearFunction,
        OperationCategory.quadraticFunction,
      ],
    );
  });

  test('일차함수 표시 Lv는 03·47·04–11 다음 31–37·39–42로 한 줄', () {
    expect(middleLinearFunctionLevelIds, [
      'M-FN-03',
      'M-FN-47',
      'M-FN-04',
      'M-FN-05',
      'M-FN-06',
      'M-FN-07',
      'M-FN-08',
      'M-FN-09',
      'M-FN-10',
      'M-FN-11',
      'M-FN-31',
      'M-FN-32',
      'M-FN-33',
      'M-FN-34',
      'M-FN-35',
      'M-FN-36',
      'M-FN-37',
      'M-FN-39',
      'M-FN-40',
      'M-FN-41',
      'M-FN-42',
    ]);
    expect(middleFunctionDisplayLevel('M-FN-11'), 10);
    expect(middleFunctionDisplayLevel('M-FN-31'), 11);
    expect(middleFunctionDisplayLevel('M-FN-42'), 21);
    expect(middleFunctionDisplayLevel('M-FN-12'), 1);
    expect(middleFunctionDisplayLevel('M-FN-16'), 4);
    expect(middleFunctionDisplayLevel('M-FN-19'), 7);
    expect(middleFunctionDisplayLevel('M-FN-15'), 9);
    expect(middleFunctionDisplayLevel('M-FN-43'), 12);
    expect(middleFunctionDisplayLevel('M-FN-28'), 21);
    expect(middleFunctionDisplayLevel('M-FN-38'), 22);
  });

  test('중등 함수 탭 표시 순서는 좌표 다음 일차 전체, 그 다음 이차', () {
    final levels = middleLevelsForTab(MathSkillTab.functions);
    final cats = levels.map((l) => l.category).toList();
    final firstLinear = cats.indexOf(OperationCategory.linearFunction);
    final firstQuad = cats.indexOf(OperationCategory.quadraticFunction);
    final lastLinear = cats.lastIndexOf(OperationCategory.linearFunction);
    final lastCoord = cats.lastIndexOf(OperationCategory.coordinatePlane);
    expect(lastCoord, lessThan(firstLinear));
    expect(lastLinear, lessThan(firstQuad));
    expect(
      cats.sublist(firstLinear, lastLinear + 1).every(
            (c) => c == OperationCategory.linearFunction,
          ),
      isTrue,
    );
  });
}
