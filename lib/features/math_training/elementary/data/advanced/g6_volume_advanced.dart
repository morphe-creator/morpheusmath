/// 초6 「직육면체의 부피와 겉넓이」(대단원 `g6-volume`, 저장 기준 `초6-부피-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 부피 = 가로 × 세로 × 높이, 겉넓이 = (가로 × 세로 + 가로 × 높이 + 세로 × 높이) × 2. 1 m³ = 1000000 cm³, 1 L = 1000 cm³.
/// 답은 자연수 또는 유한소수이고 검증식을 함께 낸다. 그림에는 주어진 길이와 '?'만 쓰고 보조선은 그리지 않는다.
/// - Lv 2 응용: 부피 · 겉넓이로 높이 역산, 모서리 합, 두 상자 겉넓이 차, m³ 바꾸기, 쌓기나무 개수, 수조의 물 높이
/// - Lv 3 심화: 전개도로 부피, 돌 넣기 · 물 옮기기, 모서리 합으로 부피, 정육면체 만들기, 자르고 남는 부피, 자른 뒤 늘어난 겉넓이
/// - Lv 4 최상위: 모서리를 파낸 입체 겉넓이, 구멍 뚫린 정육면체, 붙인 입체, 넘치는 물, 기둥을 세운 물 높이, 계단 입체, 겉넓이 최소
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_volume_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemCuboidFigure _box(Object w, Object d, Object h, {bool cube = false}) =>
    ElemCuboidFigure(w: w == '?' ? '?' : '${w}cm', d: d == '?' ? '?' : '${d}cm', h: h == '?' ? '?' : '${h}cm', cube: cube);

int _sa(int w, int d, int h) => 2 * (w * d + w * h + d * h);

/// 쌓기나무 계단(높이 1, 2, …, [n]) 한 줄. 앞뒤로 [d]줄 놓는다는 것은 글로 적는다.
ElemCubesFigure _stairs(int n, int d) => ElemCubesFigure([for (var k = 1; k <= n; k++) 'w' * k], caption: '이 계단을 앞뒤로 $d줄 놓아요.');

