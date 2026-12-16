/// 중1 「작도와 합동」(대단원 `m1-construct`, 저장 기준 `중1-작도-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 삼각형의 세 변의 조건, 막대로 만드는 삼각형, 삼각형이 하나로 정해지는 조건, 〈보기〉(합동), 풀이 비교(변의 길이 범위).
/// - Lv 3 심화: 둘레가 정해진 삼각형의 개수, 이등변삼각형의 둘레, 합동인 삼각형의 대응, 〈보기〉(삼각형의 결정), 풀이 비교(둘레와 삼각형).
/// - Lv 4 최상위: 1 cm부터 n cm까지 막대로 만드는 삼각형, 문자가 있는 세 변의 조건, 둘레가 정해진 이등변삼각형, 〈보기〉(합동 조건), 풀이 비교(막대 세기).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_construct_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

bool _tri(int a, int b, int c) => a + b > c && b + c > a && c + a > b;

int _perimCount(int p) {
  var c = 0;
  for (var a = 1; a <= p; a++) {
    for (var b = a; b <= p; b++) {
      final cc = p - a - b;
      if (cc >= b && a + b > cc) c++;
    }
  }
  return c;
}

int _sticks(int n, {bool strict = true}) {
  var c = 0;
  for (var a = 1; a <= n; a++) {
    for (var b = a + 1; b <= n; b++) {
      for (var cc = b + 1; cc <= n; cc++) {
        if (strict ? a + b > cc : a + b >= cc) c++;
      }
    }
  }
  return c;
}

// ───────────────────────── 삼각형 결정 조건 글 ─────────────────────────

/// (글, 하나로 정해지는지). 변 AB · BC · CA, 각 A · B · C.
(String, bool) _cond(Random r, bool want) {
  final kind = want ? rnd(r, 0, 2) : rnd(r, 0, 3);
  switch (want ? kind : kind + 10) {
    case 0:
      final (a, b, c) = retry(() => (rnd(r, 3, 12), rnd(r, 3, 12), rnd(r, 3, 12)), ((int, int, int) v) => _tri(v.$1, v.$2, v.$3));
      return ('AB = $a cm, BC = $b cm, CA = $c cm', true);
    case 1:
      final pairs = [('AB', 'BC', 'B'), ('BC', 'CA', 'C'), ('CA', 'AB', 'A')];
      final (s1, s2, ang) = pick(r, pairs);
      return ('$s1 = ${rnd(r, 3, 12)} cm, $s2 = ${rnd(r, 3, 12)} cm, ∠$ang = ${rnd(r, 3, 15) * 10}°', true);
    case 2:
      final sides = [('AB', 'A', 'B'), ('BC', 'B', 'C'), ('CA', 'C', 'A')];
      final (sd, a1, a2) = pick(r, sides);
      final x = rnd(r, 3, 10) * 10, y = rnd(r, 2, 16 - x ~/ 10) * 10;
      return ('$sd = ${rnd(r, 3, 12)} cm, ∠$a1 = $x°, ∠$a2 = $y°', true);
    case 10:
      final (a, b) = (rnd(r, 2, 6), rnd(r, 2, 6));
      return ('AB = $a cm, BC = $b cm, CA = ${a + b + rnd(r, 0, 3)} cm', false);
    case 11:
      // 끼인각이 아닌 각: 그 각의 대변이 이웃변보다 짧아야 삼각형이 0개 또는 2개라서 하나로 정해지지 않는다.
      final bad = [('AB', 'BC', 'A'), ('CA', 'BC', 'A'), ('AB', 'CA', 'B'), ('BC', 'CA', 'B'), ('BC', 'AB', 'C'), ('CA', 'AB', 'C')];
      final (adjS, oppS, ang) = pick(r, bad);
      final adj = rnd(r, 5, 12), opp = rnd(r, 3, adj - 1), th = rnd(r, 2, 15) * 10;
      if (th == 30 && adj == 2 * opp) return _cond(r, want);
      final parts = r.nextBool() ? '$adjS = $adj cm, $oppS = $opp cm' : '$oppS = $opp cm, $adjS = $adj cm';
      return ('$parts, ∠$ang = $th°', false);
    case 12:
      final x = rnd(r, 3, 9) * 10, y = rnd(r, 2, 9) * 10;
      if (x + y >= 170) return _cond(r, want);
      return ('∠A = $x°, ∠B = $y°, ∠C = ${180 - x - y}°', false);
    default:
      final x = rnd(r, 10, 13) * 10, y = rnd(r, 8, 10) * 10;
      return ('AB = ${rnd(r, 3, 12)} cm, ∠A = $x°, ∠B = $y°', false);
  }
}


// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Side(Random r) {
  if (r.nextBool()) {
    final a = rnd(r, 3, 15), b = retry(() => rnd(r, 2, 15), (int v) => v != a);
    final lo = (a - b).abs(), hi = a + b;
    final ans = hi - lo - 1;
    return m1Num('세 변의 길이가 $a cm, $b cm, x cm인 삼각형이 만들어지도록 하는 자연수 x의 개수는?', ans,
        trig('삼각형이 되려면 「두 변의 차 < 나머지 한 변 < 두 변의 합」이라 $lo < x < ${m1Eul(hi)} 만족해야 해요. 그래서 x는 ${lo + 1}부터 ${hi - 1}까지 $ans개예요.',
            '가장 긴 변의 길이는 나머지 두 변의 길이의 합보다 작아야 해요.', '한 변이 다른 두 변을 돌아가는 길보다 길면 두 변이 만나지 못해서 삼각형이 닫히지 않아요.'));
  }
  final p = rnd(r, 1, 6), q = retry(() => rnd(r, 2, 12), (int v) => v > p);
  final ans = q - p + 1;
  return m1Num('세 변의 길이가 x cm, (x + $p) cm, (x + $q) cm인 삼각형이 만들어지도록 하는 자연수 x 중 가장 작은 값은?', ans,
      trig('가장 긴 변은 (x + $q) cm예요. x + (x + $p) > x + $q에서 x > ${q - p}이니 가장 작은 자연수는 ${yo(ans)}.', '가장 긴 변을 찾아 「나머지 두 변의 합 > 가장 긴 변」 하나만 확인하면 돼요.', '가장 긴 변이 나머지 두 변의 합보다 작으면 다른 두 조건은 저절로 성립해서 하나만 확인하면 돼요.'));
}

ElemAdvancedItem _lv2Sticks(Random r) {
  final k = r.nextBool() ? 4 : 5;
  final ls = pickDistinct(r, k, 2, 14);
  var cnt = 0;
  final ok = <String>[];
  for (var i = 0; i < k; i++) {
    for (var j = i + 1; j < k; j++) {
      for (var l = j + 1; l < k; l++) {
        if (_tri(ls[i], ls[j], ls[l])) {
          cnt++;
          ok.add('(${ls[i]}, ${ls[j]}, ${ls[l]})');
        }
      }
    }
  }
  return m1Num('길이가 ${ls.map((v) => '$v cm').join(', ')}인 막대 $k개 중 3개를 골라 만들 수 있는 삼각형의 개수는?', cnt,
      trig(cnt == 0 ? '어느 세 막대도 「작은 두 변의 합 > 가장 긴 변」을 만족하지 않아 0개예요.' : '「작은 두 변의 합 > 가장 긴 변」인 경우는 ${ok.join(', ')}의 $cnt개예요.',
          '세 막대를 작은 순으로 놓고 작은 두 개의 합이 가장 긴 것보다 큰지만 봐요.', '가장 긴 막대보다 짧은 두 막대는 각각 가장 긴 막대보다 짧으니, 작은 두 개의 합만 비교하면 충분해요.'));
}

