/// 초6 「비와 비율」(대단원 `g6-ratio`, 저장 기준 `초6-비율-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 비율 = (비교하는 양) ÷ (기준량), 백분율 = 비율 × 100. 답은 자연수 또는 기약분수이고 검증식을 함께 낸다(검증식에서 p%는 `× p ÷ 100`).
/// - Lv 2 응용: 할인율 · 성공률 · 이자율, 할인 후 쿠폰, 지도의 실제 거리, 인구 밀도, 소금물의 진하기, 득표 수
/// - Lv 3 심화: 정가 역산, 물을 더 넣은 소금물, 두 비율 비교, 이익과 할인, 올렸다 내린 값, 득표율 역산, 축척 역산
/// - Lv 4 최상위: 소금물 섞기 · 증발 · 소금 더 넣기 · 물 더 넣기, 연속 할인, 원가 · 정가 · 이익률 복합, 표 차로 전체 찾기, 비율의 연쇄
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_ratio_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

ElemAdvancedItem g6RatioLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final p = rnd(r, 2, 60) * 1000, d = pick(r, const [10, 15, 20, 25, 30, 35, 40, 50]);
      final s = p * (100 - d) ~/ 100;
      return advNum('정가가 $p원인 운동화를 $s원에 샀다. 이 운동화의 할인율은 몇 %인지 구하시오.', d,
          '할인 금액은 $p − $s = ${p - s}원이에요. 할인율은 ${p - s} ÷ $p × 100 = $d%예요.', ['($p − $s) ÷ $p × 100 = $d']);
    case 1:
      final n = pick(r, const [10, 20, 25, 50]), m = rnd(r, 1, n - 1);
      return advNum('농구 선수가 자유투를 $n번 던져 $m번 넣었다. 이 선수의 자유투 실패율은 몇 %인지 구하시오.', (n - m) * 100 ~/ n,
          '넣지 못한 횟수는 $n − $m = ${n - m}번이에요. 실패율은 ${n - m} ÷ $n × 100 = ${(n - m) * 100 ~/ n}%예요.',
          ['($n − $m) ÷ $n × 100 = ${(n - m) * 100 ~/ n}']);
    case 2:
      final t = rnd(r, 20, 32), b = rnd(r, 8, t - 8);
      if (b * 2 == t) return g6RatioLv2(r, i + 10);
      return advFrac(r, '우리 반 학생 $t명 중 남학생은 $b명이다. 남학생 수에 대한 여학생 수의 비율을 기약분수로 나타내시오.', t - b, b,
          '여학생은 $t − $b = ${t - b}명이에요. 기준량은 남학생 수이니 비율은 ${t - b} ÷ $b = ${yeyo(frMixedS(t - b, b))}.', ['($t − $b) ÷ $b = ${qv(t - b, b)}']);
    case 3:
      final p = rnd(r, 5, 50) * 10000, rate = rnd(r, 1, 6);
      final q = p + p * rate ~/ 100;
      return advNum('은행에 $p원을 예금했더니 1년 뒤에 $q원이 되었다. 1년 동안의 이자율은 몇 %인지 구하시오.', rate,
          '이자는 $q − $p = ${q - p}원이에요. 이자율은 ${q - p} ÷ $p × 100 = $rate%예요.', ['($q − $p) ÷ $p × 100 = $rate']);
    case 4:
      final p = rnd(r, 10, 80) * 1000, d = pick(r, const [10, 20, 25, 30, 40]), c = pick(r, const [1000, 2000, 3000]);
      final pay = p * (100 - d) ~/ 100 - c;
      return advNum('정가가 $p원인 가방을 $d% 할인한 가격에서 다시 $c원짜리 할인 쿠폰을 사용하여 샀다. 가방값으로 낸 돈은 얼마인지 구하시오.', pay,
          '$d% 할인한 가격은 $p × ${100 - d} ÷ 100 = ${p * (100 - d) ~/ 100}원이에요. 쿠폰을 쓰면 ${p * (100 - d) ~/ 100} − $c = $pay원이에요.',
          ['$p × (100 − $d) ÷ 100 − $c = $pay']);
    case 5:
      final n = pick(r, const [1000, 2000, 5000, 10000, 20000, 50000]), a = rnd(r, 2, 15);
      return advNum('실제 거리에 대한 지도에서의 거리의 비율이 1/$n인 지도가 있다. 이 지도에서 ${a}cm인 두 곳 사이의 실제 거리는 몇 m인지 구하시오.', a * n ~/ 100,
          '실제 거리는 지도에서의 거리의 $n배, $a × $n = ${a * n}cm예요. 100cm = 1m이니 ${a * n ~/ 100}m예요.', ['$a × $n ÷ 100 = ${a * n ~/ 100}']);
    case 6:
      final t1 = rnd(r, 2, 5), t2 = rnd(r, 2, 5), v1 = rnd(r, 50, 99), v2 = rnd(r, 50, 99);
      if (v1 == v2) return g6RatioLv2(r, i + 10);
      final ans = v1 > v2 ? '가 자동차' : '나 자동차';
      return advChoice(r, '가 자동차는 $t1시간 동안 ${v1 * t1}km를 가고, 나 자동차는 $t2시간 동안 ${v2 * t2}km를 간다. 걸린 시간에 대한 간 거리의 비율이 더 큰 자동차를 고르시오.', ans,
          ['가 자동차', '나 자동차'],
          '가 자동차는 ${v1 * t1} ÷ $t1 = $v1, 나 자동차는 ${v2 * t2} ÷ $t2 = ${yeyo('$v2')}. 비율이 클수록 더 빨라요.',
          ['${v1 * t1} ÷ $t1 = $v1', '${v2 * t2} ÷ $t2 = $v2']);
    case 7:
      final a = rnd(r, 3, 25), dn = rnd(r, 30, 900);
      final names = pick(r, const ['가 마을', '나 마을', '다 마을', '라 마을']);
      return advNum('$names의 넓이는 ${a}km²이고 인구는 ${a * dn}명이다. $names의 넓이에 대한 인구의 비율(인구 밀도)을 구하시오.', dn,
          '(인구) ÷ (넓이) = ${a * dn} ÷ $a = ${yeyo('$dn')}. 1km²에 $dn명이 사는 셈이에요.', ['${a * dn} ÷ $a = $dn']);
    case 8:
      final t = pick(r, const [100, 200, 250, 400, 500]), p = rnd(r, 2, 20);
      final s = t * p ~/ 100;
      if (s * 100 != t * p) return g6RatioLv2(r, i + 10);
      return advNum('물 ${t - s}g에 소금 ${s}g을 넣어 모두 녹였다. 소금물 양에 대한 소금 양의 비율은 몇 %인지 구하시오.', p,
          '소금물은 ${t - s} + $s = ${t}g이에요. 기준량은 소금물 전체이니 $s ÷ $t × 100 = $p%예요.', ['$s ÷ (${t - s} + $s) × 100 = $p']);
    default:
      final n = pick(r, const [200, 250, 300, 400, 500]), a = rnd(r, 6, 10) * 5, b = rnd(r, 4, 8) * 5;
      final ca = n * a ~/ 100, cb = n * b ~/ 100;
      if (a + b >= 95 || ca * 100 != n * a || cb * 100 != n * b) return g6RatioLv2(r, i + 10);
      final c = n - ca - cb;
      return advNum('반장 선거에서 $n명이 투표했다. 가 후보의 득표율은 $a%, 나 후보의 득표율은 $b%이고 나머지 표는 모두 다 후보가 받았다. 다 후보가 받은 표는 몇 표인지 구하시오.', c,
          '가 후보는 $n × $a ÷ 100 = $ca표, 나 후보는 $n × $b ÷ 100 = $cb표예요. 다 후보는 $n − $ca − $cb = $c표예요.',
          ['$n − $n × $a ÷ 100 − $n × $b ÷ 100 = $c']);
  }
}

