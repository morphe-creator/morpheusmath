/// 고2 1학기 「대수」 3단원 「수열」 (고2 과정 grade 11, 2022 개정 대수 셋째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-seq.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h2_seq_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위) → 대단원 평가.
///
/// 소단원
/// - 고2-수열-01 등차수열 (일반항 aₙ = a + (n − 1)d, 등차중항, 합 Sₙ과 이차식, Sₙ과 aₙ의 관계)
/// - 고2-수열-02 등비수열 (일반항 aₙ = ar^{n−1}, 등비중항, 합, 원리합계 · 도형 반복)
/// - 고2-수열-03 합의 기호 ∑와 거듭제곱의 합 (∑의 뜻과 성질, ∑k · ∑k² · ∑k³)
/// - 고2-수열-04 여러 가지 수열의 합 (부분분수로 나누어 지우기, 분모의 유리화로 지우기, 묶음으로 나눈 수열)
/// - 고2-수열-05 수열의 귀납적 정의와 수학적 귀납법 (등차 · 등비 · 계차 · 주기 · 분수 꼴 · 조건에 따라 나뉜 관계식, 수학적 귀납법)
///
/// 단계 key 규칙은 고2 다른 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high2_seq_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 대수 성취기준: [12대수03-01] 수열의 뜻, [12대수03-02] 등차수열, [12대수03-03] 등비수열,
/// [12대수03-04] ∑의 뜻과 성질, [12대수03-05] 여러 가지 수열의 합, [12대수03-06] 수열의 귀납적 정의,
/// [12대수03-07] 수학적 귀납법.
const List<String> _codes1 = ['12대수03-01', '12대수03-02'];
const List<String> _codes2 = ['12대수03-03'];
const List<String> _codes3 = ['12대수03-04'];
const List<String> _codes4 = ['12대수03-05'];
const List<String> _codes5 = ['12대수03-06', '12대수03-07'];
const List<String> _codesAll = [
  '12대수03-01',
  '12대수03-02',
  '12대수03-03',
  '12대수03-04',
  '12대수03-05',
  '12대수03-06',
  '12대수03-07',
];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 유리수 오답 몇 개(정답과 다른 값).
List<Fr> _frWrong(Fr v) => [-v, v + fi(1), v - fi(1), v * fi(2), v + Fr(1, 2), v - Fr(1, 2)];

/// 「+ 3」 · 「− 3」 꼴로 잇는 수(부호 겹침 없이).
String _plus(int v) => v < 0 ? ' − ${-v}' : ' + $v';

/// 계수 × 값 항(앞에 붙는 부호 포함): _times(1, 55) → ' + 55', _times(−2, 55) → ' − 2 × 55'.
String _times(int c, Object x) => c == 1 ? ' + $x' : c == -1 ? ' − $x' : '${_plus(c)} × $x';

// ───────────────────────── 01 등차수열 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('수열 1, 4, 7, 10, …은 공차가 3인 등차수열이다.', true, '이웃한 두 항의 차가 늘 4 − 1 = 3이라 공차가 3인 등차수열이에요.'),
  ('수열 2, 4, 8, 16, …은 등차수열이다.', false, '이웃한 두 항의 차가 2, 4, 8로 일정하지 않아요. 이 수열은 공비가 2인 등비수열이에요.'),
  ('첫째항이 a, 공차가 d인 등차수열 {aₙ}의 일반항은 aₙ = a + nd이다.', false, 'a₁ = a에서 d를 (n − 1)번 더해야 aₙ이에요. 그래서 aₙ = a + (n − 1)d예요.'),
  ('첫째항이 a, 공차가 d인 등차수열 {aₙ}의 일반항은 aₙ = a + (n − 1)d이다.', true, 'a₂ = a + d, a₃ = a + 2d, …처럼 제n항까지 d를 (n − 1)번 더해요.'),
  ('세 수 a, b, c가 이 순서대로 등차수열을 이루면 2b = a + c이다.', true, 'b − a = c − b라서 2b = a + c예요. 이때 b를 a와 c의 등차중항이라고 해요.'),
  ('세 수 3, x, 11이 이 순서대로 등차수열을 이루면 x = 7이다.', true, '등차중항은 두 수의 평균이에요. x = {3 + 11/2} = 7이에요.'),
  ('등차수열 {aₙ}에서 a₃ + a₇ = a₄ + a₆이다.', true, '첨자의 합이 3 + 7 = 4 + 6 = 10으로 같으면 두 항의 합도 같아요. 둘 다 2a₅예요.'),
  ('등차수열 {aₙ}에서 a₂ + a₈ = a₁₀이다.', false, 'a₂ + a₈ = 2a₅예요. a₁₀과 같다는 보장은 없어요. 예를 들어 aₙ = n이면 a₂ + a₈ = 10, a₁₀ = 10이지만 aₙ = n + 1이면 12와 11이에요.'),
  ('공차가 음수인 등차수열은 항이 점점 작아진다.', true, '다음 항은 앞 항에 음수 d를 더한 값이라 늘 작아져요.'),
  ('1부터 100까지의 자연수의 합은 5050이다.', true, '{100 × (1 + 100)/2} = 5050이에요. 첫째항과 끝항을 짝지어 더한 값의 절반에 개수를 곱해요.'),
  ('첫째항이 a, 끝항이 l, 항의 개수가 n인 등차수열의 합은 {n(a + l)/2}이다.', true, '거꾸로 쓴 합과 더하면 (a + l)이 n번 나와요. 그 절반이 합이에요.'),
  ('공차가 d인 등차수열 {aₙ}에 대하여 수열 {2aₙ}의 공차도 d이다.', false, '2aₙ₊₁ − 2aₙ = 2d라서 공차는 2d예요.'),
  ('공차가 d인 등차수열 {aₙ}에 대하여 수열 {aₙ + 5}의 공차도 d이다.', true, '(aₙ₊₁ + 5) − (aₙ + 5) = d라서 공차는 그대로 d예요.'),
  ('공차가 0이 아닌 등차수열의 첫째항부터 제n항까지의 합 Sₙ은 상수항이 0인 n에 대한 이차식이다.', true, 'Sₙ = {d/2}n² + (a − {d/2})n이에요. d ≠ 0이면 이차식이고 상수항은 0이에요.'),
  ('Sₙ = 2n² + 3n이면 수열 {aₙ}의 공차는 2이다.', false, 'Sₙ = pn² + qn이면 공차는 2p예요. 그래서 공차는 4예요.'),
  ('Sₙ = 2n² − n이면 aₙ = 4n − 3이다.', true, 'n ≥ 2일 때 aₙ = Sₙ − Sₙ₋₁ = 4n − 3이고, a₁ = S₁ = 1도 이 식에 맞아요.'),
  ('n ≥ 2일 때 aₙ = Sₙ − Sₙ₋₁이다.', true, 'Sₙ에서 첫째항부터 제(n − 1)항까지의 합 Sₙ₋₁을 빼면 aₙ만 남아요.'),
  ('Sₙ = n² + n + 1이면 수열 {aₙ}은 첫째항부터 등차수열이다.', false, 'a₁ = S₁ = 3이고 n ≥ 2이면 aₙ = 2n이라 a₂ = 4, a₃ = 6이에요. a₂ − a₁ = 1, a₃ − a₂ = 2라서 첫째항부터는 등차수열이 아니에요.'),
  ('등차수열 {aₙ}의 일반항 aₙ은 n에 대한 일차식이다. (단, 공차는 0이 아니다.)', true, 'aₙ = dn + (a − d)이고 d ≠ 0이라 일차식이에요. 그래프로 그리면 점들이 한 직선 위에 있어요.'),
  ('등차수열 {aₙ}에서 a₁ + a₉ = 2a₅이다.', true, 'a₅는 a₁과 a₉의 등차중항이에요. 그래서 a₁ + a₉ = 2a₅예요.'),
];

/// O/X: 첫째항 a, 공차 d일 때 제k항.
ElemProblem _arTermOx(Random r) {
  final a = rnd(r, -10, 15), d = nz(r, -5, 6), k = rnd(r, 5, 20);
  final v = arTerm(a, d, k);
  final truth = r.nextBool();
  final shown = truth ? v : a + k * d;
  return h1Ox('첫째항이 ${numText(a)}, 공차가 ${numText(d)}인 등차수열 {aₙ}에서 ${tm(k)} = ${numText(shown)}이다.', truth,
      '${tm(k)} = ${numText(a)} + ($k − 1) × ${par(d)} = ${qyo(numText(v))}. d는 (n − 1)번 더해요.');
}

/// 일반항 고르기.
ElemProblem _arGeneralChoice(Random r) {
  final a = rnd(r, -8, 12), d = nz(r, -5, 6);
  final good = 'aₙ = ${ln(d, a - d)}';
  final wrong = [
    'aₙ = ${ln(d, a)}',
    'aₙ = ${ln(d, a + d)}',
    'aₙ = ${ln(-d, a + d)}',
    'aₙ = ${ln(d, -a - d)}',
    'aₙ = ${ln(d + 1, a - d - 1)}',
    'aₙ = ${ln(2 * d, a - 2 * d)}',
  ];
  return h1Choice(r, '첫째항이 ${numText(a)}이고 공차가 ${numText(d)}인 등차수열 {aₙ}의 일반항은?', good, wrong,
      'aₙ = ${numText(a)} + (n − 1) × ${par(d)} = ${qyo(ln(d, a - d))}. 첫째항에 공차를 (n − 1)번 더해요.');
}

/// 등차중항.
ElemProblem _arMidChoice(Random r) {
  final a = rnd(r, -12, 20);
  final b = a + 2 * nz(r, -8, 8);
  final x = (a + b) ~/ 2;
  return sqChoice(r, '세 수 ${numText(a)}, x, ${qga(numText(b))} 이 순서대로 등차수열을 이룰 때, x의 값은?', x, [a + b, b - a, (b - a) ~/ 2],
      'x는 두 수의 등차중항이라 2x = ${b == 0 ? numText(a) : '${numText(a)} + ${par(b)}'}, x = ${qyo(numText(x))}.');
}

