/// 초6 「비례식과 비례배분」(대단원 `g6-proportion`, 저장 기준 `초6-비례-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 비의 성질(전항과 후항에 같은 수를 곱하거나 나누어도 비율은 같다), 비례식의 성질(외항의 곱 = 내항의 곱), 비례배분(전체 × 전항 ÷ (전항 + 후항))을 쓴다.
/// 답은 자연수 또는 끝자리 0이 없는 유한소수이고 검증식을 함께 낸다.
/// - Lv 2 응용: 비례식의 □, 가장 간단한 자연수의 비, 요리 · 그림자 · 기계, 비례배분, 둘레로 가로 구하기
/// - Lv 3 심화: 세 수 비례배분, 톱니바퀴(반비례), 차 · 한쪽 몫으로 전체, 축척과 넓이, 일하는 사람 수, 투자한 돈
/// - Lv 4 최상위: 두 비의 연결(가 : 나, 나 : 다 → 가 : 나 : 다), 나이 차 일정, 맞물린 톱니가 다시 만나기, 비가 바뀌는 양
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_proportion_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const _names = ['민수', '지아', '예서', '유나', '수지', '태호'];

/// 서로소인 두 수 (a, b), a ≠ b.
(int, int) _cp(Random r, int lo, int hi) {
  while (true) {
    final a = rnd(r, lo, hi), b = rnd(r, lo, hi);
    if (a != b && gcdInt(a, b) == 1) return (a, b);
  }
}

(String, String) _two(Random r) {
  final a = pick<String>(r, _names);
  var b = pick<String>(r, _names);
  while (b == a) {
    b = pick<String>(r, _names);
  }
  return (a, b);
}

