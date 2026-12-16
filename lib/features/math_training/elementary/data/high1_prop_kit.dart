/// 고1 명제 단원 공용 도구: 실수 x의 조건(부등식 · 방정식) 글과 진리집합 포함 판정, 조건 관계 이름, 식 글.
///
/// 표기 규칙(집합 단원 [high1_set_kit]과 같음)
/// - 기호는 실제 유니코드(² ³ √ ≤ ≥ ≠ ⊂ ∪ ∩ ∅ → ⇒ ⇔ −)를 쓰고 `^`는 쓰지 않는다.
/// - 분수는 학습소 수식 글의 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다).
/// - 명제 · 조건은 「」로 묶고, 부정은 ~p로 쓴다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체.
library;

import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';

/// 실수 x에 대한 조건 하나: 화면 글 · 진리집합을 풀어 쓴 글 · 판정 함수.
///
/// 경계는 모두 정수(−40 ~ 40)로 만든다. 그래서 [kPropGrid](0.5 간격)로 포함 관계를 정확히 가릴 수 있다.
class PCond {
  const PCond(this.text, this.solved, this.holds, {this.neg = ''});

  /// 조건 글(예: x² − 5x + 6 ≤ 0).
  final String text;

  /// 진리집합을 풀어 쓴 글(예: 2 ≤ x ≤ 3). 이미 풀린 꼴이면 [text]와 같다.
  final String solved;

  /// x가 조건을 만족시키는지.
  final bool Function(double x) holds;

  /// 부정 글(~p). 비어 있으면 아직 정하지 않은 것.
  final String neg;

  bool get isSolved => solved == text;
}

/// 판정 격자: −80 ~ 80, 0.5 간격. 경계가 정수인 조건끼리는 이 격자에서의 포함이 곧 실수 전체에서의 포함이다.
final List<double> kPropGrid = [for (var t = -160; t <= 160; t++) t * 0.5];

/// P ⊂ Q (명제 p → q가 참).
bool implies(PCond p, PCond q) => kPropGrid.every((x) => !p.holds(x) || q.holds(x));

/// p → q의 반례(정수를 먼저, 없으면 0.5 단위 수 중 절댓값이 작은 쪽), 없으면 null.
num? counterOf(PCond p, PCond q) {
  for (var k = 0; k <= 80; k++) {
    for (final x in [k, -k]) {
      if (p.holds(x.toDouble()) && !q.holds(x.toDouble())) return x;
    }
  }
  for (final x in kPropGrid.toList()..sort((a, b) => a.abs().compareTo(b.abs()))) {
    if (p.holds(x) && !q.holds(x)) return x;
  }
  return null;
}

/// 수 글: 정수는 그대로(음수는 −), 0.5 단위는 쌓은 분수 {5/2}.
String numStr(num v) {
  if (v == v.roundToDouble()) return numText(v.round());
  final twice = (v * 2).round();
  return twice < 0 ? '−{${-twice}/2}' : '{$twice/2}';
}

/// 충분 · 필요 관계.
enum PRel {
  suff('충분조건이지만 필요조건이 아니다', '충분조건이지만 필요조건은 아니에요'),
  nec('필요조건이지만 충분조건이 아니다', '필요조건이지만 충분조건은 아니에요'),
  iff('필요충분조건이다', '필요충분조건이에요'),
  none('충분조건도 필요조건도 아니다', '충분조건도 필요조건도 아니에요');

  const PRel(this.ko, this.koYo);

  /// 문제 · 보기 글(~다).
  final String ko;

  /// 풀이 글(해요체).
  final String koYo;
}

PRel relOf(PCond p, PCond q) {
  final pq = implies(p, q), qp = implies(q, p);
  if (pq && qp) return PRel.iff;
  if (pq) return PRel.suff;
  if (qp) return PRel.nec;
  return PRel.none;
}

// ───────────────────────── 식 글 ─────────────────────────

/// x − c 꼴(c = 0이면 x, c < 0이면 x + |c|).
String xMinus(int c, [String v = 'x']) => c == 0 ? v : (c > 0 ? '$v − $c' : '$v + ${-c}');

/// 계수 글: 1x → x, 3x → 3x.
String _coef(int a, String v) => a == 1 ? v : '$a$v';

