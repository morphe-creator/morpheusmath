/// 고1 추가학습 「절댓값 함수」 (고1 과정 grade 10, 공식 교육과정 밖 보충 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h1-absfn.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 · 그래프 해석 → 응용 → 2순환 응용 → 심화 사다리(응용 → 심화 Lv1 → 심화 Lv2 → 최상위,
/// data/advanced/h1_absfn_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고1-절댓값-01 절댓값의 뜻과 꺾이는 점 (|x − a|를 구간함수로, 꺾이는 점, |x − a| + |x − b|의 최솟값 · 구간별 기울기)
/// - 고1-절댓값-02 전체 절댓값 y = |f(x)| (x축 아래를 접어 올리기, 교점의 개수 · 실근의 개수)
/// - 고1-절댓값-03 부분 절댓값 y = f(|x|) · |y| = f(x) · |y| = |f(x)| (y축 · x축 · 원점에 대하여 대칭)
///
/// 단계 key 규칙은 고1 함수 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산 · 응용),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high_absfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 공식 교육과정 밖 보충 단원이라 가장 가까운 성취기준(함수 · 이차함수)을 붙인다.
const List<String> _codes = ['10공수2-04-01', '10공수1-03-03'];

// ───────────────────────── 01 절댓값의 뜻과 꺾이는 점 ─────────────────────────

const List<AbsFact> _t1Facts = [
  ('|a|는 수직선에서 a를 나타내는 점과 원점 사이의 거리이다.', true, '절댓값은 원점에서 얼마나 떨어져 있는지를 나타내요. 그래서 |−3| = |3| = 3이에요.'),
  ('|x − 3|은 수직선에서 x를 나타내는 점과 3을 나타내는 점 사이의 거리이다.', true, '두 수의 차에 절댓값을 씌우면 두 점 사이의 거리가 돼요.'),
  ('x < 0이면 |x| = x이다.', false, 'x < 0이면 |x| = −x예요. 예를 들어 |−2| = 2 = −(−2)예요.'),
  ('x ≥ 2이면 |x − 2| = x − 2이다.', true, 'x − 2 ≥ 0이라 절댓값을 그대로 벗겨요.'),
  ('x < 2이면 |x − 2| = x − 2이다.', false, 'x − 2 < 0이라 부호를 바꿔 |x − 2| = −x + 2예요.'),
  ('함수 y = |x − 1|의 그래프는 점 (1, 0)에서 꺾인다.', true, '절댓값 안이 0이 되는 x = 1에서 기울기가 −1에서 1로 바뀌어요.'),
  ('함수 y = |x| + 2의 그래프는 함수 y = |x|의 그래프를 y축의 방향으로 2만큼 평행이동한 것이다.', true, 'y값이 모두 2씩 커지니 위로 2만큼 옮긴 모양이에요.'),
  ('함수 y = |x − 2|의 그래프는 함수 y = |x|의 그래프를 x축의 방향으로 −2만큼 평행이동한 것이다.', false, 'x 대신 x − 2를 넣으면 x축의 방향으로 2만큼 평행이동한 거예요.'),
  ('a < b일 때 함수 y = |x − a| + |x − b|는 a ≤ x ≤ b에서 값이 b − a로 일정하다.', true, 'x가 두 점 사이에 있으면 두 거리의 합은 두 점 사이의 거리 b − a예요.'),
  ('함수 y = |x − 1| + |x − 5|의 최솟값은 6이다.', false, '1 ≤ x ≤ 5에서 두 거리의 합이 5 − 1 = 4로 가장 작아요. 최솟값은 4예요.'),
  ('함수 y = |x − 3|의 그래프는 직선 x = 3에 대하여 대칭이다.', true, 'x = 3에서 같은 거리만큼 떨어진 두 x의 y값이 같아요.'),
  ('k > 0일 때 방정식 |x − 1| = k의 해는 x = 1 + k 하나뿐이다.', false, 'x − 1 = k 또는 x − 1 = −k라서 x = 1 + k, x = 1 − k 두 개예요.'),
  ('함수 y = |x − 1| + |x − 3| + |x − 7|은 x = 3일 때 최솟값을 갖는다.', true, '세 점 중 가운데 점에서 거리의 합이 가장 작아요. 최솟값은 7 − 1 = 6이에요.'),
  ('함수 y = 2|x − 1|의 그래프에서 x > 1인 부분의 기울기는 2이다.', true, 'x > 1이면 2|x − 1| = 2x − 2라서 기울기는 2예요.'),
];

/// 꺾이는 점 O/X.
ElemProblem _kinkOx(Random r) {
  final a = rnd(r, -4, 4), b = rnd(r, -4, 4), c = pick<int>(r, const [1, 2, 3, -1, -2]);
  final truth = r.nextBool();
  var (sx, sy) = truth ? (a, b) : pick<(int, int)>(r, [(-a, b), (a, -b), (b, a), (a + 1, b), (a, b - 1)]);
  if (!truth && sx == a && sy == b) (sx, sy) = (a + 1, b);
  return h1Ox('함수 y = ${cAbs(c, xm(a))}${tail(b)}의 그래프가 꺾이는 점의 좌표는 ${pt(sx, sy)}이다.', truth,
      '절댓값 안이 0이 되는 x = ${numText(a)}에서 꺾여요. 그때 y값은 ${fira(numText(b))} 꺾이는 점은 ${fyo(pt(a, b))}.');
}

/// 최솟값 고르기(두 절댓값 + 상수).
ElemProblem _minChoice(Random r) {
  final (a, b) = twoDistinct(r, -5, 5);
  final k = rnd(r, -3, 3);
  final v = b - a + k;
  final tailTxt = k == 0 ? fyo(numText(v)) : '${b - a}${tail(k)} = ${fyo(numText(v))}';
  return intChoice(r, '함수 f(x) = ${absX(a)} + ${absX(b)}${tail(k)}의 최솟값은?', v,
      '${jw('${absX(a)} + ${absX(b)}', fen)} 수직선에서 x와 두 점 ${numText(a)}, ${numText(b)} 사이의 거리의 합이에요. ${numText(a)} ≤ x ≤ ${numText(b)}일 때 합이 ${fro(numText(b - a))} 가장 작아요. 최솟값은 $tailTxt.',
      extra: [a + b + k, b - a + k + 2, -v]);
}

/// 구간함수 행 두 개(꺾이는 점 rr, 기울기 p).
String _absPieces(int p, int rr) => pieces('f', [(xLt(rr), lin(-p, p * rr)), (xGe(rr), lin(p, -p * rr))]);