ElemAdvancedItem g6ProportionLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _cp(r, 1, 9);
      final k = rnd(r, 2, 9);
      final c = a * k;
      return advNum('비례식 ${dq(a * 2, 1)} : ${dq(b * 2, 1)} = $c : □에서 □ 안에 알맞은 수를 구하시오.', b * k,
          '외항의 곱과 내항의 곱은 같아요. ${dq(a * 2, 1)} × □ = ${dq(b * 2, 1)} × $c이니 □ = ${dq(b * 2, 1)} × $c ÷ ${dq(a * 2, 1)} = ${yeyo('${b * k}')}.',
          ['${dq(b * 2, 1)} × $c ÷ ${dq(a * 2, 1)} = ${b * k}']);
    case 1:
      final b = rnd(r, 2, 9), d = rnd(r, 2, 9);
      final a = coprimeTo(b, rnd(r, 1, b - 1)), c = coprimeTo(d, rnd(r, 1, d - 1));
      if (a >= b || c >= d || a * d == b * c) return g6ProportionLv2(r, i + 10);
      final l = lcmInt(b, d);
      final x = a * l ~/ b, y = c * l ~/ d, g = gcdInt(x, y);
      return advNum('${fr(a, b)} : ${eulReul(fr(c, d))} 가장 간단한 자연수의 비로 나타낼 때, 전항과 후항의 합을 구하시오.', (x + y) ~/ g,
          '두 분모의 최소공배수 ${eulReul(l)} 곱하면 $x : ${yeyo('$y')}. 최대공약수 ${euro(g)} 나누면 ${x ~/ g} : ${y ~/ g}이니 합은 ${yeyo('${(x + y) ~/ g}')}.',
          ['lcm($b, $d) = $l', '$x ÷ gcd($x, $y) + $y ÷ gcd($x, $y) = ${(x + y) ~/ g}']);
    case 2:
      final (a, b) = _cp(r, 2, 9);
      final k = rnd(r, 3, 30) * 5;
      return advNum('밀가루와 설탕을 $a : $b의 비로 섞어 빵 반죽을 만들려고 한다. 밀가루를 ${a * k}g 넣는다면 설탕은 몇 g 넣어야 하는지 구하시오.', b * k,
          '$a : $b = ${a * k} : □로 비례식을 세워요. $a × □ = $b × ${a * k}이니 □ = ${b * k}g이에요.', ['$b × ${a * k} ÷ $a = ${b * k}']);
    case 3:
      final (a, b) = _cp(r, 1, 9);
      final k = rnd(r, 2, 15);
      final (p, q) = _two(r);
      final n = (a + b) * k;
      return advNum('사탕 $n개를 ${waGwa(p)} ${iGa(q)} $a : $b의 비로 나누어 가지려고 한다. ${iGa(p)} 가지는 사탕은 몇 개인지 구하시오.', a * k,
          '전체를 $a + $b = ${euro(a + b)} 보면 ${eunNeun(p)} 그중 ${yeyo('$a')}. $n × ${fr(a, a + b)} = ${a * k}개예요.', ['$n × $a ÷ ($a + $b) = ${a * k}']);
    case 4:
      final a = rnd(r, 1, 4), b = rnd(r, 2, 9) * a, c = rnd(r, 2, 12);
      final real = b * c ~/ a;
      if (b * c % a != 0) return g6ProportionLv2(r, i + 10);
      return advNum('지도에서 ${a}cm는 실제 거리 ${b}km를 나타낸다. 지도에서 ${c}cm인 두 마을 사이의 실제 거리는 몇 km인지 구하시오.', real,
          '$a : $b = $c : □로 비례식을 세우면 $a × □ = $b × ${yeyo('$c')}. □ = ${real}km예요.', ['$b × $c ÷ $a = $real']);
    case 5:
      final (a, b) = _cp(r, 2, 9);
      final k = rnd(r, 2, 12) * 10;
      return advNum('길이가 ${a * 10}cm인 막대의 그림자 길이가 ${b * 10}cm일 때, 같은 시각에 그림자 길이가 ${b * k}cm인 나무의 높이는 몇 cm인지 구하시오.', a * k,
          '(막대) : (그림자) = ${a * 10} : ${b * 10} = ${a * k} : ${b * k}이니 나무의 높이는 ${a * k}cm예요.', ['${a * 10} × ${b * k} ÷ ${b * 10} = ${a * k}']);
    case 6:
      final (a, b) = _cp(r, 2, 9);
      final k = rnd(r, 2, 12);
      return advNum('어떤 기계는 $a분 동안 장난감을 ${b * 3}개 만든다. 같은 빠르기로 장난감 ${b * 3 * k}개를 만드는 데 몇 분이 걸리는지 구하시오.', a * k,
          '$a : ${b * 3} = □ : ${b * 3 * k}이니 □ = $a × ${b * 3 * k} ÷ ${b * 3} = ${a * k}분이에요.', ['$a × ${b * 3 * k} ÷ ${b * 3} = ${a * k}']);
    case 7:
      final (a, b) = _cp(r, 1, 9);
      final k = rnd(r, 2, 12);
      final per = (a + b) * k * 2;
      return advNum('가로와 세로의 비가 $a : $b인 직사각형의 둘레가 ${per}cm이다. 이 직사각형의 가로는 몇 cm인지 구하시오.', a * k,
          '가로와 세로의 합은 $per ÷ 2 = ${per ~/ 2}cm예요. ${eulReul(per ~/ 2)} $a : ${euro(b)} 비례배분하면 가로는 ${per ~/ 2} × ${fr(a, a + b)} = ${a * k}cm예요.',
          ['$per ÷ 2 × $a ÷ ($a + $b) = ${a * k}']);
    case 8:
      final (a, b) = _cp(r, 2, 9);
      final k = rnd(r, 2, 6);
      final right = '$a : $b = ${a * k} : ${b * k}';
      final wrong = ['$a : $b = ${b * k} : ${a * k}', '$a : $b = ${a + k} : ${b + k}', '$a : $b = ${a * k} : ${b * k + 1}'];
      return advChoice(r, '비례식을 바르게 세운 것을 고르시오.', right, wrong,
          '외항의 곱과 내항의 곱이 같은 식이 비례식이에요. $a × ${b * k} = $b × ${a * k} = ${a * b * k}이니 ${yeyo(right)}.',
          ['$a × ${b * k} = $b × ${a * k}', '$a × ${a * k} != $b × ${b * k}']);
    default:
      final b = rnd(r, 2, 9), d = rnd(r, 2, 9), m = rnd(r, 1, 6);
      if (b == d) return g6ProportionLv2(r, i + 10);
      final ans = b * m;
      return advNum('비례식 ${fr(1, b)} : ${fr(1, d)} = □ : $ans에서 □ 안에 알맞은 수를 구하시오.', d * m,
          '외항의 곱 = 내항의 곱이에요. ${fr(1, b)} × $ans = ${fr(1, d)} × □이니 □ = ${fr(1, b)} × $ans ÷ ${fr(1, d)} = ${yeyo('${d * m}')}.',
          ['1/$b × $ans ÷ (1/$d) = ${d * m}']);
  }
}

