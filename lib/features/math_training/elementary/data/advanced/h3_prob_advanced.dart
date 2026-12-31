/// 고3 「확률과 통계」 2단원 「확률」 심화 사다리 Lv 2~5.
///
/// - Lv 2 응용: 덧셈정리 · 여사건 ㄱ·ㄴ·ㄷ, 조사 결과 · 검사 양성률의 조건부확률, 「풀이 1 vs 풀이 2」 적어도 한 개(여사건 vs 나누어 더하기).
/// - Lv 3 심화 Lv1: 독립과 배반 ㄱ·ㄴ·ㄷ, 두 주머니 · 공 옮기기의 거꾸로 구하는 확률, 「풀이 1 vs 풀이 2」 다시 넣지 않을 때 두 번째의 확률.
/// - Lv 4 심화 Lv2: 독립시행 ㄱ·ㄴ·ㄷ, 먼저 k번 이기기 · 수직선 이동, 「풀이 1 vs 풀이 2」 독립시행의 ₙCᵣ.
/// - Lv 5 최상위(수능 28 · 29 · 30번 수준): 조건부확률 + 분할(주사위 → 동전, 공 옮기기), 독립 · 배반 판별 ㄱ·ㄴ·ㄷ,
///   독립시행 + 좌표평면 · 수직선 이동, 「풀이 1 vs 풀이 2」 검사 양성률(거꾸로 구하는 확률).
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 옳고 다른 풀이가 틀렸는지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_prob_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_prob.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_prob_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
];

ElemProblem _withTrigger(ElemProblem p, String trigger) =>
    ElemProblem(prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger');

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger) => _item(_withTrigger(hapQ(lead, stmts), trigger));

/// 확률 장면 문항(5지선다 또는 p + q)에 발상 트리거를 붙인다.
ElemAdvancedItem _sc(Random r, PSc sc, String trigger, {bool pq = false}) =>
    _item(_withTrigger(pq && !sc.p.isInt ? pqQ(sc) : pAny(r, sc), trigger));

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger'));
}

HapStmt _hs(String text, bool truth, String why) => (text: text, truth: truth, why: why);

/// 확률값 문장의 거짓 값(0과 1 사이, 참값과 다름).
Fr _off(Random r, Fr v) {
  final ws = probWrong(v, const []);
  return ws[rnd(r, 0, min(3, ws.length - 1))];
}

/// 확률값 문장: 「P(…) = X이다.」 참이면 그 값, 거짓이면 다른 값.
HapStmt _valStmt(Random r, String lhs, Fr v, bool truth, String why) =>
    _hs('$lhs = ${(truth ? v : _off(r, v)).text}이다.', truth, '$lhs = ${pyo(v.text)}. $why'.trim());

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
    final exIdx = kinds.indexOf(3);
    final v = randVenn(r, exclusive: exIdx >= 0 && want[exIdx]);
    final a = pOf(v, 'A'), b = pOf(v, 'B'), u = pOf(v, 'A ∪ B');
    HapStmt make(int kind, bool truth) => switch (kind) {
          0 => _valStmt(r, 'P(A ∩ B)', pOf(v, 'A ∩ B'), truth, 'P(A) + P(B) − P(A ∪ B)로 구해요.'),
          1 => _valStmt(r, 'P(Aᶜ ∩ Bᶜ)', pOf(v, 'Aᶜ ∩ Bᶜ'), truth, '(A ∪ B)ᶜ의 확률이라 1 − P(A ∪ B)예요.'),
          2 => _valStmt(r, 'P(A ∩ Bᶜ)', pOf(v, 'A ∩ Bᶜ'), truth, 'P(A ∪ B) − P(B)로 구해요.'),
          3 => _hs('두 사건 A와 B는 서로 배반사건이다.', truth,
              truth ? 'P(A) + P(B) = P(A ∪ B)라 P(A ∩ B) = 0이에요.' : 'P(A ∩ B) = ${pga(pOf(v, 'A ∩ B').text)} 0이 아니에요.'),
          _ => _valStmt(r, 'P(Aᶜ ∪ Bᶜ)', pOf(v, 'Aᶜ ∪ Bᶜ'), truth, '(A ∩ B)ᶜ의 확률이라 1 − P(A ∩ B)예요.'),
        };
    final stmts = [for (var i = 0; i < 3; i++) make(kinds[i], want[i])];
    if (stmts.map((s) => s.text).toSet().length < 3) continue;
    return _hap('모든 근원사건의 발생확률이 같은 유한표본공간의 두 사건 A, B에 대하여 P(A) = ${a.text}, P(B) = ${b.text}, P(A ∪ B) = ${u.text}일 때,', stmts,
        '세 값이 주어지면 덧셈정리로 P(A ∩ B)부터 구하고, 벤 다이어그램의 네 부분을 모두 채운 뒤 하나씩 확인해요.');
  }
}

