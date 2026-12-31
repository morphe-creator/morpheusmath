/// 고1 「함수」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 일차함수 · 합성 · 역함수 ㄱ·ㄴ·ㄷ, 구간별로 정의된 함수가 일대일대응이 될 조건, 「풀이 1 vs 풀이 2」 (f⁻¹∘f⁻¹)(k) 비교.
/// - Lv 3 심화: 유리함수의 성질 ㄱ·ㄴ·ㄷ, 감소함수와 그 역함수의 y = x 밖 교점, 유리함수에 접하는 직선(1학기 판별식).
/// - Lv 4 최상위: 무리함수와 역함수 ㄱ·ㄴ·ㄷ, 시작점 옆을 지나는 직선과 두 점에서 만나는 범위(판별식만 쓰는 풀이의 함정), 조건을 만족하는 함수의 개수.
///
/// 칸은 끝에 붙이기만 하면 Lv 5 · 6으로 늘릴 수 있다(ElemAdvancedLadder.steps).
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 언제 어느 풀이가 좋은지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'h1_fn_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p, [List<String> facts = const []]) => ElemAdvancedItem(p, facts: facts);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

/// 참이면 [v], 거짓이면 [v]에서 1 또는 2만큼 벗어난 값.
int _shown(Random r, int v, bool truth) => truth ? v : v + pick<int>(r, const [1, -1, 2]);

// ───────────────────────── Lv 2 ─────────────────────────

/// 두 일차함수 f, g의 합성 · 역함수 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  final a = pick<int>(r, const [2, 3, -2, -3]), c = pick<int>(r, const [1, -1, 2]);
  final b = (1 - a) * rnd(r, -2, 2), d = rnd(r, -4, 4);
  final f = lin(a, b), g = lin(c, d);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final k = rnd(r, -3, 3);
        final v = a * (c * k + d) + b, s = _shown(r, v, truth);
        return (
          text: '(f∘g)(${numText(k)}) = ${numText(s)}이다.',
          truth: s == v,
          why: 'g(${numText(k)}) = ${numText(c * k + d)}, f(${numText(c * k + d)}) = ${fyo(numText(v))}. 안쪽 g부터 계산해요.',
        );
      case 1:
        final x0 = rnd(r, -3, 3), m = a * x0 + b, s = _shown(r, x0, truth);
        return (
          text: 'f⁻¹(${numText(m)}) = ${numText(s)}이다.',
          truth: s == x0,
          why: 'f(t) = ${numText(m)}에서 ${lin(a, b, 't')} = ${numText(m)}, t = ${fyo(numText(x0))}. 역함수의 식은 필요 없어요.',
        );
      case 2:
        final x1 = rnd(r, -3, 3), m = c * (a * x1 + b) + d, s = _shown(r, x1, truth);
        return (
          text: '(g∘f)⁻¹(${numText(m)}) = ${numText(s)}이다.',
          truth: s == x1,
          why: '(g∘f)(t) = ${numText(m)}, 곧 ${lin(c * a, c * b + d, 't')} = ${numText(m)}에서 t = ${fyo(numText(x1))}. (g∘f)⁻¹ = f⁻¹∘g⁻¹로 풀어도 같아요.',
        );
      case 3:
        final x0 = b ~/ (1 - a), s = _shown(r, x0, truth);
        return (
          text: '두 함수 y = f(x), y = f⁻¹(x)의 그래프의 교점의 x좌표는 ${numText(s)}이다.',
          truth: s == x0,
          why: 'f는 기울기가 ${fira(numText(a))} 두 그래프는 y = x 위의 한 점에서만 만나요. ${lin(a, b)} = x에서 x = ${fyo(numText(x0))}.',
        );
      default:
        final inv = a > 0 ? '{${lin(1, -b)}/$a}' : '−{${lin(1, -b)}/${-a}}';
        final wrong = a > 0 ? '{${lin(1, b)}/$a}' : '−{${lin(1, b)}/${-a}}';
        final shownInv = truth || b == 0 ? inv : wrong;
        return (
          text: 'f⁻¹(x) = $shownInv이다.',
          truth: shownInv == inv,
          why: '${feul('y = $f')} x에 대하여 풀면 x = ${fyo(inv.replaceAll('x', 'y'))}. x와 y를 바꾸면 f⁻¹(x) = ${fyo(inv)}.',
        );
    }
  }

  final stmts = [for (var k = 0; k < 3; k++) make(kinds[k], want[k])];
  if (!stmts.any((s) => s.truth)) return _lv2Hap(r);
  return _item(hapQ('두 함수 f(x) = $f, g(x) = $g에 대하여', stmts));
}

