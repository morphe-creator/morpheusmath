/// 고2 「적분」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 정적분의 성질 · 대칭성 ㄱ·ㄴ·ㄷ, 정적분으로 정의된 함수의 극값,
///   「풀이 1 vs 풀이 2」 전개 후 적분 vs 대칭성 활용.
/// - Lv 3 심화: g(x) = ∫_{0}{x}f(t)dt의 그래프 해석 ㄱ·ㄴ·ㄷ, 넓이가 같을 때 미정계수(정적분 = 0),
///   「풀이 1 vs 풀이 2」 전개 후 적분 vs 평행이동 · 6분의 공식.
/// - Lv 4 최상위: 정적분으로 정의된 함수의 실근 · 극값 ㄱ·ㄴ·ㄷ, 두 곡선으로 둘러싸인 넓이의 최솟값 · 비율,
///   「풀이 1 vs 풀이 2」 직접 적분 vs 평행이동 · 대칭(부호 소거).
///
/// 칸은 끝에 붙이기만 하면 Lv 5 · 6으로 늘릴 수 있다(ElemAdvancedLadder.steps).
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_integ_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger) {
  final p = hapQ(lead, stmts);
  return _item(ElemProblem(prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));
}

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger'));
}

/// 계수 붙인 인수 글: 1 → '', −1 → '−', 3 → '3'.
String _lead(int s) => s == 1 ? '' : (s == -1 ? '−' : numText(s));

/// 서로 다른 두 정수 p < q(간격 [lo]~[hi]).
(int, int) _pq(Random r, {int lo = 1, int hi = 3, int from = -2, int to = 3}) {
  while (true) {
    final (p, q) = twoDistinct(r, from, to);
    if (q - p >= lo && q - p <= hi) return (p, q);
  }
}

// ───────────────────────── Lv 2 ─────────────────────────

/// 삼차함수의 정적분 성질 · 대칭성 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final c = [nz(r, -2, 2), nz(r, -3, 3), nz(r, -4, 4), rnd(r, -4, 4)];
    final odd = [c[0], 0, c[2], 0], even = [c[1], 0, c[3]];
    final a = rnd(r, 1, 2);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    final full = defInt(c, -a, a);
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? full : pick(r, [full + fi(1), -full, fi(2) * defInt(c, 0, a)]);
          if (!truth && shown == full) return null;
          return (text: '${defi(-a, a, 'f(x)')} = ${shown.text}이다.', truth: truth,
              why: '홀수 차 항은 원점에 대하여 대칭이라 0, 짝수 차 항은 y축에 대하여 대칭이라 2배예요. 2${defiP(0, a, even)} = ${fyo(full.text)}');
        case 1:
          final v3 = pickDistinct(r, 3, -2, 3)..shuffle(r);
          final x1 = v3[0], x2 = v3[1], x3 = v3[2];
          if (truth) {
            return (text: '${defi(x1, x2, 'f(x)')} + ${defi(x2, x3, 'f(x)')} = ${defi(x1, x3, 'f(x)')}이다.', truth: true,
                why: '세 수의 대소와 관계없이 구간을 이어 붙일 수 있어요');
          }
          if (defInt(c, x1, x3).isZero) return null;
          return (text: '${defi(x1, x2, 'f(x)')} + ${defi(x2, x3, 'f(x)')} = ${defi(x3, x1, 'f(x)')}이다.', truth: false,
              why: '이어 붙이면 ${defi(x1, x3, 'f(x)')} = ${fyo(defInt(c, x1, x3).text)}. ${defi(x3, x1, 'f(x)')} = ${fira(defInt(c, x3, x1).text)} 부호가 달라요');
        case 2:
          if (truth) {
            return (text: '${defi(-a, a, 'f(x)')} = 2${defiP(0, a, even)}이다.', truth: true, why: '${fen(poly(odd))} 원점에 대하여 대칭이라 [−$a, $a]에서 0이 돼요');
          }
          if (defInt(odd, 0, a).isZero) return null;
          return (text: '${defi(-a, a, 'f(x)')} = 2${defi(0, a, 'f(x)')}이다.', truth: false,
              why: 'f(x)의 그래프는 y축에 대하여 대칭이 아니에요. 홀수 차 항 ${fen(poly(odd))} 지워지고 짝수 차 항만 2배가 돼요');
        default:
          final xc = polyMul([1, 0], c);
          final v = defInt(xc, -a, a);
          final shown = truth ? v : pick(r, [v + fi(1), -v, fi(0)]);
          if (!truth && shown == v) return null;
          final xeven = [for (var j = 0; j < xc.length; j++) (xc.length - 1 - j).isEven ? xc[j] : 0];
          return (text: '${defi(-a, a, 'xf(x)')} = ${shown.text}이다.', truth: truth,
              why: 'xf(x) = ${fira(poly(xc))} 짝수 차 항만 남아 2${defiP(0, a, xeven)} = ${fyo(v.text)}');
      }
    }

    final stmts = <HapStmt>[];
    for (var j = 0; j < 3; j++) {
      final s = make(kinds[j], want[j]);
      if (s != null) stmts.add(s);
    }
    if (stmts.length < 3) continue;
    if ([for (final s in stmts) s.truth].toString() != want.toString()) continue;
    return _hap('함수 f(x) = ${poly(c)}에 대하여', stmts, '[−a, a] 구간이 보이면 먼저 홀수 차 항(원점에 대하여 대칭)을 지우고 짝수 차 항만 2배 해요. 구간 이어 붙이기는 「끝이 다음 시작」인지만 봐요.');
  }
}

