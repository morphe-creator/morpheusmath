import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_foundation_levels.dart';

void main() {
  test('여러가지 수의 기본 레벨은 Lv1부터 Lv8 순서로 표시된다', () {
    expect(
      numbersKingdomSkillLevels.map((level) => level.id).toList(),
      [
        'E-NUM-01',
        'E-NUM-02',
        'E-NUM-03',
        'E-NUM-04',
        'E-NUM-05',
        'E-NUM-06',
        'E-NUM-07',
        'E-NUM-08',
      ],
    );
    expect(
      numbersKingdomSkillLevels
          .map((level) => level.levelNumber)
          .toList(),
      [1, 2, 3, 4, 5, 6, 7, 8],
    );
  });
}
