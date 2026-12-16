/// 고3 「이차곡선」 심화 사다리 Lv 2~4(응용 · 심화 Lv1 · 심화 Lv2). 최상위(Lv 5)는 나중에 [ElemAdvancedLevel.challenge] 단계로 덧붙인다.
///
/// - Lv 2 응용: 타원 ㄱ·ㄴ·ㄷ, 포물선의 초점을 공유하는 타원의 둘레, 「풀이 1 vs 풀이 2」 포물선 위의 점과 초점 사이의 거리(정의 vs 좌표).
/// - Lv 3 심화 Lv1: 쌍곡선 ㄱ·ㄴ·ㄷ, ∠FPF' = 90°인 타원의 PF × PF' · PF² + PF'², 「풀이 1 vs 풀이 2」 직각삼각형의 넓이(정의 vs 좌표).
/// - Lv 4 심화 Lv2: 접선 ㄱ·ㄴ·ㄷ, y축 위의 점에서 타원에 그은 두 접선의 기울기의 곱, 「풀이 1 vs 풀이 2」 기울기가 주어진 접선(공식 vs 판별식).
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
/// 틀린 풀이는 늘 참값과 다른 값을 내도록 만든다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_conic_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_conic.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 풀이 줄 끝(문제 글은 「~이다.」).
String _ida(String x) => '$x이다.';

List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

ElemAdvancedItem _trig(ElemProblem p, String trigger) => _item(ElemProblem(
    prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, solutionFigure: p.solutionFigure, explanation: '${p.explanation}\n발상 트리거: $trigger'));

ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) => _trig(hapQ(lead, stmts, figure: figure), trigger);

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger, {ElemFigure? figure}) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger',
      figure: figure));
}

List<String> _whys(String ans, String good, String bad1, String bad2) => [
      '두 풀이 모두 옳아요. 답은 ${jyo(ans)} $good',
      '풀이 1만 옳아요. 답은 ${jyo(ans)} 풀이 2는 $bad2',
      '풀이 2만 옳아요. 답은 ${jyo(ans)} 풀이 1은 $bad1',
      '두 풀이 모두 옳지 않아요. 답은 ${jyo(ans)} 풀이 1은 $bad1 풀이 2는 $bad2',
    ];

/// 장축 반지름 a, c가 정수인 타원 (a, b², c).
final List<(int, int, int)> _ellA = [
  for (var a = 3; a <= 9; a++)
    for (var c = 1; c < a; c++)
      if (a * a - c * c >= 2 && a * a - c * c != c * c) (a, a * a - c * c, c),
];

/// 정수 점이 있는 타원 (A, B, x₁, y₁).
final List<(int, int, int, int)> _ellPts = [
  for (var a2 = 2; a2 <= 40; a2++)
    for (var b2 = 1; b2 <= 40; b2++)
      if (a2 != b2)
        for (var x = 1; x * x < a2; x++)
          for (var y = 1; y * y < b2; y++)
            if (x * x * b2 + y * y * a2 == a2 * b2) (a2, b2, x, y),
];

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final want = _target(r);
  final (a, b2, c) = pick(r, _ellA);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final w = isqrt(a * a + b2);
        final shown = t ? '$c' : (w != null ? '$w' : rad(a * a + b2));
        return (text: '두 초점의 좌표는 ($shown, 0), (−$shown, 0)이다.', truth: t, why: 'c² = ${a * a} − $b2 = ${c * c}이라 c = ${jyo('$c')} 타원은 두 분모를 빼요.');
      case 1:
        final shown = t ? '${2 * a}' : rad(4 * b2);
        return (text: '장축의 길이는 $shown이다.', truth: t, why: '장축의 길이는 2a = ${jyo('${2 * a}')} ${jeun(rad(4 * b2))} 단축의 길이예요.');
      case 2:
        final shown = t ? 2 * a : 2 * c;
        return (text: "타원 위의 점 P와 두 초점 F, F'에 대하여 PF + PF' = $shown이다.", truth: t, why: "정의로 PF + PF' = 2a = ${jyo('${2 * a}')}");
      default:
        final shown = t ? rad(4 * b2) : '${2 * c}';
        return (text: '단축의 길이는 $shown이다.', truth: t, why: 'b² = ${jira('$b2')} 단축의 길이는 2b = ${jyo(rad(4 * b2))}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('타원 ${ellT(a * a, b2)}에 대하여', stmts, '타원은 「큰 분모 = a²」, c² = a² − b²부터 정리하면 초점 · 장축 · 단축 · 정의가 한꺼번에 보여요.');
}

