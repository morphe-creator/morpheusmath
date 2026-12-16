// 중3 이차함수 · 심화(이차함수와 이차방정식의 관계) 검산기: 화면 글(과 그림의 이름표)의 식을 직접 계산해 정답을 다시 구한다.
// 생성기 코드를 쓰지 않는다. 고르기는 보기마다 조건을 따져, 정답만 맞고 나머지는 모두 틀려야 한다.
// 허수는 복소수 계산기([CCalc])로 따로 계산한다.
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'mid3_alg_verify.dart';
import 'mid3_test_kit.dart';

double _e(String s, [Map<String, double> env = const {}]) => Calc.eval(s, env);

/// 'y = …' 의 오른쪽 식.
String _rhs(String f) => f.startsWith('y = ') ? f.substring(4) : f;

/// 식 [e] 의 x 에 대한 계수 [a, b, c] (env 의 다른 글자 값은 고정). 이차 이하가 아니면 null.
List<double>? _co(String e, [Map<String, double> env = const {}]) => coefs((x) => _e(e, {...env, 'x': x}));

/// 이차식 [e] 의 꼭짓점 (p, q). 이차가 아니면 null.
(double, double)? _vertex(String e, [Map<String, double> env = const {}]) {
  final c = _co(e, env);
  if (c == null || c[0].abs() < 1e-9) return null;
  final p = -c[1] / (2 * c[0]);
  return (p, c[2] - c[1] * c[1] / (4 * c[0]));
}

double _disc(List<double> c) => c[1] * c[1] - 4 * c[0] * c[2];

/// 서로 다른 실근(작은 것부터).
List<double> _roots(List<double> c) {
  final d = _disc(c);
  if (d.abs() < 1e-9) return [-c[1] / (2 * c[0])];
  if (d < 0) return [];
  final s = sqrt(d);
  return [(-c[1] - s) / (2 * c[0]), (-c[1] + s) / (2 * c[0])]..sort();
}

/// f(x) = g(x) 를 정리한 식의 계수.
List<double>? _diff(String f, String g, [Map<String, double> env = const {}]) => coefs((x) => _e(f, {...env, 'x': x}) - _e(g, {...env, 'x': x}));

const _num = r'(−?\d+)';
const _pt = r'\((−?\d+), (−?\d+)\)';

double _n(String s) => _e(s);

/// '(3, −5)' → (3, −5).
(double, double)? _ptOf(String s) {
  final m = RegExp('^$_pt\$').firstMatch(s.trim());
  return m == null ? null : (_n(m[1]!), _n(m[2]!));
}

bool _same(String a, String b) {
  for (final t in [-2.3, -0.7, 0.4, 1.6, 3.1]) {
    if (!near(_e(_rhs(a), {'x': t}), _e(_rhs(b), {'x': t}))) return false;
  }
  return true;
}

/// 'k < 25' 꼴 범위 글이 조건 [cond] 와 같은 범위인지.
bool _rangeOk(String a, bool Function(double k) cond, [String v = 'k']) {
  final m = RegExp('^$v (<|>|≤|≥|=) (.+)\$').firstMatch(a);
  if (m == null) return false;
  final t = _n(m[2]!);
  bool inSet(double k) => switch (m[1]!) { '<' => k < t, '>' => k > t, '≤' => k <= t, '≥' => k >= t, _ => (k - t).abs() < 1e-12 };
  for (final d in [-3.0, -1.0, -0.25, 0.0, 0.25, 1.0, 3.0]) {
    if (inSet(t + d) != cond(t + d)) return false;
  }
  return true;
}

