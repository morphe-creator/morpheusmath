/// 고1 추가학습 「절댓값 함수」 심화 사다리: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위.
///
/// - Lv 2 응용: |x − a| + |x − b| ㄱ·ㄴ·ㄷ, 실근의 범위 · 가중치 있는 거리의 합, 「풀이 1 vs 풀이 2」 구간 나누기 vs 거리 해석.
/// - Lv 3 심화 Lv1: y = |f(x)| ㄱ·ㄴ·ㄷ, 네 실근이 되는 k의 합 · 구간의 최댓값과 최솟값, 「풀이 1 vs 풀이 2」 그래프 vs 두 방정식.
/// - Lv 4 심화 Lv2: y = f(|x|) · |y| = f(x) ㄱ·ㄴ·ㄷ, 네 실근 · 두 실근 조건, 「풀이 1 vs 풀이 2」 경우 나누기 vs 대칭.
/// - Lv 5 최상위: |f(|x|)| = k ㄱ·ㄴ·ㄷ, 실근의 개수 함수 · 네 점 거리의 합, 「풀이 1 vs 풀이 2」 격자점 세기 vs 넓이 공식.
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_absfn_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high_absfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 합답형 문장 세 개를 목표 조합대로 만든다(만들 수 없는 조합이면 null).
List<HapStmt>? _stmts(Random r, HapStmt? Function(int kind, bool truth) make, int kinds) {
  final want = hapTarget(r);
  final order = [for (var k = 0; k < kinds; k++) k]..shuffle(r);
  final out = <HapStmt>[];
  for (var j = 0; j < 3; j++) {
    final s = make(order[j], want[j]);
    if (s == null || s.truth != want[j]) return null;
    out.add(s);
  }
  return out;
}

// ───────────────────────── Lv 2 응용 ─────────────────────────

ElemAdvancedItem _l2Hap(Random r) {
  while (true) {
    final (a, b) = twoDistinct(r, -4, 4);
    final g = b - a;
    int f(int x) => (x - a).abs() + (x - b).abs();
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? g : pick<int>(r, [g + 1, g + 2, a + b, 2 * g]);
          if (!truth && shown == g) return null;
          return (text: 'f(x)의 최솟값은 ${numText(shown)}이다.', truth: truth, why: '${numText(a)} ≤ x ≤ ${numText(b)}에서 두 거리의 합이 ${fro(numText(g))} 가장 작아요');
        case 1:
          if (truth) {
            return r.nextBool()
                ? (text: '${numText(a)} < x < ${numText(b)}에서 f(x)의 값은 일정하다.', truth: true, why: '두 점 사이에서는 f(x) = ${numText(g)}로 일정해요')
                : (text: 'x > ${numText(b)}에서 y = f(x)의 그래프의 기울기는 2이다.', truth: true, why: 'x > ${numText(b)}이면 f(x) = ${fira(lin(2, -a - b))} 기울기는 2예요');
          }
          return r.nextBool()
              ? (text: 'x > ${numText(b)}에서 y = f(x)의 그래프의 기울기는 1이다.', truth: false, why: 'x > ${numText(b)}이면 f(x) = ${fira(lin(2, -a - b))} 기울기는 2예요')
              : (text: 'x < ${numText(a)}에서 y = f(x)의 그래프의 기울기는 2이다.', truth: false, why: 'x < ${numText(a)}이면 f(x) = ${fira(lin(-2, a + b))} 기울기는 −2예요');
        case 2:
          if (truth) {
            final k = g + rnd(r, 1, 4);
            return (text: '방정식 f(x) = ${fen(numText(k))} 서로 다른 두 실근을 갖는다.', truth: true, why: '$k > ${fira(numText(g))} 직선 y = ${fga('$k')} 그래프의 양쪽 직선과 한 번씩 만나요');
          }
          final k = pick<int>(r, [g, g - 1]);
          return (text: '방정식 f(x) = ${fen(numText(k))} 서로 다른 두 실근을 갖는다.', truth: false,
              why: k == g ? 'f(x) = ${fen(numText(g))} ${numText(a)} ≤ x ≤ ${numText(b)}의 모든 x가 근이라 실근이 무수히 많아요' : '${numText(k)} < ${fira(numText(g))} 실근이 없어요');
        default:
          final t = rnd(r, -5, 5);
          final v = f(t);
          final shown = truth ? v : v + pick<int>(r, const [1, 2, -1]);
          if (!truth && shown == v) return null;
          return (text: 'f(${numText(t)}) = ${numText(shown)}이다.', truth: truth, why: '${absEval(t, a)}, ${fira(absEval(t, b))} f(${numText(t)}) = ${fyo(numText(v))}');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 f(x) = ${absX(a)} + ${absX(b)}에 대하여', s,
        '절댓값이 둘이면 「두 점까지의 거리의 합」으로 읽어요. 두 점 사이에서는 일정, 바깥에서는 기울기 ±2라서 최솟값 · 실근의 개수가 한눈에 보여요.'));
  }
}

