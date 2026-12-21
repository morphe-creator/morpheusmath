/// 고3 「인공지능 수학」 3단원 「분류와 예측」.
///
/// 흐름: 소통형 개념(원고 docs/elementary_concepts/h3-ai-pred.md, 「조건부확률 스팸 필터 분류기」 AI 체험 포함)
/// → 개념 이해(O/X · 잘 모르겠다 · 5지선다) → 연산 2단계 → 2순환 응용 → 심화 사다리(advanced/h3_ai_pred_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고3-AI예측-01 최소제곱 추세선 (평균점 · 기울기 {∑(x − x̄)(y − ȳ)/∑(x − x̄)²} · 예측값 · 잔차 · 오차제곱합)
/// - 고3-AI예측-02 조건부확률과 베이즈 분류 (P(A | B) · 베이즈 정리 · 나이브 베이즈 스팸 분류)
/// - 고3-AI예측-03 의사결정트리와 정보 이득 (지니 불순도 · 가중 불순도 · 정보 이득 · 엔트로피 직관)
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['12인수04-02'];
const List<String> _codes2 = ['12인수04-01'];
const List<String> _codes3 = <String>[]; // Optional enrichment: decision tree.
const List<String> _codesAll = [..._codes1, ..._codes2];

typedef _Fact = (String, bool, String);

/// 사실 O/X: 먼저 O · X를 반반으로 정하고 그쪽 문장에서 고른다(O 비율이 문장 수에 끌려가지 않게).
ElemProblem _fact(Random r, List<_Fact> facts) {
  final want = r.nextBool();
  final pool = [for (final f in facts) if (f.$2 == want) f];
  final (s, t, why) = pick(r, pool.isEmpty ? facts : pool);
  return H3AiAudit.rec(h1Ox(s, t, why), 'fact', [t]);
}

const _names = ['A', 'B', 'C', 'D', 'E'];

// ───────────────────────── 01 최소제곱 추세선 ─────────────────────────

/// 자료(x = 1 ~ n)와 최소제곱 추세선 계수.
class _Reg {
  _Reg(this.xs, this.ys) {
    final n = xs.length;
    mx = Fr(sumI(xs), n);
    my = Fr(sumI(ys), n);
    var sxy = fi(0), sxx = fi(0);
    for (var k = 0; k < n; k++) {
      final dx = fi(xs[k]) - mx, dy = fi(ys[k]) - my;
      sxy = sxy + dx * dy;
      sxx = sxx + dx * dx;
    }
    a = sxy / sxx;
    b = my - a * mx;
    this.sxy = sxy;
    this.sxx = sxx;
  }
  final List<int> xs, ys;
  late final Fr mx, my, a, b, sxy, sxx;

