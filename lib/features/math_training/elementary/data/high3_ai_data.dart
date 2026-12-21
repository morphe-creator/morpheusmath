/// 고3 「인공지능 수학」 2단원 「자료의 표현」.
///
/// 흐름: 소통형 개념(원고 docs/elementary_concepts/h3-ai-data.md, 「픽셀 행렬 숫자 그림 맞추기」 AI 체험 포함)
/// → 개념 이해(O/X · 잘 모르겠다 · 5지선다) → 연산 2단계 → 2순환 응용 → 심화 사다리(advanced/h3_ai_data_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고3-AI자료-01 텍스트 빈도 벡터 (단어 모음 · 빈도 벡터 · 차원 · 상대빈도(TF) · 문서 빈도)
/// - 고3-AI자료-02 이미지 픽셀 행렬 (m × n 행렬 · (i, j) 성분 · 반전 255 − a · 밝기 · 이진화 · 필터 · 풀링)
/// - 고3-AI자료-03 내적과 코사인 유사도 (내적 · 크기 · cos θ = {a · b/|a||b|} · 수직 조건 · 가장 비슷한 문서)
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['12인수02-01', '12인수02-02'];
const List<String> _codes2 = ['12인수03-01', '12인수03-02', '12인수03-03'];
const List<String> _codes3 = ['12인수02-03'];
const List<String> _codesAll = [..._codes1, ..._codes2, ..._codes3];

typedef _Fact = (String, bool, String);

/// 사실 O/X: 먼저 O · X를 반반으로 정하고 그쪽 문장에서 고른다(O 비율이 문장 수에 끌려가지 않게).
ElemProblem _fact(Random r, List<_Fact> facts) {
  final want = r.nextBool();
  final pool = [for (final f in facts) if (f.$2 == want) f];
  final (s, t, why) = pick(r, pool.isEmpty ? facts : pool);
  return H3AiAudit.rec(h1Ox(s, t, why), 'fact', [t]);
}

const _names = ['A', 'B', 'C', 'D', 'E'];

// ───────────────────────── 01 텍스트 빈도 벡터 ─────────────────────────

const List<List<String>> _vocabs = [
  ['고양이', '강아지', '좋아', '예뻐'],
  ['수학', '과학', '재미', '어려워'],
  ['축구', '농구', '공', '골'],
  ['비', '바람', '맑음', '구름'],
  ['사과', '포도', '달다', '시다'],
];

/// 단어 모음 [v]에서 빈도 [cnt]대로 단어를 늘어놓은 문장(순서는 섞음).
String _sentence(Random r, List<String> v, List<int> cnt) {
  final words = <String>[
    for (var k = 0; k < v.length; k++)
      for (var j = 0; j < cnt[k]; j++) v[k]
  ]..shuffle(r);
  return '「${words.join(' ')}」';
}

List<int> _counts(Random r, int n, {int lo = 0, int hi = 3}) {
  while (true) {
    final c = [for (var k = 0; k < n; k++) rnd(r, lo, hi)];
    if (sumI(c) >= 2) return c;
  }
}

const List<_Fact> _t1Facts = [
  ('A는 3번 등장하고 3편에, B는 2번 등장하고 1편에 나왔다면 이 글에서 등장 횟수를 문서 빈도로 나눈 간이 점수는 A가 더 크다.', false, 'A는 3 ÷ 3 = 1, B는 2 ÷ 1 = 2예요. 이 글의 등장 횟수만 비교하면 결론이 뒤집혀요.'),
  ('한 글에서 두 번씩 등장해도, 나온 문서 수가 적은 단어는 등장 횟수를 문서 빈도로 나눈 간이 점수가 더 크다.', true, '등장 횟수가 같다면 나온 문서 수로 나눈 값은 문서 수가 작은 쪽이 커요. 널리 퍼지지 않은 단어에 더 큰 가중치를 줘요.'),
  ('단어 모음의 단어 수가 5이면 문서의 빈도 벡터는 5개의 성분을 가진다.', true, '단어마다 성분이 하나씩이라 단어 모음의 크기가 벡터의 차원이에요.'),
  ('빈도 벡터는 단어의 순서를 기억한다.', false, '빈도(몇 번 나왔는지)만 세기 때문에 「개가 고양이를 쫓다」와 「고양이가 개를 쫓다」를 구별하지 못해요.'),
  ('빈도 벡터의 모든 성분의 합은 문서에 나온 (단어 모음에 있는) 단어의 총 개수이다.', true, '목록에 있는 단어의 출현 횟수를 반복까지 포함해 더한 값이에요. 목록 밖의 단어는 포함하지 않아요.'),
  ('문서에 나오지 않은 단어의 성분은 0이다.', true, '한 번도 나오지 않았으니 빈도가 0이에요.'),
  ('빈 글이 아닌 문서의 상대빈도(TF)는 단어의 빈도를 문서의 전체 단어 수로 나눈 값이다.', true, '문서 길이가 달라도 견줄 수 있게 비율로 바꿔요.'),
  ('긴 문서와 짧은 문서의 빈도를 그대로 견주는 것이 상대빈도를 견주는 것보다 공정하다.', false, '길이가 다른 문서는 단순 횟수만 비교하기 어려워요. 길이로 나눈 상대빈도가 더 공정해요.'),
  ('같은 단어 분리 기준과 순서가 같은 단어 목록을 쓰고 단어 경계를 유지하면, 두 문서의 빈도 벡터의 합은 두 문서를 이어 붙인 문서의 빈도 벡터가 된다.', true, '같은 단어끼리 횟수를 더하는 것과 같아요.'),
  ('문서 빈도(df)는 한 문서 안에서 단어가 나온 횟수이다.', false, '문서 빈도는 그 단어가 나온 「문서의 개수」예요. 한 문서 안의 횟수는 단어 빈도예요.'),
  ('모든 문서에 나오는 단어는 문서를 구별하는 데 도움이 적다.', true, '「은 · 는」처럼 어디에나 나오는 단어는 문서마다 차이가 없어 구별력이 낮아요.'),
  ('단어가 한 개 이상 있고, 나온 단어가 모두 단어 목록에 있으면 상대빈도 벡터의 모든 성분의 합은 1이다.', true, '빈도를 모두 더한 값(전체 단어 수)으로 나누었으니 합은 1이에요.'),
  ('단어 모음에 없는 단어도 빈도 벡터에 새 성분으로 저절로 더해진다.', false, '단어 모음을 먼저 정하고 그 단어만 세요. 없는 단어는 세지 않아요.'),
  ('두 문서의 빈도 벡터가 같으면 두 문서의 문장도 똑같다.', false, '빈도 벡터는 순서를 기억하지 않아서 순서가 다른 문장도 같은 벡터가 돼요.'),
  ('상대빈도는 1보다 클 수도 있다.', false, '부분 ÷ 전체라 0 이상 1 이하예요.'),
  ('모든 문서에 나오는 단어일수록 문서를 구별하는 데 더 중요하다.', false, '어디에나 나오는 단어는 구별에 도움이 적어요.'),
];

