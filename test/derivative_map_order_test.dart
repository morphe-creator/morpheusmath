import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';

void main() {
  final derivative = highCalculusSkillLevels
      .where((level) => level.category == OperationCategory.derivative)
      .toList();

  const expectedOrder = <String>[
    'H-DER-01',
    'H-DER-02',
    'H-DER-03',
    'H-DER-17',
    'H-DER-18',
    'H-DER-04',
    'H-DER-05',
    'H-DER-07',
    'H-DER-08',
    'H-DER-09',
    'H-DER-10',
    'H-DER-22',
    'H-DER-23',
    'H-DER-16',
    'H-DER-11',
    'H-DER-12',
    'H-DER-13',
    'H-DER-14',
    'H-DER-15',
    'H-DER-19',
    'H-DER-06',
    'H-DER-20',
    'H-DER-21',
    'H-DER-06-H3',
    'H-DER-07-H3',
  ];

  test('미분 지도는 신판 순서이며 지도 번호가 순서대로 붙는다', () {
    expect(derivative.map((level) => level.id), expectedOrder);
    expect(
      derivative.map((level) => level.levelNumber),
      List<int>.generate(expectedOrder.length, (index) => index + 1),
    );
    expect(derivative.map((level) => level.id).toSet(), hasLength(derivative.length));
  });

  test('심화와 모의 속성이 번호 매김 뒤에도 보존된다', () {
    final byId = {for (final level in derivative) level.id: level};
    final expectedParents = <String, String>{
      'H-DER-13': 'H-DER-08',
      'H-DER-14': 'H-DER-08',
      'H-DER-15': 'H-DER-16',
      'H-DER-19': 'H-DER-18',
      'H-DER-06': 'H-DER-05',
      'H-DER-21': 'H-DER-20',
    };
    for (final entry in expectedParents.entries) {
      expect(byId[entry.key]!.isAdvanced, isTrue, reason: entry.key);
      expect(byId[entry.key]!.advancedOf, entry.value, reason: entry.key);
    }
    expect(byId['H-DER-20']!.kind, SkillLevelKind.mock);
    expect(byId['H-DER-21']!.kind, SkillLevelKind.mock);
    expect(byId['H-DER-20']!.implemented, isTrue);
    expect(byId['H-DER-21']!.implemented, isTrue);
    expect(byId['H-DER-22']!.implemented, isTrue);
    expect(byId['H-DER-23']!.implemented, isTrue);
    expect(byId['H-DER-20']!.isAdvanced, isFalse);
  });

  test('고3 확장 두 칸은 남아 있고 기존 기본 속성을 유지한다', () {
    for (final id in const ['H-DER-06-H3', 'H-DER-07-H3']) {
      final level = derivative.singleWhere((item) => item.id == id);
      expect(level.implemented, isTrue);
      expect(level.isAdvanced, isFalse);
      expect(level.highCourseScope, HighCourseScope.high3);
    }
  });

  test('심화는 부모가 클리어되어야 열리고 다음 기본 칸을 막지 않는다', () {
    for (var index = 0; index < derivative.length; index++) {
      final level = derivative[index];
      if (!level.isAdvanced) continue;
      expect(
        isMathLevelUnlocked(
          levels: derivative,
          index: index,
          unlockAll: false,
          isCleared: (_) => false,
        ),
        isFalse,
        reason: level.id,
      );
      expect(
        isMathLevelUnlocked(
          levels: derivative,
          index: index,
          unlockAll: false,
          isCleared: (id) => id == level.advancedOf,
        ),
        isTrue,
        reason: level.id,
      );
    }

    final mockIndex = derivative.indexWhere((level) => level.id == 'H-DER-20');
    expect(
      isMathLevelUnlocked(
        levels: derivative,
        index: mockIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-DER-12',
      ),
      isTrue,
    );
  });
}
