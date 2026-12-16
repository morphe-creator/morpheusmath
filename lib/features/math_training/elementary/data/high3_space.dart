/// 고3 「기하」 3단원 「공간도형과 공간좌표」 (고3 과정 grade 12, 2022 개정 기하 셋째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-space.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_space_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고3-공간-01 직선과 평면의 위치 관계 (평면의 결정, 꼬인 위치, 두 직선이 이루는 각)
/// - 고3-공간-02 삼수선의 정리와 이면각 (점과 직선 사이 거리, 이면각 · 두 평면이 이루는 각)
/// - 고3-공간-03 정사영 (선분 · 넓이의 정사영, cos θ)
/// - 고3-공간-04 공간좌표 (두 점 사이 거리, 내분점 · 무게중심, 대칭점 · 정사영)
/// - 고3-공간-05 구의 방정식 (표준형 · 일반형, 접하는 구, 평면으로 자른 단면)
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 기하 「공간도형과 공간좌표」 성취기준(번호는 반영 전 교육과정 문서로 확인).
const List<String> _codesPos = ['12기하03-01'];
const List<String> _codesPerp = ['12기하03-02'];
const List<String> _codesProj = ['12기하03-03'];
const List<String> _codesCoord = ['12기하03-04'];
const List<String> _codesSphere = ['12기하03-05'];
const List<String> _codesAll = ['12기하03-01', '12기하03-02', '12기하03-03', '12기하03-04', '12기하03-05'];

// ───────────────────────── 도구 ─────────────────────────

typedef V3 = List<int>;

V3 _sub(V3 a, V3 b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
int _dot3(V3 a, V3 b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
int _n3(V3 a) => _dot3(a, a);
V3 _cross(V3 a, V3 b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
bool _zero(V3 a) => a[0] == 0 && a[1] == 0 && a[2] == 0;

/// 좌표 글 (a, b, c).
String p3(V3 a) => comp(a);

/// 곱 글(음수는 괄호).
String _tm(int a, int b) => '${numText(a)} × ${b < 0 ? '(${numText(b)})' : '$b'}';

/// 항 글을 부호에 맞게 잇는다(「+ −」 없이).
String sumT(List<String> ts) {
  final b = StringBuffer(ts.first);
  for (final t in ts.skip(1)) {
    b.write(t.startsWith('−') ? ' − ${t.substring(1)}' : ' + $t');
  }
  return b.toString();
}

/// (x − a)² 꼴.
String _sq(String v, int a) => a == 0 ? '$v²' : (a > 0 ? '($v − $a)²' : '($v + ${-a})²');

/// 구의 방정식 (x − a)² + (y − b)² + (z − c)² = r².
String sphT(V3 c, int r2) => '${_sq('x', c[0])} + ${_sq('y', c[1])} + ${_sq('z', c[2])} = $r2';

/// 일반형 x² + y² + z² + Ax + By + Cz + D = 0.
String sphGenT(int a, int b, int c, int d) {
  final s = StringBuffer('x² + y² + z²');
  for (final (k, v) in [(a, 'x'), (b, 'y'), (c, 'z'), (d, '')]) {
    if (k == 0) continue;
    final body = v.isEmpty ? '${k.abs()}' : (k.abs() == 1 ? v : '${k.abs()}$v');
    s.write(k < 0 ? ' − $body' : ' + $body');
  }
  s.write(' = 0');
  return s.toString();
}

/// 정육면체 · 직육면체 ABCD-EFGH(윗면 ABCD, A 아래 E) 좌표: AB = w(x), AD = d(y), AE = h(z).
Map<String, V3> boxPts(int w, int d, int h) => {
      'A': [0, 0, h], 'B': [w, 0, h], 'C': [w, d, h], 'D': [0, d, h],
      'E': [0, 0, 0], 'F': [w, 0, 0], 'G': [w, d, 0], 'H': [0, d, 0],
    };

/// 직육면체 그림(실제 비율, 큰 쪽을 4로 맞춤).
ElemGeoFigure boxFig(int w, int d, int h, {List<(String, String)> segs = const [], List<(String, String)> dashes = const [], List<String> dots = const [], String caption = ''}) {
  final m = [w, d, h].reduce(max) / 4.0;
  final g = boxSketch(w / m, d / m, h / m);
  for (final (a, b) in segs) {
    g.seg(a, b);
  }
  for (final (a, b) in dashes) {
    g.dash(a, b);
  }
  return g.build(caption: caption);
}

/// 직육면체 그림 위에 점을 더 찍는다(좌표는 실제 값).
GeoSketch boxSk(int w, int d, int h) {
  final m = [w, d, h].reduce(max) / 4.0;
  return boxSketch(w / m, d / m, h / m);
}

String boxPt(GeoSketch g, String name, int w, int d, int h, double x, double y, double z) {
  final m = [w, d, h].reduce(max) / 4.0;
  final (px, py) = solidXY(x / m, y / m, z / m);
  return dotPt(g, name, px, py);
}

const String _cube = '정육면체 ABCD-EFGH';

/// 정육면체의 모서리 12개와 면의 대각선 12개(이름 두 글자).
const List<String> _edges = ['AB', 'BC', 'CD', 'DA', 'EF', 'FG', 'GH', 'HE', 'AE', 'BF', 'CG', 'DH'];
const List<String> _faceDiags = ['AC', 'BD', 'EG', 'FH', 'AF', 'BE', 'DG', 'CH', 'AH', 'DE', 'BG', 'CF'];

/// 두 직선의 위치 관계: 0 평행(일치 포함), 1 한 점에서 만남, 2 꼬인 위치.
int relLines(Map<String, V3> P, String l1, String l2) {
  final a = P[l1[0]]!, u = _sub(P[l1[1]]!, a);
  final b = P[l2[0]]!, v = _sub(P[l2[1]]!, b);
  if (_zero(_cross(u, v))) return 0;
  return _dot3(_cross(u, v), _sub(b, a)) == 0 ? 1 : 2;
}

/// 두 직선이 이루는 각의 cos²(분수).
Fr cos2Lines(Map<String, V3> P, String l1, String l2) {
  final u = _sub(P[l1[1]]!, P[l1[0]]!), v = _sub(P[l2[1]]!, P[l2[0]]!);
  final d = _dot3(u, v);
  return Fr(d * d, _n3(u) * _n3(v));
}

const List<String> _relName = ['서로 평행하다', '한 점에서 만난다', '꼬인 위치에 있다'];

// ───────────────────────── 1. 직선과 평면의 위치 관계 ─────────────────────────

const List<GeoFact> _t1Facts = [
  ('한 직선 위에 있지 않은 서로 다른 세 점은 하나의 평면을 결정한다.', true, '세 점이 한 직선 위에 있지 않으면 그 세 점을 지나는 평면은 꼭 하나예요.'),
  ('한 직선과 그 직선 위에 있지 않은 한 점은 하나의 평면을 결정한다.', true, '직선 위의 두 점과 바깥의 한 점, 곧 한 직선 위에 있지 않은 세 점이 되어 평면이 하나로 정해져요.'),
  ('서로 다른 두 평면이 만나면 그 교선은 한 점이다.', false, '서로 다른 두 평면이 만나면 교선은 직선이에요.'),
  ('꼬인 위치에 있는 두 직선은 한 평면 위에 있지 않다.', true, '한 평면 위의 두 직선은 만나거나 평행해요. 꼬인 위치는 만나지도 평행하지도 않은 경우예요.'),
  ('공간에서 서로 만나지 않는 두 직선은 항상 평행하다.', false, '꼬인 위치에 있을 수도 있어요. 정육면체의 모서리 AB와 CG가 그 예예요.'),
  ('직선 l이 평면 α 위의 서로 다른 두 직선과 수직이면 직선 l은 평면 α와 수직이다.', false, '두 직선이 「만나는」 두 직선이어야 해요. 평행한 두 직선과 수직인 것만으로는 부족해요.'),
  ('직선 l이 평면 α와 수직이면 직선 l은 평면 α 위의 모든 직선과 수직이다.', true, '직선과 평면이 수직이라는 뜻이 바로 평면 위의 모든 직선과 수직이라는 것이에요.'),
  ('한 평면에 수직인 서로 다른 두 직선은 서로 평행하다.', true, '같은 평면에 수직인 두 직선은 방향이 같아서 평행해요.'),
  ('한 직선에 평행한 서로 다른 두 평면은 서로 평행하다.', false, '두 평면이 만나고, 그 교선이 직선과 평행해도 돼요.'),
  ('한 평면에 평행한 서로 다른 두 직선은 서로 평행하다.', false, '바닥에 평행한 천장 위의 두 직선이 서로 만날 수도 있어요.'),
  ('평행한 두 평면이 다른 한 평면과 만나서 생기는 두 교선은 서로 평행하다.', true, '두 교선은 한 평면 위에 있고, 평행한 두 평면 위에 있어 만나지 않으니 평행해요.'),
  ('꼬인 위치에 있는 두 직선이 이루는 각은 한 직선을 평행이동하여 다른 직선과 만나게 한 뒤 잰다.', true, '평행이동해도 방향은 그대로라, 만나게 한 뒤의 각을 두 직선이 이루는 각으로 정해요.'),
];

/// 정육면체 위의 직선(모서리 · 면의 대각선) 두 개를 골라 관계를 본다.
(String, String, int) _cubePair(Random r, {bool diag = true}) {
  final pool = diag ? [..._edges, ..._faceDiags] : _edges;
  while (true) {
    final a = pick(r, pool), b = pick(r, pool);
    if (a == b) continue;
    return (a, b, relLines(boxPts(1, 1, 1), a, b));
  }
}

String _relWhy(String a, String b, int rel) => switch (rel) {
      0 => '직선 ${jwa(a)} 직선 ${jeun(b)} 방향이 같아서 서로 평행해요.',
      1 => '직선 ${jwa(a)} 직선 ${jeun(b)} 한 면(평면) 위에 있고 방향이 달라서 한 점에서 만나요.',
      _ => '직선 ${jwa(a)} 직선 ${jeun(b)} 한 평면 위에 있지 않아요. 만나지도 평행하지도 않으니 꼬인 위치예요.',
    };

/// 두 직선이 이루는 각(정육면체, 예각 또는 직각).
String _cubeAngle(Fr c2) => switch ((c2.n, c2.d)) {
      (0, 1) => piT(1, 2),
      (1, 2) => piT(1, 4),
      (1, 4) => piT(1, 3),
      _ => '',
    };

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t1Facts);
    case 1:
      final (a, b, rel) = _cubePair(r);
      final shown = r.nextBool() ? rel : (rel + 1 + r.nextInt(2)) % 3;
      return gOx('$_cube에서 두 직선 ${jwa(a)} ${jeun(b)} ${_relName[shown]}.', shown == rel, _relWhy(a, b, rel), figure: boxFig(1, 1, 1));
    case 2:
      while (true) {
        final (a, b, rel) = _cubePair(r);
        if (rel == 0) continue;
        final ans = _cubeAngle(cos2Lines(boxPts(1, 1, 1), a, b));
        if (ans.isEmpty) continue;
        final why = rel == 2
            ? '꼬인 위치라 한 직선을 평행이동해 만나게 한 뒤 재요. ${switch (ans) { '{π/2}' => '두 직선의 방향이 서로 수직이에요.', '{π/4}' => '모서리와 면의 대각선이 이루는 각이라 정사각형의 대각선이 만드는 각과 같아요.', _ => '면의 대각선 세 개로 정삼각형이 생겨요.' }} 답은 ${jyo(ans)}'
            : '두 직선이 한 면 위에서 만나요. 답은 ${jyo(ans)}';
        return gPick(r, '$_cube에서 두 직선 ${jwa(a)} ${jga(b)} 이루는 각의 크기는?', ans, [piT(1, 6), piT(1, 4), piT(1, 3), piT(1, 2), piT(2, 3)], why,
            figure: boxFig(1, 1, 1));
      }
    default:
      final (a, b, rel) = _cubePair(r, diag: false);
      return gPick(r, '$_cube에서 두 직선 ${jwa(a)} $b의 위치 관계로 옳은 것은?', _relName[rel],
          [for (var k = 0; k < 3; k++) if (k != rel) _relName[k], '한 평면 위에서 수직으로 만난다', '서로 일치한다'], _relWhy(a, b, rel),
          figure: boxFig(1, 1, 1));
  }
}

int _countRel(String a, int rel) => [for (final e in _edges) if (e != a && relLines(boxPts(1, 1, 1), a, e) == rel) e].length;

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
    case 1:
      final a = i % 6 == 0 ? pick(r, _edges) : pick(r, _faceDiags);
      final rel = r.nextInt(3);
      final n = _countRel(a, rel);
      final list = [for (final e in _edges) if (e != a && relLines(boxPts(1, 1, 1), a, e) == rel) e];
      final word = ['평행한', '한 점에서 만나는', '꼬인 위치에 있는'][rel];
      return gInt(r, '$_cube에서 직선 ${jwa(a)} $word 모서리의 개수는?', n, [n + 1, n - 1, 12 - n, 4],
          list.isEmpty ? '$word 모서리는 없어요. 답은 0이에요.' : '$word 모서리는 ${jro(list.join(', '))} $n개예요. 답은 ${jyo('$n')}',
          figure: boxFig(1, 1, 1));
    case 2:
      final n = rnd(r, 4, 7);
      final ans = n * (n - 1) * (n - 2) ~/ 6;
      return gInt(r, '공간에 서로 다른 점 $n개가 있다. 어느 세 점도 한 직선 위에 있지 않고, 어느 네 점도 한 평면 위에 있지 않을 때, 이 중 세 점으로 결정되는 평면의 개수는?', ans,
          [n * (n - 1) ~/ 2, n * (n - 1) * (n - 2), ans + 1, n],
          '세 점을 고를 때마다 서로 다른 평면이 하나씩 생겨요. $n개 중 3개를 고르는 방법의 수는 ${jyo('$ans')}');
    case 3:
      final (w, d, h, l) = pick(r, kQuads);
      final k = rnd(r, 1, 2);
      final diag = pick(r, const ['AG', 'BH', 'CE', 'DF']);
      return gInt(r, '직육면체 ABCD-EFGH에서 AB = ${w * k}, AD = ${d * k}, AE = ${h * k}일 때, 선분 $diag의 길이는?', l * k,
          [(w + d + h) * k, l * k + 1, l * k - 1],
          '밑면의 대각선 길이의 제곱은 ${w * w * k * k} + ${jyo('${d * d * k * k}')} 여기에 높이의 제곱 ${jeul('${h * h * k * k}')} 더하면 ${l * l * k * k}, 곧 $diag = ${jyo('${l * k}')}',
          figure: boxFig(w, d, h));
    case 4:
      final k = rnd(r, 2, 6);
      final kind = r.nextInt(2);
      final what = kind == 0 ? '선분 AC' : '선분 AG';
      final s2 = kind == 0 ? 2 * k * k : 3 * k * k;
      return gLen(r, '한 모서리의 길이가 $k인 $_cube에서 $what의 길이는?', s2, [k * k, 2 * k * k, 3 * k * k, 4 * k * k, 6 * k * k],
          kind == 0 ? '정사각형 ABCD의 대각선이라 √{$k² + $k²} = ${jyo(rad(s2))}' : '면의 대각선 ${jgo(radK(k, 2))} 높이가 $k인 직각삼각형의 빗변이라 √{${2 * k * k} + ${k * k}} = ${jyo(rad(s2))}',
          figure: boxFig(1, 1, 1));
    default:
      final k = rnd(r, 2, 6), m = rnd(r, 2, 6);
      final all = (k + m) * (k + m - 1) * (k + m - 2) ~/ 6;
      return gInt(r, '꼬인 위치에 있는 두 직선 l, m 위에 각각 서로 다른 점이 $k개, $m개 있다. 이 ${k + m}개의 점 중 세 점으로 결정되는 서로 다른 평면의 개수는?', k + m,
          [all, k * m, k + m + 1, k * m * 2],
          '세 점이 모두 한 직선 위에 있으면 평면이 생기지 않아요. l 위의 두 점과 m 위의 한 점이면 「직선 l과 그 점」이 정하는 평면이라 m 위의 점 수만큼 $m개, '
          '반대로 $k개예요. 꼬인 위치라 이 평면들은 모두 달라서 답은 ${jyo('${k + m}')}');
  }
}