/// Sₙ = pn² + qn + c에서 a_k (k ≥ 2).
ElemProblem _snTermChoice(Random r) {
  final p = nz(r, -3, 4), q = rnd(r, -6, 6), c = r.nextInt(3) == 0 ? nz(r, -5, 5) : 0;
  final k = rnd(r, 2, 10);
  final v = p * (2 * k - 1) + q;
  final sk = p * k * k + q * k + c;
  return sqChoice(r, '첫째항부터 제n항까지의 합이 Sₙ = ${pn([p, q, c])}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v, [sk, v + c + 1, -v],
      'n ≥ 2이면 aₙ = Sₙ − Sₙ₋₁ = ${qyo(ln(2 * p, q - p))}. 그래서 ${tm(k)} = ${numText(2 * p)} × $k${_plus(q - p)} = ${qyo(numText(v))}. ${sn(k)} 자체를 답으로 쓰지 않게 조심해요.');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _arTermOx(r),
      2 => _arGeneralChoice(r),
      3 => _arMidChoice(r),
      _ => _snTermChoice(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, -15, 20), d = nz(r, -6, 7);
      final (p, q) = twoDistinct(r, 1, 12);
      final s = pick(r, [for (var v = 1; v <= 20; v++) if (v != p && v != q) v]);
      final ap = arTerm(a, d, p), aq = arTerm(a, d, q), v = arTerm(a, d, s);
      return signedQ(r, '등차수열 {aₙ}에서 ${tm(p)} = ${numText(ap)}, ${tm(q)} = ${numText(aq)}일 때, ${tm(s)}의 값은?', v,
          '공차를 d라 하면 ${tm(q)} − ${tm(p)} = ${q - p == 1 ? '' : numText(q - p)}d = ${qira(numText(aq - ap))} d = ${qyo(numText(d))}. ${tm(s)} = ${tm(p)} + ${par(s - p)} × ${par(d)} = ${qyo(numText(v))}.');
    case 1:
      final a = rnd(r, -10, 20), d = nz(r, -4, 6), n = rnd(r, 5, 20);
      final l = arTerm(a, d, n), s = arSum(a, d, n);
      return signedQ(r, '첫째항이 ${numText(a)}, 공차가 ${numText(d)}인 등차수열의 첫째항부터 제$n항까지의 합은?', s,
          '끝항은 ${tm(n)} = ${numText(a)} + ${n - 1} × ${par(d)} = ${qyo(numText(l))}. 합은 {$n(${l == 0 ? numText(a) : '${numText(a)} + ${par(l)}'})/2} = ${qyo(numText(s))}.');
    case 2:
      final p = nz(r, -3, 4), q = rnd(r, -6, 6), c = nz(r, -6, 6);
      final k = rnd(r, 2, 12);
      final a1 = p + q + c, ak = p * (2 * k - 1) + q;
      final v = a1 + ak;
      return signedQ(r, '첫째항부터 제n항까지의 합이 Sₙ = ${pn([p, q, c])}인 수열 {aₙ}에서 a₁ + ${tm(k)}의 값은?', v,
          'a₁ = S₁ = ${qyo(numText(a1))}. n ≥ 2이면 aₙ = Sₙ − Sₙ₋₁ = ${qira(ln(2 * p, q - p))} ${tm(k)} = ${qyo(numText(ak))}. 합은 ${qyo(numText(v))}. 상수항이 있으면 a₁만 따로 구해요.');
    default:
      final m = rnd(r, 2, 9);
      final a = rnd(r, -10, 15);
      if (r.nextBool()) {
        final d = nz(r, -5, 6);
        final b = a + (m + 1) * d;
        return signedQ(r, '두 수 ${qwa(numText(a))} ${numText(b)} 사이에 $m개의 수를 넣어 전체가 이 순서대로 등차수열을 이루도록 할 때, 공차는?', d,
            '전체 항은 ${m + 2}개라서 ${numText(b)} = ${numText(a)} + ${m + 1}d예요. d = {${numText(b - a)}/${m + 1}} = ${qyo(numText(d))}.'.replaceAll('{−', '−{'));
      }
      var b = rnd(r, -10, 30);
      if ((m * (a + b)).isOdd) b++;
      final s = m * (a + b) ~/ 2;
      return signedQ(r, '두 수 ${qwa(numText(a))} ${numText(b)} 사이에 $m개의 수를 넣어 전체가 이 순서대로 등차수열을 이루도록 할 때, 넣은 $m개의 수의 합은?', s,
          '넣은 수들도 등차수열이고, 그 첫 수와 끝 수의 합은 ${numText(a)} + ${par(b)} = ${qyo(numText(a + b))}. 합은 {$m × ${par(a + b)}/2} = ${qyo(numText(s))}.');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final d = -rnd(r, 2, 6), a = rnd(r, 8, 40);
      var best = 0, at = 0;
      for (var n = 1; n <= 60; n++) {
        final s = arSum(a, d, n);
        if (s > best) {
          best = s;
          at = n;
        }
      }
      final zero = arTerm(a, d, at + 1) == 0;
      return numQ('첫째항이 $a, 공차가 ${numText(d)}인 등차수열 {aₙ}의 첫째항부터 제n항까지의 합을 Sₙ이라 할 때, Sₙ의 최댓값은?', best,
          'aₙ = ${qyo(ln(d, a - d))}. aₙ ≥ 0인 항은 제$at항${zero ? '(그리고 0인 제${at + 1}항)' : ''}까지라서 양수인 항을 모두 더한 ${sn(at)}가 최대예요. ${sn(at)} = {$at($a + ${par(arTerm(a, d, at))})/2} = ${qyo('$best')}.'
              .replaceFirst('${sn(at)}가', qga(sn(at))));
    case 1:
      final d = -rnd(r, 2, 7), a = rnd(r, 10, 60);
      if (r.nextBool()) {
        var n = 1;
        while (arTerm(a, d, n) >= 0) {
          n++;
        }
        return numQ('첫째항이 $a, 공차가 ${numText(d)}인 등차수열에서 처음으로 음수가 되는 항은 제몇 항인가?', n,
            'aₙ = ${ln(d, a - d)} < 0에서 n > {${a - d}/${-d}}예요. 이를 만족시키는 가장 작은 자연수는 ${qyo('$n')}.');
      }
      var n = 1;
      while (arSum(a, d, n + 1) > 0) {
        n++;
      }
      return numQ('첫째항이 $a, 공차가 ${numText(d)}인 등차수열의 첫째항부터 제n항까지의 합을 Sₙ이라 할 때, Sₙ > 0을 만족시키는 자연수 n의 최댓값은?', n,
          'Sₙ = {n(2 × $a + (n − 1) × ${par(d)})/2} > 0에서 ${2 * a} ${d < 0 ? '−' : '+'} ${-d}(n − 1) > 0, 곧 n − 1 < {${2 * a}/${-d}}예요. 그래서 n의 최댓값은 ${qyo('$n')}.');
    case 2:
      final a = rnd(r, -10, 15), d = nz(r, -5, 6);
      final mid = rnd(r, 3, 8), off = rnd(r, 1, mid - 1);
      final i1 = mid - off, j1 = mid + off;
      final t = pick(r, [for (var v = 1; v <= 12; v++) if (v != mid && v != i1 && v != j1) v]);
      final s = pick(r, [for (var v = 10; v <= 20; v++) if (v != t) v]);
      final sumIJ = arTerm(a, d, i1) + arTerm(a, d, j1), at = arTerm(a, d, t), v = arTerm(a, d, s);
      return signedQ(r, '등차수열 {aₙ}에서 ${tm(i1)} + ${tm(j1)} = ${numText(sumIJ)}, ${tm(t)} = ${numText(at)}일 때, ${tm(s)}의 값은?', v,
          '${'${tm(mid)}는 ${qwa(tm(i1))} ${tm(j1)}의 등차중항이라 ${tm(mid)} = {${numText(sumIJ)}/2} = ${qyo(numText(arTerm(a, d, mid)))}. '
              .replaceAll('{−', '−{')
              .replaceFirst('${tm(mid)}는', qeun(tm(mid)))}${tm(t)} − ${tm(mid)} = ${t - mid == 1 ? '' : t - mid == -1 ? '−' : numText(t - mid)}d에서 d = ${qyo(numText(d))}. ${tm(s)} = ${tm(mid)} + ${par(s - mid)} × ${par(d)} = ${qyo(numText(v))}.');
    default:
      final d = pick(r, [2, 3, 4, 5, -2, -3, -4]);
      final n = rnd(r, 8, 16);
      final zeroAt = rnd(r, 3, n - 2);
      final a = d > 0 ? -(zeroAt - 1) * d + rnd(r, 0, d - 1) : -(zeroAt - 1) * d - rnd(r, 0, -d - 1);
      var s = 0;
      for (var k = 1; k <= n; k++) {
        s += arTerm(a, d, k).abs();
      }
      final terms = [for (var k = 1; k <= n; k++) arTerm(a, d, k)];
      final neg = terms.where((v) => v < 0).toList(), pos = terms.where((v) => v >= 0).toList();
      final negSum = neg.fold(0, (x, y) => x + y), posSum = pos.fold(0, (x, y) => x + y);
      return numQ('첫째항이 ${numText(a)}, 공차가 ${numText(d)}인 등차수열 {aₙ}에 대하여 ${sigma(1, n, '|aₖ|')}의 값은?', s,
          '부호가 바뀌는 곳에서 나눠요. 음수인 항은 ${neg.length}개로 합이 ${qgo(numText(negSum))}, 0 이상인 항은 ${pos.length}개로 합이 ${qyo(numText(posSum))}. '
          '절댓값을 씌우면 ${-negSum} + $posSum = ${qyo('$s')}.');
  }
}

