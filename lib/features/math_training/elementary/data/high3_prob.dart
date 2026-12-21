/// 고3 「확률과 통계」 2단원 「확률」 (고3 과정 grade 12, 2022 개정 확률과 통계 둘째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-prob.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_prob_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위) → 대단원 평가.
///
/// 소단원
/// - 고3-확률-01 시행과 사건 · 확률의 뜻 (표본공간 · 사건 · 배반사건 · 여사건, 수학적 확률과 통계적 확률, 경우의 수로 구하는 확률)
/// - 고3-확률-02 확률의 덧셈정리와 여사건의 확률 (P(A ∪ B) = P(A) + P(B) − P(A ∩ B), 배반사건의 덧셈, 「적어도 하나」는 여사건)
/// - 고3-확률-03 조건부확률과 확률의 곱셈정리 (P(B|A) = {P(A ∩ B)/P(A)}, P(A ∩ B) = P(A)P(B|A), 분할 · 전체 확률 · 거꾸로 구하는 확률)
/// - 고3-확률-04 사건의 독립과 종속 (P(A ∩ B) = P(A)P(B), 배반사건과의 차이, 여사건끼리의 독립)
/// - 고3-확률-05 독립시행의 확률 (ₙCᵣpʳ(1 − p)ⁿ⁻ʳ, 주사위 · 동전 · 승부 · 수직선 · 좌표 이동)
///
/// 단계 key 규칙은 고등 다른 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_prob_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 확률과 통계 성취기준: [12확통02-01] 확률의 개념과 기본 성질, [12확통02-02] 확률의 덧셈정리,
/// [12확통02-03] 여사건의 확률, [12확통02-04] 조건부확률, [12확통02-05] 사건의 독립과 종속, [12확통02-06] 확률의 곱셈정리.
const List<String> _codes1 = ['12확통02-01'];
const List<String> _codes2 = ['12확통02-02', '12확통02-03'];
const List<String> _codes3 = ['12확통02-04', '12확통02-06'];
const List<String> _codes4 = ['12확통02-05'];
const List<String> _codes5 = ['12확통02-05', '12확통02-06'];
const List<String> _codesAll = [
  '12확통02-01',
  '12확통02-02',
  '12확통02-03',
  '12확통02-04',
  '12확통02-05',
  '12확통02-06',
];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// O/X: 확률값 주장(참이면 그대로, 거짓이면 그럴듯한 다른 값).
ElemProblem _probOx(Random r, String claimHead, Fr v, Fr wrong, String why) {
  final truth = r.nextBool() || wrong == v;
  final shown = truth ? v : wrong;
  return h1Ox('$claimHead ${pr(shown)}이다.', truth, why);
}

/// 경우의 수로 구한 확률 글: frStep(6, 36) → {6/36} = {1/6}, 약분이 없으면 {5/36}.
String frStep(int k, int n) {
  final f = Fr(k, n);
  if (k == 0) return '0';
  if (f.d == n) return f.text;
  return '{$k/$n} = ${f.text}';
}

/// 수가 6개 이하이면 그대로 늘어놓고, 많으면 개수만.
String _pairs(List<(int, int)> ps) => ps.length <= 6 ? '${ps.map((p) => '(${p.$1}, ${p.$2})').join(', ')}의 ${ps.length}가지' : '${ps.length}가지';

// ───────────────────────── 확률 장면(소단원 1) ─────────────────────────

/// 두 주사위 장면.
PSc h3ScTwoDice(Random r) {
  const lead = '서로 구별되는 공정한 6면 주사위 두 개를 독립적으로 던질 때, 나오는 두 눈의 수의';
  final kind = rnd(r, 0, 6);
  late String cond;
  late bool Function(int, int) ok;
  switch (kind) {
    case 0:
      final s = rnd(r, 3, 11);
      cond = '합이 $s일';
      ok = (a, b) => a + b == s;
    case 1:
      final s = rnd(r, 4, 9);
      cond = '합이 $s 이하일';
      ok = (a, b) => a + b <= s;
    case 2:
      final d = rnd(r, 1, 4);
      cond = '차가 $d일';
      ok = (a, b) => (a - b).abs() == d;
    case 3:
      cond = '곱이 짝수일';
      ok = (a, b) => (a * b).isEven;
    case 4:
      final k = rnd(r, 3, 5);
      cond = '합이 $k의 배수일';
      ok = (a, b) => (a + b) % k == 0;
    case 5:
      final k = pick(r, const [4, 6]);
      cond = '곱이 $k의 배수일';
      ok = (a, b) => (a * b) % k == 0;
    default:
      final s = rnd(r, 8, 11);
      cond = '합이 $s 이상일';
      ok = (a, b) => a + b >= s;
  }
  final ps = [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if (ok(a, b)) (a, b)];
  final p = Fr(ps.length, 36);
  return (
    text: '$lead $cond 확률',
    p: p,
    why: '모든 경우는 6 × 6 = 36가지이고, 조건에 맞는 경우는 ${_pairs(ps)}라서 확률은 ${pyo(frStep(ps.length, 36))}.',
  );
}

/// 주머니에서 동시에 꺼내기 장면.
PSc h3ScUrn(Random r) {
  final a = rnd(r, 2, 6), b = rnd(r, 2, 6), k = rnd(r, 2, min(4, a + b - 1));
  final j = rnd(r, max(0, k - b), min(a, k));
  final good = comb(a, j) * comb(b, k - j), all = comb(a + b, k);
  final want = j == k ? '모두 흰 공일' : j == 0 ? '모두 검은 공일' : '흰 공이 $j개, 검은 공이 ${k - j}개일';
  final how = j == k
      ? '흰 공 $k개를 고르는 경우는 ${cText(a, k)} = $good가지'
      : j == 0
          ? '검은 공 $k개를 고르는 경우는 ${cText(b, k)} = $good가지'
          : '흰 공 $j개와 검은 공 ${k - j}개를 고르는 경우는 ${cText(a, j)} × ${cText(b, k - j)} = $good가지';
  return (
    text: '흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 임의로 $k개의 공을 동시에 꺼낼 때, 꺼낸 공이 $want 확률',
    p: Fr(good, all),
    why: '모든 경우는 ${cText(a + b, k)} = $all가지이고, $how라서 확률은 ${pyo(frStep(good, all))}.',
  );
}

/// 동전 장면.
PSc h3ScCoin(Random r) {
  final n = rnd(r, 3, 6), k = rnd(r, 0, n);
  final good = comb(n, k), all = 1 << n;
  return (
    text: '한 개의 동전을 $n번 던질 때, 앞면이 $k번 나올 확률',
    p: Fr(good, all),
    why: '모든 경우는 2${sup(n)} = $all가지이고, 앞면이 나오는 $k번을 고르는 경우는 ${cText(n, k)} = $good가지라서 확률은 ${pyo(frStep(good, all))}.',
  );
}

/// 사건 이름을 「카드에 적힌 수가 ~일」에 맞게: 「4 이하의 수」 → 「4 이하」.
String evPred(NumEv e) => e.name.replaceAll(' 이하의 수', ' 이하').replaceAll(' 이상의 수', ' 이상');

/// 카드 한 장 장면.
PSc h3ScCard(Random r) {
  final n = rnd(r, 8, 20);
  final e = pick(r, numEvents(n));
  final k = e.set.length;
  return (
    text: '1부터 $n까지의 자연수가 하나씩 적힌 $n장의 카드 중에서 임의로 한 장을 꺼낼 때, 카드에 적힌 수가 ${evPred(e)}일 확률',
    p: Fr(k, n),
    why: '조건에 맞는 수는 ${numSet(e.set)}의 $k개라서 확률은 ${pyo(frStep(k, n))}.',
  );
}

/// 문자 나열 장면.
PSc h3ScLetters(Random r) {
  final n = rnd(r, 4, 7);
  final ls = 'ABCDEFG'.substring(0, n).split('');
  final all = factorial(n);
  final kind = rnd(r, 0, 3);
  late String cond, how;
  late int good;
  switch (kind) {
    case 0:
      good = factorial(n - 1) * 2;
      cond = 'A와 B가 서로 이웃할';
      how = 'A와 B를 한 묶음으로 보면 ${n - 1}! × 2 = $good가지';
    case 1:
      good = all - factorial(n - 1) * 2;
      cond = 'A와 B가 서로 이웃하지 않을';
      how = '이웃하는 경우 ${n - 1}! × 2 = ${factorial(n - 1) * 2}가지를 빼면 $good가지';
    case 2:
      good = 2 * factorial(n - 2);
      cond = 'A와 B가 양 끝에 올';
      how = 'A와 B를 양 끝에 놓는 2가지, 나머지를 나열하는 ${n - 2}!가지라서 $good가지';
    default:
      good = 2 * (n - 2) * factorial(n - 2);
      cond = 'A와 B 사이에 다른 문자가 정확히 한 개 올';
      how = '사이에 올 문자 ${n - 2}가지, A와 B의 순서 2가지, A, B와 그 사이 문자를 한 묶음으로 본 나열 ${n - 2}!가지라서 $good가지';
  }
  return (
    text: '${ls.join(', ')}의 $n개의 문자를 일렬로 임의로 나열할 때, $cond 확률',
    p: Fr(good, all),
    why: '모든 경우는 $n! = $all가지이고, $how라서 확률은 ${pyo(frStep(good, all))}.',
  );
}

/// 줄 서기 장면.
PSc h3ScSeat(Random r) {
  final m = rnd(r, 2, 4), w = rnd(r, 2, 3);
  final all = factorial(m + w);
  if (r.nextBool()) {
    final good = factorial(m) * perm(m + 1, w);
    return (
      text: '남학생 $m명과 여학생 $w명이 일렬로 임의로 설 때, 여학생끼리 서로 이웃하지 않을 확률',
      p: Fr(good, all),
      why: '모든 경우는 ${m + w}! = $all가지예요. 남학생 $m명을 먼저 세우고($m!가지) 그 사이와 양 끝 ${m + 1}곳 중 $w곳에 여학생을 세우면 '
          '${sub(m + 1)}P${sub(w)} = ${perm(m + 1, w)}가지라서 $good가지, 확률은 ${pyo(frStep(good, all))}.',
    );
  }
  final good = w * (w - 1) * factorial(m + w - 2);
  return (
    text: '남학생 $m명과 여학생 $w명이 일렬로 임의로 설 때, 양 끝에 모두 여학생이 설 확률',
    p: Fr(good, all),
    why: '모든 경우는 ${m + w}! = $all가지예요. 양 끝에 설 여학생을 고르는 $w × ${w - 1}가지, 가운데 ${m + w - 2}명을 세우는 ${m + w - 2}!가지라서 $good가지, 확률은 ${pyo(frStep(good, all))}.',
  );
}

/// 카드 두 장 장면.
PSc h3ScTwoCards(Random r) {
  final n = rnd(r, 6, 12);
  final kind = rnd(r, 0, 3);
  late String cond;
  late bool Function(int, int) ok;
  switch (kind) {
    case 0:
      cond = '두 수의 합이 짝수일';
      ok = (a, b) => (a + b).isEven;
    case 1:
      cond = '두 수의 곱이 짝수일';
      ok = (a, b) => (a * b).isEven;
    case 2:
      final k = rnd(r, 3, 5);
      cond = '두 수의 합이 $k의 배수일';
      ok = (a, b) => (a + b) % k == 0;
    default:
      final d = rnd(r, 2, n ~/ 2);
      cond = '두 수의 차가 $d 이상일';
      ok = (a, b) => (a - b).abs() >= d;
  }
  var good = 0;
  for (var a = 1; a <= n; a++) {
    for (var b = a + 1; b <= n; b++) {
      if (ok(a, b)) good++;
    }
  }
  final all = comb(n, 2);
  return (
    text: '1부터 $n까지의 자연수가 하나씩 적힌 $n장의 카드 중에서 임의로 2장을 동시에 꺼낼 때, 꺼낸 카드에 적힌 $cond 확률',
    p: Fr(good, all),
    why: '모든 경우는 ${cText(n, 2)} = $all가지이고, 조건에 맞는 두 수의 쌍은 $good가지라서 확률은 ${pyo(frStep(good, all))}.',
  );
}

/// 주사위 세 번 장면.
PSc h3ScThreeDice(Random r) {
  final kind = rnd(r, 0, 3);
  late String cond;
  late bool Function(int, int, int) ok;
  switch (kind) {
    case 0:
      final s = pick(r, const [4, 5, 6, 7, 15, 16, 17]);
      cond = '세 눈의 수의 합이 $s일';
      ok = (a, b, c) => a + b + c == s;
    case 1:
      cond = '세 눈의 수가 모두 다를';
      ok = (a, b, c) => a != b && b != c && a != c;
    case 2:
      final s = rnd(r, 2, 5);
      cond = '세 눈의 수가 모두 $s 이하일';
      ok = (a, b, c) => a <= s && b <= s && c <= s;
    default:
      cond = '세 눈의 수의 곱이 짝수일';
      ok = (a, b, c) => (a * b * c).isEven;
  }
  var good = 0;
  for (var a = 1; a <= 6; a++) {
    for (var b = 1; b <= 6; b++) {
      for (var c = 1; c <= 6; c++) {
        if (ok(a, b, c)) good++;
      }
    }
  }
  return (
    text: '한 개의 주사위를 세 번 던질 때, 나오는 $cond 확률',
    p: Fr(good, 216),
    why: '모든 경우는 6³ = 216가지이고, 조건에 맞는 경우는 $good가지라서 확률은 ${pyo(frStep(good, 216))}.',
  );
}