/// 구간별로 정의된 함수가 실수 전체에서 일대일대응이 될 조건.
ElemAdvancedItem _lv2Piece(Random r) {
  final sg = r.nextBool() ? 1 : -1;
  final m = sg * rnd(r, 1, 3), n = sg * rnd(r, 1, 3), c = rnd(r, -2, 3), b = rnd(r, -5, 5);
  final a = n * c + b - m * c;
  final x0 = c + rnd(r, 1, 3), v = m * x0 + a;
  final ans = a + x0;
  return _item(signedQ(
    r,
    '실수 전체의 집합에서 정의된 함수 f(x) = cases{${lin(m, 0)} + a | x ≥ ${numText(c)} ; ${lin(n, b)} | x < ${numText(c)}}가 '
        '일대일대응이 되도록 하는 상수 a에 대하여 a + f⁻¹(${numText(v)})의 값은?',
    ans,
    '두 직선의 기울기 ${numText(m)}, ${fga(numText(n))} 모두 ${sg > 0 ? '양수라 f는 증가' : '음수라 f는 감소'}해요. 일대일대응이 되려면 x = ${numText(c)}에서 두 식의 값이 같아 그래프가 끊기지 않아야 해요.\n'
        '${numText(m * c)} + a = ${numText(n * c + b)}에서 a = ${fyo(numText(a))}. 그다음 f(t) = ${numText(v)}인 t를 찾으면 t ≥ ${numText(c)} 쪽에서 ${lin(m, a, 't')} = ${numText(v)}, t = ${fyo(numText(x0))}.\n'
        'a + f⁻¹(${numText(v)}) = ${fyo(numText(ans))}.\n'
        '발상 트리거: 구간별 함수가 일대일대응이려면 ① 각 조각의 증감이 같고 ② 경계에서 이어져(치역 = 공역) 빈 곳 · 겹친 곳이 없어야 해요.',
  ));
}

