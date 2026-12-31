/// 중2 「삼각형의 성질」(대단원 `m2-triangle`, 저장 기준 `중2-삼각형-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 이등변삼각형의 외각, 외심과 각, 내심과 ∠BIC, 〈보기〉(이등변 · 외심 · 내심), 풀이 비교(∠BIC).
/// - Lv 3 심화: 직각삼각형의 외심, 직각삼각형의 내접원, 이등변삼각형이 이어진 각, 〈보기〉(직각삼각형의 합동 · 외심 · 내심), 풀이 비교(내접원의 반지름).
/// - Lv 4 최상위: ∠BOC와 ∠BIC의 차, 내접원의 접선의 길이, ∠OAI, 〈보기〉(외심과 내심), 풀이 비교(∠BIC를 잘못 쓴 경우).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_triangle_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _ans(Random r, String prompt, Q v, String exp) =>
    m1QAns(r, prompt, v, [qadd(v, qn(1)), qsub(v, (1, 2)), qmul(v, qn(2)), qadd(v, (1, 2)), qadd(v, qn(2))], exp);

/// 피타고라스 수(빗변이 마지막).
const List<(int, int, int)> _triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (20, 21, 29), (9, 40, 41)];

(int, int, int) _rightTri(Random r) {
  final t = pick(r, _triples), k = t.$3 > 20 ? 1 : rnd(r, 1, 3);
  return r.nextBool() ? (t.$1 * k, t.$2 * k, t.$3 * k) : (t.$2 * k, t.$1 * k, t.$3 * k);
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Ext(Random r) {
  final a = rnd(r, 10, 85) * 2;
  if (a >= 180) return _lv2Ext(r);
  final base = (180 - a) ~/ 2, ans = 180 - base;
  return m1Num('AB = AC인 이등변삼각형 ABC에서 ∠A = $a°이고 변 BC의 C 쪽 연장선 위에 점 D를 잡을 때, ∠ACD의 크기는 몇 도인가?', ans,
      trig('두 밑각은 같아서 ∠ACB = (180° − $a°) ÷ 2 = $base°예요. ∠ACD는 ∠ACB의 이웃한 외각이라 180° − $base° = $ans°예요.', '이등변삼각형은 두 밑각이 같고, 외각은 이웃하지 않는 두 내각의 합이에요.', '이등변삼각형은 꼭지각의 이등분선으로 접으면 포개져서 두 밑각이 같고, 외각은 이웃한 내각과 합이 180°라서 나머지 두 내각의 합과 같아요.'));
}

ElemAdvancedItem _lv2Circ(Random r) {
  final p = rnd(r, 10, 60), q = rnd(r, 10, 79 - p), ans = 90 - p - q;
  return m1Num('예각삼각형 ABC의 외심을 O라 하고 ∠OAB = $p°, ∠OBC = $q°일 때, ∠OCA의 크기는 몇 도인가?', ans,
      trig('예각삼각형의 외심 O는 내부에 있고 OA = OB = OC라서 세 이등변삼각형으로 나뉘어요. 그래서 2(∠OAB + ∠OBC + ∠OCA) = 180°이고 ∠OCA = 90° − $p° − $q° = $ans°예요.',
          '외심 O에서 세 꼭짓점까지 거리가 같아 세 이등변삼각형으로 나뉘어요.', '외심은 세 변의 수직이등분선의 교점이라 세 꼭짓점에서 거리가 같아요. 그래서 반지름 두 개씩으로 이등변삼각형 세 개가 생겨요.'));
}

ElemAdvancedItem _lv2Inc(Random r) {
  final a = rnd(r, 10, 80) * 2;
  final bic = 90 + a ~/ 2;
  if (r.nextBool()) {
    return m1Num('점 I가 △ABC의 내심이고 ∠A = $a°일 때, ∠BIC의 크기는 몇 도인가?', bic,
        trig('∠IBC + ∠ICB = (∠B + ∠C) ÷ 2 = (180° − $a°) ÷ 2 = ${(180 - a) ~/ 2}°예요. 그래서 ∠BIC = 180° − ${(180 - a) ~/ 2}° = $bic°예요.', '내심이면 ∠BIC = 90° + ∠A ÷ 2예요.', '내심은 세 각의 이등분선의 교점이라 ∠IBC + ∠ICB = (180° − ∠A) ÷ 2이고, 180°에서 빼면 90° + ∠A ÷ 2예요.'));
  }
  return m1Num('점 I가 △ABC의 내심이고 ∠BIC = $bic°일 때, ∠A의 크기는 몇 도인가?', a,
      trig('∠BIC = 90° + ∠A ÷ 2라서 ∠A ÷ 2 = $bic° − 90° = ${a ~/ 2}°이고 ∠A = $a°예요.', '내심이면 ∠BIC = 90° + ∠A ÷ 2를 거꾸로 써요.', '∠BIC와 ∠A 사이의 관계식은 등식이라서, ∠BIC를 알면 거꾸로 ∠A를 구할 수 있어요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final a = rnd(r, 10, 80) * 2, b = (180 - a) ~/ 2;
      final shown = t ? b : b + pick<int>(r, const [5, 10, -5]);
      return (text: 'AB = AC이고 ∠A = $a°인 △ABC에서 ∠C = $shown°이다.', truth: t, why: '두 밑각이 같아 ∠C = (180° − $a°) ÷ 2 = $b°예요');
    },
    (t) {
      final a = rnd(r, 20, 85), v = 2 * a;
      final shown = t ? v : pick<int>(r, [a, v + 10, v + 20]);
      return (text: '예각삼각형 ABC의 외심 O에 대하여 ∠A = $a°이면 ∠BOC = $shown°이다.', truth: t, why: '외심에서 ∠BOC = 2∠A = $v°예요');
    },
    (t) {
      final a = rnd(r, 10, 80) * 2, v = 90 + a ~/ 2;
      final shown = t ? v : pick<int>(r, [2 * a == v ? v + 10 : 2 * a, 90 + a, v + 5]);
      return (text: '△ABC의 내심 I에 대하여 ∠A = $a°이면 ∠BIC = $shown°이다.', truth: t, why: '내심에서 ∠BIC = 90° + ∠A ÷ 2 = $v°예요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '이등변삼각형은 밑각, 외심은 ∠BOC = 2∠A, 내심은 ∠BIC = 90° + ∠A ÷ 2예요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 10, 80) * 2, half = (180 - a) ~/ 2, good = 90 + a ~/ 2, bad = 2 * a;
  if (good == bad) return _lv2Compare(r);
  final good1 = '∠IBC + ∠ICB = (180° − $a°) ÷ 2 = $half°이므로 ∠BIC = 180° − $half° = $good°이다. 따라서 답은 $good°이다.';
  final good2 = '내심에서 ∠BIC = 90° + ∠A ÷ 2이므로 90° + ${a ~/ 2}° = $good°이다. 따라서 답은 $good°이다.';
  final badS = '∠BIC는 ∠A의 2배이므로 2 × $a° = $bad°이다. 따라서 답은 $bad°이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('점 I가 △ABC의 내심이고 ∠A = $a°일 때, ∠BIC의 크기는 몇 도인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$good°',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $good°예요.' : '∠BOC = 2∠A는 외심일 때의 성질이에요. 내심이면 ∠BIC = 90° + ∠A ÷ 2라서 바른 답은 $good°예요.',
          '외심과 내심의 각 공식을 섞지 않아요.', '외심은 ∠BOC = 2∠A, 내심은 ∠BIC = 90° + ∠A ÷ 2로 만들어지는 원리가 달라서 섞으면 틀려요.'));
}

ElemAdvancedItem m2TriangleLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Ext(r),
      1 => _lv2Circ(r),
      2 => _lv2Inc(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3RightCirc(Random r) {
  if (r.nextBool()) {
    final a = rnd(r, 10, 80);
    return m1Num('∠B = 90°인 직각삼각형 ABC의 외심을 O라 하자. ∠A = $a°일 때, ∠BOC의 크기는 몇 도인가?', 2 * a,
        trig('직각삼각형의 외심은 빗변 AC의 중점이라 OA = OB예요. ∠OBA = ∠A = $a°이고 ∠BOC는 △OAB의 외각이라 $a° + $a° = ${2 * a}°예요.', '직각삼각형의 외심은 빗변의 중점이에요.', '직각삼각형은 직사각형을 대각선으로 반 자른 모양이고, 직사각형의 대각선은 같은 길이로 서로를 이등분해서 빗변의 중점이 외심이에요.'));
  }
  final (p, q, c) = _rightTri(r);
  final area = qn(p * q, 4);
  return _ans(r, '∠A = 90°인 직각삼각형 ABC에서 AB = $p cm, AC = $q cm, BC = $c cm일 때, 외심을 O라 하면 △OAB의 넓이는 몇 cm²인가?', area,
      trig('외심 O는 빗변 BC의 중점이에요. 중선은 넓이를 반으로 나누어서 △OAB = {1/2} × △ABC = {1/2} × {1/2} × $p × $q = ${yo(qs(area))}.', '직각삼각형의 외심은 빗변의 중점이고, 중선은 삼각형의 넓이를 이등분해요.', '외심이 빗변의 중점이라 꼭짓점에서 외심까지 이은 선분이 중선이 되고, 중선은 밑변을 반으로 나눠 넓이를 이등분해요.'));
}

ElemAdvancedItem _lv3InR(Random r) {
  final (a, b, c) = _rightTri(r);
  final rr = (a + b - c) ~/ 2;
  return m1Num('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, CA = $b cm, AB = $c cm일 때, 내접원의 반지름의 길이는 몇 cm인가?', rr,
      trig('넓이로 보면 {1/2} × $a × $b = {1/2} × r × ($a + $b + $c)라서 r = ${yo(rr)}. 접선의 길이로 봐도 ($a − r) + ($b − r) = $c에서 같은 값이 나와요.',
          '내접원의 반지름은 넓이 = {1/2} × r × (둘레)로 구해요.', '내심과 세 꼭짓점을 이으면 높이가 모두 r인 삼각형 세 개로 나뉘어서 넓이의 합이 {1/2} × r × (세 변의 합)이에요.'));
}

ElemAdvancedItem _lv3Chain(Random r) {
  final x = rnd(r, 10, 44);
  final askA = r.nextBool();
  final ans = askA ? 2 * x : 180 - 3 * x;
  return m1Num('△ABC의 변 AC 위의 점 D에 대하여 BA = BD = DC이고 ∠C = $x°일 때, ${askA ? '∠A' : '∠ABC'}의 크기는 몇 도인가?', ans,
      trig('DB = DC라서 ∠DBC = ∠C = $x°이고, ∠BDA는 △DBC의 외각이라 ${2 * x}°예요. BA = BD라서 ∠A = ∠BDA = ${2 * x}°예요.${askA ? '' : ' 그래서 ∠ABC = 180° − ${2 * x}° − $x° = ${180 - 3 * x}°예요.'}',
          '이등변삼각형이 이어지면 밑각과 외각을 차례로 옮겨 적어요.', '이등변삼각형의 밑각이 같고, 삼각형의 외각은 이웃하지 않는 두 내각의 합이라서 한 각을 x로 두면 다음 각이 2x처럼 차례로 정해져요.'));
}

const List<(String, bool)> _rhConds = [
  ('AB = DE, ∠A = ∠D', true),
  ('AB = DE, BC = EF', true),
  ('AB = DE, ∠B = ∠E', true),
  ('AB = DE, AC = DF', true),
  ('∠A = ∠D, ∠B = ∠E', false),
  ('AB = DE', false),
  ('∠A = ∠D', false),
];

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final c = pick(r, [for (final e in _rhConds) if (e.$2 == t) e.$1]);
      return (text: '∠C = ∠F = 90°인 두 직각삼각형 ABC, DEF에서 $c이면 두 삼각형은 합동이다.', truth: t,
          why: t ? '빗변과 한 예각(RHA) 또는 빗변과 다른 한 변(RHS)이 같아 합동이에요' : '빗변과 함께 한 변이나 한 예각이 같아야 합동이에요');
    },
    (t) {
      final c = rnd(r, 3, 15) * 2, v = c ~/ 2;
      final shown = t ? v : c;
      return (text: '∠C = 90°이고 AB = $c cm인 직각삼각형 ABC의 외접원의 반지름의 길이는 $shown cm이다.', truth: t, why: '외심은 빗변의 중점이라 반지름은 빗변의 절반인 $v cm예요');
    },
    (t) {
      final ok = ['△ABC의 외심 O에 대하여 OA = OB = OC이다.', '△ABC의 내심 I에서 세 변까지의 거리는 모두 같다.'];
      final no = ['△ABC의 내심 I에 대하여 IA = IB = IC이다.', '△ABC의 외심 O에서 세 변까지의 거리는 모두 같다.'];
      return (text: pick(r, t ? ok : no), truth: t, why: '외심은 세 꼭짓점에서, 내심은 세 변에서 같은 거리에 있어요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '직각삼각형의 합동은 RHA · RHS, 외심은 꼭짓점, 내심은 변까지의 거리가 같아요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (a, b, c) = _rightTri(r);
  final good = (a + b - c) ~/ 2, bad = simp(a * b, 2 * (a + b + c));
  if (qeq(bad, qn(good))) return _lv3Compare(r);
  final good1 = '넓이에서 {1/2} × $a × $b = {1/2} × r × ${a + b + c}이므로 r = $good이다. 따라서 답은 $good이다.';
  final good2 = '접선의 길이가 같으므로 ($a − r) + ($b − r) = $c, r = $good이다. 따라서 답은 $good이다.';
  final badS = '넓이 = r × (둘레)이므로 r = ${a * b ~/ 2} ÷ ${a + b + c} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, CA = $b cm, AB = $c cm일 때, 내접원의 반지름의 길이는 몇 cm인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2,
      '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : '내심으로 세 삼각형을 나누면 넓이 = {1/2} × r × (둘레)예요. {1/2}을 빠뜨리면 안 돼요. 바른 답은 ${yo(good)}.',
          '삼각형의 넓이 = {1/2} × r × (세 변의 길이의 합)이에요.', '내심에서 세 변까지의 거리가 모두 r이라 세 삼각형의 넓이를 더하면 {1/2} × r × (세 변의 합)이 전체 넓이예요.'));
}

