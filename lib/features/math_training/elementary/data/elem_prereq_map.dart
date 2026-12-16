/// 대단원 → 아랫단계(선수 개념) 대단원 연결 지도.
///
/// 결과 화면에서 같은 대단원 D등급이 쌓이면 여기 적힌 아랫단계로 안내한다.
/// 단원 id는 각 학년 데이터(`ElemUnit.id`)를 그대로 쓰고, 진도 키와는 관계없다.
/// 기준: 2022 개정 수학과 성취기준의 계열(수와 연산 · 변화와 관계 · 도형과 측정 · 자료와 가능성)에서
/// 바로 앞에 배우는 단원. 둘을 함께 알아야 하면 두 개까지 적는다(앞의 것이 우선).
/// 여기 없는 단원(첫 단원 등)은 아랫단계 없이 개념 다시 보기를 권한다.
/// 개념(소단원) 단위의 준비 개념 체크리스트는 `elem_prereq_checklist.dart` 에 따로 둔다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';

/// 학년과 함께 찾은 대단원.
class ElemUnitRef {
  const ElemUnitRef(this.grade, this.unit);

  final int grade;
  final ElemUnit unit;

  /// 팝업·대사에 보일 이름: `2학년 덧셈과 뺄셈`, 중등은 `중1 정수와 유리수`, 고등은 `고1 집합`.
  String get label => '${grade >= 7 ? elemGradeLabel(grade) : '$grade학년'} ${unit.title}';
}

/// 연습 화면이 과정 화면에 「이 대단원으로 가 주세요」라고 돌려주는 값.
/// [treeId] 가 있으면(준비 개념 체크리스트의 바로 가기) 그 소단원 팝업을 연다.
class ElemGoUnit {
  const ElemGoUnit({required this.grade, required this.unitId, this.treeId});

  final int grade;
  final String unitId;
  final String? treeId;
}

