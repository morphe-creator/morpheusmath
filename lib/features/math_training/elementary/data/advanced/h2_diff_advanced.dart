/// 고2 「미분」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 삼차함수의 극값 · 증가 · 감소 ㄱ·ㄴ·ㄷ, 곡선 밖의 점에서 그은 두 접선의 접점,
///   「풀이 1 vs 풀이 2」 곱의 미분법(곱의 미분법 vs 전개 후 미분).
/// - Lv 3 심화: 도함수의 그래프 ㄱ·ㄴ·ㄷ, 곡선 밖의 점에서 그은 접선이 세 개일 조건,
///   「풀이 1 vs 풀이 2」 닫힌구간의 최댓값(후보 비교 vs 증감표).
/// - Lv 4 최상위: 삼차방정식의 실근의 개수 ㄱ·ㄴ·ㄷ, 사차방정식의 실근의 개수,
///   「풀이 1 vs 풀이 2」 모든 실수에서 성립하는 부등식(최솟값 vs 인수분해).
///
/// 칸은 끝에 붙이기만 하면 Lv 5 · 6으로 늘릴 수 있다(ElemAdvancedLadder.steps).
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_diff_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_diff_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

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
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) {
  final p = hapQ(lead, stmts, figure: figure);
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

/// 극값 x = p < q(간격 [lo]~[hi])를 고른다.
(int, int) _pq(Random r, {int lo = 1, int hi = 3}) {
  while (true) {
    final (p, q) = twoDistinct(r, -3, 3);
    if (q - p >= lo && q - p <= hi) return (p, q);
  }
}

// ───────────────────────── Lv 2 ─────────────────────────

/// 삼차함수 2x³ − 3(p + q)x² + 6pqx + k ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final (p, q) = _pq(r);
    final c = cubicPQ(p, q, rnd(r, -4, 4));
    final mx = polyAt(c, p), mn = polyAt(c, q);
    final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final s = truth ? pick<int>(r, [p, q]) : pick<int>(r, [for (var v = -4; v <= 4; v++) if (v != p && v != q) v]);
          return (text: '${dAt(s)} = 0이다.', truth: truth, why: 'f′(x) = 6${xf(p)}${fira(xf(q))} ${dAt(s)} = ${fyo(numText(polyAt(polyD(c), s)))}');
        case 1:
          final ivs = <(int, int)>[
            for (var u = -4; u <= 4; u++)
              for (final w in [u + 1, u + 2])
                if (w <= 4 && (p <= u && w <= q) == truth) (u, w),
          ];
          final (u, w) = pick(r, ivs);
          return (text: '함수 f(x)는 열린구간 (${numText(u)}, ${numText(w)})에서 감소한다.', truth: truth,
              why: '${numText(p)} ≤ x ≤ ${numText(q)}에서 f′(x) ≤ 0이라 감소해요. ${truth ? '${fen('(${numText(u)}, ${numText(w)})')} 그 안에 있어요' : '(${numText(u)}, ${numText(w)})에는 증가하는 부분이 있어요'}');
        case 2:
          final d = (q - p) * (q - p) * (q - p);
          final shown = truth ? d : d + pick<int>(r, const [1, -1, 2]);
          return (text: '함수 f(x)의 극댓값과 극솟값의 차는 ${numText(shown)}이다.', truth: truth,
              why: '극댓값 f(${numText(p)}) = ${numText(mx)}, 극솟값 f(${numText(q)}) = ${fira(numText(mn))} 차는 ${fyo(numText(d))}');
        case 3:
          final s = truth ? q : pick<int>(r, [p, q + 1, q - 1 == p ? q + 2 : q - 1]);
          return (text: '함수 f(x)는 x = ${numText(s)}에서 극소이다.', truth: truth,
              why: 'f′(x)의 부호가 음에서 양으로 바뀌는 곳은 x = ${numText(q)}뿐이라 ${truth ? '맞아요' : 'x = ${numText(s)}에서는 극소가 아니에요'}');
        default:
          return (text: '방정식 f(x) = 0은 서로 다른 세 실근을 갖는다.', truth: mx > 0 && mn < 0,
              why: '극댓값 ${numText(mx)}, 극솟값 ${fira(numText(mn))} ${mx > 0 && mn < 0 ? '극댓값은 양수, 극솟값은 음수라 x축과 세 번 만나요' : '두 값의 부호가 서로 다르지 않아 서로 다른 세 실근을 갖지 않아요'}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    if ([for (final s in stmts) s.truth].toString() != want.toString()) continue;
    return _hap('함수 ${fDef(c)}에 대하여', stmts, '삼차함수는 f′(x) = 0의 두 근으로 극대점 · 극소점을 먼저 찍어 두면 증가 · 감소 · 극값 · 실근 문장을 한 그림으로 판단할 수 있어요.');
  }
}

