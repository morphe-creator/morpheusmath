/// 고1 함수 단원 공용 도구: 일차식 · 유리식 · 무리식 글, 함수 기호, 부호 있는 답 고르기, 좌표평면 곡선 그림.
///
/// 표기 규칙(집합 · 명제 단원 [high1_set_kit] · [high1_prop_kit]과 같음)
/// - 기호는 실제 유니코드(² ³ ⁻¹ √ ≤ ≥ ≠ ∘ −)를 쓰고 `^`는 쓰지 않는다. 역함수는 f⁻¹, 합성은 f∘g로 쓴다.
/// - 분수는 학습소 수식 글의 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다). 근호는 `√{…}`.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 함수 설명에서 「높이」 대신 「y값」을 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart'
    show rnd, pick, numQ, oxQ, numText, yo, sup, h1Choice, h1Fixed, h1Ox, hapQ, hapLabel, HapStmt, kHapTargets, setText, pickDistinct, gcd, lcm, isPrime;

/// 역함수 기호.
const String kInv = '⁻¹';

/// 조사용 끝소리(읽는 소리 기준).
/// - ² · ³은 「제곱 · 세제곱」(받침 있음).
/// - 쌓은 분수 {a/b}는 「b분의 a」로 읽으니 분자의 끝소리, √{…}는 안쪽 식의 끝소리.
/// - 로마자는 l · m · n · r(엘 · 엠 · 엔 · 알)만 받침이 있다.
/// - 그 밖(수 · 집합)은 집합 단원 규칙.
bool fnBatchim(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return false;
  if (t.endsWith('²') || t.endsWith('³')) return true;
  if (t.endsWith('}')) {
    var depth = 0, open = -1;
    for (var i = t.length - 1; i >= 0; i--) {
      if (t[i] == '}') depth++;
      if (t[i] == '{') {
        depth--;
        if (depth == 0) {
          open = i;
          break;
        }
      }
    }
    if (open >= 0) {
      final inner = t.substring(open + 1, t.length - 1);
      var d = 0, cut = -1;
      for (var i = 0; i < inner.length; i++) {
        if (inner[i] == '{') d++;
        if (inner[i] == '}') d--;
        if (inner[i] == '/' && d == 0) cut = i;
      }
      if (cut >= 0) return fnBatchim(inner.substring(0, cut));
      if (open > 0 && t[open - 1] == '√') return fnBatchim(inner);
    }
    return h1Batchim(t);
  }
  if (t.endsWith(')')) return fnBatchim(t.substring(0, t.length - 1));
  final last = t[t.length - 1];
  if (RegExp('[A-Za-z]').hasMatch(last)) return 'lmnrLMNR'.contains(last);
  return h1Batchim(t);
}

/// 「~이에요/~예요」.
String fyo(Object w) => '$w${fnBatchim(w) ? '이에요' : '예요'}';

/// 「~은/~는」.
String fen(Object w) => '$w${fnBatchim(w) ? '은' : '는'}';

/// 「~이/~가」.
String fga(Object w) => '$w${fnBatchim(w) ? '이' : '가'}';

/// 「~을/~를」.
String feul(Object w) => '$w${fnBatchim(w) ? '을' : '를'}';

/// 「~과/~와」.
String fwa(Object w) => '$w${fnBatchim(w) ? '과' : '와'}';

/// 「~으로/~로」(ㄹ 받침 1 · 7 · 8은 「로」).
String fro(Object w) {
  final t = h1ReadTail('$w');
  final rieul = t.isNotEmpty && '178'.contains(t[t.length - 1]);
  return '$w${fnBatchim(w) && !rieul ? '으로' : '로'}';
}

/// ax + b 글: lin(2, −3) → 2x − 3, lin(−1, 0) → −x, lin(0, 5) → 5.
String lin(int a, int b, [String v = 'x']) {
  if (a == 0) return numText(b);
  final head = a == 1 ? v : (a == -1 ? '−$v' : '${numText(a)}$v');
  if (b == 0) return head;
  return b > 0 ? '$head + $b' : '$head − ${-b}';
}