/// 입체의 꼭짓점 좌표와 모서리.
const Map<String, (String, Map<String, V3>, List<String>)> _solids = {
  'cube': ('정육면체', {'A': [0, 0, 1], 'B': [1, 0, 1], 'C': [1, 1, 1], 'D': [0, 1, 1], 'E': [0, 0, 0], 'F': [1, 0, 0], 'G': [1, 1, 0], 'H': [0, 1, 0]}, _edges),
  'prism': ('삼각기둥', {'A': [0, 0, 2], 'B': [2, 0, 2], 'C': [1, 2, 2], 'D': [0, 0, 0], 'E': [2, 0, 0], 'F': [1, 2, 0]}, ['AB', 'BC', 'CA', 'DE', 'EF', 'FD', 'AD', 'BE', 'CF']),
  'pyramid': ('사각뿔', {'A': [1, 1, 2], 'B': [0, 0, 0], 'C': [2, 0, 0], 'D': [2, 2, 0], 'E': [0, 2, 0]}, ['AB', 'AC', 'AD', 'AE', 'BC', 'CD', 'DE', 'EB']),
  'tetra': ('삼각뿔', {'A': [1, 1, 2], 'B': [0, 0, 0], 'C': [2, 0, 0], 'D': [1, 2, 0]}, ['AB', 'AC', 'AD', 'BC', 'CD', 'DB']),
  'pentaprism': ('오각기둥', {'A': [2, 0, 2], 'B': [4, 1, 2], 'C': [4, 3, 2], 'D': [1, 4, 2], 'E': [0, 2, 2], 'F': [2, 0, 0], 'G': [4, 1, 0], 'H': [4, 3, 0], 'I': [1, 4, 0], 'J': [0, 2, 0]},
      ['AB', 'BC', 'CD', 'DE', 'EA', 'FG', 'GH', 'HI', 'IJ', 'JF', 'AF', 'BG', 'CH', 'DI', 'EJ']),
};

int _skewPairs(Map<String, V3> p, List<String> es) {
  var n = 0;
  for (var a = 0; a < es.length; a++) {
    for (var b = a + 1; b < es.length; b++) {
      if (relLines(p, es[a], es[b]) == 2) n++;
    }
  }
  return n;
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final w = 2 * rnd(r, 1, 3), d = rnd(r, 1, 5), h = rnd(r, 1, 5);
      final where = r.nextInt(3);
      // M: AB의 중점(where 0) · BC의 중점(1) · AE의 중점이 아닌 EF의 중점(2)
      final (mname, m, to) = switch (where) {
        0 => ('모서리 AB의 중점', <int>[w ~/ 2, 0, h], 'G'),
        1 => ('모서리 EF의 중점', <int>[w ~/ 2, 0, 0], 'C'),
        _ => ('모서리 AB의 중점', <int>[w ~/ 2, 0, h], 'H'),
      };
      final t = boxPts(w, d, h)[to]!;
      final s2 = _n3(_sub(t, m));
      final g = boxSk(w, d, h);
      boxPt(g, 'M', w, d, h, m[0].toDouble(), m[1].toDouble(), m[2].toDouble());
      final sol = boxSk(w, d, h);
      boxPt(sol, 'M', w, d, h, m[0].toDouble(), m[1].toDouble(), m[2].toDouble());
      sol.dash('M', to);
      return gLen(r, '직육면체 ABCD-EFGH에서 AB = $w, AD = $d, AE = ${jgo('$h')} ${jeul(mname)} M이라 할 때, 선분 M$to의 길이는?', s2,
          [s2 + 1, s2 - 1, s2 + d * d, s2 + w * w ~/ 4, (w * w + d * d + h * h)],
          '세 방향으로 나누어 재면 가로 ${(t[0] - m[0]).abs()}, 깊이 ${(t[1] - m[1]).abs()}, 높이 ${jyo('${(t[2] - m[2]).abs()}')} 제곱해서 더하면 ${jgo('$s2')} M$to = ${jyo(rad(s2))}',
          figure: g.build(), solution: sol.build(caption: '세 방향 길이로 나누어 피타고라스 정리'));
    case 1:
      while (true) {
        final w = rnd(r, 1, 4), d = rnd(r, 1, 4), h = rnd(r, 1, 4);
        final p = boxPts(w, d, h);
        final a = pick(r, _faceDiags), b = pick(r, [..._faceDiags, 'AG', 'BH', 'CE', 'DF']);
        if (a == b || relLines(p, a, b) == 0) continue;
        final c2 = cos2Lines(p, a, b);
        if (c2.n == 0 || c2.d > 400) continue;
        final u = _sub(p[a[1]]!, p[a[0]]!), v = _sub(p[b[1]]!, p[b[0]]!);
        return gFr(r, '직육면체 ABCD-EFGH에서 AB = $w, AD = $d, AE = $h이다. 두 직선 ${jwa(a)} ${jga(b)} 이루는 각의 크기를 θ라 할 때, cos²θ의 값은?', c2,
            [Fr(1) - c2, c2 * Fr(2), Fr(c2.n, c2.d + 1), Fr(c2.n + 1, c2.d)],
            'E를 원점, 모서리 EF, EH, EA를 x, y, z축으로 놓으면 $a 방향 ${jgo(p3(u))} $b 방향은 ${jyo(p3(v))} '
            'cos²θ = {(${numText(_dot3(u, v))})²/${_n3(u)} × ${_n3(v)}} = ${jyo(c2.text)}',
            figure: boxFig(w, d, h, dashes: const []), positive: true);
      }
    case 2:
      final key = pick(r, const ['cube', 'prism', 'pyramid', 'tetra', 'pentaprism']);
      final (name, p, es) = _solids[key]!;
      final n = _skewPairs(p, es);
      return gInt(r, '$name의 모서리 ${es.length}개 중 두 모서리를 골라 그 모서리를 포함하는 직선을 만들 때, 꼬인 위치에 있는 두 직선의 쌍의 개수는?', n,
          [n + es.length ~/ 3, n - 1, es.length * (es.length - 1) ~/ 2 - n, n * 2],
          '모서리 하나마다 꼬인 위치인 모서리를 세어 모두 더한 뒤, 한 쌍을 두 번 셌으니 2로 나눠요. 답은 ${jyo('$n')}');
    case 3:
      final (w, d, h, l) = pick(r, kQuads);
      final k = rnd(r, 1, 2);
      return gInt(r, '직육면체 ABCD-EFGH에서 AB = ${w * k}, AD = ${d * k}이고 대각선 AG의 길이가 ${l * k}일 때, 모서리 AE의 길이는?', h * k,
          [(l - w - d) * k, h * k + 1, h * k + 2, l * k - w * k],
          'AG² = AB² + AD² + AE²이라 ${l * l * k * k} = ${w * w * k * k} + ${d * d * k * k} + AE², AE² = ${h * h * k * k}, AE = ${jyo('${h * k}')}',
          figure: boxFig(w, d, h));
    case 4:
      final k = rnd(r, 2, 6);
      final ans = radQ(k * k, 3, 2);
      final g = boxFig(1, 1, 1);
      final sol = boxFig(1, 1, 1, dashes: const [('A', 'F'), ('F', 'H'), ('H', 'A')]);
      return gPick(r, '한 모서리의 길이가 $k인 $_cube에서 세 꼭짓점 A, F, H를 꼭짓점으로 하는 삼각형 AFH의 넓이는?', ans,
          [radQ(k * k, 3, 4), radQ(k * k, 2, 2), radQ(k * k, 3, 1), radQ(k * k, 6, 2), '${k * k}'],
          '세 변 AF, FH, HA가 모두 면의 대각선 ${jira(radK(k, 2))} 정삼각형이에요. 넓이는 {√{3}/4} × ${jyo('(${radK(k, 2)})² = $ans')}',
          figure: g, solution: sol);
    default:
      final k = rnd(r, 2, 5);
      final kind = r.nextInt(2);
      final ans = kind == 0 ? radQ(k, 2, 2) : radQ(k, 6, 2);
      final what = kind == 0 ? '선분 AC의 중점 M과 꼭짓점 B 사이의 거리' : '선분 AC의 중점 M과 꼭짓점 G 사이의 거리';
      return gPick(r, '한 모서리의 길이가 $k인 $_cube에서 $what는?', ans,
          [radQ(k, 3, 2), rad(2 * k * k), radQ(k, 5, 2), radK(k, 2), radQ(k, 6, 3), radQ(k, 2, 3)],
          kind == 0
              ? '정사각형의 두 대각선은 서로를 이등분하며 길이가 같아서 MB = {1/2}AC = {1/2} × ${jyo('${radK(k, 2)} = $ans')}'
              : 'MC = ${jgo(radQ(k, 2, 2))} CG = $k, 각 MCG가 직각이라 MG = √{${Fr(k * k, 2).text} + ${k * k}} = ${jyo(ans)}',
          figure: boxFig(1, 1, 1));
  }
}

final ElemTree _h3Space1 = manuscriptTree(
  id: '고3-공간-01',
  title: '직선과 평면의 위치 관계',
  codes: _codesPos,
  summary: '한 직선 위에 있지 않은 세 점이 평면을 하나로 정해요. 두 직선은 만나거나, 평행하거나, 꼬인 위치에 있고, 직선과 평면은 포함되거나 한 점에서 만나거나 평행해요. '
      '꼬인 두 직선이 이루는 각은 평행이동해서 만나게 한 뒤 재요.',
  stages: [
    stage('고3-공간-01', 'check', _check, '개념 이해', 25, 'H3-SP-01-K', _t1Check),
    stage('고3-공간-01', 'compute', _c, '위치 관계 세기 · 평면의 결정 · 대각선의 길이', 45, 'H3-SP-01-C', _t1Calc),
    stage('고3-공간-01', 'compute2', _c, '중점까지 거리 · 이루는 각 · 꼬인 위치 쌍 · 정삼각형 단면', 60, 'H3-SP-01-D', _t1Deep),
  ],
);

// ───────────────────────── 2. 삼수선의 정리와 이면각 ─────────────────────────

const List<GeoFact> _t2Facts = [
  ('평면 α 밖의 점 P, α 위의 점 O, α 위의 직선 l 위의 점 H에 대하여 PO ⊥ α이고 OH ⊥ l이면 PH ⊥ l이다.', true, '삼수선의 정리 첫째예요. PO ⊥ α라 PO ⊥ l, 여기에 OH ⊥ l이면 l이 평면 POH와 수직이라 PH ⊥ l이에요.'),
  ('평면 α 밖의 점 P, α 위의 점 O, α 위의 직선 l 위의 점 H에 대하여 PO ⊥ α이고 PH ⊥ l이면 OH ⊥ l이다.', true, '삼수선의 정리 둘째예요. l이 PO, PH와 모두 수직이라 평면 POH와 수직이고, 그 평면 위의 OH와도 수직이에요.'),
  ('PH ⊥ l, OH ⊥ l, PO ⊥ OH이면 PO ⊥ α이다.', true, '삼수선의 정리 셋째예요. l이 평면 POH와 수직이라 PO ⊥ l, 여기에 PO ⊥ OH이면 PO는 α 위의 만나는 두 직선과 수직이에요.'),
  ('PO ⊥ α이고 PH ⊥ l이면 PO = PH이다.', false, '직각삼각형 POH에서 PH는 빗변이라 PO보다 길어요(O = H일 때만 같아요).'),
  ('PO ⊥ α이고 OH ⊥ l이면 PH² = PO² + OH²이다.', true, 'PO ⊥ α라 각 POH가 직각이에요. 직각삼각형 POH에서 피타고라스 정리예요.'),
  ('점 P에서 평면 α에 내린 수선의 발과 점 P에서 α 위의 직선 l에 내린 수선의 발은 항상 같다.', false, '평면에 내린 수선의 발 O와 직선에 내린 수선의 발 H는 보통 달라요. 삼수선의 정리가 둘을 이어 줘요.'),
  ('평면 α 밖의 한 점 P에서 α에 내린 수선은 하나뿐이다.', true, '한 점을 지나고 한 평면에 수직인 직선은 하나뿐이에요.'),
  ('이면각의 크기는 교선 위의 한 점에서 두 반평면 위에 각각 교선에 수직인 반직선을 그었을 때 두 반직선이 이루는 각의 크기이다.', true, '이면각의 크기를 재는 방법 그대로예요.'),
  ('이면각의 크기는 교선 위의 어느 점을 잡느냐에 따라 달라진다.', false, '교선 위 어느 점에서 재도 두 반직선이 평행이동한 꼴이라 크기가 같아요.'),
  ('이면각의 크기는 항상 {π/2} 이하이다.', false, '이면각은 0부터 π까지 될 수 있어요. 두 평면이 이루는 각을 말할 때만 크지 않은 쪽을 골라 {π/2} 이하로 정해요.'),
  ('두 평면이 수직이면 한 평면 위의 모든 직선은 다른 평면과 수직이다.', false, '교선과 수직인 직선만 다른 평면과 수직이에요. 교선 자체는 다른 평면 위에 있어요.'),
  ('점 P와 평면 α 사이의 거리는 P에서 α에 내린 수선의 길이이다.', true, '평면 위의 점 중 P와 가장 가까운 점이 수선의 발이에요.'),
  ('삼수선의 정리에서 PH의 길이는 점 P와 직선 l 사이의 거리이다.', true, 'PH ⊥ l이라 H가 l 위에서 P와 가장 가까운 점이에요.'),
];

