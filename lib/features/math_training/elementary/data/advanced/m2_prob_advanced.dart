/// 중2 「경우의 수와 확률」(대단원 `m2-prob`, 저장 기준 `중2-확률-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 주사위 · 카드 · 동전의 경우의 수, 한 줄로 세우기와 대표 뽑기, 간단한 확률, 〈보기〉(경우의 수와 확률의 성질), 풀이 비교(순서를 생각하는지).
/// - Lv 3 심화: 어떤 사건이 일어나지 않을 확률, 서로 영향을 주지 않는 두 사건, 꺼낸 공을 넣지 않는 확률, 〈보기〉(여러 가지 확률), 풀이 비교(다시 넣는지).
/// - Lv 4 최상위: 반드시 지나는 최단 경로, 카드로 만든 세 자리 자연수, 주사위와 방정식, 〈보기〉(경로 · 카드 · 주사위), 풀이 비교(곱의 법칙).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_prob_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _pr(Random r, String prompt, Q v, String exp) {
  final w = <Q>[];
  for (final c in [qadd(v, (1, 6)), qsub(v, (1, 12)), qmul(v, (1, 2)), qsub(qn(1), v), qadd(v, (1, 4)), qadd(v, (1, 3)), qmul(v, (2, 3)), qadd(v, (1, 9))]) {
    if (c.$1 > 0 && qcmp(c, qn(1)) <= 0 && !qeq(c, v) && !w.any((e) => qeq(e, c))) w.add(c);
  }
  return m1QAns(r, prompt, v, w.take(4).toList(), exp);
}

int _fact(int n) => n <= 1 ? 1 : n * _fact(n - 1);

int _diceSum(int s) => [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if (a + b == s) 1].length;

int _diceDiff(int d) => [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if ((a - b).abs() == d) 1].length;

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Count(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final s = rnd(r, 2, 11), t = retry(() => rnd(r, 3, 12), (int v) => v != s);
      final n = _diceSum(s) + _diceSum(t);
      return m1Num('서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 눈의 수의 합이 $s 또는 $t인 경우의 수는?', n,
          trig('합이 $s인 경우는 ${_diceSum(s)}가지, 합이 $t인 경우는 ${_diceSum(t)}가지예요. 두 사건은 동시에 일어나지 않아서 $n가지예요.', '동시에 일어나지 않는 두 사건의 「또는」은 더해요.', '두 사건이 동시에 일어날 수 없으면 겹치는 경우가 없어서 각 경우의 수를 그냥 더하면 돼요.'));
    case 1:
      final big = rnd(r, 20, 50), p = pick<int>(r, const [2, 3, 4, 5]), q = retry(() => pick<int>(r, const [3, 5, 6, 7]), (int v) => v != p && v % p != 0);
      final l = p * q ~/ gcd(p, q), n = big ~/ p + big ~/ q - big ~/ l;
      return m1Num('1부터 $big까지의 자연수가 하나씩 적힌 $big장의 카드 중에서 한 장을 뽑을 때, $p의 배수 또는 $q의 배수가 나오는 경우의 수는?', n,
          trig('$p의 배수는 ${big ~/ p}개, $q의 배수는 ${big ~/ q}개, 둘 다인 $l의 배수는 ${big ~/ l}개예요. ${big ~/ p} + ${big ~/ q} − ${big ~/ l} = $n가지예요.', '겹치는 경우(공배수)는 한 번 빼요.', '두 수의 공배수는 각각의 배수에 한 번씩, 모두 두 번 세어지니 한 번 빼야 해요.'));
    default:
      final n = rnd(r, 3, 6), k = rnd(r, 1, n - 1), v = m2C(n, k);
      return m1Num('서로 다른 동전 $n개를 동시에 던질 때, 앞면이 $k개 나오는 경우의 수는?', v,
          trig('$n개 중 앞면이 나올 동전 $k개를 고르는 경우와 같아서 $v가지예요.', '앞면이 나올 자리를 고르는 경우의 수로 생각해요.', '어느 동전이 앞면인지만 정하면 결과가 하나로 정해지니, 앞면이 나올 자리를 고르는 경우의 수와 같아요.'));
  }
}

