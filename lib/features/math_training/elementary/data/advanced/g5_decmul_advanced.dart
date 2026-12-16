/// 초5 「소수의 곱셈」(대단원 `g5-decmul`, 저장 기준 `초5-소곱-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 자연수 또는 유한소수(끝자리 0은 지운 표기)이고 검증식을 함께 낸다.
/// - Lv 2 응용: 무게 · 넓이 · 값 · 거리 생활 문제, 몇 배의 몇 배, 할인 가격, □ 안의 가장 큰 수, 혼합 계산
/// - Lv 3 심화: 자연수의 곱으로 소수의 곱 구하기, 잘못 계산한 식 바로잡기, 소수점을 빠뜨린 계산, 튀어 오른 공, 시간을 소수로
/// - Lv 4 최상위: 숫자 카드로 만든 소수의 곱 최대 · 최소, 마주 보고 걷기, 날마다 줄어드는 양, 가게 값 비교, 병의 무게
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_decmul_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 끝자리가 0이 아닌 수(소수 표기가 자리 수를 지키도록).
int _nz(Random r, int lo, int hi) {
  var v = rnd(r, lo, hi);
  if (v % 10 == 0) v++;
  return v;
}

ElemAdvancedItem g5DecMulLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w = _nz(r, 11, 59), l = _nz(r, 11, 99);
      return advDec('1m의 무게가 ${dq(w, 1)}kg인 철근이 있다. 이 철근 ${dq(l, 1)}m의 무게는 몇 kg인지 구하시오.', w * l, 2,
          '(무게) = (1m의 무게) × (길이)예요. $w × $l = ${w * l}이고 소수점 아래 자리가 1 + 1 = 2자리이니 ${dq(w * l, 2)}kg이에요.', ['${dq(w, 1)} × ${dq(l, 1)} = ${dq(w * l, 2)}']);
    case 1:
      final a = _nz(r, 21, 99), b = _nz(r, 11, 79);
      return advDec('가로가 ${dq(a, 1)}m, 세로가 ${dq(b, 1)}m인 직사각형 모양 텃밭의 넓이는 몇 m²인지 구하시오.', a * b, 2,
          '$a × $b = ${a * b}이고, 소수 한 자리 × 소수 한 자리는 소수 두 자리이니 ${dq(a * b, 2)}m²예요.', ['${dq(a, 1)} × ${dq(b, 1)} = ${dq(a * b, 2)}']);
    case 2:
      final p = pick(r, const [1650, 1700, 1750, 1800, 1850]), l = _nz(r, 21, 69);
      final cost = p * l ~/ 10;
      return advNum('휘발유 1L의 값이 $p원이다. 휘발유 ${dq(l, 1)}L의 값은 얼마인지 구하시오.', cost,
          '$p × ${eunNeun(dq(l, 1))} $p × $l = ${p * l}의 1/10이니 $cost원이에요.', ['$p × ${dq(l, 1)} = $cost']);
    case 3:
      final a = rnd(r, 2, 9), b = rnd(r, 11, 99);
      return advDec('0.1이 $a개인 수와 0.01이 $b개인 수의 곱을 소수로 나타내시오.', a * b, 3,
          '0.1이 $a개인 수는 ${dq(a, 1)}, 0.01이 $b개인 수는 ${yeyo(dq(b, 2))}. ${dq(a, 1)} × ${dq(b, 2)} = ${yeyo(dq(a * b, 3))}.',
          ['${dq(a, 1)} × ${dq(b, 2)} = ${dq(a * b, 3)}']);
    case 4:
      final x = rnd(r, 2, 9) * 10, k1 = pick(r, const [15, 12, 25, 18]), k2 = pick(r, const [4, 5, 6, 8]);
      final b = x * k1, c = b * k2;
      return advDec('강아지의 무게는 ${x ~/ 10}kg이고, 고양이의 무게는 강아지의 ${dq(k1, 1)}배, 토끼의 무게는 고양이의 ${dq(k2, 1)}배이다. 토끼의 무게는 몇 kg인지 구하시오.', c, 3,
          '고양이는 ${x ~/ 10} × ${dq(k1, 1)} = ${dq(b, 2)}kg, 토끼는 ${dq(b, 2)} × ${dq(k2, 1)} = ${dq(c, 3)}kg이에요.',
          ['${x ~/ 10} × ${dq(k1, 1)} × ${dq(k2, 1)} = ${dq(c, 3)}']);
    case 5:
      final m = _nz(r, 101, 499), k = pick(r, const [4, 6, 8, 3, 7]);
      return advDec('길이가 ${dq(m, 2)}m인 리본의 ${dq(k, 1)}배만큼 잘라 썼다. 잘라 쓴 리본은 몇 cm인지 구하시오.', m * k, 1,
          '${dq(m, 2)} × ${dq(k, 1)} = ${dq(m * k, 3)}m예요. 1m = 100cm이니 ${dq(m * k, 3)} × 100 = ${dq(m * k, 1)}cm예요.',
          ['${dq(m, 2)} × ${dq(k, 1)} × 100 = ${dq(m * k, 1)}']);
    case 6:
      final v = _nz(r, 31, 59), h = rnd(r, 1, 3), mm = pick(r, const [6, 12, 18, 24, 30, 36, 42, 48, 54]);
      final t = h * 10 + mm ~/ 6;
      return advDec('한 시간에 ${dq(v, 1)}km를 걷는 빠르기로 $h시간 $mm분 동안 걸었다. 걸은 거리는 몇 km인지 구하시오.', v * t, 2,
          '$mm분은 ${mm ~/ 6}/10시간 = ${dq(mm ~/ 6, 1)}시간이니 $h시간 $mm분은 ${dq(t, 1)}시간이에요. ${dq(v, 1)} × ${dq(t, 1)} = ${dq(v * t, 2)}km예요.',
          ['${dq(v, 1)} × ($h + $mm ÷ 60) = ${dq(v * t, 2)}']);
    case 7:
      final a = _nz(r, 12, 89), n = rnd(r, 20, 90);
      final mx = (n * 10 - 1) ~/ a;
      if (mx < 2) return g5DecMulLv2(r, i + 10);
      return advNum('${dq(a, 1)} × □ < $n일 때, □ 안에 들어갈 수 있는 자연수 중에서 가장 큰 수를 구하시오.', mx,
          '${dq(a, 1)} × $mx = ${eunNeun(dq(a * mx, 1))} $n보다 작고, ${dq(a, 1)} × ${mx + 1} = ${eunNeun(dq(a * (mx + 1), 1))} $n 이상이에요. 가장 큰 수는 ${yeyo('$mx')}.',
          ['${dq(a, 1)} × $mx < $n', '${dq(a, 1)} × ${mx + 1} >= $n']);
    case 8:
      final a = _nz(r, 11, 49), b = _nz(r, 11, 49), c = _nz(r, 11, 49), d = rnd(r, 2, 9);
      final v = a * b + c * d;
      return advDec('${dq(a, 1)} × ${dq(b, 1)} + ${dq(c, 1)} × ${eulReul(dq(d, 1))} 계산하시오.', v, 2,
          '곱셈을 먼저 해요. ${dq(a, 1)} × ${dq(b, 1)} = ${dq(a * b, 2)}, ${dq(c, 1)} × ${dq(d, 1)} = ${yeyo(dq(c * d, 2))}. 더하면 ${yeyo(dq(v, 2))}.',
          ['${dq(a, 1)} × ${dq(b, 1)} + ${dq(c, 1)} × ${dq(d, 1)} = ${dq(v, 2)}']);
    default:
      final p = rnd(r, 12, 90) * 1000, k = pick(r, const [7, 8, 9, 6, 85, 75, 65]);
      final pl = k < 10 ? 1 : 2;
      final v = p * k ~/ (pl == 1 ? 10 : 100);
      return advNum('$p원짜리 운동화를 정가의 ${dq(k, pl)}배 가격으로 할인해서 판다. 할인한 운동화의 가격은 얼마인지 구하시오.', v,
          '$p × ${dq(k, pl)} = $v원이에요.', ['$p × ${dq(k, pl)} = $v']);
  }
}