/// 삼수선 그림: 평면 α(평행사변형), 직선 l, P는 O 바로 위, H는 l 위.
/// [ph] PH를 그릴지, [oh] OH와 그 직각 표시를 그릴지, [solution]이면 PH ⊥ l 직각 표시까지.
ElemGeoFigure perpFig({bool oh = true, bool ph = true, bool solution = false, String caption = ''}) {
  final g = GeoSketch();
  final c = [g.aux(0, 0), g.aux(6.4, 0), g.aux(8.2, 3.0), g.aux(1.8, 3.0)];
  g.poly = c;
  for (var k = 0; k < 4; k++) {
    g.seg(c[k], c[(k + 1) % 4]);
  }
  g.axisLabel('α', 0.7, 0.35, 0, -1);
  // l: (1.0, 0.5) → (7.4, 2.3)
  const lx0 = 1.0, ly0 = 0.5, lx1 = 7.4, ly1 = 2.3;
  final l0 = g.aux(lx0, ly0), l1 = g.aux(lx1, ly1);
  g.seg(l0, l1);
  g.axisLabel('l', lx1 + 0.25, ly1 + 0.1, 1, 0);
  const ox = 3.2, oy = 2.5;
  g.pt('O', ox, oy);
  g.pt('P', ox, oy + 3.6);
  // H: O에서 l에 내린 수선의 발(그림 평면 기준)
  const dx = lx1 - lx0, dy = ly1 - ly0;
  final t = ((ox - lx0) * dx + (oy - ly0) * dy) / (dx * dx + dy * dy);
  g.pt('H', lx0 + t * dx, ly0 + t * dy);
  g.seg('P', 'O');
  g.rights.add(('P', 'O', c[1]));
  if (oh) {
    g.seg('O', 'H');
    g.rights.add(('O', 'H', l1));
  }
  if (ph) (solution ? g.dashes : g.segs).add(('P', 'H'));
  if (solution) g.rights.add(('P', 'H', l0));
  return g.build(caption: caption);
}

/// 밑면 사각형 ABCD(가로 w, 깊이 d)와 A 위의 점 P(높이 h).
GeoSketch rectP(int w, int d, int h) {
  final m = [w, d, h].reduce(max) / 4.0;
  final g = GeoSketch();
  for (final (n, x, y, z) in [('A', 0, 0, 0), ('B', w, 0, 0), ('C', w, d, 0), ('D', 0, d, 0), ('P', 0, 0, h)]) {
    final (px, py) = solidXY(x / m, y / m, z / m);
    g.pt(n, px, py);
  }
  g.poly = const ['A', 'B', 'C', 'D'];
  for (final (a, b) in const [('A', 'B'), ('B', 'C'), ('C', 'D'), ('D', 'A'), ('P', 'A')]) {
    g.seg(a, b);
  }
  g.rights.add(('P', 'A', 'B'));
  return g;
}

/// 정사각뿔 O-ABCD(밑면 한 변 2a, 높이 h).
GeoSketch pyrSk(int a, int h) {
  final m = max(2 * a, h) / 4.0;
  final g = GeoSketch();
  for (final (n, x, y, z) in [('A', 0, 0, 0), ('B', 2 * a, 0, 0), ('C', 2 * a, 2 * a, 0), ('D', 0, 2 * a, 0), ('O', a, a, h)]) {
    final (px, py) = solidXY(x / m, y / m, z / m);
    g.pt(n, px, py);
  }
  for (final (p, q) in const [('A', 'B'), ('B', 'C'), ('O', 'A'), ('O', 'B'), ('O', 'C')]) {
    g.seg(p, q);
  }
  for (final (p, q) in const [('C', 'D'), ('D', 'A'), ('O', 'D')]) {
    g.dash(p, q);
  }
  return g;
}

String pyrPt(GeoSketch g, String name, int a, int h, double x, double y, double z) {
  final m = max(2 * a, h) / 4.0;
  final (px, py) = solidXY(x / m, y / m, z / m);
  return dotPt(g, name, px, py);
}

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t2Facts);
    case 1:
      final kind = r.nextInt(3);
      final (given, ans) = switch (kind) {
        0 => ('PO ⊥ α, OH ⊥ l', 'PH ⊥ l'),
        1 => ('PO ⊥ α, PH ⊥ l', 'OH ⊥ l'),
        _ => ('PH ⊥ l, OH ⊥ l, PO ⊥ OH', 'PO ⊥ α'),
      };
      return gPick(r, '평면 α 밖의 점 P, α 위의 점 O, α 위의 직선 l 위의 점 H에 대하여 $given일 때, 항상 성립하는 것은?', ans,
          [for (final w in ['PH ⊥ l', 'OH ⊥ l', 'PO ⊥ α', 'PH ⊥ α', 'PO = PH', 'OH ⊥ α']) if (w != ans) w],
          '삼수선의 정리예요. 세 수선 중 두 개가 주어지면 나머지 하나가 성립해요. 답은 ${jyo(ans)}',
          figure: perpFig(oh: kind != 1, ph: kind != 0));
    case 2:
      final po = rnd(r, 2, 8), oh = rnd(r, 2, 8);
      final s2 = po * po + oh * oh;
      final ok = r.nextBool();
      final shown = ok ? s2 : pick(r, [(po + oh) * (po + oh), (po - oh).abs() * (po - oh).abs() + 1, po * po + 2 * oh * oh, s2 + 2]..removeWhere((x) => x == s2 || x <= 0));
      return gOx('평면 α 밖의 점 P에서 α에 내린 수선의 발을 O, O에서 α 위의 직선 l에 내린 수선의 발을 H라 하자. PO = $po, OH = $oh이면 PH = ${rad(shown)}이다.', ok,
          '삼수선의 정리로 PH ⊥ l이고, 각 POH가 직각이라 PH = √{${po * po} + ${oh * oh}} = ${jyo(rad(s2))}',
          figure: perpFig(ph: false));
    default:
      final what = r.nextBool();
      return gPick(r, what ? '정육면체 ABCD-EFGH에서 두 평면 ABCD, BFGC가 이루는 이면각 중 정육면체 안쪽 이면각의 크기는?' : '정육면체 ABCD-EFGH에서 두 평면 AEGC, BFGC가 이루는 각의 크기는?',
          what ? piT(1, 2) : piT(1, 4), [piT(1, 6), piT(1, 4), piT(1, 3), piT(1, 2), piT(2, 3)],
          what
              ? '교선 BC 위의 점 B에서 두 면 위에 BC와 수직인 BA, BF를 그으면 각 ABF가 직각이에요. 답은 ${jyo(piT(1, 2))}'
              : '교선 CG 위의 점 C에서 CA, CB가 모두 CG와 수직이라 각 ACB가 두 평면이 이루는 각이에요. 정사각형의 대각선과 변이 이루는 각이라 ${jyo(piT(1, 4))}',
          figure: boxFig(1, 1, 1));
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final po = rnd(r, 1, 8), oh = rnd(r, 1, 8);
      final s2 = po * po + oh * oh;
      return gLen(r, '평면 α 밖의 점 P에서 α에 내린 수선의 발을 O, 점 O에서 α 위의 직선 l에 내린 수선의 발을 H라 하자. PO = $po, OH = $oh일 때, 점 P와 직선 l 사이의 거리는?', s2,
          [(po + oh) * (po + oh), s2 + 1, s2 - 1, (po - oh) * (po - oh), 2 * s2],
          '삼수선의 정리로 PH ⊥ l이라 거리는 PH예요. 각 POH가 직각이라 PH = √{${po * po} + ${oh * oh}} = ${jyo(rad(s2))}',
          figure: perpFig(ph: false), solution: perpFig(solution: true, caption: 'PO ⊥ α, OH ⊥ l이면 PH ⊥ l'));
    case 1:
      final oh = rnd(r, 1, 7), ph = rnd(r, oh + 1, 10);
      final s2 = ph * ph - oh * oh;
      return gLen(r, '평면 α 밖의 점 P에서 α에 내린 수선의 발을 O, α 위의 직선 l에 내린 수선의 발을 H라 하자. PH = $ph, OH = $oh일 때, 선분 PO의 길이는?', s2,
          [ph * ph + oh * oh, s2 + 1, (ph - oh) * (ph - oh), s2 - 1],
          '삼수선의 정리로 OH ⊥ l이에요. 각 POH가 직각이라 PO = √{${ph * ph} − ${oh * oh}} = ${jyo(rad(s2))}',
          figure: perpFig(), solution: perpFig(solution: true));
    case 2:
      final w = rnd(r, 1, 6), d = rnd(r, 1, 6), h = rnd(r, 1, 6);
      final toBC = r.nextBool();
      final s2 = h * h + (toBC ? w * w : d * d);
      final g = rectP(w, d, h);
      final sol = rectP(w, d, h)..dash('P', toBC ? 'B' : 'D');
      sol.rights.add(('P', toBC ? 'B' : 'D', 'C'));
      return gLen(r, '직사각형 ABCD에서 AB = $w, AD = ${jgo('$d')} 평면 ABCD 밖의 점 P에 대하여 PA ⊥ (평면 ABCD), PA = $h일 때, 점 P와 직선 ${toBC ? 'BC' : 'CD'} 사이의 거리는?', s2,
          [h * h + w * w + d * d, h * h + (toBC ? d * d : w * w), s2 + 1, (h + (toBC ? w : d)) * (h + (toBC ? w : d))],
          'PA ⊥ (평면), A${toBC ? 'B ⊥ BC' : 'D ⊥ CD'}에서 삼수선의 정리로 P${toBC ? 'B ⊥ BC' : 'D ⊥ CD'}가 성립해요. 거리는 P${toBC ? 'B' : 'D'} = √{${h * h} + ${toBC ? w * w : d * d}} = ${jyo(rad(s2))}',
          figure: g.build(), solution: sol.build(caption: '삼수선의 정리로 수선의 발 찾기'));
    case 3:
      final (h, w, pb) = pick(r, kTriples);
      final d = rnd(r, 2, 8);
      final area = Fr(d * pb, 2);
      final sol = rectP(w, d, h)..dash('P', 'B')..dash('P', 'C');
      sol.rights.add(('P', 'B', 'C'));
      final g = rectP(w, d, h)..seg('P', 'B')..seg('P', 'C');
      return gFr(r, '직사각형 ABCD에서 AB = $w, AD = ${jgo('$d')} 평면 ABCD 밖의 점 P에 대하여 PA ⊥ (평면 ABCD), PA = $h일 때, 삼각형 PBC의 넓이는?', area,
          [Fr(d * h, 2), Fr(d * w, 2), Fr(d * pb), Fr(w * h, 2), area + Fr(1)],
          'AB ⊥ BC라 삼수선의 정리로 PB ⊥ BC예요. PB = √{${h * h} + ${w * w}} = ${jgo('$pb')} 넓이는 {1/2} × $d × $pb = ${jyo(area.text)}',
          figure: g.build(), solution: sol.build(caption: 'PB ⊥ BC'), positive: true);
    case 4:
      final (dd, h, s) = pick(r, kTriples);
      final w = rnd(r, 1, 6);
      final ans = Fr(dd, s);
      final g = boxSk(w, dd, h)..seg('A', 'B')..seg('A', 'H')..seg('B', 'G');
      final sol = boxSk(w, dd, h)..seg('A', 'B')..seg('A', 'H')..seg('B', 'G');
      sol.rights.add(('A', 'H', 'G'));
      sol.rights.add(('E', 'H', 'G'));
      return gFr(r, '직육면체 ABCD-EFGH에서 AB = $w, AD = $dd, AE = $h이다. 두 평면 ABGH, EFGH가 이루는 각의 크기를 θ라 할 때, cos θ의 값은?', ans,
          [Fr(h, s), Fr(dd, h), Fr(h, dd), Fr(w, s), Fr(dd, s + 1)],
          '교선 GH는 평면 AEHD와 수직이라 HA ⊥ GH, HE ⊥ GH예요. 그래서 θ는 각 AHE이고 AH = √{${dd * dd} + ${h * h}} = ${jira('$s')} cos θ = {HE/AH} = ${jyo(ans.text)}',
          figure: g.build(), solution: sol.build(caption: '교선에 수직인 두 선분 HA, HE'), positive: true);
    default:
      final (a, h, sl) = pick(r, kTriples);
      final ans = Fr(a, sl);
      final g = pyrSk(a, h);
      final sol = pyrSk(a, h);
      pyrPt(sol, 'M', a, h, 2.0 * a, a.toDouble(), 0);
      pyrPt(sol, 'I', a, h, a.toDouble(), a.toDouble(), 0);
      sol.dash('O', 'M');
      sol.dash('O', 'I');
      sol.dash('I', 'M');
      return gFr(r, '밑면의 한 변의 길이가 ${2 * a}, 높이가 $h인 정사각뿔 O-ABCD에서 옆면 OBC와 밑면 ABCD가 이루는 각의 크기를 θ라 할 때, cos θ의 값은?', ans,
          [Fr(h, sl), Fr(a, h), Fr(2 * a, sl), Fr(a, 2 * sl), Fr(h, a)],
          '밑면의 중심을 I, BC의 중점을 M이라 하면 OI ⊥ (밑면), IM ⊥ BC라 삼수선의 정리로 OM ⊥ BC예요. θ는 각 OMI이고 IM = $a, OM = √{${h * h} + ${a * a}} = ${jira('$sl')} cos θ = {IM/OM} = ${jyo(ans.text)}',
          figure: g.build(), solution: sol.build(caption: '교선 BC에 수직인 OM, IM'), positive: true);
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (h, b, pc) = pick(r, kTriples);
      final a = rnd(r, 2, 9);
      final area = Fr(a * pc, 2);
      final m = [a, b, h].reduce(max) / 4.0;
      GeoSketch fig() {
        final g = GeoSketch();
        for (final (n, x, y, z) in [('C', 0, 0, 0), ('B', a, 0, 0), ('A', 0, b, 0), ('P', 0, b, h)]) {
          final (px, py) = solidXY(x / m, y / m, z / m);
          g.pt(n, px, py);
        }
        g.poly = const ['A', 'B', 'C'];
        for (final (p, q) in const [('A', 'B'), ('B', 'C'), ('C', 'A'), ('P', 'A'), ('P', 'B'), ('P', 'C')]) {
          g.seg(p, q);
        }
        g.rights.add(('A', 'C', 'B'));
        g.rights.add(('P', 'A', 'C'));
        return g;
      }
      final sol = fig()..rights.add(('P', 'C', 'B'));
      return gFr(r, '각 C가 직각인 직각삼각형 ABC에서 BC = $a, CA = ${jgo('$b')} 평면 ABC 밖의 점 P에 대하여 PA ⊥ (평면 ABC), PA = $h일 때, 삼각형 PBC의 넓이는?', area,
          [Fr(a * h, 2), Fr(a * b, 2), Fr(a * pc), Fr(b * pc, 2), area + Fr(1, 2)],
          'PA ⊥ (평면), AC ⊥ BC라 삼수선의 정리로 PC ⊥ BC예요. PC = √{${h * h} + ${b * b}} = ${jgo('$pc')} 넓이는 {1/2} × $a × $pc = ${jyo(area.text)}',
          figure: fig().build(), solution: sol.build(caption: 'PC ⊥ BC'), positive: true);
    case 1:
      while (true) {
        final p = 2 * rnd(r, 1, 4), q = rnd(r, 1, 8), s = 2 * rnd(r, 1, 4);
        final s4 = p * p * q * q + q * q * s * s + s * s * p * p;
        if (s4 % 4 != 0) continue;
        final s2 = s4 ~/ 4;
        final m = [p, q, s].reduce(max) / 4.0;
        final g = GeoSketch();
        for (final (n, x, y, z) in [('O', 0, 0, 0), ('A', p, 0, 0), ('B', 0, q, 0), ('C', 0, 0, s)]) {
          final (px, py) = spaceXY(x / m, y / m, z / m);
          g.pt(n, px, py);
        }
        for (final (a, b) in const [('O', 'A'), ('O', 'B'), ('O', 'C'), ('A', 'B'), ('B', 'C'), ('C', 'A')]) {
          g.seg(a, b);
        }
        return gLen(r, '사면체 OABC에서 세 모서리 OA, OB, OC가 서로 수직이고 OA = $p, OB = $q, OC = $s일 때, 삼각형 ABC의 넓이는?', s2,
            [(p * q * q * s) ~/ 4, s2 + 1, (p * q + q * s + s * p) * (p * q + q * s + s * p) ~/ 4, p * p * q * q ~/ 4 + s * s],
            'O에서 AB에 내린 수선의 발을 H라 하면 OC ⊥ (평면 OAB)라 삼수선의 정리로 CH ⊥ AB예요. OH = {${p * q}/AB}, CH² = ${s * s} + OH²이라 '
            '(넓이)² = {1/4}AB² × CH² = {1/4}(${p * p * q * q} + ${q * q * s * s} + ${s * s * p * p}) = ${jyo('$s2')} 넓이는 ${jyo(rad(s2))}',
            figure: g.build());
      }
    case 2:
      final k = 2 * rnd(r, 1, 4);
      final s2 = 3 * k * k ~/ 2;
      final g = boxFig(1, 1, 1);
      final sol = boxSk(1, 1, 1);
      boxPt(sol, 'M', 1, 1, 1, 0.5, 0.5, 0);
      sol.dash('A', 'M');
      sol.dash('E', 'M');
      sol.dash('F', 'H');
      return gLen(r, '한 모서리의 길이가 $k인 정육면체 ABCD-EFGH에서 꼭짓점 A와 직선 FH 사이의 거리는?', s2, [2 * k * k, k * k, k * k ~/ 2, 3 * k * k, s2 + 2],
          'FH의 중점을 M이라 하면 EM ⊥ FH이고 AE ⊥ (평면 EFGH)라 삼수선의 정리로 AM ⊥ FH예요. EM = ${jgo(radQ(k, 2, 2))} AM = √{${k * k} + ${k * k ~/ 2}} = ${jyo(rad(s2))}',
          figure: g, solution: sol.build(caption: 'AE ⊥ 평면, EM ⊥ FH이면 AM ⊥ FH'));
    case 3:
      final w = rnd(r, 1, 5), h = rnd(r, 1, 5);
      final ans = Fr(w * w, w * w + 2 * h * h);
      final g = boxSk(w, w, h)..seg('A', 'F')..seg('A', 'H')..dash('F', 'H');
      final sol = boxSk(w, w, h)..seg('A', 'F')..seg('A', 'H')..dash('F', 'H');
      boxPt(sol, 'M', w, w, h, w / 2, w / 2, 0);
      sol.dash('A', 'M');
      sol.dash('E', 'M');
      return gFr(r, '밑면이 한 변의 길이가 $w인 정사각형이고 높이가 $h인 직육면체 ABCD-EFGH에서 평면 AFH와 평면 EFGH가 이루는 각의 크기를 θ라 할 때, cos²θ의 값은?', ans,
          [Fr(2 * h * h, w * w + 2 * h * h), Fr(w * w, 2 * h * h), Fr(w * w, w * w + h * h), Fr(w * w, 2 * (w * w + h * h)), Fr(h * h, w * w + h * h)],
          'FH의 중점 M에서 EM ⊥ FH, AM ⊥ FH(삼수선의 정리)라 θ는 각 AME예요. EM² = ${Fr(w * w, 2).text}, AM² = ${Fr(w * w, 2).text} + ${jira('${h * h}')} cos²θ = {EM²/AM²} = ${jyo(ans.text)}',
          figure: g.build(), solution: sol.build(caption: '교선 FH에 수직인 AM, EM'), positive: true);
    case 4:
      while (true) {
        final a = rnd(r, 1, 5), l = rnd(r, a + 1, 9);
        if (l * l - a * a <= 2 * a * a) continue;
        final ans = Fr(a * a, l * l - a * a);
        final g = pyrSk(a, 4);
        final sol = pyrSk(a, 4);
        pyrPt(sol, 'M', a, 4, 2.0 * a, a.toDouble(), 0);
        pyrPt(sol, 'I', a, 4, a.toDouble(), a.toDouble(), 0);
        sol.dash('O', 'M');
        sol.dash('O', 'I');
        sol.dash('I', 'M');
        return gFr(r, '밑면의 한 변의 길이가 ${2 * a}이고 옆모서리의 길이가 모두 $l인 정사각뿔 O-ABCD에서 옆면 OBC와 밑면 ABCD가 이루는 각의 크기를 θ라 할 때, cos²θ의 값은?', ans,
            [Fr(a * a, l * l), Fr(4 * a * a, l * l - a * a), Fr(a * a, l * l + a * a), Fr(2 * a * a, l * l), Fr(l * l - 2 * a * a, l * l - a * a)],
            'BC의 중점 M에서 OM ⊥ BC, 밑면의 중심 I에서 IM ⊥ BC라 θ는 각 OMI예요. OM² = ${l * l} − ${a * a} = ${jgo('${l * l - a * a}')} IM = ${jira('$a')} cos²θ = {IM²/OM²} = ${jyo(ans.text)}',
            figure: g.build(), solution: sol.build(caption: '옆면의 높이 OM과 IM'), positive: true);
      }
    default:
      final a = rnd(r, 1, 5), h = rnd(r, 1, 8);
      final s2 = a * a + h * h;
      final g = pyrSk(a, h);
      final sol = pyrSk(a, h);
      pyrPt(sol, 'M', a, h, a.toDouble(), 0, 0);
      pyrPt(sol, 'I', a, h, a.toDouble(), a.toDouble(), 0);
      sol.dash('O', 'M');
      sol.dash('O', 'I');
      sol.dash('I', 'M');
      return gLen(r, '밑면의 한 변의 길이가 ${2 * a}, 높이가 $h인 정사각뿔 O-ABCD에서 꼭짓점 O와 직선 AB 사이의 거리는?', s2, [2 * a * a + h * h, h * h, s2 + 1, 4 * a * a + h * h],
          '밑면의 중심 I에서 AB에 내린 수선의 발 M은 AB의 중점이고 OI ⊥ (밑면)이라 삼수선의 정리로 OM ⊥ AB예요. OM = √{${h * h} + ${a * a}} = ${jyo(rad(s2))}',
          figure: g.build(), solution: sol.build(caption: 'OI ⊥ 밑면, IM ⊥ AB이면 OM ⊥ AB'));
  }
}

