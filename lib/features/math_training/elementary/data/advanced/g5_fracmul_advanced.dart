/// 초5 「분수의 곱셈」(대단원 `g5-fracmul`, 저장 기준 `초5-분곱-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 자연수 또는 기약분수(1보다 크면 대분수 보기)이고,
/// 분모는 60 이하로 둔다([advTidy]). 검증식을 함께 낸다.
/// - Lv 2 응용: 전체의 몇 분의 몇 · 나머지의 몇 분의 몇, 넓이 · 거리 · 무게, 시간 단위, □ 안의 가장 큰 수
/// - Lv 3 심화: 남은 양으로 처음 양 역산, 잘못 계산한 식 바로잡기, 튀어 오른 공의 높이, 넓이 배율, 단위분수 곱의 범위
/// - Lv 4 최상위: 공의 이동 거리, 역순 분수 추론(몇 분의 몇보다 몇 개 더), 수 카드 곱의 최대 · 최소, 곱이 자연수가 되는 수, 연쇄 곱
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_fracmul_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 진분수 a/b(기약).
(int, int) _pf(Random r, List<int> dens) {
  while (true) {
    final b = pick(r, dens), a = rnd(r, 1, b - 1);
    if (gcdInt(a, b) == 1) return (a, b);
  }
}

/// 대분수 w와 a/b → 표시 글 · 검증식 글 · 가분수 분자.
String _ms(int w, int a, int b) => mixed(w, a, b);
String _ml(int w, int a, int b) => '($w + $a/$b)';

ElemAdvancedItem g5FracMulLv2(Random r, int i) => advTidy(r, i, _lv2);
ElemAdvancedItem g5FracMulLv3(Random r, int i) => advTidy(r, i, _lv3);
ElemAdvancedItem g5FracMulLv4(Random r, int i) => advTidy(r, i, _lv4);

