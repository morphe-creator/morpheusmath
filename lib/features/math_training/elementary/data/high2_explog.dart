/// 고2 1학기 「대수」 1단원 「지수함수와 로그함수」 (고2 과정 grade 11, 2022 개정 대수 첫 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-explog.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h2_explog_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위) → 대단원 평가.
///
/// 소단원
/// - 고2-지수로-01 거듭제곱근과 지수의 확장 (n제곱근 중 실수인 것의 개수, 거듭제곱근의 성질, 0 · 음의 정수 · 유리수 · 실수 지수, 지수법칙)
/// - 고2-지수로-02 로그의 뜻과 성질 (밑 조건 · 진수 조건, 합 · 차 · 거듭제곱, 밑의 변환, a^{log_{a} N} = N)
/// - 고2-지수로-03 상용로그 (상용로그표, 정수부분 · 소수부분, 자릿수 · 최고자리의 숫자 · 소수점 아래 첫 자리, 실생활)
/// - 고2-지수로-06 지수함수 ① 기본형 y = aˣ (밑의 조건, a > 1 증가 · 0 < a < 1 감소, 점 (0, 1) · 점근선 y = 0 · 치역, 밑이 역수면 y축 대칭)
/// - 고2-지수로-07 지수함수 ② 평행이동과 대칭이동 (q만 → p만 → 함께, 치역 {y | y > q}, x축 · y축 대칭, 점 하나로 식 정하기)
/// - 고2-지수로-08 로그함수 ① 기본형 y = log_{a} x (지수함수의 역함수, a > 1 · 0 < a < 1, 점 (1, 0) · 점근선 x = 0 · 정의역, 밑이 역수면 x축 대칭)
/// - 고2-지수로-09 로그함수 ② 평행이동 · 점근선 · 정의역 (q만 → p만 → 함께, 진수 조건, 대칭이동, 역함수로 잇기)
/// - 고2-지수로-10 지수 · 로그함수의 최대 · 최소와 대소 비교 (끝점, 2ˣ = t · log_{2} x = t 치환, 밑을 맞춘 대소 비교)
/// - 고2-지수로-05 지수 · 로그 방정식과 부등식 (밑 맞추기, 치환과 범위, 진수 조건, 밑에 따른 부등호 방향, 활용)
///
/// 단계 key 규칙은 고2 극한 · 미분 · 적분 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high2_explog_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 대수 성취기준: [12대수01-01] 거듭제곱과 거듭제곱근, [12대수01-02] 지수의 확장, [12대수01-03] 지수법칙,
/// [12대수01-04] 로그의 뜻과 성질, [12대수01-05] 상용로그, [12대수01-06] 지수함수와 로그함수의 뜻,
/// [12대수01-07] 지수함수와 로그함수의 그래프, [12대수01-08] 지수함수 · 로그함수의 활용.
const List<String> _codes1 = ['12대수01-01', '12대수01-02', '12대수01-03'];
const List<String> _codes2 = ['12대수01-04'];
const List<String> _codes3 = ['12대수01-05'];
const List<String> _codes4 = ['12대수01-06', '12대수01-07'];
const List<String> _codes5 = ['12대수01-08'];
const List<String> _codesAll = [
  '12대수01-01',
  '12대수01-02',
  '12대수01-03',
  '12대수01-04',
  '12대수01-05',
  '12대수01-06',
  '12대수01-07',
  '12대수01-08',
];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 유리수 오답 몇 개(정답과 다른 값).
List<Fr> _frWrong(Fr v) => [-v, v + fi(1), v - fi(1), v * fi(2), fi(1) / (v.isZero ? fi(1) : v), v + Fr(1, 2)];

/// 지수 안 일차식(붙여 쓰기): cl(2, 1) → 2x+1, cl(1, −3) → x−3, cl(−1, 0) → −x.
String cl(int a, int b, [String v = 'x']) {
  final head = a == 0 ? '' : (a == 1 ? v : (a == -1 ? '−$v' : '${numText(a)}$v'));
  if (head.isEmpty) return numText(b);
  if (b == 0) return head;
  return '$head${b > 0 ? '+' : '−'}${b.abs()}';
}

/// 밑 후보: 2, 3, 5와 그 역수(분수 밑).
const List<int> _primes = [2, 3, 5];

/// 실수인 n제곱근의 개수.
int realRootCount(int a, int n) => n.isOdd ? 1 : (a > 0 ? 2 : (a == 0 ? 1 : 0));

String _countWhy(int a, int n) {
  if (n.isOdd) return '${ega('$n')} 홀수라 x${sup(n)} = ${numText(a)}의 실근은 하나뿐이에요';
  if (a > 0) return '${ega('$n')} 짝수이고 ${numText(a)} > 0이라 양수 · 음수 두 개예요';
  if (a == 0) return '0의 n제곱근은 0 하나예요';
  return '${ega('$n')} 짝수이고 ${numText(a)} < 0이라 x${sup(n)} = ${eeul(numText(a))} 만족시키는 실수는 없어요';
}

// ───────────────────────── 01 거듭제곱근과 지수의 확장 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('−8의 세제곱근 중 실수인 것은 −2뿐이다.', true, '(−2)³ = −8이고, 3이 홀수라 실수인 세제곱근은 하나뿐이에요.'),
  ('16의 네제곱근 중 실수인 것은 2뿐이다.', false, '2⁴ = 16이고 (−2)⁴ = 16이에요. 4가 짝수이고 16 > 0이라 실수인 네제곱근은 2와 −2, 두 개예요.'),
  ('−16의 네제곱근 중 실수인 것은 없다.', true, '실수를 네제곱하면 0 이상이라 x⁴ = −16을 만족시키는 실수는 없어요.'),
  ('⁴√{16} = ±2이다.', false, 'ⁿ√{a}는 n제곱근 중 「양의 실수」 하나만 나타내요. 그래서 ⁴√{16} = 2예요.'),
  ('√{(−3)²} = −3이다.', false, '√{(−3)²} = √{9} = 3이에요. n이 짝수이면 ⁿ√{aⁿ} = |a|예요.'),
  ('³√{(−2)³} = −2이다.', true, 'n이 홀수이면 ⁿ√{aⁿ} = a예요. (−2)³ = −8이고 ³√{−8} = −2예요.'),
  ('a ≠ 0일 때 a⁰ = 1이다.', true, '지수법칙 aᵐ ÷ aᵐ = a⁰이 1이 되도록 a⁰ = 1로 정했어요.'),
  ('2⁻³ = −8이다.', false, '음의 지수는 역수예요. 2⁻³ = {1/2³} = {1/8}이에요.'),
  ('a > 0일 때 a^{2/3} = ³√{a²}이다.', true, 'a^{m/n} = ⁿ√{aᵐ}이에요. 지수의 분모가 근호의 지수, 분자가 근호 안 거듭제곱이에요.'),
  ('유리수 지수 a^{m/n}은 밑 a가 양수일 때 정의한다.', true, '밑이 음수이면 (−8)^{1/3}과 (−8)^{2/6}처럼 같은 지수인데 값이 달라지는 문제가 생겨요. 그래서 밑을 양수로 정해요.'),
  ('a > 0일 때 a² × a³ = a⁶이다.', false, '곱하면 지수끼리 더해요. a² × a³ = a⁵이에요.'),
  ('a > 0일 때 (a²)³ = a⁶이다.', true, '거듭제곱의 거듭제곱은 지수끼리 곱해요. 2 × 3 = 6이에요.'),
  ('n이 홀수이면 모든 실수 a의 n제곱근 중 실수인 것은 오직 하나이다.', true, 'y = xⁿ(n은 홀수)의 그래프는 직선 y = a와 늘 한 점에서 만나요.'),
  ('n이 짝수이고 a > 0이면 a의 n제곱근 중 실수인 것은 2개이다.', true, 'xⁿ = a의 실근은 ⁿ√{a}와 −ⁿ√{a}, 두 개예요.'),
  ('³√{2} × ³√{4} = 2이다.', true, '³√{2} × ³√{4} = ³√{8} = 2예요. 지수가 같은 근호끼리는 안쪽끼리 곱해요.'),
  ('√{2} × ³√{2} = ⁵√{4}이다.', false, '2^{1/2} × 2^{1/3} = 2^{5/6} = ⁶√{32}예요. 근호의 지수끼리 더하면 안 돼요.'),
  ('a > 0일 때 ⁶√{a³} = √{a}이다.', true, '⁶√{a³} = a^{3/6} = a^{1/2} = √{a}예요.'),
  ('a > 0일 때 (a^{1/2})⁴ = a²이다.', true, '{1/2} × 4 = 2라서 a²이에요.'),
  ('지수가 √2와 같은 무리수인 거듭제곱은 정의할 수 없다.', false, '지수를 1.4, 1.41, 1.414, …처럼 √2에 가까운 유리수로 바꾸면 2의 거듭제곱 값이 한 값으로 다가가요. 그 값을 2의 √2제곱으로 정해요.'),
  ('a > 0, b > 0일 때 (ab)^{1/3} = a^{1/3}b^{1/3}이다.', true, '밑이 양수이면 유리수 지수에서도 지수법칙이 그대로 성립해요.'),
];

/// 「a의 n제곱근 중 실수인 것의 개수는 k이다.」 또는 「… 실수인 것은 m이다.」
ElemProblem _rootCountOx(Random r) {
  final n = rnd(r, 2, 7);
  if (r.nextBool()) {
    final a = nz(r, -40, 40);
    final c = realRootCount(a, n);
    final truth = r.nextBool();
    final shown = truth ? c : pick(r, [for (var v = 0; v <= 2; v++) if (v != c) v]);
    return h1Ox('${numText(a)}의 ${rootName(n)} 중 실수인 것의 개수는 $shown이다.', truth,
        '${_countWhy(a, n)}. 그래서 개수는 $c개예요.');
  }
  // 값까지 묻기: ±mⁿ
  final m = rnd(r, 2, n <= 3 ? 4 : 3);
  final neg = n.isOdd && r.nextBool();
  final a = neg ? -powInt(m, n) : powInt(m, n);
  final truth = r.nextBool();
  if (n.isOdd) {
    final real = neg ? -m : m;
    final shown = truth ? numText(real) : numText(-real);
    return h1Ox('${numText(a)}의 ${rootName(n)} 중 실수인 것은 $shown뿐이다.', truth,
        '${baseOf(real)}${sup(n)} = ${ego(numText(a))} ${ega('$n')} 홀수라 실수인 것은 ${numText(real)} 하나예요.');
  }
  final text = truth ? '${numText(a)}의 ${rootName(n)} 중 실수인 것은 ${ewa('$m')} −$m이다.' : '${numText(a)}의 ${rootName(n)} 중 실수인 것은 $m뿐이다.';
  return h1Ox(text, truth, '$m${sup(n)} = (−$m)${sup(n)} = ${ego(numText(a))} ${ega('$n')} 짝수라 실수인 것은 ${ewa('$m')} −$m, 두 개예요.');
}

/// ⁿ√ 항 하나: (글, 값). 짝수 n의 ⁿ√{(−m)ⁿ} = m 함정도 섞는다.
(String, int) _radTerm(Random r) {
  final n = rnd(r, 2, 5);
  final m = rnd(r, 1, n <= 3 ? 5 : 3);
  switch (r.nextInt(3)) {
    case 0:
      return (nrt(n, '${powInt(m, n)}'), m);
    case 1:
      if (n.isOdd) return (nrt(n, numText(-powInt(m, n))), -m);
      return (nrt(n, '(−$m)${sup(n)}'), m);
    default:
      if (n.isOdd) return (nrt(n, '(−$m)${sup(n)}'), -m);
      return (nrt(n, '${powInt(m, n)}'), m);
  }
}

/// ⁿ√ 두 · 세 항의 합 · 차.
(String, int, String) _radExpr(Random r) {
  final k = r.nextBool() ? 2 : 3;
  final terms = [for (var i = 0; i < k; i++) _radTerm(r)];
  var text = terms.first.$1, v = terms.first.$2;
  final steps = [numText(terms.first.$2)];
  for (final (t, w) in terms.skip(1)) {
    final plus = r.nextBool();
    text += plus ? ' + $t' : ' − $t';
    v += plus ? w : -w;
    steps.add(plus ? (w < 0 ? '+ (${numText(w)})' : '+ $w') : (w < 0 ? '− (${numText(w)})' : '− $w'));
  }
  return (text, v, steps.join(' '));
}

ElemProblem _radValue(Random r, {required bool choice}) {
  final (text, v, steps) = _radExpr(r);
  final why = '근호마다 값을 먼저 구해요. 짝수 제곱근은 늘 0 이상, 홀수 제곱근은 부호가 그대로예요. $steps = ${eyo(numText(v))}.';
  if (choice) return intChoice(r, '$text의 값은?', v, why, extra: [v.abs() == 0 ? 1 : -v]);
  return signedQ(r, '$text의 값은?', v, why);
}

/// 지수법칙 O/X.
ElemProblem _expLawOx(Random r) {
  final a = pick(r, _primes);
  switch (r.nextInt(3)) {
    case 0:
      final p = Fr(nz(r, -3, 3), rnd(r, 2, 4)), q = Fr(nz(r, -3, 3), rnd(r, 2, 4));
      final good = p + q, bad = p * q;
      if (good == bad) return _expLawOx(r);
      final truth = r.nextBool();
      return h1Ox('${pw(a, p)} × ${pw(a, q)} = ${pw(a, truth ? good : bad)}이다.', truth,
          '밑이 같은 거듭제곱의 곱은 지수끼리 더해요. ${p.text} + ${q.sign < 0 ? '(${q.text})' : q.text} = ${eira(good.text)} ${eyo(pw(a, good))}.');
    case 1:
      final p = Fr(nz(r, -3, 3), rnd(r, 2, 4)), q = nz(r, 2, 4);
      final good = p * fi(q), bad = p + fi(q);
      if (good == bad) return _expLawOx(r);
      final truth = r.nextBool();
      return h1Ox('(${pw(a, p)})${sup(q)} = ${pw(a, truth ? good : bad)}이다.', truth,
          '거듭제곱의 거듭제곱은 지수끼리 곱해요. ${p.text} × $q = ${eira(good.text)} ${eyo(pw(a, good))}.');
    default:
      final k = rnd(r, 2, 4), m = nz(r, -3, 3);
      if (m % k == 0) return _expLawOx(r);
      final e = Fr(m, k);
      final big = powInt(a, k);
      final v = frPow(fi(a), m);
      final truth = r.nextBool();
      final shown = truth ? v : (m > 0 ? Fr(big * m, k) : -v);
      if (!truth && shown == v) return _expLawOx(r);
      return h1Ox('$big^{${expText(e)}} = ${shown.text}이다.', truth,
          '$big = ${eira(pw(a, k))} $big^{${expText(e)}} = (${pw(a, k)})^{${expText(e)}} = ${pw(a, e * fi(k))} = ${eyo(v.text)}.');
  }
}

/// bᵏ 꼴로 쓸 수 있는 수와 지수 (b = 2, 3).
(int, int) _powNum(Random r, int b) {
  final k = rnd(r, 1, b == 2 ? 5 : 4);
  return (powInt(b, k), k);
}

/// 8^{2/3} × 4^{−1/2} 꼴(밑을 하나로 모아 정수 지수가 되게).
(String, Fr, String) _expProduct(Random r) {
  while (true) {
    final b = r.nextBool() ? 2 : 3;
    final cnt = r.nextBool() ? 2 : 3;
    final parts = <String>[], steps = <String>[];
    var total = fi(0);
    // 지수가 모두 1이면 「3 × 27」처럼 지수 계산이 없는 문항이 되므로 하나 이상은 1이 아닌 지수를 쓴다.
    var plain = true;
    for (var i = 0; i < cnt; i++) {
      final (num, k) = _powNum(r, b);
      final ds = [for (var d = 1; d <= k; d++) if (k % d == 0) d];
      final d = pick(r, ds);
      final e = Fr(nz(r, -3, 3), d);
      final contrib = e * fi(k);
      if (!(e.isInt && e.n == 1)) plain = false;
      final op = i == 0 ? '' : (r.nextBool() ? ' × ' : ' ÷ ');
      final signed = op == ' ÷ ' ? -contrib : contrib;
      total = total + signed;
      parts.add('$op${e.isInt ? pw(num, e.n) : '$num^{${expText(e)}}'}');
      steps.add('${i == 0 ? '' : (op == ' ÷ ' ? ' − ' : ' + ')}${contrib.sign < 0 && i > 0 ? '(${contrib.text})' : contrib.text}');
    }
    if (plain || !total.isInt || total.n.abs() > (b == 2 ? 6 : 4) || total.isZero) continue;
    final v = frPow(fi(b), total.n);
    final text = parts.join();
    final why = '모두 밑 $b의 거듭제곱으로 바꿔 지수만 계산해요. 지수는 ${steps.join()} = ${eira(numText(total.n))} ${pw(b, total.n)} = ${eyo(v.text)}.';
    return (text, v, why);
  }
}

ElemProblem _expValue(Random r, {required bool choice}) {
  final (text, v, why) = _expProduct(r);
  final wrongs = [v * fi(2), fi(1) / v, -v, v + fi(1), v * Fr(1, 2)];
  if (choice) return frChoice(r, '$text의 값은?', v, wrongs, why);
  return frOrSigned(r, '$text의 값은?', v, wrongs, why);
}

/// a > 0일 때 근호 몇 개를 a^{k}로: k(분수).
ElemProblem _radToExp(Random r) {
  while (true) {
    final cnt = r.nextBool() ? 2 : 3;
    var k = fi(0);
    final parts = <String>[], steps = <String>[];
    while (parts.length < cnt) {
      final i = parts.length;
      final n = rnd(r, 2, 6), m = rnd(r, 1, 5);
      if (m % n == 0) continue;
      final e = Fr(m, n);
      final op = i == 0 ? '' : (r.nextBool() ? ' × ' : ' ÷ ');
      k = op == ' ÷ ' ? k - e : k + e;
      parts.add('$op${nrt(n, m == 1 ? 'a' : 'a${sup(m)}')}');
      steps.add('${op == ' ÷ ' ? ' − ' : (i == 0 ? '' : ' + ')}${e.text}');
    }
    if (parts.length < 2 || k.isInt || k.isZero) continue;
    return frOrSigned(r, 'a > 0일 때, ${parts.join()} = a^{k}를 만족시키는 유리수 k의 값은?', k, _frWrong(k),
        'ⁿ√{aᵐ} = a^{m/n}으로 바꾸면 곱은 지수의 합, 나눗셈은 지수의 차예요. k = ${steps.join()} = ${eyo(k.text)}.');
  }
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _rootCountOx(r),
      2 => _expLawOx(r),
      3 => _radValue(r, choice: true),
      _ => _expValue(r, choice: true),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n1 = rnd(r, 2, 7), n2 = rnd(r, 2, 7);
      final a = nz(r, -30, 30), b = nz(r, -30, 30);
      if (n1 == n2 && a == b) return _t1Calc(r, i);
      final p = realRootCount(a, n1), q = realRootCount(b, n2);
      return numQ('${numText(a)}의 ${rootName(n1)} 중 실수인 것의 개수를 p, ${numText(b)}의 ${rootName(n2)} 중 실수인 것의 개수를 q라 할 때, p + q의 값은?', p + q,
          '${_countWhy(a, n1)}. 그래서 p = ${eyo('$p')}. ${_countWhy(b, n2)}. 그래서 q = ${eira('$q')} p + q = ${eyo('${p + q}')}');
    case 1:
      final b = pick<int>(r, const [2, 3, 5]);
      final n = rnd(r, 3, 5), m = rnd(r, 1, b == 2 ? 3 : 2);
      final k1 = rnd(r, 1, n * m - 1), k2 = n * m - k1;
      if (r.nextBool()) {
        return numQ('${nrt(n, pw(b, k1))} × ${nrt(n, pw(b, k2))}의 값은?', powInt(b, m),
            '지수가 같은 근호는 안쪽끼리 곱해요. ${nrt(n, '${pw(b, k1)} × ${pw(b, k2)}')} = ${nrt(n, pw(b, n * m))} = ${eyo('${powInt(b, m)}')}');
      }
      final kk = n * m + k2;
      return numQ('${nrt(n, pw(b, kk))} ÷ ${nrt(n, pw(b, k2))}의 값은?', powInt(b, m),
          '지수가 같은 근호는 안쪽끼리 나눠요. ${nrt(n, pw(b, n * m))} = ${eyo('${powInt(b, m)}')}');
    case 2:
      return _expValue(r, choice: false);
    default:
      return _radToExp(r);
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      switch (r.nextInt(3)) {
        case 0:
          final k = rnd(r, 2, 12);
          final v = Fr(k) - fi(1) + Fr(1, k);
          return frOrSigned(r, '양수 a와 실수 x에 대하여 a^{2x} = $k일 때, {a^{3x} + a^{−3x}/a^{x} + a^{−x}}의 값은?', v, _frWrong(v),
              'a^{x} = t로 놓으면 t³ + t⁻³ = (t + t⁻¹)(t² − 1 + t⁻²)이에요. 그래서 값은 t² − 1 + t⁻² = a^{2x} − 1 + a^{−2x} = $k − 1 + {1/$k} = ${eyo(v.text)}');
        case 1:
          final k = rnd(r, 3, 9);
          return numQ('양수 a와 실수 x에 대하여 a^{x} + a^{−x} = $k일 때, a^{2x} + a^{−2x}의 값은?', k * k - 2,
              '양변을 제곱하면 a^{2x} + 2 + a^{−2x} = ${eira('${k * k}')} a^{2x} + a^{−2x} = ${k * k} − 2 = ${eyo('${k * k - 2}')}');
        default:
          final k = rnd(r, 3, 9);
          return numQ('양수 x에 대하여 x^{1/2} + x^{−1/2} = $k일 때, x + x⁻¹의 값은?', k * k - 2,
              '양변을 제곱하면 x + 2 + x⁻¹ = ${eira('${k * k}')} x + x⁻¹ = ${k * k} − 2 = ${eyo('${k * k - 2}')}');
      }
    case 1:
      final (p, q) = twoDistinct(r, 2, 9);
      final lo = min(p, q), hi = max(p, q);
      final nMax = hi + rnd(r, 1, 3);
      var s = 0;
      final parts = <String>[];
      for (var n = 2; n <= nMax; n++) {
        final v = (n - lo) * (n - hi);
        final c = realRootCount(v, n);
        s += c;
        parts.add('f($n) = $c');
      }
      return numQ('2 이상의 자연수 n에 대하여 ${poly([1, -(lo + hi), lo * hi], 'n')}의 n제곱근 중 실수인 것의 개수를 f(n)이라 할 때, f(2) + f(3) + … + f($nMax)의 값은?', s,
          '${poly([1, -(lo + hi), lo * hi], 'n')} = (n − $lo)(n − $hi)의 부호와 n의 홀짝을 함께 봐요. n이 홀수이면 늘 1개, n이 짝수이면 양수일 때 2개 · 0일 때 1개 · 음수일 때 0개예요. '
          '${eira(parts.join(', '))} 합은 ${eyo('$s')}');
    case 2:
      final pr = pick(r, const [(2, 3), (2, 5), (3, 2), (3, 5), (5, 2), (2, 7), (3, 7)]);
      final m = rnd(r, 2, 4), n = pick(r, [for (var v = 2; v <= 4; v++) if (v != m) v]);
      final l = lcm(m, n);
      final v = powInt(pr.$1, l ~/ m) * powInt(pr.$2, l ~/ n);
      return numQ('양수 a, b에 대하여 a${sup(m)} = ${pr.$1}, b${sup(n)} = ${pr.$2}일 때, (ab)${sup(l)}의 값은?', v,
          '(ab)${sup(l)} = a${sup(l)}b${sup(l)} = (a${sup(m)})${sup(l ~/ m)}(b${sup(n)})${sup(l ~/ n)} = ${pw(pr.$1, l ~/ m)} × ${pw(pr.$2, l ~/ n)} = ${eyo('$v')}');
    default:
      final b = pick<int>(r, const [2, 3, 5]);
      final e = pick<int>(r, const [6, 8, 12, 16, 18, 20, 24, 30, 36]);
      final ds = [for (var d = 2; d <= e; d++) if (e % d == 0) d];
      return numQ('ⁿ√{${pw(b, e)}}의 값이 자연수가 되도록 하는 2 이상의 자연수 n의 개수는?', ds.length,
          'ⁿ√{${pw(b, e)}} = ${pw(b, '$e/n')}이 자연수이려면 {$e/n}이 자연수, 곧 n이 $e의 약수여야 해요. 2 이상인 약수는 ${eira(ds.join(', '))} ${ds.length}개예요.');
  }
}