/// 고르기·친 답 [a] 가 문제 [p] 의 조건에 맞는지. 모르는 꼴이면 null.
bool? qfnOk(ElemProblem p, String a) {
  final q = p.prompt;
  RegExpMatch? m;
  bool rx(String pat) => (m = RegExp(pat).firstMatch(q)) != null;
  String g(int i) => m![i]!;
  double av() => _e(a);
  bool isN(double v) => near(av(), v);

  // ───── 그래프만 보고 읽기 ─────
  if (rx('^그림은 꼭짓점이 $_pt이고 (아래로|위로) 볼록한 이차함수 y = f\\(x\\)의 그래프예요\\. 이차방정식 f\\(x\\) = 0의 서로 다른 실근의 개수는\\?\$')) {
    final vq = _n(g(2)), down = g(3) == '아래로';
    final f = p.figure;
    if (f is! ElemPlaneFigure || f.parabolas.length != 1) return false;
    final c = f.parabolas.single;
    if (!near(c.p, _n(g(1))) || !near(c.q, vq) || (c.a > 0) != down) return false;
    final n = vq.abs() < 1e-9 ? 1 : ((down && vq < 0) || (!down && vq > 0) ? 2 : 0);
    return isN(n.toDouble());
  }
  // ───── 이차함수의 뜻 · y = ax^{2} ─────
  if (rx(r'^다음 중 y가 x에 대한 이차함수인 것은\?$')) {
    if (!a.startsWith('y = ')) return false;
    try {
      final c = _co(a.substring(4));
      return c != null && c[0].abs() > 1e-9;
    } on FormatException {
      return false;
    }
  }
  if (rx(r'^이차함수 f\(x\) = (.+)에 대하여 f\((.+)\)의 값은\?$')) return isN(_e(g(1), {'x': _n(g(2))}));
  if (rx(r'^이차함수 f\(x\) = (.+)에서 f\((.+)\) = (.+)일 때, 상수 a의 값은\?$')) return near(_e(g(1), {'x': _n(g(2)), 'a': av()}), _n(g(3)));
  if (rx(r'^y = (.+)[이가] x에 대한 이차함수가 아닐 때, 상수 a의 값은\?$')) {
    final c = _co(g(1), {'a': av()});
    return c != null && c[0].abs() < 1e-9;
  }
  if (rx('^(?:그림은 )?이차함수 y = ax\\^\\{2\\}의 그래프(?:예요\\. 그래프)?가 점 P?$_pt[을를] 지날 때, 상수 a의 값은\\?\$')) {
    return near(av() * _n(g(1)) * _n(g(1)), _n(g(2)));
  }
  if (rx(r'^다음 이차함수 중 그래프의 폭이 가장 (좁은|넓은) 것은\?$')) {
    double lead(String f) => _co(_rhs(f))![0].abs();
    final all = [for (final c in p.choices!) lead(c)];
    final best = g(1) == '좁은' ? all.reduce(max) : all.reduce(min);
    return near(lead(a), best) && all.where((v) => near(v, best)).length == 1;
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프와 x축에 대하여 대칭인 그래프를 나타내는 이차함수의 식은\?$')) {
    final f = _rhs(g(1));
    return _same(a, '−($f)');
  }
  // ───── 평행이동 ─────
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프를 (?:x축의 방향으로 (−?\d+)만큼)?(?:, )?(?:y축의 방향으로 (−?\d+)만큼)? 평행이동한 그래프를 나타내는 이차함수의 식은\?$')) {
    final f = _rhs(g(1));
    final dx = m![2] == null ? 0.0 : _n(m![2]!), dy = m![3] == null ? 0.0 : _n(m![3]!);
    for (final t in [-2.3, 0.4, 1.6, 3.1]) {
      if (!near(_e(_rhs(a), {'x': t}), _e(f, {'x': t - dx}) + dy)) return false;
    }
    return true;
  }
  if (rx('^이차함수 (y = [^가-힣]+)의 그래프를 y축의 방향으로 q만큼 평행이동한 그래프가 점 $_pt[을를] 지날 때, q의 값은\\?\$')) {
    return near(_e(_rhs(g(1)), {'x': _n(g(2))}) + av(), _n(g(3)));
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프를 x축의 방향으로 m만큼, y축의 방향으로 n만큼 평행이동하면 이차함수 (y = [^가-힣]+)의 그래프와 겹쳐요\. m \+ n의 값은\?$')) {
    final c1 = _co(_rhs(g(1)))!, c2 = _co(_rhs(g(2)))!;
    if (!near(c1[0], c2[0])) return false;
    final (p1, q1) = _vertex(_rhs(g(1)))!;
    final (p2, q2) = _vertex(_rhs(g(2)))!;
    return isN(p2 - p1 + q2 - q1);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프를 x축의 방향으로 (−?\d+)만큼, y축의 방향으로 (−?\d+)만큼 평행이동한 그래프가 y축과 만나는 점의 y좌표는\?$')) {
    return isN(_e(_rhs(g(1)), {'x': -_n(g(2))}) + _n(g(3)));
  }
  // ───── 꼭짓점 · 축 · 성질 ─────
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프의 꼭짓점의 좌표는\?$')) {
    final (vx, vy) = _vertex(_rhs(g(1)))!;
    final pa = _ptOf(a);
    return pa != null && near(pa.$1, vx) && near(pa.$2, vy);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프의 꼭짓점의 x좌표는\?$')) return isN(_vertex(_rhs(g(1)))!.$1);
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프의 축의 방정식이 x = □일 때, □ 안에 알맞은 수는\?$')) return isN(_vertex(_rhs(g(1)))!.$1);
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프가 y축과 만나는 점의 y좌표는\?$')) return isN(_e(_rhs(g(1)), {'x': 0}));
  if (rx(r'^그림은 이차함수 y = a\(x − p\)\^\{2\} \+ q의 그래프예요\. 꼭짓점이 ' '$_pt' r'이고 점 P' '$_pt' r'[을를] 지날 때, 상수 a의 값은\?$')) {
    final pp = _n(g(1)), qq = _n(g(2)), s = _n(g(3)), t = _n(g(4));
    return near(av() * (s - pp) * (s - pp) + qq, t);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)에서 x의 값이 증가할 때 y의 값은 (증가|감소)하는 x의 범위는\?$')) {
    final f = _rhs(g(1));
    final (vx, _) = _vertex(f)!;
    final up = g(2) == '증가';
    final c = _co(f)!;
    // 기울기 2a(x − p) 의 부호로 판단.
    return _rangeOk(a, (x) => up ? 2 * c[0] * (x - vx) > 0 : 2 * c[0] * (x - vx) < 0, 'x');
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프의 꼭짓점은 제몇사분면 위에 있을까요\? \(숫자로 답하기\)$')) {
    final (vx, vy) = _vertex(_rhs(g(1)))!;
    if (vx.abs() < 1e-9 || vy.abs() < 1e-9) return false;
    final qd = vx > 0 ? (vy > 0 ? 1 : 4) : (vy > 0 ? 2 : 3);
    return isN(qd.toDouble());
  }
  if (rx('^이차함수 (y = [^가-힣]+)의 그래프 위의 점 $_pt[와과] 축에 대하여 대칭인 점의 x좌표는\\?\$')) {
    final f = _rhs(g(1));
    if (!near(_e(f, {'x': _n(g(2))}), _n(g(3)))) return false;
    return isN(2 * _vertex(f)!.$1 - _n(g(2)));
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)[을를] y = (?:a)?\(x − p\)\^\{2\} \+ q 꼴로 나타낼 때, (q|p \+ q)의 값은\?$')) {
    final (vx, vy) = _vertex(_rhs(g(1)))!;
    return isN(g(2) == 'q' ? vy : vx + vy);
  }
  if (rx(r'^그림은 이차함수 y = x\^\{2\} \+ bx \+ c의 그래프예요\. 꼭짓점이 ' '$_pt' r'일 때, b \+ c의 값은\?$')) {
    final pp = _n(g(1)), qq = _n(g(2));
    return isN(-2 * pp + pp * pp + qq);
  }
  if (rx(r'^다음 중 이차함수 (y = [^가-힣]+)의 그래프는\?$')) return _same(a, g(1));
  // ───── 최댓값 · 최솟값 · 식 구하기 ─────
  if (rx(r'^이차함수 (y = [^가-힣]+)의 (최솟값|최댓값)은\?$')) {
    final f = _rhs(g(1));
    final c = _co(f)!;
    if ((g(2) == '최솟값') != (c[0] > 0)) return false;
    return isN(_vertex(f)!.$2);
  }
  if (rx(r'^이차함수 y = x\^\{2\} \+ ax \+ b가 x = (−?\d+)일 때 최솟값 (−?\d+)[을를] 가질 때, 상수 a, b에 대하여 a \+ b의 값은\?$')) {
    final pp = _n(g(1)), qq = _n(g(2));
    return isN(-2 * pp + pp * pp + qq);
  }
  if (rx(r'^이차함수 y = (.+)의 최댓값이 (−?\d+)일 때, 상수 k의 값은\?$')) {
    final f = g(1);
    final c = _co(f, {'k': av()})!;
    return c[0] < 0 && near(_vertex(f, {'k': av()})!.$2, _n(g(2)));
  }
  if (rx('^그래프의 꼭짓점의 좌표가 $_pt이고 점 $_pt[을를] 지나는 이차함수의 식은\\?\$')) {
    final f = _rhs(a);
    final v = _vertex(f);
    return v != null && near(v.$1, _n(g(1))) && near(v.$2, _n(g(2))) && near(_e(f, {'x': _n(g(3))}), _n(g(4)));
  }
  if (rx('^그래프의 축의 방정식이 x = $_num이고 두 점 $_pt, $_pt[을를] 지나는 이차함수의 식은\\?\$')) {
    final f = _rhs(a);
    final v = _vertex(f);
    return v != null && near(v.$1, _n(g(1))) && near(_e(f, {'x': _n(g(2))}), _n(g(3))) && near(_e(f, {'x': _n(g(4))}), _n(g(5)));
  }
  if (rx('^이차함수 y = ax\\^\\{2\\} \\+ bx \\+ c의 그래프가 세 점 $_pt, $_pt, $_pt[을를] 지날 때, 상수 b의 값은\\?\$')) {
    // 세 점으로 a, b, c 를 푼다(x 좌표 0, 1, −1 이 아니어도 되게 일반 풀이).
    final xs = [_n(g(1)), _n(g(3)), _n(g(5))], ys = [_n(g(2)), _n(g(4)), _n(g(6))];
    double l(int i, double x) {
      var v = 1.0;
      for (var j = 0; j < 3; j++) {
        if (j != i) v *= (x - xs[j]) / (xs[i] - xs[j]);
      }
      return v;
    }
    final c = coefs((x) => ys[0] * l(0, x) + ys[1] * l(1, x) + ys[2] * l(2, x))!;
    return isN(c[1]);
  }
  if (rx(r'^그림과 같은 포물선을 그래프로 하는 이차함수의 식은\?$')) {
    final par = (p.figure! as ElemPlaneFigure).parabolas.single;
    final vtx = _ptOf(par.vertexLabel ?? ''), yi = _ptOf(par.yIntLabel ?? '');
    if (vtx == null || yi == null) return false;
    final f = _rhs(a);
    final v = _vertex(f);
    return v != null && near(v.$1, vtx.$1) && near(v.$2, vtx.$2) && near(_e(f, {'x': yi.$1}), yi.$2);
  }
  if (rx(r'^이차함수 y = (.+)의 그래프의 꼭짓점의 좌표가 ' '$_pt' r'일 때, □ 안에 알맞은 자연수는\?$')) {
    final f = g(1).replaceAll('□', '($a)');
    final v = _vertex(f);
    return av() > 0 && isIntValue(av()) && v != null && near(v.$1, _n(g(2))) && near(v.$2, _n(g(3)));
  }
  // ───── 활용 ─────
  if (rx(r'^합이 (\d+)인 두 수의 곱의 최댓값은\?$')) return isN(_vertex('x(${g(1)} − x)')!.$2);
  if (rx(r'^둘레의 길이가 (\d+) cm인 직사각형의 넓이의 최댓값은 몇 cm²일까요\?$')) return isN(_vertex('x(${g(1)} ÷ 2 − x)')!.$2);
  if (rx(r'^차가 (\d+)인 두 수의 곱의 최솟값은\?$')) return isN(_vertex('x(x + ${g(1)})')!.$2);
  if (rx(r'^x \+ y = (\d+)일 때, x\^\{2\} \+ y\^\{2\}의 최솟값은\?$')) return isN(_vertex('x^{2} + (${g(1)} − x)^{2}')!.$2);
  if (rx(r'^.*초속 (\d+) m로 쏘아 올린 공의 x초 후의 높이\(m\)는 (.+)(?:이에요|예요)\. 공이 가장 높이 (올라갔을 때의 높이는 몇 m|올라가는 것은 몇 초 후)일까요\?$')) {
    final v = _vertex(g(2))!;
    final c = _co(g(2))!;
    if (!near(c[1], _n(g(1))) || !near(c[0], -5)) return false;
    return isN(g(3).startsWith('올라갔을') ? v.$2 : v.$1);
  }
  if (rx(r'^그림과 같이 이차함수 (y = [^가-힣]+)의 그래프의 꼭짓점을 A, y축과 만나는 점을 B라 할 때, 삼각형 AOB의 넓이는\? \(O는 원점\)$')) {
    final f = _rhs(g(1));
    final (vx, _) = _vertex(f)!;
    return isN(_e(f, {'x': 0}).abs() * vx.abs() / 2);
  }
  if (rx(r'^길이가 (\d+) m인 울타리로 한쪽 면이 벽인 직사각형 모양의 우리를 만들려고 해요\. 벽에 수직인 변의 길이를 x m라 할 때, 우리의 넓이의 최댓값은 몇 m²일까요\?$')) {
    return isN(_vertex('x(${g(1)} − 2x)')!.$2);
  }

  // ───── 그래프와 x축 ─────
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프가 x축과 만나는 두 점의 x좌표 중 (큰|작은) 것은\?$')) {
    final r = _roots(_co(_rhs(g(1)))!);
    return r.length == 2 && isN(g(2) == '큰' ? r[1] : r[0]);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프가 x축과 만나는 두 점 사이의 거리는\?$')) {
    final r = _roots(_co(_rhs(g(1)))!);
    return r.length == 2 && isN(r[1] - r[0]);
  }
  if (rx(r'^(?:이차함수 )?(y = [^가-힣]+)의 그래프가 x축과 만나는 두 점의 x좌표의 합은\?$')) {
    final r = _roots(_co(_rhs(g(1)))!);
    return r.length == 2 && isN(r[0] + r[1]);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프에서 이차방정식 (.+) = 0의 해와 같은 것은\?$')) {
    return _same(g(1), g(2)) && a == '그래프가 x축과 만나는 점의 x좌표';
  }
  if (rx('^그림과 같이 이차함수 y = x\\^\\{2\\} \\+ bx \\+ c의 그래프가 x축과 두 점 $_pt, $_pt에서 만날 때, 축의 방정식 x = □에서 □ 안에 알맞은 수는\\?\$')) {
    // 그림의 x절편 이름표도 글과 같아야 한다.
    final f = p.figure;
    if (f is ElemPlaneFigure && f.parabolas.single.xIntLabels.join('|') != '(${g(1)}, ${g(2)})|(${g(3)}, ${g(4)})') return false;
    return near(_n(g(2)), 0) && near(_n(g(4)), 0) && isN((_n(g(1)) + _n(g(3))) / 2);
  }
  if (rx('^이차함수 y = (a.+)의 그래프가 점 $_pt[을를] 지날 때, 상수 a의 값은\\? \\(x축과 두 점 $_pt, $_pt에서 만나요\\)\$')) {
    final f = g(1);
    return near(_e(f, {'a': av(), 'x': _n(g(2))}), _n(g(3))) && near(_e(f, {'a': 1, 'x': _n(g(4))}), 0) && near(_e(f, {'a': 1, 'x': _n(g(6))}), 0);
  }
  if (rx('^그래프가 x축과 두 점 $_pt, $_pt에서 만나고 점 $_pt[을를] 지나는 이차함수의 식은\\?\$')) {
    final f = _rhs(a);
    final c = _co(f);
    return c != null && c[0].abs() > 1e-9 && near(_e(f, {'x': _n(g(1))}), 0) && near(_e(f, {'x': _n(g(3))}), 0) && near(_e(f, {'x': _n(g(5))}), _n(g(6)));
  }
  if (rx('^이차함수 y = (.+)의 그래프가 x축과 점 $_pt에서 만날 때, x축과 만나는 다른 한 점의 x좌표는\\? \\(k는 상수\\)\$')) {
    final f = g(1), x0 = _n(g(2));
    final k = -_e(f, {'x': x0, 'k': 0});
    final r = _roots(_co(f, {'k': k})!);
    final other = r.where((t) => !near(t, x0)).toList();
    return other.length == 1 && isN(other.single);
  }
  // ───── 판별식 ─────
  if (rx(r'^이차방정식 (.+) = 0의 판별식 D = b\^\{2\} − 4ac의 값은\?$')) return isN(_disc(_co(g(1))!));
  if (rx(r'^이차방정식 (.+) = 0의 서로 다른 실근의 개수는\?$')) return isN(_roots(_co(g(1))!).length.toDouble());
  if (rx(r'^(?:이차함수 )?(y = [^가-힣]+)의 그래프와 x축의 교점의 개수는\?$')) return isN(_roots(_co(_rhs(g(1)))!).length.toDouble());
  if (rx(r'^다음 이차함수 중 그래프가 x축과 만나지 않는 것은\?$')) return _disc(_co(_rhs(a))!) < -1e-9;
  if (rx(r'^다음 이차방정식 중 실근이 없는 것은\?$')) {
    if (!a.endsWith(' = 0')) return false;
    return _disc(_co(a.substring(0, a.length - 4))!) < -1e-9;
  }
  if (rx(r'^이차함수 y = (.+)의 그래프가 x축에 접할 때, (?:상수 k의 값은|□ 안에 알맞은 수는)\?$')) {
    final f = g(1).replaceAll('□', '($a)');
    return _disc(_co(f, {'k': av()})!).abs() < 1e-9;
  }
  if (rx(r'^이차방정식 (.+) = 0이 중근을 가질 때, □ 안에 알맞은 양수는\?$')) {
    return av() > 0 && _disc(_co(g(1).replaceAll('□', '($a)'))!).abs() < 1e-9;
  }
  if (rx(r'^이차함수 y = (.+)의 그래프가 x축과 (서로 다른 두 점에서 만날|만나지 않을) 때, 상수 k의 값의 범위는\?$')) {
    final f = g(1), two = g(2).startsWith('서로');
    return _rangeOk(a, (k) => two ? _disc(_co(f, {'k': k})!) > 1e-12 : _disc(_co(f, {'k': k})!) < -1e-12);
  }
  if (rx(r'^이차함수 y = (.+)의 그래프가 x축과 만나지 않도록 하는 정수 k의 최솟값은\?$')) {
    final f = g(1);
    return isIntValue(av()) && _disc(_co(f, {'k': av()})!) < -1e-9 && _disc(_co(f, {'k': av() - 1})!) >= -1e-9;
  }
  if (rx(r'^이차함수 y = (.+)의 그래프가 x축과 서로 다른 두 점에서 만나도록 하는 자연수 k의 개수는\?$')) {
    final f = g(1);
    var n = 0;
    for (var k = 1; k <= 2000; k++) {
      if (_disc(_co(f, {'k': k.toDouble()})!) > 1e-9) n++;
    }
    return n < 2000 && isN(n.toDouble());
  }
  if (rx('^이차함수 y = x\\^\\{2\\} \\+ bx \\+ c의 그래프가 x축과 두 점 $_pt, $_pt에서 만날 때, (b \\+ c의 값|꼭짓점의 y좌표)[은는]\\?\$')) {
    final m1 = _n(g(1)), m2 = _n(g(3));
    if (!near(_n(g(2)), 0) || !near(_n(g(4)), 0)) return false;
    final f = '(x − ($m1))(x − ($m2))';
    final c = _co(f)!;
    return isN(g(5).startsWith('b') ? c[1] + c[2] : _vertex(f)!.$2);
  }
  // ───── 포물선과 직선 ─────
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프와 직선 y = (−?\d+)의 교점의 개수는\?$')) {
    return isN(_roots(_diff(_rhs(g(1)), g(2))!).length.toDouble());
  }
  if (rx(r'^(?:이차함수 (y = [^가-힣]+)의 그래프와 직선 y = (.+)[이가] 만나는 두 점의 x좌표 중 (큰|작은) 것은\?)$')) {
    final r = _roots(_diff(_rhs(g(1)), g(2))!);
    return r.length == 2 && isN(g(3) == '큰' ? r[1] : r[0]);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프와 직선 y = k가 한 점에서 만날 때, 상수 k의 값은\?$')) {
    return _disc(_diff(_rhs(g(1)), a)!).abs() < 1e-9;
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프와 직선 y = k가 서로 다른 두 점에서 만날 때, 상수 k의 값의 범위는\?$')) {
    final f = _rhs(g(1));
    return _rangeOk(a, (k) => _disc(_diff(f, '$k'.replaceAll('-', '−'))!) > 1e-12);
  }
  if (rx(r'^이차함수 (y = [^가-힣]+)의 그래프와 직선 y = k가 만나지 않도록 하는 정수 k의 최댓값은\?$')) {
    final f = _rhs(g(1));
    bool none(double k) => _disc(_diff(f, '($k)'.replaceAll('-', '−'))!) < -1e-9;
    return isIntValue(av()) && none(av()) && !none(av() + 1);
  }
  if (rx(r'^(?:그림과 같이 )?직선 y = (.+)[이가] 이차함수 y = (.+)의 그래프에 (?:점 T에서 )?접할 때, 상수 k의 값은\?$')) {
    final ok = _disc(_diff(g(2), g(1), {'k': av()})!).abs() < 1e-9;
    if (!ok) return false;
    final fig = p.figure;
    if (fig is ElemPlaneFigure && fig.points.isNotEmpty) {
      // 그림의 접점 T 가 두 그래프 위에 있어야 한다.
      final (_, tx, ty) = fig.points.single;
      return near(_e(g(1), {'x': tx.toDouble(), 'k': av()}), ty.toDouble()) && near(_e(g(2), {'x': tx.toDouble(), 'k': av()}), ty.toDouble());
    }
    return true;
  }
  if (rx(r'^이차함수 y = x\^\{2\}의 그래프와 직선 y = (.+)[이가] 만나는 두 점 중 x좌표가 큰 점의 y좌표는\?$')) {
    final r = _roots(_diff('x^{2}', g(1))!);
    return r.length == 2 && isN(r[1] * r[1]);
  }
  if (rx(r'^그림은 이차함수 (y = [^가-힣]+)의 그래프와 직선 y = (.+)(?:이에요|예요)\. 두 그래프가 만나는 두 점 P, Q의 x좌표의 곱은\?$')) {
    final r = _roots(_diff(_rhs(g(1)), g(2))!);
    return r.length == 2 && isN(r[0] * r[1]);
  }
  if (rx(r'^그림과 같이 이차함수 (y = [^가-힣]+)의 그래프가 x축과 만나는 두 점을 A, B, 꼭짓점을 C라 할 때, 삼각형 ABC의 넓이는\?$')) {
    final f = _rhs(g(1));
    final r = _roots(_co(f)!);
    return r.length == 2 && isN((r[1] - r[0]) * _vertex(f)!.$2.abs() / 2);
  }
  if (rx(r'^이차함수 y = (.+)의 그래프의 축의 방정식이 x = (−?\d+)(?:이에요|예요)\. □ 안에 알맞은 수는\?$')) {
    return near(_vertex(g(1).replaceAll('□', '($a)'))!.$1, _n(g(2)));
  }
  if (rx(r'^그림과 같이 이차함수 y = (.+)의 그래프와 직선 y = (−?\d+)[이가] 두 점 P, Q에서 만나요\. 선분 PQ의 길이가 (\d+)일 때, 상수 k의 값은\?$')) {
    final r = _roots(_diff(g(1), g(2), {'k': av()})!);
    if (r.length != 2 || !near(r[1] - r[0], _n(g(3)))) return false;
    final f = p.figure! as ElemPlaneFigure;
    return f.points.every((pt) => near(_e(g(1), {'x': pt.$2.toDouble(), 'k': av()}), pt.$3.toDouble()));
  }
  // ───── 허수 ─────
  if (rx(r'^(√\{−\d+\})[을를] i를 써서 나타낸 것은\?$')) return CCalc.eval(a).near(CCalc.eval(g(1)));
  if (rx(r'^([^가-힣]+)의 값은\?(?: \(i\^\{2\} = −1\))?$') && g(1).contains('i')) return CCalc.eval(a).near(CCalc.eval(g(1)));
  if (rx(r'^이차방정식 (.+) = (.+)의 해를 i를 써서 나타낸 것은\?$')) {
    final rs = _cxAnswer(a);
    if (rs == null || rs.length != 2) return false;
    return rs.every((z) => CCalc.eval(g(1), {'x': z}).near(CCalc.eval(g(2), {'x': z}))) && !rs[0].near(rs[1]);
  }
  if (rx(r'^이차방정식 (.+) = (.+)의 두 근을 x = (−?\d+) ± mi \(m > 0\)로 나타낼 때, m의 값은\?$')) {
    if (av() <= 0) return false;
    final z1 = Cx(_n(g(3)), av()), z2 = Cx(_n(g(3)), -av());
    return [z1, z2].every((z) => CCalc.eval(g(1), {'x': z}).near(CCalc.eval(g(2), {'x': z})));
  }
  if (rx(r'^이차방정식 (.+) = 0의 한 근이 (.+)일 때, 상수 k의 값은\? \(i\^\{2\} = −1\)$')) {
    final z = CCalc.eval(g(2));
    return CCalc.eval(g(1), {'x': z, 'k': Cx(av(), 0)}).near(const Cx(0, 0));
  }
  return null;
}