ElemAdvancedItem g5DecMulLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final a = _nz(r, 12, 98), b = _nz(r, 12, 98);
      final pa = rnd(r, 1, 2), pb = rnd(r, 1, 2);
      if ((a * b) % 10 == 0) return g5DecMulLv3(r, i + 10);
      return advDec('$a × $b = ${a * b}임을 이용하여 ${dq(a, pa)} × ${eulReul(dq(b, pb))} 계산하시오.', a * b, pa + pb,
          '${eunNeun(dq(a, pa))} $a의 ${pa == 1 ? '1/10' : '1/100'}, ${eunNeun(dq(b, pb))} $b의 ${pb == 1 ? '1/10' : '1/100'}이니 곱은 ${a * b}의 소수 ${pa + pb}자리 수 ${yeyo(dq(a * b, pa + pb))}.',
          ['${dq(a, pa)} × ${dq(b, pb)} = ${dq(a * b, pa + pb)}']);
    case 1:
      final x = _nz(r, 101, 999);
      final wrong = x * 10;
      return advDec('어떤 수에 0.1을 곱해야 할 것을 잘못하여 10을 곱했더니 ${iGa(dq(wrong, 2))} 되었다. 바르게 계산한 값을 구하시오.', x, 3,
          '어떤 수 × 10 = ${dq(wrong, 2)}이니 어떤 수는 ${yeyo(dq(x, 2))}. 바르게 계산하면 ${dq(x, 2)} × 0.1 = ${yeyo(dq(x, 3))}.',
          ['${dq(x, 2)} × 10 = ${dq(wrong, 2)}', '${dq(x, 2)} × 0.1 = ${dq(x, 3)}']);
    case 2:
      final x = _nz(r, 11, 89), a = _nz(r, 11, 49);
      final s = x + a;
      return advDec('어떤 수에 ${eulReul(dq(a, 1))} 곱해야 할 것을 잘못하여 더했더니 ${iGa(dq(s, 1))} 되었다. 바르게 계산한 값을 구하시오.', x * a, 2,
          '어떤 수는 ${dq(s, 1)} − ${dq(a, 1)} = ${yeyo(dq(x, 1))}. 바르게 계산하면 ${dq(x, 1)} × ${dq(a, 1)} = ${yeyo(dq(x * a, 2))}.',
          ['${dq(s, 1)} − ${dq(a, 1)} = ${dq(x, 1)}', '${dq(x, 1)} × ${dq(a, 1)} = ${dq(x * a, 2)}']);
    case 3:
      final a = _nz(r, 101, 999), k = rnd(r, 3, 9);
      final wrong = a * k, right = a * k;
      return advDec('${dq(a, 2)} × ${eulReul(k)} 계산하는데 ${dq(a, 2)}의 소수점을 빠뜨리고 계산했더니 ${iGa(wrong)} 되었다. 바르게 계산한 값과 잘못 계산한 값의 차를 구하시오.', wrong * 100 - right, 2,
          '소수점을 빠뜨리면 $a × $k = $wrong으로 바른 값의 100배가 돼요. 바른 값은 ${yeyo(dq(right, 2))}. 차는 $wrong − ${dq(right, 2)} = ${yeyo(dq(wrong * 100 - right, 2))}.',
          ['$a × $k − ${dq(a, 2)} × $k = ${dq(wrong * 100 - right, 2)}']);
    case 4:
      final a = rnd(r, 2, 9), b = _nz(r, 11, 99);
      if ((a * b) % 10 == 0) return g5DecMulLv3(r, i + 10);
      return advNum('${dq(a, 1)} × ${dq(b, 2)}의 값은 0.001이 몇 개인 수인지 구하시오.', a * b,
          '${dq(a, 1)} × ${dq(b, 2)} = ${yeyo(dq(a * b, 3))}. 소수 세 자리 수이니 0.001이 ${a * b}개인 수예요.', ['${dq(a, 1)} × ${dq(b, 2)} = 0.001 × ${a * b}']);
    case 5:
      final w = _nz(r, 21, 89), h = _nz(r, 21, 89);
      final k1 = pick(r, const [12, 15, 25]), k2 = pick(r, const [4, 5, 6, 8]);
      final v = w * k1 * h * k2;
      return advDec('가로가 ${dq(w, 1)}cm, 세로가 ${dq(h, 1)}cm인 직사각형이 있다. 가로를 ${dq(k1, 1)}배, 세로를 ${dq(k2, 1)}배 하여 새 직사각형을 만들었을 때, 새 직사각형의 넓이는 몇 cm²인지 구하시오.', v, 4,
          '새 가로는 ${dq(w, 1)} × ${dq(k1, 1)} = ${dq(w * k1, 2)}cm, 새 세로는 ${dq(h, 1)} × ${dq(k2, 1)} = ${dq(h * k2, 2)}cm예요. 넓이는 ${dq(w * k1, 2)} × ${dq(h * k2, 2)} = ${dq(v, 4)}cm²예요.',
          ['${dq(w, 1)} × ${dq(k1, 1)} × ${dq(h, 1)} × ${dq(k2, 1)} = ${dq(v, 4)}']);
    case 6:
      final k = pick(r, const [5, 6, 8, 4]), h = rnd(r, 2, 9) * 10;
      final h2 = h * k * k;
      return advDec('떨어진 높이의 ${dq(k, 1)}배만큼 튀어 오르는 공을 ${h ~/ 10}m 높이에서 떨어뜨렸다. 두 번째로 튀어 오른 높이는 몇 m인지 구하시오.', h2, 3,
          '첫 번째는 ${h ~/ 10} × ${dq(k, 1)} = ${dq(h * k, 2)}m, 두 번째는 ${dq(h * k, 2)} × ${dq(k, 1)} = ${dq(h2, 3)}m예요.', ['${h ~/ 10} × ${dq(k, 1)} × ${dq(k, 1)} = ${dq(h2, 3)}']);
    case 7:
      final p = _nz(r, 12, 98), q = rnd(r, 2, 9);
      if ((p * q) % 10 == 0) return g5DecMulLv3(r, i + 10);
      return advDec('$p × $q = ${p * q}임을 이용하여 □ × ${dq(q, 1)} = ${dq(p * q, 2)}에서 □ 안에 알맞은 소수를 구하시오.', p, 1,
          '곱 ${eunNeun(dq(p * q, 2))} 소수 두 자리이고 ${iGa(dq(q, 1))} 소수 한 자리이니 □는 소수 한 자리 수예요. □ = ${yeyo(dq(p, 1))}.',
          ['${dq(p, 1)} × ${dq(q, 1)} = ${dq(p * q, 2)}']);
    case 8:
      final f = pick(r, const [75, 25, 35, 45, 65, 85]), m = rnd(r, 2, 9), s = pick(r, const [6, 12, 18, 24, 30, 36, 42, 48, 54]);
      final t = m * 10 + s ~/ 6;
      return advDec('1분에 ${dq(f, 2)}L씩 물이 나오는 수도로 $m분 $s초 동안 물을 받았다. 받은 물은 몇 L인지 구하시오.', f * t, 3,
          '$s초는 ${dq(s ~/ 6, 1)}분이니 $m분 $s초는 ${dq(t, 1)}분이에요. ${dq(f, 2)} × ${dq(t, 1)} = ${dq(f * t, 3)}L예요.', ['${dq(f, 2)} × ($m + $s ÷ 60) = ${dq(f * t, 3)}']);
    default:
      final s = _nz(r, 11, 99), c = rnd(r, 3, 9);
      final v = (2 * c + 2) * s;
      return advDec('한 변의 길이가 ${dq(s, 1)}cm인 정사각형 $c개를 겹치지 않게 한 줄로 이어 붙여 직사각형을 만들었다. 만든 직사각형의 둘레는 몇 cm인지 구하시오.', v, 1,
          '직사각형의 가로는 ${dq(s, 1)} × $c = ${dq(s * c, 1)}cm, 세로는 ${dq(s, 1)}cm예요. 둘레는 (${dq(s * c, 1)} + ${dq(s, 1)}) × 2 = ${dq(v, 1)}cm예요.',
          ['(${dq(s, 1)} × $c + ${dq(s, 1)}) × 2 = ${dq(v, 1)}']);
  }
}

