/// 초5 「약분과 통분」(대단원 `g5-reduce`, 저장 기준 `초5-약통-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 분수 답은 늘 기약분수이고 검증식을 함께 낸다.
/// - Lv 2 응용: 크기가 같은 분수 조건, 통분해 크기 비교(세 분수 · 분수와 소수), 범위 안 분수 세기
/// - Lv 3 심화: 기약분수 조건 찾기, 분모 · 분자에 같은 수를 더하거나 빼기, 크기 순서 · 범위의 □
/// - Lv 4 최상위: 범위 안 기약분수의 개수 · 합 · 가장 큰 수, 두 조건으로 처음 분수 찾기
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_reduce_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 기약 진분수 하나(분모 [dens] 중).
(int, int) _proper(Random r, List<int> dens) {
  final d = pick(r, dens);
  var n = rnd(r, 1, d - 1);
  while (gcdInt(n, d) != 1) {
    n = rnd(r, 1, d - 1);
  }
  return (n, d);
}

/// 분모가 [d]이고 lo < k/d < hi 인 기약분수 분자들.
List<int> _irr(int d, int ln, int ld, int hn, int hd) => [
      for (var k = 1; k < d * 3; k++)
        if (k * ld > ln * d && k * hd < hn * d && gcdInt(k, d) == 1) k,
    ];

int _phi(int d) => [for (var k = 1; k < d; k++) if (gcdInt(k, d) == 1) k].length;

/// 서로 다른 값의 기약 진분수 [n]개.
List<(int, int)> _distinct(Random r, int n, List<int> dens) {
  for (var t = 0; t < 400; t++) {
    final xs = [for (var k = 0; k < n; k++) _proper(r, dens)];
    final ok = xs.map((e) => e.$2).toSet().length == n &&
        {for (final (a, b) in xs) a * 720720 ~/ b}.length == n &&
        [for (var p = 0; p < n; p++) for (var q = p + 1; q < n; q++) cmpFrac(xs[p].$1, xs[p].$2, xs[q].$1, xs[q].$2) != 0].every((e) => e);
    if (ok) return xs;
  }
  return [(1, 2), (2, 3), (3, 4)].sublist(0, n);
}