/// g(x) = ∫_{a}{x}s(t − p)(t − q)dt의 극값.
ElemAdvancedItem _lv2Ext(Random r) {
  final (p, q) = _pq(r);
  final s = pick<int>(r, const [1, 3, -3, 6, -1]);
  final a = rnd(r, -1, 1);
  final c = [for (final w in polyMul([1, -p], [1, -q])) s * w];
  final gp = defInt(c, a, p), gq = defInt(c, a, q);
  final mx = s > 0 ? gp : gq, mn = s > 0 ? gq : gp;
  final kind = r.nextInt(3);
  final inner = q == 0 ? '${_lead(s)}${tf(q)}${tf(p)}' : '${_lead(s)}${tf(p)}${tf(q)}';
  final body = s < 0 ? '{$inner}' : inner;
  final head = '함수 g(x) = ${intHead(a, 'x')}${body}dt의';
  final (label, ans) = switch (kind) { 0 => ('극댓값과 극솟값의 차', mx - mn), 1 => ('극댓값', mx), _ => ('극솟값', mn) };
  final gd = q == 0 ? '${_lead(s)}${xf(q)}${xf(p)}' : '${_lead(s)}${xf(p)}${xf(q)}';
  final why = 'g′(x) = ${fira(gd)} x = ${numText(s > 0 ? p : q)}에서 극대, x = ${numText(s > 0 ? q : p)}에서 극소예요. '
      '극댓값 ${mx.text}, 극솟값 ${fira(mn.text)} ${fen(label)} ${fyo(ans.text)}';
  return _item(frOrSigned(r, '$head ${fen(label)}?', ans, [-ans, ans + fi(1), ans * fi(2), sixth(s, p, q) * fi(2)],
      '$why.\n발상 트리거: 정적분으로 정의된 함수는 먼저 미분해 g′(x) = (적분할 식에 x를 넣은 것)으로 바꿔요. 극댓값과 극솟값의 차는 ${defi(p, q, 'g′(x)')}의 크기라 6분의 공식 {${s.abs()} × ${q - p}³/6}으로도 바로 나와요.'));
}

