import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('전체 풀이 20문항 이상 A 또는 S만 해금 기록에 반영한다', () {
    expect(
      DerivativePractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.a,
      ),
      isTrue,
    );
    expect(
      DerivativePractice.recordsLevelUnlock(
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
        DerivativePractice.recordsLevelUnlock(
          typeId: null,
          questionCount: count,
          grade: MathGrade.a,
        ),
        isFalse,
      );
    }
    expect(
      DerivativePractice.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.b,
      ),
      isFalse,
    );
  });

  test('유형 하나 또는 여러 유형을 고른 풀이는 해금 기록에 반영하지 않는다', () {
    for (final typeId in const ['d01_avg_rate', 'd01_avg_rate,d01_def_limit']) {
      expect(
        DerivativePractice.recordsLevelUnlock(
          typeId: typeId,
          questionCount: 20,
          grade: MathGrade.s,
        ),
        isFalse,
      );
    }
  });

  test('P1·P2에서 이식한 1~23단원이 신판 유형 흐름을 사용한다', () {
    expect(DerivativePractice.handles, {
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
    });
    expect(DerivativePractice.typesFor('H-DER-01'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-02'), hasLength(4));
    expect(DerivativePractice.typesFor('H-DER-03'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-17'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-18'), hasLength(4));
    expect(DerivativePractice.typesFor('H-DER-04'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-05'), hasLength(7));
    expect(DerivativePractice.typesFor('H-DER-07'), hasLength(6));
    expect(DerivativePractice.typesFor('H-DER-08'), hasLength(8));
    expect(DerivativePractice.typesFor('H-DER-09'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-10'), hasLength(6));
    expect(DerivativePractice.typesFor('H-DER-22'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-23'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-16'), hasLength(5));
    expect(DerivativePractice.typesFor('H-DER-11'), hasLength(6));
    expect(DerivativePractice.typesFor('H-DER-12'), hasLength(6));
    expect(DerivativePractice.typesFor('H-DER-13'), hasLength(4));
    expect(DerivativePractice.typesFor('H-DER-14'), hasLength(4));
    expect(DerivativePractice.typesFor('H-DER-15'), hasLength(6));
    expect(DerivativePractice.typesFor('H-DER-19'), hasLength(4));
    expect(DerivativePractice.typesFor('H-DER-06'), hasLength(6));
    expect(DerivativePractice.typesFor('H-DER-20'), hasLength(14));
    expect(DerivativePractice.typesFor('H-DER-21'), hasLength(7));
    expect(
      DerivativePractice.defaultTypeIdsFor('H-DER-10'),
      isNot(contains('d11_product_extremum')),
    );
    expect(DerivativePractice.sessionCounts, [10, 15, 20, 25, 30, 35, 40]);
  });
}
