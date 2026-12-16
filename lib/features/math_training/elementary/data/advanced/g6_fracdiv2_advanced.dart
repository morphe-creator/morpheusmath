/// 초6 「분수의 나눗셈」 2학기(대단원 `g6-fracdiv2`, 저장 기준 `초6-분나2-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 2학기 범위((분수) ÷ (분수), (자연수) ÷ (분수), (대분수) ÷ (분수) · (대분수))를 쓴다. 나누는 수의 분모와 분자를 바꾸어 곱한다.
/// 답은 자연수 또는 기약분수(1보다 크면 대분수 보기)이고, 분모는 60 이하로 둔다([advTidy]). 검증식을 함께 낸다.
/// - Lv 2 응용: 몇 컵 · 몇 봉지, 넓이로 세로 구하기, 1시간 동안 간 거리, 몇 배, 물통 채우기, 빈칸 역산
/// - Lv 3 심화: 잘못 계산한 식 바로잡기, 대분수 나눗셈 역산, 걸리는 시간(분), 나누고 남는 양, 채우는 시간
/// - Lv 4 최상위: 일의 양(혼자 · 함께 · 배수구), 속력 복합, 남은 양으로 처음 양, 수 카드로 만든 나눗셈의 최대 · 최소
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_fracdiv2_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 진분수 a/b(기약).
(int, int) _pf(Random r, List<int> dens) {
  while (true) {
    final b = pick<int>(r, dens), a = rnd(r, 1, b - 1);
    if (gcdInt(a, b) == 1) return (a, b);
  }
}

/// 검증식용 대분수 (w + a/b).
String _ml(int n, int d) {
  final g = gcdInt(n, d);
  final a = n ~/ g, b = d ~/ g;
  if (b == 1) return '$a';
  return a > b ? '(${a ~/ b} + ${a % b}/$b)' : '$a/$b';
}

/// 분수 뒤 으로/로: 분수는 분자의 끝소리로 읽는다(3/4 → 4분의 3으로, 1/4 → 4분의 1로).
String _ro(String f) {
  final m = RegExp(r'(\d+)/\d+$').firstMatch(f);
  if (m == null) return euro(f);
  final n = m[1]!;
  return '$f${euro(n).substring(n.length)}';
}

ElemAdvancedItem g6FracDiv2Lv2(Random r, int i) => advTidy(r, i, _lv2);
ElemAdvancedItem g6FracDiv2Lv3(Random r, int i) => advTidy(r, i, _lv3);
ElemAdvancedItem g6FracDiv2Lv4(Random r, int i) => advTidy(r, i, _lv4);