ElemAdvancedItem _lv2Solve(Random r) {
  final (a, b2, c) = pick(r, _ellA);
  final ans = 2 * a + 2 * c;
  final p = numQ("포물선 ${paraT(c)}의 초점 F가 타원 {x²/${a * a}} + {y²/k} = 1의 한 초점이다. 이 타원의 다른 초점을 F'이라 할 때, "
      "타원 위의 점 P에 대하여 삼각형 PFF'의 둘레의 길이는? (단, k는 상수이고, 점 P는 x축 위에 있지 않다.)", ans,
      "포물선의 초점은 F($c, 0)이에요. 타원의 초점이 (±$c, 0)이라 k = ${a * a} − ${c * c} = ${jyo('$b2')} "
      "둘레는 PF + PF' + FF' = 2a + 2c = ${2 * a} + ${2 * c} = ${jyo('$ans')}");
  return _trig(p, '두 곡선이 초점을 함께 쓰면, 초점 좌표 하나로 두 곡선의 상수를 차례로 정해요. 둘레는 정의(2a)와 초점 사이 거리(2c)로 끝나요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final p = pick(r, const [1, 2, 3, 4]), s = pick(r, const [1, 2, 3]);
  final t = p * s * s;
  final ans = t + p;
  final variant = r.nextInt(4);
  final g1 = '풀이 1: 준선이 x = ${jira('−$p')} PF는 P에서 준선까지의 거리 $t + $p = ${_ida('$ans')}';
  final g2 = '풀이 2: ${jira('P($t, ${2 * p * s})')} PF = √{($t − $p)² + ${4 * p * p * s * s}} = √{${ans * ans}} = ${_ida('$ans')}';
  final b1 = '풀이 1: 준선이 x = ${jira('$p')} PF는 P에서 준선까지의 거리 $t − $p = ${_ida(numText(t - p))}';
  final b2 = '풀이 2: ${jira('P($t, ${p * s})')} PF = √{($t − $p)² + ${p * p * s * s}} = ${_ida(rad((t - p) * (t - p) + p * p * s * s))}';
  return _compare('포물선 ${paraT(p)} 위의 점 P의 x좌표가 $t일 때, 점 P에서 초점 F까지의 거리를', variant, (g1, g2), (b1, b2),
      _whys('$ans', '정의를 쓰면 근호 없이 한 줄로 끝나요.', '준선을 x = ${jro('$p')} 잘못 잡았어요. 준선은 x = ${jyo('−$p')}', 'P의 y좌표를 잘못 구했어요. y² = ${4 * p} × $t에서 y = ${jyo('${2 * p * s}')}'),
      '포물선 위의 점과 초점 사이의 거리가 나오면 준선까지의 거리(x + p)로 바꿔요. 좌표로 근호를 쓰는 것보다 빠르고 덜 틀려요.');
}

ElemAdvancedItem h3ConicLv2(Random r, int i) => switch (i % 3) { 0 => _lv2Hap(r), 1 => _lv2Solve(r), _ => _lv2Compare(r) };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final (a, b, c) = pick(r, const [(3, 4, 5), (4, 3, 5), (6, 8, 10), (8, 6, 10), (5, 12, 13), (12, 5, 13), (9, 12, 15), (12, 9, 15)]);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final shown = t ? asymT(a, b) : asymT(b, a);
        return (text: '점근선의 방정식은 $shown이다.', truth: t, why: '점근선은 y = ±{b/a}x = ±${Fr(b, a).text}x예요.');
      case 1:
        final w = a > b ? rad(a * a - b * b) : '${c + 1}';
        final shown = t ? '$c' : w;
        return (text: '두 초점의 좌표는 ($shown, 0), (−$shown, 0)이다.', truth: t, why: 'c² = ${a * a} + ${b * b} = ${c * c}이라 c = ${jyo('$c')} 쌍곡선은 두 분모를 더해요.');
      case 2:
        final shown = t ? 2 * a : 2 * b;
        return (text: '주축의 길이는 $shown이다.', truth: t, why: '주축은 두 꼭짓점 (±$a, 0)을 이은 선분이라 길이가 ${jyo('${2 * a}')}');
      default:
        final shown = t ? 2 * a : 2 * c;
        return (text: "쌍곡선 위의 제1사분면의 점 P와 두 초점 F($c, 0), F'(−$c, 0)에 대하여 PF' − PF = $shown이다.", truth: t,
            why: "P가 오른쪽 가지에 있어 PF' − PF = 2a = ${jyo('${2 * a}')}");
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('쌍곡선 ${hypT(a * a, b * b)}에 대하여', stmts, '쌍곡선은 c² = a² + b², 점근선은 우변을 0으로 바꾼 식이에요. 타원과 부호가 다른 곳만 골라 확인해요.');
}