ElemAdvancedItem _lv2Cond(Random r) => r.nextBool()
    ? _sc(r, h3ScSurvey(r), '「~였을 때」가 보이면 그 조건에 맞는 사람 수로 표본공간을 줄여요. 전체 인원으로 나누지 않아요.')
    : _sc(r, h3ScTest(r), '검사 문제는 「걸림 · 걸리지 않음」으로 나누어 양성의 전체 확률을 먼저 구하고, 그중 원하는 부분의 비율을 구해요.');

ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final a = rnd(r, 2, 5), b = rnd(r, 2, 5), k = rnd(r, 2, min(3, min(a, b)));
    final n = a + b;
    final all = comb(n, k);
    final good = fi(1) - Fr(comb(b, k), all);
    var sumGood = 0;
    for (var j = 1; j <= k; j++) {
      sumGood += comb(a, j) * comb(b, k - j);
    }
    final bad1 = fi(1) - Fr(comb(a, k), all);
    final bad2 = Fr(a * comb(n - 1, k - 1), all);
    if (bad1 == good || bad2 == good) continue;
    final g1 = '풀이 1: 여사건은 「$k개 모두 검은 공」이므로 1 − {${cText(b, k)}/${cText(n, k)}} = ${good.text}이다.';
    final g2 = '풀이 2: 흰 공이 ${[for (var j = 1; j <= k; j++) '$j개'].join(', ')}인 경우를 나누어 더하므로 {${[for (var j = 1; j <= k; j++) '${cText(a, j)} × ${cText(b, k - j)}'].join(' + ')}/${cText(n, k)}} = ${good.text}이다.';
    final b1 = '풀이 1: 여사건은 「$k개 모두 흰 공」이므로 1 − {${cText(a, k)}/${cText(n, k)}} = ${bad1.text}이다.';
    final b2 = '풀이 2: 흰 공 1개를 먼저 고르고 나머지 ${k - 1}개를 아무거나 고르므로 {$a × ${cText(n - 1, k - 1)}/${cText(n, k)}} = ${bad2.text}이다.';
    final variant = rnd(r, 0, 3);
    final ans = '답은 ${pyo(good.text)}';
    return _compare('흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 임의로 $k개의 공을 동시에 꺼낼 때, 꺼낸 공 중 흰 공이 적어도 한 개일 확률을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 옳아요. 여사건으로 빼도, 흰 공의 개수로 나누어 $sumGood가지를 세어도 같아요. $ans.',
      '풀이 1은 옳아요. 풀이 2는 흰 공이 2개 이상인 경우를 여러 번 세었어요. $ans.',
      '풀이 1은 「적어도 한 개가 흰 공」의 여사건을 「모두 흰 공」으로 잘못 잡았어요. 여사건은 「흰 공이 하나도 없음」이에요. 풀이 2가 옳고 $ans.',
      '풀이 1은 여사건을 잘못 잡았고, 풀이 2는 같은 뽑기를 여러 번 세었어요. $ans.',
    ], '「적어도 하나」는 「하나도 없음」의 여사건이에요. 「먼저 하나 고르고 나머지 아무거나」는 겹쳐 세는 대표적인 실수예요.');
  }
}

ElemAdvancedItem h3ProbLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Cond(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  while (true) {
    final want = _target(r);
    final type = rnd(r, 0, 2); // 0 독립, 1 배반, 2 둘 다 아님
    late Venn4 v;
    if (type == 0) {
      final a = pickProb(r, const [2, 3, 4, 5]), b = pickProb(r, const [2, 3, 4, 5]);
      v = [a * b, a * (fi(1) - b), (fi(1) - a) * b, (fi(1) - a) * (fi(1) - b)];
    } else {
      v = randVenn(r, exclusive: type == 1);
      if (type == 2 && pOf(v, 'A ∩ B') == pOf(v, 'A') * pOf(v, 'B')) continue;
    }
    final a = pOf(v, 'A'), b = pOf(v, 'B'), u = pOf(v, 'A ∪ B'), ab = pOf(v, 'A ∩ B');
    final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
    final stmts = <HapStmt>[];
    var ok = true;
    for (var i = 0; i < 3; i++) {
      final t = want[i];
      switch (kinds[i]) {
        case 0:
          if ((type == 0) != t) ok = false;
          stmts.add(_hs('두 사건 A와 B는 서로 독립이다.', type == 0,
              'P(A ∩ B) = ${pgo(ab.text)} P(A)P(B) = ${pro((a * b).text)} ${type == 0 ? '서로 같아서 독립이에요.' : '서로 달라서 독립이 아니에요.'}'));
        case 1:
          if ((type == 1) != t) ok = false;
          stmts.add(_hs('두 사건 A와 B는 서로 배반사건이다.', type == 1, type == 1 ? 'P(A ∩ B) = 0이라 배반사건이에요.' : 'P(A ∩ B) = ${pro(ab.text)} 0이 아니라 배반사건이 아니에요.'));
        case 2:
          if ((type == 0) != t) ok = false;
          stmts.add(_hs('두 사건 Aᶜ와 B는 서로 독립이다.', type == 0,
              type == 0 ? 'A와 B가 독립이면 Aᶜ와 B도 독립이에요.' : 'A와 B가 독립이 아니면 Aᶜ와 B도 독립이 아니에요. P(Aᶜ ∩ B) = ${pga(pOf(v, 'Aᶜ ∩ B').text)} P(Aᶜ)P(B) = ${pwa((pOf(v, 'Aᶜ') * b).text)} 달라요.'));
        case 3:
          stmts.add(_valStmt(r, 'P(B|A)', ab / a, t, '{P(A ∩ B)/P(A)}로 구해요.'));
        default:
          stmts.add(_valStmt(r, 'P(A|B)', ab / b, t, '{P(A ∩ B)/P(B)}로 구해요.'));
      }
    }
    if (!ok || stmts.map((s) => s.text).toSet().length < 3) continue;
    return _hap('모든 근원사건의 발생확률이 같은 유한표본공간의 두 사건 A, B에 대하여 P(A) = ${a.text}, P(B) = ${b.text}, P(A ∪ B) = ${u.text}일 때,', stmts,
        '배반은 P(A ∩ B) = 0, 독립은 P(A ∩ B) = P(A)P(B)예요. 덧셈정리로 P(A ∩ B)를 먼저 구하면 두 판정이 한 번에 끝나요.');
  }
}