ElemAdvancedItem g5DecMulLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 1:
      final big = i % 10 == 0;
      final cards = pickCards(r, 4, lo: 1, hi: 9);
      final vals = <int, String>{};
      for (final p in permsOf(cards)) {
        final x = p[0] * 10 + p[1], y = p[2] * 10 + p[3];
        vals[x * y] = '${dq(x, 1)} × ${dq(y, 1)}';
      }
      final keys = vals.keys.toList()..sort();
      final best = big ? keys.last : keys.first;
      return advDec('숫자 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 □.□ × □.□ 꼴의 곱셈식을 만들려고 한다. 곱이 가장 ${big ? '클' : '작을'} 때의 값을 구하시오.', best, 2,
          big
              ? '큰 수 두 개를 두 수의 일의 자리에 나누어 놓고, 남은 수를 작은 쪽 수에 큰 수가 오도록 놓아요. ${vals[best]} = ${dq(best, 2)}일 때 가장 커요.'
              : '작은 수 두 개를 일의 자리에 나누어 놓고, 남은 수는 큰 쪽 수에 작은 수가 오도록 놓아요. ${vals[best]} = ${dq(best, 2)}일 때 가장 작아요.',
          ['${vals[best]} = ${dq(best, 2)}'],
          bound: [for (final k in keys) vals[k]!], boundMax: big);
    case 2:
      final big = r.nextBool();
      final cards = pickCards(r, 4, lo: 1, hi: 9);
      final vals = <int, String>{};
      for (final p in permsOf(cards)) {
        final x = p[0] * 100 + p[1] * 10 + p[2];
        vals[x * p[3]] = '${dq(x, 2)} × ${p[3]}';
      }
      final keys = vals.keys.toList()..sort();
      final best = big ? keys.last : keys.first;
      return advDec('숫자 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 □.□□ × □ 꼴의 곱셈식을 만들려고 한다. 곱이 가장 ${big ? '클' : '작을'} 때의 값을 구하시오.', best, 2,
          '곱하는 한 자리 수와 소수의 일의 자리에 어떤 수를 놓을지 비교해요. 여러 경우를 따져 보면 ${vals[best]} = ${dq(best, 2)}일 때 가장 ${big ? '커요' : '작아요'}.',
          ['${vals[best]} = ${dq(best, 2)}'],
          bound: [for (final k in keys) vals[k]!], boundMax: big);
    case 3:
      final a = _nz(r, 41, 89), b = _nz(r, 31, 79), c = _nz(r, 21, 59), d = _nz(r, 21, 49);
      if (c >= a || d >= b) return g5DecMulLv4(r, i + 10);
      final v = 2 * a * b - c * d;
      return advDec('가로가 ${dq(a, 1)}cm, 세로가 ${dq(b, 1)}cm인 합동인 직사각형 2장을 겹쳐 놓았더니 겹친 부분이 가로 ${dq(c, 1)}cm, 세로 ${dq(d, 1)}cm인 직사각형이 되었다. 두 직사각형이 덮고 있는 부분의 넓이는 몇 cm²인지 구하시오.', v, 2,
          '두 장의 넓이의 합에서 두 번 센 겹친 부분을 한 번 빼요. ${dq(a, 1)} × ${dq(b, 1)} × 2 − ${dq(c, 1)} × ${dq(d, 1)} = ${dq(v, 2)}cm²예요.',
          ['${dq(a, 1)} × ${dq(b, 1)} × 2 − ${dq(c, 1)} × ${dq(d, 1)} = ${dq(v, 2)}']);
    case 4:
      final k = pick(r, const [9, 8]), start = pick(r, const [1000, 2000, 5000]), days = 3;
      final v = start * k * k * k;
      return advDec('물탱크에 물이 ${start}L 있다. 하루가 지날 때마다 전날 남은 물의 ${dq(k, 1)}배만 남는다면, $days일이 지난 뒤 남은 물은 몇 L인지 구하시오.', v, 3,
          '하루마다 ${eulReul(dq(k, 1))} 한 번씩 곱해요. $start × ${dq(k, 1)} × ${dq(k, 1)} × ${dq(k, 1)} = ${dq(v, 3)}L예요.',
          ['$start × ${dq(k, 1)} × ${dq(k, 1)} × ${dq(k, 1)} = ${dq(v, 3)}']);
    case 5:
      final a = _nz(r, 31, 59), b = _nz(r, 31, 59), t = _nz(r, 12, 35);
      final v = (a + b) * t;
      return advDec('민수는 한 시간에 ${dq(a, 1)}km, 수아는 한 시간에 ${dq(b, 1)}km를 걷는다. 두 사람이 같은 곳에서 동시에 출발하여 서로 반대 방향으로 ${dq(t, 1)}시간 동안 걸었을 때, 두 사람 사이의 거리는 몇 km인지 구하시오.', v, 2,
          '한 시간에 두 사람 사이는 ${dq(a, 1)} + ${dq(b, 1)} = ${dq(a + b, 1)}km씩 멀어져요. ${dq(a + b, 1)} × ${dq(t, 1)} = ${dq(v, 2)}km예요.',
          ['(${dq(a, 1)} + ${dq(b, 1)}) × ${dq(t, 1)} = ${dq(v, 2)}']);
    case 6:
      final k = pick(r, const [5, 25, 2]), n = rnd(r, 3, 6);
      final pl = k == 25 ? 2 : 1;
      return advNum('${eulReul(dq(k, pl))} $n번 곱한 값은 소수 몇 자리 수인지 구하시오.', pl * n,
          '소수 $pl자리 수를 한 번 곱할 때마다 곱의 소수점 아래 자리 수가 $pl개씩 늘어요. 끝자리 숫자끼리 곱해도 0이 생기지 않으니 지울 0이 없어요. 그래서 $pl × $n = ${pl * n}자리예요.',
          ['$pl × $n = ${pl * n}']);
    case 7:
      final a = pick(r, const [12000, 15000, 18000]), b = pick(r, const [9000, 10000, 11000]), w = pick(r, const [24, 32, 16]);
      final costA = a * w ~/ 10, costB = b * (w ~/ 8);
      if (costA == costB) return g5DecMulLv4(r, i + 10);
      final cheaper = costA < costB ? 'ㄱ' : 'ㄴ';
      return advNum('ㄱ 가게는 귤 1kg을 $a원에 팔고, ㄴ 가게는 귤 0.8kg 한 봉지를 $b원에 판다. 귤 ${dq(w, 1)}kg을 사려고 할 때, 더 싸게 살 수 있는 가게에서 사면 다른 가게보다 얼마나 덜 내는지 구하시오.',
          (costA - costB).abs(),
          'ㄱ 가게는 $a × ${dq(w, 1)} = $costA원이에요. ㄴ 가게는 0.8 × ${w ~/ 8} = ${dq(w, 1)}이니 ${w ~/ 8}봉지, $b × ${w ~/ 8} = $costB원이에요. $cheaper 가게가 ${(costA - costB).abs()}원 덜 내요.',
          ['$a × ${dq(w, 1)} = $costA', '0.8 × ${w ~/ 8} = ${dq(w, 1)}', '$b × ${w ~/ 8} = $costB', '${max(costA, costB)} − ${min(costA, costB)} = ${(costA - costB).abs()}']);
    case 8:
      final eff = pick(r, const [125, 155, 175, 145]), l = rnd(r, 4, 16), p = pick(r, const [1600, 1700, 1800]);
      final dist = eff * l;
      return advNum('휘발유 1L로 ${dq(eff, 1)}km를 가는 자동차가 있다. 휘발유 1L의 값이 $p원일 때, 이 자동차로 ${dq(dist, 1)}km를 가는 데 드는 휘발유 값은 얼마인지 구하시오.', l * p,
          '${dq(eff, 1)} × □ = ${dq(dist, 1)}에서 □를 찾으면 ${l}L가 필요해요(${dq(eff, 1)} × $l = ${dq(dist, 1)}). 휘발유 값은 $p × $l = ${l * p}원이에요.',
          ['${dq(eff, 1)} × $l = ${dq(dist, 1)}', '$p × $l = ${l * p}']);
    default:
      final den = pick(r, const [105, 102, 104, 98]), bottle = _nz(r, 21, 49), l = _nz(r, 12, 25);
      final v = bottle * 10 + den * l;
      return advDec('주스 1L의 무게는 ${dq(den, 2)}kg이고, 빈 병의 무게는 ${dq(bottle, 2)}kg이다. 이 병에 주스를 ${dq(l, 1)}L 담았을 때, 주스를 담은 병 전체의 무게는 몇 kg인지 구하시오.', v, 3,
          '주스의 무게는 ${dq(den, 2)} × ${dq(l, 1)} = ${dq(den * l, 3)}kg이에요. 병의 무게를 더하면 ${dq(den * l, 3)} + ${dq(bottle, 2)} = ${dq(v, 3)}kg이에요.',
          ['${dq(den, 2)} × ${dq(l, 1)} + ${dq(bottle, 2)} = ${dq(v, 3)}']);
  }
}

