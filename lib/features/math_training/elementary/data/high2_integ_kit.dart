/// 고2 「적분」 단원 공용 도구: 부정적분 · 정적분 기호, 다항식의 적분(유리수 값), 넓이 · 이동 거리 계산, 속도 그래프 그림.
///
/// 표기 규칙(고2 「미분」 [high2_diff_kit]과 같음)
/// - 부정적분은 `∫(x² + 1)dx` · `∫f(x)dx`, 정적분은 `∫_{a}{b}(x² + 1)dx`로 쓴다.
///   화면([elemMathText])에서는 ∫ 위에 위끝 b, 아래에 아래끝 a를 작게 쌓아 그린다(`^`는 쓰지 않는다).
/// - 정적분으로 정의된 함수는 `∫_{a}{x}f(t)dt`처럼 적분 변수를 t로 쓴다.
/// - 분수는 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다). 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「y축에 대하여 대칭」 · 「원점에 대하여 대칭」처럼 교과서 용어만 쓴다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/high2_diff_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_diff_kit.dart';

/// 식을 앞 식 뒤에 더하는 글: sTail('−2x³') → ' − 2x³', sTail('x²') → ' + x²'.
String sTail(String e) => e.startsWith('−') ? ' − ${e.substring(1)}' : ' + $e';

/// 적분 끝 글(정수는 − 기호로).
String bnd(Object a) => a is int ? numText(a) : '$a';

/// 정적분 기호 머리: intHead(0, 2) → ∫_{0}{2}, intHead(1, 'x') → ∫_{1}{x}.
String intHead(Object a, Object b) => '∫_{${bnd(a)}}{${bnd(b)}}';

/// 적분할 식 + d변수: 항이 여럿이면 괄호로 묶고(`(x² + 1)dx`), 한 항이면 한 칸 띄운다(`3x² dx`). f(x) 꼴은 붙인다(`f(x)dx`).
String ibody(String e, [String v = 'x']) {
  final w = limArg(e);
  return w.endsWith(')') ? '${w}d$v' : '$w d$v';
}

/// 부정적분 글: indef('x² + 1') → ∫(x² + 1)dx, indef('3x²') → ∫3x² dx.
String indef(String e, [String v = 'x']) => '∫${ibody(e, v)}';

/// 정적분 글: defi(0, 2, 'x² + 1') → ∫_{0}{2}(x² + 1)dx.
String defi(Object a, Object b, String e, [String v = 'x']) => '${intHead(a, b)}${ibody(e, v)}';

/// 다항식(내림차순 계수) 정적분 글.
String defiP(Object a, Object b, List<int> c, [String v = 'x']) => defi(a, b, poly(c, v), v);

/// (t − p) 꼴 인수 글: tf(0) → t, tf(2) → (t − 2).
String tf(int p, [String v = 't']) => p == 0 ? v : '(${xm(p, v)})';

/// 부정적분(적분상수 0)의 계수: 차수 n + 1부터 1까지(상수항 0은 넣지 않는다).
List<Fr> antiCoef(List<int> c) {
  final n = c.length - 1;
  return [for (var i = 0; i <= n; i++) Fr(c[i], n - i + 1)];
}

/// 부정적분(적분상수 0)의 x에서의 값.
Fr antiAt(List<int> c, int x) {
  final n = c.length - 1;
  var s = fi(0);
  for (var i = 0; i <= n; i++) {
    final e = n - i;
    s = s + Fr(c[i] * powInt(x, e + 1), e + 1);
  }
  return s;
}

/// 정적분 값 ∫_{a}{b} f(x)dx.
Fr defInt(List<int> c, int a, int b) => antiAt(c, b) - antiAt(c, a);

/// 정수 근만 갖는(구간 안의 근이 모두 정수인) 다항식의 |f(x)| 정적분: 단위 구간마다 부호가 일정하다.
Fr absInt(List<int> c, int a, int b) {
  final lo = a < b ? a : b, hi = a < b ? b : a;
  var s = fi(0);
  for (var u = lo; u < hi; u++) {
    final v = defInt(c, u, u + 1);
    s = s + (v.sign < 0 ? -v : v);
  }
  return s;
}

/// 유리수 계수 다항식 글(내림차순, 마지막이 상수항): frPoly([Fr(1, 3), fi(0), fi(−2), fi(0)]) → {1/3}x³ − 2x.
String frPoly(List<Fr> c, [String v = 'x']) {
  final n = c.length - 1;
  final b = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final k = c[i], e = n - i;
    if (k.isZero) continue;
    final mono = e == 0 ? '' : (e == 1 ? v : '$v${sup(e)}');
    final mag = k.sign < 0 ? -k : k;
    final body = e == 0 ? mag.text : (mag == fi(1) ? mono : '${mag.text}$mono');
    if (b.isEmpty) {
      b.write(k.sign < 0 ? '−$body' : body);
    } else {
      b.write(k.sign < 0 ? ' − $body' : ' + $body');
    }
  }
  return b.isEmpty ? '0' : b.toString();
}

/// 부정적분 글(+ C): antiText([3, 2, −1]) → x³ + x² − x + C.
String antiText(List<int> c, [String v = 'x']) => '${frPoly([...antiCoef(c), fi(0)], v)} + C';

/// 부정적분 계수(적분상수 k)를 정수 목록으로(나누어떨어질 때만 쓴다).
List<int> antiInt(List<int> c, [int k = 0]) => [for (final f in antiCoef(c)) f.n ~/ f.d, k];

/// 넓이 공식 {|a|(β − α)³/6}.
Fr sixth(int a, int al, int be) {
  final d = (be - al).abs();
  return Fr(a.abs() * d * d * d, 6);
}

// ───────────────────────── 속도 그래프(선분) ─────────────────────────

/// 꺾은선 속도 그래프 꼭짓점 (t, v).
typedef VPt = (int, int);

/// 꺾은선 아래 부호 있는 넓이(위치의 변화량).
Fr vDisp(List<VPt> pts) {
  var s = fi(0);
  for (var i = 0; i + 1 < pts.length; i++) {
    final (t1, v1) = pts[i];
    final (t2, v2) = pts[i + 1];
    s = s + Fr((v1 + v2) * (t2 - t1), 2);
  }
  return s;
}

/// 꺾은선과 t축 사이의 넓이(움직인 거리). 선분이 t축을 가로지르면 두 삼각형으로 나눈다.
Fr vDist(List<VPt> pts) {
  var s = fi(0);
  for (var i = 0; i + 1 < pts.length; i++) {
    final (t1, v1) = pts[i];
    final (t2, v2) = pts[i + 1];
    if (v1 * v2 >= 0) {
      s = s + Fr(((v1 + v2) * (t2 - t1)).abs(), 2);
    } else {
      s = s + Fr((t2 - t1) * (v1 * v1 + v2 * v2), 2 * (v1 - v2).abs());
    }
  }
  return s;
}

/// 속도 그래프 그림(선분만, 이름표 없음).
ElemPlaneFigure vFigure(List<VPt> pts, {int range = 6}) => ElemPlaneFigure(
      range: range,
      curves: [
        for (var i = 0; i + 1 < pts.length; i++)
          ElemPlaneCurve.segment(pts[i].$1.toDouble(), pts[i].$2.toDouble(), pts[i + 1].$1.toDouble(), pts[i + 1].$2.toDouble()),
      ],
      caption: '가로축은 시각 t, 세로축은 속도 v(t)',
    );
