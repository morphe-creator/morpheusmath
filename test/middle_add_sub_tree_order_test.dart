import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  group('중등 덧셈과 뺄셈 트리 정리', () {
    test('보이는 순서는 표현→절댓값→괄호/정수/유리수 덧·뺄 짝→순환소수', () {
      expect(middleAddSubTreeIds, [
        'M-INT-01',
        'M-ABS-01',
        'M-ADD-01',
        'M-SUB-01',
        'M-ADD-02',
        'M-SUB-02',
        'M-ADD-03',
        'M-SUB-03',
        'M-ADD-04',
        'M-SUB-04',
        'M-ADD-05',
        'M-SUB-05',
        'M-ADD-06',
        'M-SUB-06',
        'M-ADD-12',
      ]);
      expect(middleAddSubDisplayLevel('M-INT-01'), 1);
      expect(middleAddSubDisplayLevel('M-ADD-01'), 3);
      expect(middleAddSubDisplayLevel('M-ADD-12'), 15);
      expect(middleAddSubDisplayLevel('M-ADD-07'), isNull);
      expect(middleAddSubDisplayLevel('M-SUB-08'), isNull);
    });

    test('트리 행에서 무리수 연산 단원은 빠진다', () {
      final raw = middleLevelsForTab(MathSkillTab.numbersAndExpressions)
          .where((l) => l.category == OperationCategory.additionSubtraction)
          .toList();
      final shown = orderMiddleAddSubLevels(raw);
      expect(shown.map((l) => l.id).toList(), middleAddSubTreeIds);
      expect(shown.any((l) => l.id.startsWith('M-ADD-07')), isFalse);
      expect(shown.any((l) => l.id == 'M-ADD-08'), isFalse);
      expect(shown.any((l) => l.id == 'M-SUB-11'), isFalse);
      expect(shown.any((l) => l.id == 'M-ADD-12'), isTrue);
    });

    test('숨긴 단원 ID는 진도용으로 정의는 남긴다', () {
      expect(findSkillLevel('M-ADD-08'), isNotNull);
      expect(findSkillLevel('M-SUB-09'), isNotNull);
      expect(findSkillLevel('M-IRR-04'), isNotNull);
    });
  });

  group('중등 곱셈과 나눗셈 트리 정리', () {
    test('보이는 순서는 괄호/정수/유리수 곱·나눗 짝', () {
      expect(middleMulDivTreeIds, [
        'M-MUL-01',
        'M-DIV-01',
        'M-MUL-02',
        'M-DIV-02',
        'M-MUL-03',
        'M-DIV-03',
        'M-MUL-04',
        'M-DIV-04',
        'M-MUL-05',
        'M-DIV-05',
        'M-MUL-06',
        'M-DIV-06',
      ]);
      expect(middleMulDivDisplayLevel('M-MUL-07'), isNull);
      expect(middleMulDivDisplayLevel('M-DIV-11'), isNull);
    });

    test('트리 행에서 무리수 연산 단원은 빠진다', () {
      final raw = middleLevelsForTab(MathSkillTab.numbersAndExpressions)
          .where((l) => l.category == OperationCategory.multiplicationDivision)
          .toList();
      final shown = orderMiddleMulDivLevels(raw);
      expect(shown.map((l) => l.id).toList(), middleMulDivTreeIds);
      expect(shown.any((l) => l.id.startsWith('M-MUL-07')), isFalse);
      expect(shown.any((l) => l.id == 'M-DIV-08'), isFalse);
    });
  });
}
