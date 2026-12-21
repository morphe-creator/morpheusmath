/// 고3 「기하」 2단원 「평면벡터」 (고3 과정 grade 12, 2022 개정 기하 둘째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-vec.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_vec_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2) → 대단원 평가.
///
/// 소단원
/// - 고3-벡터-01 벡터의 연산 (같은 벡터 · 덧셈 · 뺄셈 · 실수배, 평행 조건, 내분점의 위치벡터)
/// - 고3-벡터-02 평면벡터의 성분 (위치벡터 · 성분 · 크기, 평행 조건, 일차결합)
/// - 고3-벡터-03 평면벡터의 내적 (|a⃗||b⃗|cos θ · 성분, 수직 조건, 크기 전개, 두 벡터가 이루는 각)
/// - 고3-벡터-04 직선과 원의 방정식 (방향벡터 · 법선벡터, 두 직선이 이루는 각, |p⃗ − c⃗| = r, (p⃗ − a⃗) · (p⃗ − b⃗) = 0)
///
/// 벡터는 글자 뒤 화살표 결합 문자(U+20D7)로 쓴다: a⃗, AB⃗. 화면은 ElemVectorText가 화살표를 얹고, 읽어 주기는 「벡터 a」로 읽는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 기하 「벡터」 성취기준(번호는 반영 전 교육과정 문서로 확인).
const List<String> _codesOp = ['12기하02-01'];
const List<String> _codesComp = ['12기하02-02'];
const List<String> _codesDot = ['12기하02-03'];
const List<String> _codesLine = ['12기하02-04'];
const List<String> _codesAll = ['12기하02-01', '12기하02-02', '12기하02-03', '12기하02-04'];

// ───────────────────────── 글 도구 ─────────────────────────

final String _a = vv('a'), _b = vv('b');

/// 성분 벡터 글 a⃗ = (x, y).
String vcT(String name, int x, int y) => '${vv(name)} = ${comp([x, y])}';

/// 일차식 m + 2 · n − 1 꼴.
String _plus(String v, int k) => k == 0 ? v : (k > 0 ? '$v + $k' : '$v − ${-k}');

/// 계수 k의 괄호 곱 k(…) 글(1이면 괄호만, −1이면 −(…)).
String _kPar(int k, String body) => k == 1 ? '($body)' : (k == -1 ? '−($body)' : '${numText(k)}($body)');

/// 곱 글 a × b(음수 b는 괄호).
String vTimes(int a, int b) => '${numText(a)} × ${b < 0 ? '(${numText(b)})' : '$b'}';

/// 두 곱의 합(차) 글 a × b + c × d: c가 음수이면 부호를 앞으로 뺀다.
String vPS(int a, int b, int c, int d, {bool minus = false}) {
  final neg = (c < 0) != minus;
  return '${vTimes(a, b)} ${neg ? '−' : '+'} ${vTimes(c.abs(), d)}';
}

/// 「+ −」 · 「− −」 겹침을 고친다.
String vFix(String s) => s.replaceAll('+ −', '− ').replaceAll('− −', '+ ');

/// 계수 1은 생략한 k AB⃗.
String _kv(int k, String name) => k == 1 ? vv(name) : '$k${vv(name)}';

/// 상수항 글 「 + c」 · 「 − c」(0이면 빈칸).
String _cst(int c) => c == 0 ? '' : (c > 0 ? ' + $c' : ' − ${-c}');

int vDot(List<int> u, List<int> v) => u[0] * v[0] + u[1] * v[1];
int vN2(List<int> u) => vDot(u, u);

/// 0이 아닌 작은 정수.
int _nz(Random r, int m) => sgnRnd(r, 1, m);

List<int> vRand(Random r, int m) {
  while (true) {
    final v = [rnd(r, -m, m), rnd(r, -m, m)];
    if (v[0] != 0 || v[1] != 0) return v;
  }
}

/// 다각형 그림(꼭짓점 순서대로 이은 윤곽).
GeoSketch vPolySk(List<(String, double, double)> vs, {bool close = true}) {
  final g = GeoSketch();
  for (final (n, x, y) in vs) {
    g.pt(n, x, y);
  }
  if (close) g.poly = [for (final v in vs) v.$1];
  for (var i = 0; i < vs.length - (close ? 0 : 1); i++) {
    g.seg(vs[i].$1, vs[(i + 1) % vs.length].$1);
  }
  return g;
}

const List<(String, double, double)> kPgram = [('A', 0, 0), ('B', 4, 0), ('C', 5.4, 2.8), ('D', 1.4, 2.8)];
const List<(String, double, double)> kSquare = [('A', 0, 0), ('B', 3, 0), ('C', 3, 3), ('D', 0, 3)];
const List<(String, double, double)> kTri = [('A', 1.6, 2.77), ('B', 0, 0), ('C', 3.2, 0)];
final List<(String, double, double)> _hex = [
  for (var i = 0; i < 6; i++) ('ABCDEF'[i], 2 * cos(pi + i * pi / 3), 2 * sin(pi + i * pi / 3)),
];

ElemGeoFigure vFig(List<(String, double, double)> vs) => vPolySk(vs).build();

/// 해설 그림: 다각형 위에 화살표 하나(시점 → 종점).
ElemGeoFigure _figArrow(List<(String, double, double)> vs, String from, String to, {String caption = ''}) {
  final g = vPolySk(vs);
  g.arrow(from, to, head: 0.3);
  return g.build(caption: caption);
}

// ───────────────────────── 평행사변형 벡터 엔진 ─────────────────────────

/// 평행사변형 ABCD의 꼭짓점(셈용 정수 좌표): A(0, 0), B(1, 0), C(1, 1), D(0, 1).
const Map<String, List<int>> _pg = {'A': [0, 0], 'B': [1, 0], 'C': [1, 1], 'D': [0, 1]};

List<int> _pv(String n) => [_pg[n[1]]![0] - _pg[n[0]]![0], _pg[n[1]]![1] - _pg[n[0]]![1]];
final List<String> _pgNames = [for (final p in 'ABCD'.split('')) for (final q in 'ABCD'.split('')) if (p != q) '$p$q'];

bool _same(List<int> u, List<int> v) => u[0] == v[0] && u[1] == v[1];

/// 시점이 [start]이고 [v]와 같은 벡터 이름(없으면 null).
String? _from(String start, List<int> v) {
  for (final n in _pgNames) {
    if (n[0] == start && _same(_pv(n), v)) return n;
  }
  return null;
}

/// (식 글, 정답, 해설): u ± v가 평행사변형의 한 벡터가 되는 것만.
(String, String, String) pgExpr(Random r) {
  while (true) {
    final u = pick(r, _pgNames), v = pick(r, _pgNames);
    final minus = r.nextBool();
    if (u == v) continue;
    final w = minus ? [-_pv(v)[0], -_pv(v)[1]] : _pv(v);
    final v2 = _from(u[1], w);
    if (v2 == null) continue;
    final res = '${u[0]}${v2[1]}';
    if (res[0] == res[1]) continue;
    final expr = '${vv(u)} ${minus ? '−' : '+'} ${vv(v)}';
    final steps = <String>[];
    final mid = minus ? '${v[1]}${v[0]}' : v;
    if (minus) steps.add('−${vv(v)} = ${jyo(vv(mid))}');
    if (mid != v2) steps.add('평행사변형의 마주 보는 변은 같은 벡터라서 ${vv(mid)} = ${jyo(vv(v2))}');
    final why = '${steps.isEmpty ? '' : '${steps.join(' ')} '}${vv(u)} + ${jeun(vv(v2))} 이어 그리면 ${jyo(vv(res))}';
    return (expr, vv(res), why);
  }
}

/// 정답과 다른 벡터가 되는 오답들(같은 벡터는 하나만).
List<String> pgWrong(String ans) {
  final a = _pv(ans.replaceAll(kVecArrow, ''));
  final seen = <String>[];
  final out = <String>[];
  for (final n in _pgNames) {
    final v = _pv(n);
    final k = '${v[0]},${v[1]}';
    if (_same(v, a) || seen.contains(k)) continue;
    seen.add(k);
    out.add(vv(n));
  }
  return out;
}

// ───────────────────────── 1. 벡터의 연산 ─────────────────────────