ElemAdvancedItem _lv3Solve(Random r) {
  final pool = [for (final e in _ellA) if (e.$3 * e.$3 > e.$2) e];
  final (a, b2, c) = pick(r, pool);
  final prod = r.nextBool();
  final ans = prod ? 2 * b2 : 4 * c * c;
  final p = numQ("타원 ${ellT(a * a, b2)} 위의 점 P와 두 초점 F, F'에 대하여 ∠FPF' = 90°일 때, ${prod ? "PF × PF'" : "PF² + PF'²"}의 값은?", ans,
      prod
          ? "PF = m, PF' = n이라 하면 m + n = 2a = ${2 * a}, m² + n² = (2c)² = ${jyo(4 * c * c)} 2mn = (m + n)² − (m² + n²) = ${4 * a * a} − ${4 * c * c}이라 mn = ${jyo('$ans')}"
          : "∠FPF' = 90°라 피타고라스 정리로 PF² + PF'² = FF'² = (2c)²예요. c² = ${a * a} − $b2 = ${jira('${c * c}')} 답은 ${jyo('$ans')}");
  return _trig(p, '직각 조건이 있으면 피타고라스 정리, 거리의 합이 있으면 정의를 쓰고, 두 식을 (m + n)²으로 이어요. P의 좌표는 구하지 않아도 돼요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final pool = [for (final e in _ellA) if (e.$3 * e.$3 > e.$2) e];
  final (a, b2, c) = pick(r, pool);
  final variant = r.nextInt(4);
  final g1 = "풀이 1: PF + PF' = ${2 * a}, PF² + PF'² = ${4 * c * c}에서 PF × PF' = ${2 * b2}, 넓이 S = {1/2} × ${2 * b2} = ${_ida('$b2')}";
  final g2 = "풀이 2: P(x, y)는 원 ${jwa('x² + y² = ${c * c}')} 타원의 교점이라 y² = ${Fr(b2 * b2, c * c).text}, y = ${Fr(b2, c).text}이고 넓이 S = {1/2} × ${2 * c} × ${Fr(b2, c).text} = ${_ida('$b2')}";
  final b1 = "풀이 1: PF + PF' = ${2 * a}, PF² + PF'² = ${4 * c * c}에서 PF × PF' = ${2 * b2}, 넓이 S = ${_ida('${2 * b2}')}";
  final bc = radK(c, b2);
  final b2t = '풀이 2: P를 단축의 끝점 ${jro('(0, ${rad(b2)})')} 잡으면 넓이 S = {1/2} × ${2 * c} × ${rad(b2)} = ${_ida(bc)}';
  final (g, _) = ellSk(a.toDouble(), sqrt(b2));
  fociPts(g, c.toDouble());
  final px = sqrt(a * a * (c * c - b2) / (c * c)), py = b2 / c;
  dotPt(g, 'P', px, py);
  g.seg('P', 'F');
  g.seg('P', "F'");
  g.rights.add(('F', 'P', "F'"));
  return _compare("그림과 같이 타원 ${ellT(a * a, b2)} 위의 점 P와 두 초점 F, F'에 대하여 ∠FPF' = 90°일 때, 삼각형 PFF'의 넓이를", variant, (g1, g2), (b1, b2t),
      _whys('$b2', '정의와 피타고라스 정리를 함께 쓰면 좌표 없이 b²이 바로 나와요.', '넓이를 구할 때 {1/2}을 빠뜨렸어요.',
          "단축의 끝점에서는 ∠FPF'이 90°가 아니에요. 직각이 되는 점을 찾아야 해요."),
      '「초점 두 개 + 직각」이면 m + n과 m² + n²을 세워 mn을 꺼내요. 넓이는 언제나 b²(쌍곡선도 b²)이에요.',
      figure: g.build());
}

ElemAdvancedItem h3ConicLv3(Random r, int i) => switch (i % 3) { 0 => _lv3Hap(r), 1 => _lv3Solve(r), _ => _lv3Compare(r) };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final want = _target(r);
  final (a2, b2, x1, y1) = pick(r, _ellPts);
  final l = lcm(a2, b2);
  final right = lineT(x1 * (l ~/ a2), y1 * (l ~/ b2), l);
  final wrongLine = lineT(x1 * (l ~/ b2), y1 * (l ~/ a2), l);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final shown = t || wrongLine == right ? right : wrongLine;
        return (text: '점 ${pT(x1, y1)}에서의 접선의 방정식은 $shown이다.', truth: shown == right,
            why: '접선은 ${tanT(x1, y1, a2, b2)}, 정리하면 ${jyo(right)}');
      case 1:
        final shown = t ? rad(a2 + b2) : (a2 - b2 > 0 ? rad(a2 - b2) : rad(a2 + b2 + 1));
        return (text: '기울기가 1인 접선의 y절편 중 양수인 것은 $shown이다.', truth: t, why: 'n² = a²m² + b² = $a2 + $b2이라 n = ${jyo(rad(a2 + b2))}');
      case 2:
        return t
            ? (text: '원점을 지나는 직선은 이 타원과 항상 두 점에서 만난다.', truth: true, why: '원점은 타원의 안쪽에 있어서 원점을 지나는 직선은 타원과 꼭 두 점에서 만나요.')
            : (text: '원점을 지나는 직선 중에는 이 타원에 접하는 것이 있다.', truth: false, why: '원점은 타원의 안쪽에 있어서 원점을 지나는 직선은 늘 두 점에서 만나요. 접선은 없어요.');
      default:
        final ans = Fr(a2, x1);
        final shown = t ? ans : fi(x1);
        return (text: '점 ${pT(x1, y1)}에서의 접선이 x축과 만나는 점의 x좌표는 ${shown.text}이다.', truth: t || shown == ans,
            why: '접선에 y = 0을 넣으면 x = {a²/x₁} = ${jyo(ans.text)}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  final truths = [for (final s in stmts) s.truth];
  if (!truths.contains(true)) return _lv4Hap(r);
  return _hap('타원 ${ellT(a2, b2)}에 대하여', stmts, '곡선 위의 점이면 x²→x₁x, y²→y₁y, 기울기가 주어지면 √{a²m² + b²}예요. 어느 경우인지 먼저 갈라요.');
}

ElemAdvancedItem _lv4Solve(Random r) {
  final cands = <(int, int, int)>[
    for (var a2 = 2; a2 <= 20; a2++)
      for (var b2 = 1; b2 <= 20; b2++)
        if (a2 != b2)
          for (var n = 2; n <= 6; n++) if (n * n > b2) (a2, b2, n),
  ];
  final (a2, b2, n) = pick(r, cands);
  final ans = Fr(-(n * n - b2), a2);
  final p = gFr(r, '점 (0, $n)에서 타원 ${ellT(a2, b2)}에 그은 두 접선의 기울기를 각각 m₁, m₂라 할 때, m₁m₂의 값은?', ans,
      [-ans, Fr(n * n - b2, b2), Fr(-(n * n + b2), a2), Fr(-(n * n - a2), b2), ans - fi(1)],
      '접선을 y = mx + $n이라 하면 접할 조건은 ${n * n} = ${a2}m² + ${jyo('$b2')} m² = ${Fr(n * n - b2, a2).text}이라 두 기울기는 서로 부호만 달라요. '
      '그래서 m₁m₂ = −${Fr(n * n - b2, a2).text}, 곧 ${jyo(ans.text)}');
  return _trig(p, 'y축 위의 점에서 그은 두 접선은 y축에 대하여 대칭이라 기울기가 m, −m이에요. 접선 공식 하나로 m²만 구하면 돼요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final cands = <(int, int, int, int)>[
    for (var a2 = 2; a2 <= 30; a2++)
      for (var b2 = 1; b2 <= 30; b2++)
        if (a2 != b2)
          for (final m in const [2, 3])
            if (isqrt(a2 * m * m + b2) != null && a2 * m * m > b2) (a2, b2, m, isqrt(a2 * m * m + b2)!),
  ];
  final (a2, b2, m, n) = pick(r, cands);
  final variant = r.nextInt(4);
  final g1 = '풀이 1: 접선 공식 n² = a²m² + b²에서 n² = $a2 × ${m * m} + $b2 = ${n * n}, n = ${_ida('$n')}';
  final g2 = '풀이 2: 타원 식에 y = ${m}x + n을 넣어 정리한 x에 대한 이차방정식의 판별식이 0이라 n² = ${a2 * m * m} + $b2, n = ${_ida('$n')}';
  final w1 = a2 * m * m - b2;
  final b1 = '풀이 1: 접선 공식 n² = a²m² − b²에서 n² = ${jira('$w1')} n = ${_ida(rad(w1))}';
  final w2 = b2 * m * m + a2;
  final b2t = '풀이 2: 판별식이 0이라 n² = $b2 × ${m * m} + $a2 = ${jira('$w2')} n = ${_ida(rad(w2))}';
  return _compare('직선 y = ${m}x + n이 타원 ${ellT(a2, b2)}에 접할 때, 양수 n의 값을', variant, (g1, g2), (b1, b2t),
      _whys('$n', '공식은 판별식을 미리 계산해 둔 것이라 두 풀이의 답이 같아요.', '쌍곡선의 접선 공식(b²을 빼는 식)을 썼어요.', 'a²과 b²의 자리를 바꿨어요. m²은 x² 아래 분모와 곱해요.'),
      '공식이 헷갈리면 판별식으로 한 번 확인해요. 타원은 +b², 쌍곡선은 −b², m²은 x² 아래 분모와 짝이에요.');
}

ElemAdvancedItem h3ConicLv4(Random r, int i) => switch (i % 3) { 0 => _lv4Hap(r), 1 => _lv4Solve(r), _ => _lv4Compare(r) };

final ElemAdvancedLadder h3ConicLadder = ElemAdvancedLadder(
  unitId: 'h3-conic',
  treeId: '고3-이차곡선-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '타원 ㄱ·ㄴ·ㄷ · 초점을 함께 쓰는 두 곡선 · 풀이 비교(포물선 위의 거리)',
      summary: '타원의 초점 · 장축 · 단축 · 정의를 ㄱ·ㄴ·ㄷ으로 판단하고, 포물선과 타원이 초점을 함께 쓰는 문제를 풀고, 포물선 위의 점과 초점 사이 거리를 구한 두 풀이(정의 vs 좌표)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 타원', '초점을 함께 쓰는 포물선과 타원', '풀이 1 vs 풀이 2 포물선 위의 거리'],
      seconds: 80,
      gen: h3ConicLv2,
      guideSource: h3ConicGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '쌍곡선 ㄱ·ㄴ·ㄷ · 직각 조건과 초점 · 풀이 비교(직각삼각형의 넓이)',
      summary: "쌍곡선의 초점 · 주축 · 점근선 · 정의를 ㄱ·ㄴ·ㄷ으로 판단하고, ∠FPF' = 90°인 타원에서 PF × PF' · PF² + PF'²을 구하고, 넓이를 구한 두 풀이(정의 vs 좌표)를 비교해요.",
      typeTitles: const ['ㄱ·ㄴ·ㄷ 쌍곡선', '직각 조건과 두 초점', '풀이 1 vs 풀이 2 직각삼각형의 넓이'],
      seconds: 100,
      gen: h3ConicLv3,
      guideSource: h3ConicGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '접선 ㄱ·ㄴ·ㄷ · 밖의 점에서 그은 두 접선 · 풀이 비교(공식 vs 판별식)',
      summary: '타원의 접선을 ㄱ·ㄴ·ㄷ으로 판단하고, y축 위의 점에서 그은 두 접선의 기울기의 곱을 구하고, 기울기가 주어진 접선을 구한 두 풀이(공식 vs 판별식)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 타원의 접선', '밖의 점에서 그은 두 접선', '풀이 1 vs 풀이 2 기울기가 주어진 접선'],
      seconds: 120,
      gen: h3ConicLv4,
      guideSource: h3ConicGuideLv4,
    ),
  ],
);