final ElemTree _h2Seq1 = manuscriptTree(
  id: '고2-수열-01',
  title: '등차수열',
  codes: _codes1,
  summary: '이웃한 두 항의 차가 일정한 수열이 등차수열이에요. 일반항은 aₙ = a + (n − 1)d, 합은 Sₙ = {n(a + l)/2}이고, '
      'Sₙ에서 aₙ을 구할 때는 a₁ = S₁, aₙ = Sₙ − Sₙ₋₁ (n ≥ 2)을 따로 써요.',
  stages: [
    stage('고2-수열-01', 'check', _check, '개념 이해', 25, 'H2-SQ-01-K', _t1Check),
    stage('고2-수열-01', 'compute', _c, '일반항 · 합 · Sₙ과 aₙ · 사이에 수 넣기', 45, 'H2-SQ-01-C', _t1Calc),
    stage('고2-수열-01', 'compute2', _c, '합의 최댓값 · 부호가 바뀌는 항 · 등차중항 활용 · 절댓값의 합', 60, 'H2-SQ-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 등비수열 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('수열 3, 6, 12, 24, …은 공비가 2인 등비수열이다.', true, '이웃한 두 항의 비가 늘 {6/3} = 2라서 공비가 2인 등비수열이에요.'),
  ('수열 1, 3, 5, 7, …은 등비수열이다.', false, '이웃한 두 항의 비가 3, {5/3}, …으로 일정하지 않아요. 차가 2로 일정한 등차수열이에요.'),
  ('첫째항이 a, 공비가 r인 등비수열 {aₙ}의 일반항은 aₙ = arⁿ이다.', false, 'a₁ = a에 r를 (n − 1)번 곱해야 aₙ이에요. 그래서 aₙ = ar^{n−1}이에요.'),
  ('첫째항이 a, 공비가 r인 등비수열 {aₙ}의 일반항은 aₙ = ar^{n−1}이다.', true, 'a₂ = ar, a₃ = ar², …처럼 제n항까지 r를 (n − 1)번 곱해요.'),
  ('0이 아닌 세 수 a, b, c가 이 순서대로 등비수열을 이루면 b² = ac이다.', true, '{b/a} = {c/b}라서 b² = ac예요. 이때 b를 a와 c의 등비중항이라고 해요.'),
  ('세 수 4, x, 9가 이 순서대로 등비수열을 이루면 x = 6이다.', false, 'x² = 4 × 9 = 36이라 x = 6 또는 x = −6이에요. x = 6만은 아니에요.'),
  ('등비수열 {aₙ}에서 a₂a₈ = a₅²이다.', true, '첨자의 합이 2 + 8 = 5 + 5로 같아요. a₂a₈ = a²r^{1+7} = (ar⁴)²이에요.'),
  ('등비수열 {aₙ}에서 a₂ + a₈ = 2a₅이다.', false, '등비수열에서는 곱이 a₅²이에요. 예를 들어 aₙ = 2^{n−1}이면 a₂ + a₈ = 130, 2a₅ = 32예요.'),
  ('첫째항이 2, 공비가 3인 등비수열의 제4항은 54이다.', true, '2 × 3³ = 54예요.'),
  ('공비가 1인 등비수열의 첫째항부터 제n항까지의 합은 na이다. (단, a는 첫째항이다.)', true, '모든 항이 a라서 n개를 더하면 na예요.'),
  ('공비가 r (r ≠ 1)인 등비수열의 첫째항부터 제n항까지의 합은 {a(rⁿ − 1)/r − 1}이다. (단, a는 첫째항이다.)', true, 'Sₙ − rSₙ을 하면 가운데 항이 모두 지워져 (1 − r)Sₙ = a(1 − rⁿ)이에요.'),
  ('1 + 2 + 2² + … + 2⁹ = 2¹⁰ − 1이다.', true, '첫째항 1, 공비 2, 항 10개의 합이라 {2¹⁰ − 1/2 − 1} = 2¹⁰ − 1이에요.'),
  ('1 + 3 + 3² + 3³ = 3⁴ − 1이다.', false, '{3⁴ − 1/3 − 1} = 40이에요. 3⁴ − 1 = 80은 공비에서 1을 뺀 2로 나누지 않은 값이에요.'),
  ('공비가 음수인 등비수열은 항의 부호가 번갈아 바뀐다.', true, '음수를 곱할 때마다 부호가 바뀌어요.'),
  ('공비가 r인 등비수열 {aₙ}에 대하여 수열 {a₂ₙ}의 공비는 r²이다.', true, 'a₂ₙ₊₂ ÷ a₂ₙ = r²이에요. 한 칸 건너뛸 때마다 r를 두 번 곱해요.'),
  ('Sₙ = 2ⁿ − 1인 수열 {aₙ}은 첫째항부터 등비수열이다.', true, 'a₁ = S₁ = 1, n ≥ 2이면 aₙ = 2ⁿ − 2^{n−1} = 2^{n−1}이라 a₁도 맞아요. 공비가 2인 등비수열이에요.'),
  ('Sₙ = 3ⁿ + 1인 수열 {aₙ}은 첫째항부터 등비수열이다.', false, 'a₁ = S₁ = 4, a₂ = 6, a₃ = 18이에요. {a₂/a₁} ≠ {a₃/a₂}라서 첫째항부터는 등비수열이 아니에요.'),
  ('원금 a원을 연이율 r의 복리로 n년 동안 맡기면 원리합계는 a(1 + r)ⁿ원이다.', true, '복리는 해마다 (1 + r)배가 돼요. n년이면 (1 + r)을 n번 곱해요.'),
  ('원금 a원을 연이율 r의 단리로 n년 동안 맡기면 원리합계는 a(1 + r)ⁿ원이다.', false, '단리는 이자가 원금에만 붙어요. 원리합계는 a(1 + nr)원으로 등차수열이에요.'),
  ('정삼각형의 각 변의 중점을 이어 새 정삼각형을 만드는 일을 되풀이하면 정삼각형의 둘레의 길이는 공비가 {1/2}인 등비수열을 이룬다.', true, '중점을 이은 선분은 마주 보는 변의 {1/2}이에요. 그래서 둘레도 매번 {1/2}배가 돼요.'),
];

/// O/X: 첫째항 a, 공비 r일 때 제k항.
ElemProblem _geTermOx(Random r) {
  final a = nz(r, -3, 5), q = pick(r, const [2, 3, -2, -3]), k = rnd(r, 3, q.abs() == 2 ? 8 : 6);
  final v = geTerm(a, q, k);
  final truth = r.nextBool();
  final shown = truth ? v : geTerm(a, q, k + 1);
  return h1Ox('첫째항이 ${numText(a)}, 공비가 ${numText(q)}인 등비수열 {aₙ}에서 ${tm(k)} = ${numText(shown)}이다.', truth,
      '${tm(k)} = ${numText(a)} × ${par(q)}${sup(k - 1)} = ${qyo(numText(v))}. r는 (n − 1)번 곱해요.');
}

/// 일반항 고르기.
ElemProblem _geGeneralChoice(Random r) {
  final a = pick(r, const [2, 3, 5, 4, -2, -3]), q = pick(r, const [2, 3, 5, -2, -3]);
  if (a == q) return _geGeneralChoice(r);
  String g(int c, int base, String e) => 'aₙ = ${c == 1 ? '' : c == -1 ? '−' : '${numText(c)} × '}${baseOf(base)}^{$e}';
  final good = g(a, q, 'n−1');
  final wrong = [g(a, q, 'n'), g(q, a, 'n−1'), g(a, q, 'n+1'), g(a, -q, 'n−1'), g(-a, q, 'n−1'), g(a * q, q, 'n')];
  return h1Choice(r, '첫째항이 ${numText(a)}이고 공비가 ${numText(q)}인 등비수열 {aₙ}의 일반항은?', good, [for (final w in wrong) if (w != good) w],
      'aₙ = ar^{n−1}에 a = ${numText(a)}, r = ${qeul(numText(q))} 넣으면 ${qyo(good.substring(5))}. 공비는 (n − 1)번 곱해요.');
}

/// 등비중항(양수).
ElemProblem _geMidChoice(Random r) {
  final x = rnd(r, 2, 12);
  final ds = [for (var d = 1; d < x; d++) if ((x * x) % d == 0 && d != x) d];
  final a = pick(r, ds), b = x * x ~/ a;
  return sqChoice(r, '세 양수 ${numText(a)}, x, ${qga(numText(b))} 이 순서대로 등비수열을 이룰 때, x의 값은?', x, [(a + b) ~/ 2, a * b, x * 2],
      'x는 두 수의 등비중항이라 x² = $a × $b = ${qyo('${x * x}')}. x > 0이라 x = ${qyo('$x')}.');
}

/// 등비수열의 합(정수).
ElemProblem _geSumChoice(Random r) {
  final a = pick(r, const [1, 2, 3, 5, -1, -2]), q = pick(r, const [2, 3, -2]), n = rnd(r, 3, q == 3 ? 6 : 8);
  final s = geSum(a, q, n);
  return sqChoice(r, '첫째항이 ${numText(a)}, 공비가 ${numText(q)}인 등비수열의 첫째항부터 제$n항까지의 합은?', s, [geSum(a, q, n + 1), geSum(a, q, n - 1), geTerm(a, q, n + 1) - a],
      'Sₙ = {a(rⁿ − 1)/r − 1} = {${numText(a)}(${par(q)}${sup(n)} − 1)/${par(q)} − 1} = ${qyo(numText(s))}.');
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _geTermOx(r),
      2 => _geGeneralChoice(r),
      3 => _geMidChoice(r),
      _ => _geSumChoice(r),
    };

/// 원리합계 표: (연이율 %, 해 수, (1 + r)ⁿ의 근삿값 글, 근삿값 분자, 분모).
const List<(int, int, String, int, int)> _rates = [
  (10, 10, '2.6', 26, 10),
  (5, 10, '1.6', 16, 10),
  (2, 10, '1.22', 122, 100),
  (4, 18, '2.0', 2, 1),
  (8, 9, '2.0', 2, 1),
  (5, 15, '2.1', 21, 10),
];

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -4, 6), q = pick(r, const [2, 3, -2]);
      final (p, s0) = twoDistinct(r, 1, 5);
      final t = s0 + rnd(r, 1, 2);
      final ap = geTerm(a, q, p), as0 = geTerm(a, q, s0), v = geTerm(a, q, t);
      final pos = q > 0 && a > 0;
      final lead = pos ? '모든 항이 양수인 등비수열 {aₙ}' : '공비가 ${q > 0 ? '양수' : '음수'}인 등비수열 {aₙ}';
      final e = s0 - p;
      return signedQ(r, '$lead에서 ${tm(p)} = ${numText(ap)}, ${tm(s0)} = ${numText(as0)}일 때, ${tm(t)}의 값은?', v,
          '공비를 r라 하면 r${sup(e)} = {${tm(s0)}/${tm(p)}} = ${qyo(numText(powInt(q, e)))}. ${e.isEven ? '${pos ? 'r > 0' : (q > 0 ? 'r > 0' : 'r < 0')}이라 ' : ''}r = ${qyo(numText(q))}. ${tm(t)} = ${tm(s0)} × ${par(q)}${sup(t - s0)} = ${qyo(numText(v))}.'
              .replaceAll(sup(1), ''));
    case 1:
      final a = pick(r, const [1, 2, 3, 4, 5]), q = pick(r, const [2, 3]), n = rnd(r, 4, q == 2 ? 9 : 6);
      final s = geSum(a, q, n);
      return numQ('첫째항이 $a, 공비가 $q인 등비수열의 첫째항부터 제$n항까지의 합은?', s,
          'Sₙ = {a(rⁿ − 1)/r − 1}이에요. {$a($q${sup(n)} − 1)/$q − 1} = ${qyo('$s')}.');
    case 2:
      final b = pick(r, const [2, 3]), c = rnd(r, -4, 4), k = rnd(r, 2, b == 2 ? 7 : 5);
      final ak = powInt(b, k) - powInt(b, k - 1);
      final a1 = b + c;
      if (c == -1 || c == 0 || r.nextBool()) {
        return numQ('첫째항부터 제n항까지의 합이 Sₙ = $b${'ⁿ'}${_plus(c).replaceFirst(' + 0', '')}인 수열 {aₙ}에서 ${tm(k)}의 값은?'.replaceAll(' − 0', ''), ak,
            'n ≥ 2이면 aₙ = Sₙ − Sₙ₋₁ = $b${'ⁿ'} − $b^{n−1} = ${qyo(b == 2 ? '2^{n−1}' : '2 × 3^{n−1}')}. ${tm(k)} = ${qyo('$ak')}.');
      }
      return numQ('첫째항부터 제n항까지의 합이 Sₙ = $b${'ⁿ'}${_plus(c)}인 수열 {aₙ}에서 a₁ + ${tm(k)}의 값은?', a1 + ak,
          'a₁ = S₁ = $b${_plus(c)} = ${qyo(numText(a1))}. n ≥ 2이면 aₙ = $b${'ⁿ'} − $b^{n−1}이라 ${tm(k)} = ${qyo('$ak')}. 합은 ${qyo('${a1 + ak}')}.');
    default:
      final (pct, n, approx, an, ad) = pick(r, _rates);
      final begin = r.nextBool();
      // 매년 말: P × ((1 + r)ⁿ − 1)/r, 매년 초: × (1 + r).
      final base = Fr(an, ad) - fi(1);
      for (final p in [10, 20, 30, 50, 100, 200]) {
        final endV = fi(p) * base / Fr(pct, 100);
        final v = begin ? endV * Fr(100 + pct, 100) : endV;
        if (!v.isInt) continue;
        return numQ('연이율 $pct%, 1년마다 복리로 매년 ${begin ? '초' : '말'}에 $p만 원씩 $n년 동안 적립할 때, $n년 말의 원리합계는 몇 만 원인가? (단, (1 + 0.${pct.toString().padLeft(2, '0')})${sup(n)} = ${qro(approx)} 계산한다.)'.replaceAll('0.10', '0.1'), v.n,
            '${begin ? '매년 초에 넣은 돈은 마지막 해 말까지 1년씩 더 이자가 붙어요. ' : ''}마지막에 넣은 돈부터 거꾸로 보면 첫째항 $p${begin ? ' × 1.${pct.toString().padLeft(2, '0')}' : ''}, 공비 1.${pct.toString().padLeft(2, '0')}인 등비수열 $n개의 합이에요. '
                    '{$p${begin ? ' × 1.${pct.toString().padLeft(2, '0')}' : ''} × ($approx − 1)/0.${pct.toString().padLeft(2, '0')}} = ${qyo('${v.n}')}.'
                .replaceAll('1.10', '1.1')
                .replaceAll('0.10}', '0.1}'));
      }
      return numQ('첫째항이 1, 공비가 2인 등비수열의 첫째항부터 제5항까지의 합은?', 31, '{2⁵ − 1/2 − 1} = 31이에요.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = pick(r, const [1, 2, 3, -1, -2]), q = pick(r, const [2, -2, 3]);
      final p = a * (1 + q + q * q);
      final q3 = q * q * q;
      final v = p * q3 * q3;
      return signedQ(r, '등비수열 {aₙ}에서 a₁ + a₂ + a₃ = ${numText(p)}, a₄ + a₅ + a₆ = ${numText(p * q3)}일 때, a₇ + a₈ + a₉의 값은?', v,
          'a₄ + a₅ + a₆ = r³(a₁ + a₂ + a₃)이라 r³ = ${qyo(numText(q3))}. a₇ + a₈ + a₉ = r³(a₄ + a₅ + a₆) = ${numText(q3)} × ${par(p * q3)} = ${qyo(numText(v))}.');
    case 1:
      final a = pick(r, const [1, 2, 3]), q = pick(r, const [2, 3]);
      final m = pick(r, q == 2 ? const [100, 200, 500, 1000] : const [100, 300, 1000, 2000]);
      var n = 1;
      while (geSum(a, q, n) <= m) {
        n++;
      }
      return numQ('첫째항이 $a, 공비가 $q인 등비수열의 첫째항부터 제n항까지의 합을 Sₙ이라 할 때, Sₙ > $m을 만족시키는 자연수 n의 최솟값은?'.replaceFirst('> $m을', '> ${qeul('$m')}'), n,
          'Sₙ = {$a($q${'ⁿ'} − 1)/$q − 1}이에요. ${sn(n - 1)} = ${geSum(a, q, n - 1)} ≤ ${qgo('$m')} ${sn(n)} = ${geSum(a, q, n)} > ${qira('$m')} n의 최솟값은 ${qyo('$n')}.');
    case 2:
      final a = pick(r, const [1, 2, -1]), q = pick(r, const [2, 3, -2]), n = rnd(r, 3, q.abs() == 3 ? 4 : 5);
      var s = 0;
      for (var k = 1; k <= n; k++) {
        s += geTerm(a, q, k) * geTerm(a, q, k + 1);
      }
      return signedQ(r, '첫째항이 ${numText(a)}, 공비가 ${numText(q)}인 등비수열 {aₙ}에 대하여 ${sigma(1, n, 'aₖaₖ₊₁')}의 값은?', s,
          'aₖaₖ₊₁ = ${numText(a * a * q)} × ${par(q * q)}^{k−1}이라 첫째항 ${numText(a * a * q)}, 공비 ${q * q}인 등비수열의 합이에요. '
          '{${numText(a * a * q)}(${q * q}${sup(n)} − 1)/${q * q} − 1} = ${qyo(numText(s))}.'.replaceAll('{−', '−{'));
    default:
      final tri = r.nextBool();
      final n = rnd(r, 3, 6);
      if (tri) {
        final l = pick(r, const [16, 32, 64, 8]);
        final perim = Fr(3 * l) * (fi(1) - frPow(Fr(1, 2), n)) / Fr(1, 2);
        return frOrSigned(r, '한 변의 길이가 $l인 정삼각형에서 시작하여, 각 변의 중점을 이어 새 정삼각형을 만드는 일을 되풀이한다. 처음 정삼각형을 포함하여 $n번째 정삼각형까지의 둘레의 길이의 합은?', perim, _frWrong(perim),
            '둘레는 ${3 * l}에서 시작해 매번 {1/2}배가 돼요. 첫째항 ${3 * l}, 공비 {1/2}인 등비수열 $n개의 합이라 ${3 * l} × (1 − ({1/2})${sup(n)}) ÷ (1 − {1/2}) = ${qyo(perim.text)}.');
      }
      final l2 = pick(r, const [16, 32, 64, 36]);
      final area = fi(l2) * (fi(1) - frPow(Fr(1, 2), n)) / Fr(1, 2);
      return frOrSigned(r, '넓이가 $l2인 정사각형에서 시작하여, 각 변의 중점을 이어 새 정사각형을 만드는 일을 되풀이한다. 처음 정사각형을 포함하여 $n번째 정사각형까지의 넓이의 합은?', area, _frWrong(area),
          '중점을 이은 정사각형의 넓이는 처음의 {1/2}이에요. 첫째항 $l2, 공비 {1/2}인 등비수열 $n개의 합이라 $l2 × (1 − ({1/2})${sup(n)}) ÷ (1 − {1/2}) = ${qyo(area.text)}.');
  }
}