// ───────────────────────── 두 사건의 네 부분(벤 다이어그램) ─────────────────────────

/// 두 사건 식과 그 식이 차지하는 네 부분 [A ∩ B, A ∩ Bᶜ, Aᶜ ∩ B, Aᶜ ∩ Bᶜ].
const Map<String, List<int>> kPExpr = {
  'A': [1, 1, 0, 0],
  'B': [1, 0, 1, 0],
  'A ∩ B': [1, 0, 0, 0],
  'A ∪ B': [1, 1, 1, 0],
  'Aᶜ': [0, 0, 1, 1],
  'Bᶜ': [0, 1, 0, 1],
  'Aᶜ ∩ Bᶜ': [0, 0, 0, 1],
  'A ∩ Bᶜ': [0, 1, 0, 0],
  'Aᶜ ∩ B': [0, 0, 1, 0],
  'Aᶜ ∪ Bᶜ': [0, 1, 1, 1],
};

/// 네 부분의 확률.
typedef Venn4 = List<Fr>;

Fr pOf(Venn4 v, String e) {
  final m = kPExpr[e]!;
  var s = fi(0);
  for (var i = 0; i < 4; i++) {
    if (m[i] == 1) s = s + v[i];
  }
  return s;
}

/// 분모가 [d]인 네 부분(배반이면 A ∩ B = 0).
Venn4 randVenn(Random r, {bool exclusive = false}) {
  while (true) {
    final d = pick(r, const [6, 8, 10, 12, 15, 20]);
    final cuts = <int>{};
    final need = exclusive ? 2 : 3;
    while (cuts.length < need) {
      cuts.add(rnd(r, 1, d - 1));
    }
    final cs = cuts.toList()..sort();
    final parts = <int>[cs[0], for (var i = 1; i < cs.length; i++) cs[i] - cs[i - 1], d - cs.last];
    if (parts.any((x) => x <= 0)) continue;
    parts.shuffle(r);
    return exclusive ? [fi(0), Fr(parts[0], d), Fr(parts[1], d), Fr(parts[2], d)] : [for (final x in parts) Fr(x, d)];
  }
}

/// 0/1 벡터들(+ 전체 1)로 [target]을 만들 수 있는지(유리 계수 소거).
bool _spans(List<List<num>> rows, List<num> target) {
  int rank(List<List<num>> m) {
    final a = [for (final row in m) [for (final x in row) x.toDouble()]];
    var rk = 0;
    for (var c = 0; c < 4 && rk < a.length; c++) {
      var piv = -1;
      for (var i = rk; i < a.length; i++) {
        if (a[i][c].abs() > 1e-7) {
          piv = i;
          break;
        }
      }
      if (piv < 0) continue;
      final t = a[piv];
      a[piv] = a[rk];
      a[rk] = t;
      for (var i = 0; i < a.length; i++) {
        if (i == rk) continue;
        final f = a[i][c] / a[rk][c];
        for (var j = 0; j < 4; j++) {
          a[i][j] -= f * a[rk][j];
        }
      }
      rk++;
    }
    return rk;
  }

  return rank(rows) == rank([...rows, target]);
}

/// 덧셈정리 계산: 주어진 식 [k]개로 [target]이 하나로 정해지는 문제.
({String givens, String target, Fr ans, Venn4 v}) pAlgebra(Random r, {bool exclusive = false, List<String>? targets, int k = 3}) {
  final names = kPExpr.keys.toList();
  while (true) {
    final v = randVenn(r, exclusive: exclusive);
    final target = pick(r, targets ?? names);
    if (exclusive && (target == 'A ∩ B' || target == 'Aᶜ ∪ Bᶜ')) continue;
    final gs = (names.toList()..shuffle(r)).where((e) => e != target).take(exclusive ? k - 1 : k).toList();
    if (exclusive && (gs.contains('A ∩ B') || gs.contains('Aᶜ ∪ Bᶜ'))) continue;
    final rows = <List<num>>[
      [1, 1, 1, 1],
      if (exclusive) [1, 0, 0, 0],
      for (final g in gs) kPExpr[g]!,
    ];
    if (!_spans(rows, kPExpr[target]!)) continue;
    // 주어진 식끼리 중복(서로 결정)되지 않게: 하나라도 빼면 정해지지 않아야 한다.
    var minimal = true;
    for (var i = 0; i < gs.length; i++) {
      final sub = [for (var j = 0; j < rows.length; j++) if (j != rows.length - gs.length + i) rows[j]];
      if (_spans(sub, kPExpr[target]!)) minimal = false;
    }
    if (!minimal) continue;
    final ans = pOf(v, target);
    if (ans.n == 0 || ans.n == ans.d) continue;
    final givens = [for (final g in gs) '${pP(g)} = ${pOf(v, g).text}'].join(', ');
    return (givens: givens, target: target, ans: ans, v: v);
  }
}

/// 네 부분 풀이 한 줄.
String vennWhy(Venn4 v) => '네 부분 A ∩ B, A ∩ Bᶜ, Aᶜ ∩ B, Aᶜ ∩ Bᶜ의 확률을 차례로 구하면 '
    '${v[0].text}, ${v[1].text}, ${v[2].text}, ${pyo(v[3].text)}(P(A ∪ B) = P(A) + P(B) − P(A ∩ B), P(Aᶜ) = 1 − P(A), 네 부분의 합은 1).';

/// 값을 묻는 5지선다(확률값).
ElemProblem pValQ(Random r, String prompt, Fr ans, String why, {Iterable<Fr> extra = const []}) {
  final ws = [for (final w in probWrong(ans, extra)) w.text];
  return h1Choice(r, '$prompt (기약분수로)', ans.text, ws, why);
}

/// 조건부확률 글의 사건 이름: 'A' · 'B' · 'Aᶜ' · 'Bᶜ'.
List<int> _andMask(String x, String y) => [for (var i = 0; i < 4; i++) kPExpr[x]![i] * kPExpr[y]![i]];

/// P(X|Y) 값.
Fr pCond(Venn4 v, String x, String y) {
  var num = fi(0);
  final m = _andMask(x, y);
  for (var i = 0; i < 4; i++) {
    if (m[i] == 1) num = num + v[i];
  }
  return num / pOf(v, y);
}

/// 주어진 값 한 개: 'A ∪ B' 꼴은 P(…), 'B|A' 꼴은 조건부확률.
({String text, List<num> row}) _given(Venn4 v, String g) {
  if (g.contains('|')) {
    final [x, y] = g.split('|');
    final c = pCond(v, x, y);
    final m = _andMask(x, y), my = kPExpr[y]!;
    return (text: '${pC(x, y)} = ${c.text}', row: [for (var i = 0; i < 4; i++) m[i] - c.n / c.d * my[i]]);
  }
  final m = kPExpr[g]!;
  return (text: '${pP(g)} = ${pOf(v, g).text}', row: [for (final x in m) x, 0]);
}

/// 조건부확률 계산: 주어진 값(P · 조건부확률) [k]개로 목표가 정해지는 문제. 목표가 'B|A' 꼴이면 조건부확률.
({String givens, String target, Fr ans, Venn4 v}) condAlgebra(Random r, {required List<String> pool, required List<String> targets, int k = 3}) {
  while (true) {
    final v = randVenn(r);
    final target = pick(r, targets);
    final gs = (pool.toList()..shuffle(r)).where((e) => e != target).take(k).toList();
    // 행: 네 부분 계수 + 상수(오른쪽 값은 확인하지 않고 결정 여부만 본다).
    final rows = <List<num>>[
      [1, 1, 1, 1],
      for (final g in gs) _given(v, g).row.sublist(0, 4),
    ];
    final needs = target.contains('|')
        ? [_andMask(target.split('|')[0], target.split('|')[1]), kPExpr[target.split('|')[1]]!]
        : [kPExpr[target]!];
    if (!needs.every((t) => _spans(rows, t))) continue;
    var minimal = true;
    for (var i = 1; i < rows.length; i++) {
      final sub = [for (var j = 0; j < rows.length; j++) if (j != i) rows[j]];
      if (needs.every((t) => _spans(sub, t))) minimal = false;
    }
    if (!minimal) continue;
    final ans = target.contains('|') ? pCond(v, target.split('|')[0], target.split('|')[1]) : pOf(v, target);
    if (ans.n == 0 || ans.n == ans.d) continue;
    final givens = [for (final g in gs) _given(v, g).text].join(', ');
    final tText = target.contains('|') ? pC(target.split('|')[0], target.split('|')[1]) : pP(target);
    return (givens: givens, target: tText, ans: ans, v: v);
  }
}

// ───────────────────────── 고3-확률-01 시행과 사건 · 확률의 뜻 ─────────────────────────

const List<_Fact> _f1 = [
  ('한 개의 주사위를 던지는 시행에서 표본공간은 {1, 2, 3, 4, 5, 6}이다.', true, '나올 수 있는 모든 결과의 집합이 표본공간이에요.'),
  ('두 사건 A, B가 서로 배반사건이면 A ∩ B = ∅이다.', true, '동시에 일어나지 않는 두 사건이 배반사건이라 공통인 결과가 없어요.'),
  ('사건 A와 그 여사건 Aᶜ는 서로 배반사건이 아니다.', false, 'A ∩ Aᶜ = ∅이라 A와 Aᶜ는 항상 서로 배반사건이에요.'),
  ('어떤 시행에서 사건 A가 일어날 확률 P(A)는 0 ≤ P(A) ≤ 1을 만족시킨다.', true, '0 ≤ n(A) ≤ n(S)라서 확률은 0 이상 1 이하예요.'),
  ('표본공간 S에서 반드시 일어나는 사건의 확률은 1이다.', true, '반드시 일어나는 사건은 S 자신이라 P(S) = {n(S)/n(S)} = 1이에요.'),
  ('절대로 일어나지 않는 사건의 확률은 1이다.', false, '절대로 일어나지 않는 사건은 ∅이라 확률은 0이에요.'),
  ('표본공간 S의 각 근원사건이 일어날 가능성이 모두 같을 때, 사건 A가 일어날 확률은 P(A) = {n(A)/n(S)}이다.', true, '이것이 수학적 확률의 뜻이에요.'),
  ('한 개의 동전을 한 번 던지는 시행에서 표본공간의 원소의 개수는 3이다.', false, '표본공간은 {앞면, 뒷면}이라 원소는 2개예요.'),
  ('한 개의 동전을 두 번 던지는 시행에서 표본공간의 원소의 개수는 4이다.', true, '(앞, 앞), (앞, 뒤), (뒤, 앞), (뒤, 뒤)의 4개예요.'),
  ('통계적 확률은 시행 횟수와 관계없이 항상 수학적 확률과 같다.', false, '통계적 확률은 시행 횟수를 충분히 크게 할 때 상대도수가 가까워지는 값이에요. 횟수가 적으면 수학적 확률과 다를 수 있어요.'),
  ('같은 시행을 n번 반복할 때 사건 A가 일어난 횟수를 x라 하면, n이 충분히 클 때 상대도수 {x/n}이 가까워지는 일정한 값을 사건 A의 통계적 확률이라 한다.', true, '시행을 많이 반복해서 얻는 확률이 통계적 확률이에요.'),
  ('두 사건 A, B가 서로 배반사건이면 A ∪ B = S이다.', false, '배반사건은 A ∩ B = ∅일 뿐이에요. 주사위에서 1의 눈과 2의 눈이 나오는 사건은 배반사건이지만 합하면 S가 아니에요.'),
  ('사건 A의 여사건은 사건 A가 일어나지 않는 사건이다.', true, 'Aᶜ = S − A, A가 일어나지 않는 사건이에요.'),
  ('한 개의 주사위를 던지는 시행에서 짝수의 눈이 나오는 사건과 3의 배수의 눈이 나오는 사건은 서로 배반사건이다.', false, '{2, 4, 6} ∩ {3, 6} = {6}이라 동시에 일어날 수 있어요.'),
  ('한 개의 주사위를 던지는 시행에서 홀수의 눈이 나오는 사건과 짝수의 눈이 나오는 사건은 서로 배반사건이다.', true, '{1, 3, 5} ∩ {2, 4, 6} = ∅이에요.'),
  ('공사건 ∅은 모든 사건과 서로 배반사건이다.', true, '어떤 사건 A에 대해서도 A ∩ ∅ = ∅이에요.'),
  ('P(A) = 0이면 사건 A는 반드시 일어나는 사건이다.', false, '확률이 0인 사건은 일어나지 않는 사건이에요. 반드시 일어나는 사건의 확률은 1이에요.'),
  ('한 개의 원소로 이루어진 사건을 근원사건이라 한다.', true, '주사위에서 {3}처럼 더 나눌 수 없는 사건이 근원사건이에요.'),
  ('서로 다른 두 개의 주사위를 동시에 던지는 시행에서 표본공간의 원소의 개수는 12이다.', false, '눈의 순서쌍 (a, b)가 6 × 6 = 36가지예요.'),
  ('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 7인 사건의 원소의 개수는 6이다.', true, '(1, 6), (2, 5), (3, 4), (4, 3), (5, 2), (6, 1)의 6개예요.'),
  ('두 사건 A, B에 대하여 A ⊂ B이면 P(A) > P(B)이다.', false, 'A ⊂ B이면 n(A) ≤ n(B)라서 P(A) ≤ P(B)예요.'),
  ('두 사건 A, B에 대하여 A ⊂ B이면 P(A) ≤ P(B)이다.', true, 'A ⊂ B이면 n(A) ≤ n(B)라서 P(A) ≤ P(B)예요.'),
];