ElemProblem _vecOx(Random r) {
  final v = pick(r, _vocabs);
  final c = _counts(r, v.length);
  final t = r.nextBool();
  final shown = [...c];
  if (!t) {
    final a = r.nextInt(v.length);
    var b = r.nextInt(v.length);
    if (b == a) b = (a + 1) % v.length;
    if (shown[a] == shown[b]) {
      shown[a] += 1;
    } else {
      final x = shown[a];
      shown[a] = shown[b];
      shown[b] = x;
    }
  }
  return H3AiAudit.rec(
      h1Ox('단어 모음 (${v.join(', ')})에 대하여 문장 ${_sentence(r, v, c)}의 빈도 벡터는 ${vecT(shown)}이다.', t,
          '단어 모음 순서대로 세면 ${[for (var k = 0; k < v.length; k++) '${v[k]} ${c[k]}'].join(', ')}이라 빈도 벡터는 ${fyo(vecT(c))}'),
      'ox:bow', [...c, ...shown]);
}

ElemProblem _dimPick(Random r) {
  final v = pick(r, _vocabs);
  final extra = pick(r, const ['오늘', '정말', '우리', '많이', '아주']);
  final all = [...v, extra];
  final c1 = _counts(r, all.length, hi: 2), c2 = _counts(r, all.length, hi: 2);
  final used = [for (var k = 0; k < all.length; k++) if (c1[k] + c2[k] > 0) all[k]];
  final n = used.length;
  return H3AiAudit.rec(
      aiIntPick(r, '두 문장 ${_sentence(r, all, c1)}, ${_sentence(r, all, c2)}에 나온 단어만으로 단어 모음을 만들 때, 빈도 벡터의 차원(성분의 개수)은?', n,
          [sumI(c1) + sumI(c2), sumI(c1), sumI(c2)],
          '두 문장에 나온 서로 다른 단어는 ${used.join(', ')}의 $n개라 차원은 ${fyo(n)}'),
      'dim', [...c1, ...c2]);
}

ElemProblem _tfPick(Random r) {
  final v = pick(r, _vocabs);
  final c = _counts(r, v.length, lo: 0, hi: 4);
  final k = r.nextInt(v.length);
  if (c[k] == 0) c[k] = 1;
  final n = sumI(c);
  final tf = Fr(c[k], n);
  if (tf == fi(1)) return _tfPick(r);
  return H3AiAudit.rec(
      aiFrPick(r, '문장 ${_sentence(r, v, c)}에서 단어 「${v[k]}」의 상대빈도는?', tf, [Fr(1, n), Fr(c[k], v.length), Fr(n - c[k], n)],
          '${aiEn('「${v[k]}」')} ${c[k]}번, 전체 단어는 $n개라 상대빈도는 {${c[k]}/$n} = ${fyo(tf.text)}'),
      'tf', [...c, k]);
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _vecOx(r),
      2 => _dimPick(r),
      3 => _tfPick(r),
      _ => _fact(r, _t1Facts),
    };

ElemProblem _t1Calc(Random r, int i) {
  final v = pick(r, _vocabs);
  switch (i % 5) {
    case 0:
      final c = _counts(r, v.length, hi: 4);
      final k = r.nextInt(v.length);
      return H3AiAudit.rec(
          numQ('단어 모음 (${v.join(', ')})에 대하여 문장 ${_sentence(r, v, c)}의 빈도 벡터의 ${k + 1}번째 성분은?', c[k],
              '${k + 1}번째 단어는 ${aiBatchim('「${v[k]}」') ? '「${v[k]}」이고' : '「${v[k]}」고'}, 문장에 ${c[k]}번 나와요.'),
          'bowk', [...c, k + 1]);
    case 1:
      final a = _counts(r, v.length), b = _counts(r, v.length);
      final k = r.nextInt(v.length);
      return H3AiAudit.rec(
          numQ('단어 모음 (${v.join(', ')})에 대하여 문서 A ${aiWa(_sentence(r, v, a))} 문서 B ${aiEul(_sentence(r, v, b))} 이어 붙인 문서의 빈도 벡터에서 「${v[k]}」의 성분은?', a[k] + b[k],
              '빈도 벡터를 더하면 돼요. A에서 ${a[k]}번, B에서 ${b[k]}번이라 ${fyo(a[k] + b[k])}'),
          'bowsum', [...a, ...b, k + 1]);
    case 2:
      final c = _counts(r, v.length, hi: 4);
      final k = r.nextInt(v.length);
      if (c[k] == 0) c[k] = 2;
      final n = sumI(c);
      final tf = Fr(c[k], n);
      if (tf.isInt) return _t1Calc(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, '문장 ${_sentence(r, v, c)}에서 단어 「${v[k]}」의 상대빈도는?', tf, [Fr(1, n), Fr(c[k], v.length)], '${c[k]} ÷ $n = ${fyo(tf.text)}'),
          'tf', [...c, k]);
    case 3:
      final c = _counts(r, v.length, hi: 3);
      final z = c.where((x) => x == 0).length;
      return H3AiAudit.rec(
          numQ('단어 모음 (${v.join(', ')})에 대하여 문장 ${_sentence(r, v, c)}의 빈도 벡터에서 0인 성분은 몇 개인가?', z,
              '빈도 벡터는 ${fyo(vecT(c))}. 0인 성분은 $z개예요.'),
          'bowzero', c);
    default:
      final docs = [for (var d = 0; d < 4; d++) _counts(r, v.length, hi: 2)];
      final k = r.nextInt(v.length);
      final df = docs.where((d) => d[k] > 0).length;
      return H3AiAudit.rec(
          numQ('단어 모음 (${v.join(', ')})에 대하여 네 문서 ${aiGa([for (var d = 0; d < 4; d++) _sentence(r, v, docs[d])].join(', '))} 있다. 단어 「${v[k]}」의 문서 빈도는?', df,
              '${aiGa('「${v[k]}」')} 한 번이라도 나온 문서의 개수를 세면 $df개예요. 한 문서 안에서 여러 번 나와도 한 번만 세요.'),
          'df', [for (final d in docs) ...d, k]);
  }
}