/// 공 옮기기(거꾸로 구하는 확률).
PSc h3ScTransfer(Random r) {
  final w1 = rnd(r, 2, 4), b1 = rnd(r, 1, 3), w2 = rnd(r, 1, 4), b2 = rnd(r, 1, 4);
  final n1 = w1 + b1, n2 = w2 + b2;
  final all = comb(n1, 2);
  // 옮긴 흰 공의 수 j = 0, 1, 2.
  final pj = [for (var j = 0; j <= 2; j++) Fr(comb(w1, j) * comb(b1, 2 - j), all)];
  final wj = [for (var j = 0; j <= 2; j++) Fr(w2 + j, n2 + 2)];
  var pw = fi(0);
  for (var j = 0; j <= 2; j++) {
    pw = pw + pj[j] * wj[j];
  }
  final target = pj[2] * wj[2];
  final p = target / pw;
  return (
    text: '주머니 A에는 흰 공 $w1개와 검은 공 $b1개, 주머니 B에는 흰 공 $w2개와 검은 공 $b2개가 들어 있다. 주머니 A에서 임의로 2개의 공을 동시에 꺼내 주머니 B에 넣은 후, '
        '주머니 B에서 임의로 한 개의 공을 꺼냈더니 흰 공이었을 때, 주머니 A에서 꺼낸 2개의 공이 모두 흰 공이었을 확률',
    p: p,
    why: '옮긴 흰 공이 0개, 1개, 2개일 확률은 ${pj[0].text}, ${pj[1].text}, ${pyo(pj[2].text)}. 그때 B에서 흰 공을 꺼낼 확률은 ${wj[0].text}, ${wj[1].text}, ${pira(wj[2].text)} '
        'P(흰 공) = ${pyo(pw.text)}. 그중 2개 모두 흰 공을 옮긴 경우는 ${pj[2].text} × ${wj[2].text} = ${pira(target.text)} 확률은 ${pyo(p.text)}.',
  );
}

ElemAdvancedItem _lv3Boxes(Random r) => r.nextBool()
    ? _sc(r, h3ScTwoBoxes(r), '「결과(흰 공)를 보고 원인(주머니)을 묻는」 문제는 원인별로 나누어 결과의 전체 확률을 구하고, 원하는 원인의 몫을 나눠요.')
    : _sc(r, h3ScTransfer(r), '옮기는 공의 경우(흰 공 0 · 1 · 2개)로 나누고, 각 경우의 곱을 더해 분모를 만든 뒤 원하는 경우만 분자로 남겨요.');