/// 두 주사위 합 O/X.
ElemProblem _diceSumOx(Random r) {
  final s = rnd(r, 2, 12);
  final k = 6 - (s - 7).abs();
  final v = Fr(k, 36);
  final wrong = Fr(k == 1 ? 2 : k + pick(r, const [1, -1]), 36);
  return _probOx(r, '서로 구별되는 공정한 6면 주사위 두 개를 독립적으로 던질 때, 나오는 두 눈의 수의 합이 $s일 확률은', v, wrong,
      '합이 $s인 경우는 $k가지라서 확률은 ${pyo(frStep(k, 36))}.');
}

/// 주사위 두 사건이 배반사건인지 O/X.
ElemProblem _exclusiveOx(Random r) {
  final evs = numEvents(6);
  final want = r.nextBool();
  while (true) {
    final a = pick(r, evs), b = pick(r, evs);
    if (a.name == b.name) continue;
    final inter = a.set.intersection(b.set);
    if (inter.isEmpty != want) continue;
    final why = '두 사건을 집합으로 쓰면 ${numSet(a.set)}, ${pira(numSet(b.set))} 교집합이 '
        '${inter.isEmpty ? '∅이에요. 동시에 일어나지 않으니 배반사건이에요.' : '${pyo(numSet(inter))}. 동시에 일어날 수 있어 배반사건이 아니에요.'}';
    return h1Ox('한 개의 주사위를 던지는 시행에서 ${dieEv(a)}과 ${dieEv(b)}은 서로 배반사건이다.', want, why);
  }
}

/// 표본공간 · 사건의 원소의 개수, 통계적 확률.
ElemProblem _t1Count(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final a = rnd(r, 1, 3), b = rnd(r, 1, 2);
      final v = powInt(2, a) * powInt(6, b);
      return intChoice(r, '서로 다른 동전 $a개와 서로 다른 주사위 $b개를 동시에 던지는 시행에서 표본공간의 원소의 개수는?', v,
          '동전 하나는 2가지, 주사위 하나는 6가지라서 2${a == 1 ? '' : sup(a)} × 6${b == 1 ? '' : sup(b)} = ${pyo('$v')}.');
    case 1:
      final s = rnd(r, 2, 12);
      final k = 6 - (s - 7).abs();
      return intChoice(r, '서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s인 사건의 원소의 개수는?', k,
          '합이 $s인 순서쌍 (a, b)를 세면 ${pyo('$k')}.');
    default:
      final n = pick(r, const [200, 400, 500, 1000]);
      while (true) {
        final k = rnd(r, n ~/ 10, n * 9 ~/ 10) ~/ 10 * 10;
        final p = Fr(k, n);
        if (k == 0) continue;
        return pChoice(r, (
          text: '어느 압정을 $n번 던졌더니 바늘이 위로 향한 것이 $k번이었다. 이 결과로 구한, 바늘이 위로 향할 통계적 확률',
          p: p,
          why: '상대도수 {$k/$n}을 통계적 확률로 봐요. 약분하면 ${pyo(p.text)}.',
        ));
      }
  }
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 || 4 => _fact(r, _f1),
      1 => _diceSumOx(r),
      2 => _exclusiveOx(r),
      _ => _t1Count(r),
    };

ElemProblem _t1Calc(Random r, int i) => switch (i % 4) {
      0 => pAny(r, h3ScTwoDice(r)),
      1 => pAny(r, h3ScUrn(r)),
      2 => pAny(r, h3ScCoin(r)),
      _ => pAny(r, h3ScCard(r)),
    };

ElemProblem _t1Deep(Random r, int i) => switch (i % 4) {
      0 => pAny(r, h3ScLetters(r)),
      1 => pAny(r, h3ScSeat(r)),
      2 => pAny(r, h3ScTwoCards(r)),
      _ => pAny(r, h3ScThreeDice(r)),
    };

final ElemTree _h3Prob1 = manuscriptTree(
  id: '고3-확률-01',
  title: '시행과 사건 · 확률의 뜻',
  codes: _codes1,
  summary: '시행에서 나올 수 있는 모든 결과의 집합이 표본공간 S, 그 부분집합이 사건이에요. 가능한 결과가 유한하고 같은 확률로 일어나면 '
      'P(A) = {n(A)/n(S)}로 구하고(수학적 확률), 같은 조건에서 시행을 독립적으로 많이 반복해 얻은 상대도수로 확률을 추정할 수 있어요.',
  stages: [
    stage('고3-확률-01', 'check', _check, '개념 이해', 25, 'H3-PB-01-K', _t1Check),
    stage('고3-확률-01', 'compute', _c, '주사위 · 공 꺼내기 · 동전 · 카드의 확률', 45, 'H3-PB-01-C', _t1Calc),
    stage('고3-확률-01', 'compute2', _c, '나열 · 줄 서기 · 카드 두 장 · 주사위 세 번', 60, 'H3-PB-01-D', _t1Deep),
  ],
);

// ───────────────────────── 고3-확률-02 확률의 덧셈정리와 여사건의 확률 ─────────────────────────

const List<_Fact> _f2 = [
  ('두 사건 A, B에 대하여 P(A ∪ B) = P(A) + P(B) − P(A ∩ B)이다.', true, '두 번 더한 A ∩ B를 한 번 빼는 것이 확률의 덧셈정리예요.'),
  ('P(A ∪ B) = P(A) + P(B)는 모든 두 사건 A, B에 대하여 성립한다.', false, 'A ∩ B ≠ ∅이면 공통 부분을 두 번 더하게 돼요. 배반사건일 때만 성립해요.'),
  ('두 사건 A, B가 서로 배반사건이면 P(A ∪ B) = P(A) + P(B)이다.', true, 'P(A ∩ B) = 0이라 덧셈정리에서 뺄 부분이 없어요.'),
  ('사건 A의 여사건 Aᶜ에 대하여 P(Aᶜ) = 1 − P(A)이다.', true, 'A와 Aᶜ는 배반사건이고 A ∪ Aᶜ = S라서 P(A) + P(Aᶜ) = 1이에요.'),
  ('P(A ∪ B) = 1이면 두 사건 A, B는 서로 배반사건이다.', false, 'A = B = S이면 P(A ∪ B) = 1이지만 A ∩ B = S ≠ ∅이에요.'),
  ('「적어도 하나가 일어날 확률」은 1에서 「하나도 일어나지 않을 확률」을 빼서 구할 수 있다.', true, '「적어도 하나」의 여사건이 「하나도 일어나지 않음」이에요.'),
  ('P(A) = {1/2}, P(B) = {2/3}인 두 사건 A, B는 서로 배반사건일 수 있다.', false, '배반사건이면 P(A ∪ B) = {1/2} + {2/3} = {7/6} > 1이 되어 모순이에요.'),
  ('두 사건 A, B에 대하여 P(A ∩ B) ≤ P(A)이다.', true, 'A ∩ B ⊂ A라서 P(A ∩ B) ≤ P(A)예요.'),
  ('P(A ∪ B) < P(A)인 두 사건 A, B가 있다.', false, 'A ⊂ A ∪ B라서 항상 P(A) ≤ P(A ∪ B)예요.'),
  ('두 사건 A, B에 대하여 P(A ∪ B) ≤ P(A) + P(B)이다.', true, 'P(A ∪ B) = P(A) + P(B) − P(A ∩ B)이고 P(A ∩ B) ≥ 0이에요.'),
  ('(A ∪ B)ᶜ = Aᶜ ∩ Bᶜ이므로 P(Aᶜ ∩ Bᶜ) = 1 − P(A ∪ B)이다.', true, '드모르간의 법칙과 여사건의 확률을 함께 쓴 거예요.'),
  ('두 사건 A, B에 대하여 P(Aᶜ ∩ Bᶜ) = 1 − P(A ∩ B)이다.', false, 'Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ라서 P(Aᶜ ∩ Bᶜ) = 1 − P(A ∪ B)예요.'),
  ('두 사건 A, B에 대하여 P(A ∩ Bᶜ) = P(A) − P(A ∩ B)이다.', true, 'A는 A ∩ B와 A ∩ Bᶜ로 겹치지 않게 나뉘어요.'),
  ('P(A ∩ Bᶜ) = P(A) − P(B)는 모든 두 사건 A, B에 대하여 성립한다.', false, 'P(A ∩ Bᶜ) = P(A) − P(A ∩ B)예요. B ⊂ A일 때만 P(A) − P(B)와 같아요.'),
  ('세 사건 A, B, C 중 어느 두 사건도 서로 배반사건이면 P(A ∪ B ∪ C) = P(A) + P(B) + P(C)이다.', true, '겹치는 부분이 없으니 그대로 더해요.'),
  ('한 개의 주사위를 두 번 던질 때 6의 눈이 적어도 한 번 나올 확률은 {1/3}이다.', false, '1 − ({5/6})² = {11/36}이에요. {1/6} + {1/6}은 두 번 모두 6인 경우를 두 번 센 값이에요.'),
  ('한 개의 동전을 세 번 던질 때 앞면이 적어도 한 번 나올 확률은 {7/8}이다.', true, '1 − ({1/2})³ = 1 − {1/8} = {7/8}이에요.'),
  ('사건 A의 여사건 Aᶜ에 대하여 P(Aᶜ) = P(A) − 1이다.', false, 'P(Aᶜ) = 1 − P(A)예요. P(A) − 1은 0 이하라 확률이 될 수 없어요.'),
  ('두 사건 A, B에 대하여 P(A ∪ B) + P(Aᶜ ∩ Bᶜ) = 1이다.', true, 'Aᶜ ∩ Bᶜ는 A ∪ B의 여사건이에요.'),
  ('두 사건 A, B가 서로 배반사건이면 P(Aᶜ ∪ Bᶜ) = 0이다.', false, 'Aᶜ ∪ Bᶜ = (A ∩ B)ᶜ = ∅ᶜ = S라서 확률은 1이에요.'),
];

/// 덧셈정리 O/X.
ElemProblem _unionOx(Random r) {
  final v = randVenn(r);
  final a = pOf(v, 'A'), b = pOf(v, 'B'), c = pOf(v, 'A ∩ B'), u = pOf(v, 'A ∪ B');
  final sum = a + b;
  final wrong = sum.n < sum.d && sum != u ? sum : u + Fr(1, u.d * 2) == fi(1) ? u - Fr(1, u.d * 2) : u + Fr(1, u.d * 2);
  return _probOx(r, '두 사건 A, B에 대하여 P(A) = ${a.text}, P(B) = ${b.text}, P(A ∩ B) = ${c.text}일 때, P(A ∪ B)의 값은', u, wrong,
      'P(A ∪ B) = ${a.text} + ${b.text} − ${c.text} = ${pyo(u.text)}.');
}

/// 「적어도 한 번」 O/X.
ElemProblem _atLeastOx(Random r) {
  if (r.nextBool()) {
    final n = rnd(r, 2, 5);
    final v = fi(1) - Fr(1, 1 << n);
    return _probOx(r, '한 개의 동전을 $n번 던질 때, 앞면이 적어도 한 번 나올 확률은', v, Fr(1, 1 << n) == v ? Fr(n, 1 << n) : Fr(1, 1 << n),
        '여사건은 「$n번 모두 뒷면」이라 1 − ({1/2})${sup(n)} = ${pyo(v.text)}.');
  }
  final n = rnd(r, 2, 3);
  final v = fi(1) - frPowP(Fr(5, 6), n);
  return _probOx(r, '한 개의 주사위를 $n번 던질 때, 6의 눈이 적어도 한 번 나올 확률은', v, Fr(n, 6),
      '여사건은 「$n번 모두 6이 아닌 눈」이라 1 − ({5/6})${sup(n)} = ${pyo(v.text)}. ${peun('{$n/6}')} 6이 여러 번 나오는 경우를 겹쳐 센 값이에요.');
}

/// 덧셈정리 계산(5지선다).
ElemProblem _algQ(Random r, {bool exclusive = false, List<String>? targets}) {
  final q = pAlgebra(r, exclusive: exclusive, targets: targets);
  final head = exclusive ? '두 사건 A, B가 서로 배반사건이고 ${q.givens}일 때,' : '두 사건 A, B에 대하여 ${q.givens}일 때,';
  return pValQ(r, '$head ${pP(q.target)}의 값은?', q.ans, '${vennWhy(q.v)} 그래서 ${pP(q.target)} = ${pyo(q.ans.text)}.');
}

/// 배수 카드(덧셈정리).
PSc h3ScMultiples(Random r) {
  while (true) {
    final n = rnd(r, 20, 60), a = rnd(r, 2, 6), b = rnd(r, 3, 9);
    if (a >= b || b % a == 0) continue;
    final l = a * b ~/ gcd(a, b);
    if (l > n) continue;
    final na = n ~/ a, nb = n ~/ b, nl = n ~/ l;
    final good = na + nb - nl;
    return (
      text: '1부터 $n까지의 자연수가 하나씩 적힌 $n장의 카드 중에서 임의로 한 장을 꺼낼 때, 카드에 적힌 수가 $a의 배수 또는 $b의 배수일 확률',
      p: Fr(good, n),
      why: '$a의 배수 $na개, $b의 배수 $nb개, 둘 다인 $l의 배수 $nl개라서 확률은 {$na/$n} + {$nb/$n} − {$nl/$n} = ${pyo(frStep(good, n))}.',
    );
  }
}