final ElemTree _h2Seq2 = manuscriptTree(
  id: '고2-수열-02',
  title: '등비수열',
  codes: _codes2,
  summary: '이웃한 두 항의 비가 일정한 수열이 등비수열이에요. 일반항은 aₙ = ar^{n−1}, 합은 r ≠ 1일 때 Sₙ = {a(rⁿ − 1)/r − 1}이고, '
      '복리 원리합계와 도형을 되풀이해 줄이는 문제가 대표적인 활용이에요.',
  stages: [
    stage('고2-수열-02', 'check', _check, '개념 이해', 25, 'H2-SQ-02-K', _t2Check),
    stage('고2-수열-02', 'compute', _c, '일반항 · 합 · Sₙ과 aₙ · 원리합계', 45, 'H2-SQ-02-C', _t2Calc),
    stage('고2-수열-02', 'compute2', _c, '묶음의 합 · 합이 넘는 순간 · 곱의 합 · 도형 되풀이', 60, 'H2-SQ-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 합의 기호 ∑와 거듭제곱의 합 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('∑_{k=1}{n}(aₖ + bₖ) = ∑_{k=1}{n} aₖ + ∑_{k=1}{n} bₖ이다.', true, '더하는 순서만 바꾼 것이라 합은 나눠 더할 수 있어요.'),
  ('∑_{k=1}{n} aₖbₖ = ∑_{k=1}{n} aₖ × ∑_{k=1}{n} bₖ이다.', false, 'n = 2이면 왼쪽은 a₁b₁ + a₂b₂, 오른쪽은 (a₁ + a₂)(b₁ + b₂)라서 a₁b₂ + a₂b₁만큼 달라요. 곱은 나눠 쓸 수 없어요.'),
  ('∑_{k=1}{n} caₖ = c∑_{k=1}{n} aₖ이다. (단, c는 상수이다.)', true, '모든 항에 공통인 c를 묶어 낼 수 있어요.'),
  ('∑_{k=1}{n} c = cn이다. (단, c는 상수이다.)', true, 'c를 n번 더하니까 cn이에요.'),
  ('∑_{k=1}{10} 2 = 2이다.', false, '2를 10번 더해요. ∑_{k=1}{10} 2 = 20이에요.'),
  ('∑_{k=1}{n} k = {n(n + 1)/2}이다.', true, '1 + 2 + … + n을 거꾸로 써서 더하면 (n + 1)이 n번 나와요. 그 절반이에요.'),
  ('∑_{k=1}{n} k² = {n(n + 1)(2n + 1)/6}이다.', true, '(k + 1)³ − k³ = 3k² + 3k + 1을 k = 1부터 n까지 더해 얻은 공식이에요.'),
  ('∑_{k=1}{n} k³ = ({n(n + 1)/2})²이다.', true, '세제곱의 합은 1부터 n까지의 합의 제곱이에요. 1³ + 2³ = 9 = 3²으로 확인할 수 있어요.'),
  ('∑_{k=1}{n} k² = ({n(n + 1)/2})²이다.', false, '그것은 세제곱의 합이에요. n = 2이면 1² + 2² = 5인데 3² = 9예요.'),
  ('∑_{k=1}{5} k = 15이다.', true, '1 + 2 + 3 + 4 + 5 = 15예요.'),
  ('∑_{k=1}{10} k² = 385이다.', true, '{10 × 11 × 21/6} = 385예요.'),
  ('∑_{k=1}{10} k³ = 3025이다.', true, '({10 × 11/2})² = 55² = 3025예요.'),
  ('∑_{k=1}{n} aₖ² = (∑_{k=1}{n} aₖ)²이다.', false, 'n = 2, a₁ = a₂ = 1이면 왼쪽은 2, 오른쪽은 4예요.'),
  ('∑_{k=1}{n} aₖ = ∑_{i=1}{n} aᵢ이다.', true, 'k, i는 자리만 나타내는 문자라 무엇으로 바꿔 써도 합은 같아요.'),
  ('∑_{k=3}{10} aₖ = ∑_{k=1}{10} aₖ − ∑_{k=1}{2} aₖ이다.', true, 'a₁부터 a₁₀까지의 합에서 a₁, a₂를 빼면 a₃부터 a₁₀까지의 합이에요.'),
  ('∑_{k=3}{10} aₖ = ∑_{k=1}{10} aₖ − ∑_{k=1}{3} aₖ이다.', false, '∑_{k=1}{3} aₖ를 빼면 a₃까지 빠져요. a₁, a₂만 빼야 해요.'),
  ('1 + 3 + 5 + … + 19 = ∑_{k=1}{10}(2k − 1)이다.', true, '제k항이 2k − 1이고 2k − 1 = 19이면 k = 10이에요.'),
  ('∑_{k=1}{n}(2k − 1) = n²이다.', true, '2 × {n(n + 1)/2} − n = n²이에요.'),
  ('∑_{k=1}{n}(aₖ + 1) = ∑_{k=1}{n} aₖ + 1이다.', false, '1을 n번 더하니까 ∑_{k=1}{n} aₖ + n이에요.'),
  ('∑_{k=1}{4} 3 × 2ᵏ = 90이다.', true, '3(2 + 4 + 8 + 16) = 90이에요.'),
];

/// 일차식 pk + q의 합.
int _linSum(int p, int q, int lo, int hi) {
  var s = 0;
  for (var k = lo; k <= hi; k++) {
    s += p * k + q;
  }
  return s;
}

/// O/X: ∑(pk + q)의 값.
ElemProblem _sigmaLinOx(Random r) {
  final p = nz(r, -3, 4), q = rnd(r, -5, 5), n = rnd(r, 4, 15);
  final v = _linSum(p, q, 1, n);
  final truth = r.nextBool();
  final shown = truth ? v : v + pick(r, [q == 0 ? 1 : q, -p, p * n]) * (q == 0 ? 1 : 1);
  if (!truth && shown == v) return _sigmaLinOx(r);
  return h1Ox('${sigma(1, n, ln(p, q, 'k'))} = ${numText(shown)}이다.', truth,
      '${numText(p)} × {$n × ${n + 1}/2}${q == 0 ? '' : '${_plus(q)} × $n'} = ${qyo(numText(v))}. 상수 q는 n번 더해요.'.replaceFirst('1 × {', '{').replaceFirst('−1 × {', '−{'));
}

/// 수열의 합을 ∑로 나타내기.
ElemProblem _sigmaWriteChoice(Random r) {
  final d = rnd(r, 2, 5), c = rnd(r, -2, 3), n = rnd(r, 6, 15);
  final first = d + c, last = d * n + c;
  final body = ln(d, c, 'k');
  final good = sigma(1, n, body);
  final wrong = [
    sigma(1, n - 1, body),
    sigma(1, n + 1, body),
    sigma(1, n, ln(d, c + d, 'k')),
    sigma(1, n, ln(d, c - d, 'k')),
    if (c != 0) sigma(0, n, body),
    sigma(1, n, ln(d + 1, c, 'k')),
  ];
  return h1Choice(r, '$first + ${first + d} + ${first + 2 * d} + … + ${qeul('$last')} 합의 기호 ∑를 써서 나타낸 것은?', good, wrong,
      '제k항은 ${qyo(body)}. $body = $last에서 k = ${qira('$n')} ${qyo(good)}.');
}

/// 선형 성질.
ElemProblem _sigmaLinearChoice(Random r) {
  final n = rnd(r, 5, 20);
  final a = rnd(r, -10, 30), b = rnd(r, -10, 30);
  final p = nz(r, -3, 4), q = nz(r, -3, 3), c = rnd(r, -3, 3);
  final v = p * a - q * b + c * n;
  final body = '${coefOf(p, 'aₖ')}${q > 0 ? ' − ${coefOf(q, 'bₖ')}' : ' + ${coefOf(-q, 'bₖ')}'}${c == 0 ? '' : _plus(c)}';
  return sqChoice(r, '${sigma(1, n, 'aₖ')} = ${numText(a)}, ${sigma(1, n, 'bₖ')} = ${numText(b)}일 때, ${sigma(1, n, body)}의 값은?', v, [p * a - q * b + c, p * a + q * b + c * n],
      '합은 나눠 쓰고 상수는 밖으로 꺼내요. ${numText(p)} × ${par(a)} − ${par(q)} × ${par(b)}${c == 0 ? '' : '${_plus(c)} × $n'} = ${qyo(numText(v))}. 상수는 $n번 더해요.');
}

/// ∑k² · ∑k³ 값.
ElemProblem _powSumChoice(Random r) {
  final n = rnd(r, 4, 12);
  if (r.nextBool()) {
    return sqChoice(r, '${sigma(1, n, 'k²')}의 값은?', sum2(n), [sum3(n), sum1(n) * n, sum2(n + 1), sum2(n - 1)],
        '{n(n + 1)(2n + 1)/6}에 n = ${qeul('$n')} 넣으면 {$n × ${n + 1} × ${2 * n + 1}/6} = ${qyo('${sum2(n)}')}.');
  }
  return sqChoice(r, '${sigma(1, n, 'k³')}의 값은?', sum3(n), [sum2(n), sum3(n + 1), sum3(n - 1), sum1(n) * 3],
      '({n(n + 1)/2})²에 n = ${qeul('$n')} 넣으면 ${sum1(n)}² = ${qyo('${sum3(n)}')}.');
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _sigmaLinOx(r),
      2 => _sigmaWriteChoice(r),
      3 => _sigmaLinearChoice(r),
      _ => _powSumChoice(r),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 5, 15), a = rnd(r, -10, 20), b = rnd(r, 10, 60), c = nz(r, -3, 3);
      final v = b + 2 * c * a + c * c * n;
      return signedQ(r, '${sigma(1, n, 'aₖ')} = ${numText(a)}, ${sigma(1, n, 'aₖ²')} = $b일 때, ${sigma(1, n, '(aₖ${_plus(c)})²')}의 값은?', v,
          '(aₖ${_plus(c)})² = aₖ²${_plus(2 * c)}aₖ + ${qira('${c * c}')} $b${_plus(2 * c)} × ${par(a)}${_times(c * c, n)} = ${qyo(numText(v))}.'.replaceAll('+ 1aₖ', '+ aₖ').replaceAll('− 1aₖ', '− aₖ'));
    case 1:
      final p = nz(r, -2, 3), q = rnd(r, -4, 4), c = rnd(r, -5, 5), n = rnd(r, 4, 12);
      final v = p * sum2(n) + q * sum1(n) + c * n;
      return signedQ(r, '${sigma(1, n, pn([p, q, c], 'k'))}의 값은?', v,
          '${sigma(1, n, 'k²')} = ${qgo('${sum2(n)}')} ${sigma(1, n, 'k')} = ${qira('${sum1(n)}')} '
              '${'${_times(p, sum2(n))}${q == 0 ? '' : _times(q, sum1(n))}${c == 0 ? '' : _times(c, n)}'.replaceFirst(RegExp(r'^ \+ '), '').replaceFirst(RegExp(r'^ − '), '−')} = ${qyo(numText(v))}.');
    case 2:
      final lo = rnd(r, 3, 8), hi = lo + rnd(r, 3, 8);
      final sq = r.nextBool();
      final v = sq ? sum2(hi) - sum2(lo - 1) : sum3(hi) - sum3(lo - 1);
      final e = sq ? 'k²' : 'k³';
      return numQ('${sigma(lo, hi, e)}의 값은?', v,
          '${sigma(1, hi, e)} − ${sigma(1, lo - 1, e)} = ${sq ? sum2(hi) : sum3(hi)} − ${sq ? sum2(lo - 1) : sum3(lo - 1)} = ${qyo('$v')}. 빼는 쪽의 위끝은 ${qyo('${lo - 1}')}.');
    default:
      final a = rnd(r, -3, 4), b = rnd(r, -3, 4), n = rnd(r, 4, 12);
      var v = 0;
      for (var k = 1; k <= n; k++) {
        v += (k + a) * (k + b);
      }
      String f(int c) => c == 0 ? 'k' : '(${lin(1, c, 'k')})';
      final body = a == b ? (a == 0 ? 'k²' : '${f(a)}²') : (b == 0 ? '${f(b)}${f(a)}' : '${f(a)}${f(b)}');
      return signedQ(r, '${sigma(1, n, body)}의 값은?', v,
          '전개하면 ${pn([1, a + b, a * b], 'k')}${a * b == 0 ? (a + b == 0 ? '이에요' : '예요') : (sqBatchim(numText(a * b)) ? '이에요' : '예요')}. ${sum2(n)}${a + b == 0 ? '' : '${_plus(a + b)} × ${sum1(n)}'}${a * b == 0 ? '' : '${_plus(a * b)} × $n'} = ${qyo(numText(v))}.'
              .replaceAll(' + 1 × ', ' + ').replaceAll(' − 1 × ', ' − '));
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 4, 12);
      var v = 0;
      for (var k = 1; k <= n; k++) {
        v += sum1(k);
      }
      return numQ('${sigma(1, n, '(${sigma(1, 'k', 'j', 'j')})')}의 값은?', v,
          '안쪽부터 계산해요. ${sigma(1, 'k', 'j', 'j')} = {k(k + 1)/2}이라 {1/2}(${sigma(1, n, 'k²')} + ${sigma(1, n, 'k')}) = {1/2}(${sum2(n)} + ${sum1(n)}) = ${qyo('$v')}.');
    case 1:
      final p = nz(r, -2, 3), q = rnd(r, -4, 4), n = rnd(r, 3, 10);
      var v = 0;
      for (var k = 1; k <= n; k++) {
        v += p * (4 * k - 1) + q;
      }
      return signedQ(r, '수열 {aₙ}에 대하여 ${sigma(1, 'n', 'aₖ')} = ${pn([p, q, 0])}일 때, ${sigma(1, n, 'a₂ₖ')}의 값은?', v,
          'a₁ = S₁ = ${numText(p + q)}, n ≥ 2이면 aₙ = Sₙ − Sₙ₋₁ = ${qyo(ln(2 * p, q - p))}. n = 1에도 맞아서 a₂ₖ = ${qyo(ln(4 * p, q - p, 'k'))}. '
          '${sigma(1, n, ln(4 * p, q - p, 'k'))} = ${qyo(numText(v))}.');
    case 2:
      final n = rnd(r, 5, 12);
      final v = n * (n + 1) * (n + 2) ~/ 6;
      return numQ('1 × $n + 2 × ${n - 1} + 3 × ${n - 2} + … + $n × 1의 값은?', v,
          '제k항은 k(${n + 1} − k)예요. ${n + 1}${sigma(1, n, 'k')} − ${sigma(1, n, 'k²')} = ${n + 1} × ${sum1(n)} − ${sum2(n)} = ${qyo('$v')}.');
    default:
      if (r.nextBool()) {
        final n = rnd(r, 4, 10);
        var v = 0;
        for (var k = 1; k <= n; k++) {
          v += (2 * k - 1) * (2 * k - 1);
        }
        return numQ('1² + 3² + 5² + … + ${2 * n - 1}²의 값은?', v,
            '제k항은 (2k − 1)²이고 ${2 * n - 1} = 2k − 1에서 항은 $n개예요. ${sigma(1, n, '(4k² − 4k + 1)')} = 4 × ${sum2(n)} − 4 × ${sum1(n)} + $n = ${qyo('$v')}.');
      }
      final m = rnd(r, 3, 8);
      final v = m * (2 * m + 1);
      return numQ('${sigma(1, 2 * m, '(−1)ᵏk²')}의 값은?', v,
          '이웃한 두 항씩 묶으면 −(2j − 1)² + (2j)² = 4j − 1이에요. ${sigma(1, m, '(4j − 1)', 'j')} = 4 × ${sum1(m)} − $m = ${qyo('$v')}.');
  }
}