/// x − p 글(p = 0이면 x, p < 0이면 x + |p|).
String xm(int p, [String v = 'x']) => p == 0 ? v : (p > 0 ? '$v − $p' : '$v + ${-p}');

/// 뒤에 붙는 상수항 글: + 3, − 2, 0이면 빈 글.
String tail(int q) => q == 0 ? '' : (q > 0 ? ' + $q' : ' − ${-q}');

/// x² + bx + c 글.
String quad(int b, int c, [String v = 'x']) {
  final s = StringBuffer('$v²');
  if (b != 0) s.write(b > 0 ? ' + ${b == 1 ? '' : b}$v' : ' − ${b == -1 ? '' : -b}$v');
  if (c != 0) s.write(c > 0 ? ' + $c' : ' − ${-c}');
  return s.toString();
}

/// 기약 분수 글(쌓은 분수). 분모가 1이면 정수, 음수는 −{a/b}.
String fq(int n, int d) {
  if (d < 0) {
    n = -n;
    d = -d;
  }
  final g = gcd(n.abs(), d);
  n ~/= g;
  d ~/= g;
  if (d == 1) return numText(n);
  return n < 0 ? '−{${-n}/$d}' : '{$n/$d}';
}

/// 유리함수 표준형 y = k/(x − p) + q 의 오른쪽 글: {6/x − 2} + 1, −{3/x + 1}, {2/x} − 4.
String ratStd(int k, int p, int q) {
  final f = k < 0 ? '−{${-k}/${xm(p)}}' : '{$k/${xm(p)}}';
  return '$f${tail(q)}';
}

/// 유리함수 일반형 (ax + b)/(cx + d) 글.
String ratGen(int a, int b, int c, int d) => '{${lin(a, b)}/${lin(c, d)}}';

/// 근호 안 k(x − p)를 펼친 글: √{2x − 4}, √{−x + 3}, √{x}.
String rootIn(int k, int p) => '√{${lin(k, -k * p)}}';

/// 무리함수 y = s√(k(x − p)) + q 의 오른쪽 글(근호 안은 펼친 꼴).
String rootFn(int k, int p, int q, {int sign = 1}) => '${sign < 0 ? '−' : ''}${rootIn(k, p)}${tail(q)}';

/// 무리함수 y = s√(k(x − p)) + q 의 오른쪽 글(근호 안을 k(x − p)로 묶은 표준형).
String rootStd(int k, int p, int q, {int sign = 1}) {
  final inner = k == 1 ? xm(p) : (k == -1 ? '−(${xm(p)})' : (p == 0 ? '${numText(k)}x' : '${numText(k)}(${xm(p)})'));
  return '${sign < 0 ? '−' : ''}√{$inner}${tail(q)}';
}

/// 순서쌍 글 (a, b).
String pt(int a, int b) => '(${numText(a)}, ${numText(b)})';

/// 함수 기호 f(a).
String fAt(String f, Object a) => '$f(${a is int ? numText(a) : a})';

/// 대응 목록 글: 1 → a, 2 → b …
String arrows(List<int> xs, List<Object> ys) => [for (var i = 0; i < xs.length; i++) '${xs[i]} → ${ys[i]}'].join(', ');

/// 부호가 있을 수 있는 정수 답: 0 이상이면 숫자 입력, 음수면 가까운 수 5지선다(보기는 문제마다 늘 같다).
ElemProblem signedQ(Random r, String prompt, int ans, String why, {ElemFigure? figure}) {
  if (ans >= 0) return numQ(prompt, ans, why, figure: figure);
  return h1Choice(r, prompt, numText(ans), [for (final d in const [1, -1, 2, -2, 3, -3]) numText(ans + d), numText(-ans)], why,
      figure: figure);
}

/// 정수 답 5지선다(보기는 정답 둘레의 정수로 늘 같다).
ElemProblem intChoice(Random r, String prompt, int ans, String why, {ElemFigure? figure, List<int> extra = const []}) =>
    h1Choice(r, prompt, numText(ans), [for (final e in extra) numText(e), for (final d in const [1, -1, 2, -2, 3, -3, 4]) numText(ans + d)], why,
        figure: figure);

