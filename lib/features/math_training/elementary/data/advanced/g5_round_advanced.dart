/// 초5 「수의 범위와 어림하기」(대단원 `g5-round`, 저장 기준 `초5-어림-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 모두 깔끔한 자연수이고 검증식을 함께 낸다.
/// - Lv 2 응용: 범위 안 배수 세기, 요금 구간, 올림(버스 · 상자) · 버림(포장 · 지폐) 생활 문제, 어림한 수의 차
/// - Lv 3 심화: 반올림해 특정 수가 되는 자연수의 범위 · 개수 · 합, 두 범위의 공통 부분, 범위 역산, 어림한 합의 차
/// - Lv 4 최상위: 올림 · 버림 · 반올림 조건이 겹치는 범위의 최댓값 · 최솟값 · 개수, 두 번 어림, 버스 대여 최소 비용
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_round_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const _ways = ['올림', '버림', '반올림'];
const _fn = {'올림': 'rup', '버림': 'rdown', '반올림': 'rhalf'};

int _round(String w, int n, int u) => switch (w) {
      '올림' => roundUp(n, u),
      '버림' => roundDown(n, u),
      _ => roundHalf(n, u),
    };

/// [w]하여 [u] 자리까지 나타내면 [x]가 되는 자연수의 범위(양 끝 포함).
(int, int) _range(String w, int x, int u) => switch (w) {
      '올림' => (x - u + 1, x),
      '버림' => (x, x + u - 1),
      _ => (x - u ~/ 2, x + u ~/ 2 - 1),
    };

String _place(int u) => switch (u) { 10 => '십', 100 => '백', _ => '천' };

/// 이상 · 초과 · 이하 · 미만 글과 실제 끝값(포함).
(String, int) _lowWord(Random r, int lo) => r.nextBool() ? ('$lo 이상', lo) : ('${lo - 1} 초과', lo);
(String, int) _highWord(Random r, int hi) => r.nextBool() ? ('$hi 이하', hi) : ('${hi + 1} 미만', hi);