ElemAdvancedItem _lv3Compare(Random r) {
  while (true) {
    final a = rnd(r, 2, 6), b = rnd(r, 2, 6), n = a + b;
    final good = Fr(a, n);
    final bad1 = Fr(a - 1, n - 1), bad2 = Fr(a * (a - 1), n * (n - 1));
    if (bad1 == good || bad2 == good) continue;
    final g1 = '풀이 1: 첫 번째가 흰 공인 경우와 검은 공인 경우로 나누므로 {$a/$n} × {${a - 1}/${n - 1}} + {$b/$n} × {$a/${n - 1}} = ${good.text}이다.';
    final g2 = '풀이 2: 두 번째에 꺼내는 공도 $n개의 공 중 어느 것이나 뽑힐 가능성이 같으므로 {$a/$n}${Fr(a, n).d == n ? '' : ' = ${good.text}'}이다.';
    final b1 = '풀이 1: 첫 번째에 흰 공 한 개가 이미 빠졌으므로 {${a - 1}/${n - 1}}${bad1.d == n - 1 ? '' : ' = ${bad1.text}'}이다.';
    final b2 = '풀이 2: 두 번 모두 흰 공이어야 하므로 {$a/$n} × {${a - 1}/${n - 1}} = ${bad2.text}이다.';
    final variant = rnd(r, 0, 3);
    final ans = '답은 ${pyo(good.text)}';
    return _compare('흰 공 $a개와 검은 공 $b개가 들어 있는 주머니에서 꺼낸 공을 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 두 번째에 꺼낸 공이 흰 공일 확률을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 옳아요. 첫 번째 결과로 나누어 더해도, 순서와 관계없이 뽑힐 가능성이 같다는 성질을 써도 같아요. $ans.',
      '풀이 1은 옳아요. 풀이 2는 두 번째만 묻는데 「두 번 모두 흰 공」을 구했어요. $ans.',
      '풀이 1은 첫 번째가 흰 공이라고 멋대로 정했어요. 첫 번째 결과는 모르니 두 경우로 나눠야 해요. 풀이 2가 옳고 $ans.',
      '풀이 1은 첫 번째 결과를 정해 버렸고, 풀이 2는 묻지 않은 「두 번 모두」를 구했어요. $ans.',
    ], '다시 넣지 않는 뽑기에서 「k번째에 흰 공일 확률」은 첫 번째와 같아요(제비뽑기의 공평성). 의심되면 첫 번째 결과로 나누어 더해 확인해요.');
  }
}

ElemAdvancedItem h3ProbLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Boxes(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 주사위 사건(확률 p, 1/2이 아닌 것).
NumEv _ev(Random r) => pick(r, numEvents(6).where((e) => e.set.length <= 4 && e.set.length != 3).toList());

ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final want = _target(r);
    final e = _ev(r);
    final p = Fr(e.set.length, 6), q = fi(1) - p;
    final n = rnd(r, 3, 5);
    Fr pk(int k) => binP(n, k, p);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    final stmts = <HapStmt>[];
    var ok = true;
    for (var i = 0; i < 3; i++) {
      final t = want[i];
      switch (kinds[i]) {
        case 0:
          final k = rnd(r, 1, n - 1);
          final good = binText(n, k, p);
          // 지수를 바꾼 식은 값이 같아질 수 있어(p = {1/2} 또는 n = 2k) 그때는 ₙCₖ를 뺀 식만 쓴다.
          final swapSame = Fr(comb(n, k)) * frPowP(p, n - k) * frPowP(q, k) == binP(n, k, p);
          final bad = (swapSame || r.nextBool()) ? '${pwF(p, k)}${pwF(q, n - k)}' : '${cText(n, k)}${pwF(p, n - k)}${pwF(q, k)}';
          stmts.add(_hs('p${sub(k)} = ${t ? good : bad}이다.', t, 'p${sub(k)} = ${pyo(good)}'));
        case 1:
          final (j, k) = twoDistinct(r, 0, n);
          final truth = pk(j).n * pk(k).d > pk(k).n * pk(j).d;
          if (truth != t) ok = false;
          stmts.add(_hs('p${sub(j)} > p${sub(k)}이다.', truth, 'p${sub(j)} = ${pgo(pk(j).text)} p${sub(k)} = ${pyo(pk(k).text)}'));
        case 2:
          stmts.add(_valStmt(r, 'p${sub(0)}', pk(0), t, '한 번도 나오지 않을 확률이라 ${pwF(q, n)}이에요.'));
        default:
          final good = '1 − ${pwF(q, n)}', bad = '1 − ${pwF(p, n)}';
          stmts.add(_hs('${_pSum(n)} = ${t ? good : bad}이다.', t, '「적어도 한 번」의 확률이라 1 − p${sub(0)} = ${pyo(good)}'));
      }
    }
    if (!ok || stmts.map((s) => s.text).toSet().length < 3) continue;
    return _hap('한 개의 주사위를 $n번 던질 때, ${evPred(e)}의 눈이 k번 나올 확률을 pₖ (k = ${_kList(n)})라 하자.', stmts,
        'pₖ = ₙCₖpᵏ(1 − p)ⁿ⁻ᵏ의 세 부분(자리 고르기 · 일어남 · 일어나지 않음)을 하나씩 짚고, 「적어도 한 번」은 1 − p₀으로 바꿔요.');
  }
}