/// 풀이 비교: ∫_{−a}{a}(x + p)(x² + q)dx.
ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final a = rnd(r, 1, 3), p = nz(r, -3, 3), q = nz(r, -4, 4);
    final ex = polyMul([1, p], [1, 0, q]);
    final v = defInt(ex, -a, a);
    final odd = [1, 0, q, 0], even = [p, 0, p * q];
    final w1 = antiAt(ex, a) + antiAt(ex, -a);
    final w2 = fi(2) * defInt(odd, 0, a);
    if (w1 == v || w2 == v) continue;
    final f = '${xf(-p)}(${poly([1, 0, q])})';
    final g1 = '풀이 1: 전개하면 ${poly(ex)}이고, 한 부정적분 F(x)에 대하여 F($a) − F(−$a)의 값을 계산하면 ${v.text}이다.';
    final b1 = '풀이 1: 전개하면 ${poly(ex)}이고, 한 부정적분 F(x)에 대하여 F($a) + F(−$a)의 값을 계산하면 ${w1.text}이다.';
    final g2 = '풀이 2: ${fen(poly(odd))} 원점에 대하여 대칭이므로 0이고, ${fen(poly(even))} y축에 대하여 대칭이므로 2${defiP(0, a, even)} = ${v.text}이다.';
    final b2 = '풀이 2: ${fen(poly(odd))} y축에 대하여 대칭이므로 2배하고, ${fen(poly(even))} 원점에 대하여 대칭이므로 0이라 2${defiP(0, a, odd)} = ${w2.text}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('${intHead(-a, a)}${f}dx의 값을', variant, (g1, g2), (b1, b2), [
      '풀이 1은 전개해서 그대로, 풀이 2는 대칭성으로 구했어요. 둘 다 ${fyo(v.text)}.',
      '풀이 1은 옳아요. 풀이 2는 대칭을 거꾸로 썼어요. 홀수 차 항이 원점에 대하여 대칭이라 0이고, 짝수 차 항이 2배예요. 바른 값은 ${fyo(v.text)}.',
      '풀이 1은 위끝 값과 아래끝 값을 더했어요. 정적분은 F(위끝) − F(아래끝)이에요. 풀이 2가 옳고 값은 ${fyo(v.text)}.',
      '풀이 1은 F(위끝)과 F(아래끝)을 더했고, 풀이 2는 대칭을 거꾸로 썼어요. 바른 값은 ${fyo(v.text)}.',
    ], '[−a, a]에서 곱의 꼴은 전개해서 「홀수 차 항 → 0, 짝수 차 항 → 2배」로 처리하면 계산이 절반으로 줄어요. 전개만 하고 그대로 적분해도 되지만 빼는 순서를 꼭 지켜요.');
  }
}

ElemAdvancedItem h2IntegLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Ext(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// g(x) = ∫_{0}{x}f(t)dt, f(x) = 6s(x − p)(x − q) ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  while (true) {
    final want = _target(r);
    final s = pick<int>(r, const [1, -1]);
    final (p, q) = _pq(r, lo: 1, hi: 3);
    final f = [for (final w in polyMul([1, -p], [1, -q])) 6 * s * w];
    final g = antiInt(f);
    final top = s > 0 ? p : q, low = s > 0 ? q : p;
    final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
    bool incOn(int u, int w) => s > 0 ? (w <= p || u >= q) : (u >= p && w <= q);
    final gp = polyAt(g, p), gq = polyAt(g, q);
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final t = truth ? top : low;
          return (text: '함수 g(x)는 x = ${numText(t)}에서 극대이다.', truth: truth,
              why: 'g′(x) = f(x)의 부호가 양에서 음으로 바뀌는 곳은 x = ${numText(top)}이라 ${truth ? '극대예요' : 'x = ${numText(t)}에서는 극소예요'}');
        case 1:
          final ivs = <(int, int)>[
            for (var u = -3; u <= 4; u++)
              for (final w in [u + 1, u + 2])
                if (w <= 5 && incOn(u, w) == truth) (u, w),
          ];
          final (u, w) = pick(r, ivs);
          return (text: '함수 g(x)는 열린구간 (${numText(u)}, ${numText(w)})에서 증가한다.', truth: truth,
              why: 'g′(x) = f(x) > 0인 곳에서 증가해요. (${numText(u)}, ${numText(w)})에서는 ${truth ? 'f(x) ≥ 0이에요' : 'f(x) < 0인 부분이 있어요'}');
        case 2:
          final big = gp > gq;
          final text = truth == big ? 'g(${numText(p)}) > g(${numText(q)})이다.' : 'g(${numText(p)}) < g(${numText(q)})이다.';
          return (text: text, truth: truth, why: 'g(${numText(p)}) = ${numText(gp)}, g(${numText(q)}) = ${fyo(numText(gq))}. ${numText(p)} < x < ${numText(q)}에서 f(x)${s > 0 ? ' < 0이라 감소해요' : ' > 0이라 증가해요'}');
        case 3:
          final m = rnd(r, -2, 3);
          final v = polyAt(g, m);
          final shown = truth ? v : v + pick<int>(r, const [1, -1, 2]);
          return (text: 'g(${numText(m)}) = ${numText(shown)}이다.', truth: truth,
              why: 'g(x) = ${fira(poly(g))} g(${numText(m)}) = ${fyo(numText(v))}');
        default:
          final three = gp.sign * gq.sign < 0;
          if (three != truth) return null;
          return (text: '방정식 g(x) = 0은 서로 다른 세 실근을 갖는다.', truth: truth,
              why: '극값 g(${numText(p)}) = ${numText(gp)}, g(${numText(q)}) = ${fira(numText(gq))} ${three ? '부호가 서로 달라 x축과 세 번 만나요' : '부호가 서로 다르지 않아 세 번 만나지 않아요'}');
      }
    }

    final stmts = <HapStmt>[];
    for (var j = 0; j < 3; j++) {
      final st = make(kinds[j], want[j]);
      if (st != null) stmts.add(st);
    }
    if (stmts.length < 3) continue;
    if ([for (final st in stmts) st.truth].toString() != want.toString()) continue;
    return _hap('함수 ${fwa('f(x) = ${poly(f)}')} 함수 g(x) = ${defi(0, 'x', 'f(t)', 't')}에 대하여', stmts,
        'g(x) = ∫_{0}{x}f(t)dt는 g′(x) = f(x), g(0) = 0 두 가지로 읽어요. f(x)의 부호표가 곧 g(x)의 증감표예요.');
  }
}

