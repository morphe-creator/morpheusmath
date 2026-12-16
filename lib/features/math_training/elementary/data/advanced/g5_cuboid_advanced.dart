/// 초5 「직육면체와 정육면체」(대단원 `g5-cuboid`, 저장 기준 `초5-직육-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 모두 깔끔한 자연수이고 검증식을 함께 낸다.
/// 겨냥도에는 주어진 길이와 구하는 자리(?)만 적는다(끈 · 보조선 · 답은 그리지 않는다).
/// - Lv 2 응용: 모서리 길이의 합 · 역산, 보이는 모서리, 가장 넓은 면, 철사 틀, 주사위 마주 보는 면, 전개도 둘레
/// - Lv 3 심화: 끈으로 묶기 · 역산, 붙인 주사위, 쌓은 상자의 모서리, 조건으로 모서리 길이 찾기, 철사로 만든 틀
/// - Lv 4 최상위: 색칠한 정육면체 쌓기나무의 면 수, 세 면의 넓이로 모서리, 접은 상자, 정육면체 만들기, 주사위 줄 세우기
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_cuboid_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemFigure _box(String w, String d, String h, {bool cube = false}) => ElemCuboidFigure(w: w, d: d, h: h, cube: cube);

(int, int, int) _dims(Random r, {int lo = 3, int hi = 15}) {
  while (true) {
    final w = rnd(r, lo, hi), d = rnd(r, lo, hi), h = rnd(r, lo, hi);
    if ({w, d, h}.length == 3) return (w, d, h);
  }
}