ElemAdvancedItem _lv4Move(Random r) => r.nextBool()
    ? _sc(r, h3ScSeries(r), '「먼저 k번 이기면 우승」은 마지막 경기를 우승팀이 이긴다는 점이 핵심이에요. 그 전 경기들만 ₙCᵣ로 배치해요.')
    : _sc(r, h3ScLine(r), '이동 문제는 「한 종류의 이동 횟수 x」로 위치를 식으로 쓰고, 목표 위치에서 x를 구한 뒤 ₙCₓpˣ(1 − p)ⁿ⁻ˣ에 넣어요.');

ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final e = _ev(r);
    final m = e.set.length;
    final p = Fr(m, 6), q = fi(1) - p;
    final n = rnd(r, 3, 5), k = rnd(r, 1, n - 1);
    final good = binP(n, k, p);
    final bad1 = frPowP(p, k) * frPowP(q, n - k);
    final bad2 = Fr(comb(n, k)) * frPowP(p, n - k) * frPowP(q, k);
    if (bad1 == good || bad2 == good) continue;
    final ename = evPred(e);
    final g1 = '풀이 1: 한 번 던질 때 $ename의 눈이 나올 확률이 ${p.text}이므로 ${binText(n, k, p)} = ${good.text}이다.';
    final g2 = '풀이 2: 6${sup(n)}가지 중 자리를 고르는 ${cText(n, k)}가지, 그 자리의 눈 $m${k == 1 ? '' : sup(k)}가지, 나머지 자리의 눈 ${6 - m}${n - k == 1 ? '' : sup(n - k)}가지이므로 '
        '{${cText(n, k)} × $m${k == 1 ? '' : sup(k)} × ${6 - m}${n - k == 1 ? '' : sup(n - k)}/6${sup(n)}} = ${good.text}이다.';
    final b1 = '풀이 1: 한 번 던질 때 $ename의 눈이 나올 확률이 ${p.text}이므로 ${pwF(p, k)}${pwF(q, n - k)} = ${bad1.text}이다.';
    final b2 = '풀이 2: 자리를 고르는 ${cText(n, k)}가지를 곱하므로 ${cText(n, k)}${pwF(p, n - k)}${pwF(q, k)} = ${bad2.text}이다.';
    final variant = rnd(r, 0, 3);
    final ans = '답은 ${pyo(good.text)}';
    return _compare('한 개의 주사위를 $n번 던질 때, $ename의 눈이 $k번 나올 확률을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 옳아요. 독립시행 공식으로 구해도, 6${sup(n)}가지를 직접 세어도 같아요. $ans.',
      '풀이 1은 옳아요. 풀이 2는 일어나는 횟수 ${pwa('$k')} 일어나지 않는 횟수 ${n - k}의 지수를 바꿔 썼어요. $ans.',
      '풀이 1은 $k번이 나오는 자리를 고르는 ${peul(cText(n, k))} 빠뜨렸어요. 풀이 2가 옳고 $ans.',
      '풀이 1은 ${peul(cText(n, k))} 빠뜨렸고, 풀이 2는 지수를 바꿔 썼어요. $ans.',
    ], '독립시행은 「자리 고르기 ₙCᵣ × 일어날 확률ʳ × 일어나지 않을 확률ⁿ⁻ʳ」 세 조각이에요. 지수의 합이 n인지, ₙCᵣ가 있는지 확인해요.');
  }
}

ElemAdvancedItem h3ProbLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Move(r),
      _ => _lv4Compare(r),
    };

// ───────────────────────── Lv 5 ─────────────────────────

/// 주사위 → 동전(분할 + 거꾸로 구하는 확률).
PSc h3ScDieCoins(Random r) {
  while (true) {
    final h = rnd(r, 1, 3);
    final m0 = rnd(r, h, 6);
    var total = fi(0);
    final terms = <String>[];
    for (var m = h; m <= 6; m++) {
      final t = Fr(1, 6) * Fr(comb(m, h), 1 << m);
      total = total + t;
      terms.add('{1/6} × {${comb(m, h)}/${1 << m}}');
    }
    final part = Fr(1, 6) * Fr(comb(m0, h), 1 << m0);
    final p = part / total;
    if (p.isInt) continue;
    return (
      text: '한 개의 주사위를 던져 나온 눈의 수가 m이면 한 개의 동전을 m번 던진다. 이 시행에서 동전의 앞면이 정확히 $h번 나왔을 때, 주사위의 눈의 수가 $m0이었을 확률',
      p: p,
      why: '눈의 수가 m($h 이상)일 때 앞면이 $h번 나올 확률은 {1/6} × ₘC${sub(h)}({1/2})ᵐ이에요. 모두 더하면 ${terms.join(' + ')} = ${pyo(total.text)}. '
          '그중 m = $m0일 때의 값은 ${pira(part.text)} 구하는 확률은 ${part.text} ÷ ${total.text} = ${pyo(p.text)}.',
    );
  }
}

