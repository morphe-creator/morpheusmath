/// 고1 2학기 1단원 「집합」 (고1 과정 grade 10, 2022 개정 공통수학2).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h1-set.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산(원소의 개수 · 나타내기) → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h1_set_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고1-집합-01 집합의 뜻과 표현
/// - 고1-집합-02 집합 사이의 포함 관계
/// - 고1-집합-03 집합의 연산과 법칙
/// - 고1-집합-04 유한집합의 원소의 개수
///
/// 단계 key 규칙(나중에 칸을 더 붙여도 기존 진도가 깨지지 않게): `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`, 옆가지는 `br-<key>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['10공수2-03-01'];
const List<String> _codes2 = ['10공수2-03-02'];
const List<String> _codes3 = ['10공수2-03-03'];

/// 약수가 4개 이상인 수(약수 문항용).
int _richNumber(Random r, int lo, int hi) {
  while (true) {
    final n = rnd(r, lo, hi);
    if (divisorsOf(n).length >= 4) return n;
  }
}

// ───────────────────────── 01 집합의 뜻과 표현 ─────────────────────────

const List<String> _vague = [
  '아름다운 꽃의 모임',
  '우리 반에서 키가 큰 학생의 모임',
  '수학을 잘하는 학생의 모임',
  '맛있는 과일의 모임',
  '아주 큰 자연수의 모임',
  '재미있는 책의 모임',
  '착한 친구의 모임',
];

/// 기준이 분명한 모임(집합).
String _clearGroup(Random r, int k, int variant) => switch (variant % 4) {
      0 => '$k보다 작은 짝수인 자연수의 모임',
      1 => '$k의 약수의 모임',
      2 => '$k 이하의 소수의 모임',
      _ => '$k보다 크고 ${k + 6}보다 작은 자연수의 모임',
    };

/// 기준이 흐린 모임(집합 아님). 수가 들어가 문항이 겹치지 않는다.
String _vagueGroup(int k, int variant) => switch (variant % 3) {
      0 => '$k에 가까운 수의 모임',
      1 => '$k보다 조금 큰 자연수의 모임',
      _ => '$k보다 훨씬 작은 자연수의 모임',
    };

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      // 원소인지 아닌지(∈, ∉)
      final n = _richNumber(r, 8, 40);
      final ds = divisorsOf(n);
      final want = r.nextBool();
      final non = [for (var k = 2; k < n; k++) if (n % k != 0) k];
      final a = want ? pick(r, ds) : pick(r, non);
      final notForm = r.nextInt(3) == 0;
      final isIn = n % a == 0;
      final truth = notForm ? !isIn : isIn;
      return h1Ox(
        'A = {x | x는 $n의 약수}일 때, $a ${notForm ? '∉' : '∈'} A이다.',
        truth,
        'A = ${yo(setText(ds))}. ${eunNeun(a)} ${yo(isIn ? 'A의 원소이므로 $a ∈ A' : 'A의 원소가 아니므로 $a ∉ A')}.',
      );
    case 1:
      // 집합인지(기준이 분명한지)
      final k = rnd(r, 5, 40);
      final clear = r.nextBool();
      final v = rnd(r, 0, 11);
      final g = clear ? _clearGroup(r, k, v) : _vagueGroup(k, v);
      return h1Ox(
        "'$g'은 집합이다.",
        clear,
        clear
            ? '어떤 대상이 들어가는지 누구나 똑같이 정할 수 있어요. 기준이 분명하니 집합이에요.'
            : "'가깝다', '조금', '훨씬'은 사람마다 기준이 달라요. 원소를 분명하게 정할 수 없으니 집합이 아니에요.",
      );
    case 2:
      // 공집합 · n(A)
      switch (rnd(r, 0, 3)) {
        case 0:
          final k = rnd(r, 1, 6);
          return h1Ox(
            '{x | x는 $k보다 작은 자연수}는 공집합이다.',
            k == 1,
            k == 1
                ? '1보다 작은 자연수는 없어요. 원소가 하나도 없으니 공집합(∅)이에요.'
                : '${setText([for (var t = 1; t < k; t++) t])}처럼 원소가 있으니 공집합이 아니에요.',
          );
        case 1:
          final k = rnd(r, 10, 30);
          final m = primesUpTo(k).length;
          final shown = r.nextBool() ? m : m + pick(r, const [-1, 1]);
          return h1Ox(
            'A = {x | x는 $k 이하의 소수}일 때, n(A) = $shown이다.',
            shown == m,
            'A = ${setText(primesUpTo(k))}이므로 n(A) = ${yo(m)}. 1은 소수가 아니라는 점을 조심해요.',
          );
        case 2:
          final z = pick(r, const [
            ('n({0}) = 0이다.', false, '{0}에는 0이라는 원소가 1개 있어요. n({0}) = 1이에요. 원소가 없는 것은 ∅이에요.'),
            ('n(∅) = 0이다.', true, '∅은 원소가 하나도 없는 집합이라 n(∅) = 0이에요.'),
            ('{0}은 공집합이다.', false, '{0}은 0을 원소로 가져요. 원소가 1개이니 공집합이 아니에요.'),
            ('{∅}은 원소가 없는 집합이다.', false, '{∅}은 ∅이라는 원소 1개를 담은 집합이에요. 빈 상자를 담은 상자라고 생각해요.'),
            ('{x | x² = −1, x는 실수}는 공집합이다.', true, '실수를 제곱하면 0 이상이라 x² = −1인 실수는 없어요. 그래서 공집합이에요.'),
            ('{x | x는 2보다 작은 소수}는 공집합이다.', true, '가장 작은 소수는 2예요. 2보다 작은 소수는 없으니 공집합이에요.'),
          ]);
          return h1Ox(z.$1, z.$2, z.$3);
        default:
          final a = rnd(r, 1, 9), b = a + rnd(r, 2, 6);
          final strict = r.nextBool();
          final m = strict ? b - a - 1 : b - a + 1;
          final shown = r.nextBool() ? m : m + pick(r, const [-1, 1]);
          return h1Ox(
            'A = {x | $a ${strict ? '<' : '≤'} x ${strict ? '<' : '≤'} $b, x는 자연수}일 때, n(A) = $shown이다.',
            shown == m,
            'A = ${setText([for (var t = strict ? a + 1 : a; strict ? t < b : t <= b; t++) t])}이므로 n(A) = ${yo(m)}. 경계(<, ≤)에 등호가 있는지 꼭 봐요.',
          );
      }
    case 3:
      // 집합인 것 / 집합이 아닌 것 고르기
      final ks = pickDistinct(r, 4, 5, 40);
      if (r.nextBool()) {
        final ans = _clearGroup(r, ks[0], rnd(r, 0, 3));
        final wrong = ([..._vague]..shuffle(r)).take(3).toList()..add(_vagueGroup(ks[1], rnd(r, 0, 2)));
        return h1Choice(r, '다음 중 집합인 것은?', ans, wrong,
            "'$ans'은 원소를 분명하게 정할 수 있어요. 나머지는 '아름답다', '크다', '가깝다'처럼 기준이 사람마다 달라요.");
      }
      final ans = r.nextBool() ? pick(r, _vague) : _vagueGroup(ks[0], rnd(r, 0, 2));
      final wrong = [for (var t = 1; t < 4; t++) _clearGroup(r, ks[t], t), _clearGroup(r, ks[3] + 41, 0)];
      return h1Choice(r, '다음 중 집합이 아닌 것은?', ans, wrong,
          "'$ans'은 기준이 사람마다 달라서 원소를 분명하게 정할 수 없어요. 그래서 집합이 아니에요.");
    default:
      // 조건제시법 → 원소나열법
      final n = _richNumber(r, 10, 40);
      final ds = divisorsOf(n);
      final ans = setText(ds);
      final non = [for (var k = 2; k < n; k++) if (n % k != 0) k];
      final wrong = [
        setText(ds.where((d) => d != 1)),
        setText(ds.where((d) => d != n)),
        setText([...ds, pick(r, non)]),
        setText([for (var k = n; k <= 4 * n; k += n) k]),
        setText(divisorsOf(n + 1)),
        setText(ds.where((d) => d != ds[1])),
      ];
      return h1Choice(r, '집합 A = {x | x는 $n의 약수}를 원소나열법으로 바르게 나타낸 것은?', ans, wrong,
          '${eulReul(n)} 나누어떨어지게 하는 수를 1과 $n부터 짝지어 찾아요. A = ${yo(ans)}. 1과 자기 자신도 약수예요.');
  }
}