ElemAdvancedItem g5RoundLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final m = pick(r, const [3, 4, 5, 6, 7, 8, 9]);
      final lo = rnd(r, 10, 60), hi = lo + rnd(r, 20, 50);
      final (lw, a) = _lowWord(r, lo);
      final (hw, b) = _highWord(r, hi);
      final c = (b ~/ m) - ((a - 1) ~/ m);
      return advNum('$lw $hw인 자연수 중에서 $m의 배수는 모두 몇 개인지 구하시오.', c,
          '범위에 드는 자연수는 $a부터 $b까지예요. 이 중 $m의 배수는 ${(a + m - 1) ~/ m * m}부터 ${b ~/ m * m}까지 $m씩 커지니 $c개예요.',
          ['cntmul($a, $b, $m) = $c']);
    case 1:
      final per = pick(r, const [25, 30, 35, 40, 45]), fee = pick(r, const [150000, 200000, 250000, 300000]);
      var n = rnd(r, per * 2 + 1, per * 9);
      if (n % per == 0) n++;
      final bus = roundUp(n, per) ~/ per;
      return advNum('학생 $n명이 한 대에 $per명까지 탈 수 있는 버스를 타고 현장 체험 학습을 가려고 한다. 버스 한 대를 빌리는 데 $fee원이 든다면, 버스를 빌리는 데 드는 돈은 적어도 얼마인지 구하시오.',
          bus * fee, '남는 학생 없이 모두 타야 하니 올림으로 생각해요. $n ÷ $per의 몫을 올리면 버스는 $bus대이고, $bus × $fee = ${bus * fee}원이에요.',
          ['cdiv($n, $per) = $bus', '$bus × $fee = ${bus * fee}']);
    case 2:
      final per = pick(r, const [10, 100]), price = per == 10 ? pick(r, const [1500, 2000, 2500, 3000]) : pick(r, const [12000, 15000, 18000]);
      var n = rnd(r, per * 3 + 1, per * 40);
      if (n % per == 0) n++;
      final bags = roundDown(n, per) ~/ per;
      return advNum('귤 $n개를 한 봉지에 $per개씩 담아 한 봉지에 $price원씩 받고 팔려고 한다. $per개가 안 되는 귤은 팔 수 없을 때, 귤을 팔아 받을 수 있는 돈은 최대 얼마인지 구하시오.',
          bags * price, '$per개가 안 되는 나머지는 팔 수 없으니 버림으로 생각해요. 봉지는 $bags개이고, $bags × $price = ${bags * price}원이에요.',
          ['rdown($n, $per) ÷ $per = $bags', '$bags × $price = ${bags * price}']);
    case 3:
      final u = pick(r, const [10, 100, 1000]);
      var n = rnd(r, u * 2 + 1, u * 90);
      if (n % u == 0) n += 1;
      final w1 = pick(r, _ways);
      final w2 = pick(r, [for (final w in _ways) if (w != w1) w]);
      final x = _round(w1, n, u), y = _round(w2, n, u);
      if (x == y) return g5RoundLv2(r, i + 10);
      final big = max(x, y), small = min(x, y);
      return advNum('${eulReul(n)} $w1하여 ${_place(u)}의 자리까지 나타낸 수와 $w2하여 ${_place(u)}의 자리까지 나타낸 수의 차를 구하시오.', big - small,
          '$w1하면 $x, $w2하면 ${yeyo('$y')}. 차는 $big − $small = ${yeyo('${big - small}')}.',
          ['${_fn[w1]}($n, $u) = $x', '${_fn[w2]}($n, $u) = $y', '$big − $small = ${big - small}']);
    case 4:
      final note = pick(r, const [1000, 5000, 10000]);
      var n = rnd(r, note + 1, note * 30);
      if (n % note == 0) n += 300;
      final ex = roundDown(n, note);
      return advNum('$n원을 $note원짜리 지폐로만 최대한 많이 바꾸었다. 바꾸지 못하고 남은 돈은 얼마인지 구하시오.', n - ex,
          '$note원짜리로 바꿀 수 있는 돈은 ${eulReul(n)} 버림한 $ex원이에요. 남은 돈은 $n − $ex = ${n - ex}원이에요.',
          ['rdown($n, $note) = $ex', '$n − $ex = ${n - ex}']);
    case 5:
      final free = rnd(r, 5, 7), kid = rnd(r, 12, 13);
      final pk = pick(r, const [3000, 4000, 5000]), pa = pk + pick<int>(r, const [2000, 3000, 4000]);
      final ages = <int>[rnd(r, 2, free), rnd(r, free + 1, kid), rnd(r, free + 1, kid), rnd(r, kid + 1, 15), rnd(r, 35, 45), rnd(r, 35, 45)]..shuffle(r);
      final nk = ages.where((a) => a > free && a <= kid).length, na = ages.where((a) => a > kid).length;
      final total = nk * pk + na * pa;
      return advNum('박물관 입장료는 $free세 이하는 무료, ${free + 1}세 이상 $kid세 이하는 $pk원, $kid세 초과는 $pa원이다. 나이가 ${ages.join('세, ')}세인 가족 6명의 입장료는 모두 얼마인지 구하시오.',
          total, '$free세 이하는 무료예요. 어린이 요금은 $nk명, 어른 요금($kid세 초과)은 $na명이니 $pk × $nk + $pa × $na = $total원이에요.',
          ['$pk × $nk + $pa × $na = $total', for (final a in ages) a <= free ? '$a <= $free' : (a <= kid ? '$a <= $kid' : '$a > $kid')]);
    case 6:
      final lo = rnd(r, 20, 70), hi = lo + rnd(r, 8, 30);
      final (lw, a) = _lowWord(r, lo);
      final (hw, b) = _highWord(r, hi);
      return advNum('$lw $hw인 자연수 중에서 가장 큰 수와 가장 작은 수의 합을 구하시오.', a + b,
          '경계의 수가 들어가는지 먼저 따져요. 가장 작은 수는 $a, 가장 큰 수는 $b이니 합은 ${yeyo('${a + b}')}.', ['$a + $b = ${a + b}']);
    case 7:
      final per = pick(r, const [12, 15, 16, 18, 24]), box = pick(r, const [500, 800, 1200]);
      var n = rnd(r, per * 3 + 1, per * 20);
      if (n % per == 0) n++;
      final k = (n + per - 1) ~/ per;
      return advNum('공책 $n권을 한 상자에 $per권씩 남김없이 모두 담으려고 한다. 상자 한 개의 값이 $box원일 때, 상자를 사는 데 드는 돈은 적어도 얼마인지 구하시오.', k * box,
          '$per권씩 담고 남는 공책도 상자가 하나 더 필요해요. 상자는 $k개이고 $k × $box = ${k * box}원이에요.', ['cdiv($n, $per) = $k', '$k × $box = ${k * box}']);
    case 8:
      final u = pick(r, const [10, 100]);
      final x = rnd(r, 3, 90) * u;
      final ask = r.nextBool();
      final ans = ask ? x - u ~/ 2 : x + u ~/ 2 - 1;
      return advNum('어떤 자연수를 반올림하여 ${_place(u)}의 자리까지 나타내면 ${iGa(x)} 된다. 어떤 자연수가 될 수 있는 수 중 가장 ${ask ? '작은' : '큰'} 수를 구하시오.', ans,
          '${_place(u)}의 자리 아래가 ${u ~/ 2} 이상이면 올리고 미만이면 버려요. 반올림해서 ${iGa(x)} 되는 수는 ${x - u ~/ 2}부터 ${x + u ~/ 2 - 1}까지이니 답은 ${yeyo('$ans')}.',
          ['rhalf($ans, $u) = $x', 'rhalf(${ask ? ans - 1 : ans + 1}, $u) != $x']);
    default:
      final per = pick(r, const [6, 8, 10, 12]);
      var n = rnd(r, per * 3 + 1, per * 15);
      if (n % per == 0) n++;
      final need = (n + per - 1) ~/ per;
      final left = need * per - n;
      return advNum('학생 $n명에게 빵을 1개씩 나누어 주려고 한다. 빵은 $per개씩 묶음으로만 판다면, 빵을 남김없이 받도록 묶음을 가장 적게 샀을 때 남는 빵은 몇 개인지 구하시오.', left,
          '모자라면 안 되니 올림으로 생각해요. 묶음은 $need개, 빵은 $need × $per = ${need * per}개이고 남는 빵은 ${need * per} − $n = $left개예요.',
          ['cdiv($n, $per) × $per − $n = $left']);
  }
}