const List<GeoFact> _t1Facts = [
  ('크기와 방향이 각각 같은 두 벡터는 시점의 위치가 달라도 서로 같은 벡터이다.', true, '벡터는 크기와 방향만으로 정해져요. 평행이동해서 겹치면 같은 벡터예요.'),
  ('서로 다른 두 점 A, B에 대하여 AB⃗ = BA⃗이다.', false, 'BA⃗는 AB⃗와 크기는 같지만 방향이 반대라서 BA⃗ = −AB⃗예요.'),
  ('영벡터의 크기는 0이다.', true, '시점과 종점이 같은 벡터가 영벡터 0⃗이고, 크기는 0이에요.'),
  ('세 점 A, B, C에 대하여 AB⃗ + BC⃗ = AC⃗이다.', true, 'A에서 B로, 다시 B에서 C로 가면 A에서 C로 간 것과 같아요(삼각형법).'),
  ('세 점 A, B, C에 대하여 AB⃗ − AC⃗ = BC⃗이다.', false, 'AB⃗ − AC⃗ = CA⃗ + AB⃗ = CB⃗예요. 시점이 같은 두 벡터의 차는 빼는 벡터의 끝에서 빼이는 벡터의 끝으로 가요.'),
  ('두 벡터 a⃗, b⃗에 대하여 a⃗ + b⃗ = b⃗ + a⃗이다.', true, '평행사변형법으로 그리면 어느 순서로 더해도 같은 대각선이 나와요.'),
  ('실수 k와 벡터 a⃗에 대하여 |ka⃗| = k|a⃗|이다.', false, 'k가 음수이면 오른쪽이 음수가 돼요. |ka⃗| = |k||a⃗|예요.'),
  ('영벡터가 아닌 두 벡터 a⃗, b⃗가 서로 평행하면 b⃗ = ka⃗인 0이 아닌 실수 k가 있다.', true, '평행한 두 벡터는 방향이 같거나 반대라서 한쪽이 다른 쪽의 실수배예요.'),
  ('크기가 1인 벡터를 단위벡터라고 한다.', true, '단위벡터의 뜻이에요. 방향만 알려 주는 벡터예요.'),
  ('영벡터가 아니고 서로 평행하지 않은 두 벡터 a⃗, b⃗에 대하여 ma⃗ + nb⃗ = 0⃗이면 m = n = 0이다. (단, m, n은 실수이다.)', true,
      'm이 0이 아니면 a⃗가 b⃗의 실수배가 되어 두 벡터가 평행해져요. 그래서 m = 0이고, 이어서 n = 0이에요.'),
  ('영벡터가 아닌 벡터 a⃗에 대하여 −a⃗는 a⃗와 크기가 같고 방향이 반대인 벡터이다.', true, '−1배는 크기는 그대로 두고 방향만 뒤집어요.'),
  ('두 벡터 a⃗, b⃗에 대하여 |a⃗ + b⃗| = |a⃗| + |b⃗|가 항상 성립한다.', false,
      '삼각형의 두 변의 길이의 합은 나머지 한 변보다 길어서 보통 |a⃗ + b⃗|가 더 작아요. 등호는 두 벡터의 방향이 같을 때만 성립해요.'),
  ('영벡터가 아닌 벡터 a⃗에 대하여 벡터 2a⃗는 a⃗와 방향이 반대이다.', false, '양수배는 방향을 그대로 두고 크기만 바꿔요. 방향이 반대인 것은 음수배예요.'),
  ('평행사변형 ABCD에서 AB⃗ = CD⃗이다.', false, 'AB⃗와 CD⃗는 크기는 같지만 방향이 반대예요. AB⃗ = DC⃗예요.'),
];

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t1Facts);
    case 1:
      final (e, ans, why) = pgExpr(r);
      return gPick(r, '평행사변형 ABCD에서 ${jwa(e)} 같은 벡터는?', ans, pgWrong(ans)..shuffle(r), why, figure: vFig(kPgram));
    case 2:
      final (e, ans, why) = pgExpr(r);
      final ok = r.nextBool();
      final shown = ok ? ans : pick(r, pgWrong(ans));
      return gOx('평행사변형 ABCD에서 $e = $shown이다.', ok, why, figure: vFig(kPgram));
    default:
      while (true) {
        final k1 = pick(r, const [2, 3]), k2 = pick(r, const [1, 2, -1, -2, 3]);
        final s1 = _nz(r, 3), s2 = _nz(r, 3);
        final p = k1 + k2, q = k1 * s1 + k2 * s2;
        if (p == 0 || q == 0) continue;
        final ans = vlin([(p, 'a'), (q, 'b')]);
        final body = '${_kPar(k1, vlin([(1, 'a'), (s1, 'b')]))} ${k2 > 0 ? '+' : '−'} ${_kPar(k2.abs(), vlin([(1, 'a'), (s2, 'b')]))}';
        return gPick(r, '${jeul(body)} 간단히 하면?', ans,
            [vlin([(p, 'a'), (-q, 'b')]), vlin([(q, 'a'), (p, 'b')]), vlin([(p + 1, 'a'), (q, 'b')]), vlin([(p, 'a'), (q - 1, 'b')]), vlin([(k1 - k2, 'a'), (k1 * s1 - k2 * s2, 'b')])],
            '분배법칙으로 괄호를 풀고 $_a끼리, $_b끼리 모아요. ${jyo(ans)}');
      }
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final h = _nz(r, 4), k = _nz(r, 4), p = sgnRnd(r, 1, 7), q = sgnRnd(r, 1, 7);
      final m = p - h, n = q - k;
      return gInt(r, '서로 평행하지 않고 영벡터가 아닌 두 벡터 $_a, $_b에 대하여 (${_plus('m', h)})$_a + (${_plus('n', k)})$_b = ${vlin([(p, 'a'), (q, 'b')])}일 때, m + n의 값은? (단, m, n은 실수이다.)',
          m + n, [m - n, p + q, m * n, -(m + n)],
          '평행하지 않은 두 벡터로 나타내는 방법은 하나뿐이라 계수끼리 같아요. ${_plus('m', h)} = ${numText(p)}, ${_plus('n', k)} = ${jyo(numText(q))} '
          'm = ${numText(m)}, n = ${numText(n)}, m + n = ${jyo(numText(m + n))}');
    case 1:
      while (true) {
        final k1 = pick(r, const [2, 3, 4]), k2 = pick(r, const [1, 2, 3]);
        final s1 = _nz(r, 3), s2 = _nz(r, 3), t2 = _nz(r, 2);
        final p = k1 - k2 * t2, q = k1 * s1 - k2 * s2;
        if (p == 0 || q == 0) continue;
        final body = '${_kPar(k1, vlin([(1, 'a'), (s1, 'b')]))} − ${_kPar(k2, vlin([(t2, 'a'), (s2, 'b')]))}';
        return gInt(r, '$body = p$_a + q$_b일 때, p + q의 값은? (단, $_a, ${jeun(_b)} 서로 평행하지 않고 영벡터가 아니며, p, q는 실수이다.)', p + q, [k1 + k2, p - q, p + q + 2, -(p + q)],
            '괄호를 풀면 ${vlin([(k1, 'a'), (k1 * s1, 'b')])} − (${vlin([(k2 * t2, 'a'), (k2 * s2, 'b')])}) = ${jyo(vlin([(p, 'a'), (q, 'b')]))} p + q = ${jyo(numText(p + q))}');
      }
    case 2:
      final k = rnd(r, 2, 9);
      final v = r.nextInt(3);
      final (e, s2, res) = switch (v) {
        0 => ('${vv('AB')} + ${vv('AD')}', 2 * k * k, 'AC'),
        1 => ('${vv('AB')} − ${vv('AD')}', 2 * k * k, 'DB'),
        _ => ('${vv('AB')} + ${vv('BC')} + ${vv('CD')}', k * k, 'AD'),
      };
      return gLen(r, '한 변의 길이가 $k인 정사각형 ABCD에서 |$e|의 값은?', s2, [k * k, 4 * k * k, 3 * k * k],
          '$e = ${jyo(vv(res))} ${v == 2 ? '한 변' : '대각선'}이라 크기는 ${jyo(rad(s2))}', figure: vFig(kSquare), solution: _figArrow(kSquare, res[0], res[1]));
    case 3:
      final k = rnd(r, 2, 9);
      final v = r.nextInt(3);
      if (v == 0) {
        final sk = vPolySk(kTri);
        final m = sk.aux(1.6, 0);
        sk.dash('A', m);
        sk.dots.add(m);
        return gLen(r, '한 변의 길이가 $k인 정삼각형 ABC에서 |${vv('AB')} + ${vv('AC')}|의 값은?', 3 * k * k, [k * k, 4 * k * k, 2 * k * k],
            'BC의 중점을 M이라 하면 ${vv('AB')} + ${vv('AC')} = 2${jyo(vv('AM'))} AM = {√{3}/2} × ${jira('$k')} 크기는 ${jyo(rad(3 * k * k))}',
            figure: vFig(kTri), solution: sk.build(caption: 'AB⃗ + AC⃗ = 2AM⃗ (M은 BC의 중점)'));
      }
      final (e, res) = v == 1 ? ('${vv('AB')} − ${vv('AC')}', 'CB') : ('${vv('AB')} + ${vv('BC')}', 'AC');
      return gLen(r, '한 변의 길이가 $k인 정삼각형 ABC에서 |$e|의 값은?', k * k, [3 * k * k, 4 * k * k, 2 * k * k],
          '$e = ${jeun(vv(res))} 정삼각형의 한 변이라 크기는 ${jyo('$k')}', figure: vFig(kTri), solution: _figArrow(kTri, res[0], res[1]));
    case 4:
      while (true) {
        final m = sgnRnd(r, 1, 6), s = pick(r, const [1, 2, 3, -1, -2]), t = sgnRnd(r, 1, 6);
        if ((m * t) % s != 0 || s == m) continue;
        final k = m * t ~/ s;
        return gInt(r, '서로 평행하지 않고 영벡터가 아닌 두 벡터 $_a, $_b에 대하여 두 벡터 ${vterm(m, 'a')} + k$_b, ${jga(vlin([(s, 'a'), (t, 'b')]))} 서로 평행할 때, 실수 k의 값은?',
            k, [-k, t, m * t, k + 1],
            '평행하면 ${vterm(m, 'a')} + k$_b = l(${vlin([(s, 'a'), (t, 'b')])})인 실수 l이 있어요. ${numText(m)} = ${numText(s)}l에서 l = ${jira(Fr(m, s).text)} k = ${numText(t)}l = ${jyo(numText(k))}');
      }
    default:
      final (m, n) = pick(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2), (1, 4), (3, 4), (2, 5), (3, 5)]);
      final askA = r.nextBool();
      final ans = askA ? Fr(n, m + n) : Fr(m, m + n);
      final g = vPolySk([('O', 0, 0), ('A', 1, 3), ('B', 5, 0.6)]);
      dotPt(g, 'P', (n * 1 + m * 5) / (m + n), (n * 3 + m * 0.6) / (m + n));
      final other = askA ? Fr(m, m + n) : Fr(n, m + n);
      return gFr(r, '삼각형 OAB에서 선분 AB를 $m : ${jro('$n')} 내분하는 점을 P라 하자. ${vv('OP')} = x${vv('OA')} + y${vv('OB')}일 때, ${askA ? 'x' : 'y'}의 값은? (단, x, y는 실수이다.)',
          ans, [if (other != ans) other, Fr(1, m + n), Fr(m, n), Fr(n, m), Fr(1, 2), Fr(m + n - 1, m + n)],
          '내분점의 위치벡터는 ${vv('OP')} = {${_kv(n, 'OA')} + ${_kv(m, 'OB')}/${m + n}}이에요. 내분점에서 가까운 끝점의 위치벡터에 더 큰 계수가 붙어요. ${askA ? 'x' : 'y'} = ${jyo(ans.text)}',
          figure: g.build(), positive: true);
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final k = rnd(r, 2, 9);
      final v = r.nextInt(3);
      final (e, s2, why) = switch (v) {
        0 => ('${vv('AB')} + ${vv('AF')}', k * k, '정육각형의 중심을 O라 하면 ABOF가 마름모라서 ${vv('AB')} + ${vv('AF')} = ${jyo(vv('AO'))} 크기는 한 변의 길이와 같아요.'),
        1 => ('${vv('AC')} + ${vv('AE')}', 9 * k * k, 'CE의 중점을 N이라 하면 ${vv('AC')} + ${vv('AE')} = 2${jyo(vv('AN'))} N은 AD를 3 : 1로 내분하는 점이라 AN = {3/2}AD = 3 × ${jyo('$k')} 크기는 2AN이에요.'),
        _ => ('${vv('AB')} + ${vv('AC')}', 7 * k * k, '중심을 원점, A를 (−$k, 0)에 놓고 B, C의 좌표를 넣으면 ${vv('AB')} + ${vv('AC')} = (${2 * k}, −${radK(k, 3)})이에요. 크기의 제곱은 ${4 * k * k} + ${3 * k * k} = ${jyo('${7 * k * k}')}'),
      };
      return gLen(r, '한 변의 길이가 $k인 정육각형 ABCDEF에서 |$e|의 값은?', s2, [k * k, 4 * k * k, 9 * k * k, 3 * k * k, 7 * k * k],
          '$why 답은 ${jyo(rad(s2))}', figure: vFig(_hex));
    case 1:
      final m = sgnRnd(r, 2, 6);
      final k = 1 - m;
      return gInt(r, '네 점 O, A, B, C에 대하여 ${vv('OA')} = $_a, ${vv('OB')} = $_b, ${vv('OC')} = ${vterm(m, 'a')} + k$_b이다. 세 점 A, B, C가 한 직선 위에 있을 때, 실수 k의 값은? (단, $_a, ${jeun(_b)} 서로 평행하지 않고 영벡터가 아니다.)',
          k, [m - 1, -m, 1 + m, 2 - k],
          '세 점이 한 직선 위에 있으면 ${vv('AC')} = t${jira(vv('AB'))} ${vv('OC')} = (1 − t)$_a + t${jyo(_b)} 두 계수의 합이 1이라 ${numText(m)} + k = 1, k = ${jyo(numText(k))}');
    case 2:
      while (true) {
        final (m, n) = pick(r, const [(1, 1), (1, 2), (2, 1), (1, 3), (3, 1), (2, 3)]);
        final (p, q) = pick(r, const [(1, 1), (1, 2), (2, 1), (3, 1), (1, 3), (3, 2)]);
        final x = Fr(-m, m + n), y = Fr(p, p + q);
        final ans = x + y;
        if (ans.isZero) continue;
        final g = vPolySk(kTri);
        dotPt(g, 'D', 1.6 - 1.6 * m / (m + n), 2.77 - 2.77 * m / (m + n));
        dotPt(g, 'E', 1.6 + 1.6 * p / (p + q), 2.77 - 2.77 * p / (p + q));
        g.seg('D', 'E');
        String part(int a, int b) => a == b ? '중점' : '$a : ${jro('$b')} 내분하는 점';
        return gFr(r, '삼각형 ABC에서 선분 AB의 ${jeul(part(m, n))} D, 선분 AC의 ${jeul(part(p, q))} E라 하자. ${vv('DE')} = x${vv('AB')} + y${vv('AC')}일 때, x + y의 값은? (단, x, y는 실수이다.)',
            ans, [Fr(m, m + n) + y, x - y, -ans, ans + fi(1), y],
            '${vv('DE')} = ${vv('AE')} − ${vv('AD')} = ${vlinF([(x, 'AB'), (y, 'AC')])}이라 x = ${x.text}, y = ${y.text}, x + y = ${jyo(ans.text)}',
            figure: g.build());
      }
    case 3:
      while (true) {
        final int p = rnd(r, 2, 5);
        final int q = p + pick(r, const [1, -1]);
        final al = _nz(r, 3), be = _nz(r, 3);
        final d = p - q;
        final ca = -p * al ~/ d, cb = q * be ~/ d;
        if (ca == 0 || cb == 0 || q == 1) continue;
        return gInt(r, '두 벡터 $_a, $_b에 대하여 벡터 ${jga(vv('x'))} ${_kPar(p, vlin([(1, 'x'), (al, 'a')]))} = ${jeul(_kPar(q, vlin([(1, 'x'), (be, 'b')])))} 만족시킨다. '
            '${vv('x')} = m$_a + n$_b일 때, m + n의 값은? (단, $_a, ${jeun(_b)} 서로 평행하지 않고 영벡터가 아니며, m, n은 실수이다.)',
            ca + cb, [ca - cb, -ca + cb, ca * cb, ca + cb + 1],
            '괄호를 풀어 ${jeul(vv('x'))} 한쪽으로 모으면 ${d == 1 ? '' : '−'}${vv('x')} = ${jyo(vlin([(-p * al, 'a'), (q * be, 'b')]))} ${vv('x')} = ${jyo(vlin([(ca, 'a'), (cb, 'b')]))} m + n = ${jyo(numText(ca + cb))}');
      }
    case 4:
      final (m, n) = pick(r, const [(1, 1), (1, 2), (2, 1), (3, 1), (1, 3), (2, 3), (3, 2), (4, 1)]);
      final ans = Fr(m, m + n);
      final g = vPolySk(kTri);
      dotPt(g, 'M', 1.6, 0);
      g.seg('A', 'M');
      dotPt(g, 'P', 1.6, 2.77 * (1 - m / (m + n)));
      final dbl = Fr(2 * m, m + n);
      return gFr(r, '삼각형 ABC에서 변 BC의 중점을 M, 선분 AM을 $m : ${jro('$n')} 내분하는 점을 P라 하자. ${vv('AP')} = x${vv('AB')} + y${vv('AC')}일 때, x + y의 값은? (단, x, y는 실수이다.)',
          ans, [Fr(m, 2 * (m + n)), Fr(n, m + n), if (dbl != fi(1)) dbl, fi(1), Fr(m, n), Fr(n, 2 * (m + n))],
          '${vv('AM')} = {${vv('AB')} + ${vv('AC')}/2}이고 ${vv('AP')} = ${ans.text}${jira(vv('AM'))} x = y = ${jyo(Fr(m, 2 * (m + n)).text)} x + y = ${jyo(ans.text)}',
          figure: g.build(), positive: true);
    default:
      final (m, n) = pick(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2), (1, 4), (4, 1), (3, 4), (2, 5)]);
      final ans = Fr(n, m + n);
      return gFr(r, '선분 AB 위의 점 P가 ${_kv(m, 'PA')} + ${_kv(n, 'PB')} = 0⃗을 만족시킨다. ${vv('AP')} = t${vv('AB')}일 때, 실수 t의 값은?',
          ans, [Fr(m, m + n), Fr(m, n), Fr(n, m), Fr(1, m + n), Fr(1, 2) == ans ? Fr(1, 3) : Fr(1, 2)],
          '${vv('PA')} = −${vv('AP')}, ${vv('PB')} = ${vv('AB')} − ${jro(vv('AP'))} 바꾸면 −${_kv(m, 'AP')} + ${_kPar(n, '${vv('AB')} − ${vv('AP')}')} = 0⃗, ${m + n}${vv('AP')} = ${jyo(_kv(n, 'AB'))} t = ${jyo(ans.text)}',
          positive: true);
  }
}

