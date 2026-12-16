/// 초등 학년별 과정 목록. 학년을 추가할 때 여기에 등록한다.
///
/// 단원 순서는 경기도교육청 2024 수업·평가계획 예시(1학기·2학기)를,
/// 성취기준 코드는 2022 개정 수학과 교육과정(별책 8)을 따른다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_circle.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_movement.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_line.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_counting.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_matrix.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_equation.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_polynomial.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_remainder.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_prop.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_set.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_diff.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_absfn.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_absfn.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_explog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_trig.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_seq.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_prob.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_space.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_vec.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_conic.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_seqlim.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_diff2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_integ2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_limit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_numbers.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_shapes_measure.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_data_pattern.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_mul.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_numbers.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_shapes_measure.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade4_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade4_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1_algebra.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term1_algebra.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term1_linear.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term2_prob.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term2_pyth.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term2_quad.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term2_similar.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term2_triangle.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_factor.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_quadeq.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_quadfn.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_quadrel.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_radical.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_root.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term2_circle.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term2_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term2_trig.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_intro.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_data.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_pred.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_opt.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

final ElemUnit unitAddSub1 = ElemUnit(
  id: 'g1-addsub1',
  grade: 1,
  term: 1,
  title: '덧셈과 뺄셈',
  achievementCodes: const ['2수01-04', '2수01-05'],
  trees: [tree1GatherSplit, tree2AddOneDigit, tree3SubOneDigit],
  applied: appliedAddSub1,
);

final ElemUnit unitAddSub2 = ElemUnit(
  id: 'g1-addsub2',
  grade: 1,
  term: 2,
  title: '덧셈과 뺄셈(1)',
  achievementCodes: const ['2수01-05', '2수01-06', '2수01-08'],
  trees: [tree4MakeTen, tree5ThreeNumbers],
  applied: appliedAddSub2,
);

final ElemUnit unitAddSub3 = ElemUnit(
  id: 'g1-addsub3',
  grade: 1,
  term: 2,
  title: '덧셈과 뺄셈(2)',
  achievementCodes: const ['2수01-05', '2수01-06'],
  trees: [tree6TwoDigit],
  applied: appliedAddSub3,
);

final ElemUnit unitAddSub4 = ElemUnit(
  id: 'g1-addsub4',
  grade: 1,
  term: 2,
  title: '덧셈과 뺄셈(3)',
  achievementCodes: const ['2수01-05', '2수01-06'],
  trees: [tree7CarryAdd, tree8BorrowSub],
  applied: appliedAddSub4,
);

final ElemGradeCourse grade1Course = ElemGradeCourse(
  grade: 1,
  units: [
    // 1학기
    unitNumbers9,
    unitSolids,
    unitAddSub1,
    unitCompare,
    unitNumbers50,
    // 2학기
    unitNumbers100,
    unitAddSub2,
    unitShapeTime,
    unitAddSub3,
    unitPattern,
    unitAddSub4,
  ],
);

/// 초2. 단원 순서는 경기도교육청 2024 1학기 평가계획 예시(1~6단원)와
/// 2학기 수업·평가계획 예시(1~6단원)의 단원 번호 순서를 따른다.
final ElemGradeCourse grade2Course = ElemGradeCourse(
  grade: 2,
  units: [
    // 1학기
    unitNumbers1000,
    unitShapesG2,
    unitAddSubG2,
    unitLength1,
    unitSortG2,
    unitMulMeaning,
    // 2학기
    unitNumbers10000,
    unitGugu,
    unitLength2,
    unitTimeG2,
    unitDataG2,
    unitPatternG2,
  ],
);

/// 초3. 단원 순서는 경기도교육청 2025 초3 1학기·2학기 수업·평가계획 예시의 단원 번호 순서를 따른다.
final ElemGradeCourse grade3Course = ElemGradeCourse(
  grade: 3,
  units: [
    // 1학기
    unitG3AddSub,
    unitG3Plane,
    unitG3Div1,
    unitG3Mul1,
    unitG3LenTime,
    unitG3FracDec,
    // 2학기
    unitG3Mul2,
    unitG3Div2,
    unitG3Circle,
    unitG3Frac2,
    unitG3VolWt,
    unitG3PicGraph,
  ],
);