ElemAdvancedItem _l2Calc(Random r) {
  if (r.nextBool()) {
    while (true) {
      final a = rnd(r, -4, 3), b = a + rnd(r, 1, 4);
      final c = rnd(r, a - 4, a), d = rnd(r, b, b + 4);
      final kmax = min(a + b - 2 * c, 2 * d - a - b);
      final n = max(0, kmax - (b - a));
      if (n == 0) continue;
      return _item(withTrigger(
          numQ('방정식 ${absX(a)} + ${absX(b)} = k가 서로 다른 두 실근을 갖고, 두 실근이 모두 ${numText(c)} 이상 ${numText(d)} 이하가 되도록 하는 정수 k의 개수는?', n,
              'k > ${numText(b - a)}일 때 두 근은 x = {${lin(-1, a + b, 'k')}/2}, x = {${lin(1, a + b, 'k')}/2}예요. '
              '{${lin(-1, a + b, 'k')}/2} ≥ ${numText(c)}에서 k ≤ ${fgo(numText(a + b - 2 * c))} {${lin(1, a + b, 'k')}/2} ≤ ${numText(d)}에서 k ≤ ${fyo(numText(2 * d - a - b))}. '
              '그래서 ${numText(b - a)} < k ≤ ${fira(numText(kmax))} 정수 k는 ${fyo('$n개')}.'),
          '근을 k로 나타낸 뒤 「근의 범위」를 k의 부등식으로 바꿔요. 그래프로 보면 직선 y = k를 올릴수록 두 근이 바깥으로 벌어져요.'));
    }
  }
  final v3 = pickDistinct(r, 3, -4, 4);
  final ws = [for (var j = 0; j < 3; j++) rnd(r, 1, 3)];
  int f(int x) => ws[0] * (x - v3[0]).abs() + ws[1] * (x - v3[1]).abs() + ws[2] * (x - v3[2]).abs();
  final vals = [for (final x in v3) f(x)];
  final best = vals.reduce(min);
  final at = v3[vals.indexOf(best)];
  return _item(withTrigger(
      numQ('함수 f(x) = ${cAbs(ws[0], xm(v3[0]))}${tAbs(ws[1], xm(v3[1]))}${tAbs(ws[2], xm(v3[2]))}의 최솟값은?', best,
          '그래프는 아래로 볼록한 꺾은선이라 꺾이는 점 중 하나에서 가장 작아요. '
          '${[for (var j = 0; j < 3; j++) 'f(${numText(v3[j])}) = ${vals[j]}'].join(', ')}이라 최솟값은 x = ${numText(at)}일 때 ${fyo(numText(best))}.'),
      '계수가 있는 거리의 합은 꺾이는 점에서만 기울기가 바뀌어요. 꺾이는 점의 값만 비교하거나, 기울기가 음수에서 양수로 바뀌는 점을 찾아요.'));
}

ElemAdvancedItem _l2Compare(Random r) {
  final v3 = pickDistinct(r, 3, -5, 5);
  final a = v3[0], b = v3[1], c = v3[2];
  final v = c - a, w = (b - a) + (c - a);
  final f = '${absX(a)} + ${absX(b)} + ${absX(c)}';
  final g1 = '풀이 1: x < ${numText(a)}, ${numText(a)} ≤ x < ${numText(b)}, ${numText(b)} ≤ x < ${numText(c)}, x ≥ ${fro(numText(c))} 나누면 기울기가 차례로 −3, −1, 1, 3이므로 x = ${numText(b)}에서 최솟값을 갖고 최솟값은 ${numText(v)}이다.';
  final b1 = '풀이 1: 세 꺾이는 점 중 가장 왼쪽인 x = ${numText(a)}에서 최솟값을 가지므로 최솟값은 f(${numText(a)}) = ${numText(w)}이다.';
  final g2 = '풀이 2: ${absX(a)} + ${absX(c)} ≥ ${numText(v)}이고 ${absX(b)} ≥ 0이며 x = ${numText(b)}일 때 두 등호가 함께 성립하므로 최솟값은 ${numText(v)}이다.';
  const b2 = '풀이 2: 세 절댓값이 각각 0 이상이므로 최솟값은 0이다.';
  return _item(cmpProblem('함수 f(x) = $f의 최솟값을', rnd(r, 0, 3), (g1, g2), (b1, b2), [
    '풀이 1은 구간별 기울기로, 풀이 2는 거리의 합으로 구했어요. 둘 다 ${fyo(numText(v))}.',
    '풀이 1은 옳아요. 풀이 2는 세 절댓값이 동시에 0이 될 수 없는데 0으로 놓았어요. 바른 값은 ${fyo(numText(v))}.',
    '풀이 1은 왼쪽 끝 점에서 최솟값을 갖는다고 잘못 판단했어요. 그 점에서는 기울기가 −1이라 더 내려가요. 풀이 2가 옳고 값은 ${fyo(numText(v))}.',
    '풀이 1은 최솟값을 갖는 점을 잘못 골랐고, 풀이 2는 등호가 함께 성립하지 않는 하한을 썼어요. 바른 값은 ${fyo(numText(v))}.',
  ], '거리의 합은 「가운데 점」에서 가장 작아요. 하한을 세울 때는 등호가 동시에 성립하는 x가 있는지 꼭 확인해요.'));
}