ElemAdvancedItem _lv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 8]);
      final (c, d) = _pf(r, const [2, 3, 4, 5]);
      final m = b * d * rnd(r, 2, 10) * 100;
      final rest = m - m * a ~/ b, book = rest * c ~/ d;
      return advNum('용돈 $m원의 ${eulReul(fr(a, b))} 저금하고, 나머지의 ${euro(fr(c, d))} 책을 샀다. 책값은 얼마인지 구하시오.', book,
          '저금하고 남은 돈은 전체의 1 − ${fr(a, b)} = ${eulReul(fr(b - a, b))}, $m × ${fr(b - a, b)} = $rest원이에요. 책값은 $rest × ${fr(c, d)} = $book원이에요.',
          ['$m × (1 − $a/$b) × $c/$d = $book']);
    case 1:
      final w = rnd(r, 1, 4);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7]);
      final n = (w * b + a) * c, dd = b * d;
      return advFrac(r, '가로가 ${_ms(w, a, b)}m, 세로가 ${fr(c, d)}m인 직사각형 모양 꽃밭의 넓이는 몇 m²인지 구하시오.', n, dd,
          '대분수를 가분수로 바꾸면 ${yeyo(fr(w * b + a, b))}. ${fr(w * b + a, b)} × ${fr(c, d)} = ${fr(n, dd)} = ${frMixedS(n, dd)}m²예요.',
          ['${_ml(w, a, b)} × $c/$d = ${qv(n, dd)}']);
    case 2:
      final (a, b) = pick(r, const [(1, 3), (3, 8), (1, 4), (5, 12), (1, 6), (7, 24), (2, 3), (5, 8), (1, 8), (1, 12)]);
      final (c, d) = pick(r, const [(1, 2), (1, 3), (2, 3), (1, 4), (3, 4)]);
      final h = 24 * a ~/ b, rest = 24 - h;
      if ((rest * c) % d != 0) return _lv2(r, i + 10);
      return advNum('하루의 ${eunNeun(fr(a, b))} 잠을 자고, 남은 시간의 ${eunNeun(fr(c, d))} 학교와 학원에서 보냈다. 학교와 학원에서 보낸 시간은 몇 시간인지 구하시오.', rest * c ~/ d,
          '잠잔 시간은 24 × ${fr(a, b)} = $h시간, 남은 시간은 $rest시간이에요. $rest × ${fr(c, d)} = ${rest * c ~/ d}시간이에요.',
          ['(24 − 24 × $a/$b) × $c/$d = ${rest * c ~/ d}']);
    case 3:
      final w = rnd(r, 2, 6);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6]);
      final n = (w * b + a) * c, dd = b * d;
      return advFrac(r, '한 시간에 ${_ms(w, a, b)}km를 가는 빠르기로 ${fr(c, d)}시간 동안 걸었다. 걸은 거리는 몇 km인지 구하시오.', n, dd,
          '(걸은 거리) = (한 시간에 가는 거리) × (걸린 시간)이에요. ${fr(w * b + a, b)} × ${fr(c, d)} = ${frMixedS(n, dd)}km예요.',
          ['${_ml(w, a, b)} × $c/$d = ${qv(n, dd)}']);
    case 4:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final w = rnd(r, 1, 4);
      final (c, d) = _pf(r, const [2, 3, 4, 5]);
      final n = a * (w * d + c), dd = b * d;
      return advFrac(r, '1m의 무게가 ${fr(a, b)}kg인 철사가 있다. 이 철사 ${_ms(w, c, d)}m의 무게는 몇 kg인지 구하시오.', n, dd,
          '${fr(a, b)} × ${fr(w * d + c, d)} = ${fr(n, dd)} = ${frMixedS(n, dd)}kg이에요.', ['$a/$b × ${_ml(w, c, d)} = ${qv(n, dd)}']);
    case 5:
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6]);
      final n = b * d * rnd(r, 1, 3) * (b * d <= 12 ? 2 : 1);
      final boys = n * a ~/ b, g = boys * c ~/ d;
      if (n > 40 || g == 0) return _lv2(r, i + 10);
      return advNum('우리 반 학생 $n명 중에서 ${eunNeun(fr(a, b))} 남학생이고, 남학생의 ${eunNeun(fr(c, d))} 안경을 썼다. 안경을 쓴 남학생은 몇 명인지 구하시오.', g,
          '남학생은 $n × ${fr(a, b)} = $boys명이에요. 안경을 쓴 남학생은 $boys × ${fr(c, d)} = $g명이에요.', ['$n × $a/$b × $c/$d = $g']);
    case 6:
      final w = rnd(r, 1, 3);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final (e, f) = _pf(r, const [2, 3, 4, 5]);
      final n = (w * b + a) * c * e, dd = b * d * f;
      return advFrac(r, '${_ms(w, a, b)} × ${fr(c, d)} × ${eulReul(fr(e, f))} 계산하시오.', n, dd,
          '대분수를 가분수로 바꾸고, 약분할 수 있으면 먼저 약분해서 곱해요. 답은 ${yeyo(frMixedS(n, dd))}.',
          ['${_ml(w, a, b)} × $c/$d × $e/$f = ${qv(n, dd)}']);
    case 7:
      final k = rnd(r, 4, 20);
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      if ((k * a) % b == 0) return _lv2(r, i + 10);
      final v = k * a ~/ b;
      return advNum('$k × ${fr(a, b)} > □일 때, □ 안에 들어갈 수 있는 자연수 중에서 가장 큰 수를 구하시오.', v,
          '$k × ${fr(a, b)} = ${fr(k * a, b)} = ${yeyo(frMixedS(k * a, b))}. 이보다 작은 자연수 중 가장 큰 수는 ${yeyo('$v')}.',
          ['$k × $a/$b > $v', '$k × $a/$b < ${v + 1}']);
    case 8:
      final w = rnd(r, 1, 4);
      final (a, b) = pick(r, const [(1, 4), (3, 4), (1, 5), (2, 5), (3, 5), (4, 5), (1, 6), (5, 6), (1, 10), (3, 10), (7, 10), (1, 12), (5, 12), (7, 12), (1, 15), (4, 15)]);
      final mins = w * 60 + 60 * a ~/ b;
      return advNum('${_ms(w, a, b)}시간은 몇 분인지 구하시오.', mins,
          '1시간은 60분이에요. $w시간은 ${w * 60}분, ${fr(a, b)}시간은 60 × ${fr(a, b)} = ${60 * a ~/ b}분이니 모두 $mins분이에요.', ['60 × ${_ml(w, a, b)} = $mins']);
    default:
      final w = rnd(r, 1, 3);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final n = (w * b + a) * (w * b + a), dd = b * b;
      return advFrac(r, '한 변의 길이가 ${_ms(w, a, b)}cm인 정사각형의 넓이는 몇 cm²인지 구하시오.', n, dd,
          '${fr(w * b + a, b)} × ${fr(w * b + a, b)} = ${fr(n, dd)} = ${frMixedS(n, dd)}cm²예요.', ['${_ml(w, a, b)} × ${_ml(w, a, b)} = ${qv(n, dd)}']);
  }
}