ElemAdvancedItem g5RoundLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final u = pick(r, const [10, 100]), m = u == 10 ? pick(r, const [2, 3, 4]) : pick(r, const [6, 7, 8, 9, 12, 15]);
      final x = rnd(r, 5, 90) * u;
      final (a, b) = _range('반올림', x, u);
      final c = (b ~/ m) - ((a - 1) ~/ m);
      return advNum('반올림하여 ${_place(u)}의 자리까지 나타내면 ${iGa(x)} 되는 자연수 중에서 $m의 배수는 모두 몇 개인지 구하시오.', c,
          '반올림해서 ${iGa(x)} 되는 수는 $a 이상 $b 이하예요. 이 중 $m의 배수는 $c개예요.',
          ['rhalf($a, $u) = $x', 'rhalf($b, $u) = $x', 'rhalf(${a - 1}, $u) != $x', 'rhalf(${b + 1}, $u) != $x', 'cntmul($a, $b, $m) = $c']);
    case 1:
      final u = pick(r, const [10, 100, 1000]), w = pick(r, _ways);
      final x = rnd(r, 3, 60) * u;
      final (a, b) = _range(w, x, u);
      return advNum('$w하여 ${_place(u)}의 자리까지 나타내면 ${iGa(x)} 되는 자연수는 □ 이상 ○ 이하이다. □ + ○의 값을 구하시오.', a + b,
          '$w하여 ${iGa(x)} 되는 가장 작은 수는 $a, 가장 큰 수는 ${yeyo('$b')}. $a + $b = ${yeyo('${a + b}')}.',
          ['${_fn[w]}($a, $u) = $x', '${_fn[w]}($b, $u) = $x', '${_fn[w]}(${a - 1}, $u) != $x', '${_fn[w]}(${b + 1}, $u) != $x', '$a + $b = ${a + b}']);
    case 2:
      for (var t = 0; t < 50; t++) {
        final cards = pickCards(r, 3, lo: 1, hi: 9);
        final nums = {for (final p in permsOf(cards)) p[0] * 100 + p[1] * 10 + p[2]}.toList()..sort();
        final x = roundHalf(nums[r.nextInt(nums.length)], 100);
        final hits = [for (final n in nums) if (roundHalf(n, 100) == x) n];
        if (hits.length < 2) continue;
        return advNum('숫자 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 세 자리 수를 만들려고 한다. 만든 수를 반올림하여 백의 자리까지 나타내면 ${iGa(x)} 되는 수는 모두 몇 개인지 구하시오.',
            hits.length, '만들 수 있는 세 자리 수는 ${yeyo(nums.join(', '))}. 반올림해서 ${iGa(x)} 되는 수는 ${euro(hits.join(', '))} ${hits.length}개예요.',
            [for (final n in hits) 'rhalf($n, 100) = $x', for (final n in nums) if (!hits.contains(n)) 'rhalf($n, 100) != $x', '${hits.map((_) => '1').join(' + ')} = ${hits.length}']);
      }
      return g5RoundLv3(r, 0);
    case 3:
      final x = rnd(r, 5, 80) * 10;
      final s = [for (var n = x - 9; n < x; n++) n].fold<int>(0, (a, b) => a + b);
      return advNum('어떤 자연수를 올림하여 십의 자리까지 나타내면 $x이고, 버림하여 십의 자리까지 나타내면 ${x - 10}이다. 어떤 자연수가 될 수 있는 수를 모두 더한 값을 구하시오.', s,
          '올림한 수와 버림한 수가 다르니 일의 자리가 0이 아니에요. ${x - 9}부터 ${x - 1}까지 9개이고, 합은 (${x - 9} + ${x - 1}) × 9 ÷ 2 = ${yeyo('$s')}.',
          ['rup(${x - 9}, 10) = $x', 'rdown(${x - 1}, 10) = ${x - 10}', '(${x - 9} + ${x - 1}) × 9 ÷ 2 = $s']);
    case 4:
      final lo1 = rnd(r, 10, 40), hi1 = lo1 + rnd(r, 15, 30), lo2 = rnd(r, lo1 + 3, hi1 - 5), hi2 = hi1 + rnd(r, 3, 20);
      final (l1, a1) = _lowWord(r, lo1);
      final (h1, b1) = _highWord(r, hi1);
      final (l2, a2) = _lowWord(r, lo2);
      final (h2, b2) = _highWord(r, hi2);
      final a = max(a1, a2), b = min(b1, b2), c = b - a + 1;
      return advNum('$l1 $h1인 자연수와 $l2 $h2인 자연수에 공통으로 들어가는 자연수는 모두 몇 개인지 구하시오.', c,
          '첫째 범위는 $a1~$b1, 둘째 범위는 $a2~${yeyo('$b2')}. 겹치는 부분은 $a부터 $b까지이니 $b − $a + 1 = $c개예요.',
          ['$a >= $a1', '$a >= $a2', '$b <= $b1', '$b <= $b2', '$b − $a + 1 = $c']);
    case 5:
      final m = pick(r, const [3, 4, 6, 7]), x = rnd(r, 5, 60) * 10;
      final hits = [for (var n = x - 5; n < x + 5; n++) if (n % m == 0) n];
      if (hits.isEmpty) return g5RoundLv3(r, i + 10);
      final s = hits.fold<int>(0, (a, b) => a + b);
      return advNum('반올림하여 십의 자리까지 나타내면 ${iGa(x)} 되는 자연수 중에서 $m의 배수를 모두 더한 값을 구하시오.', s,
          '반올림해서 ${iGa(x)} 되는 수는 ${x - 5}부터 ${x + 4}까지예요. 그중 $m의 배수는 ${hits.join(', ')}이고, 합은 ${yeyo('$s')}.',
          [for (final n in hits) 'rhalf($n, 10) = $x', 'cntmul(${x - 5}, ${x + 4}, $m) = ${hits.length}', '${hits.join(' + ')} = $s']);
    case 6:
      final hi = rnd(r, 40, 120), k = rnd(r, 5, 25);
      final (hw, b) = _highWord(r, hi);
      final a = b - k + 1;
      final inc = r.nextBool();
      final box = inc ? a : a - 1;
      return advNum('□ ${inc ? '이상' : '초과'} $hw인 자연수가 모두 $k개일 때, □ 안에 알맞은 자연수를 구하시오.', box,
          '가장 큰 수는 ${yeyo('$b')}. 자연수가 $k개이니 가장 작은 수는 $b − $k + 1 = ${yeyo('$a')}. ${inc ? '이상은 경계를 포함하니 □ = ${yeyo('$a')}' : '초과는 경계를 포함하지 않으니 □ = $a − 1 = ${yeyo('$box')}'}.',
          ['$b − $a + 1 = $k', inc ? '$box = $a' : '$box + 1 = $a']);
    case 7:
      for (var t = 0; t < 50; t++) {
        final ps = [for (var j = 0; j < 3; j++) rnd(r, 11, 99) * 100 + pick<int>(r, const [30, 40, 50, 60, 70, 80])];
        final sumR = ps.map((p) => roundHalf(p, 1000)).fold<int>(0, (a, b) => a + b);
        final rSum = roundHalf(ps.fold<int>(0, (a, b) => a + b), 1000);
        if (sumR == rSum) continue;
        final d = (sumR - rSum).abs();
        return advNum('물건 값이 ${ps[0]}원, ${ps[1]}원, ${ps[2]}원이다. 물건 값을 각각 반올림하여 천의 자리까지 나타내어 더한 값과, 세 값을 먼저 더한 뒤 반올림하여 천의 자리까지 나타낸 값의 차는 얼마인지 구하시오.',
            d, '각각 반올림하면 ${ps.map((p) => roundHalf(p, 1000)).join(' + ')} = $sumR원이고, 먼저 더하면 ${ps.fold<int>(0, (a, b) => a + b)}원을 반올림해 $rSum원이에요. 차는 $d원이에요.',
            ['rhalf(${ps[0]}, 1000) + rhalf(${ps[1]}, 1000) + rhalf(${ps[2]}, 1000) = $sumR', 'rhalf(${ps[0]} + ${ps[1]} + ${ps[2]}, 1000) = $rSum', '${max(sumR, rSum)} − ${min(sumR, rSum)} = $d']);
      }
      return g5RoundLv3(r, 1);
    case 8:
      final f1 = pick(r, const [3000, 3500]), f2 = f1 + 1000, f3 = f2 + 2000;
      final ws = [pick(r, const [1, 2]), 2, pick(r, const [3, 4, 5]), 5, pick(r, const [6, 7, 8, 9, 10])]..shuffle(r);
      int fee(int w) => w <= 2 ? f1 : (w <= 5 ? f2 : f3);
      final total = ws.map(fee).fold<int>(0, (a, b) => a + b);
      return advNum('택배 요금은 무게가 2kg 이하이면 $f1원, 2kg 초과 5kg 이하이면 $f2원, 5kg 초과 10kg 이하이면 $f3원이다. 무게가 ${ws.join('kg, ')}kg인 상자 5개를 보내는 요금은 모두 얼마인지 구하시오.',
          total, '경계의 무게가 어느 구간에 드는지가 중요해요. 2kg은 2kg 이하, 5kg은 5kg 이하 구간이에요. 요금을 모두 더하면 $total원이에요.',
          ['${ws.map(fee).join(' + ')} = $total', for (final w in ws) w <= 2 ? '$w <= 2' : (w <= 5 ? '$w <= 5' : '$w > 5')]);
    default:
      var n = rnd(r, 1001, 9999);
      if (n % 10 == 0) n += 3;
      final a = roundHalf(n, 10), b = roundUp(n, 100);
      return advNum('어느 날 놀이공원에 온 사람은 $n명이다. 이 수를 반올림하여 십의 자리까지 나타낸 수와 올림하여 백의 자리까지 나타낸 수의 차를 구하시오.', b - a,
          '반올림하여 십의 자리까지는 $a, 올림하여 백의 자리까지는 ${yeyo('$b')}. 차는 $b − $a = ${yeyo('${b - a}')}.',
          ['rhalf($n, 10) = $a', 'rup($n, 100) = $b', '$b − $a = ${b - a}']);
  }
}

