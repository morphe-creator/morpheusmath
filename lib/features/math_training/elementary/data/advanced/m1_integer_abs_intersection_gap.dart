/// D 교재 기반 독립 문항: 중1 정수와 유리수 Lv3.
/// 일품 중등수학 1(상) 2018, PDF 23/인쇄 19쪽 유형만 참고.
/// 경계는 모두 2배한 정수로 보관해 부동소수점 오차를 피한다.
library;

import 'dart:math';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const m1AbsIntersectionEnabled = true;
const m1AbsIntersectionDisabledIds = <String>{};

class M1AbsIntersectionCase {
  const M1AbsIntersectionCase(this.id, this.lo, this.hi, this.li, this.ri,
      this.a, this.b, this.ai, this.bi);
  final String id;
  final int lo, hi, a, b;
  final bool li, ri, ai, bi;
  static bool inRange(int x, int lo, int hi, bool li, bool ri) =>
      (li ? x >= lo : x > lo) && (ri ? x <= hi : x < hi);
  static String text(int x) => qs(qn(x, 2));
  static String op(bool closed) => closed ? '≤' : '<';
  String range(int lo, int hi, bool li, bool ri, String variable) =>
      '${text(lo)} ${op(li)} $variable ${op(ri)} ${text(hi)}';
  List<int> get integers => [
    for (var n = lo ~/ 2 - 1; n <= hi ~/ 2 + 1; n++)
      if (inRange(2*n, lo, hi, li, ri) && inRange(2*n.abs(), a,b,ai,bi)) n
  ];
  String get prompt =>
      '다음 두 조건을 모두 만족하는 정수 n의 개수는? (0개이면 0을 입력.)\n'
      '(가) ${range(lo,hi,li,ri,'n')}\n(나) ${range(a,b,ai,bi,'|n|')}';
  ElemAdvancedItem item() {
    final found = integers;
    return m1Num(prompt, found.length, trig(
        '절댓값 조건을 ${range(-b,-a,bi,ai,'n')} 또는 ${range(a,b,ai,bi,'n')}의 두 범위로 나눈 뒤 처음의 구간과 겹치는 정수를 찾아요. '
        '${found.isEmpty ? '공통인 정수가 없어요.' : '가능한 정수: ${found.map(mn).join(', ')}.'} 따라서 ${found.length}개예요.',
        '절댓값 조건을 음수쪽과 양수쪽으로 나눈 뒤 두 조건을 동시에 만족하는 정수를 세어요.',
        '이전 유형은 한 구간만 세면 되지만 절댓값에 아래쪽 경계도 있으면 두 구간으로 나뉘어요. 등호가 없는 끝점과 0을 확인해요.',
        '범위가 짧으면 처음 범위의 모든 정수를 직접 대입해 검산할 수 있어요.'));
  }
}

const m1AbsIntersectionCases = [
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-01', -7,9,false,true,2,8,true,false),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-02', -10,7,true,false,4,10,false,true),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-03', -9,4,true,true,0,6,false,true),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-04', -6,10,false,false,2,8,true,true),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-05', -11,2,true,false,6,12,true,false),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-06', -6,11,true,true,3,8,false,false),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-07', -13,13,false,false,8,12,true,true),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-08', -2,2,true,true,2,6,false,false),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-09', -16,-4,false,true,4,12,true,false),
  M1AbsIntersectionCase('M1-INT-L3-ABS-INTERSECTION-10', 1,15,false,false,5,14,true,true),
];

List<M1AbsIntersectionCase> get m1AbsIntersectionActiveCases =>
    m1AbsIntersectionEnabled
        ? m1AbsIntersectionCases.where((c) => !m1AbsIntersectionDisabledIds.contains(c.id)).toList()
        : const [];
bool get m1AbsIntersectionActive => m1AbsIntersectionActiveCases.isNotEmpty;

ElemAdvancedItem m1IntegerAbsIntersection(Random r) {
  final cases = m1AbsIntersectionActiveCases;
  return cases[r.nextInt(cases.length)].item();
}

const m1AbsIntersectionGuide = r'''
## 절댓값 범위와 수 범위의 공통 정수
문제: −4 ≤ n < 5, 1 < |n| ≤ 3을 모두 만족하는 정수 n의 개수를 구하시오.
호롱: 이전에는 절댓값이 어떤 수보다 작은 정수를 세었지요? 이번에는 절댓값의 아래쪽 경계까지 있어서 수직선이 어떻게 나뉠까요?
학생: 음수 쪽과 양수 쪽으로 두 구간이 나뉘어요.
호롱: 1 < |n| ≤ 3은 −3 ≤ n < −1 또는 1 < n ≤ 3이에요. 첫 조건은 −4부터 4까지이므로 공통인 정수는 −3, −2, 2, 3이에요.
학생: −1과 1은 등호가 없으니까 빼야 하네요. 답은 4개예요.
왜: 절댓값은 0에서의 거리예요. 아래 경계보다 멀고 위 경계 이내인 정수를 양쪽에서 찾은 후 첫 조건과 겹치는 것만 세어요.
주의: 공통인 정수가 없으면 0개예요. 정수라는 조건이 없다면 구간 안에 있는 수의 개수를 이렇게 세면 안 돼요.
요점: 처음 범위가 짧으면 모든 정수를 대입해도 돼요. 범위가 길면 두 구간으로 나누어 세는 방법이 더 효율적이에요.
''';