final ElemAdvancedLadder g5DecMulLadder = ElemAdvancedLadder(
  unitId: 'g5-decmul',
  treeId: '초5-소곱-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '소수 곱셈 생활 문제',
      summary: '무게 · 넓이 · 값 · 거리를 소수 곱셈으로 구하고, 몇 배의 몇 배와 할인 가격, □ 안의 가장 큰 수를 따져요.',
      typeTitles: const ['무게 · 넓이 · 값', '몇 배의 몇 배 · 거리', '□ 안의 수 · 혼합 계산'],
      seconds: 50,
      gen: g5DecMulLv2,
      guideSource: g5DecMulGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '소수점 위치 · 잘못 계산한 식',
      summary: '자연수의 곱으로 소수의 곱을 구하고, 잘못 계산하거나 소수점을 빠뜨린 식을 바로잡고, 튀어 오른 공과 초를 분으로 바꾼 문제를 풀어요.',
      typeTitles: const ['소수점 위치 정하기', '잘못 계산한 식 바로잡기', '연속 곱 · 단위 바꾸기'],
      seconds: 80,
      gen: g5DecMulLv3,
      guideSource: g5DecMulGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '숫자 카드 곱 최대 · 최소 · 복합 상황',
      summary: '숫자 카드로 만든 소수 곱셈의 최대 · 최소를 찾고, 마주 보고 걷기 · 날마다 줄어드는 양 · 가게 값 비교 · 연비 같은 복합 상황을 해결해요.',
      typeTitles: const ['숫자 카드 곱 최대 · 최소', '거리 · 날마다 줄어드는 양', '값 비교 · 연비 · 무게'],
      seconds: 100,
      gen: g5DecMulLv4,
      guideSource: g5DecMulGuideLv4,
    ),
  ],
);