/// 'x = p ± qi' · 'x = ±3i' · 'x = 3i' 꼴 답의 근들.
List<Cx>? _cxAnswer(String a) {
  if (!a.startsWith('x = ')) return null;
  final t = a.substring(4);
  try {
    if (t.contains('±')) return [CCalc.eval(t.replaceFirst('±', '+')), CCalc.eval(t.replaceFirst('±', '−'))];
    return [CCalc.eval(t)];
  } on FormatException {
    return null;
  }
}

/// 정답이 조건에 맞고, 고르기의 다른 보기는 모두 틀린지. 모르는 꼴은 다항식 · 이차방정식 검산기로 넘긴다.
String? verifyQfn(ElemProblem p) {
  final fig = p.figure;
  if (fig is ElemPlaneFigure && fig.parabolas.isNotEmpty) {
    final why = planeFigureProblem(fig, answer: p.answer) ?? graphMatchesPrompt(p.prompt, fig);
    if (why != null) return '그림: $why';
  }
  final a = RegExp(r'^-?\d+/\d+$').hasMatch(p.answer) ? '{${p.answer.replaceAll('-', '−')}}' : p.answer.replaceAll('-', '−');
  final ok = qfnOk(p, a);
  if (ok == null) return verifyAlg(p);
  if (!ok) return '정답이 조건에 맞지 않음';
  for (final c in p.choices ?? const <String>[]) {
    if (c == p.answer) continue;
    bool? r;
    try {
      r = qfnOk(p, c);
    } on FormatException {
      r = false;
    }
    if (r != false) return '다른 보기도 맞음: $c';
  }
  return null;
}

