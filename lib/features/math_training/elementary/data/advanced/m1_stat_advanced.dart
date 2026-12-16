/// 중1 「통계」(대단원 `m1-stat`, 저장 기준 `중1-통계-04`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 평균 · 중앙값과 미지수, 중앙값 · 최빈값, 상대도수와 도수, 〈보기〉(대푯값 · 상대도수), 풀이 비교(중앙값).
/// - Lv 3 심화: 전체 평균, 중앙값이 정해지는 미지수, 도수분포표의 빈칸, 〈보기〉(자료의 변환), 풀이 비교(전체 평균).
/// - Lv 4 최상위: 평균의 연결, 중앙값이 될 수 있는 값, 두 집단을 합친 상대도수, 〈보기〉(도수분포표 읽기), 풀이 비교(합친 상대도수).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_stat_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

String _list(List<Object> v) => v.join(', ');

/// 유한소수 글: (3, 20) → 0.15.
String _dec(Q q) {
  final (n, d) = q;
  var scale = 1, kk = 0;
  while (scale % d != 0) {
    scale *= 10;
    kk++;
    if (kk > 12) throw StateError('유한소수가 아니에요');
  }
  final v = n * (scale ~/ d);
  if (kk == 0) return v < 0 ? '−${-v}' : '$v';
  final s = v.abs().toString().padLeft(kk + 1, '0');
  final t = '${s.substring(0, s.length - kk)}.${s.substring(s.length - kk)}'.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return v < 0 ? '−$t' : t;
}

Q _median(List<int> v) {
  final s = [...v]..sort();
  final n = s.length;
  return n.isOdd ? qn(s[n ~/ 2]) : qn(s[n ~/ 2 - 1] + s[n ~/ 2], 2);
}

List<int> _modes(List<int> v) {
  final c = <int, int>{};
  for (final x in v) {
    c[x] = (c[x] ?? 0) + 1;
  }
  final m = c.values.reduce(max);
  return (c.keys.where((k) => c[k] == m).toList()..sort());
}

String _sorted(List<int> v) => _list(([...v]..sort()));

/// 「12이면」 · 「9면」.
String _myeon(int v) => '$v${m1Bat(v) ? '이면' : '면'}';

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Unknown(Random r) {
  if (r.nextBool()) {
    final n = rnd(r, 4, 7), m = rnd(r, 5, 15);
    final others = [for (var k = 0; k < n - 1; k++) rnd(r, max(1, m - 6), m + 6)];
    final int x = n * m - others.fold<int>(0, (a, b) => a + b);
    if (x < 1 || x > 40) return _lv2Unknown(r);
    final pos = rnd(r, 0, n - 1);
    final shown = <String>[for (final o in others) '$o']..insert(pos, 'x');
    return m1Num('자료 ${shown.join(', ')}의 평균이 $m일 때, x의 값은?', x,
        trig('평균이 $m이면 합은 $n × $m = ${yo(n * m)}. 나머지 합이 ${n * m - x}이니 x = ${n * m} − ${n * m - x} = ${yo(x)}.', '평균을 알면 먼저 (평균) × (개수) = (합)으로 바꿔요.', '평균은 합을 개수로 똑같이 나눈 값이라 평균 × 개수가 전체 합이에요.', '구한 값을 넣고 합을 개수로 나누어 주어진 평균이 나오는지 확인해요.'));
  }
  // 짝수 개 자료의 중앙값: x가 가운데 두 수 중 하나가 되게.
  final base = pickDistinct(r, 5, 1, 30)..sort();
  final x = rnd(r, base[2] + 1, base[3] + 6);
  final data = [...base, x]..sort();
  if (data.indexOf(x) != 3 || data.where((e) => e == x).length > 1) return _lv2Unknown(r);
  final med = qn(base[2] + x, 2);
  if (!qisInt(med)) return _lv2Unknown(r);
  final shuffled = [...base]..shuffle(r);
  final pos = rnd(r, 0, 5);
  final shown = <String>[for (final o in shuffled) '$o']..insert(pos, 'x');
  return m1Num('자료 ${shown.join(', ')}의 중앙값이 ${qs(med)}일 때, x의 값은?', x,
      trig('x를 뺀 값을 작은 것부터 늘어놓으면 ${yo(_sorted(base))}. 중앙값 ${m1I(qs(med))} ${base[2]}보다 크니 x는 ${base[2]} 다음인 넷째 자리에 와요. (${base[2]} + x) ÷ 2 = ${qs(med)}에서 x = ${yo(x)}.',
          '자료가 짝수 개이면 중앙값은 가운데 두 값의 평균이에요.', '짝수 개의 자료에는 한가운데 값이 없어서 가운데 두 값의 평균을 중앙값으로 약속해요.'));
}