/// 초4: 경기도교육청 2025 초4 수업·평가계획 예시의 단원 순서.
final ElemGradeCourse grade4Course = ElemGradeCourse(
  grade: 4,
  units: [
    // 1학기
    unitG4BigNum,
    unitG4Angle,
    unitG4MulDiv,
    unitG4Move,
    unitG4Bar,
    unitG4Rule,
    // 2학기
    unitG4FracAdd,
    unitG4Tri,
    unitG4DecAdd,
    unitG4Quad,
    unitG4LineGraph,
    unitG4Poly,
  ],
);

/// 초5: 경기도교육청 2026 초5~6 수업·평가계획 예시의 성취기준-단원 연결표 순서.
final ElemGradeCourse grade5Course = ElemGradeCourse(
  grade: 5,
  units: [
    // 1학기
    unitG5Mix,
    unitG5Factor,
    unitG5Corr,
    unitG5Reduce,
    unitG5FracAdd,
    unitG5Area,
    // 2학기
    unitG5Round,
    unitG5FracMul,
    unitG5Sym,
    unitG5DecMul,
    unitG5Cuboid,
    unitG5Avg,
  ],
);

/// 초6: 경기도교육청 2026 초5~6 수업·평가계획 예시의 성취기준-단원 연결표 순서.
final ElemGradeCourse grade6Course = ElemGradeCourse(
  grade: 6,
  units: [
    // 1학기
    unitG6FracDiv1,
    unitG6Prism,
    unitG6DecDiv1,
    unitG6Ratio,
    unitG6Graph,
    unitG6Volume,
    unitG6FracDiv2,
    unitG6Space,
    unitG6DecDiv2,
    unitG6Proportion,
    unitG6Circle,
    unitG6Round,
  ],
);

/// 중1(grade 7) 과정. 기존 중등 연산학습소(M-* 레벨)와 별개의 개념 학습 트리이고,
/// 각 트리의 legacy 로 해당 레벨 풀이에 이어진다. 진행 키는 중1-… ID로 초등과 겹치지 않는다.
final ElemGradeCourse middle1Course = ElemGradeCourse(
  grade: 7,
  units: [
    // 1학기
    unitM1Prime,
    unitM1Integer,
    unitM1Letter,
    unitM1Equation,
    unitM1Coord,
    unitM1Geo,
    unitM1Construct,
    unitM1Plane,
    unitM1Stat,
  ],
);

/// 중2(grade 8) 과정. 중1과 같은 틀(개념 원고 + 연습 단계, 진행 키는 `중2-…` ID).
/// 단원 구성안(2022 개정 [9수01-06]~[9수04-06])은 docs/codex/math_edit_map.md 「중2 과정」에 있고,
/// 1학기 대단원과 2학기 삼각형의 성질 · 사각형의 성질 · 도형의 닮음 · 피타고라스 정리 · 경우의 수와 확률까지 모두 들어 있다.
final ElemGradeCourse middle2Course = ElemGradeCourse(
  grade: 8,
  units: [
    // 1학기
    unitM2Rational,
    unitM2Expr,
    unitM2Ineq,
    unitM2System,
    unitM2Linfn,
    unitM2Fneq,
    // 2학기
    unitM2Triangle,
    unitM2Quad,
    unitM2Similar,
    unitM2Pyth,
    unitM2Prob,
  ],
);

/// 중3(grade 9) 과정. 중1 · 중2와 같은 틀(개념 원고 + 연습 단계, 진행 키는 `중3-…` ID).
/// 단원 구성안(2022 개정 [9수01-07]~[9수04-09], 8단원)은 docs/codex/math_edit_map.md 「중3 과정」에 있다.
/// 2단원씩 만든다: 지금은 1학기 제곱근과 실수 · 근호를 포함한 식의 계산 · 다항식의 곱셈과 인수분해 · 이차방정식 · 이차함수와 그 그래프,
/// 그리고 심화 단원 이차함수와 이차방정식의 관계(판별식 · 허수 맛보기, 교육과정 밖)까지 들어 있다.
/// 2학기는 삼각비 · 원의 성질 · 통계(대푯값 · 산포도 · 상자그림 · 산점도와 상관관계).
final ElemGradeCourse middle3Course = ElemGradeCourse(
  grade: 9,
  units: [
    // 1학기
    unitM3Root,
    unitM3Radical,
    unitM3Factor,
    unitM3Quadeq,
    unitM3Quadfn,
    unitM3Quadrel,
    // 2학기
    unitM3Trig,
    unitM3Circle,
    unitM3Stat,
  ],
);