ElemProblem _t1Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = _richNumber(r, 12, 72);
      final ds = divisorsOf(n);
      return numQ('A = {x | x는 $n의 약수}일 때, n(A)의 값은?', ds.length, 'A = ${setText(ds)}이므로 n(A) = ${yo(ds.length)}.');
    case 1:
      final k = rnd(r, 10, 40);
      final ps = primesUpTo(k);
      return numQ('A = {x | x는 $k 이하의 소수}일 때, n(A)의 값은?', ps.length, 'A = ${setText(ps)}이므로 n(A) = ${yo(ps.length)}. 1은 소수가 아니에요.');
    case 2:
      final m = rnd(r, 3, 9), k = rnd(r, 30, 99);
      final c = k ~/ m;
      return numQ('A = {x | x는 $k 이하인 양의 정수이며 $m의 배수}일 때, n(A)의 값은?', c,
          '$m × 1부터 $m × $c = ${m * c}까지예요. $m × ${c + 1} = ${eunNeun(m * (c + 1))} $k보다 커요. n(A) = ${yo(c)}.');
    default:
      final a = rnd(r, 1, 20), b = a + rnd(r, 3, 15);
      final mode = rnd(r, 0, 2);
      final (lo, hi) = switch (mode) { 0 => ('<', '≤'), 1 => ('≤', '≤'), _ => ('<', '<') };
      final m = switch (mode) { 0 => b - a, 1 => b - a + 1, _ => b - a - 1 };
      return numQ('A = {x | $a $lo x $hi $b, x는 자연수}일 때, n(A)의 값은?', m,
          '조건에 맞는 자연수를 모두 쓰면 ${setText([for (var t = a; t <= b; t++) if ((lo == '<' ? t > a : t >= a) && (hi == '<' ? t < b : t <= b)) t])}, 곧 $m개예요. 등호(≤)가 없는 쪽 끝 수는 빼요.');
  }
}

ElemProblem _t1Express(Random r, int i) {
  switch (i % 4) {
    case 0:
      final m = rnd(r, 2, 9), k = rnd(r, 3, 6);
      final top = m * k;
      final list = setText([for (var t = 1; t <= k; t++) m * t]);
      return h1Choice(r, 'x의 범위를 양의 정수로 할 때, 다음 집합을 조건제시법으로 바르게 나타낸 것은?\n$list', '{x | x는 $top 이하의 $m의 배수}', [
        '{x | x는 $top보다 작은 $m의 배수}',
        '{x | x는 $top 이하의 ${m + 1}의 배수}',
        '{x | x는 ${top + m} 이하의 $m의 배수}',
        '{x | x는 $top의 약수}',
      ], '원소가 $m, ${m * 2}, …, $top이니 $top 이하의 $m의 배수예요. \'$top보다 작은\'이라고 하면 ${iGa(top)} 빠져요.');
    case 1:
      final ks = pickDistinct(r, 5, 3, 30);
      final m = rnd(r, 2, 9);
      final infinite = pick(r, [
        '{x | x는 $m의 배수}',
        '{x | x는 ${ks[0]}보다 큰 자연수}',
        '{x | x는 ${ks[0]}보다 큰 홀수}',
      ]);
      final finite = [
        '{x | x는 ${ks[1]}의 약수}',
        '{x | x는 ${ks[2]} 이하의 소수}',
        '{x | x는 ${ks[3]}보다 작은 자연수}',
        '{x | x는 ${ks[4]}보다 작은 $m의 배수}',
        '{x | x는 두 자리 자연수}',
      ]..shuffle(r);
      return h1Choice(r, 'x의 범위를 양의 정수로 할 때, 다음 중 무한집합인 것은?', infinite, finite,
          '$infinite는 원소가 끝없이 이어져요. 나머지는 원소를 모두 셀 수 있는 유한집합이에요. 두 자리 자연수도 10부터 99까지 90개로 끝이 있어요.');
    case 2:
      final k = rnd(r, 10, 30);
      final ps = primesUpTo(k);
      final odd = [for (var t = 9; t <= k; t += 2) if (!isPrime(t)) t];
      return h1Choice(r, '집합 A = {x | x는 $k 이하의 소수}를 원소나열법으로 바르게 나타낸 것은?', setText(ps), [
        setText([1, ...ps]),
        setText(ps.where((p) => p != 2)),
        setText([...ps, odd.isEmpty ? 1 : odd.first]),
        setText(ps.sublist(0, ps.length - 1)),
        setText([for (var t = 1; t <= k; t += 2) t]),
      ], '소수는 약수가 1과 자기 자신뿐인 수예요. 1은 소수가 아니고, 2는 짝수인 소수예요. A = ${yo(setText(ps))}.');
    default:
      final a = rnd(r, -3, 6), b = a + rnd(r, 3, 5);
      final ans = setText([for (var t = a; t < b; t++) t]);
      String s(int lo, int hi) => setText([for (var t = lo; t <= hi; t++) t]);
      final at = numText(a), bt = numText(b);
      return h1Choice(r, '집합 A = {x | $at ≤ x < $bt, x는 정수}를 원소나열법으로 바르게 나타낸 것은?', ans, [
        s(a + 1, b - 1),
        s(a, b),
        s(a + 1, b),
        s(a, b - 2),
      ], '$at ≤ x이니 ${eunNeun(at)} 넣고, x < $bt이니 ${eunNeun(bt)} 빼요. A = ${yo(ans)}.');
  }
}