  Fr at(int x) => a * fi(x) + b;
  String get pts => [for (var k = 0; k < xs.length; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', ');
}

_Reg _reg(Random r, {int n = 5}) {
  final xs = [for (var k = 1; k <= n; k++) k];
  final base = rnd(r, 1, 6), slope = rnd(r, 1, 3);
  final ys = [for (final x in xs) base + slope * x + rnd(r, -2, 2)];
  return _Reg(xs, ys);
}

String _lineT(Fr a, Fr b) => 'ŷ = ${frD(a, decimal: true) == '1' ? '' : frD(a, decimal: true)}x${b.isZero ? '' : (b.sign > 0 ? ' + ${frD(b, decimal: true)}' : ' − ${frD(-b, decimal: true)}')}';

const List<_Fact> _t1Facts = [
  ('최소제곱법은 잔차(실제값 − 예측값)의 제곱의 합이 가장 작도록 직선을 정한다.', true, '오차가 양수 · 음수로 지워지지 않게 제곱해서 더해요.'),
  ('절편을 포함하는 최소제곱 추세선 ŷ = ax + b는 평균점 (x̄, ȳ)를 지난다.', true, 'ŷ = a(x − x̄) + ȳ 꼴이라 x = x̄이면 ŷ = ȳ예요.'),
  ('x값이 모두 같지 않을 때, 절편을 포함하는 최소제곱 추세선의 기울기는 {∑(x − x̄)(y − ȳ)/∑(x − x̄)²}이다.', true, '오차제곱합을 기울기로 미분해 0이 되는 값을 구하면 이 식이 나와요.'),
  ('잔차의 합은 0보다 항상 크다.', false, '절편을 포함하는 최소제곱 추세선의 잔차의 합은 0이에요. 양수 잔차와 음수 잔차가 서로 지워져요.'),
  ('잔차를 제곱하지 않고 더한 값이 가장 작은 직선을 고르면 최소제곱 추세선과 같다.', false, '그냥 더하면 큰 양수 오차와 큰 음수 오차가 지워져 엉뚱한 직선도 합이 0이 돼요.'),
  ('추세선의 기울기가 양수이면 x가 커질 때 y도 대체로 커지는 경향이 있다.', true, '양의 상관관계예요.'),
  ('자료의 범위를 크게 벗어난 x에서도 추세선의 예측값은 항상 정확하다.', false, '자료가 없는 곳은 경향이 달라질 수 있어 외삽 예측은 조심해야 해요.'),
  ('모든 자료의 y값에 5를 더하면 추세선의 기울기는 바뀌지 않는다.', true, '직선이 위로 5만큼 평행이동할 뿐 기울기는 그대로예요.'),
  ('잔차가 양수인 점은 추세선보다 위에 있다.', true, '실제값이 예측값보다 크니 직선 위쪽이에요.'),
  ('최소제곱 추세선은 모든 자료점을 반드시 지난다.', false, '대부분의 점은 추세선 위아래에 흩어져 있어요. 잔차가 0이 아닌 점이 많아요.'),
  ('모든 자료의 y값에 5를 더하면 추세선의 기울기도 5만큼 커진다.', false, '모두 위로 5만큼 옮기면 기울기는 그대로이고 y절편만 5 커져요.'),
  ('잔차가 음수인 점은 추세선보다 위에 있다.', false, '실제값이 예측값보다 작아서 추세선보다 아래에 있어요.'),
];

ElemProblem _meanOx(Random r) {
  final g = _reg(r);
  final t = r.nextBool();
  final shownY = t ? g.my : g.my + Fr(pick<int>(r, const [-1, 1, 2, -2]), 5);
  return H3AiAudit.rec(
      h1Ox('다섯 점 ${g.pts}의 절편을 포함한 최소제곱 추세선 ŷ = ax + b는 점 (${frD(g.mx, decimal: true)}, ${frD(shownY, decimal: true)})${fnBatchim(frD(shownY, decimal: true)) ? '을' : '를'} 지난다.', t,
          '추세선은 평균점 (x̄, ȳ)를 지나요. x̄ = ${frD(g.mx, decimal: true)}, ȳ = {${sumI(g.ys)}/5} = ${fyo(frD(g.my, decimal: true))}'),
      'ox:mean', [...g.ys, shownY.n, shownY.d]);
}

ElemProblem _slopePick(Random r) {
  final g = _reg(r);
  return H3AiAudit.rec(
      aiFrPick(r, '다섯 점 ${g.pts}에 대한 절편을 포함한 최소제곱 추세선 ŷ = ax + b의 기울기는?', g.a, [g.sxy, g.sxy / fi(5), g.my / g.mx], '∑(x − x̄)(y − ȳ) = ${frD(g.sxy, decimal: true)}, ∑(x − x̄)² = ${frD(g.sxx, decimal: true)}이라 기울기는 ${frD(g.sxy, decimal: true)} ÷ ${frD(g.sxx, decimal: true)} = ${fyo(frD(g.a, decimal: true))}',
          decimal: true),
      'slope', g.ys);
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _meanOx(r),
      2 => _slopePick(r),
      3 => _fact(r, _t1Facts),
      _ => _meanOx(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final g = _reg(r);
      return H3AiAudit.rec(aiFrQ(r, '다섯 점 ${g.pts}의 평균점의 y좌표는?', g.my, [fi(sumI(g.ys)), g.mx], 'ȳ = {${sumI(g.ys)}/5} = ${fyo(frD(g.my, decimal: true))}', decimal: true),
          'meany', g.ys);
    case 1:
      final g = _reg(r);
      return H3AiAudit.rec(
          aiFrQ(r, '다섯 점 ${g.pts}에 대한 절편을 포함한 최소제곱 추세선 ŷ = ax + b의 기울기는?', g.a, [g.sxy, g.my / g.mx],
              'x̄ = 3, ȳ = ${frD(g.my, decimal: true)}이라 ∑(x − x̄)(y − ȳ) = ${frD(g.sxy, decimal: true)}, ∑(x − x̄)² = 10이에요. 기울기는 ${fyo(frD(g.a, decimal: true))}', decimal: true),
          'slope', g.ys);
    case 2:
      final g = _reg(r);
      return H3AiAudit.rec(
          aiFrQ(r, '다섯 점 ${g.pts}에 대한 절편을 포함한 최소제곱 추세선 ŷ = ax + b의 y절편은?', g.b, [g.my, g.a, g.my - g.a],
              '기울기 a = ${fyo(frD(g.a, decimal: true))}. 추세선은 평균점 (3, ${frD(g.my, decimal: true)})${fnBatchim(frD(g.my, decimal: true)) ? '을' : '를'} 지나서 b = ȳ − 3a = ${frD(g.my, decimal: true)} − 3 × ${frD(g.a, decimal: true)} = ${fyo(frD(g.b, decimal: true))}',
              decimal: true),
          'icpt', g.ys);
    case 3:
      final a = rnd(r, 2, 9), b = rnd(r, 1, 30), x = rnd(r, 2, 12);
      final ad = Fr(a, 2), y = ad * fi(x) + fi(b);
      return H3AiAudit.rec(
          aiFrQ(r, '공부 시간 x(시간)로 점수를 예측하는 추세선이 ${_lineT(ad, fi(b))}일 때, 공부 시간이 $x시간인 학생의 예측 점수는?', y, [ad * fi(x), fi(x) + fi(b)],
              '${frD(ad, decimal: true)} × $x + $b = ${fyo(frD(y, decimal: true))}', decimal: true),
          'pred', [ad.n, ad.d, b, x]);
    default:
      final a = rnd(r, 1, 4), b = rnd(r, -3, 5), x = rnd(r, 1, 8), e = rnd(r, -5, 5);
      final y = a * x + b + e;
      final prompt = '추세선 ${_lineT(fi(a), fi(b))}에 대하여 점 ($x, ${numText(y)})의 잔차(실제값 − 예측값)는?';
      final why = '예측값은 $a × $x${tail(b)} = ${numText(a * x + b)}이라 잔차는 ${numText(y)} − ${par(a * x + b)} = ${fyo(numText(e))}';
      return H3AiAudit.rec(e >= 0 ? numQ(prompt, e, why) : aiIntPick(r, prompt, e, [-e], why), 'resid', [a, b, x, y]);
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final g = _reg(r);
      final x0 = rnd(r, 6, 9);
      final v = g.at(x0);
      return H3AiAudit.rec(
          aiFrQ(r, '다섯 점 ${g.pts}에 대한 절편을 포함한 최소제곱 추세선 ŷ = ax + b로 x = $x0일 때의 y값을 예측한 값은?', v, [g.my, g.a * fi(x0)],
              '기울기 ${frD(g.a, decimal: true)}, y절편 ${frD(g.b, decimal: true)}이라 ${frD(g.a, decimal: true)} × $x0 + ${_p0d(g.b)} = ${fyo(frD(v, decimal: true))}', decimal: true),
          'predreg', [...g.ys, x0]);
    case 1:
      final a = rnd(r, 1, 3), b = rnd(r, 0, 4);
      final xs = [1, 2, 3, 4], es = [for (var k = 0; k < 4; k++) rnd(r, -3, 3)];
      final ys = [for (var k = 0; k < 4; k++) a * xs[k] + b + es[k]];
      final sse = sumI([for (final e in es) e * e]);
      return H3AiAudit.rec(
          numQ('네 점 ${[for (var k = 0; k < 4; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', ')}에 대하여 직선 ${_lineT(fi(a), fi(b))}의 오차제곱합(잔차의 제곱의 합)은?', sse,
              '잔차는 ${es.map(numText).join(', ')}이라 제곱의 합은 ${fyo(sse)}'),
          'sse', [a, b, ...ys]);
    case 2:
      final ys = [for (var k = 1; k <= 4; k++) 2 * k + rnd(r, -2, 2)];
      final l1 = (2, 0), l2 = (1, 2);
      int sse((int, int) l) => sumI([for (var k = 1; k <= 4; k++) (ys[k - 1] - l.$1 * k - l.$2) * (ys[k - 1] - l.$1 * k - l.$2)]);
      final s1 = sse(l1), s2 = sse(l2);
      if (s1 == s2) return _t1Deep(r, i);
      return H3AiAudit.rec(
          numQ('네 점 ${[for (var k = 1; k <= 4; k++) '($k, ${ys[k - 1]})'].join(', ')}에 대하여 두 직선 ŷ = 2x, ŷ = x + 2 중 오차제곱합이 더 작은 직선의 오차제곱합은?', min(s1, s2),
              'ŷ = 2x의 오차제곱합은 $s1, ŷ = x + 2의 오차제곱합은 $s2이라 더 작은 값은 ${fyo(min(s1, s2))}'),
          'ssecmp', ys);
    default:
      final mx = rnd(r, 2, 8), my = rnd(r, 10, 40);
      final a = Fr(rnd(r, 2, 9), 2);
      final b = fi(my) - a * fi(mx);
      return H3AiAudit.rec(
          aiFrQ(r, '자료의 평균이 x̄ = $mx, ȳ = $my이고 최소제곱 추세선의 기울기가 ${frD(a, decimal: true)}일 때, 추세선의 y절편은?', b, [fi(my) + a * fi(mx), fi(my), a * fi(mx)],
              '추세선은 평균점 ($mx, $my)${fnBatchim(my) ? '을' : '를'} 지나서 $my = ${frD(a, decimal: true)} × $mx + b, b = ${fyo(frD(b, decimal: true))}', decimal: true),
          'icptmean', [mx, my, a.n, a.d]);
  }
}

String _p0d(Fr v) => v.sign < 0 ? '(${frD(v, decimal: true)})' : frD(v, decimal: true);

final ElemTree _h3AiPred1 = manuscriptTree(
  id: '고3-AI예측-01',
  title: '최소제곱 추세선',
  codes: _codes1,
  summary: '절편을 포함한 최소제곱 추세선 ŷ = ax + b는 잔차 제곱의 합을 가장 작게 하는 직선으로, 평균점 (x̄, ȳ)를 지나요. x값이 모두 같지 않을 때 기울기는 {∑(x − x̄)(y − ȳ)/∑(x − x̄)²}예요. x값이 모두 같으면 기울기를 하나로 정할 수 없어요.',
  stages: [
    stage('고3-AI예측-01', 'check', _check, '개념 이해', 25, 'H3-AI-PR-01-K', _t1Check),
    stage('고3-AI예측-01', 'compute', _c, '평균점 · 기울기 · y절편 · 예측값 · 잔차', 45, 'H3-AI-PR-01-C', _t1Calc),
    stage('고3-AI예측-01', 'compute2', _c, '추세선 예측 · 오차제곱합 · 직선 견주기', 70, 'H3-AI-PR-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 조건부확률과 베이즈 분류 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('도서관 방문 기록 40건 중 12건에서 기다렸다면 대기의 상대도수는 0.3이다.', true, '대기 횟수 12를 전체 관찰 횟수 40으로 나눠요.'),
  ('P(A | B)는 사건 B가 일어났을 때 사건 A가 일어날 확률이고 {P(A ∩ B)/P(B)}이다.', true, '표본공간을 B로 좁혀서 그 안에서 A의 비율을 봐요.'),
  ('P(스팸 | 「무료」)와 P(「무료」 | 스팸)은 항상 같다.', false, '앞은 「무료」가 든 메일 중 스팸의 비율, 뒤는 스팸 중 「무료」가 든 비율이라 보통 달라요.'),
  ('베이즈 정리는 P(A | B) = {P(B | A)P(A)/P(B)}이다.', true, 'P(A ∩ B)를 두 가지로 쓰면 나와요.'),
  ('사전확률은 자료(증거)를 보기 전에 가지고 있던 확률이다.', true, '증거를 본 뒤 고친 확률이 사후확률이에요.'),
  ('나이브 베이즈 분류는 범주가 정해지면 단어들이 서로 독립이라고 가정한다.', true, '그래서 P(단어₁, 단어₂ | 스팸) = P(단어₁ | 스팸)P(단어₂ | 스팸)으로 곱해요.'),
  ('스팸 메일이 전체의 1 %뿐이어도 「무료」가 든 메일은 대부분 스팸이라고 단정할 수 있다.', false, '사전확률이 매우 작으면 P(스팸 | 「무료」)도 작을 수 있어요. 베이즈 정리로 계산해 봐야 해요.'),
  ('P(B) = P(B | A)P(A) + P(B | A가 아님)P(A가 아님)처럼 경우를 나누어 더하는 것을 전확률이라 한다.', true, '모든 경우로 나누어 더하면 전체 확률이 돼요.'),
  ('두 사건 A, B가 독립이면 P(A | B) = P(A)이다.', true, 'B가 일어났다는 정보가 A의 확률을 바꾸지 않아요.'),
  ('스팸 필터는 P(스팸 | 단어들)과 P(정상 | 단어들) 중 큰 쪽으로 분류한다.', true, '두 사후확률을 견주어 큰 쪽 범주로 정해요.'),
  ('P(A | B)는 항상 P(A ∩ B)보다 작다.', false, 'P(B) ≤ 1이라 P(B)로 나누면 오히려 커지거나 같아요.'),
  ('사후확률은 자료(증거)를 보기 전에 가지고 있던 확률이다.', false, '그것은 사전확률이에요. 사후확률은 증거를 본 뒤의 확률이에요.'),
  ('나이브 베이즈 분류는 범주가 정해져도 단어들이 서로 영향을 준다고 가정한다.', false, '범주가 정해지면 단어들이 서로 독립이라고 가정해요.'),
  ('두 사건 A, B가 독립이면 P(A | B) = P(B)이다.', false, '독립이면 P(A | B) = P(A)예요.'),
  ('베이즈 정리에서 P(B)는 항상 1이다.', false, 'P(B)는 전확률로 구하는 값이고 보통 1보다 작아요.'),
];

ElemProblem _condOx(Random r) {
  final sw = rnd(r, 5, 30), sn = rnd(r, 1, 20), nw = rnd(r, 1, 20), nn = rnd(r, 20, 60);
  final v = Fr(sw, sw + nw);
  final t = r.nextBool();
  final shown = t ? v : pick(r, [Fr(sw, sw + sn), Fr(sw, sw + sn + nw + nn), Fr(nw, sw + nw)].where((x) => x != v).toList());
  return H3AiAudit.rec(
      h1Ox('스팸 메일 ${sw + sn}개 중 「무료」가 든 메일이 $sw개, 정상 메일 ${nw + nn}개 중 「무료」가 든 메일이 $nw개일 때, 「무료」가 든 메일이 스팸일 확률은 ${fida(shown.text)}.', t,
          '「무료」가 든 메일은 $sw + $nw = ${sw + nw}개이고 그중 스팸이 $sw개라 ${fyo(v.text)}'),
      'ox:cond', [sw, sn, nw, nn, shown.n, shown.d]);
}

/// 베이즈: 사전확률 p, P(W | S) = a, P(W | N) = b (모두 유리수).
Fr _bayes(Fr p, Fr a, Fr b) => p * a / (p * a + (fi(1) - p) * b);

const List<Fr> _probs = [Fr.c(1, 10), Fr.c(1, 5), Fr.c(3, 10), Fr.c(2, 5), Fr.c(1, 2), Fr.c(3, 5), Fr.c(7, 10), Fr.c(4, 5), Fr.c(9, 10)];

String _pd(Fr f) => frD(f, decimal: true);

ElemProblem _bayesPick(Random r) {
  final p = pick(r, _probs), a = pick(r, _probs), b = pick(r, _probs);
  final v = _bayes(p, a, b);
  return H3AiAudit.rec(
      aiFrPick(r, '전체 메일의 스팸 비율이 ${_pd(p)}이고, 스팸 메일에 「당첨」이 들어 있을 확률이 ${_pd(a)}, 정상 메일에 「당첨」이 들어 있을 확률이 ${fida(_pd(b))}. 「당첨」이 든 메일이 스팸일 확률은?', v,
          [a, p * a, p * a + (fi(1) - p) * b], 'P(스팸 | 당첨) = {${_pd(p)} × ${_pd(a)}/${_pd(p)} × ${_pd(a)} + ${_pd(fi(1) - p)} × ${_pd(b)}} = ${fyo(v.text)}'),
      'bayes', [p.n, p.d, a.n, a.d, b.n, b.d]);
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _condOx(r),
      2 => _bayesPick(r),
      3 => _fact(r, _t2Facts),
      _ => _condOx(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final sw = rnd(r, 5, 30), sn = rnd(r, 1, 20), nw = rnd(r, 1, 20), nn = rnd(r, 20, 60);
      final v = Fr(sw, sw + nw);
      return H3AiAudit.rec(
          aiFrQ(r, '메일 ${sw + sn + nw + nn}개를 조사했더니 스팸이면서 「무료」가 든 메일이 $sw개, 스팸이면서 「무료」가 없는 메일이 $sn개, 정상이면서 「무료」가 든 메일이 $nw개, 정상이면서 「무료」가 없는 메일이 $nn개였다. 「무료」가 든 메일 하나를 골랐을 때 스팸일 확률은?',
              v, [Fr(sw, sw + sn), Fr(sw, sw + sn + nw + nn)], '「무료」가 든 메일 ${sw + nw}개 중 스팸은 $sw개라 ${fyo(v.text)}'),
          'cond', [sw, sn, nw, nn]);
    case 1:
      final sw = rnd(r, 5, 30), sn = rnd(r, 1, 20), nw = rnd(r, 1, 20), nn = rnd(r, 20, 60);
      final v = Fr(sw, sw + sn);
      return H3AiAudit.rec(
          aiFrQ(r, '스팸 메일 ${sw + sn}개 중 「무료」가 든 메일이 $sw개, 정상 메일 ${nw + nn}개 중 「무료」가 든 메일이 $nw개이다. P(「무료」 | 스팸)의 값은?', v, [Fr(sw, sw + nw), Fr(nw, nw + nn)],
              '스팸 ${sw + sn}개 중 「무료」가 든 메일이 $sw개라 ${fyo(v.text)}'),
          'likeli', [sw, sn, nw, nn]);
    case 2:
      final p = pick(r, _probs), a = pick(r, _probs), b = pick(r, _probs);
      final v = _bayes(p, a, b);
      return H3AiAudit.rec(
          aiFrQ(r, 'P(스팸) = ${_pd(p)}, P(「할인」 | 스팸) = ${_pd(a)}, P(「할인」 | 정상) = ${_pd(b)}일 때, P(스팸 | 「할인」)의 값은?', v, [a, p * a],
              '{${_pd(p)} × ${_pd(a)}/${_pd(p)} × ${_pd(a)} + ${_pd(fi(1) - p)} × ${_pd(b)}} = ${fyo(v.text)}'),
          'bayes', [p.n, p.d, a.n, a.d, b.n, b.d]);
    case 3:
      final p = pick(r, _probs), a = pick(r, _probs), b = pick(r, _probs);
      final v = p * a + (fi(1) - p) * b;
      return H3AiAudit.rec(
          aiFrQ(r, 'P(스팸) = ${_pd(p)}, P(「광고」 | 스팸) = ${_pd(a)}, P(「광고」 | 정상) = ${_pd(b)}일 때, 메일 하나에 「광고」가 들어 있을 확률은?', v, [a + b, p * a, Fr(1, 2)],
              '${_pd(p)} × ${_pd(a)} + ${_pd(fi(1) - p)} × ${_pd(b)} = ${fyo(_pd(v))}', decimal: true),
          'total', [p.n, p.d, a.n, a.d, b.n, b.d]);
    default:
      final n = pick(r, const [100, 200, 500, 1000]);
      final p = pick(r, _probs), a = pick(r, _probs);
      final v = fi(n) * p * a;
      if (!v.isInt) return _t2Calc(r, i);
      return H3AiAudit.rec(
          numQ('메일 $n개 중 스팸의 비율이 ${_pd(p)}이고, 스팸 메일에 「이벤트」가 들어 있을 확률이 ${fida(_pd(a))}. 「이벤트」가 든 스팸 메일은 몇 개로 기대되는가?', v.n,
              '$n × ${_pd(p)} × ${_pd(a)} = ${fyo(v.n)}'),
          'expect', [n, p.n, p.d, a.n, a.d]);
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final p = pick(r, _probs), a1 = pick(r, _probs), a2 = pick(r, _probs), b1 = pick(r, _probs), b2 = pick(r, _probs);
      final s = p * a1 * a2, n = (fi(1) - p) * b1 * b2;
      final v = s / (s + n);
      return H3AiAudit.rec(
          aiFrQ(r, '나이브 베이즈 스팸 필터에서 P(스팸) = ${_pd(p)}이고, 스팸일 때 「무료」 · 「당첨」이 나올 확률은 각각 ${_pd(a1)}, ${_pd(a2)}, 정상일 때는 각각 ${_pd(b1)}, ${fida(_pd(b2))}. 「무료」와 「당첨」이 모두 든 메일이 스팸일 확률은?',
              v, [s, s / n, a1 * a2], '스팸 쪽 ${_pd(p)} × ${_pd(a1)} × ${_pd(a2)} = ${_pd(s)}, 정상 쪽 ${_pd(fi(1) - p)} × ${_pd(b1)} × ${'${_pd(b2)} = ${_pd(n)}'}이라 사후확률은 {${_pd(s)}/${_pd(s)} + ${_pd(n)}} = ${fyo(v.text)}'),
          'nb2', [p.n, p.d, a1.n, a1.d, a2.n, a2.d, b1.n, b1.d, b2.n, b2.d]);
    case 1:
      final p = pick(r, _probs), a = pick(r, _probs), b = pick(r, _probs);
      final ratio = p * a / ((fi(1) - p) * b);
      return H3AiAudit.rec(
          aiFrQ(r, 'P(스팸) = ${_pd(p)}, P(「대출」 | 스팸) = ${_pd(a)}, P(「대출」 | 정상) = ${_pd(b)}일 때, {P(스팸 | 「대출」)/P(정상 | 「대출」)}의 값은?', ratio, [a / b, p / (fi(1) - p)],
              '분모 P(「대출」)이 같아서 지워지고 {${_pd(p)} × ${_pd(a)}/${_pd(fi(1) - p)} × ${_pd(b)}} = ${fyo(ratio.text)}. 1보다 크면 스팸으로 분류해요.'),
          'odds', [p.n, p.d, a.n, a.d, b.n, b.d]);
    case 2:
      final n = pick(r, const [1000, 2000, 10000]);
      final p = pick(r, const [Fr.c(1, 100), Fr.c(1, 50), Fr.c(1, 20), Fr.c(1, 10)]), sens = pick(r, const [Fr.c(9, 10), Fr.c(4, 5), Fr.c(19, 20)]), fp = pick(r, const [Fr.c(1, 10), Fr.c(1, 20), Fr.c(1, 50)]);
      final tp = fi(n) * p * sens, fpos = fi(n) * (fi(1) - p) * fp;
      if (!tp.isInt || !fpos.isInt) return _t2Deep(r, i);
      final v = tp / (tp + fpos);
      return H3AiAudit.rec(
          aiFrQ(r, '$n명 중 ${_pd(p)}의 비율로 어떤 질병이 있다. AI 진단기는 환자를 ${_pd(sens)}의 확률로 양성이라 판정하고, 환자가 아닌 사람을 ${_pd(fp)}의 확률로 양성이라 잘못 판정한다. 양성 판정을 받은 사람이 실제 환자일 확률은?',
              v, [sens, fi(1) - fp, p], '환자이면서 양성 ${tp.n}명, 환자가 아니면서 양성 ${fpos.n}명이라 {${tp.n}/${tp.n} + ${fpos.n}} = ${fyo(v.text)}'),
          'diag', [n, p.n, p.d, sens.n, sens.d, fp.n, fp.d]);
    default:
      final p = pick(r, const [Fr.c(1, 5), Fr.c(1, 4), Fr.c(1, 3), Fr.c(2, 5), Fr.c(1, 2)]), a = pick(r, _probs);
      final bmax = p * a / (fi(1) - p);
      if (bmax.n >= bmax.d) return _t2Deep(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, 'P(스팸) = ${p.text}, P(「쿠폰」 | 스팸) = ${_pd(a)}이다. 「쿠폰」이 든 메일을 스팸으로 분류하는 기준이 P(스팸 | 「쿠폰」) ≥ {1/2}일 때, 이 기준을 만족시키는 P(「쿠폰」 | 정상)의 최댓값은?', bmax,
              [p * a, a, fi(1) - p], 'P(스팸 | 「쿠폰」) ≥ {1/2} ⇔ P(스팸)P(「쿠폰」 | 스팸) ≥ P(정상)P(「쿠폰」 | 정상)이에요. ${p.text} × ${_pd(a)} ≥ ${(fi(1) - p).text} × b에서 b ≤ ${fyo(bmax.text)}'),
          'bmax', [p.n, p.d, a.n, a.d]);
  }
}

final ElemTree _h3AiPred2 = manuscriptTree(
  id: '고3-AI예측-02',
  title: '조건부확률과 베이즈 분류',
  codes: _codes2,
  summary: 'P(A | B) = {P(A ∩ B)/P(B)}로 범위를 좁혀 확률을 봐요. 베이즈 정리로 P(단어 | 스팸)에서 P(스팸 | 단어)를 구하고, 나이브 베이즈는 단어 확률을 곱해 스팸 · 정상 중 큰 쪽으로 분류해요.',
  stages: [
    stage('고3-AI예측-02', 'check', _check, '개념 이해', 25, 'H3-AI-PR-02-K', _t2Check),
    stage('고3-AI예측-02', 'compute', _c, '표로 조건부확률 · 베이즈 정리 · 전확률 · 기댓값', 50, 'H3-AI-PR-02-C', _t2Calc),
    stage('고3-AI예측-02', 'compute2', _c, '나이브 베이즈 두 단어 · 사후 비 · 진단 · 분류 기준', 75, 'H3-AI-PR-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 의사결정트리와 정보 이득 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('지니 불순도는 1 − (p₁² + p₂² + …)이고, 한 범주만 있으면 0이다.', true, '한 범주의 비율이 1이라 1 − 1² = 0이에요. 섞임이 없는 「순수한」 마디예요.'),
  ('두 범주가 반반 섞인 마디의 지니 불순도는 1이다.', false, '1 − ({1/2}² + {1/2}²) = {1/2}이에요. 두 범주일 때 가장 큰 값이 {1/2}예요.'),
  ('정보 이득은 나누기 전 불순도에서 나눈 뒤 (가중) 불순도를 뺀 값이다.', true, '불순도가 많이 줄수록 좋은 질문이에요.'),
  ('의사결정트리는 정보 이득이 가장 큰 질문으로 먼저 나눈다.', true, '자료를 가장 깔끔하게 가르는 질문부터 써요.'),
  ('나눈 뒤 불순도는 두 마디의 불순도를 그냥 평균한다.', false, '마디마다 자료 수의 비율을 가중치로 곱해 더해요.'),
  ('두 범주가 반반인 마디의 엔트로피(밑이 2)는 1이다.', true, '−({1/2} log₂ {1/2} + {1/2} log₂ {1/2}) = 1이에요.'),
  ('트리를 한없이 깊게 만들면 새 자료도 항상 더 잘 분류한다.', false, '학습 자료에만 지나치게 맞춘 과적합이 생겨 새 자료는 오히려 못 맞힐 수 있어요.'),
  ('의사결정트리는 「예 · 아니오」 질문을 따라 내려가 마지막 마디의 범주로 분류한다.', true, '잎 마디(마지막 마디)의 다수 범주가 예측 결과예요.'),
  ('정보 이득은 음수가 될 수 있다.', false, '가중 불순도는 나누기 전 불순도보다 커지지 않아서 정보 이득은 0 이상이에요.'),
  ('지니 불순도는 범주가 고르게 섞일수록 작아진다.', false, '고르게 섞일수록 불순도는 커져요. 한 범주만 있으면 0이에요.'),
];

ElemProblem _giniOx(Random r) {
  final a = rnd(r, 1, 8), b = rnd(r, 1, 8);
  final g = gini([a, b]);
  final t = r.nextBool();
  final shown = t ? g : pick(r, [Fr(2 * a * b, a + b), Fr(a * b, (a + b) * (a + b)), fi(1) - g].where((x) => x != g).toList());
  return H3AiAudit.rec(
      h1Ox('합격 $a명, 불합격 $b명이 있는 마디의 지니 불순도는 ${fida(shown.text)}.', t,
          '1 − ((${Fr(a, a + b).text})² + (${Fr(b, a + b).text})²)을 계산하면 ${fyo(g.text)}'),
      'ox:gini', [a, b, shown.n, shown.d]);
}

ElemProblem _giniPick(Random r) {
  final c = [rnd(r, 1, 6), rnd(r, 1, 6), rnd(r, 0, 6)];
  final g = gini(c);
  return H3AiAudit.rec(
      aiFrPick(r, '세 범주의 자료가 각각 ${c[0]}개, ${c[1]}개, ${c[2]}개인 마디의 지니 불순도는?', g, [fi(1) - g, Fr(1, 2), Fr(2, 3)],
          '전체 ${sumI(c)}개라 1 − (${[for (final x in c) '(${Fr(x, sumI(c)).text})²'].join(' + ')}) = ${fyo(g.text)}'),
      'gini3', c);
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _giniOx(r),
      2 => _giniPick(r),
      3 => _fact(r, _t3Facts),
      _ => _giniOx(r),
    };

/// 2범주 분할 하나: (왼쪽 [a, b], 오른쪽 [c, d]).
(List<int>, List<int>) _split(Random r, int a, int b) {
  final la = rnd(r, 0, a), lb = rnd(r, 0, b);
  if (la + lb == 0 || la + lb == a + b) return _split(r, a, b);
  return ([la, lb], [a - la, b - lb]);
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
      final g = gini([a, b]);
      return H3AiAudit.rec(aiFrQ(r, '「산책 감」 $a개, 「집에 있음」 $b개의 자료가 있는 마디의 지니 불순도는?', g, [Fr(a * b, (a + b) * (a + b)), Fr(1, 2)],
          '1 − (${Fr(a, a + b).text})² − (${Fr(b, a + b).text})² = ${fyo(g.text)}'), 'gini2', [a, b]);
    case 1:
      final c = [rnd(r, 1, 5), rnd(r, 1, 5), rnd(r, 1, 5)];
      final g = gini(c);
      return H3AiAudit.rec(aiFrQ(r, '세 범주의 자료가 각각 ${c[0]}개, ${c[1]}개, ${c[2]}개인 마디의 지니 불순도는?', g, [Fr(2, 3), fi(1) - g], '1 − (${[
        for (final x in c) '(${Fr(x, sumI(c)).text})²'
      ].join(' + ')}) = ${fyo(g.text)}'), 'gini3', c);
    case 2:
      final a = rnd(r, 3, 8), b = rnd(r, 3, 8);
      final (L, R) = _split(r, a, b);
      final w = giniSplit([L, R]);
      return H3AiAudit.rec(
          aiFrQ(r, '합격 $a명, 불합격 $b명을 질문으로 나누었더니 한쪽은 합격 ${L[0]}명 · 불합격 ${L[1]}명, 다른 쪽은 합격 ${R[0]}명 · 불합격 ${R[1]}명이었다. 나눈 뒤의 가중 지니 불순도는?', w,
              [(gini(L) + gini(R)) * Fr(1, 2), gini([a, b])],
              '두 마디의 지니 불순도는 ${gini(L).text}, ${gini(R).text}이라 자료 수 비율 ${Fr(sumI(L), a + b).text}, ${aiEul(Fr(sumI(R), a + b).text)} 곱해 더하면 ${fyo(w.text)}'),
          'wgini', [a, b, ...L, ...R]);
    case 3:
      final a = rnd(r, 3, 8), b = rnd(r, 3, 8);
      final (L, R) = _split(r, a, b);
      final ig = gini([a, b]) - giniSplit([L, R]);
      if (ig.isZero) return _t3Calc(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, '「좋아요」 $a개, 「싫어요」 $b개의 자료를 나누었더니 한쪽은 「좋아요」 ${L[0]}개 · 「싫어요」 ${L[1]}개, 다른 쪽은 「좋아요」 ${R[0]}개 · 「싫어요」 ${R[1]}개였다. 지니 불순도로 잰 정보 이득은?', ig,
              [gini([a, b]), giniSplit([L, R])], '나누기 전 ${gini([a, b]).text}, 나눈 뒤 가중 불순도 ${giniSplit([L, R]).text}이라 정보 이득은 ${fyo(ig.text)}'),
          'gain', [a, b, ...L, ...R]);
    default:
      // 트리 따라 분류
      final h0 = rnd(r, 150, 170), w0 = rnd(r, 45, 60);
      final pts = [for (var k = 0; k < 6; k++) [rnd(r, 140, 185), rnd(r, 35, 75)]];
      // 규칙: 키 ≥ h0 이면 (몸무게 ≥ w0 → A, 아니면 B), 키 < h0 → B
      final cnt = pts.where((p) => p[0] >= h0 && p[1] >= w0).length;
      return H3AiAudit.rec(
          numQ('의사결정트리가 ${aiGa('「키 ≥ $h0」')} 아니면 B로, 맞으면 다시 ${aiGa('「몸무게 ≥ $w0」')} 맞으면 A, 아니면 B로 분류한다. (키, 몸무게) 자료 ${pts.map((p) => '(${p[0]}, ${p[1]})').join(', ')} 중 A로 분류되는 자료는 몇 개인가?',
              cnt, '두 질문을 모두 만족하는 자료만 A예요. 세어 보면 $cnt개예요.'),
          'tree', [h0, w0, for (final p in pts) ...p]);
  }
}

/// 엔트로피(밑 2) — 비율이 모두 2의 거듭제곱 분의 1일 때 유리수.
Fr _entropy(List<int> c) {
  final n = sumI(c);
  var s = fi(0);
  for (final x in c) {
    if (x == 0) continue;
    final q = n ~/ x; // n/x는 2의 거듭제곱
    var k = 0;
    while ((1 << k) < q) {
      k++;
    }
    s = s + Fr(x * k, n);
  }
  return s;
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, 4, 8), b = rnd(r, 4, 8);
      final splits = <(List<int>, List<int>)>[];
      final ws = <Fr>{};
      var guard = 0;
      while (splits.length < 5 && guard++ < 500) {
        final s = _split(r, a, b);
        final w = giniSplit([s.$1, s.$2]);
        if (ws.contains(w)) continue;
        ws.add(w);
        splits.add(s);
      }
      if (splits.length < 5) return _t3Deep(r, i);
      var best = 0;
      for (var k = 1; k < 5; k++) {
        final x = giniSplit([splits[k].$1, splits[k].$2]), y = giniSplit([splits[best].$1, splits[best].$2]);
        if (x.n * y.d < y.n * x.d) best = k;
      }
      final desc = [for (var k = 0; k < 5; k++) '질문 ${_names[k]}: (${splits[k].$1.join(', ')}) | (${splits[k].$2.join(', ')})'].join(', ');
      return H3AiAudit.rec(
          h1Fixed('범주 X $a개, Y $b개의 자료를 나누는 다섯 질문의 결과가 (X, Y) 개수로 $desc이다. 정보 이득이 가장 큰 질문은?', _names[best], _names,
              '가중 지니 불순도는 ${fyo([for (var k = 0; k < 5; k++) '${_names[k]} ${giniSplit([splits[k].$1, splits[k].$2]).text}'].join(', '))}. 가장 작은 질문이 정보 이득이 가장 커서 ${fyo('질문 ${_names[best]}')}'),
          'bestsplit', [a, b, for (final s in splits) ...[...s.$1, ...s.$2]]);
    case 1:
      const dists = [
        [1, 1], [2, 2], [2, 1, 1], [1, 1, 2], [1, 2, 1], [1, 1, 1, 1], [4, 2, 1, 1], [1, 1, 2, 4], [2, 2, 2, 2], [4, 4], [2, 4, 1, 1], // 확률이 모두 2의 거듭제곱 분의 1이라 엔트로피가 유리수
      ];
      final c = [...pick(r, dists)];
      final mul = pick<int>(r, const [1, 2, 3]);
      final cc = [for (final x in c) x * mul];
      final h = _entropy(cc);
      if (h.isZero) return _t3Deep(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, '범주별 자료가 각각 ${cc.map((x) => '$x개').join(', ')}인 마디의 엔트로피(밑이 2)는?', h, [gini(cc), fi(1), Fr(1, 2)],
              '엔트로피는 ∑ pᵢ log₂ {1/pᵢ}예요. 비율이 ${[for (final x in cc) Fr(x, sumI(cc)).text].join(', ')}이라 계산하면 ${fyo(h.text)}'),
          'entropy', cc);
    case 2:
      final a = rnd(r, 2, 6), b = rnd(r, 2, 6), c = rnd(r, 2, 6);
      final p1 = [a, 0], p2 = [rnd(r, 1, b), 0], p3 = [0, c];
      p2[1] = b - p2[0];
      final parts = [p1, p2, p3];
      final tot = [p1[0] + p2[0] + p3[0], p1[1] + p2[1] + p3[1]];
      final w = giniSplit(parts);
      return H3AiAudit.rec(
          aiFrQ(r, '범주 X, Y의 자료를 세 갈래로 나누었더니 (X, Y)가 각각 (${p1.join(', ')}), (${p2.join(', ')}), (${p3.join(', ')})였다. 나눈 뒤의 가중 지니 불순도는?', w,
              [gini(tot), gini(p2)], '불순도가 0인 순수한 마디를 빼면 가운데 마디만 남아요. ${Fr(sumI(p2), sumI(tot)).text} × ${gini(p2).text} = ${fyo(w.text)}'),
          'wgini3', [...p1, ...p2, ...p3]);
    default:
      final a = rnd(r, 3, 8), b = rnd(r, 3, 8);
      final (L, R) = _split(r, a, b);
      final ig = gini([a, b]) - giniSplit([L, R]);
      final pct = ig / gini([a, b]);
      if (ig.isZero) return _t3Deep(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, '자료 (X $a개, Y $b개)를 (${L.join(', ')}) | (${R.join(', ')})로 나누었을 때, 정보 이득은 나누기 전 지니 불순도의 몇 배인가?', pct, [ig, fi(1) - pct],
              '정보 이득 ${ig.text} ÷ 나누기 전 ${gini([a, b]).text} = ${fyo(pct.text)}'),
          'gainratio', [a, b, ...L, ...R]);
  }
}

