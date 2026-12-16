/// 중2 2학기 — 삼각형의 성질(이등변삼각형, 직각삼각형의 합동, 외심, 내심) (중2 과정 grade 8).
///
/// 개념 화면은 docs/elementary_concepts/m2-triangle.md 에서 읽고 연습 단계만 여기서 만든다.
/// 각은 모두 정수(도), 길이도 모두 정수(cm)로 둔다. 그림은 실제 좌표로 그려서 표시한 각 · 길이와 모양이 맞는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart' show geoUsed;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

// ───────────────────────── 좌표 계산 ─────────────────────────

typedef _Pt = (double, double);

const double _deg = pi / 180;

double _r3(double v) => (v * 1000).round() / 1000;

_Pt _add(_Pt p, _Pt q) => (p.$1 + q.$1, p.$2 + q.$2);
_Pt _mul(_Pt p, double k) => (p.$1 * k, p.$2 * k);
double _dist(_Pt p, _Pt q) => sqrt(pow(p.$1 - q.$1, 2) + pow(p.$2 - q.$2, 2));

/// 밑변 B(0, 0)–C(10, 0) 위에 ∠B = [b]°, ∠C = [c]° 인 삼각형의 꼭짓점 A (사인법칙).
_Pt _apex(num b, num c) {
  final a = 180 - b - c;
  final ab = 10 * sin(c * _deg) / sin(a * _deg);
  return (ab * cos(b * _deg), ab * sin(b * _deg));
}

/// 세 변의 길이로 만든 삼각형의 A (B 원점, C 는 (a, 0)).
_Pt _apexBySides(num a, num b, num c) {
  final x = (c * c + a * a - b * b) / (2 * a);
  return (x.toDouble(), sqrt(c * c - x * x));
}

/// 외심(세 변의 수직이등분선의 교점).
_Pt _circum(_Pt a, _Pt b, _Pt c) {
  final d = 2 * (a.$1 * (b.$2 - c.$2) + b.$1 * (c.$2 - a.$2) + c.$1 * (a.$2 - b.$2));
  double sq(_Pt p) => p.$1 * p.$1 + p.$2 * p.$2;
  final ux = (sq(a) * (b.$2 - c.$2) + sq(b) * (c.$2 - a.$2) + sq(c) * (a.$2 - b.$2)) / d;
  final uy = (sq(a) * (c.$1 - b.$1) + sq(b) * (a.$1 - c.$1) + sq(c) * (b.$1 - a.$1)) / d;
  return (ux, uy);
}

/// 내심(대변의 길이로 가중한 평균)과 내접원의 반지름.
(_Pt, double) _incircle(_Pt a, _Pt b, _Pt c) {
  final la = _dist(b, c), lb = _dist(c, a), lc = _dist(a, b), s = la + lb + lc;
  final i = ((la * a.$1 + lb * b.$1 + lc * c.$1) / s, (la * a.$2 + lb * b.$2 + lc * c.$2) / s);
  final area = ((b.$1 - a.$1) * (c.$2 - a.$2) - (c.$1 - a.$1) * (b.$2 - a.$2)).abs() / 2;
  return (i, 2 * area / s);
}

/// 점 [p] 에서 직선 [a][b] 에 내린 수선의 발.
_Pt _foot(_Pt p, _Pt a, _Pt b) {
  final dx = b.$1 - a.$1, dy = b.$2 - a.$2;
  final t = ((p.$1 - a.$1) * dx + (p.$2 - a.$2) * dy) / (dx * dx + dy * dy);
  return (a.$1 + t * dx, a.$2 + t * dy);
}

ElemGeoFigure _geo(
  Map<String, _Pt> pts, {
  String poly = '',
  List<String> seg = const [],
  List<String> dash = const [],
  List<(String, int)> tick = const [],
  List<(String, String)> side = const [],
  List<(String, String)> ang = const [],
  List<String> right = const [],
  List<(String, double)> circle = const [],
  List<String> dot = const [],
}) =>
    ElemGeoFigure(
      points: [for (final e in pts.entries) (e.key, _r3(e.value.$1), _r3(e.value.$2))],
      polygon: poly.split('').where((s) => s.isNotEmpty).toList(),
      segments: [for (final s in seg) (s[0], s[1])],
      dashed: [for (final s in dash) (s[0], s[1])],
      ticks: [for (final (s, n) in tick) (s[0], s[1], n)],
      sideLabels: [for (final (s, l) in side) (s[0], s[1], l)],
      angles: [for (final (s, l) in ang) (s[0], s[1], s[2], l)],
      rightAngles: [for (final s in right) (s[0], s[1], s[2])],
      circles: [for (final (n, rad) in circle) (n, _r3(rad))],
      dots: dot,
    );

/// AB = AC 인 이등변삼각형(밑각 [base]°).
Map<String, _Pt> _iso(num base) => {'A': (5, 5 * tan(base * _deg)), 'B': (0, 0), 'C': (10, 0)};

/// 피타고라스 세 수(직각을 낀 두 변, 빗변).
const List<(int, int, int)> _triples = [
  (3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15), (8, 15, 17), (12, 16, 20),
  (7, 24, 25), (15, 20, 25), (10, 24, 26), (20, 21, 29), (12, 9, 15), (4, 3, 5), (8, 6, 10), (12, 5, 13), (15, 8, 17), (16, 12, 20),
];

/// ∠C = 90° 인 직각삼각형 (BC = [a], CA = [b]).
Map<String, _Pt> _rightTri(int a, int b) => {'A': (0, b.toDouble()), 'B': (a.toDouble(), 0), 'C': (0, 0)};

// ───────────────────────── 01 이등변삼각형 ─────────────────────────