final ElemTree _h1Set1 = manuscriptTree(
  id: '고1-집합-01',
  title: '집합의 뜻과 표현',
  codes: _codes1,
  summary: '기준이 분명해서 원소를 정할 수 있는 모임이 집합이에요. 원소나열법 {1, 2, 3}과 조건제시법 {x | x는 3 이하의 자연수}로 나타내고, '
      'a ∈ A(원소이다) · a ∉ A(원소가 아니다), n(A)(원소의 개수), ∅(공집합)을 써요. 집합은 명제 · 함수에서 「대상을 정확히 묶는 말」이 돼요.',
  stages: [
    stage('고1-집합-01', 'check', _check, '개념 이해', 25, 'H1-SET-01-K', _t1Check),
    stage('고1-집합-01', 'compute', _c, '원소의 개수', 20, 'H1-SET-01-C', _t1Count),
    stage('고1-집합-01', 'compute2', _c, '원소나열법 · 조건제시법', 30, 'H1-SET-01-D', _t1Express),
  ],
);

// ───────────────────────── 02 집합 사이의 포함 관계 ─────────────────────────

/// A = {p, q, r}에 대한 문장(∈ · ⊂ 구별). (문장, 참거짓, 이유)
List<(String, bool, String)> _memberStatements(List<int> a, int s) {
  final p = a[0], q = a[1], t = a[2];
  final at = setText(a);
  return [
    ('$p ∈ A', true, '${eunNeun(p)} A의 원소예요.'),
    ('$s ∈ A', false, '${eunNeun(s)} A = $at에 없어요.'),
    ('$s ∉ A', true, '${eunNeun(s)} A에 없으니 $s ∉ A예요.'),
    ('{$q} ⊂ A', true, '{$q}의 원소 ${iGa(q)} 모두 A에 있으니 부분집합이에요.'),
    ('{$q} ∈ A', false, 'A의 원소는 $p, $q, ${yo(t)}. {$q}라는 집합 자체는 A의 원소가 아니에요. {$q} ⊂ A로 써야 해요.'),
    ('$p ⊂ A', false, '${eunNeun(p)} 집합이 아니라 원소예요. 원소와 집합 사이에는 ∈를 써서 $p ∈ A라고 해야 해요.'),
    ('∅ ⊂ A', true, '공집합은 모든 집합의 부분집합이에요.'),
    ('A ⊂ A', true, '모든 집합은 자기 자신의 부분집합이에요.'),
    ('{$p, $t} ⊂ A', true, '$p, ${iGa(t)} 모두 A의 원소예요.'),
    ('{$p, $s} ⊂ A', false, '${iGa(s)} A에 없으니 부분집합이 아니에요.'),
    ('{$p, $q, $t} ⊄ A', false, '{$p, $q, $t}와 A는 같은 집합이에요. 자기 자신의 부분집합이니 ⊂가 맞아요.'),
  ];
}

const List<(String, bool, String)> _subsetFacts = [
  ('모든 집합은 자기 자신의 부분집합이다.', true, 'A의 원소는 모두 A의 원소이니 A ⊂ A예요.'),
  ('공집합은 모든 집합의 부분집합이다.', true, '∅에는 원소가 없어서 「A에 없는 원소」도 없어요. 그래서 ∅ ⊂ A예요.'),
  ('공집합은 모든 집합의 진부분집합이다.', false, '∅은 자기 자신 ∅의 진부분집합이 아니에요. 진부분집합은 자기 자신이 아닌 부분집합이에요.'),
  ('A ⊂ B이고 B ⊂ A이면 A = B이다.', true, '서로 상대의 원소를 모두 가지니 원소가 똑같아요.'),
  ('A ⊂ B이면 n(A) < n(B)이다.', false, 'A = B일 때도 A ⊂ B예요. 이때 n(A) = n(B)라서 <가 아니라 ≤가 맞아요.'),
  ('A ⊂ B이고 B ⊂ C이면 A ⊂ C이다.', true, 'A의 원소는 B에 있고, B의 원소는 C에 있으니 A의 원소는 C에 있어요.'),
  ('n(A) = n(B)이면 A = B이다.', false, '반례: A = {1}, B = {2}는 원소의 개수가 같지만 서로 다른 집합이에요.'),
  ('A ⊂ B이면 B의 원소는 모두 A의 원소이다.', false, '거꾸로예요. A ⊂ B는 A의 원소가 모두 B에 있다는 뜻이에요.'),
];

ElemProblem _t2Check(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = pickDistinct(r, 3, 1, 9)..shuffle(r);
      final s = ([for (var k = 1; k <= 9; k++) if (!a.contains(k)) k]..shuffle(r)).first;
      final st = pick(r, _memberStatements(a, s));
      return h1Ox('A = ${setText(a)}일 때, ${st.$1}이다.', st.$2, st.$3);
    case 1:
      final n = rnd(r, 2, 7);
      final proper = r.nextBool();
      final real = pow2(n) - (proper ? 1 : 0);
      final shown = switch (rnd(r, 0, 2)) { 0 => real, 1 => 2 * n - (proper ? 1 : 0), _ => real + (proper ? 1 : -1) };
      return h1Ox(
        '원소가 $n개인 집합의 ${proper ? '진부분집합' : '부분집합'}의 개수는 $shown이다.',
        shown == real,
        '원소마다 「넣는다 · 안 넣는다」 2가지씩이니 부분집합은 2${sup(n)} = ${pow2(n)}개예요.'
            '${proper ? ' 진부분집합은 자기 자신을 빼서 ${pow2(n)} − 1 = $real개예요.' : ''}',
      );
    case 2:
      final f = pick(r, _subsetFacts);
      return h1Ox(f.$1, f.$2, f.$3);
    default:
      final a = pickDistinct(r, 3, 1, 9)..shuffle(r);
      final s = ([for (var k = 1; k <= 9; k++) if (!a.contains(k)) k]..shuffle(r)).first;
      final all = _memberStatements(a, s);
      final wantFalse = r.nextBool();
      final ans = pick(r, all.where((x) => x.$2 != wantFalse).toList());
      final wrong = [for (final x in all..shuffle(r)) if (x.$2 == wantFalse) x.$1];
      return h1Choice(r, '집합 A = ${setText(a)}에 대하여 다음 중 ${wantFalse ? '옳지 않은' : '옳은'} 것은?', ans.$1, wrong,
          '${ans.$1}: ${ans.$3} 원소와 집합 사이는 ∈, 집합과 집합 사이는 ⊂를 써요.');
  }
}