final ElemTree _h2ExpLog1 = manuscriptTree(
  id: '고2-지수로-01',
  title: '거듭제곱근과 지수의 확장',
  codes: _codes1,
  summary: 'xⁿ = a를 만족시키는 x가 a의 n제곱근이에요. 실수인 것의 개수는 n의 홀짝과 a의 부호로 정해져요. '
      '지수법칙이 그대로 성립하도록 0 · 음의 정수 · 유리수 · 실수 지수까지 넓혀요(유리수 지수는 밑이 양수일 때).',
  legacy: const ['H-FN-31', 'H-FN-32', 'H-FN-33'],
  stages: [
    stage('고2-지수로-01', 'check', _check, '개념 이해', 25, 'H2-EL-01-K', _t1Check),
    stage('고2-지수로-01', 'compute', _c, '실수인 n제곱근의 개수 · 거듭제곱근 계산 · 지수법칙', 45, 'H2-EL-01-C', _t1Calc),
    stage('고2-지수로-01', 'compute2', _c, '곱셈 공식과 지수 · n제곱근의 개수 함수 · 근호가 자연수가 될 조건', 60, 'H2-EL-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 로그의 뜻과 성질 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('a > 0, a ≠ 1, N > 0일 때 aˣ = N이면 x = log_{a} N이다.', true, '로그는 「a를 몇 제곱하면 N이 되는가」의 답이에요. aˣ = N과 x = log_{a} N은 같은 뜻이에요.'),
  ('log_{1} 5처럼 밑이 1인 로그도 정의된다.', false, '1은 몇 제곱해도 1이라 5가 될 수 없어요. 그래서 밑은 a > 0, a ≠ 1이어야 해요.'),
  ('log_{2}(−4)는 정의되지 않는다.', true, '2를 몇 제곱해도 양수라 −4가 될 수 없어요. 진수는 늘 양수여야 해요(진수 조건).'),
  ('log_{a} 1 = 0이다. (단, a > 0, a ≠ 1)', true, 'a⁰ = 1이라 log_{a} 1 = 0이에요.'),
  ('log_{a} a = 1이다. (단, a > 0, a ≠ 1)', true, 'a¹ = a라 log_{a} a = 1이에요.'),
  ('log_{a}(M + N) = log_{a} M + log_{a} N이다.', false, '합으로 나뉘는 것은 곱의 로그예요. log_{a} MN = log_{a} M + log_{a} N이에요.'),
  ('log_{a} MN = log_{a} M + log_{a} N이다. (단, a > 0, a ≠ 1, M > 0, N > 0)', true, '지수법칙 aᵖ × a^{q} = a^{p+q}을 로그로 옮긴 성질이에요.'),
  ('log_{a} {M/N} = {log_{a} M/log_{a} N}이다.', false, '몫의 로그는 로그의 차예요. log_{a} {M/N} = log_{a} M − log_{a} N이에요.'),
  ('log_{a} Mᵏ = k log_{a} M이다. (단, a > 0, a ≠ 1, M > 0)', true, '거듭제곱의 지수는 로그 앞으로 내려와요.'),
  ('(log_{2} 8)² = log_{2} 64이다.', false, '(log_{2} 8)² = 3² = 9이고 log_{2} 64 = 6이에요. 지수를 앞으로 내리는 것은 진수의 지수일 때뿐이에요.'),
  ('log_{a} b = {log_{c} b/log_{c} a}이다. (단, a, b, c는 1이 아닌 양수이다.)', true, '밑의 변환 공식이에요. 밑을 원하는 수 c로 바꿀 수 있어요.'),
  ('log_{2} 3 × log_{3} 2 = 1이다.', true, '밑의 변환으로 {log 3/log 2} × {log 2/log 3} = 1이에요. log_{a} b = {1/log_{b} a}예요.'),
  ('log_{2} 3 + log_{3} 2 = 1이다.', false, '곱이 1이에요. 합은 서로 역수인 두 양수의 합이라 2보다 커요.'),
  ('a^{log_{a} N} = N이다. (단, a > 0, a ≠ 1, N > 0)', true, 'log_{a} N은 「a를 그만큼 제곱하면 N」이 되는 수라 a^{log_{a} N} = N이에요.'),
  ('log_{4} 8 = 2log_{2} 8이다.', false, 'log_{4} 8 = log_{2²} 2³ = {3/2}이에요. 밑의 지수는 분모로 가요.'),
  ('log_{aᵐ} bⁿ = {n/m}log_{a} b이다. (단, a > 0, a ≠ 1, b > 0, m ≠ 0)', true, '진수의 지수 n은 앞으로, 밑의 지수 m은 분모로 가요.'),
  ('로그의 밑은 음수가 될 수 있다.', false, '밑은 1이 아닌 양수여야 해요. 그래야 aˣ가 모든 실수 x에서 정의되고 하나의 값이 정해져요.'),
  ('log_{3} 9 = 2이다.', true, '3² = 9라서 log_{3} 9 = 2예요.'),
  ('log_{2} {1/8} = 3이다.', false, '2⁻³ = {1/8}이라 log_{2} {1/8} = −3이에요.'),
  ('2log_{3} 6 − log_{3} 4 = 2이다.', true, '2log_{3} 6 − log_{3} 4 = log_{3} {36/4} = log_{3} 9 = 2예요.'),
];

/// 밑 · 진수 지수꼴: 밑 pⁱ, 진수 pʲ → log 값 j/i.
(String, String, Fr, String) _logPair(Random r) {
  final p = pick<int>(r, const [2, 3, 5]);
  final i = pick(r, p == 2 ? const [1, 2, 3, -1, -2] : const [1, 2, -1]);
  final jPool = [for (var v = -4; v <= (p == 5 ? 3 : 6); v++) if (v != 0) v];
  final j = pick(r, jPool);
  final baseF = frPow(fi(p), i);
  final useRoot = r.nextInt(4) == 0;
  final Fr val;
  final String arg;
  final String argWhy;
  if (useRoot) {
    final n = pick<int>(r, const [2, 3]);
    final m = pick(r, [for (var v = 1; v <= 4; v++) if (v % n != 0) v]);
    arg = nrt(n, pw(p, m));
    val = Fr(m, n) / fi(i);
    argWhy = eyo(pw(p, Fr(m, n)));
  } else {
    arg = frPow(fi(p), j).text;
    val = Fr(j, i);
    argWhy = eyo(pw(p, j));
  }
  final why = '밑은 ${baseF.text} = ${pw(p, i)}, 진수는 $arg = $argWhy. 그래서 값은 ${eyo(val.text)}.';
  return (logBase(baseF), arg, val, why);
}

ElemProblem _logValOx(Random r) {
  final (b, arg, v, why) = _logPair(r);
  final truth = r.nextBool();
  final wrong = pick(r, [if (!v.isZero) fi(1) / v, -v, v + fi(1)]);
  if (!truth && wrong == v) return _logValOx(r);
  return h1Ox('${lg(b, arg)} = ${(truth ? v : wrong).text}이다.', truth, why);
}

ElemProblem _logValQ(Random r, {required bool choice}) {
  final (b, arg, v, why) = _logPair(r);
  final wrongs = [if (!v.isZero) fi(1) / v, -v, v + fi(1), v * fi(2), v - fi(1)];
  if (choice) return frChoice(r, '${lg(b, arg)}의 값은?', v, wrongs, why);
  return frOrSigned(r, '${lg(b, arg)}의 값은?', v, wrongs, why);
}

/// 로그의 성질(합 · 차 · 실수배)로 정수 값 만들기.
(String, int, String) _logProp(Random r) {
  while (true) {
    final b = pick<int>(r, const [2, 3, 5, 6, 10, 12]);
    final k = rnd(r, 1, 3);
    final target = powInt(b, k);
    if (target > 2000) continue;
    switch (r.nextInt(3)) {
      case 0:
        // log_b M + log_b N = k, M × N = b^k
        final ds = [for (var d = 2; d * d <= target; d++) if (target % d == 0 && d != target ~/ d) d];
        if (ds.isEmpty) continue;
        final m = pick(r, ds), n = target ~/ m;
        // M이 제곱수면 2log_b √M 꼴로.
        final sq = [for (var s = 2; s * s <= m; s++) if (s * s == m) s];
        final left = sq.isNotEmpty && r.nextBool() ? cLg(2, b, '${sq.first}') : lg(b, '$m');
        return ('$left + ${lg(b, '$n')}', k, '로그의 합은 진수의 곱이에요. ${lg(b, '$m × $n')} = ${lg(b, '$target')} = ${eyo('$k')}');
      case 1:
        // log_b (M·b^k) − log_b M = k
        final m = rnd(r, 2, 9);
        if (m % b == 0 || m == b) continue;
        final big = m * target;
        if (big > 3000) continue;
        return ('${lg(b, '$big')} − ${lg(b, '$m')}', k, '로그의 차는 진수의 몫이에요. ${lg(b, '{$big/$m}')} = ${lg(b, '$target')} = ${eyo('$k')}');
      default:
        // c·log_b m − log_b n = k (m^c / n = b^k)
        final m = rnd(r, 2, 9), c = rnd(r, 2, 3);
        final mc = powInt(m, c);
        if (mc % target != 0 || mc == target) continue;
        final n = mc ~/ target;
        if (n < 2) continue;
        return ('${cLg(c, b, '$m')} − ${lg(b, '$n')}', k, '실수배는 진수의 지수로 올려요. ${lg(b, pw(m, c))} − ${lg(b, '$n')} = ${lg(b, '{$mc/$n}')} = ${lg(b, '$target')} = ${eyo('$k')}');
    }
  }
}

/// 밑의 변환: (log_{a} bᵐ)(log_{b} aⁿ) = mn, log_{aᵖ} b^{q} × log_{b} a = q/p.
(String, Fr, String) _changeBase(Random r) {
  final (a, b) = twoOf(r, const [2, 3, 5, 7]);
  if (r.nextBool()) {
    final m = rnd(r, 1, 4), n = rnd(r, 1, 4);
    final text = '${lg(a, '${powInt(b, m)}')} × ${lg(b, '${powInt(a, n)}')}';
    return (
      text,
      Fr(m * n),
      '${powInt(b, m)} = ${pw(b, m)}, ${powInt(a, n)} = ${eira(pw(a, n))} 지수를 앞으로 내리면 ${m * n} × log_{$a} $b × log_{$b} ${eyo('$a')}. '
          'log_{$a} $b × log_{$b} $a = 1이라 값은 ${eyo('${m * n}')}'
    );
  }
  final p = rnd(r, 2, 3), q = rnd(r, 1, 4);
  final v = Fr(q, p);
  final text = '${lg(powInt(a, p), '${powInt(b, q)}')} × ${lg(b, '$a')}';
  return (
    text,
    v,
    '${lg(powInt(a, p), '${powInt(b, q)}')} = ${lg(pw(a, p), pw(b, q))} = ${v.text} × ${eyo('log_{$a} $b')}. 진수의 지수는 앞으로, 밑의 지수는 분모로 가요. '
        'log_{$a} $b × log_{$b} $a = 1이라 값은 ${eyo(v.text)}'
  );
}

/// a^{c log_a N + d} 꼴(밑은 a, a², 1/a).
(String, Fr, String) _expLog(Random r) {
  final a = pick<int>(r, const [2, 3, 5]);
  final n = pick(r, [for (final v in const [2, 3, 5, 7]) if (v != a) v]);
  final i = pick<int>(r, const [1, 2, -1]);
  final c = pick<int>(r, const [1, 2]);
  final d = rnd(r, -1, 2);
  final big = frPow(fi(a), i);
  final ic = i * c, id = i * d;
  final nPart = frPow(fi(n), ic), aPart = frPow(fi(a), id);
  final v = nPart * aPart;
  String coef(int k) => k == 1 ? '' : (k == -1 ? '−' : numText(k));
  final expo = '${coef(c)}log_{$a} $n${d == 0 ? '' : (d > 0 ? '+$d' : '−${-d}')}';
  final text = '${baseOf(big)}^{$expo}';
  final conv = i == 1 ? '' : '${big.text} = ${eira(pw(a, i))} 지수 전체에 ${eeul(numText(i))} 곱해 밑을 ${ero('$a')} 맞춰요. ';
  final split = '${pw(a, '${coef(ic)}log_{$a} $n')}${id == 0 ? '' : ' × ${pw(a, id)}'}';
  final why = '$conv지수의 합은 거듭제곱의 곱으로 나눠요: $split. '
      'a^{log_{a} N} = N이라 ${pw(a, '${coef(ic)}log_{$a} $n')} = ${pw(n, ic)} = ${eyo(nPart.text)}. 값은 ${eyo(v.text)}';
  return (text, v, why);
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _logValOx(r),
      2 => _logPropOx(r),
      3 => _logValQ(r, choice: true),
      _ => _logPropChoice(r),
    };

ElemProblem _logPropOx(Random r) {
  final (text, k, why) = _logProp(r);
  final truth = r.nextBool();
  final shown = truth ? k : k + pick<int>(r, const [1, -1, 2]);
  return h1Ox('$text = ${numText(shown)}이다.', truth, '$why.');
}

ElemProblem _logPropChoice(Random r) {
  if (r.nextBool()) {
    final (text, k, why) = _logProp(r);
    return intChoice(r, '$text의 값은?', k, '$why.');
  }
  final (text, v, why) = _changeBase(r);
  return frChoice(r, '$text의 값은?', v, [v * fi(2), fi(1) / v, v + fi(1), -v], '$why.');
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      return _logValQ(r, choice: false);
    case 1:
      final (text, k, why) = _logProp(r);
      return numQ('$text의 값은?', k, '$why.');
    case 2:
      final (text, v, why) = _changeBase(r);
      return frOrSigned(r, '$text의 값은?', v, [v * fi(2), fi(1) / v, v + fi(1)], '$why.');
    default:
      final (text, v, why) = _expLog(r);
      return frOrSigned(r, '$text의 값은?', v, _frWrong(v), '$why.');
  }
}

/// 2^{i}3^{j}5^{l}의 상용로그를 a = log 2, b = log 3으로: (a의 계수, b의 계수, 상수).
(int, int, int) _abForm(int i, int j, int l) => (i - l, j, l);

String _abText((int, int, int) f) {
  final (ca, cb, c0) = f;
  final parts = <String>[];
  void add(int c, String v) {
    if (c == 0) return;
    final body = v.isEmpty ? '${c.abs()}' : (c.abs() == 1 ? v : '${c.abs()}$v');
    if (parts.isEmpty) {
      parts.add(c < 0 ? '−$body' : body);
    } else {
      parts.add(c < 0 ? '− $body' : '+ $body');
    }
  }

  add(ca, 'a');
  add(cb, 'b');
  add(c0, '');
  return parts.isEmpty ? '0' : parts.join(' ');
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // log_{x−p}(진수)가 정의되는 정수 x의 개수.
      final p = rnd(r, -3, 3);
      if (r.nextBool()) {
        final q = p + rnd(r, 3, 9);
        final xs = [for (var x = p + 1; x < q; x++) if (x - p != 1) x];
        return numQ('${ega(lg(cl(1, -p), '(${q >= 0 ? '$q − x' : '−${-q} − x'})'))} 정의되도록 하는 정수 x의 개수는?', xs.length,
            '밑 조건: ${xm(p)} > 0, ${xm(p)} ≠ 1이라 x > ${numText(p)}, x ≠ ${numText(p + 1)}. 진수 조건: ${q >= 0 ? '$q − x' : '−${-q} − x'} > 0이라 x < ${numText(q)}. '
            '정수 x는 ${ero(xs.map(numText).join(', '))} ${xs.length}개예요.');
      }
      final (u, v) = twoDistinct(r, p - 1, p + 8);
      final lo = min(u, v), hi = max(u, v);
      if (hi - lo < 3) return _t2Deep(r, i);
      final xs = [for (var x = max(lo, p) + 1; x < hi; x++) if (x - p != 1 && x > p) x];
      if (xs.isEmpty) return _t2Deep(r, i);
      return numQ('${ega(lg(cl(1, -p), '(${poly([-1, lo + hi, -lo * hi])})'))} 정의되도록 하는 정수 x의 개수는?', xs.length,
          '밑 조건: x > ${numText(p)}, x ≠ ${numText(p + 1)}. 진수 조건: ${poly([-1, lo + hi, -lo * hi])} > 0, 곧 (x − ${numText(lo)})(x − ${numText(hi)}) < 0이라 ${numText(lo)} < x < ${numText(hi)}. '
          '둘을 함께 만족시키는 정수 x는 ${ero(xs.map(numText).join(', '))} ${xs.length}개예요.'.replaceAll('x − −', 'x + '));
    case 1:
      // 모든 실수 x에서 log_{a−p}(x² − 2ax + ka)가 정의될 정수 a의 개수.
      final k = rnd(r, 3, 12);
      final p = rnd(r, 0, 2);
      final as = [for (var a = 1; a < k; a++) if (a - p > 0 && a - p != 1) a];
      if (as.isEmpty) return _t2Deep(r, i);
      final base = p == 0 ? 'a' : 'a − $p';
      return numQ('모든 실수 x에 대하여 ${ega(lg(base, '(x² − 2ax + ${k}a)'))} 정의되도록 하는 정수 a의 개수는?', as.length,
          '밑 조건: $base > 0, $base ≠ 1. 진수 조건: 모든 x에서 x² − 2ax + ${k}a > 0이려면 판별식이 음수여야 해서 {D/4} = a² − ${k}a < 0, 곧 0 < a < ${eyo('$k')}. '
          '두 조건을 함께 만족시키는 정수 a는 ${ero(as.join(', '))} ${as.length}개예요.');
    case 2:
      // log 2 = a, log 3 = b일 때 log_M N
      final cand = <(int, int, int)>[];
      for (var i2 = 0; i2 <= 3; i2++) {
        for (var j3 = 0; j3 <= 2; j3++) {
          for (var l5 = 0; l5 <= 1; l5++) {
            final v = powInt(2, i2) * powInt(3, j3) * powInt(5, l5);
            if (v > 1 && v != 10 && v != 100 && v <= 200) cand.add((i2, j3, l5));
          }
        }
      }
      final nn = pick(r, cand);
      final asBase = r.nextBool();
      final (ni, nj, nl) = nn;
      final nVal = powInt(2, ni) * powInt(3, nj) * powInt(5, nl);
      final fN = _abForm(ni, nj, nl);
      if (!asBase) {
        final ans = _abText(fN);
        final w = <String>{
          _abText((fN.$2, fN.$1, fN.$3)),
          _abText((fN.$1 + 1, fN.$2, fN.$3)),
          _abText((fN.$1, fN.$2 + 1, fN.$3)),
          _abText((fN.$1, fN.$2, fN.$3 + 1)),
          _abText((fN.$1 - 1, fN.$2, fN.$3)),
          _abText((ni + nl, nj, 0)),
        }..remove(ans);
        return h1Choice(r, 'log 2 = a, log 3 = b일 때, ${eeul('log $nVal')} a, b로 나타낸 것은?', ans, w,
            '$nVal = ${eira([if (ni > 0) pw(2, ni), if (nj > 0) pw(3, nj), if (nl > 0) '{10/2}'].join(' × '))} '
            '${nl > 0 ? 'log 5 = log {10/2} = 1 − a로 바꾸면 ' : ''}log $nVal = ${eyo(ans)}.');
      }
      final mm = pick(r, [for (final c in cand) if (c != nn && powInt(2, c.$1) * powInt(3, c.$2) * powInt(5, c.$3) != nVal) c]);
      final (mi, mj, ml) = mm;
      final mVal = powInt(2, mi) * powInt(3, mj) * powInt(5, ml);
      final fM = _abForm(mi, mj, ml);
      // 두 식이 비례하면(예: log_{4} 8 = {3/2}) 문자 없이 수가 되어 버리니 다시 고른다.
      final (a1, b1, c1) = fN;
      final (a2, b2, c2) = fM;
      if (a1 * b2 == a2 * b1 && a1 * c2 == a2 * c1 && b1 * c2 == b2 * c1) return _t2Deep(r, i);
      final ans = '{${_abText(fN)}/${_abText(fM)}}';
      final w = <String>{
        '{${_abText(fM)}/${_abText(fN)}}',
        '{${_abText((fN.$1 + 1, fN.$2, fN.$3))}/${_abText(fM)}}',
        '{${_abText(fN)}/${_abText((fM.$1, fM.$2 + 1, fM.$3))}}',
        '{${_abText((fN.$2, fN.$1, fN.$3))}/${_abText(fM)}}',
        '{${_abText((fN.$1, fN.$2, fN.$3 + 1))}/${_abText((fM.$1, fM.$2, fM.$3 + 1))}}',
      }..remove(ans);
      return h1Choice(r, 'log 2 = a, log 3 = b일 때, ${eeul(lg(mVal, '$nVal'))} a, b로 나타낸 것은?', ans, w,
          '밑을 10으로 바꾸면 ${lg(mVal, '$nVal')} = {log $nVal/log $mVal}이에요. log $nVal = ${_abText(fN)}, log $mVal = ${eira(_abText(fM))} 답은 ${eyo(ans)}.');
    default:
      if (r.nextBool()) {
        final p = rnd(r, 1, 3), q = rnd(r, 1, 3);
        final c = powInt(2, p) * powInt(3, q);
        return numQ('실수 x, y에 대하여 2ˣ = 3ʸ = $c일 때, {$p/x} + {$q/y}의 값은?', 1,
            'x = log_{2} $c, y = log_{3} ${eira('$c')} {1/x} = log_{$c} 2, {1/y} = log_{$c} 3이에요. {$p/x} + {$q/y} = log_{$c} (${pw(2, p)} × ${pw(3, q)}) = log_{$c} $c = 1이에요.');
      }
      final (a, b) = twoOf(r, const [2, 3, 5, 7]);
      final k = rnd(r, 2, 5);
      return numQ('실수 x, y에 대하여 ${pw(a, 'x')} = $b, ${pw(b, 'y')} = ${powInt(a, k)}일 때, xy의 값은?', k,
          'x = ${lg(a, '$b')}, y = ${lg(b, '${powInt(a, k)}')} = ${eira(cLg(k, b, '$a'))} xy = ${k}log_{$a} $b × log_{$b} $a = ${eyo('$k')}.');
  }
}