// ───────────────────────── 복소수 계산기 ─────────────────────────

class Cx {
  const Cx(this.re, this.im);
  final double re, im;
  Cx operator +(Cx o) => Cx(re + o.re, im + o.im);
  Cx operator -(Cx o) => Cx(re - o.re, im - o.im);
  Cx operator *(Cx o) => Cx(re * o.re - im * o.im, re * o.im + im * o.re);
  Cx operator /(Cx o) {
    final d = o.re * o.re + o.im * o.im;
    return Cx((re * o.re + im * o.im) / d, (im * o.re - re * o.im) / d);
  }

  Cx operator -() => Cx(-re, -im);
  bool near(Cx o) => (re - o.re).abs() < 1e-7 && (im - o.im).abs() < 1e-7;
  @override
  String toString() => '$re + ${im}i';
}

/// [Calc] 와 같은 문법에 허수단위 i 와 음수의 제곱근(√{−k} = √{k}i)을 더한 계산기.
class CCalc {
  CCalc(String src, [this.env = const {}]) : s = src.replaceAll(' ', '').replaceAll('-', '−');
  final String s;
  final Map<String, Cx> env;
  var i = 0;

  static Cx eval(String src, [Map<String, Cx> env = const {}]) {
    final c = CCalc(src, env);
    final v = c._expr();
    if (c.i != c.s.length) throw FormatException('남은 글: ${c.s.substring(c.i)} ($src)');
    return v;
  }

