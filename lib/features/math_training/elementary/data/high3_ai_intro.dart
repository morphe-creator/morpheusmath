/// 고3 「인공지능 수학」 1단원 「인공지능과 수학」 (2022 개정 진로선택, 고3 과정 grade 12).
///
/// 흐름: 소통형 개념(원고 docs/elementary_concepts/h3-ai-intro.md, 호롱이가 묻고 학생이 고르는 대화형)
/// → 개념 이해(O/X · 잘 모르겠다 · 5지선다) → 연산 2단계 → 2순환 응용 → 심화 사다리(advanced/h3_ai_intro_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고3-AI기초-01 데이터를 수로 나타내기 (특징 벡터 · 원-핫 인코딩 · 거리 · 최소-최대 정규화 · 가장 가까운 이웃)
/// - 고3-AI기초-02 가중합으로 판단하기 (퍼셉트론 z = w₁x₁ + w₂x₂ + b, 출력 1 · 0, 결정 경계, 가중치 고치기)
///
/// 단계 key 규칙은 고3 다른 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산), 응용은 [appliedTree] 규칙.
/// 소단원을 늘릴 때는 트리를 [unitH3AiIntro.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 성취기준 연결: 기계학습·XOR·빅데이터 보충은 개념 원고에서 다룬다.
const List<String> _codes1 = ['12인수01-01', '12인수01-03'];
const List<String> _codes2 = ['12인수01-01', '12인수01-02'];
const List<String> _codesAll = ['12인수01-01', '12인수01-02', '12인수01-03'];

typedef _Fact = (String, bool, String);

/// 사실 O/X: 먼저 O · X를 반반으로 정하고 그쪽 문장에서 고른다(O 비율이 문장 수에 끌려가지 않게).
ElemProblem _fact(Random r, List<_Fact> facts) {
  final want = r.nextBool();
  final pool = [for (final f in facts) if (f.$2 == want) f];
  final (s, t, why) = pick(r, pool.isEmpty ? facts : pool);
  return H3AiAudit.rec(h1Ox(s, t, why), 'fact', [t]);
}

const _names = ['A', 'B', 'C', 'D', 'E'];

// ───────────────────────── 01 데이터를 수로 나타내기 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('데이터가 많아도 일부 조건의 자료만 지나치게 많으면, 빠진 조건에서 오류가 늘 수 있다.', true, '학습에 거의 나오지 않은 조건은 전체 평균과 별도로 확인해야 해요.'),
  ('인공지능은 사진 · 글 · 소리 같은 자료를 수로 바꾸어 계산한다.', true, '컴퓨터는 수만 계산할 수 있어서 자료를 수(벡터 · 행렬)로 바꾼 뒤 다뤄요.'),
  ('키가 170 cm, 몸무게가 60 kg인 학생을 특징 벡터 (170, 60)으로 나타낼 수 있다.', true, '특징(키 · 몸무게)을 정해진 순서로 늘어놓으면 특징 벡터가 돼요.'),
  ('범주가 「빨강, 초록, 파랑」일 때 원-핫 인코딩에서 「초록」은 (0, 1, 0)이다.', true, '해당 범주 자리만 1, 나머지는 0으로 적어요.'),
  ('원-핫 인코딩에서 「빨강」을 1, 「초록」을 2, 「파랑」을 3으로 적으면 크기 순서가 생기지 않는다.', false, '1, 2, 3으로 적으면 파랑이 빨강보다 「크다」는 엉뚱한 순서가 생겨요. 그래서 원-핫 벡터를 써요.'),
  ('서로 다른 두 원-핫 벡터 사이의 거리의 제곱은 항상 2이다.', true, '1이 있는 자리가 두 곳 다르니 1² + 1² = 2예요.'),
  ('두 점 (x₁, y₁), (x₂, y₂) 사이의 맨해튼 거리는 |x₁ − x₂| + |y₁ − y₂|이다.', true, '바둑판 길을 따라 가로 · 세로로 간 거리의 합이에요.'),
  ('맨해튼 거리는 언제나 유클리드 거리보다 작다.', false, '두 점이 가로나 세로로만 떨어져 있으면 두 거리는 같아요. 대각선이면 맨해튼 거리가 더 커요.'),
  ('최댓값과 최솟값이 다른 원래 자료를 그 두 값으로 최소-최대 정규화하면 변환값은 0 이상 1 이하이다.', true, '(x − 최솟값) ÷ (최댓값 − 최솟값)이라 가장 작은 값은 0, 가장 큰 값은 1이 돼요.'),
  ('단위가 크게 다른 두 특징을 그대로 거리 계산에 쓰면 값이 큰 특징이 거리를 좌우할 수 있다.', true, '예를 들어 연봉(만 원)과 나이(세)를 그대로 쓰면 연봉 차이가 거리를 거의 다 차지해요. 그래서 정규화해요.'),
  ('k-최근접 이웃 분류는 새 자료와 가장 가까운 k개 자료의 범주를 보고 다수결로 정한다.', true, '가까운 이웃일수록 비슷하다고 보고, k개 중 많은 쪽 범주로 분류해요.'),
  ('k-최근접 이웃 분류에서 k를 바꾸어도 분류 결과는 항상 같다.', false, 'k = 1일 때와 k = 3일 때 이웃의 다수결이 달라질 수 있어요.'),
  ('특징 벡터의 성분 순서를 자료마다 다르게 정해도 거리 계산 결과는 같다.', false, '성분 순서가 다르면 서로 다른 특징끼리 빼게 되어 거리가 엉망이 돼요. 모든 자료에 같은 순서를 써요.'),
  ('원-핫 인코딩에서 범주가 4개이면 벡터의 성분은 3개이다.', false, '범주 수만큼 성분이 있어요. 범주가 4개면 성분도 4개예요.'),
  ('최소-최대 정규화를 해도 가장 큰 값은 그대로 남는다.', false, '최댓값은 1, 최솟값은 0이 돼요.'),
  ('두 점 사이의 거리의 제곱이 작을수록 두 자료는 덜 비슷하다.', false, '거리가 가까울수록(작을수록) 더 비슷한 자료로 봐요.'),
  ('k-최근접 이웃 분류에서 k = 1이면 가장 먼 자료의 범주를 따른다.', false, 'k = 1이면 가장 가까운 자료 하나의 범주를 따라요.'),
];