/// 곡선 밖의 점에서 y = x² + d에 그은 두 접선의 접점의 x좌표 α, β.
ElemAdvancedItem _lv2Tangent(Random r) {
  while (true) {
    final p = rnd(r, -3, 3), d = rnd(r, -3, 3), k = rnd(r, -6, 5);
    final e = k - d;
    if (e >= p * p) continue;
    final kind = r.nextInt(3);
    final (label, ans) = switch (kind) { 0 => ('α² + β²', 4 * p * p - 2 * e), 1 => ('(α − β)²', 4 * p * p - 4 * e), _ => ('α²β²', e * e) };
    return _item(signedQ(r, '점 ${pt(p, k)}에서 곡선 y = x²${tail(d)}에 그은 두 접선의 접점의 x좌표를 각각 α, β라 할 때, $label의 값은?', ans,
        '접점을 (t, t²${tail(d)})로 놓으면 접선은 y = 2tx − t²${tail(d)}이고, 점 ${feul(pt(p, k))} 지나니 ${poly([1, -2 * p, e], 't')} = 0이에요. '
        '두 근이 α, β라서 α + β = ${numText(2 * p)}, αβ = ${fyo(numText(e))}. $label = ${fyo(numText(ans))}.\n'
        '발상 트리거: 접점을 모르는 접선은 「접점 (t, f(t))」로 놓고 지나는 점을 넣어 t의 방정식을 만들어요. 접점끼리의 식은 근과 계수의 관계로 바로 구해요.'));
  }
}

/// 풀이 비교: (x² + p)(x + q)의 미분계수.
ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final p = nz(r, -4, 4), q = nz(r, -4, 4), a = nz(r, -3, 3);
    final v = 2 * a * (a + q) + a * a + p;
    if (2 * a == v || p * q == 0) continue;
    final u = [1, 0, p], w = [1, q];
    final ex = polyMul(u, w);
    final f = '${paren(poly(u))}${paren(poly(w))}';
    final g1 = '풀이 1: 곱의 미분법으로 f′(x) = 2x${paren(poly(w))} + (${poly(u)})이므로 ${dAt(a)} = ${numText(v)}이다.';
    final b1 = '풀이 1: 두 인수를 각각 미분하여 곱하면 f′(x) = 2x × 1 = 2x이므로 ${dAt(a)} = ${numText(2 * a)}이다.';
    final g2 = '풀이 2: 전개하면 f(x) = ${poly(ex)}이므로 f′(x) = ${poly(polyD(ex))}이고 ${dAt(a)} = ${numText(v)}이다.';
    final bd = [...polyD(ex)];
    bd[bd.length - 1] += ex.last;
    final b2 = '풀이 2: 전개하면 f(x) = ${poly(ex)}이므로 f′(x) = ${poly(bd)}이고 ${dAt(a)} = ${numText(v + ex.last)}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('함수 f(x) = $f에 대하여 ${dAt(a)}의 값을', variant, (g1, g2), (b1, b2), [
      '풀이 1은 곱의 미분법, 풀이 2는 전개한 뒤 미분했어요. 둘 다 ${dAt(a)} = ${fyo(numText(v))}.',
      '풀이 1은 옳아요. 풀이 2는 상수항 ${numText(ex.last)}${fnBatchim(numText(ex.last)) ? '을' : '를'} 미분해도 남겨 두었어요. 상수항의 도함수는 0이라 바른 값은 ${fyo(numText(v))}.',
      '풀이 1은 {f(x)g(x)}′ = f′(x)g′(x)처럼 계산했어요. 곱의 미분법은 f′(x)g(x) + f(x)g′(x)예요. 풀이 2가 옳고 값은 ${fyo(numText(v))}.',
      '풀이 1은 두 인수의 도함수를 곱했고, 풀이 2는 상수항을 미분하고도 남겼어요. 바른 값은 ${fyo(numText(v))}.',
    ], '곱의 꼴은 곱의 미분법이 빠르고, 전개가 쉬운 식은 전개해서 미분해도 돼요. 어느 쪽이든 「한 번에 하나만 미분」과 「상수항은 0」을 지켜요.');
  }
}