ElemAdvancedItem _lv2MedMode(Random r) {
  final n = rnd(r, 6, 10);
  final m = rnd(r, 2, 20);
  final data = retry(() {
    final d = [for (var k = 0; k < n - 2; k++) rnd(r, 1, 25), m, m];
    return d..shuffle(r);
  }, (List<int> d) => _modes(d).length == 1 && qisInt(_median(d)));
  final med = _median(data), mode = _modes(data).first;
  final ans = med.$1 + mode;
  return m1Num('자료 ${_list(data)}의 중앙값과 최빈값의 합은?', ans,
      trig('작은 값부터 늘어놓으면 ${yo(_sorted(data))}. 중앙값은 ${qs(med)}, 가장 많이 나온 값인 최빈값은 $mode${m1Bat(mode) ? '이라' : '라'} 합은 ${yo(ans)}.',
          '중앙값은 반드시 크기순으로 늘어놓은 뒤에 찾아요.', '중앙값은 크기 순서로 정한 한가운데 값이라 늘어놓지 않으면 가운데가 의미가 없어요.'));
}

ElemAdvancedItem _lv2Rel(Random r) {
  final n = pick<int>(r, const [20, 25, 40, 50, 80, 100, 200]);
  final f = retry(() => rnd(r, 1, n ~/ 2), (int v) => true);
  final p = qn(f, n);
  if (r.nextBool()) {
    return m1Num('도수의 총합이 $n인 도수분포표에서 어떤 계급의 상대도수가 ${_dec(p)}일 때, 이 계급의 도수는?', f,
        trig('(도수) = (도수의 총합) × (상대도수) = $n × ${_dec(p)} = ${yo(f)}.', '상대도수 = {계급의 도수/도수의 총합}이에요.', '상대도수는 전체에 대한 비율이라 도수 = (도수의 총합) × (상대도수)로 되돌릴 수 있어요.'));
  }
  return m1Num('어떤 계급의 도수가 $f이고 상대도수가 ${_dec(p)}일 때, 도수의 총합은?', n,
      trig('(도수의 총합) = (도수) ÷ (상대도수) = $f ÷ ${_dec(p)} = ${yo(n)}.', '상대도수 = {계급의 도수/도수의 총합}이에요.', '상대도수는 전체에 대한 비율이라 도수 = (도수의 총합) × (상대도수)로 되돌릴 수 있어요.'));
}