/// |px − pr|를 구간함수로 나타낸 것 고르기.
ElemProblem _pieceChoice(Random r) {
  final p = pick<int>(r, const [1, 2, 3]), rr = rnd(r, -3, 3);
  final inner = lin(p, -p * rr);
  final right = _absPieces(p, rr);
  final wrong = <String>[
    pieces('f', [(xLt(rr), lin(p, -p * rr)), (xGe(rr), lin(-p, p * rr))]),
    _absPieces(p, rr + 1),
    _absPieces(p, rr - 1),
    if (rr != 0) pieces('f', [(xLt(rr), lin(-p, -p * rr)), (xGe(rr), lin(p, -p * rr))]),
    pieces('f', [(xLt(rr), lin(p, -p * rr)), (xGe(rr), lin(p, -p * rr))]),
  ]..shuffle(r);
  return h1Choice(r, '함수 f(x) = |$inner|에 대하여 f(x)를 구간으로 나누어 나타낸 것은?', right, wrong,
      '절댓값 안의 ${jw(inner, fga)} 0이 되는 x = ${numText(rr)}에서 나눠요. x < ${numText(rr)}이면 안이 음수라 −($inner) = ${fgo(lin(-p, p * rr))}, '
      'x ≥ ${numText(rr)}이면 그대로 ${fyo(inner)}.');
}

/// x < r 또는 x > r에서 절댓값 벗기기 O/X.
ElemProblem _regionOx(Random r) {
  final p = pick<int>(r, const [1, 2, 3]), rr = rnd(r, -3, 3);
  final inner = lin(p, -p * rr);
  final left = r.nextBool();
  final correct = left ? lin(-p, p * rr) : inner;
  final other = left ? inner : lin(-p, p * rr);
  final truth = r.nextBool();
  final cond = left ? 'x < ${numText(rr)}' : 'x > ${numText(rr)}';
  return h1Ox('$cond일 때, |$inner| = ${truth ? correct : other}이다.', truth,
      '$cond이면 $inner의 값이 ${left ? '음수' : '양수'}라서 |$inner| = ${fyo(correct)}.');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => absFact(r, _t1Facts),
      1 => _kinkOx(r),
      2 => _minChoice(r),
      3 => _pieceChoice(r),
      _ => _regionOx(r),
    };

/// f(t) 값.
ElemProblem _evalAbs(Random r) {
  final (a, b) = twoDistinct(r, -4, 4);
  final c1 = pick<int>(r, const [1, 2, 3, -1]), c2 = pick<int>(r, const [1, -1, 2]);
  final k = rnd(r, -3, 3), t = rnd(r, -4, 4);
  final v = c1 * (t - a).abs() + c2 * (t - b).abs() + k;
  return signedQ(r, '함수 f(x) = ${cAbs(c1, xm(a))}${tAbs(c2, xm(b))}${tail(k)}에 대하여 f(${numText(t)})의 값은?', v,
      '${absEval(t, a)}, ${fira(absEval(t, b))}서 f(${numText(t)}) = ${fyo(numText(v))}.');
}

/// |x − a| = k의 두 근의 합 · 곱.
ElemProblem _rootsAbs(Random r) {
  final a = rnd(r, -6, 6), k = rnd(r, 1, 6);
  final sum = r.nextBool();
  final v = sum ? 2 * a : (a - k) * (a + k);
  return signedQ(r, '방정식 ${absX(a)} = $k의 두 근의 ${sum ? '합' : '곱'}은?', v,
      '${xm(a)} = $k 또는 ${xm(a)} = ${fira('−$k')} 두 근은 x = ${numText(a + k)}, x = ${fyo(numText(a - k))}. ${sum ? '합' : '곱'}은 ${fyo(numText(v))}.');
}

/// 두 절댓값 + 상수의 최솟값.
ElemProblem _minTwo(Random r) {
  final (a, b) = twoDistinct(r, -6, 6);
  final k = rnd(r, -4, 4);
  final v = b - a + k;
  return signedQ(r, '함수 f(x) = ${absX(a)} + ${absX(b)}${tail(k)}의 최솟값은?', v,
      '${numText(a)} ≤ x ≤ ${numText(b)}에서 두 거리의 합이 ${fro(numText(b - a))} 일정하고 가장 작아요. 최솟값은 ${k == 0 ? fyo(numText(v)) : '${b - a}${tail(k)} = ${fyo(numText(v))}'}.');
}

/// 구간별 기울기.
ElemProblem _slope(Random r) {
  final (a, b) = twoDistinct(r, -4, 4);
  final p = pick<int>(r, const [1, 2, 3]), q = pick<int>(r, const [1, 2, 3, -1]);
  final region = r.nextInt(3);
  final sa = region == 0 ? -1 : 1, sb = region == 2 ? 1 : -1;
  final m = p * sa + q * sb, n = -p * sa * a - q * sb * b;
  final cond = switch (region) { 0 => 'x < ${numText(a)}', 1 => '${numText(a)} < x < ${numText(b)}', _ => 'x > ${numText(b)}' };
  return signedQ(r, '함수 y = ${cAbs(p, xm(a))}${tAbs(q, xm(b))}의 그래프에서 $cond인 부분의 기울기는?', m,
      '$cond에서 ${absX(a)} = ${fgo(sa > 0 ? xm(a) : lin(-1, a))} ${absX(b)} = ${fira(sb > 0 ? xm(b) : lin(-1, b))} y = ${fyo(lin(m, n))}. 기울기는 ${fyo(numText(m))}.');
}

ElemProblem _t1Calc(Random r, int i) => switch (i % 4) {
      0 => _evalAbs(r),
      1 => _rootsAbs(r),
      2 => _minTwo(r),
      _ => _slope(r),
    };

/// 세 절댓값의 최솟값 · 계수가 다른 두 절댓값의 최솟값.
ElemProblem _min3(Random r) {
  if (r.nextBool()) {
    final v3 = pickDistinct(r, 3, -5, 5);
    final a = v3[0], b = v3[1], c = v3[2];
    return numQ('함수 f(x) = ${absX(a)} + ${absX(b)} + ${absX(c)}의 최솟값은?', c - a,
        '세 점 ${numText(a)}, ${numText(b)}, ${numText(c)} 중 가운데 점 x = ${numText(b)}에서 거리의 합이 가장 작아요. '
        '가운데 항이 0이 되어 f(${numText(b)}) = ${b - a} + ${c - b} = ${fyo(numText(c - a))}.');
  }
  final (a, b) = twoDistinct(r, -4, 4);
  final (p, q) = pick<(int, int)>(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2)]);
  final v = min(p, q) * (b - a);
  final at = p > q ? a : b;
  return numQ('함수 f(x) = ${cAbs(p, xm(a))} + ${cAbs(q, xm(b))}의 최솟값은?', v,
      '계수가 더 큰 쪽의 꺾이는 점 x = ${numText(at)}에서 가장 작아요. 그 점을 지나면 기울기의 부호가 바뀌어요. f(${numText(at)}) = ${fyo(numText(v))}.');
}