ElemAdvancedItem g6VolumeLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w = rnd(r, 3, 20), d = rnd(r, 3, 15), h = rnd(r, 2, 20);
      return advNum('부피가 ${w * d * h}cm³인 직육면체의 가로가 ${w}cm, 세로가 ${d}cm이다. 이 직육면체의 높이는 몇 cm인지 구하시오.', h,
          '(높이) = (부피) ÷ (가로 × 세로) = ${w * d * h} ÷ ${w * d} = ${h}cm예요.', ['${w * d * h} ÷ ($w × $d) = $h'],
          figure: _box(w, d, '?'));
    case 1:
      final s = rnd(r, 2, 20);
      return advNum('겉넓이가 ${6 * s * s}cm²인 정육면체가 있다. 이 정육면체의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', 12 * s,
          '한 면의 넓이는 ${6 * s * s} ÷ 6 = ${s * s}cm²이니 한 모서리는 ${s}cm예요. 모서리는 12개이니 $s × 12 = ${12 * s}cm예요.',
          ['${6 * s * s} ÷ 6 = $s × $s', '$s × 12 = ${12 * s}']);
    case 2:
      final w1 = rnd(r, 3, 15), d1 = rnd(r, 3, 15), h1 = rnd(r, 3, 15), w2 = rnd(r, 3, 15), d2 = rnd(r, 3, 15), h2 = rnd(r, 3, 15);
      final a = _sa(w1, d1, h1), b = _sa(w2, d2, h2);
      if (a == b) return g6VolumeLv2(r, i + 10);
      return advNum('가 상자는 가로 ${w1}cm, 세로 ${d1}cm, 높이 ${h1}cm이고, 나 상자는 가로 ${w2}cm, 세로 ${d2}cm, 높이 ${h2}cm인 직육면체이다. 두 상자의 겉넓이의 차는 몇 cm²인지 구하시오.', (a - b).abs(),
          '가 상자의 겉넓이는 (${w1 * d1} + ${w1 * h1} + ${d1 * h1}) × 2 = ${a}cm², 나 상자는 (${w2 * d2} + ${w2 * h2} + ${d2 * h2}) × 2 = ${b}cm²예요. 차는 ${(a - b).abs()}cm²예요.',
          ['${a > b ? '($w1 × $d1 + $w1 × $h1 + $d1 × $h1) × 2 − ($w2 × $d2 + $w2 × $h2 + $d2 × $h2) × 2' : '($w2 × $d2 + $w2 × $h2 + $d2 × $h2) × 2 − ($w1 × $d1 + $w1 × $h1 + $d1 × $h1) × 2'} = ${(a - b).abs()}']);
    case 3:
      final w = rnd(r, 2, 8) * 50, d = rnd(r, 2, 8) * 50, h = rnd(r, 1, 6) * 50;
      final v = w * d * h; // cm³ → m³: ÷ 1000000
      final (val, pl) = _qq(v, 1000000);
      return pl == 0
          ? advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체 모양 창고의 부피는 몇 m³인지 구하시오.', val,
              '단위를 m로 바꾸면 ${dq(w, 2)}m, ${dq(d, 2)}m, ${dq(h, 2)}m예요. ${dq(w, 2)} × ${dq(d, 2)} × ${dq(h, 2)} = ${val}m³예요.', ['$w × $d × $h ÷ 1000000 = $val'])
          : advDec('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체 모양 창고의 부피는 몇 m³인지 구하시오.', val, pl,
              '단위를 m로 바꾸면 ${dq(w, 2)}m, ${dq(d, 2)}m, ${dq(h, 2)}m예요. ${dq(w, 2)} × ${dq(d, 2)} × ${dq(h, 2)} = ${dq(val, pl)}m³예요.', ['$w × $d × $h ÷ 1000000 = ${dq(val, pl)}']);
    case 4:
      final k = pick(r, const [2, 3, 4, 5]), w = rnd(r, 2 * k + 1, 8 * k), d = rnd(r, 2 * k + 1, 6 * k), h = rnd(r, k + 1, 5 * k);
      if (w % k == 0 && d % k == 0 && h % k == 0) return g6VolumeLv2(r, i + 10);
      final n = (w ~/ k) * (d ~/ k) * (h ~/ k);
      return advNum('안치수가 가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 상자에 한 모서리가 ${k}cm인 정육면체 모양 쌓기나무를 최대한 많이 넣으려고 한다. 쌓기나무를 몇 개까지 넣을 수 있는지 구하시오.', n,
          '가로로 $w ÷ $k의 몫 ${w ~/ k}개, 세로로 ${d ~/ k}개, 높이로 ${h ~/ k}개 들어가요. ${w ~/ k} × ${d ~/ k} × ${h ~/ k} = $n개예요.',
          ['rdown($w, $k) ÷ $k × (rdown($d, $k) ÷ $k) × (rdown($h, $k) ÷ $k) = $n']);
    case 5:
      final w = rnd(r, 2, 8) * 10, d = rnd(r, 2, 6) * 10, h = rnd(r, 2, 20);
      final v = w * d * h;
      if (v % 1000 != 0) return g6VolumeLv2(r, i + 10);
      return advNum('밑면의 가로가 ${w}cm, 세로가 ${d}cm인 직육면체 모양 빈 수조에 물 ${v ~/ 1000} L를 부었다. 물의 높이는 몇 cm가 되는지 구하시오.', h,
          '1 L = 1000cm³이니 물은 ${v}cm³예요. 높이는 $v ÷ ($w × $d) = ${h}cm예요.', ['${v ~/ 1000} × 1000 ÷ ($w × $d) = $h'],
          figure: _box(w, d, '?'));
    case 6:
      final a = rnd(r, 2, 9);
      return advNum('한 모서리가 ${a}cm인 정육면체의 모든 모서리를 2배로 늘인 정육면체를 만들었다. 두 정육면체의 부피의 차는 몇 cm³인지 구하시오.', 7 * a * a * a,
          '처음 부피는 ${a * a * a}cm³, 늘인 정육면체는 ${2 * a} × ${2 * a} × ${2 * a} = ${8 * a * a * a}cm³로 8배예요. 차는 ${7 * a * a * a}cm³예요.',
          ['${2 * a} × ${2 * a} × ${2 * a} − $a × $a × $a = ${7 * a * a * a}']);
    case 7:
      final w = rnd(r, 3, 15), d = rnd(r, 3, 15), h = rnd(r, 2, 15);
      final s = _sa(w, d, h);
      return advNum('겉넓이가 ${s}cm²인 직육면체의 가로가 ${w}cm, 세로가 ${d}cm이다. 이 직육면체의 높이는 몇 cm인지 구하시오.', h,
          '겉넓이의 반 ${s ~/ 2}cm²는 ${w * d} + (옆면 두 개)예요. ${s ~/ 2} − ${w * d} = ${(w + d) * h}이고 이것은 ($w + $d) × (높이)이니 높이는 ${(w + d) * h} ÷ ${w + d} = ${h}cm예요.',
          ['($s ÷ 2 − $w × $d) ÷ ($w + $d) = $h'],
          figure: _box(w, d, '?'));
    case 8:
      final s = pick(r, const [4, 6, 8, 10, 12, 18, 20]);
      final (w, d, h) = pick(r, [(s * 2, s, s ~/ 2), (s * 4, s ~/ 2, s ~/ 2), (s * 2, s * 2, s ~/ 4)]);
      if (w * d * h != s * s * s || h < 2 || d < 2) return g6VolumeLv2(r, i + 10);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체와 부피가 같은 정육면체를 만들었다. 이 정육면체의 한 모서리는 몇 cm인지 구하시오.', s,
          '직육면체의 부피는 $w × $d × $h = ${w * d * h}cm³예요. 같은 수를 세 번 곱해 ${iGa(w * d * h)} 되는 수는 ${yeyo('$s')}. 한 모서리는 ${s}cm예요.',
          ['$w × $d × $h = $s × $s × $s']);
    default:
      final w = rnd(r, 3, 12), d = rnd(r, 3, 12), h = rnd(r, 2, 10), k = rnd(r, 3, 8);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체 모양 상자 $k개의 겉면에 빈틈없이 색종이를 붙이려고 한다. 필요한 색종이의 넓이는 모두 몇 cm²인지 구하시오.', _sa(w, d, h) * k,
          '상자 한 개의 겉넓이는 (${w * d} + ${w * h} + ${d * h}) × 2 = ${_sa(w, d, h)}cm²예요. $k개는 ${_sa(w, d, h) * k}cm²예요.',
          ['($w × $d + $w × $h + $d × $h) × 2 × $k = ${_sa(w, d, h) * k}']);
  }
}