abstract final class ElemPrereqMap {
  static const Map<String, List<String>> lowerUnits = {
    // 1학년
    'g1-addsub1': ['g1-num9'],
    'g1-num50': ['g1-num9'],
    'g1-num100': ['g1-num50'],
    'g1-addsub2': ['g1-addsub1'],
    'g1-shapetime': ['g1-shape3d'],
    'g1-addsub3': ['g1-addsub2'],
    'g1-addsub4': ['g1-addsub3'],
    // 2학년
    'g2-num3': ['g1-num100'],
    'g2-shapes': ['g1-shapetime'],
    'g2-addsub': ['g1-addsub4'],
    'g2-len1': ['g1-compare'],
    'g2-mul': ['g2-addsub'],
    'g2-num4': ['g2-num3'],
    'g2-gugu': ['g2-mul'],
    'g2-len2': ['g2-len1'],
    'g2-time': ['g1-shapetime'],
    'g2-data': ['g2-sort'],
    'g2-pattern': ['g1-pattern'],
    // 3학년
    'g3-addsub': ['g2-addsub'],
    'g3-plane': ['g2-shapes'],
    'g3-div1': ['g2-gugu'],
    'g3-mul1': ['g2-gugu'],
    'g3-lentime': ['g2-len2', 'g2-time'],
    'g3-fracdec': ['g3-div1'],
    'g3-mul2': ['g3-mul1'],
    'g3-div2': ['g3-div1'],
    'g3-circle': ['g3-plane'],
    'g3-frac2': ['g3-fracdec'],
    'g3-volwt': ['g3-lentime'],
    'g3-picgraph': ['g2-data'],
    // 4학년
    'g4-bignum': ['g2-num4'],
    'g4-angle': ['g3-plane'],
    'g4-muldiv': ['g3-mul2', 'g3-div2'],
    'g4-move': ['g3-plane'],
    'g4-bar': ['g3-picgraph'],
    'g4-rule': ['g2-pattern'],
    'g4-fracadd': ['g3-frac2'],
    'g4-tri': ['g4-angle'],
    'g4-decadd': ['g3-fracdec'],
    'g4-quad': ['g3-plane'],
    'g4-linegraph': ['g4-bar'],
    'g4-poly': ['g4-quad'],
    // 5학년
    'g5-mix': ['g4-muldiv'],
    'g5-factor': ['g4-muldiv'],
    'g5-corr': ['g4-rule'],
    'g5-reduce': ['g5-factor', 'g3-frac2'],
    'g5-fracadd': ['g5-reduce', 'g4-fracadd'],
    'g5-area': ['g4-quad', 'g4-poly'],
    'g5-round': ['g4-bignum'],
    'g5-fracmul': ['g5-reduce'],
    'g5-sym': ['g4-move'],
    'g5-decmul': ['g4-decadd'],
    'g5-cuboid': ['g4-quad'],
    'g5-avg': ['g4-bar'],
    // 6학년
    'g6-fracdiv1': ['g5-fracmul'],
    'g6-prism': ['g5-cuboid'],
    'g6-decdiv1': ['g5-decmul'],
    'g6-ratio': ['g5-reduce'],
    'g6-graph': ['g6-ratio'],
    'g6-volume': ['g5-cuboid'],
    'g6-fracdiv2': ['g6-fracdiv1'],
    'g6-space': ['g5-cuboid'],
    'g6-decdiv2': ['g6-decdiv1'],
    'g6-proportion': ['g6-ratio'],
    'g6-circle': ['g3-circle'],
    'g6-round': ['g6-prism'],
    // 중1
    'm1-prime': ['g5-factor'],
    'm1-integer': ['g6-fracdiv2'],
    'm1-letter': ['g5-corr'],
    'm1-equation': ['m1-letter'],
    'm1-coord': ['g6-proportion'],
    'm1-geo': ['g4-angle', 'g4-quad'],
    'm1-construct': ['g4-tri', 'g5-sym'],
    'm1-plane': ['g6-circle', 'g6-round'],
    'm1-stat': ['g5-avg', 'g6-graph'],
    // 중2
    'm2-rational': ['m1-integer', 'm1-prime'],
    'm2-expr': ['m1-letter', 'm1-prime'],
    'm2-ineq': ['m1-equation', 'm1-integer'],
    'm2-system': ['m1-equation', 'm1-letter'],
    'm2-linfn': ['m1-coord', 'm1-equation'],
    'm2-fneq': ['m2-linfn', 'm2-system'],
    'm2-triangle': ['m1-construct', 'm1-geo'],
    'm2-quad': ['m2-triangle', 'm1-geo'],
    'm2-similar': ['m2-triangle', 'm1-construct'],
    'm2-pyth': ['m2-similar', 'm2-triangle'],
    'm2-prob': ['m1-stat', 'g6-ratio'],
    // 중3
    'm3-root': ['m2-pyth', 'm2-rational'],
    'm3-radical': ['m3-root', 'm2-expr'],
    'm3-factor': ['m2-expr', 'm3-radical'],
    'm3-quadeq': ['m3-factor', 'm3-root', 'm1-equation'],
    'm3-quadfn': ['m2-linfn', 'm3-quadeq'],
    'm3-quadrel': ['m3-quadfn', 'm3-quadeq'],
    'm3-trig': ['m2-similar', 'm2-pyth', 'm3-radical'],
    'm3-circle': ['m1-plane', 'm2-triangle', 'm2-pyth'],
    'm3-stat': ['m1-stat', 'm3-root'],
    // 고1 (2학기)
    // 집합의 원소 나열 · 조건제시는 약수 · 배수 · 자연수 조건을 그대로 쓴다.
    'h1-set': ['m1-prime'],
    // 명제는 집합(진리집합) · 일차부등식 · 이차함수(이차부등식 · 판별식) 위에 선다.
    'h1-prop': ['h1-set', 'm2-ineq', 'm3-quadfn'],
    // 함수는 집합(정의역 · 치역) · 이차함수(좌표평면 · 일차함수를 포함) · 근호 계산 위에 선다.
    'h1-fn': ['h1-set', 'm3-quadfn', 'm3-radical'],
    // 평면좌표와 직선의 방정식은 피타고라스 정리(두 점 사이의 거리) · 일차함수(기울기 · 절편) · 닮음(내분점 · 무게중심) 위에 선다.
    'h1-remainder': ['m1-letter', 'm2-expr', 'g3-div2'],
    'h1-line': ['m2-pyth', 'm2-linfn', 'm2-similar'],
    // 원의 방정식은 두 점 사이의 거리 · 점과 직선 사이의 거리(직선의 방정식) · 피타고라스 정리 · 원의 성질(현의 수직이등분 · 접선) 위에 선다.
    'h1-circle': ['h1-line', 'm2-pyth', 'm3-circle'],
    // 절댓값 함수(추가학습)는 함수(그래프 · 대칭이동) · 이차함수(꼭짓점 · 실근의 개수) 위에 선다.
    'h1-absfn': ['h1-fn', 'm3-quadfn'],
    // 고2 (1학기)
    // 지수함수와 로그함수는 함수(역함수 · 평행이동 · 대칭이동) · 제곱근과 근호 계산 · 지수법칙(단항식의 계산) 위에 선다.
    'h2-explog': ['h1-fn', 'm3-radical', 'm2-expr'],
    // 삼각함수는 삼각비(특수각의 값 · 직각삼각형) · 원의 성질(부채꼴 · 원주각) · 함수(그래프 · 평행이동 · 대칭) 위에 선다.
    'h2-trig': ['m3-trig', 'm3-circle', 'h1-fn'],
    // 수열은 함수(정의역이 자연수인 함수) · 일차함수(등차수열의 일반항은 n의 일차식) · 지수(등비수열의 일반항 ar^{n−1} · 원리합계) 위에 선다.
    'h2-seq': ['h1-fn', 'm2-linfn', 'h2-explog'],
    // 고2 (2학기)
    // 함수의 극한과 연속은 함수(정의역 · 구간별로 정의된 함수) · 인수분해({0/0} 약분) · 근호 계산(유리화) 위에 선다.
    'h2-limit': ['h1-fn', 'm3-factor', 'm3-radical'],
    // 미분은 극한(미분계수의 정의) · 직선의 방정식(접선) · 함수(그래프 · 구간별로 정의된 함수) 위에 선다.
    'h2-diff': ['h2-limit', 'h1-line', 'h1-fn'],
    // 적분은 미분(부정적분은 미분의 역, 정적분으로 정의된 함수의 미분 · 극값) · 극한(미분계수의 정의, 넓이의 극한) 위에 선다.
    'h2-integ': ['h2-diff', 'h2-limit'],
    // 절댓값 함수의 미분과 적분(추가학습)은 미분가능성 · 정적분의 넓이 위에 선다.
    'h2-absfn': ['h2-integ', 'h2-diff'],
    // 고3 (확률과 통계)
    // 경우의 수는 중2 경우의 수(합 · 곱의 법칙) · 함수(함수의 개수) · 집합(부분집합의 개수) 위에 선다.
    'h3-comb': ['m2-prob', 'h1-fn', 'h1-set'],
    // 고3 확률: 경우의 수(h3-comb, 있으면) · 중2 확률(사건 · 확률의 기본 성질) · 집합(표본공간과 사건 · 합집합 · 교집합 · 여집합) 위에 선다.
    'h3-prob': ['h3-comb', 'm2-prob', 'h1-set'],
    // 고3 통계: 확률(h3-prob, 있으면) · 중3 산포도(분산 · 표준편차) · 중2 확률 · 고2 정적분(확률밀도함수의 넓이) 위에 선다.
    'h3-stat': ['h3-prob', 'm3-stat', 'm2-prob', 'h2-integ'],
    // 고3 (기하)
    // 이차곡선은 고1 직선 · 원의 방정식(거리 · 판별식)과 중3 이차방정식 위에 선다.
    'h3-conic': ['h1-circle', 'h1-line', 'm3-quadeq'],
    // 평면벡터는 고1 직선의 방정식 · 고2 삼각함수(내적의 cos) · 중2 피타고라스 정리 위에 선다.
    'h3-vec': ['h1-line', 'h2-trig', 'm2-pyth'],
    // 공간도형과 공간좌표는 평면벡터(h3-vec) · 원의 방정식(구) · 중3 삼각비(정사영의 cos) · 피타고라스 정리 위에 선다.
    'h3-space': ['h3-vec', 'h1-circle', 'm3-trig', 'm2-pyth'],
    // 고3 미적분Ⅱ
    // 수열의 극한: 고2 수열(등차 · 등비수열, ∑ — h2-seq 패키지가 있으면) · 함수의 극한(∞/∞ 꼴, 유리화) 위에 선다.
    'h3-seqlim': ['h2-seq', 'h2-limit'],
    // 여러 가지 미분법: 수열의 극한(e의 정의) · 미분(도함수 · 접선 · 극값) · 지수 · 로그 · 삼각함수 위에 선다.
    'h3-diff2': ['h3-seqlim', 'h2-diff', 'h2-explog', 'h2-trig'],
    // 여러 가지 적분법: 여러 가지 미분법(역연산) · 적분(정적분 · 넓이) · 수열의 극한(구분구적법) 위에 선다.
    'h3-integ2': ['h3-diff2', 'h2-integ', 'h3-seqlim'],
    // 고3 인공지능 수학
    // 인공지능과 수학: 고1 함수(입력 → 출력) · 직선의 방정식(판단 경계) · 중2 피타고라스 정리(거리) 위에 선다.
    'h3-ai-intro': ['h1-fn', 'h1-line', 'm2-pyth'],
    // 자료의 표현: 인공지능과 수학(특징 벡터) · 평면벡터(내적 · 코사인, h3-vec 패키지가 있으면) · 중3 삼각비(cos) 위에 선다.
    'h3-ai-data': ['h3-ai-intro', 'h3-vec', 'm3-trig'],
    // 분류와 예측: 자료의 표현 · 확률(조건부확률, h3-prob 있으면) · 중3 산포도(평균 · 편차) 위에 선다.
    'h3-ai-pred': ['h3-ai-data', 'h3-prob', 'm3-stat'],
    // 최적화와 의사결정: 분류와 예측(손실) · 고2 미분(도함수 · 극값) 위에 선다.
    'h3-ai-opt': ['h3-ai-pred', 'h2-diff'],
  };