final ElemTree _h3Vec1 = manuscriptTree(
  id: '고3-벡터-01',
  title: '벡터의 연산',
  codes: _codesOp,
  summary: '크기와 방향을 함께 가진 양이 벡터예요. 덧셈은 이어 그리기(삼각형법) · 평행사변형법, 뺄셈은 시점을 맞춘 뒤 빼는 벡터의 끝에서 빼이는 벡터의 끝으로, '
      '실수배 ka⃗의 크기는 |k|배예요. k가 음수면 방향이 반대이고, 0이면 영벡터가 돼요. 두 벡터가 모두 영벡터가 아니고 서로 평행하지 않을 때, 같은 벡터를 나타내는 계수는 하나로 정해져요.',
  stages: [
    stage('고3-벡터-01', 'check', _check, '개념 이해', 25, 'H3-VC-01-K', _t1Check),
    stage('고3-벡터-01', 'compute', _c, '덧셈 · 뺄셈 · 실수배 · 크기 · 평행 조건', 45, 'H3-VC-01-C', _t1Calc),
    stage('고3-벡터-01', 'compute2', _c, '정육각형 · 한 직선 위의 세 점 · 내분점 · 벡터 방정식', 60, 'H3-VC-01-D', _t1Deep),
  ],
);

// ───────────────────────── 2. 평면벡터의 성분 ─────────────────────────

const List<GeoFact> _t2Facts = [
  ('a⃗ = (a₁, a₂)이면 |a⃗| = √{a₁² + a₂²}이다.', true, '원점에서 점 (a₁, a₂)까지의 거리와 같아요. 피타고라스 정리예요.'),
  ('두 점 A(x₁, y₁), B(x₂, y₂)에 대하여 AB⃗ = (x₁ − x₂, y₁ − y₂)이다.', false, 'AB⃗ = OB⃗ − OA⃗ = (x₂ − x₁, y₂ − y₁)이에요. 종점에서 시점을 빼요.'),
  ('원점 O에 대하여 OP⃗ = (x, y)이면 점 P의 좌표는 (x, y)이다.', true, '원점을 시점으로 하는 위치벡터의 성분은 종점의 좌표와 같아요.'),
  ('두 벡터 (2, 1)과 (4, 2)는 서로 평행하다.', true, '(4, 2) = 2(2, 1)이라 한쪽이 다른 쪽의 실수배예요.'),
  ('두 벡터 (1, 2)와 (2, 1)은 서로 평행하다.', false, '(2, 1) = k(1, 2)인 실수 k가 없어요. 성분의 비 1 : 2와 2 : 1이 달라요.'),
  ('벡터 (3, 4)와 방향이 같은 단위벡터는 ({3/5}, {4/5})이다.', true, '(3, 4)의 크기가 5라서 5로 나누면 크기가 1이 돼요.'),
  ('실수 k에 대하여 k(a₁, a₂) = (ka₁, a₂)이다.', false, '실수배는 두 성분에 모두 곱해요. k(a₁, a₂) = (ka₁, ka₂)예요.'),
  ('두 벡터 (a₁, a₂), (b₁, b₂)가 서로 같을 필요충분조건은 a₁ = b₁이고 a₂ = b₂인 것이다.', true, '성분이 같으면 크기와 방향이 모두 같아요.'),
  ('두 벡터 a⃗, b⃗에 대하여 |a⃗ + b⃗| = |a⃗| + |b⃗|가 항상 성립한다.', false, '(1, 0)과 (0, 1)만 봐도 |a⃗ + b⃗| = √{2}이고 |a⃗| + |b⃗| = 2예요.'),
  ('세 점 A, B, C의 위치벡터가 각각 a⃗, b⃗, c⃗일 때, 삼각형 ABC의 무게중심의 위치벡터는 {a⃗ + b⃗ + c⃗/3}이다.', true, '무게중심의 좌표가 세 꼭짓점 좌표의 평균인 것과 같아요.'),
  ('두 점 A, B의 위치벡터가 각각 a⃗, b⃗일 때, AB⃗ = a⃗ − b⃗이다.', false, 'AB⃗ = OB⃗ − OA⃗ = b⃗ − a⃗예요. 종점의 위치벡터에서 시점의 위치벡터를 빼요.'),
  ('a⃗ = (2, −1), b⃗ = (1, 3)이면 a⃗ + b⃗ = (3, 2)이다.', true, '성분끼리 더해요. (2 + 1, −1 + 3) = (3, 2)예요.'),
];

ElemProblem _t2Check(Random r, int i) {
  final a = vRand(r, 5), b = vRand(r, 5);
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t2Facts);
    case 1:
      final k = pick(r, const [2, 3, -2]), l = pick(r, const [1, -1, 2]);
      final c = [k * a[0] + l * b[0], k * a[1] + l * b[1]];
      final ans = comp(c);
      return gPick(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, 벡터 ${vlin([(k, 'a'), (l, 'b')])}의 성분은?', ans,
          [comp([k * a[0] - l * b[0], k * a[1] - l * b[1]]), comp([k * a[0] + l * b[1], k * a[1] + l * b[0]]), comp([a[0] + l * b[0], a[1] + l * b[1]]),
           comp([c[0], -c[1]]), comp([c[1], c[0]]), comp([c[0] + 1, c[1]]), comp([c[0], c[1] - 1])],
          vFix('성분끼리 계산해요. (${numText(k * a[0])} + ${numText(l * b[0])}, ${numText(k * a[1])} + ${numText(l * b[1])}) = ${jyo(ans)}'));
    case 2:
      final s2 = vN2(a);
      final ok = r.nextBool();
      final wrongs = [rad(s2 + 2), '${a[0].abs() + a[1].abs()}', rad(s2 * 2)].where((x) => x != rad(s2)).toList();
      final shown = ok ? rad(s2) : pick(r, wrongs);
      return gOx('${vcT('a', a[0], a[1])}일 때, |$_a| = $shown이다.', ok, '|$_a| = √{${a[0] * a[0]} + ${a[1] * a[1]}} = ${jyo(rad(s2))} 성분의 절댓값을 더하면 안 돼요.');
    default:
      final p = [rnd(r, -4, 4), rnd(r, -4, 4)], q = [p[0] + _nz(r, 5), p[1] + _nz(r, 5)];
      final d = [q[0] - p[0], q[1] - p[1]];
      final ans = comp(d);
      return gPick(r, '두 점 A${comp(p)}, B${comp(q)}에 대하여 벡터 ${vv('AB')}의 성분은?', ans,
          [comp([-d[0], -d[1]]), comp([q[0] + p[0], q[1] + p[1]]), comp([d[1], d[0]]), comp([d[0], -d[1]]), comp([-d[0], d[1]]), comp([d[0] + 1, d[1]]), comp([d[0], d[1] + 1])],
          '${vv('AB')} = ${vv('OB')} − ${jyo(vv('OA'))} 종점 B의 좌표에서 시점 A의 좌표를 빼면 ${jyo(ans)}');
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      while (true) {
        final a = vRand(r, 4), b = vRand(r, 4);
        final k = pick(r, const [1, 2, -1]), l = pick(r, const [1, -1, 2, -2]);
        final c = [k * a[0] + l * b[0], k * a[1] + l * b[1]];
        if (c[0] == 0 && c[1] == 0) continue;
        final e = vlin([(k, 'a'), (l, 'b')]);
        return gLen(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, |$e|의 값은?', vN2(c), [vN2(a) + vN2(b), vN2(c) + 2, vN2(c) * 2],
            '$e = ${jira(comp(c))} 크기는 √{${c[0] * c[0]} + ${c[1] * c[1]}} = ${jyo(rad(vN2(c)))}');
      }
    case 1:
      final (x, y, z) = pick(r, kTriples);
      final p = [rnd(r, -5, 5), rnd(r, -5, 5)];
      final q = [p[0] + (r.nextBool() ? x : -x), p[1] + (r.nextBool() ? y : -y)];
      return gInt(r, '두 점 A${comp(p)}, B${comp(q)}에 대하여 |${vv('AB')}|의 값은?', z, [],
          '${vv('AB')} = ${jira(comp([q[0] - p[0], q[1] - p[1]]))} 크기는 √{${x * x} + ${y * y}} = ${jyo('$z')}');
    case 2:
      final (m, n) = pick(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2), (1, 1)]);
      final s = m + n;
      final a = [rnd(r, -6, 6), rnd(r, -6, 6)];
      final d = [s * sgnRnd(r, 1, 2), s * sgnRnd(r, 1, 2)];
      final b = [a[0] + d[0], a[1] + d[1]];
      final p = [a[0] + d[0] * m ~/ s, a[1] + d[1] * m ~/ s];
      final ans = p[0] + p[1];
      final what = m == n ? '중점' : '$m : ${jro('$n')} 내분하는 점';
      return gInt(r, '두 점 A${comp(a)}, B${comp(b)}에 대하여 선분 AB를 ${m == n ? '이등분하는 점' : what} P의 좌표를 (x, y)라 할 때, x + y의 값은?', ans,
          [a[0] + d[0] * n ~/ s + a[1] + d[1] * n ~/ s, ans + 1, -ans, ans - 2],
          '${vv('OP')} = {${_kv(n, 'OA')} + ${_kv(m, 'OB')}/$s}이라 P${jira(comp(p))} x + y = ${jyo(numText(ans))}');
    case 3:
      while (true) {
        final x1 = _nz(r, 4), x2 = _nz(r, 6), y2 = _nz(r, 6);
        if ((x1 * y2) % x2 != 0 || x1 == x2) continue;
        final k = x1 * y2 ~/ x2;
        return gInt(r, '두 벡터 $_a = (${numText(x1)}, k), ${jga(vcT('b', x2, y2))} 서로 평행할 때, 실수 k의 값은?', k, [-k, y2, x2, k + 1],
            '평행하면 $_a = t${jyo(_b)} ${numText(x1)} = ${numText(x2)}t에서 t = ${jira(Fr(x1, x2).text)} k = ${numText(y2)}t = ${jyo(numText(k))}');
      }
    case 4:
      while (true) {
        final a = vRand(r, 3), b = vRand(r, 3);
        if (a[0] * b[1] - a[1] * b[0] == 0) continue;
        final m = sgnRnd(r, 1, 3), n = sgnRnd(r, 1, 3);
        final c = [m * a[0] + n * b[0], m * a[1] + n * b[1]];
        return gInt(r, '세 벡터 ${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}, ${vcT('c', c[0], c[1])}에 대하여 ${vv('c')} = m$_a + n$_b일 때, m + n의 값은? (단, m, n은 실수이다.)',
            m + n, [m - n, n - m, m * n, m + n + 1],
            vFix('성분을 비교하면 ${numText(a[0])}m + ${numText(b[0])}n = ${numText(c[0])}, ${numText(a[1])}m + ${numText(b[1])}n = ${jyo(numText(c[1]))} '
                '연립하면 m = ${numText(m)}, n = ${numText(n)}, m + n = ${jyo(numText(m + n))}').replaceAll(RegExp(r'(?<![0-9])1m'), 'm').replaceAll(RegExp(r'(?<![0-9])1n'), 'n'));
      }
    default:
      while (true) {
        final (x, y, z) = pick(r, kTriples);
        final k = pick(r, const [1, 2, 3]);
        final sx = r.nextBool() ? 1 : -1, sy = r.nextBool() ? 1 : -1;
        final ans = Fr(sx * x + sy * y, z);
        if (ans.isZero) continue;
        return gFr(r, '벡터 ${jwa(vcT('a', sx * x * k, sy * y * k))} 방향이 같은 단위벡터를 (p, q)라 할 때, p + q의 값은?', ans,
            [Fr(z, sx * x + sy * y), ans + fi(1), -ans, Fr(sx * x - sy * y, z), Fr(sx * y + sy * x + 1, z)],
            '|$_a| = ${jira('${z * k}')} 단위벡터는 ${jeul(_a)} ${jro(z * k)} 나눈 ${jyo(compF([Fr(sx * x, z), Fr(sy * y, z)]))} p + q = ${jyo(ans.text)}');
      }
  }
}