final ElemTree _m2Tri1 = manuscriptTree(
  id: '중2-삼각형-01',
  title: '이등변삼각형의 성질',
  codes: const ['9수03-09'],
  summary: '이등변삼각형의 두 밑각의 크기는 같고, 꼭지각의 이등분선은 밑변을 수직이등분해요. 두 내각의 크기가 같으면 이등변삼각형이에요.',
  legacy: const ['M-GEO-18', 'M-GEO-19', 'M-GEO-20', 'M-GEO-21'],
  stages: [
    stage('중2-삼각형-01', 'compute', _c, '이등변삼각형의 각', 14, 'M2-TRI-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final a = 2 * rnd(r, 10, 75);
          final b = (180 - a) ~/ 2;
          return numQ('AB = AC인 이등변삼각형 ABC에서 ∠A = $a°일 때, ∠B의 크기는?', b,
              '두 밑각의 크기가 같아요. ∠B = (180° − $a°) ÷ 2 = $b°',
              figure: _geo(_iso(b), poly: 'ABC', tick: const [('AB', 1), ('AC', 1)], ang: [('CAB', '$a°'), ('ABC', '?')]));
        case 1:
          final b = rnd(r, 20, 85);
          return numQ('AB = AC인 이등변삼각형 ABC에서 ∠B = $b°일 때, ∠A의 크기는?', 180 - 2 * b,
              '∠C = ∠B = $b°이므로 ∠A = 180° − $b° × 2 = ${180 - 2 * b}°',
              figure: _geo(_iso(b), poly: 'ABC', tick: const [('AB', 1), ('AC', 1)], ang: [('ABC', '$b°'), ('CAB', '?')]));
        case 2:
          final a = 2 * rnd(r, 10, 75);
          final b = (180 - a) ~/ 2;
          final p = _iso(b)..['D'] = (15, 0);
          return numQ('AB = AC인 이등변삼각형 ABC에서 ∠A = $a°이고, 변 BC의 연장선 위에 점 D를 잡았어요. ∠ACD의 크기는?', 180 - b,
              '∠ACB = ∠B = (180° − $a°) ÷ 2 = $b°, ∠ACD = 180° − $b° = ${180 - b}°',
              figure: _geo(p, poly: 'ABC', seg: const ['CD'], tick: const [('AB', 1), ('AC', 1)], ang: [('CAB', '$a°'), ('ACD', '?')]));
        default:
          final b = rnd(r, 25, 80);
          final p = _iso(b)..['D'] = (5, 0);
          return numQ('AB = AC인 이등변삼각형 ABC에서 ∠A의 이등분선이 변 BC와 만나는 점을 D라 할 때, ∠B = $b°이면 ∠BAD의 크기는?', 90 - b,
              '꼭지각의 이등분선은 밑변에 수직이에요. ∠ADB = 90°, ∠BAD = 90° − $b° = ${90 - b}°',
              figure: _geo(p, poly: 'ABC', dash: const ['AD'], tick: const [('AB', 1), ('AC', 1)], ang: [('ABC', '$b°'), ('BAD', '?')]));
      }
    }),
    stage('중2-삼각형-01', 'compute2', _c, '이등변삼각형의 변 · 이등변삼각형이 되는 조건', 16, 'M2-TRI-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final k = rnd(r, 3, 12), a = 2 * rnd(r, 15, 60);
          final p = _iso((180 - a) / 2)..['D'] = (5, 0);
          return numQ('AB = AC인 이등변삼각형 ABC에서 ∠A = $a°이고, ∠A의 이등분선이 변 BC와 만나는 점을 D라 해요. BC = ${2 * k} cm일 때, BD의 길이는 몇 cm일까요?', k,
              '꼭지각의 이등분선은 밑변을 수직이등분해요. BD = ${2 * k} ÷ 2 = $k (cm)',
              figure: _geo(p, poly: 'ABC', dash: const ['AD'], tick: const [('AB', 1), ('AC', 1)], ang: [('CAB', '$a°')], side: [('BC', '${2 * k} cm')]));
        case 1:
          while (true) {
            final x = rnd(r, 2, 9), a = rnd(r, 2, 5), c = rnd(r, 1, a - 1), b = rnd(r, -3, 6);
            final d = (a - c) * x + b;
            if (b == 0 || d <= 0 || a * x + b <= 0) continue;
            final len = a * x + b;
            String lin(int k, int m) => '${k == 1 ? '' : k}x ${m < 0 ? '−' : '+'} ${m.abs()}';
            final base = 35 + (x * 7 + a) % 40; // 그림 모양도 글의 수로 정한다(같은 글 → 같은 그림)
            final p = {'A': (5.0, 5 * tan(base * _deg)), 'B': (0.0, 0.0), 'C': (10.0, 0.0)};
            return numQ('∠B와 ∠C의 크기가 같은 삼각형 ABC에서 변 AB의 길이는 ${lin(a, b)}, 변 AC의 길이는 ${lin(c, d)}일 때, x의 값은?', x,
                '두 내각의 크기가 같으면 이등변삼각형이에요. AB = AC에서 ${lin(a, b)} = ${lin(c, d)}, x = $x (그때 두 변의 길이는 $len)',
                figure: _geo(p, poly: 'ABC', ang: [('ABC', '•'), ('BCA', '•')], side: [('AB', lin(a, b)), ('CA', lin(c, d))]));
          }
        case 2:
          // 같은 두 각: 0 → ∠B = ∠C, 1 → ∠A = ∠C, 2 → ∠A = ∠B
          while (true) {
            final kind = r.nextInt(3);
            late int a, b;
            switch (kind) {
              case 0:
                a = 2 * rnd(r, 10, 80);
                b = (180 - a) ~/ 2;
              case 1:
                b = 2 * rnd(r, 10, 80);
                a = (180 - b) ~/ 2;
              default:
                a = rnd(r, 20, 85);
                b = a;
            }
            final c = 180 - a - b;
            if (a == 60 && b == 60) continue;
            const names = ['AB = AC인 이등변삼각형', 'BA = BC인 이등변삼각형', 'CA = CB인 이등변삼각형'];
            final p = {'A': _apex(b, c), 'B': (0.0, 0.0), 'C': (10.0, 0.0)};
            return choiceQ(r, '∠A = $a°, ∠B = $b°인 삼각형 ABC는 어떤 삼각형일까요?', names[kind], [for (var k = 0; k < 3; k++) if (k != kind) names[k]],
                '∠C = 180° − $a° − $b° = $c°. 크기가 같은 두 각의 대변끼리 길이가 같아요.',
                figure: _geo(p, poly: 'ABC', ang: [('CAB', '$a°'), ('ABC', '$b°')]));
          }
        default:
          while (true) {
            final s = rnd(r, 4, 15), t = rnd(r, 3, 14);
            if (2 * s <= t || s == t) continue;
            final perim = 2 * s + t;
            final base = acos(t / (2 * s)) / _deg;
            return numQ('AB = AC인 이등변삼각형 ABC의 둘레의 길이가 $perim cm이고 BC = $t cm일 때, AB의 길이는 몇 cm일까요?', s,
                'AB = AC이므로 AB = ($perim − $t) ÷ 2 = $s (cm)',
                figure: _geo(_iso(base), poly: 'ABC', tick: const [('AB', 1), ('AC', 1)], side: [('BC', '$t cm')]));
          }
      }
    }),
  ],
);

