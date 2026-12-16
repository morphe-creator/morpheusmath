/// 초6 「여러 가지 그래프」(대단원 `g6-graph`, 저장 기준 `초6-그래프-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 띠그래프 · 원그래프의 백분율(합계 100%)과 실제 수를 오가며 읽는다. 답은 자연수 또는 유한소수이고 검증식을 함께 낸다(검증식에서 p%는 `× p ÷ 100`).
/// 그래프 그림에는 모든 항목의 백분율이 주어질 때만 그리고, 모르는 항목은 표에 '?'로만 둔다(답을 그림에 쓰지 않는다).
/// - Lv 2 응용: 백분율 ↔ 실제 인원, 두 항목의 합 · 차 · 몇 배, 띠의 길이, 원그래프에서 차지하는 각, 전체 인원 역산
/// - Lv 3 심화: 각도 ↔ 백분율 ↔ 인원, 몇 배 관계로 빈칸 찾기, 차로 전체 찾기, 이중 백분율 역산, 표 빈칸의 백분율
/// - Lv 4 최상위: 두 해 · 두 학교 그래프 비교, 새 학생이 더해진 백분율, 두 그래프 합치기, 항목 사이 이동, 증가율
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_graph_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

List<String> _topic(Random r) => kGraphTopics[r.nextInt(kGraphTopics.length)];

/// 백분율 표(모르는 칸은 '?').
ElemTableFigure _pctTable(List<String> labels, List<int?> ps) =>
    ElemTableFigure([...labels, '합계'], [
      [for (final p in ps) p == null ? '?' : '$p%', '100%'],
    ]);

/// 문제에 주어진 것만 옮겨 적은 표(빈칸은 비워 두고, 구할 칸만 '?'). 행은 (이름, 항목 번호 → 칸, 합계 칸).
ElemTableFigure _given(List<String> labels, List<(String, Map<int, String>, String)> rows, {String caption = ''}) => ElemTableFigure(
      ['', ...labels, '합계'],
      [
        for (final (name, cells, total) in rows) [name, for (var q = 0; q < labels.length; q++) cells[q] ?? '', total],
      ],
      caption: caption,
    );

