import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/advanced/function/advanced_function_units.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 함수 라인 심화 칸 해금: 기본 칸(H-FN-23)과 같은 기준을 쓴다.
void main() {
  bool unlock(String? typeId, int count, MathGrade grade) =>
      FunctionDefinitionPractice.recordsLevelUnlock(
        typeId: typeId,
        questionCount: count,
        grade: grade,
      );

  test('전체 20문항 이상 A·S는 해금된다', () {
    expect(unlock(null, 20, MathGrade.a), isTrue);
    expect(unlock(null, 25, MathGrade.s), isTrue);
    expect(unlock(null, 40, MathGrade.a), isTrue);
    expect(unlock('', 20, MathGrade.s), isTrue);
  });

  test('19문항 이하나 B 이하 등급은 해금되지 않는다', () {
    expect(unlock(null, 15, MathGrade.a), isFalse);
    expect(unlock(null, 19, MathGrade.s), isFalse);
    expect(unlock(null, 20, MathGrade.b), isFalse);
  });

  test('유형을 고른 풀이는 20문항 A여도 해금되지 않는다', () {
    for (final u in AdvancedFunctionUnits.all) {
      final ids = u.defs.map((d) => d.id).toList();
      expect(unlock(ids.first, 20, MathGrade.a), isFalse, reason: u.levelId);
      expect(unlock(ids.take(3).join(','), 20, MathGrade.s), isFalse, reason: u.levelId);
    }
  });

  test('유형 통과와 해금은 따로 센다', () {
    for (final u in AdvancedFunctionUnits.all) {
      final done = {
        for (final d in u.defs) d.id: const FunctionTypeScore(correct: 9, total: 10, passed: true),
      };
      expect(u.allPassed(done), isTrue, reason: u.levelId);
      expect(unlock(u.defs.first.id, 10, MathGrade.s), isFalse, reason: u.levelId);
    }
  });

  test('퀴즈 화면은 심화 칸을 같은 유형 시트·표준 문구로 연결한다', () {
    final src = File('lib/features/math_training/presentation/quiz/quiz_screen.dart').readAsStringSync();
    expect(src.contains('AdvancedFunctionUnits.has(levelId)'), isTrue);
    final start = src.indexOf('final advancedUnit = AdvancedFunctionUnits.byLevel(_theoryLevelId);');
    expect(start, greaterThan(0));
    final end = src.indexOf('\n        }\n', start);
    final block = src.substring(start, end);
    expect(block.contains('전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.'), isTrue);
    expect(block.contains('fixedSessionCount: null'), isTrue);
    expect(block.contains('sessionMin:'), isFalse);
    expect(block.contains('sessionMax:'), isFalse);
    expect(src.contains('AdvUnit.perTypeCount'), isTrue);
    expect(FunctionDefinitionPractice.sessionMin, 10);
    expect(FunctionDefinitionPractice.sessionMax, 40);
    expect(FunctionDefinitionPractice.sessionStep, 5);
    expect(FunctionDefinitionPractice.sessionCount, 20);
  });

  test('심화 칸은 유형마다 10문항, 통과 9개', () {
    expect(AdvUnit.perTypeCount, 10);
    expect(AdvUnit.passCorrect, 9);
    for (final u in AdvancedFunctionUnits.all) {
      expect(u.types, hasLength(5), reason: u.levelId);
      expect(u.totalCount, 50, reason: u.levelId);
    }
  });
}