// ───────────────────────── 02 직각삼각형의 합동 ─────────────────────────

/// 두 직각삼각형 ABC, DEF (∠C, ∠F 가 직각, ∠A = [a]°).
Map<String, _Pt> _twoRight(num a) {
  final h = 6.0, w = h * tan(a * _deg);
  return {
    'A': (0, h), 'B': (w, 0), 'C': (0, 0),
    'D': (w + 4, h), 'E': (2 * w + 4, 0), 'F': (w + 4, 0),
  };
}

final ElemTree _m2Tri2 = manuscriptTree(
  id: '중2-삼각형-02',
  title: '직각삼각형의 합동',
  codes: const ['9수03-09'],
  summary: '빗변의 길이와 한 예각의 크기가 같거나(RHA), 빗변의 길이와 다른 한 변의 길이가 같으면(RHS) 두 직각삼각형은 합동이에요.',
  legacy: const ['M-GEO-15', 'M-GEO-61'],
  stages: [
    stage('중2-삼각형-02', 'compute', _c, '직각삼각형의 합동 조건', 16, 'M2-TRI-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          // 0: RHA, 1: RHS, 2: SAS(직각을 낀 두 변), 3: 각만
          final kind = (i ~/ 4 + r.nextInt(4)) % 4;
          final a0 = rnd(r, 25, 65), h = rnd(r, 5, 15), l = rnd(r, 3, h - 1);
          // RHS 는 cos A = AC ÷ AB, SAS 는 tan A = BC ÷ AC 로 그림의 모양을 글의 길이에 맞춘다.
          final a = switch (kind) { 1 => acos(l / h) / _deg, 2 => atan(h / l) / _deg, _ => a0 };
          const names = ['RHA 합동', 'RHS 합동', 'SAS 합동', '합동이라고 할 수 없다'];
          const nameExtra = 'ASA 합동'; // 직각삼각형에서 각만 보고 합동이라고 하는 오답
          final p = _twoRight(a);
          late String given, why;
          late ElemGeoFigure fig;
          switch (kind) {
            case 0:
              given = 'AB = $h cm, DE = $h cm이고 ∠A = $a0°, ∠D = $a0°예요';
              why = '빗변(H)의 길이와 한 예각(A)의 크기가 같으니 RHA 합동이에요.';
              fig = _geo(p, seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], tick: const [('AB', 1), ('DE', 1)], ang: [('CAB', '$a0°'), ('FDE', '$a0°')]);
            case 1:
              given = 'AB = $h cm, DE = $h cm이고 AC = $l cm, DF = $l cm예요';
              why = '빗변(H)의 길이와 다른 한 변(S)의 길이가 같으니 RHS 합동이에요.';
              fig = _geo(p, seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], tick: const [('AB', 1), ('DE', 1), ('AC', 2), ('DF', 2)]);
            case 2:
              given = 'AC = $l cm, DF = $l cm이고 BC = $h cm, EF = $h cm예요';
              why = '직각을 낀 두 변의 길이가 같고 그 끼인각(직각)이 같으니 SAS 합동이에요.';
              fig = _geo(p, seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], tick: const [('AC', 1), ('DF', 1), ('BC', 2), ('EF', 2)]);
            default:
              given = '∠A = $a0°, ∠D = $a0°이고 ∠B = ${90 - a0}°, ∠E = ${90 - a0}°예요';
              why = '세 각의 크기만 같으면 크기가 다른 삼각형도 될 수 있어요. 길이가 같은 변이 하나도 없으니 합동이라고 할 수 없어요.';
              final q = Map.of(p)
                ..['D'] = (p['D']!.$1, 9.0)
                ..['E'] = (p['F']!.$1 + 9 * tan(a * _deg), 0);
              fig = _geo(q, seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], ang: [('CAB', '$a0°'), ('FDE', '$a0°')]);
          }
          return midChoiceQ(r, '∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 $given. 두 삼각형은 어떤 조건으로 합동일까요?', names[kind], [for (var k = 0; k < 4; k++) if (k != kind) names[k], nameExtra], why,
              figure: fig);
        case 1:
          final n = rnd(r, 3, 14), a = 25 + (n * 7) % 40, byAngle = r.nextBool(), askBc = r.nextBool();
          final cond = byAngle ? 'AB와 DE의 길이가 같고, ∠B와 ∠E의 크기가 같아요' : 'AB와 DE의 길이가 같고, AC와 DF의 길이가 같아요';
          final (from, to) = askBc ? ('BC', 'EF') : ('AC', 'DF');
          if (!byAngle) {
            // RHS 에서 AC 를 이미 같다고 했으니 BC → EF 를 묻는다.
            return numQ('∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 $cond. BC = $n cm일 때, EF의 길이는 몇 cm일까요?', n,
                'RHS 합동이므로 대응하는 변 BC와 EF의 길이가 같아요. EF = $n cm',
                figure: _geo(_twoRight(a), seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], tick: const [('AB', 1), ('DE', 1), ('AC', 2), ('DF', 2)], side: [('BC', '$n cm'), ('EF', '?')]));
          }
          return numQ('∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 $cond. $from = $n cm일 때, $to의 길이는 몇 cm일까요?', n,
              'RHA 합동이므로 대응하는 변 $from와 $to의 길이가 같아요. $to = $n cm',
              figure: _geo(_twoRight(a), seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], tick: const [('AB', 1), ('DE', 1)], ang: const [('ABC', '•'), ('DEF', '•')], side: [(from, '$n cm'), (to, '?')]));
        case 2:
          final a = rnd(r, 20, 70);
          return numQ('∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 AB와 DE의 길이가 같고, AC와 DF의 길이가 같아요. ∠A = $a°일 때, ∠E의 크기는?', 90 - a,
              'RHS 합동이므로 ∠D = ∠A = $a°, ∠E = 90° − $a° = ${90 - a}°',
              figure: _geo(_twoRight(a), seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ACB', 'DFE'], tick: const [('AB', 1), ('DE', 1), ('AC', 2), ('DF', 2)], ang: [('CAB', '$a°'), ('DEF', '?')]));
        default:
          // 직각인 꼭짓점도 바꿔 가며 묻는다(R: 직각, 나머지 두 점 P · Q).
          final (a, b, c) = _pick(r, _triples);
          final k = rnd(r, 1, 3);
          final rv = _pick(r, const ['A', 'B', 'C']);
          final others = [for (final v in const ['A', 'B', 'C']) if (v != rv) v];
          final (pv, qv) = (others[0], others[1]);
          final len = {'$rv$pv': a * k, '$rv$qv': b * k, '$pv$qv': c * k};
          String nm(String x) => const ['AB', 'BC', 'CA'].firstWhere((e) => e.split('').toSet().containsAll(x.split('')));
          final shown = [for (final e in const ['AB', 'BC', 'CA']) '$e = ${len.entries.firstWhere((x) => nm(x.key) == e).value} cm'].join(', ');
          return numQ('∠$rv = 90°인 직각삼각형 ABC에서 $shown일 때, 빗변의 길이는 몇 cm일까요?', c * k,
              '빗변은 직각의 대변이에요. ∠$rv의 대변 ${nm('$pv$qv')} = ${c * k} cm',
              figure: _geo({rv: (0, 0), pv: ((a * k).toDouble(), 0), qv: (0, (b * k).toDouble())}, poly: 'ABC', right: ['$pv$rv$qv']));
      }
    }),
    stage('중2-삼각형-02', 'compute2', _c, '각의 이등분선의 성질', 14, 'M2-TRI-02-C2', (r, i) {
      Map<String, _Pt> bis(num half, double d) {
        final pp = (d * cos(half * _deg), d * sin(half * _deg));
        final dir = (cos(2 * half * _deg), sin(2 * half * _deg));
        final len = d * 1.5;
        return {
          'O': (0, 0), 'X': (len, 0), 'Y': _mul(dir, len), 'P': pp,
          'A': (pp.$1, 0), 'B': _mul(dir, pp.$1 * dir.$1 + pp.$2 * dir.$2),
        };
      }

      const segs = ['OX', 'OY', 'PA', 'PB'];
      switch (i % 4) {
        case 0:
          final n = rnd(r, 2, 12), a = rnd(r, 15, 40);
          return numQ('크기가 ${2 * a}°인 ∠XOY의 이등분선 위의 점 P에서 두 변 OX, OY에 내린 수선의 발을 각각 A, B라 할 때, PA = $n cm이면 PB의 길이는 몇 cm일까요?', n,
              '△POA와 △POB는 빗변 OP가 같고 ∠POA = ∠POB이므로 RHA 합동이에요. PB = PA = $n cm',
              figure: _geo(bis(a, 8), seg: segs, dash: const ['OP'], right: const ['OAP', 'OBP'], ang: [('XOY', '${2 * a}°')], side: [('PA', '$n cm'), ('PB', '?')]));
        case 1:
          final a = rnd(r, 12, 42);
          return numQ('크기가 ${2 * a}°인 ∠XOY의 이등분선 위의 점 P에서 변 OX에 내린 수선의 발을 A라 할 때, ∠OPA의 크기는?', 90 - a,
              '∠POA = ${2 * a}° ÷ 2 = $a°, ∠OAP = 90°이므로 ∠OPA = 90° − $a° = ${90 - a}°',
              figure: _geo(bis(a, 8), seg: const ['OX', 'OY', 'PA'], dash: const ['OP'], right: const ['OAP'], ang: [('XOY', '${2 * a}°'), ('OPA', '?')]));
        case 2:
          final a = rnd(r, 12, 42);
          return numQ('∠XOY의 내부의 점 P에서 두 변 OX, OY에 내린 수선의 발을 각각 A, B라 하면 PA와 PB의 길이가 같아요. ∠AOP = $a°일 때, ∠XOY의 크기는?', 2 * a,
              '△POA와 △POB는 RHS 합동이라 OP는 ∠XOY의 이등분선이에요. ∠XOY = $a° × 2 = ${2 * a}°',
              figure: _geo(bis(a, 8), seg: segs, dash: const ['OP'], right: const ['OAP', 'OBP'], tick: const [('PA', 1), ('PB', 1)], ang: [('AOP', '$a°')]));
        default:
          while (true) {
            final n = rnd(r, 2, 9), m = rnd(r, 3, 12);
            if (n >= m) continue;
            final half = atan(n / m) / _deg;
            return numQ('∠XOY의 이등분선 위의 점 P에서 두 변 OX, OY에 내린 수선의 발을 각각 A, B라 할 때, PA = $n cm, OA = $m cm이면 사각형 OAPB의 넓이는 몇 cm²일까요?', m * n,
                '△POA ≡ △POB (RHA)이므로 넓이는 △POA의 2배예요. $m × $n ÷ 2 × 2 = ${m * n} (cm²)',
                figure: _geo(bis(half, sqrt(m * m + n * n).toDouble()), seg: segs, dash: const ['OP'], right: const ['OAP', 'OBP'], side: [('PA', '$n cm'), ('OA', '$m cm')]));
          }
      }
    }),
  ],
);