ElemAdvancedItem g6RatioLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final p = rnd(r, 3, 60) * 1000, d = pick(r, const [10, 20, 25, 30, 40]), c = pick(r, const [500, 1000, 2000]);
      final s = p * (100 - d) ~/ 100 - c;
      return advNum('어떤 물건을 정가에서 $d% 할인한 다음, 다시 $c원을 더 깎아 $s원에 샀다. 이 물건의 정가는 얼마인지 구하시오.', p,
          '거꾸로 생각해요. $c원을 깎기 전 가격은 $s + $c = ${s + c}원이고, 이것은 정가의 ${100 - d}%예요. 정가는 ${s + c} ÷ ${100 - d} × 100 = $p원이에요.',
          ['($s + $c) ÷ (100 − $d) × 100 = $p']);
    case 1:
      final s = rnd(r, 2, 12) * 5, q = pick(r, const [4, 5, 8, 10]), p = pick(r, const [10, 12, 15, 20, 25]);
      final w0 = s * 100 ~/ p, w1 = s * 100 ~/ q;
      if (s * 100 % p != 0 || s * 100 % q != 0 || w1 <= w0) return g6RatioLv3(r, i + 10);
      return advNum('진하기가 $p%인 소금물 ${w0}g에 물 ${w1 - w0}g을 더 부었다. 새로 만든 소금물의 진하기는 몇 %인지 구하시오.', q,
          '소금은 $w0 × $p ÷ 100 = ${s}g이고 물을 더 부어도 그대로예요. 소금물은 ${w1}g이 되니 $s ÷ $w1 × 100 = $q%예요.',
          ['$w0 × $p ÷ 100 ÷ ($w0 + ${w1 - w0}) × 100 = $q']);
    case 2:
      final b1 = pick(r, const [20, 25, 30]), b2 = pick(r, const [24, 28, 32]), a1 = rnd(r, 3, b1 - 3), a2 = rnd(r, 3, b2 - 3);
      final c = cmpFrac(a1, b1, a2, b2);
      final ans = c > 0 ? '가 반' : (c < 0 ? '나 반' : '두 반이 같다');
      return advChoice(r, '가 반은 학생 $b1명 중 $a1명이, 나 반은 학생 $b2명 중 $a2명이 안경을 썼다. 반 학생 수에 대한 안경을 쓴 학생 수의 비율이 더 높은 반을 고르시오.', ans,
          ['가 반', '나 반', '두 반이 같다'],
          '가 반은 $a1/$b1, 나 반은 $a2/${yeyo('$b2')}. 분모를 같게 하면 ${a1 * b2}/${waGwa(b1 * b2)} ${a2 * b1}/${b1 * b2}이니 ${c == 0 ? '두 반이 같아요' : (c > 0 ? '가 반이 더 높아요' : '나 반이 더 높아요')}.',
          ['$a1 × $b2 = ${a1 * b2}', '$a2 × $b1 = ${a2 * b1}']);
    case 3:
      final c = rnd(r, 2, 50) * 1000, a = pick(r, const [20, 30, 40, 50]), d = pick(r, const [10, 20]);
      final price = c * (100 + a) ~/ 100, sale = price * (100 - d) ~/ 100;
      if (sale <= c) return g6RatioLv3(r, i + 10);
      return advNum('원가가 $c원인 물건에 원가의 $a%만큼 이익을 붙여 정가를 정했다. 이 물건을 정가의 $d%를 할인하여 팔았다면 이익은 얼마인지 구하시오.', sale - c,
          '정가는 $c × ${100 + a} ÷ 100 = $price원, 판매 가격은 $price × ${100 - d} ÷ 100 = $sale원이에요. 이익은 $sale − $c = ${sale - c}원이에요.',
          ['$c × (100 + $a) ÷ 100 × (100 − $d) ÷ 100 − $c = ${sale - c}']);
    case 4:
      final p = rnd(r, 1, 30) * 10000, a = pick(r, const [10, 20, 30]);
      final up = p * (100 + a) ~/ 100, down = up * (100 - a) ~/ 100;
      return advNum('$p원이던 물건값을 $a% 올렸다가, 올린 가격에서 다시 $a% 내렸다. 처음 가격과 마지막 가격의 차는 얼마인지 구하시오.', p - down,
          '올린 가격은 $up원, 다시 내린 가격은 $up × ${100 - a} ÷ 100 = $down원이에요. 기준량이 달라서 처음으로 돌아오지 않아요. 차는 $p − $down = ${p - down}원이에요.',
          ['$p − $p × (100 + $a) ÷ 100 × (100 − $a) ÷ 100 = ${p - down}']);
    case 5:
      final base = rnd(r, 4, 60) * 10, rq = pick(r, const [5, 25, 75, 4, 8, 12, 15, 35]); // 비율 rq/100
      final cmp = base * rq ~/ 100;
      if (cmp * 100 != base * rq) return g6RatioLv3(r, i + 10);
      return advNum('비교하는 양이 $cmp이고 비율이 ${dq(rq, 2)}일 때, 기준량을 구하시오.', base,
          '비율 = (비교하는 양) ÷ (기준량)이니 (기준량) × ${dq(rq, 2)} = ${yeyo('$cmp')}. 비율 ${eunNeun(dq(rq, 2))} $rq%이니 기준량은 $cmp ÷ $rq × 100 = ${yeyo('$base')}.',
          ['$cmp ÷ ${dq(rq, 2)} = $base']);
    case 6:
      final s1 = rnd(r, 10, 40), t1 = pick(r, const [100, 200, 250]), s2 = rnd(r, 10, 40), t2 = pick(r, const [150, 300, 400]);
      final c = cmpFrac(s1, t1, s2, t2);
      final ans = c > 0 ? '가 소금물' : (c < 0 ? '나 소금물' : '두 소금물이 같다');
      return advChoice(r, '가 소금물은 소금물 ${t1}g에 소금 ${s1}g이, 나 소금물은 소금물 ${t2}g에 소금 ${s2}g이 녹아 있다. 더 진한 소금물을 고르시오.', ans,
          ['가 소금물', '나 소금물', '두 소금물이 같다'],
          '소금물 양에 대한 소금 양의 비율을 비교해요. 가는 $s1/$t1, 나는 $s2/$t2이고, ${s1 * t2}/${waGwa(t1 * t2)} ${s2 * t1}/${eulReul(t1 * t2)} 비교하면 돼요.',
          ['$s1 × $t2 = ${s1 * t2}', '$s2 × $t1 = ${s2 * t1}']);
    case 7:
      final n = pick(r, const [200, 300, 400, 500, 600, 800]), p = pick(r, const [20, 25, 30, 35, 40, 45]), q = pick(r, const [10, 15, 20, 30]);
      final x = n * p ~/ 100, y = n * q ~/ 100;
      if (x * 100 != n * p || y * 100 != n * q || p + q >= 100) return g6RatioLv3(r, i + 10);
      return advNum('학생회장 선거에서 가 후보는 $x표를 얻어 득표율이 $p%였다. 나 후보의 득표율이 $q%라면 나 후보는 몇 표를 얻었는지 구하시오.', y,
          '전체 투표 수는 $x ÷ $p × 100 = $n표예요. 나 후보는 $n × $q ÷ 100 = $y표예요.', ['$x ÷ $p × 100 × $q ÷ 100 = $y']);
    case 8:
      final n = pick(r, const [10000, 20000, 25000, 50000, 100000]), d = rnd(r, 1, 12);
      final cm = d * 100000 ~/ n;
      return advNum('실제 거리에 대한 지도에서의 거리의 비율이 1/$n인 지도가 있다. 실제 거리가 ${d}km인 두 곳은 이 지도에서 몇 cm 떨어져 있는지 구하시오.', cm,
          '${d}km = ${d * 1000}m = ${d * 100000}cm예요. 지도에서의 거리는 ${d * 100000} ÷ $n = ${cm}cm예요.', ['$d × 100000 ÷ $n = $cm']);
    default:
      final (a, b) = pick(r, const [(3, 4), (4, 5), (2, 3), (5, 6), (3, 5), (5, 7)]);
      final t = (a + b) * rnd(r, 2, 4);
      return advNum('남학생 수에 대한 여학생 수의 비율이 $a/$b인 동아리가 있다. 동아리 학생이 모두 $t명일 때, 여학생은 몇 명인지 구하시오.', t * a ~/ (a + b),
          '남학생을 ${euro(b)} 보면 여학생은 ${yeyo('$a')}. 전체 ${a + b} 중 여학생이 $a이니 $t ÷ ${a + b} × $a = ${t * a ~/ (a + b)}명이에요.',
          ['$t ÷ ($a + $b) × $a = ${t * a ~/ (a + b)}']);
  }
}

