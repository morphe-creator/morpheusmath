/// 초6 「각기둥과 각뿔」(대단원 `g6-prism`, 저장 기준 `초6-각기둥-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// ■각기둥: 면 ■ + 2, 모서리 3 × ■, 꼭짓점 2 × ■ / ■각뿔: 면 ■ + 1, 모서리 2 × ■, 꼭짓점 ■ + 1. 답은 자연수이고 검증식을 함께 낸다.
/// 그림은 밑면이 주어진 입체만 보여 주고, 답이 되는 도형 이름 · 길이는 그리지 않는다.
/// - Lv 2 응용: 구성 요소 수로 다른 요소 구하기, 두 입체의 수 합, 모든 모서리 길이의 합, 옆면 넓이의 합
/// - Lv 3 심화: 면 + 모서리 + 꼭짓점 합으로 입체 찾기, 차 조건, 전개도 둘레, 모서리 합으로 높이 역산
/// - Lv 4 최상위: 꼭짓점을 잘라 낸 입체, 각뿔대 · 붙인 입체, 연립 조건, 전개도 둘레와 모서리 합 동시 조건, 막대와 구슬 재료
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_prism_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

String _pr(int n) => n <= 10 ? '${kPolyNames6[n - 3]}기둥' : '$n각기둥';
String _py(int n) => n <= 10 ? '${kPolyNames6[n - 3]}뿔' : '$n각뿔';
/// 각뿔의 별 모양 전개도: 밑면(정[n]각형)의 변마다 옆면 삼각형을 붙인 바깥선과 밑면의 변.
ElemPolyFigure _starNet(int n) {
  (double, double) at(double ang, double rad) => (0.5 + rad * cos(ang), 0.5 + rad * sin(ang));
  final base = [for (var k = 0; k < n; k++) at(-pi / 2 + 2 * pi * k / n, 0.26)];
  final apex = [for (var k = 0; k < n; k++) at(-pi / 2 + 2 * pi * (k + 0.5) / n, 0.5)];
  return ElemPolyFigure([
    for (var k = 0; k < n; k++) ...[base[k], apex[k]],
    base[0],
    for (var k = 1; k < n; k++) base[k],
    base[0],
  ], closed: false, fill: false);
}

String _pg(int n) => n <= 10 ? '정${kPolyNames6[n - 3]}형' : '정$n각형';

