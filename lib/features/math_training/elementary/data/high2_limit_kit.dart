/// 고2 「함수의 극한과 연속」 단원 공용 도구: 극한 기호, 다항식 · 분수식 글, 구간별로 정의된 함수 글, 그래프(선분 · 점) 그림.
///
/// 표기 규칙(고1 단원 [high1_line_kit] · [high1_circle_kit]과 같음)
/// - 극한 기호는 학습소 수식 글의 `lim_{x→a}`로 쓴다. 화면에서는 「lim」 아래에 작은 글씨로 `x→a`가 붙는다.
///   한쪽 극한은 `lim_{x→a+}`(우극한) · `lim_{x→a−}`(좌극한), 무한대는 `lim_{x→∞}` · `lim_{x→−∞}`.
/// - 기호는 실제 유니코드(² ³ √ ≤ ≥ ≠ − ∞ →)를 쓰고 `^`는 쓰지 않는다.
/// - 분수는 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다). 근호는 `√{…}`.
/// - 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 함수 설명에서 「높이」 대신 「y값」을 쓴다.
/// - 문제 그림에는 문제 글이 가리키는 그래프만 그린다(극한값 · 연속 여부 같은 풀이 단서는 넣지 않는다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';

/// lim 뒤에 둘 식: 항이 여럿이거나 음수 항이면 괄호로 묶는다(x²처럼 한 항이면 그대로).
String limArg(String e) => e.contains(' ') || e.startsWith('−') ? '($e)' : e;

/// 부호를 붙인 항: termS(3, 'k') → ' + 3k', termS(−1, 'k') → ' − k', 0이면 빈 글.
String termS(int c, String v) => c == 0 ? '' : (c > 0 ? ' + ${coefOf(c, v)}' : ' − ${coefOf(-c, v)}');

/// 괄호로 묶은 일차식 (x − a). a = 0이면 괄호 없이 x.
String xf(int a) => a == 0 ? 'x' : '(${xm(a)})';

/// 극한 기호: limTo(2) → lim_{x→2}, limTo(−1, '+') → lim_{x→−1+}.
String limTo(int a, [String side = '']) => 'lim_{x→${numText(a)}$side}';

/// 우극한 기호 lim_{x→a+}.
String limR(int a) => limTo(a, '+');

/// 좌극한 기호 lim_{x→a−}.
String limL(int a) => limTo(a, '−');

const String kLimInf = 'lim_{x→∞}';
const String kLimNegInf = 'lim_{x→−∞}';

/// 내림차순 계수로 다항식 글: poly([1, 0, −4]) → x² − 4, poly([2, −1, 0, 3]) → 2x³ − x² + 3.
String poly(List<int> c, [String v = 'x']) {
  final n = c.length - 1;
  final b = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final k = c[i], e = n - i;
    if (k == 0) continue;
    final mono = e == 0 ? '' : (e == 1 ? v : '$v${sup(e)}');
    final mag = (k.abs() == 1 && e > 0) ? mono : '${k.abs()}$mono';
    if (b.isEmpty) {
      b.write(k < 0 ? '−$mag' : mag);
    } else {
      b.write(k < 0 ? ' − $mag' : ' + $mag');
    }
  }
  return b.isEmpty ? '0' : b.toString();
}

/// 다항식 값(내림차순 계수).
int polyAt(List<int> c, int x) {
  var v = 0;
  for (final k in c) {
    v = v * x + k;
  }
  return v;
}

/// 두 다항식(내림차순 계수)의 곱.
List<int> polyMul(List<int> a, List<int> b) {
  final out = List<int>.filled(a.length + b.length - 1, 0);
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b.length; j++) {
      out[i + j] += a[i] * b[j];
    }
  }
  return out;
}

/// (x − a)(x − b)의 계수 [1, −(a + b), ab].
List<int> rootsQuad(int a, int b) => [1, -(a + b), a * b];

/// 쌓은 분수 글 {n/d}.
String frac(String n, String d) => '{$n/$d}';

/// 괄호로 묶은 다항식: 항이 둘 이상이면 (…), 하나면 그대로.
String paren(String e) => (e.contains(' + ') || e.contains(' − ')) ? '($e)' : e;

/// 구간별로 정의된 함수 글(교과서식 구간함수): pieces('f', [('x < 1', 'x + 2'), ('x ≥ 1', '−x + 1')])
/// → 「f(x) = cases{x + 2 | x < 1 ; −x + 1 | x ≥ 1}」. 화면에서는 왼쪽 큰 중괄호 안에 줄마다 「식 (조건)」으로 쌓인다
/// ([ElemPiecewiseView]). 문제 글에는 「함수 f(x) = cases{…}가 …」처럼 「함수」 뒤에 바로 쓴다.
String pieces(String f, List<(String, String)> ps) => '$f(x) = cases{${[for (final (cond, e) in ps) '$e | $cond'].join(' ; ')}}';

/// 한 점만 따로 정한 함수(교과서식 구간함수): x ≠ a에서 [e], x = a에서 [v].
String piecesAt(String f, int a, String e, String v) => '$f(x) = cases{$e | x ≠ ${numText(a)} ; $v | x = ${numText(a)}}';

/// 「x < a」 · 「x ≥ a」 같은 조건 글.
String xLt(int a) => 'x < ${numText(a)}';
String xGe(int a) => 'x ≥ ${numText(a)}';
String xBetween(int a, int b) => '${numText(a)} ≤ x < ${numText(b)}';

/// 정수 답 5지선다(보기는 정답 둘레의 정수, 개수 문항은 0 이상만).
ElemProblem countChoice(Random r, String prompt, int ans, String why, {ElemFigure? figure}) {
  final pool = [for (var v = 0; v <= max(5, ans + 2); v++) if (v != ans) v]..shuffle(r);
  return h1Choice(r, prompt, '$ans', [for (final v in pool) '$v'], why, figure: figure);
}