/// 크기가 정수인 방향 벡터(최솟값 문제용).
const List<List<int>> _unitish = [[1, 0], [0, 1], [3, 4], [4, 3], [-3, 4], [4, -3], [5, 12], [12, 5], [6, 8], [8, -6]];

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      while (true) {
        final b = pick(r, _unitish), a = vRand(r, 6);
        final det = (a[0] * b[1] - a[1] * b[0]).abs();
        if (det == 0) continue;
        final nb = isqrt(vN2(b))!;
        final ans = Fr(det, nb);
        return gFr(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, 실수 t에 대하여 |$_a + t$_b|의 최솟값은?', ans,
            [Fr(det + 1, nb), ans * fi(2), Fr(vDot(a, b).abs() + 1, nb), Fr(det, nb + 1), ans + fi(1)],
            '|$_a + t$_b|가 최소일 때 $_a + t${jeun(_b)} ${jwa(_b)} 수직이에요. ($_a + t$_b) · $_b = 0에서 t = −{${vdot('a', 'b')}/|$_b|²}이고, '
            '그때의 크기는 ${jwa(_a)} ${jga(_b)} 만드는 평행사변형의 높이 {|${vPS(a[0], b[1], a[1], b[0], minus: true)}|/$nb} = ${jyo(ans.text)}',
            positive: true);
      }
    case 1:
      final a = [rnd(r, -5, 5), rnd(r, -5, 5)], b = [a[0] + _nz(r, 5), a[1] + _nz(r, 5)], c = [b[0] + _nz(r, 5), b[1] + _nz(r, 5)];
      final d = [a[0] + c[0] - b[0], a[1] + c[1] - b[1]];
      return gInt(r, '평행사변형 ABCD에서 A${comp(a)}, B${comp(b)}, C${comp(c)}일 때, 꼭짓점 D의 좌표를 (x, y)라 하자. x + y의 값은?', d[0] + d[1],
          [b[0] + c[0] - a[0] + b[1] + c[1] - a[1], a[0] + b[0] - c[0] + a[1] + b[1] - c[1], d[0] - d[1], d[0] + d[1] + 1],
          '${vv('AD')} = ${jira(vv('BC'))} D의 좌표는 A의 좌표에 ${vv('BC')} = ${jeul(comp([c[0] - b[0], c[1] - b[1]]))} 더한 ${jyo(comp(d))} x + y = ${jyo(numText(d[0] + d[1]))}',
          figure: vFig(kPgram));
    case 2:
      final a = [rnd(r, -6, 6), rnd(r, -6, 6)], b = [rnd(r, -6, 6), rnd(r, -6, 6)];
      final c = [_nz(r, 6), _nz(r, 6)];
      c[0] += (3 - (a[0] + b[0] + c[0]) % 3) % 3;
      c[1] += (3 - (a[1] + b[1] + c[1]) % 3) % 3;
      final g = [(a[0] + b[0] + c[0]) ~/ 3, (a[1] + b[1] + c[1]) ~/ 3];
      return gInt(r, '세 점 A${comp(a)}, B${comp(b)}, C${jeul(comp(c))} 꼭짓점으로 하는 삼각형 ABC의 무게중심을 G라 하자. 원점 O에 대하여 ${vv('OG')} = (p, q)일 때, p + q의 값은?',
          g[0] + g[1], [a[0] + b[0] + c[0] + a[1] + b[1] + c[1], g[0] - g[1], -(g[0] + g[1]), g[0] + g[1] + 1],
          '${vv('OG')} = {${vv('OA')} + ${vv('OB')} + ${vv('OC')}/3} = ${jyo(comp(g))} p + q = ${jyo(numText(g[0] + g[1]))}');
    case 3:
      final a = vRand(r, 5), b = vRand(r, 5);
      final s = [a[0] + b[0], a[1] + b[1]], d = [a[0] - b[0], a[1] - b[1]];
      final askA = r.nextBool();
      final t = askA ? a : b;
      final nm = askA ? _a : _b;
      return gInt(r, '두 벡터 $_a, $_b에 대하여 $_a + $_b = ${comp(s)}, $_a − $_b = ${comp(d)}일 때, |$nm|²의 값은?', vN2(t),
          [vN2(askA ? b : a), vN2(s), vN2(d), vN2(t) + 1],
          '두 식을 ${askA ? '더하면' : '빼면'} 2$nm = ${jira(comp([2 * t[0], 2 * t[1]]))} $nm = ${jyo(comp(t))} 크기의 제곱은 ${t[0] * t[0]} + ${t[1] * t[1]} = ${jyo('${vN2(t)}')}');
    case 4:
      final (m, n) = pick(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (1, 1)]);
      final s = m + n;
      final a = [rnd(r, -6, 6), rnd(r, -6, 6)];
      final d = [s * sgnRnd(r, 1, 2), s * sgnRnd(r, 1, 2)];
      final b = [a[0] + d[0], a[1] + d[1]];
      final p = [a[0] + d[0] * n ~/ s, a[1] + d[1] * n ~/ s];
      return gInt(r, '두 점 A${comp(a)}, B${jwa(comp(b))} 점 P가 ${_kv(m, 'PA')} + ${_kv(n, 'PB')} = 0⃗을 만족시킨다. 점 P의 좌표를 (x, y)라 할 때, x + y의 값은?',
          p[0] + p[1], [a[0] + d[0] * m ~/ s + a[1] + d[1] * m ~/ s, p[0] - p[1], -(p[0] + p[1]), p[0] + p[1] + 1],
          '${_kPar(m, '${vv('OA')} − ${vv('OP')}')} + ${_kPar(n, '${vv('OB')} − ${vv('OP')}')} = 0⃗에서 ${vv('OP')} = {${_kv(m, 'OA')} + ${_kv(n, 'OB')}/$s}, '
          '곧 P는 선분 AB를 $n : ${jro('$m')} 내분하는 점 ${jyo(comp(p))} x + y = ${jyo(numText(p[0] + p[1]))}');
    default:
      while (true) {
        final b = vRand(r, 4), a = vRand(r, 6);
        final t = Fr(vDot(a, b), vN2(b));
        if (t.isZero) continue;
        return gFr(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, |$_a − t$_b|의 값이 최소가 되도록 하는 실수 t의 값은?', t,
            [Fr(vDot(a, b), vN2(a)) == t ? t + fi(2) : Fr(vDot(a, b), vN2(a)), -t, Fr(vN2(b), vDot(a, b)) == t ? t * fi(3) : Fr(vN2(b), vDot(a, b)), t + fi(1), t * fi(2)],
            '|$_a − t$_b|² = |$_b|²t² − 2(${vdot('a', 'b')})t + |$_a|²은 t = {${vdot('a', 'b')}/|$_b|²}에서 최소예요. '
            '${vdot('a', 'b')} = ${numText(vDot(a, b))}, |$_b|² = ${jira('${vN2(b)}')} t = ${jyo(t.text)}');
      }
  }
}

final ElemTree _h3Vec2 = manuscriptTree(
  id: '고3-벡터-02',
  title: '평면벡터의 성분',
  codes: _codesComp,
  summary: '원점을 시점으로 하면 벡터는 종점의 좌표 (a₁, a₂)로 나타나요(위치벡터 · 성분). 덧셈 · 실수배는 성분끼리, 크기는 √{a₁² + a₂²}, '
      'AB⃗는 B의 좌표에서 A의 좌표를 빼요. 내분점 · 무게중심도 위치벡터로 계산해요.',
  stages: [
    stage('고3-벡터-02', 'check', _check, '개념 이해', 25, 'H3-VC-02-K', _t2Check),
    stage('고3-벡터-02', 'compute', _c, '성분 · 크기 · 내분점 · 평행 · 일차결합 · 단위벡터', 45, 'H3-VC-02-C', _t2Calc),
    stage('고3-벡터-02', 'compute2', _c, '크기의 최솟값 · 평행사변형 · 무게중심 · 벡터 방정식', 60, 'H3-VC-02-D', _t2Deep),
  ],
);

// ───────────────────────── 3. 평면벡터의 내적 ─────────────────────────

const List<GeoFact> _t3Facts = [
  ('영벡터가 아닌 두 벡터 a⃗, b⃗가 이루는 각의 크기가 θ일 때, a⃗ · b⃗ = |a⃗||b⃗|cos θ이다.', true, '내적의 뜻이에요. 두 크기와 끼인각의 코사인을 곱해요.'),
  ('벡터 a⃗에 대하여 a⃗ · a⃗ = |a⃗|²이다.', true, '자기 자신과 이루는 각은 0이라 cos 0 = 1이에요.'),
  ('영벡터가 아닌 두 벡터 a⃗, b⃗에 대하여 a⃗ · b⃗ = 0이면 두 벡터는 서로 수직이다.', true, 'cos θ = 0이라 θ = {π/2}예요.'),
  ('두 벡터의 내적은 벡터이다.', false, '내적은 크기와 코사인의 곱이라 실수예요.'),
  ('두 벡터 a⃗, b⃗에 대하여 a⃗ · b⃗ = b⃗ · a⃗이다.', true, '|a⃗||b⃗|cos θ는 순서를 바꿔도 같아요.'),
  ('두 벡터 (a₁, a₂), (b₁, b₂)의 내적은 a₁b₂ + a₂b₁이다.', false, '같은 자리의 성분끼리 곱해서 더해요. a₁b₁ + a₂b₂예요.'),
  ('영벡터가 아닌 두 벡터가 이루는 각이 둔각이면 두 벡터의 내적은 음수이다.', true, '둔각의 코사인은 음수예요.'),
  ('두 벡터 a⃗, b⃗에 대하여 |a⃗ + b⃗|² = |a⃗|² + |b⃗|²이 항상 성립한다.', false, '|a⃗ + b⃗|² = |a⃗|² + 2a⃗ · b⃗ + |b⃗|²이에요. 두 벡터가 수직일 때만 가운데 항이 0이에요.'),
  ('두 벡터 a⃗, b⃗에 대하여 |a⃗ − b⃗|² = |a⃗|² − 2a⃗ · b⃗ + |b⃗|²이다.', true, '(a⃗ − b⃗) · (a⃗ − b⃗)를 분배법칙으로 펼친 식이에요.'),
  ('두 벡터 a⃗, b⃗에 대하여 a⃗ · b⃗ ≤ |a⃗||b⃗|이다.', true, 'cos θ ≤ 1이라 내적은 두 크기의 곱을 넘지 않아요.'),
  ('영벡터가 아닌 두 벡터가 이루는 각의 크기 θ의 범위는 0 ≤ θ ≤ 2π이다.', false, '두 벡터가 이루는 각은 작은 쪽 각으로 재서 0 ≤ θ ≤ π예요.'),
  ('세 벡터 a⃗, b⃗, c⃗에 대하여 a⃗ · (b⃗ + c⃗) = a⃗ · b⃗ + a⃗ · c⃗이다.', true, '내적은 덧셈에 대하여 분배법칙이 성립해요.'),
  ('영벡터가 아닌 벡터 a⃗와 두 벡터 b⃗, c⃗에 대하여 a⃗ · b⃗ = a⃗ · c⃗이면 b⃗ = c⃗이다.', false, 'a⃗ · (b⃗ − c⃗) = 0일 뿐이라 b⃗ − c⃗가 a⃗와 수직이기만 하면 돼요. 나눗셈처럼 지울 수 없어요.'),
  ('|a⃗| = 2, |b⃗| = 3이면 a⃗ · b⃗ = 6이다.', false, '끼인각에 따라 달라요. 6은 두 벡터의 방향이 같을 때의 최댓값이에요.'),
];