ElemAdvancedItem h2DiffLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Tangent(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// 도함수 y = f′(x) = s(x − r1)(x − r2)의 그래프 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  while (true) {
    final want = _target(r);
    final s = pick<int>(r, const [1, -1]);
    final (r1, r2) = _pq(r, lo: 2, hi: 4);
    final top = s > 0 ? r1 : r2, low = s > 0 ? r2 : r1;
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    bool incOn(int u, int w) => s > 0 ? (w <= r1 || u >= r2) : (u >= r1 && w <= r2);
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final t = truth ? top : low;
          return (text: '함수 f(x)는 x = ${numText(t)}에서 극대이다.', truth: truth,
              why: 'f′(x)의 부호가 양에서 음으로 바뀌는 곳은 x = ${numText(top)}이라 ${truth ? '극대예요' : 'x = ${numText(t)}에서는 극소예요'}');
        case 1:
          final ivs = <(int, int)>[
            for (var u = -4; u <= 4; u++)
              for (final w in [u + 1, u + 2])
                if (w <= 4 && incOn(u, w) == truth) (u, w),
          ];
          final (u, w) = pick(r, ivs);
          return (text: '함수 f(x)는 열린구간 (${numText(u)}, ${numText(w)})에서 증가한다.', truth: truth,
              why: '그래프가 x축보다 위(f′(x) > 0)인 곳에서 증가해요. (${numText(u)}, ${numText(w)})에서는 ${truth ? 'f′(x) ≥ 0이에요' : 'f′(x) < 0인 부분이 있어요'}');
        case 2:
          final bigLeft = s > 0;
          final text = truth == bigLeft ? 'f(${numText(r1)}) > f(${numText(r2)})이다.' : 'f(${numText(r1)}) < f(${numText(r2)})이다.';
          return (text: text, truth: truth,
              why: '${numText(r1)} < x < ${numText(r2)}에서 f′(x) ${s > 0 ? '< 0이라 f(x)가 감소해요. 그래서 f(${numText(r1)}) > f(${numText(r2)})예요' : '> 0이라 f(x)가 증가해요. 그래서 f(${numText(r1)}) < f(${numText(r2)})예요'}');
        default:
          final t = truth ? low : top;
          return (text: '함수 f(x)는 x = ${numText(t)}에서 극솟값을 갖는다.', truth: truth,
              why: 'f′(x)의 부호가 음에서 양으로 바뀌는 곳은 x = ${numText(low)}이라 ${truth ? '극소예요' : 'x = ${numText(t)}에서는 극대예요'}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    if ([for (final st in stmts) st.truth].toString() != want.toString()) continue;
    return _hap('다항함수 f(x)의 도함수 y = f′(x)의 그래프가 그림과 같을 때, 함수 f(x)에 대하여', stmts,
        '도함수의 그래프에서는 「x축 위 = 증가, x축 아래 = 감소」만 읽어요. y값의 크기가 아니라 부호가 바뀌는 x가 극대 · 극소예요.',
        figure: derivFigure(s, r1, r2));
  }
}