ElemProblem _t2Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 2, 7);
      final proper = r.nextBool();
      final ans = pow2(n) - (proper ? 1 : 0);
      return numQ('집합 ${rangeText(n)}의 ${proper ? '진부분집합' : '부분집합'}의 개수는?', ans,
          '원소 $n개가 각각 「넣는다 · 안 넣는다」 2가지이니 2${sup(n)} = ${proper ? '${pow2(n)}개, 자기 자신을 빼면 ${yo(ans)}' : yo(pow2(n))}.');
    case 1:
      final n = rnd(r, 4, 8), k = rnd(r, 1, 3);
      final must = pickDistinct(r, k, 1, n);
      return numQ('집합 ${rangeText(n)}의 부분집합 중 ${eulReul(must.join(', '))} 모두 원소로 갖는 것의 개수는?', pow2(n - k),
          '${eunNeun(must.join(', '))} 이미 넣었다고 정해요. 나머지 ${n - k}개만 넣을지 말지 고르면 2${sup(n - k)} = ${yo(pow2(n - k))}.');
    case 2:
      final n = rnd(r, 4, 8);
      final ab = pickDistinct(r, 2, 1, n)..shuffle(r);
      return numQ('집합 ${rangeText(n)}의 부분집합 중 ${eunNeun(ab[0])} 원소로 갖고 ${eunNeun(ab[1])} 원소로 갖지 않는 것의 개수는?', pow2(n - 2),
          '${eunNeun(ab[0])} 넣고 ${eunNeun(ab[1])} 빼기로 정했으니 두 원소는 고를 게 없어요. 나머지 ${n - 2}개만 고르면 2${sup(n - 2)} = ${yo(pow2(n - 2))}.');
    default:
      int m;
      do {
        m = rnd(r, 4, 48);
      } while (divisorsOf(m).length < 3 || divisorsOf(m).length > 6);
      final ds = divisorsOf(m);
      return numQ('집합 A = {x | x는 $m의 약수}의 부분집합의 개수는?', pow2(ds.length),
          'A = ${setText(ds)}이니 n(A) = ${ds.length}, 부분집합은 2${sup(ds.length)} = ${pow2(ds.length)}개예요.');
  }
}

ElemProblem _t2Use(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 5, 8), k = rnd(r, 1, 3);
      final a = pickDistinct(r, k, 1, n);
      return numQ('A = ${setText(a)}, B = ${rangeText(n)}일 때, A ⊂ X ⊂ B를 만족시키는 집합 X의 개수는?', pow2(n - k),
          'X는 ${eulReul(a.join(', '))} 꼭 갖고, B의 나머지 ${n - k}개는 자유롭게 고르면 돼요. 2${sup(n - k)} = ${yo(pow2(n - k))}.');
    case 1:
      final v = pickDistinct(r, 3, 1, 12)..shuffle(r);
      final p = v[0], s = v[1], t = v[2];
      final c = rnd(r, 1, 5);
      if (t - c < 1) return _t2Use(r, i + 4);
      final a = t - c;
      return numQ('두 집합 A = {$p, a + $c, $s}, B = {$p, $t, b}에 대하여 A = B일 때, a + b의 값은? (단, a, b는 상수이다.)', a + s,
          '${eunNeun(t)} B의 원소이니 A에도 있어야 해요. $p, ${eunNeun(s)} ${iGa(t)} 아니니 a + $c = $t, a = ${yo(a)}. '
              '${eunNeun(s)} A의 원소이니 B에도 있어야 해서 b = ${yo(s)}. a + b = ${yo(a + s)}.');
    case 2:
      final m = rnd(r, 2, 9), l = rnd(r, 30, 99);
      return numQ('A = {x | x는 $m의 약수}, B = {x | x는 a의 약수}일 때, A ⊂ B를 만족시키는 $l 이하의 자연수 a의 개수는?', l ~/ m,
          'A ⊂ B이려면 $m의 약수가 모두 a의 약수여야 해요. 특히 ${iGa(m)} a의 약수, 곧 a는 $m의 배수예요. $l 이하의 $m의 배수는 ${l ~/ m}개예요.');
    default:
      final k = pick(r, const [5, 7, 10, 11, 13]);
      final ps = primesUpTo(k);
      return numQ('집합 A = {x | x는 $k 이하의 소수}의 진부분집합의 개수는?', pow2(ps.length) - 1,
          'A = ${setText(ps)}, n(A) = ${yo(ps.length)}. 부분집합 2${sup(ps.length)} = ${pow2(ps.length)}개에서 자기 자신을 빼면 ${pow2(ps.length) - 1}개예요.');
  }
}

final ElemTree _h1Set2 = manuscriptTree(
  id: '고1-집합-02',
  title: '집합 사이의 포함 관계',
  codes: _codes2,
  summary: 'A의 원소가 모두 B의 원소이면 A ⊂ B(부분집합)예요. ∈는 원소와 집합, ⊂는 집합과 집합 사이에 써요. '
      '∅ ⊂ A, A ⊂ A는 늘 성립하고, A ⊂ B이고 B ⊂ A이면 A = B예요. 원소가 n개인 집합의 부분집합은 2ⁿ개예요.',
  stages: [
    stage('고1-집합-02', 'check', _check, '개념 이해', 25, 'H1-SET-02-K', _t2Check),
    stage('고1-집합-02', 'compute', _c, '부분집합의 개수', 25, 'H1-SET-02-C', _t2Count),
    stage('고1-집합-02', 'compute2', _c, '포함 관계 활용', 35, 'H1-SET-02-D', _t2Use),
  ],
);

// ───────────────────────── 03 집합의 연산과 법칙 ─────────────────────────

const List<(String, bool, String)> _lawFacts = [
  ('A ∩ B ⊂ A ∪ B', true, '두 집합에 모두 있는 원소는 당연히 적어도 한 집합에 있어요.'),
  ('A − B = A ∩ Bᶜ', true, 'A − B는 「A에 있고 B에 없는」 원소예요. B에 없다 = Bᶜ에 있다는 뜻이에요.'),
  ('(A ∪ B)ᶜ = Aᶜ ∪ Bᶜ', false, '드모르간의 법칙은 (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ이에요. 괄호를 풀 때 합집합 기호 ∪가 교집합 기호 ∩로 바뀌어요.'),
  ('(A ∩ B)ᶜ = Aᶜ ∪ Bᶜ', true, '드모르간의 법칙이에요. 「둘 다 있는 것이 아니다」 = 「적어도 한쪽에 없다」예요.'),
  ('A ∪ Aᶜ = U', true, '모든 원소는 A에 있거나 A에 없거나 둘 중 하나예요.'),
  ('A ∩ Aᶜ = U', false, 'A에 있으면서 동시에 없는 원소는 없어요. A ∩ Aᶜ = ∅이에요.'),
  ('A − B = B − A', false, '반례: A = {1, 2}, B = {2}이면 A − B = {1}, B − A = ∅이에요.'),
  ('A ∪ ∅ = A', true, '아무것도 더하지 않았으니 그대로 A예요.'),
  ('A ∩ ∅ = A', false, '∅과 겹치는 원소는 없어요. A ∩ ∅ = ∅이에요.'),
  ('(Aᶜ)ᶜ = A', true, '「A에 없다」가 아니다 = 「A에 있다」예요.'),
  ('A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)', true, '분배법칙이에요. 수의 a × (b + c) = a × b + a × c와 닮았어요.'),
  ('A ∪ (B ∩ C) = (A ∪ B) ∩ C', false, '분배법칙은 A ∪ (B ∩ C) = (A ∪ B) ∩ (A ∪ C)예요. 반례: A = {1}, B = C = ∅이면 왼쪽은 {1}, 오른쪽은 ∅이에요.'),
];