String _sideName(String p, String q) => const {'AB', 'BC', 'CA'}.contains('$p$q') ? '$p$q' : '$q$p';

ElemAdvancedItem _lv2Determine(Random r) {
  final v = pick(r, const ['A', 'B', 'C']);
  final pq = ['A', 'B', 'C'].where((e) => e != v).toList();
  final (p, q) = (pq[0], pq[1]);
  final s1 = _sideName(v, p), s2 = _sideName(v, q), s3 = _sideName(p, q);
  final a = rnd(r, 3, 20), b = retry(() => rnd(r, 3, 20), (int w) => w != a);
  final want = r.nextBool(); // true: 하나로 정해지는 것 1개를 고른다
  final lo = (a - b).abs(), hi = a + b;
  // 끼인각이 아닌 각: 그 각과 마주 보는 변이 더 짧은 쪽만 쓴다.
  final nonInc = a > b ? p : q, adj = max(a, b), opp = min(a, b);
  String det() => r.nextBool() ? '∠$v = ${rnd(r, 2, 16) * 10}°' : '$s3 = ${rnd(r, lo + 1, hi - 1)} cm';
  String und() {
    if (r.nextBool()) {
      final th = retry(() => rnd(r, 2, 15) * 10, (int w) => !(w == 30 && adj == 2 * opp));
      return '∠$nonInc = $th°';
    }
    return '$s3 = ${r.nextBool() ? rnd(r, 1, lo) : rnd(r, hi, hi + 4)} cm';
  }

  final odd = want ? det() : und();
  final others = <String>{};
  while (others.length < 4) {
    final c = want ? und() : det();
    if (c != odd) others.add(c);
  }
  String why(String c) {
    if (c.startsWith('∠$v')) return '$c: $s1${m1Wa(s1).substring(s1.length)} $s2의 끼인각이라 하나로 정해져요.';
    if (c.startsWith('∠')) return '$c: 끼인각이 아니고 마주 보는 변($opp cm)이 더 짧아서 삼각형이 두 개 생기거나 생기지 않아요.';
    final w = int.parse(c.substring(5, c.length - 3));
    return w > lo && w < hi ? '$c: $lo < $w < $hi${m1Bat(hi) ? '이라서' : '라서'} 세 변으로 하나로 정해져요.' : '$c: $lo < $s3 < ${m1Eul(hi)} 만족하지 않아 삼각형이 되지 않아요.';
  }

  final all = [odd, ...others]..shuffle(r);
  return m1Choice(r, '△ABC에서 $s1 = $a cm, $s2 = $b cm일 때, 다음 중 한 가지 조건을 더 주면 △ABC가 하나로 ${want ? '정해지는' : '정해지지 않는'} 것은?', odd, others,
      trig(all.map(why).join('\n'), '두 변이 주어지면 그 끼인각이나 삼각형의 조건을 만족하는 나머지 한 변이 있어야 하나로 정해져요.', '세 변, 두 변과 끼인각, 한 변과 양 끝 각이 주어지면 작도할 때 선택의 여지가 없어서 삼각형이 하나로 정해져요.'));
}