/// (f⁻¹∘f⁻¹)(k) 풀이 비교(보기 순서 고정).
ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 2, 3), b = rnd(r, 1, 5);
  var t = rnd(r, -2, 4);
  while ((a - 1) * t + b == 0) {
    t = rnd(r, -2, 4);
  }
  final k = a * a * t + a * b + b, ff = a * a * k + a * b + b;
  final variant = rnd(r, 0, 3);
  final inv = '{${lin(1, -b)}/$a}';
  final good1 = '풀이 1: f⁻¹(x) = ${fira(inv)} f⁻¹(${numText(k)}) = ${fq(k - b, a)}, f⁻¹(${fq(k - b, a)}) = ${fq(k - b - a * b, a * a)}이다.';
  final bad1 = '풀이 1: f⁻¹(x) = ${fira('{${lin(1, b)}/$a}')} f⁻¹(f⁻¹(${numText(k)})) = ${fq(k + b + a * b, a * a)}이다.';
  final bad1b = '풀이 1: f⁻¹∘f⁻¹ = f∘f이므로 (f∘f)(${numText(k)}) = ${numText(ff)}이다.';
  final good2 = '풀이 2: f⁻¹∘f⁻¹ = (f∘f)⁻¹이므로 (f∘f)(t) = ${numText(k)}인 t를 구한다. ${lin(a * a, a * b + b, 't')} = ${numText(k)}에서 t = ${numText(t)}이다.';
  final bad2 = '풀이 2: (f⁻¹∘f⁻¹)(${numText(k)}) = {1/(f∘f)(${numText(k)})}이고 (f∘f)(${numText(k)}) = ${numText(ff)}이므로 답은 ${fq(1, ff)}이다.';
  final (s1, s2) = switch (variant) { 0 => (good1, good2), 1 => (good1, bad2), 2 => (bad1, good2), _ => (bad1b, bad2) };
  const choices = [
    '풀이 1만 옳다.',
    '풀이 2만 옳다.',
    '두 풀이 모두 옳다.',
    '두 풀이 모두 옳지 않다.',
  ];
  final answer = switch (variant) { 0 => choices[2], 1 => choices[0], 2 => choices[1], _ => choices[3] };
  final why = switch (variant) {
    0 => '풀이 1은 역함수의 식을 구해 두 번 넣었고, 풀이 2는 (g∘f)⁻¹ = f⁻¹∘g⁻¹에서 g = f로 둔 성질을 써서 방정식 하나로 끝냈어요. 둘 다 답은 ${fyo(numText(t))}.\n'
        '발상 트리거: 역함수를 여러 번 합성하면 「합성한 함수의 역함수」 하나로 바꿔 f(f(t)) = k를 푸는 쪽이 짧아요.',
    1 => '풀이 1은 바르게 계산해 ${fyo(numText(t))}. 풀이 2의 f⁻¹는 「역수」가 아니라 「거꾸로 대응」이라는 뜻이에요. {1/(f∘f)(x)}는 전혀 다른 함수예요.\n'
        '발상 트리거: ⁻¹를 보면 「역수」가 아니라 「화살표를 거꾸로」로 읽어요.',
    2 => '풀이 1은 ${feul('y = ${lin(a, b)}')} x에 대하여 풀 때 부호를 틀렸어요. 바른 식은 f⁻¹(x) = ${fyo(inv)}. 풀이 2는 (f∘f)⁻¹ = f⁻¹∘f⁻¹를 써서 바르게 ${feul(numText(t))} 얻었어요.\n'
        '발상 트리거: 역함수의 식이 헷갈리면 식 없이 f(f(t)) = k를 풀어요.',
    _ => '풀이 1은 f⁻¹∘f⁻¹를 f∘f로 바꿨는데, 역함수의 합성은 원래 함수의 합성과 달라요. 풀이 2는 ⁻¹를 역수로 읽었어요. 바른 답은 ${fyo(numText(t))}.\n'
        '발상 트리거: f⁻¹∘f⁻¹ = (f∘f)⁻¹, 곧 「합성한 다음 거꾸로」예요.',
  };
  return _item(h1Fixed('함수 f(x) = ${lin(a, b)}에 대하여 (f⁻¹∘f⁻¹)(${numText(k)})의 값을 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, choices, why));
}

ElemAdvancedItem h1FnLv2(Random r, int i) => switch (i % 7) {
      0 => _lv2Hap(r),
      1 => _lv2Piece(r),
      2 => _lv2Compare(r),
      3 => h1FnHardGenLv2(r, 0),
      4 => h1FnHardGenLv2(r, 1),
      5 => h1FnHardGenLv2(r, 2),
      _ => h1FnHardGenLv2(r, 3),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// x의 부호가 바뀌는 0, f(x)의 영점, 정의되지 않는 p를 경계로
/// 각 열린 구간의 부호를 확인한다. q ≠ 0, k ≠ 0인 문항에서 사용한다.
String _lv3RationalQuadrantsWhy(int k, int p, int q, Set<int> quadrants) {
  // 양의 공통분모를 사용해 경계 순서와 겹침을 정수로 판정한다.
  final scale = q.abs();
  final pole = p * scale;
  final zero = (p * q - k) * q.sign;
  final cuts = <int>{0, pole, zero}.toList()..sort();
  final bounds = cuts.map((u) => fq(u, scale)).toList();
  final rows = <String>[];
  for (var i = 0; i <= cuts.length; i++) {
    // x = probe / (2·scale): 중간값 또는 양 끝 열린 구간의 값 하나.
    final probe = i == 0
        ? 2 * (cuts.first - scale)
        : i == cuts.length
        ? 2 * (cuts.last + scale)
        : cuts[i - 1] + cuts[i];
    final denominator = probe - 2 * pole;
    final numerator = q * probe + 2 * scale * (k - q * p);
    final xPositive = probe > 0;
    final yPositive = numerator.sign == denominator.sign;
    final quadrant = xPositive
        ? (yPositive ? 1 : 4)
        : (yPositive ? 2 : 3);
    final interval = i == 0
        ? 'x < ${bounds.first}'
        : i == cuts.length
        ? 'x > ${bounds.last}'
        : '${bounds[i - 1]} < x < ${bounds[i]}';
    rows.add(
      '$interval: (${xPositive ? '+' : '−'}, ${yPositive ? '+' : '−'}) → 제$quadrant사분면',
    );
  }
  final overlap = zero == 0 ? ' x절편이 원점이므로 0은 한 번만 경계로 써요.' : '';
  return 'x = 0은 y축, x = ${numText(p)}는 수직 점근선(함숫값 없음), '
      'x = ${fq(zero, scale)}은 x절편의 x좌표예요.$overlap\n'
      '경계 사이에서는 x의 부호와 분자·분모의 부호가 바뀌지 않아요. '
      '각 구간에서 한 값만 대입해 (x, y)의 부호를 확인해요.\n'
      '${rows.join('\n')}\n'
      '경계점은 축 위이거나 정의되지 않으므로 사분면에 세지 않아요. '
      '그래프는 ${quadText(quadrants)}만 지나가요.';
}

/// 유리함수 y = (qx + k − qp)/(x − p)의 성질 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  final k = pick<int>(r, const [2, 3, 4, 6, -2, -3, -4, -6]), p = nz(r, -3, 3), q = nz(r, -3, 3);
  if (p == q || p == -q) return _lv3Hap(r);
  final f = ratGen(q, k - q * p, 1, -p);
  final qs = ratQuadrants(k, p, q);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3, 4, 5]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final (m, n) = truth ? (p, q) : (q, p);
        return (
          text: '그래프의 점근선의 방정식은 x = ${numText(m)}, y = ${numText(n)}이다.',
          truth: m == p && n == q,
          why: '분자를 분모로 나누면 y = ${fgo(ratStd(k, p, q))} 점근선은 x = ${numText(p)}, y = ${fyo(numText(q))}.',
        );
      case 1:
        final u = pick<int>(r, [for (var d = 1; d <= k.abs(); d++) if (k % d == 0) d]);
        final v = q + k ~/ u, s = _shown(r, v, truth);
        return (
          text: '그래프는 점 ${feul(pt(p + u, s))} 지난다.',
          truth: s == v,
          why: 'x = ${numText(p + u)}이면 y = {${numText(k)}/$u}${tail(q)} = ${fyo(numText(v))}.',
        );
      case 2:
        final c = truth ? q - p : q + p;
        return (
          text: '그래프는 직선 y = x${tail(c)}에 대하여 대칭이다.',
          truth: c == q - p,
          why: '그래프는 점근선의 교점 ${feul(pt(p, q))} 지나는 기울기 1, −1인 직선에 대하여 대칭이에요. 기울기 1인 직선은 ${fyo('y = x${tail(q - p)}')}.',
        );
      case 3:
        final inQ = [for (var n = 1; n <= 4; n++) if (qs.contains(n)) n], outQ = [for (var n = 1; n <= 4; n++) if (!qs.contains(n)) n];
        final n = truth && outQ.isNotEmpty ? pick(r, outQ) : pick(r, inQ);
        return (
          text: '그래프는 제$n사분면을 지나지 않는다.',
          truth: !qs.contains(n),
          why: _lv3RationalQuadrantsWhy(k, p, q, qs),
        );
      case 4:
        final inv = 'y = ${ratStd(k, q, p)}', wrong = 'y = ${ratStd(-k, q, p)}';
        final shown = truth ? inv : wrong;
        return (
          text: '역함수는 $shown이다.',
          truth: shown == inv,
          why: 'y${tail(-q)} = {${numText(k)}/${xm(p)}}에서 x${tail(-p)} = {${numText(k)}/${xm(q, 'y')}}, x와 y를 바꾸면 ${fyo(inv)}. 점근선의 x, y가 서로 바뀌어요.',
        );
      default:
        final dec = k > 0;
        final saysDec = truth ? dec : !dec;
        return (
          text: 'x > ${numText(p)}에서 x의 값이 커지면 y의 값은 ${saysDec ? '작아진다' : '커진다'}.',
          truth: saysDec == dec,
          why: 'k = ${numText(k)}${dec ? ' > 0이라 각 갈래에서 감소해요' : ' < 0이라 각 갈래에서 증가해요'}.',
        );
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  if (!stmts.any((s) => s.truth)) return _lv3Hap(r);
  return _item(hapQ('함수 y = $f에 대하여', stmts));
}