ElemAdvancedItem _lv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final k = rnd(r, 3, 12);
      final drink = pick<String>(r, const ['주스', '우유', '식혜', '보리차']);
      return advNum('$drink ${frMixedS(k * c, d)} L를 한 컵에 ${fr(c, d)} L씩 나누어 담으려고 한다. 컵은 모두 몇 개 필요한지 구하시오.', k,
          '몇 번 들어가는지는 나눗셈이에요. ${frMixedS(k * c, d)} ÷ ${fr(c, d)} = ${fr(k * c, d)} ÷ ${fr(c, d)} = $k ÷ 1 = $k개예요.',
          ['${_ml(k * c, d)} ÷ ${fr(c, d)} = $k']);
    case 1:
      final (p, q) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final (s, t) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      return advFrac(r, '넓이가 ${frS(p * s, q * t)} m²인 직사각형 모양 텃밭의 가로가 ${fr(s, t)} m이다. 이 텃밭의 세로는 몇 m인지 구하시오.', p, q,
          '(세로) = (넓이) ÷ (가로)예요. ${frS(p * s, q * t)} ÷ ${fr(s, t)} = ${frS(p * s, q * t)} × ${frS(t, s)} = ${frS(p, q)} m예요.',
          ['${qv(p * s, q * t)} ÷ ${fr(s, t)} = ${qv(p, q)}'],
          figure: ElemPolyFigure(kRectPts, sideLabels: ['${fr(s, t)} m', '?', '', '']));
    case 2:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6, 7]);
      return advFrac(r, '페인트 ${fr(a, b)} L로 벽 ${fr(c, d)} m²를 칠했다. 같은 방법으로 칠하면 페인트 1 L로는 벽을 몇 m² 칠할 수 있는지 구하시오.', c * b, d * a,
          '1 L로 칠하는 넓이 = (칠한 넓이) ÷ (쓴 페인트)예요. ${fr(c, d)} ÷ ${fr(a, b)} = ${fr(c, d)} × ${frS(b, a)} = ${frMixedS(c * b, d * a)} m²예요.',
          ['${fr(c, d)} ÷ ${fr(a, b)} = ${qv(c * b, d * a)}']);
    case 3:
      final (n, d) = _pf(r, const [2, 3, 4, 5, 6]);
      final v = rnd(r, 3, 20) * pick<int>(r, const [3, 4, 5]);
      final who = pick<String>(r, const ['자전거', '자동차', '버스', '배']);
      return advNum('${iGa(who)} ${fr(n, d)}시간 동안 ${frMixedS(v * n, d)} km를 갔다. 같은 빠르기로 1시간 동안 가는 거리는 몇 km인지 구하시오.', v,
          '(1시간 동안 간 거리) = (간 거리) ÷ (걸린 시간)이에요. ${frMixedS(v * n, d)} ÷ ${fr(n, d)} = ${fr(v * n, d)} × ${frS(d, n)} = ${v}km예요.',
          ['${_ml(v * n, d)} ÷ ${fr(n, d)} = $v']);
    case 4:
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final m = rnd(r, 1, 6);
      final w = c * m;
      return advNum('밀가루 $w kg을 한 봉지에 ${fr(c, d)} kg씩 담으려고 한다. 봉지는 몇 개 필요한지 구하시오.', m * d,
          '$w ÷ ${fr(c, d)} = $w × ${frS(d, c)} = ${m * d}개예요.', ['$w ÷ ${fr(c, d)} = ${m * d}']);
    case 5:
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final m = rnd(r, 2, 9);
      return advNum('물통의 ${fr(c, d)}만큼 물이 들어 있고 그 양은 ${c * m} L이다. 물통을 가득 채우려면 물을 몇 L 더 부어야 하는지 구하시오.', (d - c) * m,
          '물통 전체의 들이는 ${c * m} ÷ ${fr(c, d)} = ${d * m} L예요. 더 부을 물은 ${d * m} − ${c * m} = ${(d - c) * m} L예요.',
          ['${c * m} ÷ ${fr(c, d)} − ${c * m} = ${(d - c) * m}']);
    case 6:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6, 7]);
      if (a * d <= b * c) return _lv2(r, i + 10);
      return advFrac(r, '가 병에는 물이 ${fr(a, b)} L, 나 병에는 물이 ${fr(c, d)} L 들어 있다. 가 병의 물의 양은 나 병의 물의 양의 몇 배인지 구하시오.', a * d, b * c,
          '몇 배인지는 나눗셈으로 구해요. ${fr(a, b)} ÷ ${fr(c, d)} = ${fr(a, b)} × ${frS(d, c)} = ${frMixedS(a * d, b * c)}배예요.',
          ['${fr(a, b)} ÷ ${fr(c, d)} = ${qv(a * d, b * c)}']);
    case 7:
      final (c, d) = _pf(r, const [3, 4, 5, 6, 8]);
      final k = rnd(r, 3, 9), p = rnd(r, 8, 30) * 100;
      return advNum('간장 ${frMixedS(k * c, d)} L를 ${fr(c, d)} L들이 병에 가득 나누어 담아 한 병에 $p원씩 받고 모두 팔았다. 판 돈은 모두 몇 원인지 구하시오.', k * p,
          '병은 ${frMixedS(k * c, d)} ÷ ${fr(c, d)} = ${yeyo('$k개')}. 판 돈은 $p × $k = ${k * p}원이에요.',
          ['${_ml(k * c, d)} ÷ ${fr(c, d)} × $p = ${k * p}']);
    case 8:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7]);
      return advFrac(r, '${fr(a, b)} ÷ □ = ${fr(c, d)}일 때, □ 안에 알맞은 수를 구하시오.', a * d, b * c,
          '나눗셈과 곱셈의 관계로 □ = ${fr(a, b)} ÷ ${yeyo(fr(c, d))}. ${fr(a, b)} × ${frS(d, c)} = ${yeyo(frMixedS(a * d, b * c))}.',
          ['${fr(a, b)} ÷ ${fr(c, d)} = ${qv(a * d, b * c)}']);
    default:
      final (h, q) = _pf(r, const [2, 3, 4, 5, 6, 7]);
      final base = rnd(r, 2, 15);
      return advNum('넓이가 ${frMixedS(base * h, q)} m²인 평행사변형의 높이가 ${fr(h, q)} m이다. 이 평행사변형의 밑변의 길이는 몇 m인지 구하시오.', base,
          '(밑변) = (넓이) ÷ (높이)예요. ${frMixedS(base * h, q)} ÷ ${fr(h, q)} = ${fr(base * h, q)} × ${frS(q, h)} = ${base}m예요.',
          ['${_ml(base * h, q)} ÷ ${fr(h, q)} = $base']);
  }
}

