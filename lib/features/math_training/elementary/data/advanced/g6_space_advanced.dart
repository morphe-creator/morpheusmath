/// 초6 「공간과 입체」(대단원 `g6-space`, 저장 기준 `초6-공간-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 쌓기나무는 위에서 본 모양의 칸에 쌓은 개수를 쓴 표, 또는 위에서 본 모양(■)과 앞 · 옆에서 본 층수를 함께 쓴 표로 보여 준다.
/// 앞에서 본 모양은 열마다 가장 높은 층, 옆(오른쪽)에서 본 모양은 줄마다 가장 높은 층이다. 표에는 주어진 수와 ■ · ㉠만 쓰고 답은 쓰지 않는다.
/// - Lv 2 응용: 전체 무게, 앞 · 옆 칸 수의 차, 2층 이상 개수, 가장 작은 정육면체, 앞에서 본 넓이
/// - Lv 3 심화: 위 · 앞 · 옆 모양으로 가장 많을 때 · 가장 적을 때, 빈칸 두 곳, 층별 개수, 앞에서 보이지 않는 쌓기나무
/// - Lv 4 최상위: 위 모양이 비어 있는 칸이 있을 때 최대 · 최소, 겉면에 칠해지는 면, 맞닿은 면의 쌍, 더 쌓거나 뺄 수 있는 개수
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_space_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

typedef _G = List<List<int>>;

_G _stacks(Random r, int rows, int cols, int maxH, {int minH = 1}) => [
      for (var y = 0; y < rows; y++) [for (var x = 0; x < cols; x++) rnd(r, minH, maxH)],
    ];

/// 위에서 본 모양 칸에 쌓은 개수를 쓴 표. [marks] 의 칸에는 수 대신 기호(㉠ 등)를 쓴다.
ElemTableFigure _topView(_G g, {Map<(int, int), String> marks = const {}}) => ElemTableFigure(
      ['위에서 본 모양', for (var x = 0; x < g.first.length; x++) '${x + 1}열'],
      [
        for (var y = 0; y < g.length; y++)
          [
            '${y + 1}줄(앞에서 ${g.length - y}번째)',
            for (var x = 0; x < g[y].length; x++) marks[(y, x)] ?? (g[y][x] == 0 ? '' : '${g[y][x]}'),
          ],
      ],
      caption: '칸의 수는 그 자리에 쌓은 쌓기나무 개수',
    );

/// 위에서 본 모양(■)과 앞 · 옆에서 본 층수를 함께 쓴 표.
ElemTableFigure _views(_G g) {
  final f = _front(g), s = _side(g);
  return ElemTableFigure(
    ['위에서 본 모양', for (var x = 0; x < g.first.length; x++) '${x + 1}열', '옆에서 본 층수'],
    [
      for (var y = 0; y < g.length; y++)
        ['${y + 1}줄(앞에서 ${g.length - y}번째)', for (final v in g[y]) v == 0 ? '' : '■', '${s[y]}층'],
      ['앞에서 본 층수', for (final v in f) '$v층', ''],
    ],
    caption: '■는 쌓기나무가 있는 칸, 옆은 오른쪽에서 본 모양',
  );
}

const _names = ['민수', '지아', '서준', '하린', '도윤', '예서', '준호', '수아'];

/// 문장 앞머리(누가 · 어떤 쌓기나무): 문제 글이 충분히 바뀌게 한다(모서리 길이는 답과 상관없다).
String _who(Random r) => '${iGa(pick<String>(r, _names))} 한 모서리가 ${rnd(r, 1, 5)}cm인';

int _sum(_G g) => g.fold<int>(0, (s, row) => s + row.fold<int>(0, (a, b) => a + b));
List<int> _front(_G g) => [for (var x = 0; x < g.first.length; x++) g.map((row) => row[x]).reduce(max)];
List<int> _side(_G g) => [for (final row in g) row.reduce(max)];
int _sumL(List<int> xs) => xs.fold<int>(0, (a, b) => a + b);
String _plus(Iterable<int> xs) => xs.join(' + ');