const List<(String, String)> _stT = [
  ('최빈값은 두 개 이상일 수도 있다.', '가장 많이 나온 값이 여러 개면 최빈값도 여러 개예요.'),
  ('자료에 극단적인 값이 있으면 평균보다 중앙값이 대푯값으로 더 적절하다.', '평균은 극단적인 값에 크게 흔들리지만 중앙값은 그렇지 않아요.'),
  ('자료의 개수가 짝수이면 중앙값은 가운데 놓인 두 값의 평균이다.', '짝수 개면 가운데 값이 두 개라 그 평균이 중앙값이에요.'),
  ('상대도수의 총합은 항상 1이다.', '각 계급의 도수를 총합으로 나눈 값을 모두 더하면 1이에요.'),
  ('한 도수분포표에서 상대도수는 그 계급의 도수에 정비례한다.', '도수의 총합이 같으니 상대도수는 도수에 정비례해요.'),
];
const List<(String, String)> _stF = [
  ('중앙값은 항상 자료 안에 있는 값이다.', '자료가 짝수 개이면 가운데 두 값의 평균이라 자료에 없을 수 있어요.'),
  ('평균은 항상 중앙값보다 크다.', '1, 2, 9는 평균 4 > 중앙값 2이지만 1, 8, 9는 평균 6 < 중앙값 8이에요.'),
  ('최빈값은 항상 한 개이다.', '가장 많이 나온 값이 여러 개일 수 있어요.'),
  ('도수의 총합이 다른 두 집단은 도수로 비교하는 것이 적절하다.', '총합이 다르면 상대도수로 비교해야 해요.'),
  ('상대도수가 가장 큰 계급의 도수가 항상 가장 작다.', '한 도수분포표에서는 상대도수가 클수록 도수도 커요.'),
];

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final e = pick(r, t ? _stT.sublist(0, 3) : _stF.sublist(0, 3));
      return (text: e.$1, truth: t, why: e.$2);
    },
    (t) {
      final e = pick(r, t ? _stT.sublist(3) : _stF.sublist(3));
      return (text: e.$1, truth: t, why: e.$2);
    },
    (t) {
      final d = retry(() => [for (var k = 0; k < rnd(r, 5, 8); k++) rnd(r, 1, 20)], (List<int> v) => qisInt(_median(v)));
      final med = _median(d).$1;
      final v = t ? med : med + pick<int>(r, const [-2, -1, 1, 2]);
      return (text: '자료 ${_list(d)}의 중앙값은 $v이다.', truth: t, why: '크기순으로 늘어놓으면 ${_sorted(d)}이라 중앙값은 ${yo(med)}.');
    },
  ];
  return m1Hap('대푯값과 상대도수에 대하여', m1HapStmts(r, makers), '「항상」이 붙은 문장은 반례를 하나 만들어 봐요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final data = retry(() => (pickDistinct(r, 6, 1, 40)..shuffle(r)), (List<int> v) {
    final med = _median(v);
    final bad = qn(v[2] + v[3], 2);
    return qisInt(med) && !qeq(med, bad) && qisInt(bad);
  });
  final med = _median(data), bad = qn(data[2] + data[3], 2);
  final s = [...data]..sort();
  final good1 = '크기순으로 늘어놓으면 ${_list(s)}이고 가운데 두 값은 ${s[2]}, ${s[3]}이므로 중앙값은 ${qs(med)}이다. 따라서 답은 ${qs(med)}이다.';
  final good2 = '작은 쪽 세 개 ${s[0]}, ${s[1]}, ${m1Wa(s[2])} 큰 쪽 세 개 ${s[3]}, ${s[4]}, ${m1Ro(s[5])} 나누면 경계의 두 값 ${s[2]}, ${s[3]}의 평균이 중앙값 ${qs(med)}이다. 따라서 답은 ${qs(med)}이다.';
  final badS = '자료가 6개이므로 셋째와 넷째 값 ${data[2]}, ${data[3]}의 평균인 ${m1I(qs(bad))} 중앙값이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('자료 ${_list(data)}의 중앙값은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(med),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(med))}.' : '주어진 순서 그대로 가운데를 고르면 안 돼요. 크기순으로 늘어놓아야 해요. 바른 답은 ${yo(qs(med))}.', '중앙값은 늘 크기순 정렬부터예요.', '크기순으로 늘어놓지 않고 가운데를 고르면 순서상의 가운데가 아니라서 틀려요.'));
}