/// 넓이가 같을 조건(정적분 = 0)으로 미정계수 구하기.
ElemAdvancedItem _lv3Equal(Random r) {
  final kind = r.nextInt(3);
  switch (kind) {
    case 0:
      final p = rnd(r, 1, 3);
      return _item(numQ('곡선 y = ${xf(p)}(x − k)와 y축 및 x축으로 둘러싸인 부분의 넓이와 이 곡선과 x축으로 둘러싸인 부분의 넓이가 같을 때, 상수 k의 값은? (단, k > $p)', 3 * p,
          '두 넓이가 같으면 x축 위쪽과 아래쪽이 지워져 ${intHead(0, 'k')}${xf(p)}(x − k)dx = 0이에요. 계산하면 {k³/3} − {($p + k)k²/2} + ${coefOf(p, 'k²')} = {k²(${3 * p} − k)/6} = 0이라 k = ${fyo(numText(3 * p))}.\n'
          '발상 트리거: 「두 부분의 넓이가 같다」는 「x축 위 넓이 − 아래 넓이 = 0」, 곧 처음부터 끝까지의 정적분이 0이라는 뜻이에요.'));
    case 1:
      final p = rnd(r, 1, 3);
      return _item(numQ('곡선 y = x${xf(p)}(x − k)와 x축으로 둘러싸인 두 부분의 넓이가 같을 때, 상수 k의 값은? (단, k > $p)', 2 * p,
          '두 부분의 넓이가 같으면 ${intHead(0, 'k')}x${xf(p)}(x − k)dx = 0이에요. 계산하면 {k³(${2 * p} − k)/12} = 0이라 k = ${fyo(numText(2 * p))}.\n'
          '발상 트리거: 넓이가 같다 → 정적분 = 0. 삼차함수는 가운데 근이 양 끝 근의 한가운데일 때(점대칭) 두 넓이가 같아요.'));
    default:
      final p = pick<int>(r, const [2, 4, 6]);
      return _item(numQ('곡선 y = ${poly([-1, p, 0])}와 x축 및 직선 x = k로 둘러싸인 두 부분의 넓이가 같을 때, 상수 k의 값은? (단, k > $p)', 3 * p ~/ 2,
          '두 부분의 넓이가 같으면 ${defiP(0, 'k', [-1, p, 0])} = 0이에요. −{k³/3} + {${coefOf(p, 'k²')}/2} = 0이라 k = ${fyo(numText(3 * p ~/ 2))}.\n'
          '발상 트리거: 넓이를 하나씩 구해 같다고 놓지 말고, 한 번에 「0부터 k까지의 정적분 = 0」으로 세우면 식이 하나로 끝나요.'));
  }
}