  /// 학년 목록(1~6 초등, 7~9 중1~중3, 10~12 고1~고3). [ElemCourses.forGrade] 가 null이면 건너뛴다.
  static const List<int> _grades = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  static ElemUnitRef? unitById(String unitId) {
    for (final g in _grades) {
      final course = ElemCourses.forGrade(g);
      if (course == null) continue;
      for (final u in course.units) {
        if (u.id == unitId) return ElemUnitRef(g, u);
      }
    }
    return null;
  }

  /// 연습 화면 트리 id(총괄평가는 `<트리id>/final`)가 속한 대단원.
  static ElemUnitRef? unitOfTree(String treeId) {
    final id = treeId.endsWith(ElemFinalAssessment.idSuffix)
        ? treeId.substring(0, treeId.length - ElemFinalAssessment.idSuffix.length)
        : treeId;
    for (final g in _grades) {
      final course = ElemCourses.forGrade(g);
      final unit = course?.unitOfTree(id);
      if (unit != null) return ElemUnitRef(g, unit);
    }
    return null;
  }

  /// 아랫단계 대단원들(찾지 못한 id는 뺀다).
  static List<ElemUnitRef> lowerOf(String unitId) => [
        for (final id in lowerUnits[unitId] ?? const <String>[]) ?unitById(id),
      ];
}