ElemAdvancedItem _lv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final t = rnd(r, 1, 6);
      final x = a * t;
      return advNum('어떤 수를 ${_ro(fr(a, b))} 나누어야 할 것을 잘못하여 곱했더니 ${iGa(frMixedS(x * a, b))} 되었다. 바르게 계산한 값을 구하시오.', t * b,
          '어떤 수는 ${frMixedS(x * a, b)} ÷ ${fr(a, b)} = ${yeyo('$x')}. 바르게 계산하면 $x ÷ ${fr(a, b)} = $x × ${frS(b, a)} = ${yeyo('${t * b}')}.',
          ['${_ml(x * a, b)} ÷ ${fr(a, b)} ÷ ${fr(a, b)} = ${t * b}']);
    case 1:
      final w = rnd(r, 1, 3);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (p, q) = _pf(r, const [3, 4, 5, 6, 7]);
      final n = w * b + a;
      return advFrac(r, '□ × ${mixed(w, a, b)} = ${frMixedS(p * n, q * b)}일 때, □ 안에 알맞은 분수를 구하시오.', p, q,
          '□ = ${frMixedS(p * n, q * b)} ÷ ${mixed(w, a, b)} = ${frS(p * n, q * b)} ÷ ${fr(n, b)} = ${frS(p * n, q * b)} × ${fr(b, n)} = ${yeyo(frS(p, q))}.',
          ['${_ml(p * n, q * b)} ÷ ($w + ${fr(a, b)}) = ${qv(p, q)}']);
    case 2:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final k = rnd(r, 2, 9);
      return advNum('어떤 수를 ${_ro(fr(a, b))} 나누어야 할 것을 잘못하여 뺐더니 ${iGa(frMixedS((k - 1) * a, b))} 되었다. 바르게 계산한 값을 구하시오.', k,
          '어떤 수는 ${frMixedS((k - 1) * a, b)} + ${fr(a, b)} = ${yeyo(frMixedS(k * a, b))}. ${frMixedS(k * a, b)} ÷ ${fr(a, b)} = ${yeyo('$k')}.',
          ['(${_ml((k - 1) * a, b)} + ${fr(a, b)}) ÷ ${fr(a, b)} = $k']);
    case 3:
      final v = pick<int>(r, const [36, 42, 45, 48, 54, 60, 72, 75, 80, 90]);
      final (n, d) = _pf(r, const [3, 4, 5, 6]);
      final w = rnd(r, 1, 2);
      final ss = [for (var s = 10; s <= 150; s++) if (v * s % 60 == 0 && s % 60 != 0) s];
      final s = pick<int>(r, ss);
      final tn = w * d + n;
      return advNum('어떤 자동차가 ${mixed(w, n, d)}시간 동안 ${frMixedS(v * tn, d)} km를 달렸다. 같은 빠르기로 ${v * s ~/ 60} km를 달리는 데 걸리는 시간은 몇 분인지 구하시오.', s,
          '1시간 동안 ${frMixedS(v * tn, d)} ÷ ${mixed(w, n, d)} = ${v}km를 달려요. ${v * s ~/ 60} km는 ${v * s ~/ 60} ÷ $v = ${frS(s, 60)}시간이니 ${frS(s, 60)} × 60 = $s분이에요.',
          ['${_ml(v * tn, d)} ÷ ($w + ${fr(n, d)}) = $v', '${v * s ~/ 60} ÷ $v × 60 = $s']);
    case 4:
      final (p, q) = _pf(r, const [2, 3, 4, 5, 6]);
      final w = rnd(r, 1, 3);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final t = rnd(r, 1, 4);
      final n = q * t;
      final len = w * b + a;
      return advNum('철근 ${mixed(w, a, b)} m의 무게가 ${frMixedS(len * p, b * q)} kg이다. 같은 철근 $n m의 무게는 몇 kg인지 구하시오.', p * t,
          '1 m의 무게는 ${frMixedS(len * p, b * q)} ÷ ${mixed(w, a, b)} = ${fr(p, q)} kg이에요. $n m는 ${fr(p, q)} × $n = ${p * t}kg이에요.',
          ['${_ml(len * p, b * q)} ÷ ($w + ${fr(a, b)}) × $n = ${p * t}']);
    case 5:
      while (true) {
        final (c, d) = _pf(r, const [2, 3, 4, 5, 6]);
        final (e, f) = _pf(r, const [3, 4, 5, 6, 8]);
        final top = c * f * 60, bot = d * e;
        if (top % bot != 0 || top ~/ bot > 240 || c * f == d * e) continue;
        final t = top ~/ bot;
        return advNum('수도꼭지 하나로 ${fr(c, d)}시간 동안 물을 받으면 물통의 ${fr(e, f)}만큼 찬다. 빈 물통을 이 수도꼭지로 가득 채우려면 몇 분이 걸리는지 구하시오.', t,
            '가득 채우는 시간은 ${fr(c, d)} ÷ ${fr(e, f)} = ${frMixedS(c * f, d * e)}시간이에요. 분으로 바꾸면 ${frMixedS(c * f, d * e)} × 60 = $t분이에요.',
            ['${fr(c, d)} ÷ ${fr(e, f)} × 60 = $t']);
      }
    case 6:
      final b = pick<int>(r, const [5, 7, 8, 9]);
      var a = rnd(r, 2, b - 1);
      while (gcdInt(a, b) != 1) {
        a++;
      }
      final k = rnd(r, 2, 8), rem = rnd(r, 1, a - 1);
      final n = k * a + rem;
      return advFrac(r, '끈 ${frMixedS(n, b)} m를 ${fr(a, b)} m씩 잘라 리본을 만들려고 한다. 리본을 최대한 많이 만들고 남는 끈은 몇 m인지 구하시오.', rem, b,
          '${frMixedS(n, b)} ÷ ${fr(a, b)} = ${fr(n, b)} ÷ ${fr(a, b)} = $n ÷ $a이니 리본은 $k개, 남는 끈은 ${fr(n, b)} − ${fr(a, b)} × $k = ${frS(rem, b)} m예요.',
          ['${_ml(n, b)} − $k × ${fr(a, b)} = ${qv(rem, b)}', '${qv(rem, b)} < ${fr(a, b)}']);
    case 7:
      final (bn, bd) = _pf(r, const [2, 3, 4, 5]);
      final bw = rnd(r, 1, 4);
      final (hn, hd) = _pf(r, const [2, 3, 4, 5]);
      final c = rnd(r, 2, 6);
      final bb = bw * bd + bn;
      return advFrac(r, '밑변이 ${mixed(bw, bn, bd)} cm, 높이가 ${fr(hn, hd)} cm인 평행사변형과 넓이가 같은 삼각형이 있다. 삼각형의 밑변이 $c cm일 때, 높이는 몇 cm인지 구하시오.', bb * hn * 2, bd * hd * c,
          '평행사변형의 넓이는 ${fr(bb, bd)} × ${fr(hn, hd)} = ${frS(bb * hn, bd * hd)} cm²예요. 삼각형의 높이는 ${frS(bb * hn, bd * hd)} × 2 ÷ $c = ${frMixedS(bb * hn * 2, bd * hd * c)} cm예요.',
          ['($bw + ${fr(bn, bd)}) × ${fr(hn, hd)} × 2 ÷ $c = ${qv(bb * hn * 2, bd * hd * c)}']);
    case 8:
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6, 7]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6, 7]);
      if (a * d == b * c) return _lv3(r, i + 10);
      return advFrac(r, '민수가 가진 구슬 수의 ${waGwa(fr(a, b))} 지아가 가진 구슬 수의 ${iGa(fr(c, d))} 같다. 민수의 구슬 수는 지아의 구슬 수의 몇 배인지 구하시오.', c * b, d * a,
          '(민수) × ${fr(a, b)} = (지아) × ${fr(c, d)}이니 (민수) = (지아) × ${fr(c, d)} ÷ ${yeyo(fr(a, b))}. ${fr(c, d)} ÷ ${fr(a, b)} = ${frMixedS(c * b, d * a)}배예요.',
          ['${fr(c, d)} ÷ ${fr(a, b)} = ${qv(c * b, d * a)}']);
    default:
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6]);
      final k = rnd(r, 2, 12);
      return advNum('${frMixedS(k * a * c, b * d)} ÷ ${fr(a, b)} ÷ ${eulReul(fr(c, d))} 계산하시오.', k,
          '앞에서부터 차례로 나누어요. ${frMixedS(k * a * c, b * d)} × ${frS(b, a)} × ${frS(d, c)} = ${yeyo('$k')}.',
          ['${_ml(k * a * c, b * d)} ÷ ${fr(a, b)} ÷ ${fr(c, d)} = $k']);
  }
}