final ElemTree _h3AiPred3 = manuscriptTree(
  id: '고3-AI예측-03',
  title: '의사결정트리와 정보 이득',
  codes: _codes3,
  summary: '지니 불순도 1 − ∑ pᵢ²는 섞인 정도예요. 질문으로 나눈 뒤 자료 수 비율로 가중 평균한 불순도가 가장 많이 줄어드는(정보 이득이 가장 큰) 질문부터 써요.',
  stages: [
    stage('고3-AI예측-03', 'check', _check, '개념 이해', 25, 'H3-AI-PR-03-K', _t3Check),
    stage('고3-AI예측-03', 'compute', _c, '지니 불순도 · 가중 불순도 · 정보 이득 · 트리 따라가기', 50, 'H3-AI-PR-03-C', _t3Calc),
    stage('고3-AI예측-03', 'compute2', _c, '가장 좋은 질문 · 엔트로피 · 세 갈래 · 이득 비율', 70, 'H3-AI-PR-03-D', _t3Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3AiPredApplied = appliedTree(
  id: '고3-AI예측-응용',
  title: '분류와 예측 응용',
  codes: _codesAll,
  summary: '추세선 · 베이즈 정리 · 불순도를 거꾸로 쓰거나 두 단계로 이어 써요. 「추세선은 평균점을 지난다」, 「조건이 붙으면 범위를 좁힌다」, 「가중 평균」 세 가지가 가장 자주 쓰여요.',
  remember: '추세선은 (x̄, ȳ)를 지남 · 기울기 {∑(x − x̄)(y − ȳ)/∑(x − x̄)²} · P(A | B) = {P(A ∩ B)/P(B)} · 베이즈 정리 · 지니 불순도 1 − ∑ pᵢ²',
  core: '예측은 오차제곱합이 가장 작은 직선으로, 분류는 사후확률이 큰 쪽 또는 불순도를 가장 줄이는 질문으로 해요',
  typePrefix: 'H3-AI-PRX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 20,
  blank: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 2, 6), b = rnd(r, 1, 9), x = rnd(r, 2, 9);
      return H3AiAudit.rec(numQ('추세선 ${fro('ŷ = ${a}x + $b')} 예측한 값이 ${a * x + b}일 때, x의 값은?', x,
          '${a}x + $b = ${a * x + b}에서 x = ${fyo(x)}'), 'blankpred', [a, b, a * x + b]);
    }
    final s = rnd(r, 2, 9), n = rnd(r, 2, 9);
    final v = Fr(s, s + n);
    return H3AiAudit.rec(numQ('「무료」가 든 메일 중 스팸이 $s개, 정상이 □개이고 「무료」가 든 메일이 스팸일 확률이 ${v.text}일 때, □ 안에 알맞은 수는?', n,
        '$s ÷ ($s + □) = ${v.text}이라 $s + □ = ${s + n}, □ = ${fyo(n)}'), 'blankcond', [s, v.n, v.d]);
  },
  reverse: (r, i) {
    if (i.isEven) {
      final mx = rnd(r, 2, 6), a = rnd(r, 1, 5), b = rnd(r, 1, 9);
      final my = a * mx + b;
      return H3AiAudit.rec(numQ('최소제곱 추세선이 ŷ = ${a}x + $b이고 x̄ = ${fida(mx)}. ȳ의 값은?', my, '추세선은 평균점을 지나서 ȳ = $a × $mx + $b = ${fyo(my)}'), 'revmean', [a, b, mx]);
    }
    final a = rnd(r, 1, 5), n = rnd(r, 2, 6) * 2;
    // 두 범주 반반이면 1/2, 한 범주면 0: 불순도가 0이 되려면 한쪽 개수 0
    return H3AiAudit.rec(numQ('합격 ${a + n}명, 불합격 $a명이 있는 마디를 나누어 한쪽 마디에 합격만 $n명을 모았다. 다른 쪽 마디에 남은 합격자는 몇 명인가?', a,
        '${a + n} − $n = ${fyo(a)}'), 'revcount', [a + n, a, n]);
  },
  mix: (r, i) {
    final a = rnd(r, 1, 6), b = rnd(r, 1, 6);
    final g = gini([a, b]);
    final v = g + Fr(a, a + b);
    return H3AiAudit.rec(aiFrQ(r, 'X $a개, Y $b개의 자료가 있는 마디에서 X의 비율과 지니 불순도의 합은?', v, [g, Fr(a, a + b)], 'X의 비율 ${Fr(a, a + b).text}, 지니 불순도 ${g.text}이라 합은 ${fyo(v.text)}'),
        'mixgini', [a, b]);
  },
  twoStep: (r, i) {
    final p = pick(r, _probs), a = pick(r, _probs), b = pick(r, _probs);
    final pw = p * a + (fi(1) - p) * b;
    final v = p * a / pw;
    return H3AiAudit.rec(aiFrQ(r, 'P(스팸) = ${_pd(p)}이고, 스팸 · 정상 메일에 「선물」이 들어 있을 확률이 각각 ${_pd(a)}, ${fida(_pd(b))}. 먼저 P(「선물」)을 구하고, 이를 이용해 P(스팸 | 「선물」)을 구한 값은?', v,
        [pw, a], 'P(「선물」) = ${fyo(_pd(pw))}. P(스팸 | 「선물」) = ${_pd(p * a)} ÷ ${_pd(pw)} = ${fyo(v.text)}'), 'bayes', [p.n, p.d, a.n, a.d, b.n, b.d]);
  },
  speed: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 1, 9);
      return H3AiAudit.rec(aiFrQ(r, 'X $a개, Y $a개의 자료가 있는 마디의 지니 불순도는?', Fr(1, 2), [fi(1), Fr(1, 4)], '반반이라 1 − {1/4} − {1/4} = {1/2}이에요.'), 'gini2', [a, a]);
    }
    final a = rnd(r, 1, 5), b = rnd(r, 1, 9), x = rnd(r, 1, 9);
    return H3AiAudit.rec(numQ('추세선 ŷ = ${a}x + $b에서 x = $x일 때 예측값은?', a * x + b, '$a × $x + $b = ${fyo(a * x + b)}'), 'pred', [a, 1, b, x]);
  },
);

/// 고3 「인공지능 수학」 3단원 「분류와 예측」.
final ElemUnit unitH3AiPred = ElemUnit(
  id: 'h3-ai-pred',
  grade: 12,
  term: 2,
  title: '분류와 예측',
  achievementCodes: _codesAll,
  trees: [_h3AiPred1, _h3AiPred2, _h3AiPred3],
  applied: _h3AiPredApplied,
);