final ElemTree _h3Space2 = manuscriptTree(
  id: '고3-공간-02',
  title: '삼수선의 정리와 이면각',
  codes: _codesPerp,
  summary: '평면 밖의 점 P에서 평면에 내린 수선 PO, O에서 평면 위 직선 l에 내린 수선 OH, P에서 l에 내린 수선 PH 중 두 개가 수직이면 나머지도 수직이에요(삼수선의 정리). '
      '이면각은 교선 위 한 점에서 두 면 위에 교선과 수직인 반직선을 그어 그 사이 각으로 재요.',
  stages: [
    stage('고3-공간-02', 'check', _check, '개념 이해', 25, 'H3-SP-02-K', _t2Check),
    stage('고3-공간-02', 'compute', _c, '점과 직선 사이 거리 · 삼각형의 넓이 · 이면각', 45, 'H3-SP-02-C', _t2Calc),
    stage('고3-공간-02', 'compute2', _c, '수직인 세 모서리 · 정육면체 · 정사각뿔의 이면각', 60, 'H3-SP-02-D', _t2Deep),
  ],
);

// ───────────────────────── 3. 정사영 ─────────────────────────

const List<GeoFact> _t3Facts = [
  ('선분 AB와 평면 α가 이루는 각의 크기가 θ일 때, 선분 AB의 평면 α 위로의 정사영의 길이는 AB cos θ이다.', true, 'A, B에서 α에 수선을 내리면 직각 사다리꼴이 생기고, 정사영은 AB를 θ만큼 기울인 밑변이라 AB cos θ예요.'),
  ('선분의 정사영의 길이는 원래 선분의 길이보다 길 수 있다.', false, 'cos θ ≤ 1이라 정사영의 길이는 원래 길이보다 길 수 없어요.'),
  ('두 평면 α, β가 이루는 각의 크기가 θ일 때, 평면 β 위의 넓이가 S인 도형의 평면 α 위로의 정사영의 넓이는 S cos θ이다.', true, '교선과 수직인 방향의 길이만 cos θ배로 줄고, 교선 방향의 길이는 그대로라 넓이가 cos θ배예요.'),
  ('평면 α에 수직인 선분의 α 위로의 정사영은 한 점이다.', true, '선분 위의 모든 점에서 내린 수선의 발이 한 점에 모여요.'),
  ('평면 α에 평행한 선분의 α 위로의 정사영의 길이는 원래 선분의 길이와 같다.', true, '두 끝점에서 내린 수선의 길이가 같아 직사각형이 생기니 길이가 그대로예요.'),
  ('원의 정사영은 항상 원이다.', false, '원이 있는 평면이 기울어져 있으면 한 방향으로만 줄어 타원이 돼요.'),
  ('직선과 평면이 이루는 각의 크기 θ의 범위는 0 ≤ θ ≤ π이다.', false, '직선과 평면이 이루는 각은 0 ≤ θ ≤ {π/2}로 정해요.'),
  ('두 평면 α, β가 이루는 각의 크기가 θ일 때, 평면 β 위의 넓이가 S인 도형의 평면 α 위로의 정사영의 넓이는 S sin θ이다.', false, 'S cos θ예요. 두 평면이 평행(θ = 0)이면 넓이가 그대로여야 하니 sin이 아니에요.'),
  ('두 평면이 수직이면 한 평면 위의 도형의 다른 평면 위로의 정사영의 넓이는 0이다.', true, 'cos {π/2} = 0이에요. 도형이 선분이나 점으로 납작해져요.'),
  ('직선 l과 평면 α가 이루는 각은 l과 l의 α 위로의 정사영이 이루는 각이다.', true, '그 각이 직선과 평면이 이루는 각의 뜻이에요.'),
  ('삼각형의 정사영은 항상 삼각형이다.', false, '삼각형이 있는 평면이 α와 수직이면 정사영은 선분이 돼요.'),
];

/// 정사영 그림: 평면 α 위에 비스듬한 선분 AB. [solution]이면 A', B'와 수선.
ElemGeoFigure projFig({bool solution = false}) {
  final g = GeoSketch();
  final c = [g.aux(0, 0), g.aux(7, 0), g.aux(8.6, 2.6), g.aux(1.6, 2.6)];
  g.poly = c;
  for (var k = 0; k < 4; k++) {
    g.seg(c[k], c[(k + 1) % 4]);
  }
  g.axisLabel('α', 0.7, 0.35, 0, -1);
  g.pt('A', 2.2, 3.6);
  g.pt('B', 6.4, 5.4);
  g.seg('A', 'B');
  if (solution) {
    g.pt("A'", 2.2, 1.0);
    g.pt("B'", 6.4, 1.6);
    g.dash('A', "A'");
    g.dash('B', "B'");
    g.seg("A'", "B'");
    g.rights.add(('A', "A'", "B'"));
  }
  return g.build(caption: solution ? "정사영 A'B' = AB cos θ" : '');
}

/// (θ 글, cos 글, cos²의 분수) — π/6, π/4, π/3.
const List<(int, int)> _angs = [(1, 6), (1, 4), (1, 3)];
String _cosT((int, int) a) => switch (a) { (1, 6) => '{√{3}/2}', (1, 4) => '{√{2}/2}', _ => '{1/2}' };