final ElemTree _h2ExpLog2 = manuscriptTree(
  id: '고2-지수로-02',
  title: '로그의 뜻과 성질',
  codes: _codes2,
  summary: 'aˣ = N일 때 x = log_{a} N이에요(밑 a > 0, a ≠ 1, 진수 N > 0). '
      '곱은 합으로, 몫은 차로, 거듭제곱은 곱으로 바꾸고, 밑이 다르면 밑의 변환 공식으로 맞춰요.',
  legacy: const ['H-FN-37', 'H-FN-38', 'H-FN-39'],
  stages: [
    stage('고2-지수로-02', 'check', _check, '개념 이해', 25, 'H2-EL-02-K', _t2Check),
    stage('고2-지수로-02', 'compute', _c, '로그의 값 · 로그의 성질 · 밑의 변환 · a^{log_{a} N}', 45, 'H2-EL-02-C', _t2Calc),
    stage('고2-지수로-02', 'compute2', _c, '밑 조건 · 진수 조건 · 문자로 나타내기 · 지수와 로그의 연결', 60, 'H2-EL-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 상용로그 ─────────────────────────

/// 주어진 상용로그 값(×10⁴): log 2 = 0.3010, log 3 = 0.4771, log 7 = 0.8451.
const Map<int, int> _lgGiven = {2: 3010, 3: 4771, 7: 8451};

/// 2ⁱ3ʲ5ˡ7ᵐ × 10ᵗ꼴 정수(또는 분수)의 근삿값 log(×10⁴). 5 = 10/2로 계산한다.
int _lg4(int i, int j, int l, int m, [int t = 0]) => i * 3010 + j * 4771 + l * (10000 - 3010) + m * 8451 + t * 10000;

/// 소인수 2 · 3 · 5 · 7 지수.
(int, int, int, int)? _fac(int n) {
  var v = n;
  final e = [0, 0, 0, 0];
  const ps = [2, 3, 5, 7];
  for (var k = 0; k < 4; k++) {
    while (v % ps[k] == 0) {
      v ~/= ps[k];
      e[k]++;
    }
  }
  return v == 1 ? (e[0], e[1], e[2], e[3]) : null;
}

int _lgOf(int n) {
  final f = _fac(n)!;
  return _lg4(f.$1, f.$2, f.$3, f.$4);
}

/// 쓰인 소인수의 값만 「(단, …로 계산한다.)」로.
String _given(Iterable<int> ps) {
  final need = <int>{};
  for (final p in ps) {
    if (p == 5) need.add(2);
    if (_lgGiven.containsKey(p)) need.add(p);
  }
  final list = need.toList()..sort();
  final parts = [for (final p in list) '${lgc('$p')} = ${dec4(_lgGiven[p]!)}'];
  final last = parts.removeLast();
  return '(단, ${[...parts, ero(last)].join(', ')} 계산한다.)';
}

Set<int> _primesOf(int n) => {for (final p in const [2, 3, 5, 7]) if (n % p == 0) p};

/// 정수 부분(내림).
int _fl(int v4) => v4 >= 0 ? v4 ~/ 10000 : -((-v4 + 9999) ~/ 10000);

/// 근삿값과 참값의 내림이 같고, 경계에서 충분히 떨어졌는지.
bool _safe(int approx4, double truth, {int margin = 60}) {
  final f = approx4 - _fl(approx4) * 10000;
  if (f < margin || f > 10000 - margin) return false;
  return _fl(approx4) == truth.floor();
}

double _log10(num x) => log(x) / ln10;

const List<_Fact> _t3Facts = [
  ('밑이 10인 로그를 상용로그라 하고, log_{10} N을 보통 log N으로 쓴다.', true, '상용로그는 밑 10을 생략해 log N으로 써요.'),
  ('log 1000 = 3이다.', true, '1000 = 10³이라 log 1000 = 3이에요.'),
  ('log 0.01 = 2이다.', false, '0.01 = 10⁻²이라 log 0.01 = −2예요.'),
  ('log 2 = 0.3010이면 log 200 = 2.3010이다.', true, 'log 200 = log (2 × 10²) = 2 + log 2 = 2.3010이에요.'),
  ('log 2 = 0.3010이면 log 0.2 = 0.3010 − 1 = −0.6990이다.', true, 'log 0.2 = log (2 × 10⁻¹) = log 2 − 1 = −0.6990이에요.'),
  ('log 2 = 0.3010이면 log 20 = 0.6020이다.', false, 'log 20 = 1 + log 2 = 1.3010이에요. 0.6020은 log 4예요.'),
  ('N이 세 자리 자연수이면 2 ≤ log N < 3이다.', true, '100 ≤ N < 1000이라 2 ≤ log N < 3이에요.'),
  ('log N의 정수 부분이 4이면 N은 네 자리 수이다. (단, N ≥ 1)', false, '10⁴ ≤ N < 10⁵이라 N은 다섯 자리 수예요.'),
  ('숫자의 배열이 같고 소수점의 위치만 다른 두 양수의 상용로그는 소수 부분이 같다.', true, '10의 거듭제곱을 곱하는 차이뿐이라 상용로그는 정수만큼 달라요. 그래서 소수 부분이 같아요.'),
  ('log 0.05의 정수 부분은 −1이다.', false, 'log 0.05 = log 5 − 2 = −1.3010 = −2 + 0.6990이라 정수 부분은 −2예요. 소수 부분은 0 이상 1 미만으로 잡아요.'),
  ('상용로그표에는 1.00부터 9.99까지 수의 상용로그 값이 소수 넷째 자리까지 나와 있다.', true, '상용로그표는 1.00 ~ 9.99의 상용로그를 반올림해 소수 넷째 자리까지 실어 둔 표예요.'),
  ('log x의 소수 부분은 음수일 수 있다.', false, '정수 부분 n과 소수 부분 α로 log x = n + α(0 ≤ α < 1)라 나타내기로 해서 소수 부분은 늘 0 이상이에요.'),
  ('0 < x < 1이면 log x < 0이다.', true, '10⁰ = 1보다 작은 양수라 상용로그는 음수예요.'),
  ('2³⁰은 10자리 정수이다. (단, log 2 = 0.3010으로 계산한다.)', true, 'log 2³⁰ = 30 × 0.3010 = 9.03이라 정수 부분이 9, 곧 10자리 정수예요.'),
];

/// 표에서 읽은 값: log m.mm (정수 ×10⁴, 참값 반올림).
(String, int) _tableEntry(Random r) {
  while (true) {
    final m = rnd(r, 101, 999);
    if (m % 10 == 0) continue;
    final v = (_log10(m / 100) * 10000).round();
    if (v <= 0 || v >= 10000) continue;
    return ('${m ~/ 100}.${(m % 100).toString().padLeft(2, '0')}', v);
  }
}

/// 소수점 이동: m.mm × 10ᵗ 글.
String _shift(String m, int t) {
  final digits = m.replaceAll('.', '');
  // 소수점이 첫 숫자 뒤(인덱스 1)에 있는 m.mm을 10ᵗ배.
  final point = 1 + t;
  if (point >= digits.length) return digits.padRight(point, '0');
  if (point <= 0) return '0.${'0' * (-point)}$digits';
  return '${digits.substring(0, point)}.${digits.substring(point)}';
}

ElemProblem _tableQ(Random r, {required bool ox}) {
  final (m, v) = _tableEntry(r);
  final t = pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  final x = _shift(m, t);
  final ans = dec4(v + t * 10000);
  final why = '$x = $m × ${pw(10, t)}이라 log $x = ${t > 0 ? '$t + ' : ''}log $m${t < 0 ? ' − ${-t}' : ''} = ${eyo(ans)}';
  if (ox) {
    final truth = r.nextBool();
    final shown = truth ? ans : pick(r, [dec4(v - t * 10000), dec4(v + (t + 1) * 10000), dec4(-(v + t * 10000))].where((e) => e != ans).toList());
    return h1Ox('log $m = ${dec4(v)}일 때, log $x = $shown이다.', truth, '$why.');
  }
  return h1Choice(r, 'log $m = ${dec4(v)}일 때, log $x의 값은?', ans,
      {dec4(v - t * 10000), dec4(v + (t + 1) * 10000), dec4(v + (t - 1) * 10000), dec4(-(v + t * 10000)), dec4(10000 - v + t * 10000)}..remove(ans), '$why.');
}

/// log x = 값일 때 x(소수점 위치) 고르기.
ElemProblem _antiLogQ(Random r) {
  final (m, v) = _tableEntry(r);
  final t = pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  final x = _shift(m, t);
  final w = {for (final d in const [-2, -1, 1, 2]) _shift(m, t + d)}..remove(x);
  final val = v + t * 10000;
  return h1Choice(r, 'log $m = ${dec4(v)}일 때, log x = ${dec4(val)}을 만족시키는 양수 x의 값은?'.replaceFirst('${dec4(val)}을', eeul(dec4(val))), x, w,
      '${dec4(val)} = ${eira(t >= 0 ? '$t + ${dec4(v)}' : '${dec4(v)} − ${-t}')} x = $m × ${pw(10, t)} = ${eyo(x)}.');
}

/// a^n의 자릿수(양의 정수) 또는 (1/a)^n의 첫 자리.
ElemProblem _digitsQ(Random r, {required bool choice}) {
  while (true) {
    final a = pick<int>(r, const [2, 3, 5, 6, 7, 12, 15, 18, 14, 21]);
    final n = rnd(r, 10, 60);
    final l = _lgOf(a);
    final approx = l * n;
    if (!_safe(approx, n * _log10(a))) continue;
    final d = _fl(approx) + 1;
    final steps = '${lgc(pw(a, n))} = $n${lgc('$a')} = $n × ${dec4(l)} = ${dec4(approx)}';
    final why = '${eira(steps)} 정수 부분이 ${_fl(approx)}, 곧 ${pw(10, _fl(approx))} ≤ ${pw(a, n)} < ${pw(10, _fl(approx) + 1)}이에요. 그래서 $d자리 정수예요.';
    final prompt = '${pw(a, n)}은 몇 자리의 정수인가? ${_given(_primesOf(a))}'.replaceFirst('${pw(a, n)}은', een(pw(a, n)));
    if (choice) return intChoice(r, prompt, d, why, extra: [d - 1, d + 1, d + 2]);
    return numQ(prompt, d, why);
  }
}

ElemProblem _firstPlaceQ(Random r, {required bool choice}) {
  while (true) {
    final a = pick<int>(r, const [2, 3, 5, 6, 7, 12, 15]);
    final n = rnd(r, 8, 40);
    final l = _lgOf(a);
    final approx = -l * n;
    if (!_safe(approx, -n * _log10(a))) continue;
    final k = -_fl(approx);
    final f = approx + k * 10000;
    final base = '({1/$a})${sup(n)}';
    final why = '${lgc(base)} = −$n${lgc('$a')} = ${dec4(approx)} = −$k + ${eyo(dec4(f))}. 정수 부분이 −${ego('$k')} '
        '${pw(10, -k)} ≤ $base < ${pw(10, -k + 1)}이라 소수점 아래 $k째 자리에서 처음으로 0이 아닌 숫자가 나와요.';
    final prompt = '$base을 소수로 나타낼 때, 소수점 아래 몇째 자리에서 처음으로 0이 아닌 숫자가 나타나는가? ${_given(_primesOf(a))}'.replaceFirst('$base을', eeul(base));
    if (choice) return intChoice(r, prompt, k, why, extra: [k - 1, k + 1]);
    return numQ(prompt, k, why);
  }
}

/// a^n의 최고 자리의 숫자.
ElemProblem _leadQ(Random r) {
  while (true) {
    final a = pick<int>(r, const [2, 3, 6, 7, 12, 18]);
    final n = rnd(r, 10, 50);
    final l = _lgOf(a);
    final approx = l * n;
    final tr = n * _log10(a);
    if (!_safe(approx, tr)) continue;
    final f = approx - _fl(approx) * 10000;
    final logs = [0, for (var d = 2; d <= 9; d++) _lgOf(d), 10000];
    var lead = 0;
    for (var d = 1; d <= 9; d++) {
      if (logs[d - 1] <= f && f < logs[d]) lead = d;
    }
    if (lead == 0 || (f - logs[lead - 1]).abs() < 40 || (logs[lead] - f).abs() < 40) continue;
    final trueLead = pow(10, tr - tr.floor()).floor();
    if (trueLead != lead) continue;
    final lo = lead == 1 ? '0' : '${lgc('$lead')} = ${dec4(logs[lead - 1])}';
    final hi = lead == 9 ? '1' : '${lgc('${lead + 1}')} = ${dec4(logs[lead])}';
    return numQ('${pw(a, n)}의 최고 자리의 숫자는? (단, log 2 = 0.3010, log 3 = 0.4771, log 7 = 0.8451로 계산한다.)', lead,
        '${lgc(pw(a, n))} = $n × ${dec4(l)} = ${ego(dec4(approx))} 소수 부분은 ${eyo(dec4(f))}. $lo ≤ ${dec4(f)} < ${eira(hi)} 최고 자리의 숫자는 ${eyo('$lead')}.');
  }
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _tableQ(r, ox: true),
      2 => _digitsQ(r, choice: true),
      3 => _firstPlaceQ(r, choice: true),
      _ => _tableQ(r, ox: false),
    };

ElemProblem _t3Calc(Random r, int i) => switch (i % 4) {
      0 => _digitsQ(r, choice: false),
      1 => _firstPlaceQ(r, choice: false),
      2 => r.nextBool() ? _antiLogQ(r) : _tableQ(r, ox: false),
      _ => _leadQ(r),
    };

/// 비율 후보: (이름, 분자, 분모) — 1.2 = 12/10, 0.8 = 8/10 …
const List<(String, int, int)> _rates = [
  ('20%씩 증가', 12, 10),
  ('50%씩 증가', 15, 10),
  ('8%씩 증가', 108, 100),
  ('20%씩 감소', 8, 10),
  ('10%씩 감소', 9, 10),
  ('40%씩 감소', 6, 10),
];

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // aⁿ이 k자리 정수가 되는 n의 개수.
      while (true) {
        final a = pick<int>(r, const [2, 3, 6, 12]);
        final k = rnd(r, 6, 30);
        final l = _lgOf(a);
        final ns = [for (var n = 1; n <= 200; n++) if (_fl(l * n) == k - 1) n];
        final tns = [for (var n = 1; n <= 200; n++) if ((n * _log10(a)).floor() == k - 1) n];
        if (ns.isEmpty || ns.join() != tns.join()) continue;
        if ([for (final n in [ns.first - 1, ...ns, ns.last + 1]) (l * n) % 10000].any((f) => f < 40 || f > 9960)) continue;
        return numQ('${pw(a, 'n')}이 $k자리의 정수가 되도록 하는 자연수 n의 개수는? ${_given(_primesOf(a))}', ns.length,
            '${pw(10, k - 1)} ≤ ${pw(a, 'n')} < ${pw(10, k)}에서 ${k - 1} ≤ n × ${dec4(l)} < ${eyo('$k')}. '
            '이를 만족시키는 자연수 n은 ${ero(ns.join(', '))} ${ns.length}개예요.');
      }
    case 1:
      // 증가 · 감소 최소 연수.
      while (true) {
        final (name, num, den) = pick(r, _rates);
        final up = num > den;
        final target = up ? pick<int>(r, const [2, 3, 4, 6, 8, 10]) : pick<int>(r, const [2, 3, 4, 10]);
        final rl = _lgOf(num) - _lgOf(den);
        final tl = _lgOf(target);
        final ratio = tl / rl.abs();
        if ((ratio - ratio.floor()) < 0.03 || (ratio - ratio.floor()) > 0.97) continue;
        final years = ratio.ceil();
        final trueYears = (_log10(target) / _log10(num / den).abs()).ceil();
        if (years != trueYears) continue;
        final rateText = _shiftRate(num, den);
        final cond = up ? '처음으로 처음 양의 $target배 이상' : '처음으로 처음 양의 {1/$target} 이하';
        return numQ('어떤 양이 매년 $name할 때, ${ega(cond)} 되는 것은 최소 몇 년 후인가? ${_given({..._primesOf(num), ..._primesOf(target)})}', years,
            'n년 후의 양은 처음의 ${pw('($rateText)', 'n')}배예요. ${up ? '${pw('($rateText)', 'n')} ≥ $target' : '${pw('($rateText)', 'n')} ≤ {1/$target}'}의 양변에 상용로그를 취하면 '
            'n × ${rl < 0 ? '(${dec4(rl)})' : dec4(rl)} ${up ? '≥' : '≤'} ${eyo(up ? dec4(tl) : dec4(-tl))}. ${up ? '' : '음수로 나누면 부등호 방향이 바뀌어 '}n ≥ ${dec4(tl)} ÷ ${eira(dec4(rl.abs()))} 최소 $years년 후예요.');
      }
    case 2:
      // log x^p와 log x^q의 소수 부분이 같은 x(10 ≤ x < 100 등)들의 곱.
      final (p, q) = twoDistinct(r, 2, 6);
      final diff = (p - q).abs();
      if (diff < 2) return _t3Deep(r, i);
      final lo = rnd(r, 1, 2);
      final js = [for (var j = lo * diff; j < (lo + 1) * diff; j++) j];
      final sum = js.fold<Fr>(fi(0), (s, j) => s + Fr(j, diff));
      final range = lo == 1 ? '10 ≤ x < 100' : '100 ≤ x < 1000';
      return frOrSigned(r, '$range인 실수 x에 대하여 ${lgc(pw('x', p))}의 소수 부분과 ${lgc(pw('x', q))}의 소수 부분이 같을 때, 이를 만족시키는 모든 x의 곱을 P라 하자. log P의 값은?',
          sum, [sum + fi(1), sum - fi(lo), Fr(sum.n, sum.d * 2), sum * fi(2)],
          '소수 부분이 같으면 차가 정수예요. ${lgc(pw('x', max(p, q)))} − ${lgc(pw('x', min(p, q)))} = ${diff}log x가 정수이고 $lo ≤ log x < ${eira('${lo + 1}')} '
          'log x = ${eyo(js.map((j) => Fr(j, diff).text).join(', '))}. 곱의 로그는 로그의 합이라 log P = ${eyo(sum.text)}.');
    default:
      // aⁿ이 k자리가 되는 최소 n.
      while (true) {
        final a = pick<int>(r, const [2, 3, 6, 7]);
        final k = rnd(r, 8, 40);
        final l = _lgOf(a);
        final n = ((k - 1) * 10000 / l).ceil();
        if ((n * l) % 10000 < 40 || ((n - 1) * l) % 10000 > 9960) continue;
        if ((n * _log10(a)).floor() != k - 1 || ((n - 1) * _log10(a)).floor() >= k - 1) continue;
        return numQ('${pw(a, 'n')}이 $k자리 이상의 정수가 되도록 하는 자연수 n의 최솟값은? ${_given(_primesOf(a))}', n,
            '$k자리 이상이려면 ${pw(a, 'n')} ≥ ${pw(10, k - 1)}, 곧 n × ${dec4(l)} ≥ ${eyo('${k - 1}')}. ${n - 1} × ${dec4(l)} = ${dec4((n - 1) * l)}, '
            '$n × ${dec4(l)} = ${eira(dec4(n * l))} 최솟값은 ${eyo('$n')}.');
      }
  }
}

/// 12/10 → 1.2, 108/100 → 1.08.
String _shiftRate(int num, int den) {
  final s = '$num';
  final k = '$den'.length - 1;
  return '${s.substring(0, s.length - k)}.${s.substring(s.length - k)}';
}

final ElemTree _h2ExpLog3 = manuscriptTree(
  id: '고2-지수로-03',
  title: '상용로그',
  codes: _codes3,
  summary: '밑이 10인 로그가 상용로그예요. log N = n + α(n은 정수, 0 ≤ α < 1)로 나누면 정수 부분 n은 자릿수와 소수점 위치를, '
      '소수 부분 α는 숫자의 배열을 알려 줘요.',
  legacy: const ['H-FN-39'],
  stages: [
    stage('고2-지수로-03', 'check', _check, '개념 이해', 30, 'H2-EL-03-K', _t3Check),
    stage('고2-지수로-03', 'compute', _c, '자릿수 · 소수점 아래 첫 자리 · 상용로그표 · 최고 자리의 숫자', 50, 'H2-EL-03-C', _t3Calc),
    stage('고2-지수로-03', 'compute2', _c, '자릿수가 정해진 n · 증가와 감소 · 소수 부분이 같을 조건', 70, 'H2-EL-03-D', _t3Deep),
  ],
);

// ───────────────────────── 06 ~ 10 지수함수 · 로그함수의 그래프 ─────────────────────────
// 예전 한 소단원(지수함수와 로그함수의 그래프)을 「기본형 → 상수 하나씩 → 최대 · 최소」 순서로 다섯 소단원으로 나눴다.
// 06 지수함수 기본형 y = aˣ, 07 지수함수 평행이동 · 대칭이동(q만 → p만 → 함께), 08 로그함수 기본형 y = log_{a} x,
// 09 로그함수 평행이동 · 점근선 · 정의역(q만 → p만 → 함께), 10 최대 · 최소와 대소 비교.
// 수 보기는 작은 값부터 놓는다(정수 보기는 연속 정수 다섯 개, 정답 자리는 고르게).

/// y = a^{x−p} + q 글(p = 0이면 위첨자 aˣ).
String expFn(Fr a, int p, int q, [String y = 'y = ']) => '$y${p == 0 ? _ax(a) : pw(a, cl(1, -p))}${tail(q)}';

/// y = log_{a}(x − p) + q 글.
String logFn(Fr a, int p, int q, [String y = 'y = ']) => '$y${lg(a, p == 0 ? 'x' : '(${xm(p)})')}${tail(q)}';

/// 기본형 지수 aˣ 글: 2ˣ, ({1/2})ˣ.
String _ax(Fr a) => '${baseOf(a)}ˣ';

/// 밑 후보(정수 · 단위분수).
Fr _base(Random r) => pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 2), Fr.c(1, 3), Fr.c(4, 1)]);

/// 기본형 밑 후보(정수 · 단위분수 · 분수).
const List<Fr> _expBases = [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(5, 1), Fr.c(1, 2), Fr.c(1, 3), Fr.c(1, 4), Fr.c(3, 2), Fr.c(2, 3)];

/// 값이 깔끔한 밑(정수 · 단위분수).
const List<Fr> _cleanBases = [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(5, 1), Fr.c(1, 2), Fr.c(1, 3), Fr.c(1, 4)];

bool _inc(Fr a) => a > fi(1);

/// 너무 큰 분자 · 분모는 쓰지 않는다.
bool _small(Fr v, [int lim = 130]) => v.n.abs() <= lim && v.d <= lim;

/// 정수 답 5지선다: 연속 정수 다섯 개를 작은 값부터, 정답 자리는 고르게.
ElemProblem _ascInt(Random r, String prompt, int ans, String why, {ElemFigure? figure}) {
  // 보기는 문제 글로 정한다(같은 글이면 같은 보기 → 한 회 안 중복 판정이 글 기준으로 맞는다).
  final pr = Random(prompt.hashCode);
  final k = pr.nextInt(5);
  return h1Fixed(prompt, numText(ans), [for (var i = 0; i < 5; i++) numText(ans - k + i)], why, figure: figure);
}

