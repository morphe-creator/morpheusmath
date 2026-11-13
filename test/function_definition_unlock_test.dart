import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('H-FN-23 full 20 with A or S unlocks', () {
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.a,
      ),
      isTrue,
    );
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 25,
        grade: MathGrade.s,
      ),
      isTrue,
    );
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: '',
        questionCount: 20,
        grade: MathGrade.a,
      ),
      isTrue,
    );
  });

  test('H-FN-23 full 15 with A does not unlock', () {
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 15,
        grade: MathGrade.a,
      ),
      isFalse,
    );
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 19,
        grade: MathGrade.s,
      ),
      isFalse,
    );
  });

  test('H-FN-23 typed session 20 with A does not unlock', () {
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: 'def',
        questionCount: 20,
        grade: MathGrade.a,
      ),
      isFalse,
    );
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: 'def,graph,expr',
        questionCount: 20,
        grade: MathGrade.s,
      ),
      isFalse,
    );
  });

  test('H-FN-23 full 20 with B does not unlock', () {
    expect(
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.b,
      ),
      isFalse,
    );
  });
}