ElemProblem _t1Deep(Random r, int i) {
  final v = pick(r, _vocabs);
  switch (i % 4) {
    case 0:
      final a = _counts(r, v.length), b = _counts(r, v.length);
      final d = dot(a, b);
      return H3AiAudit.rec(
          numQ('단어 모음 (${v.join(', ')})에 대하여 두 문장 ${_sentence(r, v, a)}, ${_sentence(r, v, b)}의 빈도 벡터의 내적은?', d,
              '빈도 벡터는 ${vecT(a)}, ${fyo(vecT(b))}. 같은 자리끼리 곱해 더하면 ${[for (var k = 0; k < v.length; k++) '${a[k]} × ${b[k]}'].join(' + ')} = ${fyo(d)}'),
          'bowdot', [...a, ...b]);
    case 1:
      final a = _counts(r, v.length), b = _counts(r, v.length);
      final d = [for (var k = 0; k < v.length; k++) (a[k] - b[k]) * (a[k] - b[k])];
      final s = sumI(d);
      if (s == 0) return _t1Deep(r, i);
      return H3AiAudit.rec(
          numQ('단어 모음 (${v.join(', ')})에 대하여 두 문장 ${_sentence(r, v, a)}, ${_sentence(r, v, b)}의 빈도 벡터 사이의 거리의 제곱은?', s,
              '빈도 벡터 ${vecT(a)}, ${vecT(b)}의 성분 차를 제곱해 더하면 ${d.join(' + ')} = ${fyo(s)}'),
          'bowd2', [...a, ...b]);
    case 2:
      final a = _counts(r, v.length), b = _counts(r, v.length);
      final k = r.nextInt(v.length);
      if (a[k] + b[k] == 0) a[k] = 1;
      final tf = Fr(a[k] + b[k], sumI(a) + sumI(b));
      if (tf.isInt) return _t1Deep(r, i);
      return H3AiAudit.rec(
          aiFrQ(r, '두 문장 ${_sentence(r, v, a)}, ${aiEul(_sentence(r, v, b))} 이어 붙인 문서에서 단어 「${v[k]}」의 상대빈도는?', tf,
              [Fr(a[k], sumI(a)) + Fr(b[k], sumI(b)), Fr(a[k] + b[k], v.length)],
              '이어 붙이면 ${aiEn('「${v[k]}」')} ${a[k] + b[k]}번, 전체는 ${sumI(a) + sumI(b)}개라 {${a[k] + b[k]}/${sumI(a) + sumI(b)}} = ${fyo(tf.text)}. 두 상대빈도를 그냥 더하면 안 돼요.'),
          'tfmerge', [...a, ...b, k]);
    default:
      // 상대빈도가 가장 큰 문서
      final k = r.nextInt(v.length);
      final docs = <List<int>>[];
      final tfs = <Fr>{};
      var guard = 0;
      while (docs.length < 5 && guard++ < 500) {
        final c = _counts(r, v.length, hi: 4);
        if (c[k] == 0) continue;
        final t = Fr(c[k], sumI(c));
        if (tfs.contains(t)) continue;
        tfs.add(t);
        docs.add(c);
      }
      if (docs.length < 5) return _t1Deep(r, i);
      var best = 0;
      for (var d = 1; d < 5; d++) {
        final x = Fr(docs[d][k], sumI(docs[d])), y = Fr(docs[best][k], sumI(docs[best]));
        if (x.n * y.d > y.n * x.d) best = d;
      }
      return H3AiAudit.rec(
          h1Fixed('다섯 문서의 빈도 벡터가 단어 모음 (${v.join(', ')}) 순서로 ${[for (var d = 0; d < 5; d++) '${_names[d]}${vecT(docs[d])}'].join(', ')}이다. 단어 「${v[k]}」의 상대빈도가 가장 큰 문서는?',
              _names[best], _names, '상대빈도는 ${[for (var d = 0; d < 5; d++) '${_names[d]} ${Fr(docs[d][k], sumI(docs[d])).text}'].join(', ')}이라 가장 큰 문서는 ${fyo(_names[best])}'),
          'tfbest', [k, for (final d in docs) ...d]);
  }
}