ElemAdvancedItem h1AbsLv2(Random r, int i) => switch (i % 3) {
      0 => _l2Hap(r),
      1 => _l2Calc(r),
      _ => _l2Compare(r),
    };

// ───────────────────────── Lv 3 심화 Lv1 ─────────────────────────

ElemAdvancedItem _l3Hap(Random r) {
  while (true) {
    final (p, q) = evenGap(r, minGap: 4, maxGap: 6);
    final m = (p + q) ~/ 2, d = (q - p) * (q - p) ~/ 4;
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final n = d - 1;
          final shown = truth ? n : n + pick<int>(r, const [1, -1]);
          return (text: '방정식 |f(x)| = k가 서로 다른 네 실근을 갖도록 하는 정수 k의 개수는 $shown이다.', truth: truth,
              why: '0 < k < ${numText(d)}일 때 네 실근이라 정수 k는 ${fyo('$n개')}');
        case 1:
          final k = truth ? d : d + pick<int>(r, const [1, -1]);
          return (text: '곡선 y = |f(x)|와 직선 ${fen('y = $k')} 서로 다른 세 점에서 만난다.', truth: truth,
              why: '접혀 올라간 꼭짓점이 ${fira(pt(m, d))} 세 점에서 만나는 것은 y = ${fyo(numText(d))}');
        case 2:
          final k = rnd(r, 1, d + 2);
          final s = quadAbsCount(p, q, k) * m;
          final shown = truth ? s : (m == 0 ? s + pick<int>(r, const [1, 2]) : s + m);
          if (!truth && shown == s) return null;
          return (text: '방정식 |f(x)| = ${numText(k)}의 서로 다른 실근의 합은 ${numText(shown)}이다.', truth: truth,
              why: '실근이 ${quadAbsCount(p, q, k)}개이고 직선 x = ${numText(m)}에 대하여 대칭이라 합은 ${fyo(numText(s))}');
        default:
          final mm = truth ? m : m + pick<int>(r, const [1, -1]);
          return (text: '곡선 y = |f(x)|는 직선 x = ${numText(mm)}에 대하여 대칭이다.', truth: truth, why: 'f(x)의 그래프의 축이 x = ${fira(numText(m))} 접어 올려도 대칭축은 그대로예요');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 f(x) = ${poly(quadPQ(p, q))}에 대하여', s,
        'y = |f(x)|는 x축 아래를 접어 올린 그래프예요. 대칭축은 그대로, 접혀 올라간 꼭짓점의 y값이 실근의 개수가 바뀌는 경계예요.'));
  }
}