/// 0 이상의 정수면 숫자 입력, 음수면 오름차순 5지선다.
ElemProblem _sq(Random r, String prompt, int ans, String why, {ElemFigure? figure}) =>
    ans >= 0 ? numQ(prompt, ans, why, figure: figure) : _ascInt(r, prompt, ans, why, figure: figure);

/// 유리수 답 5지선다: 값이 다른 보기 다섯 개를 작은 값부터. 분수 정답이면 「(기약분수로)」.
ElemProblem _ascFr(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  // 보기는 문제 글로 정한다(같은 글이면 같은 보기 → 한 회 안 중복 판정이 글 기준으로 맞는다).
  final pr = Random(prompt.hashCode);
  final vals = <Fr>[ans];
  final extra = [for (final d in const [1, -1, 2, -2, 3, -3, 4, -4, 5]) ans + fi(d)]..shuffle(pr);
  for (final w in [...wrong, ...extra]) {
    if (vals.length >= 5) break;
    if (!vals.contains(w)) vals.add(w);
  }
  vals.sort((u, v) => u.compareTo(v));
  return h1Fixed(ans.isInt ? prompt : '$prompt (기약분수로)', ans.text, [for (final v in vals) v.text], why, figure: figure);
}

/// 0 이상의 정수면 숫자 입력, 아니면 오름차순 5지선다.
ElemProblem _frQ(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) =>
    ans.isInt && ans.n >= 0 ? numQ(prompt, ans.n, why, figure: figure) : _ascFr(r, prompt, ans, wrong, why, figure: figure);

/// 지수가 1이면 위첨자 ¹을 붙여 「4 = 4」 같은 글을 피한다: _pw1(4, 1) → 4¹, _pw1(4, 2) → 4².
String _pw1(Object b, int k) => k == 1 ? '${baseOf(b)}¹' : pw(b, k);

/// 점 글 뒤 을/를: (2, 9)를, (0, 1)을.
String _ptEul(String x, String y) => eeul('($x, $y)');

/// 0이 아닌 쪽만 고르는 평행이동 모양: 0 q만, 1 p만, 2 함께.
(int, int) _shiftPQ(Random r, int mode, {int lo = -3, int hi = 3}) => switch (mode) {
      0 => (0, nz(r, lo, hi)),
      1 => (nz(r, lo, hi), 0),
      _ => (nz(r, lo, hi), nz(r, lo, hi)),
    };

// ── 06 지수함수 ① 기본형 y = aˣ ──

const List<_Fact> _t6Facts = [
  ('지수함수 y = aˣ (a > 0, a ≠ 1)의 정의역은 실수 전체의 집합이다.', true, 'x에 어떤 실수를 넣어도 aˣ의 값이 하나로 정해져요.'),
  ('지수함수 y = aˣ (a > 0, a ≠ 1)의 치역은 실수 전체의 집합이다.', false, 'aˣ는 늘 양수라서 치역은 {y | y > 0}이에요.'),
  ('함수 y = aˣ의 그래프는 a의 값에 관계없이 점 (0, 1)을 지난다. (단, a > 0, a ≠ 1)', true, 'a⁰ = 1이라 늘 점 (0, 1)을 지나요.'),
  ('함수 y = 2ˣ의 그래프의 점근선은 y축이다.', false, 'x가 작아질수록 2ˣ는 0에 가까워져요. 점근선은 x축(y = 0)이에요.'),
  ('함수 y = ({1/2})ˣ는 x의 값이 증가하면 y의 값은 감소한다.', true, '밑이 0과 1 사이이면 감소함수예요.'),
  ('함수 y = 3ˣ는 x의 값이 증가하면 y의 값은 감소한다.', false, '밑이 1보다 크면 증가함수예요.'),
  ('두 함수 y = 2ˣ와 y = ({1/2})ˣ의 그래프는 y축에 대하여 대칭이다.', true, '({1/2})ˣ = 2⁻ˣ이라 x 대신 −x를 넣은 그래프예요.'),
  ('두 함수 y = 3ˣ와 y = ({1/3})ˣ의 그래프는 x축에 대하여 대칭이다.', false, '({1/3})ˣ = 3⁻ˣ이라 y축에 대하여 대칭이에요.'),
  ('함수 y = 1ˣ는 지수함수이다.', false, '1ˣ는 늘 1이라 밑이 1이면 지수함수로 보지 않아요.'),
  ('함수 y = 5ˣ의 그래프는 x축과 만나지 않는다.', true, '5ˣ > 0이라 그래프는 늘 x축 위쪽에 있어요.'),
  ('x > 0일 때 3ˣ > 2ˣ이다.', true, '밑이 1보다 큰 두 지수함수는 x > 0에서 밑이 큰 쪽이 위에 있어요.'),
  ('x < 0일 때 3ˣ > 2ˣ이다.', false, 'x < 0에서는 거꾸로예요. 예를 들어 3⁻¹ = {1/3}이 2⁻¹ = {1/2}보다 작아요.'),
  ('지수함수 y = aˣ는 일대일함수이다. (단, a > 0, a ≠ 1)', true, '늘 증가하거나 늘 감소해서 서로 다른 x에 서로 다른 y값이 대응해요.'),
  ('함수 y = ({2/3})ˣ의 그래프는 점 (1, {3/2})를 지난다.', false, 'x = 1이면 y = {2/3}이에요.'),
];

/// y = aˣ가 점 (k, aᵏ)을 지나는지 O/X.
ElemProblem _e6PointOx(Random r) {
  final a = pick(r, _cleanBases);
  final k = rnd(r, -2, 3);
  final y = frPow(a, k);
  if (!_small(y)) return _e6PointOx(r);
  final truth = r.nextBool();
  final shown = truth ? y : pick(r, [y * a, y / a, fi(1) / y].where((w) => w != y).toList());
  return h1Ox('함수 y = ${_ax(a)}의 그래프는 점 ${_ptEul(numText(k), shown.text)} 지난다.', truth,
      'x = ${eeul(numText(k))} 넣으면 ${_pw1(a, k)} = ${eyo(y.text)}.');
}

/// 밑으로 증가 · 감소 O/X.
ElemProblem _e6IncOx(Random r) {
  final a = pick(r, _expBases);
  final inc = _inc(a);
  final truth = r.nextBool();
  final claimInc = truth ? inc : !inc;
  return h1Ox('함수 y = ${_ax(a)}는 x의 값이 증가하면 ${claimInc ? 'y의 값도 증가한다' : 'y의 값은 감소한다'}.', truth,
      '밑이 ${ero(a.text)} ${inc ? '1보다 커서 증가함수' : '0과 1 사이라 감소함수'}예요.');
}

/// 기본형의 성질 고르기(지나는 점 · 치역 · 점근선).
ElemProblem _e6PropChoice(Random r) {
  final a = pick(r, _expBases);
  final f = 'y = ${_ax(a)}';
  switch (r.nextInt(3)) {
    case 0:
      return h1Choice(r, '함수 $f의 그래프가 반드시 지나는 점은?', '(0, 1)', ['(1, 0)', '(0, 0)', '(1, 1)', '(0, ${a.text})', '(−1, 0)'],
          'x = 0이면 ${pw(a, 0)} = 1이라 점 (0, 1)을 지나요.');
    case 1:
      return h1Choice(r, '함수 $f의 치역은?', '{y | y > 0}', ['실수 전체의 집합', '{y | y > 1}', '{y | y ≥ 0}', '{y | y < 0}'],
          '${_ax(a)}는 늘 양수이고 0에 한없이 가까워질 수 있어서 치역은 {y | y > 0}이에요.');
    default:
      return h1Choice(r, '함수 $f의 그래프의 점근선은?', '직선 y = 0', ['직선 x = 0', '직선 y = 1', '직선 x = 1', '직선 y = x'],
          'x가 ${_inc(a) ? '작아질' : '커질'}수록 ${_ax(a)}는 0에 한없이 가까워져요. 점근선은 x축, 곧 직선 y = 0이에요.');
  }
}

/// f(x) = aˣ의 함숫값.
ElemProblem _e6Value(Random r, {bool choice = false}) {
  final a = pick(r, _expBases);
  final k = rnd(r, -3, 3);
  final v = frPow(a, k);
  if (!_small(v)) return _e6Value(r, choice: choice);
  final p = 'f(x) = ${_ax(a)}일 때, f(${numText(k)})의 값은?';
  final why = 'x = ${eeul(numText(k))} 넣으면 ${_pw1(a, k)} = ${eyo(v.text)}.';
  final w = [fi(1) / v, v * a, v / a, -v];
  return choice ? _ascFr(r, p, v, w, why) : _frQ(r, p, v, w, why);
}

/// 지나는 점으로 밑 구하기.
ElemProblem _e6Base(Random r) {
  final a = pick(r, _cleanBases);
  final k = pick(r, const [-2, -1, 2, 3]);
  final v = frPow(a, k);
  if (!_small(v)) return _e6Base(r);
  return _frQ(r, '함수 y = aˣ의 그래프가 점 ${_ptEul(numText(k), v.text)} 지날 때, 양수 a의 값은?', a, [fi(1) / a, a * fi(2), v, a + fi(1)],
      'x = ${eeul(numText(k))} 넣으면 ${_pw1('a', k)} = ${eira(v.text)} a = ${eyo(a.text)}.');
}

/// 직선 y = t와 만나는 점의 x좌표.
ElemProblem _e6Meet(Random r) {
  final a = pick(r, _cleanBases);
  final k = nz(r, -3, 4);
  final t = frPow(a, k);
  if (!_small(t)) return _e6Meet(r);
  return _sq(r, '함수 y = ${_ax(a)}의 그래프와 직선 y = ${t.text}의 교점의 x좌표는?', k,
      '${_ax(a)} = ${t.text}에서 ${t.text} = ${eira(_pw1(a, k))} x = ${eyo(numText(k))}.');
}

/// 같은 x에서 두 지수함수의 함숫값의 차.
ElemProblem _e6Diff(Random r) {
  final (a, b) = twoOf(r, const [2, 3, 4, 5]);
  final k = rnd(r, 1, 3);
  final big = max(a, b), small = min(a, b);
  final d = powInt(big, k) - powInt(small, k);
  if (d > 150) return _e6Diff(r);
  return numQ('x = $k일 때, 두 함수 y = $bigˣ와 y = $smallˣ의 함숫값의 차는?', d,
      k == 1 ? '$big − $small = ${eyo('$d')}.' : '${pw(big, k)} − ${pw(small, k)} = ${powInt(big, k)} − ${powInt(small, k)} = ${eyo('$d')}.');
}

/// y축 대칭인 그래프 위의 점.
ElemProblem _e6Sym(Random r) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(1, 2), Fr.c(1, 3)]);
  final k = nz(r, -3, 3);
  final v = frPow(a, -k);
  if (!_small(v)) return _e6Sym(r);
  return _frQ(r, '함수 y = ${_ax(a)}의 그래프를 y축에 대하여 대칭이동한 그래프가 점 (${numText(k)}, m)을 지날 때, m의 값은?', v, [frPow(a, k), -v, v * a],
      'y축 대칭은 x 대신 −x를 넣어 y = ${pw(a, '−x')} = ${eyo(_ax(fi(1) / a))}. x = ${eeul(numText(k))} 넣으면 m = ${eyo(v.text)}.');
}

/// 그래프 위 두 점 (0, 1), (k, aᵏ)을 지나는 직선의 기울기.
ElemProblem _e6Slope(Random r) {
  final a = pick(r, const [2, 3, 4, 5]);
  final k = rnd(r, 1, 3);
  final y = powInt(a, k);
  if (y > 130) return _e6Slope(r);
  final s = Fr(y - 1, k);
  return _frQ(r, '함수 y = $aˣ의 그래프 위의 두 점 (0, 1), ($k, $y)를 지나는 직선의 기울기는?'.replaceFirst('($k, $y)를', _ptEul('$k', '$y')), s, [Fr(y, k), Fr(y - 1, k + 1), s + fi(1)],
      '두 점 (0, 1), ($k, $y)를 지나는 직선의 기울기는 ${k == 1 ? '$y − 1' : '{$y − 1/$k}'} = ${eyo(s.text)}.'.replaceFirst('($k, $y)를', _ptEul('$k', '$y')));
}

/// f(2) = s일 때 f(4) · f(−2) · f(1)의 값.
ElemProblem _e6Rel(Random r) {
  final a = pick(r, const [2, 3, 4, 5]);
  final s = a * a;
  final t = pick(r, const [-2, 1, 4]);
  final v = frPow(fi(a), t);
  final how = switch (t) {
    4 => 'f(4) = ${pw('a', 4)} = (${pw('a', 2)})² = $s² = ${v.text}',
    1 => 'a > 0이라 a² = $s에서 a = ${v.text}',
    _ => 'f(−2) = ${pw('a', -2)} = {1/${pw('a', 2)}} = ${v.text}',
  };
  return _frQ(r, '함수 f(x) = aˣ (a > 0, a ≠ 1)에 대하여 f(2) = $s일 때, f(${numText(t)})의 값은?', v, [fi(s), fi(2 * s), fi(1) / fi(a), fi(a) + fi(1)],
      '${how.substring(0, how.length - v.text.length)}${eyo(v.text)}.');
}

ElemProblem _t6Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t6Facts),
      1 => _e6PointOx(r),
      2 => _e6PropChoice(r),
      3 => _e6IncOx(r),
      _ => _e6Value(r, choice: true),
    };

ElemProblem _t6Calc(Random r, int i) => switch (i % 4) {
      0 => _e6Value(r),
      1 => _e6Base(r),
      2 => _e6Meet(r),
      _ => _e6Diff(r),
    };

ElemProblem _t6Deep(Random r, int i) => switch (i % 3) {
      0 => _e6Sym(r),
      1 => _e6Slope(r),
      _ => _e6Rel(r),
    };

final ElemTree _h2ExpLog6 = manuscriptTree(
  id: '고2-지수로-06',
  title: '지수함수 ① 기본형 y = aˣ',
  codes: _codes4,
  summary: 'y = aˣ (a > 0, a ≠ 1)는 점 (0, 1)을 지나고 점근선이 x축이에요. 밑이 1보다 크면 증가, 0과 1 사이면 감소하고, '
      '밑이 서로 역수인 두 그래프는 y축에 대하여 대칭이에요.',
  legacy: const ['H-FN-34'],
  stages: [
    stage('고2-지수로-06', 'check', _check, '개념 이해', 30, 'H2-EL-06-K', _t6Check),
    stage('고2-지수로-06', 'compute', _c, '함숫값 · 지나는 점으로 밑 · 교점 · 함숫값의 차', 45, 'H2-EL-06-C', _t6Calc),
    stage('고2-지수로-06', 'compute2', _c, 'y축 대칭 · 두 점을 지나는 직선 · 함숫값 사이의 관계', 60, 'H2-EL-06-D', _t6Deep),
  ],
);

// ── 07 지수함수 ② 평행이동과 대칭이동 ──

const List<_Fact> _t7Facts = [
  ('함수 y = 2ˣ + 3의 그래프의 점근선은 직선 y = 3이다.', true, 'y = 2ˣ를 y축의 방향으로 3만큼 평행이동해서 점근선 y = 0도 y = 3으로 올라가요.'),
  ('함수 y = 2^{x−1}의 그래프의 점근선은 직선 y = 1이다.', false, '좌우로만 옮기면 점근선은 그대로 y = 0이에요.'),
  ('함수 y = 3^{x+2}의 그래프는 점 (−2, 1)을 지난다.', true, '지수 x + 2가 0이 되는 x = −2에서 3⁰ = 1이에요.'),
  ('함수 y = 5^{x+3}의 그래프는 점 (3, 1)을 지난다.', false, '지수 x + 3이 0이 되는 x = −3에서 y = 1이에요. 점 (−3, 1)을 지나요.'),
  ('함수 y = 2^{x−1} + 3의 그래프의 점근선은 직선 y = 1이다.', false, 'x축의 방향으로 1만큼, y축의 방향으로 3만큼 평행이동했어요. 점근선은 y = 3이에요.'),
  ('함수 y = 2ˣ − 4의 치역은 {y | y > −4}이다.', true, '2ˣ > 0이라 y > −4예요.'),
  ('함수 y = 3^{x−2} + 1의 정의역은 {x | x > 2}이다.', false, '지수함수는 x에 어떤 실수를 넣어도 되니 정의역은 실수 전체의 집합이에요.'),
  ('함수 y = 2ˣ의 그래프를 x축에 대하여 대칭이동하면 y = −2ˣ의 그래프가 된다.', true, 'y 대신 −y를 넣으면 −y = 2ˣ, 곧 y = −2ˣ예요.'),
  ('함수 y = 2ˣ의 그래프를 y축에 대하여 대칭이동하면 y = −2ˣ의 그래프가 된다.', false, 'y축 대칭은 x 대신 −x를 넣어 y = 2⁻ˣ = ({1/2})ˣ예요.'),
  ('함수 y = ({1/2})^{x−1} + 2는 x의 값이 증가하면 y의 값은 감소한다.', true, '평행이동해도 밑 {1/2}이 정하는 감소는 그대로예요.'),
  ('함수 y = 3^{x+1} − 2의 그래프는 제3사분면을 지나지 않는다.', false, 'x가 아주 작으면 y는 −2에 가까워지니 x < 0, y < 0인 부분이 생겨요.'),
  ('함수 y = 2^{x−3}의 치역은 함수 y = 2ˣ의 치역과 같다.', true, '좌우 이동은 높이의 범위를 바꾸지 않아요. 둘 다 {y | y > 0}이에요.'),
  ('함수 y = 2ˣ − 3의 그래프는 x축과 만나지 않는다.', false, '점근선이 y = −3이라 그래프가 x축 아래에서 위로 올라가며 x축과 만나요.'),
  ('함수 y = 2ˣ + 1의 그래프를 y축의 방향으로 −1만큼 평행이동하면 y = 2ˣ의 그래프가 된다.', true, '모든 y값에서 1을 빼면 y = 2ˣ예요.'),
];

/// 지수함수의 평행이동 O/X(q만 · p만 · 함께): 점근선 · 지나는 점 · 치역 · 증가와 감소.
ElemProblem _e7GraphOx(Random r) {
  final a = _base(r);
  final (p, q) = _shiftPQ(r, r.nextInt(3));
  final f = expFn(a, p, q);
  final truth = r.nextBool();
  switch (r.nextInt(4)) {
    case 0:
      final shown = truth ? q : pick(r, [q + 1, q - 1, if (p != q) p, -q].where((w) => w != q).toList());
      return h1Ox('함수 $f의 그래프의 점근선은 직선 y = ${numText(shown)}이다.', truth,
          'y = ${_ax(a)}의 점근선 y = 0을 y축의 방향으로 ${numText(q)}만큼 옮겨서 점근선은 ${eyo('y = ${numText(q)}')}. 좌우 이동은 점근선을 바꾸지 않아요.');
    case 1:
      final (px, sy) = truth ? (p, 1 + q) : pick(r, [(p, q), (p, 2 + q), if (p != 0) (-p, 1 + q)]);
      return h1Ox('함수 $f의 그래프는 점 ${_ptEul(numText(px), numText(sy))} 지난다.', truth,
          '지수가 0이 되는 x = ${eeul(numText(p))} 넣으면 ${pw(a, 0)}${tail(q)} = ${eira(numText(1 + q))} 점 (${numText(p)}, ${numText(1 + q)})을 지나요.'
              .replaceFirst('(${numText(p)}, ${numText(1 + q)})을', _ptEul(numText(p), numText(1 + q))));
    case 2:
      final shown = truth ? 'y > ${numText(q)}' : pick(r, ['y < ${numText(q)}', 'y > ${numText(q + 1)}', if (p != q) 'y > ${numText(p)}']);
      return h1Ox('함수 $f의 치역은 {y | $shown}이다.', truth,
          '${p == 0 ? _ax(a) : pw(a, cl(1, -p))} > 0이라 y > ${eyo(numText(q))}. 치역은 {y | y > ${numText(q)}}${elBatchim(numText(q)) ? '이에요' : '예요'}.');
    default:
      final inc = _inc(a);
      final claimInc = truth ? inc : !inc;
      return h1Ox('함수 ${een(f)} x의 값이 증가하면 ${claimInc ? 'y의 값도 증가한다' : 'y의 값은 감소한다'}.', truth,
          '밑이 ${ero(a.text)} ${inc ? '1보다 커서 증가' : '0과 1 사이라 감소'}해요. 평행이동해도 증가 · 감소는 그대로예요.');
  }
}

/// 지수함수의 평행이동 · 대칭이동 결과 고르기.
ElemProblem _e7Move(Random r) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(5, 1)]);
  final inv = fi(1) / a;
  switch (r.nextInt(3)) {
    case 0:
      final (m, n) = _shiftPQ(r, r.nextInt(3));
      final ans = expFn(a, m, n);
      final w = {expFn(a, -m, n), expFn(a, m, -n), expFn(a, -m, -n), expFn(a, n, m), expFn(a, m, n + 1), expFn(a, m + 1, n)}..remove(ans);
      final dir = [if (m != 0) 'x축의 방향으로 ${numText(m)}만큼', if (n != 0) 'y축의 방향으로 ${numText(n)}만큼'].join(', ');
      return h1Choice(r, '함수 y = ${_ax(a)}의 그래프를 $dir 평행이동한 그래프의 식은?', ans, w,
          '${eeul([if (m != 0) 'x 대신 ${xm(m)}', if (n != 0) 'y 대신 ${xm(n, 'y')}'].join(', '))} 넣어요. 정리하면 ${eyo(ans)}.');
    case 1:
      final ans = 'y = ${_ax(inv)}';
      final w = {'y = −${_ax(a)}', 'y = −${_ax(inv)}', 'y = ${_ax(a)} − 1', 'y = ${lg(a, 'x')}', 'y = ${_ax(a)}'};
      return h1Choice(r, '함수 y = ${_ax(a)}의 그래프를 y축에 대하여 대칭이동한 그래프의 식은?', ans, w,
          'y축 대칭은 x 대신 −x를 넣어요. ${pw(a, '−x')} = ${eira(_ax(inv))} 답은 ${eyo(ans)}.');
    default:
      final ans = 'y = −${_ax(a)}';
      final w = {'y = ${_ax(inv)}', 'y = −${_ax(inv)}', 'y = ${_ax(a)} − 1', 'y = ${lg(a, 'x')}', 'y = ${_ax(a)}'};
      return h1Choice(r, '함수 y = ${_ax(a)}의 그래프를 x축에 대하여 대칭이동한 그래프의 식은?', ans, w,
          'x축 대칭은 y 대신 −y를 넣어요. −y = ${eira(_ax(a))} 답은 ${eyo(ans)}.');
  }
}

/// 점근선 고르기.
ElemProblem _e7AsymChoice(Random r) {
  final a = _base(r);
  final (p, q) = _shiftPQ(r, r.nextInt(3));
  final ans = '직선 y = ${numText(q)}';
  final w = {'직선 y = ${numText(-q)}', '직선 x = ${numText(p)}', '직선 y = ${numText(q + 1)}', '직선 y = ${numText(p)}', '직선 x = ${numText(q)}', '직선 y = ${numText(q - 1)}', '직선 x = ${numText(-p)}', '직선 y = 0', '직선 x = 0'}..remove(ans);
  return h1Choice(r, '함수 ${expFn(a, p, q)}의 그래프의 점근선은?', ans, w,
      'y = ${_ax(a)}의 점근선 y = 0이 y축의 방향으로 ${numText(q)}만큼 옮겨 가요.${p == 0 ? '' : ' 좌우 이동은 점근선을 바꾸지 않아요.'}${q == 0 ? ' 그래서 점근선은 그대로 y = 0이에요.' : ''}'
          .replaceFirst('방향으로 0만큼 옮겨 가요.', '방향으로 옮기지 않았어요.'));
}