/// 수의 양의 약수 개수.
int divisorCount(int n) {
  n = n.abs();
  var c = 0;
  for (var d = 1; d <= n; d++) {
    if (n % d == 0) c++;
  }
  return c;
}

int factorial(int n) => n <= 1 ? 1 : n * factorial(n - 1);

int powInt(int b, int e) {
  var v = 1;
  for (var i = 0; i < e; i++) {
    v *= b;
  }
  return v;
}

/// nPr.
int perm(int n, int r) {
  var v = 1;
  for (var i = 0; i < r; i++) {
    v *= n - i;
  }
  return v;
}

/// 0이 아닌 정수 하나([lo]~[hi]).
int nz(Random r, int lo, int hi) {
  while (true) {
    final v = rnd(r, lo, hi);
    if (v != 0) return v;
  }
}

// ───────────────────────── 그림 ─────────────────────────

/// 유리함수 그래프(점근선은 켤 때만 점선).
ElemPlaneFigure ratFigure(int k, int p, int q, {bool asymptotes = true, List<(String, int, int)> points = const [], int range = 6, String caption = ''}) =>
    ElemPlaneFigure(
      range: range,
      points: points,
      curves: [ElemPlaneCurve.rational(k.toDouble(), p.toDouble(), q.toDouble(), asymptotes: asymptotes)],
      caption: caption,
    );

/// 무리함수 그래프(시작점은 켤 때만 점).
ElemPlaneFigure rootFigure(int k, int p, int q, {int sign = 1, bool startDot = true, List<(String, int, int)> points = const [], int range = 6, String caption = ''}) =>
    ElemPlaneFigure(
      range: range,
      points: points,
      curves: [ElemPlaneCurve.root(k.toDouble(), p.toDouble(), q.toDouble(), sign: sign, startDot: startDot)],
      caption: caption,
    );

/// 「~이라서/~라서」.
String fraseo(Object w) => '$w${fnBatchim(w) ? '이라서' : '라서'}';

/// 「~이고/~고」.
String fgo(Object w) => '$w${fnBatchim(w) ? '이고' : '고'}';

/// 「~이면/~면」.
String fmyeon(Object w) => '$w${fnBatchim(w) ? '이면' : '면'}';

/// 「~이라/~라」.
String fira(Object w) => '$w${fnBatchim(w) ? '이라' : '라'}';

/// 계수 붙인 글: coefOf(1, 'k') → k, coefOf(−1, 'k') → −k, coefOf(3, 'h(x)') → 3h(x), coefOf(0, 'k') → 0.
String coefOf(int a, String v) => a == 0 ? '0' : (a == 1 ? v : (a == -1 ? '−$v' : '${numText(a)}$v'));

/// 음수면 괄호: par(−3) → (−3).
String par(int n) => n < 0 ? '(${numText(n)})' : '$n';

/// 유리함수 y = k/(x − p) + q 의 그래프가 지나는 사분면(1 ~ 4).
/// x = 0 · x = p · x절편을 경계로 나눈 구간마다 한 점씩 보면 정확하다(각 구간에서 x, y의 부호가 일정).
Set<int> ratQuadrants(int k, int p, int q) {
  final cuts = <double>{0, p.toDouble(), if (q != 0) p - k / q}.toList()..sort();
  final tests = <double>[cuts.first - 1, for (var j = 0; j + 1 < cuts.length; j++) (cuts[j] + cuts[j + 1]) / 2, cuts.last + 1];
  final out = <int>{};
  for (final x in tests) {
    if (x == p || x == 0) continue;
    final y = k / (x - p) + q;
    if (y == 0) continue;
    out.add(x > 0 ? (y > 0 ? 1 : 4) : (y > 0 ? 2 : 3));
  }
  return out;
}

/// 사분면 묶음 글: {1, 2, 4} → 제1, 2, 4사분면.
String quadText(Set<int> qs) => '제${(qs.toList()..sort()).join(', ')}사분면';