ElemAdvancedItem g5CuboidLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (w, d, h) = _dims(r);
      final s = 4 * (w + d + h);
      return advNum('모든 모서리의 길이의 합이 ${s}cm인 직육면체가 있다. 가로가 ${w}cm, 세로가 ${d}cm일 때 높이는 몇 cm인지 구하시오.', h,
          '직육면체에는 가로 · 세로 · 높이가 4개씩 있어요. (가로 + 세로 + 높이) = $s ÷ 4 = ${s ~/ 4}이니 높이는 ${s ~/ 4} − $w − $d = ${h}cm예요.',
          ['($w + $d + $h) × 4 = $s'], figure: _box('${w}cm', '${d}cm', '?'));
    case 1:
      final s = rnd(r, 2, 15);
      return advNum('모든 모서리의 길이의 합이 ${12 * s}cm인 정육면체가 있다. 이 정육면체의 한 면의 넓이는 몇 cm²인지 구하시오.', s * s,
          '정육면체의 모서리 12개는 길이가 모두 같아요. 한 모서리는 ${12 * s} ÷ 12 = ${s}cm이니 한 면의 넓이는 $s × $s = ${s * s}cm²예요.',
          ['${12 * s} ÷ 12 × (${12 * s} ÷ 12) = ${s * s}']);
    case 2:
      final (w, d, h) = _dims(r);
      return advNum('직육면체의 겨냥도에서 보이는 모서리의 길이의 합은 몇 cm인지 구하시오.', 3 * (w + d + h),
          '겨냥도에서 보이지 않는 모서리는 가로 · 세로 · 높이 하나씩 3개예요. 보이는 모서리는 가로 · 세로 · 높이가 3개씩이니 ($w + $d + $h) × 3 = ${3 * (w + d + h)}cm예요.',
          ['($w + $d + $h) × 3 = ${3 * (w + d + h)}'], figure: _box('${w}cm', '${d}cm', '${h}cm'));
    case 3:
      final (w, d, h) = _dims(r);
      final areas = [w * d, d * h, w * h]..sort();
      return advNum('가로가 ${w}cm, 세로가 ${d}cm, 높이가 ${h}cm인 직육면체에서 가장 넓은 면의 넓이는 몇 cm²인지 구하시오.', areas.last,
          '서로 다른 면은 $w × $d = ${w * d}, $d × $h = ${d * h}, $w × $h = ${w * h}(cm²)예요. 가장 넓은 면은 ${areas.last}cm²예요.',
          ['$w × $d = ${w * d}', '$d × $h = ${d * h}', '$w × $h = ${w * h}'],
          bound: ['$w × $d', '$d × $h', '$w × $h']);
    case 4:
      final (w, d, h) = _dims(r, lo: 5, hi: 25);
      final k = pick(r, const [15, 20, 25, 30]);
      return advNum('가로가 ${w}cm, 세로가 ${d}cm, 높이가 ${h}cm인 상자를 끈으로 가로 방향으로 한 바퀴 둘러 묶었다. 매듭을 짓는 데 ${k}cm를 썼다면, 사용한 끈은 모두 몇 cm인지 구하시오.', 2 * (w + h) + k,
          '가로 방향으로 한 바퀴 두르면 가로 2번, 높이 2번을 지나요. ($w + $h) × 2 + $k = ${2 * (w + h) + k}cm예요.', ['($w + $h) × 2 + $k = ${2 * (w + h) + k}']);
    case 5:
      final s = rnd(r, 2, 15);
      return advNum('한 모서리의 길이가 ${s}cm인 정육면체의 전개도를 그렸다. 전개도의 둘레는 몇 cm인지 구하시오.', 14 * s,
          '정육면체의 전개도는 어떤 모양이든 둘레에 모서리 길이의 선분이 14개 있어요. $s × 14 = ${14 * s}cm예요.', ['$s × 14 = ${14 * s}'],
          figure: const ElemNetFigure('cube'));
    case 6:
      final s = rnd(r, 4, 15);
      final w = s + rnd(r, 1, 3), d = s - rnd(r, 1, 3);
      final h = 3 * s - w - d;
      if (h <= 0 || {w, d, h}.length < 3) return g5CuboidLv2(r, i + 10);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체와 모든 모서리의 길이의 합이 같은 정육면체가 있다. 이 정육면체의 한 모서리는 몇 cm인지 구하시오.', s,
          '직육면체의 모서리의 합은 ($w + $d + $h) × 4 = ${4 * (w + d + h)}cm예요. 정육면체의 모서리는 12개이니 ${4 * (w + d + h)} ÷ 12 = ${s}cm예요.',
          ['($w + $d + $h) × 4 ÷ 12 = $s']);
    case 7:
      final (w, d, h) = _dims(r);
      final used = 4 * (w + d + h), l = (used ~/ 50 + 1 + rnd(r, 0, 2)) * 50;
      return advNum('길이가 ${l}cm인 철사로 가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체 모양의 틀을 하나 만들었다. 남은 철사는 몇 cm인지 구하시오.', l - used,
          '틀을 만드는 데 모서리 12개, ($w + $d + $h) × 4 = ${used}cm가 들어요. 남은 철사는 $l − $used = ${l - used}cm예요.', ['$l − ($w + $d + $h) × 4 = ${l - used}']);
    case 8:
      final n = rnd(r, 2, 9);
      return advNum('직육면체 모양 상자 $n개가 있다. 상자 $n개의 면, 모서리, 꼭짓점의 수를 모두 더하면 몇 개인지 구하시오.', 26 * n,
          '직육면체 한 개는 면 6개, 모서리 12개, 꼭짓점 8개로 모두 26개예요. 26 × $n = ${26 * n}개예요.', ['(6 + 12 + 8) × $n = ${26 * n}']);
    default:
      final faces = ([1, 2, 3, 4, 5, 6]..shuffle(r));
      // 서로 마주 보지 않는 세 면(합이 7이 아닌 세 수).
      final a = faces[0];
      final b = faces.firstWhere((x) => x != a && x != 7 - a);
      final c = faces.firstWhere((x) => x != a && x != 7 - a && x != b && x != 7 - b);
      final hid = 21 - a - b - c;
      return advNum('마주 보는 두 면의 수의 합이 7인 주사위가 있다. 주사위를 놓았을 때 보이는 세 면의 수가 $a, $b, $c였다. 보이지 않는 세 면의 수의 합을 구하시오.', hid,
          '주사위 여섯 면의 합은 1 + 2 + 3 + 4 + 5 + 6 = 21이에요. 보이지 않는 세 면의 합은 21 − $a − $b − $c = ${yeyo('$hid')}.',
          ['(7 − $a) + (7 − $b) + (7 − $c) = $hid']);
  }
}