ElemProblem _t7Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t7Facts),
      1 => _e7GraphOx(r),
      2 => _e7Move(r),
      3 => _e7GraphOx(r),
      _ => _e7AsymChoice(r),
    };

/// 점근선 · 반드시 지나는 점 · 식 정하기 · 옮긴 양.
ElemProblem _t7Calc(Random r, int i) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 2), Fr.c(1, 3)]);
  switch (i % 4) {
    case 0:
      final (p, q) = _shiftPQ(r, r.nextInt(3), lo: -5, hi: 5);
      return _sq(r, '함수 ${expFn(a, p, q)}의 그래프의 점근선이 직선 y = k일 때, k의 값은?', q,
          'y = ${_ax(a)}를 y축의 방향으로 ${numText(q)}만큼 옮겼으니 점근선은 y = ${numText(q)}, k = ${eyo(numText(q))}.');
    case 1:
      final (p, q) = _shiftPQ(r, r.nextInt(3), lo: -4, hi: 4);
      return _sq(r, '함수 ${expFn(a, p, q)}의 그래프가 반드시 지나는 점의 좌표를 (m, n)이라 할 때, m + n의 값은?', p + 1 + q,
          '지수가 0이 되는 x = ${p == 0 ? '0' : numText(p)}에서 y = ${q == 0 ? '1' : '1${tail(q)} = ${numText(1 + q)}'}이라 m + n = ${eyo(numText(p + 1 + q))}.');
    case 2:
      // 모의고사형 그림 문항(그래프)과 글만 있는 문항을 섞는다.
      return r.nextBool() ? _expFigQ(r) : _expParamQ(r);
    default:
      // y = aˣ를 x축의 방향으로 m만큼 옮긴 그래프가 점 (s, aᵏ)을 지날 때 m.
      final b = pick(r, const [2, 3]);
      final k = rnd(r, 0, 3), s = rnd(r, -3, 4);
      final m = s - k;
      final pk = k == 1 ? '$b' : '${powInt(b, k)} = ${pw(b, k)}';
      return _sq(r, '함수 y = $bˣ의 그래프를 x축의 방향으로 m만큼 평행이동한 그래프가 점 ${_ptEul(numText(s), '${powInt(b, k)}')} 지날 때, m의 값은?', m,
          '옮긴 그래프는 y = ${eyo(pw(b, 'x−m'))}. 점을 넣으면 ${pw(b, '${numText(s)}−m')} = ${eira(pk)} ${numText(s)} − m = $k, m = ${eyo(numText(m))}.');
  }
}

/// 점근선 · 지나는 점으로 상수 구하기(지수).
ElemProblem _expParamQ(Random r) {
  final a = pick(r, const [2, 3]);
  final p = rnd(r, -3, 3), q = rnd(r, -4, 4);
  final k = rnd(r, 0, 3);
  final x0 = p + k, y0 = powInt(a, k) + q;
  return _sq(r, '함수 y = ${pw(a, 'x+m')} + n의 그래프의 점근선이 직선 y = ${ego(numText(q))} 그래프가 점 ${_ptEul(numText(x0), numText(y0))} 지날 때, 상수 m, n에 대하여 m + n의 값은?',
      -p + q,
      '점근선이 y = ${eira(numText(q))} n = ${numText(q)}. ${pw(a, '${numText(x0)}+m')} = ${numText(y0)} − (${numText(q)}) = ${eira('${powInt(a, k)}')} ${numText(x0)} + m = ${numText(k)}, m = ${numText(-p)}. 그래서 m + n = ${eyo(numText(-p + q))}.'
          .replaceAll('{0+m}', '{m}').replaceAll('− (0)', '− 0').replaceAll('0 + m =', 'm ='));
}

ElemProblem _t7Deep(Random r, int i) {
  switch (i % 3) {
    case 0:
      // 사분면을 지나지 않을 조건.
      if (r.nextBool()) {
        final a = pick<int>(r, const [2, 3]);
        final p = rnd(r, -3, 0);
        final y0 = powInt(a, -p);
        return _sq(r, '함수 ${expFn(fi(a), p, 0)} + k의 그래프가 제4사분면을 지나지 않도록 하는 정수 k의 최솟값은?', -y0,
            '증가함수라 x > 0에서 y > ${pw(a, -p)} + k = $y0 + k예요. 제4사분면(x > 0, y < 0)을 지나지 않으려면 $y0 + k ≥ 0, 곧 k ≥ −${eyo('$y0')}. 정수 k의 최솟값은 −${eyo('$y0')}.');
      }
      final a = pick<int>(r, const [2, 3]);
      final p = rnd(r, 0, 3);
      final y0 = powInt(a, p);
      return _sq(r, '함수 ${expFn(Fr(1, a), p, 0)} + k의 그래프가 제3사분면을 지나지 않도록 하는 정수 k의 최솟값은?', -y0,
          '감소함수라 x < 0에서 y > ${pw(Fr(1, a), -p)} + k = $y0 + k예요. 제3사분면(x < 0, y < 0)을 지나지 않으려면 $y0 + k ≥ 0, 곧 k ≥ −${eyo('$y0')}. 정수 k의 최솟값은 −${eyo('$y0')}.');
    case 1:
      // 대칭이동한 뒤 평행이동.
      final a = pick<int>(r, const [2, 3]);
      final k = rnd(r, 0, 3);
      if (r.nextBool()) {
        // x축 대칭 → y축의 방향으로 n: y = −aˣ + n이 점 (k, 0)을 지난다.
        final n = powInt(a, k);
        return numQ('함수 y = $aˣ의 그래프를 x축에 대하여 대칭이동한 후 y축의 방향으로 n만큼 평행이동한 그래프가 점 (${numText(k)}, 0)을 지날 때, n의 값은?', n,
            'x축 대칭으로 y = −$aˣ, 다시 옮기면 y = −$aˣ + n이에요. 점 (${numText(k)}, 0)을 넣으면 0 = −${_pw1(a, k)} + n, n = ${eyo('$n')}.');
      }
      // y축 대칭 → y축의 방향으로 n: y = a⁻ˣ + n이 점 (−k, t)를 지난다.
      final t = rnd(r, -3, 6);
      final n = t - powInt(a, k);
      return _sq(r, '함수 y = $aˣ의 그래프를 y축에 대하여 대칭이동한 후 y축의 방향으로 n만큼 평행이동한 그래프가 점 ${_ptEul(numText(-k), numText(t))} 지날 때, n의 값은?', n,
          'y축 대칭으로 y = ${pw(a, '−x')}, 다시 옮기면 y = ${pw(a, '−x')} + n이에요. x = ${eeul(numText(-k))} 넣으면 ${_pw1(a, k)} + n = ${eira(numText(t))} n = ${eyo(numText(n))}.');
    default:
      // y절편.
      final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 2)]);
      final p = nz(r, -3, 3), q = rnd(r, -4, 4);
      final v = frPow(a, -p) + fi(q);
      return _frQ(r, '함수 ${expFn(a, p, q)}의 그래프가 y축과 만나는 점의 y좌표는?', v, [frPow(a, p) + fi(q), frPow(a, -p) - fi(q), fi(1 + q)],
          'x = 0을 넣으면 ${pw(a, -p)}${tail(q)} = ${eyo(v.text)}.');
  }
}

final ElemTree _h2ExpLog7 = manuscriptTree(
  id: '고2-지수로-07',
  title: '지수함수 ② 평행이동과 대칭이동 (q, p 따로)',
  codes: _codes4,
  summary: 'y = a^{x−p} + q는 y = aˣ를 x축의 방향으로 p만큼, y축의 방향으로 q만큼 평행이동한 그래프예요. '
      '점 (p, 1 + q)를 지나고 점근선은 y = q, 치역은 {y | y > q}예요. x축 대칭은 y 대신 −y, y축 대칭은 x 대신 −x를 넣어요.',
  legacy: const ['H-FN-35', 'H-FN-45'],
  stages: [
    stage('고2-지수로-07', 'check', _check, '개념 이해', 30, 'H2-EL-07-K', _t7Check),
    stage('고2-지수로-07', 'compute', _c, '점근선 · 반드시 지나는 점 · 식 정하기 · 옮긴 양', 50, 'H2-EL-07-C', _t7Calc),
    stage('고2-지수로-07', 'compute2', _c, '지나지 않는 사분면 · 대칭이동 후 평행이동 · y절편', 70, 'H2-EL-07-D', _t7Deep),
  ],
);

// ── 08 로그함수 ① 기본형 y = log_{a} x ──

const List<_Fact> _t8Facts = [
  ('로그함수 y = log_{a} x의 정의역은 실수 전체의 집합이다.', false, '진수 조건 때문에 정의역은 {x | x > 0}이에요. 치역이 실수 전체의 집합이에요.'),
  ('로그함수 y = log_{a} x의 치역은 실수 전체의 집합이다.', true, 'y값은 한없이 작은 값부터 한없이 큰 값까지 모두 나와요.'),
  ('함수 y = log_{a} x의 그래프는 점 (1, 0)을 지나고 점근선은 y축이다.', true, 'log_{a} 1 = 0이고, x가 0에 가까워지면 그래프가 y축에 한없이 가까워져요.'),
  ('함수 y = log_{2} x의 그래프는 점 (0, 1)을 지난다.', false, '점 (0, 1)은 지수함수 y = 2ˣ가 지나는 점이에요. 로그함수는 점 (1, 0)을 지나요.'),
  ('두 함수 y = 2ˣ와 y = log_{2} x의 그래프는 직선 y = x에 대하여 대칭이다.', true, '서로 역함수라 직선 y = x에 대하여 대칭이에요.'),
  ('두 함수 y = log_{2} x와 y = log_{1/2} x의 그래프는 x축에 대하여 대칭이다.', true, 'log_{1/2} x = −log_{2} x라 y 대신 −y를 넣은 그래프예요.'),
  ('두 함수 y = log_{3} x와 y = log_{1/3} x의 그래프는 y축에 대하여 대칭이다.', false, 'log_{1/3} x = −log_{3} x라 x축에 대하여 대칭이에요.'),
  ('함수 y = log_{1/3} x는 x의 값이 증가하면 y의 값도 증가한다.', false, '밑이 0과 1 사이라 감소함수예요.'),
  ('함수 y = log_{5} x는 x의 값이 증가하면 y의 값도 증가한다.', true, '밑이 1보다 크면 증가함수예요.'),
  ('함수 y = log_{2} x의 그래프의 점근선은 x축이다.', false, 'x가 0에 가까워지면 y가 한없이 작아지며 y축에 다가가요. 점근선은 y축(x = 0)이에요.'),
  ('함수 y = 3ˣ의 역함수는 y = log_{3} x이다.', true, 'x = 3ʸ을 y에 대하여 풀면 y = log_{3} x예요.'),
  ('x > 1일 때 log_{2} x < log_{4} x이다.', false, 'x > 1에서는 밑이 작은 y = log_{2} x가 위에 있어요. 예를 들어 log_{2} 16 = 4, log_{4} 16 = 2예요.'),
];

/// y = log_{a} x가 점 (aᵏ, k)를 지나는지 O/X.
ElemProblem _e8PointOx(Random r) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(5, 1), Fr.c(1, 2), Fr.c(1, 3)]);
  final k = rnd(r, -2, 3);
  final x = frPow(a, k);
  if (!_small(x)) return _e8PointOx(r);
  final truth = r.nextBool();
  final shown = truth ? k : pick(r, [k + 1, k - 1, -k].where((w) => w != k).toList());
  return h1Ox('함수 y = ${lg(a, 'x')}의 그래프는 점 ${_ptEul(x.text, numText(shown))} 지난다.', truth,
      '${_pw1(a, k)} = ${eira(x.text)} ${lg(a, x.text)} = ${eyo(numText(k))}.');
}

/// 밑으로 증가 · 감소 O/X(로그).
ElemProblem _e8IncOx(Random r) {
  final a = pick(r, _expBases);
  final inc = _inc(a);
  final truth = r.nextBool();
  final claimInc = truth ? inc : !inc;
  return h1Ox('함수 y = ${lg(a, 'x')}는 x의 값이 증가하면 ${claimInc ? 'y의 값도 증가한다' : 'y의 값은 감소한다'}.', truth,
      '밑이 ${ero(a.text)} ${inc ? '1보다 커서 증가함수' : '0과 1 사이라 감소함수'}예요.');
}

/// 역함수 · 대칭 · 성질 고르기.
ElemProblem _e8Choice(Random r) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(5, 1), Fr.c(1, 2), Fr.c(1, 3)]);
  final inv = fi(1) / a;
  final f = 'y = ${lg(a, 'x')}';
  switch (r.nextInt(4)) {
    case 0:
      final ans = 'y = ${lg(a, 'x')}';
      return h1Choice(r, '함수 y = ${_ax(a)}의 역함수는?', ans, ['y = ${lg('x', a.text)}', 'y = ${_ax(inv)}', 'y = ${lg(inv, 'x')}', 'y = −${_ax(a)}', 'y = ${lg(a, '(−x)')}'],
          'x와 y를 바꾼 x = ${pw(a, 'y')}를 y에 대하여 풀면 ${eyo(ans)}.');
    case 1:
      final ans = 'y = ${lg(inv, 'x')}';
      return h1Choice(r, '함수 $f의 그래프와 x축에 대하여 대칭인 그래프의 식은?', ans, ['y = ${lg(a, '(−x)')}', 'y = ${_ax(a)}', 'y = ${lg(a, 'x')} − 1', 'y = ${_ax(inv)}', 'y = −${lg(inv, 'x')}'],
          'y 대신 −y를 넣으면 y = −${lg(a, 'x')} = ${eyo(lg(inv, 'x'))}.');
    case 2:
      return h1Choice(r, '함수 $f의 정의역은?', '{x | x > 0}', ['실수 전체의 집합', '{x | x > 1}', '{x | x ≥ 0}', '{x | x < 0}'],
          '진수 x가 양수여야 해서 정의역은 {x | x > 0}이에요.');
    default:
      return h1Choice(r, '함수 $f의 그래프가 반드시 지나는 점은?', '(1, 0)', ['(0, 1)', '(0, 0)', '(1, 1)', '(${a.text}, 0)', '(−1, 0)'],
          '${lg(a, '1')} = 0이라 점 (1, 0)을 지나요.');
  }
}

ElemProblem _t8Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t8Facts),
      1 => _e8PointOx(r),
      2 => _e8Choice(r),
      3 => _e8IncOx(r),
      _ => _e8Choice(r),
    };

ElemProblem _t8Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      // log_{a} N의 값.
      final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(5, 1), Fr.c(1, 2), Fr.c(1, 3)]);
      final k = nz(r, -3, 4);
      final x = frPow(a, k);
      if (!_small(x, 260)) return _t8Calc(r, i);
      return _sq(r, 'f(x) = ${lg(a, 'x')}일 때, f(${x.text})의 값은?', k, '${_pw1(a, k)} = ${eira(x.text)} ${lg(a, x.text)} = ${eyo(numText(k))}.');
    case 1:
      // 지나는 점 (k, m)의 k.
      final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(1, 2), Fr.c(1, 3)]);
      final m = nz(r, -3, 4);
      final x = frPow(a, m);
      if (!_small(x, 260)) return _t8Calc(r, i);
      return _frQ(r, '함수 y = ${lg(a, 'x')}의 그래프가 점 ${_ptEul('k', numText(m))} 지날 때, k의 값은?', x, [fi(1) / x, a * fi(m), x * a],
          '${lg(a, 'k')} = ${eira(numText(m))} k = ${_pw1(a, m)} = ${eyo(x.text)}.');
    case 2:
      // 지나는 점으로 밑 구하기.
      final a = pick(r, _cleanBases);
      final k = pick(r, const [-2, -1, 2, 3]);
      final x = frPow(a, k);
      if (!_small(x)) return _t8Calc(r, i);
      return _frQ(r, '함수 y = ${lg('a', 'x')}의 그래프가 점 ${_ptEul(x.text, numText(k))} 지날 때, a의 값은? (단, a > 0, a ≠ 1)', a, [fi(1) / a, x, a * fi(2), a + fi(1)],
          '${lg('a', x.text)} = ${eira(numText(k))} ${_pw1('a', k)} = ${eyo(x.text)}. a > 0이라 a = ${eyo(a.text)}.');
    default:
      // 같은 x에서 두 로그의 차.
      final (b, e) = pick(r, const [(2, 2), (2, 3), (3, 2), (2, 4)]);
      final c = powInt(b, e);
      final m = rnd(r, 1, 3);
      final x = powInt(c, m);
      if (x > 300) return _t8Calc(r, i);
      final d = m * e - m;
      return numQ('x = $x일 때, 두 함수 y = ${lg(b, 'x')}와 y = ${lg(c, 'x')}의 함숫값의 차는?', d,
          '${lg(b, '$x')} = ${ego('${m * e}')} ${lg(c, '$x')} = ${eira('$m')} 차는 ${eyo('$d')}.');
  }
}

ElemProblem _t8Deep(Random r, int i) {
  switch (i % 3) {
    case 0:
      // 역함수 값.
      final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 2), Fr.c(1, 3)]);
      final k = nz(r, -3, 4);
      final v = frPow(a, k);
      if (!_small(v)) return _t8Deep(r, i);
      return _sq(r, '함수 f(x) = ${_ax(a)}의 역함수를 g(x)라 할 때, g(${v.text})의 값은?', k,
          'g(x) = ${eyo(lg(a, 'x'))}. ${_pw1(a, k)} = ${eira(v.text)} g(${v.text}) = ${eyo(numText(k))}.');
    case 1:
      // 직선 y = x에 대하여 대칭인 그래프 위의 점.
      final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(4, 1), Fr.c(1, 2), Fr.c(1, 3)]);
      final k = nz(r, -3, 3);
      final v = frPow(a, k);
      if (!_small(v)) return _t8Deep(r, i);
      return _frQ(r, '함수 y = ${lg(a, 'x')}의 그래프와 직선 y = x에 대하여 대칭인 그래프가 점 (${numText(k)}, m)을 지날 때, m의 값은?', v, [fi(1) / v, v * a, -v],
          '직선 y = x에 대하여 대칭인 그래프는 역함수 y = ${eyo(_ax(a))}. x = ${eeul(numText(k))} 넣으면 m = ${_pw1(a, k)} = ${eyo(v.text)}.');
    default:
      // 그래프 위 두 점의 y좌표의 차.
      final b = pick(r, const [2, 3]);
      final s = rnd(r, 0, 2), t = s + rnd(r, 1, 3);
      if (powInt(b, t) > 100) return _t8Deep(r, i);
      final xs = powInt(b, s), xt = powInt(b, t);
      return numQ('함수 y = ${lg(b, 'x')}의 그래프 위의 두 점 A, B의 x좌표가 각각 $xs, $xt일 때, 두 점의 y좌표의 차는?', t - s,
          '${lg(b, '$xs')} = ${ego('$s')} ${lg(b, '$xt')} = ${eira('$t')} 차는 ${eyo('${t - s}')}.');
  }
}

final ElemTree _h2ExpLog8 = manuscriptTree(
  id: '고2-지수로-08',
  title: '로그함수 ① 기본형 y = log_{a} x',
  codes: _codes4,
  summary: 'y = log_{a} x는 y = aˣ의 역함수라 두 그래프는 직선 y = x에 대하여 대칭이에요. 점 (1, 0)을 지나고 점근선은 y축, '
      '정의역은 {x | x > 0}, 치역은 실수 전체예요. 밑이 1보다 크면 증가, 0과 1 사이면 감소해요.',
  legacy: const ['H-FN-40'],
  stages: [
    stage('고2-지수로-08', 'check', _check, '개념 이해', 30, 'H2-EL-08-K', _t8Check),
    stage('고2-지수로-08', 'compute', _c, '로그함수의 값 · 지나는 점 · 밑 구하기 · 함숫값의 차', 45, 'H2-EL-08-C', _t8Calc),
    stage('고2-지수로-08', 'compute2', _c, '역함수의 값 · y = x 대칭 · 두 점의 y좌표의 차', 60, 'H2-EL-08-D', _t8Deep),
  ],
);

// ── 09 로그함수 ② 평행이동 · 점근선 · 정의역 ──

const List<_Fact> _t9Facts = [
  ('함수 y = log_{3}(x + 2)의 그래프의 점근선은 직선 x = −2이다.', true, 'y = log_{3} x를 x축의 방향으로 −2만큼 평행이동해서 점근선도 x = 0에서 x = −2로 옮겨져요.'),
  ('함수 y = log_{2} x + 3의 그래프의 점근선은 직선 x = 3이다.', false, '위아래로만 옮기면 점근선은 그대로 y축(x = 0)이에요.'),
  ('함수 y = log_{2}(x − 1)의 정의역은 {x | x > 1}이다.', true, '진수 조건 x − 1 > 0에서 x > 1이에요.'),
  ('함수 y = log_{2}(x − 1) + 3의 치역은 {y | y > 3}이다.', false, '로그함수의 치역은 옮겨도 실수 전체의 집합이에요.'),
  ('함수 y = log_{2}(x − 1) + 3의 그래프는 점 (2, 3)을 지난다.', true, '진수가 1이 되는 x = 2에서 y = 0 + 3 = 3이에요.'),
  ('함수 y = log_{3} x − 2의 그래프는 점 (1, 2)를 지난다.', false, 'x = 1이면 y = 0 − 2 = −2예요. 점 (1, −2)를 지나요.'),
  ('함수 y = log_{2}(−x)의 정의역은 {x | x < 0}이다.', true, '진수 −x > 0에서 x < 0이에요.'),
  ('함수 y = log_{2} x의 그래프를 y축에 대하여 대칭이동하면 y = −log_{2} x의 그래프가 된다.', false, 'y축 대칭은 x 대신 −x를 넣어 y = log_{2}(−x)예요. −log_{2} x는 x축 대칭이에요.'),
  ('함수 y = log_{1/2}(x − 3)은 x > 3에서 x의 값이 증가하면 y의 값은 감소한다.', true, '평행이동해도 밑 {1/2}이 정하는 감소는 그대로예요.'),
  ('함수 y = 2^{x−1} + 3의 역함수는 y = log_{2}(x − 3) + 1이다.', true, 'x = 2^{y−1} + 3을 y에 대하여 풀면 y = log_{2}(x − 3) + 1이에요.'),
  ('함수 y = log_{2}(x + 1)의 그래프는 원점을 지나지 않는다.', false, 'x = 0이면 log_{2} 1 = 0이라 원점을 지나요.'),
  ('함수 y = log_{5}(x − 2) + 1의 정의역은 {x | x > 1}이다.', false, '진수 조건 x − 2 > 0에서 정의역은 {x | x > 2}예요. 1은 위로 옮긴 양이에요.'),
];