ElemAdvancedItem g5ReduceLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (p, q) = _proper(r, const [3, 4, 5, 6, 7, 8, 9]);
      final k = rnd(r, 2, 9), s = k * (p + q);
      return advNum(
        '${waGwa(fr(p, q))} 크기가 같은 분수 중에서 분모와 분자의 합이 $s인 분수의 분자를 구하시오.',
        p * k,
        '${fr(p, q)}의 분모와 분자의 합은 ${yeyo('${p + q}')}. $s ÷ ${p + q} = $k이니 분모와 분자에 ${eulReul(k)} 곱한 ${fr(p * k, q * k)}이고, 분자는 ${yeyo('${p * k}')}.',
        ['${p * k}/${q * k} = $p/$q', '${p * k} + ${q * k} = $s'],
      );
    case 1:
      final xs = _distinct(r, 3, const [3, 4, 5, 6, 8, 9, 10, 12]);
      final sorted = [...xs]..sort((a, b) => cmpFrac(a.$1, a.$2, b.$1, b.$2));
      final big = sorted.last;
      final l = lcmAll([for (final (_, d) in xs) d]);
      return advChoice(
        r,
        '${fr(xs[0].$1, xs[0].$2)}, ${fr(xs[1].$1, xs[1].$2)}, ${fr(xs[2].$1, xs[2].$2)} 중에서 가장 큰 분수를 고르시오.',
        fr(big.$1, big.$2),
        [for (final (a, b) in xs) if ((a, b) != big) fr(a, b)],
        '분모를 ${euro(l)} 통분하면 ${yeyo([for (final (a, b) in xs) fr(a * l ~/ b, l)].join(', '))}. 분자가 가장 큰 ${iGa(fr(big.$1, big.$2))} 가장 커요.',
        [for (final (a, b) in sorted.sublist(0, 2)) '${big.$1}/${big.$2} > $a/$b'],
      );
    case 2:
      final xs = _distinct(r, 2, const [4, 5, 20, 25]);
      final dv = rnd(r, 11, 89);
      final d = dec(dv, 2);
      final vals = <(String, int, int)>[(fr(xs[0].$1, xs[0].$2), xs[0].$1, xs[0].$2), (fr(xs[1].$1, xs[1].$2), xs[1].$1, xs[1].$2), (d, dv, 100)];
      if (vals.any((v) => vals.any((w) => v != w && cmpFrac(v.$2, v.$3, w.$2, w.$3) == 0))) {
        return g5ReduceLv2(r, i + 10);
      }
      vals.sort((a, b) => cmpFrac(a.$2, a.$3, b.$2, b.$3));
      final small = vals.first;
      return advChoice(
        r,
        '${xs[0].$1}/${xs[0].$2}, $d, ${xs[1].$1}/${xs[1].$2} 중에서 가장 작은 수를 고르시오.',
        small.$1,
        [for (final v in vals.skip(1)) v.$1],
        '분수를 소수로 바꾸면 ${fr(xs[0].$1, xs[0].$2)} = ${dec(xs[0].$1 * 100 ~/ xs[0].$2, 2)}, ${fr(xs[1].$1, xs[1].$2)} = ${yeyo(dec(xs[1].$1 * 100 ~/ xs[1].$2, 2))}. 가장 작은 수는 ${yeyo(small.$1)}.',
        [for (final v in vals.skip(1)) '${small.$1 == d ? d : '${small.$2}/${small.$3}'} < ${v.$1 == d ? d : '${v.$2}/${v.$3}'}'],
      );
    case 3:
      final a = rnd(r, 3, 9);
      var b = rnd(r, 4, 12);
      if (b == a) b++;
      final l = lcmInt(a, b), lim = pick(r, const [50, 60, 80, 100]);
      var x = l;
      while (x <= lim) {
        x += l;
      }
      return advNum(
        '분모가 $a인 분수와 분모가 $b인 분수를 통분할 때, 공통분모가 될 수 있는 수 중에서 $lim보다 큰 가장 작은 수를 구하시오.',
        x,
        '공통분모는 ${waGwa(a)} $b의 공배수, 곧 최소공배수 $l의 배수예요. $l의 배수 중 $lim보다 큰 가장 작은 수는 ${yeyo('$x')}.',
        ['mod($x, lcm($a, $b)) = 0', '$x > $lim', '$x − $l <= $lim'],
      );
    case 4:
      final d = pick(r, const [8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 24]);
      final ks = [for (var k = 1; k < d; k++) if (gcdInt(k, d) == 1) k];
      return advNum(
        '분모가 $d인 진분수 중에서 기약분수는 모두 몇 개인지 구하시오.',
        ks.length,
        '분자가 ${waGwa(d)} 공약수가 1뿐인 수여야 해요. ${euro(ks.join(', '))} ${ks.length}개예요.',
        ['irr($d, 0, 1) = ${ks.length}'],
      );
    case 5:
      final (p, q) = _proper(r, const [3, 4, 5, 6, 7, 8, 9]);
      final k = rnd(r, 2, 8), dd = (q - p) * k;
      return advNum(
        '분모와 분자의 차가 $dd인 분수를 약분했더니 ${iGa(fr(p, q))} 되었다. 약분하기 전 분수의 분자를 구하시오.',
        p * k,
        '${fr(p, q)}의 분모와 분자의 차는 ${yeyo('${q - p}')}. $dd ÷ ${q - p} = $k이니 약분하기 전 분수는 ${fr(p * k, q * k)}이고 분자는 ${yeyo('${p * k}')}.',
        ['${p * k}/${q * k} = $p/$q', '${q * k} − ${p * k} = $dd'],
      );
    case 6:
      final d = rnd(r, 3, 9), lo = rnd(r, 1, d - 2), hi = rnd(r, lo + 1, d - 1), m = rnd(r, 2, 5);
      final cnt = hi * m - lo * m - 1;
      return advNum(
        '${fr(lo, d)}보다 크고 ${fr(hi, d)}보다 작은 분수 중에서 분모가 ${d * m}인 분수는 모두 몇 개인지 구하시오.',
        cnt,
        '분모를 ${euro(d * m)} 통분하면 ${waGwa(fr(lo * m, d * m))} ${fr(hi * m, d * m)} 사이예요. 분자가 ${lo * m + 1}부터 ${hi * m - 1}까지이니 $cnt개예요.',
        ['between(${d * m}, $lo/$d, $hi/$d) = $cnt'],
      );
    case 7:
      for (var t = 0; t < 400; t++) {
        final (a, b) = _proper(r, const [3, 4, 5, 6, 8]);
        final (e, f) = _proper(r, const [2, 3, 4, 5, 6]);
        if (cmpFrac(a, b, e, f) >= 0) continue;
        final c = pick(r, const [12, 15, 18, 20, 24, 30]);
        final ks = [for (var k = 1; k < c * 2; k++) if (k * b > a * c && k * f < e * c) k];
        if (ks.length < 2) continue;
        return advNum(
          '${fr(a, b)} < □/$c < ${fr(e, f)}일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.',
          ks.length,
          '분모를 ${euro(c)} 맞추어 비교해요. □는 ${ks.first}부터 ${ks.last}까지이니 ${ks.length}개예요.',
          ['between($c, $a/$b, $e/$f) = ${ks.length}'],
        );
      }
      return g5ReduceLv2(r, 6);
    case 8:
      final xs = _distinct(r, 2, const [3, 4, 5, 6, 8, 10]);
      final (a, b) = xs[0];
      final (c, d) = xs[1];
      final sis = cmpFrac(a, b, c, d) > 0;
      final l = lcmInt(b, d);
      return advChoice(
        r,
        '우유를 언니는 ${fr(a, b)}L, 동생은 ${fr(c, d)}L 마셨다. 우유를 더 많이 마신 사람은 누구인지 고르시오.',
        sis ? '언니' : '동생',
        [sis ? '동생' : '언니'],
        '${euro(l)} 통분하면 언니 ${fr(a * l ~/ b, l)}L, 동생 ${fr(c * l ~/ d, l)}L예요. 분자가 큰 ${iGa(sis ? '언니' : '동생')} 더 많이 마셨어요.',
        [sis ? '$a/$b > $c/$d' : '$c/$d > $a/$b'],
      );
    default:
      final (p, q) = _proper(r, const [3, 4, 5, 6, 7, 8, 9, 11, 12, 13]);
      final k = 99 ~/ q;
      return advNum(
        '약분하면 ${iGa(fr(p, q))} 되는 분수 중에서 분모가 두 자리 수인 가장 큰 분수의 분자를 구하시오.',
        p * k,
        '${fr(p, q)}의 분모와 분자에 같은 수를 곱해요. 분모 $q × □가 99 이하로 가장 크려면 □ = $k이니 ${fr(p * k, q * k)}, 분자는 ${yeyo('${p * k}')}.',
        ['${p * k}/${q * k} = $p/$q', '${q * k} <= 99', '${q * k} + $q > 99'],
      );
  }
}

