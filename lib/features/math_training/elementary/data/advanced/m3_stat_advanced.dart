/// 중3 「통계」(대단원 `m3-stat`, 저장 기준 `중3-통계-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 평균이 주어질 때 중앙값, 분산, 편차로 표준편차, 〈보기〉(최빈값 · 편차의 합 · 중앙값), 풀이 비교(짝수 개 자료의 중앙값).
/// - Lv 3 심화: 제곱의 평균, 변량을 바꾼 자료의 평균과 표준편차, 사분위수 범위, 〈보기〉(바꾼 분산 · 사분위수 범위 · 제곱의 평균), 풀이 비교(ax + b의 분산).
/// - Lv 4 최상위: 두 집단을 합친 분산, 평균 · 분산으로 a² + b², 산점도 순서쌍으로 비율, 〈보기〉(상관관계 · 합친 평균 · 분산의 성질), 풀이 비교(두 집단을 합친 평균).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_stat_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

Sd _q(int n, [int d = 1]) => Sd(qn(n, d));

String _list(List<Object> xs) => xs.join(', ');

/// 크기순 정렬한 자료의 중앙값(유리수).
Q _med(List<int> xs) {
  final s = [...xs]..sort();
  final n = s.length;
  return n.isOdd ? qn(s[n ~/ 2]) : qn(s[n ~/ 2 - 1] + s[n ~/ 2], 2);
}

/// 사분위수(중앙값을 뺀 아래 · 위 절반의 중앙값).
(Q, Q) _quart(List<int> xs) {
  final s = [...xs]..sort();
  final n = s.length, h = n ~/ 2;
  return (_med(s.sublist(0, h)), _med(s.sublist(n.isOdd ? h + 1 : h)));
}

/// 분산(유리수).
Q _var(List<int> xs) {
  final n = xs.length, sum = xs.reduce((a, b) => a + b);
  final ss = xs.map((x) => x * x).reduce((a, b) => a + b);
  return qsub(qn(ss, n), qmul(qn(sum, n), qn(sum, n)));
}

String _qt(Q v) => m3Sd(Sd(v));

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Median(Random r) {
  final xs = retry(() => List.generate(6, (_) => rnd(r, 1, 20)), (List<int> v) => v.reduce((a, b) => a + b) % 6 == 0 && v.toSet().length >= 5);
  final hide = rnd(r, 0, 5), m = xs.reduce((a, b) => a + b) ~/ 6, x = xs[hide];
  final shown = [for (var i = 0; i < 6; i++) i == hide ? 'x' : '${xs[i]}'];
  final v = Sd(_med(xs)), s = [...xs]..sort();
  return m3Ans(r, '자료 ${_list(shown)}의 평균이 $m일 때, 이 자료의 중앙값은?', v, [_q(m), Sd(qn(s[2] + s[3] + 1, 2)), _q(x), _q(s[2])].where((w) => !w.eq(v)).toList(),
      trig('평균이 ${m3Raseo(m)} 합은 ${6 * m}이고 x = ${m3Yo(x)}. 크기순으로 나열하면 ${_list(s)}이라서 중앙값은 (${s[2]} + ${s[3]}) ÷ 2 = ${m3Yo(m3Sd(v))}.'.replaceFirst('${_list(s)}이라서', m3Raseo(_list(s))), '모르는 변량은 (평균) × (개수)로 합을 구해 찾고, 중앙값은 크기순으로 나열한 뒤 구해요.', '평균은 합을 똑같이 나눈 값이라 평균 × 개수가 합이고, 중앙값은 순서로 정해지니 먼저 정렬해요.'));
}