/// 각 보기(π의 몇 배): 실수 보기라 오름차순으로 놓인다.
final List<String> _angChoices = [for (final (n, d) in const [(1, 6), (1, 4), (1, 3), (1, 2), (2, 3), (3, 4), (5, 6)]) piT(n, d)];

/// 각 θ = nπ/d와 크기 |a⃗|(글) · 내적 값(정수): |b⃗| = b(짝수).
(String, int) _angDot(int n, int d, int a, int b) => switch ((n, d)) {
      (1, 3) => ('$a', a * b ~/ 2),
      (2, 3) => ('$a', -a * b ~/ 2),
      (1, 4) => (radK(a, 2), a * b),
      (3, 4) => (radK(a, 2), -a * b),
      _ => ('$a', 0),
    };

String _cosT(int n, int d) => switch ((n, d)) { (1, 3) => '{1/2}', (2, 3) => '−{1/2}', (1, 4) => '{√{2}/2}', (3, 4) => '−{√{2}/2}', _ => '0' };

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t3Facts);
    case 1:
      final (n, d) = pick(r, const [(1, 3), (2, 3), (1, 2), (1, 4), (3, 4)]);
      final a = rnd(r, 2, 6), b = 2 * rnd(r, 1, 4);
      final (absA, dot) = _angDot(n, d, a, b);
      return gPick(r, '|$_a| = $absA, |$_b| = $b, ${vdot('a', 'b')} = ${numText(dot)}일 때, 두 벡터 $_a, ${jga(_b)} 이루는 각의 크기는?', piT(n, d), _angChoices,
          'cos θ = {${vdot('a', 'b')}/|$_a||$_b|} = ${jira(_cosT(n, d))} θ = ${jyo(piT(n, d))}');
    case 2:
      final a = vRand(r, 5), b = vRand(r, 5);
      final ok = r.nextBool();
      final v = vDot(a, b);
      final cross = a[0] * b[1] + a[1] * b[0];
      final shown = ok ? v : (cross == v ? v + 1 : cross);
      return gOx('${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, ${vdot('a', 'b')} = ${numText(shown)}이다.', ok,
          '같은 자리 성분끼리 곱해 더하면 ${vPS(a[0], b[0], a[1], b[1])} = ${jyo(numText(v))}');
    default:
      final k = rnd(r, 2, 6);
      final (e, val) = pick(r, [
        (vdot('AB', 'AD'), 0),
        (vdot('AB', 'AC'), k * k),
        (vdot('AB', 'CD'), -k * k),
        (vdot('AC', 'BD'), 0),
        (vdot('AB', 'DC'), k * k),
        (vdot('AD', 'CB'), -k * k),
        (vdot('AC', 'CA'), -2 * k * k),
        (vdot('AC', 'AD'), k * k),
      ]);
      return gPick(r, '한 변의 길이가 $k인 정사각형 ABCD에서 $e의 값은?', numText(val), [numText(-k * k), '0', numText(k * k), numText(2 * k * k), numText(-2 * k * k), '$k', numText(-k)],
          '정사각형을 A(0, 0), B($k, 0), C($k, $k), D(0, $k)에 놓고 성분으로 계산하면 ${jyo(numText(val))}', figure: vFig(kSquare));
  }
}

/// 이루는 각이 {π/4} · {π/2} · {3π/4}인 정수 성분 벡터 쌍.
final List<(List<int>, List<int>, int, int)> _nicePairs = () {
  final out = <(List<int>, List<int>, int, int)>[];
  for (var x1 = -3; x1 <= 3; x1++) {
    for (var y1 = -3; y1 <= 3; y1++) {
      for (var x2 = -3; x2 <= 3; x2++) {
        for (var y2 = -3; y2 <= 3; y2++) {
          final u = [x1, y1], v = [x2, y2];
          if (vN2(u) == 0 || vN2(v) == 0 || x1 * y2 - x2 * y1 == 0) continue;
          final dd = vDot(u, v);
          if (dd == 0) {
            out.add((u, v, 1, 2));
          } else if (2 * dd * dd == vN2(u) * vN2(v)) {
            out.add((u, v, dd > 0 ? 1 : 3, 4));
          }
        }
      }
    }
  }
  return out;
}();

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (n, d) = pick(r, const [(1, 3), (2, 3), (1, 4), (3, 4), (1, 2)]);
      final a = rnd(r, 2, 6), b = 2 * rnd(r, 1, 4);
      final (absA, ans) = _angDot(n, d, a, b);
      return gInt(r, '|$_a| = $absA, |$_b| = $b이고 두 벡터 $_a, ${jga(_b)} 이루는 각의 크기가 ${piT(n, d)}일 때, ${vdot('a', 'b')}의 값은?',
          ans, [-ans, a * b, ans + a, ans == 0 ? a : 2 * ans],
          '${vdot('a', 'b')} = |$_a||$_b|cos ${piT(n, d)} = $absA × $b × ${_cosT(n, d).startsWith('−') ? '(${_cosT(n, d)})' : _cosT(n, d)} = ${jyo(numText(ans))}');
    case 1:
      final a = vRand(r, 6), b = vRand(r, 6);
      return gInt(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, ${vdot('a', 'b')}의 값은?', vDot(a, b),
          [a[0] * b[1] + a[1] * b[0], -vDot(a, b), a[0] * b[0] - a[1] * b[1], vDot(a, b) + 1],
          '${vPS(a[0], b[0], a[1], b[1])} = ${jyo(numText(vDot(a, b)))}');
    case 2:
      while (true) {
        final a1 = _nz(r, 5), b = vRand(r, 5);
        if (b[1] == 0 || (a1 * b[0]) % b[1] != 0) continue;
        final k = -a1 * b[0] ~/ b[1];
        return gInt(r, '두 벡터 $_a = (${numText(a1)}, k), ${jga(vcT('b', b[0], b[1]))} 서로 수직일 때, 실수 k의 값은?', k, [-k, k + 1, b[0], a1 * b[1]],
            vFix('수직이면 내적이 0이에요. ${vTimes(a1, b[0])} + ${numText(b[1])}k = 0에서 k = ${jyo(numText(k))}'));
      }
    case 3:
      while (true) {
        final a = rnd(r, 2, 6), b = rnd(r, 2, 6), d = rnd(r, -a * b + 1, a * b - 1);
        final plus = r.nextBool();
        final s2 = a * a + b * b + (plus ? 2 * d : -2 * d);
        if (s2 <= 0) continue;
        final sg = plus ? '+' : '−';
        return gLen(r, '|$_a| = $a, |$_b| = $b, ${vdot('a', 'b')} = ${numText(d)}일 때, |$_a $sg $_b|의 값은?', s2,
            [a * a + b * b, a * a + b * b + (plus ? d : -d), a * a + b * b - (plus ? 2 * d : -2 * d)].where((x) => x > 0),
            '|$_a $sg $_b|² = |$_a|² $sg 2${vdot('a', 'b')} + |$_b|² = ${a * a} $sg ${vTimes(2, d)} + ${b * b} = ${jira('$s2')} 크기는 ${jyo(rad(s2))}');
      }
    case 4:
      final (u, v, n, d) = pick(r, _nicePairs);
      return gPick(r, '두 벡터 ${vcT('a', u[0], u[1])}, ${jga(vcT('b', v[0], v[1]))} 이루는 각의 크기는?', piT(n, d), _angChoices,
          '${vdot('a', 'b')} = ${numText(vDot(u, v))}, |$_a| = ${rad(vN2(u))}, |$_b| = ${jira(rad(vN2(v)))} cos θ = ${jira(_cosT(n, d))} θ = ${jyo(piT(n, d))}');
    default:
      final (n, d) = pick(r, const [(1, 3), (2, 3), (1, 2)]);
      final a = rnd(r, 2, 6), b = 2 * rnd(r, 1, 4);
      final (_, dot) = _angDot(n, d, a, b);
      final s2 = a * a + b * b + 2 * dot;
      return gLen(r, '|$_a| = $a, |$_b| = $b이고 두 벡터 $_a, ${jga(_b)} 이루는 각의 크기가 ${piT(n, d)}일 때, |$_a + $_b|의 값은?', s2,
          [a * a + b * b, a * a + b * b - 2 * dot, (a + b) * (a + b)].where((x) => x > 0 && x != s2),
          '${vdot('a', 'b')} = $a × $b × cos ${piT(n, d)} = ${jira(numText(dot))} |$_a + $_b|² = ${a * a} + ${vTimes(2, dot)} + ${b * b} = ${jira('$s2')} 크기는 ${jyo(rad(s2))}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      while (true) {
        final a = rnd(r, 2, 6), b = rnd(r, 2, 6), d = rnd(r, -a * b + 1, a * b - 1);
        final s2 = a * a + b * b + 2 * d;
        if (s2 <= 0) continue;
        return gInt(r, '|$_a| = $a, |$_b| = $b, |$_a + $_b| = ${rad(s2)}일 때, ${vdot('a', 'b')}의 값은?', d, [-d, 2 * d, d + 1, s2 - a * a - b * b],
            '|$_a + $_b|² = |$_a|² + 2${vdot('a', 'b')} + |$_b|²에서 $s2 = ${a * a} + 2${vdot('a', 'b')} + ${jira('${b * b}')} ${vdot('a', 'b')} = ${jyo(numText(d))}');
      }
    case 1:
      while (true) {
        final a = rnd(r, 2, 5), b = rnd(r, 2, 5), d = rnd(r, -a * b + 1, a * b - 1);
        if (b * b == d || a * a == d) continue;
        final k = Fr(a * a - d, b * b - d);
        return gFr(r, '|$_a| = $a, |$_b| = $b, ${vdot('a', 'b')} = ${numText(d)}일 때, 두 벡터 $_a + k${jwa(_b)} $_a − ${jga(_b)} 서로 수직이 되도록 하는 실수 k의 값은?', k,
            [Fr(b * b - d, a * a - d), -k, k + fi(1), k - fi(1), k * fi(2)],
            '($_a + k$_b) · ($_a − $_b) = |$_a|² − ${vdot('a', 'b')} + k${vdot('a', 'b')} − k|$_b|² = 0이에요. '
            '${vFix('${a * a} − ${numText(d)}')} = k(${vFix('${b * b} − ${numText(d)}')})에서 k = ${jyo(k.text)}');
      }
    case 2:
      while (true) {
        final w = rnd(r, 2, 6), h = rnd(r, 2, 6);
        if (w == h) continue;
        final kind = r.nextInt(3);
        final (e, val, why) = switch (kind) {
          0 => (vdot('AC', 'BD'), h * h - w * w, '${vv('AC')} = ($w, $h), ${vv('BD')} = (−$w, $h)이라 내적은 −${w * w} + ${h * h}'),
          1 => (vdot('AB', 'AC'), w * w, '${vv('AB')} = ($w, 0), ${vv('AC')} = ($w, $h)이라 내적은 ${w * w} + 0'),
          _ => (vdot('AC', 'DB'), w * w - h * h, '${vv('AC')} = ($w, $h), ${vv('DB')} = ($w, −$h)이라 내적은 ${w * w} − ${h * h}'),
        };
        final rect = [('A', 0.0, 0.0), ('B', w * 1.0, 0.0), ('C', w * 1.0, h * 1.0), ('D', 0.0, h * 1.0)];
        final sg = vPolySk(rect)..axes(-0.6, w + 1.0, -0.6, h + 1.0, head: 0.25);
        return gInt(r, '직사각형 ABCD에서 AB = $w, AD = $h일 때, $e의 값은?', val, [-val, w * h, w * w + h * h, val + 1],
            '꼭짓점 A를 원점, 변 AB를 x축 위에 놓으면 B($w, 0), C($w, $h), D(0, $h)예요. $why = ${jyo(numText(val))}',
            figure: vFig(rect), solution: sg.build(caption: '좌표를 놓고 성분으로 내적'));
      }
    case 3:
      while (true) {
        final a = vRand(r, 6), b = vRand(r, 4);
        final t = Fr(vDot(a, b), vN2(b));
        if (t.isZero) continue;
        return gFr(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, 벡터 $_a − t${jga(_b)} ${jwa(_b)} 서로 수직이 되도록 하는 실수 t의 값은?', t,
            [Fr(vDot(a, b), vN2(a)) == t ? t * fi(3) : Fr(vDot(a, b), vN2(a)), -t, t + fi(1), t * fi(2), t - fi(1)],
            '($_a − t$_b) · $_b = ${vdot('a', 'b')} − t|$_b|² = 0이에요. ${vdot('a', 'b')} = ${numText(vDot(a, b))}, |$_b|² = ${jira('${vN2(b)}')} t = ${jyo(t.text)}');
      }
    case 4:
      final p = rnd(r, 2, 7), q = rnd(r, 2, 7);
      final s = rnd(r, (p - q).abs() + 1, p + q - 1);
      final ans = Fr(p * p + q * q - s * s, 2);
      final g = vPolySk([('O', 0, 0), ('A', 4, 0), ('B', 1.4, 2.6)], close: false);
      g.dash('A', 'B');
      return gFr(r, '|$_a| = $p, |$_b| = $q, |$_a − $_b| = $s일 때, ${vdot('a', 'b')}의 값은?', ans,
          [-ans, Fr(p * p + q * q - s * s, 4), ans + fi(1), Fr(p * p + q * q + s * s, 2), ans - fi(1)],
          '|$_a − $_b|² = |$_a|² − 2${vdot('a', 'b')} + |$_b|²에서 ${s * s} = ${p * p} − 2${vdot('a', 'b')} + ${jira('${q * q}')} ${vdot('a', 'b')} = ${jyo(ans.text)}',
          solution: g.build(caption: 'OA⃗ = a⃗, OB⃗ = b⃗이면 BA⃗ = a⃗ − b⃗'));
    default:
      while (true) {
        final a = rnd(r, 2, 6), b = rnd(r, 2, 6), d = rnd(r, -a * b + 1, a * b - 1);
        final s2 = a * a + b * b + 2 * d;
        if (s2 <= 0 || d == 0) continue;
        final ans = Fr(d, a * b);
        return gFr(r, '|$_a| = $a, |$_b| = $b, |$_a + $_b| = ${rad(s2)}이고 두 벡터 $_a, ${jga(_b)} 이루는 각의 크기가 θ일 때, cos θ의 값은?', ans,
            [-ans, ans + Fr(1, a * b), ans - Fr(1, a * b), Fr(d, a * a + b * b) == ans ? ans * fi(2) : Fr(d, a * a + b * b), ans + Fr(2, a * b)].where((x) => x.n.abs() <= x.d),
            '|$_a + $_b|²을 펼치면 $s2 = ${a * a} + 2${vdot('a', 'b')} + ${jira('${b * b}')} ${vdot('a', 'b')} = ${jyo(numText(d))} cos θ = {${numText(d)}/$a × $b} = ${jyo(ans.text)}'
                .replaceAll('{−', '−{'));
      }
  }
}