  String? get _ch => i < s.length ? s[i] : null;

  Cx _expr() {
    var v = _term();
    while (_ch == '+' || _ch == '−') {
      final op = _ch;
      i++;
      final t = _term();
      v = op == '+' ? v + t : v - t;
    }
    return v;
  }

  Cx _term() {
    var v = _unary();
    while (true) {
      if (_ch == '×') {
        i++;
        v = v * _unary();
      } else if (_ch == '÷') {
        i++;
        v = v / _unary();
      } else if (_ch != null && RegExp(r'[0-9√{(A-Za-z]').hasMatch(_ch!)) {
        v = v * _power();
      } else {
        return v;
      }
    }
  }

  Cx _unary() {
    if (_ch == '−') {
      i++;
      return -_unary();
    }
    if (_ch == '+') {
      i++;
      return _unary();
    }
    return _power();
  }

  Cx _power() {
    var v = _primary();
    while (_ch == '^') {
      i++;
      if (_ch != '{') throw const FormatException('^ 뒤에 { 없음');
      i++;
      final m = RegExp(r'\d+').matchAsPrefix(s, i)!;
      i = m.end;
      if (_ch != '}') throw const FormatException('^{ 닫힘 없음');
      i++;
      var r = const Cx(1, 0);
      for (var k = 0; k < int.parse(m[0]!); k++) {
        r = r * v;
      }
      v = r;
    }
    return v;
  }