/// 위 · 앞 · 옆 모양이 같을 때 가장 많이 쌓은 모양: 칸마다 min(앞, 옆).
_G _maxG(_G g) {
  final f = _front(g), s = _side(g);
  return [
    for (var y = 0; y < g.length; y++) [for (var x = 0; x < g[y].length; x++) g[y][x] == 0 ? 0 : min(f[x], s[y])],
  ];
}

/// 가장 적게 쌓은 모양: 칸마다 1 또는 min(앞, 옆) 중에서 앞 · 옆 모양을 지키는 가장 작은 합.
_G _minG(_G g) {
  final f = _front(g), s = _side(g);
  final cells = [for (var y = 0; y < g.length; y++) for (var x = 0; x < g[y].length; x++) if (g[y][x] > 0) (y, x)];
  _G? best;
  var bestSum = 1 << 30;
  for (var mask = 0; mask < (1 << cells.length); mask++) {
    final h = [for (final row in g) [for (final _ in row) 0]];
    for (var k = 0; k < cells.length; k++) {
      final (y, x) = cells[k];
      h[y][x] = (mask >> k) & 1 == 1 ? min(f[x], s[y]) : 1;
    }
    final ff = _front(h), ss = _side(h);
    var ok = true;
    for (var x = 0; x < f.length && ok; x++) {
      ok = ff[x] == f[x];
    }
    for (var y = 0; y < s.length && ok; y++) {
      ok = ss[y] == s[y];
    }
    if (!ok) continue;
    final t = _sum(h);
    if (t < bestSum) {
      bestSum = t;
      best = h;
    }
  }
  return best!;
}

/// 바닥면까지 포함한 겉면의 정사각형 수.
int _surface(_G g) {
  var n = 0;
  for (var y = 0; y < g.length; y++) {
    for (var x = 0; x < g[y].length; x++) {
      final h = g[y][x];
      if (h == 0) continue;
      n += 2;
      for (final (dy, dx) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final yy = y + dy, xx = x + dx;
        final nh = (yy < 0 || yy >= g.length || xx < 0 || xx >= g[y].length) ? 0 : g[yy][xx];
        if (h > nh) n += h - nh;
      }
    }
  }
  return n;
}

/// 맞닿은 면의 쌍 수: 위아래 (h − 1)의 합 + 옆으로 이웃한 두 칸의 min(h)의 합.
(int, int) _touch(_G g) {
  var v = 0, side = 0;
  for (var y = 0; y < g.length; y++) {
    for (var x = 0; x < g[y].length; x++) {
      if (g[y][x] > 0) v += g[y][x] - 1;
      if (x + 1 < g[y].length) side += min(g[y][x], g[y][x + 1]);
      if (y + 1 < g.length) side += min(g[y][x], g[y + 1][x]);
    }
  }
  return (v, side);
}

/// 위에서 본 모양에 빈칸이 있는 쌓기나무(한 줄 · 한 열이 통째로 비지 않게).
_G _holey(Random r, int rows, int cols, int maxH) {
  while (true) {
    final g = _stacks(r, rows, cols, maxH);
    final holes = rnd(r, 1, 2);
    for (var k = 0; k < holes; k++) {
      g[rnd(r, 0, rows - 1)][rnd(r, 0, cols - 1)] = 0;
    }
    if (g.every((row) => row.any((v) => v > 0)) && [for (var x = 0; x < cols; x++) g.any((row) => row[x] > 0)].every((b) => b)) return g;
  }
}