/// 「적어도 하나」 장면.
PSc h3ScAtLeast(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final a = rnd(r, 2, 6), b = rnd(r, 3, 7), k = rnd(r, 2, min(4, b));
      final none = comb(b, k), all = comb(a + b, k);
      return (
        text: '흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 임의로 $k개의 공을 동시에 꺼낼 때, 꺼낸 공 중 흰 공이 적어도 한 개일 확률',
        p: fi(1) - Fr(none, all),
        why: '여사건은 「$k개 모두 검은 공」이고 그 확률은 {${cText(b, k)}/${cText(a + b, k)}} = ${pira(frStep(none, all))} 구하는 확률은 1 − ${Fr(none, all).text} = ${pyo((fi(1) - Fr(none, all)).text)}.',
      );
    case 1:
      final m = rnd(r, 3, 6), w = rnd(r, 2, 5), k = rnd(r, 2, min(4, m));
      final none = comb(m, k), all = comb(m + w, k);
      return (
        text: '남학생 $m명과 여학생 $w명 중에서 임의로 $k명의 대표를 뽑을 때, 여학생이 적어도 한 명 뽑힐 확률',
        p: fi(1) - Fr(none, all),
        why: '여사건은 「남학생만 $k명」이고 그 확률은 {${cText(m, k)}/${cText(m + w, k)}} = ${pira(frStep(none, all))} 구하는 확률은 1 − ${Fr(none, all).text} = ${pyo((fi(1) - Fr(none, all)).text)}.',
      );
    default:
      final n = rnd(r, 2, 3);
      final face = rnd(r, 1, 6);
      final v = fi(1) - frPowP(Fr(5, 6), n);
      return (
        text: '한 개의 주사위를 $n번 던질 때, $face의 눈이 적어도 한 번 나올 확률',
        p: v,
        why: '여사건은 「$n번 모두 ${pga('$face')} 아닌 눈」이라 1 − {${powInt(5, n)}/${powInt(6, n)}} = ${pyo(v.text)}.',
      );
  }
}

/// 「또는」 나열 장면.
PSc h3ScOrLetters(Random r) {
  final n = rnd(r, 4, 7);
  final ls = 'ABCDEFG'.substring(0, n).split('');
  final all = factorial(n);
  final a = factorial(n - 1), both = factorial(n - 2);
  final good = 2 * a - both;
  return (
    text: '${ls.join(', ')}의 $n개의 문자를 일렬로 임의로 나열할 때, A가 맨 앞에 오거나 B가 맨 뒤에 올 확률',
    p: Fr(good, all),
    why: '모든 경우는 $n! = $all가지예요. A가 맨 앞 ${n - 1}! = $a가지, B가 맨 뒤 $a가지, 둘 다인 경우 ${n - 2}! = $both가지라서 $a + $a − $both = $good가지, 확률은 ${pyo(frStep(good, all))}.',
  );
}

/// 특정 두 사람 중 적어도 한 명이 양 끝.
PSc h3ScEnds(Random r) {
  final n = rnd(r, 4, 7);
  final none = Fr((n - 2) * (n - 3), n * (n - 1));
  return (
    text: 'A, B를 포함한 $n명이 일렬로 임의로 설 때, A와 B 중 적어도 한 명이 양 끝 중 한 곳에 설 확률',
    p: fi(1) - none,
    why: '여사건은 「양 끝에 A, B가 아닌 두 사람이 서는 것」이고 그 확률은 {${n - 2} × ${n - 3}/$n × ${n - 1}} = ${pira(none.text)} 구하는 확률은 1 − ${none.text} = ${pyo((fi(1) - none).text)}.',
  );
}

/// P(A ∩ B)의 최댓값 + 최솟값.
ElemProblem _rangeQ(Random r) {
  while (true) {
    final d = pick(r, const [6, 8, 10, 12]);
    final a = Fr(rnd(r, 1, d - 1), d), b = Fr(rnd(r, 1, d - 1), d);
    final lo0 = a + b - fi(1);
    final lo = lo0.n > 0 ? lo0 : fi(0);
    final hi = a.n * b.d <= b.n * a.d ? a : b;
    final s = lo + hi;
    if (s.n == 0 || s.n >= s.d) continue;
    return pValQ(r, '두 사건 A, B에 대하여 P(A) = ${a.text}, P(B) = ${b.text}일 때, P(A ∩ B)의 최댓값을 M, 최솟값을 m이라 하자. M + m의 값은?', s,
        'A ∩ B는 A와 B 둘 다에 들어 있어 P(A ∩ B) ≤ ${pyo(hi.text)}. 또 P(A ∪ B) = P(A) + P(B) − P(A ∩ B) ≤ 1이라 P(A ∩ B) ≥ ${(a + b).text} − 1이고, 확률은 0 이상이라 m = ${pyo(lo.text)}. M = ${pira(hi.text)} M + m = ${pyo(s.text)}.',
        extra: [hi, lo0.n > 0 ? hi : a + b]);
  }
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 || 3 => _fact(r, _f2),
      1 => _unionOx(r),
      2 => _atLeastOx(r),
      _ => _algQ(r, exclusive: true),
    };

ElemProblem _t2Calc(Random r, int i) => switch (i % 4) {
      0 => _algQ(r, targets: const ['A ∪ B', 'A ∩ B', 'Aᶜ ∩ Bᶜ', 'A ∩ Bᶜ']),
      1 => pAny(r, h3ScMultiples(r)),
      2 => pAny(r, h3ScAtLeast(r)),
      _ => pAny(r, h3ScOrLetters(r)),
    };

ElemProblem _t2Deep(Random r, int i) => switch (i % 4) {
      0 => _algQ(r),
      1 => pAny(r, h3ScEnds(r)),
      2 => _rangeQ(r),
      _ => pqQ(r.nextBool() ? h3ScMultiples(r) : h3ScAtLeast(r)),
    };

final ElemTree _h3Prob2 = manuscriptTree(
  id: '고3-확률-02',
  title: '확률의 덧셈정리와 여사건의 확률',
  codes: _codes2,
  summary: 'P(A ∪ B) = P(A) + P(B) − P(A ∩ B)이고, 두 사건이 서로 배반사건이면 P(A ∪ B) = P(A) + P(B)예요. '
      '「적어도 하나」 · 「~가 아닌」은 여사건으로 바꿔 P(Aᶜ) = 1 − P(A)로 구해요.',
  stages: [
    stage('고3-확률-02', 'check', _check, '개념 이해', 25, 'H3-PB-02-K', _t2Check),
    stage('고3-확률-02', 'compute', _c, '덧셈정리 · 배수 카드 · 적어도 하나 · 또는', 45, 'H3-PB-02-C', _t2Calc),
    stage('고3-확률-02', 'compute2', _c, '네 부분으로 계산 · 양 끝 · P(A ∩ B)의 범위', 60, 'H3-PB-02-D', _t2Deep),
  ],
);

// ───────────────────────── 고3-확률-03 조건부확률과 확률의 곱셈정리 ─────────────────────────

const List<_Fact> _f3 = [
  ('P(A) > 0일 때, P(B|A) = {P(A ∩ B)/P(A)}이다.', true, '사건 A가 일어났을 때 B가 일어날 확률은 A 안에서 A ∩ B가 차지하는 비율이에요.'),
  ('P(B) > 0일 때, P(B|A) = {P(A ∩ B)/P(B)}이다.', false, 'P(B|A)는 A가 일어난 것을 전제로 하니 분모는 P(A)예요. {P(A ∩ B)/P(B)}는 P(A|B)예요.'),
  ('P(A) > 0일 때, P(A ∩ B) = P(A)P(B|A)이다.', true, '조건부확률의 정의에서 양변에 P(A)를 곱한 것이 확률의 곱셈정리예요.'),
  ('P(A) > 0, P(B) > 0이면 P(B|A)와 P(A|B)는 항상 같다.', false, '분자는 같아도 분모가 P(A)와 P(B)로 달라요. P(A) = P(B)일 때만 같아요.'),
  ('P(A) > 0이면 P(A|A) = 1이다.', true, '{P(A ∩ A)/P(A)} = {P(A)/P(A)} = 1이에요.'),
  ('P(A) > 0일 때, P(Bᶜ|A) = 1 − P(B|A)이다.', true, 'A 안에서 B와 Bᶜ가 겹치지 않게 나누니 두 조건부확률의 합은 1이에요.'),
  ('0 < P(A) < 1일 때, P(B|Aᶜ) = 1 − P(B|A)이다.', false, '조건이 A와 Aᶜ로 서로 다르니 합이 1일 필요가 없어요. 1 − P(B|A)는 P(Bᶜ|A)예요.'),
  ('사건 A가 일어났을 때 사건 B가 일어날 확률을 A가 일어났을 때의 B의 조건부확률이라 하고 P(B|A)로 나타낸다.', true, '조건부확률의 뜻과 기호예요.'),
  ('P(A) > 0일 때, P(A ∩ B) = P(A) + P(B|A)이다.', false, '곱셈정리는 P(A ∩ B) = P(A)P(B|A), 더하기가 아니라 곱하기예요.'),
  ('0 < P(A) < 1일 때, P(B) = P(A)P(B|A) + P(Aᶜ)P(B|Aᶜ)이다.', true, 'B를 A ∩ B와 Aᶜ ∩ B로 나누고 각각 곱셈정리를 쓴 거예요.'),
  ('두 사건 A, B가 서로 배반사건이고 P(A) > 0, P(B) > 0이면 P(B|A) = P(B)이다.', false, 'A ∩ B = ∅이라 P(B|A) = 0이에요. P(B) > 0이니 같지 않아요.'),
  ('두 사건 A, B가 서로 배반사건이고 P(A) > 0이면 P(B|A) = 0이다.', true, 'P(A ∩ B) = 0이라 {0/P(A)} = 0이에요.'),
  ('A ⊂ B이고 P(A) > 0이면 P(B|A) = 1이다.', true, 'A ∩ B = A라서 {P(A)/P(A)} = 1이에요.'),
  ('조건부확률 P(B|A)는 표본공간을 B로 줄여서 생각한 확률이다.', false, '조건이 되는 사건 A로 표본공간을 줄여요.'),
  ('조건부확률 P(B|A)는 표본공간을 A로 줄여서 그 안에서 B가 차지하는 비율을 구한 것이다.', true, 'n(S)가 아니라 n(A)를 분모로 보는 확률이에요.'),
  ('주머니에서 공을 한 개씩 꺼낼 때, 꺼낸 공을 다시 넣지 않으면 두 번째에 흰 공을 꺼낼 확률은 첫 번째 결과와 관계없다.', false, '다시 넣지 않으면 남은 공의 구성이 바뀌어 두 번째 확률이 첫 번째 결과에 따라 달라져요.'),
  ('흰 공 3개와 검은 공 2개가 들어 있는 주머니에서 꺼낸 공을 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 두 번 모두 흰 공일 확률은 {3/10}이다.', true, '{3/5} × {2/4} = {3/10}이에요.'),
  ('흰 공 3개와 검은 공 2개가 들어 있는 주머니에서 꺼낸 공을 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 두 번 모두 흰 공일 확률은 {9/25}이다.', false, '다시 넣지 않으니 {3/5} × {2/4} = {3/10}이에요. {9/25}는 다시 넣을 때의 값이에요.'),
  ('P(A) > 0, P(B) > 0일 때, P(A|B) = {P(A)P(B|A)/P(B)}이다.', true, '분자 P(A)P(B|A)가 P(A ∩ B)라서 정의와 같아요.'),
  ('P(B) > 0일 때, P(A ∩ B) = P(B)P(B|A)이다.', false, 'P(A ∩ B) = P(B)P(A|B) = P(A)P(B|A)예요. P(B)와 P(B|A)를 곱하면 맞지 않아요.'),
];

/// 조건부확률 O/X.
ElemProblem _condOx(Random r) {
  final v = randVenn(r);
  final a = pOf(v, 'A'), c = pOf(v, 'A ∩ B'), ans = c / a;
  final alt = c / pOf(v, 'B');
  final wrong = alt != ans ? alt : c;
  return _probOx(r, '두 사건 A, B에 대하여 P(A) = ${a.text}, P(B) = ${pOf(v, 'B').text}, P(A ∩ B) = ${c.text}일 때, P(B|A)의 값은', ans, wrong,
      '분모는 조건이 되는 P(A)예요. P(B|A) = {P(A ∩ B)/P(A)} = ${c.text} ÷ ${a.text} = ${pyo(ans.text)}.');
}