/// S cos θ 글(S 정수).
String _scos(int s, (int, int) a) => switch (a) { (1, 6) => radQ(s, 3, 2), (1, 4) => radQ(s, 2, 2), _ => Fr(s, 2).text };

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t3Facts);
    case 1:
      final s = 2 * rnd(r, 2, 9);
      final a = pick(r, _angs);
      final ans = _scos(s, a);
      return gPick(r, '평면 β 위의 넓이가 $s인 도형을 평면 α 위로 정사영했다. 두 평면 α, β가 이루는 각의 크기가 ${piT(a.$1, a.$2)}일 때, 정사영의 넓이는?', ans,
          [for (final b in _angs) if (b != a) _scos(s, b), '$s', '${s * 2}', Fr(s, 4).text],
          '정사영의 넓이는 S cos θ = $s × ${jyo('${_cosT(a)} = $ans')}');
    case 2:
      final l = 2 * rnd(r, 2, 8);
      final a = pick(r, _angs);
      final ok = r.nextBool();
      final right = _scos(l, a);
      final shown = ok ? right : _scos(l, pick(r, [for (final b in _angs) if (b != a) b]));
      return gOx('길이가 $l인 선분 AB와 평면 α가 이루는 각의 크기가 ${piT(a.$1, a.$2)}일 때, 선분 AB의 α 위로의 정사영의 길이는 $shown이다.', ok,
          '정사영의 길이는 AB cos θ = $l × ${jyo('${_cosT(a)} = $right')}', figure: projFig());
    default:
      final s = rnd(r, 2, 12) * 2;
      final ok = r.nextBool();
      return gOx('넓이가 $s인 삼각형이 있는 평면과 평면 α가 이루는 각의 크기가 {π/3}일 때, 이 삼각형의 α 위로의 정사영의 넓이는 ${ok ? s ~/ 2 : s * 2}이다.', ok,
          '정사영의 넓이는 $s × cos {π/3} = $s × {1/2} = ${jyo('${s ~/ 2}')}');
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final l = 2 * rnd(r, 1, 8);
      final a = pick(r, _angs);
      final s2 = switch (a) { (1, 6) => 3 * l * l ~/ 4, (1, 4) => l * l ~/ 2, _ => l * l ~/ 4 };
      return gLen(r, '길이가 $l인 선분 AB와 평면 α가 이루는 각의 크기가 ${piT(a.$1, a.$2)}일 때, 선분 AB의 평면 α 위로의 정사영의 길이는?', s2,
          [l * l, l * l ~/ 4, 3 * l * l ~/ 4, l * l ~/ 2, s2 + 1],
          '정사영의 길이는 AB cos θ = $l × ${jyo('${_cosT(a)} = ${rad(s2)}')}', figure: projFig(), solution: projFig(solution: true));
    case 1:
      final s = rnd(r, 2, 15);
      final a = pick(r, _angs);
      final ans = _scos(s, a);
      return gPick(r, '평면 β 위의 넓이가 $s인 도형의 평면 α 위로의 정사영의 넓이는? (단, 두 평면 α, β가 이루는 각의 크기는 ${piT(a.$1, a.$2)}이다.)', ans,
          [for (final b in _angs) if (b != a) _scos(s, b), '$s', Fr(s, 4).text, radQ(s, 3, 3)],
          '$s × cos ${piT(a.$1, a.$2)} = $s × ${jyo('${_cosT(a)} = $ans')}');
    case 2:
      while (true) {
        final s = rnd(r, 3, 20), sp = rnd(r, 1, s - 1);
        final ans = Fr(sp, s);
        if (ans.d > 12) continue;
        return gFr(r, '평면 β 위의 넓이가 $s인 도형의 평면 α 위로의 정사영의 넓이가 $sp이다. 두 평면 α, β가 이루는 각의 크기를 θ라 할 때, cos θ의 값은?', ans,
            [Fr(s, sp), Fr(s - sp, s), Fr(sp, s + sp), Fr(sp + 1, s)],
            '$sp = $s cos θ라 cos θ = ${jyo(ans.text)}', positive: true);
      }
    case 3:
      final w = rnd(r, 1, 6), d = rnd(r, 1, 6), h = rnd(r, 1, 6);
      final s2 = w * w + d * d;
      final sol = boxSk(w, d, h)..dash('A', 'G')..dash('E', 'G');
      return gLen(r, '직육면체 ABCD-EFGH에서 AB = $w, AD = $d, AE = $h일 때, 선분 AG의 평면 EFGH 위로의 정사영의 길이는?', s2,
          [w * w + d * d + h * h, (w + d) * (w + d), s2 + 1, h * h + w * w],
          'A의 정사영은 E, G의 정사영은 G 자신이라 정사영은 선분 EG예요. EG = √{${w * w} + ${d * d}} = ${jyo(rad(s2))}',
          figure: boxFig(w, d, h, segs: const [('A', 'G')]), solution: sol.build(caption: 'AG의 정사영은 EG'));
    case 4:
      final k = 2 * rnd(r, 1, 6);
      final a = pick(r, const [(1, 3), (1, 6)]);
      final ans = a == (1, 3) ? radQ(k * k, 3, 8) : Fr(3 * k * k, 8).text;
      return gPick(r, '한 변의 길이가 $k인 정삼각형이 있는 평면과 평면 α가 이루는 각의 크기가 ${piT(a.$1, a.$2)}일 때, 이 정삼각형의 α 위로의 정사영의 넓이는?', ans,
          [radQ(k * k, 3, 4), radQ(k * k, 3, 8), Fr(3 * k * k, 8).text, radQ(k * k, 6, 8), Fr(k * k, 4).text, radQ(k * k, 3, 2)],
          '정삼각형의 넓이는 {√{3}/4} × $k² = ${jgo(radQ(k * k, 3, 4))} 여기에 cos ${piT(a.$1, a.$2)} = ${jeul(_cosT(a))} 곱하면 ${jyo(ans)}');
    default:
      final r0 = 2 * rnd(r, 1, 5);
      final ans = r0 * r0 ~/ 2;
      return gInt(r, '반지름의 길이가 $r0인 원이 있는 평면과 평면 α가 이루는 각의 크기가 {π/3}이다. 이 원의 α 위로의 정사영의 넓이가 kπ일 때, k의 값은?', ans,
          [r0 * r0, r0 * r0 ~/ 4, ans + 1],
          '원의 넓이는 ${r0 * r0}π, 정사영의 넓이는 ${r0 * r0}π × {1/2} = $ansπ라 k = ${jyo('$ans')}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final w = rnd(r, 1, 5), d = rnd(r, 1, 5), h = rnd(r, 1, 5);
      final t = w * w * d * d + d * d * h * h + h * h * w * w;
      final ans = Fr(w * w * d * d, t);
      final g = boxSk(w, d, h)..seg('A', 'F')..seg('A', 'H')..dash('F', 'H');
      final sol = boxSk(w, d, h)..seg('A', 'F')..seg('A', 'H')..dash('F', 'H');
      return gFr(r, '직육면체 ABCD-EFGH에서 AB = $w, AD = $d, AE = $h이다. 평면 AFH와 평면 EFGH가 이루는 각의 크기를 θ라 할 때, cos²θ의 값은?', ans,
          [Fr(d * d * h * h + h * h * w * w, t), Fr(w * w * d * d, t + w * w), Fr(h * h, w * w + d * d + h * h), Fr(w * d, w * d + h * h)],
          '삼각형 AFH의 평면 EFGH 위로의 정사영은 삼각형 EFH이고 넓이는 ${jyo(Fr(w * d, 2).text)} 삼각형 AFH의 넓이의 제곱은 {1/4}(${w * w * d * d} + ${d * d * h * h} + ${h * h * w * w})라 '
          'cos²θ = {(EFH의 넓이)²/(AFH의 넓이)²} = ${jyo(ans.text)}',
          figure: g.build(), solution: sol.build(caption: '정사영의 넓이 = (넓이) × cos θ'), positive: true);
    case 1:
      final (a, b, c) = pick(r, kTriples);
      final k = rnd(r, 2, 8);
      final ans = Fr(k * k * a, c);
      return gFr(r, '한 변의 길이가 $k인 정사각형이 있는 평면 β와 평면 α가 이루는 각의 크기를 θ라 하자. cos θ = ${Fr(a, c).text}일 때, 이 정사각형의 α 위로의 정사영의 넓이는?', ans,
          [Fr(k * k * b, c), Fr(k * a, c), Fr(k * k * c, a), Fr(k * k * a, c) + Fr(1)],
          '$k² × ${Fr(a, c).text} = ${jyo(ans.text)}', positive: true);
    case 2:
      final (a, b, c) = pick(r, kTriples);
      final r0 = rnd(r, 2, 10);
      final ans = Fr(r0 * r0 * b, c);
      return gFr(r, '반지름의 길이가 $r0인 원판이 지면과 이루는 각의 크기를 θ라 하자. sin θ = ${jgo(Fr(a, c).text)} 햇빛이 지면에 수직으로 비칠 때, 지면에 생기는 원판의 그림자의 넓이가 kπ이다. k의 값은?', ans,
          [Fr(r0 * r0 * a, c), Fr(r0 * b, c), Fr(r0 * r0 * c, b), Fr(r0 * r0, 1)],
          '그림자는 원판의 정사영이에요. cos θ = √{1 − sin²θ} = ${jira(Fr(b, c).text)} 넓이는 ${r0 * r0}π × ${Fr(b, c).text}, k = ${jyo(ans.text)}', positive: true);
    case 3:
      final a = pick(r, _angs);
      final l = 2 * rnd(r, 2, 8);
      final p = _scos(l, a);
      final ans = piT(a.$1, a.$2);
      return gPick(r, '길이가 $l인 선분 AB의 평면 α 위로의 정사영의 길이가 $p일 때, 직선 AB와 평면 α가 이루는 각의 크기는?', ans,
          [piT(1, 6), piT(1, 4), piT(1, 3), piT(1, 2), piT(2, 3)],
          'cos θ = (정사영의 길이) ÷ AB = $p ÷ $l = ${jira(_cosT(a))} θ = ${jyo(ans)}',
          figure: projFig(), solution: projFig(solution: true));
    case 4:
      final w = rnd(r, 1, 6), d = rnd(r, 1, 6), h = rnd(r, 1, 6);
      final ans = Fr(w * w + d * d, w * w + d * d + h * h);
      final sol = boxSk(w, d, h)..dash('A', 'G')..dash('E', 'G');
      return gFr(r, '직육면체 ABCD-EFGH에서 AB = $w, AD = $d, AE = $h이다. 직선 AG와 평면 EFGH가 이루는 각의 크기를 θ라 할 때, cos²θ의 값은?', ans,
          [Fr(h * h, w * w + d * d + h * h), Fr(w * w + d * d, h * h), Fr(w * w, w * w + d * d + h * h), Fr(d * d + h * h, w * w + d * d + h * h)],
          'AG의 정사영은 EG라 θ는 각 AGE예요. EG² = ${jgo('${w * w + d * d}')} AG² = ${jira('${w * w + d * d + h * h}')} cos²θ = {EG²/AG²} = ${jyo(ans.text)}',
          figure: boxFig(w, d, h, segs: const [('A', 'G')]), solution: sol.build(caption: 'AG와 그 정사영 EG'), positive: true);
    default:
      final p = rnd(r, 2, 9), q = rnd(r, 2, 9);
      final (a, _, c) = pick(r, kTriples);
      final ans = Fr(p * q * a, 2 * c);
      return gFr(r, '두 변의 길이가 $p, $q이고 그 끼인각이 직각인 삼각형이 평면 β 위에 있다. 두 평면 α, β가 이루는 각의 크기를 θ라 할 때 cos θ = ${jira(Fr(a, c).text)} 하자. 이 삼각형의 α 위로의 정사영의 넓이는?', ans,
          [Fr(p * q * a, c), Fr(p * q, 2), Fr(p * q * c, 2 * a), ans + Fr(1, 2)],
          '삼각형의 넓이는 ${jyo(Fr(p * q, 2).text)} 정사영의 넓이는 ${Fr(p * q, 2).text} × ${Fr(a, c).text} = ${jyo(ans.text)}', positive: true);
  }
}

final ElemTree _h3Space3 = manuscriptTree(
  id: '고3-공간-03',
  title: '정사영',
  codes: _codesProj,
  summary: '평면 밖의 점에서 평면에 내린 수선의 발이 그 점의 정사영이에요. 선분의 정사영의 길이는 AB cos θ, 넓이가 S인 도형의 정사영의 넓이는 S cos θ예요. '
      'θ는 직선과 평면, 또는 두 평면이 이루는 각(0 이상 {π/2} 이하)이에요.',
  stages: [
    stage('고3-공간-03', 'check', _check, '개념 이해', 25, 'H3-SP-03-K', _t3Check),
    stage('고3-공간-03', 'compute', _c, '정사영의 길이 · 넓이 · cos θ', 45, 'H3-SP-03-C', _t3Calc),
    stage('고3-공간-03', 'compute2', _c, '넓이로 이면각 · 그림자 · 직선과 평면이 이루는 각', 60, 'H3-SP-03-D', _t3Deep),
  ],
);

// ───────────────────────── 4. 공간좌표 ─────────────────────────

const List<GeoFact> _t4Facts = [
  ('점 (a, b, c)에서 xy평면에 내린 수선의 발의 좌표는 (a, b, 0)이다.', true, 'xy평면 위의 점은 z좌표가 0이에요. x, y좌표는 그대로예요.'),
  ('점 (a, b, c)를 yz평면에 대하여 대칭이동한 점의 좌표는 (a, −b, −c)이다.', false, 'yz평면에 대한 대칭은 x좌표의 부호만 바꿔 (−a, b, c)예요. (a, −b, −c)는 x축에 대한 대칭이에요.'),
  ('점 (a, b, c)를 원점에 대하여 대칭이동한 점의 좌표는 (−a, −b, −c)이다.', true, '원점 대칭은 세 좌표의 부호를 모두 바꿔요.'),
  ('점 (a, b, c)를 x축에 대하여 대칭이동한 점의 좌표는 (a, −b, −c)이다.', true, 'x축에 대한 대칭은 x좌표는 그대로, 나머지 두 좌표의 부호를 바꿔요.'),
  ('두 점 (x₁, y₁, z₁), (x₂, y₂, z₂) 사이의 거리는 √{(x₂ − x₁)² + (y₂ − y₁)² + (z₂ − z₁)²}이다.', true, '피타고라스 정리를 두 번 쓰면 나와요.'),
  ('점 (a, b, c)와 xy평면 사이의 거리는 |c|이다.', true, 'xy평면에 내린 수선의 발이 (a, b, 0)이라 거리는 |c|예요.'),
  ('점 (a, b, c)와 z축 사이의 거리는 |c|이다.', false, 'z축에 내린 수선의 발은 (0, 0, c)라 거리는 √{a² + b²}예요.'),
  ('점 (a, b, c)와 y축 사이의 거리는 |b|이다.', false, 'y축에 내린 수선의 발은 (0, b, 0)이라 거리는 √{a² + c²}예요.'),
  ('선분 AB의 중점의 좌표는 두 점 A, B의 좌표를 각각 더해 2로 나눈 것이다.', true, '1 : 1 내분점이라 각 좌표의 평균이에요.'),
  ('점 (1, 2, 3)의 zx평면 위로의 정사영은 점 (1, 0, 3)이다.', true, 'zx평면 위의 점은 y좌표가 0이에요.'),
  ('x축 위의 점은 y좌표만 0이다.', false, 'x축 위의 점은 y좌표와 z좌표가 모두 0이에요.'),
  ('두 점 (1, 0, 0), (0, 1, 0) 사이의 거리는 1이다.', false, '√{1 + 1} = √{2}예요.'),
];