final ElemTree _h2Seq3 = manuscriptTree(
  id: '고2-수열-03',
  title: '합의 기호 ∑와 거듭제곱의 합',
  codes: _codes3,
  summary: '∑_{k=1}{n} aₖ는 a₁부터 aₙ까지의 합이에요. 합 · 차와 상수배는 나눠 쓸 수 있지만 곱 · 몫은 나눠 쓸 수 없어요. '
      '${sigma(1, 'n', 'k')} = {n(n + 1)/2}, ${sigma(1, 'n', 'k²')} = {n(n + 1)(2n + 1)/6}, ${sigma(1, 'n', 'k³')} = ({n(n + 1)/2})²을 써요.',
  stages: [
    stage('고2-수열-03', 'check', _check, '개념 이해', 25, 'H2-SQ-03-K', _t3Check),
    stage('고2-수열-03', 'compute', _c, '∑의 성질 · 거듭제곱의 합 · 아래끝이 1이 아닌 합', 50, 'H2-SQ-03-C', _t3Calc),
    stage('고2-수열-03', 'compute2', _c, '겹친 ∑ · Sₙ으로 주어진 합 · 곱의 꼴 · 부호가 바뀌는 합', 70, 'H2-SQ-03-D', _t3Deep),
  ],
);

// ───────────────────────── 04 여러 가지 수열의 합 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('{1/k(k + 1)} = {1/k} − {1/k + 1}이다.', true, '{1/k} − {1/k + 1} = {(k + 1) − k/k(k + 1)} = {1/k(k + 1)}이에요.'),
  ('{1/k(k + 2)} = {1/k} − {1/k + 2}이다.', false, '{1/k} − {1/k + 2} = {2/k(k + 2)}라서 {1/2}을 곱해야 해요. {1/k(k + 2)} = {1/2}({1/k} − {1/k + 2})예요.'),
  ('{1/k(k + 2)} = {1/2}({1/k} − {1/k + 2})이다.', true, '두 분모의 차가 2라서 앞에 {1/2}을 곱해요.'),
  ('∑_{k=1}{n} {1/k(k + 1)} = {n/n + 1}이다.', true, '(1 − {1/2}) + ({1/2} − {1/3}) + … + ({1/n} − {1/n + 1})에서 가운데가 지워져 1 − {1/n + 1} = {n/n + 1}이에요.'),
  ('∑_{k=1}{n} {1/k(k + 1)} = {1/n + 1}이다.', false, '남는 항은 1과 −{1/n + 1}이에요. 합은 {n/n + 1}이에요.'),
  ('∑_{k=1}{9} {1/k(k + 1)} = {9/10}이다.', true, '1 − {1/10} = {9/10}이에요.'),
  ('{1/√{k + 1} + √{k}} = √{k + 1} − √{k}이다.', true, '분모와 분자에 √{k + 1} − √{k}를 곱하면 분모가 (k + 1) − k = 1이 돼요.'),
  ('∑_{k=1}{99} {1/√{k + 1} + √{k}} = 9이다.', true, '(√{2} − 1) + (√{3} − √{2}) + … + (√{100} − √{99}) = 10 − 1 = 9예요.'),
  ('∑_{k=1}{8} {1/√{k + 1} + √{k}} = 3이다.', false, '√{9} − √{1} = 3 − 1 = 2예요. 처음 항 −√{1}을 빠뜨리면 안 돼요.'),
  ('{1/√{k + 2} + √{k}} = √{k + 2} − √{k}이다.', false, '유리화하면 분모가 (k + 2) − k = 2라서 {√{k + 2} − √{k}/2}예요.'),
  ('{1/1 × 3} + {1/3 × 5} + {1/5 × 7} = {3/7}이다.', true, '{1/2}(1 − {1/3} + {1/3} − {1/5} + {1/5} − {1/7}) = {1/2}(1 − {1/7}) = {3/7}이에요.'),
  ('{1/1 × 2} + {1/2 × 3} + {1/3 × 4} = {3/4}이다.', true, '1 − {1/4} = {3/4}이에요.'),
  ('수열 1, 1, 2, 1, 2, 3, 1, 2, 3, 4, …의 제10항은 4이다.', true, '(1), (1, 2), (1, 2, 3), (1, 2, 3, 4)로 묶으면 제10항은 넷째 묶음의 마지막 수 4예요.'),
  ('수열 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, …의 제11항은 4이다.', false, '4까지 1 + 2 + 3 + 4 = 10개라서 제11항은 5예요.'),
  ('홀수를 (1), (3, 5), (7, 9, 11), …처럼 n번째 묶음에 n개씩 묶으면 n번째 묶음의 수의 합은 n³이다.', true, '1 = 1³, 3 + 5 = 8 = 2³, 7 + 9 + 11 = 27 = 3³이에요. 일반적으로도 n³이에요.'),
  ('홀수를 (1), (3, 5), (7, 9, 11), …처럼 묶으면 넷째 묶음의 첫 수는 13이다.', true, '앞 묶음까지 1 + 2 + 3 = 6개의 홀수를 썼으니 일곱째 홀수 13부터예요.'),
  ('∑_{k=1}{n}({1/k} − {1/k + 1})을 계산하면 n개의 항이 모두 남는다.', false, '이웃한 항끼리 지워져 처음 1과 끝 −{1/n + 1}만 남아요.'),
  ('{1/(2k − 1)(2k + 1)} = {1/2}({1/2k − 1} − {1/2k + 1})이다.', true, '두 분모의 차가 2라서 {1/2}을 곱해요.'),
];

/// O/X: ∑ 1/k(k + 1)의 값.
ElemProblem _teleOx(Random r) {
  final n = rnd(r, 3, 30);
  final v = Fr(n, n + 1);
  final truth = r.nextBool();
  final shown = truth ? v : pick(r, [Fr(1, n + 1), Fr(n - 1, n), Fr(n + 1, n + 2)]);
  return h1Ox('${sigma(1, n, '{1/k(k + 1)}')} = ${shown.text}이다.', truth,
      '{1/k(k + 1)} = {1/k} − {1/k + 1}이라 이웃한 항이 지워져 1 − {1/${n + 1}} = ${qyo(v.text)}.');
}

/// 부분분수: {c/k(k + p)} = A({1/k} − {1/k + p})의 A.
ElemProblem _partialChoice(Random r) {
  final p = rnd(r, 2, 5), c = rnd(r, 1, 12);
  final a = Fr(c, p);
  return frChoice(r, '모든 자연수 k에 대하여 {$c/k(k + $p)} = A({1/k} − {1/k + $p})일 때, 상수 A의 값은?', a, [fi(c), Fr(c * p), Fr(p, c), Fr(1, p)],
      '{1/k} − {1/k + $p} = {$p/k(k + $p)}이라 A × $p = ${qyo('$c')}. A = ${qyo(a.text)}.');
}

/// 분모의 유리화로 지우는 합(정수 답).
ElemProblem _ratSumChoice(Random r) {
  final m = rnd(r, 3, 12);
  final n = m * m - 1;
  return sqChoice(r, '${sigma(1, n, '{1/√{k + 1} + √{k}}')}의 값은?', m - 1, [m, m + 1, n, m * m],
      '분모를 유리화하면 √{k + 1} − √{k}예요. 더하면 가운데가 지워져 √{${n + 1}} − 1 = $m − 1 = ${qyo('${m - 1}')}.');
}

/// 묶음으로 나눈 수열 1; 1, 2; 1, 2, 3; …의 제N항.
int _groupA(int idx) {
  var g = 1;
  while (idx > g) {
    idx -= g;
    g++;
  }
  return idx;
}

/// 1; 2, 2; 3, 3, 3; …의 제N항.
int _groupB(int idx) {
  var g = 1;
  while (idx > g) {
    idx -= g;
    g++;
  }
  return g;
}

ElemProblem _groupChoice(Random r) {
  final idx = rnd(r, 12, 60);
  if (r.nextBool()) {
    final v = _groupA(idx);
    return sqChoice(r, '수열 1, 1, 2, 1, 2, 3, 1, 2, 3, 4, …의 제$idx항은?', v, [v + 1, _groupB(idx)],
        '(1), (1, 2), (1, 2, 3), …처럼 m번째 묶음에 1부터 m까지 m개가 있어요. ${_groupWhy(idx)} 그 묶음의 ${_groupA(idx)}번째 수라 ${qyo('$v')}.');
  }
  final v = _groupB(idx);
  return sqChoice(r, '수열 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, …의 제$idx항은?', v, [v + 1, v - 1, _groupA(idx)],
      'm이 m번 나와요. ${_groupWhy(idx)} 그 묶음의 수는 ${qyo('$v')}.');
}