ElemAdvancedItem g5CuboidLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 100; t++) {
        final a = rnd(r, 1, 6), b = rnd(r, 1, 6), c = rnd(r, 1, 6), d = rnd(r, 1, 6);
        if (c == a || c == 7 - a || d == b || d == 7 - b) continue;
        final v = 42 - a - b - c - d;
        return advNum('마주 보는 두 면의 수의 합이 7인 주사위 2개를 면끼리 맞닿게 옆으로 붙여 바닥에 놓았다. 맞닿은 두 면의 수는 ${waGwa(a)} $b이고, 바닥에 닿은 두 면의 수는 ${waGwa(c)} $d이다. 겉에서 보이는 면의 수를 모두 더한 값을 구하시오.',
            v, '주사위 2개의 모든 면의 합은 21 × 2 = 42예요. 맞닿은 면과 바닥 면은 보이지 않으니 42 − $a − $b − $c − $d = ${yeyo('$v')}.',
            ['21 × 2 − $a − $b − $c − $d = $v']);
      }
      return g5CuboidLv3(r, 1);
    case 1:
      final (w, d, h) = _dims(r, lo: 8, hi: 30);
      final k = pick(r, const [20, 25, 30, 35]);
      final l = 2 * w + 2 * d + 4 * h + k;
      return advNum('가로가 ${w}cm, 세로가 ${d}cm, 높이가 ${h}cm인 상자를 끈으로 가로 방향과 세로 방향으로 한 바퀴씩 둘러 묶었다. 매듭을 짓는 데 ${k}cm를 썼다면, 사용한 끈은 모두 몇 cm인지 구하시오.', l,
          '가로 방향 한 바퀴는 가로 2번과 높이 2번, 세로 방향 한 바퀴는 세로 2번과 높이 2번이에요. $w × 2 + $d × 2 + $h × 4 + $k = ${l}cm예요.',
          ['$w × 2 + $d × 2 + $h × 4 + $k = $l'], figure: _box('${w}cm', '${d}cm', '${h}cm'));
    case 2:
      final (w, d, h) = _dims(r, lo: 8, hi: 30);
      final k = pick(r, const [20, 25, 30]);
      final l = 2 * w + 2 * d + 4 * h + k;
      return advNum('가로가 ${w}cm, 세로가 ${d}cm인 상자를 끈으로 가로 방향과 세로 방향으로 한 바퀴씩 둘러 묶는 데, 매듭 ${k}cm를 포함하여 끈을 모두 ${l}cm 썼다. 상자의 높이는 몇 cm인지 구하시오.', h,
          '끈에는 높이가 4번 들어가요. ($l − $k − $w × 2 − $d × 2) ÷ 4 = ${h}cm예요.', ['($l − $k − $w × 2 − $d × 2) ÷ 4 = $h'], figure: _box('${w}cm', '${d}cm', '?'));
    case 3:
      final d = rnd(r, 4, 12), w = 2 * d, h = d - rnd(r, 1, 3);
      final s = 4 * (w + d + h);
      return advNum('직육면체의 가로는 세로의 2배이고, 높이는 세로보다 ${d - h}cm 짧다. 모든 모서리의 길이의 합이 ${s}cm일 때, 가로는 몇 cm인지 구하시오.', w,
          '(가로 + 세로 + 높이) = $s ÷ 4 = ${s ~/ 4}cm예요. 세로를 □라 하면 □ × 2 + □ + □ − ${d - h} = ${s ~/ 4}, □ × 4 = ${s ~/ 4 + d - h}이니 세로는 ${d}cm, 가로는 ${w}cm예요.',
          ['($w + $d + $h) × 4 = $s', '$w = $d × 2', '$h = $d − ${d - h}']);
    case 4:
      final s = rnd(r, 2, 10), n = rnd(r, 2, 6);
      return advNum('한 모서리의 길이가 ${s}cm인 정육면체 $n개를 면끼리 맞닿게 한 줄로 붙여 직육면체를 만들었다. 만든 직육면체의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', 4 * s * (n + 2),
          '만든 직육면체는 가로 $s × $n = ${s * n}cm, 세로 ${s}cm, 높이 ${s}cm예요. (${s * n} + $s + $s) × 4 = ${4 * s * (n + 2)}cm예요.',
          ['($s × $n + $s + $s) × 4 = ${4 * s * (n + 2)}']);
    case 5:
      final (w, d, h) = _dims(r);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 겨냥도에서, 보이는 모서리의 길이의 합과 보이지 않는 모서리의 길이의 합의 차는 몇 cm인지 구하시오.', 2 * (w + d + h),
          '보이는 모서리는 가로 · 세로 · 높이가 3개씩, 보이지 않는 모서리는 1개씩이에요. 차는 ($w + $d + $h) × 3 − ($w + $d + $h) = ${2 * (w + d + h)}cm예요.',
          ['($w + $d + $h) × 3 − ($w + $d + $h) = ${2 * (w + d + h)}'], figure: _box('${w}cm', '${d}cm', '${h}cm'));
    case 6:
      final s = rnd(r, 3, 8), k = rnd(r, 2, 5), rest = rnd(r, 12, 12 * s - 1);
      final l = 12 * s * k + rest;
      final big = rest ~/ 12;
      return advNum('길이가 ${l}cm인 철사로 한 모서리가 ${s}cm인 정육면체 모양의 틀을 $k개 만들었다. 남은 철사로 한 모서리의 길이가 자연수(cm)인 정육면체 모양의 틀을 하나 더 만들 때, 만들 수 있는 가장 큰 틀의 한 모서리는 몇 cm인지 구하시오.', big,
          '틀 하나에 $s × 12 = ${12 * s}cm가 드니 $k개에 ${12 * s * k}cm예요. 남은 철사는 ${rest}cm이고, $rest ÷ 12의 몫은 $big이니 한 모서리는 ${big}cm예요.',
          ['$l − $s × 12 × $k = $rest', '$big × 12 <= $rest', '${big + 1} × 12 > $rest']);
    case 7:
      final s = rnd(r, 2, 15);
      return advNum('정육면체의 한 면의 둘레가 ${4 * s}cm이다. 이 정육면체의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', 12 * s,
          '한 면은 정사각형이니 한 모서리는 ${4 * s} ÷ 4 = ${s}cm예요. 모서리는 12개이니 $s × 12 = ${12 * s}cm예요.', ['${4 * s} ÷ 4 × 12 = ${12 * s}']);
    case 8:
      final (w, d, h) = _dims(r, lo: 2, hi: 12);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 똑같은 상자 2개를 위아래로 꼭 맞게 쌓아 큰 직육면체를 만들었다. 큰 직육면체의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', 4 * (w + d + 2 * h),
          '쌓으면 높이만 2배가 돼요. 큰 직육면체는 가로 ${w}cm, 세로 ${d}cm, 높이 ${2 * h}cm이니 ($w + $d + ${2 * h}) × 4 = ${4 * (w + d + 2 * h)}cm예요.',
          ['($w + $d + $h × 2) × 4 = ${4 * (w + d + 2 * h)}'],
          figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm', caption: '이런 상자 2개를 위아래로 쌓아요.'));
    default:
      final (w, d, h) = _dims(r, lo: 5, hi: 20);
      final k = pick(r, const [20, 30]);
      final one = 2 * (w + h) + 2 * (d + h);
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 상자 2개를 각각 가로 방향과 세로 방향으로 한 바퀴씩 끈으로 묶었다. 상자 하나마다 매듭에 ${k}cm씩 썼다면, 끈은 모두 몇 cm 필요한지 구하시오.', 2 * (one + k),
          '상자 하나에 $w × 2 + $d × 2 + $h × 4 + $k = ${one + k}cm가 들어요. 상자 2개이니 ${one + k} × 2 = ${2 * (one + k)}cm예요.',
          ['($w × 2 + $d × 2 + $h × 4 + $k) × 2 = ${2 * (one + k)}']);
  }
}