/// 점 (p, k)에서 곡선 y = x³ + cx에 서로 다른 세 접선을 그을 조건.
ElemAdvancedItem _lv3TanCount(Random r) {
  final p = pick<int>(r, const [2, 3, -2, -3]), c = rnd(r, -3, 3);
  final lo = p > 0 ? c * p : p * p * p + c * p, hi = p > 0 ? c * p + p * p * p : c * p;
  final cnt = hi - lo - 1;
  final sum = r.nextBool();
  final ans = sum ? cnt * (lo + hi) ~/ 2 : cnt;
  return _item(signedQ(r, '점 (${numText(p)}, k)에서 곡선 y = x³${termS(c, 'x')}에 서로 다른 세 개의 접선을 그을 수 있도록 하는 정수 k의 ${sum ? '값의 합은' : '개수는'}?', ans,
      '접점을 ${fro('(t, t³${termS(c, 't')})')} 놓으면 접선은 y = (3t²${tail(c)})(x − t) + t³${termS(c, 't')}이고, 점 (${numText(p)}, k)를 지나니 k = ${fyo(poly([-2, 3 * p, 0, c * p], 't'))}. '
      'g(t) = ${poly([-2, 3 * p, 0, c * p], 't')}의 극값은 g(0) = ${numText(c * p)}, g(${numText(p)}) = ${fyo(numText(p * p * p + c * p))}. '
      '접선이 세 개이려면 t의 방정식이 서로 다른 세 실근을 가져야 해서 ${numText(lo)} < k < ${fira(numText(hi))} 정수 k는 $cnt개${sum ? ', 합은 ${fyo(numText(ans))}' : '예요'}.\n'
      '발상 트리거: 「접선의 개수」는 「접점 t의 개수」예요. 지나는 점을 넣어 t의 삼차방정식으로 바꾸고, 극댓값 · 극솟값 사이에 k가 있는지 봐요.'));
}

/// 풀이 비교: 닫힌구간의 최댓값(끝값이 극댓값보다 큰 경우).
ElemAdvancedItem _lv3Compare(Random r) {
  while (true) {
    final (p, q) = _pq(r, lo: 1, hi: 2);
    final c = cubicPQ(p, q, rnd(r, -4, 4));
    final s = p - 1, e = q + rnd(r, 1, 2);
    final fs = polyAt(c, s), fp = polyAt(c, p), fq = polyAt(c, q), fe = polyAt(c, e);
    if (!(fe > fp && fs < fe && fs != fp)) continue;
    final ans = fe;
    final pre = '풀이 1: f′(x) = 6${xf(p)}${xf(q)} = 0에서 x = ${numText(p)} 또는 x = ${numText(q)}이다.';
    final g1 = '$pre f(${numText(s)}) = ${numText(fs)}, f(${numText(p)}) = ${numText(fp)}, f(${numText(q)}) = ${numText(fq)}, f(${numText(e)}) = ${numText(fe)}이므로 최댓값은 ${numText(ans)}이다.';
    final b1 = '$pre x = ${numText(p)}에서 극대이므로 최댓값은 극댓값 f(${numText(p)}) = ${numText(fp)}이다.';
    final g2 = '풀이 2: 증가와 감소를 표로 나타내면 f(x)는 x = ${numText(p)}에서 극대, x = ${numText(q)}에서 극소이고 오른쪽 끝값 f(${numText(e)}) = ${fga(numText(fe))} 극댓값 ${numText(fp)}보다 크므로 최댓값은 ${numText(ans)}이다.';
    final b2 = '풀이 2: 증가와 감소를 표로 나타내면 f(x)는 x = ${numText(q)}에서 극소이고, 최댓값은 왼쪽 끝값이므로 f(${numText(s)}) = ${numText(fs)}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('닫힌구간 [${numText(s)}, ${numText(e)}]에서 함수 ${fDef(c)}의 최댓값을', variant, (g1, g2), (b1, b2), [
      '풀이 1은 후보 네 개의 값을 모두 비교했고, 풀이 2는 증감표로 극댓값과 끝값을 비교했어요. 최댓값은 ${fyo(numText(ans))}.',
      '풀이 1은 옳아요. 풀이 2는 x = ${numText(s)}에서 x = ${numText(p)}까지 증가하는 것을 놓쳐 왼쪽 끝값을 최댓값으로 골랐어요. 바른 값은 ${fyo(numText(ans))}.',
      '풀이 1은 극댓값을 곧 최댓값으로 보았어요. 오른쪽 끝값 ${fga(numText(fe))} 더 커요. 풀이 2가 옳고 최댓값은 ${fyo(numText(ans))}.',
      '풀이 1은 끝값을 비교하지 않았고, 풀이 2는 증가 구간을 놓쳤어요. 바른 최댓값은 ${fyo(numText(ans))}.',
    ], '닫힌구간의 최댓값 · 최솟값은 「극값 + 양 끝값」을 모두 후보로 적어요. 극댓값이 곧 최댓값이라는 생각이 가장 흔한 함정이에요.');
  }
}