/// 좌표공간 그림: 축과 점 P(실제 좌표). [foot]이면 xy평면 위의 수선의 발과 점선(해설용).
ElemGeoFigure axesFig(Map<String, V3> pts, {bool foot = false, String caption = ''}) {
  final m = [for (final v in pts.values) for (final c in v) c.abs()].fold<int>(1, max).toDouble();
  final s = 4.0 / m;
  final g = spaceAxes(5.2);
  for (final e in pts.entries) {
    final v = e.value;
    final (x, y) = spaceXY(v[0] * s, v[1] * s, v[2] * s);
    dotPt(g, e.key, x, y);
    if (foot) {
      final (fx, fy) = spaceXY(v[0] * s, v[1] * s, 0);
      final f = g.aux(fx, fy);
      g.dash(e.key, f);
    }
  }
  return g.build(caption: caption);
}

const List<(String, List<int>)> _syms = [
  ('xy평면', [1, 1, -1]), ('yz평면', [-1, 1, 1]), ('zx평면', [1, -1, 1]),
  ('x축', [1, -1, -1]), ('y축', [-1, 1, -1]), ('z축', [-1, -1, 1]), ('원점', [-1, -1, -1]),
];

V3 _rand3(Random r, int k) {
  while (true) {
    final v = [sgnRnd(r, 1, k), sgnRnd(r, 1, k), sgnRnd(r, 1, k)];
    if ({v[0].abs(), v[1].abs(), v[2].abs()}.length == 3) return v;
  }
}

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t4Facts);
    case 1:
      final p = _rand3(r, 6);
      final (name, f) = pick(r, _syms);
      String img(List<int> f) => p3([p[0] * f[0], p[1] * f[1], p[2] * f[2]]);
      final ans = img(f);
      return gPick(r, '점 P${jeul(p3(p))} $name에 대하여 대칭이동한 점의 좌표는?', ans, [for (final (n, g) in _syms) if (n != name) img(g)]..shuffle(r),
          '$name에 대한 대칭은 ${switch (name) { 'xy평면' => 'z좌표', 'yz평면' => 'x좌표', 'zx평면' => 'y좌표', 'x축' => 'y, z좌표', 'y축' => 'x, z좌표', 'z축' => 'x, y좌표', _ => '세 좌표' }}의 부호를 바꿔요. 답은 ${jyo(ans)}');
    case 2:
      final (a, b, c, d) = pick(r, kQuads);
      final p = [rnd(r, -4, 4), rnd(r, -4, 4), rnd(r, -4, 4)];
      final q = [p[0] + a * (r.nextBool() ? 1 : -1), p[1] + b * (r.nextBool() ? 1 : -1), p[2] + c * (r.nextBool() ? 1 : -1)];
      final ok = r.nextBool();
      final shown = ok ? d : pick(r, [d + 1, a + b + c, d - 1]);
      return gOx('두 점 A${p3(p)}, B${p3(q)} 사이의 거리는 $shown이다.', ok, 'AB = √{${a * a} + ${b * b} + ${c * c}} = ${jyo('$d')}');
    default:
      final p = _rand3(r, 6);
      final (name, z) = pick(r, const [('xy평면', 2), ('yz평면', 0), ('zx평면', 1)]);
      final f = [...p]..[z] = 0;
      final ans = p3(f);
      return gPick(r, '점 P${p3(p)}에서 $name에 내린 수선의 발의 좌표는?', ans,
          [for (var k = 0; k < 3; k++) if (k != z) p3([for (var t = 0; t < 3; t++) t == k ? 0 : p[t]]), p3([for (var t = 0; t < 3; t++) t == z ? -p[t] : p[t]]),
            p3([for (var t = 0; t < 3; t++) t == z ? p[t] : 0]), p3([for (var t = 0; t < 3; t++) t == z || t == (z + 1) % 3 ? 0 : p[t]])],
          '$name 위의 점은 ${['x', 'y', 'z'][z]}좌표가 0이에요. 나머지는 그대로라 ${jyo(ans)}',
          figure: axesFig({'P': p}));
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (a, b, c, d) = pick(r, kQuads);
      final p = [rnd(r, -5, 5), rnd(r, -5, 5), rnd(r, -5, 5)];
      final q = [p[0] + a * (r.nextBool() ? 1 : -1), p[1] + b * (r.nextBool() ? 1 : -1), p[2] + c * (r.nextBool() ? 1 : -1)];
      return gInt(r, '두 점 A${p3(p)}, B${p3(q)} 사이의 거리는?', d, [a + b + c, d * d, d + 1],
          '좌표의 차가 ${(q[0] - p[0]).abs()}, ${(q[1] - p[1]).abs()}, ${jira('${(q[2] - p[2]).abs()}')} AB = √{${a * a} + ${b * b} + ${c * c}} = ${jyo('$d')}');
    case 1:
      final (m, n) = pick(r, const [(1, 1), (1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2)]);
      final s = m + n;
      final a = [rnd(r, -5, 5), rnd(r, -5, 5), rnd(r, -5, 5)];
      final d = [s * sgnRnd(r, 0, 2), s * sgnRnd(r, 1, 2), s * sgnRnd(r, 0, 2)];
      final b = [a[0] + d[0], a[1] + d[1], a[2] + d[2]];
      final p = [for (var k = 0; k < 3; k++) a[k] + d[k] * m ~/ s];
      final sum = p[0] + p[1] + p[2];
      final what = m == n ? '선분 AB의 중점' : '선분 AB를 $m : ${jro('$n')} 내분하는 점';
      final rev = [for (var k = 0; k < 3; k++) a[k] + d[k] * n ~/ s];
      return gInt(r, '두 점 A${p3(a)}, B${p3(b)}에 대하여 ${jga(what)} (p, q, r)일 때, p + q + r의 값은?', sum, [rev[0] + rev[1] + rev[2], sum + 1, -sum, sum - 1],
          '각 좌표마다 {${n == 1 ? '' : n}A + ${m == 1 ? '' : m}B/$s}로 계산하면 ${jira(p3(p))} p + q + r = ${jyo(numText(sum))}');
    case 2:
      final a = _rand3(r, 5), b = _rand3(r, 5), c = _rand3(r, 5);
      final g = Fr(a[0] + b[0] + c[0] + a[1] + b[1] + c[1] + a[2] + b[2] + c[2], 3);
      return gFr(r, '세 점 A${p3(a)}, B${p3(b)}, C${jeul(p3(c))} 꼭짓점으로 하는 삼각형 ABC의 무게중심의 좌표가 (p, q, r)일 때, p + q + r의 값은?', g,
          [g * Fr(3), g + Fr(1), -g, g - Fr(1)],
          '무게중심은 세 꼭짓점 좌표의 평균이라 p + q + r = {(세 점의 모든 좌표의 합)/3} = ${jyo(g.text)}');
    case 3:
      while (true) {
        final a = _rand3(r, 5), b = _rand3(r, 5);
        if (a[0] == b[0]) continue;
        final t = Fr(_n3(a) - _n3(b), 2 * (a[0] - b[0]));
        if (t.d > 6) continue;
        return gFr(r, '두 점 A${p3(a)}, B${jro(p3(b))}부터 같은 거리에 있는 x축 위의 점 P의 x좌표는?', t,
            [-t, t + Fr(1), Fr(_n3(a) - _n3(b), a[0] - b[0]), t - Fr(1)],
            'P(t, 0, 0)라 하면 PA² = PB²에서 ${_sq('t', a[0])} + ${a[1] * a[1] + a[2] * a[2]} = ${_sq('t', b[0])} + ${jyo('${b[1] * b[1] + b[2] * b[2]}')} '
            't²이 지워져 일차방정식이 되고 t = ${jyo(t.text)}');
      }
    case 4:
      final p = _rand3(r, 6);
      final k = r.nextInt(3);
      final ax = ['x', 'y', 'z'][k];
      final s2 = _n3(p) - p[k] * p[k];
      return gLen(r, '점 P${jwa(p3(p))} $ax축 사이의 거리는?', s2, [p[k] * p[k], _n3(p), s2 + 1, (_n3(p) - s2)],
          '$ax축에 내린 수선의 발은 $ax좌표만 남긴 점이라 거리는 나머지 두 좌표로 √{$s2} = ${jyo(rad(s2))}',
          figure: axesFig({'P': p}));
    default:
      final p = _rand3(r, 5);
      final kind = r.nextInt(3);
      final (q, s2, what) = switch (kind) {
        0 => ('xy평면', 4 * p[2] * p[2], 'z좌표의 부호만 달라 PQ = 2|${numText(p[2])}|'),
        1 => ('z축', 4 * (p[0] * p[0] + p[1] * p[1]), 'x, y좌표의 부호가 달라 PQ = 2√{${p[0] * p[0] + p[1] * p[1]}}'),
        _ => ('원점', 4 * _n3(p), '세 좌표의 부호가 모두 달라 PQ = 2√{${_n3(p)}}'),
      };
      return gLen(r, '점 P${jeul(p3(p))} $q에 대하여 대칭이동한 점을 Q라 할 때, 선분 PQ의 길이는?', s2, [s2 ~/ 4, s2 + 4, 4 * _n3(p), 4 * p[0] * p[0], 4 * p[1] * p[1]],
          '$what = ${jyo(rad(s2))}');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      while (true) {
        final a = _rand3(r, 5), b = _rand3(r, 5);
        if (a[1] == b[1]) continue;
        final t = Fr(_n3(a) - _n3(b), 2 * (a[1] - b[1]));
        if (t.d > 6) continue;
        return gFr(r, '두 점 A${p3(a)}, B${p3(b)}에 대하여 AP = BP를 만족시키는 y축 위의 점 P의 y좌표는?', t,
            [-t, t + Fr(1), Fr(_n3(a) - _n3(b), a[1] - b[1]), t - Fr(1)],
            'P(0, t, 0)라 하면 AP² = BP²에서 ${_sq('t', a[1])} + ${a[0] * a[0] + a[2] * a[2]} = ${_sq('t', b[1])} + ${jyo('${b[0] * b[0] + b[2] * b[2]}')} '
            't²이 지워져 일차방정식이 되고 t = ${jyo(t.text)}');
      }
    case 1:
      while (true) {
        final a = [rnd(r, -3, 3), rnd(r, -3, 3), rnd(r, -3, 3)];
        final u = _rand3(r, 4);
        final c1 = rnd(r, -4, 4), c2 = rnd(r, -4, 4);
        final rest = u[1] * (c1 - a[1]) + u[2] * (c2 - a[2]);
        if (rest % u[0] != 0) continue;
        final k = a[0] - rest ~/ u[0];
        final b = [a[0] + u[0], a[1] + u[1], a[2] + u[2]];
        final c = [k, c1, c2];
        if (_dot3(_sub(b, a), _sub(c, a)) != 0 || _zero(_sub(c, a))) continue;
        final kx = a[0] == 0 ? 'k' : (a[0] > 0 ? '(k − ${a[0]})' : '(k + ${-a[0]})');
        final kt = u[0] == 1 ? kx : (u[0] == -1 ? '−$kx' : '${numText(u[0])}$kx');
        return gInt(r, '세 점 A${p3(a)}, B${p3(b)}, C(k, ${numText(c1)}, ${numText(c2)})에 대하여 ∠BAC = 90°일 때, k의 값은?', k, [-k, k + 1, k - 1, a[0]],
            'AB² + AC² = BC²을 펼치면 B와 A의 좌표의 차, C와 A의 좌표의 차를 성분끼리 곱해 더한 값이 0이라는 식이 돼요. '
            '${sumT([kt, _tm(u[1], c1 - a[1]), _tm(u[2], c2 - a[2])])} = 0에서 k = ${jyo(numText(k))}');
      }
    case 2:
      final u = [sgnRnd(r, 1, 3), sgnRnd(r, 1, 3), 1];
      final m = rnd(r, 1, 3), n = rnd(r, 1, 3);
      final p = [rnd(r, -4, 4), rnd(r, -4, 4), 0];
      final a = [p[0] + m * u[0], p[1] + m * u[1], m];
      final b = [p[0] - n * u[0], p[1] - n * u[1], -n];
      return gInt(r, '두 점 A${p3(a)}, B${jeul(p3(b))} 잇는 선분 AB가 xy평면과 만나는 점의 좌표가 (p, q, 0)일 때, p + q의 값은?', p[0] + p[1],
          [a[0] + b[0] + a[1] + b[1], p[0] - p[1], p[0] + p[1] + 1, -(p[0] + p[1])],
          'z좌표가 $m, ${jira(numText(-n))} xy평면은 선분 AB를 $m : ${jro('$n')} 내분해요. 그 점은 ${jgo(p3(p))} p + q = ${jyo(numText(p[0] + p[1]))}');
    case 3:
      final a = _rand3(r, 5), b = _rand3(r, 5);
      final s2 = (a[0] - b[0]) * (a[0] - b[0]) + (a[1] - b[1]) * (a[1] - b[1]);
      if (s2 == 0) return _t4Deep(r, i + 6);
      return gLen(r, '두 점 A${p3(a)}, B${p3(b)}에 대하여 선분 AB의 xy평면 위로의 정사영의 길이는?', s2, [_n3(_sub(a, b)), s2 + 1, (a[2] - b[2]) * (a[2] - b[2]), s2 + 4],
          '두 점의 정사영 A′${p3([a[0], a[1], 0])}, B′${jyo(p3([b[0], b[1], 0]))} 길이는 √{$s2} = ${jyo(rad(s2))}',
          figure: axesFig({'A': a, 'B': b}), solution: axesFig({'A': a, 'B': b}, foot: true, caption: 'xy평면에 내린 수선'));
    case 4:
      final a = _rand3(r, 6), d = [2 * sgnRnd(r, 1, 3), 2 * sgnRnd(r, 1, 3), 2 * sgnRnd(r, 1, 3)];
      final b = [a[0] + d[0], a[1] + d[1], a[2] + d[2]];
      final m = [a[0] + d[0] ~/ 2, a[1] + d[1] ~/ 2, a[2] + d[2] ~/ 2];
      return gLen(r, '두 점 A${p3(a)}, B${p3(b)}에 대하여 선분 AB의 중점을 M이라 할 때, 원점 O와 점 M 사이의 거리는?', _n3(m), [_n3(a), _n3(b), _n3(m) + 1, _n3(d)],
          'M${jira(p3(m))} OM = √{${m[0] * m[0]} + ${m[1] * m[1]} + ${m[2] * m[2]}} = ${jyo(rad(_n3(m)))}');
    default:
      final (x, y, s, d) = pick(r, kQuads);
      final a3 = rnd(r, 1, s - 1 < 1 ? 1 : s - 1);
      if (a3 >= s) return _t4Deep(r, i + 6);
      final b3 = s - a3;
      final a = [rnd(r, -3, 3), rnd(r, -3, 3), a3];
      final b = [a[0] + x * (r.nextBool() ? 1 : -1), a[1] + y * (r.nextBool() ? 1 : -1), b3];
      final direct = isqrt(x * x + y * y + (a3 - b3) * (a3 - b3));
      return gInt(r, '두 점 A${p3(a)}, B${jwa(p3(b))} xy평면 위의 점 P에 대하여 AP + PB의 최솟값은?', d, [?direct, d + 1, x + y + s, d - 1],
          'B를 xy평면에 대하여 대칭이동한 B′${jro(p3([b[0], b[1], -b3]))} 잡으면 PB = PB′라 AP + PB ≥ AB′ = √{${x * x} + ${y * y} + ${s * s}} = ${jyo('$d')}',
          figure: axesFig({'A': a, 'B': b}), solution: axesFig({'A': a, 'B': b, 'P': [a[0] + (b[0] - a[0]) * a3 ~/ s, a[1] + (b[1] - a[1]) * a3 ~/ s, 0]}, caption: '대칭점을 잡아 일직선으로'));
  }
}

