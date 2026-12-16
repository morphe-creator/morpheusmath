/// 단원 맵 「준비 개념」 체크리스트: 대단원을 배우기 전에 꼭 알아야 하는 앞 학기 · 앞 학년 핵심 개념.
///
/// [ElemPrereqMap.lowerUnits] 가 대단원 → 대단원 연결(결과 화면 「아랫단계」 안내)이라면,
/// 여기는 한 단계 더 들어가 대단원 → 개념(소단원) 연결이다.
/// 항목마다 학생이 보는 개념 제목 · 한 줄 쉬운 설명(해요체)과 바로 가기 대상([unitId] · [treeId])을 적는다.
/// 학생 화면에는 내부 id를 보이지 않고 「중2 식의 계산 · 지수법칙」처럼 학년 · 단원명 · 소단원명만 보인다.
///
/// 범위: 초5 · 초6 · 중1~중3 · 고1 · 고2(대수 · 수학Ⅱ). 대상은 언제나 지금 단원보다 앞에 배우는 소단원이다
/// (테스트 `prereq_checklist_test.dart` 가 대상 id 유효성 · 순서 · 문구 규칙을 확인한다).
/// 체크 상태는 [ElemPrereqChecklistStore] (`elem_prereq_v1:` 키)에만 저장하고 진도 키는 건드리지 않는다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 준비 개념 한 개.
class ElemPrereqConcept {
  const ElemPrereqConcept({
    required this.id,
    required this.title,
    required this.desc,
    required this.unitId,
    required this.treeId,
  });

  /// 같은 단원 안에서만 겹치지 않으면 되는 짧은 이름(저장 키에 쓴다).
  final String id;

  /// 학생에게 보이는 개념 제목.
  final String title;

  /// 한 줄 쉬운 설명(해요체).
  final String desc;

  /// 바로 가기 대상 대단원 id([ElemUnit.id]).
  final String unitId;

  /// 바로 가기 대상 소단원 트리 id([ElemTree.id]).
  final String treeId;
}

/// 바로 가기 대상을 학년 · 대단원 · 소단원으로 찾은 값.
class ElemPrereqTarget {
  const ElemPrereqTarget({required this.ref, required this.tree});

  final ElemUnitRef ref;
  final ElemTree tree;

  int get grade => ref.grade;

  /// 학생에게 보이는 위치: `중2 식의 계산 · 지수법칙`.
  String get label => '${ref.label} · ${tree.title}';

  ElemGoUnit get go => ElemGoUnit(grade: ref.grade, unitId: ref.unit.id, treeId: tree.id);
}

abstract final class ElemPrereqChecklist {
  /// 이 대단원의 준비 개념(없으면 빈 목록).
  static List<ElemPrereqConcept> forUnit(String unitId) => concepts[unitId] ?? const [];

  static bool hasUnit(String unitId) => forUnit(unitId).isNotEmpty;

  /// 바로 가기 대상(찾지 못하면 null — 그 항목은 이동 버튼 없이 보인다).
  static ElemPrereqTarget? targetOf(ElemPrereqConcept c) {
    final ref = ElemPrereqMap.unitById(c.unitId);
    if (ref == null) return null;
    for (final t in ref.unit.allTrees) {
      if (t.id == c.treeId) return ElemPrereqTarget(ref: ref, tree: t);
    }
    return null;
  }

  /// 배우는 차례(학년 → 학기 → 과정 안 순서). 찾지 못하면 null.
  static int? orderOf(String unitId) {
    var n = 0;
    for (var g = 1; g <= 12; g++) {
      final course = ElemCourses.forGrade(g);
      if (course == null) continue;
      for (final term in const [1, 2]) {
        for (final u in course.unitsForTerm(term)) {
          if (u.id == unitId) return n;
          n++;
        }
      }
    }
    return null;
  }