/// 두 번 던진 주사위의 조건부확률.
PSc h3ScDiceCond(Random r) {
  while (true) {
    late String ca, cb;
    late bool Function(int, int) pa, pb2;
    switch (rnd(r, 0, 4)) {
      case 0:
        final s = rnd(r, 4, 10);
        ca = 'a + b = $s';
        pa = (a, b) => a + b == s;
      case 1:
        final s = rnd(r, 7, 10);
        ca = 'a + b ≥ $s';
        pa = (a, b) => a + b >= s;
      case 2:
        final s = rnd(r, 4, 7);
        ca = 'a + b ≤ $s';
        pa = (a, b) => a + b <= s;
      case 3:
        ca = 'a ≠ b';
        pa = (a, b) => a != b;
      default:
        ca = 'ab가 짝수';
        pa = (a, b) => (a * b).isEven;
    }
    switch (rnd(r, 0, 4)) {
      case 0:
        cb = 'a가 짝수';
        pb2 = (a, b) => a.isEven;
      case 1:
        cb = 'a < b';
        pb2 = (a, b) => a < b;
      case 2:
        final k = rnd(r, 1, 6);
        cb = 'b = $k';
        pb2 = (a, b) => b == k;
      case 3:
        final k = rnd(r, 1, 6);
        cb = 'a와 b 중 적어도 하나가 $k';
        pb2 = (a, b) => a == k || b == k;
      default:
        cb = 'a + b가 3의 배수';
        pb2 = (a, b) => (a + b) % 3 == 0;
    }
    var na = 0, nab = 0;
    for (var a = 1; a <= 6; a++) {
      for (var b = 1; b <= 6; b++) {
        if (pa(a, b)) {
          na++;
          if (pb2(a, b)) nab++;
        }
      }
    }
    if (na == 0 || nab == 0 || nab == na) continue;
    return (
      text: '한 개의 주사위를 두 번 던져 나온 눈의 수를 차례로 a, b라 하자. $ca일 때, $cb일 확률',
      p: Fr(nab, na),
      why: '$ca인 (a, b)는 $na가지이고, 그중 $cb인 것은 $nab가지라서 확률은 ${pyo(frStep(nab, na))}.',
    );
  }
}

/// 다시 넣지 않고 두 번 꺼내기.
PSc h3ScDraw2(Random r) {
  final a = rnd(r, 2, 6), b = rnd(r, 2, 6), n = a + b;
  const head = '꺼낸 공을 다시 넣지 않고 한 개씩 두 번 꺼낼 때,';
  final lead = '흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 $head';
  switch (rnd(r, 0, 3)) {
    case 0:
      final p = Fr(a * (a - 1), n * (n - 1));
      return (text: '$lead 두 번 모두 흰 공일 확률', p: p, why: '곱셈정리로 {$a/$n} × {${a - 1}/${n - 1}} = ${pyo(p.text)}.');
    case 1:
      final p = Fr(a * b, n * (n - 1));
      return (text: '$lead 첫 번째는 흰 공, 두 번째는 검은 공일 확률', p: p, why: '{$a/$n} × {$b/${n - 1}} = ${pyo(p.text)}.');
    case 2:
      final p = Fr(a, n);
      return (
        text: '$lead 두 번째에 꺼낸 공이 흰 공일 확률',
        p: p,
        why: '(흰, 흰) {$a/$n} × ${pwa('{${a - 1}/${n - 1}}')} (검, 흰) {$b/$n} × ${peul('{$a/${n - 1}}')} 더하면 {${a * (a - 1) + a * b}/${n * (n - 1)}} = ${pyo(p.text)}. 첫 번째와 같은 값이에요.',
      );
    default:
      final p = Fr(a - 1, n - 1);
      return (
        text: '$lead 두 번째에 꺼낸 공이 흰 공이었을 때, 첫 번째에 꺼낸 공도 흰 공일 확률',
        p: p,
        why: 'P(두 번째 흰) = ${pira(Fr(a, n).text)} P(둘 다 흰) = ${pyo(Fr(a * (a - 1), n * (n - 1)).text)}. 나누면 ${pyo(p.text)}.',
      );
  }
}

/// 제비뽑기.
PSc h3ScLots(Random r) {
  final n = rnd(r, 5, 12), k = rnd(r, 2, min(4, n - 2));
  final lead = '당첨 제비 $k개를 포함한 $n개의 제비가 있다. 지민이가 먼저 한 개를 뽑고, 뽑은 제비를 다시 넣지 않고 서준이가 한 개를 뽑을 때,';
  switch (rnd(r, 0, 2)) {
    case 0:
      final p = Fr(k, n);
      return (
        text: '$lead 서준이가 당첨 제비를 뽑을 확률',
        p: p,
        why: '지민이가 당첨일 때 {$k/$n} × {${k - 1}/${n - 1}}, 당첨이 아닐 때 {${n - k}/$n} × ${peul('{$k/${n - 1}}')} 더하면 ${pyo(p.text)}. 순서와 관계없이 같아요.',
      );
    case 1:
      final p = Fr(k * (k - 1), n * (n - 1));
      return (text: '$lead 두 사람 모두 당첨 제비를 뽑을 확률', p: p, why: '{$k/$n} × {${k - 1}/${n - 1}} = ${pyo(p.text)}.');
    default:
      final p = Fr(k - 1, n - 1);
      return (
        text: '$lead 서준이가 당첨 제비를 뽑았을 때, 지민이도 당첨 제비를 뽑았을 확률',
        p: p,
        why: 'P(서준 당첨) = ${pira(Fr(k, n).text)} P(둘 다 당첨) = ${pyo(Fr(k * (k - 1), n * (n - 1)).text)}. 나누면 ${pyo(p.text)}.',
      );
  }
}

/// 주사위로 고르는 두 주머니(전체 확률 · 거꾸로 구하는 확률).
PSc h3ScTwoBoxes(Random r) {
  final w1 = rnd(r, 1, 5), b1 = rnd(r, 1, 5), w2 = rnd(r, 1, 5), b2 = rnd(r, 1, 5);
  final evs = numEvents(6).where((e) => e.set.length >= 2 && e.set.length <= 4).toList();
  final e = pick(r, evs);
  final pa = Fr(e.set.length, 6), pbx = fi(1) - pa;
  final wa = Fr(w1, w1 + b1), wb = Fr(w2, w2 + b2);
  final pw = pa * wa + pbx * wb;
  final lead = '주머니 A에는 흰 공 $w1개와 검은 공 $b1개, 주머니 B에는 흰 공 $w2개와 검은 공 $b2개가 들어 있다. '
      '한 개의 주사위를 던져 ${evPred(e)}의 눈이 나오면 주머니 A에서, 그 이외의 눈이 나오면 주머니 B에서 임의로 한 개의 공을 꺼낼 때,';
  final whyW = 'P(흰 공) = ${pa.text} × ${wa.text} + ${pbx.text} × ${wb.text} = ${pw.text}';
  if (r.nextBool()) {
    return (text: '$lead 꺼낸 공이 흰 공일 확률', p: pw, why: '주머니 A, B로 나누어 더해요. ${pyo(whyW)}.');
  }
  final p = pa * wa / pw;
  return (
    text: '$lead 꺼낸 공이 흰 공이었을 때, 그 공이 주머니 A에서 꺼낸 공일 확률',
    p: p,
    why: '$whyW이고, 그중 주머니 A에서 흰 공을 꺼낼 확률은 ${pa.text} × ${wa.text} = ${pyo((pa * wa).text)}. 나누면 ${pyo(p.text)}.',
  );
}

/// 검사 양성률(거꾸로 구하는 확률).
PSc h3ScTest(Random r) {
  final p = pick(r, const [1, 2, 4, 5, 10, 20]), s = pick(r, const [80, 90, 95, 96, 98]), f = pick(r, const [2, 4, 5, 10]);
  final lead = '어느 집단에서 질병 X에 걸린 사람의 비율은 $p%이다. 어떤 검사에서 질병 X에 걸린 사람은 $s%의 확률로, '
      '걸리지 않은 사람은 $f%의 확률로 양성 판정을 받는다. 이 집단에서 임의로 뽑은 한 사람이';
  final pd = Fr(p, 100), ps = Fr(s, 100), pf = Fr(f, 100);
  final pos = pd * ps + (fi(1) - pd) * pf;
  switch (rnd(r, 0, 2)) {
    case 0:
      return (
        text: '$lead 양성 판정을 받을 확률',
        p: pos,
        why: '걸린 사람이 양성 ${pd.text} × ${ps.text}, 걸리지 않은 사람이 양성 ${(fi(1) - pd).text} × ${peul(pf.text)} 더하면 ${pyo(pos.text)}.',
      );
    case 1:
      final ans = pd * ps / pos;
      return (
        text: '$lead 양성 판정을 받았을 때, 이 사람이 질병 X에 걸린 사람일 확률',
        p: ans,
        why: 'P(양성) = ${pd.text} × ${ps.text} + ${(fi(1) - pd).text} × ${pf.text} = ${pira(pos.text)} '
            'P(걸림 ∩ 양성) = ${pyo((pd * ps).text)}. 나누면 ${pyo(ans.text)}. 양성이어도 실제로 걸렸을 확률은 생각보다 작을 수 있어요.',
      );
    default:
      final neg = fi(1) - pos;
      final ans = (fi(1) - pd) * (fi(1) - pf) / neg;
      return (
        text: '$lead 음성 판정을 받았을 때, 이 사람이 질병 X에 걸리지 않은 사람일 확률',
        p: ans,
        why: 'P(음성) = 1 − ${pira(pos.text)} ${pyo(neg.text)}. P(걸리지 않음 ∩ 음성) = ${(fi(1) - pd).text} × ${(fi(1) - pf).text} = ${pyo(((fi(1) - pd) * (fi(1) - pf)).text)}. 나누면 ${pyo(ans.text)}.',
      );
  }
}

/// 조사 결과(인원)로 구하는 조건부확률.
PSc h3ScSurvey(Random r) {
  final m = rnd(r, 10, 30), w = rnd(r, 10, 30);
  final a = rnd(r, 2, m - 2), b = rnd(r, 2, w - 2);
  final lead = '어느 동아리 학생 ${m + w}명 중 남학생은 $m명이다. 이 학생들에게 봉사 활동 참여 여부를 조사하였더니 남학생 중 $a명, 여학생 중 $b명이 참여하였다. '
      '이 동아리 학생 중에서 임의로 뽑은 한 명이';
  if (r.nextBool()) {
    return (
      text: '$lead 봉사 활동에 참여한 학생이었을 때, 이 학생이 여학생일 확률',
      p: Fr(b, a + b),
      why: '참여한 학생 ${a + b}명으로 표본공간을 줄이면 그중 여학생은 $b명이라 ${pyo(frStep(b, a + b))}.',
    );
  }
  return (
    text: '$lead 남학생이었을 때, 이 학생이 봉사 활동에 참여하지 않은 학생일 확률',
    p: Fr(m - a, m),
    why: '남학생 $m명 중 참여하지 않은 학생은 ${m - a}명이라 ${pyo(frStep(m - a, m))}.',
  );
}

/// 조건부확률 기호 계산.
ElemProblem _condAlgQ(Random r, {bool bayes = false}) {
  final q = bayes
      ? condAlgebra(r, pool: const ['A', 'B|A', 'B|Aᶜ', 'Bᶜ|A'], targets: const ['A|B', 'B', 'Aᶜ|B', 'A|Bᶜ'])
      : condAlgebra(r, pool: const ['A', 'B', 'A ∪ B', 'A ∩ B', 'Aᶜ ∩ Bᶜ', 'B|A', 'A|B'], targets: const ['B|A', 'A|B', 'Bᶜ|A', 'A ∩ B', 'A ∪ B']);
  return pValQ(r, '두 사건 A, B에 대하여 ${q.givens}일 때, ${q.target}의 값은?', q.ans,
      '${vennWhy(q.v)} P(B|A) = {P(A ∩ B)/P(A)}, P(A ∩ B) = P(A)P(B|A)로 이어서 ${q.target} = ${pyo(q.ans.text)}.');
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 || 3 => _fact(r, _f3),
      1 => _condOx(r),
      2 => pChoice(r, h3ScDiceCond(r)),
      _ => pChoice(r, h3ScDraw2(r)),
    };

ElemProblem _t3Calc(Random r, int i) => switch (i % 4) {
      0 => _condAlgQ(r),
      1 => pAny(r, h3ScDiceCond(r)),
      2 => pAny(r, h3ScDraw2(r)),
      _ => pAny(r, h3ScLots(r)),
    };

ElemProblem _t3Deep(Random r, int i) => switch (i % 5) {
      0 => pAny(r, h3ScTwoBoxes(r)),
      1 => pAny(r, h3ScTest(r)),
      2 => pAny(r, h3ScSurvey(r)),
      3 => _condAlgQ(r, bayes: true),
      _ => pqQ(h3ScTwoBoxes(r)),
    };

final ElemTree _h3Prob3 = manuscriptTree(
  id: '고3-확률-03',
  title: '조건부확률과 확률의 곱셈정리',
  codes: _codes3,
  summary: '사건 A가 일어났을 때 B가 일어날 확률은 표본공간을 A로 줄여서 구해요: P(B|A) = {P(A ∩ B)/P(A)}. '
      '거꾸로 쓰면 P(A ∩ B) = P(A)P(B|A)(곱셈정리)이고, 경우를 나누어 더하면 전체 확률, 그 비율로 「결과를 보고 원인」을 구해요.',
  stages: [
    stage('고3-확률-03', 'check', _check, '개념 이해', 25, 'H3-PB-03-K', _t3Check),
    stage('고3-확률-03', 'compute', _c, '조건부확률 기호 · 주사위 · 다시 넣지 않고 꺼내기 · 제비뽑기', 45, 'H3-PB-03-C', _t3Calc),
    stage('고3-확률-03', 'compute2', _c, '두 주머니 · 검사 양성률 · 조사 결과 · 거꾸로 구하는 확률', 60, 'H3-PB-03-D', _t3Deep),
  ],
);

// ───────────────────────── 고3-확률-04 사건의 독립과 종속 ─────────────────────────