ElemAdvancedItem g6SpaceLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 4);
      final w = rnd(r, 2, 9) * 5;
      final t = _sum(g);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓기나무 한 개의 무게가 ${w}g일 때, 쌓은 쌓기나무 전체의 무게는 몇 g인지 구하시오.', t * w,
          '쌓기나무는 칸의 수를 모두 더한 $t개예요. 전체 무게는 $t × $w = ${t * w}g이에요.', ['(${_plus(g.expand((e) => e))}) × $w = ${t * w}'],
          figure: _topView(g));
    case 1:
      while (true) {
        final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 4);
        final f = _sumL(_front(g)), s = _sumL(_side(g));
        if (f == s) continue;
        return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 앞에서 본 모양과 옆에서 본 모양의 정사각형 칸 수의 차는 몇 칸인지 구하시오.', (f - s).abs(),
            '앞에서 보면 열마다 가장 높은 층 ${_plus(_front(g))} = $f칸, 옆에서 보면 줄마다 가장 높은 층 ${_plus(_side(g))} = $s칸이에요. 차는 ${(f - s).abs()}칸이에요.',
            [f > s ? '${_plus(_front(g))} − (${_plus(_side(g))}) = ${f - s}' : '${_plus(_side(g))} − (${_plus(_front(g))}) = ${s - f}'],
            figure: _topView(g));
      }
    case 2:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 4);
      final up = [for (final v in g.expand((e) => e)) if (v >= 2) v - 1];
      final n = _sumL(up);
      if (n == 0) return g6SpaceLv2(r, i + 10);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 2층 이상에 있는 쌓기나무는 모두 몇 개인지 구하시오.', n,
          '칸마다 1층의 1개를 빼고 남은 수를 더해요. ${_plus(up)} = $n개예요.', ['${_plus(up)} = $n'],
          figure: _topView(g));
    case 3:
      final rows = rnd(r, 2, 3), cols = rnd(r, 2, 4);
      final g = _stacks(r, rows, cols, 4);
      final side = [rows, cols, g.expand((e) => e).reduce(max)].reduce(max);
      final need = side * side * side - _sum(g);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무에 쌓기나무를 더 쌓아서 가장 작은 정육면체를 만들려고 한다. 쌓기나무는 몇 개 더 필요한지 구하시오.', need,
          '가로 $cols, 세로 $rows, 가장 높은 층 ${g.expand((e) => e).reduce(max)} 중 가장 큰 수 ${euro(side)} 한 모서리를 정해요. $side × $side × $side − ${_sum(g)} = $need개예요.',
          ['$side × $side × $side − (${_plus(g.expand((e) => e))}) = $need'],
          figure: _topView(g));
    case 4:
      while (true) {
        final g = _stacks(r, rnd(r, 2, 3), rnd(r, 3, 4), 4);
        final f = _front(g);
        final h = pick<int>(r, f);
        final n = f.where((v) => v == h).length;
        return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 앞에서 보았을 때 $h층으로 보이는 열은 몇 개인지 구하시오.', n,
            '열마다 가장 큰 수를 찾으면 ${yeyo(f.join(', '))}. $h인 열은 $n개예요.', ['${[for (final v in f) v == h ? 1 : 0].join(' + ')} = $n'],
            figure: _topView(g));
      }
    case 5:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 4);
      final a = pick<int>(r, const [4, 9, 16, 25]);
      final f = _front(g);
      return advNum('${iGa(pick<String>(r, _names))} 쌓기나무를 표처럼 쌓고 앞에서 보았다. 쌓기나무 한 면의 넓이가 ${a}cm²일 때, 앞에서 본 모양의 넓이는 몇 cm²인지 구하시오.', _sumL(f) * a,
          '앞에서 본 모양은 열마다 가장 높은 층 ${_plus(f)} = ${_sumL(f)}칸이에요. 넓이는 ${_sumL(f)} × $a = ${_sumL(f) * a}cm²예요.',
          ['(${_plus(f)}) × $a = ${_sumL(f) * a}'],
          figure: _topView(g));
    case 6:
      final n1 = rnd(r, 6, 12), d = rnd(r, 1, 2), floors = rnd(r, 3, 4);
      if (n1 - d * (floors - 1) < 1) return g6SpaceLv2(r, i + 10);
      final layers = [for (var k = 0; k < floors; k++) n1 - d * k];
      return advNum('${iGa(pick<String>(r, _names))} 쌓기나무를 1층에 $n1개 놓고, 위층으로 올라갈수록 $d개씩 적게 놓아 $floors층까지 쌓았다. 쌓기나무는 모두 몇 개인지 구하시오.', _sumL(layers),
          '층별로 ${layers.join(', ')}개이니 모두 ${_plus(layers)} = ${_sumL(layers)}개예요.', ['${_plus(layers)} = ${_sumL(layers)}']);
    case 7:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 5);
      final s = _side(g), f = _front(g);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 앞에서 본 모양과 옆에서 본 모양의 정사각형은 모두 몇 칸인지 구하시오.', _sumL(f) + _sumL(s),
          '앞은 열마다 가장 높은 층 ${_plus(f)} = ${_sumL(f)}칸, 옆은 줄마다 ${_plus(s)} = ${_sumL(s)}칸이에요. 모두 ${_sumL(f) + _sumL(s)}칸이에요.',
          ['${_plus(f)} + ${_plus(s)} = ${_sumL(f) + _sumL(s)}'],
          figure: _topView(g));
    case 8:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final t = _sum(g), cells = g.length * g.first.length;
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무에서 위에서 보이는 정사각형 칸 수와 쌓기나무 개수의 차는 몇인지 구하시오.', t - cells,
          '위에서 보면 칸마다 한 면씩 $cells칸이 보여요. 쌓기나무는 $t개이니 차는 $t − $cells = ${yeyo('${t - cells}')}.',
          ['${_plus(g.expand((e) => e))} − $cells = ${t - cells}'],
          figure: _topView(g));
    default:
      final g = _stacks(r, rnd(r, 2, 3), 3, 4);
      final f = _front(g);
      final wrong = <String>{
        _side(g).join(', '),
        [for (final v in f.reversed) v].join(', '),
        [for (var x = 0; x < 3; x++) g.last[x]].join(', '),
        [for (var x = 0; x < 3; x++) g.first[x]].join(', '),
        [for (final v in f) v == 1 ? 2 : v - 1].join(', '),
      }..remove(f.join(', '));
      return advChoice(r, '${_who(r)} 쌓기나무를 표처럼 쌓았다. 앞에서 본 모양의 층수를 1열부터 차례로 쓴 것으로 알맞은 것을 고르시오.', f.join(', '), wrong.take(3),
          '앞에서 보면 열마다 가장 높은 층이 보여요. 1열부터 ${yeyo(f.join(', '))}.', [for (var x = 0; x < 3; x++) '${f[x]} >= ${g.first[x]}'],
          figure: _topView(g));
  }
}