ElemAdvancedItem h2DiffLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3TanCount(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 방정식 f(x) = k의 실근의 개수 ㄱ·ㄴ·ㄷ (f는 극값이 정수인 삼차함수).
ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final want = _target(r);
    final (p, q) = _pq(r, lo: 2, hi: 3);
    final c = cubicPQ(p, q, rnd(r, -4, 4));
    final mx = polyAt(c, p), mn = polyAt(c, q);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final v = truth ? rnd(r, mn + 1, mx - 1) : pick<int>(r, [mx, mn, mx + 1, mn - 1]);
          return (text: 'k = ${numText(v)}이면 방정식 f(x) = k는 서로 다른 세 실근을 갖는다.', truth: truth,
              why: '서로 다른 세 실근은 극솟값 ${numText(mn)} < k < 극댓값 ${numText(mx)}일 때예요. k = ${fen(numText(v))} ${truth ? '그 사이에 있어요' : '그 사이에 있지 않아요'}');
        case 1:
          final shown = truth ? mx + mn : mx + mn + pick<int>(r, const [1, -1, 2]);
          return (text: '방정식 f(x) = k가 서로 다른 두 실근을 갖도록 하는 모든 실수 k의 값의 합은 ${numText(shown)}이다.', truth: truth,
              why: '직선 y = k가 극대점이나 극소점에 닿을 때라 k = ${numText(mx)} 또는 ${numText(mn)}, 합은 ${fyo(numText(mx + mn))}');
        case 2:
          final n = mx - mn - 1;
          final shown = truth ? n : n + pick<int>(r, const [1, 2, -1]);
          return (text: '방정식 f(x) = k가 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는 ${numText(shown)}이다.', truth: truth,
              why: '${numText(mn)} < k < ${numText(mx)}인 정수 k는 $n개예요');
        default:
          final shown = truth ? mn : mn + pick<int>(r, const [1, 2]);
          return (text: 'x ≥ ${numText(q)}인 모든 실수 x에 대하여 f(x) ≥ ${numText(shown)}이다.', truth: truth,
              why: 'x ≥ ${numText(q)}에서 f(x)는 증가해서 최솟값이 f(${numText(q)}) = ${fyo(numText(mn))}. ${truth ? '그래서 성립해요' : '${fga('f(${numText(q)})')} ${numText(shown)}보다 작아 성립하지 않아요'}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    if ([for (final st in stmts) st.truth].toString() != want.toString()) continue;
    return _hap('함수 ${fwa(fDef(c))} 실수 k에 대하여', stmts,
        '「f(x) = k의 실근의 개수」는 곡선과 가로 직선 y = k의 교점의 개수예요. 극댓값 · 극솟값 두 수만 구하면 세 실근 · 두 실근 · 한 실근이 모두 정해져요.');
  }
}