final ElemTree _h3Space4 = manuscriptTree(
  id: '고3-공간-04',
  title: '공간좌표',
  codes: _codesCoord,
  summary: '세 좌표축이 서로 수직인 공간에서 점은 (x, y, z)로 나타내요. 두 점 사이의 거리는 √{(x₂ − x₁)² + (y₂ − y₁)² + (z₂ − z₁)²}, '
      '내분점과 무게중심은 각 좌표마다 평면에서와 같은 식으로 구해요. 좌표평면에 대한 대칭은 그 평면에 없는 좌표의 부호만 바꿔요.',
  stages: [
    stage('고3-공간-04', 'check', _check, '개념 이해', 25, 'H3-SP-04-K', _t4Check),
    stage('고3-공간-04', 'compute', _c, '거리 · 내분점 · 무게중심 · 축까지 거리 · 대칭점', 45, 'H3-SP-04-C', _t4Calc),
    stage('고3-공간-04', 'compute2', _c, '같은 거리 · 직각 조건 · 좌표평면과 만나는 점 · 최솟값', 60, 'H3-SP-04-D', _t4Deep),
  ],
);

// ───────────────────────── 5. 구의 방정식 ─────────────────────────

const List<GeoFact> _t5Facts = [
  ('중심이 (a, b, c)이고 반지름의 길이가 r인 구의 방정식은 (x − a)² + (y − b)² + (z − c)² = r²이다.', true, '구 위의 점과 중심 사이의 거리가 r이라는 식을 제곱한 것이에요.'),
  ('방정식 x² + y² + z² + Ax + By + Cz + D = 0은 항상 구를 나타낸다.', false, '완전제곱식으로 바꾼 뒤 우변이 양수일 때만 구예요. 0이면 한 점, 음수면 아무 점도 없어요.'),
  ('구 x² + y² + z² = r²(r > 0)과 xy평면이 만나서 생기는 도형은 원이다.', true, 'z = 0을 넣으면 x² + y² = r²이라 xy평면 위의 원이에요.'),
  ('구의 중심과 평면 사이의 거리 d가 반지름의 길이 r보다 작으면, 구와 평면이 만나서 생기는 원의 반지름의 길이는 √{r² − d²}이다.', true, '중심에서 평면에 내린 수선의 발이 단면 원의 중심이고, 피타고라스 정리로 √{r² − d²}예요.'),
  ('중심이 (a, b, c)인 구가 xy평면에 접하면 반지름의 길이는 |c|이다.', true, '중심과 xy평면 사이의 거리가 |c|예요.'),
  ('중심이 (a, b, c)인 구가 x축에 접하면 반지름의 길이는 |c|이다.', false, '중심과 x축 사이의 거리는 √{b² + c²}예요.'),
  ('두 점 A, B를 지름의 양 끝으로 하는 구의 중심은 선분 AB의 중점이다.', true, '지름의 중점이 중심이에요.'),
  ('구 (x − 1)² + (y + 2)² + z² = 9의 중심의 좌표는 (1, 2, 0)이다.', false, '(y + 2)²은 (y − (−2))²이라 중심은 (1, −2, 0)이에요.'),
  ('구 x² + y² + z² + Ax + By + Cz + D = 0의 반지름의 길이의 제곱은 {A² + B² + C²/4} − D이다.', true, '완전제곱식으로 바꾸면 (x + {A/2})² + (y + {B/2})² + (z + {C/2})² = {A² + B² + C²/4} − D예요.'),
  ('구 x² + y² + z² = 4와 평면 z = 3은 만난다.', false, '중심과 평면 사이의 거리 3이 반지름 2보다 커서 만나지 않아요.'),
  ('세 좌표평면에 모두 접하는 구의 중심은 세 좌표의 절댓값이 모두 같다.', true, '세 좌표평면까지의 거리 |a|, |b|, |c|가 모두 반지름과 같아요.'),
  ('중심이 (1, 2, 3)이고 원점을 지나는 구의 반지름의 길이는 14이다.', false, '반지름은 √{1 + 4 + 9} = √{14}예요. 14는 반지름의 제곱이에요.'),
  ('구 위의 모든 점은 구의 중심으로부터 같은 거리에 있다.', true, '그 거리가 반지름이에요.'),
];

/// 중심 c, 반지름² r2 → 일반형 계수 (−2a, −2b, −2c, |c|² − r2).
(int, int, int, int) _gen(V3 c, int r2) => (-2 * c[0], -2 * c[1], -2 * c[2], _n3(c) - r2);

ElemProblem _t5Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t5Facts);
    case 1:
      final c = _rand3(r, 5);
      final r2 = rnd(r, 1, 30);
      final (a, b, cc, d) = _gen(c, r2);
      final ans = p3(c);
      return gPick(r, '구 ${sphGenT(a, b, cc, d)}의 중심의 좌표는?', ans,
          [p3([-c[0], -c[1], -c[2]]), p3([2 * c[0], 2 * c[1], 2 * c[2]]), p3([-2 * c[0], -2 * c[1], -2 * c[2]]), p3([c[0], -c[1], c[2]]), p3([-c[0], c[1], -c[2]])]..shuffle(r),
          '완전제곱식으로 바꾸면 ${jira(sphT(c, r2))} 중심은 ${jyo(ans)}');
    case 2:
      final c = _rand3(r, 5);
      final rr = rnd(r, 2, 7);
      final ok = r.nextBool();
      final shown = ok ? rr : rr * rr;
      return gOx('구 ${sphT(c, rr * rr)}의 반지름의 길이는 $shown이다.', ok, '우변이 반지름의 제곱이라 반지름은 √{${rr * rr}} = ${jyo('$rr')}');
    default:
      final c = _rand3(r, 4);
      final (x, y, z, d) = pick(r, kQuads);
      final ok = r.nextBool();
      final p = [c[0] + x, c[1] - y, c[2] + z];
      final r2 = ok ? d * d : d * d + pick<int>(r, const [1, 2, -1]);
      return gOx('점 ${jeun(p3(p))} 구 ${sphT(c, r2)} 위의 점이다.', ok,
          '중심 ${jwa(p3(c))} 점 사이의 거리의 제곱은 ${x * x} + ${y * y} + ${z * z} = ${jyo('${d * d}')} 우변 ${jwa('$r2')} ${ok ? '같아서 구 위의 점이에요.' : '달라서 구 위의 점이 아니에요.'}');
  }
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final c = _rand3(r, 5);
      final r2 = rnd(r, 2, 40);
      final (a, b, cc, d) = _gen(c, r2);
      return gLen(r, '구 ${sphGenT(a, b, cc, d)}의 반지름의 길이는?', r2, [_n3(c), r2 + _n3(c), (d).abs(), r2 + 1],
          '${jro(sphT(c, r2))} 바꾸면 반지름은 √{$r2} = ${jyo(rad(r2))}');
    case 1:
      final c = _rand3(r, 6);
      final r2 = rnd(r, 1, 30);
      final (a, b, cc, d) = _gen(c, r2);
      final s = c[0] + c[1] + c[2];
      return gInt(r, '구 ${sphGenT(a, b, cc, d)}의 중심의 좌표가 (p, q, r)일 때, p + q + r의 값은?', s, [-s, 2 * s, -2 * s, s + 1],
          'x, y, z의 계수의 반에 부호를 바꾸면 중심이 ${jira(p3(c))} p + q + r = ${jyo(numText(s))}');
    case 2:
      final a = [rnd(r, -4, 4), rnd(r, -4, 4), rnd(r, -4, 4)];
      final dd = [2 * rnd(r, -3, 3), 2 * rnd(r, -3, 3), 2 * sgnRnd(r, 1, 3)];
      final b = [a[0] + dd[0], a[1] + dd[1], a[2] + dd[2]];
      final r2 = _n3(dd) ~/ 4;
      return gLen(r, '두 점 A${p3(a)}, B${jeul(p3(b))} 지름의 양 끝으로 하는 구의 반지름의 길이는?', r2, [_n3(dd), _n3(dd) ~/ 2, r2 + 1, r2 * 2],
          '중심은 AB의 중점 ${jgo(p3([a[0] + dd[0] ~/ 2, a[1] + dd[1] ~/ 2, a[2] + dd[2] ~/ 2]))} 반지름은 {AB/2} = {√{${_n3(dd)}}/2} = ${jyo(rad(r2))}');
    case 3:
      final c = _rand3(r, 6);
      final d = c[0] * c[0] + c[1] * c[1];
      return gInt(r, '중심이 ${jgo(p3(c))} xy평면에 접하는 구의 방정식을 x² + y² + z² + Ax + By + Cz + D = 0으로 나타낼 때, D의 값은?', d,
          [_n3(c), d + c[2] * c[2] * 2, c[2] * c[2], d - 1],
          'xy평면에 접하니 반지름은 |${numText(c[2])}| = ${jyo('${c[2].abs()}')} D = (중심 좌표의 제곱의 합) − (반지름)² = ${_n3(c)} − ${c[2] * c[2]} = ${jyo('$d')}');
    case 4:
      while (true) {
        final c = _rand3(r, 4);
        final rr = rnd(r, 3, 7), k = c[2] + sgnRnd(r, 1, rr - 1);
        final s = rr * rr - (k - c[2]) * (k - c[2]);
        return gInt(r, '구 ${jwa(sphT(c, rr * rr))} 평면 z = ${jga(numText(k))} 만나서 생기는 원의 넓이가 aπ일 때, a의 값은?', s,
            [rr * rr, rr * rr - k * k, s + 1, (rr - (k - c[2]).abs()) * (rr - (k - c[2]).abs())],
            '중심과 평면 z = ${numText(k)} 사이의 거리는 ${jyo('${(k - c[2]).abs()}')} 단면 원의 반지름의 제곱은 ${rr * rr} − ${(k - c[2]) * (k - c[2])} = ${jira('$s')} a = ${jyo('$s')}');
      }
    default:
      final (x, y, z, d) = pick(r, kQuads);
      final c = [x * (r.nextBool() ? 1 : -1), y * (r.nextBool() ? 1 : -1), z * (r.nextBool() ? 1 : -1)];
      return gInt(r, '중심이 ${jgo(p3(c))} 원점을 지나는 구의 반지름의 길이는?', d, [d * d, x + y + z, d + 1, d - 1],
          '반지름은 중심과 원점 사이의 거리 √{${x * x} + ${y * y} + ${z * z}} = ${jyo('$d')}');
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      while (true) {
        final c = _rand3(r, 4);
        final rr = rnd(r, c[2].abs() + 1, 8);
        final (a, b, cc, d) = _gen(c, rr * rr);
        final s = rr * rr - c[2] * c[2];
        return gInt(r, '구 ${jwa(sphGenT(a, b, cc, d))} xy평면이 만나서 생기는 원의 넓이가 kπ일 때, k의 값은?', s, [rr * rr, rr * rr + c[2] * c[2], s - 1, c[0] * c[0] + c[1] * c[1]],
            '${jro(sphT(c, rr * rr))} 바꾸면 중심과 xy평면 사이의 거리는 ${jyo('${c[2].abs()}')} 단면 원의 반지름의 제곱은 ${rr * rr} − ${c[2] * c[2]} = ${jira('$s')} k = ${jyo('$s')}');
      }
    case 1:
      while (true) {
        final p = rnd(r, 1, 7), q = rnd(r, 1, 7), s = rnd(r, 1, 7);
        final sum = p + q + s, sq = p * p + q * q + s * s;
        if (sum * sum <= 2 * sq) continue;
        return gInt(r, '점 ${jeul(p3([p, q, s]))} 지나고 세 좌표평면에 모두 접하는 구는 두 개이다. 두 구의 반지름의 길이의 합은?', sum, [sq, sum * 2, sum - 1, p * q * s],
            '중심을 (t, t, t), 반지름을 t라 하면 ${_sq('t', p)} + ${_sq('t', q)} + ${_sq('t', s)} = t², 곧 2t² − ${2 * sum}t + $sq = 0이에요. 두 근의 합이 두 반지름의 합이라 ${jyo('$sum')}');
      }
    case 2:
      final (x, y, z, d) = pick(r, kQuads);
      final rr = rnd(r, 1, d - 1);
      final c = _rand3(r, 4);
      final p = [c[0] + x, c[1] - y, c[2] + z];
      final isMax = r.nextBool();
      final ans = isMax ? d + rr : d - rr;
      return gInt(r, '구 ${sphT(c, rr * rr)} 위의 점 Q와 점 P${p3(p)} 사이의 거리의 ${isMax ? '최댓값' : '최솟값'}은?', ans, [d, isMax ? d - rr : d + rr, ans + 1, d * d - rr * rr],
          '중심과 P 사이의 거리는 √{${x * x} + ${y * y} + ${z * z}} = ${jyo('$d')} 직선 PC 위의 두 점에서 ${isMax ? '가장 멀고' : '가장 가까워'} $d ${isMax ? '+' : '−'} $rr = ${jyo('$ans')}');
    case 3:
      final c = _rand3(r, 5);
      final rr = rnd(r, 1, 7);
      final ans = c[2] * c[2] - rr * rr;
      return gInt(r, '구 ${jga(sphT(c, rr * rr))} 평면 z = k에 접할 때, 모든 실수 k의 값의 곱은?', ans, [2 * c[2], -ans, c[2] * c[2] + rr * rr, ans + 1],
          '중심과 평면 z = k 사이의 거리 |k − ${c[2] < 0 ? '(${numText(c[2])})' : '${c[2]}'}|가 $rr이라 k = ${numText(c[2] + rr)} 또는 k = ${numText(c[2] - rr)}, 곱은 ${jyo(numText(ans))}',
          choice: true);
    case 4:
      final c = _rand3(r, 6);
      final s2 = c[1] * c[1] + c[2] * c[2];
      return gLen(r, '중심이 ${jgo(p3(c))} x축에 접하는 구의 반지름의 길이는?', s2, [c[2] * c[2], c[1] * c[1], _n3(c), s2 + 1],
          '중심에서 x축에 내린 수선의 발은 (${numText(c[0])}, 0, 0)이라 반지름은 √{${c[1] * c[1]} + ${c[2] * c[2]}} = ${jyo(rad(s2))}');
    default:
      final c = _rand3(r, 5);
      final rr = rnd(r, 1, 7);
      final (a, b, cc, d) = _gen(c, rr * rr);
      return gInt(r, '구 ${sphGenT(a, b, cc, d)} 위의 점 중 z좌표가 가장 큰 점의 z좌표는?', c[2] + rr, [c[2] - rr, rr, c[2] + rr * rr, c[2] + rr + 1],
          '${jro(sphT(c, rr * rr))} 바꾸면 중심의 z좌표가 ${numText(c[2])}, 반지름이 ${jira('$rr')} 가장 높은 점의 z좌표는 ${numText(c[2])} + $rr = ${jyo(numText(c[2] + rr))}', choice: c[2] + rr < 0);
  }
}