ElemAdvancedItem g5ReduceLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 400; t++) {
        final d = pick(r, const [12, 18, 20, 24, 30, 36, 40]);
        final (ln, ld) = _proper(r, const [3, 4, 5, 6]);
        final (hn, hd) = _proper(r, const [2, 3, 4, 5, 6]);
        if (cmpFrac(ln, ld, hn, hd) >= 0) continue;
        final ks = _irr(d, ln, ld, hn, hd);
        if (ks.length < 2) continue;
        return advNum(
          '분모가 $d인 분수 중에서 ${fr(ln, ld)}보다 크고 ${fr(hn, hd)}보다 작은 기약분수는 모두 몇 개인지 구하시오.',
          ks.length,
          '분모를 ${euro(d)} 통분하면 ${fr(ln * d ~/ ld, d)}… 사이예요. 그중 분자와 $d의 공약수가 1뿐인 것은 ${euro([for (final k in ks) fr(k, d)].join(', '))} ${ks.length}개예요.',
          ['irr($d, $ln/$ld, $hn/$hd) = ${ks.length}'],
        );
      }
      return g5ReduceLv3(r, 1);
    case 1:
      final (p, q) = _proper(r, const [3, 4, 5, 7, 8, 9]);
      final k = rnd(r, 2, 6), d = q * k;
      final x = rnd(r, 1, d - p * k - 1 < 1 ? 1 : d - p * k - 1);
      final n = p * k + x;
      if (n >= d) return g5ReduceLv3(r, i + 10);
      return advNum(
        '분수 ${fr(n, d)}의 분자에서 어떤 수를 뺐더니 ${waGwa(fr(p, q))} 크기가 같아졌다. 어떤 수를 구하시오.',
        x,
        '${waGwa(fr(p, q))} 크기가 같고 분모가 $d인 분수는 ${yeyo(fr(p * k, d))}. 분자 $n에서 ${iGa(p * k)} 되려면 $n − ${p * k} = ${eulReul(x)} 빼요.',
        ['($n − $x) ÷ $d = $p/$q'],
      );
    case 2:
      for (var t = 0; t < 400; t++) {
        final d = rnd(r, 5, 20), n = rnd(r, 1, d - 1), x = rnd(r, 1, 20);
        final g = gcdInt(n + x, d + x);
        if (g == 1 || gcdInt(n, d) != 1) continue;
        final p = (n + x) ~/ g, q = (d + x) ~/ g;
        return advNum(
          '분수 ${fr(n, d)}의 분모와 분자에 같은 수를 더했더니 ${waGwa(fr(p, q))} 크기가 같아졌다. 더한 수를 구하시오.',
          x,
          '분모와 분자의 차 ${eunNeun(d - n)} 같은 수를 더해도 그대로예요. ${fr(p, q)}의 차는 ${q - p}이니 ${(d - n) ~/ (q - p)}배 한 ${fr(n + x, d + x)}이고, 더한 수는 ${n + x} − $n = ${yeyo('$x')}.',
          ['($n + $x) ÷ ($d + $x) = $p/$q'],
        );
      }
      return g5ReduceLv3(r, 1);
    case 3:
      final d = pick(r, const [6, 8, 9, 10, 12, 14, 15, 16, 18, 20]);
      final ph = _phi(d);
      final ks = [for (var k = 1; k < d; k++) if (gcdInt(k, d) == 1) k];
      return advFrac(
        r,
        '분모가 $d인 진분수 중에서 기약분수를 모두 더한 값을 구하시오.',
        ph,
        2,
        '기약분수는 ${yeyo([for (final k in ks) fr(k, d)].join(', '))}. 처음과 끝, 둘째와 끝에서 둘째를 짝지으면 합이 1씩이니 ${ks.length} ÷ 2 = ${yeyo(frMixedS(ph, 2))}.',
        ['irrsum($d, 0, 1) = ${qv(ph, 2)}'],
      );
    case 4:
      final xs = _distinct(r, 3, const [3, 4, 5, 6, 7, 8, 9, 10, 12]);
      final s = [...xs]..sort((a, b) => cmpFrac(a.$1, a.$2, b.$1, b.$2));
      String order(List<(int, int)> v) => v.map((e) => fr(e.$1, e.$2)).join(' < ');
      final ans = order(s);
      final wrongs = [
        order([s[1], s[0], s[2]]),
        order([s[0], s[2], s[1]]),
        order([s[2], s[1], s[0]]),
      ];
      return advChoice(
        r,
        '${fr(xs[0].$1, xs[0].$2)}, ${fr(xs[1].$1, xs[1].$2)}, ${eulReul(fr(xs[2].$1, xs[2].$2))} 작은 수부터 바르게 늘어놓은 것을 고르시오.',
        ans,
        wrongs,
        '두 분수씩 통분해 비교하면 ${yeyo(ans)}.',
        ['${s[0].$1}/${s[0].$2} < ${s[1].$1}/${s[1].$2}', '${s[1].$1}/${s[1].$2} < ${s[2].$1}/${s[2].$2}'],
      );
    case 5:
      for (var t = 0; t < 400; t++) {
        final xs = _distinct(r, 3, const [3, 4, 5, 6, 8, 9]);
        final dv = rnd(r, 1, 9);
        final vals = <(String, int, int)>[for (final (a, b) in xs) (fr(a, b), a, b), (dec(dv, 1), dv, 10)];
        if (vals.any((v) => vals.any((w) => v != w && cmpFrac(v.$2, v.$3, w.$2, w.$3) == 0))) continue;
        vals.sort((a, b) => cmpFrac(b.$2, b.$3, a.$2, a.$3));
        String lit((String, int, int) v) => v.$3 == 10 ? v.$1 : '${v.$2}/${v.$3}';
        return advChoice(
          r,
          '${xs[0].$1}/${xs[0].$2}, ${dec(dv, 1)}, ${xs[1].$1}/${xs[1].$2}, ${xs[2].$1}/${xs[2].$2} 중에서 두 번째로 큰 수를 고르시오.',
          vals[1].$1,
          [vals[0].$1, vals[2].$1, vals[3].$1],
          '모두 통분하거나 소수로 바꾸어 비교하면 큰 수부터 ${yeyo(vals.map((v) => v.$1).join(', '))}. 두 번째로 큰 수는 ${yeyo(vals[1].$1)}.',
          ['${lit(vals[0])} > ${lit(vals[1])}', '${lit(vals[1])} > ${lit(vals[2])}', '${lit(vals[2])} > ${lit(vals[3])}'],
        );
      }
      return g5ReduceLv3(r, 4);
    case 6:
      for (var t = 0; t < 400; t++) {
        final n = rnd(r, 2, 9);
        final (ln, ld) = _proper(r, const [3, 4, 5, 6, 7]);
        final (hn, hd) = _proper(r, const [2, 3, 4, 5]);
        if (cmpFrac(ln, ld, hn, hd) >= 0) continue;
        final xs = [for (var x = 1; x < 200; x++) if (n * ld > ln * x && n * hd < hn * x) x];
        if (xs.length < 2 || xs.length > 15) continue;
        return advNum(
          '${fr(ln, ld)} < $n/□ < ${fr(hn, hd)}일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.',
          xs.length,
          '분자를 $n으로 같게 만들어 비교하면 편해요. □는 ${xs.first}부터 ${xs.last}까지이니 ${xs.length}개예요.',
          ['denbetween($n, $ln/$ld, $hn/$hd) = ${xs.length}'],
        );
      }
      return g5ReduceLv3(r, 0);
    case 7:
      final (p, q) = _proper(r, const [3, 4, 5, 7, 8, 9, 11]);
      final g = rnd(r, 2, 9);
      final dd = g * (q - p);
      return advNum(
        '분모와 분자의 차가 $dd인 분수를 분모와 분자의 최대공약수로 약분했더니 ${iGa(fr(p, q))} 되었다. 약분하기 전 분수의 분모와 분자의 합을 구하시오.',
        g * (p + q),
        '${fr(p, q)}의 차는 ${q - p}이니 최대공약수는 $dd ÷ ${q - p} = ${yeyo('$g')}. 약분하기 전 분수는 ${fr(p * g, q * g)}이고 합은 ${yeyo('${g * (p + q)}')}.',
        ['${p * g}/${q * g} = $p/$q', 'gcd(${p * g}, ${q * g}) = $g', '${q * g} − ${p * g} = $dd', '${p * g} + ${q * g} = ${g * (p + q)}'],
      );
    case 8:
      for (var t = 0; t < 400; t++) {
        final xs = _distinct(r, 2, const [3, 4, 5, 6, 8]);
        final dv = rnd(r, 1, 9);
        final vals = <(String, int, int, String)>[
          ('민수', xs[0].$1, xs[0].$2, '${fr(xs[0].$1, xs[0].$2)}시간'),
          ('지아', xs[1].$1, xs[1].$2, '${fr(xs[1].$1, xs[1].$2)}시간'),
          ('하준', dv, 10, '${dec(dv, 1)}시간'),
        ];
        if (vals.any((v) => vals.any((w) => v != w && cmpFrac(v.$2, v.$3, w.$2, w.$3) == 0))) continue;
        final s = [...vals]..sort((a, b) => cmpFrac(b.$2, b.$3, a.$2, a.$3));
        String lit((String, int, int, String) v) => v.$3 == 10 ? dec(v.$2, 1) : '${v.$2}/${v.$3}';
        return advChoice(
          r,
          '어제 민수는 ${vals[0].$4}, 지아는 ${vals[1].$4}, 하준이는 ${vals[2].$4} 동안 책을 읽었다. 책을 가장 오래 읽은 사람을 고르시오.',
          s[0].$1,
          [s[1].$1, s[2].$1],
          '분수를 소수로 바꾸거나 통분해 비교하면 ${s[0].$4}이 가장 길어요.',
          ['${lit(s[0])} > ${lit(s[1])}', '${lit(s[0])} > ${lit(s[2])}'],
        );
      }
      return g5ReduceLv3(r, 4);
    default:
      final m = pick(r, const [3, 4, 5, 6, 8]);
      final d = m * rnd(r, 2, 4);
      final ks = [for (var k = 1; k < d; k++) if (d ~/ gcdInt(k, d) == m) k];
      return advNum(
        '분모가 $d인 진분수 중에서 기약분수로 나타내면 분모가 ${iGa(m)} 되는 분수는 모두 몇 개인지 구하시오.',
        ks.length,
        '분모가 $d인 진분수를 하나씩 기약분수로 나타내 보면 분모가 ${iGa(m)} 되는 것은 ${euro([for (final k in ks) fr(k, d)].join(', '))} ${ks.length}개예요.',
        ['redden($d, $m) = ${ks.length}'],
      );
  }
}