ElemAdvancedItem _l3Calc(Random r) {
  if (r.nextBool()) {
    final p = rnd(r, -4, 2), q = p + rnd(r, 3, 7);
    final d4 = (q - p) * (q - p);
    final n = (d4 - 1) ~/ 4;
    final sum = n * (n + 1) ~/ 2;
    return _item(withTrigger(
        numQ('방정식 |${poly(quadPQ(p, q))}| = k가 서로 다른 네 실근을 갖도록 하는 모든 정수 k의 값의 합은?', sum,
            '접혀 올라간 꼭짓점의 y값은 ${fyo(Fr(d4, 4).text)}. 0 < k < ${Fr(d4, 4).text}일 때 네 실근이라 정수 k는 1, 2, …, ${fyo(numText(n))}. 합은 ${fyo('$sum')}.'),
        '「네 실근」은 직선 y = k가 접혀 올라간 꼭짓점보다 아래, x축보다 위에 있을 때예요. 경계 k = 0과 꼭짓점의 y값은 빼요.'));
  }
  final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
  final m = (p + q) ~/ 2;
  final u = rnd(r, p - 3, m - 1), w = rnd(r, m + 1, q + 3);
  int g(int x) => ((x - p) * (x - q)).abs();
  final cands = [u, w, m, if (u <= p && p <= w) p, if (u <= q && q <= w) q];
  final mx = cands.map(g).reduce(max), mn = cands.map(g).reduce(min);
  return _item(withTrigger(
      numQ('${numText(u)} ≤ x ≤ ${numText(w)}에서 함수 y = |${poly(quadPQ(p, q))}|의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', mx + mn,
          '비교할 곳은 양 끝, 접혀 올라간 꼭짓점 x = ${numText(m)}, 그리고 범위 안의 x절편이에요. '
          '${[for (final x in cands.toSet()) 'x = ${numText(x)}일 때 ${g(x)}'].join(', ')}이라 M = ${fgo('$mx')} m = ${fyo('$mn')}. M + m = ${fyo('${mx + mn}')}.'),
      '|f(x)|의 최댓값 · 최솟값 후보는 「양 끝 · 꼭짓점 · x절편」 세 종류예요. x절편이 범위 안에 있으면 최솟값은 바로 0이에요.'));
}

ElemAdvancedItem _l3Compare(Random r) {
  final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
  final d = (q - p) * (q - p) ~/ 4;
  final k = rnd(r, 1, d);
  final n = quadAbsCount(p, q, k);
  final f = poly(quadPQ(p, q));
  final g1 = '풀이 1: 곡선 y = |f(x)|에서 접혀 올라간 꼭짓점의 y값이 ${fgo(numText(d))} 직선 y = ${k == d ? fen('$k') : fen('$k')} ${k == d ? '이 점을 지나므로' : '이보다 아래에 있으므로'} 서로 다른 실근은 $n개이다.';
  final b1 = '풀이 1: 방정식 f(x) = $k만 풀면 되므로 서로 다른 실근은 2개이다.';
  final g2 = '풀이 2: f(x) = $k 또는 f(x) = −${fro('$k')} 나누면 실근이 각각 2개, ${n - 2}개이므로 서로 다른 실근은 $n개이다.';
  final b2 = '풀이 2: f(x) = −${fen('$k')} 음수이므로 실근이 없고 f(x) = $k의 실근 2개만 있으므로 서로 다른 실근은 2개이다.';
  return _item(cmpProblem('함수 f(x) = $f에 대하여 방정식 |f(x)| = $k의 서로 다른 실근의 개수를', rnd(r, 0, 3), (g1, g2), (b1, b2), [
    '풀이 1은 그래프로, 풀이 2는 두 방정식으로 나눠 셌어요. 둘 다 ${fyo('$n개')}.',
    '풀이 1은 옳아요. 풀이 2는 f(x) = −$k도 x축 아래 부분과 만나 실근이 생기는 것을 놓쳤어요. 바른 개수는 ${fyo('$n개')}.',
    '풀이 1은 f(x) = −$k를 빠뜨렸어요. 풀이 2가 옳고 ${fyo('$n개')}.',
    '두 풀이 모두 f(x) = −$k의 실근을 빠뜨렸어요. 바른 개수는 ${fyo('$n개')}.',
  ], '|f(x)| = k는 「f(x) = k 또는 f(x) = −k」 두 방정식이에요. 그래프로는 접혀 올라간 꼭짓점의 y값과 k를 비교해요.'));
}

ElemAdvancedItem h1AbsLv3(Random r, int i) => switch (i % 3) {
      0 => _l3Hap(r),
      1 => _l3Calc(r),
      _ => _l3Compare(r),
    };

// ───────────────────────── Lv 4 심화 Lv2 ─────────────────────────