const List<String> _congT = [
  '세 변의 길이가 각각 같은 두 삼각형은 합동이다.',
  '두 변의 길이와 그 끼인각의 크기가 각각 같은 두 삼각형은 합동이다.',
  '한 변의 길이와 그 양 끝 각의 크기가 각각 같은 두 삼각형은 합동이다.',
  '합동인 두 도형의 넓이는 같다.',
  '둘레의 길이가 같은 두 정삼각형은 합동이다.',
  '넓이가 같은 두 정사각형은 합동이다.',
];
const List<String> _congF = [
  '세 각의 크기가 각각 같은 두 삼각형은 합동이다.',
  '두 변의 길이와 한 각의 크기가 각각 같은 두 삼각형은 항상 합동이다.',
  '넓이가 같은 두 삼각형은 합동이다.',
  '넓이가 같은 두 직사각형은 합동이다.',
  '둘레의 길이가 같은 두 직사각형은 합동이다.',
  '한 변의 길이가 같은 두 이등변삼각형은 합동이다.',
];

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) => (text: pick(r, t ? _congT.sublist(0, 3) : _congF.sublist(0, 2)), truth: t, why: t ? '삼각형의 합동 조건이에요.' : '세 각만 같거나 끼인각이 아니면 크기 · 모양이 하나로 정해지지 않아요.'),
    (t) => (text: pick(r, t ? _congT.sublist(3) : _congF.sublist(2)), truth: t, why: t ? '합동이면 넓이 · 둘레가 같고, 정다각형은 한 변의 길이만 같으면 합동이에요.' : '넓이 · 둘레가 같아도 모양이 다를 수 있어요.'),
    (t) {
      final (a, b, c) = retry(() => (rnd(r, 2, 12), rnd(r, 2, 12), rnd(r, 2, 15)), ((int, int, int) v) => _tri(v.$1, v.$2, v.$3) == t && v.$1 < v.$2);
      final big = [a, b, c].reduce(max);
      return (text: '세 변의 길이가 $a cm, $b cm, $c cm인 삼각형을 만들 수 있다.', truth: t,
          why: '가장 긴 변 $big cm와 나머지 두 변의 합 ${a + b + c - big} cm를 비교하면 ${t ? '삼각형이 돼요' : '삼각형이 되지 않아요'}.');
    },
  ];
  return m1Hap('삼각형과 합동에 대하여', m1HapStmts(r, makers), '합동 조건 세 가지(세 변, 두 변과 끼인각, 한 변과 양 끝 각)를 정확히 기억해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 3, 15), b = retry(() => rnd(r, 2, 15), (int v) => v < a);
  final ans = 2 * b - 1;
  final good1 = '두 변의 차 < x < 두 변의 합이므로 ${a - b} < x < ${a + b}이고 자연수 x는 ${a - b + 1}부터 ${a + b - 1}까지 $ans개이다. 따라서 답은 $ans이다.';
  final good2 = 'x cm인 변이 가장 길 때 x < ${a + b}, 길이가 $a cm인 변이 가장 길 때 ${a - b} < x이므로 x는 $ans개이다. 따라서 답은 $ans이다.';
  final bad = '두 변의 차 ≤ x ≤ 두 변의 합이므로 자연수 x는 ${a - b}부터 ${a + b}까지 ${ans + 2}개이다. 따라서 답은 ${ans + 2}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('세 변의 길이가 $a cm, $b cm, x cm인 삼각형이 만들어지도록 하는 자연수 x의 개수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $ans개예요.' : '등호가 성립하면 세 변이 한 직선 위에 놓여 삼각형이 되지 않아요. 바른 답은 $ans개예요.',
          '삼각형의 변의 조건에는 등호가 없어요.', '두 변의 합이 나머지 변과 같으면 세 점이 한 직선 위에 놓여 납작해지니 삼각형이 아니에요.'));
}