ElemAdvancedItem g6ProportionLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final a = rnd(r, 1, 5), b = rnd(r, 1, 5), c = rnd(r, 1, 5), k = rnd(r, 50, 400) * 10;
      if (a == b && b == c) return g6ProportionLv3(r, i + 10);
      final n = (a + b + c) * k, top = [a, b, c].reduce(max);
      return advNum('$n원을 세 사람이 $a : $b : $c의 비로 나누어 가졌다. 가장 많이 받은 사람은 몇 원을 받았는지 구하시오.', top * k,
          '전체를 $a + $b + $c = ${euro(a + b + c)} 보면 가장 많이 받은 사람은 $top만큼이에요. $n × ${fr(top, a + b + c)} = ${top * k}원이에요.',
          ['$n × $top ÷ ($a + $b + $c) = ${top * k}']);
    case 1:
      final a = rnd(r, 12, 60), b = rnd(r, 12, 60), n = rnd(r, 2, 20);
      if (a == b || a * n % b != 0) return g6ProportionLv3(r, i + 10);
      return advNum('톱니 수가 $a개인 톱니바퀴 가와 톱니 수가 $b개인 톱니바퀴 나가 맞물려 돌고 있다. 가가 $n바퀴 도는 동안 나는 몇 바퀴 도는지 구하시오.', a * n ~/ b,
          '맞물린 톱니 수는 같아요. 가가 $n바퀴 돌면 톱니 $a × $n = ${a * n}개가 지나가니 나는 ${a * n} ÷ $b = ${a * n ~/ b}바퀴 돌아요.',
          ['$a × $n ÷ $b = ${a * n ~/ b}']);
    case 2:
      final (m, n) = _cp(r, 2, 9);
      final k = rnd(r, 2, 8);
      final x = n * k;
      return advNum('맞물려 도는 두 톱니바퀴 가와 나가 있다. 같은 시간 동안 가는 $m바퀴, 나는 $n바퀴 돈다. 가의 톱니가 $x개일 때, 나의 톱니는 몇 개인지 구하시오.', m * k,
          '(톱니 수) × (회전수)가 같으니 톱니 수의 비는 회전수의 비를 거꾸로 한 $n : ${yeyo('$m')}. $x × $m ÷ $n = ${m * k}개예요.',
          ['$x × $m ÷ $n = ${m * k}']);
    case 3:
      final (a, b) = _cp(r, 1, 9);
      final k = rnd(r, 2, 20) * 100;
      final d = (a - b).abs() * k;
      return advNum('어떤 돈을 형과 동생이 $a : $b의 비로 나누었더니 두 사람이 받은 돈의 차가 $d원이었다. 나누기 전의 돈은 모두 몇 원인지 구하시오.', (a + b) * k,
          '비의 차 ${iGa((a - b).abs())} $d원이니 1은 $k원이에요. 전체는 $k × ${a + b} = ${(a + b) * k}원이에요.',
          ['$d ÷ ${(a - b).abs()} × ($a + $b) = ${(a + b) * k}']);
    case 4:
      final (a, b) = _cp(r, 1, 9);
      final k = rnd(r, 3, 25) * 10;
      final (p, q) = _two(r);
      return advNum('색종이를 ${waGwa(p)} ${iGa(q)} $a : $b의 비로 나누어 가졌더니 ${eunNeun(p)} ${a * k}장을 가졌다. 처음 색종이는 모두 몇 장인지 구하시오.', (a + b) * k,
          '$a : ${a + b} = ${a * k} : □이니 □ = ${a * k} × ${a + b} ÷ $a = ${(a + b) * k}장이에요.', ['${a * k} × ($a + $b) ÷ $a = ${(a + b) * k}']);
    case 5:
      final s = pick<int>(r, const [100, 200, 500, 1000]);
      final w = rnd(r, 2, 12), h = rnd(r, 2, 10);
      final rw = w * s, rh = h * s; // cm
      final area = rw * rh ~/ 10000; // m²
      if (rw * rh % 10000 != 0) return g6ProportionLv3(r, i + 10);
      return advNum('축척이 1 : $s인 지도에서 가로 ${w}cm, 세로 ${h}cm인 직사각형 모양 땅이 있다. 이 땅의 실제 넓이는 몇 m²인지 구하시오.', area,
          '실제 가로는 $w × $s = ${rw}cm = ${dq(rw, 2)}m, 세로는 ${rh}cm = ${dq(rh, 2)}m예요. 넓이는 ${dq(rw, 2)} × ${dq(rh, 2)} = ${area}m²예요.',
          ['$w × $s ÷ 100 × ($h × $s ÷ 100) = $area']);
    case 6:
      final a = rnd(r, 2, 12), b = rnd(r, 2, 15), c = rnd(r, 2, 12);
      if (a == c || a * b % c != 0) return g6ProportionLv3(r, i + 10);
      return advNum('어떤 일을 $a명이 함께 하면 $b일이 걸린다. 한 사람이 하루에 하는 일의 양이 모두 같을 때, 같은 일을 $c명이 함께 하면 며칠이 걸리는지 구하시오.', a * b ~/ c,
          '전체 일의 양은 $a × $b = ${a * b}(사람 × 일)이에요. $c명이면 ${a * b} ÷ $c = ${a * b ~/ c}일이 걸려요.', ['$a × $b ÷ $c = ${a * b ~/ c}']);
    case 7:
      final (a, b) = _cp(r, 1, 9);
      final u = rnd(r, 2, 9) * 10000, k = rnd(r, 2, 20) * 1000;
      final (p, q) = _two(r);
      return advNum('${eunNeun(p)} ${a * u}원, ${eunNeun(q)} ${b * u}원을 내어 장사를 하였다. 이익금 ${(a + b) * k}원을 낸 돈의 비로 나누어 가질 때, ${iGa(p)} 받는 이익금은 몇 원인지 구하시오.', a * k,
          '낸 돈의 비는 ${a * u} : ${b * u} = $a : ${yeyo('$b')}. ${(a + b) * k} × ${fr(a, a + b)} = ${a * k}원이에요.',
          ['${(a + b) * k} × ${a * u} ÷ (${a * u} + ${b * u}) = ${a * k}']);
    case 8:
      final (a, b) = _cp(r, 2, 9);
      final k = rnd(r, 2, 10) * 2;
      final (p, q) = _two(r);
      final big = max(a, b) * k, small = min(a, b) * k;
      final (bigName, smallName) = a > b ? (p, q) : (q, p);
      return advNum('${waGwa(p)} ${iGa(q)} 가진 구슬 수의 비는 $a : $b이고, 구슬은 모두 ${(a + b) * k}개이다. ${iGa(bigName)} $smallName에게 구슬 몇 개를 주면 두 사람의 구슬 수가 같아지는지 구하시오.', (big - small) ~/ 2,
          '${eunNeun(p)} ${a * k}개, ${eunNeun(q)} ${b * k}개예요. 차 ${big - small}개의 절반을 주면 같아지니 ${(big - small) ~/ 2}개예요.',
          ['(${(a + b) * k} × ${max(a, b)} ÷ ($a + $b) − ${(a + b) * k} × ${min(a, b)} ÷ ($a + $b)) ÷ 2 = ${(big - small) ~/ 2}']);
    default:
      final (a, b) = _cp(r, 1, 6);
      final k = rnd(r, 2, 9);
      return advNum('가로와 세로의 비가 $a : $b인 직사각형의 넓이가 ${a * b * k * k}cm²이다. 이 직사각형의 둘레는 몇 cm인지 구하시오.', 2 * (a + b) * k,
          '가로를 $a × □, 세로를 $b × □라 하면 ${a * b} × □ × □ = ${a * b * k * k}이니 □ × □ = ${k * k}, □ = ${yeyo('$k')}. 가로 ${a * k}cm, 세로 ${b * k}cm이니 둘레는 ${2 * (a + b) * k}cm예요.',
          ['${a * b * k * k} ÷ ${a * b} = $k × $k', '($a × $k + $b × $k) × 2 = ${2 * (a + b) * k}']);
  }
}