/// |x − a| + |x − b| ≤ k를 만족시키는 정수의 개수.
ElemProblem _intCount(Random r) {
  final (a, b) = twoDistinct(r, -4, 4);
  final k = rnd(r, b - a, b - a + 6);
  final lo = cdiv(a + b - k, 2), hi = fdiv(a + b + k, 2);
  final n = hi - lo + 1;
  return numQ('부등식 ${absX(a)} + ${absX(b)} ≤ ${jw(numText(k), feul)} 만족시키는 정수 x의 개수는?', n,
      'x < ${numText(a)}, ${numText(a)} ≤ x ≤ ${numText(b)}, x > ${fro(numText(b))} 나눠 풀면 해는 ${Fr(a + b - k, 2).text} ≤ x ≤ ${fyo(Fr(a + b + k, 2).text)}. '
      '이 범위의 정수는 ${numText(lo)}부터 ${numText(hi)}까지 ${fyo('$n개')}.');
}

/// y = c|x − a| − d와 x축으로 둘러싸인 삼각형의 넓이.
ElemProblem _vArea(Random r) {
  final c = pick<int>(r, const [1, 2, 3]), a = rnd(r, -3, 3), d = rnd(r, 1, 6);
  final v = Fr(d * d, c);
  return frOrSigned(r, '함수 y = ${cAbs(c, xm(a))} − $d의 그래프와 x축으로 둘러싸인 부분의 넓이는?', v, [v * fi(2), Fr(d * d, 2 * c), v + fi(1)],
      'y = 0이 되는 x는 ${numText(a)} − ${Fr(d, c).text}, ${numText(a)} + ${fira(Fr(d, c).text)}서 밑변은 ${Fr(2 * d, c).text}, 높이는 꺾이는 점까지의 ${fyo(numText(d))}. '
      '넓이는 {1/2} × ${Fr(2 * d, c).text} × $d = ${fyo(v.text)}.');
}

/// |x − a| + |x − b| = k의 실근 조건.
ElemProblem _kMin(Random r) {
  final (a, b) = twoDistinct(r, -5, 5);
  if (r.nextBool()) {
    return numQ('방정식 ${absX(a)} + ${absX(b)} = k가 서로 다른 두 실근을 갖도록 하는 정수 k의 최솟값은?', b - a + 1,
        '좌변의 최솟값은 ${fyo(numText(b - a))}. k = ${numText(b - a)}이면 ${numText(a)} ≤ x ≤ ${numText(b)}의 모든 x가 근이라 실근이 무수히 많고, '
        'k > ${numText(b - a)}일 때 서로 다른 두 실근이에요. 그래서 정수 k의 최솟값은 ${fyo(numText(b - a + 1))}.');
  }
  return numQ('방정식 ${absX(a)} + ${absX(b)} = k의 실근이 무수히 많을 때, 상수 k의 값은?', b - a,
      '그래프는 ${numText(a)} ≤ x ≤ ${numText(b)}에서 y = ${numText(b - a)}인 수평한 선분이에요. 직선 y = k가 이 선분과 겹칠 때 실근이 무수히 많아서 k = ${fyo(numText(b - a))}.');
}

ElemProblem _t1Deep(Random r, int i) => switch (i % 4) {
      0 => _min3(r),
      1 => _intCount(r),
      2 => _vArea(r),
      _ => _kMin(r),
    };