ElemAdvancedItem g6GraphLv2(Random r, int i) {
  final labels = _topic(r);
  final ps = percents4(r);
  final pie = r.nextBool();
  final fig = ElemRatioGraphFigure(labels, ps, pie: pie);
  final k = r.nextInt(4), j = (k + 1 + r.nextInt(3)) % 4;
  final total = pick(r, const [200, 300, 400, 500, 600, 800]);
  final g = pie ? '원그래프' : '띠그래프';
  switch (i % 10) {
    case 0:
      final s = total * (ps[k] + ps[j]) ~/ 100;
      return advNum('$total명이 좋아하는 것을 조사하여 나타낸 $g이다. ${waGwa(labels[k])} ${eulReul(labels[j])} 좋아하는 사람은 모두 몇 명인지 구하시오.', s,
          '두 항목의 비율의 합은 ${ps[k]} + ${ps[j]} = ${ps[k] + ps[j]}%예요. $total × ${ps[k] + ps[j]} ÷ 100 = $s명이에요.',
          ['$total × (${ps[k]} + ${ps[j]}) ÷ 100 = $s'],
          figure: fig);
    case 1:
      final t = pick(r, const [20, 25, 40, 50]);
      final cs = [for (final p in ps) t * p ~/ 100];
      if ([for (var q = 0; q < 4; q++) cs[q] * 100 == t * ps[q]].contains(false)) return g6GraphLv2(r, i + 10);
      return advNum('학생 $t명이 좋아하는 것을 조사한 표이다. 이 표를 띠그래프로 나타낼 때, ${eulReul(labels[k])} 좋아하는 학생은 전체의 몇 %인지 구하시오.', ps[k],
          '${labels[k]}의 백분율은 ${cs[k]} ÷ $t × 100 = ${ps[k]}%예요.', ['${cs[k]} ÷ $t × 100 = ${ps[k]}'],
          figure: ElemTableFigure([...labels, '합계'], [[for (final c in cs) '$c명', '$t명']]));
    case 2:
      if (ps[k] == ps[j]) return g6GraphLv2(r, i + 10);
      final hi = max(ps[k], ps[j]), lo = min(ps[k], ps[j]);
      return advNum('$total명을 조사하여 나타낸 $g이다. ${waGwa(labels[k])} ${labels[j]}의 사람 수의 차는 몇 명인지 구하시오.', total * (hi - lo) ~/ 100,
          '비율의 차는 $hi − $lo = ${hi - lo}%이니 $total × ${hi - lo} ÷ 100 = ${total * (hi - lo) ~/ 100}명이에요.',
          ['$total × ($hi − $lo) ÷ 100 = ${total * (hi - lo) ~/ 100}'],
          figure: fig);
    case 3:
      for (var a = 0; a < 4; a++) {
        for (var b = 0; b < 4; b++) {
          if (a != b && ps[a] % ps[b] == 0 && ps[a] ~/ ps[b] >= 2) {
            final m = ps[a] ~/ ps[b];
            return advNum('조사 결과를 나타낸 $g이다. ${eulReul(labels[a])} 고른 사람 수는 ${eulReul(labels[b])} 고른 사람 수의 몇 배인지 구하시오.', m,
                '전체가 같으니 비율로 비교하면 돼요. ${ps[a]} ÷ ${ps[b]} = $m배예요.', ['${ps[a]} ÷ ${ps[b]} = $m'],
                figure: fig);
          }
        }
      }
      return g6GraphLv2(r, i + 10);
    case 4:
      final l = pick(r, const [10, 15, 20, 30, 40]);
      return advDec('전체 길이가 ${l}cm인 띠그래프에서 ${labels[k]}의 비율이 ${ps[k]}%이다. ${eulReul(labels[k])} 나타내는 부분의 길이는 몇 cm인지 구하시오.', l * ps[k], 2,
          '띠의 길이도 비율만큼 나눠요. $l × ${ps[k]} ÷ 100 = ${dq(l * ps[k], 2)}cm예요.', ['$l × ${ps[k]} ÷ 100 = ${dq(l * ps[k], 2)}'],
          figure: ElemRatioGraphFigure(labels, ps));
    case 5:
      return advNum('조사 결과를 원그래프로 나타냈다. 원그래프에서 ${labels[k]} 부분이 차지하는 각의 크기는 몇 도인지 구하시오.', 360 * ps[k] ~/ 100,
          '원 전체는 360°이고 100%예요. ${eunNeun(labels[k])} ${ps[k]}%이니 360 × ${ps[k]} ÷ 100 = ${360 * ps[k] ~/ 100}°예요.',
          ['360 × ${ps[k]} ÷ 100 = ${360 * ps[k] ~/ 100}'],
          figure: ElemRatioGraphFigure(labels, ps, pie: true));
    case 6:
      final known = [for (var q = 0; q < 4; q++) q == k ? null : ps[q]];
      return advNum('$total명이 좋아하는 것을 조사한 백분율 표이다. ${eulReul(labels[k])} 좋아하는 사람은 몇 명인지 구하시오.', total * ps[k] ~/ 100,
          '${labels[k]}의 비율은 100 − (${[for (var q = 0; q < 4; q++) if (q != k) ps[q]].join(' + ')}) = ${ps[k]}%예요. $total × ${ps[k]} ÷ 100 = ${total * ps[k] ~/ 100}명이에요.',
          ['$total × (100 − ${[for (var q = 0; q < 4; q++) if (q != k) ps[q]].join(' − ')}) ÷ 100 = ${total * ps[k] ~/ 100}'],
          figure: _pctTable(labels, known));
    case 7:
      final hi = ps.reduce(max), lo = ps.reduce(min);
      if (ps.where((p) => p == hi).length > 1 || ps.where((p) => p == lo).length > 1) return g6GraphLv2(r, i + 10);
      return advNum('$total명을 조사하여 나타낸 $g이다. 가장 많은 사람이 고른 항목과 가장 적은 사람이 고른 항목의 사람 수를 더하면 몇 명인지 구하시오.', total * (hi + lo) ~/ 100,
          '가장 많은 것은 ${labels[ps.indexOf(hi)]} $hi%, 가장 적은 것은 ${labels[ps.indexOf(lo)]} $lo%예요. $total × ${hi + lo} ÷ 100 = ${total * (hi + lo) ~/ 100}명이에요.',
          ['$total × ($hi + $lo) ÷ 100 = ${total * (hi + lo) ~/ 100}'],
          figure: fig);
    case 8:
      final n = total * ps[k] ~/ 100;
      return advNum('조사 결과를 나타낸 $g에서 ${eulReul(labels[k])} 고른 사람은 $n명이다. 조사한 사람은 모두 몇 명인지 구하시오.', total,
          '${labels[k]}의 비율은 ${ps[k]}%예요. 전체를 □명이라 하면 □ × ${ps[k]} ÷ 100 = $n이니 □ = $n ÷ ${ps[k]} × 100 = $total명이에요.',
          ['$n ÷ ${ps[k]} × 100 = $total'],
          figure: fig);
    default:
      final q = pick(r, const [20, 40, 50, 60, 80]);
      final c = total * ps[k] * q ~/ 10000;
      if (c * 10000 != total * ps[k] * q || c == 0) return g6GraphLv2(r, i + 10);
      return advNum('$total명을 조사하여 나타낸 $g이다. ${eulReul(labels[k])} 고른 사람 중 $q%가 초등학생이라면, ${eulReul(labels[k])} 고른 초등학생은 몇 명인지 구하시오.', c,
          '${eulReul(labels[k])} 고른 사람은 $total × ${ps[k]} ÷ 100 = ${total * ps[k] ~/ 100}명이에요. 그중 $q%는 ${total * ps[k] ~/ 100} × $q ÷ 100 = $c명이에요.',
          ['$total × ${ps[k]} ÷ 100 × $q ÷ 100 = $c'],
          figure: fig);
  }
}