/// 감소함수 f(x) = (x − c)²/c (0 ≤ x ≤ c)와 역함수의 교점.
ElemAdvancedItem _lv3Dec(Random r) {
  final c = rnd(r, 2, 9);
  final f = '{1/$c}(${xm(c)})²';
  return _item(numQ(
    'X = {x | 0 ≤ x ≤ $c}에서 X로의 함수 f(x) = $f의 역함수를 g라 하자. 두 함수 y = f(x), y = g(x)의 그래프의 교점의 개수를 a, '
        '이 교점 중 직선 y = x 위에 있지 않은 점들의 x좌표의 합을 b라 할 때, a + b의 값은?',
    3 + c,
    'f(0) = $c, f($c) = 0이고 f는 X에서 감소하는 일대일대응이에요.\n'
        '풀이 1(y = x만 보기): f(x) = x를 풀면 (${xm(c)})² = ${c}x, x² − ${3 * c}x + ${c * c} = 0에서 0 ≤ x ≤ $c 범위의 근은 하나뿐이라 교점이 1개라고 하면 틀려요.\n'
        '풀이 2(대칭 점 찾기): 점 (0, $c)는 f 위에 있고, g(0) = ${fira(c)} g 위에도 있어요. 같은 이유로 ($c, 0)도 교점이에요. 그래서 a = 3, b = 0 + $c = ${fyo(c)}.\n'
        'a + b = ${fyo(3 + c)}.\n'
        '발상 트리거: 감소함수와 그 역함수는 y = x에 대칭인 「짝 점」에서도 만날 수 있어요. f(s) = t, f(t) = s인 s ≠ t를 찾아요.',
  ));
}