ElemAdvancedItem _lv2Var(Random r) {
  final xs = retry(() => List.generate(5, (_) => rnd(r, 1, 15)), (List<int> v) => v.reduce((a, b) => a + b) % 5 == 0 && v.toSet().length >= 4);
  final m = xs.reduce((a, b) => a + b) ~/ 5, dv = xs.map((x) => x - m).toList(), v = Sd(_var(xs));
  final ss = dv.map((d) => d * d).reduce((a, b) => a + b);
  return m3Ans(r, '자료 ${_list(xs)}의 분산은?', v, [Sd(qn(ss, 4)), Sd(qn(ss)), Sd(qn(0), qn(1), ss).isRational ? _q(ss + 1, 5) : Sd(qn(0), qn(1, 5), ss * 5)].where((w) => !w.eq(v)).toList(),
      trig('평균은 ${m3Yo(m)}. 편차는 ${_list(dv.map(mn).toList())}이고 편차의 제곱의 합은 ${m3Yo(ss)}. 분산은 $ss ÷ 5 = ${m3Yo(m3Sd(v))}.', '분산은 (편차의 제곱의 합) ÷ (변량의 개수)예요.', '편차를 그냥 더하면 0이 되어 퍼진 정도를 잴 수 없어서, 제곱해 모두 양수로 만든 뒤 평균을 내요.', '편차의 합이 0인지 보면 평균을 바르게 구했는지 확인할 수 있어요.'));
}