ElemAdvancedItem g6GraphLv3(Random r, int i) {
  final labels = _topic(r);
  final ps = percents4(r);
  final k = r.nextInt(4), j = (k + 1 + r.nextInt(3)) % 4;
  final total = pick(r, const [200, 300, 400, 500, 600, 800]);
  switch (i % 10) {
    case 0:
      final a = 360 * ps[k] ~/ 100;
      return advNum('$total명을 조사하여 원그래프로 나타냈더니 ${labels[k]} 부분이 차지하는 각이 $a°였다. ${eulReul(labels[k])} 고른 사람은 몇 명인지 구하시오.', total * ps[k] ~/ 100,
          '$a°는 원 전체 360°의 $a ÷ 360 × 100 = ${ps[k]}%예요. $total × ${ps[k]} ÷ 100 = ${total * ps[k] ~/ 100}명이에요.',
          ['$total × $a ÷ 360 = ${total * ps[k] ~/ 100}'],
          figure: _given(labels, [('각', {k: '$a°'}, '360°'), ('사람 수', {k: '?'}, '$total명')]));
    case 1:
      final t = pick(r, const [24, 30, 36, 40, 45, 60, 72, 90, 120]), n = rnd(r, 2, t ~/ 2);
      return advNum('학생 $t명 중 $n명이 ${eulReul(labels[k])} 골랐다. 이 결과를 원그래프로 나타낼 때 ${labels[k]} 부분이 차지하는 각은 몇 도인지 구하시오.', 360 * n ~/ t,
          '${labels[k]}의 비율은 $n/${yeyo('$t')}. 원 전체 360°의 $n/$t이니 360 × $n ÷ $t = ${360 * n ~/ t}°예요.', ['360 × $n ÷ $t = ${360 * n ~/ t}'],
          figure: _given(labels, [('학생 수', {k: '$n명'}, '$t명'), ('각', {k: '?'}, '360°')]));
    case 2:
      final u = rnd(r, 1, 4), m = rnd(r, 2, 3);
      final x = 5 * u, y = x * m;
      final rest = 100 - x - y;
      if (rest < 20) return g6GraphLv3(r, i + 10);
      final a = rnd(r, 2, rest ~/ 5 - 2) * 5, b = rest - a;
      final pp = [a, b, y, x];
      return advNum('$total명을 조사한 백분율 표에서 ${labels[2]}의 비율은 ${labels[3]}의 비율의 $m배이다. ${eulReul(labels[2])} 고른 사람은 몇 명인지 구하시오.', total * y ~/ 100,
          '${waGwa(labels[2])} ${labels[3]}의 비율의 합은 100 − $a − $b = ${x + y}%이고, ${eulReul(labels[3])} 1로 보면 ${eunNeun(labels[2])} ${yeyo('$m')}. ${eunNeun(labels[2])} ${x + y} ÷ ${m + 1} × $m = $y%이니 $total × $y ÷ 100 = ${total * y ~/ 100}명이에요.',
          ['(100 − $a − $b) ÷ ($m + 1) × $m = $y', '$total × $y ÷ 100 = ${total * y ~/ 100}'],
          figure: _pctTable(labels, [pp[0], pp[1], null, null]));
    case 3:
      final n = total * ps[k] ~/ 100, q = total * ps[j] ~/ 100;
      return advNum('조사 결과를 나타낸 띠그래프에서 ${eunNeun(labels[k])} ${ps[k]}%로 $n명이고, ${eunNeun(labels[j])} ${ps[j]}%이다. ${eulReul(labels[j])} 고른 사람은 몇 명인지 구하시오.', q,
          '전체는 $n ÷ ${ps[k]} × 100 = $total명이에요. ${eunNeun(labels[j])} $total × ${ps[j]} ÷ 100 = $q명이에요.', ['$n ÷ ${ps[k]} × 100 × ${ps[j]} ÷ 100 = $q'],
          figure: ElemRatioGraphFigure(labels, ps));
    case 4:
      if (ps[k] == ps[j]) return g6GraphLv3(r, i + 10);
      final hi = ps[k] > ps[j] ? k : j, lo = hi == k ? j : k;
      final d = total * (ps[hi] - ps[lo]) ~/ 100;
      return advNum('조사 결과를 나타낸 원그래프에서 ${eunNeun(labels[hi])} ${ps[hi]}%, ${eunNeun(labels[lo])} ${ps[lo]}%이고, 두 항목의 사람 수의 차는 $d명이다. 조사한 사람은 모두 몇 명인지 구하시오.', total,
          '비율의 차 ${ps[hi] - ps[lo]}%가 $d명이에요. 전체는 $d ÷ ${ps[hi] - ps[lo]} × 100 = $total명이에요.', ['$d ÷ (${ps[hi]} − ${ps[lo]}) × 100 = $total'],
          figure: ElemRatioGraphFigure(labels, ps, pie: true));
    case 5:
      final l = pick(r, const [20, 25, 40, 50]), t = pick(r, const [200, 400, 500, 1000]);
      final x = l * ps[k]; // 길이 × 100
      return advNum('전체 길이가 ${l}cm인 띠그래프에서 ${labels[k]} 부분의 길이가 ${dq(x, 2)}cm이다. 조사한 사람이 $t명일 때, ${eulReul(labels[k])} 고른 사람은 몇 명인지 구하시오.', t * ps[k] ~/ 100,
          '${labels[k]}의 비율은 ${dq(x, 2)} ÷ $l × 100 = ${ps[k]}%예요. $t × ${ps[k]} ÷ 100 = ${t * ps[k] ~/ 100}명이에요.', ['$t × ${dq(x, 2)} ÷ $l = ${t * ps[k] ~/ 100}'],
          figure: _given(labels, [('띠의 길이', {k: '${dq(x, 2)}cm'}, '${l}cm'), ('사람 수', {k: '?'}, '$t명')]));
    case 6:
      if (ps[k] == ps[j]) return g6GraphLv3(r, i + 10);
      final hi = ps[k] > ps[j] ? k : j, lo = hi == k ? j : k;
      final a1 = 360 * ps[hi] ~/ 100, a2 = 360 * ps[lo] ~/ 100;
      return advNum('$total명을 조사한 원그래프에서 ${labels[hi]} 부분의 각은 $a1°, ${labels[lo]} 부분의 각은 $a2°이다. ${eulReul(labels[hi])} 고른 사람은 ${eulReul(labels[lo])} 고른 사람보다 몇 명 더 많은지 구하시오.',
          total * (ps[hi] - ps[lo]) ~/ 100,
          '각의 차 ${a1 - a2}°는 360°의 ${ps[hi] - ps[lo]}%예요. $total × ${ps[hi] - ps[lo]} ÷ 100 = ${total * (ps[hi] - ps[lo]) ~/ 100}명이에요.',
          ['$total × ($a1 − $a2) ÷ 360 = ${total * (ps[hi] - ps[lo]) ~/ 100}'],
          figure: _given(labels, [('각', {hi: '$a1°', lo: '$a2°'}, '360°'), ('사람 수', {}, '$total명')]));
    case 7:
      final p = pick(r, const [20, 25, 40, 50]), q = pick(r, const [20, 25, 40, 50, 60]), t = pick(r, const [400, 500, 800, 1000, 1200]);
      final n = t * p * q ~/ 10000;
      if (n * 10000 != t * p * q) return g6GraphLv3(r, i + 10);
      return advNum('어느 학교 학생들이 좋아하는 활동을 조사했더니 운동이 $p%였고, 운동을 좋아하는 학생 중 $q%가 축구를 좋아했다. 축구를 좋아하는 학생이 $n명이라면, 조사한 학생은 모두 몇 명인지 구하시오.', t,
          '운동을 좋아하는 학생은 $n ÷ $q × 100 = ${t * p ~/ 100}명이고, 전체는 ${t * p ~/ 100} ÷ $p × 100 = $t명이에요.', ['$n ÷ $q × 100 ÷ $p × 100 = $t']);
    case 8:
      final t = pick(r, const [20, 25, 40, 50]);
      final cs = [for (final p in ps) t * p ~/ 100];
      if ([for (var q = 0; q < 4; q++) cs[q] * 100 == t * ps[q]].contains(false)) return g6GraphLv3(r, i + 10);
      return advNum('학생 $t명이 좋아하는 것을 조사한 표의 일부가 지워졌다. 이 결과를 원그래프로 나타낼 때, ${eunNeun(labels[k])} 전체의 몇 %인지 구하시오.', ps[k],
          '${eunNeun(labels[k])} $t − (${[for (var q = 0; q < 4; q++) if (q != k) cs[q]].join(' + ')}) = ${cs[k]}명이에요. ${cs[k]} ÷ $t × 100 = ${ps[k]}%예요.',
          ['($t − ${[for (var q = 0; q < 4; q++) if (q != k) cs[q]].join(' − ')}) ÷ $t × 100 = ${ps[k]}'],
          figure: ElemTableFigure([...labels, '합계'], [[for (var q = 0; q < 4; q++) q == k ? '?' : '${cs[q]}명', '$t명']]));
    default:
      final a = 360 * ps[k] ~/ 100, n = total * ps[k] ~/ 100;
      return advNum('조사 결과를 원그래프로 나타냈더니 ${labels[k]} 부분이 차지하는 각이 $a°이고, ${eulReul(labels[k])} 고른 사람은 $n명이었다. 조사한 사람은 모두 몇 명인지 구하시오.', total,
          '$a°는 360°의 ${ps[k]}%예요. 전체는 $n ÷ ${ps[k]} × 100 = $total명이에요.', ['$n × 360 ÷ $a = $total'],
          figure: _given(labels, [('각', {k: '$a°'}, '360°'), ('사람 수', {k: '$n명'}, '?')]));
  }
}