final ElemTree _h3Space5 = manuscriptTree(
  id: '고3-공간-05',
  title: '구의 방정식',
  codes: _codesSphere,
  summary: '중심이 (a, b, c), 반지름의 길이가 r인 구는 (x − a)² + (y − b)² + (z − c)² = r²이에요. 일반형 x² + y² + z² + Ax + By + Cz + D = 0은 완전제곱식으로 바꿔 중심과 반지름을 읽어요. '
      '좌표평면 · 좌표축에 접하면 「중심과의 거리 = 반지름」, 평면으로 자르면 단면 원의 반지름은 √{r² − d²}예요.',
  stages: [
    stage('고3-공간-05', 'check', _check, '개념 이해', 25, 'H3-SP-05-K', _t5Check),
    stage('고3-공간-05', 'compute', _c, '중심과 반지름 · 지름의 양 끝 · 접하는 구 · 단면', 45, 'H3-SP-05-C', _t5Calc),
    stage('고3-공간-05', 'compute2', _c, '단면의 넓이 · 세 좌표평면에 접하는 구 · 거리의 최대 최소 · 접평면', 60, 'H3-SP-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _h3SpaceApplied = appliedTree(
  id: '고3-공간-응용',
  title: '공간도형과 공간좌표 응용',
  codes: _codesAll,
  summary: '삼수선의 정리 · 정사영 · 공간좌표 · 구를 거꾸로 쓰거나 두 단계로 이어 써요. 입체 문제는 수선의 발을 찾아 직각삼각형으로 바꾸거나, 좌표를 놓아 거리 공식으로 풀어요.',
  remember: '삼수선의 정리: PO ⊥ α, OH ⊥ l이면 PH ⊥ l · 정사영의 길이 AB cos θ, 넓이 S cos θ · '
      '두 점 사이의 거리 √{(x₂ − x₁)² + (y₂ − y₁)² + (z₂ − z₁)²} · 구 (x − a)² + (y − b)² + (z − c)² = r² · 단면 원의 반지름 √{r² − d²}',
  core: '보이지 않는 직각을 삼수선의 정리로 찾아 평면 그림으로 옮기고, 넓이 비가 나오면 정사영의 cos θ로, 거리 조건이 나오면 좌표와 구의 방정식으로 바꿔요',
  typePrefix: 'H3-SPX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final (x, y, z, d) = pick(r, kQuads);
        final a = [rnd(r, -4, 4), rnd(r, -4, 4), rnd(r, -4, 4)];
        final b2 = a[2] + z;
        return gInt(r, '두 점 A${p3(a)}, B(${numText(a[0] + x)}, ${numText(a[1] - y)}, □) 사이의 거리가 $d이고 B의 z좌표가 A의 z좌표보다 클 때, □ 안에 알맞은 수는?', b2,
            [a[2] - z, b2 + 1, z, d],
            '$d² = $x² + $y² + (□ − ${a[2] < 0 ? '(${numText(a[2])})' : '${a[2]}'})²이라 □ − ${a[2] < 0 ? '(${numText(a[2])})' : '${a[2]}'} = ${jyo('$z')} □ = ${jyo(numText(b2))}');
      case 1:
        final c = _rand3(r, 4);
        final (x, y, z, d) = pick(r, kQuads);
        final p = [c[0] + x, c[1] + y, c[2] - z];
        return gInt(r, '구 ${_sq('x', c[0])} + ${_sq('y', c[1])} + ${_sq('z', c[2])} = □가 점 ${jeul(p3(p))} 지날 때, □ 안에 알맞은 수는?', d * d, [d, x + y + z, d * d + 1],
            '점을 넣으면 □ = ${x * x} + ${y * y} + ${z * z} = ${jyo('${d * d}')}');
      default:
        final a = [rnd(r, -5, 5), rnd(r, -5, 5), rnd(r, -5, 5)];
        final m = [rnd(r, -5, 5), rnd(r, -5, 5), rnd(r, -5, 5)];
        final b = [2 * m[0] - a[0], 2 * m[1] - a[1], 2 * m[2] - a[2]];
        return gInt(r, '두 점 A${p3(a)}, B(${numText(b[0])}, ${numText(b[1])}, □)에 대하여 선분 AB의 중점이 M${p3(m)}일 때, □ 안에 알맞은 수는?', b[2],
            [m[2] - a[2], 2 * m[2] + a[2], b[2] + 1, m[2]],
            '{${numText(a[2])} + □/2} = ${jira(numText(m[2]))} □ = 2 × ${m[2] < 0 ? '(${numText(m[2])})' : '${m[2]}'} − ${a[2] < 0 ? '(${numText(a[2])})' : '${a[2]}'} = ${jyo(numText(b[2]))}');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final a = pick(r, _angs);
        final l = 2 * rnd(r, 1, 9);
        final p = _scos(l, a);
        return gInt(r, '선분 AB와 평면 α가 이루는 각의 크기가 ${jgo(piT(a.$1, a.$2))}, 선분 AB의 α 위로의 정사영의 길이가 $p일 때, 선분 AB의 길이는?', l, [l ~/ 2, l * 2, l + 1],
            '$p = AB × ${jira(_cosT(a))} AB = ${jyo('$l')}', figure: projFig());
      case 1:
        final c = _rand3(r, 5);
        final rr = rnd(r, 1, 7);
        final (a, b, cc, _) = _gen(c, rr * rr);
        final d = _n3(c) - rr * rr;
        final eq = sphGenT(a, b, cc, 0).replaceFirst(' = 0', ' + k = 0');
        return gInt(r, '구 $eq의 반지름의 길이가 $rr일 때, 상수 k의 값은?', d,
            [_n3(c) + rr * rr, -d, d + 1, rr * rr],
            '${jro(sphT(c, _n3(c) - d))} 바꾸면 우변 ${_n3(c)} − k = ${jira('${rr * rr}')} k = ${jyo(numText(d))}', choice: d < 0);
      default:
        final oh = rnd(r, 1, 7), po = rnd(r, 1, 7);
        final s2 = oh * oh + po * po;
        return gInt(r, '평면 α 밖의 점 P에서 α에 내린 수선의 발을 O, α 위의 직선 l에 내린 수선의 발을 H라 하자. PH = ${rad(s2)}, OH = $oh일 때, 선분 PO의 길이는?', po,
            [oh, po + 1, s2 - oh * oh], '삼수선의 정리로 OH ⊥ l이고 각 POH가 직각이라 PO² = $s2 − ${oh * oh} = ${jira('${po * po}')} PO = ${jyo('$po')}',
            figure: perpFig(), solution: perpFig(solution: true));
    }
  },
  mix: (r, i) {
    if (i % 2 == 0) {
      final (x, y, z, d) = pick(r, kQuads);
      final c = [x * (r.nextBool() ? 1 : -1), y * (r.nextBool() ? 1 : -1), z * (r.nextBool() ? 1 : -1)];
      final k = x * x + y * y;
      return gInt(r, '중심이 ${jgo(p3(c))} 원점을 지나는 구가 xy평면과 만나서 생기는 원의 넓이가 kπ일 때, k의 값은?', k, [d * d, z * z, k + z * z, d],
          '반지름의 제곱은 중심과 원점 사이의 거리의 제곱 ${jyo('${d * d}')} 중심과 xy평면 사이의 거리가 ${jira('$z')} 단면 원의 반지름의 제곱은 ${d * d} − ${z * z} = ${jyo('$k')}');
    }
    final (w, d, bd) = pick(r, kTriples);
    final h = rnd(r, 1, 6);
    final ah = Fr(w * d, bd);
    final ans = Fr(h * h) + ah * ah;
    final g = rectP(w, d, h)..seg('B', 'D');
    final sol = rectP(w, d, h)..seg('B', 'D');
    return gFr(r, '직사각형 ABCD에서 AB = $w, AD = ${jgo('$d')} 평면 ABCD 밖의 점 P에 대하여 PA ⊥ (평면 ABCD), PA = $h이다. 점 P와 직선 BD 사이의 거리를 t라 할 때, t²의 값은?', ans,
        [Fr(h * h + w * w), Fr(h * h + d * d), Fr(h * h) + ah, ans + Fr(1)],
        'A에서 BD에 내린 수선의 발을 H라 하면 AH = {AB × AD/BD} = ${jgo(ah.text)} 삼수선의 정리로 PH ⊥ BD예요. t² = ${h * h} + (${ah.text})² = ${jyo(ans.text)}',
        figure: g.build(), solution: sol.build(caption: 'AH ⊥ BD이면 PH ⊥ BD'), positive: true);
  },
  twoStep: (r, i) {
    while (true) {
      final c = [rnd(r, -3, 3), rnd(r, -3, 3), sgnRnd(r, 1, 3)];
      final h = [sgnRnd(r, 1, 4), sgnRnd(r, 1, 4), sgnRnd(r, 1, 4)];
      final r2 = _n3(h);
      if (r2 <= c[2] * c[2]) continue;
      final a = [c[0] - h[0], c[1] - h[1], c[2] - h[2]];
      final b = [c[0] + h[0], c[1] + h[1], c[2] + h[2]];
      final k = r2 - c[2] * c[2];
      return gInt(r, '두 점 A${p3(a)}, B${jeul(p3(b))} 지름의 양 끝으로 하는 구가 xy평면과 만나서 생기는 원의 넓이가 kπ일 때, k의 값은?', k, [r2, 4 * r2 - c[2] * c[2], k + 1, r2 + c[2] * c[2]],
          '① 중심은 AB의 중점 ${jgo(p3(c))} 반지름의 제곱은 {AB²/4} = ${jyo('$r2')} ② 중심과 xy평면 사이의 거리가 ${jira('${c[2].abs()}')} 단면 원의 반지름의 제곱은 $r2 − ${c[2] * c[2]} = ${jyo('$k')}');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (x, y, z, d) = pick(r, kQuads);
        final k = rnd(r, 1, 3);
        return gInt(r, '원점과 점 ${p3([x * k, -y * k, z * k])} 사이의 거리는?', d * k, [(x + y + z) * k, d * k + 1, d], '√{${x * x * k * k} + ${y * y * k * k} + ${z * z * k * k}} = ${jyo('${d * k}')}');
      case 1:
        final p = _rand3(r, 6);
        final (name, f) = pick(r, _syms);
        final q = [p[0] * f[0], p[1] * f[1], p[2] * f[2]];
        final s = q[0] + q[1] + q[2];
        return gInt(r, '점 ${jeul(p3(p))} $name에 대하여 대칭이동한 점의 좌표를 (a, b, c)라 할 때, a + b + c의 값은?', s, [-s, p[0] + p[1] + p[2], s + 1, s - 1],
            '대칭점은 ${jira(p3(q))} 합은 ${jyo(numText(s))}', );
      default:
        final c = _rand3(r, 5);
        final rr = rnd(r, 1, 6);
        return gInt(r, '구 ${sphT(c, rr * rr)}의 반지름의 길이는?', rr, [rr * rr, rr + 1], '√{${rr * rr}} = ${jyo('$rr')}');
    }
  },
);

/// 고3 「기하」 3단원 「공간도형과 공간좌표」.
final ElemUnit unitH3Space = ElemUnit(
  id: 'h3-space',
  grade: 12,
  term: 2,
  title: '공간도형과 공간좌표',
  achievementCodes: _codesAll,
  trees: [_h3Space1, _h3Space2, _h3Space3, _h3Space4, _h3Space5],
  applied: _h3SpaceApplied,
);