/// 사차함수 3x⁴ − 4(p + q)x³ + 6pqx²(p < 0 < q)로 만든 방정식의 실근의 개수.
ElemAdvancedItem _lv4Quartic(Random r) {
  final p = -rnd(r, 1, 3), q = rnd(r, 1, 3);
  final c = quarticPQ(p, q);
  final fp = polyAt(c, p), fq = polyAt(c, q);
  final kind = r.nextInt(2);
  if (kind == 0) {
    final cnt = min(-fp, -fq) - 1;
    return _item(numQ('방정식 ${poly(c)} = k가 서로 다른 네 실근을 갖도록 하는 정수 k의 개수는?', cnt,
        'f(x) = ${fen(poly(c))} f′(x) = 12x${xf(p)}${fira(xf(q))} x = ${numText(p)}, ${numText(q)}에서 극소, x = 0에서 극대예요. '
        '극솟값은 f(${numText(p)}) = ${numText(fp)}, f(${numText(q)}) = ${fira(numText(fq))} 극댓값은 f(0) = 0이에요. '
        '직선 y = k가 네 번 만나려면 ${numText(max(fp, fq))} < k < 0이라 정수 k는 $cnt개예요.\n'
        '발상 트리거: 사차함수는 f′(x) = 0의 세 근에서 「극소 · 극대 · 극소」를 찍어 W 모양을 그려요. 네 실근은 두 극솟값 중 큰 값과 극댓값 사이예요.'));
  }
  final ans = fp == fq ? 0 : max(fp, fq);
  return _item(signedQ(r, '방정식 ${poly(c)} = k가 서로 다른 세 실근을 갖도록 하는 모든 실수 k의 값의 합은?', ans,
      'f′(x) = 12x${xf(p)}${fira(xf(q))} 극솟값은 f(${numText(p)}) = ${numText(fp)}, f(${numText(q)}) = ${fyo(numText(fq))}. 극댓값은 f(0) = 0이에요. '
      '${fp == fq ? '두 극솟값이 같아서 k = 0일 때만 서로 다른 세 실근이에요' : 'k = 0이면 x = 0에서 접하고 양쪽에서 한 번씩 만나 세 실근, k = ${numText(max(fp, fq))}이면 큰 극솟값에서 접해 세 실근이에요'}. 합은 ${fyo(numText(ans))}.\n'
      '발상 트리거: 실근이 「세 개」인 순간은 직선 y = k가 극대점이나 극소점에 닿을 때뿐이에요. 극값마다 교점의 수를 세어 봐요.'));
}