ElemAdvancedItem g6GraphLv4(Random r, int i) {
  final labels = _topic(r);
  final k = r.nextInt(4);
  switch (i % 10) {
    case 0:
      final n1 = pick(r, const [200, 300, 400, 500]), n2 = pick(r, const [240, 360, 450, 600, 800]);
      final p1 = rnd(r, 4, 10) * 5, p2 = rnd(r, 3, 10) * 5;
      final c1 = n1 * p1 ~/ 100, c2 = n2 * p2 ~/ 100;
      if (c1 * 100 != n1 * p1 || c2 * 100 != n2 * p2 || c1 == c2) return g6GraphLv4(r, i + 10);
      final more = c2 > c1;
      return advNum('작년에는 $n1명, 올해는 $n2명을 조사하여 각각 원그래프로 나타냈다. ${eulReul(labels[k])} 고른 사람의 비율이 작년에는 $p1%, 올해는 $p2%였다. ${eulReul(labels[k])} 고른 사람은 작년보다 올해 몇 명 ${more ? '늘었는지' : '줄었는지'} 구하시오.',
          (c2 - c1).abs(),
          '작년은 $n1 × $p1 ÷ 100 = $c1명, 올해는 $n2 × $p2 ÷ 100 = $c2명이에요. 비율만 보고 비교하면 안 돼요. 차는 ${(c2 - c1).abs()}명이에요.',
          ['${more ? '$n2 × $p2 ÷ 100 − $n1 × $p1 ÷ 100' : '$n1 × $p1 ÷ 100 − $n2 × $p2 ÷ 100'} = ${(c2 - c1).abs()}'],
          figure: ElemTableFigure(['', '조사한 사람(명)', '${labels[k]}(%)'], [['작년', '$n1', '$p1'], ['올해', '$n2', '$p2']]));
    case 1:
      final n1 = pick(r, const [300, 400, 500, 600]), n2 = pick(r, const [600, 800, 900, 1000]);
      final p1 = rnd(r, 5, 12) * 5, p2 = rnd(r, 3, 8) * 5;
      final c1 = n1 * p1 ~/ 100, c2 = n2 * p2 ~/ 100;
      if (c1 * 100 != n1 * p1 || c2 * 100 != n2 * p2) return g6GraphLv4(r, i + 10);
      final ans = c1 > c2 ? '가 학교' : (c1 < c2 ? '나 학교' : '두 학교가 같다');
      return advChoice(r, '가 학교 학생 $n1명과 나 학교 학생 $n2명을 조사하여 각각 원그래프로 나타냈다. ${eulReul(labels[k])} 고른 학생은 가 학교 원그래프에서 $p1%, 나 학교 원그래프에서 $p2%이다. ${eulReul(labels[k])} 고른 학생이 더 많은 학교를 고르시오.',
          ans, ['가 학교', '나 학교', '두 학교가 같다'],
          '전체 학생 수가 달라서 백분율만으로는 비교할 수 없어요. 가 학교는 $n1 × $p1 ÷ 100 = $c1명, 나 학교는 $n2 × $p2 ÷ 100 = $c2명이에요.',
          ['$n1 × $p1 ÷ 100 = $c1', '$n2 × $p2 ÷ 100 = $c2'],
          figure: ElemTableFigure(['', '조사한 학생(명)', '${labels[k]}(%)'], [['가 학교', '$n1', '$p1'], ['나 학교', '$n2', '$p2']]));
    case 2:
      final t = pick(r, const [500, 800, 1000, 1200, 2000]), p = pick(r, const [20, 25, 40, 50]), q = pick(r, const [20, 40, 50, 60]), s = pick(r, const [25, 50, 75]);
      final n = t * p * q * s ~/ 1000000;
      if (n * 1000000 != t * p * q * s || n == 0) return g6GraphLv4(r, i + 10);
      return advNum('어느 마을 주민 $t명을 조사했더니 $p%가 운동을 즐겨 했다. 운동을 즐기는 주민의 $q%는 걷기를 하고, 걷기를 하는 주민의 $s%는 아침에 걷는다. 아침에 걷는 주민은 몇 명인지 구하시오.', n,
          '운동 ${t * p ~/ 100}명 → 걷기 ${t * p * q ~/ 10000}명 → 아침에 걷기 $n명이에요. 기준량이 단계마다 바뀌는 것에 주의해요.',
          ['$t × $p ÷ 100 × $q ÷ 100 × $s ÷ 100 = $n']);
    case 3:
      for (var t = 0; t < 100; t++) {
        final n = pick(r, const [20, 25, 40, 50, 80, 100]), p = rnd(r, 2, 10) * 5, add = rnd(r, 5, 30);
        final c = n * p ~/ 100;
        if (c * 100 != n * p || ((c + add) * 100) % (n + add) != 0) continue;
        final q = (c + add) * 100 ~/ (n + add);
        return advNum('학생 $n명을 조사한 띠그래프에서 ${eunNeun(labels[k])} $p%였다. 나중에 학생 $add명을 더 조사했더니 모두 ${eulReul(labels[k])} 골랐다. 전체 결과를 다시 띠그래프로 나타내면 ${eunNeun(labels[k])} 몇 %가 되는지 구하시오.', q,
            '처음 ${eunNeun(labels[k])} $n × $p ÷ 100 = $c명이에요. 이제 $c + $add = ${c + add}명이고 전체는 ${n + add}명이니 ${c + add} ÷ ${n + add} × 100 = $q%예요.',
            ['($n × $p ÷ 100 + $add) ÷ ($n + $add) × 100 = $q'],
            figure: ElemTableFigure(['', '학생 수(명)', '${labels[k]}(%)'], [['처음 조사', '$n', '$p'], ['더 조사', '$add', '모두 ${labels[k]}'], ['전체', '${n + add}', '?']]));
      }
      return g6GraphLv4(r, i + 1);
    case 4:
      final m = rnd(r, 1, 19), l = pick(r, const [10, 20, 30, 40, 50]);
      final a = 18 * m;
      return advDec('원그래프에서 ${labels[k]} 부분이 차지하는 각은 $a°이다. 같은 자료를 전체 길이가 ${l}cm인 띠그래프로 나타낼 때, ${labels[k]} 부분의 길이는 몇 cm인지 구하시오.', l * m * 5, 2,
          '$a°는 360°의 $a ÷ 360 × 100 = ${5 * m}%예요. 띠그래프에서는 $l × ${5 * m} ÷ 100 = ${dq(l * m * 5, 2)}cm예요.', ['$l × $a ÷ 360 = ${dq(l * m * 5, 2)}'],
          figure: _given(labels, [('원그래프의 각', {k: '$a°'}, '360°'), ('띠의 길이', {k: '?'}, '${l}cm')]));
    case 5:
      for (var t = 0; t < 100; t++) {
        final n1 = rnd(r, 2, 8) * 20, n2 = rnd(r, 2, 8) * 20, p1 = rnd(r, 2, 12) * 5, p2 = rnd(r, 2, 12) * 5;
        if (p1 == p2 || (n1 * p1 + n2 * p2) % (n1 + n2) != 0) continue;
        final q = (n1 * p1 + n2 * p2) ~/ (n1 + n2);
        return advNum('남학생 $n1명과 여학생 $n2명을 조사하여 각각 원그래프로 나타냈다. ${eulReul(labels[k])} 고른 학생이 남학생 그래프에서는 $p1%, 여학생 그래프에서는 $p2%였다. 전체 학생을 하나의 원그래프로 나타내면 ${eunNeun(labels[k])} 몇 %인지 구하시오.', q,
            '남학생 ${n1 * p1 ~/ 100}명, 여학생 ${n2 * p2 ~/ 100}명이 골랐어요. 전체 ${n1 + n2}명 중 ${(n1 * p1 + n2 * p2) ~/ 100}명이니 $q%예요. 두 백분율의 평균으로 구하면 틀려요.',
            ['($n1 × $p1 ÷ 100 + $n2 × $p2 ÷ 100) ÷ ($n1 + $n2) × 100 = $q'],
            figure: ElemTableFigure(['', '조사한 학생(명)', '${labels[k]}(%)'], [['남학생', '$n1', '$p1'], ['여학생', '$n2', '$p2'], ['전체', '${n1 + n2}', '?']]));
      }
      return g6GraphLv4(r, i + 1);
    case 6:
      for (var t = 0; t < 100; t++) {
        final n = pick(r, const [200, 300, 400, 500]), pb = rnd(r, 2, 6) * 5, q = pb + rnd(r, 1, 4) * 5;
        final mv = n * (q - pb) ~/ 100;
        if (mv * 100 != n * (q - pb) || n * pb % 100 != 0) continue;
        final b = (k + 1) % 4;
        return advNum('조사 결과를 나타낸 원그래프에서 ${eunNeun(labels[b])} $pb%였다. 그런데 ${eulReul(labels[k])} 고른 $mv명이 ${euro(labels[b])} 마음을 바꾸었더니 ${iGa(labels[b])} $q%가 되었다. 조사한 사람은 모두 몇 명인지 구하시오.', n,
            '옮긴 $mv명이 늘어난 비율 $q − $pb = ${q - pb}%에 해당해요. 전체는 $mv ÷ ${q - pb} × 100 = $n명이에요.', ['$mv ÷ ($q − $pb) × 100 = $n'],
            figure: _given(labels, [('처음', {b: '$pb%'}, '100%'), ('바꾼 뒤', {b: '$q%'}, '100%')]));
      }
      return g6GraphLv4(r, i + 1);
    case 7:
      final n1 = pick(r, const [200, 400, 500]), n2 = pick(r, const [300, 600, 800]);
      final ps1 = percents4(r), ps2 = percents4(r);
      final j = (k + 1 + r.nextInt(3)) % 4;
      final c1 = n1 * ps1[k] ~/ 100, c2 = n2 * ps2[j] ~/ 100;
      if (c1 == c2) return g6GraphLv4(r, i + 10);
      return advNum('가 모둠 $n1명과 나 모둠 $n2명을 조사하여 각각 띠그래프로 나타냈다. 가 모둠에서 ${eunNeun(labels[k])} ${ps1[k]}%, 나 모둠에서 ${eunNeun(labels[j])} ${ps2[j]}%이다. 두 사람 수의 차는 몇 명인지 구하시오.', (c1 - c2).abs(),
          '가 모둠의 ${eunNeun(labels[k])} $n1 × ${ps1[k]} ÷ 100 = $c1명, 나 모둠의 ${eunNeun(labels[j])} $n2 × ${ps2[j]} ÷ 100 = $c2명이에요. 차는 ${(c1 - c2).abs()}명이에요.',
          ['${c1 > c2 ? '$n1 × ${ps1[k]} ÷ 100 − $n2 × ${ps2[j]} ÷ 100' : '$n2 × ${ps2[j]} ÷ 100 − $n1 × ${ps1[k]} ÷ 100'} = ${(c1 - c2).abs()}'],
          figure: ElemRowFigure([ElemRatioGraphFigure(labels, ps1, caption: '가 모둠 $n1명'), ElemRatioGraphFigure(labels, ps2, caption: '나 모둠 $n2명')]));
    case 8:
      final m = rnd(r, 2, 4), u = rnd(r, 2, 6) * 5;
      final s = u * (m + 1), t = pick(r, const [200, 300, 400, 500, 600]);
      if (s > 80) return g6GraphLv4(r, i + 10);
      final j = (k + 1) % 4;
      return advNum('$t명을 조사한 원그래프에서 ${waGwa(labels[k])} ${labels[j]} 부분을 합하면 전체의 $s%이고, ${labels[k]} 부분의 각은 ${labels[j]} 부분의 각의 $m배이다. ${eulReul(labels[k])} 고른 사람은 몇 명인지 구하시오.', t * u * m ~/ 100,
          '각이 $m배이면 비율도 $m배예요. ${eulReul(labels[j])} 1로 보면 둘의 합은 ${m + 1}이니 ${eunNeun(labels[j])} $s ÷ ${m + 1} = $u%, ${eunNeun(labels[k])} ${u * m}%예요. $t × ${u * m} ÷ 100 = ${t * u * m ~/ 100}명이에요.',
          ['$t × ($s ÷ ($m + 1) × $m) ÷ 100 = ${t * u * m ~/ 100}'],
          figure: _given(labels, [('비율', {k: '?', j: '?'}, '100%'), ('사람 수', {}, '$t명')],
              caption: '${labels[k]} + ${labels[j]} = $s%, (${labels[k]}의 각) = (${labels[j]}의 각) × $m'));
    default:
      for (var t = 0; t < 100; t++) {
        final n1 = pick(r, const [20, 25, 40, 50, 80, 100, 200]), rr = rnd(r, 1, 10) * 5;
        if (n1 * rr % 100 != 0) continue;
        final n2 = n1 + n1 * rr ~/ 100;
        return advNum('작년에 ${eulReul(labels[k])} 고른 학생은 $n1명이었고, 올해는 $n2명이었다. 작년에 대한 올해 늘어난 학생 수의 비율은 몇 %인지 구하시오.', rr,
            '늘어난 학생은 $n2 − $n1 = ${n2 - n1}명이에요. 기준량은 작년 학생 수이니 ${n2 - n1} ÷ $n1 × 100 = $rr%예요.', ['($n2 − $n1) ÷ $n1 × 100 = $rr']);
      }
      return g6GraphLv4(r, i + 1);
  }
}