/// 두 집합 연산의 이름 · 계산.
typedef _Op2 = (String, Set<int> Function(Set<int> u, Set<int> a, Set<int> b));

final List<_Op2> _ops2 = [
  ('A ∩ B', (u, a, b) => a.intersection(b)),
  ('A ∪ B', (u, a, b) => a.union(b)),
  ('A − B', (u, a, b) => a.difference(b)),
  ('B − A', (u, a, b) => b.difference(a)),
  ('Aᶜ', (u, a, b) => u.difference(a)),
  ('(A ∪ B)ᶜ', (u, a, b) => u.difference(a.union(b))),
  ('Aᶜ ∩ B', (u, a, b) => b.difference(a)),
  ('(A ∩ B)ᶜ', (u, a, b) => u.difference(a.intersection(b))),
];

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      final n = rnd(r, 8, 12);
      final u = {for (var k = 1; k <= n; k++) k};
      final m = rnd(r, 2, 3);
      final a = multiplesUpTo(m, n).toSet();
      final b = pickDistinct(r, 4, 1, n).toSet();
      final op = pick(r, _ops2);
      final res = op.$2(u, a, b);
      final x = rnd(r, 1, n);
      return h1Ox(
        'U = ${rangeText(n)}, A = {x | x는 $m의 배수}, B = ${setText(b)}일 때, $x ∈ ${op.$1}이다.',
        res.contains(x),
        'A = ${setText(a)}이고 ${op.$1} = ${yo(setText(res))}. ${eunNeun(x)} ${res.contains(x) ? '여기에 있어요' : '여기에 없어요'}.',
        figure: venn2(),
      );
    case 1:
      final f = pick(r, _lawFacts);
      return h1Ox('전체집합 U의 임의의 부분집합 A, B, C에 대하여 항상 ${f.$1}이다.', f.$2, f.$3);
    case 2:
      final a = pickDistinct(r, 3, 1, 12);
      final disjoint = r.nextBool();
      final rest = [for (var k = 1; k <= 12; k++) if (!a.contains(k)) k]..shuffle(r);
      final b = disjoint ? rest.take(3).toList() : [pick(r, a), ...rest.take(2)];
      return h1Ox(
        '두 집합 A = ${setText(a)}, B = ${setText(b)}에 대하여 A와 B는 서로소이다.',
        disjoint,
        disjoint
            ? '겹치는 원소가 없어 A ∩ B = ∅이에요. 그래서 서로소예요.'
            : 'A ∩ B = ${setText(a.toSet().intersection(b.toSet()))}이므로 겹치는 원소가 있어요. 서로소가 아니에요.',
      );
    case 3:
      final target = pick(r, kExpr2.where((e) => e.$1 != 'A' && e.$1 != 'B').toList());
      final wrong = [for (final e in (kExpr2.toList()..shuffle(r))) if (!sameRegions(e.$2, target.$2)) e.$1];
      return h1Choice(r, '다음 벤 다이어그램에서 색칠한 부분을 나타내는 집합은?', target.$1, wrong,
          '색칠한 곳을 「A에 있나? B에 있나?」로 한 칸씩 읽어요. 그 칸들을 모은 집합이 ${yo(target.$1)}.',
          figure: venn2(shaded: target.$2));
    default:
      final target = pick(r, kExpr3);
      final wrong = [for (final e in (kExpr3.toList()..shuffle(r))) if (!sameRegions(e.$2, target.$2)) e.$1];
      return h1Choice(r, '다음 벤 다이어그램에서 색칠한 부분을 나타내는 집합은?', target.$1, wrong,
          '세 원이 만드는 칸을 하나씩 「A? B? C?」로 읽어요. 색칠한 칸을 모두 담고 다른 칸은 담지 않는 식이 ${yo(target.$1)}.',
          figure: venn3(shaded: target.$2));
  }
}

ElemProblem _t3Count(Random r, int i) {
  final n = rnd(r, 12, 40);
  final ab = pickDistinct(r, 2, 2, 6);
  final p = ab[0], q = ab[1];
  final l = lcm(p, q);
  final na = n ~/ p, nb = n ~/ q, nab = n ~/ l;
  final lead = '전체집합 U = ${rangeText(n)}의 두 부분집합 A = {x | x는 $p의 배수}, B = {x | x는 $q의 배수}에 대하여';
  final base = 'n(A) = $na, n(B) = $nb이고, A ∩ B는 ${waGwa(p)} $q의 공배수, 곧 $l의 배수라서 n(A ∩ B) = ${yo(nab)}.';
  switch (i % 4) {
    case 0:
      return numQ('$lead n(A ∩ B)의 값은?', nab, base);
    case 1:
      return numQ('$lead n(A ∪ B)의 값은?', na + nb - nab, '$base n(A ∪ B) = $na + $nb − $nab = ${yo(na + nb - nab)}.');
    case 2:
      return numQ('$lead n(A − B)의 값은?', na - nab, '$base n(A − B) = n(A) − n(A ∩ B) = $na − $nab = ${yo(na - nab)}.');
    default:
      return numQ('$lead n(Aᶜ ∩ Bᶜ)의 값은?', n - (na + nb - nab),
          '$base 드모르간의 법칙으로 Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ이고 n(A ∪ B) = ${na + nb - nab}이니 $n − ${na + nb - nab} = ${yo(n - (na + nb - nab))}.');
  }
}

/// 간단히 하기: (식, 답). 답은 모두 [_simpleSets] 안에 있다.
const List<(String, String, String)> _simplify = [
  ('(Aᶜ ∪ Bᶜ)ᶜ', 'A ∩ B', '드모르간: (Aᶜ ∪ Bᶜ)ᶜ = (Aᶜ)ᶜ ∩ (Bᶜ)ᶜ = A ∩ B예요.'),
  ('(Aᶜ ∩ Bᶜ)ᶜ', 'A ∪ B', '드모르간: (Aᶜ ∩ Bᶜ)ᶜ = (Aᶜ)ᶜ ∪ (Bᶜ)ᶜ = A ∪ B예요.'),
  ('A ∩ (A ∪ B)', 'A', 'A는 A ∪ B 안에 있으니 겹치는 부분은 A 전체예요.'),
  ('A ∪ (A ∩ B)', 'A', 'A ∩ B는 A 안에 있으니 더해도 A예요.'),
  ('(A − B) ∪ (A ∩ B)', 'A', 'A를 「B에 없는 부분」과 「B에도 있는 부분」으로 나눈 것을 다시 합쳤어요.'),
  ('A − (A − B)', 'A ∩ B', 'A에서 「B에 없는 부분」을 빼면 B에도 있는 부분만 남아요.'),
  ('(A ∪ B) − B', 'A − B', 'A ∪ B에서 B를 통째로 빼면 A에만 있는 부분이 남아요.'),
  ('Aᶜ − Bᶜ', 'B − A', 'Aᶜ − Bᶜ = Aᶜ ∩ (Bᶜ)ᶜ = Aᶜ ∩ B = B − A예요.'),
  ('(A ∩ B) ∪ (A ∩ Bᶜ)', 'A', '분배법칙으로 A ∩ (B ∪ Bᶜ) = A ∩ U = A예요.'),
  ('A ∩ (Aᶜ ∪ B)', 'A ∩ B', '분배법칙으로 (A ∩ Aᶜ) ∪ (A ∩ B) = ∅ ∪ (A ∩ B) = A ∩ B예요.'),
  ('(A − B)ᶜ ∩ A', 'A ∩ B', '(A − B)ᶜ = (A ∩ Bᶜ)ᶜ = Aᶜ ∪ B이고, 여기에 A를 겹치면 A ∩ B예요.'),
];