  Cx _primary() {
    final c = _ch;
    if (c == null) throw FormatException('끝: $s');
    if (c == '√') {
      i++;
      if (_ch != '{') throw FormatException('√ 뒤에 { 없음: $s');
      i++;
      final v = _expr();
      if (_ch != '}') throw FormatException('√{ 닫힘 없음: $s');
      i++;
      if (v.im.abs() > 1e-12) throw FormatException('근호 안이 허수: $s');
      return v.re >= 0 ? Cx(sqrt(v.re), 0) : Cx(0, sqrt(-v.re));
    }
    if (c == '{') {
      i++;
      final n = _expr();
      if (_ch != '/') throw FormatException('분수 / 없음: $s');
      i++;
      final d = _expr();
      if (_ch != '}') throw FormatException('분수 닫힘 없음: $s');
      i++;
      return n / d;
    }
    if (c == '(') {
      i++;
      final v = _expr();
      if (_ch != ')') throw FormatException(') 없음: $s');
      i++;
      return v;
    }
    final m = RegExp(r'\d+(\.\d+)?').matchAsPrefix(s, i);
    if (m != null) {
      i = m.end;
      return Cx(double.parse(m[0]!), 0);
    }
    if (env.containsKey(c)) {
      i++;
      return env[c]!;
    }
    if (c == 'i') {
      i++;
      return const Cx(0, 1);
    }
    throw FormatException('모르는 글자 $c: $s');
  }
}