/// 로그함수의 평행이동 O/X(q만 · p만 · 함께): 점근선 · 지나는 점 · 정의역 · 증가와 감소.
ElemProblem _e9GraphOx(Random r) {
  final a = _base(r);
  final (p, q) = _shiftPQ(r, r.nextInt(3));
  final f = logFn(a, p, q);
  final truth = r.nextBool();
  switch (r.nextInt(4)) {
    case 0:
      final shown = truth ? p : pick(r, [-p, p + 1, if (p != q) q].where((w) => w != p).toList());
      return h1Ox('함수 $f의 그래프의 점근선은 직선 x = ${numText(shown)}이다.', truth,
          '진수 ${ega(xm(p))} 0이 되는 x = ${numText(p)} 쪽에서 그래프가 한없이 내려가거나 올라가요. 점근선은 ${eyo('x = ${numText(p)}')}. 위아래 이동은 점근선을 바꾸지 않아요.');
    case 1:
      final px = truth ? p + 1 : pick(r, [p, p + 2, -p + 1].where((w) => w != p + 1).toList());
      return h1Ox('함수 $f의 그래프는 점 ${_ptEul(numText(px), numText(q))} 지난다.', truth,
          '진수가 1이 되는 x = ${eeul(numText(p + 1))} 넣으면 ${lg(a, '1')}${tail(q)} = ${eira(numText(q))} 점 (${numText(p + 1)}, ${numText(q)})를 지나요.'
              .replaceFirst('(${numText(p + 1)}, ${numText(q)})를', _ptEul(numText(p + 1), numText(q))));
    case 2:
      final shown = truth ? 'x > ${numText(p)}' : pick(r, ['x < ${numText(p)}', 'x > ${numText(-p)}', if (p != q && -p != q) 'x > ${numText(q)}'].where((w) => w != 'x > ${numText(p)}').toList());
      return h1Ox('함수 $f의 정의역은 {x | $shown}이다.', truth,
          '진수 조건 ${xm(p)} > 0에서 정의역은 {x | x > ${numText(p)}}${elBatchim(numText(p)) ? '이에요' : '예요'}.');
    default:
      final inc = _inc(a);
      final claimInc = truth ? inc : !inc;
      return h1Ox('함수 ${een(f)} x > ${numText(p)}에서 x의 값이 증가하면 ${claimInc ? 'y의 값도 증가한다' : 'y의 값은 감소한다'}.', truth,
          '밑이 ${ero(a.text)} ${inc ? '1보다 커서 증가' : '0과 1 사이라 감소'}해요. 평행이동해도 증가 · 감소는 그대로예요.');
  }
}

/// 로그함수의 평행이동 · 대칭이동 결과 고르기.
ElemProblem _e9Move(Random r) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(5, 1)]);
  final inv = fi(1) / a;
  switch (r.nextInt(3)) {
    case 0:
      final (m, n) = _shiftPQ(r, r.nextInt(3));
      final ans = logFn(a, m, n);
      final w = {logFn(a, -m, n), logFn(a, m, -n), logFn(a, -m, -n), logFn(a, n, m), logFn(a, m, n + 1), logFn(a, m + 1, n)}..remove(ans);
      final dir = [if (m != 0) 'x축의 방향으로 ${numText(m)}만큼', if (n != 0) 'y축의 방향으로 ${numText(n)}만큼'].join(', ');
      return h1Choice(r, '함수 y = ${lg(a, 'x')}의 그래프를 $dir 평행이동한 그래프의 식은?', ans, w,
          '${eeul([if (m != 0) 'x 대신 ${xm(m)}', if (n != 0) 'y 대신 ${xm(n, 'y')}'].join(', '))} 넣어요. 정리하면 ${eyo(ans)}.');
    case 1:
      final ans = 'y = ${lg(a, '(−x)')}';
      return h1Choice(r, '함수 y = ${lg(a, 'x')}의 그래프를 y축에 대하여 대칭이동한 그래프의 식은?', ans,
          ['y = −${lg(a, 'x')}', 'y = ${lg(inv, 'x')}', 'y = −${lg(a, '(−x)')}', 'y = ${_ax(a)}', 'y = ${lg(a, 'x')} − 1'],
          'y축 대칭은 x 대신 −x를 넣어요. 답은 ${eyo(ans)}.');
    default:
      final ans = 'y = ${lg(inv, 'x')}';
      return h1Choice(r, '함수 y = ${lg(a, 'x')}의 그래프를 x축에 대하여 대칭이동한 그래프의 식은?', ans,
          ['y = ${lg(a, '(−x)')}', 'y = −${lg(a, '(−x)')}', 'y = ${_ax(a)}', 'y = ${lg(a, 'x')} − 1', 'y = ${_ax(inv)}'],
          'y 대신 −y를 넣으면 y = −${lg(a, 'x')} = ${eyo(lg(inv, 'x'))}.');
  }
}

/// 정의역 고르기.
ElemProblem _e9DomainChoice(Random r) {
  final a = _base(r);
  final (p, q) = _shiftPQ(r, 1 + r.nextInt(2));
  final ans = '{x | x > ${numText(p)}}';
  final w = {'{x | x > ${numText(-p)}}', '{x | x < ${numText(p)}}', '{x | x > ${numText(q)}}', '{x | x > ${numText(p + 1)}}', '실수 전체의 집합'}..remove(ans);
  return h1Choice(r, '함수 ${logFn(a, p, q)}의 정의역은?', ans, w, '진수 조건 ${xm(p)} > 0에서 x > ${eyo(numText(p))}.');
}

ElemProblem _t9Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t9Facts),
      1 => _e9GraphOx(r),
      2 => _e9Move(r),
      3 => _e9GraphOx(r),
      _ => _e9DomainChoice(r),
    };

/// 점근선과 지나는 점으로 상수 구하기(로그).
ElemProblem _logParamQ(Random r) {
  final a = pick(r, const [2, 3]);
  final p = rnd(r, -3, 3), q = rnd(r, -4, 4);
  final k = rnd(r, 0, 3);
  final x0 = p + powInt(a, k), y0 = k + q;
  return _sq(r, '함수 y = ${lg(a, '(x + m)')} + n의 그래프의 점근선이 직선 x = ${ego(numText(p))} 그래프가 점 ${_ptEul(numText(x0), numText(y0))} 지날 때, 상수 m, n에 대하여 m + n의 값은?',
      -p + q,
      '점근선이 x = −m이라 m = ${numText(-p)}. 점을 넣으면 ${numText(y0)} = ${lg(a, '${powInt(a, k)}')} + n = $k + n이라 n = ${numText(q)}. 그래서 m + n = ${eyo(numText(-p + q))}.');
}

ElemProblem _t9Calc(Random r, int i) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 2), Fr.c(1, 3)]);
  switch (i % 4) {
    case 0:
      final (p, q) = _shiftPQ(r, 1 + r.nextInt(2), lo: -5, hi: 5);
      return _sq(r, '함수 ${logFn(a, p, q)}의 그래프의 점근선이 직선 x = k일 때, k의 값은?', p,
          '진수 ${ega(xm(p))} 0이 되는 x = ${numText(p)}가 점근선이에요. 그래서 k = ${eyo(numText(p))}.'.replaceFirst('${numText(p)}가 점근선', '${ega(numText(p))} 점근선'));
    case 1:
      final (p, q) = _shiftPQ(r, r.nextInt(3), lo: -4, hi: 4);
      return _sq(r, '함수 ${logFn(a, p, q)}의 그래프가 반드시 지나는 점의 좌표를 (m, n)이라 할 때, m + n의 값은?', p + 1 + q,
          '진수가 1이 되는 x = ${numText(p + 1)}에서 y = ${eira(numText(q))} m + n = ${eyo(numText(p + 1 + q))}.');
    case 2:
      return r.nextBool() ? _logFigQ(r) : _logParamQ(r);
    default:
      final (p, q) = _shiftPQ(r, 1 + r.nextInt(2), lo: -5, hi: 5);
      return _sq(r, '함수 ${logFn(a, p, q)}의 정의역에 속하는 가장 작은 정수는?', p + 1,
          '진수 조건 ${xm(p)} > 0에서 x > ${eyo(numText(p))}. 이보다 큰 가장 작은 정수는 ${eyo(numText(p + 1))}.');
  }
}

/// 지수함수의 역함수 값.
ElemProblem _inverseQ(Random r) {
  final a = pick(r, const [2, 3]);
  final p = rnd(r, -3, 3), q = rnd(r, -3, 3);
  final k = rnd(r, 0, 4);
  if (powInt(a, k) > 30) return _inverseQ(r);
  final v = powInt(a, k) + q;
  return _sq(r, '함수 ${expFn(fi(a), p, q, 'f(x) = ')}의 역함수를 g(x)라 할 때, g(${numText(v)})의 값은?', k + p,
      'g(${numText(v)}) = t라 하면 f(t) = ${numText(v)}, 곧 ${pw(a, cl(1, -p, 't'))} = ${eyo('${powInt(a, k)}')}. t − ${numText(p)} = ${eira(numText(k))} t = ${eyo(numText(k + p))}.'
          .replaceAll('− −', '+ ').replaceAll('t − 0 =', 't ='));
}

ElemProblem _t9Deep(Random r, int i) {
  switch (i % 3) {
    case 0:
      return _inverseQ(r);
    case 1:
      // 역함수의 상수: y = a^{x−p} + q ↔ y = log_{a}(x − q) + p.
      final a = pick(r, const [2, 3, 5]);
      final (p, q) = _shiftPQ(r, 2);
      return _sq(r, '함수 ${expFn(fi(a), p, q)}의 역함수가 y = ${lg(a, '(x + m)')} + n일 때, 상수 m, n에 대하여 m + n의 값은?', -q + p,
          'x와 y를 바꾸면 x = ${pw(a, cl(1, -p, 'y'))}${tail(q)}, 곧 ${xm(q)} = ${pw(a, cl(1, -p, 'y'))}이라 ${eyo('y = ${lg(a, '(${xm(q)})')}${tail(p)}')}. m = ${numText(-q)}, n = ${eira(numText(p))} m + n = ${eyo(numText(-q + p))}.');
    default:
      // 사분면을 지나지 않을 조건(로그).
      final a = pick<int>(r, const [2, 3]);
      final e = rnd(r, 1, 4);
      final pp = powInt(a, e);
      if (pp > 50) return _t9Deep(r, i);
      return _sq(r, '함수 y = ${lg(a, '(x + $pp)')} + k의 그래프가 제4사분면을 지나지 않도록 하는 정수 k의 최솟값은?', -e,
          '증가함수라 x > 0에서 y > ${lg(a, '$pp')} + k = $e + k예요. 제4사분면을 지나지 않으려면 $e + k ≥ 0, 곧 k ≥ −${eyo('$e')}. 정수 k의 최솟값은 −${eyo('$e')}.');
  }
}

final ElemTree _h2ExpLog9 = manuscriptTree(
  id: '고2-지수로-09',
  title: '로그함수 ② 평행이동 · 점근선 · 정의역 (q, p 따로)',
  codes: _codes4,
  summary: 'y = log_{a}(x − p) + q는 y = log_{a} x를 x축의 방향으로 p만큼, y축의 방향으로 q만큼 평행이동한 그래프예요. '
      '점근선은 x = p, 정의역은 진수 조건에서 {x | x > p}, 점 (p + 1, q)를 지나요. 위아래 이동은 점근선을 바꾸지 않아요.',
  legacy: const ['H-FN-41', 'H-FN-45'],
  stages: [
    stage('고2-지수로-09', 'check', _check, '개념 이해', 30, 'H2-EL-09-K', _t9Check),
    stage('고2-지수로-09', 'compute', _c, '점근선 · 반드시 지나는 점 · 식 정하기 · 정의역의 정수', 50, 'H2-EL-09-C', _t9Calc),
    stage('고2-지수로-09', 'compute2', _c, '역함수의 값 · 역함수의 상수 · 지나지 않는 사분면', 70, 'H2-EL-09-D', _t9Deep),
  ],
);

// ── 10 최대 · 최소와 대소 비교 ──

const List<_Fact> _t10Facts = [
  ('a > 1일 때 닫힌구간에서 y = aˣ의 최댓값은 구간의 오른쪽 끝에서 생긴다.', true, '증가함수라 x가 가장 클 때 y가 가장 커요.'),
  ('0 < a < 1일 때 닫힌구간에서 y = log_{a} x의 최댓값은 구간의 오른쪽 끝에서 생긴다.', false, '감소함수라 왼쪽 끝에서 최댓값이 생겨요.'),
  ('0 < a < 1이면 x₁ < x₂일 때 log_{a} x₁ < log_{a} x₂이다. (단, x₁ > 0, x₂ > 0)', false, '밑이 1보다 작으면 감소함수라 log_{a} x₁ > log_{a} x₂예요.'),
  ('2^{1/2} < 2^{2/3}이다.', true, '밑 2가 1보다 크니 지수가 큰 쪽이 커요. {1/2} < {2/3}이에요.'),
  ('({1/3})² < ({1/3})³이다.', false, '밑이 0과 1 사이라 지수가 클수록 작아요. {1/9} > {1/27}이에요.'),
  ('log_{2} 3 < log_{2} 5이다.', true, '밑 2가 1보다 크니 진수가 큰 쪽이 커요.'),
  ('log_{1/2} 3 < log_{1/2} 5이다.', false, '밑이 0과 1 사이라 진수가 클수록 작아요. log_{1/2} 3 > log_{1/2} 5예요.'),
  ('√{2} < ³√{4}이다.', true, '√{2} = 2^{1/2}, ³√{4} = 2^{2/3}이고 {1/2} < {2/3}이에요.'),
  ('log_{4} 9 = log_{2} 3이다.', true, 'log_{4} 9 = {log_{2} 9/log_{2} 4} = {2log_{2} 3/2} = log_{2} 3이에요.'),
  ('2ˣ = t로 치환하면 t의 범위는 실수 전체이다.', false, '2ˣ > 0이라 t > 0이에요. 치환하면 범위부터 구해요.'),
  ('−1 ≤ x ≤ 2일 때 2ˣ = t로 놓으면 {1/2} ≤ t ≤ 4이다.', true, '증가함수라 양 끝 값 2⁻¹ = {1/2}과 2² = 4 사이예요.'),
  ('1 ≤ x ≤ 3에서 y = ({1/2})ˣ의 최솟값은 {1/2}이다.', false, '감소함수라 오른쪽 끝 x = 3에서 최솟값 {1/8}이에요.'),
];

/// 닫힌구간에서의 최대 · 최소(값이 깔끔하도록 끝점의 지수는 정수).
(String, Fr, Fr, String) _extremum(Random r) {
  final a = _base(r);
  final p = rnd(r, -2, 2), q = rnd(r, -3, 3);
  if (r.nextBool()) {
    final s = p + rnd(r, -2, 0), t = s + rnd(r, 1, 3);
    final ys = frPow(a, s - p) + fi(q), yt = frPow(a, t - p) + fi(q);
    final big = ys > yt ? ys : yt, small = ys > yt ? yt : ys;
    return (
      '${numText(s)} ≤ x ≤ ${numText(t)}에서 함수 ${expFn(a, p, q)}',
      big,
      small,
      '밑이 ${ero(a.text)} ${_inc(a) ? '1보다 커서 증가' : '0과 1 사이라 감소'}해요. x = ${numText(s)}일 때 ${ys.text}, x = ${numText(t)}일 때 ${eira(yt.text)} 최댓값 ${big.text}, 최솟값 ${eyo(small.text)}'
    );
  }
  // 로그: 진수 x − p가 a의 거듭제곱인 끝점.
  final ai = a.isInt ? a.n : a.d;
  final e1 = rnd(r, 0, 2), e2 = e1 + rnd(r, 1, 2);
  if (powInt(ai, e2) > 100) return _extremum(r);
  final s = p + powInt(ai, e1), t = p + powInt(ai, e2);
  final ys = fi((_inc(a) ? e1 : -e1) + q), yt = fi((_inc(a) ? e2 : -e2) + q);
  final big = ys > yt ? ys : yt, small = ys > yt ? yt : ys;
  return (
    '${numText(s)} ≤ x ≤ ${numText(t)}에서 함수 ${logFn(a, p, q)}',
    big,
    small,
    '밑이 ${ero(a.text)} ${_inc(a) ? '1보다 커서 증가' : '0과 1 사이라 감소'}해요. x = ${numText(s)}일 때 ${ys.text}, x = ${numText(t)}일 때 ${eira(yt.text)} 최댓값 ${big.text}, 최솟값 ${eyo(small.text)}'
  );
}

ElemProblem _extremumQ(Random r, {required bool choice}) {
  final (dom, big, small, why) = _extremum(r);
  final ask = r.nextInt(3);
  final v = switch (ask) { 0 => big, 1 => small, _ => big + small };
  final what = switch (ask) { 0 => '최댓값은?', 1 => '최솟값은?', _ => '최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?' };
  final wrong = [big, small, big + small, big - small]..removeWhere((e) => e == v);
  final w2 = ask == 2 ? '$why. M + m = ${eyo(v.text)}.' : '$why.';
  if (choice) return _ascFr(r, '$dom의 $what', v, wrong, w2);
  return _frQ(r, '$dom의 $what', v, wrong, w2);
}

/// t = aˣ 치환 최대 · 최소: y = 4ˣ − 2^{x+s} + c.
ElemProblem _subQ(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final s = rnd(r, 1, 3);
  final c = rnd(r, -5, 8);
  final x1 = rnd(r, 0, 1), x2 = x1 + rnd(r, 1, 2);
  if (powInt(b, x2) > 30) return _subQ(r);
  final t1 = powInt(b, x1), t2 = powInt(b, x2);
  final bs = powInt(b, s);
  Fr f(Fr t) => t * t - fi(bs) * t + fi(c);
  final vt = Fr(bs, 2);
  final cands = [fi(t1), fi(t2), if (vt >= fi(t1) && vt <= fi(t2)) vt];
  final vals = cands.map(f).toList()..sort((u, v) => u.compareTo(v));
  final mn = vals.first, mx = vals.last;
  final sum = mx + mn;
  final bb = powInt(b, 2);
  return _frQ(r, '${numText(x1)} ≤ x ≤ ${numText(x2)}에서 함수 y = $bbˣ − ${pw(b, 'x+$s')}${tail(c)}의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', sum, _frWrong(sum),
      '$bˣ = t로 놓으면 ${pw(t1, 1)} ≤ t ≤ ${eyo('$t2')}. y = t² − ${bs}t${tail(c)} = ${eyo('(t − ${vt.text})²${(fi(c) - vt * vt).isZero ? '' : (fi(c) - vt * vt).sign < 0 ? ' − ${(vt * vt - fi(c)).text}' : ' + ${(fi(c) - vt * vt).text}'}')}. '
      '${vt >= fi(t1) && vt <= fi(t2) ? '꼭짓점 t = ${eeul(vt.text)} 포함하니 최솟값은 ${eyo(mn.text)}. ' : '꼭짓점 t = ${ega(vt.text)} 범위 밖이라 끝점에서 최대 · 최소예요. '}'
      'M = ${mx.text}, m = ${eira(mn.text)} M + m = ${eyo(sum.text)}.');
}

/// (log_{b} x)² − 2p log_{b} x + q 꼴 최대 · 최소.
ElemProblem _logSubQ(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final u = rnd(r, -2, 1), v = u + rnd(r, 2, 4);
  if (powInt(b, v.abs()) > 100) return _logSubQ(r);
  final p = rnd(r, u, v);
  final q = rnd(r, -3, 6);
  int f(int t) => t * t - 2 * p * t + q;
  final mx = max(f(u), f(v)), mn = f(p);
  String at(int e) => frPow(fi(b), e).text;
  return _sq(r, '${at(u)} ≤ x ≤ ${at(v)}에서 함수 y = (${lg(b, 'x')})² ${p == 0 ? '' : (p > 0 ? '− ${2 * p}${lg(b, 'x')} ' : '+ ${-2 * p}${lg(b, 'x')} ')}${q == 0 ? '' : (q > 0 ? '+ $q' : '− ${-q}')}의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?'
          .replaceAll('  ', ' ').replaceAll(' 의', '의'),
      mx + mn,
      '${lg(b, 'x')} = t로 놓으면 ${numText(u)} ≤ t ≤ ${eyo(numText(v))}. y = ${p == 0 ? 't²' : '(t − ${numText(p)})²'}${q - p * p == 0 ? '' : ' + ${numText(q - p * p)}'} 꼴이라 t = ${numText(p)}에서 최솟값 ${numText(mn)}, 끝점 중 꼭짓점에서 더 먼 쪽에서 최댓값 ${eyo(numText(mx))}. M + m = ${eyo(numText(mx + mn))}.'
          .replaceAll('t − 0', 't').replaceAll('t − −', 't + ').replaceAll('+ −', '− '));
}

/// 같은 밑의 두 거듭제곱 · 두 로그의 대소 O/X.
ElemProblem _cmpOx(Random r) {
  final a = pick(r, const [Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 2), Fr.c(1, 3)]);
  final truth = r.nextBool();
  final inc = _inc(a);
  if (r.nextBool()) {
    const exps = [Fr.c(-2, 1), Fr.c(-1, 1), Fr.c(1, 2), Fr.c(2, 3), Fr.c(3, 2), Fr.c(2, 1), Fr.c(3, 1), Fr.c(3, 4)];
    final e1 = pick(r, exps);
    final e2 = pick(r, exps.where((e) => e != e1).toList());
    final lo = e1 < e2 ? e1 : e2, hi = e1 < e2 ? e2 : e1;
    // 「작은 쪽 < 큰 쪽」이 참인 순서로 놓거나(truth) 거꾸로 놓는다.
    final smallE = inc ? lo : hi, bigE = inc ? hi : lo;
    final (l, rr) = truth ? (smallE, bigE) : (bigE, smallE);
    return h1Ox('${pw(a, l)} < ${pw(a, rr)}이다.', truth,
        '밑이 ${ero(a.text)} ${inc ? '1보다 커서 지수가 클수록 커요' : '0과 1 사이라 지수가 클수록 작아요'}. 그래서 ${eyo('${pw(a, smallE)} < ${pw(a, bigE)}')}.');
  }
  final (m, n) = twoOf(r, const [2, 3, 5, 6, 7, 10]);
  final lo = min(m, n), hi = max(m, n);
  final smallX = inc ? lo : hi, bigX = inc ? hi : lo;
  final (l, rr) = truth ? (smallX, bigX) : (bigX, smallX);
  return h1Ox('${lg(a, '$l')} < ${lg(a, '$rr')}이다.', truth,
      '밑이 ${ero(a.text)} ${inc ? '1보다 커서 진수가 클수록 커요' : '0과 1 사이라 진수가 클수록 작아요'}. 그래서 ${eyo('${lg(a, '$smallX')} < ${lg(a, '$bigX')}')}.');
}

const List<String> _orders = ['A < B < C', 'A < C < B', 'B < A < C', 'B < C < A', 'C < A < B', 'C < B < A'];