ElemAdvancedItem g6ProportionLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _cp(r, 1, 7);
      final (c, d) = _cp(r, 1, 7);
      final l = lcmInt(b, c);
      final x = a * l ~/ b, y = l, z = d * l ~/ c;
      final g = gcdAll([x, y, z]);
      final (x1, y1, z1) = (x ~/ g, y ~/ g, z ~/ g);
      final k = rnd(r, 2, 12) * 10;
      final n = (x1 + y1 + z1) * k;
      return advNum('가 : 나 = $a : $b이고 나 : 다 = $c : $d이다. 구슬 $n개를 가, 나, 다가 이 비로 나누어 가질 때, 다가 가지는 구슬은 몇 개인지 구하시오.', z1 * k,
          '나를 ${waGwa(b)} $c의 최소공배수 ${euro(l)} 맞추면 가 : 나 : 다 = $x : $y : ${yeyo('$z')}. 간단히 하면 $x1 : $y1 : $z1이니 다는 $n × ${fr(z1, x1 + y1 + z1)} = ${z1 * k}개예요.',
          ['lcm($b, $c) = $l', '$n × $z1 ÷ ($x1 + $y1 + $z1) = ${z1 * k}', '$a × $l ÷ $b ÷ $x1 = $d × $l ÷ $c ÷ $z1']);
    case 1:
      while (true) {
        final (p, q) = _cp(r, 2, 7);
        if (p <= q) continue;
        final k = rnd(r, 4, 15), t = rnd(r, 2, 15);
        final f = p * k - t, s = q * k - t;
        if (s < 4 || f > 60) continue;
        return advNum('올해 아버지는 $f살, 아들은 $s살이다. 아버지와 아들의 나이의 비가 $p : ${iGa(q)} 되는 것은 몇 년 후인지 구하시오.', t,
            '두 사람의 나이 차 ${f - s}살은 늘 같아요. 비의 차 ${iGa(p - q)} ${f - s}살이니 1은 ${yeyo('${(f - s) ~/ (p - q)}살')}. 그때 아들은 $q × ${(f - s) ~/ (p - q)} = ${yeyo('${q * k}살')}. ${q * k} − $s = $t년 후예요.',
            ['${f - s} ÷ ${p - q} × $q − $s = $t', '$f ÷ $s != $p ÷ $q']);
      }
    case 2:
      final (a, b) = _cp(r, 2, 6);
      final (c, d) = _cp(r, 2, 6);
      if (a * d == b * c) return g6ProportionLv4(r, i + 10);
      // 가 × a/b = 나 × c/d → 가 : 나 = c/d : a/b = c×b : a×d
      final x = c * b, y = a * d, g = gcdInt(x, y);
      final k = rnd(r, 2, 10);
      final n = (x + y) ~/ g * k;
      return advNum('두 수 가와 나의 합은 $n이다. 가의 ${waGwa(fr(a, b))} 나의 ${iGa(fr(c, d))} 같을 때, 가는 얼마인지 구하시오.', x ~/ g * k,
          '가 × ${fr(a, b)} = 나 × ${fr(c, d)}이니 가 : 나 = ${fr(c, d)} : ${fr(a, b)} = ${x ~/ g} : ${yeyo('${y ~/ g}')}. 가는 $n × ${fr(x ~/ g, (x + y) ~/ g)} = ${yeyo('${x ~/ g * k}')}.',
          ['${x ~/ g * k} × ${fr(a, b)} = ${y ~/ g * k} × ${fr(c, d)}', '$n × ${x ~/ g} ÷ ${(x + y) ~/ g} = ${x ~/ g * k}']);
    case 3:
      final a = rnd(r, 8, 40), b = rnd(r, 8, 40);
      if (a == b || gcdInt(a, b) == 1 && a * b > 600) return g6ProportionLv4(r, i + 10);
      final l = lcmInt(a, b);
      return advNum('톱니 수가 $a개인 톱니바퀴 가와 $b개인 톱니바퀴 나가 맞물려 있다. 처음 맞물렸던 두 톱니가 다시 처음으로 맞물리려면 가는 적어도 몇 바퀴 돌아야 하는지 구하시오.', l ~/ a,
          '지나간 톱니 수가 ${waGwa(a)} $b의 공배수일 때 다시 맞물려요. 최소공배수는 $l이니 가는 $l ÷ $a = ${l ~/ a}바퀴 돌아야 해요.',
          ['lcm($a, $b) ÷ $a = ${l ~/ a}']);
    case 4:
      while (true) {
        final (a, b) = _cp(r, 1, 7);
        final (c, d) = _cp(r, 1, 9);
        final den = c * b - d * a;
        if (den <= 0) continue;
        final x = rnd(r, 1, 6) * den;
        final k = d * x ~/ den;
        if (k < 2 || k > 30) continue;
        final (p, q) = _two(r);
        return advNum('${waGwa(p)} ${iGa(q)} 가진 카드 수의 비는 $a : $b이다. ${iGa(p)} 카드 $x장을 더 받았더니 비가 $c : ${iGa(d)} 되었다. 처음 ${iGa(p)} 가진 카드는 몇 장인지 구하시오.', a * k,
            '$q의 카드 수는 그대로예요. 처음 ${eulReul(p)} $a × □, ${eulReul(q)} $b × □라 하면 ($a × □ + $x) : ($b × □) = $c : $d이니 $d × ($a × □ + $x) = $c × $b × □, □ = ${yeyo('$k')}. 처음 ${eunNeun(p)} ${a * k}장이에요.',
            ['$d × ($a × $k + $x) = $c × $b × $k', '$a × $k = ${a * k}']);
      }
    case 5:
      while (true) {
        final (a, b) = _cp(r, 2, 9); // 물 : 원액
        final (c, d) = _cp(r, 2, 9);
        if (d * a <= c * b) continue; // 원액 비율이 늘어나야
        final k = rnd(r, 2, 12) * 10;
        final w = a * k, j = b * k;
        if (w * d % c != 0) continue;
        final j2 = w * d ~/ c;
        return advNum('물과 매실 원액을 $a : $b의 비로 섞어 매실 음료 ${w + j}mL를 만들었다. 여기에 매실 원액을 더 넣어 물과 원액의 비를 $c : ${euro(d)} 만들려면 원액을 몇 mL 더 넣어야 하는지 구하시오.', j2 - j,
            '처음 물은 ${w + j} × ${fr(a, a + b)} = ${w}mL, 원액은 ${j}mL예요. 물은 그대로이니 $c : $d = $w : □에서 □ = ${yeyo('${j2}mL')}. 더 넣을 원액은 $j2 − $j = ${j2 - j}mL예요.',
            ['$w × $d ÷ $c − ${w + j} × $b ÷ ($a + $b) = ${j2 - j}']);
      }
    case 6:
      final (a, b) = _cp(r, 2, 9);
      final k = rnd(r, 2, 12);
      final t = b * k;
      final (p, q) = _two(r);
      return advNum('${waGwa(p)} ${iGa(q)} 걷는 빠르기의 비는 $a : $b이다. 같은 거리를 ${iGa(p)} 걸으면 $t분이 걸릴 때, ${iGa(q)} 걸으면 몇 분이 걸리는지 구하시오.', a * k,
          '같은 거리를 갈 때 걸리는 시간의 비는 빠르기의 비를 거꾸로 한 $b : ${yeyo('$a')}. $b : $a = $t : □이니 □ = ${a * k}분이에요.',
          ['$t × $a ÷ $b = ${a * k}']);
    case 7:
      final (a, b) = _cp(r, 1, 9);
      final k = rnd(r, 2, 20);
      final d = (a - b).abs() * k;
      return advNum('두 수의 비가 $a : $b이고 두 수의 차가 $d일 때, 두 수의 합을 구하시오.', (a + b) * k,
          '비의 차 ${iGa((a - b).abs())} $d이니 1은 ${yeyo('$k')}. 합은 ${a + b} × $k = ${yeyo('${(a + b) * k}')}.', ['$d ÷ ${(a - b).abs()} × ${a + b} = ${(a + b) * k}']);
    case 8:
      while (true) {
        final (a, b) = _cp(r, 2, 9); // 지금 형 : 동생
        if (a <= b) continue;
        final (c, d) = _cp(r, 2, 9); // t년 전
        if (c * b <= d * a) continue; // 예전 비가 더 벌어져야 (c/d > a/b)
        final t = rnd(r, 2, 8);
        // 형 = a k, 동생 = b k, (ak − t)d = (bk − t)c → k (ad − bc) = t(d − c)
        final num = t * (d - c), den = a * d - b * c;
        if (den == 0 || num % den != 0) continue;
        final k = num ~/ den;
        if (k <= 0 || b * k - t < 1 || a * k > 40) continue;
        return advNum('지금 형과 동생의 나이의 비는 $a : $b이다. $t년 전에는 형과 동생의 나이의 비가 $c : $d였다. 지금 형은 몇 살인지 구하시오.', a * k,
            '형을 $a × □살, 동생을 $b × □살이라 하면 ($a × □ − $t) : ($b × □ − $t) = $c : ${yeyo('$d')}. □ = $k일 때 맞으니 지금 형은 ${a * k}살이에요.',
            ['($a × $k − $t) × $d = ($b × $k − $t) × $c', '$a × $k = ${a * k}']);
      }
    default:
      final (a, b) = _cp(r, 1, 6);
      final n = rnd(r, 2, 12);
      if (n * (a + b) % a != 0) return g6ProportionLv4(r, i + 10);
      final (p, q) = _two(r);
      return advNum('${waGwa(p)} ${iGa(q)} 하루에 하는 일의 양의 비는 $a : $b이다. 두 사람이 함께 하면 $n일 만에 끝나는 일을 ${iGa(p)} 혼자 하면 며칠이 걸리는지 구하시오.', n * (a + b) ~/ a,
          '하루에 ${iGa(p)} 하는 일을 $a만큼이라 하면 두 사람은 하루에 ${a + b}만큼 해요. 전체 일은 ${a + b} × $n = ${(a + b) * n}이니 $p 혼자는 ${(a + b) * n} ÷ $a = ${n * (a + b) ~/ a}일이에요.',
          ['($a + $b) × $n ÷ $a = ${n * (a + b) ~/ a}']);
  }
}