/// 2차원 점 사이 거리의 제곱.
int _d2(List<int> p, List<int> q) => (p[0] - q[0]) * (p[0] - q[0]) + (p[1] - q[1]) * (p[1] - q[1]);
int _man(List<int> p, List<int> q) => (p[0] - q[0]).abs() + (p[1] - q[1]).abs();

ElemProblem _oneHotOx(Random r) {
  const cats = [
    ['봄', '여름', '가을', '겨울'],
    ['사과', '배', '귤', '감', '포도'],
    ['빨강', '초록', '파랑'],
    ['월', '화', '수', '목', '금'],
  ];
  final c = pick(r, cats);
  final k = r.nextInt(c.length);
  final t = r.nextBool();
  final shownK = t ? k : (k + 1 + r.nextInt(c.length - 1)) % c.length;
  final v = [for (var i = 0; i < c.length; i++) i == shownK ? 1 : 0];
  return H3AiAudit.rec(
      h1Ox('범주를 「${c.join(', ')}」 순서로 정해 원-핫 인코딩하면 ${aiEn('「${c[k]}」')} ${vecT(v)}이다.', t,
          '${aiEn('「${c[k]}」')} ${k + 1}번째 범주라 ${k + 1}번째 성분만 1이에요. ${fyo(vecT([for (var i = 0; i < c.length; i++) i == k ? 1 : 0]))}'),
      'ox:onehot', [c.length, k + 1, shownK + 1]);
}

ElemProblem _manPick(Random r) {
  final p = [rnd(r, -5, 5), rnd(r, -5, 5)], q = [rnd(r, -5, 5), rnd(r, -5, 5)];
  if (p[0] == q[0] || p[1] == q[1]) return _manPick(r);
  final m = _man(p, q);
  return H3AiAudit.rec(
      aiIntPick(r, '두 자료의 특징 벡터가 ${vecT(p)}, ${vecT(q)}일 때, 두 자료 사이의 맨해튼 거리는?', m, [_d2(p, q), (p[0] - q[0]).abs(), (p[1] - q[1]).abs()],
          '가로 차 ${(p[0] - q[0]).abs()}, 세로 차 ${fyo((p[1] - q[1]).abs())}. 맨해튼 거리는 두 차의 합 ${fyo(m)}'),
      'man', [...p, ...q]);
}