/// x² − sx + t (계수 1 생략, 0인 항 생략).
String quadText(int s, int t, [String v = 'x']) {
  final b = StringBuffer('$v²');
  if (s != 0) b.write(s > 0 ? ' − ${_coef(s, v)}' : ' + ${_coef(-s, v)}');
  if (t != 0) b.write(t > 0 ? ' + $t' : ' − ${-t}');
  return b.toString();
}

/// 두 근 r1 < r2인 이차식 x² − (r1 + r2)x + r1r2.
String quadOfRoots(int r1, int r2, [String v = 'x']) => quadText(r1 + r2, r1 * r2, v);

/// a ≤ x ≤ b 꼴.
String betweenText(int a, int b, {bool loStrict = false, bool hiStrict = false}) =>
    '${numText(a)} ${loStrict ? '<' : '≤'} x ${hiStrict ? '<' : '≤'} ${numText(b)}';

// ───────────────────────── 조건 만들기 ─────────────────────────

PCond condGe(int k, {bool strict = false}) => PCond(
      'x ${strict ? '>' : '≥'} ${numText(k)}',
      'x ${strict ? '>' : '≥'} ${numText(k)}',
      (x) => strict ? x > k : x >= k,
      neg: 'x ${strict ? '≤' : '<'} ${numText(k)}',
    );

PCond condLe(int k, {bool strict = false}) => PCond(
      'x ${strict ? '<' : '≤'} ${numText(k)}',
      'x ${strict ? '<' : '≤'} ${numText(k)}',
      (x) => strict ? x < k : x <= k,
      neg: 'x ${strict ? '≥' : '>'} ${numText(k)}',
    );

PCond condBetween(int a, int b, {bool loStrict = false, bool hiStrict = false}) {
  final t = betweenText(a, b, loStrict: loStrict, hiStrict: hiStrict);
  return PCond(
    t,
    t,
    (x) => (loStrict ? x > a : x >= a) && (hiStrict ? x < b : x <= b),
    neg: 'x ${loStrict ? '≤' : '<'} ${numText(a)} 또는 x ${hiStrict ? '≥' : '>'} ${numText(b)}',
  );
}

/// |x − c| ≤ d ⇔ c − d ≤ x ≤ c + d.
PCond condAbs(int c, int d, {bool strict = false}) => PCond(
      '|${xMinus(c)}| ${strict ? '<' : '≤'} $d',
      betweenText(c - d, c + d, loStrict: strict, hiStrict: strict),
      (x) => strict ? (x - c).abs() < d : (x - c).abs() <= d,
      neg: '|${xMinus(c)}| ${strict ? '≥' : '>'} $d',
    );

/// x² − (r1 + r2)x + r1r2 ≤ 0 ⇔ r1 ≤ x ≤ r2.
PCond condQuadLe(int r1, int r2, {bool strict = false}) => PCond(
      '${quadOfRoots(r1, r2)} ${strict ? '<' : '≤'} 0',
      betweenText(r1, r2, loStrict: strict, hiStrict: strict),
      (x) => strict ? (x - r1) * (x - r2) < 0 : (x - r1) * (x - r2) <= 0,
      neg: '${quadOfRoots(r1, r2)} ${strict ? '≥' : '>'} 0',
    );

/// x² − (r1 + r2)x + r1r2 > 0 ⇔ x < r1 또는 x > r2.
PCond condQuadGt(int r1, int r2) => PCond(
      '${quadOfRoots(r1, r2)} > 0',
      'x < ${numText(r1)} 또는 x > ${numText(r2)}',
      (x) => (x - r1) * (x - r2) > 0,
      neg: '${quadOfRoots(r1, r2)} ≤ 0',
    );

/// x² − (r1 + r2)x + r1r2 = 0 ⇔ x = r1 또는 x = r2.
PCond condQuadEq(int r1, int r2) => PCond(
      '${quadOfRoots(r1, r2)} = 0',
      r1 == r2 ? 'x = ${numText(r1)}' : 'x = ${numText(r1)} 또는 x = ${numText(r2)}',
      (x) => (x - r1) * (x - r2) == 0,
      neg: '${quadOfRoots(r1, r2)} ≠ 0',
    );