ElemAdvancedItem _lv2Line(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final n = rnd(r, 3, 7), v = 2 * _fact(n - 1);
      return m1Num('A, B를 포함한 $n명이 한 줄로 설 때, A와 B가 이웃하여 서는 경우의 수는?', v,
          trig('A와 B를 한 묶음으로 보면 ${n - 1}명을 세우는 ${_fact(n - 1)}가지이고, 묶음 안에서 A, B가 자리를 바꾸는 2가지를 곱해 $v가지예요.', '이웃하는 것은 한 묶음으로 보고, 묶음 안의 순서를 곱해요.', '이웃하는 둘을 한 사람처럼 묶어 세우고, 묶음 안에서 두 사람이 자리를 바꾸는 2가지를 곱해요.'));
    case 1:
      final n = rnd(r, 4, 12), v = n * (n - 1);
      return m1Num('$n명의 학생 중에서 회장 1명, 부회장 1명을 뽑는 경우의 수는?', v,
          trig('회장 $n가지, 부회장은 나머지 ${n - 1}가지라서 $n × ${n - 1} = $v가지예요.', '자격이 다르면 순서가 있는 뽑기예요.', '회장과 부회장은 자리가 달라서 (A, B)와 (B, A)가 다른 경우예요. 그래서 나누지 않고 곱하기만 해요.'));
    default:
      final k = rnd(r, 3, 9), v = k * k;
      return m1Num('0부터 $k까지의 숫자가 하나씩 적힌 ${k + 1}장의 카드 중에서 2장을 뽑아 만들 수 있는 두 자리 자연수의 개수는?', v,
          trig('십의 자리에는 0이 올 수 없어 $k가지, 일의 자리에는 남은 $k가지라서 $k × $k = $v개예요.', '0이 있는 카드는 맨 앞자리에 0이 올 수 없어요.', '맨 앞자리에 0이 오면 자릿수가 줄어 다른 수가 되니, 맨 앞자리는 0을 빼고 먼저 정해요.'));
  }
}

ElemAdvancedItem _lv2Prob(Random r) {
  if (r.nextBool()) {
    final s = rnd(r, 2, 12), v = simp(_diceSum(s), 36);
    return _pr(r, '서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 눈의 수의 합이 $s일 확률은?', v,
        trig('모든 경우는 36가지이고 합이 $s인 경우는 ${_diceSum(s)}가지예요. 확률은 ${yo(qs(v))}.', '확률 = (사건이 일어나는 경우의 수) ÷ (모든 경우의 수)예요.', '모든 경우가 일어날 가능성이 같을 때, 확률은 전체 중에서 사건이 차지하는 비율이에요.'));
  }
  final d = rnd(r, 0, 5), v = simp(_diceDiff(d), 36);
  return _pr(r, '서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 눈의 수의 차가 $d일 확률은?', v,
      trig('모든 경우는 36가지이고 차가 $d인 경우는 ${_diceDiff(d)}가지예요. 확률은 ${yo(qs(v))}.', '두 주사위는 서로 달라서 (1, 2)와 (2, 1)을 따로 세요.', '두 주사위를 구별할 수 있으니 (1, 2)와 (2, 1)은 다른 결과이고, 그래야 36가지가 모두 같은 가능성이 돼요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final ok = ['어떤 사건이 일어날 확률을 p라 하면 0 ≤ p ≤ 1이다.', '절대로 일어나지 않는 사건의 확률은 0이다.', '반드시 일어나는 사건의 확률은 1이다.'];
      final no = ['반드시 일어나는 사건의 확률은 0이다.', '어떤 사건이 일어날 확률은 1보다 클 수도 있다.', '절대로 일어나지 않는 사건의 확률은 1이다.'];
      return (text: pick(r, t ? ok : no), truth: t, why: '확률은 0 이상 1 이하이고, 반드시 일어나면 1, 절대 일어나지 않으면 0이에요');
    },
    (t) {
      final s = rnd(r, 3, 11), v = _diceSum(s), shown = t ? v : v + 1;
      return (text: '서로 다른 두 개의 주사위를 던질 때 눈의 수의 합이 ${m1I(s)} 되는 경우는 $shown가지이다.', truth: t, why: '합이 $s인 경우는 $v가지예요');
    },
    (t) {
      final n = rnd(r, 3, 6), v = _fact(n), shown = t ? v : (n == 3 ? 3 : n * (n - 1));
      return (text: '$n명을 한 줄로 세우는 경우의 수는 $shown이다.', truth: t, why: '${[for (var i = n; i >= 1; i--) i].join(' × ')} = ${yo(v)}');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '확률의 범위와 기본 경우의 수를 하나씩 확인해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final n = rnd(r, 4, 12), good = n * (n - 1) ~/ 2, bad = n * (n - 1);
  final good1 = '자격이 같은 2명이므로 $n × ${n - 1} ÷ 2 = $good이다. 따라서 답은 $good이다.';
  final good2 = '순서대로 뽑는 $bad가지에서 같은 두 명이 두 번씩 세어졌으므로 2로 나누어 $good이다. 따라서 답은 $good이다.';
  final badS = '첫 번째 $n가지, 두 번째 ${n - 1}가지이므로 $n × ${n - 1} = $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('$n명의 학생 중에서 대표 2명을 뽑는 경우의 수는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : '대표 2명은 자격이 같아서 (A, B)와 (B, A)가 같아요. 2로 나누면 바른 답은 ${yo(good)}.', '자격이 같은 사람을 뽑을 때는 순서로 센 수를 나눠요.', '순서대로 세면 같은 사람들이 순서만 바뀌어 여러 번 세어지니, 그 겹친 횟수로 나눠요.'));
}