final ElemTree _h3AiData1 = manuscriptTree(
  id: '고3-AI자료-01',
  title: '텍스트 빈도 벡터',
  codes: _codes1,
  summary: '같은 기준으로 글을 단어로 나누고, 단어 목록과 순서를 고정해 목록의 각 단어가 나온 횟수를 세면 빈도 벡터가 돼요. 길이가 다른 비어 있지 않은 글은 상대빈도(빈도 ÷ 글 전체 단어 수)로 견줘요. 문서 빈도는 그 단어가 한 번 이상 나온 문서의 수예요.',
  stages: [
    stage('고3-AI자료-01', 'check', _check, '개념 이해', 25, 'H3-AI-DT-01-K', _t1Check),
    stage('고3-AI자료-01', 'compute', _c, '빈도 벡터 · 이어 붙이기 · 상대빈도 · 문서 빈도', 40, 'H3-AI-DT-01-C', _t1Calc),
    stage('고3-AI자료-01', 'compute2', _c, '내적 · 거리 · 합친 문서의 상대빈도 · 견주기', 60, 'H3-AI-DT-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 이미지 픽셀 행렬 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('한 행렬의 칠한 칸 수가 6개이고 다른 행렬도 6개이면 두 행렬의 해밍 거리는 0이다.', false, '같은 위치에 놓여야 해요. 칸의 총수만 같아도 서로 다른 위치가 있을 수 있어요.'),
  ('2 × 3 크기의 RGB 사진을 각각 전치하면 파랑 행렬도 3 × 2가 된다.', true, '세 채널은 따로 있고 각 채널에서 행과 열을 바꿔요.'),
  ('흑백 이미지의 픽셀 값을 0부터 255까지로 나타낼 때 0은 검은색, 255는 흰색이다.', true, '값이 클수록 밝아요.'),
  ('세로 m칸, 가로 n칸인 흑백 이미지는 m × n 행렬로 나타낼 수 있다.', true, '행이 세로 위치, 열이 가로 위치예요.'),
  ('행렬의 (2, 3) 성분은 3행 2열의 성분이다.', false, '(i, j) 성분은 i행 j열이라 (2, 3) 성분은 2행 3열의 성분이에요.'),
  ('픽셀 값이 a인 흑백 이미지를 반전하면 그 픽셀 값은 255 − a가 된다.', true, '검은색(0)은 흰색(255)으로, 흰색은 검은색으로 바뀌어요.'),
  ('가로 4칸, 세로 3칸인 컬러 이미지(빨강 · 초록 · 파랑)는 수 12개로 나타낸다.', false, '픽셀마다 세 수가 필요해 4 × 3 × 3 = 36개예요.'),
  ('이미지의 모든 픽셀 값에 같은 수를 더하면 이미지가 밝아지거나 어두워진다.', true, '양수를 더하면 밝아지고 음수를 더하면 어두워져요(0 · 255를 넘으면 끝값으로 맞춰요).'),
  ('기준값 이상이면 1, 아니면 0으로 바꾸는 이진화를 하면 픽셀 값은 두 가지만 남는다.', true, '0과 1 두 값만 남아 흑백 그림이 돼요.'),
  ('3 × 3 필터를 이미지에 적용하면 필터와 겹친 9개 값을 같은 자리끼리 곱해 더한다.', true, '합성곱이라고 해요. 윤곽선 찾기 · 흐리게 하기에 써요.'),
  ('2 × 2 최대 풀링을 하면 4 × 4 이미지가 2 × 2 이미지가 된다.', true, '2 × 2 칸마다 가장 큰 값 하나만 남겨요.'),
  ('이미지를 행렬로 나타내면 이미지 두 장을 섞는 것은 행렬의 실수배와 덧셈으로 계산할 수 있다.', true, '예를 들어 {1/2}A + {1/2}B는 두 이미지의 평균이에요.'),
  ('흑백 이미지에서 픽셀 값 255는 검은색이다.', false, '0이 검은색, 255가 흰색이에요.'),
  ('세로 3칸, 가로 5칸인 흑백 이미지는 5 × 3 행렬로 나타낸다.', false, '행(세로)을 먼저 써서 3 × 5 행렬이에요.'),
  ('이미지를 반전한 뒤 다시 반전하면 처음과 달라진다.', false, '255 − (255 − a) = a라 처음으로 돌아와요.'),
  ('2 × 2 최대 풀링은 네 값의 평균을 남긴다.', false, '최대 풀링은 가장 큰 값을 남겨요. 평균은 평균 풀링이에요.'),
  ('이진화를 하면 픽셀 값이 세 가지 이상 남을 수 있다.', false, '기준으로 0과 1 두 가지만 남아요.'),
  ('3 × 3 필터를 적용할 때는 겹친 9개 값을 곱하지 않고 더하기만 한다.', false, '같은 자리끼리 곱한 뒤 더해요.'),
];

List<List<int>> _mat(Random r, int m, int n, {int lo = 0, int hi = 255, int step = 5}) => [
      for (var i = 0; i < m; i++) [for (var j = 0; j < n; j++) rnd(r, lo ~/ step, hi ~/ step) * step]
    ];

ElemProblem _invOx(Random r) {
  final a = rnd(r, 0, 51) * 5;
  final t = r.nextBool();
  final shown = t ? 255 - a : pick(r, [a, 256 - a, 254 - a, 255 + a].where((x) => x != 255 - a).toList());
  return H3AiAudit.rec(h1Ox('흑백 이미지(0 ~ 255)에서 값이 $a인 픽셀을 반전하면 그 픽셀 값은 ${fga(shown)} 된다.', t,
      '반전한 값은 255 − $a = ${fyo(255 - a)}'), 'ox:inv', [a, shown]);
}

ElemProblem _sizePick(Random r) {
  final m = rnd(r, 2, 12), n = rnd(r, 2, 12);
  final color = r.nextBool();
  final ans = m * n * (color ? 3 : 1);
  return H3AiAudit.rec(
      aiIntPick(r, '세로 $m칸, 가로 $n칸인 ${color ? '컬러(빨강 · 초록 · 파랑) ' : '흑백 '}이미지를 수로 나타낼 때 필요한 수의 개수는?', ans, [m * n, m * n * 3, m + n, (m + n) * 2].where((x) => x != ans),
          color ? '픽셀이 $m × $n = ${m * n}개이고 픽셀마다 세 수가 필요해 ${m * n} × 3 = ${fyo(ans)}' : '픽셀마다 수 하나라 $m × $n = ${fyo(ans)}'),
      'size', [m, n, color ? 1 : 0]);
}

ElemProblem _entryPick(Random r) {
  final m = _mat(r, 3, 4, step: 15);
  final i = rnd(r, 1, 3), j = rnd(r, 1, 4);
  final ans = m[i - 1][j - 1];
  final wrongs = <int>{if (j <= 3 && i <= 4 && j - 1 < 3 && i - 1 < 4) m[j - 1 < 3 ? j - 1 : 0][i - 1 < 4 ? i - 1 : 0], for (final row in m) ...row}..remove(ans);
  if (wrongs.length < 4) return _entryPick(r);
  return H3AiAudit.rec(
      aiChoice(r, '그림은 흑백 이미지를 나타낸 행렬이다. 이 행렬의 ($i, $j) 성분은?', avInt(ans), [for (final w in wrongs) avInt(w)], '($i, $j) 성분은 $i행 $j열의 값 ${fyo(ans)}',
          figure: pixelFig(m)),
      'entry', [i, j, for (final row in m) ...row]);
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _invOx(r),
      2 => _sizePick(r),
      3 => _entryPick(r),
      _ => _fact(r, _t2Facts),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final m = _mat(r, 4, 4, step: 5);
      final ii = rnd(r, 1, 4), jj = rnd(r, 1, 4);
      return H3AiAudit.rec(numQ('그림은 흑백 이미지를 나타낸 행렬이다. 이 행렬의 ($ii, $jj) 성분은?', m[ii - 1][jj - 1], '$ii행 $jj열의 값이에요.', figure: pixelFig(m)), 'entry4',
          [ii, jj, for (final row in m) ...row]);
    case 1:
      final m = _mat(r, 3, 3, step: 5);
      final ii = rnd(r, 1, 3), jj = rnd(r, 1, 3);
      final ans = 255 - m[ii - 1][jj - 1];
      return H3AiAudit.rec(
          numQ('그림은 흑백 이미지(0 ~ 255)를 나타낸 행렬이다. 이 이미지를 반전했을 때 ($ii, $jj) 성분은?', ans, '255 − ${m[ii - 1][jj - 1]} = ${fyo(ans)}', figure: pixelFig(m)),
          'inv', [ii, jj, for (final row in m) ...row]);
    case 2:
      final m = rnd(r, 2, 9), n = rnd(r, 2, 9);
      return H3AiAudit.rec(numQ('세로 $m칸, 가로 $n칸인 컬러 이미지를 빨강 · 초록 · 파랑 세 값으로 나타낼 때 필요한 수의 개수는?', m * n * 3, '$m × $n × 3 = ${fyo(m * n * 3)}'), 'size',
          [m, n, 1]);
    case 3:
      final m = _mat(r, 2, 4, lo: 150, hi: 255, step: 5);
      final k = pick(r, const [20, 30, 40, 50]);
      final ii = rnd(r, 1, 2);
      final row = [for (final v in m[ii - 1]) min(255, v + k)];
      final s = sumI(row);
      return H3AiAudit.rec(
          numQ('그림은 흑백 이미지를 나타낸 행렬이다. 모든 픽셀 값에 ${feul(k)} 더해 밝게 만들 때 255를 넘는 값은 255로 한다. 밝게 만든 이미지의 $ii행 성분의 합은?', s,
              '$ii행은 ${m[ii - 1].join(', ')} → ${row.join(', ')}이라 합은 ${fyo(s)}', figure: pixelFig(m)),
          'bright', [k, ii, for (final rr in m) ...rr]);
    default:
      final m = _mat(r, 3, 4, step: 10);
      final t = pick(r, const [100, 120, 128, 150, 200]);
      final c = [for (final row in m) ...row].where((v) => v >= t).length;
      return H3AiAudit.rec(
          numQ('그림은 흑백 이미지를 나타낸 행렬이다. 값이 $t 이상이면 1, $t 미만이면 0으로 이진화할 때, 1이 되는 픽셀은 몇 개인가?', c, '$t 이상인 값을 세면 $c개예요.', figure: pixelFig(m)),
          'binar', [t, for (final row in m) ...row]);
  }
}

const List<(String, List<int>)> _kernels = [
  ('윤곽선', [0, -1, 0, -1, 4, -1, 0, -1, 0]),
  ('세로 윤곽선', [-1, 0, 1, -1, 0, 1, -1, 0, 1]),
  ('가로 윤곽선', [-1, -1, -1, 0, 0, 0, 1, 1, 1]),
  ('더하기', [1, 1, 1, 1, 1, 1, 1, 1, 1]),
  ('선명하게', [0, -1, 0, -1, 5, -1, 0, -1, 0]),
];

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (name, k) = pick(r, _kernels);
      final m = _mat(r, 3, 3, lo: 0, hi: 9, step: 1);
      final flat = [for (final row in m) ...row];
      final v = dot(flat, k);
      final kf = ElemTableFigure(const ['', '1열', '2열', '3열'], [
        for (var a = 0; a < 3; a++) ['${a + 1}행', for (var b = 0; b < 3; b++) numText(k[a * 3 + b])]
      ], caption: '$name 필터');
      final prompt = '이미지의 한 부분 ${[for (final row in m) '(${row.join(', ')})'].join(', ')}(위 행부터)에 그림의 3 × 3 필터를 적용한 값(같은 자리끼리 곱해 더한 값)은?';
      final why = '같은 자리끼리 곱해 더하면 ${[for (var t = 0; t < 9; t++) if (k[t] != 0) '${par(k[t])} × ${flat[t]}'].join(' + ')} = ${fyo(numText(v))}';
      return H3AiAudit.rec(v >= 0 ? numQ(prompt, v, why, figure: kf) : aiIntPick(r, prompt, v, const [], why, figure: kf), 'conv', [...flat, ...k]);
    case 1:
      final m = _mat(r, 4, 4, lo: 0, hi: 20, step: 1);
      final bi = rnd(r, 0, 1), bj = rnd(r, 0, 1);
      final block = [m[2 * bi][2 * bj], m[2 * bi][2 * bj + 1], m[2 * bi + 1][2 * bj], m[2 * bi + 1][2 * bj + 1]];
      final avg = Fr(sumI(block), 4);
      final pos = ['왼쪽 위', '오른쪽 위', '왼쪽 아래', '오른쪽 아래'][bi * 2 + bj];
      return H3AiAudit.rec(
          aiFrQ(r, '그림은 4 × 4 이미지를 나타낸 행렬이다. 2 × 2 평균 풀링을 하면 결과 2 × 2 행렬의 $pos 성분은?', avg, [fi(block.reduce(max)), fi(sumI(block))],
              '$pos 2 × 2 칸의 값 ${block.join(', ')}의 평균은 {${sumI(block)}/4} = ${fyo(frD(avg, decimal: true))}', figure: pixelFig(m), decimal: true),
          'avgpool', [bi, bj, for (final row in m) ...row]);
    case 2:
      final m = _mat(r, 4, 4, lo: 0, hi: 99, step: 1);
      var s = 0;
      for (var a = 0; a < 2; a++) {
        for (var b = 0; b < 2; b++) {
          s += [m[2 * a][2 * b], m[2 * a][2 * b + 1], m[2 * a + 1][2 * b], m[2 * a + 1][2 * b + 1]].reduce(max);
        }
      }
      return H3AiAudit.rec(
          numQ('그림은 4 × 4 이미지를 나타낸 행렬이다. 2 × 2 최대 풀링을 한 결과 2 × 2 행렬의 모든 성분의 합은?', s, '2 × 2 칸마다 가장 큰 값을 골라 더하면 ${fyo(s)}', figure: pixelFig(m)),
          'maxpool', [for (final row in m) ...row]);
    default:
      final a = rnd(r, 0, 51) * 5, b = rnd(r, 0, 51) * 5;
      final al = pick(r, const [Fr.c(1, 2), Fr.c(1, 4), Fr.c(3, 4), Fr.c(1, 5), Fr.c(2, 5), Fr.c(3, 5), Fr.c(4, 5)]);
      final v = al * fi(a) + (fi(1) - al) * fi(b);
      final ad = frD(al, decimal: true), bd = frD(fi(1) - al, decimal: true);
      return H3AiAudit.rec(
          aiFrQ(r, '두 흑백 이미지 A, B의 같은 위치 픽셀 값이 각각 $a, ${fida(b)}. 새 이미지 ${ad}A + ${bd}B에서 이 위치의 픽셀 값은?', v,
              [fi(a + b), Fr(a + b, 2)], '$ad × $a + $bd × $b = ${fyo(frD(v, decimal: true))}', decimal: true),
          'blend', [a, b, al.n, al.d]);
  }
}