PCond condEq(int a) => PCond('x = ${numText(a)}', 'x = ${numText(a)}', (x) => x == a, neg: 'x ≠ ${numText(a)}');

/// x² = a² ⇔ x = −a 또는 x = a.
PCond condSq(int a) => PCond(
      'x² = ${a * a}',
      'x = ${numText(-a)} 또는 x = $a',
      (x) => x * x == a * a,
      neg: 'x² ≠ ${a * a}',
    );

/// x² ≤ a² ⇔ −a ≤ x ≤ a, x² > a² ⇔ x < −a 또는 x > a.
PCond condSqLe(int a, {bool strict = false}) => PCond(
      'x² ${strict ? '<' : '≤'} ${a * a}',
      betweenText(-a, a, loStrict: strict, hiStrict: strict),
      (x) => strict ? x * x < a * a : x * x <= a * a,
      neg: 'x² ${strict ? '≥' : '>'} ${a * a}',
    );

PCond condSqGt(int a) => PCond(
      'x² > ${a * a}',
      'x < ${numText(-a)} 또는 x > $a',
      (x) => x * x > a * a,
      neg: 'x² ≤ ${a * a}',
    );

/// x = a 또는 x = b.
PCond condOr(int a, int b) {
  final t = 'x = ${numText(a)} 또는 x = ${numText(b)}';
  return PCond(t, t, (x) => x == a || x == b, neg: 'x ≠ ${numText(a)} 그리고 x ≠ ${numText(b)}');
}

/// 조건 p: … 글. 풀어 쓴 꼴이 다르면 「(⇔ …)」를 붙여 풀이에 쓴다.
String solvedNote(PCond c) => c.isSolved ? c.text : '${c.text} ⇔ ${c.solved}';

/// 명제 「p이면 q이다.」 글.
String ifThen(String p, String q) => '$p이면 $q이다.';

/// x의 값 글(x = −3).
String xIs(num v) => 'x = ${numStr(v)}';

/// 쌓은 분수 글 {n/d}.
String frac(Object n, Object d) => '{$n/$d}';

/// 계수 붙인 문자 글: ax(3) → 3x, ax(1) → x, ax(4, 'b') → 4b.
String ax(int a, [String v = 'x']) => a == 1 ? v : '$a$v';

/// 「」로 묶은 글.
String br(String s) => '「$s」';

/// √n 글: 완전제곱수면 정수.
int? isqrt(int n) {
  if (n < 0) return null;
  var k = 0;
  while ((k + 1) * (k + 1) <= n) {
    k++;
  }
  return k * k == n ? k : null;
}

/// 「…」 뒤에 「~예요/이에요」(안쪽 글의 끝소리로 고른다).
/// 「~이라/~라」(수 · 식 · 집합의 읽는 소리 기준).
String ira(Object w) => '$w${h1Batchim(w) ? '이라' : '라'}';

/// 「~을/~를」(수 · 식 · 집합의 읽는 소리 기준).
String eul(Object w) => '$w${h1Batchim(w) ? '을' : '를'}';

/// 「~이/~가」(수 · 식 · 집합의 읽는 소리 기준).
String iga(Object w) => '$w${h1Batchim(w) ? '이' : '가'}';

/// 「~으로/~로」(ㄹ 받침 1 · 7 · 8은 「로」).
String ro(Object w) {
  final t = h1ReadTail('$w');
  final rieul = t.isNotEmpty && '178'.contains(t[t.length - 1]);
  return '$w${h1Batchim(w) && !rieul ? '으로' : '로'}';
}

/// 문자 이름(p, q, r …) 끝소리: l(엘) · m(엠) · n(엔) · r(알)만 받침이 있다.
bool letterBatchim(String n) => n.isNotEmpty && 'lmnrLMNR'.contains(n[n.length - 1]);

/// 문자 이름 뒤 「~이에요/~예요」.
String lyo(String n) => '$n${letterBatchim(n) ? '이에요' : '예요'}';

/// 문자 이름 뒤 「~과/~와」.
String lwa(String n) => '$n${letterBatchim(n) ? '과' : '와'}';

String brYo(String s) => '${br(s)}${h1Batchim(s) ? '이에요' : '예요'}';