/// 풀이 비교: 모든 실수 x에 대하여 성립하는 부등식.
ElemAdvancedItem _lv4Compare(Random r) {
  final a = pick<int>(r, const [1, 2, -1, -2]);
  final a3 = a * a * a, a4 = a3 * a;
  final f = 'x⁴ ${a3 > 0 ? '−' : '+'} ${(4 * a3).abs()}x + k';
  final ans = 3 * a4;
  final g1 = '풀이 1: f(x) = ${fro(f)} 놓으면 f′(x) = 4${xf(a)}(${poly([1, a, a * a])})이므로 x = ${numText(a)}에서 최소이다. f(${numText(a)}) = k − $ans ≥ 0에서 k의 최솟값은 $ans이다.';
  final b1 = '풀이 1: f(x) = ${fro(f)} 놓으면 f′(x) = 4${xf(a)}(${poly([1, a, a * a])})이므로 x = ${numText(a)}에서 최소이다. f(${numText(a)}) = k − ${4 * a4} ≥ 0에서 k의 최솟값은 ${4 * a4}이다.';
  final g2 = '풀이 2: x⁴ ${a3 > 0 ? '−' : '+'} ${(4 * a3).abs()}x + $ans = ${xf(a)}²(${poly([1, 2 * a, 3 * a * a])})이고 ${poly([1, 2 * a, 3 * a * a])} > 0이므로 k의 최솟값은 $ans이다.';
  final b2 = '풀이 2: x = 0을 넣으면 k ≥ 0이므로 k의 최솟값은 0이다.';
  final variant = rnd(r, 0, 3);
  return _compare('모든 실수 x에 대하여 부등식 $f ≥ 0이 성립하도록 하는 실수 k의 최솟값을', variant, (g1, g2), (b1, b2), [
    '풀이 1은 최솟값으로, 풀이 2는 완전제곱이 들어간 인수분해로 보였어요. 둘 다 k의 최솟값은 ${fyo(ans)}.',
    '풀이 1은 옳아요. 풀이 2는 x = 0 한 곳만 확인했어요. 모든 x에서 성립해야 하니 가장 작은 값에서 확인해야 해요. 바른 값은 ${fyo(ans)}.',
    '풀이 1은 ${feul('f(${numText(a)})')} 계산하다 ${par(a)}⁴의 값을 빠뜨렸어요. 풀이 2가 옳고 k의 최솟값은 ${fyo(ans)}.',
    '풀이 1은 ${par(a)}⁴을 빠뜨렸고, 풀이 2는 x = 0 한 곳만 확인했어요. 바른 값은 ${fyo(ans)}.',
  ], '「모든 x에서 f(x) ≥ 0」은 「f(x)의 최솟값 ≥ 0」이에요. 최솟값이 0이 되는 순간은 그래프가 x축에 접할 때라 (x − a)²이 인수로 나와요.');
}

ElemAdvancedItem h2DiffLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Quartic(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h2DiffLadder = ElemAdvancedLadder(
  unitId: 'h2-diff',
  treeId: '고2-미분-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '삼차함수 ㄱ·ㄴ·ㄷ · 곡선 밖의 점에서 그은 접선 · 풀이 비교(곱의 미분법)',
      summary: '삼차함수의 극값 · 증가 · 감소 · 실근을 ㄱ·ㄴ·ㄷ으로 판단하고, 곡선 밖의 점에서 그은 두 접선의 접점을 근과 계수의 관계로 구하고, 곱의 미분법과 전개 후 미분을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 삼차함수의 극값', '곡선 밖의 점에서 그은 접선', '풀이 1 vs 풀이 2 곱의 미분법'],
      seconds: 80,
      gen: h2DiffLv2,
      guideSource: h2DiffGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '도함수의 그래프 ㄱ·ㄴ·ㄷ · 접선의 개수 · 풀이 비교(닫힌구간의 최댓값)',
      summary: '도함수의 그래프로 증가 · 감소 · 극값을 ㄱ·ㄴ·ㄷ으로 가리고, 한 점에서 그을 수 있는 접선이 세 개일 조건을 구하고, 닫힌구간의 최댓값을 두 풀이로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 도함수의 그래프', '접선이 세 개일 조건', '풀이 1 vs 풀이 2 닫힌구간의 최댓값'],
      seconds: 100,
      gen: h2DiffLv3,
      guideSource: h2DiffGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '실근의 개수 ㄱ·ㄴ·ㄷ · 사차방정식의 실근 · 풀이 비교(부등식)',
      summary: '삼차방정식 f(x) = k의 실근의 개수를 ㄱ·ㄴ·ㄷ으로 판단하고, 사차함수의 극값으로 실근이 네 개 · 세 개일 조건을 구하고, 모든 실수에서 성립하는 부등식을 두 풀이로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 삼차방정식의 실근', '사차방정식의 실근의 개수', '풀이 1 vs 풀이 2 부등식의 증명'],
      seconds: 120,
      gen: h2DiffLv4,
      guideSource: h2DiffGuideLv4,
    ),
  ],
);