final ElemTree _h3AiData2 = manuscriptTree(
  id: '고3-AI자료-02',
  title: '이미지 픽셀 행렬',
  codes: _codes2,
  summary: '흑백 이미지는 픽셀 밝기(0 ~ 255)를 늘어놓은 m × n 행렬이에요. 반전은 255 − a, 밝기 조절은 같은 수 더하기, 이진화는 기준값과 견주기, 필터는 같은 자리끼리 곱해 더하기예요.',
  stages: [
    stage('고3-AI자료-02', 'check', _check, '개념 이해', 25, 'H3-AI-DT-02-K', _t2Check),
    stage('고3-AI자료-02', 'compute', _c, '(i, j) 성분 · 반전 · 크기 · 밝기 · 이진화', 40, 'H3-AI-DT-02-C', _t2Calc),
    stage('고3-AI자료-02', 'compute2', _c, '필터(합성곱) · 평균 · 최대 풀링 · 이미지 섞기', 60, 'H3-AI-DT-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 내적과 코사인 유사도 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('두 벡터 a = (a₁, a₂), b = (b₁, b₂)의 내적은 a₁b₁ + a₂b₂이다.', true, '같은 자리끼리 곱해 더해요.'),
  ('두 벡터가 이루는 각을 θ라 하면 내적은 |a||b|cos θ와 같다.', true, '그래서 cos θ = {a · b/|a||b|}로 각의 크기를 잴 수 있어요.'),
  ('코사인 유사도는 −1 이상 1 이하의 값이다.', true, 'cos θ의 값이라 −1과 1 사이예요.'),
  ('두 벡터의 내적이 0이면 두 벡터는 서로 수직이다.', true, 'cos θ = 0이라 θ = 90°예요(영벡터가 아닐 때).'),
  ('성분이 모두 0 이상인 두 빈도 벡터의 코사인 유사도는 음수가 될 수 있다.', false, '성분이 모두 0 이상이면 내적도 0 이상이라 코사인 유사도는 0 이상이에요.'),
  ('문서를 두 번 이어 붙여 빈도 벡터가 2배가 되어도 다른 문서와의 코사인 유사도는 같다.', true, '벡터의 방향은 그대로이고 길이만 바뀌어서 각 θ가 같아요.'),
  ('내적이 클수록 언제나 두 문서가 더 비슷하다.', false, '긴 문서는 벡터가 길어 내적이 커지기 쉬워요. 길이로 나눈 코사인 유사도로 견줘야 해요.'),
  ('코사인 유사도가 1이면 두 벡터는 같은 방향이다.', true, 'cos θ = 1이라 θ = 0°예요.'),
  ('벡터 (3, 4)의 크기는 7이다.', false, '크기는 √{3² + 4²} = 5예요.'),
  ('두 벡터의 코사인 유사도는 두 벡터 사이의 거리가 멀수록 항상 작다.', false, '(1, 0)과 (10, 0)은 거리가 9로 멀지만 같은 방향이라 코사인 유사도는 1이에요.'),
  ('두 벡터의 내적은 언제나 0 이상이다.', false, '사이각이 둔각이면 cos θ < 0이라 내적이 음수예요.'),
  ('코사인 유사도가 0이면 두 벡터는 같은 방향이다.', false, '0이면 수직이에요. 같은 방향은 1이에요.'),
];

/// 크기가 정수인 2차원 벡터.
const List<List<int>> _pyth = [
  [3, 4], [4, 3], [6, 8], [8, 6], [5, 12], [12, 5], [0, 5], [5, 0], [0, 3], [4, 0], [-3, 4], [3, -4], [-4, 3], [4, -3], [-6, 8], [8, -6], [0, 2], [2, 0],
];

int _isq(int n) => sqrt(n).round();

ElemProblem _dotOx(Random r) {
  final a = [rnd(r, -4, 5), rnd(r, -4, 5), rnd(r, -2, 4)], b = [rnd(r, -4, 5), rnd(r, -4, 5), rnd(r, -2, 4)];
  final d = dot(a, b);
  final t = r.nextBool();
  final shown = t ? d : d + pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  return H3AiAudit.rec(h1Ox('두 벡터 ${vecT(a)}, ${vecT(b)}의 내적은 ${numText(shown)}이다.', t,
      '${[for (var k = 0; k < 3; k++) '${par(a[k])} × ${par(b[k])}'].join(' + ')} = ${fyo(numText(d))}'), 'ox:dot', [...a, ...b, shown]);
}

ElemProblem _cosPick(Random r) {
  final a = pick(r, _pyth), b = pick(r, _pyth);
  final d = dot(a, b);
  final na = _isq(norm2(a)), nb = _isq(norm2(b));
  final c = Fr(d, na * nb);
  return H3AiAudit.rec(
      aiFrPick(r, '두 벡터 ${vecT(a)}, ${vecT(b)}의 코사인 유사도는?', c, [Fr(d, na + nb), Fr(d, norm2(a) * norm2(b)), fi(d)],
          '내적은 ${numText(d)}, 크기는 ${fwa(na)} $nb이라 {${numText(d)}/$na × $nb} = ${fyo(c.text)}'),
      'cos2', [...a, ...b]);
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _dotOx(r),
      2 => _cosPick(r),
      3 => _fact(r, _t3Facts),
      _ => _dotOx(r),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = [rnd(r, 0, 6), rnd(r, 0, 6), rnd(r, 0, 6)], b = [rnd(r, 0, 6), rnd(r, 0, 6), rnd(r, 0, 6)];
      final d = dot(a, b);
      return H3AiAudit.rec(numQ('두 벡터 ${vecT(a)}, ${vecT(b)}의 내적은?', d, '${[for (var k = 0; k < 3; k++) '${a[k]} × ${b[k]}'].join(' + ')} = ${fyo(d)}'), 'dot',
          [...a, ...b]);
    case 1:
      final a = [rnd(r, -5, 5), rnd(r, -5, 5), rnd(r, -5, 5)];
      if (norm2(a) == 0) return _t3Calc(r, i);
      return H3AiAudit.rec(numQ('벡터 ${vecT(a)}의 크기의 제곱은?', norm2(a), '${[for (final x in a) '${par(x)}²'].join(' + ')} = ${fyo(norm2(a))}'), 'norm2', a);
    case 2:
      final a = pick(r, _pyth), b = pick(r, _pyth);
      final d = dot(a, b);
      final na = _isq(norm2(a)), nb = _isq(norm2(b));
      final c = Fr(d, na * nb);
      return H3AiAudit.rec(
          aiFrQ(r, '두 벡터 ${vecT(a)}, ${vecT(b)}의 코사인 유사도는?', c, [Fr(d, na + nb), fi(d)], '{a · b/|a||b|} = {${numText(d)}/$na × $nb} = ${fyo(c.text)}'), 'cos2',
          [...a, ...b]);
    case 3:
      final p = nz(r, -4, 4), q = nz(r, -4, 4), s = nz(r, -4, 4);
      final k = Fr(-q * s, p);
      return H3AiAudit.rec(
          aiFrQ(r, '두 벡터 (${numText(p)}, ${numText(q)}), ${aiGa('(k, ${numText(s)})')} 서로 수직일 때, 실수 k의 값은?', k, [Fr(q * s, p), Fr(-p * s, q), Fr(-q, p)],
              '내적이 0이어야 해요. ${coefOf(p, 'k')}${tail(q * s)} = 0이라 k = ${fyo(k.text)}'),
          'perp', [p, q, s]);
    default:
      // √ 꼴 코사인 유사도
      final a = [rnd(r, 0, 3), rnd(r, 0, 3)], b = [rnd(r, 0, 3), rnd(r, 0, 3)];
      final d = dot(a, b);
      if (norm2(a) == 0 || norm2(b) == 0 || d == 0) return _t3Calc(r, i);
      final ans = avOverRad(d, norm2(a) * norm2(b));
      if (!ans.text.contains('√')) return _t3Calc(r, i);
      return H3AiAudit.rec(
          aiChoice(r, '두 빈도 벡터 ${vecT(a)}, ${vecT(b)}의 코사인 유사도는?', ans,
              [avOverRad(d, norm2(a) + norm2(b)), avOverRad(d + 1, norm2(a) * norm2(b)), avOverRad(max(1, d - 1), norm2(a) * norm2(b)), avOverRad(d, 2 * norm2(a) * norm2(b)), avOverRad(2 * d, norm2(a) * norm2(b)), avFr(Fr(d, norm2(a) * norm2(b))),
               avOverRad(d, norm2(a)), avOverRad(d, norm2(b)), avOverRad(d + 2, norm2(a) * norm2(b)), avFr(Fr(d, norm2(a) + norm2(b))), avOverRad(d, 4 * norm2(a) * norm2(b))],
              '내적 $d, 크기 √{${norm2(a)}} · √{${norm2(b)}}라 {$d/√{${norm2(a) * norm2(b)}}} = ${fyo(ans.text)}'),
          'cosrad', [...a, ...b]);
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final q = [rnd(r, 0, 3), rnd(r, 0, 3), rnd(r, 0, 3)];
      if (norm2(q) == 0) return _t3Deep(r, i);
      final docs = <List<int>>[];
      final cs = <double>[];
      var guard = 0;
      while (docs.length < 5 && guard++ < 800) {
        final d = [rnd(r, 0, 4), rnd(r, 0, 4), rnd(r, 0, 4)];
        if (norm2(d) == 0) continue;
        final c = dot(q, d) / sqrt(norm2(q) * norm2(d));
        if (cs.any((x) => (x - c).abs() < 0.02)) continue;
        cs.add(c);
        docs.add(d);
      }
      if (docs.length < 5) return _t3Deep(r, i);
      var best = 0;
      for (var k = 1; k < 5; k++) {
        if (cs[k] > cs[best]) best = k;
      }
      return H3AiAudit.rec(
          h1Fixed('검색어의 빈도 벡터가 ${vecT(q)}이고 문서 ${aiGa([for (var k = 0; k < 5; k++) '${_names[k]}${vecT(docs[k])}'].join(', '))} 있다. 검색어와 코사인 유사도가 가장 큰 문서는?',
              _names[best], _names,
              '코사인 유사도는 ${fyo([for (var k = 0; k < 5; k++) '${_names[k]} {${dot(q, docs[k])}/√{${norm2(q) * norm2(docs[k])}}}'].join(', '))}. 값을 견주면 가장 큰 문서는 ${fyo(_names[best])}. 내적이 가장 큰 문서와 다를 수 있어요.'),
          'cosbest', [...q, for (final d in docs) ...d]);
    case 1:
      const table = [
        (Fr.c(1, 2), '{1/2}', 60), (Fr.c(0, 1), '0', 90), (Fr.c(-1, 2), '−{1/2}', 120), (Fr.c(1, 1), '1', 0), (Fr.c(-1, 1), '−1', 180),
      ];
      final (_, t, deg) = pick(r, table);
      final ab = rnd(r, 2, 6), len1 = rnd(r, 1, 4) * 2, len2 = rnd(r, 1, 4);
      final dotv = Fr(len1 * len2 * (deg == 60 ? 1 : (deg == 120 ? -1 : (deg == 0 ? 2 : (deg == 180 ? -2 : 0)))), 2);
      return H3AiAudit.rec(
          numQ('두 벡터 a, b에 대하여 |a| = $len1, |b| = $len2, a · b = ${dotv.text}일 때, 두 벡터가 이루는 각의 크기는 몇 도인가? (단, 0° ≤ θ ≤ 180°이다.)', deg,
              'cos θ = {a · b/|a||b|} = ${dotv.text} ÷ ($len1 × $len2) = $t이라 θ = $deg°예요.'),
          'angle', [len1, len2, dotv.n, dotv.d, ab]);
    case 2:
      final a = [rnd(r, 0, 3), rnd(r, 0, 3), rnd(r, 0, 3)], b = [rnd(r, 0, 3), rnd(r, 0, 3), rnd(r, 0, 3)];
      final d = dot(a, b);
      if (norm2(a) == 0 || norm2(b) == 0 || d == 0) return _t3Deep(r, i);
      final ans = avOverRad(d, norm2(a) * norm2(b));
      return H3AiAudit.rec(
          aiChoice(r, '두 문서의 빈도 벡터가 ${vecT(a)}, ${vecT(b)}일 때, 두 문서의 코사인 유사도는?', ans,
              [avOverRad(d, norm2(a) + norm2(b)), avOverRad(d + 1, norm2(a) * norm2(b)), avOverRad(max(1, d - 1), norm2(a) * norm2(b)), avOverRad(d, 4 * norm2(a) * norm2(b)), avOverRad(2 * d, norm2(a) * norm2(b)), avFr(Fr(d, norm2(a) * norm2(b))), avInt(d)],
              '내적 $d, |a|² = ${norm2(a)}, |b|² = ${norm2(b)}이라 {$d/√{${norm2(a)}} √{${norm2(b)}}} = ${fyo(ans.text)}'),
          'cos3', [...a, ...b]);
    default:
      final na = rnd(r, 2, 6), nb = rnd(r, 2, 6);
      final c = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4), Fr.c(3, 4), Fr.c(-1, 2), Fr.c(-1, 3)]);
      final d = fi(na * nb) * c;
      return H3AiAudit.rec(
          aiFrQ(r, '두 벡터 a, b에 대하여 |a| = $na, |b| = $nb이고 코사인 유사도가 ${c.text}일 때, a · b의 값은?', d, [c * fi(na + nb), fi(na * nb), c],
              'a · b = |a||b|cos θ = $na × $nb × ${par0c(c)} = ${fyo(d.text)}'),
          'dotfromcos', [na, nb, c.n, c.d]);
  }
}