/// num/den을 유한소수로: (값, 소수 자리 수).
(int, int) _qq(int num, int den) {
  var n = num;
  for (var p = 0; p <= 6; p++) {
    if (n % den == 0) return (n ~/ den, p);
    n *= 10;
  }
  return (0, -1);
}

ElemAdvancedItem g6VolumeLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w = rnd(r, 3, 12), d = rnd(r, 3, 12), h = rnd(r, 3, 15);
      return advNum('직육면체의 전개도에서 옆면 4개를 이어 붙인 직사각형의 가로는 ${2 * (w + d)}cm, 세로는 ${h}cm이다. 밑면의 가로가 ${w}cm일 때, 이 직육면체의 부피는 몇 cm³인지 구하시오.', w * d * h,
          '옆면을 이은 직사각형의 가로는 밑면의 둘레예요. 밑면의 세로는 ${2 * (w + d)} ÷ 2 − $w = ${d}cm이고, 높이는 ${h}cm예요. 부피는 $w × $d × $h = ${w * d * h}cm³예요.',
          ['$w × (${2 * (w + d)} ÷ 2 − $w) × $h = ${w * d * h}'],
          figure: ElemPolyFigure([
            (0, 1), (0, 0), (1, 0), (1, 1), (0, 1),
            (w / (2 * (w + d)), 1), (w / (2 * (w + d)), 0), (0.5, 0), (0.5, 1), ((2 * w + d) / (2 * (w + d)), 1), ((2 * w + d) / (2 * (w + d)), 0),
          ], sideLabels: ['${h}cm', '${2 * (w + d)}cm', '', '', '${w}cm'], closed: false, fill: false, caption: '옆면 4개를 이어 붙인 직사각형이에요.'));
    case 1:
      final w = rnd(r, 10, 30), d = rnd(r, 10, 25), a = rnd(r, 5, 15), up = rnd(r, 1, 4) * 2, n = 2;
      return advNum('밑면의 가로가 ${w}cm, 세로가 ${d}cm인 직육면체 모양 수조에 물이 ${a}cm 높이까지 들어 있다. 크기가 같은 돌 $n개를 완전히 잠기게 넣었더니 물의 높이가 ${a + up}cm가 되었다. 돌 한 개의 부피는 몇 cm³인지 구하시오.', w * d * up ~/ n,
          '늘어난 물의 부피가 돌 $n개의 부피예요. $w × $d × (${a + up} − $a) = ${w * d * up}cm³이니 한 개는 ${w * d * up} ÷ $n = ${w * d * up ~/ n}cm³예요.',
          ['$w × $d × (${a + up} − $a) ÷ $n = ${w * d * up ~/ n}'],
          figure: _box(w, d, '?'));
    case 2:
      final w1 = rnd(r, 10, 30), d1 = rnd(r, 10, 30), w2 = rnd(r, 10, 30), d2 = rnd(r, 10, 30), h2 = rnd(r, 3, 20);
      final v = w2 * d2 * h2;
      if (v % (w1 * d1) != 0 || w1 * d1 == w2 * d2) return g6VolumeLv3(r, i + 10);
      final h1 = v ~/ (w1 * d1);
      return advNum('밑면의 가로가 ${w1}cm, 세로가 ${d1}cm인 가 수조에 물이 ${h1}cm 높이로 들어 있다. 이 물을 밑면의 가로가 ${w2}cm, 세로가 ${d2}cm인 빈 나 수조에 모두 옮겨 부으면 물의 높이는 몇 cm가 되는지 구하시오.', h2,
          '물의 부피는 $w1 × $d1 × $h1 = ${v}cm³로 그대로예요. 나 수조에서 높이는 $v ÷ ($w2 × $d2) = ${h2}cm예요.', ['$w1 × $d1 × $h1 ÷ ($w2 × $d2) = $h2']);
    case 3:
      final s = rnd(r, 2, 15);
      return advNum('모든 모서리의 길이의 합이 ${12 * s}cm인 정육면체의 부피는 몇 cm³인지 구하시오.', s * s * s,
          '정육면체의 모서리는 12개이고 길이가 모두 같아요. 한 모서리는 ${12 * s} ÷ 12 = ${s}cm이니 부피는 ${s * s * s}cm³예요.', ['${12 * s} ÷ 12 = $s', '$s × $s × $s = ${s * s * s}']);
    case 4:
      final x = rnd(r, 2, 10);
      return advNum('모든 모서리의 길이의 합이 ${16 * x}cm인 직육면체가 있다. 가로는 세로의 2배이고 높이는 세로와 같을 때, 이 직육면체의 부피는 몇 cm³인지 구하시오.', 2 * x * x * x,
          '가로, 세로, 높이가 4개씩 있으니 가로 + 세로 + 높이 = ${16 * x} ÷ 4 = ${4 * x}cm예요. 세로를 1로 보면 가로 2, 높이 1, 합이 4이니 세로는 ${x}cm예요. 부피는 ${2 * x} × $x × $x = ${2 * x * x * x}cm³예요.',
          ['${16 * x} ÷ 4 ÷ 4 = $x', '$x × 2 × $x × $x = ${2 * x * x * x}']);
    case 5:
      final w = rnd(r, 2, 6), d = rnd(r, 2, 6), h = rnd(r, 2, 6);
      final m = max(w, max(d, h));
      if (w == d && d == h) return g6VolumeLv3(r, i + 10);
      return advNum('한 모서리가 1cm인 쌓기나무로 가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체를 만들었다. 쌓기나무를 더 쌓아서 가장 작은 정육면체를 만들려면 쌓기나무가 적어도 몇 개 더 필요한지 구하시오.', m * m * m - w * d * h,
          '가장 긴 모서리 ${m}cm에 맞춘 한 모서리 ${m}cm인 정육면체가 가장 작아요. ${m * m * m} − ${w * d * h} = ${m * m * m - w * d * h}개가 더 필요해요.',
          ['$m × $m × $m − $w × $d × $h = ${m * m * m - w * d * h}']);
    case 6:
      final k = pick(r, const [2, 3, 4, 5]), w = rnd(r, 2 * k + 1, 6 * k), d = rnd(r, 2 * k + 1, 6 * k), h = rnd(r, k + 1, 4 * k);
      final n = (w ~/ k) * (d ~/ k) * (h ~/ k);
      final left = w * d * h - n * k * k * k;
      if (left == 0) return g6VolumeLv3(r, i + 10);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체 모양 나무토막을 잘라 한 모서리가 ${k}cm인 정육면체를 최대한 많이 만들었다. 정육면체를 만들고 남은 나무토막의 부피는 몇 cm³인지 구하시오.', left,
          '정육면체는 ${w ~/ k} × ${d ~/ k} × ${h ~/ k} = $n개 만들 수 있어요. 남은 부피는 ${w * d * h} − ${n * k * k * k} = ${left}cm³예요.',
          ['$w × $d × $h − rdown($w, $k) × rdown($d, $k) × rdown($h, $k) = $left']);
    case 7:
      final w = rnd(r, 4, 15), d = rnd(r, 4, 15), h = rnd(r, 4, 15);
      final face = pick(r, const [0, 1, 2]);
      final (nm, area) = switch (face) { 0 => ('밑면', w * d), 1 => ('앞면', w * h), _ => ('옆면', d * h) };
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체를 ${waGwa(nm)} 평행하게 한 번 잘라 작은 직육면체 2개로 나누었다. 두 직육면체의 겉넓이의 합은 처음 직육면체의 겉넓이보다 몇 cm² 늘어나는지 구하시오.', 2 * area,
          '자른 자리에 ${waGwa(nm)} 같은 크기의 면이 2개 새로 생겨요. $area × 2 = ${2 * area}cm²가 늘어나요.', ['$area × 2 = ${2 * area}']);
    case 8:
      final a = rnd(r, 3, 12), b = rnd(r, 3, 12), hh = rnd(r, 2, 15), w = rnd(r, 3, 15), d = rnd(r, 3, 15);
      final v = a * b * hh;
      if (v % (w * d) != 0 || w * d == a * b) return g6VolumeLv3(r, i + 10);
      final h = v ~/ (w * d);
      return advNum('가로 ${a}cm, 세로 ${b}cm, 높이 ${hh}cm인 직육면체와 부피가 같고 밑면의 가로가 ${w}cm, 세로가 ${d}cm인 직육면체의 높이는 몇 cm인지 구하시오.', h,
          '부피는 $a × $b × $hh = ${v}cm³예요. 높이는 $v ÷ ($w × $d) = ${h}cm예요.', ['$a × $b × $hh ÷ ($w × $d) = $h'],
          figure: _box(w, d, '?'));
    default:
      final s = rnd(r, 2, 9), k = rnd(r, 3, 8);
      return advNum('한 모서리가 ${s}cm인 정육면체 $k개를 한 줄로 빈틈없이 붙여 직육면체를 만들었다. 만든 직육면체의 겉넓이는 몇 cm²인지 구하시오.', (4 * k + 2) * s * s,
          '만든 직육면체는 가로 ${s * k}cm, 세로 ${s}cm, 높이 ${s}cm예요. (${s * k * s} + ${s * k * s} + ${s * s}) × 2 = ${(4 * k + 2) * s * s}cm²예요.',
          ['(${s * k} × $s + ${s * k} × $s + $s × $s) × 2 = ${(4 * k + 2) * s * s}']);
  }
}