final ElemAdvancedLadder g6GraphLadder = ElemAdvancedLadder(
  unitId: 'g6-graph',
  treeId: '초6-그래프-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '백분율과 실제 수 바꾸기',
      summary: '띠그래프 · 원그래프의 백분율을 실제 인원으로, 인원을 백분율로 바꾸고, 두 항목의 합 · 차 · 몇 배와 띠의 길이 · 원의 각을 구해요.',
      typeTitles: const ['백분율 → 인원', '인원 → 백분율 · 전체', '띠의 길이 · 원의 각'],
      seconds: 50,
      gen: g6GraphLv2,
      guideSource: g6GraphGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '각도 · 백분율 · 인원 역산',
      summary: '원그래프의 각과 백분율과 인원을 오가며 거꾸로 구하고, 몇 배 관계 · 비율의 차 · 이중 백분율로 빈칸과 전체를 찾아요.',
      typeTitles: const ['각 ↔ 백분율 ↔ 인원', '몇 배 · 차로 빈칸 찾기', '이중 백분율 · 표 빈칸'],
      seconds: 80,
      gen: g6GraphLv3,
      guideSource: g6GraphGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '전체가 다른 두 그래프 비교',
      summary: '전체 인원이 다른 두 그래프를 실제 수로 비교하고, 새 자료가 더해지거나 항목 사이를 옮긴 뒤의 백분율과 증가율을 따져요.',
      typeTitles: const ['두 그래프 비교', '자료가 더해진 백분율', '이동 · 증가율 · 각의 배'],
      seconds: 100,
      gen: g6GraphLv4,
      guideSource: g6GraphGuideLv4,
    ),
  ],
);