/// 유리함수에 접하는 직선 y = mx + n(m < 0)의 n의 합.
ElemAdvancedItem _lv3Tan(Random r) {
  final m = pick<int>(r, const [-1, -2, -4]);
  final j = rnd(r, 1, 3);
  final k = m == -2 ? 2 * j * j : j * j;
  final root = switch (m) { -1 => 2 * j, -2 => 4 * j, _ => 4 * j }; // √(−4mk)
  final p = rnd(r, -3, 3), q = rnd(r, -3, 3);
  final c = q - m * p;
  final line = 'y = ${lin(m, 0)} + n';
  return _item(signedQ(
    r,
    '직선 ${fga(line)} 함수 y = ${ratStd(k, p, q)}의 그래프와 한 점에서만 만나도록 하는 모든 실수 n의 값의 합은?',
    2 * c,
    'x − p를 X로 두면(X = ${xm(p)}) {$k/X}${tail(q)} = ${lin(m, 0, 'X')}${tail(m * p)} + n, 양변에 X를 곱해 정리하면 ${coefOf(m, 'X²')} + (n − ${par(c)})X − $k = 0이에요.\n'
        'X = 0은 근이 아니니 이 이차방정식이 중근을 가져야 해요(1학기 판별식). D = (n − ${par(c)})² − ${4 * -m * k} = 0에서 n = ${numText(c)} ± $root.\n'
        '합은 ${fyo(numText(2 * c))}.\n'
        '발상 트리거: 곡선과 직선이 「한 점에서만」 만나면 식을 하나로 합쳐 판별식 D = 0. 두 n은 ${numText(c)}에 대하여 대칭이라 합은 근과 계수의 관계로도 바로 나와요.',
  ));
}