ElemAdvancedItem g6PrismLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final n = rnd(r, 3, 12);
      return advNum('면이 ${n + 2}개인 각기둥이 있다. 이 각기둥의 모서리는 몇 개인지 구하시오.', 3 * n,
          '각기둥의 면은 (밑면의 변의 수) + 2개이니 밑면은 $n각형이에요. 모서리는 $n × 3 = ${3 * n}개예요.', ['${n + 2} − 2 = $n', '$n × 3 = ${3 * n}']);
    case 1:
      final n = rnd(r, 3, 12);
      return advNum('모서리가 ${2 * n}개인 각뿔이 있다. 이 각뿔의 꼭짓점은 몇 개인지 구하시오.', n + 1,
          '각뿔의 모서리는 (밑면의 변의 수) × 2개이니 밑면은 $n각형이에요. 꼭짓점은 $n + 1 = ${n + 1}개예요.', ['${2 * n} ÷ 2 + 1 = ${n + 1}']);
    case 2:
      final n = rnd(r, 3, 10), m = rnd(r, 3, 10);
      return advNum('${_pr(n)}의 면의 수와 ${_py(m)}의 면의 수를 더하면 몇 개인지 구하시오.', n + 2 + m + 1,
          '${_pr(n)}의 면은 ${n + 2}개, ${_py(m)}의 면은 ${m + 1}개예요. 합은 ${n + m + 3}개예요.', ['($n + 2) + ($m + 1) = ${n + m + 3}']);
    case 3:
      final n = rnd(r, 3, 12);
      return advNum('꼭짓점이 ${2 * n}개인 각기둥의 면, 모서리, 꼭짓점의 수를 모두 더하면 몇 개인지 구하시오.', 6 * n + 2,
          '꼭짓점이 ${2 * n}개이면 밑면은 $n각형이에요. 면 ${n + 2}개, 모서리 ${3 * n}개, 꼭짓점 ${2 * n}개를 더하면 ${6 * n + 2}개예요.',
          ['($n + 2) + $n × 3 + $n × 2 = ${6 * n + 2}']);
    case 4:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 12), h = rnd(r, 3, 20);
      return advNum('밑면이 한 변의 길이가 ${s}cm인 ${_pg(n)}이고, 높이가 ${h}cm인 각기둥이 있다. 이 각기둥의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', 2 * n * s + n * h,
          '밑면의 모서리는 두 밑면에 $n개씩 ${2 * n}개, 옆 모서리는 $n개예요. $s × ${2 * n} + $h × $n = ${2 * n * s + n * h}cm예요.',
          ['$s × ${2 * n} + $h × $n = ${2 * n * s + n * h}'],
          figure: ElemSolidFigure('prism', sides: n));
    case 5:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 10), l = rnd(r, s + 1, 20);
      return advNum('밑면이 한 변의 길이가 ${s}cm인 ${_pg(n)}이고, 옆 모서리의 길이가 모두 ${l}cm인 각뿔이 있다. 이 각뿔의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', n * s + n * l,
          '밑면의 모서리 $n개와 옆 모서리 $n개가 있어요. $s × $n + $l × $n = ${n * s + n * l}cm예요.', ['$s × $n + $l × $n = ${n * s + n * l}'],
          figure: ElemSolidFigure('pyramid', sides: n));
    case 6:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 9), h = rnd(r, 3, 15);
      return advNum('옆면이 모두 가로 ${s}cm, 세로 ${h}cm인 직사각형인 ${_pr(n)}이 있다. 이 각기둥의 옆면의 넓이의 합은 몇 cm²인지 구하시오.', n * s * h,
          '${_pr(n)}의 옆면은 $n개예요. 한 옆면의 넓이는 $s × $h = ${s * h}cm²이니 ${s * h} × $n = ${n * s * h}cm²예요.', ['$s × $h × $n = ${n * s * h}']);
    case 7:
      final n = rnd(r, 3, 9), m = rnd(r, 3, 9), a = rnd(r, 2, 4), b = rnd(r, 2, 4);
      return advNum('${_pr(n)} $a개와 ${_py(m)} $b개의 모서리는 모두 몇 개인지 구하시오.', 3 * n * a + 2 * m * b,
          '${_pr(n)} 한 개의 모서리는 ${3 * n}개, ${_py(m)} 한 개의 모서리는 ${2 * m}개예요. ${3 * n} × $a + ${2 * m} × $b = ${3 * n * a + 2 * m * b}개예요.',
          ['$n × 3 × $a + $m × 2 × $b = ${3 * n * a + 2 * m * b}']);
    case 8:
      final n = rnd(r, 3, 12);
      return advNum('꼭짓점이 ${n + 1}개인 각뿔의 모서리는 몇 개인지 구하시오.', 2 * n,
          '각뿔의 꼭짓점은 (밑면의 변의 수) + 1개이니 밑면은 $n각형이에요. 모서리는 $n × 2 = ${2 * n}개예요.', ['${n + 1} − 1 = $n', '$n × 2 = ${2 * n}']);
    default:
      final n = rnd(r, 4, 10);
      final kind = r.nextInt(3);
      final (cond, ans) = switch (kind) {
        0 => ('면이 ${n + 2}개인 각기둥', _pr(n)),
        1 => ('모서리가 ${2 * n}개인 각뿔', _py(n)),
        _ => ('꼭짓점이 ${2 * n}개인 각기둥', _pr(n)),
      };
      final isPrism = kind != 1;
      return advChoice(r, '$cond의 이름을 고르시오.', ans,
          [for (final m in [n - 1, n + 1, n + 2]) if (m >= 3 && m <= 12) isPrism ? _pr(m) : _py(m), isPrism ? _py(n) : _pr(n)],
          isPrism ? '각기둥은 면 ■ + 2, 꼭짓점 2 × ■이니 밑면은 $n각형, ${yeyo(ans)}.' : '각뿔의 모서리는 2 × ■이니 밑면은 $n각형, ${yeyo(ans)}.',
          [kind == 0 ? '${n + 2} − 2 = $n' : '${2 * n} ÷ 2 = $n']);
  }
}