// ───────────────────────── 좌표평면 그림 검사 ─────────────────────────

String _fmt(double v) {
  final r = v.round();
  if ((v - r).abs() > 1e-9) return 'x';
  return r < 0 ? '−${-r}' : '$r';
}

String _ptS(double x, double y) => '(${_fmt(x)}, ${_fmt(y)})';

/// 포물선 그림의 이름표 · 점 · 직선이 실제 값과 맞는지, 눈금 안에 드는지, 답을 미리 보여 주지 않는지. 문제가 있으면 까닭.
String? planeFigureProblem(ElemPlaneFigure f, {String? answer}) {
  final r = f.range;
  bool inR(double x, double y) => x.abs() <= r + 1e-9 && y.abs() <= r + 1e-9;
  bool coordLabel(String l) => l.startsWith('(');
  final labels = <String>[];
  for (final c in f.parabolas) {
    if (c.a == 0) return '포물선 a = 0';
    final vy = c.q;
    if (c.vertexLabel != null) {
      labels.add(c.vertexLabel!);
      if (coordLabel(c.vertexLabel!) && c.vertexLabel != _ptS(c.p, c.q)) return '꼭짓점 이름표 ${c.vertexLabel} ≠ ${_ptS(c.p, c.q)}';
      if (!inR(c.p, vy)) return '꼭짓점이 눈금 밖';
    }
    if (c.axisLabel != null) {
      labels.add(c.axisLabel!);
      if (c.axisLabel != 'x = ${_fmt(c.p)}') return '축 이름표 ${c.axisLabel}';
      if (c.p.abs() > r) return '축이 눈금 밖';
    }
    final xs = c.xIntercepts;
    if (c.xIntLabels.isNotEmpty) {
      if (c.xIntLabels.length != xs.length) return 'x절편 이름표 수 ${c.xIntLabels.length} ≠ ${xs.length}';
      for (var k = 0; k < xs.length; k++) {
        final l = c.xIntLabels[k];
        labels.add(l);
        if (coordLabel(l) && l != _ptS(xs[k], 0)) return 'x절편 이름표 $l ≠ ${_ptS(xs[k], 0)}';
        if (xs[k].abs() > r) return 'x절편이 눈금 밖';
      }
    }
    if (c.yIntLabel != null) {
      final y0 = c.at(0);
      labels.add(c.yIntLabel!);
      if (coordLabel(c.yIntLabel!) && c.yIntLabel != _ptS(0, y0)) return 'y절편 이름표 ${c.yIntLabel} ≠ ${_ptS(0, y0)}';
      if (y0.abs() > r) return 'y절편이 눈금 밖';
    }
  }
  for (final (name, x, y) in f.points) {
    labels.add(name);
    if (coordLabel(name) && name != _ptS(x.toDouble(), y.toDouble())) return '점 이름표 $name ≠ ${_ptS(x.toDouble(), y.toDouble())}';
    if (!inR(x.toDouble(), y.toDouble())) return '점 $name 이 눈금 밖';
    final onCurve = f.parabolas.any((c) => near(c.at(x.toDouble()), y.toDouble()));
    final onLine = f.lines.any((l) => near(l.$1 * x + l.$2, y.toDouble()));
    if (f.parabolas.isNotEmpty && !onCurve) return '점 $name($x, $y) 이 포물선 위에 없음';
    if (f.lines.isNotEmpty && !onLine && name != 'P' && name != 'Q' && name != 'T') return '점 $name 이 직선 위에 없음';
    if (f.lines.isNotEmpty && f.parabolas.isNotEmpty && !onLine) return '교점 $name 이 직선 위에 없음';
  }
  if (answer != null) {
    final a = answer.replaceAll('-', '−');
    if (labels.contains(a)) return '답 $a 가 그림 이름표에';
  }
  return null;
}