ElemAdvancedItem h1FnLv3(Random r, int i) => switch (i % 7) {
      0 => _lv3Hap(r),
      1 => _lv3Dec(r),
      2 => _lv3Tan(r),
      3 => h1FnHardGenLv3(r, 0),
      4 => h1FnHardGenLv3(r, 1),
      5 => h1FnHardGenLv3(r, 2),
      _ => h1FnHardGenLv3(r, 3),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// f(x) = √(x − p) + q와 역함수 g의 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv4Hap(Random r) {
  final p = nz(r, -3, 3), q = nz(r, -3, 3);
  if (p == q) return _lv4Hap(r);
  final f = '√{${xm(p)}}${tail(q)}';
  final d = p - q, cnt = d < 0 ? 1 : (d == 0 ? 2 : 0);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final lo = truth ? q : p;
        return (
          text: 'g의 정의역은 {x | x ≥ ${numText(lo)}}이다.',
          truth: lo == q,
          why: 'g의 정의역은 f의 치역 {y | y ≥ ${numText(q)}}과 같아요.',
        );
      case 1:
        final w = rnd(r, 1, 3), v = w * w + p, s = _shown(r, v, truth);
        return (
          text: 'g(${numText(q + w)}) = ${numText(s)}이다.',
          truth: s == v,
          why: 'f(t) = ${numText(q + w)}에서 √{${xm(p, 't')}} = ${fira(w)} t = ${fyo(numText(v))}.',
        );
      case 2:
        final s = truth ? cnt : (cnt + 1) % 3;
        return (
          text: '두 함수 y = f(x), y = g(x)의 그래프의 교점의 개수는 $s이다.',
          truth: s == cnt,
          why: 'f는 증가함수라 교점은 y = x 위에 있어요. √{${xm(p)}} = t(t ≥ 0)로 두면 t${tail(q)} = t²${tail(p)}, t² − t${tail(d)} = 0의 0 이상인 근의 개수를 세면 $cnt개예요.',
        );
      case 3:
        return truth
            ? (text: 'g의 정의역에 속하는 모든 x에 대하여 (f∘g)(x) = x이다.', truth: true, why: 'f와 g는 서로 역함수라 g의 정의역 안에서 f(g(x)) = x예요.')
            : (text: '모든 실수 x에 대하여 (g∘f)(x) = x이다.', truth: false, why: 'f는 x ≥ ${numText(p)}에서만 정의돼요. x < ${numText(p)}이면 f(x)부터 정의되지 않아요.');
      default:
        return truth
            ? (text: 'f(a) = b이면 g(b) = a이다.', truth: true, why: '역함수의 뜻 그대로예요. f(a) = b이면 g(b) = a이고, 그 역도 성립해요.')
            : (text: '함수 y = g(x)의 그래프는 포물선 y = (${xm(q)})²${tail(p)} 전체이다.', truth: false, why: 'g의 정의역이 x ≥ ${fira(numText(q))} 포물선의 오른쪽 절반만이에요.');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  if (!stmts.any((s) => s.truth)) return _lv4Hap(r);
  return _item(hapQ('함수 f(x) = $f의 역함수를 g라 할 때,', stmts));
}

/// 시작점 왼쪽 점을 지나는 직선과 무리함수가 두 점에서 만나는 기울기의 범위.
ElemAdvancedItem _lv4Range(Random r) {
  final (c, s) = pick<(int, int)>(r, const [(1, 1), (1, 2), (2, 1), (3, 1), (1, 3), (2, 2)]);
  final a = 4 * c * s * s;
  final p = rnd(r, -3, 3), q = rnd(r, -3, 3);
  return _item(numQ(
    '함수 y = ${rootFn(a, p, q)}의 그래프와 ${fga('직선 y = m(${xm(p - c)})${tail(q)}')} 서로 다른 두 점에서 만나도록 하는 실수 m의 값의 범위가 α < m < β일 때, α + β의 값은?',
    s,
    'x − ${par(p)} = X(X ≥ 0)로 두면 √{${a}X} = m(X + $c)이에요.\n'
        '풀이 1(판별식만): 양변을 제곱해 m²X² + (${2 * c}m² − $a)X + ${c * c}m² = 0, D = $a² − ${4 * a * c}m² > 0에서 −$s < m < ${fira(s)} α + β = 0이라고 하면 틀려요. '
        '제곱하면서 m(X + $c) ≥ 0 조건과 X ≥ 0 조건이 사라졌거든요.\n'
        '풀이 2(그래프): 직선은 늘 점 (${numText(p - c)}, ${numText(q)})를 지나요. m ≤ 0이면 X ≥ 0에서 직선이 y = ${numText(q)} 아래라 많아야 시작점 한 곳에서 만나고, '
        'm을 키우면 두 점에서 만나다가 접할 때(m = $s) 한 점이 돼요. 그래서 0 < m < ${fira(s)} α + β = ${fyo(s)}.\n'
        '발상 트리거: 무리함수와 직선은 「정점을 지나며 도는 직선」으로 보고, 접할 때와 시작점을 지날 때를 경계로 잡아요. 판별식은 접하는 순간만 알려 줘요.',
  ));
}