/// 세 수의 대소: 모두 2의 거듭제곱으로.
ElemProblem _orderPow(Random r) {
  while (true) {
    final forms = <(String, Fr)>[];
    final used = <Fr>{};
    var guard = 0;
    while (forms.length < 3 && guard++ < 50) {
      final kind = r.nextInt(4);
      final (String t, Fr e) = switch (kind) {
        0 => () {
            final n = rnd(r, 2, 5), m = rnd(r, 1, 7);
            return (nrt(n, pw(2, m)), Fr(m, n));
          }(),
        1 => () {
            final n = rnd(r, 2, 4), m = rnd(r, 1, 3);
            return (nrt(n, '${powInt(4, m)}'), Fr(2 * m, n));
          }(),
        2 => () {
            final e = Fr(rnd(r, -5, -1), rnd(r, 2, 4));
            return (pw(Fr(1, 2), e), -e);
          }(),
        _ => () {
            final e = Fr(rnd(r, 1, 5), rnd(r, 2, 5));
            return (pw(8, e), e * fi(3));
          }(),
      };
      if (e.isInt && r.nextBool()) continue;
      if (used.any((u) => u == e)) continue;
      used.add(e);
      forms.add((t, e));
    }
    if (forms.length < 3) continue;
    final labels = ['A', 'B', 'C'];
    final idx = [0, 1, 2]..sort((x, y) => forms[x].$2.compareTo(forms[y].$2));
    final ans = idx.map((k) => labels[k]).join(' < ');
    return h1Choice(r, '세 수 A = ${forms[0].$1}, B = ${forms[1].$1}, C = ${forms[2].$1}의 대소 관계로 옳은 것은?', ans, _orders.where((o) => o != ans),
        '모두 밑이 2인 거듭제곱으로 바꿔요. A = ${pw(2, forms[0].$2)}, B = ${pw(2, forms[1].$2)}, C = ${pw(2, forms[2].$2)}이고, 밑이 1보다 크면 지수가 클수록 커요. 그래서 ${eyo(ans)}.');
  }
}

/// 세 로그의 대소: 모두 밑이 2(또는 3)인 로그로.
ElemProblem _orderLog(Random r) {
  final b = pick(r, const [2, 3]);
  while (true) {
    final forms = <(String, int)>[];
    final used = <int>{};
    var guard = 0;
    while (forms.length < 3 && guard++ < 50) {
      final n = rnd(r, 2, 12);
      if (logInt(b, n) != null && r.nextBool()) continue;
      if (used.contains(n)) continue;
      // 같은 값을 세 꼴로: log_{b} n, log_{b²} n², 정수 k = log_{b} bᵏ.
      final k = logInt(b, n);
      final (String t, int v) = switch (r.nextInt(3)) {
        0 => (lg(b, '$n'), n),
        1 => n * n <= 150 ? (lg(b * b, '${n * n}'), n) : (lg(b, '$n'), n),
        _ => k != null ? ('$k', n) : (lg(b, '$n'), n),
      };
      used.add(v);
      forms.add((t, v));
    }
    if (forms.length < 3) continue;
    final labels = ['A', 'B', 'C'];
    final idx = [0, 1, 2]..sort((x, y) => forms[x].$2.compareTo(forms[y].$2));
    final ans = idx.map((k) => labels[k]).join(' < ');
    return h1Choice(r, '세 수 A = ${forms[0].$1}, B = ${forms[1].$1}, C = ${forms[2].$1}의 대소 관계로 옳은 것은?', ans, _orders.where((o) => o != ans),
        '모두 밑이 $b인 로그로 바꾸면 A = ${lg(b, '${forms[0].$2}')}, B = ${lg(b, '${forms[1].$2}')}, C = ${eyo(lg(b, '${forms[2].$2}'))}. 밑이 1보다 크니 진수가 클수록 커요. 그래서 ${eyo(ans)}.');
  }
}

/// 직선 y = k와 두 곡선의 교점 사이 거리.
ElemProblem _meetDist(Random r) {
  if (r.nextBool()) {
    final (i1, j1) = twoDistinct(r, 1, 3);
    final small = min(i1, j1), large = max(i1, j1);
    final m = pick(r, [for (var v = 1; v <= 12; v++) if (v % (small * large) == 0 || (v % large == 0)) v]);
    final d = Fr(m, small) - Fr(m, large);
    return _frQ(r, '직선 y = ${pw(2, m)}이 두 곡선 y = ${powInt(2, small)}ˣ, y = ${powInt(2, large)}ˣ과 만나는 점을 각각 A, B라 할 때, 선분 AB의 길이는?'
            .replaceFirst('${pw(2, m)}이', ega(pw(2, m))).replaceFirst('${powInt(2, large)}ˣ과', '${powInt(2, large)}ˣ와'),
        d, [Fr(m, small), Fr(m, large), d * fi(2), d + fi(1)],
        '${small == 1 ? '' : '${powInt(2, small)}ˣ = ${pw(2, '${small}x')}, '}${powInt(2, large)}ˣ = ${pw(2, '${large}x')}이에요. ${small == 1 ? '2ˣ = ${pw(2, m)}에서 x = $m' : '${small}x = $m에서 x = ${Fr(m, small).text}'}, ${large}x = $m에서 x = ${eira(Fr(m, large).text)} '
        'AB = ${Fr(m, small).text} − ${Fr(m, large).text} = ${eyo(d.text)}.');
  }
  final k = rnd(r, 1, 4);
  final b = pick<int>(r, const [2, 3]);
  final d = powInt(b * b, k) - powInt(b, k);
  return numQ('직선 y = ${ega('$k')} 두 곡선 y = ${lg(b, 'x')}, y = ${lg(b * b, 'x')}와 만나는 점을 각각 A, B라 할 때, 선분 AB의 길이는?', d,
      '${lg(b, 'x')} = $k에서 x = ${eyo('${powInt(b, k)}')}. ${lg(b * b, 'x')} = $k에서 x = ${pw(b * b, k)} = ${eira('${powInt(b * b, k)}')} AB = ${powInt(b * b, k)} − ${powInt(b, k)} = ${eyo('$d')}.');
}

// ───────────────────────── 그래프 문항(모의고사형 그림) ─────────────────────────
// 문제 그림에는 문제 글에 나온 것(곡선 · 점선 점근선 · 이름 붙은 점 · 곡선 이름)만 그린다.
// 모눈 · 정수 눈금은 끈다(grid: false) — 그림에서 좌표를 읽어 답을 알 수 없게. 보조선(y = x 등)은 그리지 않는다.

/// 그림 이름표 자리 찾기: 곡선 · 점선 · 점 · 축 · 앞서 놓은 이름표와 겹치지 않으면서 [target] 에 가장 가까운 칸.
/// 글자 폭은 넉넉히(한 글자 ≈ 0.27눈금) 잡는다. [obstacles] 는 피할 점들(곡선 위 표본 등).
(String, double, double) _placeLabel(String text, (double, double) target, List<(double, double)> obstacles, List<(String, double, double)> placed) {
  double w(String t) => 0.27 * t.runes.length + 0.3;
  const h = 0.75;
  final obs = [
    ...obstacles,
    for (var t = -5.0; t <= 5.0; t += 0.1) ...[(t, 0.0), (0.0, t)], // 두 축
    (4.8, -0.45), (0.35, 4.8), (-0.35, -0.35), // 축 이름 x · y · O
    for (final (lt, lx, ly) in placed)
      for (var dx = -w(lt) / 2; dx <= w(lt) / 2; dx += 0.2)
        for (var dy = -h / 2; dy <= h / 2; dy += 0.2) (lx + dx, ly + dy),
  ];
  final hw = w(text) / 2 + 0.12, hh = h / 2 + 0.12;
  (double, double)? best;
  var bestD = double.infinity;
  for (var cx = -5.0 + hw; cx <= 5.0 - hw; cx += 0.25) {
    for (var cy = -4.7 + hh; cy <= 4.7 - hh; cy += 0.25) {
      if (obs.any((o) => (o.$1 - cx).abs() < hw && (o.$2 - cy).abs() < hh)) continue;
      final d = (cx - target.$1) * (cx - target.$1) + (cy - target.$2) * (cy - target.$2);
      if (d < bestD) {
        bestD = d;
        best = (cx, cy);
      }
    }
  }
  final (x, y) = best ?? target;
  return (text, (x * 100).round() / 100, (y * 100).round() / 100);
}

/// 곡선 위 표본점(그림 범위 안).
List<(double, double)> _curvePts(double Function(double) f, {double from = -5, double to = 5}) => [
      for (var x = from; x <= to; x += 0.05)
        if (f(x).isFinite && f(x).abs() <= 5.2) (x, f(x)),
    ];

/// 점 이름표(A · B)는 점 오른쪽 위에 붙으므로 그 둘레까지 피한다.
List<(double, double)> _pointZone(num x, num y) => [
      for (var dx = -0.3; dx <= 0.9; dx += 0.2)
        for (var dy = -0.3; dy <= 0.9; dy += 0.2) (x + dx, y + dy),
    ];

/// 위첨자 글자(곡선 이름표용).
String _supTxt(String s) => s.split('').map((c) => const {'x': 'ˣ', '+': '⁺', 'm': 'ᵐ', '−': '⁻'}[c] ?? c).join();

/// 지수함수 y = a^{x+m} + n: 점근선 y = q, 점 A(x₀, y₀) → m + n.
ElemProblem _expFigQ(Random r) {
  while (true) {
    final a = pick<int>(r, const [2, 3]);
    final p = rnd(r, -3, 2), q = rnd(r, -3, 1), k = rnd(r, 1, 2);
    if (q == 0) continue;
    final x0 = p + k, y0 = powInt(a, k) + q;
    if (x0.abs() > 4 || y0.abs() > 4 || x0 == 0 || y0 == 0) continue;
    double f(double x) => pow(a, x - p) + q.toDouble();
    final obs = [..._curvePts(f), for (var t = -5.0; t <= 5.0; t += 0.1) (t, q.toDouble()), ..._pointZone(x0, y0)];
    final asym = _placeLabel('y = ${numText(q)}', (3.6, q - 0.5), obs, const []);
    final xTop = p + log(4.0 - q) / log(a);
    final curve = _placeLabel('y = $a${_supTxt('x+m')} + n', (xTop - 1.8, 4.0), obs, [asym]);
    final figure = ElemPlaneFigure(
      curves: [ElemPlaneCurve.exp(a.toDouble(), p.toDouble(), q.toDouble(), asymptotes: true)],
      points: [('A', x0, y0)],
      grid: false,
      labels: [curve, asym],
    );
    final pt = 'A(${numText(x0)}, ${numText(y0)})';
    return _sq(
        r,
        '그림과 같이 함수 y = ${pw(a, 'x+m')} + n의 그래프의 점근선이 직선 y = ${ego(numText(q))} 그래프가 점 $pt${elBatchim(pt) ? '을' : '를'} 지날 때, 상수 m, n에 대하여 m + n의 값은?',
        -p + q,
        '점근선이 y = ${eira(numText(q))} n = ${numText(q)}. 점 A를 넣으면 ${pw(a, '${numText(x0)}+m')} = ${numText(y0)} − (${numText(q)}) = ${eira('${powInt(a, k)}')} ${numText(x0)} + m = $k, m = ${numText(-p)}. 그래서 m + n = ${eyo(numText(-p + q))}.'
            .replaceAll('+−', '−'),
        figure: figure);
  }
}

/// 로그함수 y = log_{a}(x + m) + n: 점근선 x = p, 점 A(x₀, y₀) → m + n.
ElemProblem _logFigQ(Random r) {
  while (true) {
    final a = pick<int>(r, const [2, 3]);
    final p = rnd(r, -3, 1), q = rnd(r, -2, 2), k = rnd(r, 0, 2);
    if (p == 0) continue;
    final x0 = p + powInt(a, k), y0 = k + q;
    if (x0.abs() > 4 || y0.abs() > 4 || x0 == 0 || y0 == 0 || x0 == p) continue;
    double f(double x) => x <= p ? double.nan : log(x - p) / log(a) + q;
    final obs = [..._curvePts(f, from: p + 0.001), for (var t = -5.0; t <= 5.0; t += 0.1) (p.toDouble(), t), ..._pointZone(x0, y0)];
    final asym = _placeLabel('x = ${numText(p)}', (p + 0.9, -4.2), obs, const []);
    final curve = _placeLabel('y = log${a == 2 ? '₂' : '₃'}(x + m) + n', (3.0, f(4.5) + 1.0), obs, [asym]);
    final figure = ElemPlaneFigure(
      curves: [ElemPlaneCurve.log(a.toDouble(), p.toDouble(), q.toDouble(), asymptotes: true)],
      points: [('A', x0, y0)],
      grid: false,
      labels: [curve, asym],
    );
    final pt = 'A(${numText(x0)}, ${numText(y0)})';
    return _sq(
        r,
        '그림과 같이 함수 y = ${lg(a, '(x + m)')} + n의 그래프의 점근선이 직선 x = ${ego(numText(p))} 그래프가 점 $pt${elBatchim(pt) ? '을' : '를'} 지날 때, 상수 m, n에 대하여 m + n의 값은?',
        -p + q,
        '점근선이 x = −m이라 m = ${numText(-p)}. 점 A를 넣으면 ${numText(y0)} = ${lg(a, '${powInt(a, k)}')} + n = $k + n이라 n = ${numText(q)}. 그래서 m + n = ${eyo(numText(-p + q))}.',
        figure: figure);
  }
}

/// 역함수 관계 y = aˣ · y = log_{a} x 와 직선 y = −x + k: 두 교점 A, B는 직선 y = x에 대하여 대칭.
ElemProblem _symFigQ(Random r) {
  final a = pick<int>(r, const [2, 3]);
  final t = a == 2 ? rnd(r, 0, 2) : rnd(r, 0, 1);
  final ya = powInt(a, t), k = t + ya;
  final lgName = 'log${a == 2 ? '₂' : '₃'} x';
  final obs = [
    ..._curvePts((x) => pow(a, x).toDouble()),
    ..._curvePts((x) => x <= 0 ? double.nan : log(x) / log(a), from: 0.001),
    ..._curvePts((x) => k - x),
    ..._pointZone(t, ya),
    ..._pointZone(ya, t),
  ];
  final l1 = _placeLabel('y = $aˣ', (log(4.2) / log(a) - 1.3, 4.2), obs, const []);
  final l2 = _placeLabel('y = $lgName', (4.0, log(4.0) / log(a) + 0.8), obs, [l1]);
  final labels = [l1, l2];
  final figure = ElemPlaneFigure(
    curves: [
      ElemPlaneCurve.exp(a.toDouble(), 0, 0),
      ElemPlaneCurve.log(a.toDouble(), 0, 0),
    ],
    lines: [(-1, k.toDouble())],
    points: [('A', t, ya), ('B', ya, t)],
    grid: false,
    labels: labels,
  );
  final lead = '그림과 같이 직선 y = −x + $k${elBatchim('$k') ? '이' : '가'} 두 곡선 y = ${pw(a, 'x')}, y = ${lg(a, 'x')}와 만나는 점을 각각 A, B라 하자. 점 A의 x좌표가 $t일 때,';
  final why0 = '두 곡선은 서로 역함수라 직선 y = x에 대하여 대칭이고, 직선 y = −x + $k도 y = x에 대하여 대칭이에요. 그래서 A(${numText(t)}, $ya)이면 ${eyo('B($ya, ${numText(t)})')}.';
  switch (r.nextInt(3)) {
    case 0:
      final d = (ya - t).abs();
      final ans = d == 1 ? '√{2}' : '$d√{2}';
      // 수 보기는 작은 값부터(2026-12-04). 보기 고르기 · 난수 흐름은 예전 그대로 두고 값 순서로만 다시 놓는다.
      final picked = h1Choice(r, '$lead 선분 AB의 길이는?', ans, [for (final w in ['√{2}', '2√{2}', '3√{2}', '2', '4', '2√{3}', '√{3}']) if (w != ans) w],
          '$why0 AB = ${t == 0 ? '√{$ya² + $ya²}' : '√{($ya − $t)² + ($t − $ya)²}'} = ${eyo(ans)}.',
          figure: figure);
      double rootVal(String w) {
        final m = RegExp(r'^(\d*)√\{(\d+)\}$').firstMatch(w);
        return m == null ? double.parse(w) : (m[1]!.isEmpty ? 1 : int.parse(m[1]!)) * sqrt(int.parse(m[2]!));
      }
      return h1Fixed(picked.prompt, picked.answer, [...picked.choices!]..sort((u, v) => rootVal(u).compareTo(rootVal(v))), picked.explanation,
          figure: figure);
    case 1:
      final area = Fr(ya * ya - t * t, 2);
      return _frQ(r, '$lead 삼각형 OAB의 넓이는? (단, O는 원점이다.)', area, [area + Fr(1, 2), area + fi(1), area * fi(2), area + fi(2), area * fi(3)],
          '$why0 넓이는 {1/2} × |${numText(t)} × ${numText(t)} − $ya × $ya| = ${eyo(area.text)}.',
          figure: figure);
    default:
      return numQ('$lead 두 점 A, B의 x좌표의 합은?', t + ya, '$why0 x좌표의 합은 ${numText(t)} + $ya = ${eyo('${t + ya}')}.', figure: figure);
  }
}

ElemProblem _t10Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t10Facts),
      1 => _extremumQ(r, choice: true),
      2 => _cmpOx(r),
      3 => _orderPow(r),
      _ => _cmpOx(r),
    };

ElemProblem _t10Calc(Random r, int i) => switch (i % 4) {
      0 => _extremumQ(r, choice: false),
      1 => _subQ(r),
      2 => _logSubQ(r),
      _ => _extremumQ(r, choice: false),
    };

ElemProblem _t10Deep(Random r, int i) => switch (i % 3) {
      0 => _orderPow(r),
      // 모의고사형 그림 문항: 역함수 대칭과 직선의 교점(그림) · 교점 사이 거리(글).
      1 => r.nextBool() ? _symFigQ(r) : _meetDist(r),
      _ => _orderLog(r),
    };

final ElemTree _h2ExpLog10 = manuscriptTree(
  id: '고2-지수로-10',
  title: '지수 · 로그함수의 최대 · 최소와 대소 비교',
  codes: _codes4,
  summary: '늘 증가하거나 늘 감소하는 함수라 닫힌구간에서는 양 끝점에서 최대 · 최소가 나와요. 복잡한 꼴은 2ˣ = t, log_{2} x = t로 '
      '치환하고 t의 범위부터 구해요. 대소 비교는 밑을 맞춘 뒤 밑이 1보다 큰지 작은지 확인해요.',
  legacy: const ['H-FN-44', 'H-FN-42'],
  stages: [
    stage('고2-지수로-10', 'check', _check, '개념 이해', 30, 'H2-EL-10-K', _t10Check),
    stage('고2-지수로-10', 'compute', _c, '끝점에서의 최대 · 최소 · 지수 치환 · 로그 치환', 50, 'H2-EL-10-C', _t10Calc),
    stage('고2-지수로-10', 'compute2', _c, '거듭제곱의 대소 · 교점 사이 거리 · 로그의 대소', 70, 'H2-EL-10-D', _t10Deep),
  ],
);

// ───────────────────────── 05 지수 · 로그 방정식과 부등식 ─────────────────────────

String _pm(int c) => c == 0 ? '' : (c > 0 ? ' + $c' : ' − ${-c}');

String _cx(int c, String v) {
  // 숫자 밑 거듭제곱(3^{x}) 앞의 계수는 × 로 떼어 써요(23^{x} 오독 방지).
  final sep = RegExp(r'^[0-9(]').hasMatch(v) ? ' × ' : '';
  return c == 0 ? '' : (c == 1 ? ' + $v' : (c == -1 ? ' − $v' : (c > 0 ? ' + $c$sep$v' : ' − ${-c}$sep$v')));
}

const List<_Fact> _t5Facts = [
  ('a^{x₁} = a^{x₂}이면 x₁ = x₂이다. (단, a > 0, a ≠ 1)', true, '지수함수는 일대일함수라 값이 같으면 지수가 같아요.'),
  ('0 < a < 1일 때 x₁ < x₂이면 a^{x₁} < a^{x₂}이다.', false, '밑이 1보다 작으면 감소하는 함수라 x₁ < x₂이면 a^{x₁} > a^{x₂}예요. 부등호 방향이 바뀌어요.'),
  ('a > 1일 때 0 < x₁ < x₂이면 log_{a} x₁ < log_{a} x₂이다.', true, '밑이 1보다 크면 증가하는 함수라 부등호 방향이 그대로예요. 진수 조건 x₁ > 0도 함께 챙겨요.'),
  ('로그방정식을 풀어 얻은 값은 진수 조건을 확인하지 않아도 모두 해이다.', false, '식을 정리하는 동안 진수 조건이 사라질 수 있어요. 구한 값이 진수를 양수로 만드는지 꼭 확인해요.'),
  ('2ˣ = t로 치환하면 t > 0이다.', true, '지수함수의 값은 늘 양수라 t > 0이라는 조건이 생겨요.'),
  ('log_{2} x = t로 치환하면 t > 0이다.', false, 'log_{2} x는 모든 실수 값을 가질 수 있어요. 치환한 t의 범위는 x의 범위를 보고 정해요.'),
  ('부등식 ({1/2})ˣ > 4의 해는 x < −2이다.', true, '({1/2})ˣ > ({1/2})⁻²에서 밑이 1보다 작아 부등호 방향이 바뀌어 x < −2예요.'),
  ('부등식 log_{1/3} x > 2의 해는 x > {1/9}이다.', false, '밑이 1보다 작아 0 < x < ({1/3})² = {1/9}예요. 진수 조건 x > 0도 함께 써요.'),
  ('방정식 3^{2x} = 27의 해는 x = {3/2}이다.', true, '3^{2x} = 3³에서 2x = 3, x = {3/2}예요.'),
  ('방정식 log_{2}(x − 1) = 3의 해는 x = 7이다.', false, 'x − 1 = 2³ = 8이라 x = 9예요.'),
  ('aˣ = b (a > 0, a ≠ 1, b > 0)의 해는 x = log_{a} b이다.', true, '밑을 맞출 수 없으면 로그의 뜻으로 바로 풀어요.'),
  ('반감기가 T년인 물질의 양은 2T년 후 처음 양의 {1/4}이 된다.', true, 'T년마다 {1/2}배라 2T년 후는 ({1/2})² = {1/4}배예요.'),
];

ElemProblem _dirOx(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final small = r.nextBool();
  final base = small ? Fr(1, b) : fi(b);
  final k = rnd(r, 1, 3);
  final isExp = r.nextBool();
  final truth = r.nextBool();
  if (isExp) {
    final rhs = frPow(base, k);
    final real = small ? 'x < $k' : 'x > $k';
    final wrong = small ? 'x > $k' : 'x < $k';
    return h1Ox('부등식 ${pw(base, 'x')} > ${rhs.text}의 해는 ${truth ? real : wrong}이다.', truth,
        '${rhs.text} = ${eira(pw(base, k))} ${pw(base, 'x')} > ${eyo(pw(base, k))}. 밑이 ${base.text}${small ? '로 1보다 작아 부등호 방향이 바뀌어' : '로 1보다 커서 방향 그대로'} ${eyo(real)}.');
  }
  final v = frPow(base, k);
  final real = small ? '0 < x < ${v.text}' : 'x > ${v.text}';
  final wrong = small ? 'x > ${v.text}' : '0 < x < ${v.text}';
  return h1Ox('부등식 ${lg(base, 'x')} ${small ? '>' : '>'} $k의 해는 ${truth ? real : wrong}이다.', truth,
      '$k = ${ego(lg(base, pw(base, k)))} 밑이 ${base.text}${small ? '로 1보다 작아 부등호 방향이 바뀌어요. 진수 조건 x > 0과 함께' : '로 1보다 커서 방향 그대로예요. 그래서'} ${eyo(real)}.');
}

/// log_b(x − p) + log_b(x − q) = k: 해 x₀, 버리는 근 x₁.
(int, int, int, int, int, int) _logEqData(Random r) {
  while (true) {
    final b = pick<int>(r, const [2, 3]);
    final k = rnd(r, 1, b == 2 ? 4 : 2);
    final n = powInt(b, k);
    final ds = [for (var d = 1; d <= n; d++) if (n % d == 0 && d != n ~/ d) d];
    if (ds.isEmpty) continue;
    final u = pick(r, ds), v = n ~/ u;
    final p = rnd(r, -3, 3);
    final x0 = p + u, q = x0 - v;
    final x1 = p + q - x0;
    return (b, k, p, q, x0, x1);
  }
}