ElemAdvancedItem _lv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      while (true) {
        final m = rnd(r, 4, 15), a = rnd(r, 1, m - 1), b = rnd(r, 2, 12);
        if (b * m % (m - a) != 0 || b * m ~/ (m - a) == m) continue;
        final days = b * m ~/ (m - a);
        return advNum('어떤 일을 민수가 혼자 하면 $m일이 걸린다. 이 일을 민수가 $a일 동안 하고, 나머지를 지아가 혼자 $b일 동안 하여 끝냈다. 이 일을 지아가 처음부터 혼자 하면 며칠이 걸리는지 구하시오.', days,
            '전체 일의 양을 1이라 하면 민수가 한 일은 ${frS(a, m)}, 지아가 $b일 동안 한 일은 1 − ${frS(a, m)} = ${yeyo(frS(m - a, m))}. 지아 혼자 하면 $b ÷ ${frS(m - a, m)} = $days일이에요.',
            ['$b ÷ (1 − ${qv(a, m)}) = $days']);
      }
    case 1:
      final pairs = <(int, int)>[
        for (var x = 2; x <= 12; x++)
          for (var y = x + 1; y <= 15; y++)
            if (60 * x * y % (x + y) == 0) (x, y),
      ];
      final (x, y) = pick<(int, int)>(r, pairs);
      final t = 60 * x * y ~/ (x + y);
      return advNum('빈 물통을 가 수도꼭지로만 채우면 $x시간, 나 수도꼭지로만 채우면 $y시간이 걸린다. 두 수도꼭지를 함께 틀어 빈 물통을 가득 채우는 데 걸리는 시간은 몇 분인지 구하시오.', t,
          '1시간에 가는 물통의 1/$x, 나는 1/${eulReul(y)} 채우니 함께 ${fr(1, x)} + ${fr(1, y)} = ${frS(x + y, x * y)}만큼 채워요. 1 ÷ ${frS(x + y, x * y)} = ${frMixedS(x * y, x + y)}시간 = $t분이에요.',
          ['1 ÷ (1/$x + 1/$y) × 60 = $t']);
    case 2:
      while (true) {
        final v1 = rnd(r, 3, 12) * 4, v2 = rnd(r, 3, 12) * 3;
        final (n, d) = _pf(r, const [3, 4, 5, 6]);
        final w = rnd(r, 1, 2);
        final tn = w * d + n;
        final (p1, q1) = _pf(r, const [2, 3, 4, 5]);
        final (p2, q2) = _pf(r, const [2, 3, 4, 5]);
        if ((v1 + v2) * tn % d != 0) continue;
        return advNum('같은 곳에서 서로 반대 방향으로 동시에 출발하였다. 민수는 ${fr(p1, q1)}시간에 ${frMixedS(v1 * p1, q1)} km, 지아는 ${fr(p2, q2)}시간에 ${frMixedS(v2 * p2, q2)} km를 가는 빠르기로 간다. ${mixed(w, n, d)}시간 후 두 사람 사이의 거리는 몇 km인지 구하시오.',
            (v1 + v2) * tn ~/ d,
            '1시간에 민수는 ${frMixedS(v1 * p1, q1)} ÷ ${fr(p1, q1)} = ${v1}km, 지아는 ${frMixedS(v2 * p2, q2)} ÷ ${fr(p2, q2)} = ${v2}km를 가요. 1시간에 ${v1 + v2}km씩 멀어지니 ${v1 + v2} × ${mixed(w, n, d)} = ${(v1 + v2) * tn ~/ d}km예요.',
            ['(${_ml(v1 * p1, q1)} ÷ ${fr(p1, q1)} + ${_ml(v2 * p2, q2)} ÷ ${fr(p2, q2)}) × ($w + ${fr(n, d)}) = ${(v1 + v2) * tn ~/ d}']);
      }
    case 3:
      final d = pick<int>(r, const [7, 9, 11, 12, 13]);
      final k = rnd(r, 2, 9);
      final ok = [for (var x = 1; x < d; x++) if (k * d % x == 0) x];
      final best = ok.last;
      return advNum('□/${eunNeun(d)} 진분수이다. $k ÷ □/$d의 몫이 자연수가 되도록 하는 자연수 □ 중에서 가장 큰 수를 구하시오.', best,
          '$k ÷ □/$d = $k × $d ÷ □ = ${k * d} ÷ □이니 □는 ${k * d}의 약수이면서 $d보다 작아야 해요. 그런 수 중 가장 큰 수는 ${yeyo('$best')}.',
          ['mod(${k * d}, $best) = 0', for (var x = best + 1; x < d; x++) 'mod(${k * d}, $x) != 0'],
          bound: [for (final x in ok) '$x']);
    case 4:
      while (true) {
        final (a, b) = _pf(r, const [2, 3, 4]);
        final w = rnd(r, 1, 3);
        final (c, e) = _pf(r, const [2, 3, 4, 5]);
        final cw = rnd(r, 1, 2);
        final tn = w * b + a, mn = cw * e + c;
        final hours = tn * rnd(r, 2, 8);
        if (hours % b != 0) continue;
        final h = hours ~/ b;
        final cnt = h * b ~/ tn;
        if (cnt * mn % e != 0) continue;
        final late = cnt * mn ~/ e;
        return advNum('어떤 시계는 ${mixed(w, a, b)}시간마다 ${mixed(cw, c, e)}분씩 늦어진다. 이 시계를 정확히 맞춘 뒤 $h시간이 지나면 시계는 몇 분 늦어지는지 구하시오.', late,
            '$h ÷ ${mixed(w, a, b)} = $h × ${fr(b, tn)} = ${yeyo('$cnt')}. ${mixed(w, a, b)}시간이 $cnt번 지나니 ${mixed(cw, c, e)} × $cnt = $late분 늦어져요.',
            ['$h ÷ ($w + ${fr(a, b)}) × ($cw + ${fr(c, e)}) = $late']);
      }
    case 5:
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [2, 3, 4, 5]);
      final (e, f) = _pf(r, const [2, 3, 5, 7]);
      final (xn, xd) = _pf(r, const [3, 4, 5, 6, 7]);
      // x ÷ a/b × c/d ÷ e/f = N
      final nn = xn * b * c * f, nd = xd * a * d * e;
      return advFrac(r, '어떤 수를 ${_ro(fr(a, b))} 나눈 몫에 ${eulReul(fr(c, d))} 곱하고, 다시 ${_ro(fr(e, f))} 나누었더니 ${iGa(frMixedS(nn, nd))} 되었다. 어떤 수를 구하시오.', xn, xd,
          '거꾸로 계산해요. ${frMixedS(nn, nd)} × ${fr(e, f)} ÷ ${fr(c, d)} × ${fr(a, b)} = ${yeyo(frS(xn, xd))}.',
          ['${_ml(nn, nd)} × ${fr(e, f)} ÷ ${fr(c, d)} × ${fr(a, b)} = ${qv(xn, xd)}']);
    case 6:
      final a = rnd(r, 3, 6), c = rnd(r, 3, 7), b = rnd(r, 1, c - 1);
      final whole = a * c * rnd(r, 1, 4);
      final left = whole * (a - 1) * (c - b) ~/ (a * c);
      if (left == 0) return _lv4(r, i + 10);
      return advNum('끈 전체의 ${eulReul(fr(1, a))} 사용하고, 남은 끈의 ${eulReul(fr(b, c))} 다시 사용했더니 $left m가 남았다. 처음 끈의 길이는 몇 m인지 구하시오.', whole,
          '처음에 쓰고 남은 끈은 전체의 ${fr(a - 1, a)}, 다시 쓰고 남은 끈은 그 ${yeyo(fr(c - b, c))}. $left ÷ ${frS(c - b, c)} = ${frS(left * c, c - b)}, ${frS(left * c, c - b)} ÷ ${frS(a - 1, a)} = ${whole}m예요.',
          ['$left ÷ ${qv(c - b, c)} ÷ ${qv(a - 1, a)} = $whole']);
    case 7:
      while (true) {
        final a = rnd(r, 2, 10), b = rnd(r, a + 1, 20);
        if (a * b % (b - a) != 0) continue;
        final t = a * b ~/ (b - a);
        return advNum('빈 물통을 수도꼭지로 채우면 $a시간 만에 가득 차고, 가득 찬 물통의 배수구를 열면 $b시간 만에 물이 모두 빠진다. 배수구를 연 채로 빈 물통에 수도꼭지를 틀면 가득 차는 데 몇 시간이 걸리는지 구하시오.', t,
            '1시간에 ${fr(1, a)}만큼 차고 ${fr(1, b)}만큼 빠지니 ${frS(b - a, a * b)}씩 차요. 1 ÷ ${frS(b - a, a * b)} = $t시간이에요.',
            ['1 ÷ (1/$a − 1/$b) = $t']);
      }
    case 8:
      while (true) {
        final (p1, q1) = _pf(r, const [2, 3, 4]);
        final (p2, q2) = _pf(r, const [2, 3, 5]);
        final w1 = rnd(r, 30, 80), w2 = rnd(r, 30, 80);
        final vn = (w1 * q1 + p1) * q2 + (w2 * q2 + p2) * q1, vd = q1 * q2; // 두 빠르기의 합(m/분)
        final t = rnd(r, 2, 12);
        if (vn * t % vd != 0) continue;
        final len = vn * t ~/ vd;
        return advNum('둘레가 $len m인 호수의 같은 지점에서 민수와 지아가 서로 반대 방향으로 동시에 걷기 시작하였다. 민수는 1분에 ${mixed(w1, p1, q1)} m, 지아는 1분에 ${mixed(w2, p2, q2)} m씩 걷는다. 두 사람이 처음으로 만나는 것은 출발한 지 몇 분 후인지 구하시오.', t,
            '1분에 두 사람 사이가 ${mixed(w1, p1, q1)} + ${mixed(w2, p2, q2)} = ${frMixedS(vn, vd)} m씩 줄어요. $len ÷ ${frMixedS(vn, vd)} = $t분이에요.',
            ['$len ÷ ($w1 + ${fr(p1, q1)} + $w2 + ${fr(p2, q2)}) = $t']);
      }
    default:
      final cards = pickCards(r, 4, lo: 1, hi: 9);
      final big = r.nextBool();
      final vals = <(int, int, int, int)>[];
      for (final p in permsOf(cards)) {
        if (p[0] < p[1] && p[2] < p[3]) vals.add((p[0], p[1], p[2], p[3]));
      }
      vals.sort((x, y) => cmpFrac(x.$1 * x.$4, x.$2 * x.$3, y.$1 * y.$4, y.$2 * y.$3));
      final (a, b, c, d) = big ? vals.last : vals.first;
      return advFrac(r, '수 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 (진분수) ÷ (진분수)를 만들려고 한다. 몫이 가장 ${big ? '클' : '작을'} 때의 몫을 구하시오.', a * d, b * c,
          '몫을 ${big ? '크게' : '작게'} 하려면 나누어지는 분수는 ${big ? '크게' : '작게'}, 나누는 분수는 ${big ? '작게' : '크게'} 만들어요. ${fr(a, b)} ÷ ${fr(c, d)} = ${yeyo(frMixedS(a * d, b * c))}.',
          ['${fr(a, b)} ÷ ${fr(c, d)} = ${qv(a * d, b * c)}'],
          bound: [for (final v in vals) '${v.$1}/${v.$2} ÷ (${v.$3}/${v.$4})'], boundMax: big);
  }
}