final ElemTree _h3Vec3 = manuscriptTree(
  id: '고3-벡터-03',
  title: '평면벡터의 내적',
  codes: _codesDot,
  summary: '내적 a⃗ · b⃗ = |a⃗||b⃗|cos θ는 실수예요. 성분으로는 a₁b₁ + a₂b₂, 수직이면 0, 둔각이면 음수예요. '
      '|a⃗ + b⃗|²처럼 크기의 제곱은 내적으로 펼쳐서 계산하고, 각은 cos θ = {a⃗ · b⃗/|a⃗||b⃗|}로 구해요.',
  stages: [
    stage('고3-벡터-03', 'check', _check, '개념 이해', 25, 'H3-VC-03-K', _t3Check),
    stage('고3-벡터-03', 'compute', _c, '내적의 계산 · 수직 조건 · 크기 · 두 벡터가 이루는 각', 45, 'H3-VC-03-C', _t3Calc),
    stage('고3-벡터-03', 'compute2', _c, '크기로 내적 구하기 · 수직 조건 · 도형의 내적 · cos θ', 60, 'H3-VC-03-D', _t3Deep),
  ],
);

// ───────────────────────── 4. 직선과 원의 방정식 ─────────────────────────

const List<GeoFact> _t4Facts = [
  ('점 A(x₁, y₁)을 지나고 방향벡터가 u⃗ = (a, b)인 직선의 방정식은 {x − x₁/a} = {y − y₁/b}이다. (단, ab ≠ 0이다.)', true,
      '직선 위의 점 P에 대하여 AP⃗ = tu⃗이므로 x − x₁ = at, y − y₁ = bt에서 t를 없앤 식이에요.'),
  ('점 A(x₁, y₁)을 지나고 법선벡터가 n⃗ = (a, b)인 직선의 방정식은 a(x − x₁) + b(y − y₁) = 0이다.', true, '직선 위의 점 P에 대하여 n⃗ · AP⃗ = 0을 성분으로 쓴 식이에요.'),
  ('직선 2x + 3y = 1의 법선벡터 중 하나는 (3, 2)이다.', false, 'ax + by + c = 0의 법선벡터는 (a, b)라서 (2, 3)이에요.'),
  ('직선 2x + 3y = 1의 방향벡터 중 하나는 (3, −2)이다.', true, '법선벡터 (2, 3)과 수직인 (3, −2)가 방향벡터예요. 내적이 6 − 6 = 0이에요.'),
  ('두 직선의 방향벡터를 u⃗, v⃗라 할 때, 두 직선이 이루는 예각의 크기 θ는 cos θ = {|u⃗ · v⃗|/|u⃗||v⃗|}를 만족시킨다.', true, '두 직선이 이루는 각은 예각으로 재서 내적에 절댓값을 씌워요.'),
  ('두 직선의 방향벡터의 내적이 0이면 두 직선은 서로 평행하다.', false, '내적이 0이면 방향벡터가 수직이라 두 직선도 서로 수직이에요.'),
  ('점 C의 위치벡터를 c⃗라 할 때, |p⃗ − c⃗| = r를 만족시키는 점 P가 나타내는 도형은 중심이 C이고 반지름의 길이가 r인 원이다. (단, r > 0이다.)', true,
      '|p⃗ − c⃗|는 C에서 P까지의 거리예요. 거리가 r로 일정한 점들이 원이에요.'),
  ('두 점 A, B의 위치벡터를 a⃗, b⃗라 할 때, (p⃗ − a⃗) · (p⃗ − b⃗) = 0을 만족시키는 점 P가 나타내는 도형은 선분 AB를 지름으로 하는 원이다.', true,
      'AP⃗와 BP⃗가 수직이라 ∠APB가 직각이에요. 지름에 대한 원주각이 직각인 것과 같아요.'),
  ('두 직선 {x − 1/2} = {y/3}과 {x/3} = {y + 1/2}는 서로 평행하다.', false, '방향벡터가 (2, 3)과 (3, 2)라서 한쪽이 다른 쪽의 실수배가 아니에요. 평행하지 않아요.'),
  ('방향벡터가 서로 평행한 두 직선은 서로 평행하거나 일치한다.', true, '방향이 같으니 만나지 않거나, 한 점을 함께 지나면 겹쳐요.'),
  ('법선벡터가 (1, 2)인 직선의 기울기는 2이다.', false, '방향벡터는 (2, −1)이라 기울기는 −{1/2}이에요. 법선벡터와 방향벡터를 헷갈리면 안 돼요.'),
  ('직선 {x − 1/2} = {y − 3/4}의 기울기는 {1/2}이다.', false, '방향벡터가 (2, 4)라서 기울기는 {4/2} = 2예요. 분모끼리의 비가 방향벡터예요.'),
];

/// 방향벡터로 나타낸 직선 {x − x₁/a} = {y − y₁/b} 글.
String dirLineT(int x1, int y1, int a, int b) {
  String side(String v, int c, int d) {
    final top = _plus(v, -c);
    if (d == 1) return top;
    if (d == -1) return c == 0 ? '−$v' : '−($top)';
    return d < 0 ? '−{$top/${-d}}' : '{$top/$d}';
  }

  return '${side('x', x1, a)} = ${side('y', y1, b)}';
}

/// ax + by 글(계수 0 생략, 1 · −1 생략).
String axbyT(int a, int b) {
  final s = StringBuffer();
  void add(int k, String v) {
    if (k == 0) return;
    final body = k.abs() == 1 ? v : '${k.abs()}$v';
    if (s.isEmpty) {
      s.write(k < 0 ? '−$body' : body);
    } else {
      s.write(k < 0 ? ' − $body' : ' + $body');
    }
  }

  add(a, 'x');
  add(b, 'y');
  return s.isEmpty ? '0' : s.toString();
}

/// 직선 ax + by + c = 0 글.
String lineEqT(int a, int b, int c) => '${axbyT(a, b)}${_cst(c)} = 0';