final ElemTree _h1Abs1 = manuscriptTree(
  id: '고1-절댓값-01',
  title: '절댓값의 뜻과 꺾이는 점',
  codes: _codes,
  summary: '|x − a|는 x와 a 사이의 거리예요. 절댓값 안이 0이 되는 x에서 구간을 나눠 cases{…}로 풀면 그래프가 꺾이는 점과 구간별 기울기가 보여요. '
      '|x − a| + |x − b|는 두 점 사이에서 최솟값 |b − a|를 가져요.',
  stages: [
    stage('고1-절댓값-01', 'check', _check, '개념 이해', 25, 'H1-AB-01-K', _t1Check),
    stage('고1-절댓값-01', 'compute', _c, '절댓값 함수의 값 · 근 · 최솟값 · 구간별 기울기', 40, 'H1-AB-01-C', _t1Calc),
    stage('고1-절댓값-01', 'compute2', _c, '세 점 거리의 합 · 부등식의 정수해 · 넓이 · 실근 조건', 55, 'H1-AB-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 전체 절댓값 y = |f(x)| ─────────────────────────

const List<AbsFact> _t2Facts = [
  ('함수 y = |f(x)|의 그래프는 함수 y = f(x)의 그래프에서 x축 아래에 있는 부분을 x축에 대하여 대칭이동하여 그린 것이다.', true, 'f(x) < 0인 부분만 부호가 바뀌어 x축 위로 접혀 올라가요.'),
  ('함수 y = |f(x)|의 그래프에는 x축 아래에 있는 부분이 없다.', true, '절댓값이라 y값이 항상 0 이상이에요.'),
  ('함수 y = |f(x)|의 그래프는 항상 y축에 대하여 대칭이다.', false, '접어 올리는 것은 x축 기준이에요. 예를 들어 y = |x − 1|은 y축에 대하여 대칭이 아니에요.'),
  ('곡선 y = |x² − 4|와 직선 y = 2의 교점은 4개이다.', true, 'x² − 4 = 2 또는 x² − 4 = −2라서 x² = 6 또는 x² = 2, 모두 4개예요.'),
  ('곡선 y = |x² − 4|와 직선 y = 4의 교점은 4개이다.', false, 'x² − 4 = 4에서 두 개, x² − 4 = −4에서 x = 0 하나라서 3개예요.'),
  ('방정식 |f(x)| = k의 실근은 곡선 y = |f(x)|와 직선 y = k의 교점의 x좌표와 같다.', true, '두 그래프가 만나는 점의 x좌표가 곧 방정식의 해예요.'),
  ('k < 0이면 방정식 |f(x)| = k는 실근을 갖지 않는다.', true, '|f(x)| ≥ 0이라 음수와 같아질 수 없어요.'),
  ('모든 실수 x에 대하여 |f(x)| = f(x)이면 모든 실수 x에 대하여 f(x) ≥ 0이다.', true, '|f(x)| = f(x)는 f(x)가 0 이상일 때만 성립해요.'),
  ('함수 y = |x² − 1|의 최솟값은 −1이다.', false, '절댓값을 씌우면 음수가 없어요. x = ±1에서 최솟값 0이에요.'),
  ('함수 y = |x − 2|의 그래프는 직선 y = x − 2에서 x < 2인 부분을 x축에 대하여 대칭이동한 것이다.', true, 'x < 2에서 x − 2 < 0이라 그 부분만 위로 접혀요.'),
  ('방정식 |x² − 2x − 3| = 4는 서로 다른 세 실근을 갖는다.', true, 'x² − 2x − 3 = (x − 1)² − 4라 꼭짓점이 접혀 올라간 높이가 4예요. 직선 y = 4가 접혀 올라간 꼭짓점에 닿아 3개예요.'),
  ('곡선 y = |f(x)|와 x축의 교점은 곡선 y = f(x)와 x축의 교점과 같다.', true, '|f(x)| = 0과 f(x) = 0은 해가 같아서 x절편은 그대로예요.'),
  ('함수 y = |f(x)|의 최솟값은 함수 y = f(x)의 최솟값에 절댓값을 씌운 것이다.', false, 'f(x)가 x축과 만나면 |f(x)|의 최솟값은 0이에요. 예를 들어 f(x) = x² − 4이면 f(x)의 최솟값은 −4지만 |f(x)|의 최솟값은 0이에요.'),
];

String _q(int p, int q) => poly(quadPQ(p, q));

/// 꼭짓점이 접혀 올라간 높이 d(간격이 짝수일 때).
int _depth(int p, int q) => (q - p) * (q - p) ~/ 4;

String _cntWhy(int p, int q, int k) {
  final m = (p + q) ~/ 2, d = _depth(p, q);
  final n = quadAbsCount(p, q, k);
  return '${_q(p, q)} = ${xf(m)}² − ${fira(numText(d))} 곡선 ${jw('y = |${_q(p, q)}|', fen)} x = ${numText(p)}, x = ${numText(q)}에서 x축에 닿고, '
      '꼭짓점이 접혀 올라간 점 ${pt(m, d)}에서 y값이 ${fyo(numText(d))}. 직선 ${fen('y = $k')} ${k < d ? '그보다 낮아 네 점' : (k == d ? '그 점에 닿아 세 점' : '그보다 높아 두 점')}에서 만나요. 그래서 ${fyo('$n개')}.';
}

ElemProblem _cntOx2(Random r) {
  final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
  final d = _depth(p, q);
  final k = rnd(r, 1, d + 2);
  final n = quadAbsCount(p, q, k);
  final truth = r.nextBool();
  final shown = truth ? n : (n == 2 ? pick<int>(r, const [3, 4]) : n + pick<int>(r, const [1, -1]));
  return h1Ox('곡선 ${jw('y = |${_q(p, q)}|', fwa)} 직선 y = $k의 교점의 개수는 $shown이다.', truth, _cntWhy(p, q, k));
}

ElemProblem _cntChoice2(Random r) {
  final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
  final d = _depth(p, q);
  final k = rnd(r, 1, d + 2);
  return countChoice(r, '방정식 |${_q(p, q)}| = $k의 서로 다른 실근의 개수는?', quadAbsCount(p, q, k), _cntWhy(p, q, k));
}

ElemProblem _maxBetween(Random r) {
  final p = rnd(r, -4, 3), q = p + rnd(r, 2, 6);
  final v = Fr((q - p) * (q - p), 4);
  return frChoice(r, '${numText(p)} ≤ x ≤ ${numText(q)}에서 함수 y = |${_q(p, q)}|의 최댓값은?', v, [v * fi(2), v / fi(2), fi(0), v + fi(2)],
      '${numText(p)} ≤ x ≤ ${numText(q)}에서는 ${_q(p, q)} ≤ 0이라 x축 아래 부분이 위로 접혀요. 접혀 올라간 꼭짓점 x = ${Fr(p + q, 2).text}에서 가장 커서 '
      '최댓값은 ${Fr(q - p, 2).text} × ${Fr(q - p, 2).text} = ${fyo(v.text)}.');
}

ElemProblem _valOx2(Random r) {
  final (p, q) = twoDistinct(r, -4, 4);
  final t = rnd(r, -4, 5);
  final f = (t - p) * (t - q), v = f.abs();
  final truth = r.nextBool();
  final shown = truth ? v : (f != v ? f : v + pick<int>(r, const [1, 2]));
  return h1Ox('함수 f(x) = |${_q(p, q)}|에 대하여 f(${numText(t)}) = ${numText(shown)}이다.', truth,
      'x = ${feul(numText(t))} 넣으면 절댓값 안은 ${fgo(numText(f))} 절댓값을 씌우면 f(${numText(t)}) = ${fyo(numText(v))}.');
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => absFact(r, _t2Facts),
      1 => _cntOx2(r),
      2 => _cntChoice2(r),
      3 => _maxBetween(r),
      _ => _valOx2(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = twoDistinct(r, -4, 4);
      final t = rnd(r, -4, 5);
      final f = (t - p) * (t - q);
      return numQ('함수 f(x) = |${_q(p, q)}|에 대하여 f(${numText(t)})의 값은?', f.abs(),
          '절댓값 안에 x = ${feul(numText(t))} 넣으면 ${fyo(numText(f))}. 절댓값을 씌워 ${fyo(numText(f.abs()))}.');
    case 1:
      final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
      final k = rnd(r, 1, _depth(p, q) + 2);
      return numQ('방정식 |${_q(p, q)}| = $k의 서로 다른 실근의 개수는?', quadAbsCount(p, q, k), _cntWhy(p, q, k));
    case 2:
      final p = rnd(r, -4, 3), q = p + rnd(r, 3, 7);
      final d4 = (q - p) * (q - p);
      final n = (d4 - 1) ~/ 4;
      return numQ('곡선 ${jw('y = |${_q(p, q)}|', fwa)} 직선 y = k가 서로 다른 네 점에서 만나도록 하는 정수 k의 개수는?', n,
          '접혀 올라간 꼭짓점의 y값은 ${Fr(q - p, 2).text} × ${Fr(q - p, 2).text} = ${fyo(Fr(d4, 4).text)}. 직선 y = k가 0 < k < ${Fr(d4, 4).text}일 때 네 점에서 만나요. 정수 k는 1부터 ${numText(n)}까지 ${fyo('$n개')}.');
    default:
      final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
      final m = (p + q) ~/ 2;
      final u = rnd(r, p - 3, m), w = rnd(r, m, q + 3);
      if (u == w) return _t2Calc(r, 1);
      int g(int x) => ((x - p) * (x - q)).abs();
      final cands = [u, w, if (u <= m && m <= w) m];
      final best = cands.map(g).reduce(max);
      final at = cands.firstWhere((x) => g(x) == best);
      return numQ('${numText(u)} ≤ x ≤ ${numText(w)}에서 함수 y = |${_q(p, q)}|의 최댓값은?', best,
          '양 끝 x = ${numText(u)}, ${fwa('x = ${numText(w)}')} 접혀 올라간 꼭짓점 x = ${numText(m)}의 y값을 비교해요. '
          '${fira([for (final x in cands) 'x = ${numText(x)}일 때 ${g(x)}'].join(', '))} 최댓값은 x = ${numText(at)}일 때 ${fyo(numText(best))}.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  final (p, q) = evenGap(r, minGap: 2, maxGap: 6);
  final m = (p + q) ~/ 2, d = _depth(p, q);
  final curve = 'y = |${_q(p, q)}|';
  switch (i % 4) {
    case 0:
      return numQ('곡선 ${jw(curve, fwa)} 직선 y = k가 서로 다른 세 점에서 만날 때, 상수 k의 값은?', d,
          '${_q(p, q)} = ${xf(m)}² − ${fira(numText(d))} 접혀 올라간 꼭짓점은 ${fyo(pt(m, d))}. 세 점에서 만나려면 직선이 이 점을 지나야 해서 k = ${fyo(numText(d))}.');
    case 1:
      return signedQ(r, '방정식 |${_q(p, q)}| = k가 서로 다른 세 실근을 가질 때, 세 실근의 합은?', 3 * m,
          'k = ${numText(d)}일 때 세 실근이에요. 하나는 꼭짓점의 x좌표 ${fgo(numText(m))}, 나머지 둘은 직선 x = ${numText(m)}에 대하여 대칭이라 합이 ${fyo(numText(2 * m))}. 모두 ${fyo(numText(3 * m))}.');
    case 2:
      final k = rnd(r, 1, d + 3);
      final n = quadAbsCount(p, q, k);
      final v = n * m;
      return signedQ(r, '방정식 |${_q(p, q)}| = $k의 서로 다른 실근의 합은?', v,
          '${_cntWhy(p, q, k)} 곡선이 직선 x = ${numText(m)}에 대하여 대칭이라 실근은 x = ${feul(numText(m))} 중심으로 짝지어져요. 합은 $n × ${par(m)} = ${fyo(numText(v))}.');
    default:
      final (a, b) = twoDistinct(r, -4, 4);
      final g = b - a;
      final k = rnd(r, g + 1, g + 5);
      final v = Fr(k * k - g * g, 2);
      return frOrSigned(r, '함수 y = ${absX(a)} + ${absX(b)}의 그래프와 직선 y = ${fro(numText(k))} 둘러싸인 부분의 넓이는?', v,
          [v * fi(2), Fr(k * k, 2), v + fi(1)],
          '그래프는 ${numText(a)} ≤ x ≤ ${numText(b)}에서 y = $g인 수평한 선분이고 바깥은 기울기 ±2인 직선이에요. y = $k와는 x = ${Fr(a + b - k, 2).text}, x = ${Fr(a + b + k, 2).text}에서 만나요. '
          '둘러싸인 부분은 윗변 $k, 아랫변 $g, 높이 ${k - g}인 사다리꼴이라 넓이는 {1/2} × ($k + $g) × ${k - g} = ${fyo(v.text)}.');
  }
}

final ElemTree _h1Abs2 = manuscriptTree(
  id: '고1-절댓값-02',
  title: '전체 절댓값 y = |f(x)|',
  codes: _codes,
  summary: 'y = |f(x)|는 y = f(x)의 그래프에서 x축 아래 부분을 x축에 대하여 대칭이동해 위로 접어 올린 그래프예요. '
      '방정식 |f(x)| = k의 실근의 개수는 직선 y = k와의 교점의 개수로 세요.',
  stages: [
    stage('고1-절댓값-02', 'check', _check, '개념 이해', 25, 'H1-AB-02-K', _t2Check),
    stage('고1-절댓값-02', 'compute', _c, '|f(x)|의 값 · 교점의 개수 · 구간에서의 최댓값', 45, 'H1-AB-02-C', _t2Calc),
    stage('고1-절댓값-02', 'compute2', _c, '세 점에서 만날 조건 · 실근의 합 · 둘러싸인 넓이', 60, 'H1-AB-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 부분 절댓값 ─────────────────────────

const List<AbsFact> _t3Facts = [
  ('함수 y = f(|x|)의 그래프는 y축에 대하여 대칭이다.', true, 'x 대신 −x를 넣어도 |−x| = |x|라 y값이 같아요.'),
  ('함수 y = f(|x|)의 그래프는 x ≥ 0인 부분을 그린 뒤 그 부분을 y축에 대하여 대칭이동하여 함께 그린다.', true, 'x ≥ 0에서는 f(|x|) = f(x)이고, 나머지는 y축에 대하여 대칭이에요.'),
  ('함수 y = f(|x|)의 그래프는 항상 x축에 대하여 대칭이다.', false, 'x축에 대하여 대칭인 것은 |y| = f(x)예요. y = f(|x|)는 y축에 대하여 대칭이에요.'),
  ('|y| = f(x)의 그래프는 x축에 대하여 대칭이다.', true, '점 (a, b)가 그래프 위에 있으면 |−b| = |b|라 점 (a, −b)도 그래프 위에 있어요.'),
  ('|y| = f(x)의 그래프는 f(x) < 0인 x의 범위에서는 나타나지 않는다.', true, '|y| ≥ 0이라 f(x)가 음수인 곳에서는 y가 없어요.'),
  ('|y| = f(x)는 y가 x의 함수이다.', false, 'f(x) > 0인 x 하나에 y = f(x), y = −f(x) 두 값이 대응해 함수가 아니에요.'),
  ('|y| = |f(x)|의 그래프는 y = f(x)의 그래프와 y = −f(x)의 그래프를 합친 것이다.', true, '|y| = |f(x)|는 「y = f(x) 또는 y = −f(x)」와 같은 뜻이에요.'),
  ('|y| = |f(x)|의 그래프는 x축에 대하여 대칭이다.', true, 'y = f(x)와 y = −f(x)는 서로 x축에 대하여 대칭이에요.'),
  ('|x| + |y| = 2의 그래프로 둘러싸인 부분의 넓이는 8이다.', true, '네 꼭짓점이 (±2, 0), (0, ±2)인 정사각형이라 넓이는 {1/2} × 4 × 4 = 8이에요.'),
  ('|x| + |y| = 1의 그래프로 둘러싸인 부분의 넓이는 1이다.', false, '대각선의 길이가 2인 정사각형이라 넓이는 {1/2} × 2 × 2 = 2예요.'),
  ('|x| + |y| = 3의 그래프는 x축, y축, 원점에 대하여 모두 대칭이다.', true, 'x를 −x로, y를 −y로 바꾸어도 식이 그대로예요.'),
  ('곡선 y = x² − 4|x|와 x축의 교점은 3개이다.', true, 'x ≥ 0에서 x² − 4x = 0의 근은 0, 4이고 y축에 대하여 대칭으로 −4가 더해져 3개예요.'),
  ('방정식 f(|x|) = 0의 서로 다른 실근의 합은 항상 0이다.', true, '근이 y축에 대하여 대칭으로 짝지어지고 0은 혼자라 합이 0이에요.'),
  ('|y| = |x − 1|의 그래프는 두 직선 y = x − 1, y = −x + 1로 이루어진다.', true, 'y = x − 1 또는 y = −(x − 1)이에요.'),
];

String _wWhy(int b, int c, int k) {
  final (pos, zero) = posRoots(b, c - k);
  final n = 2 * pos + (zero ? 1 : 0);
  final eq = 'x²${termS(b, 'x')}${tail(c - k)} = 0';
  return 'x ≥ 0에서는 |x| = x라 $eq의 0 이상인 근을 찾아요. 양수인 근은 $pos개${zero ? '이고 x = 0도 근이에요' : '예요'}. '
      '그래프가 y축에 대하여 대칭이라 양수인 근은 음수 쪽에 짝이 생기고 0은 혼자예요. 그래서 서로 다른 실근은 ${fyo('$n개')}.';
}

ElemProblem _wCntOx(Random r) {
  final b = rnd(r, -6, 3), c = rnd(r, -5, 8);
  final n = wCount(b, c, 0);
  final truth = r.nextBool();
  final shown = truth ? n : (n == 0 ? pick<int>(r, const [1, 2]) : n + pick<int>(r, const [1, -1]));
  return h1Ox('곡선 ${jw('y = ${polyAbsX(b, c)}', fwa)} x축의 교점의 개수는 $shown이다.', truth, _wWhy(b, c, 0));
}

ElemProblem _wCntChoice(Random r) {
  final b = rnd(r, -6, 3), c = rnd(r, -5, 8), k = rnd(r, -4, 4);
  if (k == 0) return _wCntChoice(r);
  return countChoice(r, '방정식 ${polyAbsX(b, c)} = ${numText(k)}의 서로 다른 실근의 개수는?', wCount(b, c, k), _wWhy(b, c, k));
}

String _diamond(int a, int b, int c, [int h = 0, int k = 0]) => '${cAbs(a, xm(h))}${tAbs(b, xm(k, 'y'))} = $c';

String _diamondWhy(int a, int b, int c, Fr v) =>
    '그래프는 x축 · y축 방향의 대칭축에 대하여 대칭인 마름모예요. 가로 대각선은 ${Fr(2 * c, a).text}, 세로 대각선은 ${fira(Fr(2 * c, b).text)}서 '
    '넓이는 {1/2} × ${Fr(2 * c, a).text} × ${Fr(2 * c, b).text} = ${fyo(v.text)}.';

ElemProblem _diamondChoice(Random r) {
  final a = rnd(r, 1, 3), b = rnd(r, 1, 3), c = rnd(r, 1, 6);
  final v = Fr(2 * c * c, a * b);
  return frChoice(r, '${_diamond(a, b, c)}의 그래프로 둘러싸인 부분의 넓이는?', v, [v * fi(2), v / fi(2), Fr(c * c, a * b), v + fi(1)], _diamondWhy(a, b, c, v));
}

ElemProblem _ptOx(Random r) {
  final bb = rnd(r, -4, 4), cc = rnd(r, -5, 5), u = rnd(r, -3, 3);
  final fu = u * u + bb * u + cc;
  final bool truth;
  final int v;
  if (fu >= 0 && r.nextBool()) {
    truth = true;
    v = r.nextBool() ? fu : -fu;
  } else {
    truth = false;
    v = fu >= 0 ? pick<int>(r, [fu + 1, -fu - 1, fu + 2]) : pick<int>(r, [fu, -fu]);
  }
  final f = poly([1, bb, cc]);
  final head = 'x = ${feul(numText(u))} 넣으면 오른쪽은 ${fyo(numText(fu))}. ';
  final mid = fu < 0
      ? '|y|는 음수가 될 수 없어 x = ${numText(u)}인 점은 그래프에 없어요.'
      : '|y| = ${fira(numText(fu))} 점의 y좌표는 ${fu == 0 ? '0' : '${numText(fu)} 또는 ${numText(-fu)}'}만 될 수 있어요.';
  return h1Ox('|y| = $f의 그래프는 점 ${feul(pt(u, v))} 지난다.', truth, '$head$mid');
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => absFact(r, _t3Facts),
      1 => _wCntOx(r),
      2 => _wCntChoice(r),
      3 => _diamondChoice(r),
      _ => _ptOx(r),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final b = rnd(r, -6, 3), c = rnd(r, -5, 8), k = rnd(r, -3, 3);
      return numQ('방정식 ${polyAbsX(b, c)} = ${numText(k)}의 서로 다른 실근의 개수는?', wCount(b, c, k), _wWhy(b, c, k));
    case 1:
      final c = rnd(r, 1, 3), a = rnd(r, -3, 3), t = a + nz(r, -4, 4);
      final d = (t - a).abs();
      return numQ('|y| = ${cAbs(c, xm(a))}의 그래프와 직선 ${fro('x = ${numText(t)}')} 둘러싸인 부분의 넓이는?', c * d * d,
          '그래프는 ${jw('y = ${cAbs(c, xm(a))}', fwa)} ${jw('y = −${cAbs(c, xm(a))}', feul)} 합친 것이라 점 ${pt(a, 0)}에서 벌어지는 두 반직선이에요. '
          'x = ${numText(t)}에서 두 반직선 사이의 길이는 ${2 * c * d}, 꼭짓점까지의 거리는 ${fira('$d')} 넓이는 {1/2} × ${2 * c * d} × $d = ${fyo('${c * d * d}')}.');
    case 2:
      final a = rnd(r, 1, 3), b = rnd(r, 1, 3), c = rnd(r, 1, 6), h = rnd(r, -3, 3), k = rnd(r, -3, 3);
      final v = Fr(2 * c * c, a * b);
      return frOrSigned(r, '${_diamond(a, b, c, h, k)}의 그래프로 둘러싸인 부분의 넓이는?', v, [v * fi(2), v / fi(2), v + fi(1)],
          '${_diamond(a, b, c)}의 그래프를 평행이동한 것이라 넓이는 같아요. ${_diamondWhy(a, b, c, v)}');
    default:
      final b = rnd(r, -8, 4), c = rnd(r, -5, 6);
      final v = b < 0 ? Fr(4 * c - b * b, 4) : fi(c);
      return frOrSigned(r, '함수 y = ${polyAbsX(b, c)}의 최솟값은?', v, [fi(c), v - fi(1), v + fi(1), -v],
          b < 0
              ? 'x ≥ 0에서 y = x²${termS(b, 'x')}${tail(c)}의 꼭짓점 x = ${fga(Fr(-b, 2).text)} 0보다 커요. y축에 대하여 대칭인 쪽도 같은 값이라 최솟값은 ${fyo(v.text)}.'
              : 'x ≥ 0에서 ${fen('y = x²${termS(b, 'x')}${tail(c)}')} x = 0에서 가장 작아요. 그래서 최솟값은 ${fyo(v.text)}.');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 3) {
    case 0:
      final b = rnd(r, -8, -1), c = rnd(r, -4, 6);
      return signedQ(r, '방정식 ${polyAbsX(b, c)} = k가 서로 다른 세 실근을 갖도록 하는 상수 k의 값은?', c,
          '그래프는 y축에 대하여 대칭인 W 모양이에요. 가운데 봉우리 x = 0의 y값은 ${fyo(numText(c))}. 직선 y = k가 이 봉우리를 지날 때 x = 0과 양쪽 두 점에서 만나 세 실근이 돼요. k = ${fyo(numText(c))}.');
    case 1:
      final n = rnd(r, 1, 5), kind = r.nextInt(3);
      final h = rnd(r, -3, 3), k = rnd(r, -3, 3);
      if (kind == 2 && n < 2) return _t3Deep(r, 1);
      final m = kind == 2 ? n - 1 : n;
      final v = 2 * m * m + 2 * m + 1;
      final ineq = switch (kind) { 0 => '|x| + |y| ≤ $n', 1 => '${absX(h)} + ${absX(k, 'y')} ≤ $n', _ => '|x| + |y| < $n' };
      return numQ('부등식 ${feul(ineq)} 만족시키는 정수 x, y의 순서쌍 (x, y)의 개수는?', v,
          '${kind == 2 ? '|x| + |y| ≤ ${fwa(numText(m))} 같아요. ' : (kind == 1 ? '평행이동해도 개수는 같아 |x| + |y| ≤ ${fro(numText(m))} 세요. ' : '')}'
          'x = 0이면 y는 ${2 * m + 1}개, |x| = j(1 ≤ j ≤ $m)이면 y는 2($m − j) + 1개씩 x가 두 개예요. 모두 더하면 2 × $m² + 2 × $m + 1 = ${fyo(numText(v))}.');
    default:
      final r0 = rnd(r, -3, 3), s = rnd(r, max(r0 + 1, 1), 6);
      final b = -(r0 + s), c = r0 * s;
      return numQ('방정식 ${polyAbsX(b, c)} = 0의 서로 다른 실근 중 가장 큰 것과 가장 작은 것의 차는?', 2 * s,
          'x ≥ 0에서 x²${termS(b, 'x')}${tail(c)} = ${xf(r0)}${xf(s)} = 0의 근 중 가장 큰 것은 ${fyo(numText(s))}. y축에 대하여 대칭이라 가장 작은 근은 ${fyo(numText(-s))}. 차는 ${fyo(numText(2 * s))}.');
  }
}

final ElemTree _h1Abs3 = manuscriptTree(
  id: '고1-절댓값-03',
  title: '부분 절댓값 y = f(|x|) · |y| = f(x)',
  codes: _codes,
  summary: 'y = f(|x|)는 x ≥ 0 부분을 그려 y축에 대하여 대칭, |y| = f(x)는 y ≥ 0 부분을 그려 x축에 대하여 대칭, '
      '|y| = |f(x)|는 y = f(x)와 y = −f(x)를 합쳐요. |x| + |y| = k처럼 x · y 모두 절댓값이면 제1사분면을 그려 x축 · y축 · 원점에 대하여 대칭으로 옮겨요.',
  stages: [
    stage('고1-절댓값-03', 'check', _check, '개념 이해', 25, 'H1-AB-03-K', _t3Check),
    stage('고1-절댓값-03', 'compute', _c, 'f(|x|) = k의 실근 · 대칭 그래프의 넓이 · 최솟값', 45, 'H1-AB-03-C', _t3Calc),
    stage('고1-절댓값-03', 'compute2', _c, '세 실근 조건 · 격자점의 개수 · 근의 범위', 60, 'H1-AB-03-D', _t3Deep),
  ],
);

// ───────────────────────── 응용(2순환) ─────────────────────────

final ElemTree _h1AbsApplied = appliedTree(
  id: '고1-절댓값-응용',
  title: '절댓값 함수 응용',
  codes: _codes,
  summary: '꺾이는 점 · 접어 올린 꼭짓점 · 대칭축을 거꾸로 쓰거나 두 단계로 이어 써요.',
  remember: '|x − a| = cases{−x + a | x < a ; x − a | x ≥ a} · |x − a| + |x − b|의 최솟값 |b − a| · y = |f(x)|는 x축 아래를 접어 올림 · y = f(|x|)는 y축에 대하여 대칭 · |y| = f(x)는 x축에 대하여 대칭',
  core: '절댓값은 안이 0이 되는 곳에서 구간을 나누면 사라져요. 그래프는 「꺾이는 점」과 「접어 올린 꼭짓점」부터 잡고, 실근의 개수는 직선 y = k를 위아래로 움직이며 세요',
  typePrefix: 'H1-ABX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final a = pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3]), m = rnd(r, 1, 6);
        return signedQ(r, '함수 f(x) = |x − □| + ${absX(a)}의 최솟값이 ${numText(m)}일 때, □ 안에 알맞은 수는? (단, □ > ${numText(a)})', a + m,
            '최솟값은 두 꺾이는 점 사이의 거리 ${fyo('□ − ${par(a)}')}. □ − ${par(a)} = ${fira(numText(m))} □ = ${fyo(numText(a + m))}.');
      case 1:
        final b = rnd(r, -5, 5), k = rnd(r, 1, 5);
        return signedQ(r, '방정식 |x − □| = $k의 두 근의 합이 ${numText(2 * b)}일 때, □ 안에 알맞은 수는?', b,
            '두 근은 □ + $k, □ − ${fira('$k')} 합은 2 × □예요. 2 × □ = ${fira(numText(2 * b))} □ = ${fyo(numText(b))}.');
      default:
        final n = rnd(r, 1, 7);
        return numQ('|x| + |y| = □의 그래프로 둘러싸인 부분의 넓이가 ${2 * n * n}일 때, □ 안에 알맞은 양수는?', n,
            '|x| + |y| = □는 대각선의 길이가 2 × □인 정사각형이라 넓이는 2 × □²이에요. 2 × □² = ${fira('${2 * n * n}')} □ = ${fyo('$n')}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final p = rnd(r, -5, 5), q = rnd(r, -5, 5);
        return signedQ(r, '함수 y = |x − a| + k의 그래프가 꺾이는 점의 좌표가 ${pt(p, q)}일 때, a + k의 값은? (단, a, k는 상수이다.)', p + q,
            '꺾이는 점은 ${fyo('(a, k)')}. 그래서 a = ${numText(p)}, k = ${fira(numText(q))} a + k = ${fyo(numText(p + q))}.');
      case 1:
        final m = pick<int>(r, const [-3, -2, -1, 1, 2, 3]), d = pick<int>(r, const [1, 4, 9]), k = d;
        final a = m * m - d;
        return signedQ(r, '곡선 ${jw('y = |x²${termS(-2 * m, 'x')} + a|', fwa)} 직선 ${jw('y = $k', fga)} 서로 다른 세 점에서 만날 때, 상수 a의 값은?', a,
            'x²${termS(-2 * m, 'x')} + a = ${xf(m)}² + a − ${m * m}이라 접혀 올라간 꼭짓점의 y값은 ${fyo('${m * m} − a')}. 세 점에서 만나려면 ${m * m} − a = ${fira('$k')} a = ${fyo(numText(a))}.');
      default:
        final b = rnd(r, -5, 3), t = nz(r, -4, 4);
        final a = -(t * t) - b * t.abs();
        return signedQ(r, '방정식 ${polyAbsX(b, 0)} + a = 0의 한 근이 ${numText(t)}일 때, 상수 a의 값은?', a,
            'x = ${feul(numText(t))} 넣으면 ${t * t}${b == 0 ? '' : ' ${b > 0 ? '+' : '−'} ${b.abs()} × ${t.abs()}'} + a = 0이에요. 그래서 a = ${fyo(numText(a))}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = twoDistinct(r, -4, 4);
        final d = 2 * rnd(r, 1, 3);
        final mm = b - a, n = b - a + d;
        return numQ('함수 f(x) = ${absX(a)} + ${absX(b)}의 최솟값을 m, 방정식 f(x) = m + $d의 두 근의 차를 n이라 할 때, m + n의 값은?', mm + n,
            'm = ${fyo(numText(mm))}. f(x) = ${mm + d}의 두 근은 x = ${Fr(a + b - mm - d, 2).text}, x = ${fira(Fr(a + b + mm + d, 2).text)} n = ${fyo('$n')}. m + n = ${fyo('${mm + n}')}.');
      case 1:
        final b = 2 * rnd(r, -4, -1), c = rnd(r, -4, 6);
        final m = c - b * b ~/ 4, n = wCount(b, c, 0);
        return signedQ(r, '함수 y = ${polyAbsX(b, c)}의 최솟값을 m, 이 함수의 그래프와 x축의 교점의 개수를 n이라 할 때, m + n의 값은?', m + n,
            'x ≥ 0에서 꼭짓점 x = ${numText(-b ~/ 2)}의 y값이 최솟값이라 m = ${fyo(numText(m))}. ${_wWhy(b, c, 0)} m + n = ${fyo(numText(m + n))}.');
      default:
        final v3 = pickDistinct(r, 3, -5, 5);
        final a = v3[0], b = v3[1], c = v3[2];
        return signedQ(r, '${jw('함수 f(x) = ${absX(a)} + ${absX(b)} + ${absX(c)}', fen)} x = t에서 최솟값 m을 갖는다. t + m의 값은?', b + c - a,
            '가운데 점에서 가장 작아서 t = ${fgo(numText(b))} m = ${fyo(numText(c - a))}. t + m = ${fyo(numText(b + c - a))}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -4, 4), b = rnd(r, -3, 6), c = rnd(r, -3, 3);
        final g = c * c - b, v = (g - a).abs();
        return numQ('두 함수 f(x) = ${absX(a)}, g(x) = ${poly([1, 0, -b])}에 대하여 (f∘g)(${numText(c)})의 값은?', v,
            '먼저 g(${numText(c)}) = ${fyo(numText(g))}. 그다음 f(${numText(g)}) = ${absEval(g, a)}이라 (f∘g)(${numText(c)}) = ${fyo(numText(v))}.');
      case 1:
        final a = rnd(r, -4, 4), b = rnd(r, -4, 4), k = rnd(r, 1, 4), m = rnd(r, 1, 4);
        final lo = max(a - k, b - m), hi = min(a + k, b + m);
        final n = max(0, hi - lo + 1);
        return numQ('두 부등식 ${absX(a)} ≤ $k, ${absX(b)} ≤ ${jw(numText(m), feul)} 동시에 만족시키는 정수 x의 개수는?', n,
            '${absX(a)} ≤ ${fen(numText(k))} ${numText(a - k)} ≤ x ≤ ${fgo(numText(a + k))}, ${absX(b)} ≤ ${fen(numText(m))} ${numText(b - m)} ≤ x ≤ ${fyo(numText(b + m))}. '
            '${n == 0 ? '겹치는 부분이 없어 0개예요.' : '겹치는 부분은 ${numText(lo)} ≤ x ≤ ${fira(numText(hi))} 정수는 ${fyo('$n개')}.'}');
      default:
        final a = rnd(r, 1, 4), k = rnd(r, 1, 6);
        int cnt(int w) => w > 0 ? 2 : (w == 0 ? 1 : 0);
        final n = cnt(a + k) + cnt(a - k);
        return numQ('함수 f(x) = ${absX(a)}에 대하여 방정식 f(f(x)) = $k의 서로 다른 실근의 개수는?', n,
            'f(f(x)) = |${absX(a)} − $a| = ${fira('$k')} ${absX(a)} − $a = $k 또는 ${absX(a)} − $a = ${fyo('−$k')}. 곧 ${absX(a)} = ${a + k} 또는 ${absX(a)} = ${fyo(numText(a - k))}. '
            '절댓값이 양수이면 근이 2개, 0이면 1개, 음수이면 없어서 모두 ${fyo('$n개')}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -6, 6), k = rnd(r, 1, 6);
        final v = (a - k) * (a + k);
        return signedQ(r, '방정식 ${absX(a)} = $k의 두 근의 곱은?', v, '두 근은 ${numText(a + k)}, ${fira(numText(a - k))} 곱은 ${fyo(numText(v))}.');
      case 1:
        final n = rnd(r, 1, 9);
        return numQ('|x| + |y| = $n의 그래프로 둘러싸인 부분의 넓이는?', 2 * n * n, '대각선의 길이가 ${2 * n}인 정사각형이라 {1/2} × ${2 * n} × ${2 * n} = ${fyo('${2 * n * n}')}.');
      default:
        final (a, b) = twoDistinct(r, -7, 7);
        return numQ('함수 y = ${absX(a)} + ${absX(b)}의 최솟값은?', b - a, '두 꺾이는 점 사이의 거리 ${numText(b)} − ${par(a)} = ${fyo(numText(b - a))}.');
    }
  },
);

/// 고1 추가학습 「절댓값 함수」 단원.
final ElemUnit unitH1AbsFn = ElemUnit(
  id: 'h1-absfn',
  grade: 10,
  term: 2,
  title: '절댓값 함수(추가학습)',
  achievementCodes: _codes,
  trees: [_h1Abs1, _h1Abs2, _h1Abs3],
  applied: _h1AbsApplied,
);