ElemAdvancedItem g5ReduceLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 400; t++) {
        final d = pick(r, const [12, 15, 18, 20, 24, 30]);
        final (ln, ld) = _proper(r, const [3, 4, 5, 6]);
        final (hn, hd) = _proper(r, const [2, 3, 4, 5]);
        if (cmpFrac(ln, ld, hn, hd) >= 0) continue;
        final ks = _irr(d, ln, ld, hn, hd);
        if (ks.length < 2) continue;
        final s = ks.fold(0, (a, b) => a + b);
        return advFrac(
          r,
          '분모가 $d이고 ${fr(ln, ld)}보다 크고 ${fr(hn, hd)}보다 작은 기약분수를 모두 더한 값을 구하시오.',
          s,
          d,
          '조건에 맞는 기약분수는 ${yeyo([for (final k in ks) fr(k, d)].join(', '))}. 분자끼리 더하면 ${fr(s, d)} = ${yeyo(frMixedS(s, d))}.',
          ['irrsum($d, $ln/$ld, $hn/$hd) = ${qv(s, d)}'],
        );
      }
      return g5ReduceLv4(r, 1);
    case 1:
      final d = pick(r, const [12, 15, 18, 20, 21, 24, 28, 30, 36]);
      final ph = _phi(d);
      return advNum(
        '분모가 $d인 진분수 중에서 약분할 수 있는 분수는 모두 몇 개인지 구하시오.',
        d - 1 - ph,
        '분모가 $d인 진분수는 ${d - 1}개이고, 그중 기약분수는 분자가 ${waGwa(d)} 공약수가 1뿐인 $ph개예요. ${d - 1} − $ph = ${d - 1 - ph}개예요.',
        ['$d − 1 − irr($d, 0, 1) = ${d - 1 - ph}'],
      );
    case 2:
      final (p, q) = _proper(r, const [3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14]);
      final cnt = 99 ~/ q - 9 ~/ q;
      return advNum(
        '${waGwa(fr(p, q))} 크기가 같은 분수 중에서 분모가 두 자리 수인 분수는 모두 몇 개인지 구하시오.',
        cnt,
        '분모는 $q의 배수예요. 10부터 99까지 $q의 배수는 99 ÷ $q의 몫 ${99 ~/ q}개에서 9 ÷ $q의 몫 ${9 ~/ q}개를 빼면 $cnt개예요.',
        ['cntmul(10, 99, $q) = $cnt'],
      );
    case 3:
      final s = rnd(r, 12, 40);
      final ns = [for (var n = 1; n * 2 < s; n++) if (gcdInt(n, s - n) == 1) n];
      return advNum(
        '분모와 분자의 합이 $s인 진분수 중에서 기약분수는 모두 몇 개인지 구하시오.',
        ns.length,
        '분자를 □라 하면 분모는 $s − □이고 □ < $s − □예요. 기약분수가 되는 것은 ${euro([for (final n in ns) fr(n, s - n)].join(', '))} ${ns.length}개예요.',
        ['sumirr($s) = ${ns.length}'],
      );
    case 4:
      for (var t = 0; t < 400; t++) {
        final n = pick(r, const [4, 6, 8, 9, 10, 12]);
        final (ln, ld) = _proper(r, const [4, 5, 6, 7, 8]);
        final (hn, hd) = _proper(r, const [2, 3, 4, 5]);
        if (cmpFrac(ln, ld, hn, hd) >= 0) continue;
        final xs = [for (var x = 1; x < 300; x++) if (n * ld > ln * x && n * hd < hn * x && gcdInt(n, x) == 1) x];
        if (xs.length < 2 || xs.length > 12) continue;
        return advNum(
          '${fr(ln, ld)} < $n/□ < ${fr(hn, hd)}이고 $n/□가 기약분수일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.',
          xs.length,
          '분자를 $n으로 같게 만들어 □의 범위를 구한 뒤, ${waGwa(n)} 공약수가 1뿐인 수만 골라요. ${euro(xs.join(', '))} ${xs.length}개예요.',
          ['irrden($n, $ln/$ld, $hn/$hd) = ${xs.length}'],
        );
      }
      return g5ReduceLv4(r, 3);
    case 5:
      for (var t = 0; t < 400; t++) {
        final cands = [for (var k = 0; k < 4; k++) (rnd(r, 2, 12), rnd(r, 1, 4))];
        final fs = [for (final (n, k) in cands) (n, n + k)];
        if (fs.any((f) => gcdInt(f.$1, f.$2) != 1)) continue;
        // 1 − n/(n+k) = k/(n+k)
        final gaps = [for (final (n, d) in fs) (d - n, d)];
        final best = [for (var k = 0; k < 4; k++) k]..sort((a, b) => cmpFrac(gaps[a].$1, gaps[a].$2, gaps[b].$1, gaps[b].$2));
        if (cmpFrac(gaps[best[0]].$1, gaps[best[0]].$2, gaps[best[1]].$1, gaps[best[1]].$2) == 0) continue;
        if ({for (final (n, d) in fs) fr(n, d)}.length < 4) continue;
        final ans = fs[best[0]];
        return advChoice(
          r,
          '${fs.map((f) => fr(f.$1, f.$2)).join(', ')} 중에서 1에 가장 가까운 분수를 고르시오.',
          fr(ans.$1, ans.$2),
          [for (final f in fs) if (f != ans) fr(f.$1, f.$2)],
          '1과의 차를 비교해요. ${[for (final (n, d) in fs) '1 − ${fr(n, d)} = ${fr(d - n, d)}'].join(', ')}이고, 차가 가장 작은 ${iGa(fr(ans.$1, ans.$2))} 1에 가장 가까워요.',
          [for (final f in fs) if (f != ans) '1 − ${ans.$1}/${ans.$2} < 1 − ${f.$1}/${f.$2}'],
        );
      }
      return g5ReduceLv4(r, 1);
    case 6:
      for (var t = 0; t < 400; t++) {
        final d = pick(r, const [12, 15, 18, 20, 24, 30]);
        final lv = rnd(r, 1, 4), hv = rnd(r, lv + 2, 9);
        final ks = _irr(d, lv, 10, hv, 10);
        if (ks.length < 2) continue;
        return advNum(
          '분모가 $d인 분수 중에서 ${dec(lv, 1)}보다 크고 ${dec(hv, 1)}보다 작은 기약분수는 모두 몇 개인지 구하시오.',
          ks.length,
          '${dec(lv, 1)} = ${fr(lv, 10)}, ${dec(hv, 1)} = ${eulReul(fr(hv, 10))} 분모 ${waGwa(d)} 비교해요. 조건에 맞는 기약분수는 ${euro([for (final k in ks) fr(k, d)].join(', '))} ${ks.length}개예요.',
          ['irr($d, ${dec(lv, 1)}, ${dec(hv, 1)}) = ${ks.length}'],
        );
      }
      return g5ReduceLv4(r, 1);
    case 7:
      for (var t = 0; t < 400; t++) {
        final d = pick(r, const [12, 14, 15, 18, 20, 21, 24]);
        final (ln, ld) = _proper(r, const [3, 4, 5]);
        final (hn, hd) = _proper(r, const [2, 3, 4, 5, 6, 7]);
        if (cmpFrac(ln, ld, hn, hd) >= 0) continue;
        final ks = _irr(d, ln, ld, hn, hd);
        if (ks.length < 2) continue;
        final k = ks.last;
        return advFrac(
          r,
          '분모가 $d이고 ${fr(ln, ld)}보다 크고 ${fr(hn, hd)}보다 작은 기약분수 중에서 가장 큰 분수를 구하시오.',
          k,
          d,
          '${fr(hn, hd)}보다 작은 분모 $d인 분수 중 큰 것부터 기약분수인지 확인해요. 가장 큰 기약분수는 ${yeyo(fr(k, d))}.',
          ['$k/$d < $hn/$hd', '$k/$d > $ln/$ld', 'gcd($k, $d) = 1'],
          bound: [for (final x in ks) '$x/$d'],
        );
      }
      return g5ReduceLv4(r, 1);
    case 8:
      for (var t = 0; t < 400; t++) {
        final d = rnd(r, 5, 20), n = rnd(r, 1, d - 1), a = rnd(r, 1, 9), b = rnd(r, 1, 9);
        if (gcdInt(n, d) != 1 || n + a >= d * 2) continue;
        final g1 = gcdInt(n + a, d), g2 = gcdInt(n, d + b);
        if (g1 == 1 || g2 == 1) continue;
        final p = (n + a) ~/ g1, q = d ~/ g1, rr = n ~/ g2, s = (d + b) ~/ g2;
        if (cmpFrac(p, q, rr, s) == 0) continue;
        return advNum(
          '어떤 분수의 분자에 ${eulReul(a)} 더하면 ${waGwa(fr(p, q))} 크기가 같고, 분모에 ${eulReul(b)} 더하면 ${waGwa(fr(rr, s))} 크기가 같다. 어떤 분수의 분모와 분자의 합을 구하시오.',
          n + d,
          '분자에 ${eulReul(a)} 더한 분수는 ${waGwa(fr(p, q))} 크기가 같은 ${fr(p * 1, q)}, ${fr(p * 2, q * 2)}, ${fr(p * 3, q * 3)}…, 분모에 ${eulReul(b)} 더한 분수는 ${waGwa(fr(rr, s))} 크기가 같은 분수 중 하나예요. 두 조건을 모두 만족하는 분수는 ${fr(n, d)}이니 합은 ${yeyo('${n + d}')}.',
          ['($n + $a) ÷ $d = $p/$q', '$n ÷ ($d + $b) = $rr/$s', '$n + $d = ${n + d}'],
        );
      }
      return g5ReduceLv4(r, 2);
    default:
      for (var t = 0; t < 400; t++) {
        final d = rnd(r, 8, 25), n = rnd(r, 1, d - 2), x = rnd(r, 1, d - n - 1);
        if (gcdInt(n, d) != 1) continue;
        final g = gcdInt(n + x, d - x);
        if (g == 1) continue;
        final p = (n + x) ~/ g, q = (d - x) ~/ g;
        return advNum(
          '분수 ${fr(n, d)}의 분모에서 어떤 수를 빼고 분자에는 같은 수를 더했더니 ${waGwa(fr(p, q))} 크기가 같아졌다. 어떤 수를 구하시오.',
          x,
          '분모와 분자의 합 ${eunNeun(n + d)} 그대로예요. ${fr(p, q)}의 합 ${p + q}의 ${(n + d) ~/ (p + q)}배인 ${fr(n + x, d - x)}이니 어떤 수는 ${n + x} − $n = ${yeyo('$x')}.',
          ['($n + $x) ÷ ($d − $x) = $p/$q'],
        );
      }
      return g5ReduceLv4(r, 2);
  }
}