ElemProblem _normPick(Random r) {
  final lo = rnd(r, 0, 40), span = pick(r, const [10, 20, 40, 50, 60, 80]), hi = lo + span;
  final x = rnd(r, lo + 1, hi - 1);
  final v = Fr(x - lo, span);
  return H3AiAudit.rec(
      aiFrPick(r, '어떤 특징의 최솟값이 $lo, 최댓값이 $hi일 때, 값 ${feul(x)} 최소-최대 정규화한 값은?', v, [Fr(x, hi), Fr(hi - x, span), Fr(x - lo, hi)],
          '(x − 최솟값) ÷ (최댓값 − 최솟값) = ($x − $lo) ÷ ($hi − $lo) = {${x - lo}/$span} = ${fyo(v.text)}', decimal: true),
      'norm', [lo, hi, x]);
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _oneHotOx(r),
      2 => _manPick(r),
      3 => _normPick(r),
      _ => _fact(r, _t1Facts),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      const cats = [
        ['국어', '영어', '수학', '과학', '사회', '음악'],
        ['강아지', '고양이', '토끼', '햄스터', '앵무새'],
        ['맑음', '흐림', '비', '눈'],
      ];
      final c = pick(r, cats);
      final k = r.nextInt(c.length);
      return H3AiAudit.rec(
          numQ('범주를 「${c.join(', ')}」 순서로 정해 원-핫 인코딩할 때, 「${c[k]}」의 원-핫 벡터에서 1이 있는 성분은 몇 번째인가?', k + 1,
              '${aiEn('「${c[k]}」')} ${k + 1}번째 범주라 ${k + 1}번째 성분만 1이고 나머지는 0이에요.'),
          'onehotpos', [c.length, k + 1]);
    case 1:
      final p = [rnd(r, -6, 6), rnd(r, -6, 6)], q = [rnd(r, -6, 6), rnd(r, -6, 6)];
      if (_d2(p, q) == 0) return _t1Calc(r, i);
      final d = _d2(p, q);
      return H3AiAudit.rec(
          numQ('두 자료의 특징 벡터가 ${vecT(p)}, ${vecT(q)}일 때, 두 자료 사이의 거리의 제곱은?', d,
              '(${numText(p[0])} − ${par(q[0])})² + (${numText(p[1])} − ${par(q[1])})² = ${(p[0] - q[0]) * (p[0] - q[0])} + ${(p[1] - q[1]) * (p[1] - q[1])} = ${fyo(d)}'),
          'd2', [...p, ...q]);
    case 2:
      final p = [rnd(r, 0, 9), rnd(r, 0, 9), rnd(r, 0, 9)], q = [rnd(r, 0, 9), rnd(r, 0, 9), rnd(r, 0, 9)];
      final m = (p[0] - q[0]).abs() + (p[1] - q[1]).abs() + (p[2] - q[2]).abs();
      if (m == 0) return _t1Calc(r, i);
      return H3AiAudit.rec(
          numQ('두 자료의 특징 벡터가 ${vecT(p)}, ${vecT(q)}일 때, 두 자료 사이의 맨해튼 거리는?', m,
              '성분마다 차의 절댓값을 더해요. ${(p[0] - q[0]).abs()} + ${(p[1] - q[1]).abs()} + ${(p[2] - q[2]).abs()} = ${fyo(m)}'),
          'man3', [...p, ...q]);
    case 3:
      final lo = rnd(r, 0, 50), span = pick(r, const [4, 5, 8, 10, 20, 25, 40, 50]), hi = lo + span;
      final x = rnd(r, lo + 1, hi - 1);
      final v = Fr(x - lo, span);
      return H3AiAudit.rec(
          aiFrQ(r, '자료의 최솟값이 $lo, 최댓값이 $hi일 때, 값 ${feul(x)} 최소-최대 정규화한 값은?', v, [Fr(x, hi), Fr(hi - x, span)],
              '($x − $lo) ÷ ($hi − $lo) = {${x - lo}/$span} = ${fyo(frD(v, decimal: true))}', decimal: true),
          'norm', [lo, hi, x]);
    default:
      // 가장 가까운 이웃 1개
      final q = [rnd(r, -2, 2), rnd(r, -2, 2)];
      final pts = <List<int>>[];
      final ds = <int>{};
      var guard = 0;
      while (pts.length < 5 && guard++ < 400) {
        final p = [rnd(r, -5, 5), rnd(r, -5, 5)];
        final d = _d2(p, q);
        if (d == 0 || ds.contains(d)) continue;
        ds.add(d);
        pts.add(p);
      }
      if (pts.length < 5) return _t1Calc(r, i);
      var best = 0;
      for (var k = 1; k < 5; k++) {
        if (_d2(pts[k], q) < _d2(pts[best], q)) best = k;
      }
      final list = [for (var k = 0; k < 5; k++) '${_names[k]}${vecT(pts[k])}'].join(', ');
      return H3AiAudit.rec(
          h1Fixed('다섯 자료 $list 중 새 자료 ${fwa(vecT(q))} 거리가 가장 가까운 자료는?', _names[best], _names, '거리의 제곱을 견주면 ${[
            for (var k = 0; k < 5; k++) '${_names[k]} ${_d2(pts[k], q)}'
          ].join(', ')}이라 가장 가까운 자료는 ${fyo(_names[best])}'),
          'nn1', [...q, for (final p in pts) ...p]);
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // k = 3 이웃 다수결: 빨강 개수
      final q = [0, 0];
      final pts = <List<int>>[];
      final ds = <int>{};
      var guard = 0;
      while (pts.length < 6 && guard++ < 400) {
        final p = [rnd(r, -4, 4), rnd(r, -4, 4)];
        final d = _d2(p, q);
        if (d == 0 || ds.contains(d)) continue;
        ds.add(d);
        pts.add(p);
      }
      if (pts.length < 6) return _t1Deep(r, i);
      final red = [for (var k = 0; k < 6; k++) r.nextBool()];
      final order = [0, 1, 2, 3, 4, 5]..sort((a, b) => _d2(pts[a], q).compareTo(_d2(pts[b], q)));
      final near = order.take(3).toList();
      final cnt = near.where((k) => red[k]).length;
      final list = [for (var k = 0; k < 6; k++) '${vecT(pts[k])} ${red[k] ? '빨강' : '파랑'}'].join(', ');
      return H3AiAudit.rec(
          numQ('여섯 자료 ${aiGa(list)} 있다. 새 자료 (0, 0)과 가장 가까운 자료 3개 중 빨강 자료는 몇 개인가?', cnt,
              '거리의 제곱이 작은 순서로 ${[for (final k in near) '${vecT(pts[k])}(거리의 제곱 ${_d2(pts[k], q)})'].join(', ')}의 세 점이 가장 가까운 3개예요. 그중 빨강은 $cnt개라서 k = 3일 때 ${fro(cnt >= 2 ? '빨강' : '파랑')} 분류해요.'),
          'knn3', [for (var k = 0; k < 6; k++) ...[...pts[k], red[k] ? 1 : 0]]);
    case 1:
      // 정규화 뒤 거리의 제곱
      final a0 = rnd(r, 0, 20), as = pick(r, const [10, 20, 50]), b0 = rnd(r, 100, 200), bs = pick(r, const [100, 200, 500]);
      final p = [a0 + as * rnd(r, 0, 4) ~/ 4, b0 + bs * rnd(r, 0, 4) ~/ 4], q = [a0 + as * rnd(r, 0, 4) ~/ 4, b0 + bs * rnd(r, 0, 4) ~/ 4];
      final u = Fr(p[0] - q[0], as), v = Fr(p[1] - q[1], bs);
      final d = u * u + v * v;
      if (d.isZero) return _t1Deep(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, '특징 1의 최솟값은 $a0, 최댓값은 ${a0 + as}이고, 특징 2의 최솟값은 $b0, 최댓값은 ${b0 + bs}이다. 두 특징을 각각 최소-최대 정규화했을 때, 두 자료 ${vecT(p)}, ${vecT(q)} 사이의 거리의 제곱은?',
              d, [fi((p[0] - q[0]) * (p[0] - q[0]) + (p[1] - q[1]) * (p[1] - q[1])), u * u, v * v],
              '정규화하면 차는 특징 1에서 ${par0x(u)}, 특징 2에서 ${fyo(par0x(v))}. 거리의 제곱은 (${u.text})² + (${v.text})² = ${fyo(d.text)}', decimal: false),
          'normd2', [a0, a0 + as, b0, b0 + bs, ...p, ...q]);
    case 2:
      // 원-핫 + 수치 특징을 합친 벡터 거리
      final same = r.nextBool();
      final x1 = rnd(r, 0, 6), x2 = rnd(r, 0, 6);
      final d = (same ? 0 : 2) + (x1 - x2) * (x1 - x2);
      final c1 = pick(r, const ['개', '고양이', '새']);
      final others = ['개', '고양이', '새']..remove(c1);
      final c2 = same ? c1 : pick(r, others);
      if (d == 0) return _t1Deep(r, i);
      return H3AiAudit.rec(
          numQ('동물 종류 「개, 고양이, 새」를 원-핫 벡터로, 나이를 수로 나타내어 (원-핫 세 성분, 나이) 꼴의 특징 벡터를 만들었다. 「$c1, $x1살」과 「$c2, $x2살」 사이의 거리의 제곱은?', d,
              '${same ? '종류가 같아 원-핫 부분의 차는 0' : '종류가 달라 원-핫 부분은 두 자리가 1씩 달라 1² + 1² = 2'}, 나이 부분은 (${x1 - x2 < 0 ? '−${x2 - x1}' : '${x1 - x2}'})² = ${fyo((x1 - x2) * (x1 - x2))}. 더하면 ${fyo(d)}'),
          'ohd2', [same ? 1 : 0, x1, x2]);
    default:
      // 정규화 거꾸로
      final lo = rnd(r, 10, 60), span = pick(r, const [20, 40, 50, 80, 100]);
      final k = pick(r, const [Fr.c(1, 4), Fr.c(1, 2), Fr.c(3, 4), Fr.c(1, 5), Fr.c(2, 5), Fr.c(3, 5), Fr.c(4, 5)]);
      if ((fi(span) * k).d != 1) return _t1Deep(r, i);
      final x = lo + (fi(span) * k).n;
      return H3AiAudit.rec(
          numQ('어떤 특징의 최솟값이 $lo, 최댓값이 ${lo + span}이다. 최소-최대 정규화한 값이 ${frD(k, decimal: true)}인 자료의 원래 값은?', x,
              'x = 최솟값 + (정규화 값) × (최댓값 − 최솟값) = $lo + ${frD(k, decimal: true)} × $span = ${fyo(x)}'),
          'normrev', [lo, lo + span, k.n, k.d]);
  }
}