const List<_Fact> _f4 = [
  ('두 사건 A, B가 서로 독립이면 P(A ∩ B) = P(A)P(B)이다.', true, '독립이면 P(B|A) = P(B)라서 곱셈정리가 P(A ∩ B) = P(A)P(B)가 돼요.'),
  ('P(A) > 0일 때, 두 사건 A, B가 서로 독립이면 P(B|A) = P(B)이다.', true, 'A가 일어나든 아니든 B의 확률이 변하지 않는다는 것이 독립의 뜻이에요.'),
  ('P(A) > 0, P(B) > 0인 두 사건 A, B가 서로 배반사건이면 서로 독립이다.', false, '배반이면 P(A ∩ B) = 0인데 P(A)P(B) > 0이라 같지 않아요. 서로 종속이에요.'),
  ('P(A) > 0, P(B) > 0인 두 사건 A, B가 서로 배반사건이면 서로 종속이다.', true, 'A가 일어나면 B는 절대 일어나지 않으니 P(B|A) = 0 ≠ P(B)예요.'),
  ('두 사건 A, B가 서로 독립이면 A ∩ B = ∅이다.', false, '독립은 확률이 서로 영향을 주지 않는다는 뜻이에요. 주사위에서 짝수와 3의 배수의 눈이 나오는 사건은 독립이지만 {6}을 함께 가져요.'),
  ('두 사건 A, B가 서로 독립이면 A와 Bᶜ도 서로 독립이다.', true, 'P(A ∩ Bᶜ) = P(A) − P(A)P(B) = P(A)P(Bᶜ)예요.'),
  ('두 사건 A, B가 서로 독립이면 Aᶜ와 Bᶜ도 서로 독립이다.', true, 'P(Aᶜ ∩ Bᶜ) = 1 − P(A ∪ B) = (1 − P(A))(1 − P(B)) = P(Aᶜ)P(Bᶜ)예요.'),
  ('두 사건 A, B가 서로 독립이면 P(A ∪ B) = P(A) + P(B)이다.', false, '덧셈정리에서 P(A ∩ B) = P(A)P(B)를 빼야 해요. 그대로 더하는 건 배반일 때예요.'),
  ('두 사건 A, B가 서로 독립이면 P(A ∪ B) = P(A) + P(B) − P(A)P(B)이다.', true, '덧셈정리의 P(A ∩ B)에 P(A)P(B)를 넣은 거예요.'),
  ('두 사건 A, B가 서로 종속이면 P(A ∩ B) = P(A)P(B)이다.', false, 'P(A ∩ B) = P(A)P(B)가 성립하면 독립이에요. 종속이면 이 등식이 성립하지 않아요.'),
  ('한 개의 동전을 두 번 던질 때, 첫 번째에 앞면이 나오는 사건과 두 번째에 앞면이 나오는 사건은 서로 독립이다.', true, '{1/4} = {1/2} × {1/2}, 첫 번째 결과가 두 번째에 영향을 주지 않아요.'),
  ('한 개의 주사위를 던질 때, 짝수의 눈이 나오는 사건과 2 이하의 눈이 나오는 사건은 서로 종속이다.', false, 'P(A ∩ B) = P({2}) = {1/6} = {1/2} × {1/3} = P(A)P(B)라서 서로 독립이에요.'),
  ('한 개의 주사위를 던질 때, 짝수의 눈이 나오는 사건과 3의 배수의 눈이 나오는 사건은 서로 독립이다.', true, 'P({6}) = {1/6} = {1/2} × {1/3}이에요.'),
  ('흰 공 2개와 검은 공 2개가 들어 있는 주머니에서 꺼낸 공을 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 첫 번째에 흰 공이 나오는 사건과 두 번째에 흰 공이 나오는 사건은 서로 독립이다.', false, 'P(둘 다 흰) = {2/4} × {1/3} = {1/6}이고 {1/2} × {1/2} = {1/4}과 달라 서로 종속이에요.'),
  ('흰 공 2개와 검은 공 2개가 들어 있는 주머니에서 꺼낸 공을 다시 넣고 한 개씩 두 번 꺼낼 때, 첫 번째에 흰 공이 나오는 사건과 두 번째에 흰 공이 나오는 사건은 서로 독립이다.', true, '다시 넣으면 두 번째 시행은 처음과 똑같아서 {1/2} × {1/2} = {1/4}예요.'),
  ('P(A) = {1/2}, P(B) = {1/3}인 두 사건 A, B가 서로 독립이면 P(A ∪ B) = {5/6}이다.', false, '{1/2} + {1/3} − {1/2} × {1/3} = {2/3}이에요.'),
  ('P(A) = {1/2}, P(B) = {1/3}인 두 사건 A, B가 서로 독립이면 P(A ∪ B) = {2/3}이다.', true, '{1/2} + {1/3} − {1/6} = {2/3}이에요.'),
  ('두 사건 A, B가 서로 독립인지는 P(A) + P(B) = 1인지로 판단한다.', false, '독립은 P(A ∩ B) = P(A)P(B)인지로 판단해요.'),
  ('0 < P(A) < 1일 때, P(B|A) = P(B|Aᶜ)이면 두 사건 A, B는 서로 독립이다.', true, '두 값이 같으면 전체 확률 P(B)도 그 값과 같아 P(B|A) = P(B)예요.'),
  ('P(A) > 0일 때, P(B|A) ≠ P(B)이면 두 사건 A, B는 서로 독립이다.', false, 'A가 일어났을 때 B의 확률이 달라지니 서로 종속이에요.'),
];

/// 한 수 고르기 시행에서 두 사건의 독립 O/X.
ElemProblem _indepOx(Random r) {
  final die = r.nextBool();
  final n = die ? 6 : pick(r, const [10, 12]);
  final evs = numEvents(n);
  final want = r.nextBool();
  while (true) {
    final a = pick(r, evs), b = pick(r, evs);
    if (a.name == b.name || a.set.length == b.set.length && a.set.containsAll(b.set)) continue;
    final k = a.set.intersection(b.set).length;
    final indep = n * k == a.set.length * b.set.length;
    if (indep != want) continue;
    final lead = die ? '한 개의 주사위를 던지는 시행에서 ${dieEv(a)}과 ${dieEv(b)}은' : '1부터 $n까지의 자연수가 하나씩 적힌 $n장의 카드 중에서 임의로 한 장을 꺼내는 시행에서 ${cardEv(a)}과 ${cardEv(b)}은';
    final pa = Fr(a.set.length, n), pbv = Fr(b.set.length, n), pab = Fr(k, n);
    final why = '앞의 사건을 A, 뒤의 사건을 B라 하면 P(A) = ${pa.text}, P(B) = ${pira(pbv.text)} P(A)P(B) = ${pyo((pa * pbv).text)}. '
        'P(A ∩ B) = ${pro(pab.text)} ${indep ? '같아서 서로 독립이에요.' : '달라서 서로 종속이에요.'}';
    return h1Ox('$lead 서로 독립이다.', want, why);
  }
}

/// 독립 사건의 확률 계산.
ElemProblem _indepAlgQ(Random r) {
  while (true) {
    final a = pickProb(r, const [2, 3, 4, 5, 6]), b = pickProb(r, const [2, 3, 4, 5, 6]);
    final v = [a * b, a * (fi(1) - b), (fi(1) - a) * b, (fi(1) - a) * (fi(1) - b)];
    final first = r.nextBool() ? 'A' : 'Aᶜ';
    const bExprs = ['B', 'Bᶜ', 'A ∩ B', 'A ∪ B', 'Aᶜ ∩ Bᶜ', 'A ∩ Bᶜ', 'Aᶜ ∩ B', 'Aᶜ ∪ Bᶜ'];
    final g = pick(r, bExprs);
    final t = pick(r, bExprs);
    if (g == t) continue;
    final ans = pOf(v, t);
    if (ans.n == 0 || ans.n == ans.d) continue;
    final givens = '${pP(first)} = ${pOf(v, first).text}, ${pP(g)} = ${pOf(v, g).text}';
    return pValQ(r, '두 사건 A, B가 서로 독립이고 $givens일 때, ${pP(t)}의 값은?', ans,
        '독립이면 P(A ∩ B) = P(A)P(B)이고 여사건끼리도 독립이에요. 주어진 값으로 P(A) = ${a.text}, P(B) = ${pyo(b.text)}. 그래서 ${pP(t)} = ${pyo(ans.text)}.',
        extra: [if (t == 'A ∪ B' && (a + b).n < (a + b).d) a + b]);
  }
}

/// 두 사람(세 사람)의 성공.
PSc h3ScShooters(Random r, {bool three = false}) {
  final names = three ? const ['지민', '서준', '하은'] : const ['지민', '서준'];
  final ps = [for (final _ in names) pickProb(r, const [2, 3, 4, 5])];
  final lead = '${names.length == 2 ? '지민이와 서준이' : '지민이, 서준이, 하은이'}가 자유투를 성공할 확률은 각각 ${ps.map((p) => p.text).join(', ')}이고, '
      '각자의 성공 여부는 서로 독립이다. ${names.length == 2 ? '두' : '세'} 사람이 한 번씩 자유투를 던질 때,';
  final qs = [for (final p in ps) fi(1) - p];
  Fr exactly(int k) {
    var s = fi(0);
    for (var mask = 0; mask < 1 << ps.length; mask++) {
      var cnt = 0;
      var pr0 = fi(1);
      for (var i = 0; i < ps.length; i++) {
        if (mask >> i & 1 == 1) {
          cnt++;
          pr0 = pr0 * ps[i];
        } else {
          pr0 = pr0 * qs[i];
        }
      }
      if (cnt == k) s = s + pr0;
    }
    return s;
  }

  final none = qs.fold(fi(1), (x, y) => x * y);
  switch (rnd(r, 0, 2)) {
    case 0:
      final p = fi(1) - none;
      return (
        text: '$lead 적어도 한 명이 성공할 확률',
        p: p,
        why: '여사건은 「모두 실패」이고 그 확률은 ${qs.map((q) => q.text).join(' × ')} = ${pira(none.text)} 1 − ${none.text} = ${pyo(p.text)}.',
      );
    case 1:
      final p = exactly(1);
      return (text: '$lead 한 명만 성공할 확률', p: p, why: '성공하는 한 사람을 정해 독립인 확률을 곱하고, 그 경우들을 더하면 ${pyo(p.text)}.');
    default:
      final p = exactly(2);
      return (
        text: three ? '$lead 정확히 두 명이 성공할 확률' : '$lead 두 사람 모두 성공할 확률',
        p: p,
        why: three ? '실패하는 한 사람을 정해 곱하고 더하면 ${pyo(p.text)}.' : '독립이니 ${ps[0].text} × ${ps[1].text} = ${pyo(p.text)}.',
      );
  }
}

/// 두 주머니에서 한 개씩(독립).
PSc h3ScTwoUrns(Random r) {
  final w1 = rnd(r, 1, 5), b1 = rnd(r, 1, 5), w2 = rnd(r, 1, 5), b2 = rnd(r, 1, 5);
  final lead = '주머니 A에는 흰 공 $w1개와 검은 공 $b1개, 주머니 B에는 흰 공 $w2개와 검은 공 $b2개가 들어 있다. 두 주머니에서 각각 임의로 한 개씩 공을 꺼낼 때,';
  final wa = Fr(w1, w1 + b1), wb = Fr(w2, w2 + b2);
  final same = wa * wb + (fi(1) - wa) * (fi(1) - wb);
  if (r.nextBool()) {
    return (
      text: '$lead 꺼낸 두 공의 색이 같을 확률',
      p: same,
      why: '두 주머니의 시행은 서로 독립이에요. (흰, 흰) ${wa.text} × ${wb.text}, (검, 검) ${(fi(1) - wa).text} × ${peul((fi(1) - wb).text)} 더하면 ${pyo(same.text)}.',
    );
  }
  final one = fi(1) - same;
  return (
    text: '$lead 꺼낸 두 공 중 흰 공이 한 개일 확률',
    p: one,
    why: '「색이 같음」의 여사건이에요. 1 − (${wa.text} × ${wb.text} + ${(fi(1) - wa).text} × ${(fi(1) - wb).text}) = ${pyo(one.text)}.',
  );
}

/// 주사위와 동전(독립 시행의 합사건).
PSc h3ScDieCoin(Random r) {
  final evs = numEvents(6);
  final e = pick(r, evs);
  final pe = Fr(e.set.length, 6), h = Fr(1, 2);
  final eName = '${evPred(e)}의 눈';
  if (r.nextBool()) {
    final p = pe + h - pe * h;
    return (
      text: '한 개의 주사위와 한 개의 동전을 동시에 던질 때, 주사위에서 ${pga(eName)} 나오거나 동전의 앞면이 나올 확률',
      p: p,
      why: '두 시행은 서로 독립이라 ${pe.text} + {1/2} − ${pe.text} × {1/2} = ${pyo(p.text)}.',
    );
  }
  final p = pe * h;
  return (
    text: '한 개의 주사위와 한 개의 동전을 동시에 던질 때, 주사위에서 ${pga(eName)} 나오고 동전의 뒷면이 나올 확률',
    p: p,
    why: '두 시행은 서로 독립이라 ${pe.text} × {1/2} = ${pyo(p.text)}.',
  );
}

/// P(A) = kP(B) 꼴 독립 계산.
ElemProblem _indepRelQ(Random r) {
  while (true) {
    final b = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(1, 4), Fr.c(2, 5), Fr.c(1, 5), Fr.c(1, 6), Fr.c(2, 7)]);
    final k = rnd(r, 2, 3);
    final a = Fr(k) * b;
    if (a.n >= a.d) continue;
    final ab = a * b;
    final t = pick(r, const ['A ∪ B', 'Aᶜ ∩ Bᶜ', 'A ∩ Bᶜ']);
    final v = [ab, a - ab, b - ab, fi(1) - a - b + ab];
    final ans = pOf(v, t);
    return pValQ(r, '두 사건 A, B가 서로 독립이고 P(A) = ${k}P(B), P(A ∩ B) = ${ab.text}일 때, ${pP(t)}의 값은?', ans,
        'P(B) = x라 하면 독립이라 P(A ∩ B) = ${k}x × x = ${k}x² = ${pira(ab.text)} x = ${pyo(b.text)}. P(A) = ${pira(a.text)} ${pP(t)} = ${pyo(ans.text)}.');
  }
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 || 3 => _fact(r, _f4),
      1 || 4 => _indepOx(r),
      _ => _indepAlgQ(r),
    };