/// 그림 보기: 보기마다 그림의 포물선이 보기 글의 함수와 같은지.
String? choiceFiguresProblem(ElemProblem p) {
  final figs = p.choiceFigures;
  if (figs == null) return null;
  final cs = p.choices!;
  if (figs.length != cs.length) return '보기 그림 수';
  for (var k = 0; k < cs.length; k++) {
    final f = figs[k];
    if (f is! ElemPlaneFigure || f.parabolas.length != 1) return '보기 그림 꼴';
    final c = f.parabolas.single;
    for (final t in [-2.3, 0.4, 1.6]) {
      if (!near(_e(_rhs(cs[k]), {'x': t}), c.at(t))) return '보기 ${cs[k]} 의 그림이 다른 포물선';
    }
    final why = planeFigureProblem(f);
    if (why != null) return '보기 ${cs[k]}: $why';
  }
  // 그림끼리 달라야 고를 수 있다.
  if ({for (final f in figs) elemFigureKey(f)}.length != figs.length) return '같은 그림 보기';
  return null;
}

/// 문제 글에 처음 나오는 「이차함수 y = …」(미지수 없는 식)가 있으면, 그림의 포물선 중 하나가 그 함수여야 한다.
String? graphMatchesPrompt(String prompt, ElemPlaneFigure f) {
  final m = RegExp(r'이차함수 (y = [^가-힣]+?)(?:의 |[을를이가] |에서 )').firstMatch(prompt);
  if (m == null) return null;
  final e = _rhs(m[1]!);
  final ts = [-2.3, 0.4, 1.6, 3.1];
  final List<double> vs;
  try {
    vs = [for (final t in ts) _e(e, {'x': t})];
  } catch (_) {
    return null; // a, k 처럼 정해지지 않은 글자가 있는 식
  }
  for (final c in f.parabolas) {
    var all = true;
    for (var k = 0; k < ts.length; k++) {
      if (!near(c.at(ts[k]), vs[k])) all = false;
    }
    if (all) return null;
  }
  return '그림의 포물선이 문제의 ${m[1]} 와 다름';
}

bool _isGraph(ElemFigure? f) => f is ElemPlaneFigure && f.parabolas.isNotEmpty;

/// 단원 [unitId] 의 문항 중 그래프 그림(또는 그래프 보기)이 붙은 비율과 트리별 그래프 문항 수([seeds] 회분, 회마다 30문항).
(double, Map<String, int>) graphShare(ElemUnit u, int seeds) {
  var all = 0, g = 0;
  final per = <String, int>{};
  for (final t in u.allTrees) {
    per[t.id] = 0;
    for (final s in t.stages) {
      for (var seed = 0; seed < seeds; seed++) {
        for (final p in s.buildSet(Random(seed), count: 30)) {
          all++;
          if (_isGraph(p.figure) || (p.choiceFigures?.any(_isGraph) ?? false)) {
            g++;
            per[t.id] = per[t.id]! + 1;
          }
        }
      }
    }
  }
  return (g / all, per);
}