/// 음수 분수는 괄호 없이 −{1/2}로(차의 글).
String par0x(Fr v) => v.text;

final ElemTree _h3AiIntro1 = manuscriptTree(
  id: '고3-AI기초-01',
  title: '데이터를 수로 나타내기',
  codes: _codes1,
  summary: '자료를 특징 벡터 · 원-핫 벡터로 바꾸고, 거리(유클리드 · 맨해튼)로 가까움을 재요. 단위가 다르면 최소-최대 정규화를 먼저 하고, 가장 가까운 이웃의 범주로 분류해요.',
  stages: [
    stage('고3-AI기초-01', 'check', _check, '개념 이해', 25, 'H3-AI-IN-01-K', _t1Check),
    stage('고3-AI기초-01', 'compute', _c, '원-핫 · 거리 · 정규화 · 가장 가까운 이웃', 40, 'H3-AI-IN-01-C', _t1Calc),
    stage('고3-AI기초-01', 'compute2', _c, 'k = 3 다수결 · 정규화 거리 · 섞인 특징', 60, 'H3-AI-IN-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 가중합으로 판단하기 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('첫 층의 OR와 AND가 모두 1일 때, 두 입력의 XOR는 1이다.', false, 'AND가 1이면 두 입력이 모두 1이에요. XOR는 입력이 서로 다를 때만 1이에요.'),
  ('퍼셉트론은 입력에 가중치를 곱해 더한 값 z = w₁x₁ + w₂x₂ + b가 0 이상이면 1, 0보다 작으면 0을 출력한다.', true, '가중합 z가 기준(0)을 넘는지로 「예 · 아니오」를 정해요.'),
  ('가중치의 절댓값이 클수록 그 입력이 판단에 미치는 영향이 크다.', true, '같은 크기의 입력 변화도 가중치가 크면 z를 크게 움직여요.'),
  ('편향 b는 입력이 모두 0일 때 z의 값이다.', true, 'x₁ = x₂ = 0이면 z = b예요. 그래서 b는 「판단 기준을 얼마나 쉽게 넘는지」를 정해요.'),
  ('결정 경계 w₁x₁ + w₂x₂ + b = 0은 좌표평면에서 원이다.', false, 'x₁, x₂에 대한 일차식이라 직선이에요.'),
  ('가중치가 음수인 입력은 값이 커질수록 출력이 1이 되기 어렵게 만든다.', true, '음수 가중치를 곱하면 입력이 클수록 z가 작아져요.'),
  ('퍼셉트론 하나로 AND 게이트를 만들 수 있다.', true, '예를 들어 w₁ = w₂ = 1, b = −{3/2}이면 두 입력이 모두 1일 때만 z ≥ 0이에요.'),
  ('퍼셉트론 하나로 XOR 게이트를 만들 수 있다.', false, 'XOR의 1인 점 (0, 1) · (1, 0)과 0인 점 (0, 0) · (1, 1)은 직선 하나로 나눌 수 없어요. 그래서 층을 쌓아요.'),
  ('퍼셉트론 학습 규칙에서 예측이 정답과 같으면 가중치는 바뀌지 않는다.', true, 'w ← w + η(t − y)x에서 t − y = 0이라 그대로예요.'),
  ('퍼셉트론 학습 규칙에서 학습률 η를 크게 하면 한 번에 가중치가 더 많이 바뀐다.', true, '고치는 양 η(t − y)x가 η에 비례해요.'),
  ('모든 가중치를 2배로 하고 편향도 2배로 하면 퍼셉트론의 출력이 바뀔 수 있다.', false, 'z가 2배가 될 뿐 부호는 그대로라 출력(1 · 0)은 같아요.'),
  ('퍼셉트론에서 z가 0보다 작으면 1을 출력한다.', false, 'z가 0 이상이면 1, 0보다 작으면 0을 출력해요.'),
  ('가중치가 0인 입력은 출력에 가장 큰 영향을 준다.', false, '가중치가 0이면 그 입력은 z에 아무 영향도 주지 않아요.'),
  ('퍼셉트론 학습 규칙에서 예측이 맞아도 가중치는 매번 바뀐다.', false, '정답과 예측이 같으면 t − y = 0이라 바뀌지 않아요.'),
  ('편향 b를 크게 하면 출력이 1이 되기 더 어려워진다.', false, 'b가 커지면 z가 커져서 1이 되기 더 쉬워요.'),
];

ElemProblem _zOx(Random r) {
  final w1 = nz(r, -4, 4), w2 = nz(r, -4, 4), b = rnd(r, -6, 6), x1 = rnd(r, 0, 4), x2 = rnd(r, 0, 4);
  final z = w1 * x1 + w2 * x2 + b;
  final t = r.nextBool();
  final shown = t ? z : z + pick<int>(r, const [-2, -1, 1, 2]);
  return H3AiAudit.rec(
      h1Ox('가중치가 w₁ = ${numText(w1)}, w₂ = ${numText(w2)}, 편향이 b = ${numText(b)}인 퍼셉트론에 입력 (x₁, x₂) = ($x1, $x2)일 때 가중합 z는 ${numText(shown)}이다.', t,
          'z = ${numText(w1)} × $x1 + ${par(w2)} × $x2 + ${par(b)} = ${fyo(numText(z))}'),
      'ox:z', [w1, w2, b, x1, x2, shown]);
}

ElemProblem _outPick(Random r) {
  final w1 = nz(r, -3, 3), w2 = nz(r, -3, 3), b = rnd(r, -4, 4);
  final pts = [for (var k = 0; k < 5; k++) [rnd(r, 0, 3), rnd(r, 0, 3)]];
  final cnt = pts.where((p) => w1 * p[0] + w2 * p[1] + b >= 0).length;
  return H3AiAudit.rec(
      aiIntPick(r, 'z = ${w1 < 0 ? '−' : ''}${coefOf(w1.abs(), 'x₁')}${termS(w2, 'x₂')}${tail(b)}의 값이 0 이상이면 1을 출력하는 퍼셉트론에 입력 ${pts.map((p) => vecT(p)).join(', ')}의 다섯 개를 차례로 넣을 때, 1을 출력하는 입력의 개수는?', cnt,
          const [0, 5],
          'z를 차례로 구하면 ${[for (final p in pts) numText(w1 * p[0] + w2 * p[1] + b)].join(', ')}이라 0 이상인 것은 $cnt개예요.'),
      'outcnt', [w1, w2, b, for (final p in pts) ...p]);
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _zOx(r),
      2 => _outPick(r),
      3 => _fact(r, _t2Facts),
      _ => _zOx(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final w1 = rnd(r, 1, 5), w2 = rnd(r, 1, 5), b = rnd(r, 0, 9), x1 = rnd(r, 1, 6), x2 = rnd(r, 1, 6);
      final z = w1 * x1 + w2 * x2 - b;
      if (z < 0) return _t2Calc(r, i);
      return H3AiAudit.rec(
          numQ('가중치가 w₁ = $w1, w₂ = $w2, 편향이 b = ${numText(-b)}인 퍼셉트론에 입력 (x₁, x₂) = ($x1, $x2)일 때, 가중합 z = w₁x₁ + w₂x₂ + b의 값은?', z,
              'z = $w1 × $x1 + $w2 × $x2 ${b == 0 ? '+ 0' : '− $b'} = ${fyo(z)}'),
          'z', [w1, w2, -b, x1, x2]);
    case 1:
      final w = rnd(r, 1, 4), b = rnd(r, -8, -1);
      final pts = [
        for (final a in [0, 1])
          for (final c in [0, 1]) [a, c]
      ];
      final cnt = pts.where((p) => w * p[0] + w * p[1] + b >= 0).length;
      return H3AiAudit.rec(
          numQ('w₁ = w₂ = $w, b = ${numText(b)}인 퍼셉트론에 네 입력 (0, 0), (0, 1), (1, 0), (1, 1)을 넣을 때, 1을 출력하는 입력은 몇 개인가? (단, z ≥ 0이면 1을 출력한다.)', cnt,
              'z는 차례로 ${[for (final p in pts) numText(w * p[0] + w * p[1] + b)].join(', ')}이라 0 이상인 것은 $cnt개예요.'),
          'gatecnt', [w, b]);
    case 2:
      final w1 = nz(r, -4, 4), w2 = nz(r, -4, 4), b = nz(r, -8, 8);
      final v = Fr(-b, w2);
      return H3AiAudit.rec(
          aiFrQ(r, '결정 경계 ${numText(w1)}x₁${termS(w2, 'x₂')}${tail(b)} = 0이 x₂축과 만나는 점의 x₂좌표는?', v, [Fr(b, w2), Fr(-b, w1), Fr(-w2, b)],
              'x₁ = 0을 넣으면 ${coefOf(w2, 'x₂')}${tail(b)} = 0이라 x₂ = ${fyo(v.text)}'),
          'bnd', [w1, w2, b]);
    case 3:
      final w = rnd(r, -3, 5), eta = pick(r, const [1, 2]), x = rnd(r, 1, 4), t = rnd(r, 0, 1);
      final y = 1 - t;
      final nw = w + eta * (t - y) * x;
      if (nw < 0) return _t2Calc(r, i);
      return H3AiAudit.rec(
          numQ('퍼셉트론 학습 규칙 w ← w + η(t − y)x에서 가중치 w = ${numText(w)}, 학습률 η = $eta, 입력 x = $x, 정답 t = $t, 예측 y = $y일 때, 고친 가중치 w의 값은?', nw,
              't − y = ${numText(t - y)}이라 w ← ${numText(w)} + $eta × (${numText(t - y)}) × $x = ${fyo(nw)}'),
          'upd', [w, eta, x, t, y]);
    default:
      final w1 = rnd(r, 2, 5), w2 = rnd(r, 1, 4), b = -rnd(r, 10, 30), x2 = rnd(r, 0, 3);
      // w1·x1 + w2·x2 + b ≥ 0 인 가장 작은 자연수 x1
      final need = -b - w2 * x2;
      final x1 = need <= 0 ? 1 : (need + w1 - 1) ~/ w1;
      if (x1 < 1) return _t2Calc(r, i);
      return H3AiAudit.rec(
          numQ('z = ${coefOf(w1, 'x₁')} + ${coefOf(w2, 'x₂')} − ${-b}의 값이 0 이상이면 1을 출력하는 퍼셉트론이 있다. x₂ = $x2일 때, 1을 출력하게 하는 가장 작은 자연수 x₁의 값은?', x1,
              '${w1}x₁ + ${w2 * x2} − ${-b} ≥ 0에서 x₁ ≥ ${Fr(need, w1).text}이라 가장 작은 자연수는 ${fyo(x1)}'),
          'minx', [w1, w2, b, x2]);
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final w = rnd(r, 2, 6);
      final and = r.nextBool();
      return H3AiAudit.rec(
          numQ('w₁ = w₂ = $w인 퍼셉트론이 ${and ? 'AND' : 'OR'} 게이트처럼 작동하도록 하는 정수 b의 개수는? (단, 입력은 0 또는 1이고 z = w₁x₁ + w₂x₂ + b ≥ 0이면 1을 출력한다.)', w,
              and
                  ? '(1, 1)에서 ${2 * w} + b ≥ 0, (1, 0)에서 $w + b < 0이라 −${2 * w} ≤ b < −${fyo(w)}. 정수는 $w개예요.'
                  : '(1, 0)에서 $w + b ≥ 0, (0, 0)에서 b < 0이라 −$w ≤ b < 0이에요. 정수는 $w개예요.'),
          'gateb', [w, and ? 1 : 0]);
    case 1:
      // 두 번 고치기
      var w1 = rnd(r, -2, 2), w2 = rnd(r, -2, 2), b = rnd(r, -2, 2);
      final s1 = [rnd(r, 0, 2), rnd(r, 0, 2)], s2 = [rnd(r, 0, 2), rnd(r, 0, 2)];
      final t1 = rnd(r, 0, 1), t2 = rnd(r, 0, 1);
      final log = <String>[];
      final data = <Object>[w1, w2, b, ...s1, t1, ...s2, t2];
      for (final (s, t) in [(s1, t1), (s2, t2)]) {
        final z = w1 * s[0] + w2 * s[1] + b;
        final y = z >= 0 ? 1 : 0;
        final e = t - y;
        w1 += e * s[0];
        w2 += e * s[1];
        b += e;
        log.add('입력 ${vecT(s)}: z = ${numText(z)}이라 y = $y, t − y = ${numText(e)} → (w₁, w₂, b) = (${numText(w1)}, ${numText(w2)}, ${numText(b)})');
      }
      final ans = w1 + w2 + b;
      return H3AiAudit.rec(
          aiIntPick(r, '처음 가중치와 편향이 (w₁, w₂, b) = (${numText(data[0] as int)}, ${numText(data[1] as int)}, ${numText(data[2] as int)})인 퍼셉트론을 학습률 1로 학습시킨다. 입력 ${vecT(s1)}(정답 $t1), 입력 ${vecT(s2)}(정답 $t2)의 순서로 넣어 w ← w + (t − y)x, b ← b + (t − y)로 고친 뒤 w₁ + w₂ + b의 값은? (단, z ≥ 0이면 y = 1이다.)',
              ans, const [], '${log.join('. ')}. 그래서 w₁ + w₂ + b = ${fyo(numText(ans))}'),
          'upd2', data);
    case 2:
      // 가중합 점수 1등
      final w = [rnd(r, 1, 4), rnd(r, 1, 4), rnd(r, 1, 4)];
      final rows = <List<int>>[];
      final scores = <int>{};
      var guard = 0;
      while (rows.length < 5 && guard++ < 400) {
        final x = [rnd(r, 1, 9), rnd(r, 1, 9), rnd(r, 1, 9)];
        final s = dot(w, x);
        if (scores.contains(s)) continue;
        scores.add(s);
        rows.add(x);
      }
      if (rows.length < 5) return _t2Deep(r, i);
      var best = 0;
      for (var k = 1; k < 5; k++) {
        if (dot(w, rows[k]) > dot(w, rows[best])) best = k;
      }
      return H3AiAudit.rec(
          h1Fixed('추천 인공지능이 영화마다 (재미, 감동, 화제성) 점수 벡터 x에 가중치 ${aiEul(vecT(w))} 곱해 더한 값으로 순위를 매긴다. 영화 ${[
            for (var k = 0; k < 5; k++) '${_names[k]}${vecT(rows[k])}'
          ].join(', ')} 중 가중합이 가장 큰 영화는?', _names[best], _names, '가중합은 ${[for (var k = 0; k < 5; k++) '${_names[k]} ${dot(w, rows[k])}'].join(', ')}이라 가장 큰 영화는 ${fyo(_names[best])}'),
          'wbest', [...w, for (final x in rows) ...x]);
    default:
      final w1 = nz(r, -3, 3), w2 = nz(r, -3, 3), b = rnd(r, -5, 5);
      final pts = [for (var k = 0; k < 6; k++) [rnd(r, -3, 3), rnd(r, -3, 3)]];
      final cnt = pts.where((p) => w1 * p[0] + w2 * p[1] + b >= 0).length;
      return H3AiAudit.rec(
          numQ('결정 경계가 ${numText(w1)}x₁${termS(w2, 'x₂')}${tail(b)} = 0인 퍼셉트론은 ${numText(w1)}x₁${termS(w2, 'x₂')}${tail(b)} ≥ 0인 쪽을 1로 분류한다. 여섯 점 ${pts.map((p) => vecT(p)).join(', ')} 중 1로 분류되는 점은 몇 개인가?',
              cnt, '점을 넣은 값은 ${[for (final p in pts) numText(w1 * p[0] + w2 * p[1] + b)].join(', ')}이라 0 이상인 점은 $cnt개예요.'),
          'outcnt', [w1, w2, b, for (final p in pts) ...p]);
  }
}

final ElemTree _h3AiIntro2 = manuscriptTree(
  id: '고3-AI기초-02',
  title: '가중합으로 판단하기',
  codes: _codes2,
  summary: '퍼셉트론은 z = w₁x₁ + w₂x₂ + b가 0 이상이면 1, 아니면 0을 내요. 결정 경계는 직선이고, 틀린 자료가 오면 w ← w + η(t − y)x로 가중치를 고쳐요.',
  stages: [
    stage('고3-AI기초-02', 'check', _check, '개념 이해', 25, 'H3-AI-IN-02-K', _t2Check),
    stage('고3-AI기초-02', 'compute', _c, '가중합 · 게이트 · 결정 경계 · 가중치 고치기', 40, 'H3-AI-IN-02-C', _t2Calc),
    stage('고3-AI기초-02', 'compute2', _c, '게이트 조건 · 두 번 고치기 · 가중합 순위', 60, 'H3-AI-IN-02-D', _t2Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3AiIntroApplied = appliedTree(
  id: '고3-AI기초-응용',
  title: '인공지능과 수학 응용',
  codes: _codesAll,
  summary: '거리 · 정규화 · 가중합을 거꾸로 쓰거나 두 단계로 이어 써요. 「같은 순서의 특징 벡터」, 「단위가 다르면 정규화」, 「z의 부호로 판단」 세 가지가 가장 자주 쓰여요.',
  remember: '거리의 제곱 (x₁ − x₂)² + (y₁ − y₂)² · 맨해튼 거리 |x₁ − x₂| + |y₁ − y₂| · 정규화 {x − 최솟값/최댓값 − 최솟값} · z = w₁x₁ + w₂x₂ + b ≥ 0이면 1',
  core: '자료는 같은 순서의 특징 벡터로 바꾸고, 거리로 가까움을, 가중합의 부호로 판단을 정해요',
  typePrefix: 'H3-AI-INX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 0, 6), b = rnd(r, 0, 6), c = rnd(r, 0, 6), x = rnd(r, 7, 12);
      final d = (x - a) * (x - a) + (b - c) * (b - c);
      return H3AiAudit.rec(numQ('두 점 (□, $b), ($a, $c) 사이의 거리의 제곱이 $d일 때, □ 안에 알맞은 수는? (단, □ > $a이다.)', x,
          '(□ − $a)² + ${(b - c) * (b - c)} = $d이라 (□ − $a)² = ${(x - a) * (x - a)}, □ > $a이라 □ = ${fyo(x)}'), 'blankd2', [a, b, c, d]);
    }
    final w1 = rnd(r, 1, 5), x1 = rnd(r, 1, 5), x2 = rnd(r, 1, 5), w2 = rnd(r, 1, 5), b = rnd(r, 0, 9);
    final z = w1 * x1 + w2 * x2 + b;
    return H3AiAudit.rec(numQ('z = □ × $x1 + $w2 × $x2 + $b = $z일 때, □ 안에 알맞은 수는?', w1,
        '□ × $x1 = $z − ${w2 * x2} − $b = ${w1 * x1}이라 □ = ${fyo(w1)}'), 'blankz', [x1, w2, x2, b, z]);
  },
  reverse: (r, i) {
    if (i.isEven) {
      final lo = rnd(r, 0, 30), span = pick(r, const [10, 20, 40, 50]), x = rnd(r, 1, span - 1);
      final v = Fr(x, span);
      return H3AiAudit.rec(
          numQ('최솟값이 $lo인 특징에서 값 ${feul(lo + x)} 최소-최대 정규화했더니 ${fwas(frD(v, decimal: true))}. 이 특징의 최댓값은?', lo + span,
              '{${lo + x} − $lo/M − $lo} = ${frD(v, decimal: true)}에서 M − $lo = $x ÷ ${frD(v, decimal: true)} = $span이라 M = ${fyo(lo + span)}'),
          'revnorm', [lo, lo + x, v.n, v.d]);
    }
    final w = rnd(r, 1, 6), x1 = rnd(r, 1, 4), b = rnd(r, 1, 9);
    final z = w * x1 - b;
    return H3AiAudit.rec(
        numQ('입력 x₁ = $x1에서 가중합 z = wx₁ − $b의 값이 ${numText(z)}일 때, 가중치 w의 값은?', w, 'w × $x1 = ${numText(z)} + $b = ${w * x1}이라 w = ${fyo(w)}'),
        'revw', [x1, b, z]);
  },
  mix: (r, i) {
    final p = [rnd(r, 0, 5), rnd(r, 0, 5)], q = [rnd(r, 0, 5), rnd(r, 0, 5)];
    final d2 = _d2(p, q), m = _man(p, q);
    if (d2 == 0) return _t1Calc(r, 1);
    return H3AiAudit.rec(
        numQ('두 자료 ${vecT(p)}, ${vecT(q)} 사이의 거리의 제곱과 맨해튼 거리의 합은?', d2 + m, '거리의 제곱은 $d2, 맨해튼 거리는 $m이라 합은 ${fyo(d2 + m)}'), 'mixd', [...p, ...q]);
  },
  twoStep: (r, i) {
    final lo1 = 0, hi1 = pick(r, const [10, 20]), lo2 = 0, hi2 = pick(r, const [100, 200]);
    final a = rnd(r, 0, 4) * hi1 ~/ 4, b = rnd(r, 0, 4) * hi2 ~/ 4;
    final w1 = rnd(r, 1, 4) * 4, w2 = rnd(r, 1, 4) * 4, bias = -rnd(r, 1, 8);
    final z = Fr(w1 * a, hi1) + Fr(w2 * b, hi2) + fi(bias);
    return H3AiAudit.rec(
        aiFrQ(r, '특징 1의 최솟값과 최댓값이 $lo1, $hi1이고 특징 2의 최솟값과 최댓값이 $lo2, ${fida(hi2)}. 두 특징을 각각 최소-최대 정규화한 값 u₁, u₂로 z = ${w1}u₁ + ${w2}u₂ − ${-bias}의 값을 계산한다. 자료 ($a, $b)의 z의 값은?', z,
            [fi(w1 * a + w2 * b + bias)],
            'u₁ = {$a/$hi1}, u₂ = {$b/$hi2}라 z = $w1 × ${Fr(a, hi1).text} + $w2 × ${Fr(b, hi2).text} − ${-bias} = ${fyo(z.text)}'),
        'twoz', [hi1, hi2, a, b, w1, w2, bias]);
  },
  speed: (r, i) {
    if (i.isEven) {
      final p = [rnd(r, 0, 5), rnd(r, 0, 5)], q = [rnd(r, 0, 5), rnd(r, 0, 5)];
      final m = _man(p, q);
      if (m == 0) return numQ('두 자료 (1, 2), (4, 6) 사이의 맨해튼 거리는?', 7, '3 + 4 = 7이에요.');
      return H3AiAudit.rec(numQ('두 자료 ${vecT(p)}, ${vecT(q)} 사이의 맨해튼 거리는?', m, '${(p[0] - q[0]).abs()} + ${(p[1] - q[1]).abs()} = ${fyo(m)}'), 'man', [...p, ...q]);
    }
    final w1 = rnd(r, 1, 3), w2 = rnd(r, 1, 3), b = rnd(r, 0, 5), x1 = rnd(r, 1, 3), x2 = rnd(r, 1, 3);
    final z = w1 * x1 + w2 * x2 + b;
    return H3AiAudit.rec(numQ('w₁ = $w1, w₂ = $w2, b = $b, (x₁, x₂) = ($x1, $x2)일 때 z = w₁x₁ + w₂x₂ + b의 값은?', z, '$w1 × $x1 + $w2 × $x2 + $b = ${fyo(z)}'), 'z',
        [w1, w2, b, x1, x2]);
  },
);

/// 고3 「인공지능 수학」 1단원 「인공지능과 수학」.
final ElemUnit unitH3AiIntro = ElemUnit(
  id: 'h3-ai-intro',
  grade: 12,
  term: 2,
  title: '인공지능과 수학',
  achievementCodes: _codesAll,
  trees: [_h3AiIntro1, _h3AiIntro2],
  applied: _h3AiIntroApplied,
);