/// 풀이 비교: ∫_{p}{q}(x − p)(x − q)dx (전개 vs 평행이동 · 6분의 공식).
ElemAdvancedItem _lv3Compare(Random r) {
  final (p, q) = _pq(r, lo: 1, hi: 4);
  final d = q - p;
  final c = polyMul([1, -p], [1, -q]);
  final v = Fr(-d * d * d, 6);
  final F = frPoly([...antiCoef(c), fi(0)]);
  final g1 = '풀이 1: 전개하면 ${poly(c)}이고, 한 부정적분 $F에 위끝 ${numText(q)}, 아래끝 ${feul(numText(p))} 넣어 빼면 ${v.text}이다.';
  final b1 = '풀이 1: 전개하면 ${poly(c)}이고, 한 부정적분 $F에 아래끝 ${feul(numText(p))} 넣은 값에서 위끝 ${feul(numText(q))} 넣은 값을 빼면 ${(-v).text}이다.';
  final shift = p == 0 ? '' : '${xm(p)} = u로 평행이동하면 ';
  final g2 = '풀이 2: $shift${intHead(0, d)}u(u − $d)du = −{$d³/6} = ${v.text}이다.';
  final b2 = '풀이 2: $shift${intHead(0, d)}u(u − $d)du = −{$d³/3} = ${Fr(-d * d * d, 3).text}이다.';
  final variant = rnd(r, 0, 3);
  return _compare('${intHead(p, q)}${xf(p)}${xf(q)}dx의 값을', variant, (g1, g2), (b1, b2), [
    '풀이 1은 전개해서, 풀이 2는 평행이동한 뒤 6분의 공식으로 구했어요. 둘 다 ${fyo(v.text)}.',
    '풀이 1은 옳아요. 풀이 2는 6으로 나눌 것을 3으로 나눴어요. ∫_{α}{β}(x − α)(x − β)dx = −{(β − α)³/6}이에요. 바른 값은 ${fyo(v.text)}.',
    '풀이 1은 아래끝 값에서 위끝 값을 뺐어요. 정적분은 F(위끝) − F(아래끝)이에요. 풀이 2가 옳고 값은 ${fyo(v.text)}.',
    '풀이 1은 빼는 순서를 바꿨고, 풀이 2는 6 대신 3으로 나눴어요. 바른 값은 ${fyo(v.text)}.',
  ], '(x − α)(x − β)를 α부터 β까지 적분하면 늘 −{(β − α)³/6}이에요. 두 근이 적분 구간의 양 끝이면 전개하지 말고 공식(또는 평행이동)으로 끝내요.');
}

ElemAdvancedItem h2IntegLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Equal(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// g(x) = ∫_{a}{x}6(t − p)(t − q)dt ㄱ·ㄴ·ㄷ(실근 · 극값).
ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final want = _target(r);
    final (p, q) = _pq(r, lo: 1, hi: 3);
    final a = rnd(r, -2, 3);
    final f = [for (final w in polyMul([1, -p], [1, -q])) 6 * w];
    final G = antiInt(f);
    final ga = polyAt(G, a);
    final g = [G[0], G[1], G[2], G[3] - ga];
    final mx = polyAt(g, p), mn = polyAt(g, q);
    final roots = (mx > 0 && mn < 0) ? 3 : ((mx == 0 || mn == 0) ? 2 : 1);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? roots : pick<int>(r, [for (final n in const [1, 2, 3]) if (n != roots) n]);
          return (text: '방정식 g(x) = 0의 서로 다른 실근의 개수는 $shown이다.', truth: truth,
              why: 'g(${numText(a)}) = 0이고 극댓값 g(${numText(p)}) = ${numText(mx)}, 극솟값 g(${numText(q)}) = ${fira(numText(mn))} 실근은 ${fyo('$roots개')}');
        case 1:
          final shown = truth ? mx : mx + pick<int>(r, const [1, -1, 2, -2]);
          return (text: '함수 g(x)의 극댓값은 ${numText(shown)}이다.', truth: truth,
              why: 'g(x) = ${fira(poly(g))} 극댓값은 g(${numText(p)}) = ${fyo(numText(mx))}');
        case 2:
          final cnt = max(0, mx - mn - 1);
          final shown = truth ? cnt : cnt + pick<int>(r, const [1, 2]);
          return (text: '방정식 g(x) = k가 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는 $shown이다.', truth: truth,
              why: '${numText(mn)} < k < ${numText(mx)}일 때 세 실근이라 정수 k는 ${fyo('$cnt개')}');
        default:
          final t = truth ? pick<int>(r, [p, q]) : pick<int>(r, [for (var v = -3; v <= 4; v++) if (v != p && v != q) v]);
          return (text: '함수 g(x)는 x = ${numText(t)}에서 극값을 갖는다.', truth: truth,
              why: 'g′(x) = f(x) = 0이고 부호가 바뀌는 곳은 x = ${numText(p)}, x = ${numText(q)}뿐이라 ${truth ? '맞아요' : 'x = ${numText(t)}에서는 극값이 없어요'}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    if ([for (final st in stmts) st.truth].toString() != want.toString()) continue;
    return _hap('함수 ${fwa('f(x) = ${poly(f)}')} 함수 g(x) = ${defi(a, 'x', 'f(t)', 't')}에 대하여', stmts,
        '정적분으로 정의된 함수는 g′(x) = f(x)로 극대 · 극소 위치를, g(아래끝) = 0으로 그래프가 지나는 한 점을 얻어요. 극댓값 · 극솟값 두 수로 실근의 개수가 모두 정해져요.');
  }
}