  static const Map<String, List<ElemPrereqConcept>> concepts = {
    'g5-mix': [
      ElemPrereqConcept(
        id: 'muldiv-rel',
        title: '곱셈과 나눗셈의 관계',
        desc: '나눗셈은 곱셈을 거꾸로 생각하면 쉽게 풀려요.',
        unitId: 'g3-div1',
        treeId: '초3-나눗-02',
      ),
      ElemPrereqConcept(
        id: 'mul-3x2',
        title: '(세 자리 수) × (두 자리 수)',
        desc: '큰 수의 곱셈을 세로셈으로 정확하게 할 수 있어야 해요.',
        unitId: 'g4-muldiv',
        treeId: '초4-곱나-01',
      ),
      ElemPrereqConcept(
        id: 'div-3by2',
        title: '(세 자리 수) ÷ (두 자리 수)',
        desc: '몫을 어림해서 나눗셈을 끝까지 할 수 있어야 해요.',
        unitId: 'g4-muldiv',
        treeId: '초4-곱나-02',
      ),
    ],
    'g5-factor': [
      ElemPrereqConcept(
        id: 'gugu-div',
        title: '곱셈구구로 몫 구하기',
        desc: '곱셈구구로 나눗셈의 몫을 바로 구할 수 있어야 해요.',
        unitId: 'g3-div1',
        treeId: '초3-나눗-03',
      ),
      ElemPrereqConcept(
        id: 'remainder',
        title: '나머지가 있는 나눗셈',
        desc: '나머지가 0이면 나누어떨어진다고 해요.',
        unitId: 'g3-div2',
        treeId: '초3-나눗2-02',
      ),
      ElemPrereqConcept(
        id: 'div-3by2',
        title: '(세 자리 수) ÷ (두 자리 수)',
        desc: '큰 수도 나누어떨어지는지 나눗셈으로 확인해요.',
        unitId: 'g4-muldiv',
        treeId: '초4-곱나-02',
      ),
    ],
    'g5-corr': [
      ElemPrereqConcept(
        id: 'seq-rule',
        title: '수의 배열에서 규칙 찾기',
        desc: '수가 어떻게 바뀌는지 규칙을 찾을 수 있어야 해요.',
        unitId: 'g4-rule',
        treeId: '초4-규칙-01',
      ),
      ElemPrereqConcept(
        id: 'calc-rule',
        title: '계산식의 규칙',
        desc: '계산식이 일정하게 바뀌는 모습을 말로 설명해 봐요.',
        unitId: 'g4-rule',
        treeId: '초4-규칙-02',
      ),
      ElemPrereqConcept(
        id: 'equal-sign',
        title: '등호(=)의 뜻',
        desc: '등호는 양쪽의 값이 같다는 뜻이에요.',
        unitId: 'g4-rule',
        treeId: '초4-규칙-03',
      ),
    ],
    'g5-reduce': [
      ElemPrereqConcept(
        id: 'divisor',
        title: '약수와 배수',
        desc: '분자와 분모를 똑같이 나눌 수 있는 수를 찾을 때 써요.',
        unitId: 'g5-factor',
        treeId: '초5-약배-01',
      ),
      ElemPrereqConcept(
        id: 'gcd-lcm',
        title: '최대공약수와 최소공배수',
        desc: '약분은 최대공약수로, 통분은 최소공배수로 해요.',
        unitId: 'g5-factor',
        treeId: '초5-약배-02',
      ),
      ElemPrereqConcept(
        id: 'unit-frac',
        title: '단위분수와 분수의 크기',
        desc: '분모가 같은 분수끼리 크기를 비교할 수 있어야 해요.',
        unitId: 'g3-fracdec',
        treeId: '초3-분소-02',
      ),
    ],
    'g5-fracadd': [
      ElemPrereqConcept(
        id: 'same-denom',
        title: '분모가 같은 분수의 덧셈과 뺄셈',
        desc: '분모는 그대로 두고 분자끼리 더하거나 빼요.',
        unitId: 'g4-fracadd',
        treeId: '초4-분수덧뺄-01',
      ),
      ElemPrereqConcept(
        id: 'mixed-add',
        title: '대분수의 덧셈과 뺄셈',
        desc: '자연수는 자연수끼리, 분수는 분수끼리 계산해요.',
        unitId: 'g4-fracadd',
        treeId: '초4-분수덧뺄-02',
      ),
      ElemPrereqConcept(
        id: 'common-denom',
        title: '통분',
        desc: '분모가 다르면 먼저 분모를 같게 만들어요.',
        unitId: 'g5-reduce',
        treeId: '초5-약통-02',
      ),
      ElemPrereqConcept(
        id: 'improper',
        title: '가분수와 대분수',
        desc: '계산 결과를 대분수로 바꿀 수 있어야 해요.',
        unitId: 'g3-frac2',
        treeId: '초3-분수-02',
      ),
    ],
    'g5-area': [
      ElemPrereqConcept(
        id: 'perpendicular',
        title: '수직과 평행',
        desc: '높이는 밑변에 수직인 선분의 길이예요.',
        unitId: 'g4-quad',
        treeId: '초4-사각형-01',
      ),
      ElemPrereqConcept(
        id: 'quads',
        title: '여러 가지 사각형',
        desc: '평행사변형, 마름모, 사다리꼴의 뜻을 알아야 해요.',
        unitId: 'g4-quad',
        treeId: '초4-사각형-02',
      ),
      ElemPrereqConcept(
        id: 'rect',
        title: '직사각형과 정사각형',
        desc: '네 각이 모두 직각인 사각형을 떠올려요.',
        unitId: 'g3-plane',
        treeId: '초3-평면-03',
      ),
    ],
    'g5-round': [
      ElemPrereqConcept(
        id: 'place-value',
        title: '큰 수의 자릿값',
        desc: '각 자리 숫자가 나타내는 값을 알아야 어림할 수 있어요.',
        unitId: 'g4-bignum',
        treeId: '초4-큰수-01',
      ),
      ElemPrereqConcept(
        id: 'compare',
        title: '큰 수의 크기 비교',
        desc: '높은 자리부터 차례로 비교해요.',
        unitId: 'g4-bignum',
        treeId: '초4-큰수-03',
      ),
      ElemPrereqConcept(
        id: 'decimal-place',
        title: '소수의 자릿값',
        desc: '소수도 자릿값을 알아야 어림할 수 있어요.',
        unitId: 'g4-decadd',
        treeId: '초4-소수덧뺄-01',
      ),
    ],
    'g5-fracmul': [
      ElemPrereqConcept(
        id: 'reduce',
        title: '약분',
        desc: '곱하기 전에 약분하면 계산이 쉬워져요.',
        unitId: 'g5-reduce',
        treeId: '초5-약통-01',
      ),
      ElemPrereqConcept(
        id: 'part-of-whole',
        title: '전체의 분수만큼',
        desc: '전체의 몇 분의 몇이 얼마인지 구할 수 있어야 해요.',
        unitId: 'g3-frac2',
        treeId: '초3-분수-01',
      ),
      ElemPrereqConcept(
        id: 'improper',
        title: '가분수와 대분수',
        desc: '대분수는 가분수로 바꾸어 곱해요.',
        unitId: 'g3-frac2',
        treeId: '초3-분수-02',
      ),
    ],
    'g5-sym': [
      ElemPrereqConcept(
        id: 'move',
        title: '밀기, 뒤집기, 돌리기',
        desc: '도형을 옮기거나 뒤집어도 모양과 크기는 그대로예요.',
        unitId: 'g4-move',
        treeId: '초4-이동-02',
      ),
      ElemPrereqConcept(
        id: 'isosceles',
        title: '이등변삼각형과 정삼각형',
        desc: '길이가 같은 변과 크기가 같은 각을 찾아봐요.',
        unitId: 'g4-tri',
        treeId: '초4-삼각형-01',
      ),
      ElemPrereqConcept(
        id: 'quads',
        title: '여러 가지 사각형',
        desc: '변과 각의 성질을 알면 대칭축을 찾기 쉬워요.',
        unitId: 'g4-quad',
        treeId: '초4-사각형-02',
      ),
    ],
    'g5-decmul': [
      ElemPrereqConcept(
        id: 'decimal-place',
        title: '소수의 자릿값',
        desc: '소수 둘째 자리, 셋째 자리가 나타내는 값을 알아야 해요.',
        unitId: 'g4-decadd',
        treeId: '초4-소수덧뺄-01',
      ),
      ElemPrereqConcept(
        id: 'decimal-add',
        title: '소수의 덧셈',
        desc: '같은 수를 여러 번 더하는 것이 곱셈이에요.',
        unitId: 'g4-decadd',
        treeId: '초4-소수덧뺄-02',
      ),
      ElemPrereqConcept(
        id: 'mul-3x2',
        title: '(세 자리 수) × (두 자리 수)',
        desc: '자연수처럼 곱한 뒤 소수점을 찍어요.',
        unitId: 'g4-muldiv',
        treeId: '초4-곱나-01',
      ),
    ],
    'g5-cuboid': [
      ElemPrereqConcept(
        id: 'perpendicular',
        title: '수직과 평행',
        desc: '직육면체에서 마주 보는 면은 서로 평행해요.',
        unitId: 'g4-quad',
        treeId: '초4-사각형-01',
      ),
      ElemPrereqConcept(
        id: 'rect',
        title: '직사각형과 정사각형',
        desc: '직육면체의 면은 직사각형, 정육면체의 면은 정사각형이에요.',
        unitId: 'g3-plane',
        treeId: '초3-평면-03',
      ),
    ],
    'g5-avg': [
      ElemPrereqConcept(
        id: 'bar-graph',
        title: '막대그래프 읽기',
        desc: '그래프에서 각 자료의 값을 정확히 읽을 수 있어야 해요.',
        unitId: 'g4-bar',
        treeId: '초4-막대-01',
      ),
      ElemPrereqConcept(
        id: 'division',
        title: '나눗셈',
        desc: '평균은 자료의 합을 자료의 수로 나눈 값이에요.',
        unitId: 'g4-muldiv',
        treeId: '초4-곱나-02',
      ),
      ElemPrereqConcept(
        id: 'fraction',
        title: '분수로 나타내기',
        desc: '가능성은 0, 2분의 1, 1처럼 수로 나타낼 수 있어요.',
        unitId: 'g3-frac2',
        treeId: '초3-분수-01',
      ),
    ],
    'g6-fracdiv1': [
      ElemPrereqConcept(
        id: 'frac-mul',
        title: '(분수) × (자연수)',
        desc: '분수의 나눗셈은 곱셈으로 바꾸어 계산해요.',
        unitId: 'g5-fracmul',
        treeId: '초5-분곱-01',
      ),
      ElemPrereqConcept(id: 'reduce', title: '약분', desc: '계산 결과는 기약분수로 나타내요.', unitId: 'g5-reduce', treeId: '초5-약통-01'),
      ElemPrereqConcept(
        id: 'share',
        title: '똑같이 나누기와 분수',
        desc: '나눗셈의 몫을 분수로 나타내는 뜻을 떠올려요.',
        unitId: 'g3-fracdec',
        treeId: '초3-분소-01',
      ),
    ],
    'g6-prism': [
      ElemPrereqConcept(
        id: 'cuboid-parts',
        title: '직육면체의 구성 요소',
        desc: '면, 모서리, 꼭짓점이 무엇인지 알아야 해요.',
        unitId: 'g5-cuboid',
        treeId: '초5-직육-01',
      ),
      ElemPrereqConcept(
        id: 'net',
        title: '겨냥도와 전개도',
        desc: '입체도형을 펼친 모양을 떠올릴 수 있어야 해요.',
        unitId: 'g5-cuboid',
        treeId: '초5-직육-02',
      ),
      ElemPrereqConcept(
        id: 'polygon',
        title: '다각형',
        desc: '밑면의 모양에 따라 각기둥의 이름이 정해져요.',
        unitId: 'g4-poly',
        treeId: '초4-다각형-01',
      ),
    ],
    'g6-decdiv1': [
      ElemPrereqConcept(
        id: 'decimal-mul',
        title: '소수의 곱셈',
        desc: '소수점의 위치가 어떻게 바뀌는지 알아야 해요.',
        unitId: 'g5-decmul',
        treeId: '초5-소곱-02',
      ),
      ElemPrereqConcept(
        id: 'div-3by1',
        title: '(세 자리 수) ÷ (한 자리 수)',
        desc: '자연수의 나눗셈을 정확하게 할 수 있어야 해요.',
        unitId: 'g3-div2',
        treeId: '초3-나눗2-03',
      ),
      ElemPrereqConcept(
        id: 'div-3by2',
        title: '(세 자리 수) ÷ (두 자리 수)',
        desc: '몫을 어림하는 방법이 소수의 나눗셈에도 쓰여요.',
        unitId: 'g4-muldiv',
        treeId: '초4-곱나-02',
      ),
    ],
    'g6-ratio': [
      ElemPrereqConcept(
        id: 'reduce',
        title: '크기가 같은 분수와 약분',
        desc: '비율을 분수로 나타내고 간단히 할 수 있어야 해요.',
        unitId: 'g5-reduce',
        treeId: '초5-약통-01',
      ),
      ElemPrereqConcept(
        id: 'corr',
        title: '대응 관계',
        desc: '두 양이 어떻게 함께 변하는지 살펴봐요.',
        unitId: 'g5-corr',
        treeId: '초5-대응-01',
      ),
      ElemPrereqConcept(
        id: 'frac-dec',
        title: '분수와 소수의 크기 비교',
        desc: '분수와 소수를 서로 바꾸어 나타낼 수 있어야 해요.',
        unitId: 'g5-reduce',
        treeId: '초5-약통-02',
      ),
    ],
    'g6-graph': [
      ElemPrereqConcept(
        id: 'percent',
        title: '백분율',
        desc: '띠그래프와 원그래프는 백분율로 나타내요.',
        unitId: 'g6-ratio',
        treeId: '초6-비율-02',
      ),
      ElemPrereqConcept(
        id: 'bar-graph',
        title: '막대그래프',
        desc: '자료를 표와 그래프로 정리할 수 있어야 해요.',
        unitId: 'g4-bar',
        treeId: '초4-막대-01',
      ),
      ElemPrereqConcept(
        id: 'line-graph',
        title: '꺾은선그래프',
        desc: '그래프마다 잘 보여 주는 내용이 달라요.',
        unitId: 'g4-linegraph',
        treeId: '초4-꺾은선-01',
      ),
    ],
    'g6-volume': [
      ElemPrereqConcept(
        id: 'cuboid-parts',
        title: '직육면체와 정육면체',
        desc: '직육면체의 면과 모서리를 알아야 해요.',
        unitId: 'g5-cuboid',
        treeId: '초5-직육-01',
      ),
      ElemPrereqConcept(
        id: 'net',
        title: '전개도',
        desc: '겉넓이는 전개도 전체의 넓이와 같아요.',
        unitId: 'g5-cuboid',
        treeId: '초5-직육-02',
      ),
      ElemPrereqConcept(
        id: 'rect-area',
        title: '직사각형의 넓이',
        desc: '겉넓이는 직사각형 넓이를 모두 더한 값이에요.',
        unitId: 'g5-area',
        treeId: '초5-넓이-01',
      ),
    ],
    'g6-fracdiv2': [
      ElemPrereqConcept(
        id: 'frac-div-nat',
        title: '(분수) ÷ (자연수)',
        desc: '분수를 자연수로 나누는 방법을 떠올려요.',
        unitId: 'g6-fracdiv1',
        treeId: '초6-분나1-02',
      ),
      ElemPrereqConcept(
        id: 'common-denom',
        title: '통분',
        desc: '분모가 같으면 분자끼리 나눌 수 있어요.',
        unitId: 'g5-reduce',
        treeId: '초5-약통-02',
      ),
      ElemPrereqConcept(
        id: 'frac-mul',
        title: '(분수) × (분수)',
        desc: '나누는 수를 뒤집어 곱할 때 분수의 곱셈을 써요.',
        unitId: 'g5-fracmul',
        treeId: '초5-분곱-02',
      ),
    ],
    'g6-space': [
      ElemPrereqConcept(
        id: 'cube',
        title: '직육면체와 정육면체',
        desc: '쌓기나무 하나는 작은 정육면체예요.',
        unitId: 'g5-cuboid',
        treeId: '초5-직육-01',
      ),
      ElemPrereqConcept(
        id: 'sketch',
        title: '겨냥도',
        desc: '보이지 않는 부분까지 떠올리는 연습이 필요해요.',
        unitId: 'g5-cuboid',
        treeId: '초5-직육-02',
      ),
      ElemPrereqConcept(
        id: 'move',
        title: '밀기, 뒤집기, 돌리기',
        desc: '방향을 바꾸어 본 모양을 떠올릴 수 있어야 해요.',
        unitId: 'g4-move',
        treeId: '초4-이동-02',
      ),
    ],
    'g6-decdiv2': [
      ElemPrereqConcept(
        id: 'dec-div-nat',
        title: '(소수) ÷ (자연수)',
        desc: '소수를 자연수로 나누는 방법을 떠올려요.',
        unitId: 'g6-decdiv1',
        treeId: '초6-소나1-01',
      ),
      ElemPrereqConcept(
        id: 'rounding',
        title: '올림, 버림, 반올림',
        desc: '몫을 반올림해서 나타낼 때 써요.',
        unitId: 'g5-round',
        treeId: '초5-어림-02',
      ),
      ElemPrereqConcept(
        id: 'remainder',
        title: '나머지가 있는 나눗셈',
        desc: '나머지의 뜻을 알아야 소수 나눗셈의 나머지도 구할 수 있어요.',
        unitId: 'g3-div2',
        treeId: '초3-나눗2-02',
      ),
    ],
    'g6-proportion': [
      ElemPrereqConcept(
        id: 'ratio',
        title: '비와 비율',
        desc: '비의 앞에 있는 수와 뒤에 있는 수를 구별할 수 있어야 해요.',
        unitId: 'g6-ratio',
        treeId: '초6-비율-01',
      ),
      ElemPrereqConcept(
        id: 'gcd-lcm',
        title: '최대공약수와 최소공배수',
        desc: '비를 간단한 자연수의 비로 나타낼 때 써요.',
        unitId: 'g5-factor',
        treeId: '초5-약배-02',
      ),
      ElemPrereqConcept(
        id: 'equiv-frac',
        title: '크기가 같은 분수',
        desc: '분모와 분자에 같은 수를 곱해도 크기는 같아요.',
        unitId: 'g5-reduce',
        treeId: '초5-약통-01',
      ),
    ],
    'g6-circle': [
      ElemPrereqConcept(
        id: 'radius',
        title: '원의 중심, 반지름, 지름',
        desc: '지름은 반지름의 2배예요.',
        unitId: 'g3-circle',
        treeId: '초3-원-01',
      ),
      ElemPrereqConcept(
        id: 'rect-area',
        title: '직사각형의 넓이',
        desc: '원을 잘게 잘라 붙이면 직사각형에 가까워져요.',
        unitId: 'g5-area',
        treeId: '초5-넓이-01',
      ),
      ElemPrereqConcept(
        id: 'decimal-mul',
        title: '소수의 곱셈',
        desc: '원주율 3.14를 곱하는 계산이 많아요.',
        unitId: 'g5-decmul',
        treeId: '초5-소곱-02',
      ),
    ],
    'g6-round': [
      ElemPrereqConcept(
        id: 'circle-area',
        title: '원의 넓이',
        desc: '원기둥의 밑면은 원이에요.',
        unitId: 'g6-circle',
        treeId: '초6-원-02',
      ),
      ElemPrereqConcept(
        id: 'prism-net',
        title: '각기둥과 전개도',
        desc: '원기둥도 각기둥처럼 펼쳐서 살펴볼 수 있어요.',
        unitId: 'g6-prism',
        treeId: '초6-각기둥-01',
      ),
      ElemPrereqConcept(
        id: 'circumference',
        title: '원주',
        desc: '원기둥 옆면의 가로는 밑면의 둘레와 같아요.',
        unitId: 'g6-circle',
        treeId: '초6-원-01',
      ),
    ],
    'm1-prime': [
      ElemPrereqConcept(
        id: 'divisor',
        title: '약수와 배수',
        desc: '어떤 수를 나누어떨어지게 하는 수를 찾을 수 있어야 해요.',
        unitId: 'g5-factor',
        treeId: '초5-약배-01',
      ),
      ElemPrereqConcept(
        id: 'gcd-lcm',
        title: '최대공약수와 최소공배수',
        desc: '소인수분해를 쓰면 더 빠르게 구할 수 있어요.',
        unitId: 'g5-factor',
        treeId: '초5-약배-02',
      ),
      ElemPrereqConcept(
        id: 'gugu-div',
        title: '곱셈구구로 몫 구하기',
        desc: '작은 수로 나누어떨어지는지 빠르게 알아봐요.',
        unitId: 'g3-div1',
        treeId: '초3-나눗-03',
      ),
    ],
    'm1-integer': [
      ElemPrereqConcept(
        id: 'frac-add',
        title: '분수의 덧셈과 뺄셈',
        desc: '유리수 계산은 분수 계산에서 시작해요.',
        unitId: 'g5-fracadd',
        treeId: '초5-분덧-01',
      ),
      ElemPrereqConcept(
        id: 'frac-div',
        title: '분수의 나눗셈',
        desc: '나눗셈은 나누는 수를 뒤집어 곱해서 계산해요.',
        unitId: 'g6-fracdiv2',
        treeId: '초6-분나2-02',
      ),
      ElemPrereqConcept(
        id: 'range',
        title: '이상, 이하, 초과, 미만',
        desc: '수직선에서 수의 범위를 나타낼 때 써요.',
        unitId: 'g5-round',
        treeId: '초5-어림-01',
      ),
      ElemPrereqConcept(
        id: 'decimal-mul',
        title: '소수의 곱셈',
        desc: '소수가 섞인 유리수 계산에 쓰여요.',
        unitId: 'g5-decmul',
        treeId: '초5-소곱-02',
      ),
    ],
    'm1-letter': [
      ElemPrereqConcept(
        id: 'corr-expr',
        title: '대응 관계를 식으로 나타내기',
        desc: '□와 △ 대신 문자를 써서 관계를 나타내요.',
        unitId: 'g5-corr',
        treeId: '초5-대응-01',
      ),
      ElemPrereqConcept(
        id: 'calc-order',
        title: '혼합 계산의 순서',
        desc: '식의 값을 구할 때 계산 순서를 지켜요.',
        unitId: 'g5-mix',
        treeId: '초5-혼합-01',
      ),
      ElemPrereqConcept(
        id: 'signed-mul',
        title: '정수와 유리수의 곱셈',
        desc: '음수를 대입할 때는 부호에 주의해요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-03',
      ),
    ],
    'm1-equation': [
      ElemPrereqConcept(
        id: 'like-terms',
        title: '일차식과 동류항',
        desc: '동류항끼리 모아 식을 간단히 해요.',
        unitId: 'm1-letter',
        treeId: '중1-문식-02',
      ),
      ElemPrereqConcept(
        id: 'linear-addsub',
        title: '일차식의 덧셈과 뺄셈',
        desc: '괄호를 풀고 식을 정리할 수 있어야 해요.',
        unitId: 'm1-letter',
        treeId: '중1-문식-03',
      ),
      ElemPrereqConcept(
        id: 'equal-sign',
        title: '등호(=)의 뜻',
        desc: '등호 양쪽은 언제나 같은 값이에요.',
        unitId: 'g4-rule',
        treeId: '초4-규칙-03',
      ),
      ElemPrereqConcept(
        id: 'rational-calc',
        title: '유리수의 사칙계산',
        desc: '계수가 분수나 음수여도 정확히 계산해요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-04',
      ),
    ],
    'm1-coord': [
      ElemPrereqConcept(
        id: 'number-line',
        title: '양수·음수와 수직선',
        desc: '좌표평면은 수직선 두 개를 겹쳐 만든 거예요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-01',
      ),
      ElemPrereqConcept(
        id: 'proportion',
        title: '비례식',
        desc: '정비례는 두 양의 비가 일정한 관계예요.',
        unitId: 'g6-proportion',
        treeId: '초6-비례-02',
      ),
      ElemPrereqConcept(
        id: 'corr-expr',
        title: '대응 관계를 식으로 나타내기',
        desc: '두 양 사이의 관계를 식으로 나타내요.',
        unitId: 'g5-corr',
        treeId: '초5-대응-01',
      ),
    ],
    'm1-geo': [
      ElemPrereqConcept(
        id: 'lines',
        title: '선분, 반직선, 직선',
        desc: '도형의 기본 이름을 정확히 알아야 해요.',
        unitId: 'g3-plane',
        treeId: '초3-평면-01',
      ),
      ElemPrereqConcept(
        id: 'angle',
        title: '각도',
        desc: '각의 크기를 재고 더하고 뺄 수 있어야 해요.',
        unitId: 'g4-angle',
        treeId: '초4-각도-01',
      ),
      ElemPrereqConcept(
        id: 'parallel',
        title: '수직과 평행',
        desc: '평행선에서 동위각과 엇각을 배우게 돼요.',
        unitId: 'g4-quad',
        treeId: '초4-사각형-01',
      ),
    ],
    'm1-construct': [
      ElemPrereqConcept(
        id: 'radius',
        title: '원의 중심과 반지름',
        desc: '컴퍼스로 같은 길이를 옮길 때 원의 성질을 써요.',
        unitId: 'g3-circle',
        treeId: '초3-원-01',
      ),
      ElemPrereqConcept(
        id: 'congruent',
        title: '도형의 합동',
        desc: '모양과 크기가 똑같은 두 도형을 합동이라고 해요.',
        unitId: 'g5-sym',
        treeId: '초5-합동-01',
      ),
      ElemPrereqConcept(
        id: 'isosceles',
        title: '이등변삼각형과 정삼각형',
        desc: '두 변의 길이가 같은 삼각형을 떠올려요.',
        unitId: 'g4-tri',
        treeId: '초4-삼각형-01',
      ),
      ElemPrereqConcept(
        id: 'angles',
        title: '맞꼭지각·동위각·엇각',
        desc: '평행선을 작도할 때 동위각과 엇각을 써요.',
        unitId: 'm1-geo',
        treeId: '중1-도형-02',
      ),
    ],
    'm1-plane': [
      ElemPrereqConcept(
        id: 'angle-sum',
        title: '삼각형과 사각형의 각의 합',
        desc: '다각형의 내각의 합은 삼각형으로 나누어 구해요.',
        unitId: 'g4-angle',
        treeId: '초4-각도-02',
      ),
      ElemPrereqConcept(
        id: 'circle-area',
        title: '원의 넓이',
        desc: '부채꼴의 넓이는 원의 넓이에서 시작해요.',
        unitId: 'g6-circle',
        treeId: '초6-원-02',
      ),
      ElemPrereqConcept(
        id: 'prism',
        title: '각기둥과 전개도',
        desc: '다면체의 면, 모서리, 꼭짓점을 세어 봐요.',
        unitId: 'g6-prism',
        treeId: '초6-각기둥-01',
      ),
      ElemPrereqConcept(
        id: 'volume',
        title: '직육면체의 부피',
        desc: '기둥의 부피는 밑넓이와 높이의 곱이에요.',
        unitId: 'g6-volume',
        treeId: '초6-부피-02',
      ),
      ElemPrereqConcept(
        id: 'solid-rev',
        title: '원기둥, 원뿔, 구',
        desc: '회전체의 모양을 떠올릴 수 있어야 해요.',
        unitId: 'g6-round',
        treeId: '초6-원기둥-02',
      ),
    ],
    'm1-stat': [
      ElemPrereqConcept(
        id: 'mean',
        title: '평균',
        desc: '대푯값 가운데 하나인 평균을 구할 수 있어야 해요.',
        unitId: 'g5-avg',
        treeId: '초5-평균-01',
      ),
      ElemPrereqConcept(
        id: 'pie-graph',
        title: '띠그래프와 원그래프',
        desc: '비율로 자료를 나타내는 방법을 떠올려요.',
        unitId: 'g6-graph',
        treeId: '초6-그래프-01',
      ),
      ElemPrereqConcept(
        id: 'percent',
        title: '백분율',
        desc: '상대도수는 전체에 대한 비율이에요.',
        unitId: 'g6-ratio',
        treeId: '초6-비율-02',
      ),
      ElemPrereqConcept(
        id: 'bar-graph',
        title: '막대그래프',
        desc: '히스토그램은 막대그래프와 닮은 점이 많아요.',
        unitId: 'g4-bar',
        treeId: '초4-막대-01',
      ),
    ],
    'm2-rational': [
      ElemPrereqConcept(
        id: 'prime-factor',
        title: '소인수분해',
        desc: '분모의 소인수를 보면 유한소수인지 알 수 있어요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-02',
      ),
      ElemPrereqConcept(
        id: 'rational',
        title: '정수와 유리수',
        desc: '유리수는 분수로 나타낼 수 있는 수예요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-01',
      ),
      ElemPrereqConcept(
        id: 'frac-to-dec',
        title: '나눗셈의 몫을 소수로',
        desc: '분수를 소수로 바꾸려면 분자를 분모로 나눠요.',
        unitId: 'g6-decdiv1',
        treeId: '초6-소나1-02',
      ),
      ElemPrereqConcept(
        id: 'equation',
        title: '일차방정식의 풀이',
        desc: '순환소수를 분수로 바꿀 때 방정식을 써요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-02',
      ),
    ],
    'm2-expr': [
      ElemPrereqConcept(
        id: 'power',
        title: '거듭제곱',
        desc: '같은 수를 여러 번 곱한 것을 지수로 나타내요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-02',
      ),
      ElemPrereqConcept(
        id: 'like-terms',
        title: '일차식과 동류항',
        desc: '동류항끼리 모아 다항식을 정리해요.',
        unitId: 'm1-letter',
        treeId: '중1-문식-02',
      ),
      ElemPrereqConcept(
        id: 'reciprocal',
        title: '역수와 유리수의 사칙계산',
        desc: '계수의 부호와 역수를 정확히 다뤄요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-04',
      ),
    ],
    'm2-ineq': [
      ElemPrereqConcept(
        id: 'eq-property',
        title: '등식의 성질',
        desc: '부등식의 성질은 등식의 성질과 비슷해요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-01',
      ),
      ElemPrereqConcept(
        id: 'equation',
        title: '일차방정식의 풀이',
        desc: '일차부등식도 같은 순서로 풀어요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-02',
      ),
      ElemPrereqConcept(
        id: 'range',
        title: '이상, 이하, 초과, 미만',
        desc: '해의 범위를 수직선에 나타낼 때 써요.',
        unitId: 'g5-round',
        treeId: '초5-어림-01',
      ),
      ElemPrereqConcept(
        id: 'signed-mul',
        title: '음수의 곱셈과 나눗셈',
        desc: '음수를 곱하거나 나누면 부등호 방향이 바뀌어요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-03',
      ),
    ],
    'm2-system': [
      ElemPrereqConcept(
        id: 'equation',
        title: '일차방정식의 풀이',
        desc: '미지수 하나를 없애면 일차방정식이 돼요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-02',
      ),
      ElemPrereqConcept(
        id: 'substitute',
        title: '식의 값',
        desc: '구한 해를 식에 넣어 맞는지 확인해요.',
        unitId: 'm1-letter',
        treeId: '중1-문식-01',
      ),
      ElemPrereqConcept(
        id: 'word-problem',
        title: '일차방정식의 활용',
        desc: '문장을 식으로 세우는 연습이 필요해요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-03',
      ),
    ],
    'm2-linfn': [
      ElemPrereqConcept(
        id: 'coord',
        title: '순서쌍과 좌표평면',
        desc: '점의 위치를 순서쌍으로 나타낼 수 있어야 해요.',
        unitId: 'm1-coord',
        treeId: '중1-좌표-01',
      ),
      ElemPrereqConcept(
        id: 'direct',
        title: '정비례와 그 그래프',
        desc: '정비례 그래프는 원점을 지나는 직선이에요.',
        unitId: 'm1-coord',
        treeId: '중1-좌표-02',
      ),
      ElemPrereqConcept(
        id: 'equation',
        title: '일차방정식의 풀이',
        desc: 'x절편과 y절편을 구할 때 방정식을 풀어요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-02',
      ),
    ],
    'm2-fneq': [
      ElemPrereqConcept(
        id: 'linfn-graph',
        title: '일차함수의 그래프',
        desc: '기울기와 y절편으로 그래프를 그려요.',
        unitId: 'm2-linfn',
        treeId: '중2-일차함수-02',
      ),
      ElemPrereqConcept(
        id: 'system',
        title: '연립방정식의 풀이',
        desc: '두 직선이 만나는 점이 연립방정식의 해예요.',
        unitId: 'm2-system',
        treeId: '중2-연립-02',
      ),
      ElemPrereqConcept(
        id: 'linfn-expr',
        title: '일차함수의 식 구하기',
        desc: '두 점을 지나는 직선의 식을 구할 수 있어야 해요.',
        unitId: 'm2-linfn',
        treeId: '중2-일차함수-03',
      ),
    ],
    'm2-triangle': [
      ElemPrereqConcept(
        id: 'congruent',
        title: '삼각형의 합동',
        desc: '합동 조건으로 도형의 성질을 설명해요.',
        unitId: 'm1-construct',
        treeId: '중1-작도-03',
      ),
      ElemPrereqConcept(
        id: 'angles',
        title: '맞꼭지각·동위각·엇각',
        desc: '평행선과 각의 관계가 설명에 자주 쓰여요.',
        unitId: 'm1-geo',
        treeId: '중1-도형-02',
      ),
      ElemPrereqConcept(
        id: 'isosceles',
        title: '이등변삼각형과 정삼각형',
        desc: '두 변의 길이가 같은 삼각형의 뜻을 떠올려요.',
        unitId: 'g4-tri',
        treeId: '초4-삼각형-01',
      ),
    ],
    'm2-quad': [
      ElemPrereqConcept(
        id: 'angles',
        title: '평행선과 엇각',
        desc: '평행사변형의 성질은 엇각으로 설명해요.',
        unitId: 'm1-geo',
        treeId: '중1-도형-02',
      ),
      ElemPrereqConcept(
        id: 'congruent',
        title: '삼각형의 합동',
        desc: '대각선으로 나눈 두 삼각형이 합동인지 살펴봐요.',
        unitId: 'm1-construct',
        treeId: '중1-작도-03',
      ),
      ElemPrereqConcept(
        id: 'quads',
        title: '여러 가지 사각형',
        desc: '사다리꼴, 마름모 같은 사각형의 뜻을 떠올려요.',
        unitId: 'g4-quad',
        treeId: '초4-사각형-02',
      ),
    ],
    'm2-similar': [
      ElemPrereqConcept(
        id: 'congruent',
        title: '삼각형의 합동',
        desc: '닮음은 합동인 도형을 늘이거나 줄인 관계예요.',
        unitId: 'm1-construct',
        treeId: '중1-작도-03',
      ),
      ElemPrereqConcept(
        id: 'proportion',
        title: '비례식',
        desc: '닮음비로 길이를 구할 때 비례식을 써요.',
        unitId: 'g6-proportion',
        treeId: '초6-비례-02',
      ),
      ElemPrereqConcept(
        id: 'angles',
        title: '평행선과 동위각',
        desc: '평행선에서 같은 크기의 각을 찾아 닮음을 보여요.',
        unitId: 'm1-geo',
        treeId: '중1-도형-02',
      ),
    ],
    'm2-pyth': [
      ElemPrereqConcept(
        id: 'power',
        title: '거듭제곱',
        desc: '변의 길이를 제곱해서 더하고 빼요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-02',
      ),
      ElemPrereqConcept(
        id: 'similar',
        title: '삼각형의 닮음 조건',
        desc: '피타고라스 정리는 닮음으로 설명할 수 있어요.',
        unitId: 'm2-similar',
        treeId: '중2-닮음-02',
      ),
      ElemPrereqConcept(
        id: 'tri-area',
        title: '평행사변형과 삼각형의 넓이',
        desc: '넓이를 이용해 정리가 맞는지 확인해요.',
        unitId: 'g5-area',
        treeId: '초5-넓이-02',
      ),
      ElemPrereqConcept(
        id: 'right-tri',
        title: '직각삼각형의 합동',
        desc: '직각삼각형에서 빗변이 어디인지 알아야 해요.',
        unitId: 'm2-triangle',
        treeId: '중2-삼각형-02',
      ),
    ],
    'm2-prob': [
      ElemPrereqConcept(
        id: 'chance',
        title: '일이 일어날 가능성',
        desc: '확률은 가능성을 수로 나타낸 거예요.',
        unitId: 'g5-avg',
        treeId: '초5-평균-02',
      ),
      ElemPrereqConcept(
        id: 'frac-mul',
        title: '분수의 곱셈',
        desc: '두 사건이 함께 일어날 확률은 분수의 곱셈으로 구해요.',
        unitId: 'g5-fracmul',
        treeId: '초5-분곱-02',
      ),
      ElemPrereqConcept(
        id: 'frac-add',
        title: '분수의 덧셈',
        desc: '어느 한 사건이 일어날 확률은 분수의 덧셈으로 구해요.',
        unitId: 'g5-fracadd',
        treeId: '초5-분덧-01',
      ),
      ElemPrereqConcept(
        id: 'rel-freq',
        title: '상대도수',
        desc: '상대도수는 확률과 비슷한 생각이에요.',
        unitId: 'm1-stat',
        treeId: '중1-통계-03',
      ),
    ],
    'm3-root': [
      ElemPrereqConcept(
        id: 'power',
        title: '거듭제곱',
        desc: '제곱근은 제곱을 거꾸로 생각한 거예요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-02',
      ),
      ElemPrereqConcept(
        id: 'pyth',
        title: '피타고라스 정리',
        desc: '빗변의 길이를 구하다 보면 제곱근이 나와요.',
        unitId: 'm2-pyth',
        treeId: '중2-피타고라스-01',
      ),
      ElemPrereqConcept(
        id: 'repeating',
        title: '순환소수',
        desc: '유리수가 아닌 수를 구별할 때 필요해요.',
        unitId: 'm2-rational',
        treeId: '중2-순환-02',
      ),
      ElemPrereqConcept(
        id: 'abs',
        title: '양수·음수와 절댓값',
        desc: '수직선에서 수의 크기를 비교해요.',
        unitId: 'm1-integer',
        treeId: '중1-정유-01',
      ),
    ],
    'm3-radical': [
      ElemPrereqConcept(
        id: 'root-prop',
        title: '제곱근의 성질',
        desc: '근호 안의 제곱인 수를 밖으로 꺼낼 수 있어야 해요.',
        unitId: 'm3-root',
        treeId: '중3-제곱근-02',
      ),
      ElemPrereqConcept(
        id: 'poly-calc',
        title: '다항식의 계산',
        desc: '동류항처럼 같은 근호끼리 더하고 빼요.',
        unitId: 'm2-expr',
        treeId: '중2-식-03',
      ),
      ElemPrereqConcept(
        id: 'prime-factor',
        title: '소인수분해',
        desc: '근호 안의 수를 소인수분해하면 간단히 할 수 있어요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-02',
      ),
    ],
    'm3-factor': [
      ElemPrereqConcept(
        id: 'exp-law',
        title: '지수법칙',
        desc: '문자의 거듭제곱을 곱하고 나눌 수 있어야 해요.',
        unitId: 'm2-expr',
        treeId: '중2-식-01',
      ),
      ElemPrereqConcept(
        id: 'poly-calc',
        title: '다항식의 계산',
        desc: '괄호를 풀고 동류항을 정리해요.',
        unitId: 'm2-expr',
        treeId: '중2-식-03',
      ),
      ElemPrereqConcept(
        id: 'gcd',
        title: '최대공약수',
        desc: '공통인수를 묶어 낼 때 최대공약수 생각을 써요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-03',
      ),
    ],
    'm3-quadeq': [
      ElemPrereqConcept(
        id: 'factor',
        title: '인수분해 공식',
        desc: '이차방정식은 인수분해로 풀 수 있어요.',
        unitId: 'm3-factor',
        treeId: '중3-인수분해-03',
      ),
      ElemPrereqConcept(
        id: 'sqrt',
        title: '제곱근의 뜻',
        desc: '제곱해서 어떤 수가 되는 두 수를 찾을 수 있어야 해요.',
        unitId: 'm3-root',
        treeId: '중3-제곱근-01',
      ),
      ElemPrereqConcept(
        id: 'linear-eq',
        title: '일차방정식의 풀이',
        desc: '인수분해한 뒤에는 일차방정식 두 개를 풀어요.',
        unitId: 'm1-equation',
        treeId: '중1-일방-02',
      ),
      ElemPrereqConcept(
        id: 'radical-calc',
        title: '근호를 포함한 식의 계산',
        desc: '근의 공식으로 구한 답을 간단히 정리해요.',
        unitId: 'm3-radical',
        treeId: '중3-근호계산-04',
      ),
    ],
    'm3-quadfn': [
      ElemPrereqConcept(
        id: 'linfn-graph',
        title: '일차함수의 그래프',
        desc: '함수와 그래프를 읽는 방법을 떠올려요.',
        unitId: 'm2-linfn',
        treeId: '중2-일차함수-02',
      ),
      ElemPrereqConcept(
        id: 'square-formula',
        title: '곱셈 공식',
        desc: '완전제곱식으로 바꾸어 꼭짓점을 찾아요.',
        unitId: 'm3-factor',
        treeId: '중3-인수분해-01',
      ),
      ElemPrereqConcept(
        id: 'coord',
        title: '순서쌍과 좌표평면',
        desc: '점을 찍어 포물선을 그려요.',
        unitId: 'm1-coord',
        treeId: '중1-좌표-01',
      ),
    ],
    'm3-quadrel': [
      ElemPrereqConcept(
        id: 'parabola',
        title: '이차함수의 그래프',
        desc: '꼭짓점과 축으로 포물선을 그릴 수 있어야 해요.',
        unitId: 'm3-quadfn',
        treeId: '중3-이차함수-03',
      ),
      ElemPrereqConcept(
        id: 'formula',
        title: '근의 공식',
        desc: '판별식은 근의 공식의 근호 안에서 나와요.',
        unitId: 'm3-quadeq',
        treeId: '중3-이차방정식-04',
      ),
      ElemPrereqConcept(
        id: 'intersect',
        title: '연립방정식의 해와 그래프',
        desc: '두 그래프가 만나는 점이 연립방정식의 해예요.',
        unitId: 'm2-fneq',
        treeId: '중2-함수방정식-02',
      ),
    ],
    'm3-trig': [
      ElemPrereqConcept(
        id: 'similar',
        title: '삼각형의 닮음 조건',
        desc: '닮은 직각삼각형은 변의 길이의 비가 같아요.',
        unitId: 'm2-similar',
        treeId: '중2-닮음-02',
      ),
      ElemPrereqConcept(
        id: 'pyth',
        title: '피타고라스 정리',
        desc: '두 변을 알면 나머지 한 변을 구할 수 있어요.',
        unitId: 'm2-pyth',
        treeId: '중2-피타고라스-01',
      ),
      ElemPrereqConcept(
        id: 'rationalize',
        title: '분모의 유리화',
        desc: '삼각비의 값을 깔끔하게 정리할 때 써요.',
        unitId: 'm3-radical',
        treeId: '중3-근호계산-02',
      ),
    ],
    'm3-circle': [
      ElemPrereqConcept(
        id: 'sector',
        title: '원과 부채꼴',
        desc: '중심각과 호의 길이의 관계를 떠올려요.',
        unitId: 'm1-plane',
        treeId: '중1-평면-02',
      ),
      ElemPrereqConcept(
        id: 'isosceles',
        title: '이등변삼각형의 성질',
        desc: '반지름 두 개로 이등변삼각형이 생겨요.',
        unitId: 'm2-triangle',
        treeId: '중2-삼각형-01',
      ),
      ElemPrereqConcept(
        id: 'right-congruent',
        title: '직각삼각형의 합동',
        desc: '현의 수직이등분선을 설명할 때 써요.',
        unitId: 'm2-triangle',
        treeId: '중2-삼각형-02',
      ),
      ElemPrereqConcept(
        id: 'pyth-use',
        title: '피타고라스 정리의 활용',
        desc: '현의 길이와 접선의 길이를 구할 때 써요.',
        unitId: 'm2-pyth',
        treeId: '중2-피타고라스-03',
      ),
    ],
    'm3-stat': [
      ElemPrereqConcept(
        id: 'averages',
        title: '평균·중앙값·최빈값',
        desc: '대푯값의 뜻을 떠올려요.',
        unitId: 'm1-stat',
        treeId: '중1-통계-04',
      ),
      ElemPrereqConcept(
        id: 'freq-table',
        title: '도수분포표',
        desc: '자료를 정리한 표를 읽을 수 있어야 해요.',
        unitId: 'm1-stat',
        treeId: '중1-통계-01',
      ),
      ElemPrereqConcept(id: 'sqrt', title: '제곱근의 뜻', desc: '표준편차는 분산의 제곱근이에요.', unitId: 'm3-root', treeId: '중3-제곱근-01'),
    ],
    'h1-remainder': [
      ElemPrereqConcept(
        id: 'substitute', title: '식의 값',
        desc: '문자에 수를 넣고 음수의 제곱과 부호를 확인해요.',
        unitId: 'm1-letter', treeId: '중1-문식-01',
      ),
      ElemPrereqConcept(
        id: 'poly-calc', title: '다항식의 덧셈과 뺄셈',
        desc: '차수가 같은 항끼리 정리하고 계수를 비교할 준비를 해요.',
        unitId: 'm2-expr', treeId: '중2-식-03',
      ),
      ElemPrereqConcept(
        id: 'remainder', title: '나머지가 있는 나눗셈',
        desc: '나누어지는 수를 나누는 수 × 몫 + 나머지로 나타내요.',
        unitId: 'g3-div2', treeId: '초3-나눗2-02',
      ),
    ],
    'h1-line': [
      ElemPrereqConcept(
        id: 'pyth',
        title: '피타고라스 정리',
        desc: '두 점 사이의 거리는 피타고라스 정리로 구해요.',
        unitId: 'm2-pyth',
        treeId: '중2-피타고라스-01',
      ),
      ElemPrereqConcept(
        id: 'linfn-expr',
        title: '일차함수의 식 구하기',
        desc: '기울기와 한 점으로 직선의 식을 세워요.',
        unitId: 'm2-linfn',
        treeId: '중2-일차함수-03',
      ),
      ElemPrereqConcept(
        id: 'ratio-segment',
        title: '평행선과 선분의 길이의 비',
        desc: '내분점은 선분의 길이의 비로 구해요.',
        unitId: 'm2-similar',
        treeId: '중2-닮음-03',
      ),
      ElemPrereqConcept(
        id: 'two-lines',
        title: '해의 개수와 두 그래프의 위치',
        desc: '두 직선이 평행하거나 만나는 조건을 떠올려요.',
        unitId: 'm2-fneq',
        treeId: '중2-함수방정식-03',
      ),
    ],
    'h1-circle': [
      ElemPrereqConcept(
        id: 'distance',
        title: '두 점 사이의 거리',
        desc: '원은 중심에서 거리가 같은 점들의 모임이에요.',
        unitId: 'h1-line',
        treeId: '고1-직선-01',
      ),
      ElemPrereqConcept(
        id: 'point-line',
        title: '점과 직선 사이의 거리',
        desc: '원과 직선의 위치 관계를 판단할 때 써요.',
        unitId: 'h1-line',
        treeId: '고1-직선-05',
      ),
      ElemPrereqConcept(
        id: 'tangent',
        title: '원의 접선',
        desc: '접선은 접점을 지나는 반지름과 수직이에요.',
        unitId: 'm3-circle',
        treeId: '중3-원의성질-02',
      ),
      ElemPrereqConcept(
        id: 'discriminant',
        title: '판별식',
        desc: '원과 직선이 몇 번 만나는지 판별식으로 알아봐요.',
        unitId: 'm3-quadrel',
        treeId: '중3-이차관계-02',
      ),
    ],
    'h1-set': [
      ElemPrereqConcept(
        id: 'divisor',
        title: '약수와 배수',
        desc: '원소를 나열할 때 약수와 배수를 자주 써요.',
        unitId: 'g5-factor',
        treeId: '초5-약배-01',
      ),
      ElemPrereqConcept(
        id: 'prime',
        title: '소수와 합성수',
        desc: '조건에 맞는 원소를 고를 때 써요.',
        unitId: 'm1-prime',
        treeId: '중1-소인-01',
      ),
      ElemPrereqConcept(
        id: 'ineq',
        title: '일차부등식의 풀이',
        desc: '조건을 만족하는 원소의 범위를 구해요.',
        unitId: 'm2-ineq',
        treeId: '중2-부등식-02',
      ),
    ],
    'h1-prop': [
      ElemPrereqConcept(
        id: 'subset',
        title: '집합 사이의 포함 관계',
        desc: '명제의 참과 거짓은 진리집합의 포함 관계로 판단해요.',
        unitId: 'h1-set',
        treeId: '고1-집합-02',
      ),
      ElemPrereqConcept(
        id: 'ineq',
        title: '일차부등식의 풀이',
        desc: '조건을 부등식으로 나타내고 풀 수 있어야 해요.',
        unitId: 'm2-ineq',
        treeId: '중2-부등식-02',
      ),
      ElemPrereqConcept(
        id: 'discriminant',
        title: '판별식',
        desc: '이차부등식이 항상 성립하는 조건을 따질 때 써요.',
        unitId: 'm3-quadrel',
        treeId: '중3-이차관계-02',
      ),
      ElemPrereqConcept(
        id: 'square-formula',
        title: '곱셈 공식',
        desc: '절대부등식을 증명할 때 완전제곱식을 써요.',
        unitId: 'm3-factor',
        treeId: '중3-인수분해-01',
      ),
    ],
    'h1-fn': [
      ElemPrereqConcept(
        id: 'function',
        title: '함수와 일차함수',
        desc: '함수의 뜻을 다시 떠올려요.',
        unitId: 'm2-linfn',
        treeId: '중2-일차함수-01',
      ),
      ElemPrereqConcept(
        id: 'set',
        title: '집합의 뜻과 표현',
        desc: '정의역, 공역, 치역은 모두 집합이에요.',
        unitId: 'h1-set',
        treeId: '고1-집합-01',
      ),
      ElemPrereqConcept(
        id: 'shift',
        title: '이차함수 그래프의 평행이동',
        desc: '그래프를 옮겨 그리는 방법을 떠올려요.',
        unitId: 'm3-quadfn',
        treeId: '중3-이차함수-02',
      ),
      ElemPrereqConcept(
        id: 'inverse-prop',
        title: '반비례와 그 그래프',
        desc: '유리함수의 기본 모양은 반비례 그래프예요.',
        unitId: 'm1-coord',
        treeId: '중1-좌표-03',
      ),
      ElemPrereqConcept(
        id: 'radical-calc',
        title: '근호를 포함한 식의 계산',
        desc: '무리식을 다룰 때 꼭 필요해요.',
        unitId: 'm3-radical',
        treeId: '중3-근호계산-04',
      ),
    ],
    'h2-explog': [
      ElemPrereqConcept(
        id: 'exp-law',
        title: '지수법칙',
        desc: '지수의 확장은 지수법칙에서 시작해요.',
        unitId: 'm2-expr',
        treeId: '중2-식-01',
      ),
      ElemPrereqConcept(
        id: 'root-prop',
        title: '제곱근의 성질',
        desc: '거듭제곱근은 제곱근을 넓힌 개념이에요.',
        unitId: 'm3-root',
        treeId: '중3-제곱근-02',
      ),
      ElemPrereqConcept(id: 'inverse', title: '역함수', desc: '로그함수는 지수함수의 역함수예요.', unitId: 'h1-fn', treeId: '고1-함수-03'),
      ElemPrereqConcept(
        id: 'shift',
        title: '그래프의 평행이동',
        desc: '지수함수와 로그함수의 그래프를 옮겨 그릴 때 써요.',
        unitId: 'm3-quadfn',
        treeId: '중3-이차함수-02',
      ),
      ElemPrereqConcept(
        id: 'ineq',
        title: '일차부등식의 풀이',
        desc: '부등식을 풀고 해를 범위로 나타낼 수 있어야 해요.',
        unitId: 'm2-ineq',
        treeId: '중2-부등식-02',
      ),
    ],
    'h2-limit': [
      ElemPrereqConcept(
        id: 'fn-graph',
        title: '함수의 뜻과 그래프',
        desc: '그래프에서 x가 다가갈 때 y의 값을 읽어요.',
        unitId: 'h1-fn',
        treeId: '고1-함수-01',
      ),
      ElemPrereqConcept(
        id: 'factor',
        title: '인수분해 공식',
        desc: '분모와 분자가 모두 0이 되는 꼴은 인수분해해서 약분해요.',
        unitId: 'm3-factor',
        treeId: '중3-인수분해-03',
      ),
      ElemPrereqConcept(
        id: 'rationalize',
        title: '분모의 유리화',
        desc: '근호가 있는 극한은 유리화로 풀어요.',
        unitId: 'm3-radical',
        treeId: '중3-근호계산-02',
      ),
      ElemPrereqConcept(
        id: 'rational-fn',
        title: '유리함수의 그래프',
        desc: '분수 꼴 함수의 그래프 모양을 떠올려요.',
        unitId: 'h1-fn',
        treeId: '고1-함수-08',
      ),
    ],
    'h2-diff': [
      ElemPrereqConcept(
        id: 'limit',
        title: '극한의 성질과 부정형',
        desc: '미분계수는 극한으로 정의돼요.',
        unitId: 'h2-limit',
        treeId: '고2-극한-02',
      ),
      ElemPrereqConcept(
        id: 'continuity',
        title: '함수의 연속',
        desc: '미분할 수 있는 함수는 연속이에요.',
        unitId: 'h2-limit',
        treeId: '고2-극한-04',
      ),
      ElemPrereqConcept(
        id: 'line-eq',
        title: '직선의 방정식',
        desc: '접선의 방정식은 기울기와 한 점으로 세워요.',
        unitId: 'h1-line',
        treeId: '고1-직선-03',
      ),
      ElemPrereqConcept(
        id: 'expand',
        title: '곱셈 공식',
        desc: '미분하기 전에 식을 전개해 두면 편해요.',
        unitId: 'm3-factor',
        treeId: '중3-인수분해-01',
      ),
    ],
    'h2-integ': [
      ElemPrereqConcept(
        id: 'derivative',
        title: '도함수와 미분법',
        desc: '부정적분은 미분을 거꾸로 하는 거예요.',
        unitId: 'h2-diff',
        treeId: '고2-미분-02',
      ),
      ElemPrereqConcept(
        id: 'extremum',
        title: '증가·감소와 극대·극소',
        desc: '정적분으로 정의된 함수의 극값을 구할 때 써요.',
        unitId: 'h2-diff',
        treeId: '고2-미분-04',
      ),
      ElemPrereqConcept(
        id: 'x-intercept',
        title: '이차함수의 그래프와 x축의 교점',
        desc: '넓이를 구할 때 그래프가 x축과 만나는 점을 먼저 찾아요.',
        unitId: 'm3-quadrel',
        treeId: '중3-이차관계-01',
      ),
      ElemPrereqConcept(
        id: 'velocity',
        title: '도함수의 활용',
        desc: '속도는 위치를 미분한 값이에요.',
        unitId: 'h2-diff',
        treeId: '고2-미분-05',
      ),
    ],
    // 고2 삼각함수
    'h2-trig': [
      ElemPrereqConcept(
        id: 'ratio',
        title: '삼각비의 뜻',
        desc: '사인과 코사인은 삼각비에서 출발해요.',
        unitId: 'm3-trig',
        treeId: '중3-삼각비-01',
      ),
      ElemPrereqConcept(
        id: 'special-angle',
        title: '특수각의 삼각비',
        desc: '30°, 45°, 60°의 삼각비 값을 떠올려요.',
        unitId: 'm3-trig',
        treeId: '중3-삼각비-03',
      ),
      ElemPrereqConcept(
        id: 'inscribed-angle',
        title: '원주각',
        desc: '사인법칙은 원주각의 성질로 설명해요.',
        unitId: 'm3-circle',
        treeId: '중3-원의성질-03',
      ),
      ElemPrereqConcept(
        id: 'function',
        title: '함수의 뜻과 그래프',
        desc: '각마다 값이 하나씩 정해지는 함수예요.',
        unitId: 'h1-fn',
        treeId: '고1-함수-01',
      ),
    ],
    // 고2 수열
    'h2-seq': [
      ElemPrereqConcept(
        id: 'function',
        title: '함수의 뜻과 그래프',
        desc: '수열은 자연수에서 정의된 함수예요.',
        unitId: 'h1-fn',
        treeId: '고1-함수-01',
      ),
      ElemPrereqConcept(
        id: 'linear-graph',
        title: '일차함수의 그래프',
        desc: '등차수열은 일차함수처럼 일정하게 늘어요.',
        unitId: 'm2-linfn',
        treeId: '중2-일차함수-02',
      ),
      ElemPrereqConcept(
        id: 'power-root',
        title: '거듭제곱근과 지수의 확장',
        desc: '등비수열의 일반항은 거듭제곱으로 써요.',
        unitId: 'h2-explog',
        treeId: '고2-지수로-01',
      ),
    ],
    // 절댓값 함수(추가학습)
    'h1-absfn': [
      ElemPrereqConcept(
        id: 'function-graph',
        title: '함수의 뜻과 그래프',
        desc: '꺾인 그래프도 함수의 그래프로 읽어요.',
        unitId: 'h1-fn',
        treeId: '고1-함수-01',
      ),
      ElemPrereqConcept(
        id: 'quadfn-graph',
        title: '이차함수의 그래프',
        desc: 'y = |f(x)|는 포물선을 먼저 그려요.',
        unitId: 'm3-quadfn',
        treeId: '중3-이차함수-03',
      ),
      ElemPrereqConcept(
        id: 'shift',
        title: '이차함수 그래프의 평행이동',
        desc: '꺾이는 점은 평행이동으로 찾아요.',
        unitId: 'm3-quadfn',
        treeId: '중3-이차함수-02',
      ),
    ],
    // 절댓값 함수의 미분과 적분(추가학습)
    'h2-absfn': [
      ElemPrereqConcept(
        id: 'derivative',
        title: '도함수와 미분법',
        desc: '꺾이는 점에서 좌우 미분계수를 비교해요.',
        unitId: 'h2-diff',
        treeId: '고2-미분-02',
      ),
      ElemPrereqConcept(
        id: 'definite',
        title: '정적분의 뜻과 성질',
        desc: '절댓값은 구간을 나눠 정적분해요.',
        unitId: 'h2-integ',
        treeId: '고2-적분-02',
      ),
      ElemPrereqConcept(
        id: 'area',
        title: '정적분과 넓이',
        desc: '넓이는 x축 위아래를 나눠 구해요.',
        unitId: 'h2-integ',
        treeId: '고2-적분-04',
      ),
    ],
  };
}