ElemAdvancedItem _lv2Sd(Random r) {
  final ds = retry(() => List.generate(4, (_) => rnd(r, -5, 5)), (List<int> v) {
    final x = -v.reduce((a, b) => a + b);
    return x.abs() <= 6 && x != 0;
  });
  final x = -ds.reduce((a, b) => a + b), all = [...ds, x], ss = all.map((d) => d * d).reduce((a, b) => a + b);
  final v = Sd(qn(0), qn(1, 5), ss * 5);
  final shown = [...ds.map(mn), 'x'];
  return m3Ans(r, '어떤 자료의 편차가 차례로 ${_list(shown)}일 때, 이 자료의 표준편차는?', v, [Sd(qn(ss, 5)), Sd(qn(0), qn(1, 4), ss * 4), Sd(qn(0), qn(1), ss)].where((w) => !w.eq(v)).toList(),
      trig('편차의 합은 0이라서 x = ${m3Yo(mn(x))}. 편차의 제곱의 합은 $ss, 분산은 ${m3Raseo(_qt(qn(ss, 5)))} 표준편차는 ${m3Yo(m3Sd(v))}.', '편차의 합은 언제나 0이에요. 표준편차는 분산의 음이 아닌 제곱근이에요.', '편차는 평균보다 큰 쪽과 작은 쪽이 정확히 지워져서 합이 0이고, 분산은 제곱한 단위라 제곱근을 씌워 원래 단위로 돌려요.', '편차의 합이 0인지 보면 평균을 바르게 구했는지 확인할 수 있어요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt mode(bool t) {
    final base = retry(() => List.generate(6, (_) => rnd(r, 1, 9)), (List<int> v) {
      final c = <int, int>{};
      for (final x in v) {
        c[x] = (c[x] ?? 0) + 1;
      }
      final mx = c.values.reduce(max);
      return mx >= 2 && c.values.where((e) => e == mx).length == 1;
    });
    final c = <int, int>{};
    for (final x in base) {
      c[x] = (c[x] ?? 0) + 1;
    }
    final mo = c.entries.firstWhere((e) => e.value == c.values.reduce(max)).key;
    final other = base.firstWhere((e) => e != mo);
    return (text: '자료 ${_list(base)}의 최빈값은 ${t ? mo : other}이다.', truth: t, why: '가장 많이 나타나는 값은 ${m3Yo(mo)}');
  }

  HapStmt dev(bool t) => (text: t ? '어떤 자료에서 편차의 합은 항상 0이다.' : '어떤 자료에서 편차의 합은 항상 평균과 같다.', truth: t, why: '평균보다 큰 만큼과 작은 만큼이 같아서 편차의 합은 항상 0이에요');

  HapStmt med(bool t) {
    final xs = retry(() => List.generate(7, (_) => rnd(r, 1, 20)), (List<int> v) => v.toSet().length == 7 && v[3] != _med(v).$1);
    final md = _med(xs).$1;
    return (text: '자료 ${_list(xs)}의 중앙값은 ${t ? md : xs[3]}이다.', truth: t, why: '크기순으로 나열하면 네 번째 값이 ${m3Yo(md)}');
  }

  return m1Hap('대푯값과 산포도에 대하여', m3Uniq(r, [mode, dev, med]), '중앙값은 크기순으로 나열한 뒤 구하고, 편차의 합은 항상 0이에요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final xs = retry(() => List.generate(6, (_) => rnd(r, 1, 30)), (List<int> v) => v.toSet().length == 6 && !qeq(qn(v[2] + v[3], 2), _med(v)));
  final s = [...xs]..sort(), v = _qt(_med(xs)), bad = _qt(qn(xs[2] + xs[3], 2)), sd = [...s.reversed];
  return m3Compare(
      r,
      '자료 ${_list(xs)}의 중앙값은?',
      '크기순으로 나열하면 ${_list(s)}이고 가운데 두 값 ${s[2]}, ${m3Eun(s[3])} 평균이므로 중앙값은 $v이다. 따라서 답은 $v이다.'.replaceFirst('${m3Eun(s[3])} 평균', '${s[3]}의 평균'),
      '큰 수부터 나열하면 ${_list(sd)}이고 세 번째와 네 번째 값의 평균을 구한다. 따라서 답은 $v이다.',
      '변량이 6개이므로 세 번째 값 ${xs[2]}와 네 번째 값 ${xs[3]}의 평균을 구한다. 따라서 답은 $bad이다.'.replaceFirst('${xs[2]}와', m3Wa(xs[2])),
      v,
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : '중앙값은 크기순으로 나열한 뒤의 가운데 값이에요. 적힌 순서 그대로 고르면 안 돼요. 바른 답은 ${m3Yo(v)}.', '중앙값을 구하기 전에 반드시 크기순으로 나열해요.', '중앙값은 크기 순서의 가운데라서 늘어놓지 않으면 가운데를 고를 수 없어요.'));
}

ElemAdvancedItem m3StatLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Median(r),
      1 => _lv2Var(r),
      2 => _lv2Sd(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Squares(Random r) {
  final m = rnd(r, 2, 12), v = rnd(r, 1, 16), ans = v + m * m;
  return m1Num('다섯 개의 변량 a, b, c, d, e의 평균이 $m이고 분산이 $v일 때, a², b², c², d², e²의 평균은?', ans,
      trig('분산 = (제곱의 평균) − (평균)²이라서 제곱의 평균은 $v + $m² = ${m3Yo(ans)}.', '분산은 「제곱의 평균 − 평균의 제곱」으로도 구할 수 있어요.', '(x − m)²의 평균을 전개하면 x²의 평균 − 2m × m + m²이 되어 (제곱의 평균) − (평균)²이 나와요.', '편차의 합이 0인지 보면 평균을 바르게 구했는지 확인할 수 있어요.'));
}

ElemAdvancedItem _lv3Trans(Random r) {
  final m = rnd(r, 2, 12), s = rnd(r, 1, 6), a = retry(() => rnd(r, -4, 5), (int v) => v != 0 && v != 1), b = rnd(r, -6, 6);
  final v = a * m + b + a.abs() * s;
  final lin = '${a == -1 ? '−' : mn(a)}x${b == 0 ? '' : ' ${b > 0 ? '+' : '−'} ${b.abs()}'}';
  return m1IntChoice(r, '변량 x₁, x₂, …, x₁₀의 평균이 $m, 표준편차가 $s일 때, 변량 ${lin.replaceAll('x', 'x₁')}, ${lin.replaceAll('x', 'x₂')}, …, ${lin.replaceAll('x', 'x₁₀')}의 평균과 표준편차의 합은?', v, [a * m + b + a * s, a * m + a.abs() * s, a * m + b + a * a * s],
      trig('평균은 ${a == -1 ? '−' : mn(a)} × $m${b == 0 ? '' : ' ${b > 0 ? '+' : '−'} ${b.abs()}'} = ${mn(a * m + b)}, 표준편차는 |${mn(a)}| × $s = ${m3Raseo(a.abs() * s)} 합은 ${m3Yo(mn(v))}.'.replaceFirst('− × ', '−1 × '), '모든 변량에 a를 곱하고 b를 더하면 평균은 a × (평균) + b, 표준편차는 |a| × (표준편차)예요.', '모든 값에 b를 더하면 평균도 b만큼 커져서 편차는 그대로이고, a를 곱하면 편차가 a배라서 표준편차는 |a|배예요.'));
}

ElemAdvancedItem _lv3Iqr(Random r) {
  final n = pick(r, const [7, 8, 9, 10, 11]);
  final xs = retry(() => List.generate(n, (_) => rnd(r, 1, 40)), (List<int> v) => v.toSet().length == n);
  final (q1, q3) = _quart(xs);
  final v = Sd(qsub(q3, q1)), s = [...xs]..sort();
  return m3Ans(r, '자료 ${_list(xs)}의 사분위수 범위는?', v, [Sd.i(s.last - s.first), Sd(qsub(q3, _med(xs))), Sd(qadd(qsub(q3, q1), qn(1)))].where((w) => !w.eq(v)).toList(),
      trig('크기순으로 나열하면 ${m3Yo(_list(s))}. 중앙값으로 나눈 아래쪽 절반의 중앙값이 제1사분위수 ${_qt(q1)}, 위쪽 절반의 중앙값이 제3사분위수 ${m3Raseo(_qt(q3))} 사분위수 범위는 ${m3Yo(m3Sd(v))}.', '${n.isOdd ? '변량이 홀수 개이면 중앙값을 빼고' : '변량이 짝수 개이면 앞쪽 · 뒤쪽 절반으로'} 나눠서 각 절반의 중앙값을 구해요.', '사분위수는 자료를 크기순으로 네 부분으로 나누는 값이라, 중앙값으로 반을 나눈 뒤 각 절반의 중앙값을 구해요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt tv(bool t) {
    final v = rnd(r, 1, 9), a = rnd(r, 2, 5);
    final b = retry(() => rnd(r, 1, 9), (int x) => a * v + x != a * a * v); // 틀린 값이 우연히 맞지 않게
    return (text: '분산이 $v인 자료의 모든 변량을 $a배 하고 $b를 더하면 분산은 ${t ? a * a * v : a * v + b}이다.'.replaceFirst('$b를', m3Eul(b)), truth: t, why: '분산은 $a² × $v = ${m3Raseo(a * a * v)} 더한 수와 관계없어요');
  }

  HapStmt iqr(bool t) {
    final xs = retry(() => List.generate(7, (_) => rnd(r, 1, 30)), (List<int> v) => v.toSet().length == 7);
    final (q1, q3) = _quart(xs);
    final v = qsub(q3, q1), s = [...xs]..sort();
    final w = t ? v : qn(s.last - s.first);
    return (text: '자료 ${_list(xs)}의 사분위수 범위는 ${_qt(w)}이다.', truth: qeq(w, v), why: '제3사분위수 ${_qt(q3)}에서 제1사분위수 ${m3Eul(_qt(q1))} 빼면 ${m3Yo(_qt(v))}');
  }

  HapStmt sq(bool t) {
    final m = rnd(r, 2, 9), v = rnd(r, 1, 9);
    return (text: '평균이 $m, 분산이 $v인 자료에서 각 변량의 제곱의 평균은 ${t ? v + m * m : v + m}이다.', truth: t, why: '$v + $m² = ${m3Yo(v + m * m)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [tv, iqr, sq]), '곱한 수는 분산에 제곱으로, 더한 수는 분산에 영향을 주지 않아요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final v = rnd(r, 2, 12), a = rnd(r, 2, 5);
  final b = retry(() => rnd(r, 1, 9), (int x) => a * v + x != a * a * v); // 틀린 풀이가 우연히 맞지 않게
  final ans = a * a * v, bad = a * v + b;
  return m3Compare(
      r,
      '분산이 $v인 자료의 모든 변량 x에 대하여 ${a}x + $b의 분산은?',
      '모든 변량을 $a배 하면 편차도 $a배가 되므로 편차의 제곱은 ${a * a}배가 된다. 따라서 답은 $ans이다.',
      '표준편차는 ${m3Sd(Sd(qn(0), qn(1), v))}의 $a배이고 분산은 그 제곱이다. 따라서 답은 $ans이다.'.replaceFirst('${m3Sd(Sd(qn(0), qn(1), v))}의', '${m3Sd(Sd(qn(0), qn(1), v))}의'),
      '변량을 $a배 하고 ${m3Eul(b)} 더했으므로 분산도 $a배 하고 ${m3Eul(b)} 더한다. 따라서 답은 $bad이다.',
      '$ans',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(ans)}.' : '분산은 곱한 수의 제곱배가 되고 더한 수는 영향을 주지 않아요. 바른 답은 ${m3Yo(ans)}.', 'ax + b에서 평균은 a배 + b, 분산은 a²배, 표준편차는 |a|배예요.', '분산은 편차의 제곱의 평균이라 편차가 a배가 되면 a²배가 되고, 더한 수 b는 편차를 바꾸지 않아요.'));
}

ElemAdvancedItem m3StatLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Squares(r),
      1 => _lv3Trans(r),
      2 => _lv3Iqr(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Combined(Random r) {
  final n1 = rnd(r, 2, 10), n2 = rnd(r, 2, 10), m1 = rnd(r, 50, 80), d = rnd(r, 0, 6), m2 = m1 + d * (r.nextBool() ? 1 : -1);
  final v1 = rnd(r, 1, 20), v2 = rnd(r, 1, 20), n = n1 + n2;
  final mm = qn(n1 * m1 + n2 * m2, n);
  final sq = qn(n1 * (v1 + m1 * m1) + n2 * (v2 + m2 * m2), n);
  final v = Sd(qsub(sq, qmul(mm, mm)));
  return m3Ans(r, 'A 모둠 $n1명의 점수의 평균이 $m1점, 분산이 $v1이고, B 모둠 $n2명의 점수의 평균이 $m2점, 분산이 $v2이다. 두 모둠 전체의 점수의 분산은?', v, [Sd(qn(v1 + v2, 2)), Sd(qn(n1 * v1 + n2 * v2, n)), v + Sd.i(1)].where((w) => !w.eq(v)).toList(),
      trig('전체 평균은 ${m3Yo(_qt(mm))}. 각 모둠의 제곱의 합은 (분산 + 평균²) × 인원이라서 전체 제곱의 평균은 ${m3Raseo(_qt(sq))} 분산은 ${_qt(sq)} − (${_qt(mm)})² = ${m3Yo(m3Sd(v))}.', '분산 = (제곱의 평균) − (평균)²을 두 모둠 전체에 써요. 분산을 그냥 평균 내면 안 돼요.', '분산 + 평균² = 제곱의 평균이라 각 모둠의 제곱의 합을 구해 더하면, 전체 제곱의 평균에서 전체 평균²을 빼 합친 분산이 나와요.'));
}

ElemAdvancedItem _lv4Ab(Random r) {
  final xs = retry(() => List.generate(5, (_) => rnd(r, 1, 15)), (List<int> v) {
    final m = v.reduce((a, b) => a + b);
    if (m % 5 != 0) return false;
    final mean = m ~/ 5;
    return v.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) % 5 == 0 && v[0] != v[1];
  });
  final m = xs.reduce((a, b) => a + b) ~/ 5, vv = xs.map((x) => (x - m) * (x - m)).reduce((a, b) => a + b) ~/ 5;
  final a = xs[0], b = xs[1], ans = a * a + b * b;
  return m1Num('변량 a, b, ${_list(xs.sublist(2))}의 평균이 $m이고 분산이 $vv일 때, a² + b²의 값은?', ans,
      trig('평균에서 a + b = ${5 * m} − ${xs.sublist(2).reduce((p, q) => p + q)} = ${m3Yo(a + b)}. 제곱의 평균은 $vv + $m² = ${m3Raseo(vv + m * m)} 제곱의 합은 ${m3Yo(5 * (vv + m * m))}. a² + b² = ${5 * (vv + m * m)} − (${_list(xs.sublist(2).map((x) => '$x²').toList()).replaceAll(', ', ' + ')}) = ${m3Yo(ans)}.', '평균으로 합을, 분산으로 제곱의 합을 구해요.', '평균 × 개수는 합이고 (분산 + 평균²) × 개수는 제곱의 합이라서, 두 조건으로 모르는 변량의 합과 제곱의 합을 구할 수 있어요.'));
}

ElemAdvancedItem _lv4Scatter(Random r) {
  final pts = retry(() => List.generate(10, (_) => (rnd(r, 5, 10) * 10, rnd(r, 5, 10) * 10)), (List<(int, int)> v) => v.toSet().length == 10);
  final hi = r.nextBool(), cnt = pts.where((p) => hi ? p.$1 > p.$2 : p.$1 < p.$2).length, v = cnt * 10;
  return m1Num('학생 10명의 수학 점수 x점과 과학 점수 y점을 순서쌍 (x, y)로 나타내면 ${_list(pts.map((p) => m3Pt(p.$1, p.$2)).toList())}이다. 수학 점수가 과학 점수보다 ${hi ? '높은' : '낮은'} 학생은 전체의 몇 %인가?', v,
      trig('산점도에서 직선 y = x의 ${hi ? '아래쪽' : '위쪽'}에 있는 점을 세면 $cnt개예요. $cnt ÷ 10 × 100 = $v이라서 $v %예요.'.replaceFirst('$v이라서', m3Raseo(v)), '두 점수를 비교할 때는 산점도에 직선 y = x를 그어 위아래를 나눠 세요.', '직선 y = x 위의 점은 두 점수가 같고, 직선 위쪽은 세로축 점수가, 아래쪽은 가로축 점수가 더 높아요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt cor(bool t) {
    const pairs = [
      ('여름철 기온', '아이스크림 판매량', '양의'),
      ('자동차의 주행 거리', '남은 연료의 양', '음의'),
      ('산의 높이', '그곳의 기온', '음의'),
      ('공부 시간', '시험 점수', '양의'),
      ('학생의 키', '수학 점수', '없'),
      ('발의 크기', '신발의 크기', '양의'),
    ];
    final (a, b, k) = pick(r, pairs);
    String say(String kk) => kk == '없' ? '상관관계가 없다' : '$kk 상관관계가 있다';
    final shown = t ? k : (k == '양의' ? '음의' : (k == '음의' ? '양의' : '양의'));
    return (text: '${m3Wa(a)} $b 사이에는 대체로 ${say(shown)}.', truth: t, why: k == '없' ? '두 변량 사이에 뚜렷한 경향이 없어요' : '한쪽이 커질 때 다른 쪽이 대체로 ${k == '양의' ? '커져요' : '작아져요'}');
  }

  HapStmt comb(bool t) {
    final n1 = rnd(r, 2, 8) * 2, n2 = n1 ~/ 2, m1 = rnd(r, 6, 9) * 3, m2 = m1 + 3 * rnd(r, 1, 3), v = (n1 * m1 + n2 * m2) ~/ (n1 + n2);
    return (text: '평균이 $m1인 $n1개의 변량과 평균이 $m2인 $n2개의 변량을 합친 자료의 평균은 ${t ? v : (m1 + m2) / 2 == ((m1 + m2) ~/ 2) ? (m1 + m2) ~/ 2 : v + 1}이다.', truth: t, why: '($n1 × $m1 + $n2 × $m2) ÷ ${n1 + n2} = ${m3Yo(v)}');
  }

  HapStmt add(bool t) {
    final k = rnd(r, 2, 9);
    return (text: t ? '모든 변량에 ${m3Eul(k)} 더하면 분산은 변하지 않는다.' : '모든 변량에 ${m3Eul(k)} 더하면 분산도 $k만큼 커진다.', truth: t, why: '편차가 그대로라서 분산은 변하지 않아요');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [cor, comb, add]), '상관관계는 전체 경향으로, 합친 평균은 전체 합 ÷ 전체 개수로 따져요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (n1, n2, m1, m2) = retry(() {
    final n1 = rnd(r, 10, 30), n2 = rnd(r, 10, 30), m1 = rnd(r, 60, 85), step = (n1 + n2) ~/ gcd(n2, n1 + n2);
    return (n1, n2, m1, m1 + pick(r, const [-2, -1, 1, 2]) * step);
  }, ((int, int, int, int) v) => v.$1 != v.$2 && v.$4 >= 50 && v.$4 <= 99 && (v.$3 + v.$4).isEven && (v.$1 * v.$3 + v.$2 * v.$4) % (v.$1 + v.$2) == 0);
  final v = (n1 * m1 + n2 * m2) ~/ (n1 + n2), bad = (m1 + m2) ~/ 2;
  return m3Compare(
      r,
      '1반 $n1명의 수학 점수의 평균은 $m1점이고 2반 $n2명의 수학 점수의 평균은 $m2점이다. 두 반 전체의 수학 점수의 평균은 몇 점인가?',
      '전체 점수의 합은 $n1 × $m1 + $n2 × $m2 = ${n1 * m1 + n2 * m2}이고 전체 인원은 ${n1 + n2}명이므로 평균은 $v점이다. 따라서 답은 $v이다.',
      '두 반 모두 $m1점을 기준으로 보면 2반은 한 명당 ${mn(m2 - m1)}점씩 차이 나므로 평균은 $m1 + ${pn(m2 - m1)} × $n2 ÷ ${n1 + n2} = $v점이다. 따라서 답은 $v이다.',
      '두 반의 평균을 더해 2로 나누면 ($m1 + $m2) ÷ 2 = $bad점이다. 따라서 답은 $bad이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 $v점이에요.' : '인원이 다르면 평균을 그냥 평균 내면 안 되고, 전체 합을 전체 인원으로 나눠야 해요. 바른 답은 $v점이에요.', '합친 평균은 (전체 합) ÷ (전체 개수)예요.', '평균은 합 ÷ 개수라서 두 모둠의 평균을 그냥 평균 내면 인원이 다를 때 틀려요.'));
}

ElemAdvancedItem m3StatLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Combined(r),
      1 => _lv4Ab(r),
      2 => _lv4Scatter(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3StatLadder = ElemAdvancedLadder(
  unitId: 'm3-stat',
  treeId: '중3-통계-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '대푯값 · 분산 · 표준편차',
      summary: '평균으로 모르는 변량을 찾아 중앙값을 구하고, 분산과 표준편차를 편차로 계산해요.',
      typeTitles: const ['평균이 주어질 때 중앙값', '분산', '편차로 표준편차', '〈보기〉 최빈값 · 편차의 합 · 중앙값', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3StatLv2,
      guideSource: m3StatGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '분산의 성질 · 사분위수',
      summary: '제곱의 평균과 분산의 관계, 변량을 바꿀 때 평균 · 표준편차의 변화, 사분위수 범위를 다뤄요.',
      typeTitles: const ['제곱의 평균', '바꾼 자료의 평균과 표준편차', '사분위수 범위', '〈보기〉 바꾼 분산 · 사분위수 범위 · 제곱의 평균', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3StatLv3,
      guideSource: m3StatGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '합친 자료 · 산점도',
      summary: '두 집단을 합친 분산과 평균, 평균 · 분산으로 모르는 변량의 식의 값을 구하고, 산점도로 비율을 구해요.',
      typeTitles: const ['두 집단을 합친 분산', '평균 · 분산으로 a² + b²', '산점도로 비율 구하기', '〈보기〉 상관관계 · 합친 평균 · 분산의 성질', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3StatLv4,
      guideSource: m3StatGuideLv4,
    ),
  ],
);