ElemAdvancedItem g6SpaceLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final m = _maxG(g);
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양과 앞, 옆에서 본 층수가 표와 같도록 쌓으려고 한다. 쌓기나무를 가장 많이 사용할 때 몇 개인지 구하시오.', _sum(m),
          '칸마다 그 열의 앞 층수와 그 줄의 옆 층수 중 작은 수만큼 쌓을 수 있어요. ${_plus(m.expand((e) => e))} = ${_sum(m)}개예요.',
          ['${_plus(m.expand((e) => e))} = ${_sum(m)}'],
          figure: _views(g));
    case 1:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final m = _minG(g);
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양과 앞, 옆에서 본 층수가 표와 같도록 쌓으려고 한다. 쌓기나무를 가장 적게 사용할 때 몇 개인지 구하시오.', _sum(m),
          '칸마다 적어도 1개는 있어야 해요. 같은 층수가 앞과 옆에 함께 있으면 한 칸에 쌓아 두 모양을 한꺼번에 만들어요. 가장 적게 쌓으면 ${_plus(m.expand((e) => e))} = ${_sum(m)}개예요.',
          ['${_plus(m.expand((e) => e))} = ${_sum(m)}'],
          figure: _views(g));
    case 2:
      while (true) {
        final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 5);
        final y1 = rnd(r, 0, g.length - 1), x1 = rnd(r, 0, g.first.length - 1);
        var y2 = rnd(r, 0, g.length - 1), x2 = rnd(r, 0, g.first.length - 1);
        if (y1 == y2 && x1 == x2) continue;
        final a = g[y1][x1], b = g[y2][x2];
        if (a <= b) continue;
        final t = _sum(g);
        return advNum('표처럼 쌓기나무를 모두 $t개 쌓았다. ㉠ 칸은 ㉡ 칸보다 ${a - b}개 더 많을 때, ㉠ 칸에 쌓은 쌓기나무는 몇 개인지 구하시오.', a,
            '㉠과 ㉡ 칸의 합은 $t − ${t - a - b} = ${yeyo('${a + b}')}. 합과 차를 이용하면 ㉠은 (${a + b} + ${a - b}) ÷ 2 = $a개예요.',
            ['($t − ${t - a - b} + ${a - b}) ÷ 2 = $a'],
            figure: _topView(g, marks: {(y1, x1): '㉠', (y2, x2): '㉡'}));
      }
    case 3:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 5);
      final t = _sum(g);
      final a = rnd(r, 2, 4), b = rnd(r, 2, 3);
      final layer = a * b;
      if (t % layer == 0) return g6SpaceLv3(r, i + 10);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무를 모두 사용하여 가로 $a개, 세로 $b개씩 한 층을 빈틈없이 채워 가며 직육면체 모양으로 쌓으려고 한다. 가장 높이 쌓았을 때 남는 쌓기나무는 몇 개인지 구하시오.', t % layer,
          '쌓기나무는 모두 $t개, 한 층에 $a × $b = $layer개가 들어가요. $t ÷ $layer의 몫은 ${t ~/ layer}, 나머지는 ${t % layer}이니 ${t % layer}개가 남아요.',
          ['mod(${_plus(g.expand((e) => e))}, $layer) = ${t % layer}'],
          figure: _topView(g));
    case 4:
      final a = rnd(r, 5, 10), b = rnd(r, 3, a - 1), c = rnd(r, 1, b - 1);
      return advNum('쌓기나무를 층별로 세었더니 1층에 $a개, 2층에 $b개, 3층에 $c개였다. 쌓기나무를 정확히 2층까지만 쌓은 칸은 몇 칸인지 구하시오.', b - c,
          '2층에 있는 $b칸 중 3층까지 올라간 $c칸을 빼면 정확히 2층인 칸은 $b − $c = ${b - c}칸이에요.', ['$b − $c = ${b - c}'],
          figure: ElemTableFigure(const ['층', '1층', '2층', '3층'], [['쌓기나무 수', '$a개', '$b개', '$c개']]));
    case 5:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 3);
      final y = rnd(r, 0, g.length - 1), x = rnd(r, 0, g.first.length - 1), k = rnd(r, 1, 3);
      final g2 = [for (final row in g) [...row]];
      g2[y][x] += k;
      final after = _sumL(_front(g2));
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무에서 ㉠ 칸에 쌓기나무 $k개를 더 쌓았다. ㉠ 칸에는 처음에 ${g[y][x]}개가 있었다. 더 쌓은 뒤 앞에서 본 모양은 정사각형 몇 칸인지 구하시오.', after,
          '㉠ 칸은 ${g[y][x]} + $k = ${g2[y][x]}개가 돼요. 열마다 가장 높은 층은 ${_front(g2).join(', ')}이니 ${_plus(_front(g2))} = $after칸이에요.',
          ['${_plus(_front(g2))} = $after'],
          figure: _topView(g, marks: {(y, x): '㉠'}));
    case 6:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 5);
      final f = _front(g), t = _sum(g);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무를 앞에서 보았을 때, 앞에 있는 쌓기나무에 가려 전혀 보이지 않는 쌓기나무는 몇 개인지 구하시오.', t - _sumL(f),
          '앞에서 보이는 쌓기나무는 열마다 가장 높은 층만큼, ${_plus(f)} = ${_sumL(f)}개예요. 보이지 않는 쌓기나무는 $t − ${_sumL(f)} = ${t - _sumL(f)}개예요.',
          ['${_plus(g.expand((e) => e))} − (${_plus(f)}) = ${t - _sumL(f)}'],
          figure: _topView(g));
    case 7:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final mx = _sum(_maxG(g)), mn = _sum(_minG(g));
      if (mx == mn) return g6SpaceLv3(r, i + 10);
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양과 앞, 옆에서 본 층수가 표와 같도록 쌓으려고 한다. 쌓기나무를 가장 많이 사용할 때와 가장 적게 사용할 때의 개수의 차를 구하시오.', mx - mn,
          '가장 많을 때는 칸마다 min(앞, 옆)을 쌓아 $mx개, 가장 적을 때는 $mn개예요. 차는 $mx − $mn = ${yeyo('${mx - mn}')}.',
          ['${_plus(_maxG(g).expand((e) => e))} − (${_plus(_minG(g).expand((e) => e))}) = ${mx - mn}'],
          figure: _views(g));
    case 8:
      final c3 = rnd(r, 1, 4), c2 = rnd(r, 1, 5), c1 = rnd(r, 1, 6);
      final t = 3 * c3 + 2 * c2 + c1;
      return advNum('위에서 본 모양의 칸 중 3층으로 쌓은 칸이 $c3칸, 2층으로 쌓은 칸이 $c2칸, 1층으로 쌓은 칸이 $c1칸이다. 쌓기나무는 모두 몇 개인지 구하시오.', t,
          '3 × $c3 + 2 × $c2 + 1 × $c1 = $t개예요.', ['3 × $c3 + 2 × $c2 + $c1 = $t'],
          figure: ElemTableFigure(const ['쌓은 층수', '3층', '2층', '1층'], [['칸 수', '$c3칸', '$c2칸', '$c1칸']], caption: '위에서 본 모양의 칸을 층수별로 센 표예요.'));
    default:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final f = _front(g), s = _side(g);
      final y = rnd(r, 0, g.length - 1), x = rnd(r, 0, g.first.length - 1);
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양과 앞, 옆에서 본 층수가 표와 같도록 쌓으려고 한다. ${y + 1}줄 ${x + 1}열 칸에는 쌓기나무를 최대 몇 개까지 쌓을 수 있는지 구하시오.', min(f[x], s[y]),
          '${x + 1}열은 앞에서 ${f[x]}층, ${y + 1}줄은 옆에서 ${s[y]}층으로 보여요. 두 수 중 작은 수 ${min(f[x], s[y])}개까지 쌓을 수 있어요.',
          ['${min(f[x], s[y])} <= ${f[x]}', '${min(f[x], s[y])} <= ${s[y]}'],
          figure: _views(g));
  }
}