ElemAdvancedItem _l4Hap(Random r) {
  while (true) {
    final b = 2 * rnd(r, -4, -1), c = rnd(r, -4, 8);
    final p = -b ~/ 2;
    final mn = c - p * p;
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final n = wCount(b, c, 0);
          final shown = truth ? n : (n == 0 ? 2 : n + pick<int>(r, const [1, -1]));
          return (text: '방정식 f(|x|) = 0의 서로 다른 실근의 개수는 $shown이다.', truth: truth, why: 'x ≥ 0에서 근을 찾아 y축에 대하여 대칭으로 옮기면 ${fyo('$n개')}');
        case 1:
          final shown = truth ? mn : mn + pick<int>(r, const [1, -1, 2]);
          return (text: '함수 y = f(|x|)의 최솟값은 ${numText(shown)}이다.', truth: truth, why: 'x ≥ 0에서 꼭짓점 x = ${numText(p)}의 y값이 ${fira(numText(mn))} 최솟값은 ${fyo(numText(mn))}');
        case 2:
          final k = truth ? c : c + pick<int>(r, const [1, -1]);
          return (text: '방정식 f(|x|) = ${fen(numText(k))} 서로 다른 세 실근을 갖는다.', truth: truth,
              why: '세 실근은 직선이 가운데 봉우리 ${feul(pt(0, c))} 지날 때뿐이라 k = ${fyo(numText(c))}');
        default:
          final u = rnd(r, -3, 4);
          final fu = u * u + b * u + c;
          if (truth && fu < 0) return null;
          final v = truth ? (r.nextBool() ? fu : -fu) : (fu >= 0 ? fu + 1 : fu);
          return (text: '|y| = f(x)의 그래프는 점 ${feul(pt(u, v))} 지난다.', truth: truth,
              why: fu < 0
                  ? 'f(${numText(u)}) = ${numText(fu)} < 0이라 x = ${numText(u)}인 점은 없어요'
                  : fu == 0
                      ? 'f(${numText(u)}) = 0이라 x = ${numText(u)}인 점은 ${pt(u, 0)}뿐이에요'
                      : 'f(${numText(u)}) = ${fira(numText(fu))} x = ${numText(u)}일 때 y = ${numText(fu)} 또는 y = ${fyo(numText(-fu))}');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 f(x) = ${poly([1, b, c])}에 대하여', s,
        'f(|x|)는 「x ≥ 0을 그리고 y축에 대하여 대칭」, |y| = f(x)는 「f(x) ≥ 0인 부분을 그리고 x축에 대하여 대칭」이에요. 어느 축에 대하여 대칭인지부터 가려요.'));
  }
}

ElemAdvancedItem _l4Calc(Random r) {
  final b = 2 * rnd(r, -4, -2), c = rnd(r, -4, 8);
  final p = -b ~/ 2, mn = c - p * p;
  final kind = r.nextInt(3);
  final f = poly([1, b, c]);
  switch (kind) {
    case 0:
      final n = p * p - 1;
      return _item(withTrigger(
          numQ('함수 f(x) = $f에 대하여 방정식 f(|x|) = k가 서로 다른 네 실근을 갖도록 하는 정수 k의 개수는?', n,
              'y = f(|x|)는 W 모양이에요. 바닥 두 점의 y값은 ${fgo(numText(mn))} 가운데 봉우리의 y값은 ${fyo(numText(c))}. ${numText(mn)} < k < ${numText(c)}일 때 네 실근이라 정수 k는 ${fyo('$n개')}.'),
          'y축에 대하여 대칭인 W 모양에서는 「바닥 < k < 봉우리」가 네 실근, 「k = 봉우리」가 세 실근이에요.'));
    case 1:
      final cnt = p * p - 1;
      final sum = cnt * c - cnt * (cnt + 1) ~/ 2;
      return _item(withTrigger(
          signedQ(r, '함수 f(x) = $f에 대하여 방정식 f(|x|) = k가 서로 다른 네 실근을 갖도록 하는 모든 정수 k의 값의 합은?', sum,
              '${numText(mn)} < k < ${numText(c)}일 때 네 실근이에요. 정수 k는 ${numText(mn + 1)}부터 ${numText(c - 1)}까지 $cnt개라 합은 ${fyo(numText(sum))}.'),
          '네 실근이 되는 k의 범위를 먼저 그래프에서 읽고, 그다음 정수만 모아요.'));
    default:
      return _item(withTrigger(
          signedQ(r, '함수 f(x) = $f에 대하여 방정식 f(|x|) = k의 서로 다른 실근이 2개가 되도록 하는 정수 k의 최솟값은?', mn,
              'W 모양의 바닥 y값 ${numText(mn)}에서는 x = ±${numText(p)} 두 근, 바닥과 봉우리 사이에서는 네 근, 봉우리 위에서는 두 근이에요. 그래서 가장 작은 k는 ${fyo(numText(mn))}.'),
          '실근의 개수는 바닥(최솟값)과 봉우리(x = 0)의 y값을 기준으로 바뀌어요. 바닥에 닿을 때 이미 두 근이에요.'));
  }
}