/// X = {1, …, n}에서 X로의 함수 개수(직접 세기).
int _countMaps(int n, bool Function(List<int> f) ok) {
  var total = 0;
  final f = List<int>.filled(n, 0);
  void go(int i) {
    if (i == n) {
      if (ok(f)) total++;
      return;
    }
    for (var v = 0; v < n; v++) {
      f[i] = v;
      go(i + 1);
    }
  }

  go(0);
  return total;
}

int _choose(int n, int k) {
  var v = 1;
  for (var i = 0; i < k; i++) {
    v = v * (n - i) ~/ (i + 1);
  }
  return v;
}

ElemAdvancedItem _lv4Count(Random r) {
  final v = rnd(r, 0, 4);
  final n = v == 1 ? rnd(r, 3, 4) : rnd(r, 3, 5);
  final x = _rangeText(n);
  bool bij(List<int> f) => f.toSet().length == f.length;
  switch (v) {
    case 0:
      final ans = _countMaps(n, (f) => [for (var i = 0; i < n; i++) f[f[i]] == i].every((e) => e));
      return _item(numQ('집합 X = $x에서 X로의 함수 f 중에서 f∘f가 항등함수인 것의 개수는?', ans,
          'f∘f = I이면 f(f(x)) = x라 f는 일대일대응이고, 각 원소는 자기 자신으로 가거나(f(a) = a) 다른 원소와 서로 바꿔요(f(a) = b, f(b) = a).\n'
          '바꾸는 쌍의 수로 나눠 세면 ${fyo(ans)}.\n발상 트리거: f∘f = I는 「화살표를 두 번 따라가면 제자리」, 곧 고정점과 맞바꿈 쌍만으로 이루어져요.'));
    case 1:
      final ans = _countMaps(n, (f) => [for (var i = 0; i < n; i++) f[f[i]] == f[i]].every((e) => e));
      return _item(numQ('집합 X = $x에서 X로의 함수 f 중에서 f∘f = f인 것의 개수는?', ans,
          'f(f(x)) = f(x)는 「치역의 원소 y는 f(y) = y」라는 뜻이에요. 치역을 먼저 고르고(원소 k개), 나머지 원소를 치역의 원소 중 하나로 보내요.\n'
          '치역의 크기별로 더하면 ${fyo(ans)}.\n발상 트리거: 합성 조건은 「치역에서 어떻게 움직이는가」로 바꿔 읽어요.'));
    case 2:
      final ans = _countMaps(n, (f) => [for (var i = 0; i < n; i++) f[f[f[i]]] == i].every((e) => e));
      return _item(numQ('집합 X = $x에서 X로의 함수 f 중에서 f∘f∘f가 항등함수인 것의 개수는?', ans,
          'f∘f∘f = I이면 f는 일대일대응이고, 각 원소는 고정되거나 세 원소가 a → b → c → a로 돌아요(두 원소 맞바꿈은 세 번 하면 제자리가 아니에요).\n'
          '세 원소짜리 고리의 수로 나눠 세면 ${fyo(ans)}.'));
    case 3:
      final ans = _countMaps(n, (f) => bij(f) && [for (var i = 0; i < n; i++) f[i] != i].every((e) => e));
      return _item(numQ('집합 X = $x에서 X로의 일대일대응 f 중에서 모든 x에 대하여 f(x) ≠ x인 것의 개수는?', ans,
          '일대일대응 ${factorial(n)}개 중 고정점이 있는 것을 빼요. 직접 나열하거나 포함 · 배제로 세면 ${fyo(ans)}.\n'
          '발상 트리거: 「모든 x에서 ≠」는 여사건(어떤 x에서 =)을 빼는 쪽이 빨라요.'));
    default:
      final m = rnd(r, 4, 7);
      final strict = r.nextBool();
      final ans = strict ? _choose(m, 3) : _choose(m + 2, 3);
      return _item(numQ(
          '집합 X = {1, 2, 3}에서 집합 Y = ${fro(_rangeText(m))}의 함수 f 중에서 f(1) ${strict ? '<' : '≤'} f(2) ${strict ? '<' : '≤'} f(3)인 것의 개수는?',
          ans,
          strict
              ? 'Y에서 서로 다른 세 수를 고르면 작은 순서로 f(1), f(2), f(3)이 정해져요. $m개 중 3개를 고르는 경우의 수라 ${fyo(ans)}.'
              : '같은 수를 여러 번 골라도 되는 세 수를 작은 순서로 놓으면 돼요. 서로 다른 ${m + 2}개 중 3개를 고르는 수와 같아 ${fyo(ans)}.'));
  }
}