ElemAdvancedItem _lv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7]);
      final (c, d) = _pf(r, const [2, 3, 4, 5]);
      final n = b * d * rnd(r, 1, 6);
      final left = n * (b - a) ~/ b * (d - c) ~/ d;
      if (left == 0) return _lv3(r, i + 10);
      return advNum('구슬을 형에게 전체의 ${fr(a, b)}만큼 주고, 남은 구슬의 ${fr(c, d)}만큼 동생에게 주었더니 $left개가 남았다. 처음에 있던 구슬은 몇 개인지 구하시오.', n,
          '남은 구슬은 처음의 (1 − ${fr(a, b)}) × (1 − ${fr(c, d)}) = ${yeyo(frS((b - a) * (d - c), b * d))}. 처음 구슬의 ${iGa(frS((b - a) * (d - c), b * d))} $left개이니 처음 구슬은 $n개예요.',
          ['$n × (1 − $a/$b) × (1 − $c/$d) = $left']);
    case 1:
      final (a, b) = _pf(r, const [2, 3, 4]);
      final (c, d) = _pf(r, const [3, 4, 5]);
      final (e, f) = _pf(r, const [2, 3, 5]);
      final n = b * d * f * rnd(r, 1, 3);
      final r1 = n - n * a ~/ b, r2 = r1 - r1 * c ~/ d, r3 = r2 - r2 * e ~/ f;
      if (r3 == 0 || n > 400) return _lv3(r, i + 10);
      return advNum('책을 첫째 날에 전체의 ${fr(a, b)}, 둘째 날에 나머지의 ${fr(c, d)}, 셋째 날에 그 나머지의 ${fr(e, f)}만큼 읽었더니 $r3쪽이 남았다. 책은 모두 몇 쪽인지 구하시오.', n,
          '날마다 남은 양이 (1 − 읽은 부분)만큼 줄어요. 남은 쪽수는 전체의 ${fr(b - a, b)} × ${fr(d - c, d)} × ${fr(f - e, f)} = ${frS((b - a) * (d - c) * (f - e), b * d * f)}이니 전체는 $n쪽이에요.',
          ['$n × (1 − $a/$b) × (1 − $c/$d) × (1 − $e/$f) = $r3']);
    case 2:
      final (x1, x2) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final w = rnd(r, 1, 3);
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6]);
      final xn = w * x2 + x1, xd = x2;
      final sn = xn * b + a * xd, sd = xd * b;
      return advFrac(r, '어떤 수에 ${eulReul(fr(a, b))} 곱해야 할 것을 잘못하여 더했더니 ${iGa(frMixedS(sn, sd))} 되었다. 바르게 계산한 값을 구하시오.', xn * a, xd * b,
          '어떤 수는 ${frMixedS(sn, sd)} − ${fr(a, b)} = ${yeyo(_ms(w, x1, x2))}. 바르게 계산하면 ${_ms(w, x1, x2)} × ${fr(a, b)} = ${yeyo(frMixedS(xn * a, xd * b))}.',
          ['${qv(sn, sd)} − $a/$b = ${_ml(w, x1, x2)}', '${_ml(w, x1, x2)} × $a/$b = ${qv(xn * a, xd * b)}']);
    case 3:
      final (a, b) = pick(r, const [(1, 2), (2, 3), (3, 4), (2, 5), (3, 5), (4, 5)]);
      final h = b * b * rnd(r, 1, 6) * pick<int>(r, const [1, 2]);
      final h2 = h * a * a ~/ (b * b);
      return advNum('떨어진 높이의 ${fr(a, b)}만큼 튀어 오르는 공이 있다. 이 공을 ${h}cm 높이에서 떨어뜨렸을 때, 두 번째로 튀어 오른 높이는 몇 cm인지 구하시오.', h2,
          '첫 번째로 튀어 오른 높이는 $h × ${fr(a, b)} = ${h * a ~/ b}cm, 두 번째는 ${h * a ~/ b} × ${fr(a, b)} = ${h2}cm예요.', ['$h × $a/$b × $a/$b = $h2']);
    case 4:
      final (a, b) = pick(r, const [(3, 2), (4, 3), (5, 4), (5, 3), (7, 4), (6, 5)]);
      final (c, d) = _pf(r, const [2, 3, 4, 5, 6]);
      final n = a * c, dd = b * d;
      return advFrac(r, '직사각형의 가로를 처음의 ${frMixedS(a, b)}배로 늘이고, 세로를 처음의 ${fr(c, d)}배로 줄였다. 새 직사각형의 넓이는 처음 넓이의 몇 배인지 구하시오.', n, dd,
          '넓이는 가로 × 세로이니 ${frMixedS(a, b)} × ${fr(c, d)} = ${frMixedS(n, dd)}배예요.', ['$a/$b × $c/$d = ${qv(n, dd)}']);
    case 5:
      final (a, b) = _pf(r, const [3, 4, 5, 6]);
      final k1 = rnd(r, 3, 12), w = rnd(r, 1, 3);
      final (c, d) = _pf(r, const [2, 3, 4, 5]);
      final lo = (k1 * a, b), hi = ((w * d + c) * k1, d);
      final from = lo.$1 ~/ lo.$2 + 1, to = (hi.$1 % hi.$2 == 0) ? hi.$1 ~/ hi.$2 - 1 : hi.$1 ~/ hi.$2;
      if (to < from) return _lv3(r, i + 10);
      final cnt = to - from + 1;
      return advNum('${fr(a, b)} × $k1 < □ < ${_ms(w, c, d)} × $k1일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.', cnt,
          '왼쪽은 ${frMixedS(lo.$1, lo.$2)}, 오른쪽은 ${yeyo(frMixedS(hi.$1, hi.$2))}. 그 사이의 자연수는 $from부터 $to까지 $cnt개예요.',
          ['$a/$b × $k1 < $from', '${_ml(w, c, d)} × $k1 > $to', '$a/$b × $k1 >= ${from - 1}', '${_ml(w, c, d)} × $k1 <= ${to + 1}', '$to − $from + 1 = $cnt']);
    case 6:
      final (a, b) = pick(r, const [(1, 2), (3, 4), (2, 5), (4, 5), (5, 6)]);
      final m = rnd(r, 3, 8), s = pick(r, const [12, 15, 20, 24, 30, 36, 40, 45]);
      final water = (m * 60 + s) * a, dd = 60 * b;
      return advFrac(r, '1분에 ${fr(a, b)}L씩 물이 나오는 수도로 $m분 $s초 동안 물을 받았다. 받은 물은 몇 L인지 구하시오.', water, dd,
          '$s초는 ${fr(s, 60)}분 = ${frS(s, 60)}분이니 ${_ms(m, s ~/ gcdInt(s, 60), 60 ~/ gcdInt(s, 60))}분이에요. ${fr(a, b)} × ${_ms(m, s ~/ gcdInt(s, 60), 60 ~/ gcdInt(s, 60))} = ${frMixedS(water, dd)}L예요.',
          ['$a/$b × ($m + $s/60) = ${qv(water, dd)}']);
    case 7:
      final a = rnd(r, 2, 6), nN = pick(r, const [24, 30, 36, 40, 48, 60]);
      final mx = (nN + a - 1) ~/ a - 1;
      if (mx < 2) return _lv3(r, i + 10);
      return advNum('1/$a × 1/□ > 1/$nN일 때, □ 안에 들어갈 수 있는 자연수 중에서 가장 큰 수를 구하시오.', mx,
          '1/$a × 1/□ = 1/($a × □)이에요. 단위분수는 분모가 작을수록 크니 $a × □ < ${eulReul(nN)} 만족해야 해요. 가장 큰 □는 ${yeyo('$mx')}.',
          ['$a × $mx < $nN', '1/$a × 1/$mx > 1/$nN', '1/$a × 1/${mx + 1} <= 1/$nN']);
    case 8:
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7]);
      final x = b * d * rnd(r, 1, 8);
      final v = x * a * c ~/ (b * d);
      return advNum('어떤 수의 ${fr(a, b)}의 ${eunNeun(fr(c, d))} $v이다. 어떤 수를 구하시오.', x,
          '어떤 수의 ${fr(a, b)} × ${fr(c, d)} = ${iGa(frS(a * c, b * d))} ${iGa(v)} 되는 거예요. 어떤 수 × ${frS(a * c, b * d)} = $v이니 어떤 수는 ${yeyo('$x')}.',
          ['$x × $a/$b × $c/$d = $v']);
    default:
      final (x1, x2) = _pf(r, const [3, 4, 5, 6]);
      final w = rnd(r, 2, 4);
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final xn = w * x2 + x1, xd = x2;
      final sn = xn * b - a * xd, sd = xd * b;
      return advFrac(r, '어떤 수에 ${eulReul(fr(a, b))} 곱해야 할 것을 잘못하여 뺐더니 ${iGa(frMixedS(sn, sd))} 되었다. 바르게 계산한 값을 구하시오.', xn * a, xd * b,
          '어떤 수는 ${frMixedS(sn, sd)} + ${fr(a, b)} = ${yeyo(_ms(w, x1, x2))}. 바르게 계산하면 ${_ms(w, x1, x2)} × ${fr(a, b)} = ${yeyo(frMixedS(xn * a, xd * b))}.',
          ['${qv(sn, sd)} + $a/$b = ${_ml(w, x1, x2)}', '${_ml(w, x1, x2)} × $a/$b = ${qv(xn * a, xd * b)}']);
  }
}