ElemAdvancedItem g6SpaceLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final g = _holey(r, 3, 3, 4);
      final m = _maxG(g);
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양(빈칸은 쌓기나무가 없는 자리)과 앞, 옆에서 본 층수가 표와 같도록 쌓으려고 한다. 쌓기나무를 가장 많이 사용할 때 몇 개인지 구하시오.', _sum(m),
          '쌓기나무가 있는 칸마다 min(앞, 옆)을 쌓아요. ${_plus(m.expand((e) => e).where((v) => v > 0))} = ${_sum(m)}개예요.',
          ['${_plus(m.expand((e) => e).where((v) => v > 0))} = ${_sum(m)}'],
          figure: _views(g));
    case 1:
      final g = _holey(r, 3, 3, 4);
      final m = _minG(g);
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양(빈칸은 쌓기나무가 없는 자리)과 앞, 옆에서 본 층수가 표와 같도록 쌓으려고 한다. 쌓기나무를 가장 적게 사용할 때 몇 개인지 구하시오.', _sum(m),
          '■ 칸에는 적어도 1개씩 놓고, 앞과 옆의 같은 층수는 한 칸에서 함께 만들어요. 가장 적게 쌓으면 ${_plus(m.expand((e) => e).where((v) => v > 0))} = ${_sum(m)}개예요.',
          ['${_plus(m.expand((e) => e).where((v) => v > 0))} = ${_sum(m)}'],
          figure: _views(g));
    case 2:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 3);
      final sf = _surface(g);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무의 겉면에 바닥에 닿은 면까지 모두 페인트를 칠하였다. 페인트가 칠해진 쌓기나무의 면은 모두 몇 개인지 구하시오.', sf,
          '위와 아래에서 각각 ${g.length * g.first.length}개, 앞뒤 · 양옆은 이웃한 칸보다 높은 만큼씩 보여요. 모두 더하면 $sf개예요.',
          ['$sf = ${g.length * g.first.length} × 2 + ${sf - 2 * g.length * g.first.length}', '(${_plus(g.expand((e) => e))}) × 6 >= $sf'],
          figure: _topView(g));
    case 3:
      final g = _holey(r, 3, 3, 4);
      final mx = _sum(_maxG(g)), mn = _sum(_minG(g));
      if (mx == mn) return g6SpaceLv4(r, i + 10);
      return advNum('${_who(r)} 쌓기나무로 만든 모양을 위, 앞, 옆에서 본 것이 표와 같다(빈칸은 쌓기나무가 없는 자리). 쌓기나무를 가장 많이 사용할 때와 가장 적게 사용할 때의 개수의 차를 구하시오.', mx - mn,
          '가장 많을 때 $mx개, 가장 적을 때 $mn개이니 차는 ${yeyo('${mx - mn}')}.',
          ['${_plus(_maxG(g).expand((e) => e).where((v) => v > 0))} − (${_plus(_minG(g).expand((e) => e).where((v) => v > 0))}) = ${mx - mn}'],
          figure: _views(g));
    case 4:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final mx = _sum(_maxG(g)), t = _sum(g);
      if (mx == t) return g6SpaceLv4(r, i + 10);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무에 앞과 옆에서 본 모양이 바뀌지 않도록 쌓기나무를 더 쌓으려고 한다. 쌓기나무를 최대 몇 개까지 더 쌓을 수 있는지 구하시오.', mx - t,
          '앞에서 본 층수는 ${_front(g).join(', ')}, 옆에서 본 층수는 ${yeyo(_side(g).join(', '))}. 칸마다 min(앞, 옆)까지 쌓으면 $mx개이니 $mx − $t = ${mx - t}개 더 쌓을 수 있어요.',
          ['${_plus(_maxG(g).expand((e) => e))} − (${_plus(g.expand((e) => e))}) = ${mx - t}'],
          figure: _topView(g));
    case 5:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 4);
      final mn = _sum(_minG(g)), t = _sum(g);
      if (mn == t) return g6SpaceLv4(r, i + 10);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무에서 위, 앞, 옆에서 본 모양이 바뀌지 않도록 쌓기나무를 빼려고 한다. 쌓기나무를 최대 몇 개까지 뺄 수 있는지 구하시오.', t - mn,
          '모양을 지키며 가장 적게 남기면 $mn개예요. $t − $mn = ${t - mn}개까지 뺄 수 있어요.',
          ['${_plus(g.expand((e) => e))} − (${_plus(_minG(g).expand((e) => e))}) = ${t - mn}'],
          figure: _topView(g));
    case 6:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 3);
      final sf = _surface(g) - g.length * g.first.length;
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무를 바닥에 놓은 채로 겉면에 페인트를 칠하였다. 바닥에 닿은 면은 칠하지 않을 때, 페인트가 칠해진 면은 모두 몇 개인지 구하시오.', sf,
          '위에서 ${g.length * g.first.length}개, 앞뒤 · 양옆은 이웃한 칸보다 높은 만큼씩 보여요. 바닥 ${g.length * g.first.length}개를 빼면 $sf개예요.',
          ['${_surface(g)} − ${g.length * g.first.length} = $sf'],
          figure: _topView(g));
    case 7:
      final g = _stacks(r, 2, rnd(r, 2, 3), 3);
      final e = pick<int>(r, const [2, 3]);
      final sf = _surface(g);
      return advNum('${iGa(pick<String>(r, _names))} 한 모서리가 ${e}cm인 정육면체 쌓기나무를 표처럼 쌓았다. 쌓은 모양의 겉넓이(바닥에 닿은 면 포함)는 몇 cm²인지 구하시오.', sf * e * e,
          '겉면의 정사각형은 모두 $sf개예요. 한 면의 넓이가 $e × $e = ${e * e}cm²이니 $sf × ${e * e} = ${sf * e * e}cm²예요.',
          ['$sf × $e × $e = ${sf * e * e}'],
          figure: _topView(g));
    case 8:
      final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 3), 3);
      final (v, s) = _touch(g);
      return advNum('${_who(r)} 쌓기나무를 표처럼 쌓았다. 쌓은 쌓기나무에서 두 쌓기나무가 면끼리 맞닿은 곳은 모두 몇 군데인지 구하시오.', v + s,
          '위아래로 맞닿은 곳은 칸마다 (층수 − 1)이니 $v군데, 옆으로 이웃한 두 칸은 낮은 쪽 층수만큼 맞닿으니 $s군데예요. 모두 ${v + s}군데예요.',
          ['$v + $s = ${v + s}', '(${_plus(g.expand((e) => e))}) × 6 − ${_surface(g)} = ${(v + s) * 2}'],
          figure: _topView(g));
    default:
      final g = _holey(r, 3, 3, 4);
      final m = _maxG(g), n = _minG(g);
      final cells = [for (var y = 0; y < 3; y++) for (var x = 0; x < 3; x++) if (m[y][x] != n[y][x]) (y, x)];
      if (cells.isEmpty) return g6SpaceLv4(r, i + 10);
      final (y, x) = pick<(int, int)>(r, cells);
      final hi = m[y][x];
      return advNum('${_who(r)} 쌓기나무로 위에서 본 모양(빈칸은 쌓기나무가 없는 자리)과 앞, 옆에서 본 층수가 표와 같도록 가장 많이 쌓았다. 이때 ${y + 1}줄 ${x + 1}열 칸에 쌓은 쌓기나무는 몇 개인지 구하시오.', hi,
          '가장 많이 쌓으면 칸마다 그 열의 앞 층수와 그 줄의 옆 층수 중 작은 수만큼 쌓아요. ${x + 1}열은 ${_front(g)[x]}층, ${y + 1}줄은 ${_side(g)[y]}층이니 $hi개예요.',
          ['$hi <= ${_front(g)[x]}', '$hi <= ${_side(g)[y]}'],
          figure: _views(g));
  }
}

