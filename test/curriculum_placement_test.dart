import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';

void main() {
  test('신규 빈출 레벨 교육과정 매핑', () {
    final p = curriculumPlacementFor('H-GEO-69');
    expect(p, isNotNull);
    expect(p!.course, '미적분Ⅱ');
    expect(p.unit, '삼각함수의 덧셈정리');
    expect(p.topic, contains('합성'));
  });

  test('2022 개정 미적분Ⅰ과 2015 개정 대응 과목을 함께 표시한다', () {
    final p = curriculumPlacementFor('H-DER-08');
    expect(p, isNotNull);
    expect(p!.course, '미적분Ⅰ');
    expect(p.unit, '미분');
    expect(p.legacyCourse, '수학Ⅱ');
  });

  test('2022 개정: 공통수학1은 다항식 · 방정식과 부등식 · 경우의 수 · 행렬, 집합 · 함수는 공통수학2, 삼각 · 지수 · 수열은 대수', () {
    expect(curriculumPlacementFor('H-POLY-01')!.course, '공통수학1');
    expect(curriculumPlacementFor('H-EQ-18')!.course, '공통수학1');
    expect(curriculumPlacementFor('H-EQ-18')!.topic, '복소수와 이차방정식');
    expect(curriculumPlacementFor('H-CPX-01')!.course, '공통수학1');
    expect(curriculumPlacementFor('H-CPX-01')!.unit, contains('방정식과 부등식'));
    expect(curriculumPlacementFor('H-MAT-03')!.course, '공통수학1');
    expect(curriculumPlacementFor('H-MAT-03')!.unit, '행렬');
    expect(curriculumPlacementFor('H-MAT-10')!.course, contains('교육과정 밖'));
    expect(curriculumPlacementFor('H-EQ-16')!.unit, '다항식');
    expect(curriculumPlacementFor('H-SET-01')!.course, '공통수학2');
    expect(curriculumPlacementFor('H-PROP-01')!.course, '공통수학2');
    expect(curriculumPlacementFor('H-FN-23')!.course, '공통수학2');
    expect(curriculumPlacementFor('H-FN-47')!.course, '공통수학2');
    expect(curriculumPlacementFor('H-FN-31')!.course, '대수');
    expect(curriculumPlacementFor('H-GEO-01')!.course, '대수');
    expect(curriculumPlacementFor('H-GEO-22')!.course, '공통수학2');
    expect(curriculumPlacementFor('SEQ-01')!.course, '대수');
    expect(curriculumPlacementFor('H-PE-09')!.course, '확률과 통계');
    expect(curriculumPlacementFor('H-CB-11')!.topic, '이항정리');
  });

  test('순열·조합은 공통수학1 경우의 수에 배치한다', () {
    expect(curriculumPlacementFor('H-PR-01')!.course, '공통수학1');
    expect(curriculumPlacementFor('H-PE-01')!.course, '공통수학1');
    expect(curriculumPlacementFor('H-CB-01')!.course, '공통수학1');
  });

  test('중3 이차함수', () {
    final p = curriculumPlacementFor('M-FN-22');
    expect(p, isNotNull);
    expect(p!.course, contains('중3'));
  });

  test('점화식', () {
    final p = curriculumPlacementFor('SEQ-26');
    expect(p, isNotNull);
    expect(p!.topic, contains('점화'));
  });

  test('초등 연산 학년군 라벨', () {
    expect(curriculumPlacementFor('add_01')!.course, contains('1~2학년군'));
    expect(curriculumPlacementFor('sub_02')!.course, contains('1~2학년군'));
    expect(curriculumPlacementFor('mul_09')!.course, contains('1~2학년군'));
    expect(curriculumPlacementFor('div_02')!.course, contains('3~4학년군'));
    expect(curriculumPlacementFor('div_adv_01')!.course, contains('3~4학년군'));
    expect(curriculumPlacementFor('E-ADD-20')!.course, contains('3~4학년군'));
    expect(curriculumPlacementFor('add_18')!.course, contains('5~6학년군'));
    expect(curriculumPlacementFor('E-FM-01')!.unit, '수와 연산');
    expect(curriculumPlacementFor('mul_11')!.course, contains('심화'));
    expect(curriculumPlacementFor('div_20')!.course, contains('심화'));
    final divisors = curriculumPlacementFor('E-MUL-11')!;
    expect(divisors.course, contains('5~6학년군'));
    expect(divisors.topic, '약수와 배수');
    expect(curriculumPlacementFor('E-MUL-12')!.topic, '약수와 배수');
    expect(curriculumPlacementFor('E-DATA-01')!.unit, '자료와 가능성');
  });
}
