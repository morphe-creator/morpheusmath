import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/constant_function_practice.dart';

/// H-FN-26 해금: H-FN-23과 같은 기준(전체 풀이 20문항 이상, A/S)을 쓴다.
void main() {
  bool unlock(String? typeId, int count, MathGrade grade) =>
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: typeId,
        questionCount: count,
        grade: grade,
      );

  test('H-FN-26 전체 20문항 이상 A·S는 해금된다', () {
    expect(unlock(null, 20, MathGrade.a), isTrue);
    expect(unlock(null, 25, MathGrade.s), isTrue);
    expect(unlock(null, 40, MathGrade.a), isTrue);
    expect(unlock('', 20, MathGrade.s), isTrue);
  });

  test('H-FN-26 19문항 이하나 B 이하 등급은 해금되지 않는다', () {
    expect(unlock(null, 15, MathGrade.a), isFalse);
    expect(unlock(null, 19, MathGrade.s), isFalse);
    expect(unlock(null, 20, MathGrade.b), isFalse);
  });

  test('H-FN-26 유형을 고른 풀이는 20문항 A여도 해금되지 않는다', () {
    expect(unlock('const_judge_coeff', 20, MathGrade.a), isFalse);
    expect(unlock('const_judge_coeff,const_count,const_compose', 20, MathGrade.s), isFalse);
  });

  test('H-FN-26 유형 통과와 해금은 따로 센다', () {
    // 여덟 유형을 모두 통과해도 전체 풀이 A·S가 아니면 칸은 열리지 않는다.
    final done = {
      for (final type in ConstantFunctionPractice.types)
        type.id: const FunctionTypeScore(correct: 9, total: 10, passed: true),
    };
    expect(ConstantFunctionPractice.allPassed(done), isTrue);
    expect(unlock('const_judge_coeff', 10, MathGrade.s), isFalse);
  });

  test('퀴즈 화면은 H-FN-26 해금에 allPassed를 쓰지 않고 H-FN-23 문구를 쓴다', () {
    final src = File(
      'lib/features/math_training/presentation/quiz/quiz_screen.dart',
    ).readAsStringSync();
    expect(src.contains('ConstantFunctionPractice.levelId => ConstantFunctionPractice.allPassed'),
        isFalse);
    final start = src.indexOf('if (_theoryLevelId == ConstantFunctionPractice.levelId)');
    final end = src.indexOf('IdentityFunctionPractice.levelId', start + 40);
    final block = src.substring(start, end);
    expect(block.contains('전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.'),
        isTrue);
    // 문항 수 조절은 H-FN-23과 같은 10~40, 5문항 단위, 기본 20.
    expect(block.contains('sessionMin:'), isFalse);
    expect(block.contains('sessionMax:'), isFalse);
    expect(FunctionDefinitionPractice.sessionMin, 10);
    expect(FunctionDefinitionPractice.sessionMax, 40);
    expect(FunctionDefinitionPractice.sessionStep, 5);
    expect(FunctionDefinitionPractice.sessionCount, 20);
  });

  test('H-FN-26는 유형마다 10문항, 통과 9개', () {
    expect(ConstantFunctionPractice.levelId, 'H-FN-26');
    expect(ConstantFunctionPractice.perTypeCount, 10);
    expect(ConstantFunctionPractice.passCorrect, 9);
    expect(ConstantFunctionPractice.types, hasLength(6));
  });
}