ElemAdvancedItem m1StatLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Unknown(r),
      1 => _lv2MedMode(r),
      2 => _lv2Rel(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Mean(Random r) {
  if (r.nextBool()) {
    final (m, n) = (rnd(r, 10, 30), rnd(r, 10, 30));
    final a = rnd(r, 50, 90), b = rnd(r, 50, 90);
    final tot = qn(m * a + n * b, m + n);
    if (!qisInt(tot) || a == b) return _lv3Mean(r);
    return m1Num('A반 학생 $m명의 수학 점수의 평균은 $a점, B반 학생 $n명의 수학 점수의 평균은 $b점일 때, 두 반 전체 학생의 수학 점수의 평균은 몇 점인가?', tot.$1,
        trig('두 반의 점수의 합은 $m × $a + $n × $b = ${m * a + n * b}이고 학생은 ${m + n}명이라 평균은 ${m * a + n * b} ÷ ${m + n} = ${tot.$1}점이에요.', '전체 평균은 평균끼리 더해 나누면 안 되고, 합을 다시 구해 전체 개수로 나눠요.', '평균은 합 ÷ 개수라서 두 반을 합칠 때는 합끼리, 개수끼리 더해야 해요. 인원이 많은 반 쪽으로 평균이 가까워져요.', '구한 값을 넣고 합을 개수로 나누어 주어진 평균이 나오는지 확인해요.'));
  }
  final n = rnd(r, 4, 12), a = rnd(r, 50, 90), d = pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  final b = a + d;
  final x = (n + 1) * b - n * a;
  if (x < 0 || x > 100) return _lv3Mean(r);
  return m1Num('학생 $n명의 점수의 평균이 $a점이었는데, 한 학생이 더 들어와 ${n + 1}명의 평균이 $b점이 되었다. 새로 들어온 학생의 점수는 몇 점인가?', x,
      trig('처음 합은 $n × $a = ${n * a}, 나중 합은 ${n + 1} × $b = ${yo((n + 1) * b)}. 새 학생의 점수는 ${(n + 1) * b} − ${n * a} = $x점이에요.', '평균 문제는 늘 합으로 바꿔서 비교해요.', '평균 자체는 더하거나 뺄 수 없지만 합은 더하고 뺄 수 있어서, 합으로 바꾸면 바뀐 양을 바로 알 수 있어요.'));
}

ElemAdvancedItem _lv3MedianX(Random r) {
  // 홀수 개 자료(x 포함 5개 또는 7개): 중앙값이 m이 되는 자연수 x의 개수(상한 있는 범위).
  final k = pick<int>(r, const [5, 7]);
  final base = pickDistinct(r, k - 1, 1, 30)..sort();
  final mid = k ~/ 2; // 0부터 센 중앙 위치
  // 중앙값이 base[mid - 1]이 되는 x는 x ≤ base[mid - 1]... 여기서는 중앙값이 x 자신이 되는 경우의 수를 묻는다.
  final lo = base[mid - 1], hi = base[mid];
  final cnt = hi - lo - 1;
  if (cnt < 1) return _lv3MedianX(r);
  final shown = <String>[for (final o in ([...base]..shuffle(r))) '$o']..insert(rnd(r, 0, k - 1), 'x');
  return m1Num('$k개의 자료 ${shown.join(', ')}의 중앙값이 x이고 x가 나머지 값과 모두 다를 때, 가능한 자연수 x의 개수는?', cnt,
      trig('x를 뺀 자료를 늘어놓으면 ${yo(_list(base))}. x가 한가운데 오려면 $lo < x < ${m1Eul(hi)} 만족해야 하니 x는 ${lo + 1}부터 ${hi - 1}까지 $cnt개예요.', '중앙값이 x 자신이면 x는 가운데 두 값 사이에 놓여야 해요.', 'x가 중앙값이 되려면 크기순으로 x가 한가운데 자리에 와야 해서 x 앞뒤 값의 개수가 같아야 해요.'));
}

ElemAdvancedItem _lv3Table(Random r) {
  final n = pick<int>(r, const [20, 25, 40, 50]);
  final a = retry(() => rnd(r, 2, n ~/ 2), (int v) => true);
  final p = qn(a, n);
  // 나머지 네 계급의 도수(합 n − a).
  final rest = n - a;
  final cuts = (pickDistinct(r, 3, 1, rest - 1)..sort());
  final fs = [cuts[0], cuts[1] - cuts[0], cuts[2] - cuts[1], rest - cuts[2]];
  final pos = rnd(r, 0, 4);
  final shown = <String>[for (final f in fs) '$f']..insert(pos, 'A');
  final lows = [for (var k = 0; k < 5; k++) 50 + 10 * k];
  final cls = '${lows[pos]}점 이상 ${lows[pos] + 10}점 미만';
  return m1Num('학생들의 점수를 50점부터 10점 간격으로 나눈 도수분포표에서 다섯 계급의 도수가 차례로 ${shown.join(', ')}이고, $cls인 계급의 상대도수가 ${_dec(p)}일 때, A의 값은?', a,
      trig('도수의 총합을 N이라 하면 A = ${_dec(p)} × N이고 N = $rest + A예요. A = ${_dec(p)} × ($rest + A)를 풀면 A = $a이고 총합은 ${yo(n)}.', '총합을 모를 때는 총합을 문자로 두고 상대도수의 정의로 식을 세워요.', '상대도수 = 도수 ÷ 총합이라서 총합을 N으로 두면 모든 도수를 N으로 나타내 식을 세울 수 있어요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final m = rnd(r, 5, 20), c = rnd(r, 2, 9);
      final v = t ? m + c : pick(r, [m, m * c, m + 2 * c]);
      return (text: '평균이 $m인 자료의 각 값에 ${m1Eul(c)} 더한 자료의 평균은 $v이다.', truth: t, why: '모든 값에 $c씩 더하면 평균도 $c만큼 커져서 ${yo(m + c)}.');
    },
    (t) {
      final m = rnd(r, 5, 20), k = rnd(r, 2, 5);
      final v = t ? m * k : pick(r, [m + k, m, m * k + k]);
      return (text: '중앙값이 $m인 자료의 각 값을 $k배 한 자료의 중앙값은 $v이다.', truth: t, why: '모든 값을 $k배 해도 크기 순서는 그대로라 중앙값도 $k배인 ${yo(m * k)}.');
    },
    (t) {
      final m = rnd(r, 3, 20), c = rnd(r, 2, 9);
      final v = t ? m + c : m;
      return (text: '최빈값이 $m인 자료의 각 값에 ${m1Eul(c)} 더한 자료의 최빈값은 $v이다.', truth: t, why: '가장 많이 나온 값도 $c만큼 커지니 최빈값은 ${yo(m + c)}.');
    },
    (t) {
      final n = pick<int>(r, const [20, 25, 40, 50]), f = rnd(r, 2, n ~/ 2);
      final real = qn(f, n);
      final shownQ = t ? real : qadd(real, qn(pick<int>(r, const [-1, 1]), n));
      return (text: '도수의 총합이 $n이고 도수가 $f인 계급의 상대도수는 ${_dec(shownQ)}이다.', truth: t, why: '$f ÷ $n = ${yo(_dec(real))}.');
    },
  ];
  return m1Hap('자료와 대푯값에 대하여', m1HapStmts(r, makers), '모든 값에 같은 수를 더하거나 곱하면 대푯값도 똑같이 바뀌어요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (m, n) = (rnd(r, 10, 30), rnd(r, 10, 30));
  final a = rnd(r, 50, 90), b = rnd(r, 50, 90);
  final tot = qn(m * a + n * b, m + n), bad = qn(a + b, 2);
  if (!qisInt(tot) || !qisInt(bad) || m == n || a == b || qeq(tot, bad)) return _lv3Compare(r);
  final good1 = '두 반의 점수의 합은 $m × $a + $n × $b = ${m * a + n * b}이고 전체 학생은 ${m + n}명이므로 평균은 ${tot.$1}점이다. 따라서 답은 ${tot.$1}이다.';
  final good2 = 'B반 평균은 A반보다 ${(b - a).abs()}점 ${b > a ? '높으므로' : '낮으므로'} 전체 평균은 $a + ${pn(b - a)} × ${qs(qn(n, m + n))} = ${tot.$1}점이다. 따라서 답은 ${tot.$1}이다.';
  final badS = '두 반의 평균의 평균을 구하면 ($a + $b) ÷ 2 = ${bad.$1}점이다. 따라서 답은 ${bad.$1}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('A반 학생 $m명의 수학 점수의 평균은 $a점, B반 학생 $n명의 수학 점수의 평균은 $b점일 때, 두 반 전체 학생의 수학 점수의 평균은 몇 점인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '${tot.$1}',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${tot.$1}점이에요.' : '두 반의 학생 수가 달라서 평균끼리의 평균은 전체 평균이 아니에요. 바른 답은 ${tot.$1}점이에요.', '학생 수가 다르면 합을 다시 구해요.', '평균끼리 그냥 평균 내면 인원이 다른 두 반을 같은 무게로 계산하게 되어서 틀려요.'));
}

ElemAdvancedItem m1StatLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Mean(r),
      1 => _lv3MedianX(r),
      2 => _lv3Table(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Chain(Random r) {
  switch (rnd(r, 0, 1)) {
    case 0:
      final k = rnd(r, 3, 5), m = rnd(r, 4, 15), j = rnd(r, 2, 3), n = rnd(r, 4, 15);
      final ans = (k + j) * n - k * m;
      if (ans <= 0) return _lv4Chain(r);
      final names = ['a', 'b', 'c', 'd', 'e'].sublist(0, k);
      final extra = ['x', 'y', 'z'].sublist(0, j);
      return m1Num('${names.join(', ')}의 평균이 $m이고, ${[...names, ...extra].join(', ')}의 평균이 $n일 때, ${extra.join(' + ')}의 값은?', ans,
          trig('${names.join(' + ')} = $k × $m = ${k * m}, 전체 합은 ${k + j} × $n = ${yo((k + j) * n)}. ${extra.join(' + ')} = ${(k + j) * n} − ${k * m} = ${yo(ans)}.', '평균이 여러 개 나오면 모두 합으로 바꿔 빼요.', '평균 식마다 합의 식으로 바꾸면 겹치는 합을 빼서 원하는 값들의 합만 남길 수 있어요.', '구한 값을 넣고 합을 개수로 나누어 주어진 평균이 나오는지 확인해요.'));
    default:
      final m = rnd(r, 3, 20), p = rnd(r, 2, 5), q = rnd(r, 1, 9);
      return m1Num('네 수 a, b, c, d의 평균이 $m일 때, ${p}a + $q, ${p}b + $q, ${p}c + $q, ${p}d + $q의 평균은?', p * m + q,
          trig('합은 $p(a + b + c + d) + 4 × $q = $p × ${4 * m} + ${4 * q}이고 4로 나누면 $p × $m + $q = ${yo(p * m + q)}.', '모든 값에 p배 하고 q를 더하면 평균도 p배 하고 q를 더해요.', '모든 값을 p배 하면 합도 p배, q를 더하면 합이 (개수) × q만큼 늘어서 평균은 p배 하고 q를 더한 값이에요.'));
  }
}

ElemAdvancedItem _lv4MedianValues(Random r) {
  // 자연수 x를 더한 짝수 개 자료(x 포함)의 중앙값이 될 수 있는 값의 개수.
  final k = pick<int>(r, const [5, 7]); // x를 뺀 개수 → 전체 k + 1개(짝수)
  final base = pickDistinct(r, k, 1, 30)..sort();
  final vals = <Q>{};
  for (var x = 1; x <= 60; x++) {
    vals.add(_median([...base, x]));
  }
  final ans = vals.length;
  final mid = k ~/ 2;
  return m1Num('자료 ${_list(([...base]..shuffle(r)))}에 자연수 x를 하나 더 넣은 자료의 중앙값이 될 수 있는 서로 다른 값의 개수는?', ans,
      trig('늘어놓으면 ${yo(_list(base))}. x ≤ ${_myeon(base[mid - 1])} 중앙값은 (${base[mid - 1]} + ${base[mid]}) ÷ 2, x ≥ ${_myeon(base[mid + 1])} (${base[mid]} + ${base[mid + 1]}) ÷ 2, 그 사이이면 (${base[mid]} + x) ÷ 2라서 x = ${base[mid - 1] + 1}, …, ${base[mid + 1] - 1}마다 값이 달라져요. 모두 $ans가지예요.',
          '새 값 x가 어디에 들어가느냐에 따라 가운데 두 값이 바뀌어요. 경계에서 경우를 나눠요.', '자료 하나가 늘면 가운데 자리가 바뀌는데, x가 어느 구간에 들어가느냐에 따라 가운데 두 값이 달라져요.'));
}

const List<(int, int)> _pairs = [(20, 20), (25, 25), (50, 50), (40, 40), (10, 40), (40, 10), (20, 80), (80, 20)];

ElemAdvancedItem _lv4Merge(Random r, {bool unequal = false}) {
  final (n1, n2) = pick(r, unequal ? _pairs.where((p) => p.$1 != p.$2).toList() : _pairs);
  final c1 = rnd(r, 1, n1 ~/ 2), c2 = rnd(r, 1, n2 ~/ 2);
  return _mergeItem(r, n1, n2, c1, c2);
}

ElemAdvancedItem _mergeItem(Random r, int n1, int n2, int c1, int c2) {
  final p1 = qn(c1, n1), p2 = qn(c2, n2), all = qn(c1 + c2, n1 + n2);
  final wrong = <Q>[qn(p1.$1 * p2.$2 + p2.$1 * p1.$2, 2 * p1.$2 * p2.$2), qadd(p1, p2), qn(c1 + c2, 100), qn(c1 + c2 + 1, n1 + n2), qn(c1 + c2 - 1, n1 + n2)];
  final ws = <String>{};
  for (final w in wrong) {
    if (w.$1 > 0 && !qeq(w, all) && qcmp(w, qn(1)) < 0) {
      try {
        ws.add(_dec(w));
      } catch (_) {}
    }
  }
  var t = 2;
  while (ws.length < 4) {
    final w = qn(c1 + c2 + t, n1 + n2);
    if (qcmp(w, qn(1)) < 0) ws.add(_dec(w));
    t++;
  }
  return m1Choice(r, 'A반 $n1명, B반 $n2명의 기록을 조사한 도수분포표에서 어떤 계급의 상대도수가 A반은 ${_dec(p1)}, B반은 ${_dec(p2)}이다. 두 반 전체에서 이 계급의 상대도수는?', _dec(all), ws.take(4),
      trig('이 계급의 도수는 A반 $n1 × ${_dec(p1)} = $c1명, B반 $n2 × ${_dec(p2)} = $c2명이에요. 전체 상대도수는 ${c1 + c2} ÷ ${n1 + n2} = ${yo(_dec(all))}.',
          '상대도수는 그대로 더하거나 평균 내면 안 돼요. 도수로 되돌려 합친 뒤 다시 나눠요.', '상대도수는 각 집단의 총합을 기준으로 한 비율이라 기준이 달라요. 도수로 바꿔 더해야 같은 기준이 돼요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final n = pick<int>(r, const [20, 25, 40, 50]);
  final fs = retry(() {
    final cuts = (pickDistinct(r, 4, 1, n - 1)..sort());
    return [cuts[0], cuts[1] - cuts[0], cuts[2] - cuts[1], cuts[3] - cuts[2], n - cuts[3]];
  }, (List<int> f) => f.where((v) => v == f.reduce(max)).length == 1);
  final lows = [50, 60, 70, 80, 90];
  String cls(int k) => '${lows[k]}점 이상 ${lows[k] + 10}점 미만';
  // 중앙값이 속하는 계급(총합 n이 짝수면 n/2번째와 n/2+1번째가 같은 계급일 때만 출제).
  int classOf(int idx) {
    var acc = 0;
    for (var k = 0; k < 5; k++) {
      acc += fs[k];
      if (idx <= acc) return k;
    }
    return 4;
  }

  final kinds = [0, 1, 2, 3]..shuffle(r);
  var next = 0;
  HapStmt mk(bool t) {
    final kind = kinds[next++];
    switch (kind) {
      case 0:
        final top = fs.indexOf(fs.reduce(max));
        final real = qn(fs[top], n);
        final v = t ? real : qadd(real, qn(fs[top] > 1 ? pick<int>(r, const [-1, 1]) : 1, n));
        return (text: '도수가 가장 큰 계급의 상대도수는 ${_dec(v)}이다.', truth: t, why: '도수가 가장 큰 계급은 ${cls(top)}이고 ${fs[top]} ÷ $n = ${yo(_dec(real))}.');
      case 1:
        final k = rnd(r, 1, 4);
        final c = [for (var j = k; j < 5; j++) fs[j]].fold<int>(0, (a, b) => a + b);
        final real = qn(100 * c, n);
        if (!qisInt(real)) {
          final v = t ? c : c + (c > 1 ? -1 : 1);
          return (text: '${lows[k]}점 이상인 학생은 $v명이다.', truth: t, why: '${lows[k]}점 이상인 계급의 도수를 더하면 $c명이에요.');
        }
        final v = t ? real.$1 : real.$1 + (real.$1 >= 50 ? -10 : 10);
        return (text: '${lows[k]}점 이상인 학생은 전체의 $v %이다.', truth: t, why: '${lows[k]}점 이상은 $c명이라 $c ÷ $n × 100 = ${real.$1} %예요.');
      case 2:
        final a = classOf((n + 1) ~/ 2), b = classOf(n ~/ 2 + 1);
        if (a != b) {
          final k = rnd(r, 1, 4);
          final c = [for (var j = 0; j < k; j++) fs[j]].fold<int>(0, (x, y) => x + y);
          final v = t ? c : c + (c > 1 ? -1 : 1);
          return (text: '${lows[k]}점 미만인 학생은 $v명이다.', truth: t, why: '${lows[k]}점 미만인 계급의 도수를 더하면 $c명이에요.');
        }
        final k = t ? a : retry(() => rnd(r, 0, 4), (int v) => v != a);
        return (text: '중앙값이 속하는 계급은 ${cls(k)}이다.', truth: t, why: '작은 쪽부터 도수를 누적하면 가운데 학생은 ${cls(a)}인 계급에 있어요.');
      default:
        final real = 10 * n;
        final v = t ? real : pick(r, [n, 5 * n, 100 * n]);
        return (text: '히스토그램의 각 직사각형의 넓이의 합은 $v이다.', truth: t, why: '(계급의 크기) × (도수의 총합) = 10 × $n = ${yo(real)}.');
    }
  }

  return m1Hap('학생 $n명의 점수를 조사하여 ${[for (var k = 0; k < 5; k++) cls(k)].join(', ')}인 계급의 도수를 차례로 나타내면 ${_list(fs)}이다. 이 자료에 대하여', m1HapStmts(r, [mk, mk, mk]),
      '도수분포표는 누적 도수와 상대도수로 바꿔 읽으면 대부분의 문장을 바로 확인할 수 있어요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (n1, n2) = pick(r, _pairs.where((p) => p.$1 != p.$2).toList());
  final c1 = rnd(r, 1, n1 ~/ 2), c2 = rnd(r, 1, n2 ~/ 2);
  final p1 = qn(c1, n1), p2 = qn(c2, n2), all = qn(c1 + c2, n1 + n2);
  final bad = qn(p1.$1 * p2.$2 + p2.$1 * p1.$2, 2 * p1.$2 * p2.$2);
  if (qeq(bad, all)) return _lv4Compare(r);
  String d(Q q) => _dec(q);
  final good1 = '이 계급의 도수는 A반 $c1명, B반 $c2명이므로 전체 상대도수는 ${c1 + c2} ÷ ${n1 + n2} = ${d(all)}이다. 따라서 답은 ${d(all)}이다.';
  final good2 = '전체 상대도수는 두 상대도수에 각 반이 전체에서 차지하는 비율을 곱해 더한 ${d(p1)} × ${qs(qn(n1, n1 + n2))} + ${d(p2)} × ${qs(qn(n2, n1 + n2))} = ${d(all)}이다. 따라서 답은 ${d(all)}이다.';
  final badS = '두 상대도수의 평균을 구하면 (${d(p1)} + ${d(p2)}) ÷ 2 = ${d(bad)}이다. 따라서 답은 ${d(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('A반 $n1명, B반 $n2명의 기록을 조사한 도수분포표에서 어떤 계급의 상대도수가 A반은 ${d(p1)}, B반은 ${d(p2)}이다. 두 반 전체에서 이 계급의 상대도수는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, d(all),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(d(all))}.' : '두 반의 학생 수가 달라서 상대도수의 평균은 전체 상대도수가 아니에요. 바른 답은 ${yo(d(all))}.', '상대도수를 합칠 때는 도수로 되돌려요.', '인원이 다른 두 집단의 상대도수를 평균 내면 기준이 섞여서 틀려요.'));
}

ElemAdvancedItem m1StatLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Chain(r),
      1 => _lv4MedianValues(r),
      2 => _lv4Merge(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1StatLadder = ElemAdvancedLadder(
  unitId: 'm1-stat',
  treeId: '중1-통계-04',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '대푯값과 미지수 · 상대도수',
      summary: '평균 · 중앙값에서 미지수를 구하고, 중앙값 · 최빈값을 정확히 찾고, 상대도수와 도수 · 총합을 오가요.',
      typeTitles: const ['평균 · 중앙값과 미지수', '중앙값과 최빈값', '상대도수와 도수', '〈보기〉 대푯값', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m1StatLv2,
      guideSource: m1StatGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '전체 평균 · 중앙값의 조건 · 도수분포표의 빈칸',
      summary: '두 집단을 합친 평균을 구하고, 중앙값이 되는 미지수의 범위를 따지고, 상대도수로 도수분포표의 빈칸을 채워요.',
      typeTitles: const ['전체 평균', '중앙값과 미지수의 범위', '도수분포표의 빈칸', '〈보기〉 자료의 변환', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m1StatLv3,
      guideSource: m1StatGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '평균의 연결 · 가능한 중앙값 · 합친 상대도수',
      summary: '여러 평균을 합으로 이어 붙이고, 새 값이 들어갈 때 중앙값이 될 수 있는 값을 세고, 두 집단의 상대도수를 도수로 되돌려 합쳐요.',
      typeTitles: const ['평균의 연결', '가능한 중앙값', '합친 상대도수', '〈보기〉 도수분포표 읽기', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m1StatLv4,
      guideSource: m1StatGuideLv4,
    ),
  ],
);