ElemAdvancedItem g5CuboidLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final n = rnd(r, 3, 8), kind = r.nextInt(4);
      final (word, v, f) = switch (kind) {
        0 => ('세 면', 8, '8 = 8'),
        1 => ('두 면만', 12 * (n - 2), '12 × ($n − 2) = ${12 * (n - 2)}'),
        2 => ('한 면만', 6 * (n - 2) * (n - 2), '6 × ($n − 2) × ($n − 2) = ${6 * (n - 2) * (n - 2)}'),
        _ => ('어느 면도 색칠되지 않은', (n - 2) * (n - 2) * (n - 2), '($n − 2) × ($n − 2) × ($n − 2) = ${(n - 2) * (n - 2) * (n - 2)}'),
      };
      final ask = kind == 3 ? '어느 면도 색칠되지 않은 쌓기나무' : '$word 색칠된 쌓기나무';
      return advNum('한 모서리가 1cm인 쌓기나무를 쌓아 한 모서리가 ${n}cm인 정육면체를 만들고 겉면을 모두 색칠했다. 다시 쌓기나무를 하나씩 떼어 놓았을 때, ${eunNeun(ask)} 몇 개인지 구하시오.', v,
          switch (kind) {
            0 => '세 면이 색칠된 것은 꼭짓점에 있는 쌓기나무예요. 꼭짓점은 8개이니 8개예요.',
            1 => '두 면만 색칠된 것은 모서리 위에서 양 끝 꼭짓점을 뺀 쌓기나무예요. 모서리 12개에 ${n - 2}개씩이니 12 × ${n - 2} = $v개예요.',
            2 => '한 면만 색칠된 것은 각 면의 가운데 부분이에요. 한 면에 ${n - 2} × ${n - 2} = ${(n - 2) * (n - 2)}개씩, 면 6개이니 $v개예요.',
            _ => '색칠되지 않은 것은 겉을 한 겹 벗긴 안쪽이에요. 한 모서리 ${n - 2}cm인 정육면체이니 ${n - 2} × ${n - 2} × ${n - 2} = $v개예요.',
          },
          [f],
          figure: const ElemCuboidFigure(cube: true, caption: '쌓기나무로 만든 정육면체의 겉면을 모두 색칠해요.'));
    case 1:
      final n = rnd(r, 3, 7);
      final total = n * n * n, inside = (n - 2) * (n - 2) * (n - 2);
      return advNum('한 모서리가 1cm인 쌓기나무로 한 모서리가 ${n}cm인 정육면체를 만들고 겉면을 모두 색칠했다. 한 면 이상 색칠된 쌓기나무는 몇 개인지 구하시오.', total - inside,
          '전체 쌓기나무는 $n × $n × $n = $total개이고, 색칠되지 않은 안쪽은 ${n - 2} × ${n - 2} × ${n - 2} = $inside개예요. $total − $inside = ${total - inside}개예요.',
          ['$n × $n × $n − ($n − 2) × ($n − 2) × ($n − 2) = ${total - inside}'],
          figure: const ElemCuboidFigure(cube: true, caption: '쌓기나무로 만든 정육면체의 겉면을 모두 색칠해요.'));
    case 2:
      final (a, b, c) = _dims(r, lo: 3, hi: 7);
      final two = 4 * ((a - 2) + (b - 2) + (c - 2));
      return advNum('한 모서리가 1cm인 쌓기나무로 가로 ${a}cm, 세로 ${b}cm, 높이 ${c}cm인 직육면체를 만들고 겉면을 모두 색칠했다. 두 면만 색칠된 쌓기나무는 몇 개인지 구하시오.', two,
          '두 면만 색칠된 것은 모서리 위에서 양 끝을 뺀 쌓기나무예요. 가로 · 세로 · 높이 방향 모서리가 4개씩이니 (${a - 2} + ${b - 2} + ${c - 2}) × 4 = $two개예요.',
          ['(($a − 2) + ($b − 2) + ($c − 2)) × 4 = $two'], figure: _box('${a}cm', '${b}cm', '${c}cm'));
    case 3:
      final n = rnd(r, 2, 7);
      final v = 21 * n - (7 * (n - 2) + 2);
      return advNum('마주 보는 두 면의 수의 합이 7인 주사위 $n개를 면끼리 맞닿게 한 줄로 붙였다. 맞닿은 면을 뺀 겉면의 수를 모두 더한 값이 가장 클 때는 얼마인지 구하시오.', v,
          '맞닿은 면의 합이 가장 작아야 해요. 양 끝 주사위는 한 면씩 맞닿으니 1을 맞대고, 가운데 주사위 ${n - 2}개는 마주 보는 두 면이 맞닿아 7씩이에요. 21 × $n − (1 + 1 + 7 × ${n - 2}) = ${yeyo('$v')}.',
          ['21 × $n − (1 + 1 + 7 × ($n − 2)) = $v']);
    case 4:
      final (a, b, c) = _dims(r, lo: 2, hi: 9);
      final s = 4 * (a + b + c);
      return advNum('직육면체의 서로 다른 세 면의 넓이가 각각 ${a * b}cm², ${b * c}cm², ${a * c}cm²이고, 모서리의 길이는 모두 자연수(cm)이다. 이 직육면체의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', s,
          '세 넓이는 (가로 × 세로), (세로 × 높이), (가로 × 높이)예요. 두 넓이에 함께 들어 있는 모서리를 찾아 곱이 모두 맞는 자연수를 찾으면 세 모서리는 ${a}cm, ${b}cm, ${c}cm예요. 합은 ($a + $b + $c) × 4 = ${s}cm예요.',
          ['$a × $b = ${a * b}', '$b × $c = ${b * c}', '$a × $c = ${a * c}', '($a + $b + $c) × 4 = $s']);
    case 5:
      final x = rnd(r, 2, 5), w = rnd(r, 2 * x + 4, 30), h = rnd(r, 2 * x + 3, 26);
      if (w == h) return g5CuboidLv4(r, i + 10);
      final s = 4 * ((w - 2 * x) + (h - 2 * x) + x);
      return advNum('가로 ${w}cm, 세로 ${h}cm인 직사각형 모양 종이의 네 귀퉁이에서 한 변이 ${x}cm인 정사각형을 잘라 내고 접어서 뚜껑이 없는 직육면체 모양 상자를 만들었다. 이 상자의 모든 모서리의 길이의 합은 몇 cm인지 구하시오.', s,
          '상자의 밑면은 가로 $w − $x × 2 = ${w - 2 * x}cm, 세로 $h − $x × 2 = ${h - 2 * x}cm이고 높이는 ${x}cm예요. 뚜껑이 없어도 모서리는 12개이니 (${w - 2 * x} + ${h - 2 * x} + $x) × 4 = ${s}cm예요.',
          ['($w − $x × 2 + $h − $x × 2 + $x) × 4 = $s']);
    case 6:
      final (w, d, h) = _dims(r, lo: 6, hi: 25);
      final k = pick(r, const [20, 25, 30]);
      final l = 4 * w + 2 * d + 6 * h + k;
      return advNum('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 상자를 끈으로 가로 방향으로 두 바퀴(서로 다른 자리), 세로 방향으로 한 바퀴 둘러 묶었다. 매듭을 짓는 데 ${k}cm를 썼다면 사용한 끈은 모두 몇 cm인지 구하시오.', l,
          '가로 방향 한 바퀴는 가로 2번 · 높이 2번, 세로 방향 한 바퀴는 세로 2번 · 높이 2번이에요. 가로 방향이 두 바퀴이니 $w × 4 + $d × 2 + $h × 6 + $k = ${l}cm예요.',
          ['($w + $h) × 2 × 2 + ($d + $h) × 2 + $k = $l']);
    case 7:
      final (a, b, c) = pick(r, const [(2, 3, 4), (2, 3, 6), (3, 4, 6), (2, 4, 6), (4, 5, 10), (2, 5, 10), (3, 5, 6), (2, 6, 9), (3, 4, 12), (4, 6, 9)]);
      final l = lcmAll([a, b, c]);
      final n = (l ~/ a) * (l ~/ b) * (l ~/ c);
      return advNum('가로 ${a}cm, 세로 ${b}cm, 높이 ${c}cm인 직육면체 모양 블록을 같은 방향으로 빈틈없이 쌓아 가장 작은 정육면체를 만들려고 한다. 블록은 몇 개 필요한지 구하시오.', n,
          '정육면체의 한 모서리는 $a, $b, $c의 공배수여야 하고, 가장 작은 것은 최소공배수 ${l}cm예요. 가로로 ${l ~/ a}개, 세로로 ${l ~/ b}개, 높이로 ${l ~/ c}개이니 ${l ~/ a} × ${l ~/ b} × ${l ~/ c} = $n개예요.',
          ['lcm($a, $b, $c) = $l', '$l ÷ $a × ($l ÷ $b) × ($l ÷ $c) = $n']);
    case 8:
      final n = rnd(r, 2, 12);
      return advNum('한 모서리가 1cm인 쌓기나무 $n개를 면끼리 맞닿게 한 줄로 붙여 바닥에 놓았다. 바닥에 닿은 면을 빼고 겉에서 보이는 면은 모두 몇 개인지 구하시오.', 3 * n + 2,
          '쌓기나무 하나마다 위 · 앞 · 뒤 3개의 면이 보이고, 양 끝에서 옆면이 1개씩 더 보여요. $n × 3 + 2 = ${3 * n + 2}개예요.', ['$n × 3 + 2 = ${3 * n + 2}']);
    default:
      final v = pick(r, const [12, 18, 24, 30, 36, 40, 48, 60, 64, 72]);
      final opts = <(int, int, int)>[];
      for (var a = 1; a <= v; a++) {
        for (var b = a; a * b <= v; b++) {
          if (v % (a * b) == 0 && v ~/ (a * b) >= b) opts.add((a, b, v ~/ (a * b)));
        }
      }
      opts.sort((x, y) => (x.$1 + x.$2 + x.$3).compareTo(y.$1 + y.$2 + y.$3));
      final best = opts.first;
      return advNum('한 모서리가 1cm인 쌓기나무 $v개를 빈틈없이 모두 쌓아 직육면체를 하나 만들려고 한다. 만든 직육면체의 모든 모서리의 길이의 합이 가장 짧을 때는 몇 cm인지 구하시오.', 4 * (best.$1 + best.$2 + best.$3),
          '(가로) × (세로) × (높이) = $v인 경우를 모두 찾아 (가로 + 세로 + 높이)를 비교해요. 세 수가 서로 비슷할수록 합이 작아져, ${best.$1} × ${best.$2} × ${best.$3}일 때 (${best.$1} + ${best.$2} + ${best.$3}) × 4 = ${4 * (best.$1 + best.$2 + best.$3)}cm예요.',
          [for (final o in opts) '${o.$1} × ${o.$2} × ${o.$3} = $v', '(${best.$1} + ${best.$2} + ${best.$3}) × 4 = ${4 * (best.$1 + best.$2 + best.$3)}'],
          bound: [for (final o in opts) '(${o.$1} + ${o.$2} + ${o.$3}) × 4'], boundMax: false);
  }
}