const List<String> _simpleSets = ['A', 'B', 'A ∩ B', 'A ∪ B', 'A − B', 'B − A', '∅', 'U'];

ElemProblem _t3Ops(Random r, int i) {
  if (i % 3 == 2) {
    final s = pick(r, _simplify);
    final wrong = [for (final x in (_simpleSets.toList()..shuffle(r))) if (x != s.$2) x];
    return h1Choice(r, '전체집합 U의 두 부분집합 A, B에 대하여 다음 집합을 간단히 한 것은?\n${s.$1}', s.$2, wrong, s.$3);
  }
  final n = rnd(r, 7, 9);
  final u = {for (var k = 1; k <= n; k++) k};
  final a = pickDistinct(r, rnd(r, 3, 4), 1, n).toSet();
  final b = pickDistinct(r, rnd(r, 3, 4), 1, n).toSet();
  if (a.intersection(b).isEmpty || a.containsAll(b) || b.containsAll(a)) return _t3Ops(r, i);
  final op = pick(r, _ops2);
  final ans = op.$2(u, a, b);
  final cands = <String>{
    for (final o in _ops2) setText(o.$2(u, a, b)),
    setText(ans.union({u.difference(ans).isEmpty ? 1 : u.difference(ans).first})),
    if (ans.length > 1) setText(ans.skip(1)),
  }..remove(setText(ans));
  while (cands.length < 4) {
    final extra = setText(pickDistinct(r, rnd(r, 1, 4), 1, n));
    if (extra != setText(ans)) cands.add(extra);
  }
  return h1Choice(r, '전체집합 U = ${rangeText(n)}의 두 부분집합 A = ${setText(a)}, B = ${setText(b)}에 대하여 다음 집합을 원소나열법으로 나타낸 것은?\n${op.$1}',
      setText(ans), cands.toList()..shuffle(r),
      '${op.$1} = ${yo(setText(ans))}. 벤 다이어그램에 원소를 먼저 나눠 적으면 헷갈리지 않아요.',
      solutionFigure: venn2(regions: vennItems2(u, a, b)));
}

final ElemTree _h1Set3 = manuscriptTree(
  id: '고1-집합-03',
  title: '집합의 연산과 법칙',
  codes: _codes3,
  summary: 'A ∪ B(합집합)는 적어도 한쪽에 있는 원소, A ∩ B(교집합)는 둘 다에 있는 원소, A − B(차집합)는 A에만 있는 원소, '
      'Aᶜ(여집합)은 U에서 A에 없는 원소예요. A ∩ B = ∅이면 서로소예요. 드모르간의 법칙 (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ, (A ∩ B)ᶜ = Aᶜ ∪ Bᶜ는 '
      '명제의 부정(「또는」의 부정은 「그리고」)과 그대로 이어져요.',
  stages: [
    stage('고1-집합-03', 'check', _check, '개념 이해', 30, 'H1-SET-03-K', _t3Check),
    stage('고1-집합-03', 'compute', _c, '연산과 원소의 개수', 30, 'H1-SET-03-C', _t3Count),
    stage('고1-집합-03', 'compute2', _c, '연산 · 간단히 하기', 35, 'H1-SET-03-D', _t3Ops),
  ],
);

// ───────────────────────── 04 유한집합의 원소의 개수 ─────────────────────────

const List<(String, bool, String)> _countFacts = [
  ('n(A ∪ B) = n(A) + n(B)는 항상 성립한다.', false, '겹치는 A ∩ B를 두 번 세게 돼요. n(A ∪ B) = n(A) + n(B) − n(A ∩ B)예요.'),
  ('A ∩ B = ∅이면 n(A ∪ B) = n(A) + n(B)이다.', true, '서로소라서 겹치는 원소가 없으니 그냥 더하면 돼요.'),
  ('n(A − B) = n(A) − n(B)는 항상 성립한다.', false, '반례: A = {1, 2}, B = {2, 3}이면 n(A − B) = 1인데 n(A) − n(B) = 0이에요.'),
  ('n(A − B) = n(A) − n(A ∩ B)이다.', true, 'A에서 B와 겹치는 부분만 빼면 A − B예요.'),
  ('n(Aᶜ) = n(U) − n(A)이다.', true, 'U를 A와 Aᶜ로 나누면 겹치지 않으니 n(U) = n(A) + n(Aᶜ)예요.'),
  ('A ⊂ B이면 n(A) ≤ n(B)이다.', true, 'A의 원소가 모두 B에 있으니 B의 원소가 더 적을 수 없어요.'),
  ('n(A) = n(B)이면 A = B이다.', false, '반례: A = {1}, B = {2}는 원소의 개수만 같아요.'),
  ('B ⊂ A이면 n(A − B) = n(A) − n(B)이다.', true, 'B ⊂ A이면 A ∩ B = B라서 n(A − B) = n(A) − n(B)예요.'),
  ('n(A ∩ B) ≤ n(A)이다.', true, 'A ∩ B ⊂ A이니 n(A ∩ B) ≤ n(A)예요.'),
  ('n(A ∪ B) ≥ n(A) + n(B)이다.', false, '겹치는 부분이 있으면 n(A ∪ B)가 n(A) + n(B)보다 작아요.'),
];

/// 두 집합 영역 개수(A만, 공통, B만, 바깥)를 먼저 정하고 나머지를 계산한다.
({int a, int b, int ab, int un, int u, int out}) _regions2(Random r, {int lo = 1, int hi = 15}) {
  final onlyA = rnd(r, lo, hi), onlyB = rnd(r, lo, hi), both = rnd(r, 1, 10), out = rnd(r, 0, 12);
  return (a: onlyA + both, b: onlyB + both, ab: both, un: onlyA + onlyB + both, u: onlyA + onlyB + both + out, out: out);
}