ElemAdvancedItem m1ConstructLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Side(r),
      1 => _lv2Sticks(r),
      2 => _lv2Determine(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Perim(Random r) {
  final p = rnd(r, 7, 30);
  final c = _perimCount(p);
  final list = <String>[];
  for (var a = 1; a <= p; a++) {
    for (var b = a; b <= p; b++) {
      final cc = p - a - b;
      if (cc >= b && a + b > cc) list.add('($a, $b, $cc)');
    }
  }
  return m1Num('합동인 삼각형은 한 가지로 셀 때, 세 변의 길이가 모두 자연수이고 둘레의 길이가 $p인 삼각형의 개수는?', c,
      trig('a ≤ b ≤ c라 하면 가장 긴 변 c는 둘레의 절반 ${qs(qn(p, 2))}보다 작아야 해요. 조건을 만족하는 것은 ${list.join(', ')}의 $c개예요.',
          '가장 긴 변 < 둘레의 절반이에요. 가장 긴 변부터 정해 나머지를 나눠요.', '가장 긴 변 c는 c < a + b이고, 양변에 c를 더하면 2c < (둘레)라서 둘레의 절반보다 작아요.'));
}

ElemAdvancedItem _lv3Iso(Random r) {
  final a = rnd(r, 2, 15), b = retry(() => rnd(r, 2, 20), (int v) => v != a);
  final perims = <int>[if (2 * a > b) 2 * a + b, if (2 * b > a) 2 * b + a];
  final ans = perims.fold(0, (s, v) => s + v);
  String cs(int x, int y) => 2 * x > y ? '세 변이 $x, $x, $y일 때 삼각형이 되고 둘레는 ${2 * x + y} cm' : '세 변이 $x, $x, $y일 때 $x + $x ≤ $y${m1Bat(y) ? '이라서' : '라서'} 삼각형이 되지 않고';
  return m1Num('이등변삼각형의 두 변의 길이가 $a cm, $b cm일 때, 이 삼각형의 둘레의 길이가 될 수 있는 값을 모두 더하면 몇 cm인가?', ans,
      trig('${cs(a, b)}, ${yo(cs(b, a))}. 그래서 가능한 둘레의 합은 $ans cm예요.'.replaceAll('않고예요', '않아요'),
          '이등변삼각형은 어느 변이 두 번 쓰이는지 두 경우로 나누고, 각각 삼각형이 되는지 확인해요.', '같은 두 변이 어느 쪽인지 문제에서 정해 주지 않았으니 두 경우가 모두 가능하고, 각 경우마다 삼각형이 되는지 따로 확인해야 해요.'));
}

ElemAdvancedItem _lv3Cong(Random r) {
  final a = rnd(r, 3, 9) * 10, b = rnd(r, 3, 9) * 10;
  if (a + b >= 170) return _lv3Cong(r);
  final c = 180 - a - b;
  final ab = rnd(r, 3, 12), bc = rnd(r, 3, 12);
  switch (rnd(r, 0, 2)) {
    case 0:
      return m1Num('△ABC ≡ △DEF이고 ∠A = $a°, ∠E = $b°일 때, ∠F의 크기는 몇 도인가?', c,
          trig('합동인 도형에서 대응각의 크기는 같아요. ∠B = ∠E = $b°라 ∠C = 180° − $a° − $b° = $c°이고, ∠F = ∠C = $c°예요.', '△ABC ≡ △DEF는 A ↔ D, B ↔ E, C ↔ F로 차례대로 대응해요.', '합동인 두 도형은 완전히 포개지므로 대응하는 변의 길이와 각의 크기가 각각 같아요.'));
    case 1:
      return m1Num('△ABC ≡ △FDE이고 AB = $ab cm, BC = $bc cm일 때, 변 DE의 길이는 몇 cm인가?', bc,
          trig('A ↔ F, B ↔ D, C ↔ E로 대응하니 변 DE는 변 BC에 대응해요. 그래서 DE = $bc cm예요.', '합동 기호에 쓴 꼭짓점의 순서가 곧 대응 순서예요.', '합동 기호는 대응하는 꼭짓점을 같은 순서로 쓰는 약속이라 그림 모양보다 글자 순서를 따라가요.'));
    default:
      return m1Num('△ABC ≡ △EFD이고 ∠A = $a°, ∠B = $b°일 때, ∠D의 크기는 몇 도인가?', c,
          trig('A ↔ E, B ↔ F, C ↔ D로 대응해요. ∠D = ∠C = 180° − $a° − $b° = $c°예요.', '합동 기호에 쓴 꼭짓점의 순서가 곧 대응 순서예요.', '합동 기호는 대응하는 꼭짓점을 같은 순서로 쓰는 약속이라 그림 모양보다 글자 순서를 따라가요.'));
  }
}

ElemAdvancedItem _lv3Hap(Random r) {
  final used = <String>{};
  HapStmt mk(bool t) {
    final c = retry(() => _cond(r, t), ((String, bool) v) => !used.contains(v.$1));
    used.add(c.$1);
    return (text: '${c.$1}이면 △ABC가 하나로 정해진다.', truth: c.$2, why: c.$2 ? '합동 조건 중 하나에 해당해서 하나로 정해져요.' : '세 변의 조건이 맞지 않거나, 끼인각이 아니거나, 각만 주어져서 하나로 정해지지 않아요.');
  }

  return m1Hap('△ABC에 대하여', m1HapStmts(r, [mk, mk, mk, mk]), '주어진 각이 두 변의 「끼인각」인지, 한 변의 「양 끝 각」인지 꼭짓점 이름으로 확인해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final p = rnd(r, 9, 24);
  final c = _perimCount(p);
  var deg = 0;
  for (var a = 1; a <= p; a++) {
    for (var b = a; b <= p; b++) {
      final cc = p - a - b;
      if (cc >= b && a + b >= cc) deg++;
    }
  }
  if (deg == c) return _lv3Compare(r);
  final good1 = '가장 긴 변의 길이 c는 둘레의 절반인 ${qs(qn(p, 2))}보다 작고 ${(p + 2) ~/ 3} 이상이어야 하므로, c마다 나머지 두 변을 나누어 세면 $c개이다. 따라서 답은 $c이다.';
  final good2 = 'a ≤ b ≤ c이고 a + b > c인 세 자연수 a, b, c를 a부터 차례로 늘어놓아 세면 $c개이다. 따라서 답은 $c이다.';
  final bad = 'a ≤ b ≤ c이고 a + b ≥ c인 세 자연수 a, b, c를 세면 $deg개이다. 따라서 답은 $deg이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('합동인 삼각형은 한 가지로 셀 때, 세 변의 길이가 모두 자연수이고 둘레의 길이가 $p인 삼각형의 개수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$c',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $c개예요.' : 'a + b = c이면 삼각형이 아니라 선분이 돼요. 바른 답은 $c개예요.', '「가장 긴 변 < 둘레의 절반」을 먼저 써서 범위를 좁혀요.', '가장 긴 변이 둘레의 절반 이상이면 나머지 두 변의 합이 그보다 작거나 같아져서 삼각형이 될 수 없어요.'));
}