ElemAdvancedItem _l4Compare(Random r) {
  final r0 = rnd(r, 0, 3), s = rnd(r, r0 + 1, 6);
  final b = -(r0 + s), c = r0 * s;
  final n = r0 == 0 ? 3 : 4;
  final pos = r0 == 0 ? 1 : 2;
  final eq = polyAbsX(b, c);
  final g1 = r0 == 0
      ? '풀이 1: x ≥ 0일 때 x${xf(s)} = 0에서 x = 0, $s이고, x < 0일 때 x${xf(-s)} = 0에서 x = −${fira('$s')} 서로 다른 실근은 3개이다.'
      : '풀이 1: x ≥ 0일 때 ${xf(r0)}${xf(s)} = 0에서 x = $r0, $s이고, x < 0일 때 ${xf(-r0)}${xf(-s)} = 0에서 x = −$r0, −${fira('$s')} 서로 다른 실근은 4개이다.';
  final b1 = '풀이 1: 절댓값을 그대로 벗기면 ${r0 == 0 ? 'x' : xf(r0)}${xf(s)} = 0이므로 서로 다른 실근은 2개이다.';
  final g2 = '풀이 2: x ≥ 0에서 양수인 근이 $pos개${r0 == 0 ? '이고 x = 0도 근이며' : '이고'} 그래프가 y축에 대하여 대칭이므로 서로 다른 실근은 $n개이다.';
  final b2 = '풀이 2: x ≥ 0에서 양수인 근이 $pos개이고 그래프가 x축에 대하여 대칭이므로 서로 다른 실근은 $pos개이다.';
  return _item(cmpProblem('방정식 $eq = 0의 서로 다른 실근의 개수를', rnd(r, 0, 3), (g1, g2), (b1, b2), [
    '풀이 1은 경우를 나눠, 풀이 2는 대칭으로 셌어요. 둘 다 ${fyo('$n개')}.',
    '풀이 1은 옳아요. 풀이 2는 y = f(|x|)를 x축에 대하여 대칭이라고 잘못 보았어요. 바른 개수는 ${fyo('$n개')}.',
    '풀이 1은 절댓값을 벗기며 x < 0인 경우를 빠뜨렸어요. 풀이 2가 옳고 ${fyo('$n개')}.',
    '풀이 1은 x < 0인 경우를 빠뜨렸고, 풀이 2는 대칭축을 잘못 보았어요. 바른 개수는 ${fyo('$n개')}.',
  ], 'f(|x|)는 x ≥ 0에서 풀고 y축에 대하여 대칭으로 옮겨요. 양수인 근은 2배, 0은 한 번만 세요.'));
}

ElemAdvancedItem h1AbsLv4(Random r, int i) => switch (i % 3) {
      0 => _l4Hap(r),
      1 => _l4Calc(r),
      _ => _l4Compare(r),
    };

// ───────────────────────── Lv 5 최상위 ─────────────────────────

/// |f(|x|)| = k의 서로 다른 실근의 개수(f(x) = x² + bx + c).
int _gCount(int b, int c, int k) => k < 0 ? 0 : (k == 0 ? wCount(b, c, 0) : wCount(b, c, k) + wCount(b, c, -k));

(int, int, int, int) _l5Fn(Random r) {
  final r0 = rnd(r, 1, 3), e = rnd(r, 1, 2);
  final s = r0 + 2 * e;
  return (-(r0 + s), r0 * s, e * e, r0 * s);
}