final ElemAdvancedLadder g6SpaceLadder = ElemAdvancedLadder(
  unitId: 'g6-space',
  treeId: '초6-공간-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '위 · 앞 · 옆 모습 기초',
      summary: '위에서 본 모양에 쓴 수로 전체 개수를 세고, 앞은 열마다 · 옆은 줄마다 가장 높은 층으로 보이는 칸 수를 구해요.',
      typeTitles: const ['전체 개수 · 무게', '앞 · 옆에서 본 칸 수', '정육면체 만들기'],
      seconds: 50,
      gen: g6SpaceLv2,
      guideSource: g6SpaceGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '가장 많을 때 · 가장 적을 때',
      summary: '위 · 앞 · 옆 모양으로 쌓기나무가 가장 많을 때와 가장 적을 때를 찾고, 빈칸 · 층별 개수 · 보이지 않는 쌓기나무를 따져요.',
      typeTitles: const ['최대 · 최소 개수', '빈칸 · 층별 개수', '보이지 않는 쌓기나무'],
      seconds: 80,
      gen: g6SpaceLv3,
      guideSource: g6SpaceGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '빈칸이 있는 위 모양 · 칠해진 면',
      summary: '위에서 본 모양에 빈칸이 있을 때의 최대 · 최소, 겉면에 칠해지는 면 수, 맞닿은 면, 모양을 지키며 더 쌓거나 빼는 개수를 구해요.',
      typeTitles: const ['빈칸 있는 최대 · 최소', '칠해진 면 · 겉넓이', '더 쌓기 · 빼기'],
      seconds: 100,
      gen: g6SpaceLv4,
      guideSource: g6SpaceGuideLv4,
    ),
  ],
);