ElemAdvancedItem g6PrismLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final n = rnd(r, 3, 15);
      return advNum('면, 모서리, 꼭짓점의 수의 합이 ${6 * n + 2}개인 각기둥이 있다. 이 각기둥의 모서리는 몇 개인지 구하시오.', 3 * n,
          '밑면이 ■각형이면 합은 (■ + 2) + 3 × ■ + 2 × ■ = 6 × ■ + 2예요. 6 × ■ = ${6 * n}, ■ = $n이니 모서리는 ${3 * n}개예요.',
          ['($n + 2) + $n × 3 + $n × 2 = ${6 * n + 2}', '$n × 3 = ${3 * n}']);
    case 1:
      final n = rnd(r, 3, 15);
      return advNum('면, 모서리, 꼭짓점의 수의 합이 ${4 * n + 2}개인 각뿔이 있다. 이 각뿔의 면은 몇 개인지 구하시오.', n + 1,
          '밑면이 ■각형이면 합은 (■ + 1) + 2 × ■ + (■ + 1) = 4 × ■ + 2예요. 4 × ■ = ${4 * n}, ■ = $n이니 면은 ${n + 1}개예요.',
          ['($n + 1) + $n × 2 + ($n + 1) = ${4 * n + 2}', '$n + 1 = ${n + 1}']);
    case 2:
      final n = rnd(r, 3, 15);
      return advNum('모서리의 수와 꼭짓점의 수의 차가 $n개인 각기둥이 있다. 이 각기둥의 면은 몇 개인지 구하시오.', n + 2,
          '밑면이 ■각형이면 모서리 3 × ■, 꼭짓점 2 × ■이라 차는 ■예요. 밑면은 $n각형이고 면은 ${n + 2}개예요.', ['$n × 3 − $n × 2 = $n', '$n + 2 = ${n + 2}']);
    case 3:
      final n = rnd(r, 3, 15);
      return advNum('밑면의 모양이 같은 각기둥과 각뿔이 있다. 두 입체도형의 모서리의 수의 합이 ${5 * n}개일 때, 두 입체도형의 꼭짓점의 수의 합은 몇 개인지 구하시오.', 3 * n + 1,
          '밑면이 ■각형이면 모서리의 합은 3 × ■ + 2 × ■ = 5 × ■예요. ■ = $n이니 꼭짓점의 합은 ${2 * n} + ${n + 1} = ${3 * n + 1}개예요.',
          ['$n × 3 + $n × 2 = ${5 * n}', '$n × 2 + ($n + 1) = ${3 * n + 1}']);
    case 4:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 9), h = rnd(r, 3, 15);
      final p = (4 * n - 4) * s + 2 * h;
      return advNum('밑면이 한 변의 길이가 ${s}cm인 ${_pg(n)}이고 높이가 ${h}cm인 각기둥의 전개도를 그렸다. 옆면 $n개를 한 줄로 이어 붙이고, 두 밑면을 그 위와 아래에 하나씩 붙인 전개도의 둘레는 몇 cm인지 구하시오.', p,
          '옆면을 이은 직사각형의 둘레는 ($s × $n + $h) × 2 = ${2 * (s * n + h)}cm예요. 밑면을 한 개 붙일 때마다 붙인 변 ${s}cm는 빠지고 나머지 변 ${n - 1}개가 더해져 ${(n - 2) * s}cm씩 늘어요. ${2 * (s * n + h)} + ${(n - 2) * s} × 2 = ${p}cm예요.',
          ['($s × $n + $h) × 2 + ($n − 2) × $s × 2 = $p'],
          figure: ElemNetFigure('prism', sides: n));
    case 5:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 9), h = rnd(r, 3, 20);
      final l = 2 * n * s + n * h;
      return advNum('밑면이 한 변의 길이가 ${s}cm인 ${_pg(n)}인 각기둥의 모든 모서리의 길이의 합이 ${l}cm이다. 이 각기둥의 높이는 몇 cm인지 구하시오.', h,
          '밑면의 모서리 ${2 * n}개의 길이의 합은 ${2 * n * s}cm예요. 옆 모서리 $n개의 합은 $l − ${2 * n * s} = ${n * h}cm이니 높이는 ${n * h} ÷ $n = ${h}cm예요.',
          ['($l − $s × ${2 * n}) ÷ $n = $h']);
    case 6:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 9), lt = rnd(r, s + 1, 20);
      final l = n * s + n * lt;
      return advNum('밑면이 한 변의 길이가 ${s}cm인 ${_pg(n)}이고 옆 모서리의 길이가 모두 같은 각뿔이 있다. 모든 모서리의 길이의 합이 ${l}cm일 때, 옆 모서리 한 개의 길이는 몇 cm인지 구하시오.', lt,
          '밑면의 모서리 $n개의 합은 ${n * s}cm예요. 옆 모서리 $n개의 합은 $l − ${n * s} = ${n * lt}cm이니 한 개는 ${lt}cm예요.', ['($l − $s × $n) ÷ $n = $lt']);
    case 7:
      final n = rnd(r, 4, 15);
      return advNum('면의 수가 ${n + 2}개로 같은 각기둥과 각뿔이 있다. 두 입체도형의 모서리의 수의 차는 몇 개인지 구하시오.', 3 * n - 2 * (n + 1),
          '면이 ${n + 2}개인 각기둥은 ${_pr(n)}, 각뿔은 ${yeyo(_py(n + 1))}. 모서리는 ${3 * n}개와 ${2 * (n + 1)}개이니 차는 ${n - 2}개예요.',
          ['$n × 3 − ($n + 1) × 2 = ${n - 2}']);
    case 8:
      final n = rnd(r, 3, 10);
      final m = 2 * n - 1;
      return advNum('꼭짓점의 수가 같은 ${waGwa(_pr(n))} 각뿔이 있다. 두 입체도형의 모서리의 수의 합은 몇 개인지 구하시오.', 3 * n + 2 * m,
          '${_pr(n)}의 꼭짓점은 ${2 * n}개예요. 꼭짓점이 ${2 * n}개인 각뿔은 밑면이 ${2 * n} − 1 = $m각형이에요. 모서리의 합은 ${3 * n} + ${2 * m} = ${3 * n + 2 * m}개예요.',
          ['$n × 2 − 1 = $m', '$n × 3 + $m × 2 = ${3 * n + 2 * m}']);
    default:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 9), h = rnd(r, 3, 15);
      return advNum('밑면이 한 변의 길이가 ${s}cm인 ${_pg(n)}인 각기둥의 옆면의 넓이의 합이 ${n * s * h}cm²이다. 이 각기둥의 높이는 몇 cm인지 구하시오.', h,
          '옆면은 가로 ${s}cm인 직사각형 $n개예요. 한 옆면은 ${n * s * h} ÷ $n = ${s * h}cm²이니 높이는 ${s * h} ÷ $s = ${h}cm예요.', ['${n * s * h} ÷ $n ÷ $s = $h']);
  }
}