final ElemAdvancedLadder g6ProportionLadder = ElemAdvancedLadder(
  unitId: 'g6-proportion',
  treeId: '초6-비례-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '비례식의 성질 · 비례배분 기본',
      summary: '외항의 곱과 내항의 곱이 같다는 성질로 □를 구하고, 전체를 전항과 후항의 합으로 나누어 비례배분해요.',
      typeTitles: const ['비례식의 □', '생활 속 비례식', '비례배분'],
      seconds: 50,
      gen: g6ProportionLv2,
      guideSource: g6ProportionGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '세 수 비례배분 · 톱니바퀴',
      summary: '세 수로 비례배분하고, 맞물린 톱니바퀴의 톱니 수와 회전수가 반비례하는 것을 이용하고, 차나 한쪽 몫으로 전체를 구해요.',
      typeTitles: const ['세 수 비례배분', '톱니바퀴 · 일하는 사람', '차 · 몫으로 전체'],
      seconds: 80,
      gen: g6ProportionLv3,
      guideSource: g6ProportionGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '두 비의 연결 · 나이 차 일정',
      summary: '가 : 나와 나 : 다를 이어 가 : 나 : 다를 만들고, 나이 차가 늘 같은 것과 바뀌지 않는 양을 기준으로 비의 변화를 해결해요.',
      typeTitles: const ['두 비 연결', '나이 · 바뀌는 비', '톱니 다시 맞물리기'],
      seconds: 100,
      gen: g6ProportionLv4,
      guideSource: g6ProportionGuideLv4,
    ),
  ],
);