// ───────────────────────── 03 외심 ─────────────────────────

/// 예각삼각형(∠B = [b]°, ∠C = [c]°)과 외심 O.
Map<String, _Pt> _withCircum(num b, num c) {
  final p = <String, _Pt>{'A': _apex(b, c), 'B': (0, 0), 'C': (10, 0)};
  p['O'] = _circum(p['A']!, p['B']!, p['C']!);
  return p;
}

double _rad(Map<String, _Pt> p, String center, String on) => _dist(p[center]!, p[on]!);

/// 글에 나오지 않는 그림 모양 값([lo]~[hi])을 글의 수 [seed] 로 정한다. 같은 글이면 같은 그림이라 중복 판정이 글 기준이 된다.
int _shape(int seed, int lo, int hi) => lo + (seed * 7) % (hi - lo + 1);

final ElemTree _m2Tri3 = manuscriptTree(
  id: '중2-삼각형-03',
  title: '삼각형의 외심',
  codes: const ['9수03-10'],
  summary: '세 변의 수직이등분선은 한 점(외심)에서 만나고, 외심에서 세 꼭짓점까지의 거리는 같아요.',
  legacy: const ['M-GEO-22', 'M-GEO-23', 'M-GEO-24', 'M-GEO-25'],
  stages: [
    stage('중2-삼각형-03', 'compute', _c, '외심의 성질과 위치', 14, 'M2-TRI-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final n = rnd(r, 3, 15), b = 45 + (n * 7) % 30, c = 45 + (n * 11) % 30;
          final p = _withCircum(b, c);
          return numQ('점 O가 △ABC의 외심이고 OA = $n cm일 때, 두 선분 OB와 OC의 길이의 합은 몇 cm일까요?', 2 * n,
              '외심에서 세 꼭짓점까지의 거리는 같아요. OB = OC = $n cm, 합은 ${2 * n} cm',
              figure: _geo(p, poly: 'ABC', dash: const ['OA', 'OB', 'OC'], dot: const ['O'], side: [('OA', '$n cm'), ('OB', '?'), ('OC', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OA', 'OB', 'OC'], circle: [('O', _rad(p, 'O', 'A'))], tick: const [('OA', 1), ('OB', 1), ('OC', 1)], dot: const ['O'], side: [('OA', '$n cm')]));
        case 1:
          final k = rnd(r, 3, 13), b = 25 + (k * 7) % 40;
          final p = <String, _Pt>{'A': (0, 10 * tan(b * _deg)), 'B': (10, 0), 'C': (0, 0)};
          p['O'] = _mul(_add(p['A']!, p['B']!), 0.5);
          return numQ('∠C = 90°인 직각삼각형 ABC에서 AB = ${2 * k} cm일 때, △ABC의 외접원의 반지름의 길이는 몇 cm일까요?', k,
              '직각삼각형의 외심은 빗변의 중점이에요. 반지름 = ${2 * k} ÷ 2 = $k (cm)',
              figure: geoUsed(_geo(p, poly: 'ABC', right: const ['ACB'], side: [('AB', '${2 * k} cm')])))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OC'], right: const ['ACB'], circle: [('O', _rad(p, 'O', 'A'))], tick: const [('OA', 1), ('OB', 1), ('OC', 1)], dot: const ['O'], side: [('AB', '${2 * k} cm')]));
        case 2:
          final c = rnd(r, 35, 80), b = _shape(c, max(15, 91 - c), 80);
          final al = 90 - c;
          final p = _withCircum(b, c);
          return numQ('점 O가 △ABC의 외심이고 ∠OAB = $al°일 때, ∠AOB의 크기는?', 180 - 2 * al,
              'OA = OB이므로 △OAB는 이등변삼각형이에요. ∠OBA = $al°, ∠AOB = 180° − $al° × 2 = ${180 - 2 * al}°',
              figure: _geo(p, poly: 'ABC', dash: const ['OA', 'OB'], dot: const ['O'], ang: [('OAB', '$al°'), ('AOB', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OA', 'OB'], circle: [('O', _rad(p, 'O', 'A'))], tick: const [('OA', 1), ('OB', 1)], dot: const ['O'], ang: [('OAB', '$al°'), ('OBA', '$al°')]));
        default:
          while (true) {
            final kind = r.nextInt(3);
            final a = rnd(r, 20, 70);
            final b = switch (kind) { 0 => rnd(r, max(20, 91 - a), min(85, 179 - a - 20)), 1 => 90 - a, _ => rnd(r, 10, 89 - a) };
            final c = 180 - a - b;
            if (kind == 0 && (b >= 90 || c >= 90 || b <= 0 || c <= 0)) continue;
            if (kind == 2 && c <= 90) continue;
            final angs = [a, b, c]..sort();
            const ans = ['삼각형의 내부', '빗변의 중점', '삼각형의 외부'];
            return choiceQ(r, '세 내각의 크기가 각각 ${angs[0]}°, ${angs[1]}°, ${angs[2]}°인 삼각형의 외심은 어디에 있을까요?', ans[kind], [for (var k = 0; k < 3; k++) if (k != kind) ans[k]],
                switch (kind) {
                  0 => '세 각이 모두 예각인 예각삼각형이라 외심은 삼각형의 내부에 있어요.',
                  1 => '한 각이 90°인 직각삼각형이라 외심은 빗변의 중점이에요.',
                  _ => '한 각이 둔각(${angs[2]}°)인 둔각삼각형이라 외심은 삼각형의 외부에 있어요.',
                });
          }
      }
    }),
    stage('중2-삼각형-03', 'compute2', _c, '외심과 각의 크기', 16, 'M2-TRI-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final al = rnd(r, 10, 60), be = rnd(r, 10, 80 - al);
          final ga = 90 - al - be;
          final p = _withCircum(al + be, be + ga);
          return numQ('점 O가 △ABC의 외심이고 ∠OAB = $al°, ∠OBC = $be°일 때, ∠OCA의 크기는?', ga,
              '∠OAB + ∠OBC + ∠OCA = 90°이므로 ∠OCA = 90° − $al° − $be° = $ga°',
              figure: _geo(p, poly: 'ABC', dash: const ['OA', 'OB', 'OC'], dot: const ['O'], ang: [('OAB', '$al°'), ('OBC', '$be°'), ('OCA', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OA', 'OB', 'OC'], circle: [('O', _rad(p, 'O', 'A'))], tick: const [('OA', 1), ('OB', 1), ('OC', 1)], dot: const ['O'], ang: [('OAB', '$al°'), ('OBA', '$al°'), ('OBC', '$be°'), ('OCB', '$be°')]));
        case 1:
          final a = rnd(r, 30, 85), b = _shape(a, max(10, 91 - a), 85);
          final p = _withCircum(b, 180 - a - b);
          return numQ('점 O가 △ABC의 외심이고 ∠A = $a°일 때, ∠BOC의 크기는?', 2 * a,
              '∠BOC = 2∠A = $a° × 2 = ${2 * a}°',
              figure: _geo(p, poly: 'ABC', dash: const ['OB', 'OC'], dot: const ['O'], ang: [('CAB', '$a°'), ('BOC', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OB', 'OC'], circle: [('O', _rad(p, 'O', 'A'))], dot: const ['O'], ang: [('CAB', '$a°'), ('BOC', '${2 * a}°')]));
        case 2:
          final a = rnd(r, 30, 85), b = _shape(a, max(10, 91 - a), 85);
          final p = _withCircum(b, 180 - a - b);
          return numQ('점 O가 △ABC의 외심이고 ∠BOC = ${2 * a}°일 때, ∠A의 크기는?', a,
              '∠BOC = 2∠A이므로 ∠A = ${2 * a}° ÷ 2 = $a°',
              figure: _geo(p, poly: 'ABC', dash: const ['OB', 'OC'], dot: const ['O'], ang: [('BOC', '${2 * a}°'), ('CAB', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OB', 'OC'], circle: [('O', _rad(p, 'O', 'A'))], dot: const ['O'], ang: [('BOC', '${2 * a}°'), ('CAB', '$a°')]));
        default:
          final al = rnd(r, 10, 60), ga = rnd(r, 10, 80 - al);
          final be = 90 - al - ga;
          final p = _withCircum(al + be, be + ga);
          return numQ('점 O가 △ABC의 외심이고 ∠OBA = $al°, ∠OCA = $ga°일 때, ∠A의 크기는?', al + ga,
              'OA = OB = OC이므로 ∠OAB = ∠OBA = $al°, ∠OAC = ∠OCA = $ga°. ∠A = $al° + $ga° = ${al + ga}°',
              figure: _geo(p, poly: 'ABC', dash: const ['OB', 'OC'], dot: const ['O'], ang: [('OBA', '$al°'), ('OCA', '$ga°'), ('CAB', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['OA', 'OB', 'OC'], circle: [('O', _rad(p, 'O', 'A'))], tick: const [('OA', 1), ('OB', 1), ('OC', 1)], dot: const ['O'], ang: [('OBA', '$al°'), ('OAB', '$al°'), ('OCA', '$ga°'), ('OAC', '$ga°')]));
      }
    }),
  ],
);

// ───────────────────────── 04 내심 ─────────────────────────

/// 삼각형(∠B = [b]°, ∠C = [c]°)과 내심 I, 내접원의 반지름.
(Map<String, _Pt>, double) _withIn(num b, num c) {
  final p = <String, _Pt>{'A': _apex(b, c), 'B': (0, 0), 'C': (10, 0)};
  final (i, rad) = _incircle(p['A']!, p['B']!, p['C']!);
  p['I'] = i;
  return (p, rad);
}

final ElemTree _m2Tri4 = manuscriptTree(
  id: '중2-삼각형-04',
  title: '삼각형의 내심',
  codes: const ['9수03-10'],
  summary: '세 내각의 이등분선은 한 점(내심)에서 만나고, 내심에서 세 변까지의 거리는 같아요.',
  legacy: const ['M-GEO-27', 'M-GEO-28', 'M-GEO-29'],
  stages: [
    stage('중2-삼각형-04', 'compute', _c, '내심과 각의 크기', 16, 'M2-TRI-04-C', (r, i) {
      switch (i % 4) {
        case 0:
          final al = rnd(r, 10, 60), be = rnd(r, 10, 80 - al);
          final ga = 90 - al - be;
          final (p, rad) = _withIn(2 * be, 2 * ga);
          return numQ('점 I가 △ABC의 내심이고 ∠IAB = $al°, ∠IBC = $be°일 때, ∠ICA의 크기는?', ga,
              '∠A + ∠B + ∠C = 180°의 절반: ∠IAB + ∠IBC + ∠ICA = 90°, ∠ICA = 90° − $al° − $be° = $ga°',
              figure: _geo(p, poly: 'ABC', dash: const ['IA', 'IB', 'IC'], dot: const ['I'], ang: [('IAB', '$al°'), ('IBC', '$be°'), ('ICA', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['IA', 'IB', 'IC'], circle: [('I', rad)], dot: const ['I'], ang: [('IAB', '$al°'), ('CAI', '$al°'), ('IBC', '$be°'), ('ABI', '$be°'), ('ICA', '$ga°'), ('BCI', '$ga°')]));
        case 1:
          final a = 2 * rnd(r, 15, 60), b = _shape(a, 20, 160 - a);
          final (p, rad) = _withIn(b, 180 - a - b);
          return numQ('점 I가 △ABC의 내심이고 ∠A = $a°일 때, ∠BIC의 크기는?', 90 + a ~/ 2,
              '∠BIC = 90° + ∠A ÷ 2 = 90° + ${a ~/ 2}° = ${90 + a ~/ 2}°',
              figure: _geo(p, poly: 'ABC', seg: const ['IB', 'IC'], dot: const ['I'], ang: [('CAB', '$a°'), ('BIC', '?')]))
              .withSolution(_geo(p, poly: 'ABC', seg: const ['IB', 'IC'], circle: [('I', rad)], dot: const ['I'], ang: [('CAB', '$a°'), ('ABI', '•'), ('IBC', '•'), ('BCI', '∘'), ('ICA', '∘')]));
        case 2:
          final a = 2 * rnd(r, 15, 60), b = _shape(a, 20, 160 - a);
          final (p, rad) = _withIn(b, 180 - a - b);
          return numQ('점 I가 △ABC의 내심이고 ∠BIC = ${90 + a ~/ 2}°일 때, ∠A의 크기는?', a,
              '∠BIC = 90° + ∠A ÷ 2이므로 ∠A = (${90 + a ~/ 2}° − 90°) × 2 = $a°',
              figure: _geo(p, poly: 'ABC', seg: const ['IB', 'IC'], dot: const ['I'], ang: [('BIC', '${90 + a ~/ 2}°'), ('CAB', '?')]))
              .withSolution(_geo(p, poly: 'ABC', seg: const ['IB', 'IC'], circle: [('I', rad)], dot: const ['I'], ang: [('BIC', '${90 + a ~/ 2}°'), ('ABI', '•'), ('IBC', '•'), ('BCI', '∘'), ('ICA', '∘')]));
        default:
          final be = rnd(r, 10, 60), ga = rnd(r, 10, 80 - be);
          final (p, rad) = _withIn(2 * be, 2 * ga);
          return numQ('점 I가 △ABC의 내심이고 ∠IBA = $be°, ∠ICA = $ga°일 때, ∠A의 크기는?', 180 - 2 * be - 2 * ga,
              '∠B = $be° × 2 = ${2 * be}°, ∠C = $ga° × 2 = ${2 * ga}°이므로 ∠A = 180° − ${2 * be}° − ${2 * ga}° = ${180 - 2 * be - 2 * ga}°',
              figure: _geo(p, poly: 'ABC', dash: const ['IB', 'IC'], dot: const ['I'], ang: [('IBA', '$be°'), ('ICA', '$ga°'), ('CAB', '?')]))
              .withSolution(_geo(p, poly: 'ABC', dash: const ['IB', 'IC'], circle: [('I', rad)], dot: const ['I'], ang: [('IBA', '$be°'), ('CBI', '$be°'), ('ICA', '$ga°'), ('BCI', '$ga°')]));
      }
    }),
    stage('중2-삼각형-04', 'compute2', _c, '내접원과 길이 · 넓이', 16, 'M2-TRI-04-C2', (r, i) {
      Map<String, _Pt> rightIn(int a, int b) {
        final p = _rightTri(a, b);
        p['I'] = _incircle(p['A']!, p['B']!, p['C']!).$1;
        return p;
      }

      switch (i % 4) {
        case 0:
          final (a, b, c) = _pick(r, _triples);
          final rr = (a + b - c) ~/ 2;
          return numQ('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, CA = $b cm, AB = $c cm일 때, 내접원의 반지름의 길이는 몇 cm일까요?', rr,
              '넓이로 식을 세워요. $a × $b ÷ 2 = r × ($a + $b + $c) ÷ 2에서 ${a * b ~/ 2} = ${(a + b + c) ~/ 2}r, r = $rr (cm)',
              figure: _geo(rightIn(a, b), poly: 'ABC', right: const ['ACB'], circle: [('I', rr.toDouble())], dot: const ['I'], side: [('BC', '$a cm'), ('CA', '$b cm'), ('AB', '$c cm')]));
        case 1:
          final (a, b, c) = _pick(r, _triples);
          final rr = (a + b - c) ~/ 2, perim = a + b + c;
          final (lo, hi) = (min(a, b), max(a, b));
          return numQ('점 I가 △ABC의 내심이고 내접원의 반지름의 길이가 $rr cm, △ABC의 둘레의 길이가 $perim cm일 때, △ABC의 넓이는 몇 cm²일까요?', rr * perim ~/ 2,
              '△ABC = △IAB + △IBC + △ICA = $rr × $perim ÷ 2 = ${rr * perim ~/ 2} (cm²)',
              figure: _geo(rightIn(lo, hi), poly: 'ABC', circle: [('I', rr.toDouble())], dot: const ['I']))
              .withSolution(_geo(rightIn(lo, hi), poly: 'ABC', dash: const ['IA', 'IB', 'IC'], circle: [('I', rr.toDouble())], dot: const ['I']));
        case 2:
          while (true) {
            final x = rnd(r, 2, 9), y = rnd(r, 2, 9), z = rnd(r, 2, 9);
            final c = x + y, a = y + z, b = z + x;
            if (x == y && y == z) continue;
            final ask = r.nextInt(3);
            final p = <String, _Pt>{'A': _apexBySides(a, b, c), 'B': (0, 0), 'C': (a.toDouble(), 0)};
            final (inc, rad) = _incircle(p['A']!, p['B']!, p['C']!);
            p['I'] = inc;
            p['D'] = _foot(inc, p['A']!, p['B']!);
            p['E'] = _foot(inc, p['B']!, p['C']!);
            p['F'] = _foot(inc, p['C']!, p['A']!);
            final (q, v) = switch (ask) { 0 => ('AD', x), 1 => ('BE', y), _ => ('CF', z) };
            return numQ('△ABC의 내접원이 세 변 AB, BC, CA와 만나는 점을 각각 D, E, F라 할 때, AB = $c cm, BC = $a cm, CA = $b cm이면 $q의 길이는 몇 cm일까요?', v,
                '한 점에서 원에 그은 두 접선의 길이는 같아요(AD = AF, BD = BE, CE = CF). AD + BE + CF = ($c + $a + $b) ÷ 2 = ${x + y + z}, '
                    '$q = ${x + y + z} − ${switch (ask) { 0 => a, 1 => b, _ => c }} = $v (cm)',
                figure: _geo(p, poly: 'ABC', circle: [('I', rad)], dot: const ['I', 'D', 'E', 'F'], side: [('AB', '$c cm'), ('BC', '$a cm'), ('CA', '$b cm')]));
          }
        default:
          final (a, b, c) = _pick(r, _triples);
          final rr = (a + b - c) ~/ 2, perim = a + b + c, area = a * b ~/ 2;
          final (lo, hi) = (min(a, b), max(a, b));
          return numQ('점 I가 △ABC의 내심이고 △ABC의 넓이가 $area cm², 둘레의 길이가 $perim cm일 때, 내접원의 반지름의 길이는 몇 cm일까요?', rr,
              '넓이 = r × 둘레 ÷ 2이므로 $area = r × $perim ÷ 2, r = $rr (cm)',
              figure: _geo(rightIn(lo, hi), poly: 'ABC', circle: [('I', rr.toDouble())], dot: const ['I']))
              .withSolution(_geo(rightIn(lo, hi), poly: 'ABC', dash: const ['IA', 'IB', 'IC'], circle: [('I', rr.toDouble())], dot: const ['I']));
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m2TriApplied = appliedTree(
  id: '중2-삼각형-응용',
  title: '삼각형의 성질 응용·심화',
  codes: const ['9수03-09', '9수03-10'],
  summary: '외심과 내심을 함께 다루고, 이등변삼각형이 이어진 그림에서 각을 차례로 구해요.',
  legacy: const ['M-GEO-81'],
  remember: '외심: ∠BOC = 2∠A · 내심: ∠BIC = 90° + ∠A ÷ 2',
  core: '같은 길이를 찾으면 이등변삼각형, 이등변삼각형이면 두 밑각이 같다',
  typePrefix: 'M2-TRIX',
  titles: const ['□ 안의 각', '외심과 내심을 함께', '이등변삼각형이 이어질 때', '직각삼각형의 외심과 내심', '시간 단축 도전'],
  blank: (r, i) {
    final a = 2 * rnd(r, 16, 42), b = _shape(a, max(20, 91 - a), 80);
    if (i.isEven) {
      final p = _withCircum(b, 180 - a - b);
      return numQ('점 O가 △ABC의 외심이고 ∠A = $a°일 때, ∠BOC = □°예요. □에 알맞은 수는?', 2 * a, '∠BOC = 2∠A = ${2 * a}°',
          figure: _geo(p, poly: 'ABC', dash: const ['OB', 'OC'], dot: const ['O'], ang: [('CAB', '$a°'), ('BOC', '□°')]));
    }
    final (p, rad) = _withIn(b, 180 - a - b);
    return numQ('점 I가 △ABC의 내심이고 ∠A = $a°일 때, ∠BIC = □°예요. □에 알맞은 수는?', 90 + a ~/ 2, '∠BIC = 90° + ${a ~/ 2}° = ${90 + a ~/ 2}°',
        figure: _geo(p, poly: 'ABC', seg: const ['IB', 'IC'], dot: const ['I'], ang: [('CAB', '$a°'), ('BIC', '□°')]));
  },
  reverse: (r, i) {
    // ∠A = 2k (예각) → ∠BOC = 4k, ∠BIC = 90 + k
    final k = rnd(r, 13, 42), b = _shape(k, max(20, 91 - 2 * k), 80);
    final p = _withCircum(b, 180 - 2 * k - b);
    p['I'] = _incircle(p['A']!, p['B']!, p['C']!).$1;
    ElemGeoFigure fig(String boc, String bic) =>
        _geo(p, poly: 'ABC', seg: const ['OB', 'OC'], dash: const ['IB', 'IC'], dot: const ['O', 'I'], ang: [('BOC', boc), ('BIC', bic)]);
    if (i.isEven) {
      return numQ('점 O와 점 I가 각각 △ABC의 외심과 내심이고 ∠BOC = ${4 * k}°일 때, ∠BIC의 크기는?', 90 + k,
          '∠A = ${4 * k}° ÷ 2 = ${2 * k}°, ∠BIC = 90° + ${2 * k}° ÷ 2 = ${90 + k}°',
          figure: fig('${4 * k}°', '?'));
    }
    return numQ('점 O와 점 I가 각각 △ABC의 외심과 내심이고 ∠BIC = ${90 + k}°일 때, ∠BOC의 크기는?', 4 * k,
        '∠A = (${90 + k}° − 90°) × 2 = ${2 * k}°, ∠BOC = 2∠A = ${4 * k}°',
        figure: fig('?', '${90 + k}°'));
  },
  mix: (r, i) {
    if (i.isEven) {
      final b = 2 * rnd(r, 23, 43);
      final p = _iso(b);
      final ac = _dist(p['A']!, p['C']!);
      p['D'] = (10 + ac, 0);
      return numQ('AB = AC인 이등변삼각형 ABC에서 변 BC의 연장선 위에 CD의 길이가 CA의 길이와 같도록 점 D를 잡았어요. ∠B = $b°일 때, ∠ADC의 크기는?', b ~/ 2,
          '∠ACB = ∠B = $b°, ∠ACD = ${180 - b}°. △CAD는 CA = CD인 이등변삼각형이라 ∠ADC = (180° − ${180 - b}°) ÷ 2 = ${b ~/ 2}°',
          figure: _geo(p, poly: 'ABC', seg: const ['CD', 'AD'], tick: const [('AB', 1), ('AC', 1), ('CD', 1)], ang: [('ABC', '$b°'), ('ADC', '?')]));
    }
    final a = 2 * rnd(r, 8, 28);
    final c = (180 - a) ~/ 2;
    final p = _iso(c);
    // D: 변 AC 위, BD = BC (∠DBC = a)
    // C 에서 A 쪽으로 CD = BC × sin(∠DBC) ÷ sin(∠BDC) (사인법칙)
    final dir = (cos((180 - c) * _deg), sin((180 - c) * _deg));
    p['D'] = _add(p['C']!, _mul(dir, 10 * sin(a * _deg) / sin(c * _deg)));
    return numQ('AB = AC인 이등변삼각형 ABC의 변 AC 위에 BD의 길이가 BC의 길이와 같도록 점 D를 잡았어요. ∠A = $a°일 때, ∠ABD의 크기는?', c - a,
        '∠B = ∠C = $c°. △BCD는 BD = BC인 이등변삼각형이라 ∠BDC = $c°, ∠DBC = 180° − $c° × 2 = $a°. ∠ABD = $c° − $a° = ${c - a}°',
        figure: _geo(p, poly: 'ABC', seg: const ['BD'], tick: const [('BD', 1), ('BC', 1)], ang: [('CAB', '$a°'), ('ABD', '?')]));
  },
  twoStep: (r, i) {
    while (true) {
      final (a0, b0, c0) = _pick(r, _triples);
      final k = rnd(r, 1, 3);
      final (a, b, c) = (a0 * k, b0 * k, c0 * k);
      final p = _rightTri(a, b);
      p['O'] = _mul(_add(p['A']!, p['B']!), 0.5);
      if (i.isEven) {
        if (a * b % 4 != 0) continue;
        return numQ('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, CA = $b cm, AB = $c cm이고 점 O가 외심일 때, △OBC의 넓이는 몇 cm²일까요?', a * b ~/ 4,
            '외심 O는 빗변 AB의 중점이에요. △OBC = △ABC ÷ 2 = $a × $b ÷ 2 ÷ 2 = ${a * b ~/ 4} (cm²)',
            figure: _geo(p, poly: 'ABC', seg: const ['OC'], right: const ['ACB'], dot: const ['O'], side: [('BC', '$a cm'), ('CA', '$b cm')]));
      }
      if ((a + b) % 2 != 0) continue;
      final (inc, rr) = _incircle(p['A']!, p['B']!, p['C']!);
      p['I'] = inc;
      return numQ('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, CA = $b cm, AB = $c cm일 때, 외접원의 반지름의 길이와 내접원의 반지름의 길이의 합은 몇 cm일까요?', (a + b) ~/ 2,
          '외접원의 반지름은 빗변의 절반 ${c ~/ 2}, 내접원의 반지름은 넓이로 구해 ${(a + b - c) ~/ 2}. 합은 ${(a + b) ~/ 2} (cm)',
          figure: _geo(p, poly: 'ABC', right: const ['ACB'], circle: [('O', c / 2), ('I', rr)], dot: const ['O', 'I']));
    }
  },
  speed: (r, i) {
    if (i.isEven) {
      final a = 2 * rnd(r, 10, 75);
      final b = (180 - a) ~/ 2;
      return numQ('AB = AC인 이등변삼각형 ABC에서 ∠A = $a°일 때, ∠C의 크기는?', b, '(180° − $a°) ÷ 2 = $b°');
    }
    final a = rnd(r, 30, 85);
    return numQ('점 O가 △ABC의 외심이고 ∠A = $a°일 때, ∠BOC의 크기는?', 2 * a, '∠BOC = 2∠A = ${2 * a}°');
  },
);

final ElemUnit unitM2Triangle = ElemUnit(
  id: 'm2-triangle',
  grade: 8,
  term: 2,
  title: '삼각형의 성질',
  achievementCodes: const ['9수03-09', '9수03-10'],
  trees: [_m2Tri1, _m2Tri2, _m2Tri3, _m2Tri4],
  applied: _m2TriApplied,
);