final ElemAdvancedLadder g5ReduceLadder = ElemAdvancedLadder(
  unitId: 'g5-reduce',
  treeId: '초5-약통-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '크기가 같은 분수 · 통분 크기 비교 응용',
      summary: '크기가 같은 분수의 조건을 쓰고, 세 분수나 분수와 소수를 통분해 비교하고, 범위 안 분수를 세요.',
      typeTitles: const ['크기가 같은 분수 조건', '통분해 크기 비교', '범위 안 분수 세기'],
      seconds: 50,
      gen: g5ReduceLv2,
      guideSource: g5ReduceGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '기약분수 조건 · 같은 수 더하기 · 크기 순서',
      summary: '기약분수 조건을 찾고, 분모와 분자에 같은 수를 더하거나 뺀 분수를 거꾸로 풀고, 크기 순서와 □의 범위를 따져요.',
      typeTitles: const ['기약분수 조건 찾기', '분모 · 분자 바꾸기 역산', '크기 순서 · □의 범위'],
      seconds: 80,
      gen: g5ReduceLv3,
      guideSource: g5ReduceGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '범위 안 기약분수 개수 · 합 · 두 조건 분수',
      summary: '범위 안 기약분수의 개수 · 합 · 가장 큰 수를 구하고, 두 조건으로 처음 분수를 찾아요.',
      typeTitles: const ['범위 안 기약분수 개수 · 합', '1에 가까운 분수 · 가장 큰 분수', '두 조건으로 처음 분수 찾기'],
      seconds: 100,
      gen: g5ReduceLv4,
      guideSource: g5ReduceGuideLv4,
    ),
  ],
);