/// 이루는 각을 cos²θ(분수)로 묻기 좋은 두 방향벡터 쌍(평행 · 수직 제외).
final List<(List<int>, List<int>)> _lp = () {
  final out = <(List<int>, List<int>)>[];
  for (var a = -3; a <= 3; a++) {
    for (var b = 1; b <= 3; b++) {
      for (var c = -3; c <= 3; c++) {
        for (var d = 1; d <= 3; d++) {
          final u = [a, b], v = [c, d];
          if (a == 0 || c == 0 || a * d - b * c == 0 || vDot(u, v) == 0) continue;
          if (gcd(a.abs(), b) != 1 || gcd(c.abs(), d) != 1) continue;
          out.add((u, v));
        }
      }
    }
  }
  return out;
}();

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t4Facts);
    case 1:
      final x1 = rnd(r, -4, 4), y1 = rnd(r, -4, 4);
      final a = _nz(r, 3), b = _nz(r, 4);
      if (a.abs() == b.abs()) return _t4Check(r, i);
      final m = Fr(b, a), c = fi(y1) - m * fi(x1);
      final ans = yLine(m, c);
      final w = Fr(a, b);
      return gPick(r, '점 ${jeul(comp([x1, y1]))} 지나고 방향벡터가 ${vv('u')} = ${comp([a, b])}인 직선의 방정식은?', ans,
          [yLine(w, fi(y1) - w * fi(x1)), yLine(-m, fi(y1) + m * fi(x1)), yLine(m, fi(x1) - m * fi(y1)), yLine(-w, fi(y1) + w * fi(x1)), yLine(m, c + fi(1))],
          '방향벡터 ${comp([a, b])}의 기울기는 y성분을 x성분으로 나눈 ${jyo(m.text)} 점 ${jeul(comp([x1, y1]))} 지나니 ${jyo(ans)}');
    case 2:
      final a = _nz(r, 5), b = _nz(r, 5), c = rnd(r, -6, 6);
      if (a == b) return _t4Check(r, i);
      final ok = r.nextBool();
      final shown = ok ? comp([a, b]) : comp([b, a]);
      return gOx('직선 ${lineEqT(a, b, c)}의 법선벡터 중 하나는 $shown이다.', ok,
          'x, y의 계수를 차례로 쓴 ${jga(comp([a, b]))} 법선벡터예요. 그 실수배도 모두 법선벡터예요.');
    default:
      final x1 = rnd(r, -4, 4), y1 = rnd(r, -4, 4), a = _nz(r, 4), b = _nz(r, 4);
      if (a.abs() == b.abs()) return _t4Check(r, i);
      final ans = lineEqT(a, b, -(a * x1 + b * y1));
      return gPick(r, '점 ${jeul(comp([x1, y1]))} 지나고 법선벡터가 ${vv('n')} = ${comp([a, b])}인 직선의 방정식은?', ans,
          [lineEqT(b, a, -(b * x1 + a * y1)), lineEqT(a, b, a * x1 + b * y1), lineEqT(a, -b, -(a * x1 - b * y1)), lineEqT(b, -a, -(b * x1 - a * y1)), lineEqT(a, b, -(a * x1 + b * y1) + 1)],
          vFix('${numText(a)}(x − ${numText(x1)}) + ${numText(b)}(y − ${numText(y1)}) = 0을 정리하면 ${jyo(ans)}'));
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final x1 = rnd(r, -4, 4), y1 = rnd(r, -4, 4), a = _nz(r, 3), b = _nz(r, 4);
      final t = sgnRnd(r, 1, 3);
      final k = x1 + a * t, ans = y1 + b * t;
      return gInt(r, '직선 ${dirLineT(x1, y1, a, b)} 위의 점 중 x좌표가 ${numText(k)}인 점의 y좌표는?', ans, [y1 - b * t, ans + 1, -ans, y1 + a * t],
          vFix('x = ${jro(numText(k))} 두면 양변의 값이 ${jyo(numText(t))} 그래서 y = ${numText(y1)} + ${vTimes(b, t)} = ${jyo(numText(ans))}'));
    case 1:
      final x1 = rnd(r, -5, 5), y1 = rnd(r, -5, 5), a = _nz(r, 4), b = _nz(r, 4);
      final c = -(a * x1 + b * y1);
      return gInt(r, '점 ${jeul(comp([x1, y1]))} 지나고 법선벡터가 ${comp([a, b])}인 직선의 방정식이 ${axbyT(a, b)} + c = 0일 때, 상수 c의 값은?', c,
          [-c, a * x1 - b * y1, c + 1, x1 + y1],
          vFix('${numText(a)}(x − ${numText(x1)}) + ${numText(b)}(y − ${numText(y1)}) = 0을 펼치면 상수항은 ${jyo(numText(c))}'));
    case 2:
      final (u, v) = pick(r, _lp);
      final dd = vDot(u, v);
      final ans = Fr(dd * dd, vN2(u) * vN2(v));
      return gFr(r, '두 직선 ${dirLineT(0, 0, u[0], u[1])}, ${jga(dirLineT(0, 0, v[0], v[1]))} 이루는 예각의 크기를 θ라 할 때, cos²θ의 값은?', ans,
          [fi(1) - ans == ans ? Fr(1, 3) : fi(1) - ans, Fr(dd.abs(), vN2(u) * vN2(v)), ans * Fr(1, 2), ans + Fr(1, 10), Fr(1, 2) == ans ? Fr(1, 4) : Fr(1, 2)],
          '방향벡터 ${comp(u)}, ${jwa(comp(v))} 내적은 ${numText(dd)}, 크기의 제곱은 ${vN2(u)}, ${jyo('${vN2(v)}')} cos²θ = {${dd * dd}/${vN2(u) * vN2(v)}} = ${jyo(ans.text)}',
          positive: true);
    case 3:
      final p = [rnd(r, -5, 5), rnd(r, -5, 5)];
      final h = [2 * _nz(r, 3), 2 * _nz(r, 3)];
      final q = [p[0] + h[0], p[1] + h[1]];
      final ans = vN2(h) ~/ 4;
      return gInt(r, '두 점 A${comp(p)}, B${comp(q)}의 위치벡터를 각각 $_a, $_b이라 하자. (${vv('p')} − $_a) · (${vv('p')} − $_b) = 0을 만족시키는 점 P가 나타내는 원의 반지름의 길이를 r라 할 때, r²의 값은?',
          ans, [vN2(h), vN2(h) ~/ 2, ans + 1, ans + 2],
          '선분 AB를 지름으로 하는 원이에요. AB² = ${jira('${vN2(h)}')} r² = {${vN2(h)}/4} = ${jyo('$ans')}');
    case 4:
      final (x, y, z) = pick(r, kTriples);
      final c = [r.nextBool() ? x : -x, r.nextBool() ? y : -y];
      final rr = rnd(r, 1, 6);
      return gInt(r, '${vcT('c', c[0], c[1])}일 때, |${vv('p')} − ${vv('c')}| = ${jeul('$rr')} 만족시키는 점 P가 나타내는 도형 위의 점 중 원점에서 가장 먼 점까지의 거리는?', z + rr,
          [(z - rr).abs(), z, rr, 2 * rr + z],
          '중심이 C${comp(c)}이고 반지름의 길이가 $rr인 원이에요. OC = ${jira('$z')} 가장 먼 거리는 $z + $rr = ${jyo('${z + rr}')}');
    default:
      while (true) {
        final a = _nz(r, 4), b = _nz(r, 4), c = _nz(r, 4);
        if ((a * c) % b != 0) continue;
        final k = -(a * c) ~/ b;
        final par = r.nextBool();
        final lead = par ? '법선벡터가 ${comp([a, b])}인 직선과 방향벡터가 (${numText(c)}, k)인 직선이 서로 평행할 때' : '방향벡터가 ${comp([a, b])}인 직선과 방향벡터가 (${numText(c)}, k)인 직선이 서로 수직일 때';
        final why = par ? '평행하면 방향벡터 (${numText(c)}, k)가 법선벡터와 수직이에요.' : '수직이면 두 방향벡터의 내적이 0이에요.';
        return gInt(r, '$lead, 실수 k의 값은?', k, [-k, b, k + 1, a * c], vFix('$why ${vTimes(a, c)} + ${numText(b)}k = 0에서 k = ${jyo(numText(k))}'));
      }
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (u, v) = pick(r, _lp);
      final x1 = rnd(r, -3, 3), y1 = rnd(r, -3, 3);
      final a = v[1], b = -v[0];
      final c = rnd(r, -5, 5);
      final dd = vDot(u, v);
      final ans = Fr(dd * dd, vN2(u) * vN2(v));
      final wrongN = Fr(vDot(u, [a, b]) * vDot(u, [a, b]), vN2(u) * vN2(v));
      return gFr(r, '직선 ${jwa(dirLineT(x1, y1, u[0], u[1]))} 직선 ${jga(lineEqT(a, b, c))} 이루는 예각의 크기를 θ라 할 때, cos²θ의 값은?', ans,
          [if (wrongN != ans) wrongN, Fr(1, 2) == ans ? Fr(1, 4) : Fr(1, 2), ans * Fr(1, 2), ans + Fr(1, 10), Fr(dd.abs(), vN2(u) * vN2(v))],
          '첫 직선의 방향벡터는 ${jyo(comp(u))} 둘째 직선은 법선벡터가 ${jira(comp([a, b]))} 방향벡터는 ${jyo(comp(v))} '
          'cos²θ = {${dd * dd}/${vN2(u)} × ${vN2(v)}} = ${jyo(ans.text)} 법선벡터를 그대로 방향벡터로 쓰면 안 돼요.',
          positive: true);
    case 1:
      while (true) {
        final (a, b, nn) = pick(r, const [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13), (8, 6, 10), (6, 8, 10)]);
        final sa = r.nextBool() ? a : -a, sb = r.nextBool() ? b : -b;
        final x1 = rnd(r, -3, 3), y1 = rnd(r, -3, 3);
        final px = rnd(r, -5, 5), py = rnd(r, -5, 5);
        final dot = sa * (px - x1) + sb * (py - y1);
        if (dot == 0) continue;
        final ans = Fr(dot.abs(), nn);
        return gFr(r, '점 A${jeul(comp([x1, y1]))} 지나고 법선벡터가 ${vv('n')} = ${comp([sa, sb])}인 직선과 점 P(${numText(px)}, ${numText(py)}) 사이의 거리는?', ans,
            [Fr(dot.abs(), nn * nn), Fr(dot.abs() + 1, nn), ans * fi(2), Fr(nn, dot.abs()) == ans ? ans + fi(1) : Fr(nn, dot.abs()), ans + fi(1)],
            '${vv('AP')} = ${jyo(comp([px - x1, py - y1]))} 거리는 ${jeul(vv('AP'))} ${vv('n')} 방향으로 잰 길이라 {|${vv('n')} · ${vv('AP')}|/|${vv('n')}|} = {${dot.abs()}/$nn} = ${jyo(ans.text)}',
            positive: true);
      }
    case 2:
      final p = [rnd(r, -5, 5), rnd(r, -5, 5)];
      final h = [2 * _nz(r, 4), 2 * _nz(r, 4)];
      final q = [p[0] + h[0], p[1] + h[1]];
      final ans = vN2(h) ~/ 4;
      return gInt(r, '두 점 A${comp(p)}, B${comp(q)}에 대하여 ${vdot('PA', 'PB')} = 0을 만족시키는 점 P가 나타내는 도형의 넓이가 kπ일 때, k의 값은?', ans,
          [vN2(h), vN2(h) ~/ 2, ans + 1, ans * 2 + 1],
          '∠APB가 직각이라 P는 선분 AB를 지름으로 하는 원 위에 있어요. AB² = ${jira('${vN2(h)}')} 반지름의 제곱은 ${jyo('$ans')} 넓이는 $ansπ라 k = ${jyo('$ans')}');
    case 3:
      final p = [rnd(r, -5, 5), rnd(r, -5, 5)];
      final h = [2 * _nz(r, 3), 2 * _nz(r, 3)];
      final q = [p[0] + h[0], p[1] + h[1]];
      final c = rnd(r, 1, 12);
      final ans = c + vN2(h) ~/ 4;
      final m = [p[0] + h[0] ~/ 2, p[1] + h[1] ~/ 2];
      return gInt(r, '두 점 A${comp(p)}, B${comp(q)}에 대하여 ${vdot('PA', 'PB')} = ${jeul('$c')} 만족시키는 점 P가 나타내는 도형은 원이다. 이 원의 반지름의 길이를 r라 할 때, r²의 값은?', ans,
          [c, vN2(h) ~/ 4, ans + c, vN2(h) + c],
          '선분 AB의 중점 M${comp(m)}에 대하여 ${vv('PA')} = ${vv('PM')} + ${vv('MA')}, ${vv('PB')} = ${vv('PM')} − ${jyo(vv('MA'))} '
          '내적은 PM² − MA² = ${jira('$c')} PM² = $c + ${vN2(h) ~/ 4} = ${jyo('$ans')}');
    case 4:
      final (x, y, z) = pick(r, const [(3, 4, 5), (4, 3, 5), (6, 8, 10), (8, 6, 10), (5, 12, 13), (12, 5, 13)]);
      final c = [r.nextBool() ? x : -x, r.nextBool() ? y : -y];
      final rr = rnd(r, 2, 9);
      final d2 = rnd(r, 1, rr - 1);
      // 원점에서 거리가 d2인 직선은 쓰지 않고, 중심을 지나는 직선과 중심에서 d2 떨어진 현을 함께 낸다.
      final pass = r.nextBool();
      if (pass) {
        return gInt(r, '${vcT('c', c[0], c[1])}일 때, |${vv('p')} − ${vv('c')}| = ${jeul('$rr')} 만족시키는 점 P가 나타내는 원과, 원점을 지나고 법선벡터가 ${comp([c[1], -c[0]])}인 직선이 만나는 두 점 사이의 거리는?',
            2 * rr, [rr, 2 * rr - 1, z, z + rr],
            '법선벡터 ${jga(comp([c[1], -c[0]]))} ${jwa(vv('c'))} 수직이라 이 직선의 방향벡터는 ${jwa(vv('c'))} 평행해요. 원점에서 ${vv('c')} 방향으로 그은 직선이라 중심 C를 지나요. 중심을 지나는 직선이 원과 만나는 두 점 사이의 거리는 지름 ${jyo('${2 * rr}')}');
      }
      final chord2 = 4 * (rr * rr - d2 * d2);
      return gLen(r, '중심이 C이고 반지름의 길이가 $rr인 원과, 점 C까지의 거리가 $d2인 직선이 만나는 두 점 사이의 거리는?', chord2,
          [4 * rr * rr, rr * rr - d2 * d2, 4 * (rr * rr + d2 * d2)],
          '중심에서 현에 내린 수선은 현을 이등분해요. 반쪽 길이의 제곱은 ${rr * rr} − ${d2 * d2} = ${jira('${rr * rr - d2 * d2}')} 현의 길이는 2${rad(rr * rr - d2 * d2) == '1' ? '' : ' × ${rad(rr * rr - d2 * d2)}'} = ${jyo(rad(chord2))}');
    default:
      while (true) {
        final u = vRand(r, 3), v = vRand(r, 3);
        if (u[0] * v[1] - u[1] * v[0] == 0 || u.contains(0) || v.contains(0)) continue;
        final x1 = rnd(r, -3, 3), y1 = rnd(r, -3, 3), t = sgnRnd(r, 1, 2), s = sgnRnd(r, 1, 2);
        final px = x1 + u[0] * t, py = y1 + u[1] * t;
        final x2 = px - v[0] * s, y2 = py - v[1] * s;
        return gInt(r, '두 직선 ${dirLineT(x1, y1, u[0], u[1])}, ${dirLineT(x2, y2, v[0], v[1])}의 교점의 좌표를 (a, b)라 할 때, a + b의 값은?', px + py,
            [px - py, x1 + y1, x2 + y2, px + py + 1],
            vFix('첫 직선 위의 점을 (${numText(x1)} + ${numText(u[0])}t, ${numText(y1)} + ${numText(u[1])}t)로 놓고 둘째 직선의 식에 넣으면 t = ${jyo(numText(t))} '
                '교점은 (${numText(px)}, ${numText(py)})이라 a + b = ${jyo(numText(px + py))}'));
      }
  }
}