ElemAdvancedItem m2ProbLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Count(r),
      1 => _lv2Line(r),
      2 => _lv2Prob(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Not(Random r) {
  if (r.nextBool()) {
    final n = rnd(r, 2, 5), v = simp((1 << n) - 1, 1 << n);
    return _pr(r, '서로 다른 동전 $n개를 동시에 던질 때, 적어도 한 개는 앞면이 나올 확률은?', v,
        trig('모두 뒷면일 확률은 ${qs(simp(1, 1 << n))}이라서 적어도 한 개가 앞면일 확률은 1 − ${qs(simp(1, 1 << n))} = ${yo(qs(v))}.', '「적어도 ~」는 1 − (전혀 ~하지 않을 확률)로 구해요.', '어떤 사건이 일어날 확률과 일어나지 않을 확률의 합은 1이라서, 경우가 많은 쪽 대신 반대쪽을 세면 빨라요.'));
  }
  final k = rnd(r, 2, 6), miss = (k - 1) * (k - 1), v = simp(36 - miss, 36);
  return _pr(r, '서로 다른 두 개의 주사위를 동시에 던질 때, 적어도 한 개는 $k 이상의 눈이 나올 확률은?', v,
      trig('둘 다 ${k - 1} 이하일 경우는 ${k - 1} × ${k - 1} = $miss가지예요. 그래서 확률은 1 − ${qs(simp(miss, 36))} = ${yo(qs(v))}.', '「적어도 ~」는 반대 사건을 먼저 세요.', '「적어도 하나」의 반대는 「하나도 없음」이라 경우가 훨씬 적어서 세기 쉬워요.'));
}

ElemAdvancedItem _lv3Ind(Random r) {
  final a = rnd(r, 1, 6), b = rnd(r, 1, 6), c = rnd(r, 1, 6), d = rnd(r, 1, 6);
  final same = r.nextBool();
  final v = simp(same ? a * c + b * d : a * d + b * c, (a + b) * (c + d));
  final aw = qs(simp(a, a + b)), ab = qs(simp(b, a + b)), bw = qs(simp(c, c + d)), bb = qs(simp(d, c + d));
  final expr = same ? '$aw × $bw + $ab × $bb' : '$aw × $bb + $ab × $bw';
  return _pr(r, 'A 주머니에는 흰 공 $a개, 검은 공 $b개가 들어 있고, B 주머니에는 흰 공 $c개, 검은 공 $d개가 들어 있다. 각 주머니에서 공을 한 개씩 꺼낼 때, 두 공의 색이 ${same ? '같을' : '다를'} 확률은?', v,
      trig('${same ? '둘 다 흰 공이거나 둘 다 검은 공' : '(흰, 검) 또는 (검, 흰)'}이에요. ${m1Eul(expr)} 계산하면 ${yo(qs(v))}.', '두 주머니는 서로 영향을 주지 않아서 확률을 곱하고, 경우끼리는 더해요.', '서로 영향을 주지 않으면 확률을 곱하고, 「또는」으로 나뉜 경우는 동시에 일어나지 않으니 더해요.'));
}

ElemAdvancedItem _lv3NoRep(Random r) {
  final w = rnd(r, 2, 7), b = rnd(r, 1, 7), t = w + b;
  if (r.nextBool()) {
    final v = simp(w * (w - 1), t * (t - 1));
    return _pr(r, '주머니에 흰 공 $w개, 검은 공 $b개가 들어 있다. 꺼낸 공은 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 두 번 모두 흰 공일 확률은?', v,
        trig('첫 번째 흰 공 ${qs(simp(w, t))}, 두 번째는 흰 공이 ${w - 1}개, 전체가 ${t - 1}개 남아 ${m2Raseo(qs(simp(w - 1, t - 1)))} 곱하면 ${yo(qs(v))}.', '꺼낸 공을 넣지 않으면 두 번째의 전체 개수가 하나 줄어요.', '꺼낸 공을 넣지 않으면 두 번째에는 전체가 하나 줄고, 같은 색을 꺼냈다면 그 색도 하나 줄어요.'));
  }
  final v = simp(w * b, t * (t - 1));
  return _pr(r, '주머니에 흰 공 $w개, 검은 공 $b개가 들어 있다. 꺼낸 공은 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 첫 번째는 흰 공, 두 번째는 검은 공일 확률은?', v,
      trig('첫 번째 흰 공 ${qs(simp(w, t))}, 두 번째 검은 공은 ${t - 1}개 중 $b개라서 ${qs(simp(b, t - 1))}예요. 곱하면 ${yo(qs(v))}.', '꺼낸 공을 넣지 않으면 두 번째의 전체 개수가 하나 줄어요.', '꺼낸 공을 넣지 않으면 두 번째에는 전체가 하나 줄고, 같은 색을 꺼냈다면 그 색도 하나 줄어요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final n = rnd(r, 2, 5), v = simp((1 << n) - 1, 1 << n), shown = t ? v : simp(1, 1 << n);
      return (text: '동전 $n개를 동시에 던질 때 적어도 한 개는 앞면이 나올 확률은 ${qs(shown)}이다.', truth: t, why: '1 − ${qs(simp(1, 1 << n))} = ${yo(qs(v))}');
    },
    (t) {
      final w = rnd(r, 2, 7), b = rnd(r, 1, 7), tt = w + b, v = simp(w * (w - 1), tt * (tt - 1)), bad = simp(w * w, tt * tt);
      return (text: '흰 공 $w개, 검은 공 $b개 중에서 다시 넣지 않고 두 번 꺼낼 때 두 번 모두 흰 공일 확률은 ${qs(t ? v : bad)}이다.', truth: t, why: '${qs(simp(w, tt))} × ${qs(simp(w - 1, tt - 1))} = ${yo(qs(v))}');
    },
    (t) {
      final p = rnd(r, 1, 5), q = rnd(r, 1, 5), d1 = rnd(r, p + 1, 7), d2 = rnd(r, q + 1, 7);
      final v = qsub(qn(1), qmul(simp(d1 - p, d1), simp(d2 - q, d2)));
      final bad = qadd(simp(p, d1), simp(q, d2));
      final shown = t ? v : (qeq(bad, v) ? qmul(simp(p, d1), simp(q, d2)) : bad);
      if (!t && qeq(shown, v)) return (text: '명중률이 각각 ${qs(simp(p, d1))}, ${qs(simp(q, d2))}인 두 사람이 한 번씩 쏘고 두 사격 결과가 서로 독립일 때 적어도 한 사람이 명중할 확률은 ${qs(qadd(v, (1, 100)))}이다.', truth: false, why: '1 − (둘 다 빗나갈 확률) = ${yo(qs(v))}');
      return (text: '명중률이 각각 ${qs(simp(p, d1))}, ${qs(simp(q, d2))}인 두 사람이 한 번씩 쏘고 두 사격 결과가 서로 독립일 때 적어도 한 사람이 명중할 확률은 ${qs(shown)}이다.', truth: t, why: '1 − (둘 다 빗나갈 확률) = ${yo(qs(v))}');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '「적어도」는 반대 사건, 「다시 넣지 않음」은 전체가 줄어드는 것을 확인해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final w = rnd(r, 2, 7), b = rnd(r, 1, 7), t = w + b;
  final good = simp(w * (w - 1), t * (t - 1)), bad = simp(w * w, t * t);
  final good1 = '${qs(simp(w, t))} × ${qs(simp(w - 1, t - 1))} = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final good2 = '순서대로 꺼내는 모든 경우 $t × ${t - 1}가지 중 흰 공만 꺼내는 경우가 $w × ${w - 1}가지이므로 ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final badS = '두 번 모두 흰 공일 확률은 ${qs(simp(w, t))} × ${qs(simp(w, t))} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('주머니에 흰 공 $w개, 검은 공 $b개가 들어 있다. 꺼낸 공은 다시 넣지 않고 한 개씩 두 번 꺼낼 때, 두 번 모두 흰 공일 확률은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2,
      qs(good),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(good))}.' : '꺼낸 공을 다시 넣지 않으니 두 번째에는 흰 공과 전체가 하나씩 줄어요. 바른 답은 ${yo(qs(good))}.', '「다시 넣지 않는다」면 두 번째 확률의 분모와 분자를 고쳐요.', '두 번째에는 이미 하나를 꺼낸 상태라서 남은 공의 개수로 다시 계산해야 해요.'));
}

ElemAdvancedItem m2ProbLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Not(r),
      1 => _lv3Ind(r),
      2 => _lv3NoRep(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

(int, int, int, int) _grid(Random r) => retry(() {
      final m = rnd(r, 2, 6), n = rnd(r, 2, 5), p = rnd(r, 1, m - 1), q = rnd(r, 1, n - 1);
      return (m, n, p, q);
    }, ((int, int, int, int) v) => !(m2C(v.$3 + v.$4, v.$3) == 2 && m2C(v.$1 - v.$3 + v.$2 - v.$4, v.$1 - v.$3) == 2));

String _gridText(int m, int n, int p, int q) => '가로로 $m칸, 세로로 $n칸인 바둑판 모양의 길이 있다. 왼쪽 아래 꼭짓점 A에서 오른쪽 위 꼭짓점 B까지 최단 거리로 갈 때, A에서 오른쪽으로 $p칸, 위쪽으로 $q칸 간 점 P를 반드시 지나는 경우의 수는?';

ElemAdvancedItem _lv4Grid(Random r) {
  final (m, n, p, q) = _grid(r);
  final x = m2C(p + q, p), y = m2C(m - p + n - q, m - p), v = x * y;
  return m1Num(_gridText(m, n, p, q), v,
      trig('A → P는 오른쪽 $p번, 위쪽 $q번을 늘어놓는 $x가지, P → B는 오른쪽 ${m - p}번, 위쪽 ${n - q}번을 늘어놓는 $y가지예요. 두 과정이 이어지므로 $x × $y = $v가지예요.',
          '반드시 지나는 점에서 길을 끊고 곱의 법칙을 써요.', 'A에서 P까지의 각 길마다 P에서 B까지의 길을 이어 붙일 수 있어서 두 경우의 수를 곱해요.'));
}

int _cards3(int k, String kind) {
  var n = 0;
  for (var a = 1; a <= k; a++) {
    for (var b = 0; b <= k; b++) {
      for (var c = 0; c <= k; c++) {
        if (a == b || b == c || a == c) continue;
        final v = 100 * a + 10 * b + c;
        if (kind == '3의 배수' ? v % 3 == 0 : (kind == '짝수' ? v.isEven : v % 5 == 0)) n++;
      }
    }
  }
  return n;
}

ElemAdvancedItem _lv4Cards(Random r) {
  final k = rnd(r, 4, 7), kind = pick(r, const ['3의 배수', '짝수', '5의 배수']);
  final v = _cards3(k, kind);
  final how = switch (kind) {
    '3의 배수' => '세 숫자의 합이 3의 배수인 묶음을 찾아 0이 들어 있으면 4가지, 없으면 6가지씩 세면',
    '짝수' => '일의 자리가 0인 경우와 0이 아닌 짝수인 경우를 나누어 세면',
    _ => '일의 자리가 0인 경우와 5인 경우를 나누어 세면',
  };
  return m1Num('0부터 $k까지의 숫자가 하나씩 적힌 ${k + 1}장의 카드 중에서 3장을 뽑아 만들 수 있는 세 자리 자연수 중 $kind의 개수는?', v,
      trig('백의 자리에는 0이 올 수 없어요. $how $v개예요.', '0이 있는 카드는 맨 앞자리와 일의 자리 조건을 따로 나눠 세요.', '맨 앞자리에는 0이 올 수 없고 일의 자리는 배수 조건이 걸려서, 두 조건을 따로 나눠 세야 겹치지 않아요.'));
}

ElemAdvancedItem _lv4Dice(Random r) {
  final kind = r.nextInt(3);
  late int n;
  late String what, how;
  switch (kind) {
    case 0:
      n = [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if (b % a == 0) 1].length;
      what = 'x에 대한 방정식 ax = b의 해가 정수일';
      how = 'x = b ÷ a가 정수이려면 b가 a의 배수여야 해요. a = 1부터 6까지 차례로 세면 6 + 3 + 2 + 1 + 1 + 1 = $n가지예요.';
    case 1:
      final k = rnd(r, 3, 11);
      n = [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if (a + b == k) 1].length;
      what = '점 (a, b)가 직선 y = −x + $k 위에 있을';
      how = '점이 직선 위에 있으려면 a + b = ${m1I(k)} 되어야 하고, 그런 경우는 $n가지예요.';
    default:
      final k = rnd(r, 1, 3);
      n = [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if (a > k * b) 1].length;
      what = '부등식 a > ${k == 1 ? 'b' : '${k}b'}가 성립할';
      how = 'b = 1, 2, …를 차례로 넣어 a > ${k == 1 ? 'b' : '${k}b'}인 a를 세면 $n가지예요.';
  }
  final v = simp(n, 36);
  return _pr(r, '한 개의 주사위를 두 번 던져 처음에 나온 눈의 수를 a, 나중에 나온 눈의 수를 b라 할 때, $what 확률은?', v,
      trig('모든 경우는 36가지예요. $how 확률은 ${yo(qs(v))}.', '조건을 a, b의 관계식으로 바꾼 다음 표로 세요.', '두 주사위의 결과 36가지는 모두 같은 가능성이라, 관계식을 만족하는 칸만 세면 확률이 나와요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final (m, n, p, q) = _grid(r);
      final x = m2C(p + q, p), y = m2C(m - p + n - q, m - p), v = x * y, shown = t ? v : x + y;
      return (text: '가로 $m칸, 세로 $n칸인 바둑판 모양의 길에서 왼쪽 아래 꼭짓점 A에서 오른쪽 위 꼭짓점 B까지 최단 거리로 갈 때, A에서 오른쪽으로 $p칸, 위쪽으로 $q칸 간 점 P를 지나는 경우는 $shown가지이다.', truth: t, why: '$x × $y = $v가지예요');
    },
    (t) {
      final k = rnd(r, 4, 7), v = _cards3(k, '3의 배수'), shown = t ? v : v + pick<int>(r, const [2, 4, -2]);
      return (text: '0부터 $k까지의 숫자 카드 ${k + 1}장 중 3장으로 만든 세 자리 자연수 중 3의 배수는 $shown개이다.', truth: t, why: '직접 세면 $v개예요');
    },
    (t) {
      final n = [for (var a = 1; a <= 6; a++) for (var b = 1; b <= 6; b++) if (b % a == 0) 1].length;
      final v = simp(n, 36), shown = t ? v : simp(n - 1, 36);
      return (text: '주사위를 두 번 던져 나온 눈의 수를 차례로 a, b라 할 때, 방정식 ax = b의 해가 정수일 확률은 ${qs(shown)}이다.', truth: t, why: 'b가 a의 배수인 경우는 $n가지라서 ${yo(qs(v))}');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '경로는 곱의 법칙, 카드는 0의 자리, 주사위는 표로 세요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (m, n, p, q) = _grid(r);
  final x = m2C(p + q, p), y = m2C(m - p + n - q, m - p), good = x * y, bad = x + y;
  final good1 = 'A → P가 $x가지, P → B가 $y가지이고 두 과정이 이어지므로 $x × $y = $good이다. 따라서 답은 $good이다.';
  final good2 = 'A → P의 길 하나마다 P → B의 길 $y가지를 붙일 수 있으므로 ${m1Eul(y)} $x번 더해 $good이다. 따라서 답은 $good이다.';
  final badS = 'A → P가 $x가지, P → B가 $y가지이므로 $x + $y = $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare(_gridText(m, n, p, q), sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : 'A → P와 P → B는 잇달아 일어나서 곱해야 해요. 바른 답은 ${yo(good)}.', '잇달아 일어나면 곱, 동시에 일어나지 않는 경우를 나누면 합이에요.', '잇달아 일어나는 일은 경우마다 또 갈라져서 곱하고, 동시에 일어나지 않는 경우들은 겹치지 않아서 더해요.'));
}

ElemAdvancedItem m2ProbLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Grid(r),
      1 => _lv4Cards(r),
      2 => _lv4Dice(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2ProbLadder = ElemAdvancedLadder(
  unitId: 'm2-prob',
  treeId: '중2-확률-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '경우의 수 · 한 줄로 세우기와 뽑기 · 확률의 뜻',
      summary: '주사위 · 카드 · 동전의 경우의 수를 세고, 한 줄로 세우기와 대표 뽑기를 구분하며, 확률의 뜻과 성질을 써요.',
      typeTitles: const ['주사위 · 카드 · 동전', '한 줄로 세우기와 뽑기', '간단한 확률', '〈보기〉 경우의 수와 확률', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2ProbLv2,
      guideSource: m2ProbGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '반대 사건 · 서로 영향을 주지 않는 사건 · 다시 넣지 않는 뽑기',
      summary: '「적어도」를 반대 사건으로 바꾸고, 두 주머니의 확률을 곱하며, 꺼낸 공을 넣지 않을 때의 확률을 구해요.',
      typeTitles: const ['적어도 한 번', '두 주머니의 확률', '다시 넣지 않는 뽑기', '〈보기〉 여러 가지 확률', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2ProbLv3,
      guideSource: m2ProbGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '반드시 지나는 경로 · 카드로 만든 수 · 주사위와 방정식',
      summary: '최단 경로를 점에서 끊어 곱하고, 0이 있는 카드로 만든 세 자리 수를 조건별로 세며, 주사위 눈으로 만든 식의 확률을 구해요.',
      typeTitles: const ['반드시 지나는 최단 경로', '카드로 만든 세 자리 자연수', '주사위와 방정식', '〈보기〉 경로 · 카드 · 주사위', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2ProbLv4,
      guideSource: m2ProbGuideLv4,
    ),
  ],
);