/// [conds]를 모두 만족하는 자연수 구간(양 끝 포함). 겹치지 않으면 null.
(int, int)? _meet(List<(String, int, int)> conds) {
  var a = 1, b = 1 << 30;
  for (final (w, x, u) in conds) {
    final (l, h) = _range(w, x, u);
    a = max(a, l);
    b = min(b, h);
  }
  return a <= b ? (a, b) : null;
}

String _cond((String, int, int) c) => '${c.$1}하여 ${_place(c.$3)}의 자리까지 나타내면 ${c.$2}';
String _ok((String, int, int) c, int n) => '${_fn[c.$1]}($n, ${c.$3}) = ${c.$2}';
String _no((String, int, int) c, int n) => '${_fn[c.$1]}($n, ${c.$3}) != ${c.$2}';

/// 구간 밖 이웃 수 [n]이 어느 조건을 깨는지(검증식).
String _breaks(List<(String, int, int)> conds, int n) {
  for (final c in conds) {
    if (_round(c.$1, n, c.$3) != c.$2) return _no(c, n);
  }
  throw StateError('no break');
}

ElemAdvancedItem g5RoundLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 1:
    case 7:
      for (var t = 0; t < 200; t++) {
        final n0 = rnd(r, 120, 9800);
        final pair = pick(r, const [(10, 100), (100, 10), (10, 10), (100, 1000), (1000, 100)]);
        final w1 = pick(r, _ways), w2 = pick(r, [for (final w in _ways) if (w != w1 || pair.$1 != pair.$2) w]);
        final c1 = (w1, _round(w1, n0, pair.$1), pair.$1), c2 = (w2, _round(w2, n0, pair.$2), pair.$2);
        final m = _meet([c1, c2]);
        if (m == null) continue;
        final (a, b) = m;
        final (l1, h1) = _range(c1.$1, c1.$2, c1.$3);
        final (l2, h2) = _range(c2.$1, c2.$2, c2.$3);
        if ((a == l1 && b == h1) || (a == l2 && b == h2) || b - a < 2) continue; // 한 조건만으로 정해지면 다시
        final facts = [_ok(c1, a), _ok(c2, a), _ok(c1, b), _ok(c2, b), _breaks([c1, c2], a - 1), _breaks([c1, c2], b + 1)];
        final head = '어떤 자연수를 ${_cond(c1)}이고, ${_cond(c2)}이다.';
        if (i % 10 == 0) {
          return advNum('$head 어떤 자연수가 될 수 있는 수 중 가장 작은 수를 구하시오.', a,
              '첫째 조건으로 $l1~$h1, 둘째 조건으로 $l2~${yeyo('$h2')}. 두 범위가 겹치는 $a~$b에서 가장 작은 수는 ${yeyo('$a')}.', facts);
        }
        if (i % 10 == 1) {
          return advNum('$head 어떤 자연수가 될 수 있는 수 중 가장 큰 수와 가장 작은 수의 차를 구하시오.', b - a,
              '첫째 조건으로 $l1~$h1, 둘째 조건으로 $l2~${yeyo('$h2')}. 겹치는 범위는 $a~$b이니 차는 $b − $a = ${yeyo('${b - a}')}.', [...facts, '$b − $a = ${b - a}']);
        }
        return advNum('$head 어떤 자연수가 될 수 있는 수는 모두 몇 개인지 구하시오.', b - a + 1,
            '첫째 조건으로 $l1~$h1, 둘째 조건으로 $l2~${yeyo('$h2')}. 겹치는 범위 $a~$b의 자연수는 $b − $a + 1 = ${b - a + 1}개예요.', [...facts, '$b − $a + 1 = ${b - a + 1}']);
      }
      return g5RoundLv4(r, 2);
    case 2:
      for (var t = 0; t < 100; t++) {
        final cards = pickCards(r, 4, lo: 0, hi: 9);
        final nums = {for (final p in permsOf(cards)) if (p[0] != 0) p[0] * 1000 + p[1] * 100 + p[2] * 10 + p[3]}.toList()..sort();
        final x = roundHalf(nums[r.nextInt(nums.length)], 100);
        final hits = [for (final n in nums) if (roundHalf(n, 100) == x) n];
        if (hits.length < 3) continue;
        final big = r.nextBool();
        final ans = big ? hits.last : hits.first;
        return advNum('숫자 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 네 자리 수를 만들려고 한다. 반올림하여 백의 자리까지 나타내면 ${iGa(x)} 되는 수 중에서 가장 ${big ? '큰' : '작은'} 수를 구하시오.',
            ans, '반올림해서 ${iGa(x)} 되는 수는 ${x - 50} 이상 ${x + 49} 이하예요. 이 범위에서 카드로 만들 수 있는 수는 ${hits.join(', ')}이니 가장 ${big ? '큰' : '작은'} 수는 ${yeyo('$ans')}.',
            [for (final n in hits) 'rhalf($n, 100) = $x', for (final n in nums) if (!hits.contains(n)) 'rhalf($n, 100) != $x'],
            bound: [for (final n in hits) '$n'], boundMax: big);
      }
      return g5RoundLv4(r, 0);
    case 3:
      final lo = rnd(r, 100, 800), hi = lo + rnd(r, 30, 80);
      final x = roundHalf(rnd(r, lo + 5, hi - 5), 10);
      final a = max(lo + 1, x - 5), b = min(hi - 1, x + 4);
      final s = [for (var n = a; n <= b; n++) n].fold<int>(0, (p, q) => p + q);
      return advNum('$lo 초과 $hi 미만인 자연수 중에서 반올림하여 십의 자리까지 나타내면 ${iGa(x)} 되는 수를 모두 더한 값을 구하시오.', s,
          '반올림해서 ${iGa(x)} 되는 수는 ${x - 5}~${x + 4}이고, $lo 초과 $hi 미만과 겹치는 부분은 $a~${yeyo('$b')}. 합은 ($a + $b) × ${b - a + 1} ÷ 2 = ${yeyo('$s')}.',
          ['rhalf($a, 10) = $x', 'rhalf($b, 10) = $x', '$a > $lo', '$b < $hi', '($a + $b) × ${b - a + 1} ÷ 2 = $s']);
    case 4:
      for (var t = 0; t < 50; t++) {
        final n = rnd(r, 60, 260), pb = pick(r, const [300000, 330000, 360000]), ps = pick(r, const [180000, 200000, 220000]);
        final opts = <(int, int, int)>[];
        for (var a = 0; a <= (n + 44) ~/ 45; a++) {
          final rest = n - 45 * a;
          final b = rest <= 0 ? 0 : (rest + 24) ~/ 25;
          opts.add((a, b, a * pb + b * ps));
        }
        opts.sort((x, y) => x.$3.compareTo(y.$3));
        if (opts.length > 1 && opts[0].$3 == opts[1].$3) continue;
        final best = opts.first;
        return advNum('학생 $n명이 45명이 타는 큰 버스(한 대 $pb원)와 25명이 타는 작은 버스(한 대 $ps원)를 빌려 모두 타려고 한다. 버스를 빌리는 데 드는 돈이 가장 적을 때는 얼마인지 구하시오.',
            best.$3, '큰 버스 수를 0대부터 하나씩 늘리며 남은 학생을 작은 버스로 태워 비교해요. 큰 버스 ${best.$1}대, 작은 버스 ${best.$2}대일 때 ${best.$3}원으로 가장 적어요.',
            [for (final o in opts) '${o.$1} × 45 + ${o.$2} × 25 >= $n', '${best.$1} × $pb + ${best.$2} × $ps = ${best.$3}'],
            bound: [for (final o in opts) '${o.$1} × $pb + ${o.$2} × $ps'], boundMax: false);
      }
      return g5RoundLv4(r, 0);
    case 5:
      final k = pick(r, const [6, 7, 8, 9, 12]), n0 = rnd(r, 15, 120);
      final x = roundHalf(n0 * k, 10);
      final hits = [for (var n = 1; n * k <= x + 5; n++) if (roundHalf(n * k, 10) == x) n];
      final big = r.nextBool();
      final ans = big ? hits.last : hits.first;
      return advNum('어떤 자연수에 ${eulReul(k)} 곱한 뒤 반올림하여 십의 자리까지 나타냈더니 ${iGa(x)} 되었다. 어떤 자연수가 될 수 있는 수 중 가장 ${big ? '큰' : '작은'} 수를 구하시오.', ans,
          '곱이 ${x - 5} 이상 ${x + 4} 이하여야 해요. 이 범위에 드는 $k의 배수는 ${hits.map((h) => h * k).join(', ')}이니 어떤 자연수는 ${hits.join(', ')}이고, 가장 ${big ? '큰' : '작은'} 수는 ${yeyo('$ans')}.',
          ['rhalf($ans × $k, 10) = $x', 'rhalf(${big ? ans + 1 : ans - 1} × $k, 10) != $x']);
    case 6:
      for (var t = 0; t < 100; t++) {
        final m = pick(r, const [6, 8, 10, 12]), g = pick(r, const [4, 5, 7, 9]);
        final n0 = rnd(r, 30, 120);
        final k = (n0 + m - 1) ~/ m, h = n0 ~/ g;
        if (n0 % g == 0) continue;
        final ok = [for (var n = (k - 1) * m + 1; n <= k * m; n++) if (n ~/ g == h && n % g != 0) n];
        if (ok.length < 2) continue;
        final big = r.nextBool();
        final ans = big ? ok.last : ok.first;
        final nb = big ? ans + 1 : ans - 1;
        final brk = (nb + m - 1) ~/ m != k ? 'cdiv($nb, $m) != $k' : (nb % g == 0 ? 'mod($nb, $g) = 0' : 'rdown($nb, $g) != ${h * g}');
        return advNum('어떤 반 학생들이 한 대에 $m명씩 타는 보트를 타려면 보트가 적어도 $k대 필요하다. 또 이 학생들이 $g명씩 모둠을 만들면 $h모둠이 되고 남는 학생이 있다. 이 반 학생은 가장 ${big ? '많을' : '적을'} 때 몇 명인지 구하시오.',
            ans, '보트 조건으로 ${(k - 1) * m + 1}~${k * m}명, 모둠 조건으로 ${h * g + 1}~${h * g + g - 1}명이에요. 둘 다 만족하는 수는 ${ok.join(', ')}이니 답은 $ans명이에요.',
            ['cdiv($ans, $m) = $k', 'rdown($ans, $g) = ${h * g}', 'mod($ans, $g) != 0', brk]);
      }
      return g5RoundLv4(r, 0);
    case 8:
      final m = pick(r, const [3, 4, 6, 7, 9]);
      final lo = rnd(r, 20, 200), hi = lo + rnd(r, 70, 150), lo2 = rnd(r, lo + 5, lo + 30), hi2 = rnd(r, hi - 30, hi - 5);
      final (l1, a1) = _lowWord(r, lo);
      final (h1, b1) = _highWord(r, hi);
      final a = max(a1, lo2 + 1), b = min(b1, hi2 - 1);
      final c = (b ~/ m) - ((a - 1) ~/ m);
      if (c == 0) return g5RoundLv4(r, i + 10);
      return advNum('$l1 $h1인 자연수 중에서 $lo2 초과 $hi2 미만이면서 $m의 배수인 수는 모두 몇 개인지 구하시오.', c,
          '두 범위가 겹치는 부분은 $a부터 $b까지예요. 이 중 $m의 배수를 세면 $c개예요.',
          ['$a >= $a1', '$a > $lo2', '$b <= $b1', '$b < $hi2', 'cntmul($a, $b, $m) = $c']);
    default:
      for (var t = 0; t < 100; t++) {
        final x = rnd(r, 2, 9) * 100;
        final hits = [for (var n = x - 60; n <= x + 60; n++) if (roundHalf(roundUp(n, 10), 100) == x) n];
        if (hits.isEmpty) continue;
        final big = r.nextBool();
        final ans = big ? hits.last : hits.first;
        return advNum('어떤 자연수를 올림하여 십의 자리까지 나타낸 다음, 그 수를 다시 반올림하여 백의 자리까지 나타냈더니 ${iGa(x)} 되었다. 어떤 자연수가 될 수 있는 수 중 가장 ${big ? '큰' : '작은'} 수를 구하시오.',
            ans, '먼저 올림한 수가 ${x - 50} 이상 ${x + 40} 이하(십의 자리까지 나타낸 수)여야 해요. 그러니 어떤 자연수는 ${hits.first}부터 ${hits.last}까지이고, 답은 ${yeyo('$ans')}.',
            ['rhalf(rup($ans, 10), 100) = $x', 'rhalf(rup(${big ? ans + 1 : ans - 1}, 10), 100) != $x']);
      }
      return g5RoundLv4(r, 0);
  }
}

