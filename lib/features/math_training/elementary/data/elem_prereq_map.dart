/// 대단원 → 아랫단계(선수 개념) 대단원 연결 지도.
///
/// 결과 화면에서 같은 대단원 D등급이 쌓이면 여기 적힌 아랫단계로 안내한다.
/// 단원 id는 각 학년 데이터(`ElemUnit.id`)를 그대로 쓰고, 진도 키와는 관계없다.
/// 기준: 2022 개정 수학과 성취기준의 계열(수와 연산 · 변화와 관계 · 도형과 측정 · 자료와 가능성)에서
/// 바로 앞에 배우는 단원. 둘을 함께 알아야 하면 두 개까지 적는다(앞의 것이 우선).
/// 여기 없는 단원(첫 단원 등)은 아랫단계 없이 개념 다시 보기를 권한다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';

/// 학년과 함께 찾은 대단원.
class ElemUnitRef {
  const ElemUnitRef(this.grade, this.unit);

  final int grade;
  final ElemUnit unit;

  /// 팝업·대사에 보일 이름: `2학년 덧셈과 뺄셈`, 중등은 `중1 정수와 유리수`.
  String get label => '${grade >= 7 ? '중${grade - 6}' : '$grade학년'} ${unit.title}';
}

/// 연습 화면이 과정 화면에 「이 대단원으로 가 주세요」라고 돌려주는 값.
class ElemGoUnit {
  const ElemGoUnit({required this.grade, required this.unitId});

  final int grade;
  final String unitId;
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
  };

  /// 학년 목록(1~6 초등, 7 중1, 8 중2). [ElemCourses.forGrade] 가 null이면 건너뛴다.
  static const List<int> _grades = [1, 2, 3, 4, 5, 6, 7, 8];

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