ElemAdvancedItem g6VolumeLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w = rnd(r, 8, 20), d = rnd(r, 6, 15), h = rnd(r, 5, 15), a = rnd(r, 2, 4), b = rnd(r, 2, 4), c = rnd(r, 2, 4);
      final s = _sa(w, d, h);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 한 꼭짓점 부분에서 가로 ${a}cm, 세로 ${b}cm, 높이 ${c}cm인 작은 직육면체를 잘라 냈다. 남은 입체도형의 겉넓이는 몇 cm²인지 구하시오.', s,
          '잘라 낸 자리에 생긴 세 면은 없어진 세 면과 크기가 같아요. 그래서 겉넓이는 처음 직육면체와 같은 (${w * d} + ${w * h} + ${d * h}) × 2 = ${s}cm²예요.',
          ['($w × $d + $w × $h + $d × $h) × 2 = $s', '$w × $d × $h − $a × $b × $c > 0']);
    case 1:
      final s = rnd(r, 5, 12), a = rnd(r, 1, (s - 1) ~/ 2);
      final vol = r.nextBool();
      if (vol) {
        return advNum('한 모서리가 ${s}cm인 정육면체의 앞면 한가운데에서 뒷면까지 한 변이 ${a}cm인 정사각형 모양 구멍을 곧게 뚫었다. 남은 입체도형의 부피는 몇 cm³인지 구하시오.', s * s * s - a * a * s,
            '뚫린 부분은 가로 ${a}cm, 세로 ${a}cm, 길이 ${s}cm인 직육면체예요. ${s * s * s} − $a × $a × $s = ${s * s * s - a * a * s}cm³예요.',
            ['$s × $s × $s − $a × $a × $s = ${s * s * s - a * a * s}'],
            figure: ElemCuboidFigure(cube: true, w: '${s}cm', d: '${s}cm', h: '${s}cm', caption: '앞면 한가운데에서 뒷면까지 한 변이 ${a}cm인 정사각형 구멍을 뚫어요.'));
      }
      final sa = 6 * s * s - 2 * a * a + 4 * a * s;
      return advNum('한 모서리가 ${s}cm인 정육면체의 앞면 한가운데에서 뒷면까지 한 변이 ${a}cm인 정사각형 모양 구멍을 곧게 뚫었다. 구멍 안쪽 면까지 포함하여 남은 입체도형의 겉넓이는 몇 cm²인지 구하시오.', sa,
          '처음 겉넓이 ${6 * s * s}cm²에서 앞면과 뒷면의 구멍 $a × $a × 2 = ${2 * a * a}cm²가 빠지고, 구멍 안쪽 네 면 $a × $s × 4 = ${4 * a * s}cm²가 더해져요. ${6 * s * s} − ${2 * a * a} + ${4 * a * s} = ${sa}cm²예요.',
          ['$s × $s × 6 − $a × $a × 2 + $a × $s × 4 = $sa'],
          figure: ElemCuboidFigure(cube: true, w: '${s}cm', d: '${s}cm', h: '${s}cm', caption: '앞면 한가운데에서 뒷면까지 한 변이 ${a}cm인 정사각형 구멍을 뚫어요.'));
    case 2:
      final bs = rnd(r, 5, 12), ss = rnd(r, 2, bs - 2);
      return advNum('한 모서리가 ${bs}cm인 정육면체의 윗면 한가운데에 한 모서리가 ${ss}cm인 정육면체를 붙였다. 붙여 만든 입체도형의 겉넓이는 몇 cm²인지 구하시오.', 6 * bs * bs + 4 * ss * ss,
          '작은 정육면체의 아랫면이 가려진 만큼 큰 정육면체의 윗면도 가려지지만, 위에서 보면 큰 정육면체의 윗면 전체가 그대로 보여요. 그래서 큰 정육면체 겉넓이 ${6 * bs * bs}cm²에 작은 정육면체의 옆면 4개 ${4 * ss * ss}cm²만 더해 ${6 * bs * bs + 4 * ss * ss}cm²예요.',
          ['$bs × $bs × 6 + $ss × $ss × 4 = ${6 * bs * bs + 4 * ss * ss}'],
          figure: ElemRowFigure([
            ElemCuboidFigure(cube: true, w: '${bs}cm', d: '${bs}cm', h: '${bs}cm'),
            ElemCuboidFigure(cube: true, w: '${ss}cm', d: '${ss}cm', h: '${ss}cm'),
          ], joiner: '+', caption: '작은 정육면체를 큰 정육면체의 윗면 한가운데에 붙여요.'));
    case 3:
      final w = rnd(r, 10, 30), d = rnd(r, 10, 25), hH = rnd(r, 15, 30), h = hH - rnd(r, 2, 5), extra = rnd(r, 1, 20) * 10;
      final room = w * d * (hH - h), stone = room + extra;
      return advNum('밑면의 가로가 ${w}cm, 세로가 ${d}cm, 높이가 ${hH}cm인 직육면체 모양 수조에 물이 ${h}cm 높이까지 들어 있다. 이 수조에 부피가 ${stone}cm³인 돌을 완전히 잠기게 넣었다. 수조 밖으로 넘친 물은 몇 cm³인지 구하시오.', extra,
          '물이 더 들어갈 수 있는 공간은 $w × $d × ($hH − $h) = ${room}cm³예요. 돌의 부피가 이보다 크니 넘친 물은 $stone − $room = ${extra}cm³예요.',
          ['$stone − $w × $d × ($hH − $h) = $extra']);
    case 4:
      for (var t = 0; t < 100; t++) {
        final w = rnd(r, 10, 30), d = rnd(r, 10, 30), a = rnd(r, 3, 8), b = rnd(r, 3, 8), h = rnd(r, 4, 12);
        final base = w * d - a * b;
        if (base <= 0 || (w * d * h) % base != 0) continue;
        final nh = w * d * h ~/ base;
        return advNum('밑면의 가로가 ${w}cm, 세로가 ${d}cm인 직육면체 모양 수조에 물이 ${h}cm 높이까지 들어 있다. 밑면의 가로가 ${a}cm, 세로가 ${b}cm이고 높이가 ${nh + 10}cm인 직육면체 막대를 수조 바닥에 똑바로 세웠다. 물의 높이는 몇 cm가 되는지 구하시오.', nh,
            '물의 부피 $w × $d × $h = ${w * d * h}cm³는 그대로이고, 물이 차지할 수 있는 바닥의 넓이는 ${w * d} − ${a * b} = ${base}cm²로 줄어요. 물의 높이는 ${w * d * h} ÷ $base = ${nh}cm예요.',
            ['$w × $d × $h ÷ ($w × $d − $a × $b) = $nh']);
      }
      return g6VolumeLv4(r, i + 1);
    case 5:
      final n = rnd(r, 3, 6), d = rnd(r, 2, 6), surf = r.nextBool();
      final v = d * n * (n + 1) ~/ 2, s = n * (n + 1) + 4 * n * d;
      return surf
          ? advNum('한 모서리가 1cm인 쌓기나무로 높이가 1cm, 2cm, …, ${n}cm인 기둥을 차례로 붙여 계단 모양을 만들고, 이 계단을 앞뒤로 $d줄 놓아 하나의 입체도형을 만들었다. 이 입체도형의 겉넓이는 몇 cm²인지 구하시오.', s,
              '앞과 뒤에서 본 모양은 각각 1 + 2 + … + $n = ${n * (n + 1) ~/ 2}cm²예요. 위와 아래에서 보면 각각 $n × $d = ${n * d}cm², 왼쪽과 오른쪽에서 보면 각각 $n × $d = ${n * d}cm²예요. 모두 더하면 ${n * (n + 1)} + ${4 * n * d} = ${s}cm²예요.',
              ['$n × ($n + 1) + $n × $d × 4 = $s'],
              figure: _stairs(n, d))
          : advNum('한 모서리가 1cm인 쌓기나무로 높이가 1cm, 2cm, …, ${n}cm인 기둥을 차례로 붙여 계단 모양을 만들고, 이 계단을 앞뒤로 $d줄 놓아 하나의 입체도형을 만들었다. 이 입체도형의 부피는 몇 cm³인지 구하시오.', v,
              '한 줄에 쌓기나무가 1 + 2 + … + $n = ${n * (n + 1) ~/ 2}개이고 $d줄이니 $v개, 부피는 ${v}cm³예요.', ['$n × ($n + 1) ÷ 2 × $d = $v'],
              figure: _stairs(n, d));
    case 6:
      final vv = pick(r, const [12, 18, 24, 30, 36, 48, 60, 64]);
      final triples = <(int, int, int)>[];
      for (var a = 1; a <= vv; a++) {
        for (var b = a; a * b <= vv; b++) {
          if (vv % (a * b) == 0 && vv ~/ (a * b) >= b) triples.add((a, b, vv ~/ (a * b)));
        }
      }
      final best = triples.reduce((x, y) => _sa(x.$1, x.$2, x.$3) <= _sa(y.$1, y.$2, y.$3) ? x : y);
      final ans = _sa(best.$1, best.$2, best.$3);
      return advNum('한 모서리가 1cm인 쌓기나무 $vv개를 모두 사용하여 빈틈없이 직육면체 모양을 하나 만들려고 한다. 만들 수 있는 직육면체 중 겉넓이가 가장 작은 것의 겉넓이는 몇 cm²인지 구하시오.', ans,
          '세 모서리의 곱이 $vv인 경우를 모두 따져 봐요. 세 모서리의 길이가 서로 비슷할수록 겉넓이가 작아져요. ${best.$1}cm, ${best.$2}cm, ${best.$3}cm일 때 ${ans}cm²로 가장 작아요.',
          ['(${best.$1} × ${best.$2} + ${best.$1} × ${best.$3} + ${best.$2} × ${best.$3}) × 2 = $ans'],
          bound: [for (final t in triples) '(${t.$1} × ${t.$2} + ${t.$1} × ${t.$3} + ${t.$2} × ${t.$3}) × 2'], boundMax: false);
    case 7:
      final w = rnd(r, 3, 15), d = rnd(r, 3, 15), h = rnd(r, 2, 15);
      final v = w * d * h, s = _sa(w, d, h);
      return advNum('부피가 ${v}cm³이고 밑면의 가로가 ${w}cm, 세로가 ${d}cm인 직육면체의 겉넓이는 몇 cm²인지 구하시오.', s,
          '높이는 $v ÷ ${w * d} = ${h}cm예요. 겉넓이는 (${w * d} + ${w * h} + ${d * h}) × 2 = ${s}cm²예요.',
          ['($w × $d + $w × ($v ÷ ($w × $d)) + $d × ($v ÷ ($w × $d))) × 2 = $s']);
    case 8:
      for (var t = 0; t < 100; t++) {
        final w = rnd(r, 3, 10) * 10, d = rnd(r, 3, 8) * 10, h1 = rnd(r, 20, 50), h2 = rnd(r, 5, h1 - 5), x = pick(r, const [2, 3, 4, 5, 6]);
        final v = (h1 - h2) * w * d;
        if (v % (1000 * x) != 0) continue;
        final m = v ~/ (1000 * x);
        return advNum('밑면의 가로가 ${w}cm, 세로가 ${d}cm인 직육면체 모양 수조에 물이 ${h1}cm 높이까지 들어 있다. 1분에 $x L씩 물을 빼면 물의 높이가 ${h2}cm가 되는 것은 몇 분 후인지 구하시오.', m,
            '빼야 하는 물은 $w × $d × ($h1 − $h2) = ${v}cm³ = ${v ~/ 1000} L예요. 1분에 $x L씩이니 ${v ~/ 1000} ÷ $x = $m분 후예요.',
            ['$w × $d × ($h1 − $h2) ÷ 1000 ÷ $x = $m'],
            figure: _box(w, d, '?'));
      }
      return g6VolumeLv4(r, i + 1);
    default:
      final k = rnd(r, 2, 4), u = rnd(r, 1, 4);
      final s = k * u;
      final inc = 6 * s * s * (k - 1);
      return advNum('한 모서리가 ${s}cm인 정육면체를 잘라 한 모서리가 ${u}cm인 작은 정육면체 ${k * k * k}개로 나누었다. 작은 정육면체들의 겉넓이의 합은 처음 정육면체의 겉넓이보다 몇 cm² 더 큰지 구하시오.', inc,
          '작은 정육면체 한 개의 겉넓이는 ${6 * u * u}cm²이고 ${k * k * k}개이니 ${6 * u * u * k * k * k}cm²예요. 처음 겉넓이는 ${6 * s * s}cm²이니 차는 ${inc}cm²예요.',
          ['$u × $u × 6 × ${k * k * k} − $s × $s × 6 = $inc']);
  }
}