ElemAdvancedItem _l5Hap(Random r) {
  while (true) {
    final (b, c, dep, top) = _l5Fn(r);
    final ks = <int>{1, dep, top, dep + 1, top + 1, max(1, dep - 1)}.toList();
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final k = pick(r, ks);
          final n = _gCount(b, c, k);
          final shown = truth ? n : n + pick<int>(r, const [2, -2, 1]);
          if (shown < 0) return null;
          return (text: '방정식 |f(|x|)| = ${numText(k)}의 서로 다른 실근의 개수는 $shown이다.', truth: truth,
              why: 'f(|x|) = ${numText(k)}에서 ${wCount(b, c, k)}개, f(|x|) = −${numText(k)}에서 ${wCount(b, c, -k)}개라 모두 ${fyo('$n개')}');
        case 1:
          return truth
              ? (text: '함수 y = |f(|x|)|의 그래프는 y축에 대하여 대칭이다.', truth: true, why: 'x 대신 −x를 넣어도 |−x| = |x|라 y값이 같아요')
              : (text: '함수 y = |f(|x|)|의 그래프는 원점에 대하여 대칭이다.', truth: false, why: 'y값이 모두 0 이상이라 원점에 대하여 대칭일 수 없어요. y축에 대하여 대칭이에요');
        case 2:
          return truth
              ? (text: '방정식 |f(|x|)| = k의 서로 다른 실근의 개수가 홀수가 되도록 하는 양수 k는 하나뿐이다.', truth: true,
                  why: '근은 y축에 대하여 대칭으로 짝지어지고 x = 0만 혼자예요. x = 0이 근인 k = ${numText(top)}일 때만 홀수예요')
              : (text: '방정식 |f(|x|)| = k의 서로 다른 실근의 개수가 홀수가 되도록 하는 양수 k는 존재하지 않는다.', truth: false,
                  why: 'k = ${numText(top)}이면 x = 0이 근이라 개수가 홀수예요');
        default:
          final n = [for (var k = 1; k <= top + dep + 2; k++) if (_gCount(b, c, k) == 8) k].length;
          final shown = truth ? n : n + pick<int>(r, const [1, -1]);
          if (shown < 0) return null;
          return (text: '방정식 |f(|x|)| = k가 서로 다른 8개의 실근을 갖도록 하는 정수 k의 개수는 $shown이다.', truth: truth,
              why: '8개가 되려면 f(|x|) = k와 f(|x|) = −k가 각각 네 근이어야 해서 ${fyo('0 < k < ${numText(min(dep, top))}')}. 정수 k는 ${fyo('$n개')}');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 f(x) = ${poly([1, b, c])}에 대하여', s,
        '|f(|x|)|는 「x ≥ 0에서 그리기 → y축에 대하여 대칭 → x축 아래를 접어 올리기」 순서로 그려요. 실근의 개수는 바닥 · 봉우리 · 접힌 꼭짓점의 y값에서 바뀌어요.'));
  }
}

ElemAdvancedItem _l5Calc(Random r) {
  if (r.nextBool()) {
    final (b, c, dep, top) = _l5Fn(r);
    final ks = (<int>{1, dep, top, dep + 1, top + 1, top + 2}.toList()..shuffle(r)).take(3).toList()..sort();
    final vals = [for (final k in ks) _gCount(b, c, k)];
    final v = vals.reduce((x, y) => x + y);
    return _item(withTrigger(
        numQ('함수 f(x) = ${poly([1, b, c])}에 대하여 방정식 |f(|x|)| = k의 서로 다른 실근의 개수를 g(k)라 할 때, g(${ks[0]}) + g(${ks[1]}) + g(${ks[2]})의 값은?', v,
            'y = f(|x|)는 바닥 y값 −$dep, 봉우리 y값 ${fen('$top')} W 모양이고, 절댓값을 씌우면 바닥이 ${fro('$dep')} 접혀 올라가요. '
            '${[for (var j = 0; j < 3; j++) 'g(${ks[j]}) = ${vals[j]}'].join(', ')}이라 합은 ${fyo('$v')}.'),
        'k를 바닥이 접혀 올라간 높이 · 봉우리 높이와 비교해 구간마다 개수를 정리해 두면, 어떤 k가 나와도 바로 읽혀요.'));
  }
  final v4 = pickDistinct(r, 4, -5, 5);
  final a = v4[0], b = v4[1], c = v4[2], d = v4[3];
  final m = (d - a) + (c - b);
  return _item(withTrigger(
      numQ('함수 f(x) = ${absX(a)} + ${absX(b)} + ${absX(c)} + ${absX(d)}의 최솟값을 m이라 하자. f(x) = m을 만족시키는 x의 값의 범위가 α ≤ x ≤ β일 때, m + β − α의 값은?', m + c - b,
          '${absX(a)} + ${absX(d)} ≥ ${fgo('${d - a}')} ${absX(b)} + ${absX(c)} ≥ ${fyo('${c - b}')}. 두 등호가 함께 성립하는 것은 ${numText(b)} ≤ x ≤ ${numText(c)}일 때라 m = ${fgo('$m')} β − α = ${fyo('${c - b}')}. m + β − α = ${fyo('${m + c - b}')}.'),
      '점이 짝수 개이면 「가운데 두 점 사이」 전체에서 최솟값을 가져요. 바깥 짝부터 묶어 거리로 읽어요.'));
}