String par0c(Fr v) => v.sign < 0 ? '(${v.text})' : v.text;

final ElemTree _h3AiData3 = manuscriptTree(
  id: '고3-AI자료-03',
  title: '내적과 코사인 유사도',
  codes: _codes3,
  summary: '내적은 같은 자리끼리 곱해 더한 값이고 a · b = |a||b|cos θ예요. 코사인 유사도 {a · b/|a||b|}는 길이와 상관없이 방향이 얼마나 비슷한지를 −1 ~ 1로 나타내요.',
  stages: [
    stage('고3-AI자료-03', 'check', _check, '개념 이해', 25, 'H3-AI-DT-03-K', _t3Check),
    stage('고3-AI자료-03', 'compute', _c, '내적 · 크기 · 코사인 유사도 · 수직 조건', 45, 'H3-AI-DT-03-C', _t3Calc),
    stage('고3-AI자료-03', 'compute2', _c, '가장 비슷한 문서 · 각의 크기 · 3차원 유사도', 60, 'H3-AI-DT-03-D', _t3Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3AiDataApplied = appliedTree(
  id: '고3-AI자료-응용',
  title: '자료의 표현 응용',
  codes: _codesAll,
  summary: '빈도 벡터 · 픽셀 행렬 · 코사인 유사도를 거꾸로 쓰거나 두 단계로 이어 써요. 「단어 모음 순서」, 「(i, j) = i행 j열」, 「길이로 나눈 유사도」 세 가지가 가장 자주 쓰여요.',
  remember: '빈도 벡터 성분 = 단어의 횟수 · 상대빈도 = 빈도 ÷ 전체 단어 수 · 반전 255 − a · 내적 a₁b₁ + a₂b₂ · 코사인 유사도 {a · b/|a||b|}',
  core: '글은 빈도 벡터로, 사진은 픽셀 행렬로 바꾸고, 비슷한 정도는 코사인 유사도로 재요',
  typePrefix: 'H3-AI-DTX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    if (i.isEven) {
      final a = [rnd(r, 1, 5), rnd(r, 1, 5), rnd(r, 1, 5)], b = [rnd(r, 1, 5), rnd(r, 1, 5), rnd(r, 1, 5)];
      final d = dot(a, b);
      return H3AiAudit.rec(numQ('두 벡터 (□, ${a[1]}, ${a[2]}), (${b[0]}, ${b[1]}, ${b[2]})의 내적이 $d일 때, □ 안에 알맞은 수는?', a[0],
          '${b[0]} × □ + ${a[1] * b[1]} + ${a[2] * b[2]} = $d이라 □ = ${fyo(a[0])}'), 'blankdot', [a[1], a[2], ...b, d]);
    }
    final a = rnd(r, 0, 51) * 5;
    return H3AiAudit.rec(numQ('흑백 이미지를 반전했더니 한 픽셀 값이 ${fga(255 - a)} 되었다. 반전하기 전 이 픽셀 값은?', a,
        '255 − □ = ${255 - a}이라 □ = ${fyo(a)}'), 'blankinv', [255 - a]);
  },
  reverse: (r, i) {
    if (i.isEven) {
      final c = _counts(r, 4, lo: 1, hi: 4);
      final n = sumI(c);
      final tf = Fr(c[0], n);
      return H3AiAudit.rec(numQ('어떤 문서에서 단어 「사과」가 ${c[0]}번 나왔고 상대빈도가 ${fida(tf.text)}. 이 문서의 전체 단어 수는?', n,
          '${c[0]} ÷ (전체 단어 수) = ${tf.text}이라 전체 단어 수는 ${fyo(n)}'), 'revtf', [c[0], tf.n, tf.d]);
    }
    final m = rnd(r, 2, 9), n = rnd(r, 2, 9);
    return H3AiAudit.rec(numQ('세로 $m칸인 컬러 이미지를 빨강 · 초록 · 파랑 세 값으로 나타내었더니 수가 ${m * n * 3}개 필요했다. 이 이미지의 가로 칸 수는?', n, '$m × □ × 3 = ${m * n * 3}이라 □ = ${fyo(n)}'),
        'revsize', [m, m * n * 3]);
  },
  mix: (r, i) {
    final a = [rnd(r, 0, 4), rnd(r, 0, 4)], b = [rnd(r, 0, 4), rnd(r, 0, 4)];
    final s = dot(a, b) + norm2(a);
    return H3AiAudit.rec(numQ('두 벡터 a = ${vecT(a)}, b = ${vecT(b)}에 대하여 a · b + |a|²의 값은?', s,
        'a · b = ${dot(a, b)}, |a|² = ${norm2(a)}이라 합은 ${fyo(s)}'), 'mixdot', [...a, ...b]);
  },
  twoStep: (r, i) {
    final m = _mat(r, 2, 3, step: 5);
    final inv = [for (final row in m) for (final v in row) 255 - v];
    final t = pick(r, const [100, 128, 150]);
    final c = inv.where((v) => v >= t).length;
    return H3AiAudit.rec(
        numQ('그림은 흑백 이미지를 나타낸 행렬이다. 이 이미지를 반전한 뒤 값이 $t 이상이면 1, 아니면 0으로 이진화할 때, 1이 되는 픽셀은 몇 개인가?', c,
            '반전하면 ${inv.join(', ')}이고, $t 이상은 $c개예요.', figure: pixelFig(m)),
        'invbin', [t, for (final row in m) ...row]);
  },
  speed: (r, i) {
    if (i.isEven) {
      final a = [rnd(r, 0, 5), rnd(r, 0, 5)], b = [rnd(r, 0, 5), rnd(r, 0, 5)];
      return H3AiAudit.rec(numQ('두 벡터 ${vecT(a)}, ${vecT(b)}의 내적은?', dot(a, b), '${a[0]} × ${b[0]} + ${a[1]} × ${b[1]} = ${fyo(dot(a, b))}'), 'dot', [...a, ...b]);
    }
    final a = rnd(r, 0, 51) * 5;
    return H3AiAudit.rec(numQ('픽셀 값 ${feul(a)} 반전한 값은?', 255 - a, '255 − $a = ${fyo(255 - a)}'), 'inv1', [a]);
  },
);

/// 고3 「인공지능 수학」 2단원 「자료의 표현」.
final ElemUnit unitH3AiData = ElemUnit(
  id: 'h3-ai-data',
  grade: 12,
  term: 2,
  title: '자료의 표현',
  achievementCodes: _codesAll,
  trees: [_h3AiData1, _h3AiData2, _h3AiData3],
  applied: _h3AiDataApplied,
);