/// 제idx항이 몇 번째 묶음에 있는지 설명.
String _groupWhy(int idx) {
  final g = _groupB(idx);
  return '${g - 1}번째 묶음까지 ${sum1(g - 1)}개, $g번째 묶음까지 ${sum1(g)}개라서 제$idx항은 $g번째 묶음에 있어요.';
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _teleOx(r),
      2 => _partialChoice(r),
      3 => _ratSumChoice(r),
      _ => _groupChoice(r),
    };

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final p = rnd(r, 1, 3), n = rnd(r, 3, 20), c = rnd(r, 1, 6);
      var v = fi(0);
      for (var k = 1; k <= n; k++) {
        v = v + Fr(c, k * (k + p));
      }
      final body = '{$c/k(k + $p)}';
      final coef = Fr(c, p);
      final head = coef == fi(1) ? '' : coef.text;
      final tailTerms = [for (var j = 1; j <= p; j++) '{1/${n + j}}'].join(' + ');
      final headTerms = [for (var j = 1; j <= p; j++) j == 1 ? '1' : '{1/$j}'].join(' + ');
      final why = '{$c/k(k + $p)} = $head({1/k} − {1/k + $p})이라 이웃하지 않아도 $p칸 떨어진 항끼리 지워져요. '
          '남는 것은 $head($headTerms − ($tailTerms)) = ${qyo(v.text)}.';
      return frOrSigned(r, '${sigma(1, n, body)}의 값은?', v, _frWrong(v), why.replaceAll('(1 − ({1/${n + 1}}))', '(1 − {1/${n + 1}})'));
    case 1:
      final n = rnd(r, 3, 20);
      final v = Fr(n, 2 * n + 1);
      return frOrSigned(r, '${sigma(1, n, '{1/(2k − 1)(2k + 1)}')}의 값은?', v, _frWrong(v),
          '{1/(2k − 1)(2k + 1)} = {1/2}({1/2k − 1} − {1/2k + 1})이라 {1/2}(1 − {1/${2 * n + 1}}) = ${qyo(v.text)}.');
    case 2:
      final m = rnd(r, 3, 15);
      if (r.nextBool()) {
        final nn = m * m - 1;
        return numQ('수열 {aₙ}의 일반항이 aₙ = √{n} + √{n + 1}일 때, ${sigma(1, nn, '{1/aₖ}')}의 값은?', m - 1,
            '{1/aₖ} = √{k + 1} − √{k}예요. 더하면 √{${nn + 1}} − √{1} = ${qyo('${m - 1}')}.');
      }
      return numQ('${sigma(1, m * m - 1, '{1/√{k + 1} + √{k}}')}의 값은?', m - 1,
          '유리화하면 √{k + 1} − √{k}예요. 합은 √{${m * m}} − √{1} = ${qyo('${m - 1}')}.');
    default:
      final kind = r.nextInt(3);
      if (kind == 0) {
        final idx = rnd(r, 12, 60);
        var s = 0;
        for (var j = 1; j <= idx; j++) {
          s += _groupB(j);
        }
        return numQ('수열 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, …의 첫째항부터 제$idx항까지의 합은?', s,
            '${_groupWhy(idx)} 앞 묶음들의 합은 제곱의 합 공식으로, 마지막 묶음은 남은 항 수만 곱해요. 모두 더하면 ${qyo('$s')}.');
      }
      if (kind == 1) {
        final v = rnd(r, 5, 15);
        return numQ('수열 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, …에서 $v이 처음으로 나오는 항은 제몇 항인가?'.replaceFirst('$v이', qga('$v')), sum1(v - 1) + 1,
            '${v - 1}까지 1 + 2 + … + ${v - 1} = ${sum1(v - 1)}개의 항이 있어요. 그래서 $v은 제${sum1(v - 1) + 1}항에서 처음 나와요.'.replaceFirst('$v은', qeun('$v')));
      }
      final m = rnd(r, 4, 12);
      return numQ('홀수를 (1), (3, 5), (7, 9, 11), …과 같이 n번째 괄호에 n개씩 묶을 때, $m번째 괄호 안의 수의 합은?', m * m * m,
          '$m번째 괄호의 첫 수는 ${m * m - m + 1}이고 공차 2인 $m개의 합이에요. {$m(${m * m - m + 1} + ${m * m + m - 1})/2} = ${qyo('${m * m * m}')}.');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, 1, 5), d = rnd(r, 1, 4), n = rnd(r, 3, 15);
      var v = fi(0);
      for (var k = 1; k <= n; k++) {
        v = v + Fr(1, arTerm(a, d, k) * arTerm(a, d, k + 1));
      }
      return frOrSigned(r, '첫째항이 $a, 공차가 $d인 등차수열 {aₙ}에 대하여 ${sigma(1, n, '{1/aₖaₖ₊₁}')}의 값은?', v, _frWrong(v),
          '{1/aₖaₖ₊₁} = {1/$d}({1/aₖ} − {1/aₖ₊₁})이라 {1/$d}({1/a₁} − {1/${tm(n + 1)}}) = {1/$d}({1/$a} − {1/${arTerm(a, d, n + 1)}}) = ${qyo(v.text)}.'.replaceAll('{1/1}(', '('));
    case 1:
      final c = rnd(r, 1, 4), n = rnd(r, 4, 20);
      final v = Fr(n, c * (n + 1));
      return frOrSigned(r, '수열 {aₙ}의 첫째항부터 제n항까지의 합 Sₙ이 Sₙ = ${pn([c, c, 0])}일 때, ${sigma(1, n, '{1/Sₖ}')}의 값은?', v, _frWrong(v),
          'Sₖ = ${c == 1 ? '' : c}k(k + 1)이라 {1/Sₖ} = {1/$c}({1/k} − {1/k + 1})예요. 합은 {1/$c}(1 − {1/${n + 1}}) = ${qyo(v.text)}.'.replaceAll('{1/1}(', '('));
    case 2:
      while (true) {
        final s = rnd(r, 1, 4), d = rnd(r, 2, 5), t = s + d * rnd(r, 1, 3);
        final nn = (t * t - s * s) ~/ d;
        if ((t * t - s * s) % d != 0 || nn < 3 || nn > 60) continue;
        final c0 = s * s - d;
        return numQ('수열 {aₙ}의 일반항이 aₙ = ${ln(d, c0)}일 때, ${sigma(1, nn, '{1/√{aₖ} + √{aₖ₊₁}}')}의 값은?', (t - s) ~/ d,
            '유리화하면 {1/√{aₖ} + √{aₖ₊₁}} = {√{aₖ₊₁} − √{aₖ}/$d}예요(aₖ₊₁ − aₖ = $d). 합은 {√{${tm(nn + 1)}} − √{a₁}/$d} = {$t − $s/$d} = ${qyo('${(t - s) ~/ d}')}.');
      }
    default:
      final m = rnd(r, 3, 12);
      if (r.nextBool()) {
        return numQ('홀수를 (1), (3, 5), (7, 9, 11), …과 같이 n번째 괄호에 n개씩 묶을 때, $m번째 괄호의 첫 번째 수는?', m * m - m + 1,
            '${m - 1}번째 괄호까지 ${sum1(m - 1)}개의 홀수를 썼어요. 그래서 ${sum1(m - 1) + 1}번째 홀수 2 × ${sum1(m - 1) + 1} − 1 = ${qyo('${m * m - m + 1}')}.');
      }
      final idx = rnd(r, 15, 60);
      var s = 0;
      for (var j = 1; j <= idx; j++) {
        s += _groupA(j);
      }
      return numQ('수열 1, 1, 2, 1, 2, 3, 1, 2, 3, 4, …의 첫째항부터 제$idx항까지의 합은?', s,
          '${_groupWhy(idx)} k번째 묶음의 합은 {k(k + 1)/2}이에요. 앞 묶음들의 합에 마지막 묶음의 1부터 ${_groupA(idx)}까지의 합을 더하면 ${qyo('$s')}.');
  }
}