ElemProblem _t4Calc(Random r, int i) => switch (i % 4) {
      0 => _indepAlgQ(r),
      1 => pAny(r, h3ScShooters(r)),
      2 => pAny(r, h3ScTwoUrns(r)),
      _ => pAny(r, h3ScDieCoin(r)),
    };

ElemProblem _t4Deep(Random r, int i) => switch (i % 4) {
      0 => pAny(r, h3ScShooters(r, three: true)),
      1 => _indepRelQ(r),
      2 => pqQ(h3ScTwoUrns(r)),
      _ => pqQ(h3ScShooters(r, three: true)),
    };

final ElemTree _h3Prob4 = manuscriptTree(
  id: '고3-확률-04',
  title: '사건의 독립과 종속',
  codes: _codes4,
  summary: '한 사건이 일어나는 것이 다른 사건의 확률에 영향을 주지 않으면 독립: P(B|A) = P(B), 곧 P(A ∩ B) = P(A)P(B)예요. '
      '배반(A ∩ B = ∅)과는 전혀 달라서, 확률이 0보다 큰 두 배반사건은 오히려 종속이에요. A, B가 독립이면 Aᶜ와 B, Aᶜ와 Bᶜ도 독립이에요.',
  stages: [
    stage('고3-확률-04', 'check', _check, '개념 이해', 25, 'H3-PB-04-K', _t4Check),
    stage('고3-확률-04', 'compute', _c, '독립인 사건의 계산 · 두 사람의 성공 · 두 주머니 · 주사위와 동전', 45, 'H3-PB-04-C', _t4Calc),
    stage('고3-확률-04', 'compute2', _c, '세 사람의 성공 · P(A) = kP(B) 꼴 · 같은 색', 60, 'H3-PB-04-D', _t4Deep),
  ],
);

// ───────────────────────── 고3-확률-05 독립시행의 확률 ─────────────────────────

const List<_Fact> _f5 = [
  ('한 번의 시행에서 사건 A가 일어날 확률이 p일 때, 이 시행을 n번 반복하는 독립시행에서 사건 A가 r번 일어날 확률은 ₙCᵣpʳ(1 − p)ⁿ⁻ʳ이다. (단, r = 0, 1, 2, …, n)', true, '일어나는 r번의 자리를 고르는 ₙCᵣ가지마다 확률이 pʳ(1 − p)ⁿ⁻ʳ이에요.'),
  ('한 번의 시행에서 사건 A가 일어날 확률이 p일 때, 이 시행을 n번 반복하는 독립시행에서 사건 A가 r번 일어날 확률은 pʳ(1 − p)ⁿ⁻ʳ이다. (단, r = 0, 1, 2, …, n)', false, 'pʳ(1 − p)ⁿ⁻ʳ은 일어나는 순서를 하나로 정했을 때의 확률이에요. 자리를 고르는 ₙCᵣ를 곱해야 해요.'),
  ('한 개의 동전을 반복하여 던지는 시행은 독립시행이다.', true, '매번 같은 조건에서 던지고 앞의 결과가 뒤에 영향을 주지 않아요.'),
  ('주머니에서 공을 꺼낸 후 다시 넣지 않고 반복하는 시행은 독립시행이다.', false, '꺼낼 때마다 주머니 속 공이 바뀌어 각 시행의 확률이 앞의 결과에 따라 달라져요.'),
  ('주머니에서 공을 꺼낸 후 다시 넣고 반복하는 시행은 독립시행이다.', true, '다시 넣으면 매번 처음과 같은 조건이에요.'),
  ('한 개의 주사위를 4번 던질 때 1의 눈이 2번 나올 확률은 ₄C₂({1/6})²({5/6})²이다.', true, 'n = 4, r = 2, p = {1/6}을 넣은 식이에요.'),
  ('한 개의 주사위를 4번 던질 때 1의 눈이 2번 나올 확률은 ({1/6})²({5/6})²이다.', false, '1의 눈이 나오는 두 번의 자리를 고르는 ₄C₂ = 6을 곱해야 해요.'),
  ('한 개의 동전을 5번 던질 때 앞면이 2번 나올 확률과 앞면이 3번 나올 확률은 같다.', true, '₅C₂ = ₅C₃ = 10이고 p = 1 − p = {1/2}이라 둘 다 {10/32}예요.'),
  ('한 개의 주사위를 6번 던지면 1의 눈이 반드시 한 번 나온다.', false, '1의 눈이 한 번도 나오지 않을 확률이 ({5/6})⁶ > 0이에요.'),
  ('한 번의 시행에서 사건 A가 일어날 확률이 p일 때, 이 시행을 n번 반복하는 독립시행에서 사건 A가 한 번도 일어나지 않을 확률은 (1 − p)ⁿ이다.', true, 'r = 0을 넣으면 ₙC₀p⁰(1 − p)ⁿ = (1 − p)ⁿ이에요.'),
  ('한 번의 시행에서 사건 A가 일어날 확률이 p일 때, 이 시행을 n번 반복하는 독립시행에서 사건 A가 적어도 한 번 일어날 확률은 1 − pⁿ이다.', false, '여사건은 「한 번도 일어나지 않음」이라 1 − (1 − p)ⁿ이에요.'),
  ('한 번의 시행에서 사건 A가 일어날 확률이 p일 때, 이 시행을 n번 반복하는 독립시행에서 사건 A가 적어도 한 번 일어날 확률은 1 − (1 − p)ⁿ이다.', true, '여사건 「한 번도 일어나지 않음」의 확률 (1 − p)ⁿ을 1에서 빼요.'),
  ('한 개의 동전을 4번 던질 때 앞면이 2번 나올 확률은 {1/2}이다.', false, '₄C₂({1/2})⁴ = {6/16} = {3/8}이에요.'),
  ('한 개의 동전을 4번 던질 때 앞면이 2번 나올 확률은 {3/8}이다.', true, '₄C₂({1/2})⁴ = {6/16} = {3/8}이에요.'),
  ('독립시행에서 ₙCᵣpʳ(1 − p)ⁿ⁻ʳ을 r = 0, 1, 2, …, n에 대하여 모두 더하면 1이다.', true, '이항정리로 (p + (1 − p))ⁿ = 1ⁿ = 1이에요. 일어나는 횟수의 모든 경우를 더했으니까요.'),
  ('독립시행에서 ₙCᵣpʳ(1 − p)ⁿ⁻ʳ을 r = 0, 1, 2, …, n에 대하여 모두 더하면 n이다.', false, '모든 경우의 확률을 더하면 1이에요. (p + (1 − p))ⁿ = 1이에요.'),
  ('수직선 위의 원점에 있는 점 P를 동전을 던져 앞면이 나오면 양의 방향으로 1만큼, 뒷면이 나오면 음의 방향으로 1만큼 움직일 때, 동전을 4번 던진 후 점 P가 원점에 있을 확률은 {3/8}이다.', true, '앞면 2번, 뒷면 2번이어야 해서 ₄C₂({1/2})⁴ = {3/8}이에요.'),
  ('수직선 위의 원점에 있는 점 P를 동전을 던져 앞면이 나오면 양의 방향으로 1만큼, 뒷면이 나오면 음의 방향으로 1만큼 움직일 때, 동전을 3번 던진 후 점 P가 원점에 있을 확률은 {3/8}이다.', false, '앞면 x번이면 좌표는 x − (3 − x) = 2x − 3이라 홀수예요. 원점에 있을 수 없어 확률은 0이에요.'),
];

/// 주사위 사건(확률 p) 고르기.
NumEv _dieEvent(Random r) => pick(r, numEvents(6).where((e) => e.set.length <= 4).toList());

/// 독립시행 식 O/X.
ElemProblem _binOx(Random r) {
  final e = _dieEvent(r);
  final p = Fr(e.set.length, 6);
  final n = rnd(r, 3, 6), k = rnd(r, 1, n - 1);
  final good = binText(n, k, p);
  // 지수를 바꾼 식은 p = {1/2} 또는 n = 2k 이면 값이 같아져 오답이 아니므로 뺀다.
  final half = p.n * 2 == p.d;
  final wrongs = [
    '${pwF(p, k)}${pwF(fi(1) - p, n - k)}',
    if (!half && n != 2 * k) '${cText(n, k)}${pwF(p, n - k)}${pwF(fi(1) - p, k)}',
    '${cText(n, k)}${pwF(p, k)}',
  ];
  final w = pick(r, wrongs);
  final truth = r.nextBool() || w == good;
  final shown = truth ? good : w;
  final why = '${evPred(e)}의 눈이 나올 확률은 ${pira(p.text)} $n번 중 $k번 나오는 확률은 ${pyo(good)}. 자리를 고르는 ${pwa(cText(n, k))} 나오지 않는 ${n - k}번의 확률까지 빠짐없이 곱해야 해요.';
  return h1Ox('한 개의 주사위를 $n번 던질 때, ${evPred(e)}의 눈이 $k번 나올 확률은 $shown이다.', truth, why);
}

/// 주사위 n번 · 사건 r번.
PSc h3ScDiceTimes(Random r) {
  final e = _dieEvent(r);
  final p = Fr(e.set.length, 6);
  final n = rnd(r, 3, 5), k = rnd(r, 0, n);
  final v = binP(n, k, p);
  return (
    text: '한 개의 주사위를 $n번 던질 때, ${evPred(e)}의 눈이 $k번 나올 확률',
    p: v,
    why: '한 번 던질 때 ${evPred(e)}의 눈이 나올 확률은 ${pira(p.text)} ${binText(n, k, p)} = ${pyo(v.text)}.',
  );
}

/// 동전 n번 · k번 이상.
PSc h3ScCoinAtLeast(Random r) {
  final n = rnd(r, 3, 6), k = rnd(r, 1, n - 1);
  var good = 0;
  for (var j = k; j <= n; j++) {
    good += comb(n, j);
  }
  final all = 1 << n;
  return (
    text: '한 개의 동전을 $n번 던질 때, 앞면이 $k번 이상 나올 확률',
    p: Fr(good, all),
    why: '앞면이 ${k == n - 1 ? '$k번, $n번' : '$k번, …, $n번'} 나오는 경우를 더해요. (${[for (var j = k; j <= n; j++) cText(n, j)].join(' + ')}) × ({1/2})${sup(n)} = ${pyo(frStep(good, all))}.',
  );
}

/// 성공률 p인 선수.
PSc h3ScPlayer(Random r) {
  final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4), Fr.c(3, 4), Fr.c(2, 5), Fr.c(3, 5), Fr.c(4, 5)]);
  final n = rnd(r, 3, 5);
  if (r.nextBool()) {
    final k = rnd(r, 1, n - 1);
    final v = binP(n, k, p);
    return (
      text: '자유투 성공률이 ${pira(p.text)} 하는 어느 선수가 자유투를 $n번 던질 때, $k번 성공할 확률',
      p: v,
      why: '매번 성공 확률이 ${pga(p.text)} 같은 독립시행이라 ${binText(n, k, p)} = ${pyo(v.text)}.',
    );
  }
  final v = fi(1) - frPowP(fi(1) - p, n);
  return (
    text: '자유투 성공률이 ${pira(p.text)} 하는 어느 선수가 자유투를 $n번 던질 때, 적어도 한 번 성공할 확률',
    p: v,
    why: '여사건 「$n번 모두 실패」의 확률은 ${pwF(fi(1) - p, n)}이라 1 − ${pwF(fi(1) - p, n)} = ${pyo(v.text)}.',
  );
}

/// 먼저 k번 이기면 우승.
PSc h3ScSeries(Random r) {
  final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(2, 5), Fr.c(3, 5), Fr.c(3, 4)]);
  final q = fi(1) - p;
  final k = rnd(r, 2, 3);
  final lead = '두 팀 A, B가 경기를 할 때 각 경기의 결과는 서로 독립이고, 각 경기에서 A 팀이 이길 확률은 ${pgo(p.text)} 비기는 경우는 없다. 먼저 $k번 이기는 팀이 우승할 때,';
  if (r.nextBool()) {
    var v = fi(0);
    final parts = <String>[];
    for (var j = 0; j < k; j++) {
      v = v + Fr(comb(k - 1 + j, j)) * frPowP(p, k) * frPowP(q, j);
      parts.add(j == 0 ? pwF(p, k) : '${cText(k - 1 + j, j)}${pwF(p, k - 1)}${pwF(q, j)} × ${p.text}');
    }
    return (
      text: '$lead A 팀이 우승할 확률',
      p: v,
      why: 'A 팀이 우승하는 경기가 마지막 경기예요. 그 전까지 A 팀이 ${k - 1}번, B 팀이 j번(j = 0, …, ${k - 1}) 이기는 경우를 더하면 ${parts.join(' + ')} = ${pyo(v.text)}.',
    );
  }
  final m = rnd(r, k + 1, 2 * k - 1);
  final v = Fr(comb(m - 1, k - 1)) * frPowP(p, k) * frPowP(q, m - k);
  return (
    text: '$lead $m번째 경기에서 A 팀이 우승할 확률',
    p: v,
    why: '${m - 1}번째 경기까지 A 팀이 ${k - 1}번 이기고 $m번째 경기에서 이겨야 해요. ${cText(m - 1, k - 1)}${pwF(p, k - 1)}${pwF(q, m - k)} × ${p.text} = ${pyo(v.text)}.',
  );
}