/// 두 곡선으로 둘러싸인 넓이의 최솟값 · 비율.
ElemAdvancedItem _lv4Area(Random r) {
  if (r.nextBool()) {
    final p = rnd(r, -2, 2), s = rnd(r, 1, 3);
    final q = p * p + s * s;
    final v = Fr(4 * s * s * s, 3);
    return _item(frOrSigned(r, '점 ${feul(pt(p, q))} 지나는 직선과 곡선 y = x²으로 둘러싸인 부분의 넓이의 최솟값은?', v, [v * fi(2), Fr(8 * s * s * s, 6) / fi(2), v + fi(1)],
        '직선을 ${fro(p == 0 ? 'y = mx + $q' : 'y = m(${xm(p)}) + $q')} 놓으면 x² − mx${termS(p, 'm')} − $q = 0의 두 근 α, β 사이가 넓이예요. (β − α)² = m²${termS(-4 * p, 'm')} + ${4 * q}${p == 0 ? '' : ' = (m${tail(-2 * p)})² + ${4 * s * s}'}이라 '
        'm = ${numText(2 * p)}일 때 가장 작아요. 그때 β − α = ${fira(numText(2 * s))} 넓이는 {${2 * s}³/6} = ${fyo(v.text)}.\n'
        '발상 트리거: 포물선과 직선 사이의 넓이는 {(β − α)³/6}이라 「두 교점 사이의 거리」만 가장 작게 만들면 돼요. 근과 계수의 관계로 (β − α)²을 m의 이차식으로 바꿔요.'));
  }
  final p = rnd(r, 1, 4), k = pick<int>(r, const [8, 27, 64]);
  final cube = k == 8 ? 2 : (k == 27 ? 3 : 4);
  final m = (cube - 1) * p;
  return _item(numQ('곡선 y = ${poly([1, -p, 0])}와 x축으로 둘러싸인 부분의 넓이를 S₁, 곡선 y = ${poly([1, -p, 0])}와 직선 y = mx로 둘러싸인 부분의 넓이를 S₂라 하자. '
          'S₂ = ${k}S₁일 때, 양수 m의 값은?', m,
      'S₁ = {$p³/6}이에요. x² − ${coefOf(p, 'x')} = mx에서 x = 0, x = $p + m이라 S₂ = {($p + m)³/6}이에요. ($p + m)³ = $k × $p³에서 $p + m = ${cube * p}, m = ${fyo(numText(m))}.\n'
      '발상 트리거: 6분의 공식은 넓이를 「두 교점 사이 거리의 세제곱」으로 바꿔 줘요. 넓이의 비가 k배이면 거리의 비는 k의 세제곱근배예요.'));
}