ElemAdvancedItem _lv5Cond(Random r) => r.nextBool()
    ? _sc(r, h3ScDieCoins(r), '「주사위 → 동전」처럼 두 단계 시행은 첫 단계의 결과로 분할해 곱하고 더해요(전체 확률). 「~였을 때」 앞의 단계를 묻는 것은 거꾸로 구하는 확률이에요.', pq: true)
    : _sc(r, h3ScTransfer(r), '공을 옮기는 문제는 옮긴 공의 구성으로 나누어요. 분모는 모든 경우의 합, 분자는 묻는 경우 하나예요.', pq: true);

ElemAdvancedItem _lv5Hap(Random r) {
  while (true) {
    final want = _target(r);
    final n = pick(r, const [6, 10, 12]);
    final evs = numEvents(n);
    final picks = (evs.toList()..shuffle(r)).take(3).toList();
    final names = ['A', 'B', 'C'];
    if ({for (final e in picks) numSet(e.set)}.length < 3) continue;
    Set<int> setOf(String x) {
      final c = x.endsWith('ᶜ');
      final base = picks[names.indexOf(c ? x.substring(0, 1) : x)].set;
      return c ? {for (var v = 1; v <= n; v++) if (!base.contains(v)) v} : base;
    }

    bool indep(String x, String y) => n * setOf(x).intersection(setOf(y)).length == setOf(x).length * setOf(y).length;
    bool excl(String x, String y) => setOf(x).intersection(setOf(y)).isEmpty;
    final pairs = [('A', 'B'), ('A', 'C'), ('B', 'C'), ('Aᶜ', 'B'), ('A', 'Cᶜ'), ('Bᶜ', 'C')]..shuffle(r);
    final stmts = <HapStmt>[];
    for (var i = 0; i < 3; i++) {
      final (x, y) = pairs[i];
      final kind = rnd(r, 0, 2);
      final sx = numSet(setOf(x)), sy = numSet(setOf(y)), si = numSet(setOf(x).intersection(setOf(y)));
      final px = Fr(setOf(x).length, n), py = Fr(setOf(y).length, n), pxy = Fr(setOf(x).intersection(setOf(y)).length, n);
      final base = '$x = $sx, $y = ${pira(sy)} $x ∩ $y = ${si == '{}' ? '∅' : si}';
      switch (kind) {
        case 0:
          final t = indep(x, y);
          stmts.add(_hs('$x와 $y는 서로 독립이다.', t, '$base, P($x ∩ $y) = ${pgo(pxy.text)} P($x)P($y) = ${pyo((px * py).text)}'));
        case 1:
          final t = excl(x, y);
          stmts.add(_hs('$x와 $y는 서로 배반사건이다.', t, '$base${t ? '이라 배반사건이에요' : '이라 배반사건이 아니에요'}'));
        default:
          final t = !indep(x, y);
          stmts.add(_hs('$x와 $y는 서로 종속이다.', t, '$base, P($x ∩ $y) = ${pgo(pxy.text)} P($x)P($y) = ${pyo((px * py).text)}'));
      }
    }
    if ([for (var i = 0; i < 3; i++) stmts[i].truth == want[i]].contains(false)) continue;
    final lead = '1부터 $n까지의 자연수가 하나씩 적힌 $n장의 카드 중에서 임의로 한 장을 꺼내는 시행에서 '
        '${[for (var i = 0; i < 3; i++) '${cardEv(picks[i])}을 ${names[i]}'].join(', ')}라 하자.';
    return _hap(lead, stmts, '독립은 「P(X ∩ Y) = P(X)P(Y)」를 숫자로 확인하고, 배반은 「X ∩ Y = ∅」을 원소로 확인해요. 공통 원소가 있어도 독립일 수 있고, 배반이면(확률이 0이 아닐 때) 반드시 종속이에요.');
  }
}

/// 세 방향 이동(좌표평면).
PSc h3ScMove3(Random r) {
  while (true) {
    final a = rnd(r, 1, 3), b = rnd(r, a + 1, 5);
    final px = Fr(a, 6), py = Fr(b - a, 6), ps = Fr(6 - b, 6);
    final n = rnd(r, 3, 5);
    final x = rnd(r, 0, n), y = rnd(r, 0, n - x), s = n - x - y;
    final ways = factorial(n) ~/ (factorial(x) * factorial(y) * factorial(s));
    final p = Fr(ways) * frPowP(px, x) * frPowP(py, y) * frPowP(ps, s);
    if (p.isInt) continue;
    final e1 = a == 1 ? '1의 눈' : '$a 이하의 눈';
    final e2 = b - a == 1 ? '$b의 눈' : '${a + 1} 이상 $b 이하의 눈';
    final e3 = b == 5 ? '6의 눈' : '${b + 1} 이상의 눈';
    return (
      text: '좌표평면 위의 원점에 점 P가 있다. 한 개의 주사위를 던져 ${pga(e1)} 나오면 점 P를 x축의 양의 방향으로 1만큼, ${pga(e2)} 나오면 y축의 양의 방향으로 1만큼 움직이고, '
          '${pga(e3)} 나오면 움직이지 않는다. 주사위를 $n번 던진 후 점 P의 좌표가 ($x, $y)일 확률',
      p: p,
      why: 'x축 방향 $x번, y축 방향 $y번, 제자리 $s번이에요. 순서를 정하는 {$n!/$x! × $y! × $s!} = $ways가지마다 확률이 '
          '${[if (x > 0) pwF(px, x), if (y > 0) pwF(py, y), if (s > 0) pwF(ps, s)].join(' × ')}이라서 ${pyo(p.text)}.',
    );
  }
}