ElemAdvancedItem m2TriangleLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3RightCirc(r),
      1 => _lv3InR(r),
      2 => _lv3Chain(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

int _diff(int a) => (3 * a ~/ 2 - 90).abs();

ElemAdvancedItem _lv4Diff(Random r) {
  final a = retry(() => rnd(r, 10, 44) * 2, (int v) => v != 60);
  final o = 2 * a, i = 90 + a ~/ 2, d = _diff(a);
  return m1Num('예각삼각형 ABC의 외심을 O, 내심을 I라 하자. ∠A = $a°일 때, ∠BOC와 ∠BIC의 크기의 차는 몇 도인가?', d,
      trig('외심에서 ∠BOC = 2∠A = $o°이고, 내심에서 ∠BIC = 90° + ∠A ÷ 2 = $i°예요. 차는 $d°예요.', '같은 ∠A로 ∠BOC와 ∠BIC를 각각 나타내요.', '두 공식이 모두 ∠A 하나로 정해지니, ∠A를 먼저 알면 ∠BOC와 ∠BIC를 함께 구할 수 있어요.'));
}

(int, int, int) _sides(Random r) => retry(() {
      final a = rnd(r, 4, 15), b = rnd(r, 4, 15), c = rnd(r, 4, 15);
      return (a, b, c);
    }, ((int, int, int) v) => (v.$1 + v.$2 + v.$3).isEven && v.$1 < v.$2 + v.$3 && v.$2 < v.$1 + v.$3 && v.$3 < v.$1 + v.$2 && {v.$1, v.$2, v.$3}.length == 3);

ElemAdvancedItem _lv4Tan(Random r) {
  final (a, b, c) = _sides(r);
  final askAD = r.nextBool();
  final ans = askAD ? (b + c - a) ~/ 2 : (a + c - b) ~/ 2;
  return m1Num('△ABC의 내접원이 세 변 AB, BC, CA와 만나는 점을 각각 D, E, F라 하자. AB = $c cm, BC = $a cm, CA = $b cm일 때, ${askAD ? 'AD' : 'BE'}의 길이는 몇 cm인가?', ans,
      trig('한 점에서 원에 그은 두 접선의 길이는 같아서 AD = AF, BD = BE, CE = CF예요. ${askAD ? 'AD = (AB + CA − BC) ÷ 2 = ($c + $b − $a) ÷ 2' : 'BE = (AB + BC − CA) ÷ 2 = ($c + $a − $b) ÷ 2'} = $ans cm예요.',
          '원 밖의 한 점에서 그은 두 접선의 길이는 같아요.', '중심과 이으면 반지름과 접선이 수직인 직각삼각형 두 개가 빗변을 함께 쓰고 반지름이 같아 RHS 합동이라 두 접선의 길이가 같아요.'));
}

ElemAdvancedItem _lv4OAI(Random r) {
  final (b, c) = retry(() {
    final b = rnd(r, 46, 88), c = rnd(r, 46, 88);
    return (b, c);
  }, ((int, int) v) => v.$1 != v.$2 && (v.$1 - v.$2).isEven && v.$1 + v.$2 > 92);
  final a = 180 - b - c, ans = (b - c).abs() ~/ 2;
  return m1Num('예각삼각형 ABC의 외심을 O, 내심을 I라 하자. ∠B = $b°, ∠C = $c°일 때, ∠OAI의 크기는 몇 도인가?', ans,
      trig('∠A = $a°라서 ∠BAI = ∠A ÷ 2 = ${a ~/ 2}°예요. ∠AOB = 2∠C = ${2 * c}°이고 OA = OB라서 ∠BAO = 90° − ∠C = ${90 - c}°예요. 그래서 ∠OAI = $ans°예요.',
          '∠BAO = 90° − ∠C와 ∠BAI = ∠A ÷ 2를 비교해요.', '외심이 만드는 이등변삼각형에서 ∠BAO = 90° − ∠C, 내심은 각을 이등분해서 ∠BAI = ∠A ÷ 2라 그 차가 ∠OAI예요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final a = retry(() => rnd(r, 10, 44) * 2, (int v) => v != 60), d = _diff(a);
      final shown = t ? d : d + pick<int>(r, const [5, 10, 15]);
      return (text: '∠A = $a°인 예각삼각형 ABC의 외심 O, 내심 I에 대하여 ∠BOC와 ∠BIC의 크기의 차는 $shown°이다.', truth: t, why: '${2 * a}°와 ${90 + a ~/ 2}°의 차는 $d°예요');
    },
    (t) {
      final (a, b, c) = _sides(r);
      final v = (b + c - a) ~/ 2;
      final shown = t ? v : v + 1;
      return (text: 'AB = $c cm, BC = $a cm, CA = $b cm인 △ABC의 내접원이 변 AB와 만나는 점을 D라 하면 AD = $shown cm이다.', truth: t, why: 'AD = (AB + CA − BC) ÷ 2 = $v cm예요');
    },
    (t) {
      final ok = ['외심과 내심이 일치하는 삼각형은 정삼각형이다.', '둔각삼각형의 외심은 삼각형의 바깥에 있다.', '직각삼각형의 외심은 빗변의 중점이다.'];
      final no = ['외심과 내심이 일치하는 삼각형은 직각삼각형이다.', '둔각삼각형의 내심은 삼각형의 바깥에 있다.', '직각삼각형의 외심은 직각인 꼭짓점이다.'];
      return (text: pick(r, t ? ok : no), truth: t, why: '내심은 언제나 안쪽, 외심은 예각 · 직각 · 둔각삼각형에서 안 · 빗변 위 · 바깥에 있어요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '외심과 내심의 위치, 각, 접선의 길이를 차례로 따져요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final a = retry(() => rnd(r, 10, 44) * 2, (int v) => v != 60 && v != 72);
  final good = _diff(a), bad = (a - 90).abs();
  final good1 = '∠BOC = 2 × $a° = ${2 * a}°, ∠BIC = 90° + ${a ~/ 2}° = ${90 + a ~/ 2}°이므로 차는 $good°이다. 따라서 답은 $good°이다.';
  final good2 = '차는 |2∠A − (90° + ∠A ÷ 2)| = |{3/2} × $a° − 90°| = $good°이다. 따라서 답은 $good°이다.';
  final badS = '∠BOC = ${2 * a}°, ∠BIC = 90° + ∠A = ${90 + a}°이므로 차는 $bad°이다. 따라서 답은 $bad°이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('예각삼각형 ABC의 외심을 O, 내심을 I라 하자. ∠A = $a°일 때, ∠BOC와 ∠BIC의 크기의 차는 몇 도인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$good°',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $good°예요.' : '∠BIC = 90° + ∠A ÷ 2예요. ∠A를 반으로 나누지 않으면 틀려요. 바른 답은 $good°예요.', '내심의 공식은 ∠A의 절반을 더해요.', '내심은 두 밑각의 절반을 빼고 남은 각이라 90°에 ∠A의 절반을 더한 꼴이 돼요.'));
}

ElemAdvancedItem m2TriangleLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Diff(r),
      1 => _lv4Tan(r),
      2 => _lv4OAI(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2TriangleLadder = ElemAdvancedLadder(
  unitId: 'm2-triangle',
  treeId: '중2-삼각형-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '이등변삼각형 · 외심과 각 · 내심과 각',
      summary: '이등변삼각형의 밑각과 외각, 외심이 만드는 세 이등변삼각형, 내심에서 ∠BIC = 90° + ∠A ÷ 2를 써요.',
      typeTitles: const ['이등변삼각형의 외각', '외심과 각', '내심과 ∠BIC', '〈보기〉 이등변 · 외심 · 내심', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2TriangleLv2,
      guideSource: m2TriangleGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '직각삼각형의 외심 · 내접원 · 이어진 이등변삼각형',
      summary: '직각삼각형의 외심이 빗변의 중점임을 쓰고, 내접원의 반지름을 넓이로 구하며, 이등변삼각형이 이어진 그림의 각을 구해요.',
      typeTitles: const ['직각삼각형의 외심', '직각삼각형의 내접원', '이어진 이등변삼각형', '〈보기〉 합동 · 외심 · 내심', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2TriangleLv3,
      guideSource: m2TriangleGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '외심과 내심의 비교 · 접선의 길이 · ∠OAI',
      summary: '같은 삼각형의 외심과 내심이 만드는 각을 비교하고, 내접원의 접선의 길이와 ∠OAI를 구해요.',
      typeTitles: const ['∠BOC와 ∠BIC의 차', '접선의 길이', '∠OAI', '〈보기〉 외심과 내심', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2TriangleLv4,
      guideSource: m2TriangleGuideLv4,
    ),
  ],
);