ElemAdvancedItem g6PrismLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final n = rnd(r, 3, 8), k = rnd(r, 1, 2 * n);
      final f = n + 2 + k, e = 3 * n + 3 * k, v = 2 * n + 2 * k;
      return advNum('${_pr(n)}의 꼭짓점 $k개를 각각 그 꼭짓점에 모인 세 모서리를 지나도록 작게 잘라 냈다(잘라 낸 부분끼리는 만나지 않는다). 잘라 내고 남은 입체도형의 면, 모서리, 꼭짓점의 수의 합은 몇 개인지 구하시오.',
          f + e + v,
          '꼭짓점 하나를 잘라 내면 삼각형 면이 1개 생기고, 모서리는 3개, 꼭짓점은 3 − 1 = 2개 늘어요. 면 ${n + 2} + $k = $f개, 모서리 ${3 * n} + ${3 * k} = $e개, 꼭짓점 ${2 * n} + ${2 * k} = $v개, 합은 ${f + e + v}개예요.',
          ['($n + 2 + $k) + ($n × 3 + $k × 3) + ($n × 2 + $k × 2) = ${f + e + v}'],
          figure: ElemSolidFigure('prism', sides: n, caption: '자르기 전의 ${yeyo(_pr(n))}.'));
    case 1:
      final n = rnd(r, 3, 12);
      return advNum('면이 ${n + 1}개인 각뿔을 밑면과 평행한 평면으로 잘라 위쪽 작은 각뿔을 떼어 냈다. 남은 입체도형의 모서리는 몇 개인지 구하시오.', 3 * n,
          '면이 ${n + 1}개인 각뿔은 ${yeyo(_py(n))}. 자른 자리에 $n각형 면이 생기고, 그 둘레에 모서리가 $n개 새로 생겨요. 아래 밑면 $n개 + 옆 모서리 $n개 + 새 모서리 $n개 = ${3 * n}개예요.',
          ['${n + 1} − 1 = $n', '$n + $n + $n = ${3 * n}']);
    case 2:
      final n = rnd(r, 3, 10), m = rnd(r, 3, 10);
      final s = 3 * n + 2 * m, t = 2 * n + m + 1;
      return advNum('각기둥 1개와 각뿔 1개가 있다. 두 입체도형의 모서리의 수의 합은 $s개, 꼭짓점의 수의 합은 $t개이다. 두 입체도형의 면의 수의 합은 몇 개인지 구하시오.', n + 2 + m + 1,
          '각기둥 밑면을 ■각형, 각뿔 밑면을 ▲각형이라 하면 3 × ■ + 2 × ▲ = $s, 2 × ■ + ▲ + 1 = ${yeyo('$t')}. 둘째 식을 2배 하면 4 × ■ + 2 × ▲ = ${2 * t - 2}이고, 첫째 식과의 차로 ■ = $n, ▲ = ${yeyo('$m')}. 면의 합은 ${n + 2} + ${m + 1} = ${n + m + 3}개예요.',
          ['$n × 3 + $m × 2 = $s', '$n × 2 + $m + 1 = $t', '($n + 2) + ($m + 1) = ${n + m + 3}']);
    case 3:
      final k = rnd(r, 2, 5);
      final sum = 12 * k + 2;
      final n = (sum - 2) ~/ 6, m = (sum - 2) ~/ 4;
      return advNum('면, 모서리, 꼭짓점의 수의 합이 똑같이 $sum개인 각기둥과 각뿔이 있다. 각뿔의 밑면의 변의 수는 각기둥의 밑면의 변의 수보다 몇 개 더 많은지 구하시오.', m - n,
          '각기둥은 6 × ■ + 2 = ${yeyo('$sum')}. ■ = ${yeyo('$n')}. 각뿔은 4 × ▲ + 2 = ${yeyo('$sum')}. ▲ = ${yeyo('$m')}. 차는 ${m - n}개예요.',
          ['$n × 6 + 2 = $sum', '$m × 4 + 2 = $sum', '$m − $n = ${m - n}']);
    case 4:
      final n = rnd(r, 3, 6), q = rnd(r, 8, 15);
      final l = n * q * 2 + n * rnd(r, 0, 1) * 2; // 합은 n의 배수, 2n × s + n × h
      final hs = [for (var s = 1; 2 * n * s < l; s++) if ((l - 2 * n * s) % n == 0) (l - 2 * n * s) ~/ n];
      final hMax = hs.reduce(max);
      return advNum('밑면이 정${kPolyNames6[n - 3]}형인 각기둥의 모든 모서리의 길이의 합이 ${l}cm이다. 밑면의 한 변과 높이가 모두 자연수(cm)일 때, 높이가 될 수 있는 가장 긴 길이는 몇 cm인지 구하시오.', hMax,
          '모서리의 합은 (한 변) × ${2 * n} + (높이) × ${yeyo('$n')}. 높이를 가장 길게 하려면 한 변을 가장 짧은 1cm로 해요. ($l − ${2 * n}) ÷ $n = ${hMax}cm예요.',
          ['($l − ${2 * n}) ÷ $n = $hMax'],
          bound: [for (var s = 1; 2 * n * s < l; s++) if ((l - 2 * n * s) % n == 0) '($l − ${2 * n} × $s) ÷ $n']);
    case 5:
      final n = rnd(r, 3, 10);
      final f = 2 * n + 1, e = 4 * n, v = 2 * n + 1;
      return advNum('밑면이 서로 같은 ${waGwa(_pr(n))} ${eulReul(_py(n))} 각기둥의 한 밑면과 각뿔의 밑면이 꼭 맞도록 붙여 새 입체도형을 만들었다. 새 입체도형의 면, 모서리, 꼭짓점의 수의 합은 몇 개인지 구하시오.', f + e + v,
          '붙인 두 밑면은 안으로 들어가 면이 2개 줄고, 붙인 자리의 모서리 $n개와 꼭짓점 $n개는 한 번만 세요. 면 ${n + 2} + ${n + 1} − 2 = $f개, 모서리 ${3 * n} + ${2 * n} − $n = $e개, 꼭짓점 ${2 * n} + ${n + 1} − $n = $v개, 합은 ${f + e + v}개예요.',
          ['($n + 2 + $n + 1 − 2) + ($n × 3 + $n × 2 − $n) + ($n × 2 + $n + 1 − $n) = ${f + e + v}']);
    case 6:
      final n = rnd(r, 3, 12);
      return advNum('똑같은 ${_py(n)} 2개를 밑면끼리 꼭 맞게 붙여 새 입체도형을 만들었다. 새 입체도형의 모서리는 몇 개인지 구하시오.', 3 * n,
          '붙인 자리의 밑면 모서리 $n개는 한 번만 세요. 옆 모서리 $n개씩 2개 + 밑면 모서리 $n개 = ${3 * n}개예요.', ['$n × 2 × 2 − $n = ${3 * n}']);
    case 7:
      final n = rnd(r, 3, 8), s = rnd(r, 2, 9), lt = rnd(r, s + 1, 15);
      final per = 2 * n * lt, sum = n * s + n * lt;
      return advNum('밑면이 ${_pg(n)}이고 옆면이 모두 합동인 이등변삼각형인 각뿔이 있다. 밑면에 옆면을 하나씩 붙인 별 모양 전개도의 둘레는 ${per}cm이고, 모든 모서리의 길이의 합은 ${sum}cm이다. 밑면의 한 변의 길이는 몇 cm인지 구하시오.', s,
          '별 모양 전개도의 둘레는 옆 모서리 ${2 * n}개의 합이니 옆 모서리 한 개는 $per ÷ ${2 * n} = ${lt}cm예요. 밑면 모서리 $n개의 합은 $sum − $lt × $n = ${n * s}cm이니 한 변은 ${s}cm예요.',
          ['$per ÷ ${2 * n} = $lt', '($sum − $lt × $n) ÷ $n = $s'],
          figure: _starNet(n));
    case 8:
      final n = rnd(r, 4, 10);
      final m = rnd(r, 3, min(n + n ~/ 2 - 1, 2 * n - 2));
      final a = 3 * n - 2 * m, b = 2 * n - m - 1;
      if (a <= 0 || b <= 0) return g6PrismLv4(r, i + 10);
      return advNum('어떤 각기둥의 모서리는 어떤 각뿔의 모서리보다 $a개 많고, 각기둥의 꼭짓점은 각뿔의 꼭짓점보다 $b개 많다. 두 입체도형의 면의 수의 합은 몇 개인지 구하시오.', n + 2 + m + 1,
          '각기둥 밑면을 ■각형, 각뿔 밑면을 ▲각형이라 하면 3 × ■ − 2 × ▲ = $a, 2 × ■ − (▲ + 1) = ${yeyo('$b')}. 둘째 식에서 ▲ = 2 × ■ − ${b + 1}, 첫째 식에 넣으면 ■ = $n, ▲ = ${yeyo('$m')}. 면의 합은 ${n + 2} + ${m + 1} = ${n + m + 3}개예요.',
          ['$n × 3 − $m × 2 = $a', '$n × 2 − ($m + 1) = $b', '($n + 2) + ($m + 1) = ${n + m + 3}']);
    default:
      final n = rnd(r, 3, 8), q = rnd(r, 2, 6);
      final sticks = 3 * n * q + rnd(r, 0, 3 * n - 1), balls = 2 * n * q + rnd(r, 2 * n, 4 * n);
      final ok = sticks ~/ (3 * n) == q;
      if (!ok) return g6PrismLv4(r, i + 10);
      return advNum('막대 $sticks개와 구슬 $balls개가 있다. 막대는 모서리, 구슬은 꼭짓점이 되도록 하여 ${_pr(n)} 모양을 만들려고 한다. ${eulReul(_pr(n))} 최대 몇 개까지 만들 수 있는지 구하시오.', q,
          '${_pr(n)} 한 개에 막대 ${3 * n}개, 구슬 ${2 * n}개가 필요해요. 막대로는 $q개, 구슬로는 ${balls ~/ (2 * n)}개까지 만들 수 있으니 최대 $q개예요.',
          ['${3 * n} × $q <= $sticks', '${3 * n} × ($q + 1) > $sticks', '${2 * n} × $q <= $balls']);
  }
}