ElemAdvancedItem _l5Compare(Random r) {
  final n = rnd(r, 2, 6);
  final v = 2 * n * n + 2 * n + 1, w = (n + 1) * (n + 1);
  final g1 = '풀이 1: x = 0일 때 y는 ${2 * n + 1}개이고, x = j 또는 x = −j(1 ≤ j ≤ $n)일 때 y는 각각 2($n − j) + 1개씩이므로 모두 더하면 개수는 $v이다.';
  final b1 = '풀이 1: x = 0일 때 y는 ${2 * n + 1}개이고, x = j(1 ≤ j ≤ $n)일 때 y는 2($n − j) + 1개씩이므로 모두 더하면 개수는 $w이다.';
  final g2 = '풀이 2: 경계는 넓이가 ${2 * n * n}인 정사각형이고 둘레 위의 격자점이 ${4 * n}개이므로 (넓이) + (둘레 위의 격자점의 개수의 절반) + 1로 세면 개수는 $v이다.';
  final b2 = '풀이 2: 경계로 둘러싸인 부분의 넓이가 ${2 * n * n}이므로 격자점의 개수도 넓이와 같아 개수는 ${2 * n * n}이다.';
  return _item(cmpProblem('부등식 |x| + |y| ≤ ${feul('$n')} 만족시키는 정수 x, y의 순서쌍 (x, y)의 개수를', rnd(r, 0, 3), (g1, g2), (b1, b2), [
    '풀이 1은 줄마다 세었고, 풀이 2는 넓이와 둘레 위의 격자점으로 셌어요. 둘 다 ${fyo('$v')}.',
    '풀이 1은 옳아요. 풀이 2는 넓이를 개수로 바꾸며 둘레 위의 점을 빠뜨렸어요. 바른 개수는 ${fyo('$v')}.',
    '풀이 1은 y축에 대하여 대칭인 x = −j 줄을 빠뜨렸어요. 풀이 2가 옳고 ${fyo('$v')}.',
    '풀이 1은 x = −j 줄을, 풀이 2는 둘레 위의 점을 빠뜨렸어요. 바른 개수는 ${fyo('$v')}.',
  ], '|x| + |y| ≤ n은 x축 · y축에 대하여 대칭이라 x = 0인 줄과 x = ±j인 줄을 나눠 세요. 대칭으로 두 번 생기는 줄을 빠뜨리지 않는지 확인해요.'));
}

ElemAdvancedItem h1AbsLv5(Random r, int i) => switch (i % 3) {
      0 => _l5Hap(r),
      1 => _l5Calc(r),
      _ => _l5Compare(r),
    };

final ElemAdvancedLadder h1AbsFnLadder = ElemAdvancedLadder(
  unitId: 'h1-absfn',
  treeId: '고1-절댓값-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '거리의 합 ㄱ·ㄴ·ㄷ · 실근의 범위 · 풀이 비교(구간 나누기 vs 거리)',
      summary: '|x − a| + |x − b|를 두 점까지의 거리의 합으로 읽고, 실근의 범위를 k의 부등식으로 바꾸고, 구간 나누기와 거리 해석을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 거리의 합 그래프', '실근의 범위 · 계수가 있는 거리의 합', '풀이 1 vs 풀이 2 구간 나누기 vs 거리'],
      seconds: 80,
      gen: h1AbsLv2,
      guideSource: h1AbsGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: 'y = |f(x)| ㄱ·ㄴ·ㄷ · 네 실근 조건 · 풀이 비교(그래프 vs 두 방정식)',
      summary: '접어 올린 그래프의 대칭축 · 꼭짓점으로 실근의 개수를 판단하고, 구간에서의 최댓값 · 최솟값을 구하고, 그래프와 두 방정식 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 접어 올린 그래프', '네 실근이 되는 k · 구간의 최댓값과 최솟값', '풀이 1 vs 풀이 2 그래프 vs 두 방정식'],
      seconds: 100,
      gen: h1AbsLv3,
      guideSource: h1AbsGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: 'y = f(|x|) · |y| = f(x) ㄱ·ㄴ·ㄷ · W 모양의 실근 조건 · 풀이 비교(경우 나누기 vs 대칭)',
      summary: 'y축 · x축에 대하여 대칭인 그래프를 구별하고, W 모양에서 실근의 개수가 바뀌는 k를 구하고, 경우 나누기와 대칭 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 부분 절댓값의 대칭', 'W 모양에서 실근 조건', '풀이 1 vs 풀이 2 경우 나누기 vs 대칭'],
      seconds: 110,
      gen: h1AbsLv4,
      guideSource: h1AbsGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '|f(|x|)| = k ㄱ·ㄴ·ㄷ · 실근의 개수 함수 · 풀이 비교(줄마다 세기 vs 넓이)',
      summary: '절댓값이 두 겹인 그래프에서 실근의 개수가 바뀌는 곳을 모두 찾고, 네 점 거리의 합의 최솟값 범위를 구하고, 격자점 세기와 넓이 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 두 겹 절댓값', '실근의 개수 함수 · 네 점 거리의 합', '풀이 1 vs 풀이 2 줄마다 세기 vs 넓이'],
      seconds: 130,
      gen: h1AbsLv5,
      guideSource: h1AbsGuideLv5,
    ),
  ],
);