final ElemAdvancedLadder g6FracDiv2Ladder = ElemAdvancedLadder(
  unitId: 'g6-fracdiv2',
  treeId: '초6-분나2-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '(분수) ÷ (분수) 생활 문제',
      summary: '몇 번 들어가는지, 1에 해당하는 양, 넓이로 길이 구하기를 나누는 수의 분모와 분자를 바꾸어 곱해서 풀어요.',
      typeTitles: const ['몇 컵 · 몇 봉지', '넓이 · 거리 역산', '몇 배 · 빈칸'],
      seconds: 50,
      gen: g6FracDiv2Lv2,
      guideSource: g6FracDiv2GuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '대분수 나눗셈 역산 · 바로잡기',
      summary: '잘못 계산한 식을 거꾸로 풀고, 대분수의 나눗셈으로 빈칸 · 시간 · 남는 양을 구해요.',
      typeTitles: const ['잘못 계산한 식 바로잡기', '대분수 역산 · 시간', '나누고 남는 양'],
      seconds: 80,
      gen: g6FracDiv2Lv3,
      guideSource: g6FracDiv2GuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '일의 양 · 속력 · 카드 최대 최소',
      summary: '전체 일을 1로 보고 혼자 · 함께 · 배수구 문제를 풀고, 속력 복합과 수 카드로 만든 나눗셈의 최대 · 최소를 따져요.',
      typeTitles: const ['일의 양 · 물통', '속력 · 시계', '거꾸로 계산 · 카드'],
      seconds: 100,
      gen: g6FracDiv2Lv4,
      guideSource: g6FracDiv2GuideLv4,
    ),
  ],
);