/// 준비 개념 체크 상태(기기 안 SharedPreferences).
///
/// 키: `elem_prereq_v1:known:<대단원id>:<개념id>` → 「이 개념을 알고 있어요」 체크(bool).
///     `elem_prereq_v1:banner:<대단원id>` → 단원 맵 위 안내 띠를 한 번 보여 주고 닫았는지(bool).
/// 진도 키(`elem_course_v1`) · 최근 위치 키(`elem_ui_v1`)와 접두어가 달라 기존 기록에 영향이 없다.
/// 값이 없거나 형식이 달라도 false로 읽는다(새 사용자 · 기존 사용자 모두 안전).
class ElemPrereqChecklistStore {
  ElemPrereqChecklistStore(this._prefs);

  final SharedPreferences _prefs;

  static const String prefix = 'elem_prereq_v1';

  static String knownKey(String unitId, String conceptId) => '$prefix:known:$unitId:$conceptId';

  static String bannerKey(String unitId) => '$prefix:banner:$unitId';

  static Future<ElemPrereqChecklistStore> open() async =>
      ElemPrereqChecklistStore(await SharedPreferences.getInstance());

  bool _bool(String key) {
    try {
      return _prefs.getBool(key) ?? false;
    } catch (_) {
      return false;
    }
  }

  bool known(String unitId, String conceptId) => _bool(knownKey(unitId, conceptId));

  Future<void> setKnown(String unitId, String conceptId, bool value) async {
    final key = knownKey(unitId, conceptId);
    if (value) {
      await _prefs.setBool(key, true);
    } else {
      await _prefs.remove(key);
    }
  }

  /// 이 대단원에서 체크한 준비 개념 수.
  int knownCount(String unitId) => ElemPrereqChecklist.forUnit(unitId).where((c) => known(unitId, c.id)).length;

  bool allKnown(String unitId) {
    final list = ElemPrereqChecklist.forUnit(unitId);
    return list.isNotEmpty && knownCount(unitId) == list.length;
  }

  bool bannerDone(String unitId) => _bool(bannerKey(unitId));

  Future<void> markBannerDone(String unitId) => _prefs.setBool(bannerKey(unitId), true);
}