ElemAdvancedItem m1ConstructLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Perim(r),
      1 => _lv3Iso(r),
      2 => _lv3Cong(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Sticks(Random r) {
  final n = rnd(r, 5, 11);
  final ans = _sticks(n);
  return m1Num('길이가 1 cm, 2 cm, 3 cm, …, $n cm인 막대가 하나씩 있다. 이 중 서로 다른 3개를 골라 만들 수 있는 삼각형의 개수는?', ans,
      trig('가장 긴 막대를 c로 정하고 나머지 두 막대 a < b가 a + b > c를 만족하는 경우를 c = 4부터 $n까지 차례로 세면 모두 $ans개예요.', '가장 긴 변을 고정하면 나머지 두 변의 조건이 하나로 줄어요.', '가장 긴 막대를 정해 두면 「a + b > c」 하나만 남아서 겹치거나 빠뜨리지 않고 셀 수 있어요.'));
}

ElemAdvancedItem _lv4XRange(Random r) {
  final a = rnd(r, 6, 20), b = retry(() => rnd(r, 3, 20), (int v) => v < a && a - v >= 2);
  final k = pick<int>(r, const [-3, -1, 1, 3]);
  var lo = 1000, hi = 0, cnt = 0;
  for (var x = 1; x <= 200; x++) {
    final c = 2 * x + k;
    if (c > 0 && _tri(a, b, c)) {
      cnt++;
      lo = min(lo, x);
      hi = max(hi, x);
    }
  }
  if (cnt == 0) return _lv4XRange(r);
  final side = lin(2, k);
  return m1Num('세 변의 길이가 $a cm, $b cm, ($side) cm인 삼각형이 만들어지도록 하는 자연수 x의 개수는?', cnt,
      trig('${a - b} < $side < ${m1Eul(a + b)} 풀면 ${qs(qn(a - b - k, 2))} < x < ${yo(qs(qn(a + b - k, 2)))}. 이를 만족하는 자연수 x는 $lo부터 $hi까지 $cnt개예요.',
          '「두 변의 차 < 나머지 한 변 < 두 변의 합」에 문자식을 넣어 x의 범위를 구해요.', '이 부등식은 어느 변이 가장 길어도 세 조건을 모두 담고 있어서 경우를 나누지 않아도 돼요.'));
}

ElemAdvancedItem _lv4IsoPerim(Random r) {
  final p = rnd(r, 8, 40);
  final list = <String>[];
  for (var a = 1; 2 * a < p; a++) {
    final b = p - 2 * a;
    if (b >= 1 && b < 2 * a) list.add('($a, $a, $b)');
  }
  return m1Num('정삼각형도 이등변삼각형으로 셀 때, 둘레의 길이가 $p cm이고 세 변의 길이가 모두 자연수인 이등변삼각형의 개수는?', list.length,
      trig('같은 두 변을 a cm, 나머지 변을 b cm라 하면 2a + b = $p, b < 2a예요. 가능한 것은 ${list.join(', ')}의 ${list.length}개예요.', '이등변삼각형은 같은 두 변 a를 정하면 나머지 변이 정해져요. b < 2a만 확인해요.', '같은 두 변이 있으면 a + b > a는 늘 성립해서 a + a > b 하나만 확인하면 돼요.'));
}

/// 합동 판단: 두 삼각형 ABC, DEF의 대응 조건 목록으로 합동이 보장되는지.
const List<(String, bool, String)> _congConds = [
  ('AB = DE, BC = EF, CA = FD', true, '세 변이 같아 합동이에요'),
  ('AB = DE, BC = EF, ∠B = ∠E', true, '두 변과 그 끼인각이 같아 합동이에요'),
  ('BC = EF, CA = FD, ∠C = ∠F', true, '두 변과 그 끼인각이 같아 합동이에요'),
  ('AB = DE, ∠A = ∠D, ∠B = ∠E', true, '한 변과 그 양 끝 각이 같아 합동이에요'),
  ('BC = EF, ∠B = ∠E, ∠C = ∠F', true, '한 변과 그 양 끝 각이 같아 합동이에요'),
  ('AB = DE, ∠B = ∠E, ∠C = ∠F', true, '나머지 한 각 ∠A = ∠D도 같아져서 한 변과 그 양 끝 각이 같아 합동이에요'),
  ('AB = DE, BC = EF, ∠A = ∠D', false, '∠A는 두 변의 끼인각이 아니라 합동이라고 할 수 없어요'),
  ('BC = EF, CA = FD, ∠B = ∠E', false, '∠B는 두 변의 끼인각이 아니라 합동이라고 할 수 없어요'),
  ('∠A = ∠D, ∠B = ∠E, ∠C = ∠F', false, '세 각만 같으면 크기가 다를 수 있어요'),
  ('AB = DE, BC = FD, ∠B = ∠E', false, '대응하는 변이 아니라서(BC와 FD) 합동이라고 할 수 없어요'),
  ('AB = EF, BC = DE, CA = FD', false, '대응 순서가 맞지 않아서 △ABC ≡ △DEF라고 할 수 없어요'),
];

ElemAdvancedItem _lv4Hap(Random r) {
  final used = <String>{};
  HapStmt mk(bool t) {
    final c = retry(() => pick(r, _congConds.where((e) => e.$2 == t).toList()), ((String, bool, String) v) => !used.contains(v.$1));
    used.add(c.$1);
    return (text: '${c.$1}이면 △ABC ≡ △DEF이다.', truth: t, why: '${c.$3}.');
  }

  return m1Hap('△ABC와 △DEF에 대하여', m1HapStmts(r, [mk, mk, mk, mk]), '대응하는 꼭짓점의 순서(A ↔ D, B ↔ E, C ↔ F)를 먼저 맞춘 뒤 합동 조건을 확인해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final n = rnd(r, 5, 11);
  final ans = _sticks(n), bad = _sticks(n, strict: false);
  final good1 = '가장 긴 막대를 c cm로 정하고 a + b > c인 a < b를 c마다 세어 더하면 $ans개이다. 따라서 답은 $ans이다.';
  final good2 = '서로 다른 세 막대를 고르는 모든 경우에서 a + b ≤ c인 경우를 빼면 $ans개이다. 따라서 답은 $ans이다.';
  final badS = '가장 긴 막대를 c cm로 정하고 a + b ≥ c인 a < b를 c마다 세어 더하면 $bad개이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('길이가 1 cm, 2 cm, 3 cm, …, $n cm인 막대가 하나씩 있다. 이 중 서로 다른 3개를 골라 만들 수 있는 삼각형의 개수는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $ans개예요.' : 'a + b = c인 세 막대는 삼각형을 만들지 못해요. 바른 답은 $ans개예요.', '삼각형의 변의 조건은 항상 「>」예요. 등호인 경우를 빼야 해요.', '등호가 되는 경우는 세 꼭짓점이 한 직선 위에 놓여서 삼각형이 아니니 꼭 빼야 해요.'));
}

ElemAdvancedItem m1ConstructLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Sticks(r),
      1 => _lv4XRange(r),
      2 => _lv4IsoPerim(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1ConstructLadder = ElemAdvancedLadder(
  unitId: 'm1-construct',
  treeId: '중1-작도-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '세 변의 조건 · 막대로 만드는 삼각형 · 삼각형의 결정',
      summary: '삼각형이 되는 세 변의 조건을 쓰고, 막대로 만들 수 있는 삼각형을 세고, 삼각형이 하나로 정해지는 조건을 판단해요.',
      typeTitles: const ['세 변의 조건', '막대와 삼각형', '삼각형의 결정', '〈보기〉 합동', '풀이 1 vs 풀이 2'],
      seconds: 75,
      gen: m1ConstructLv2,
      guideSource: m1ConstructGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '둘레가 정해진 삼각형 · 이등변삼각형 · 합동의 대응',
      summary: '둘레가 정해진 삼각형을 빠짐없이 세고, 이등변삼각형의 두 경우를 따지고, 합동 기호의 대응 순서로 변과 각을 찾아요.',
      typeTitles: const ['둘레와 삼각형의 개수', '이등변삼각형의 둘레', '합동의 대응', '〈보기〉 삼각형의 결정', '풀이 1 vs 풀이 2'],
      seconds: 95,
      gen: m1ConstructLv3,
      guideSource: m1ConstructGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '막대 세기 · 문자가 있는 변의 조건 · 합동 조건 판단',
      summary: '1 cm부터 n cm까지의 막대로 만드는 삼각형을 세고, 문자가 있는 세 변의 조건을 모두 세우고, 대응을 맞춰 합동 조건을 판단해요.',
      typeTitles: const ['막대로 만드는 삼각형', '문자가 있는 세 변', '둘레와 이등변삼각형', '〈보기〉 합동 조건', '풀이 1 vs 풀이 2'],
      seconds: 115,
      gen: m1ConstructLv4,
      guideSource: m1ConstructGuideLv4,
    ),
  ],
);