final ElemAdvancedLadder g6PrismLadder = ElemAdvancedLadder(
  unitId: 'g6-prism',
  treeId: '초6-각기둥-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '구성 요소의 수 · 모서리 길이',
      summary: '면 · 모서리 · 꼭짓점 중 하나로 나머지를 구하고, 모든 모서리의 길이의 합과 옆면 넓이의 합을 구해요.',
      typeTitles: const ['구성 요소로 다른 요소 구하기', '두 입체의 수 합', '모서리 길이 · 옆면 넓이'],
      seconds: 50,
      gen: g6PrismLv2,
      guideSource: g6PrismGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '합 · 차 조건으로 입체 찾기',
      summary: '면 + 모서리 + 꼭짓점의 합이나 차로 입체도형을 찾고, 전개도의 둘레와 모서리 합으로 높이를 거꾸로 구해요.',
      typeTitles: const ['합 · 차로 입체 찾기', '전개도 둘레', '모서리 합 · 넓이로 역산'],
      seconds: 80,
      gen: g6PrismLv3,
      guideSource: g6PrismGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '잘린 입체 · 붙인 입체 · 연립 조건',
      summary: '꼭짓점을 잘라 내거나 두 입체를 붙인 도형의 구성 요소를 추론하고, 두 조건을 함께 만족하는 각기둥과 각뿔을 찾아요.',
      typeTitles: const ['잘라 낸 입체', '붙인 입체', '두 조건 연립 · 재료 계산'],
      seconds: 100,
      gen: g6PrismLv4,
      guideSource: g6PrismGuideLv4,
    ),
  ],
);