ElemAdvancedItem g6RatioLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 100; t++) {
        final p = rnd(r, 3, 15), q = rnd(r, 3, 15), w1 = rnd(r, 1, 6) * 100, w2 = rnd(r, 1, 6) * 50;
        if (p == q || (p * w1 + q * w2) % (w1 + w2) != 0 || (p * w1) % 100 != 0 || (q * w2) % 100 != 0) continue;
        final m = (p * w1 + q * w2) ~/ (w1 + w2);
        return advNum('진하기가 $p%인 소금물 ${w1}g과 진하기가 $q%인 소금물 ${w2}g을 섞었다. 섞은 소금물의 진하기는 몇 %인지 구하시오.', m,
            '소금의 양은 ${w1 * p ~/ 100}g과 ${w2 * q ~/ 100}g, 모두 ${(p * w1 + q * w2) ~/ 100}g이에요. 소금물은 ${w1 + w2}g이니 ${(p * w1 + q * w2) ~/ 100} ÷ ${w1 + w2} × 100 = $m%예요.',
            ['($w1 × $p ÷ 100 + $w2 × $q ÷ 100) ÷ ($w1 + $w2) × 100 = $m']);
      }
      return g6RatioLv4(r, i + 1);
    case 1:
      for (var t = 0; t < 100; t++) {
        final p = rnd(r, 4, 12), w = rnd(r, 2, 8) * 100, q = rnd(r, p + 1, 25);
        final s = w * p ~/ 100;
        if (s * 100 != w * p || s * 100 % q != 0) continue;
        final w2 = s * 100 ~/ q;
        return advNum('진하기가 $p%인 소금물 ${w}g을 끓여 물 ${w - w2}g을 증발시켰다. 남은 소금물의 진하기는 몇 %인지 구하시오.', q,
            '소금은 $w × $p ÷ 100 = ${s}g이고 증발해도 줄지 않아요. 소금물은 $w − ${w - w2} = ${w2}g이니 $s ÷ $w2 × 100 = $q%예요.',
            ['$w × $p ÷ 100 ÷ ($w − ${w - w2}) × 100 = $q']);
      }
      return g6RatioLv4(r, i + 1);
    case 2:
      final a = pick(r, const [10, 20, 30, 40]), b = pick(r, const [10, 20, 30]);
      final tot = 100 - (100 - a) * (100 - b) ~/ 100;
      return advNum('어떤 옷을 정가의 $a%를 할인하여 팔다가, 할인한 가격에서 다시 $b%를 할인하여 팔았다. 처음 정가에 대한 전체 할인율은 몇 %인지 구하시오.', tot,
          '정가를 100으로 보면 첫 할인 뒤 ${100 - a}, 다시 $b% 할인하면 ${100 - a} × ${100 - b} ÷ 100 = ${yeyo('${(100 - a) * (100 - b) ~/ 100}')}. 전체 할인율은 100 − ${(100 - a) * (100 - b) ~/ 100} = $tot%예요. $a + $b = ${a + b}%가 아니에요.',
          ['100 − (100 − $a) × (100 − $b) ÷ 100 = $tot']);
    case 3:
      final c = rnd(r, 2, 40) * 1000, a = pick(r, const [30, 40, 50]), b = pick(r, const [10, 15, 20, 25]);
      final s = c * (a - b) ~/ 100;
      return advNum('어떤 물건에 원가의 $a%만큼 이익을 붙여 정가를 정했다. 정가에서 $s원을 할인하여 팔았더니 원가의 $b%만큼 이익을 얻었다. 이 물건의 원가는 얼마인지 구하시오.', c,
          '할인한 $s원은 원가의 $a% − $b% = ${a - b}%예요. 원가는 $s ÷ ${a - b} × 100 = $c원이에요.',
          ['$s ÷ ($a − $b) × 100 = $c', '$c × (100 + $a) ÷ 100 − $s = $c × (100 + $b) ÷ 100']);
    case 4:
      for (var t = 0; t < 100; t++) {
        final p = rnd(r, 2, 10), q = rnd(r, p + 2, 25), w = rnd(r, 2, 9) * 100;
        if ((w * (q - p)) % (100 - q) != 0 || (w * p) % 100 != 0) continue;
        final x = w * (q - p) ~/ (100 - q);
        return advNum('진하기가 $p%인 소금물 ${w}g에 소금을 더 넣어 진하기가 $q%인 소금물을 만들려고 한다. 소금을 몇 g 더 넣어야 하는지 구하시오.', x,
            '처음 소금은 ${w * p ~/ 100}g이에요. 소금 □g을 넣으면 (${w * p ~/ 100} + □) ÷ ($w + □) × 100 = ${iGa(q)} 되어야 해요. 물 ${w - w * p ~/ 100}g은 그대로이고, 이것이 새 소금물의 ${100 - q}%이니 새 소금물은 ${w + x}g, □ = ${yeyo('$x')}.',
            ['($w × $p ÷ 100 + $x) ÷ ($w + $x) × 100 = $q']);
      }
      return g6RatioLv4(r, i + 1);
    case 5:
      for (var t = 0; t < 100; t++) {
        final p = rnd(r, 6, 20), q = rnd(r, 2, p - 2), w = rnd(r, 1, 6) * 100;
        if ((w * (p - q)) % q != 0 || (w * p) % 100 != 0) continue;
        final x = w * (p - q) ~/ q;
        return advNum('진하기가 $p%인 소금물 ${w}g에 물을 더 부어 진하기가 $q%인 소금물을 만들려고 한다. 물을 몇 g 더 부어야 하는지 구하시오.', x,
            '소금은 $w × $p ÷ 100 = ${w * p ~/ 100}g이에요. 이것이 새 소금물의 $q%이니 새 소금물은 ${w * p ~/ 100} ÷ $q × 100 = ${w + x}g이에요. 더 부을 물은 ${w + x} − $w = ${x}g이에요.',
            ['$w × $p ÷ 100 ÷ $q × 100 − $w = $x']);
      }
      return g6RatioLv4(r, i + 1);
    case 6:
      final v = pick(r, const [200, 250, 300, 400, 500]), p = pick(r, const [55, 60, 65, 70, 75]);
      final a = v * p ~/ 100;
      if (a * 100 != v * p) return g6RatioLv4(r, i + 10);
      final d = a - (v - a), bad = rnd(r, 3, 20);
      return advNum('두 후보가 나선 선거에서 무효표 $bad표를 뺀 나머지 표를 가 후보와 나 후보가 나누어 가졌다. 가 후보는 유효표의 $p%를 얻었고, 두 후보의 표 차는 $d표였다. 전체 투표 수는 몇 표인지 구하시오.', v + bad,
          '나 후보는 유효표의 ${100 - p}%이니 표 차는 유효표의 ${2 * p - 100}%예요. 유효표는 $d ÷ ${2 * p - 100} × 100 = $v표이고, 무효표를 더하면 ${v + bad}표예요.',
          ['$d ÷ ($p × 2 − 100) × 100 + $bad = ${v + bad}']);
    case 7:
      final c = rnd(r, 2, 20) * 1000, a = pick(r, const [20, 30, 40, 50]), b = pick(r, const [10, 20, 30]), n = rnd(r, 10, 40), m = rnd(r, 5, n - 3);
      final price = c * (100 + a) ~/ 100, sale = price * (100 - b) ~/ 100;
      final profit = price * m + sale * (n - m) - c * n;
      if (profit <= 0) return g6RatioLv4(r, i + 10);
      return advNum('원가가 $c원인 물건을 $n개 사 와서 원가의 $a%만큼 이익을 붙여 정가를 정했다. 그중 $m개는 정가에 팔고, 나머지는 정가의 $b%를 할인하여 모두 팔았다. 이익은 모두 얼마인지 구하시오.', profit,
          '정가는 $price원, 할인한 가격은 $sale원이에요. 판 돈은 $price × $m + $sale × ${n - m} = ${price * m + sale * (n - m)}원이고 원가의 합은 ${c * n}원이니 이익은 $profit원이에요.',
          ['$c × (100 + $a) ÷ 100 × $m + $c × (100 + $a) ÷ 100 × (100 − $b) ÷ 100 × ${n - m} − $c × $n = $profit']);
    case 8:
      final a = pick(r, const [20, 25, 40, 50, 60, 75, 80]), b = pick(r, const [20, 25, 40, 50, 60, 75, 80]), cc = rnd(r, 1, 20) * 400;
      final bb = cc * b ~/ 100, aa = bb * a ~/ 100;
      if (bb * 100 != cc * b || aa * 100 != bb * a) return g6RatioLv4(r, i + 10);
      return advNum('수 ㉮는 수 ㉯의 $a%이고, 수 ㉯는 수 ㉰의 $b%이다. ㉮가 $aa일 때 ㉰는 얼마인지 구하시오.', cc,
          '㉯는 $aa ÷ $a × 100 = ${yeyo('$bb')}. ㉰는 $bb ÷ $b × 100 = ${yeyo('$cc')}.', ['$aa ÷ $a × 100 ÷ $b × 100 = $cc']);
    default:
      for (var t = 0; t < 100; t++) {
        final a1 = rnd(r, 2, 15), a2 = rnd(r, 2, 15), d1 = rnd(r, 10, 90) * 10, d2 = rnd(r, 10, 90) * 10;
        final tot = a1 * d1 + a2 * d2;
        if (tot % (a1 + a2) != 0 || d1 == d2) continue;
        final dn = tot ~/ (a1 + a2);
        return advNum('가 마을은 넓이 ${a1}km²에 ${a1 * d1}명이 살고, 나 마을은 넓이 ${a2}km²에 ${a2 * d2}명이 산다. 두 마을을 합친 지역의 인구 밀도(넓이에 대한 인구의 비율)를 구하시오.', dn,
            '두 마을의 인구 밀도를 그냥 더해 반으로 나누면 안 돼요. 전체 인구 $tot명을 전체 넓이 ${a1 + a2}km²로 나누면 ${yeyo('$dn')}.',
            ['(${a1 * d1} + ${a2 * d2}) ÷ ($a1 + $a2) = $dn']);
      }
      return g6RatioLv4(r, i + 1);
  }
}