ElemAdvancedItem _lv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = pick(r, const [(1, 2), (2, 3), (3, 4), (2, 5), (3, 5), (4, 5)]);
      final h = b * b * rnd(r, 1, 5) * pick<int>(r, const [1, 2, 4]);
      final h2 = h * a * a ~/ (b * b);
      return advNum('떨어진 높이의 ${fr(a, b)}만큼 튀어 오르는 공이 있다. 이 공을 어떤 높이에서 떨어뜨렸더니 두 번째로 튀어 오른 높이가 ${h2}cm였다. 처음 공을 떨어뜨린 높이는 몇 cm인지 구하시오.', h,
          '처음 높이의 ${fr(a, b)} × ${fr(a, b)} = ${iGa(frS(a * a, b * b))} ${h2}cm예요. 거꾸로 생각하면 첫 번째로 튀어 오른 높이는 ${h * a ~/ b}cm, 처음 높이는 ${h}cm예요.',
          ['$h × $a/$b × $a/$b = $h2']);
    case 1:
      final (a, b) = pick(r, const [(1, 2), (2, 3), (3, 4), (3, 5), (4, 5)]);
      final h = b * b * rnd(r, 1, 4) * 2;
      final b1 = h * a ~/ b, b2 = b1 * a ~/ b;
      final dist = h + 2 * b1 + 2 * b2;
      return advNum('떨어진 높이의 ${fr(a, b)}만큼 튀어 오르는 공을 ${h}m 높이에서 떨어뜨렸다. 공이 세 번째로 땅에 닿을 때까지 움직인 거리는 모두 몇 m인지 구하시오.', dist,
          '튀어 오른 높이는 ${b1}m, ${b2}m예요. 튀어 오른 만큼 다시 내려오니 $h + $b1 × 2 + $b2 × 2 = ${dist}m예요.',
          ['$h + $h × $a/$b × 2 + $h × $a/$b × $a/$b × 2 = $dist']);
    case 2:
      for (var t = 0; t < 100; t++) {
        final (a, b) = pick(r, const [(1, 2), (1, 3), (1, 4), (2, 3), (1, 5)]);
        final (c, d) = pick(r, const [(1, 2), (1, 3), (2, 3), (1, 4), (3, 4)]);
        final p = rnd(r, 1, 4), q = rnd(r, 1, 4), left = rnd(r, 2, 15);
        // 거꾸로: 동생에게 준 뒤 left, 동생에게 남은 것의 c/d보다 q개 더 → 형에게 주고 남은 r1.
        final r1n = (left + q) * d;
        if (r1n % (d - c) != 0) continue;
        final r1 = r1n ~/ (d - c);
        final n0 = (r1 + p) * b;
        if (n0 % (b - a) != 0) continue;
        final n = n0 ~/ (b - a);
        if (n > 300 || (n * a) % b != 0 || (r1 * c) % d != 0) continue;
        return advNum('구슬을 형에게 전체의 ${fr(a, b)}보다 $p개 더 주고, 남은 구슬의 ${fr(c, d)}보다 $q개 더 동생에게 주었더니 $left개가 남았다. 처음에 있던 구슬은 몇 개인지 구하시오.', n,
            '거꾸로 생각해요. 동생에게 주기 전 구슬의 ${iGa(fr(d - c, d))} $left + $q = ${left + q}개이니 형에게 주고 남은 구슬은 $r1개예요. 처음 구슬의 ${iGa(fr(b - a, b))} $r1 + $p = ${r1 + p}개이니 처음 구슬은 $n개예요.',
            ['$n − ($n × $a/$b + $p) = $r1', '$r1 − ($r1 × $c/$d + $q) = $left']);
      }
      return _lv4(r, 0);
    case 3:
    case 4:
      final big = i % 10 == 3;
      for (var t = 0; t < 50; t++) {
        final cards = pickCards(r, 4, lo: 1, hi: 9);
        final cands = <(int, int)>[];
        for (final p in permsOf(cards)) {
          if (p[0] < p[1] && p[2] < p[3] && (p[0] * 10 + p[1]) < (p[2] * 10 + p[3])) cands.add((p[0] * p[2], p[1] * p[3]));
        }
        if (cands.isEmpty) continue;
        cands.sort((x, y) => cmpFrac(x.$1, x.$2, y.$1, y.$2));
        final best = big ? cands.last : cands.first;
        final g = gcdInt(best.$1, best.$2);
        if (best.$2 ~/ g > 60) continue;
        return advFrac(r, '수 카드 ${cards.join(', ')} 네 장을 한 번씩 모두 사용하여 진분수 두 개를 만들고, 두 진분수를 곱하려고 한다. 곱이 가장 ${big ? '클' : '작을'} 때의 값을 구하시오.',
            best.$1, best.$2,
            big
                ? '곱을 크게 하려면 분모에 작은 수가 오지 않게, 분자에 큰 수를 두어요. 가능한 곱을 비교하면 가장 큰 곱은 ${yeyo(frS(best.$1, best.$2))}.'
                : '곱을 작게 하려면 분자에 작은 수, 분모에 큰 수를 두어요. 가능한 곱을 비교하면 가장 작은 곱은 ${yeyo(frS(best.$1, best.$2))}.',
            ['${best.$1}/${best.$2} = ${qv(best.$1, best.$2)}'],
            bound: [for (final c in cands) '${c.$1}/${c.$2}'], boundMax: big);
      }
      return _lv4(r, 0);
    case 5:
      final (a, b) = _pf(r, const [4, 6, 8, 9, 10, 12, 14, 15]);
      final (c, d) = _pf(r, const [4, 6, 8, 9, 10, 12, 15, 16]);
      if (b == d) return _lv4(r, i + 10);
      final l = lcmInt(b, d);
      if (l > 120) return _lv4(r, i + 10);
      return advNum('${fr(a, b)} × □와 ${fr(c, d)} × □가 모두 자연수가 되도록 하는 가장 작은 자연수 □를 구하시오.', l,
          '${eunNeun(fr(a, b))} 기약분수이니 □는 $b의 배수여야 하고, 같은 까닭으로 $d의 배수여야 해요. 가장 작은 □는 ${waGwa(b)} $d의 최소공배수 ${yeyo('$l')}.',
          ['lcm($b, $d) = $l', 'mod($l × $a, $b) = 0', 'mod($l × $c, $d) = 0']);
    case 6:
      final a = rnd(r, 6, 15), b = rnd(r, 6, 15);
      if (a == b) return _lv4(r, i + 10);
      final k = rnd(r, 2, 4);
      final n = k * (a + b), dd = a * b;
      if (n >= dd) return _lv4(r, i + 10);
      return advFrac(r, '어떤 일을 민지는 하루에 전체의 1/$a씩, 준호는 하루에 전체의 1/$b씩 한다. 두 사람이 함께 $k일 동안 일했다면, 한 일은 전체의 몇 분의 몇인지 구하시오.', n, dd,
          '두 사람이 하루에 함께 하는 일은 1/$a + 1/$b = ${yeyo(frS(a + b, a * b))}. $k일 동안은 ${frS(a + b, a * b)} × $k = ${yeyo(frS(n, dd))}.',
          ['(1/$a + 1/$b) × $k = ${qv(n, dd)}']);
    case 7:
      final n = rnd(r, 7, 30);
      final minus = r.nextBool();
      if (minus) {
        return advFrac(r, '(1 − 1/2) × (1 − 1/3) × (1 − 1/4) × … × (1 − 1/$n)을 계산하시오.', 1, n,
            '괄호 안을 계산하면 1/2 × 2/3 × 3/4 × … × ${n - 1}/${yeyo('$n')}. 앞 분수의 분자와 뒤 분수의 분모가 차례로 약분되어 1/$n만 남아요.',
            ['1/2 × 2/3 = 1/3', '${n - 1}/$n × 1/${n - 1} = 1/$n']);
      }
      return advFrac(r, '(1 + 1/2) × (1 + 1/3) × (1 + 1/4) × … × (1 + 1/$n)을 계산하시오.', n + 1, 2,
          '괄호 안을 계산하면 3/2 × 4/3 × 5/4 × … × ${n + 1}/${yeyo('$n')}. 차례로 약분되어 ${n + 1}/2만 남으니 답은 ${yeyo(frMixedS(n + 1, 2))}.',
          ['3/2 × 4/3 = 4/2', '${n + 1}/$n × $n/2 = ${qv(n + 1, 2)}']);
    case 8:
      for (var t = 0; t < 100; t++) {
        final (a, b) = _pf(r, const [2, 3, 4, 5, 6]);
        final (c, d) = _pf(r, const [2, 3, 4, 5]);
        final lo = rnd(r, 20, 34), hi = lo + rnd(r, 8, 12);
        final step = lcmInt(b, b * d ~/ gcdInt(a, d));
        final hits = [for (var n = lo + 1; n < hi; n++) if ((n * a) % b == 0 && (n * a ~/ b * c) % d == 0) n];
        if (hits.length != 1) continue;
        final n = hits.first;
        final boys = n * a ~/ b, g = boys * c ~/ d;
        if (g == 0) continue;
        return advNum('어느 반 학생 수는 $lo명보다 많고 $hi명보다 적다. 이 반 학생의 ${eunNeun(fr(a, b))} 남학생이고, 남학생의 ${eunNeun(fr(c, d))} 안경을 썼다. 이 반 학생은 몇 명인지 구하시오.', n,
            '남학생 수 (학생 수) × ${waGwa(fr(a, b))} 안경 쓴 남학생 수 (남학생 수) × ${iGa(fr(c, d))} 모두 자연수여야 해요. 그러려면 학생 수는 $step의 배수여야 하고, $lo보다 크고 $hi보다 작은 수는 ${yeyo('$n')}.',
            ['$n × $a/$b = $boys', '$boys × $c/$d = $g', '$n > $lo', '$n < $hi', 'mod($n, $step) = 0']);
      }
      return _lv4(r, 0);
    default:
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = _pf(r, const [2, 3, 4, 5]);
      final x = b * rnd(r, 1, 8);
      final y = x * a ~/ b + rnd(r, 1, 9);
      if ((y * c) % d != 0) return _lv4(r, i + 10);
      final k = y * c ~/ d;
      return advNum('어떤 수에 ${eulReul(fr(a, b))} 곱하고 ${eulReul(y - x * a ~/ b)} 더한 뒤, 그 결과에 다시 ${eulReul(fr(c, d))} 곱했더니 ${iGa(k)} 되었다. 어떤 수를 구하시오.', x,
          '거꾸로 풀어요. (결과) × ${fr(c, d)} = $k이니 결과는 ${yeyo('$y')}. 더하기 전은 $y − ${y - x * a ~/ b} = ${x * a ~/ b}이고, 어떤 수 × ${fr(a, b)} = ${x * a ~/ b}이니 어떤 수는 ${yeyo('$x')}.',
          ['($x × $a/$b + ${y - x * a ~/ b}) × $c/$d = $k']);
  }
}