final ElemAdvancedLadder g5RoundLadder = ElemAdvancedLadder(
  unitId: 'g5-round',
  treeId: '초5-어림-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '범위 · 올림 · 버림 · 반올림 생활 문제',
      summary: '이상 · 이하 · 초과 · 미만 범위의 수를 세고, 버스 · 상자는 올림, 포장 · 지폐는 버림으로 생각해 두 단계로 풀어요.',
      typeTitles: const ['범위 안의 수 세기', '올림 · 버림 생활 문제', '요금 구간 · 어림한 수의 차'],
      seconds: 50,
      gen: g5RoundLv2,
      guideSource: g5RoundGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '어림해 특정 수가 되는 범위 · 역산',
      summary: '반올림 · 올림 · 버림해서 어떤 수가 되는 자연수의 범위를 구해 개수 · 합을 따지고, 두 범위의 공통 부분과 범위의 경계를 거꾸로 찾아요.',
      typeTitles: const ['어림해서 ○가 되는 수의 범위', '두 범위의 공통 부분 · 경계 역산', '어림한 합의 차'],
      seconds: 80,
      gen: g5RoundLv3,
      guideSource: g5RoundGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '어림 조건이 겹치는 범위 · 최소 비용',
      summary: '올림 · 버림 · 반올림 조건을 두 개 이상 만족하는 범위의 최댓값 · 최솟값 · 개수를 찾고, 두 번 어림한 수를 거꾸로 추론하고, 버스 대여 비용의 최솟값을 구해요.',
      typeTitles: const ['조건 두 개가 겹치는 범위', '두 번 어림 · 곱한 뒤 어림', '최소 비용 · 숫자 카드'],
      seconds: 100,
      gen: g5RoundLv4,
      guideSource: g5RoundGuideLv4,
    ),
  ],
);