final ElemTree _h3Vec4 = manuscriptTree(
  id: '고3-벡터-04',
  title: '직선과 원의 방정식',
  codes: _codesLine,
  summary: '한 점과 방향벡터 (a, b)로 직선 {x − x₁/a} = {y − y₁/b}, 한 점과 법선벡터 (a, b)로 직선 a(x − x₁) + b(y − y₁) = 0을 세워요. '
      '두 직선이 이루는 각은 방향벡터의 내적(절댓값)으로, 원은 |p⃗ − c⃗| = r 또는 (p⃗ − a⃗) · (p⃗ − b⃗) = 0으로 나타내요.',
  stages: [
    stage('고3-벡터-04', 'check', _check, '개념 이해', 25, 'H3-VC-04-K', _t4Check),
    stage('고3-벡터-04', 'compute', _c, '방향벡터 · 법선벡터 · 두 직선이 이루는 각 · 원', 45, 'H3-VC-04-C', _t4Calc),
    stage('고3-벡터-04', 'compute2', _c, '이루는 각 · 점과 직선 사이 거리 · 내적으로 나타낸 원 · 교점', 60, 'H3-VC-04-D', _t4Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _h3VecApplied = appliedTree(
  id: '고3-벡터-응용',
  title: '평면벡터 응용',
  codes: _codesAll,
  summary: '성분 · 내적 · 직선과 원을 거꾸로 쓰거나 두 단계로 이어 써요. 도형 문제는 좌표를 놓아 성분으로 풀거나, 한 점에서 시작하는 벡터로 나누어(분해) 풀어요.',
  remember: '|a⃗| = √{a₁² + a₂²} · a⃗ · b⃗ = |a⃗||b⃗|cos θ = a₁b₁ + a₂b₂ · 수직이면 내적 0 · |a⃗ ± b⃗|² = |a⃗|² ± 2a⃗ · b⃗ + |b⃗|² · '
      '내분점 {na⃗ + mb⃗/m + n}',
  core: '크기가 나오면 제곱해서 내적으로 펼치고, 각이 나오면 cos θ = {a⃗ · b⃗/|a⃗||b⃗|}로 바꿔요. 도형은 좌표를 놓으면 성분 계산으로, '
      '시작점을 맞춰 분해하면 내적의 성질로 풀려요',
  typePrefix: 'H3-VCX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final x1 = _nz(r, 4), x2 = _nz(r, 6), y2 = _nz(r, 6);
          if ((x1 * y2) % x2 != 0 || x1 == x2) continue;
          final k = x1 * y2 ~/ x2;
          return gInt(r, '두 벡터 (${numText(x1)}, □), ${jga(comp([x2, y2]))} 서로 평행할 때, □ 안에 알맞은 수는?', k, [-k, y2, k + 1, x2],
              '(${numText(x1)}, □) = t${comp([x2, y2])}에서 t = ${jira(Fr(x1, x2).text)} □ = ${numText(y2)}t = ${jyo(numText(k))}');
        }
      case 1:
        while (true) {
          final a = vRand(r, 4), b1 = _nz(r, 4), d = rnd(r, -10, 12);
          if (a[1] == 0 || (d - a[0] * b1) % a[1] != 0) continue;
          final b2 = (d - a[0] * b1) ~/ a[1];
          return gInt(r, '${vcT('a', a[0], a[1])}, ${vv('b')} = (${numText(b1)}, □)이고 ${vdot('a', 'b')} = ${numText(d)}일 때, □ 안에 알맞은 수는?', b2, [-b2, b2 + 1, d, b1],
              '${vTimes(a[0], b1)} ${a[1] < 0 ? '−' : '+'} ${a[1].abs()} × □ = ${jira(numText(d))} □ = ${jyo(numText(b2))}');
        }
      default:
        final (m, n) = pick(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2)]);
        final s = m + n;
        final a = [rnd(r, -6, 6), rnd(r, -6, 6)];
        final d = [s * sgnRnd(r, 1, 2), s * sgnRnd(r, 1, 2)];
        final b = [a[0] + d[0], a[1] + d[1]];
        final p = [a[0] + d[0] * m ~/ s, a[1] + d[1] * m ~/ s];
        return gInt(r, '두 점 A${comp(a)}, B${comp(b)}에 대하여 선분 AB를 $m : ${jro('$n')} 내분하는 점의 좌표가 (${numText(p[0])}, □)일 때, □ 안에 알맞은 수는?', p[1],
            [a[1] + d[1] * n ~/ s, -p[1], p[1] + 1, p[0]],
            'y좌표는 {${vTimes(n, a[1]).replaceFirst('1 × ', '')} + ${vTimes(m, b[1]).replaceFirst('1 × ', '')}/$s} = ${jyo(numText(p[1]))}'.replaceAll('{1 × ', '{').replaceAll('+ 1 × ', '+ '));
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final a = rnd(r, 2, 6), b = rnd(r, 2, 6), d = rnd(r, -a * b + 1, a * b - 1);
          final s2 = a * a + b * b - 2 * d;
          if (s2 <= 0) continue;
          return gInt(r, '|$_a| = $a, |$_b| = $b, |$_a − $_b| = ${rad(s2)}일 때, ${vdot('a', 'b')}의 값은?', d, [-d, 2 * d, d + 1, s2 - a * a],
              '$s2 = ${a * a} − 2${vdot('a', 'b')} + ${jira('${b * b}')} ${vdot('a', 'b')} = ${jyo(numText(d))}');
        }
      case 1:
        final a = rnd(r, 2, 6), b = 2 * rnd(r, 1, 4);
        final d = a * b ~/ 2;
        final neg = r.nextBool();
        return gInt(r, '|$_a| = $a이고 두 벡터 $_a, ${jga(_b)} 이루는 각의 크기가 ${piT(neg ? 2 : 1, 3)}, ${vdot('a', 'b')} = ${numText(neg ? -d : d)}일 때, |$_b|의 값은?', b,
            [2 * b, b ~/ 2, d, a],
            '${numText(neg ? -d : d)} = $a × |$_b| × ${neg ? '(−{1/2})' : '{1/2}'}에서 |$_b| = ${jyo('$b')}');
      default:
        final (x, y, z) = pick(r, kTriples);
        final k = rnd(r, 1, 3);
        return gInt(r, '|$_a| = ${z * k}이고 ${jwa(_a)} 방향이 같은 단위벡터가 (${Fr(x, z).text}, ${Fr(y, z).text})일 때, $_a의 x성분은?', x * k, [y * k, z * k, x, x * k + 1],
            '${jeun(_a)} 단위벡터의 ${z * k}배라 ${jira(comp([x * k, y * k]))} x성분은 ${jyo('${x * k}')}');
    }
  },
  mix: (r, i) {
    if (i % 2 == 0) {
      while (true) {
        final a = vRand(r, 4), b = vRand(r, 4);
        final den = vDot(a, b) - vN2(b);
        final num = vN2(a) - vDot(a, b);
        if (den == 0 || num % den != 0) continue;
        final k = -num ~/ den;
        if (k == 0) continue;
        return gInt(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, 두 벡터 $_a + k${jwa(_b)} $_a − ${jga(_b)} 서로 수직이 되도록 하는 실수 k의 값은?', k, [-k, k + 1, k - 1, 2 * k],
            '|$_a|² = ${vN2(a)}, ${vdot('a', 'b')} = ${numText(vDot(a, b))}, |$_b|² = ${jyo('${vN2(b)}')} '
            '($_a + k$_b) · ($_a − $_b) = |$_a|² − ${vdot('a', 'b')} + k(${vdot('a', 'b')} − |$_b|²) = 0에 넣으면 k = ${jyo(numText(k))}');
      }
    }
    final (m, n) = pick(r, const [(1, 1), (1, 2), (2, 1)]);
    final s = m + n;
    final a = [rnd(r, -4, 4), rnd(r, -4, 4)], d = [s * sgnRnd(r, 1, 2), s * sgnRnd(r, 1, 2)];
    final b = [a[0] + d[0], a[1] + d[1]];
    final p = [a[0] + d[0] * m ~/ s, a[1] + d[1] * m ~/ s];
    final what = m == n ? '선분 AB의 중점' : '선분 AB를 $m : ${jro('$n')} 내분하는 점';
    return gInt(r, '두 점 A${comp(a)}, B${comp(b)}에 대하여 ${jeul(what)} P라 할 때, 원점 O에 대하여 |${vv('OP')}|²의 값은?', vN2(p),
        [vN2(a) + vN2(b), vN2(p) + 1, vN2(d), (p[0] + p[1]) * (p[0] + p[1])],
        'P${jira(comp(p))} |${vv('OP')}|² = ${p[0] * p[0]} + ${p[1] * p[1]} = ${jyo('${vN2(p)}')}');
  },
  twoStep: (r, i) {
    final sq = r.nextBool();
    final w = 2 * rnd(r, 1, 4), h = sq ? w : 2 * rnd(r, 1, 4);
    final kind = i % 3;
    final rect = [('A', 0.0, 0.0), ('B', w * 1.0, 0.0), ('C', w * 1.0, h * 1.0), ('D', 0.0, h * 1.0)];
    final fig = vPolySk(rect);
    dotPt(fig, 'M', w * 1.0, h / 2);
    final sol = vPolySk(rect)..axes(-0.6, w + 1.0, -0.6, h + 1.0, head: 0.25);
    dotPt(sol, 'M', w * 1.0, h / 2);
    final m = h ~/ 2;
    final (e, val, why) = switch (kind) {
      0 => (vdot('AM', 'AC'), w * w + h * m, '${vv('AM')} = ($w, $m), ${vv('AC')} = ($w, $h)이라 ${w * w} + ${h * m}'),
      1 => (vdot('AM', 'BD'), -w * w + h * m, '${vv('AM')} = ($w, $m), ${vv('BD')} = (−$w, $h)이라 −${w * w} + ${h * m}'),
      _ => (vdot('MA', 'MD'), w * w - m * m, '${vv('MA')} = (−$w, −$m), ${vv('MD')} = (−$w, $m)이라 ${w * w} − ${m * m}'),
    };
    final lead = sq ? '한 변의 길이가 $w인 정사각형 ABCD에서' : '직사각형 ABCD에서 AB = $w, AD = $h이고,';
    return gInt(r, '$lead 변 BC의 중점을 M이라 할 때, $e의 값은?', val, [-val, w * w, val + w, 2 * w * w],
        'A를 원점, 변 AB를 x축 위에 놓으면 B($w, 0), C($w, $h), D(0, $h), M($w, ${jyo('$m)')} $why = ${jyo(numText(val))}',
        figure: fig.build(), solution: sol.build(caption: '좌표를 놓고 성분으로 내적'));
  },
  speed: (r, i) {
    final a = vRand(r, 5), b = vRand(r, 5);
    switch (i % 3) {
      case 0:
        return gInt(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, ${vdot('a', 'b')}의 값은?', vDot(a, b), [a[0] * b[1] + a[1] * b[0], -vDot(a, b), vDot(a, b) + 1, vDot(a, b) - 1],
            '${vPS(a[0], b[0], a[1], b[1])} = ${jyo(numText(vDot(a, b)))}');
      case 1:
        final (x, y, z) = pick(r, kTriples);
        return gInt(r, '${vcT('a', x, -y)}일 때, |$_a|의 값은?', z, [], '√{${x * x} + ${y * y}} = ${jyo('$z')}');
      default:
        final s = a[0] + b[0] + a[1] + b[1];
        return gInt(r, '${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}일 때, 벡터 $_a + $_b의 x성분과 y성분의 합은?', s, [a[0] - b[0] + a[1] - b[1], a[0] + b[0], a[1] + b[1], s + 1],
            '$_a + $_b = ${jira(comp([a[0] + b[0], a[1] + b[1]]))} 합은 ${jyo(numText(s))}');
    }
  },
);

/// 고3 「기하」 2단원 「평면벡터」.
final ElemUnit unitH3Vec = ElemUnit(
  id: 'h3-vec',
  grade: 12,
  term: 2,
  title: '평면벡터',
  achievementCodes: _codesAll,
  trees: [_h3Vec1, _h3Vec2, _h3Vec3, _h3Vec4],
  applied: _h3VecApplied,
);