ElemProblem _t4Check(Random r, int i) {
  switch (i % 3) {
    case 0:
      final f = pick(r, _countFacts);
      return h1Ox('전체집합 U의 두 부분집합 A, B에 대하여 ${f.$1}', f.$2, f.$3);
    case 1:
      final g = _regions2(r);
      final right = r.nextBool();
      final shown = right ? g.un : g.a + g.b;
      return h1Ox('n(A) = ${g.a}, n(B) = ${g.b}, n(A ∩ B) = ${g.ab}일 때, n(A ∪ B) = $shown이다.', shown == g.un,
          'n(A ∪ B) = ${g.a} + ${g.b} − ${g.ab} = ${yo(g.un)}. 겹친 ${g.ab}개를 한 번 빼야 해요.');
    default:
      final g = _regions2(r);
      final ans = g.out;
      final wrong = {'${g.u - g.a - g.b}', '${g.u - g.un + g.ab}', '${g.un}', '${ans + 1}', '${ans + 2}', '${ans + 3}', '${g.u - g.a}', '${g.u}'}
        ..remove('$ans');
      return h1Choice(r, 'n(U) = ${g.u}, n(A) = ${g.a}, n(B) = ${g.b}, n(A ∩ B) = ${g.ab}일 때, n(Aᶜ ∩ Bᶜ)의 값은?', '$ans',
          wrong.where((w) => !w.startsWith('-')),
          'Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ이에요. n(A ∪ B) = ${g.a} + ${g.b} − ${g.ab} = ${g.un}이니 ${g.u} − ${g.un} = ${yo(ans)}.');
  }
}

ElemProblem _t4Count(Random r, int i) {
  final g = _regions2(r);
  switch (i % 4) {
    case 0:
      return numQ('n(A) = ${g.a}, n(B) = ${g.b}, n(A ∩ B) = ${g.ab}일 때, n(A ∪ B)의 값은?', g.un,
          'n(A ∪ B) = n(A) + n(B) − n(A ∩ B) = ${g.a} + ${g.b} − ${g.ab} = ${yo(g.un)}.');
    case 1:
      return numQ('n(A) = ${g.a}, n(B) = ${g.b}, n(A ∪ B) = ${g.un}일 때, n(A ∩ B)의 값은?', g.ab,
          '공식을 거꾸로 써요. n(A ∩ B) = ${g.a} + ${g.b} − ${g.un} = ${yo(g.ab)}.');
    case 2:
      return numQ('n(A ∪ B) = ${g.un}, n(B) = ${g.b}일 때, n(A − B)의 값은?', g.un - g.b,
          'A ∪ B는 B와 A − B로 겹치지 않게 나뉘어요. n(A − B) = ${g.un} − ${g.b} = ${yo(g.un - g.b)}.');
    default:
      return numQ('n(U) = ${g.u}, n(A ∪ B) = ${g.un}일 때, n(Aᶜ ∩ Bᶜ)의 값은?', g.out,
          'Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ이니 ${g.u} − ${g.un} = ${yo(g.out)}.');
  }
}

ElemProblem _t4Word(Random r, int i) {
  switch (i % 3) {
    case 0:
      final g = _regions2(r, lo: 2, hi: 12);
      return numQ('어느 반 학생 ${g.u}명 중 수학을 좋아하는 학생이 ${g.a}명, 영어를 좋아하는 학생이 ${g.b}명, 둘 다 좋아하는 학생이 ${g.ab}명이다. '
              '수학과 영어를 모두 좋아하지 않는 학생은 몇 명인가?', g.out,
          '수학 A, 영어 B로 놓으면 n(A ∪ B) = ${g.a} + ${g.b} − ${g.ab} = ${yo(g.un)}. 둘 다 아닌 학생은 ${g.u} − ${g.un} = ${g.out}명이에요.');
    case 1:
      final g = _regions2(r, lo: 2, hi: 12);
      final one = g.a + g.b - 2 * g.ab;
      return numQ('어느 동아리 회원 중 축구를 하는 사람이 ${g.a}명, 농구를 하는 사람이 ${g.b}명, 둘 다 하는 사람이 ${g.ab}명이다. '
              '축구와 농구 중 한 가지만 하는 사람은 몇 명인가?', one,
          '축구만 ${g.a} − ${g.ab} = ${g.a - g.ab}명, 농구만 ${g.b} − ${g.ab} = ${g.b - g.ab}명이니 모두 $one명이에요.',
          figure: venn2());
    default:
      final x = [for (var t = 0; t < 7; t++) rnd(r, 1, 6)];
      // x: A만, B만, C만, AB만, AC만, BC만, ABC
      final na = x[0] + x[3] + x[4] + x[6], nb = x[1] + x[3] + x[5] + x[6], nc = x[2] + x[4] + x[5] + x[6];
      final nab = x[3] + x[6], nac = x[4] + x[6], nbc = x[5] + x[6], nabc = x[6];
      final total = x.reduce((p, q) => p + q);
      return numQ('n(A) = $na, n(B) = $nb, n(C) = $nc, n(A ∩ B) = $nab, n(B ∩ C) = $nbc, n(C ∩ A) = $nac, n(A ∩ B ∩ C) = $nabc일 때, '
              'n(A ∪ B ∪ C)의 값은?', total,
          'n(A ∪ B ∪ C) = (세 집합의 합) − (두 개씩 겹친 것의 합) + (셋 다 겹친 것)이에요. '
              '${na + nb + nc} − ${nab + nbc + nac} + $nabc = ${yo(total)}.',
          figure: venn3());
  }
}

final ElemTree _h1Set4 = manuscriptTree(
  id: '고1-집합-04',
  title: '유한집합의 원소의 개수',
  codes: _codes3,
  summary: 'n(A ∪ B) = n(A) + n(B) − n(A ∩ B)예요. 겹치는 부분을 두 번 세지 않게 한 번 빼는 거예요. '
      'n(Aᶜ) = n(U) − n(A), n(A − B) = n(A) − n(A ∩ B)도 같은 생각이에요. 문장으로 된 문제는 집합으로 이름을 붙이고 벤 다이어그램 칸을 채우면 풀려요.',
  stages: [
    stage('고1-집합-04', 'check', _check, '개념 이해', 25, 'H1-SET-04-K', _t4Check),
    stage('고1-집합-04', 'compute', _c, '원소의 개수 공식', 25, 'H1-SET-04-C', _t4Count),
    stage('고1-집합-04', 'compute2', _c, '문장으로 된 문제', 45, 'H1-SET-04-D', _t4Word),
  ],
);

// ───────────────────────── 2순환 응용 ─────────────────────────