/// 수직선 위의 점이 c 이상.
PSc h3ScLineAtLeast(Random r) {
  while (true) {
    final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3)]);
    final n = rnd(r, 4, 6), a = rnd(r, 1, 2), b = 1;
    final c = rnd(r, 1, n);
    var v = fi(0);
    final ks = <int>[];
    for (var k = 0; k <= n; k++) {
      if (a * k - b * (n - k) >= c) {
        v = v + binP(n, k, p);
        ks.add(k);
      }
    }
    if (ks.isEmpty || v.isInt) continue;
    final coin = p == const Fr.c(1, 2);
    final lead = coin
        ? '수직선 위의 원점에 점 P가 있다. 한 개의 동전을 던져 앞면이 나오면 점 P를 양의 방향으로 $a만큼, 뒷면이 나오면 음의 방향으로 1만큼 움직인다.'
        : '수직선 위의 원점에 점 P가 있다. 한 개의 주사위를 던져 ${p == const Fr.c(1, 3) ? '2 이하' : '4 이하'}의 눈이 나오면 점 P를 양의 방향으로 $a만큼, 그 이외의 눈이 나오면 음의 방향으로 1만큼 움직인다.';
    final what = coin ? '앞면' : '양의 방향 이동';
    return (
      text: '$lead ${coin ? '동전을' : '주사위를'} $n번 던진 후 점 P의 좌표가 $c 이상일 확률',
      p: v,
      why: '$what이 x번이면 좌표는 ${a == 1 ? '' : a}x − ($n − x)예요. $c 이상이 되는 x는 ${ks.join(', ')}이라서 ${[for (final k in ks) binText(n, k, p)].join(' + ')} = ${pyo(v.text)}.',
    );
  }
}

ElemAdvancedItem _lv5Move(Random r) => r.nextBool()
    ? _sc(r, h3ScMove3(r), '이동이 세 종류면 횟수 (x, y, 제자리)를 먼저 정하고, 순서의 수 {n!/x!y!z!}에 각 확률의 거듭제곱을 곱해요.', pq: true)
    : _sc(r, h3ScLineAtLeast(r), '「c 이상」은 조건을 만족시키는 이동 횟수를 모두 찾아 독립시행 확률을 더해요. 경계가 되는 횟수를 대입해 확인해요.', pq: true);

ElemAdvancedItem _lv5Compare(Random r) {
  while (true) {
    final p = pick(r, const [1, 2, 4, 5, 10]), s = pick(r, const [80, 90, 95, 98]), f = pick(r, const [2, 4, 5, 10]);
    final good = Fr(p * s, p * s + (100 - p) * f);
    final bad1 = Fr(s, 100), bad2 = Fr(s, s + f);
    if (bad1 == good || bad2 == good) continue;
    final ps = Fr(p * s, 10000), pos = Fr(p * s + (100 - p) * f, 10000);
    final g1 = '풀이 1: 10000명으로 생각하면 걸리고 양성인 사람은 $p × $s명, 걸리지 않고 양성인 사람은 ${100 - p} × $f명이므로 {$p × $s/$p × $s + ${100 - p} × $f} = ${good.text}이다.';
    final g2 = '풀이 2: 양성일 확률 중 걸리고 양성일 확률의 비율이므로 ${ps.text} ÷ ${pos.text} = ${good.text}이다.';
    final b1 = '풀이 1: 걸린 사람이 양성 판정을 받을 확률이 $s%이므로 {$s/100} = ${bad1.text}이다.';
    final b2 = '풀이 2: 양성 판정을 받는 두 경우의 비율을 비교하므로 {$s/$s + $f} = ${bad2.text}이다.';
    final variant = rnd(r, 0, 3);
    final ans = '답은 ${pyo(good.text)}';
    return _compare('어느 집단에서 질병 X에 걸린 사람의 비율은 $p%이다. 어떤 검사에서 질병 X에 걸린 사람은 $s%의 확률로, 걸리지 않은 사람은 $f%의 확률로 양성 판정을 받는다. '
        '이 집단에서 임의로 뽑은 한 사람이 양성 판정을 받았을 때, 이 사람이 질병 X에 걸린 사람일 확률을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 옳아요. 사람 수로 세어도, P(걸림 ∩ 양성) ÷ P(양성)으로 계산해도 같아요. $ans.',
      '풀이 1은 옳아요. 풀이 2는 걸린 사람의 비율 $p%를 곱하지 않고 양성률끼리만 비교했어요. $ans.',
      '풀이 1은 P(양성|걸림)을 구했어요. 묻는 것은 P(걸림|양성)이에요. 풀이 2가 옳고 $ans.',
      '풀이 1은 조건과 결과를 바꿨고, 풀이 2는 걸린 사람의 비율을 빠뜨렸어요. $ans.',
    ], 'P(걸림|양성)과 P(양성|걸림)은 달라요. 「~였을 때」 뒤의 사건을 분자에, 「~였을 때」 앞의 사건 전체를 분모에 두고, 분모는 원인별로 나누어 더해요.');
  }
}