final ElemTree _h2Seq4 = manuscriptTree(
  id: '고2-수열-04',
  title: '여러 가지 수열의 합',
  codes: _codes4,
  summary: '분수 꼴은 부분분수로, 근호 꼴은 분모의 유리화로 나누면 이웃한 항끼리 지워져 처음과 끝만 남아요. '
      '규칙이 묶음으로 되풀이되는 수열은 묶음 단위로 개수와 합을 세요.',
  stages: [
    stage('고2-수열-04', 'check', _check, '개념 이해', 30, 'H2-SQ-04-K', _t4Check),
    stage('고2-수열-04', 'compute', _c, '부분분수 · 유리화로 지우기 · 묶음으로 나눈 수열', 50, 'H2-SQ-04-C', _t4Calc),
    stage('고2-수열-04', 'compute2', _c, '등차수열과 부분분수 · Sₙ과 부분분수 · 등차수열과 유리화 · 묶음의 합', 70, 'H2-SQ-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 수열의 귀납적 정의와 수학적 귀납법 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('모든 자연수 n에 대하여 aₙ₊₁ = aₙ + 3이고 a₁ = 2인 수열 {aₙ}은 공차가 3인 등차수열이다.', true, '이웃한 두 항의 차가 늘 3이라 등차수열이에요. aₙ = 3n − 1이에요.'),
  ('모든 자연수 n에 대하여 aₙ₊₁ = 2aₙ이고 a₁ = 1인 수열 {aₙ}의 일반항은 aₙ = 2ⁿ이다.', false, '공비가 2인 등비수열이라 aₙ = 2^{n−1}이에요. 2ⁿ은 n = 1일 때 2가 되어 a₁ = 1과 달라요.'),
  ('모든 자연수 n에 대하여 2aₙ₊₁ = aₙ + aₙ₊₂인 수열 {aₙ}은 등차수열이다.', true, 'aₙ₊₁ − aₙ = aₙ₊₂ − aₙ₊₁이 모든 n에서 성립하니 이웃한 차가 일정해요.'),
  ('모든 자연수 n에 대하여 aₙ₊₁² = aₙaₙ₊₂이고 모든 항이 0이 아닌 수열 {aₙ}은 늘 등차수열이다.', false, '이웃한 비가 일정한 등비수열이에요. 1, 2, 4, 8, …처럼 등차수열이 아닌 것도 있어요.'),
  ('수열을 귀납적으로 정의하려면 첫째항과 이웃한 항 사이의 관계식이 필요하다.', true, '첫째항이 있어야 관계식으로 둘째항, 셋째항, …을 차례로 정할 수 있어요.'),
  ('a₁ = 1이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ + n이면 a₄ = 8이다.', false, 'a₂ = 1 + 1 = 2, a₃ = 2 + 2 = 4, a₄ = 4 + 3 = 7이에요.'),
  ('a₁ = 1이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ + 2n이면 a₃ = 5이다.', false, 'a₂ = 1 + 2 = 3, a₃ = 3 + 4 = 7이에요.'),
  ('모든 자연수 n에 대하여 aₙ₊₁ − aₙ = f(n)이면 n ≥ 2일 때 aₙ = a₁ + ∑_{k=1}{n − 1} f(k)이다.', true, 'a₂ − a₁부터 aₙ − aₙ₋₁까지 (n − 1)개의 차를 더하면 aₙ − a₁이에요.'),
  ('모든 자연수 n에 대하여 aₙ₊₁ − aₙ = f(n)이면 aₙ = a₁ + ∑_{k=1}{n} f(k)이다.', false, '더하는 차는 (n − 1)개예요. 위끝은 n − 1이에요.'),
  ('a₁ = 1이고 모든 자연수 n에 대하여 aₙ₊₁ = {aₙ/aₙ + 1}이면 a₃ = {1/3}이다.', true, 'a₂ = {1/1 + 1} = {1/2}, a₃ = {1/2} ÷ ({1/2} + 1) = {1/3}이에요.'),
  ('a₁ = 1, a₂ = 2이고 모든 자연수 n에 대하여 aₙ₊₂ = aₙ₊₁ − aₙ이면 a₇ = a₁이다.', true, '1, 2, 1, −1, −2, −1, 1, …로 6개마다 되풀이돼요.'),
  ('수학적 귀납법에서는 n = 1일 때 성립함을 보이고, n = k일 때 성립한다고 가정하면 n = k + 1일 때도 성립함을 보인다.', true, '처음 하나가 성립하고 한 단계씩 이어지면 모든 자연수에서 성립해요.'),
  ('수학적 귀납법으로 증명할 때 n = 1일 때 성립함을 보이는 단계는 생략해도 된다.', false, '첫 단계가 없으면 이어질 출발점이 없어요. 예를 들어 「n = n + 1」도 다음 단계는 이어지지만 n = 1에서 거짓이에요.'),
  ('모든 자연수 n에 대하여 2ⁿ ≥ n + 1이다.', true, 'n = 1이면 2 ≥ 2이고, 2ᵏ ≥ k + 1이면 2ᵏ⁺¹ ≥ 2k + 2 ≥ k + 2라서 성립해요.'),
  ('모든 자연수 n에 대하여 n² ≥ 2ⁿ이다.', false, 'n = 5이면 25 < 32예요.'),
  ('모든 자연수 n에 대하여 n³ − n은 6의 배수이다.', true, 'n³ − n = (n − 1)n(n + 1)은 연속한 세 자연수의 곱이라 2와 3으로 나누어떨어져요.'),
  ('a₁ = 1이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ + 2이면 a₁₀ = 21이다.', false, '공차 2인 등차수열이라 a₁₀ = 1 + 9 × 2 = 19예요. 공차는 10번이 아니라 9번 더해요.'),
  ('a₁ = 2이고 모든 자연수 n에 대하여 aₙ₊₁ = 3aₙ이면 a₄ = 54이다.', true, '공비 3인 등비수열이라 a₄ = 2 × 3³ = 54예요.'),
  ('a₁ = 2이고 모든 자연수 n에 대하여 aₙ₊₁ = 3aₙ이면 a₄ = 162이다.', false, 'a₄ = 2 × 3³ = 54예요. 3을 네 번 곱하면 안 돼요.'),
  ('첫 도미노가 쓰러지고, 어느 도미노가 쓰러지면 바로 다음 도미노도 쓰러지면 모든 도미노가 쓰러진다는 생각이 수학적 귀납법의 원리이다.', true, 'n = 1(첫 도미노)과 n = k → n = k + 1(이어서 쓰러짐) 두 단계가 곧 수학적 귀납법이에요.'),
];

/// 등차 · 등비 관계식 O/X.
ElemProblem _recOx(Random r) {
  final truth = r.nextBool();
  if (r.nextBool()) {
    final a = rnd(r, -5, 10), d = nz(r, -4, 5), k = rnd(r, 5, 15);
    final v = arTerm(a, d, k);
    final shown = truth ? v : arTerm(a, d, k + 1);
    return h1Ox('a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ${_plus(d)}인 수열 {aₙ}에서 ${tm(k)} = ${numText(shown)}이다.', truth,
        '공차가 ${numText(d)}인 등차수열이라 ${tm(k)} = ${numText(a)} + ${k - 1} × ${par(d)} = ${qyo(numText(v))}.');
  }
  final a = pick(r, const [1, 2, 3, -1]), q = pick(r, const [2, 3, -2]), k = rnd(r, 3, 6);
  final v = geTerm(a, q, k);
  final shown = truth ? v : geTerm(a, q, k + 1);
  return h1Ox('a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = ${numText(q)}aₙ인 수열 {aₙ}에서 ${tm(k)} = ${numText(shown)}이다.', truth,
      '공비가 ${numText(q)}인 등비수열이라 ${tm(k)} = ${numText(a)} × ${par(q)}${sup(k - 1)} = ${qyo(numText(v))}.');
}

/// aₙ₊₁ = paₙ + q의 제5항.
ElemProblem _recLinChoice(Random r) {
  final p = pick(r, const [2, 3, -1, -2]), q = nz(r, -4, 4), a = rnd(r, -3, 4);
  final k = rnd(r, 4, 5);
  var v = a;
  final steps = <int>[a];
  for (var j = 1; j < k; j++) {
    v = p * v + q;
    steps.add(v);
  }
  return sqChoice(r, 'a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = ${coefOf(p, 'aₙ')}${_plus(q)}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v, [steps[k - 2], p * v + q],
      'n = 1, 2, …를 차례로 넣어요. ${[for (var j = 0; j < k; j++) '${tm(j + 1)} = ${numText(steps[j])}'].join(', ')}이라 ${tm(k)} = ${qyo(numText(v))}.');
}

/// 수학적 귀납법 빈칸: (항 글, 우변 글, (가) 정답, n = m일 때의 우변, 제k항 글, n = 1일 때의 값).
const List<(String, String, String, String, String, int)> _proofs = [
  ('(2k − 1)', 'n²', '2m + 1', 'm²', '2k − 1', 1),
  ('k', '{n(n + 1)/2}', 'm + 1', '{m(m + 1)/2}', 'k', 1),
  ('k²', '{n(n + 1)(2n + 1)/6}', '(m + 1)²', '{m(m + 1)(2m + 1)/6}', 'k²', 1),
  ('k³', '({n(n + 1)/2})²', '(m + 1)³', '({m(m + 1)/2})²', 'k³', 1),
  ('2^{k−1}', '2ⁿ − 1', '2ᵐ', '2ᵐ − 1', '2^{k−1}', 1),
  ('k(k + 1)', '{n(n + 1)(n + 2)/3}', '(m + 1)(m + 2)', '{m(m + 1)(m + 2)/3}', 'k(k + 1)', 2),
];

const List<String> _proofPool = ['m', '2m − 1', '2m + 1', 'm²', '(m + 1)²', 'm + 1', 'm + 2', '(m + 1)³', 'm³', '2ᵐ', '2^{m+1}', '2^{m−1}', '(m + 1)(m + 2)', 'm(m + 1)', '(m + 2)²'];

ElemProblem _proofBlank(Random r) {
  final (body, rhs, ans, rhsM, termText, one) = pick(r, _proofs);
  final left = sigma(1, 'n', body);
  final rhsM1 = _proofNext(rhs);
  final prompt = '다음은 모든 자연수 n에 대하여 $left = $rhs …… ㉠이 성립함을 수학적 귀납법으로 증명한 것이다.\n'
      '(i) n = 1일 때, (좌변) = $one, (우변) = $one이므로 ㉠이 성립한다.\n'
      '(ii) n = m일 때 ㉠이 성립한다고 가정하면 ${sigma(1, 'm', body)} = $rhsM이다. 양변에 (가)를 더하면 ${sigma(1, 'm + 1', body)} = $rhsM + (가) = $rhsM1이므로 n = m + 1일 때도 ㉠이 성립한다.\n'
      '(i), (ii)에 의하여 모든 자연수 n에 대하여 ㉠이 성립한다.\n(가)에 알맞은 식은?';
  return h1Choice(r, prompt, ans, [for (final w in [..._proofPool]..shuffle(r)) if (w != ans) w],
      'n = m + 1일 때의 왼쪽은 n = m일 때의 왼쪽에 제(m + 1)항을 더한 것이에요. 제k항 $termText에 k = m + 1을 넣으면 (가) = ${qyo(ans)}.');
}

/// 우변의 n을 m + 1로 바꾼 글.
String _proofNext(String rhs) => switch (rhs) {
      'n²' => '(m + 1)²',
      '{n(n + 1)/2}' => '{(m + 1)(m + 2)/2}',
      '{n(n + 1)(2n + 1)/6}' => '{(m + 1)(m + 2)(2m + 3)/6}',
      '({n(n + 1)/2})²' => '({(m + 1)(m + 2)/2})²',
      '2ⁿ − 1' => '2^{m+1} − 1',
      _ => '{(m + 1)(m + 2)(m + 3)/3}',
    };

/// aₙ₊₁ − aₙ = pn + q.
ElemProblem _recDiffChoice(Random r) {
  final p = rnd(r, 1, 3), q = rnd(r, -2, 3), a = rnd(r, -3, 5), k = rnd(r, 5, 10);
  final v = a + _linSum(p, q, 1, k - 1);
  return sqChoice(r, 'a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ − aₙ = ${ln(p, q)}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v, [a + _linSum(p, q, 1, k), v - a],
      '${tm(k)} = a₁ + ${sigma(1, k - 1, ln(p, q, 'k'))} = ${numText(a)} + ${par(_linSum(p, q, 1, k - 1))} = ${qyo(numText(v))}. 더하는 차는 ${k - 1}개예요.');
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _recOx(r),
      2 => _recLinChoice(r),
      3 => _proofBlank(r),
      _ => _recDiffChoice(r),
    };

/// 짝수이면 반으로, 홀수이면 c를 더하는 관계식.
int _halfOrAdd(int v, int c) => v.isEven ? v ~/ 2 : v + c;

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final p = rnd(r, 1, 4), q = rnd(r, -3, 4), a = rnd(r, -5, 10), k = rnd(r, 6, 15);
      final v = a + _linSum(p, q, 1, k - 1);
      return signedQ(r, 'a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ + ${ln(p, q)}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v,
          'aₙ₊₁ − aₙ = ${qira(ln(p, q))} ${tm(k)} = a₁ + ${sigma(1, k - 1, ln(p, q, 'k'))} = ${numText(a)} + ${par(_linSum(p, q, 1, k - 1))} = ${qyo(numText(v))}.');
    case 1:
      final p = pick(r, const [2, 3]), q = rnd(r, -2, 3), a = rnd(r, 1, 4), k = rnd(r, 4, p == 2 ? 8 : 6);
      var v = a;
      final st = <int>[a];
      for (var j = 1; j < k; j++) {
        v = p * v + q;
        st.add(v);
      }
      return signedQ(r, 'a₁ = $a이고 모든 자연수 n에 대하여 aₙ₊₁ = ${p}aₙ${_plus(q)}인 수열 {aₙ}에서 ${tm(k)}의 값은?'.replaceAll(' + 0', ''), v,
          '차례로 구하면 ${listYo(st)}. 그래서 ${tm(k)} = ${qyo(numText(v))}.');
    case 2:
      final c = pick(r, const [1, 3, 5, 7]), a = rnd(r, 3, 30), k = rnd(r, 5, 10);
      final st = <int>[a];
      for (var j = 1; j < k; j++) {
        st.add(_halfOrAdd(st.last, c));
      }
      final def = 'aₙ₊₁ = cases{{aₙ/2} | aₙ이 짝수인 경우 ; aₙ + $c | aₙ이 홀수인 경우}';
      if (r.nextBool()) {
        return numQ('a₁ = $a이고 모든 자연수 n에 대하여 $def인 수열 {aₙ}에서 ${tm(k)}의 값은?', st.last,
            '짝홀을 보며 차례로 따라가요. ${st.join(' → ')}이라 ${tm(k)} = ${qyo('${st.last}')}.');
      }
      final s = st.fold(0, (x, y) => x + y);
      return numQ('a₁ = $a이고 모든 자연수 n에 대하여 $def인 수열 {aₙ}에서 ${sigma(1, k, 'aₖ')}의 값은?', s,
          '차례로 ${listYo(st)}. 모두 더하면 ${qyo('$s')}.');
    default:
      if (r.nextBool()) {
        final a = nz(r, -4, 5), b = nz(r, -4, 5), k = rnd(r, 10, 60);
        final seq = [a, b, b - a, -a, -b, a - b];
        final v = seq[(k - 1) % 6];
        if (r.nextBool()) {
          return signedQ(r, 'a₁ = ${numText(a)}, a₂ = ${numText(b)}이고 모든 자연수 n에 대하여 aₙ₊₂ = aₙ₊₁ − aₙ인 수열 {aₙ}에서 ${tm(k)}의 값은?', v,
              '차례로 ${seq.map(numText).join(', ')}, ${numText(a)}, …로 6개마다 되풀이돼요. $k = 6 × ${(k - 1) ~/ 6} + ${(k - 1) % 6 + 1}이라 ${tm(k)} = ${tm((k - 1) % 6 + 1)} = ${qyo(numText(v))}.');
        }
        var s = 0;
        for (var j = 0; j < k; j++) {
          s += seq[j % 6];
        }
        return signedQ(r, 'a₁ = ${numText(a)}, a₂ = ${numText(b)}이고 모든 자연수 n에 대하여 aₙ₊₂ = aₙ₊₁ − aₙ인 수열 {aₙ}에서 ${sigma(1, k, 'aₖ')}의 값은?', s,
            '${seq.map(numText).join(', ')}이 되풀이되고 한 주기 6개의 합은 0이에요. 그래서 앞의 ${(k ~/ 6) * 6}개의 합은 0이고 남은 ${k % 6}개의 합 ${qyo(numText(s))}.'
                .replaceFirst('${seq.map(numText).join(', ')}이 되풀이', '${seq.map(numText).join(', ')}${sqBatchim(numText(seq.last)) ? '이' : '가'} 되풀이'));
      }
      final t = pick(r, const [2, 3, 4, 5, -1, -2]), k = rnd(r, 10, 40);
      final seq = [fi(t), Fr(t - 1, t), Fr(-1, t - 1)];
      final v = seq[(k - 1) % 3];
      return frOrSigned(r, 'a₁ = ${numText(t)}이고 모든 자연수 n에 대하여 aₙ₊₁ = 1 − {1/aₙ}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v, [seq[k % 3], seq[(k + 1) % 3], -v, v + fi(1)],
          '차례로 ${seq.map((f) => f.text).join(', ')}, ${numText(t)}, …로 3개마다 되풀이돼요. $k을 3으로 나눈 나머지가 ${(k - 1) % 3 + 1 == 3 ? 0 : (k - 1) % 3 + 1}이라 ${tm(k)} = ${qyo(v.text)}.'
              .replaceFirst('$k을', qeul('$k')));
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final b = rnd(r, 1, 4), c = rnd(r, 1, 5), k = rnd(r, 5, 20);
      final inv = b + c * (k - 1);
      final a1 = Fr(1, b);
      final cTerm = c == 1 ? 'aₙ' : '${c}aₙ';
      if (r.nextBool()) {
        return numQ('a₁ = ${a1.text}이고 모든 자연수 n에 대하여 aₙ₊₁ = {aₙ/$cTerm + 1}인 수열 {aₙ}에서 {1/${tm(k)}}의 값은?', inv,
            '양변의 역수를 취하면 {1/aₙ₊₁} = {1/aₙ} + ${qyo('$c')}. {1/aₙ}은 첫째항 $b, 공차 $c인 등차수열이라 {1/${tm(k)}} = $b + ${k - 1} × $c = ${qyo('$inv')}.');
      }
      final v = Fr(1, inv);
      return frChoice(r, 'a₁ = ${a1.text}이고 모든 자연수 n에 대하여 aₙ₊₁ = {aₙ/$cTerm + 1}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v, [Fr(1, inv + c), Fr(1, inv - c), Fr(c, inv), fi(inv)],
          '역수를 취하면 {1/aₙ₊₁} = {1/aₙ} + ${qyo('$c')}. {1/${tm(k)}} = $b + ${k - 1} × $c = ${qira('$inv')} ${tm(k)} = ${qyo(v.text)}.');
    case 1:
      if (r.nextBool()) {
        final b = pick(r, const [2, 3]), a = rnd(r, -3, 5), k = rnd(r, 4, b == 2 ? 9 : 7);
        var s = 0;
        for (var j = 1; j < k; j++) {
          s += powInt(b, j);
        }
        final v = a + s;
        return signedQ(r, 'a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ + $b${'ⁿ'}인 수열 {aₙ}에서 ${tm(k)}의 값은?', v,
            '${tm(k)} = a₁ + ($b + $b² + … + $b${sup(k - 1)}) = ${numText(a)} + $s = ${qyo(numText(v))}. 더하는 항은 ${k - 1}개예요.'.replaceAll('$b + $b² + … + $b¹', '$b').replaceAll('$b + $b² + … + $b²', '$b + $b²'));
      }
      final c = rnd(r, 1, 6), k = rnd(r, 5, 30);
      return numQ('a₁ = $c이고 모든 자연수 n에 대하여 aₙ₊₁ = {n + 1/n}aₙ인 수열 {aₙ}에서 ${tm(k)}의 값은?', c * k,
          '{aₙ₊₁/aₙ} = {n + 1/n}을 n = 1부터 ${k - 1}까지 곱하면 {2/1} × {3/2} × … × {$k/${k - 1}} = ${qyo('$k')}. 그래서 ${tm(k)} = $c × $k = ${qyo('${c * k}')}.'
              .replaceFirst('= $k이에요', '= ${qyo('$k')}'));
    case 2:
      if (r.nextBool()) {
        final p = rnd(r, 1, 4), q = pick(r, const [2, 3]), a = rnd(r, 1, 3), k = rnd(r, 5, 9);
        final st = <int>[a];
        for (var n = 1; n < k; n++) {
          st.add(n.isOdd ? st.last + p : q * st.last);
        }
        return numQ('a₁ = $a이고 모든 자연수 n에 대하여 aₙ₊₁ = cases{aₙ + $p | n이 홀수인 경우 ; ${q}aₙ | n이 짝수인 경우}인 수열 {aₙ}에서 ${tm(k)}의 값은?', st.last,
            '조건은 aₙ이 아니라 n의 홀짝이에요. 차례로 ${st.join(', ')}이라 ${tm(k)} = ${qyo('${st.last}')}.');
      }
      final t = rnd(r, 0, 5), d = rnd(r, 2, 5), e = rnd(r, 3, 7), a = rnd(r, -5, 15), k = rnd(r, 12, 40);
      final st = <int>[a];
      for (var n = 1; n < k; n++) {
        st.add(st.last >= t ? st.last - d : st.last + e);
      }
      final shown = st.length > 12 ? '${st.take(12).map(numText).join(', ')}, …' : st.map(numText).join(', ');
      return signedQ(r, 'a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = cases{aₙ − $d | aₙ ≥ $t인 경우 ; aₙ + $e | aₙ < $t인 경우}인 수열 {aₙ}에서 ${tm(k)}의 값은?', st.last,
          '조건을 보며 차례로 따라가면 $shown처럼 어느 순간부터 같은 값이 되풀이돼요. 되풀이되는 마디를 찾아 ${tm(k)} = ${qyo(numText(st.last))}.');
    default:
      final c = rnd(r, 1, 5), k = rnd(r, 3, 8);
      if (r.nextBool()) {
        final v = c * powInt(2, k - 1);
        return numQ('수열 {aₙ}의 첫째항부터 제n항까지의 합 Sₙ이 모든 자연수 n에 대하여 Sₙ = 2aₙ − $c를 만족시킬 때, ${tm(k)}의 값은?'.replaceFirst('− $c를', '− ${qeul('$c')}'), v,
            'n = 1이면 a₁ = 2a₁ − $c에서 a₁ = ${qyo('$c')}. Sₙ₊₁ − Sₙ = aₙ₊₁ = 2aₙ₊₁ − 2aₙ이라 aₙ₊₁ = 2aₙ이에요. 그래서 ${tm(k)} = $c × 2${sup(k - 1)} = ${qyo('$v')}.');
      }
      final k3 = rnd(r, 3, 6);
      final v = c * powInt(3, k3 - 1);
      return numQ('수열 {aₙ}의 첫째항부터 제n항까지의 합 Sₙ이 모든 자연수 n에 대하여 2Sₙ = 3aₙ − $c를 만족시킬 때, ${tm(k3)}의 값은?'.replaceFirst('− $c를', '− ${qeul('$c')}'), v,
          'n = 1이면 2a₁ = 3a₁ − $c에서 a₁ = ${qyo('$c')}. 2aₙ₊₁ = 3aₙ₊₁ − 3aₙ이라 aₙ₊₁ = 3aₙ이에요. 그래서 ${tm(k3)} = $c × 3${sup(k3 - 1)} = ${qyo('$v')}.');
  }
}

