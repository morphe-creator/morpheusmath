import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/identity_function_practice.dart';

/// H-FN-27 해금: H-FN-23과 같은 기준(전체 풀이 20문항 이상, A/S)을 쓴다.
void main() {
  bool unlock(String? typeId, int count, MathGrade grade) =>
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: typeId,
        questionCount: count,
        grade: grade,
      );

  test('H-FN-27 전체 20문항 이상 A·S는 해금된다', () {
    expect(unlock(null, 20, MathGrade.a), isTrue);
    expect(unlock(null, 25, MathGrade.s), isTrue);
    expect(unlock(null, 40, MathGrade.a), isTrue);
    expect(unlock('', 20, MathGrade.s), isTrue);
  });

  test('H-FN-27 19문항 이하나 B 이하 등급은 해금되지 않는다', () {
    expect(unlock(null, 15, MathGrade.a), isFalse);
    expect(unlock(null, 19, MathGrade.s), isFalse);
    expect(unlock(null, 20, MathGrade.b), isFalse);
  });

  test('H-FN-27 유형을 고른 풀이는 20문항 A여도 해금되지 않는다', () {
    expect(unlock('id_judge_coeff', 20, MathGrade.a), isFalse);
    expect(unlock('id_judge_coeff,id_count,id_compose', 20, MathGrade.s), isFalse);
  });

  test('H-FN-27 유형 통과와 해금은 따로 센다', () {
    // 여덟 유형을 모두 통과해도 전체 풀이 A·S가 아니면 칸은 열리지 않는다.
    final done = {
      for (final type in IdentityFunctionPractice.types)
        type.id: const FunctionTypeScore(correct: 9, total: 10, passed: true),
    };
    expect(IdentityFunctionPractice.allPassed(done), isTrue);
    expect(unlock('id_judge_coeff', 10, MathGrade.s), isFalse);
  });

  test('퀴즈 화면은 H-FN-27 해금에 allPassed를 쓰지 않고 H-FN-23 문구를 쓴다', () {
    final src = File(
      'lib/features/math_training/presentation/quiz/quiz_screen.dart',
    ).readAsStringSync();
    expect(src.contains('IdentityFunctionPractice.levelId => IdentityFunctionPractice.allPassed'),
        isFalse);
    final start = src.indexOf('if (_theoryLevelId == IdentityFunctionPractice.levelId)');
    final end = src.indexOf('ConstantFunctionPractice.levelId', start + 40);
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

  test('H-FN-27는 유형마다 10문항, 통과 9개', () {
    expect(IdentityFunctionPractice.levelId, 'H-FN-27');
    expect(IdentityFunctionPractice.perTypeCount, 10);
    expect(IdentityFunctionPractice.passCorrect, 9);
    expect(IdentityFunctionPractice.types, hasLength(5));
  });
}