ElemAdvancedItem h3ProbLv5(Random r, int i) => switch (i % 4) {
      0 => _lv5Cond(r),
      1 => _lv5Hap(r),
      2 => _lv5Move(r),
      _ => _lv5Compare(r),
    };

final ElemAdvancedLadder h3ProbLadder = ElemAdvancedLadder(
  unitId: 'h3-prob',
  treeId: '고3-확률-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '덧셈정리 ㄱ·ㄴ·ㄷ · 조사 결과와 검사의 조건부확률 · 풀이 비교(적어도 한 개)',
      summary: '세 확률로 벤 다이어그램의 네 부분을 채워 ㄱ·ㄴ·ㄷ을 판단하고, 조건으로 표본공간을 줄여 조건부확률을 구하고, 「적어도 한 개」를 여사건과 나누어 더하기로 구한 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 덧셈정리와 여사건', '조사 결과 · 검사 양성률의 조건부확률', '풀이 1 vs 풀이 2 적어도 한 개'],
      seconds: 80,
      gen: h3ProbLv2,
      guideSource: h3ProbGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '독립과 배반 ㄱ·ㄴ·ㄷ · 두 주머니와 공 옮기기 · 풀이 비교(두 번째에 꺼낸 공)',
      summary: '독립(P(A ∩ B) = P(A)P(B))과 배반(A ∩ B = ∅)을 ㄱ·ㄴ·ㄷ으로 구별하고, 결과를 보고 원인을 묻는 확률을 분할로 구하고, 다시 넣지 않을 때 두 번째의 확률을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 독립과 배반', '두 주머니 · 공 옮기기의 거꾸로 구하는 확률', '풀이 1 vs 풀이 2 두 번째에 꺼낸 공'],
      seconds: 100,
      gen: h3ProbLv3,
      guideSource: h3ProbGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '독립시행 ㄱ·ㄴ·ㄷ · 먼저 k번 이기기와 수직선 이동 · 풀이 비교(ₙCᵣ)',
      summary: '독립시행 확률 pₖ의 식과 크기를 ㄱ·ㄴ·ㄷ으로 판단하고, 승부 · 수직선 이동을 독립시행으로 바꾸고, ₙCᵣ와 지수를 바르게 쓴 풀이와 빠뜨린 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 독립시행의 확률', '먼저 k번 이기기 · 수직선 이동', '풀이 1 vs 풀이 2 독립시행의 ₙCᵣ'],
      seconds: 120,
      gen: h3ProbLv4,
      guideSource: h3ProbGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '조건부확률과 분할 · 독립 · 배반 판별 ㄱ·ㄴ·ㄷ · 독립시행과 이동 · 풀이 비교(검사 양성률)',
      summary: '수능 28 · 29 · 30번 수준이에요. 두 단계 시행을 분할해 거꾸로 구하는 확률, 세 사건의 독립 · 배반 판별, 세 방향 이동과 「c 이상」 이동 확률, 양성일 때 걸렸을 확률을 구한 두 풀이를 비교해요.',
      typeTitles: const ['조건부확률 + 분할(주사위 → 동전 · 공 옮기기)', 'ㄱ·ㄴ·ㄷ 독립 · 배반 판별', '독립시행 + 좌표평면 · 수직선 이동', '풀이 1 vs 풀이 2 검사 양성률'],
      seconds: 150,
      gen: h3ProbLv5,
      guideSource: h3ProbGuideLv5,
    ),
  ],
);

/// 'p₁ + p₂ + p₃' (n ≤ 4) 또는 'p₁ + p₂ + … + pₙ'.
String _pSum(int n) => n <= 4
    ? [for (var i = 1; i <= n; i++) 'p${sub(i)}'].join(' + ')
    : 'p${sub(1)} + p${sub(2)} + … + p${sub(n)}';

/// '0, 1, 2, 3' (n ≤ 4) 또는 '0, 1, 2, …, n'.
String _kList(int n) => n <= 4
    ? [for (var i = 0; i <= n; i++) '$i'].join(', ')
    : '0, 1, 2, …, $n';