/// 1부터 n까지 집합 글.
String _rangeText(int n) => setText([for (var i = 1; i <= n; i++) i]);

ElemAdvancedItem h1FnLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Hap(r),
      1 => _lv4Range(r),
      2 => _lv4Count(r),
      3 => h1FnHardGenLv4(r, 0),
      _ => h1FnHardGenLv4(r, 1),
    };

final ElemAdvancedLadder h1FnLadder = ElemAdvancedLadder(
  unitId: 'h1-fn',
  treeId: '고1-함수-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '합성 · 역함수 ㄱ·ㄴ·ㄷ · 이어 붙인 일대일대응 · 풀이 비교',
      summary: '두 일차함수의 합성 · 역함수를 ㄱ·ㄴ·ㄷ으로 판단하고, 구간별 함수가 일대일대응이 될 조건을 찾고, (f⁻¹∘f⁻¹)(k)의 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 합성 · 역함수', '구간별 함수의 일대일대응', '풀이 1 vs 풀이 2 역함수 값', '반복 합성의 순환과 부등식', '함수와 역함수 사이 넓이', '유리함수 정수점 개수의 역조건', '무리함수 합성의 정의역과 치역'],
      seconds: 80,
      gen: h1FnLv2,
      guideSource: h1FnGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '유리함수의 성질 · 감소함수의 교점 · 접하는 직선',
      summary: '유리함수의 성질을 ㄱ·ㄴ·ㄷ으로 가리고, 감소함수와 그 역함수의 y = x 밖 교점을 찾고, 유리함수에 접하는 직선을 판별식으로 구해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 유리함수', '감소함수와 역함수의 교점', '접하는 직선과 판별식', '절댓값 합성 방정식의 근의 개수', '구간별 함수의 역함수 존재', '유리함수와 절댓값 그래프의 교점', '무리함수와 직선의 두 교점'],
      seconds: 100,
      gen: h1FnLv3,
      guideSource: h1FnGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '무리함수와 역함수 ㄱ·ㄴ·ㄷ · 도는 직선의 범위 · 함수의 개수',
      summary: '무리함수와 역함수의 성질을 판단하고, 정점을 지나는 직선이 두 점에서 만나는 범위를 그래프로 구하고, 합성 조건을 만족하는 함수를 세요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 무리함수 · 역함수', '두 점에서 만나는 기울기 범위', '조건을 만족하는 함수의 개수', '절댓값 이차함수의 일대일대응', '구간별 합성 방정식의 실근'],
      seconds: 120,
      gen: h1FnLv4,
      guideSource: h1FnGuideLv4,
    ),
  ],
);