/// 풀이 비교: ∫_{h−a}{h+a}{(x − h)³ + c(x − h) + d}dx (직접 적분 vs 평행이동 · 대칭).
ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final h = nz(r, -2, 2), a = rnd(r, 1, 2), cc = rnd(r, -3, 3), d = nz(r, -4, 4);
    final u = [1, -h];
    final ex = polyAdd(polyAdd(polyMul(polyMul(u, u), u), [cc * 1, -cc * h]), [d]);
    final v = defInt(ex, h - a, h + a);
    final w1 = antiAt(ex, h + a);
    if (w1 == v) continue;
    final g1 = '풀이 1: 한 부정적분 F(x) = ${frPoly([...antiCoef(ex), fi(0)])}에 대하여 F(${numText(h + a)}) − F(${numText(h - a)})의 값을 계산하면 ${v.text}이다.';
    final b1 = '풀이 1: 한 부정적분 F(x) = ${frPoly([...antiCoef(ex), fi(0)])}에 대하여 F(${numText(h + a)})만 계산하면 ${w1.text}이다.';
    final g2 = '풀이 2: ${xm(h)} = u로 평행이동하면 ${defi(-a, a, poly([1, 0, cc, d], 'u'), 'u')}이고, 홀수 차 항은 0이므로 2${defi(0, a, numText(d), 'u')} = ${v.text}이다.';
    final b2 = '풀이 2: ${xm(h)} = u로 평행이동하면 ${defi(-a, a, poly([1, 0, cc, d], 'u'), 'u')}이고, 모든 항이 원점에 대하여 대칭이므로 0이다.';
    final variant = rnd(r, 0, 3);
    return _compare('${defiP(h - a, h + a, ex)}의 값을', variant, (g1, g2), (b1, b2), [
      '풀이 1은 직접 적분했고, 풀이 2는 평행이동한 뒤 홀수 차 항을 지웠어요. 둘 다 ${fyo(v.text)}.',
      '풀이 1은 옳아요. 풀이 2는 상수항 ${numText(d)}까지 지웠어요. 상수항은 y축에 대하여 대칭이라 2배가 돼요. 바른 값은 ${fyo(v.text)}.',
      '풀이 1은 아래끝 값을 빼지 않았어요. 정적분은 F(위끝) − F(아래끝)이에요. 풀이 2가 옳고 값은 ${fyo(v.text)}.',
      '풀이 1은 아래끝 값을 빼지 않았고, 풀이 2는 상수항까지 지웠어요. 바른 값은 ${fyo(v.text)}.',
    ], '적분 구간의 한가운데가 h이면 x − h = u로 옮겨 [−a, a]로 바꿔요. 그러면 홀수 차 항은 부호가 소거되어 0, 짝수 차 항만 2배라 직접 적분보다 훨씬 짧아요.');
  }
}

ElemAdvancedItem h2IntegLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Area(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h2IntegLadder = ElemAdvancedLadder(
  unitId: 'h2-integ',
  treeId: '고2-적분-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '정적분의 성질 ㄱ·ㄴ·ㄷ · 정적분으로 정의된 함수의 극값 · 풀이 비교(전개 vs 대칭성)',
      summary: '정적분의 성질과 대칭성을 ㄱ·ㄴ·ㄷ으로 판단하고, 정적분으로 정의된 함수의 극값을 미분으로 구하고, 전개 후 적분과 대칭성 활용을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 정적분의 성질과 대칭성', '정적분으로 정의된 함수의 극값', '풀이 1 vs 풀이 2 전개 vs 대칭성'],
      seconds: 80,
      gen: h2IntegLv2,
      guideSource: h2IntegGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: 'g(x) = ∫f(t)dt 그래프 ㄱ·ㄴ·ㄷ · 넓이가 같을 조건 · 풀이 비교(전개 vs 평행이동 · 공식)',
      summary: '정적분으로 정의된 함수의 증가 · 감소 · 극값 · 실근을 ㄱ·ㄴ·ㄷ으로 가리고, 두 부분의 넓이가 같을 조건으로 미정계수를 구하고, 전개 후 적분과 평행이동 · 6분의 공식을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 정적분으로 정의된 함수의 그래프', '넓이가 같을 때 미정계수', '풀이 1 vs 풀이 2 전개 vs 평행이동 · 공식'],
      seconds: 100,
      gen: h2IntegLv3,
      guideSource: h2IntegGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '정적분으로 정의된 함수의 실근 · 극값 ㄱ·ㄴ·ㄷ · 넓이의 최솟값과 비율 · 풀이 비교(직접 적분 vs 대칭)',
      summary: '정적분으로 정의된 함수의 실근의 개수와 극값을 ㄱ·ㄴ·ㄷ으로 판단하고, 두 곡선으로 둘러싸인 넓이의 최솟값 · 비율 조건을 풀고, 직접 적분과 평행이동 · 대칭(부호 소거)을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 정적분으로 정의된 함수의 실근과 극값', '두 곡선 사이 넓이의 최솟값 · 비율', '풀이 1 vs 풀이 2 직접 적분 vs 대칭'],
      seconds: 120,
      gen: h2IntegLv4,
      guideSource: h2IntegGuideLv4,
    ),
  ],
);