// ───────────────────────── 그래프(선분) ─────────────────────────

/// 구간별 일차함수 그래프 한 조각: (x1, y1)에서 (x2, y2)까지. 끝 모양 0 없음 · 1 속이 찬 점 · 2 속이 빈 점.
typedef Seg = (int, int, int, int, int, int);

/// 꺾이는 곳(정수 x) 둘레의 모양.
/// - [left] 왼쪽에서 다가갈 때의 y값(좌극한), [right] 오른쪽(우극한), [value] 그 점의 함숫값.
class Joint {
  const Joint(this.x, this.left, this.right, this.value);

  final int x;
  final int left;
  final int right;
  final int value;

  bool get hasLimit => left == right;
  bool get continuous => left == right && right == value;
}

/// 정수 꼭짓점으로 이어진 구간별 일차함수 그래프. [xs]는 왼쪽 끝 · 꺾이는 곳 · 오른쪽 끝(오름차순),
/// [joints]는 안쪽 꺾이는 곳의 좌극한 · 우극한 · 함숫값, [ends]는 왼쪽 끝과 오른쪽 끝의 y값.
class StepGraph {
  StepGraph(this.xs, this.joints, this.ends);

  final List<int> xs;
  final List<Joint> joints;
  final (int, int) ends;

  /// 선분 목록(그림용).
  List<Seg> get segs {
    final out = <Seg>[];
    for (var i = 0; i + 1 < xs.length; i++) {
      final x1 = xs[i], x2 = xs[i + 1];
      final y1 = i == 0 ? ends.$1 : joints[i - 1].right;
      final y2 = i + 1 == xs.length - 1 ? ends.$2 : joints[i].left;
      final m1 = i == 0 ? 0 : (joints[i - 1].value == joints[i - 1].right ? 1 : 2);
      final m2 = i + 1 == xs.length - 1 ? 0 : (joints[i].value == joints[i].left ? 1 : 2);
      out.add((x1, y1, x2, y2, m1, m2));
    }
    for (final j in joints) {
      if (j.value != j.left && j.value != j.right) out.add((j.x, j.value, j.x, j.value, 1, 1));
    }
    return out;
  }

  Joint at(int x) => joints.firstWhere((j) => j.x == x);

  ElemPlaneFigure figure({int range = 4}) => ElemPlaneFigure(
        range: range,
        curves: [
          for (final (x1, y1, x2, y2, m1, m2) in segs)
            ElemPlaneCurve.segment(x1.toDouble(), y1.toDouble(), x2.toDouble(), y2.toDouble(), startMark: m1, endMark: m2),
        ],
      );

  /// 꺾이는 곳이 아닌 정수 x에서의 함숫값(선분 위의 점, 정수일 때만).
  int? valueAt(int x) {
    for (var i = 0; i + 1 < xs.length; i++) {
      if (x > xs[i] && x < xs[i + 1]) {
        final (x1, y1, x2, y2, _, _) = segs[i];
        final num = y1 * (x2 - x) + y2 * (x - x1);
        final den = x2 - x1;
        return num % den == 0 ? num ~/ den : null;
      }
    }
    return null;
  }
}

/// 꺾이는 곳의 모양: 0 연속, 1 끊김(왼쪽 점이 함숫값), 2 끊김(오른쪽 점이 함숫값), 3 구멍(극한은 있고 함숫값만 다름), 4 끊김 + 따로 떨어진 점.
Joint jointOf(Random r, int x, int kind) {
  while (true) {
    final l = rnd(r, -3, 3), rr = rnd(r, -3, 3), v = rnd(r, -3, 3);
    switch (kind) {
      case 0:
        return Joint(x, l, l, l);
      case 1:
        if (l != rr) return Joint(x, l, rr, l);
      case 2:
        if (l != rr) return Joint(x, l, rr, rr);
      case 3:
        if (v != l) return Joint(x, l, l, v);
      default:
        if (l != rr && v != l && v != rr) return Joint(x, l, rr, v);
    }
  }
}

/// 꺾이는 곳 [cuts](−3 ~ 3의 정수)에서 [kinds] 모양을 갖는 그래프. 양 끝은 x = −4, x = 4.
StepGraph stepGraph(Random r, List<int> cuts, List<int> kinds) {
  final xs = [-4, ...cuts, 4];
  final js = [for (var i = 0; i < cuts.length; i++) jointOf(r, cuts[i], kinds[i])];
  return StepGraph(xs, js, (rnd(r, -3, 3), rnd(r, -3, 3)));
}

/// 서로 떨어진 꺾이는 곳 [n]개(−3 ~ 3, 간격 2 이상, 0은 [allowZero]일 때만).
List<int> cutsOf(Random r, int n, {bool allowZero = true}) {
  while (true) {
    final c = pickDistinct(r, n, -3, 3);
    var ok = true;
    for (var i = 0; i + 1 < c.length; i++) {
      if (c[i + 1] - c[i] < 2) ok = false;
    }
    if (!allowZero && c.contains(0)) ok = false;
    if (ok) return c;
  }
}

/// 꺾이는 곳 한 군데의 모양 풀이 글.
String jointWhy(Joint j) {
  final x = numText(j.x);
  final head = 'x = $x에서 좌극한은 ${numText(j.left)}, 우극한은 ${numText(j.right)}, 함숫값은 f($x) = ${numText(j.value)}';
  if (j.continuous) return '${fira(head)} 연속이에요';
  if (j.hasLimit) return '${fira(head)} 극한값은 있지만 함숫값과 달라 불연속이에요';
  return '${fira(head)} 극한값이 없어 불연속이에요';
}