/// 고1(grade 10) 과정. 중등과 같은 틀(개념 원고 + 연습 단계 + 심화 사다리 + 대단원 평가, 진행 키는 `고1-…` ID).
/// 2학기(공통수학2) 단원을 한 단원씩 만든다. 지금은 평면좌표와 직선의 방정식 · 집합 · 명제 · 함수(개념 · 개념 이해 O/X · 연산 · Lv 2~4 · 대단원 평가).
/// 2022 개정 공통수학2 순서(도형의 방정식 → 집합과 명제 → 함수)에 맞춰 직선 단원을 2학기 맨 앞에 둔다. 잠금은 단원별이라 기존 단원 진도에는 영향이 없다.
/// 1학기: 나머지정리 시범 단원부터 연다.
final ElemGradeCourse high1Course = ElemGradeCourse(
  grade: 10,
  units: [
    // 1학기 시범 단원
    unitH1Polynomial,
    unitH1Equation,
    unitH1Counting,
    unitH1Matrix,
    unitH1Remainder,
    // 2학기
    unitH1Line,
    unitH1Circle,
    unitH1Movement,
    unitH1Set,
    unitH1Prop,
    unitH1Fn,
    unitH1AbsFn,
  ],
);

/// 고2(grade 11) 과정. 고1과 같은 틀(개념 원고 + 연습 단계 + 심화 사다리 + 대단원 평가, 진행 키는 `고2-…` ID).
/// 1학기(대수) 지수함수와 로그함수 · 삼각함수 · 수열, 2학기(미적분Ⅰ) 함수의 극한과 연속 · 미분 · 적분 · 절댓값 함수의 미분과 적분(추가학습).
final ElemGradeCourse high2Course = ElemGradeCourse(
  grade: 11,
  units: [
    // 1학기
    unitH2ExpLog,
    unitH2Trig,
    unitH2Seq,
    // 2학기
    unitH2Limit,
    unitH2Diff,
    unitH2Integ,
    unitH2AbsFn,
  ],
);

/// 고3(grade 12) 과정. 고1 · 고2와 같은 틀(개념 원고 + 연습 단계 + 심화 사다리 + 대단원 평가, 진행 키는 `고3-…` ID).
/// 1학기 「확률과 통계」 경우의 수 · 확률 · 통계.
final ElemGradeCourse high3Course = ElemGradeCourse(
  grade: 12,
  units: [
    // 1학기(확률과 통계)
    unitH3Comb,
    unitH3Prob,
    unitH3Stat,
    // 2학기(미적분Ⅱ: 수열의 극한 → 여러 가지 미분법 → 여러 가지 적분법)
    unitH3SeqLim,
    unitH3Diff2,
    unitH3Integ2,
    unitH3Conic,
    unitH3Vec,
    unitH3Space,
    // 2학기(인공지능 수학: 인공지능과 수학 → 자료의 표현 → 분류와 예측 → 최적화와 의사결정)
    unitH3AiIntro,
    unitH3AiData,
    unitH3AiPred,
    unitH3AiOpt,
  ],
);

/// 과정 제목. 1~6 은 초등 N학년, 7~9 는 중1~중3, 10~12 는 고1~고3.
String elemCourseTitle(int grade) => grade >= 10
    ? '고${grade - 9} 수학'
    : grade >= 7
        ? '중${grade - 6} 수학'
        : '초등 $grade학년 수학';

abstract final class ElemCourses {
  /// 준비된 학년(초1~6, 중1=7, 중2=8). 아직 없는 학년은 null.
  static ElemGradeCourse? forGrade(int grade) => switch (grade) {
        1 => grade1Course,
        2 => grade2Course,
        3 => grade3Course,
        4 => grade4Course,
        5 => grade5Course,
        6 => grade6Course,
        7 => middle1Course,
        8 => middle2Course,
        9 => middle3Course,
        10 => high1Course,
        11 => high2Course,
        12 => high3Course,
        _ => null,
      };

  /// 준비된 초등 학년(1~6). 중등(7~)은 [middleGrades].
  static List<int> get readyGrades => [
        for (var g = 1; g <= 6; g++)
          if (forGrade(g) != null) g,
      ];

  /// 준비된 중등 학년(중1=7 …).
  static List<int> get middleGrades => [
        for (var g = 7; g <= 9; g++)
          if (forGrade(g) != null) g,
      ];

  /// 준비된 고등 학년(고1=10 …).
  static List<int> get highGrades => [
        for (var g = 10; g <= 12; g++)
          if (forGrade(g) != null) g,
      ];
}