final ElemTree _h2Seq5 = manuscriptTree(
  id: '고2-수열-05',
  title: '수열의 귀납적 정의와 수학적 귀납법',
  codes: _codes5,
  summary: '첫째항과 이웃한 항 사이의 관계식으로 수열을 정하는 것이 귀납적 정의예요. 등차 · 등비 · 차가 주어진 꼴은 일반항으로, '
      '주기 · 조건에 따라 나뉜 꼴은 차례로 따라가며 구해요. 수학적 귀납법은 n = 1과 「n = k이면 n = k + 1」 두 단계로 증명해요.',
  stages: [
    stage('고2-수열-05', 'check', _check, '개념 이해', 30, 'H2-SQ-05-K', _t5Check),
    stage('고2-수열-05', 'compute', _c, '차가 주어진 관계식 · aₙ₊₁ = paₙ + q · 조건에 따라 나뉜 관계식 · 주기', 50, 'H2-SQ-05-C', _t5Calc),
    stage('고2-수열-05', 'compute2', _c, '분수 꼴 관계식 · 곱의 꼴 · n의 홀짝과 크기로 나뉜 관계식 · Sₙ과 aₙ의 관계', 70, 'H2-SQ-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _h2SeqApplied = appliedTree(
  id: '고2-수열-응용',
  title: '수열 응용',
  codes: _codesAll,
  summary: '등차수열 · 등비수열 · ∑ · 여러 가지 합 · 귀납적 정의를 거꾸로 쓰거나 두 단계로 이어 써요. '
      '일반항을 세우고, 합은 공식 또는 지우기로, 관계식은 차례로 따라가며 규칙을 찾아요.',
  remember: 'aₙ = a + (n − 1)d · aₙ = ar^{n−1} · Sₙ = {n(a + l)/2} · Sₙ = {a(rⁿ − 1)/r − 1} · a₁ = S₁, aₙ = Sₙ − Sₙ₋₁ (n ≥ 2) · '
      '${sigma(1, 'n', 'k')} = {n(n + 1)/2} · ${sigma(1, 'n', 'k²')} = {n(n + 1)(2n + 1)/6} · ${sigma(1, 'n', 'k³')} = ({n(n + 1)/2})² · {1/k(k + 1)} = {1/k} − {1/k + 1}',
  core: '수열 문제는 「제n항을 n의 식으로 쓰기」에서 시작해요. 합은 공식으로 계산하거나 이웃한 항끼리 지워 처음과 끝만 남기고, '
      '귀납적으로 정의된 수열은 첫째항부터 차례로 따라가 규칙(등차 · 등비 · 주기)을 찾아요',
  typePrefix: 'H2-SQX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -10, 10), d = nz(r, -5, 6), k = rnd(r, 4, 15);
        final v = arTerm(a, d, k);
        return signedQ(r, '첫째항이 ${numText(a)}이고 공차가 □인 등차수열의 제$k항이 ${numText(v)}일 때, □ 안에 알맞은 수는?', d,
            '${numText(v)} = ${numText(a)} + ${k - 1} × □에서 □ = {${numText(v - a)}/${k - 1}} = ${qyo(numText(d))}.'.replaceAll('{−', '−{'));
      case 1:
        final n = rnd(r, 5, 30);
        return numQ('${sigma(1, '□', 'k')} = ${sum1(n)}일 때, □ 안에 알맞은 자연수는?', n,
            '{□(□ + 1)/2} = ${qira('${sum1(n)}')} □(□ + 1) = ${n * (n + 1)} = $n × ${n + 1}, □ = ${qyo('$n')}.');
      default:
        final n = rnd(r, 4, 40);
        return numQ('${sigma(1, '□', '{1/k(k + 1)}')} = {$n/${n + 1}}일 때, □ 안에 알맞은 자연수는?', n,
            '지우고 남는 것은 1 − {1/□ + 1} = {□/□ + 1}이에요. 그래서 □ = ${qyo('$n')}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 1, 5), q = pick(r, const [2, 3]);
        final i1 = rnd(r, 1, 4), gap = rnd(r, 1, 2);
        final m = i1 + gap, j1 = m + gap;
        final v = geTerm(a, q, m);
        return numQ('모든 항이 양수인 등비수열 {aₙ}에서 ${tm(i1)} = ${geTerm(a, q, i1)}, ${tm(j1)} = ${geTerm(a, q, j1)}일 때, ${tm(m)}의 값은?', v,
            '${qeun(tm(m))} ${qwa(tm(i1))} ${tm(j1)}의 등비중항이라 ${tm(m)}² = ${geTerm(a, q, i1)} × ${geTerm(a, q, j1)} = ${qyo('${v * v}')}. ${tm(m)} > 0이라 ${tm(m)} = ${qyo('$v')}.');
      case 1:
        final n = rnd(r, 5, 25);
        return numQ('${sigma(1, 'n', '(2k − 1)')} = ${qeul('${n * n}')} 만족시키는 자연수 n의 값은?', n,
            '${sigma(1, 'n', '(2k − 1)')} = n²이라 n² = ${n * n}, n = ${qyo('$n')}.');
      default:
        final a = rnd(r, -10, 10), d = nz(r, -4, 5), n = pick(r, const [10, 20, 12, 16]);
        final s = arSum(a, d, n);
        return signedQ(r, '첫째항이 ${numText(a)}인 등차수열의 첫째항부터 제$n항까지의 합이 ${numText(s)}일 때, 공차는?', d,
            '{$n(2 × ${par(a)} + ${n - 1}d)/2} = ${qira(numText(s))} ${numText(2 * a)} + ${n - 1}d = ${qyo(numText(2 * s ~/ n))}. d = ${qyo(numText(d))}.'.replaceAll('{$n(2 × ', '{$n(2 × '));
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 3, 8);
        final v = n * n + powInt(2, n) - 1;
        return numQ('aₙ = 2n − 1, bₙ = 2^{n−1}일 때, ${sigma(1, n, '(aₖ + bₖ)')}의 값은?', v,
            '등차수열의 합 $n² = ${qwa('${n * n}')} 등비수열의 합 2${sup(n)} − 1 = ${qeul('${powInt(2, n) - 1}')} 더해 ${qyo('$v')}.');
      case 1:
        final a = rnd(r, 1, 5), d = rnd(r, 1, 4), n = rnd(r, 5, 15);
        final s = arSum(a, d, n);
        return numQ('a₁ = $a이고 모든 자연수 n에 대하여 aₙ₊₁ = aₙ + $d인 수열 {aₙ}에 대하여 ${sigma(1, n, 'aₖ')}의 값은?', s,
            '첫째항 $a, 공차 $d인 등차수열이에요. ${tm(n)} = ${qira('${arTerm(a, d, n)}')} 합은 {$n($a + ${arTerm(a, d, n)})/2} = ${qyo('$s')}.');
      default:
        final n = rnd(r, 5, 20);
        final v = 2 * n * (n + 1);
        return numQ('${sigma(1, n, '(k + 1)²')} − ${sigma(1, n, '(k − 1)²')}의 값은?', v,
            '하나의 ∑로 합치면 (k + 1)² − (k − 1)² = 4k예요. ${sigma(1, n, '4k')} = 4 × ${sum1(n)} = ${qyo('$v')}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -10, 15), d = nz(r, -4, 5);
        final (p, q) = twoDistinct(r, 2, 9);
        final n = rnd(r, 8, 20);
        final s = arSum(a, d, n);
        return signedQ(r, '등차수열 {aₙ}에서 ${tm(p)} = ${numText(arTerm(a, d, p))}, ${tm(q)} = ${numText(arTerm(a, d, q))}일 때, 첫째항부터 제$n항까지의 합은?', s,
            '먼저 공차와 첫째항을 구해요. d = ${qgo(numText(d))} a₁ = ${qyo(numText(a))}. 그다음 합은 {$n(${addText(a, arTerm(a, d, n))})/2} = ${qyo(numText(s))}.');
      case 1:
        final a = rnd(r, 1, 4), q = pick(r, const [2, 3]), n = rnd(r, 4, q == 2 ? 8 : 6);
        final s = geSum(a, q, n);
        return numQ('모든 항이 양수인 등비수열 {aₙ}에서 a₂ = ${geTerm(a, q, 2)}, a₄ = ${geTerm(a, q, 4)}일 때, 첫째항부터 제$n항까지의 합은?', s,
            '먼저 r² = {a₄/a₂} = ${qira('${q * q}')} r = $q, a₁ = ${qyo('$a')}. 그다음 합은 {$a($q${sup(n)} − 1)/$q − 1} = ${qyo('$s')}.');
      default:
        final a = rnd(r, 1, 3), p = rnd(r, 1, 3), k = rnd(r, 4, 8);
        final st = <int>[a];
        for (var n = 1; n < k; n++) {
          st.add(n.isOdd ? st.last + p : 2 * st.last);
        }
        final s = st.fold(0, (x, y) => x + y);
        return numQ('a₁ = $a이고 모든 자연수 n에 대하여 aₙ₊₁ = cases{aₙ + $p | n이 홀수인 경우 ; 2aₙ | n이 짝수인 경우}인 수열 {aₙ}에서 ${sigma(1, k, 'aₖ')}의 값은?', s,
            '먼저 차례로 구하면 ${listYo(st)}. 그다음 모두 더하면 ${qyo('$s')}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 1, 10), d = rnd(r, 2, 6), k = rnd(r, 5, 20);
        return numQ('첫째항이 $a, 공차가 $d인 등차수열의 제$k항은?', arTerm(a, d, k), '$a + ${k - 1} × $d = ${qyo('${arTerm(a, d, k)}')}.');
      case 1:
        final n = rnd(r, 5, 30);
        return numQ('${sigma(1, n, 'k')}의 값은?', sum1(n), '{$n × ${n + 1}/2} = ${qyo('${sum1(n)}')}.');
      default:
        final a = rnd(r, 1, 5), q = pick(r, const [2, 3]), k = rnd(r, 3, q == 2 ? 8 : 6);
        return numQ('첫째항이 $a, 공비가 $q인 등비수열의 제$k항은?', geTerm(a, q, k), '$a × $q${sup(k - 1)} = ${qyo('${geTerm(a, q, k)}')}.');
    }
  },
);

/// 고2 1학기 「대수」 3단원 「수열」.
final ElemUnit unitH2Seq = ElemUnit(
  id: 'h2-seq',
  grade: 11,
  term: 1,
  title: '수열',
  achievementCodes: _codesAll,
  trees: [_h2Seq1, _h2Seq2, _h2Seq3, _h2Seq4, _h2Seq5],
  applied: _h2SeqApplied,
);