final ElemTree _h1SetApplied = appliedTree(
  id: '고1-집합-응용',
  title: '집합 응용',
  codes: const ['10공수2-03-01', '10공수2-03-02', '10공수2-03-03'],
  summary: '부분집합의 개수 2ⁿ, 포함 관계, 집합의 연산, n(A ∪ B) 공식을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '중학교의 약수 · 배수 · 최대공약수가 「교집합」으로 다시 나와요.',
  remember: '부분집합 2ⁿ · 진부분집합 2ⁿ − 1 · n(A ∪ B) = n(A) + n(B) − n(A ∩ B) · (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ',
  core: '원소마다 「넣는다 · 안 넣는다」를 고르면 부분집합, 겹친 부분을 한 번 빼면 합집합의 원소의 개수',
  typePrefix: 'H1-SETX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 2, 8);
        return numQ('부분집합의 개수가 ${pow2(n)}인 집합의 원소는 □개이다. □ 안에 알맞은 수는?', n,
            '부분집합의 개수는 2ⁿ이에요. 2${sup(n)} = ${pow2(n)}이니 원소는 $n개예요.');
      case 1:
        final a = rnd(r, 5, 20), b = rnd(r, 5, 20), c = rnd(r, 1, min(a, b) - 1);
        return numQ('n(A) = $a, n(B) = □, n(A ∩ B) = $c, n(A ∪ B) = ${a + b - c}일 때, □ 안에 알맞은 수는?', b,
            '${a + b - c} = $a + □ − $c이니 □ = ${a + b - c} − $a + $c = ${yo(b)}.');
      default:
        final n = rnd(r, 8, 30), k = rnd(r, 1, n - 1);
        return numQ('U = ${rangeText(n)}의 부분집합 A에 대하여 n(A) = $k일 때, n(Aᶜ) = □이다. □ 안에 알맞은 수는?', n - k,
            'n(Aᶜ) = n(U) − n(A) = $n − $k = ${yo(n - k)}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 2, 8);
        return numQ('진부분집합의 개수가 ${pow2(n) - 1}인 집합의 원소의 개수는?', n,
            '진부분집합은 2ⁿ − 1개예요. 2ⁿ = ${pow2(n)}이니 n = ${yo(n)}.');
      case 1:
        final nb = rnd(r, 5, 9), na = rnd(r, 1, nb - 2);
        return numQ('A ⊂ X ⊂ B를 만족시키는 집합 X의 개수가 ${pow2(nb - na)}이고 n(B) = $nb일 때, n(A)의 값은?', na,
            'X는 A의 원소를 꼭 갖고 나머지 n(B) − n(A)개를 고르니 2${sup(nb - na)} = ${yo(pow2(nb - na))}. n(A) = $nb − ${nb - na} = ${yo(na)}.');
      default:
        final x = rnd(r, 2, 12), y = rnd(r, 2, 12), z = rnd(r, 1, 9);
        return numQ('n(A − B) = $x, n(B − A) = $y, n(A ∪ B) = ${x + y + z}일 때, n(A ∩ B)의 값은?', z,
            'A ∪ B는 A − B, B − A, A ∩ B로 겹치지 않게 나뉘어요. ${x + y + z} − $x − $y = ${yo(z)}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final m = _richNumber(r, 12, 60), k = rnd(r, 5, 20);
        final ans = divisorsOf(m).where((d) => isPrime(d) && d <= k).length;
        return numQ('A = {x | x는 $m의 약수}, B = {x | x는 $k 이하의 소수}일 때, n(A ∩ B)의 값은?', ans,
            'A ∩ B는 $m의 약수 중 $k 이하의 소수예요. ${setText(divisorsOf(m).where((d) => isPrime(d) && d <= k))}이니 $ans개예요. 중학교 소인수분해가 여기서 쓰여요.');
      case 1:
        final n = rnd(r, 4, 9);
        final odd = (n + 1) ~/ 2;
        return numQ('집합 ${rangeText(n)}의 부분집합 중 짝수를 원소로 갖지 않는 것의 개수는?', pow2(odd),
            '짝수는 모두 빼기로 정했으니 홀수 $odd개만 넣을지 말지 고르면 돼요. 2${sup(odd)} = ${yo(pow2(odd))}(∅도 포함).');
      default:
        final ab = pickDistinct(r, 2, 6, 36);
        final p = ab[0], q = ab[1];
        final g = gcd(p, q);
        final ans = divisorsOf(p).length + divisorsOf(q).length - divisorsOf(g).length;
        return numQ('A = {x | x는 $p의 약수}, B = {x | x는 $q의 약수}일 때, n(A ∪ B)의 값은?', ans,
            'A ∩ B는 공약수, 곧 최대공약수 $g의 약수라서 n(A ∩ B) = ${yo(divisorsOf(g).length)}. '
                'n(A ∪ B) = ${divisorsOf(p).length} + ${divisorsOf(q).length} − ${divisorsOf(g).length} = ${yo(ans)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        return _t3Count(r, 3);
      case 1:
        final a = pickDistinct(r, rnd(r, 2, 4), 1, 9).toSet();
        final b = pickDistinct(r, rnd(r, 2, 4), 1, 9).toSet();
        final un = a.union(b);
        return numQ('두 집합 A = ${setText(a)}, B = ${setText(b)}에 대하여 A ∪ B의 부분집합의 개수는?', pow2(un.length),
            '먼저 A ∪ B = ${setText(un)}, 원소 ${un.length}개예요. 부분집합은 2${sup(un.length)} = ${pow2(un.length)}개예요.');
      default:
        final a = pickDistinct(r, rnd(r, 3, 4), 1, 9).toSet();
        final b = pickDistinct(r, rnd(r, 3, 4), 1, 9).toSet();
        final it = a.intersection(b), un = a.union(b);
        if (it.isEmpty) return _h1Two(r);
        final k = un.length - it.length;
        return numQ('두 집합 A = ${setText(a)}, B = ${setText(b)}에 대하여 (A ∩ B) ⊂ X ⊂ (A ∪ B)를 만족시키는 집합 X의 개수는?', pow2(k),
            'A ∩ B = ${setText(it)}, A ∪ B = ${yo(setText(un))}. X는 A ∩ B의 원소를 꼭 갖고 나머지 $k개를 고르니 2${sup(k)} = ${yo(pow2(k))}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 2, 9);
        return numQ('원소가 $n개인 집합의 부분집합의 개수는?', pow2(n), '2${sup(n)} = ${pow2(n)}');
      case 1:
        final a = rnd(r, 3, 15), b = rnd(r, 3, 15), c = rnd(r, 1, min(a, b));
        return numQ('n(A) = $a, n(B) = $b, n(A ∩ B) = $c일 때, n(A ∪ B)는?', a + b - c, '$a + $b − $c = ${a + b - c}');
      default:
        final n = rnd(r, 10, 40), k = rnd(r, 1, 9);
        return numQ('n(U) = $n, n(A) = $k일 때, n(Aᶜ)는?', n - k, '$n − $k = ${n - k}');
    }
  },
);

/// 두 단계 문제 대체(겹치는 원소가 없을 때).
ElemProblem _h1Two(Random r) {
  final n = rnd(r, 5, 8), k = rnd(r, 1, 2);
  return numQ('집합 ${rangeText(n)}의 부분집합 중 원소 ${eulReul(k == 1 ? '1' : '1, 2')} 반드시 갖는 것의 개수는?', pow2(n - k),
      '${eunNeun(k == 1 ? '1' : '1, 2')} 넣기로 정하고 나머지 ${n - k}개를 고르면 2${sup(n - k)} = ${yo(pow2(n - k))}.');
}

/// 고1 2학기 1단원 「집합」.
final ElemUnit unitH1Set = ElemUnit(
  id: 'h1-set',
  grade: 10,
  term: 2,
  title: '집합',
  achievementCodes: const ['10공수2-03-01', '10공수2-03-02', '10공수2-03-03'],
  trees: [_h1Set1, _h1Set2, _h1Set3, _h1Set4],
  applied: _h1SetApplied,
);