/// 수직선 위 점의 이동.
PSc h3ScLine(Random r) {
  while (true) {
    final e = _dieEvent(r);
    final p = Fr(e.set.length, 6);
    final a = rnd(r, 1, 3), b = rnd(r, 1, 2), n = rnd(r, 3, 6), k = rnd(r, 0, n);
    final c = a * k - b * (n - k);
    // 같은 좌표가 되는 다른 k가 없어야 한다(a + b > 0이라 항상 하나).
    final v = binP(n, k, p);
    if (v.n == 0) continue;
    return (
      text: '수직선 위의 원점에 점 P가 있다. 한 개의 주사위를 던져 ${evPred(e)}의 눈이 나오면 점 P를 양의 방향으로 $a만큼, '
          '그 이외의 눈이 나오면 음의 방향으로 $b만큼 움직인다. 주사위를 $n번 던진 후 점 P의 좌표가 ${numText(c)}일 확률',
      p: v,
      why: '${evPred(e)}의 눈이 x번 나오면 좌표는 ${a == 1 ? '' : a}x − ${b == 1 ? '' : b}($n − x)예요. 이 값이 ${numText(c)}이려면 x = ${pira('$k')} '
          '${binText(n, k, p)} = ${pyo(v.text)}.',
    );
  }
}

/// 좌표평면 위 점의 이동.
PSc h3ScGrid(Random r) {
  final n = rnd(r, 3, 6);
  final e = _dieEvent(r);
  final p = Fr(e.set.length, 6);
  final lead = '좌표평면 위의 원점에 점 P가 있다. 한 개의 주사위를 던져 ${evPred(e)}의 눈이 나오면 점 P를 x축의 양의 방향으로 1만큼, '
      '그 이외의 눈이 나오면 y축의 양의 방향으로 1만큼 움직인다. 주사위를 $n번 던진 후';
  if (r.nextBool() || n.isOdd) {
    final k = rnd(r, 0, n);
    final v = binP(n, k, p);
    return (
      text: '$lead 점 P의 좌표가 ($k, ${n - k})일 확률',
      p: v,
      why: 'x축 방향으로 $k번, y축 방향으로 ${n - k}번 움직여야 해서 ${binText(n, k, p)} = ${pyo(v.text)}.',
    );
  }
  final k = n ~/ 2;
  final v = binP(n, k, p);
  return (
    text: '$lead 점 P가 직선 y = x 위에 있을 확률',
    p: v,
    why: '좌표가 (x, $n − x)이고 x = $n − x에서 x = ${pyo('$k')}. ${binText(n, k, p)} = ${pyo(v.text)}.',
  );
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 || 3 => _fact(r, _f5),
      1 || 4 => _binOx(r),
      _ => pChoice(r, h3ScCoin(r)),
    };

ElemProblem _t5Calc(Random r, int i) => switch (i % 4) {
      0 => pAny(r, h3ScDiceTimes(r)),
      1 => pAny(r, h3ScCoinAtLeast(r)),
      2 => pAny(r, h3ScPlayer(r)),
      _ => pAny(r, h3ScAtLeast(r)),
    };

ElemProblem _t5Deep(Random r, int i) => switch (i % 4) {
      0 => pAny(r, h3ScSeries(r)),
      1 => pAny(r, h3ScLine(r)),
      2 => pAny(r, h3ScGrid(r)),
      _ => pqQ(r.nextBool() ? h3ScLine(r) : h3ScSeries(r)),
    };

final ElemTree _h3Prob5 = manuscriptTree(
  id: '고3-확률-05',
  title: '독립시행의 확률',
  codes: _codes5,
  summary: '같은 시행을 앞의 결과에 영향을 받지 않게 반복하는 것이 독립시행이에요. 한 번에 일어날 확률이 p인 사건이 n번 중 r번 일어날 확률은 '
      'ₙCᵣpʳ(1 − p)ⁿ⁻ʳ, 자리를 고르는 ₙCᵣ를 빠뜨리지 않는 것이 핵심이에요.',
  stages: [
    stage('고3-확률-05', 'check', _check, '개념 이해', 25, 'H3-PB-05-K', _t5Check),
    stage('고3-확률-05', 'compute', _c, '주사위 n번 · 동전 k번 이상 · 성공률 · 적어도 한 번', 45, 'H3-PB-05-C', _t5Calc),
    stage('고3-확률-05', 'compute2', _c, '먼저 k번 이기기 · 수직선 이동 · 좌표평면 이동', 60, 'H3-PB-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

/// 주머니에서 꺼내 확인하고 다시 넣는 시행의 반복(두 단계: 한 번의 확률 → 독립시행).
PSc h3ScRepeatUrn(Random r) {
  final a = rnd(r, 2, 5), b = rnd(r, 2, 5), n = rnd(r, 3, 4), k = rnd(r, 1, n - 1);
  if (r.nextBool()) {
    final p = Fr(a, a + b);
    final v = binP(n, k, p);
    return (
      text: '흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 임의로 한 개의 공을 꺼내 색을 확인한 후 다시 넣는 시행을 $n번 반복할 때, 흰 공이 $k번 나올 확률',
      p: v,
      why: '먼저 한 번 꺼낼 때 흰 공일 확률은 ${pyo(p.text)}. 다시 넣으니 독립시행이라 ${binText(n, k, p)} = ${pyo(v.text)}.',
    );
  }
  final p = Fr(comb(a, 2), comb(a + b, 2));
  final v = binP(n, k, p);
  return (
    text: '흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 임의로 2개의 공을 동시에 꺼내 색을 확인한 후 다시 넣는 시행을 $n번 반복할 때, 2개 모두 흰 공인 경우가 $k번 나올 확률',
    p: v,
    why: '먼저 한 번의 시행에서 2개 모두 흰 공일 확률은 {${cText(a, 2)}/${cText(a + b, 2)}} = ${pyo(p.text)}. 그다음 독립시행이라 ${binText(n, k, p)} = ${pyo(v.text)}.',
  );
}

/// 적어도 한 번 나올 확률이 기준보다 크게 되는 최소 횟수.
ElemProblem _minTimesQ(Random r) {
  final e = pick(r, numEvents(6).where((x) => x.set.length <= 2).toList());
  final p = Fr(e.set.length, 6);
  final th = pick(r, const [Fr.c(1, 2), Fr.c(2, 3), Fr.c(3, 4), Fr.c(4, 5), Fr.c(9, 10)]);
  var n = 1;
  var none = fi(1) - p;
  // 1 − (1 − p)ⁿ > th ⇔ (1 − p)ⁿ < 1 − th
  final lim = fi(1) - th;
  while (!(none.n * lim.d < lim.n * none.d)) {
    n++;
    none = none * (fi(1) - p);
  }
  return numQ('한 개의 주사위를 n번 던질 때, ${evPred(e)}의 눈이 적어도 한 번 나올 확률이 ${th.text}보다 크게 되도록 하는 자연수 n의 최솟값은?', n,
      '1 − ${pwF(fi(1) - p, 1)}ⁿ > ${pira(th.text)} ${pwF(fi(1) - p, 1)}ⁿ < ${pyo(lim.text)}. n = ${n - 1}이면 ${pwF(fi(1) - p, n - 1)} ≥ ${pira(lim.text)} 아직 아니고, n = $n에서 처음으로 성립해요. 답은 ${pyo('$n')}.');
}

final ElemTree _h3ProbApplied = appliedTree(
  id: '고3-확률-응용',
  title: '확률 응용',
  codes: _codesAll,
  summary: '수학적 확률 · 덧셈정리 · 여사건 · 조건부확률 · 독립 · 독립시행을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '「적어도」는 여사건, 「~일 때」는 표본공간 줄이기, 「반복」은 독립시행으로 바꿔 생각해요.',
  remember: 'P(A) = {n(A)/n(S)} · P(A ∪ B) = P(A) + P(B) − P(A ∩ B) · P(Aᶜ) = 1 − P(A) · P(B|A) = {P(A ∩ B)/P(A)} · '
      'P(A ∩ B) = P(A)P(B|A) · 독립: P(A ∩ B) = P(A)P(B) · ₙCᵣpʳ(1 − p)ⁿ⁻ʳ',
  core: '확률 문제는 「무엇이 표본공간인가」부터 정해요. 「적어도 하나」는 여사건으로, 「A일 때 B」는 A로 표본공간을 줄여서, '
      '같은 시행의 반복은 ₙCᵣpʳ(1 − p)ⁿ⁻ʳ로 구하고, 배반(동시에 안 일어남)과 독립(영향 없음)을 섞지 않아요',
  typePrefix: 'H3-PBX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 3, 7);
        return numQ('한 개의 동전을 □번 던질 때, 모두 앞면이 나올 확률이 {1/${1 << n}}이다. □ 안에 알맞은 자연수는?', n,
            '({1/2})${sup(n)} = {1/${1 << n}}이라 □ = ${pyo('$n')}.');
      case 1:
        final w = rnd(r, 2, 8), b = rnd(r, 2, 6);
        final p = Fr(comb(b, 2), comb(w + b, 2));
        return numQ('흰 공 □개와 검은 공 $b개가 들어 있는 주머니에서 임의로 2개의 공을 동시에 꺼낼 때, 2개 모두 검은 공일 확률이 ${p.text}이다. □ 안에 알맞은 자연수는?', w,
            '{${cText(b, 2)}/${cText(w + b, 2)}} = ${pira(p.text)} 전체 공의 수를 m이라 하면 ₘC₂ = ${comb(w + b, 2)}, m = ${pyo('${w + b}')}. 흰 공은 ${w + b} − $b = ${pyo('$w')}.');
      default:
        final n = rnd(r, 3, 8);
        final p = Fr(n, 1 << n);
        return numQ('한 개의 동전을 □번 던질 때, 앞면이 한 번만 나올 확률이 ${p.text}이다. □ 안에 알맞은 자연수는?', n,
            'n번 던질 때 앞면이 한 번만 나올 확률은 ₙC₁({1/2})ⁿ = {n/2ⁿ}이에요. n = $n일 때 {$n/${1 << n}} = ${pira(p.text)} □ = ${pyo('$n')}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        return _minTimesQ(r);
      case 1:
        final w = rnd(r, 2, 6), n = rnd(r, 1, 6);
        final p = Fr(w * (w - 1), (w + n) * (w + n - 1));
        return numQ('흰 공 $w개와 검은 공 n개가 들어 있는 주머니에서 꺼낸 공을 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 두 번 모두 흰 공일 확률이 ${p.text}이다. 자연수 n의 값은?', n,
            '{$w/$w + n} × {${w - 1}/$w + n − 1}에서 n을 1부터 넣어 보면 n = $n일 때 {${w * (w - 1)}/${(w + n) * (w + n - 1)}} = ${pyo(p.text)}. 답은 ${pyo('$n')}.');
      default:
        while (true) {
          final a = pickProb(r, const [2, 3, 4, 5]), b = pickProb(r, const [2, 3, 4, 5]);
          final u = a + b - a * b;
          if (u.n >= u.d) continue;
          return pValQ(r, '두 사건 A, B가 서로 독립이고 P(A) = ${a.text}, P(A ∪ B) = ${u.text}일 때, P(B)의 값은?', b,
              'P(B) = x라 하면 ${a.text} + x − ${a.text}x = ${pira(u.text)} ${(fi(1) - a).text}x = ${pyo((u - a).text)}. x = ${pyo(b.text)}.');
        }
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        return pAny(r, h3ScTwoBoxes(r));
      case 1:
        return _indepRelQ(r);
      default:
        return pAny(r, h3ScTest(r));
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        return pAny(r, h3ScRepeatUrn(r));
      case 1:
        return pAny(r, h3ScSeries(r));
      default:
        return pAny(r, h3ScLine(r));
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final a = pickProb(r, const [3, 4, 5, 6, 7, 8]);
        return pValQ(r, '사건 A에 대하여 P(A) = ${a.text}일 때, P(Aᶜ)의 값은?', fi(1) - a, '1 − ${a.text} = ${pyo((fi(1) - a).text)}.');
      case 1:
        final a = pickProb(r, const [2, 3, 4, 5]), b = pickProb(r, const [2, 3, 4, 5]);
        return pValQ(r, '두 사건 A, B가 서로 독립이고 P(A) = ${a.text}, P(B) = ${b.text}일 때, P(A ∩ B)의 값은?', a * b,
            '${a.text} × ${b.text} = ${pyo((a * b).text)}.');
      default:
        final s = rnd(r, 2, 12);
        final k = 6 - (s - 7).abs();
        return pValQ(r, '서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 $s일 확률은?', Fr(k, 36), '$k가지라서 ${pyo(frStep(k, 36))}.');
    }
  },
);

/// 고3 「확률과 통계」 2단원 「확률」.
final ElemUnit unitH3Prob = ElemUnit(
  id: 'h3-prob',
  grade: 12,
  term: 1,
  title: '확률',
  achievementCodes: _codesAll,
  trees: [_h3Prob1, _h3Prob2, _h3Prob3, _h3Prob4, _h3Prob5],
  applied: _h3ProbApplied,
);