final ElemAdvancedLadder g5FracMulLadder = ElemAdvancedLadder(
  unitId: 'g5-fracmul',
  treeId: '초5-분곱-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '분수 곱셈 생활 문제',
      summary: '전체의 몇 분의 몇, 나머지의 몇 분의 몇을 구하고, 넓이 · 거리 · 무게 · 시간을 분수 곱셈으로 계산해요.',
      typeTitles: const ['전체 · 나머지의 몇 분의 몇', '넓이 · 거리 · 무게', '시간 단위 · □ 안의 수'],
      seconds: 50,
      gen: g5FracMulLv2,
      guideSource: g5FracMulGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '연속 분수 곱셈 · 역산',
      summary: '남은 양의 몇 분의 몇을 이어서 곱해 처음 양을 거꾸로 구하고, 잘못 계산한 식을 바로잡고, 튀어 오른 공의 높이와 넓이 배율을 구해요.',
      typeTitles: const ['남은 양으로 처음 양 구하기', '잘못 계산한 식 바로잡기', '공의 높이 · 넓이 배율 · 범위'],
      seconds: 80,
      gen: g5FracMulLv3,
      guideSource: g5FracMulGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '공의 이동 거리 · 역순 추론 · 카드 최대 최소',
      summary: '튀는 공의 처음 높이와 이동 거리를 구하고, 「몇 분의 몇보다 몇 개 더」를 거꾸로 추론하고, 수 카드로 만든 곱의 최대 · 최소와 연쇄 곱을 해결해요.',
      typeTitles: const ['튀는 공 · 처음 높이', '역순 분수 추론', '카드 곱 최대 · 최소 · 연쇄 곱'],
      seconds: 100,
      gen: g5FracMulLv4,
      guideSource: g5FracMulGuideLv4,
    ),
  ],
);