final ElemAdvancedLadder g6VolumeLadder = ElemAdvancedLadder(
  unitId: 'g6-volume',
  treeId: '초6-부피-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '부피 · 겉넓이 기본 역산',
      summary: '부피와 겉넓이로 높이를 거꾸로 구하고, m³와 L로 단위를 바꾸고, 상자에 들어가는 쌓기나무와 수조의 물 높이를 구해요.',
      typeTitles: const ['부피 · 겉넓이로 높이 찾기', '단위 바꾸기 · 물 높이', '쌓기나무 · 여러 상자'],
      seconds: 50,
      gen: g6VolumeLv2,
      guideSource: g6VolumeGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '전개도 · 물 높이 변화',
      summary: '전개도와 모서리 합으로 부피를 구하고, 돌을 넣거나 물을 옮긴 뒤의 높이, 자르고 남은 부피, 자른 뒤 늘어난 겉넓이를 따져요.',
      typeTitles: const ['전개도 · 모서리 합으로 부피', '돌 넣기 · 물 옮기기', '자르기 · 붙이기'],
      seconds: 80,
      gen: g6VolumeLv3,
      guideSource: g6VolumeGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '파낸 · 붙인 입체와 물속 물체',
      summary: '파내거나 구멍을 뚫거나 붙인 입체의 부피와 겉넓이, 넘치는 물과 막대를 세운 물 높이, 계단 입체와 겉넓이 최소를 해결해요.',
      typeTitles: const ['파낸 · 뚫은 · 붙인 입체', '넘치는 물 · 막대 세우기', '계단 입체 · 겉넓이 최소'],
      seconds: 100,
      gen: g6VolumeLv4,
      guideSource: g6VolumeGuideLv4,
    ),
  ],
);