final ElemAdvancedLadder g5CuboidLadder = ElemAdvancedLadder(
  unitId: 'g5-cuboid',
  treeId: '초5-직육-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '모서리 길이의 합 · 겨냥도 기본',
      summary: '모서리 길이의 합으로 모르는 길이를 구하고, 겨냥도에서 보이는 모서리와 가장 넓은 면, 주사위의 마주 보는 면을 따져요.',
      typeTitles: const ['모서리 길이의 합 · 역산', '겨냥도 · 면의 넓이', '주사위 · 전개도 둘레'],
      seconds: 50,
      gen: g5CuboidLv2,
      guideSource: g5CuboidGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '끈 묶기 · 붙인 주사위 · 조건 역산',
      summary: '상자를 묶는 끈의 길이와 높이를 거꾸로 구하고, 붙인 주사위의 보이는 면, 이어 붙이거나 쌓은 직육면체의 모서리를 구해요.',
      typeTitles: const ['끈으로 묶기 · 역산', '붙인 주사위 · 쌓은 상자', '조건으로 모서리 찾기'],
      seconds: 80,
      gen: g5CuboidLv3,
      guideSource: g5CuboidGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '색칠한 쌓기나무 · 접은 상자 · 최소 조건',
      summary: '겉면을 색칠한 쌓기나무의 면 수를 세고, 세 면의 넓이로 모서리를 찾고, 접은 상자와 블록으로 만든 정육면체, 모서리 합이 가장 짧은 직육면체를 구해요.',
      typeTitles: const ['색칠한 정육면체 쌓기나무', '세 면의 넓이 · 접은 상자', '정육면체 만들기 · 최소 조건'],
      seconds: 100,
      gen: g5CuboidLv4,
      guideSource: g5CuboidGuideLv4,
    ),
  ],
);