ElemProblem _logDomOx(Random r) {
  final (b, k, p, q, x0, x1) = _logEqData(r);
  final truth = r.nextBool();
  final eq = '${lg(b, xArg(p))} + ${lg(b, xArg(q))} = $k';
  return h1Ox(truth ? '방정식 $eq의 해는 x = ${numText(x0)}뿐이다.' : '방정식 $eq의 해는 x = ${numText(x0)}, x = ${numText(x1)}이다.', truth,
      '${xProd(p, q)} = ${eyo(pw(b, k))}. 정리하면 x = ${numText(x0)} 또는 x = ${eyo(numText(x1))}. 진수 조건 x > ${numText(max(p, q))}을 만족시키는 것은 x = ${numText(x0)}뿐이에요.'
          .replaceFirst('${numText(max(p, q))}을', eeul(numText(max(p, q)))));
}

/// 같은 밑으로 맞추는 지수방정식.
(String, Fr, String) _sameBase(Random r) {
  while (true) {
    final a = pick<int>(r, const [2, 3]);
    final k = pick<int>(r, const [2, 3, -1, -2]);
    if (a == 3 && k.abs() == 3) continue;
    final p = nz(r, -3, 3), q = rnd(r, -4, 4), rr = nz(r, -2, 2), s = rnd(r, -3, 3);
    final den = p - k * rr;
    if (den == 0) continue;
    final x = Fr(k * s - q, den);
    final big = frPow(fi(a), k);
    return (
      '${pw(a, cl(p, q))} = ${pw(big, cl(rr, s))}',
      x,
      '${big.text} = ${eira(pw(a, k))} 오른쪽은 ${pw(a, '${k == -1 ? '−' : numText(k)}(${cl(rr, s)})')}이에요. 지수끼리 같아야 하니 ${poly([p, q])} = ${k == -1 ? '−' : numText(k)}(${poly([rr, s])}), x = ${eyo(x.text)}'
    );
  }
}

/// t = bˣ 치환 방정식: (t − bᵏ)(t + n) = 0, 음수 근은 버린다. 또는 두 양수 근의 x의 합.
ElemProblem _subEq(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final bb = b * b;
  if (r.nextBool()) {
    final k = rnd(r, 0, b == 2 ? 4 : 2);
    final bk = powInt(b, k);
    final n = rnd(r, 1, 6);
    final c = n - bk, d = -n * bk;
    return signedQ(r, '방정식 ${pw(bb, 'x')}${_cx(c, pw(b, 'x'))}${_pm(d)} = 0의 실근은?', k,
        '${pw(b, 'x')} = t (t > 0)로 놓으면 t²${_cx(c, 't')}${_pm(d)} = 0, (t − $bk)(t + $n) = 0이에요. t > 0이라 t = ${eyo('$bk')}. 그래서 x = ${eyo(numText(k))}.'.replaceAll('(t − 1)', '(t − 1)'));
  }
  final (k1, k2) = twoDistinct(r, 0, b == 2 ? 4 : 2);
  final t1 = powInt(b, k1), t2 = powInt(b, k2);
  return signedQ(r, '방정식 ${pw(bb, 'x')} − ${t1 + t2} × ${pw(b, 'x')} + ${t1 * t2} = 0의 두 실근의 합은?', k1 + k2,
      '${pw(b, 'x')} = t로 놓으면 t² − ${t1 + t2}t + ${t1 * t2} = 0이고, 두 근 ${ewa('$t1')} ${een('$t2')} 모두 양수라 두 실근이 있어요. '
          '두 근의 곱이 ${t1 * t2} = ${eira(pw(b, k1 + k2))} ${pw(b, 'x')}끼리의 곱은 지수의 합, 곧 두 실근의 합은 ${eyo(numText(k1 + k2))}.'.replaceAll(pw(b, 0), '1'));
}

/// 밑이 1보다 작은 지수부등식의 정수해 개수.
ElemProblem _expIneqCount(Random r, {required bool choice}) {
  final b = pick<int>(r, const [2, 3]);
  final (m0, n0) = twoDistinct(r, -3, 4);
  final m = min(m0, n0), n = max(m0, n0);
  final strict = r.nextBool();
  final s = m + n, pr = m * n;
  final cnt = strict ? n - m - 1 : n - m + 1;
  if (cnt <= 0) return _expIneqCount(r, choice: choice);
  final rhs = pr == 0 ? '1' : pw(b, pr);
  final lhs = pw(Fr(1, b), s == 0 ? 'x²' : 'x²${s > 0 ? '−' : '+'}${s.abs() == 1 ? '' : s.abs()}x');
  final prompt = '부등식 $lhs ${strict ? '>' : '≥'} $rhs을 만족시키는 정수 x의 개수는?'.replaceFirst('$rhs을', eeul(rhs));
  final why = '좌변은 ${pw(b, s == 0 ? '−x²' : '−x²${s > 0 ? '+' : '−'}${s.abs() == 1 ? '' : s.abs()}x')}이에요. 밑 $b > 1이라 지수끼리 비교하면 '
      '−x² ${s == 0 ? '' : (s > 0 ? '+ ' : '− ')}${s == 0 ? '' : '${s.abs() == 1 ? '' : s.abs()}x '}${strict ? '>' : '≥'} ${numText(pr)}, 곧 (x − ${numText(m)})(x − ${numText(n)}) ${strict ? '<' : '≤'} 0이라 '
      '${numText(m)} ${strict ? '<' : '≤'} x ${strict ? '<' : '≤'} ${eyo(numText(n))}. 정수 x는 ${eyo('$cnt개')}.';
  final w2 = why.replaceAll('x − −', 'x + ').replaceAll('(x − 0)', 'x').replaceAll('  ', ' ');
  if (choice) return intChoice(r, prompt, cnt, w2, extra: [cnt + 1, cnt - 1, cnt + 2]);
  return numQ(prompt, cnt, w2);
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _dirOx(r),
      2 => _logDomOx(r),
      3 => () {
          final (eq, x, why) = _sameBase(r);
          return frChoice(r, '방정식 $eq의 해는?', x, _frWrong(x), '$why.');
        }(),
      _ => _expIneqCount(r, choice: true),
    };

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (eq, x, why) = _sameBase(r);
      return frOrSigned(r, '방정식 $eq의 해는?', x, _frWrong(x), '$why.');
    case 1:
      return _subEq(r);
    case 2:
      final (b, k, p, q, x0, x1) = _logEqData(r);
      return signedQ(r, '방정식 ${lg(b, xArg(p))} + ${lg(b, xArg(q))} = $k의 해는?', x0,
          '로그의 합은 진수의 곱이라 ${xProd(p, q)} = ${eyo(pw(b, k))}. 정리하면 (x − ${numText(x0)})(x − ${numText(x1)}) = 0이에요. '
          '진수 조건 x > ${numText(max(p, q))}에서 x = ${numText(x1)}은 버리고 x = ${eyo(numText(x0))}.'.replaceAll('x − −', 'x + ').replaceAll('(x − 0)', 'x').replaceFirst('${numText(x1)}은', een(numText(x1))));
    default:
      return _expIneqCount(r, choice: false);
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // 로그부등식(진수 조건 포함) 정수해 개수.
      final b = pick<int>(r, const [2, 3]);
      final small = r.nextBool();
      final k = rnd(r, 1, b == 2 ? 5 : 3);
      final p = rnd(r, -3, 3), q = p + rnd(r, 1, 4);
      final n = powInt(b, k);
      final xs = [for (var x = q + 1; x <= q + n + 5; x++) if ((x - p) * (x - q) <= n) x];
      final base = small ? Fr(1, b) : fi(b);
      final ineq = small ? '${lg(base, xArg(p))} + ${lg(base, xArg(q))} ≥ −$k' : '${lg(base, xArg(p))} + ${lg(base, xArg(q))} ≤ $k';
      return numQ('부등식 $ineq을 만족시키는 정수 x의 개수는?'.replaceFirst('$k을', eeul('$k')), xs.length,
          '진수 조건에서 x > ${numText(q)}. ${small ? '밑이 1보다 작아 부등호 방향이 바뀌어 ' : ''}${xProd(p, q)} ≤ ${eyo(pw(b, k))}. '
          '진수 조건과 함께 만족시키는 정수 x는 ${ero(xs.map(numText).join(', '))} ${xs.length}개예요.');
    case 1:
      // 치환 부등식 4ˣ − (2ᵃ + 2ᵇ)2ˣ + 2ᵃ⁺ᵇ < 0.
      final b = pick<int>(r, const [2, 3]);
      final (k1, k2) = twoDistinct(r, 0, b == 2 ? 4 : 2);
      final lo = min(k1, k2), hi = max(k1, k2);
      final t1 = powInt(b, lo), t2 = powInt(b, hi);
      final strict = r.nextBool();
      final cnt = strict ? hi - lo - 1 : hi - lo + 1;
      if (cnt <= 0) return _t5Deep(r, i);
      return numQ('부등식 ${pw(b * b, 'x')} − ${t1 + t2} × ${pw(b, 'x')} + ${t1 * t2} ${strict ? '<' : '≤'} 0을 만족시키는 정수 x의 개수는?', cnt,
          '${pw(b, 'x')} = t (t > 0)로 놓으면 (t − $t1)(t − $t2) ${strict ? '<' : '≤'} 0, 곧 $t1 ${strict ? '<' : '≤'} ${pw(b, 'x')} ${strict ? '<' : '≤'} ${eyo('$t2')}. '
          '밑이 1보다 커서 ${numText(lo)} ${strict ? '<' : '≤'} x ${strict ? '<' : '≤'} ${eira(numText(hi))} 정수 x는 ${eyo('$cnt개')}.');
    case 2:
      // (log_b x)² − (m + n)log_b x + mn = 0의 두 근의 곱.
      final b = pick<int>(r, const [2, 3]);
      final (m, n) = twoDistinct(r, -2, 3);
      final s = m + n, pr = m * n;
      final v = frPow(fi(b), s);
      return frOrSigned(r, '방정식 (${lg(b, 'x')})²${_cx(-s, lg(b, 'x'))}${_pm(pr)} = 0의 두 실근을 α, β라 할 때, αβ의 값은?', v, [frPow(fi(b), pr), fi(s), v * fi(b), frPow(fi(b), -s)],
          '${lg(b, 'x')} = t로 놓으면 t²${_cx(-s, 't')}${_pm(pr)} = 0의 두 근은 ${lg(b, 'α')}, ${lg(b, 'β')}예요. 두 근의 합은 ${lg(b, 'α')} + ${lg(b, 'β')} = ${lg(b, 'αβ')} = ${eira(numText(s))} αβ = ${pw(b, s)} = ${eyo(v.text)}.');
    default:
      switch (r.nextInt(4)) {
        case 0:
          final t = pick<int>(r, const [3, 5, 8, 10, 30]), k = rnd(r, 2, 6);
          return numQ('어떤 방사성 물질의 처음 양을 M₀이라 할 때, t년 후 남은 양은 M = M₀ × ({1/2})^{t/$t}이다. 남은 양이 처음 양의 {1/${powInt(2, k)}}이 되는 것은 몇 년 후인가?', k * t,
              '({1/2})^{t/$t} = {1/${powInt(2, k)}} = ({1/2})${sup(k)}이라 {t/$t} = $k, t = ${eyo('${k * t}')}. 곧 ${k * t}년 후예요.');
        case 1:
          final a = rnd(r, 2, 6), d = rnd(r, 1, 3);
          return numQ('수소 이온 농도가 [H⁺]인 용액의 pH는 pH = −log [H⁺]이다. pH가 $a인 용액 A의 수소 이온 농도는 pH가 ${a + d}인 용액 B의 수소 이온 농도의 몇 배인가?', powInt(10, d),
              '[H⁺] = ${pw(10, '−pH')}이라 A는 ${pw(10, -a)}, B는 ${eyo(pw(10, -(a + d)))}. {${pw(10, -a)}/${pw(10, -(a + d))}} = ${pw(10, d)} = ${powInt(10, d)}배예요.');
        case 2:
          final k = rnd(r, 1, 4);
          return numQ('소리의 세기가 I인 소리의 크기 L(데시벨)은 L = 10log {I/I₀}이다. 소리의 세기가 ${powInt(10, k)}배가 되면 소리의 크기는 몇 데시벨 커지는가? (단, I₀은 상수이다.)', 10 * k,
              'L′ = 10log {${powInt(10, k)}I/I₀} = 10(log ${powInt(10, k)} + log {I/I₀}) = ${10 * k} + L이라 ${10 * k}데시벨 커져요.');
        default:
          final p0 = pick<int>(r, const [100, 200, 500]), c = rnd(r, 2, 5), k = rnd(r, 1, 4);
          final target = p0 * powInt(2, k);
          return numQ('어떤 세균 배양 실험에서 t시간 후 세균의 수가 N = $p0 × ${pw(2, 't/$c')}이다. 세균의 수가 $target이 되는 것은 몇 시간 후인가?'.replaceFirst('$target이', ega('$target')), k * c,
              '$p0 × ${pw(2, 't/$c')} = $target에서 ${pw(2, 't/$c')} = ${powInt(2, k)} = ${eira(pw(2, k))} {t/$c} = $k, t = ${eyo('${k * c}')}. 곧 ${k * c}시간 후예요.');
      }
  }
}

final ElemTree _h2ExpLog5 = manuscriptTree(
  id: '고2-지수로-05',
  title: '지수 · 로그 방정식과 부등식',
  codes: _codes5,
  summary: '밑을 같게 맞추면 지수끼리 · 진수끼리 비교할 수 있어요. 밑이 0과 1 사이이면 부등호 방향이 바뀌고, '
      '치환한 문자의 범위(2ˣ = t이면 t > 0)와 진수 조건을 끝까지 확인해요.',
  legacy: const ['H-FN-36', 'H-FN-43', 'H-FN-44', 'H-FN-46'],
  stages: [
    stage('고2-지수로-05', 'check', _check, '개념 이해', 30, 'H2-EL-05-K', _t5Check),
    stage('고2-지수로-05', 'compute', _c, '밑 맞추기 · 치환 · 진수 조건 · 지수부등식', 50, 'H2-EL-05-C', _t5Calc),
    stage('고2-지수로-05', 'compute2', _c, '로그부등식 · 치환 부등식 · 두 근의 곱 · 실생활 활용', 70, 'H2-EL-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _h2ExpLogApplied = appliedTree(
  id: '고2-지수로-응용',
  title: '지수함수와 로그함수 응용',
  codes: _codesAll,
  summary: '거듭제곱근 · 지수법칙 · 로그의 성질 · 상용로그 · 그래프 · 방정식과 부등식을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '지수는 「몇 번 곱했는가」, 로그는 거꾸로 「몇 번 곱해야 하는가」를 묻는 말이라 두 함수는 서로 역함수예요.',
  remember: 'a^{m/n} = ⁿ√{aᵐ} · log_{a} MN = log_{a} M + log_{a} N · log_{a} b = {log_{c} b/log_{c} a} · a^{log_{a} N} = N · '
      '자릿수 = (log N의 정수 부분) + 1 · 밑이 0과 1 사이이면 부등호 방향이 바뀐다 · 치환한 t의 범위와 진수 조건',
  core: '지수함수 y = aˣ와 로그함수 y = log_{a} x는 직선 y = x에 대하여 대칭인 짝이에요. 계산은 밑을 맞추는 데서 시작하고, '
      '방정식 · 부등식은 일대일 성질과 증가 · 감소로 지수끼리 · 진수끼리 비교해요',
  typePrefix: 'H2-ELX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final a = pick<int>(r, const [2, 3]);
        final n = rnd(r, 2, 4), k = rnd(r, 1, 5);
        final m = n * k;
        return numQ('${nrt(n, pw(a, '□'))} = ${powInt(a, k)}일 때, □ 안에 알맞은 자연수는?', m,
            '${nrt(n, pw(a, '□'))} = ${pw(a, '{□/$n}')}이고 ${powInt(a, k)} = ${eira(k == 1 ? '$a¹' : pw(a, k))} {□/$n} = $k, □ = ${eyo('$m')}.');
      case 1:
        final b = pick<int>(r, const [2, 3]);
        final m = rnd(r, 2, 9), k = rnd(r, 1, 3);
        // m이 b의 배수여도 □는 그대로 하나로 정해진다.
        return numQ('${lg(b, '${m * powInt(b, k)}')} − ${lg(b, '□')} = $k일 때, □ 안에 알맞은 자연수는?', m,
            '로그의 차는 진수의 몫이에요. {${m * powInt(b, k)}/□} = ${pw(b, k)} = ${eira('${powInt(b, k)}')} □ = ${eyo('$m')}.');
      default:
        final a = pick<int>(r, const [2, 3]);
        final p = rnd(r, -3, 3), q = rnd(r, -3, 3);
        return signedQ(r, '함수 ${expFn(fi(a), p, 0)} + □의 그래프의 점근선이 직선 y = ${numText(q)}일 때, □ 안에 알맞은 수는?', q,
            'y = ${pw(a, 'x')}의 점근선 y = 0을 y축 방향으로 □만큼 평행이동한 직선이 점근선이에요. □ = ${eyo(numText(q))}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final a = pick<int>(r, const [2, 3, 5]);
        final k = rnd(r, 2, 5);
        return numQ('log_{a} ${powInt(a, k)} = $k를 만족시키는 양수 a의 값은?'.replaceFirst('= $k를', '= ${eeul('$k')}'), a,
            '로그의 뜻으로 a${sup(k)} = ${eyo('${powInt(a, k)}')}. a > 0이라 a = ${eyo('$a')}.');
      case 1:
        final b = pick<int>(r, const [2, 3]);
        final k = rnd(r, 2, 5), p = rnd(r, 1, 4);
        final v = powInt(b, k) - p;
        return numQ('함수 f(x) = ${lg(b, '(x + $p)')}에 대하여 f(a) = $k일 때, 실수 a의 값은?', v,
            'a + $p = ${pw(b, k)} = ${eira('${powInt(b, k)}')} a = ${eyo('$v')}.');
      default:
        final d = rnd(r, 5, 30);
        return numQ('log N의 정수 부분이 ${d - 1}일 때, 자연수 N은 몇 자리의 수인가?', d,
            '${pw(10, d - 1)} ≤ N < ${pw(10, d)}이라 N은 $d자리 수예요.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final a = pick<int>(r, const [2, 3]);
        final k = rnd(r, 1, 4), m = rnd(r, 2, 3);
        final v = k * m;
        return numQ('${lg(a, 'x')} = $k일 때, ${nrt(m, 'x')}의 값을 y라 하자. ${lg(a, pw('y', m * m))}의 값은?', v,
            'x = ${eyo(pw(a, k))}. y = ${nrt(m, 'x')} = ${eira(pw(a, Fr(k, m)))} ${lg(a, pw('y', m * m))} = ${m * m} × ${Fr(k, m).text} = ${eyo('$v')}.');
      case 1:
        final b = pick<int>(r, const [2, 3]);
        final p = rnd(r, 1, 3), k = rnd(r, 0, 3);
        final x = powInt(b, k);
        return signedQ(r, '두 곡선 y = ${lg(b, 'x')}, y = ${lg(b, 'x')} − $p 위의 x좌표가 같은 두 점 사이의 거리를 d라 하자. d + ${lg(b, '$x')}의 값은?', p + k,
            '같은 x에서 y값의 차는 늘 ${eira('$p')} d = ${eyo('$p')}. ${lg(b, '$x')} = ${eira('$k')} 합은 ${eyo('${p + k}')}.');
      default:
        final (eq, x, why) = _sameBase(r);
        return frOrSigned(r, '방정식 $eq의 해를 α라 할 때, 2α의 값은?', x * fi(2), _frWrong(x * fi(2)), '$why. 그래서 2α = ${eyo((x * fi(2)).text)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final b = pick<int>(r, const [2, 3]);
        final k = rnd(r, 1, 3), c = rnd(r, 1, 4);
        final x = powInt(b, k) + c;
        final v = x * x;
        return numQ('방정식 ${lg(b, '(x − $c)')} = $k의 해를 α라 할 때, ${pw('α', 2)}의 값은?', v,
            '먼저 해를 구해요. x − $c = ${pw(b, k)}에서 α = ${eyo('$x')}. 그다음 α² = ${eyo('$v')}.');
      case 1:
        final b = pick<int>(r, const [2, 3]);
        final k1 = rnd(r, 1, 3), k2 = k1 + rnd(r, 1, 2);
        final p = rnd(r, 0, 3);
        final lo = powInt(b, k1) + p, hi = powInt(b, k2) + p;
        final v = k1 + k2;
        return numQ('$lo ≤ x ≤ $hi에서 함수 ${logFn(fi(b), p, 0)}의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', v,
            '먼저 증가 · 감소를 봐요. 밑 $b > 1이라 증가해요. m = ${lg(b, '${lo - p}')} = $k1, M = ${lg(b, '${hi - p}')} = ${eira('$k2')} M + m = ${eyo('$v')}.');
      default:
        final a = pick<int>(r, const [2, 3, 7]);
        final n = rnd(r, 10, 40);
        final l = _lgOf(a);
        final approx = l * n;
        if (!_safe(approx, n * _log10(a))) return numQ('${pw(10, 3)}은 몇 자리의 정수인가?', 4, '10³ = 1000은 네 자리, 곧 4자리 정수예요.');
        final d = _fl(approx) + 1;
        return numQ('${pw(a, n)}이 m자리의 정수일 때, m의 값은? ${_given({a})}'.replaceFirst('${pw(a, n)}이', ega(pw(a, n))), d,
            '먼저 상용로그를 구해요. ${lgc(pw(a, n))} = $n × ${dec4(l)} = ${eyo(dec4(approx))}. 정수 부분이 ${eira('${_fl(approx)}')} m = ${eyo('$d')}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (b, arg, v, why) = _logPair(r);
        return frOrSigned(r, '${lg(b, arg)}의 값은?', v, _frWrong(v), why);
      case 1:
        final (text, k, why) = _logProp(r);
        return numQ('$text의 값은?', k, '$why.');
      default:
        final a = pick<int>(r, const [2, 3, 5]);
        final m = rnd(r, 1, 4), n = rnd(r, 2, 4);
        final v = powInt(a, m);
        if (v > 200) return numQ('${pw(8, Fr(2, 3))}의 값은?', 4, '8 = 2³이라 ${pw(8, Fr(2, 3))} = 2² = 4예요.');
        return numQ('${pw(powInt(a, n), Fr(m, n))}의 값은?', v, '${powInt(a, n)} = ${eira(pw(a, n))} ${pw(powInt(a, n), Fr(m, n))} = ${pw(a, m)} = ${eyo('$v')}.');
    }
  },
);

/// 고2 1학기 「대수」 1단원 「지수함수와 로그함수」.
final ElemUnit unitH2ExpLog = ElemUnit(
  id: 'h2-explog',
  grade: 11,
  term: 1,
  title: '지수함수와 로그함수',
  achievementCodes: _codesAll,
  trees: [_h2ExpLog1, _h2ExpLog2, _h2ExpLog3, _h2ExpLog6, _h2ExpLog7, _h2ExpLog8, _h2ExpLog9, _h2ExpLog10, _h2ExpLog5],
  applied: _h2ExpLogApplied,
);