final ElemAdvancedLadder g6RatioLadder = ElemAdvancedLadder(
  unitId: 'g6-ratio',
  treeId: '초6-비율-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '백분율 생활 문제',
      summary: '할인율 · 실패율 · 이자율 · 진하기 · 득표 수 · 인구 밀도처럼 생활 속 비율과 백분율을 두 단계로 구해요.',
      typeTitles: const ['할인율 · 이자율', '지도 · 인구 밀도 · 빠르기', '소금물 · 득표 수'],
      seconds: 50,
      gen: g6RatioLv2,
      guideSource: g6RatioGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '기준량 역산 · 비율 비교',
      summary: '정가 · 전체 투표 수 · 기준량을 거꾸로 구하고, 두 비율을 비교하고, 물을 더 넣은 소금물과 올렸다 내린 값을 따져요.',
      typeTitles: const ['정가 · 기준량 역산', '두 비율 비교', '진하기 · 이익 · 축척'],
      seconds: 80,
      gen: g6RatioLv3,
      guideSource: g6RatioGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '소금물 섞기 · 연속 할인 · 이익률',
      summary: '소금물 섞기 · 증발 · 소금과 물 더 넣기, 연속 할인, 원가와 정가와 이익률, 표 차로 전체 찾기, 비율의 연쇄를 해결해요.',
      typeTitles: const ['소금물 섞기 · 증발', '연속 할인 · 이익률', '표 차 · 비율 연쇄 · 인구 밀도'],
      seconds: 100,
      gen: g6RatioLv4,
      guideSource: g6RatioGuideLv4,
    ),
  ],
);
