import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/integral_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('전체 풀이 20문항 이상 A 또는 S만 해금 기록에 반영한다', () {
    expect(
      IntegralPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.a,
      ),
      isTrue,
    );
    expect(
      IntegralPractice.recordsLevelUnlock(
        typeId: '',
        questionCount: 25,
        grade: MathGrade.s,
      ),
      isTrue,
    );
  });

  test('19문항 이하와 B등급은 해금 기록에 반영하지 않는다', () {
    for (final count in const [15, 19]) {
      expect(
        IntegralPractice.recordsLevelUnlock(
          typeId: null,
          questionCount: count,
          grade: MathGrade.a,
        ),
        isFalse,
      );
    }
    expect(
      IntegralPractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.b,
      ),
      isFalse,
    );
  });

  test('유형 하나 또는 여러 유형을 고른 풀이는 해금 기록에 반영하지 않는다', () {
    for (final typeId in const ['i01_find_anti', 'i01_find_anti,i01_coeff_def']) {
      expect(
        IntegralPractice.recordsLevelUnlock(
          typeId: typeId,
          questionCount: 20,
          grade: MathGrade.s,
        ),
        isFalse,
      );
    }
  });

  test('신판 적분 01~20-1단원이 신판 유형 흐름을 사용한다', () {
    expect(IntegralPractice.handles, {
      'H-INT-01', 'H-INT-02', 'H-INT-03', 'H-INT-04', 'H-INT-05', 'H-INT-06',
      'H-INT-07', 'H-INT-08', 'H-INT-09', 'H-INT-10', 'H-INT-11', 'H-INT-12',
      'H-INT-13', 'H-INT-14', 'H-INT-14-1', 'H-INT-15', 'H-INT-15-1',
      'H-INT-16', 'H-INT-17', 'H-INT-17-1', 'H-INT-18', 'H-INT-18-1', 'H-INT-19', 'H-INT-19-1', 'H-INT-20', 'H-INT-20-1',
    });
    for (final id in const [
      'H-INT-01', 'H-INT-02', 'H-INT-03', 'H-INT-04', 'H-INT-05', 'H-INT-06',
      'H-INT-07', 'H-INT-08', 'H-INT-09', 'H-INT-10', 'H-INT-11', 'H-INT-12',
      'H-INT-13', 'H-INT-14', 'H-INT-14-1', 'H-INT-15-1', 'H-INT-16', 'H-INT-17', 'H-INT-17-1', 'H-INT-18', 'H-INT-18-1', 'H-INT-19', 'H-INT-19-1', 'H-INT-20-1',
    ]) {
      expect(IntegralPractice.typesFor(id), hasLength(3), reason: id);
    }
    expect(IntegralPractice.typesFor('H-INT-15'), hasLength(4));
    expect(IntegralPractice.typesFor('H-INT-20'), hasLength(4));
    expect(IntegralPractice.handlesLevel('H-DER-20'), isFalse);
    expect(IntegralPractice.sessionCounts, [10, 15, 20, 25, 30, 35, 40]);
    expect(IntegralPractice.unlockHintFor(isAdvanced: false), contains('20문항'));
  });
}
