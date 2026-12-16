/// 중2 2학기 — 사각형의 성질(평행사변형, 여러 가지 사각형, 평행선과 넓이) (중2 과정 grade 8).
///
/// 개념 화면은 docs/elementary_concepts/m2-quad.md 에서 읽고 연습 단계만 여기서 만든다.
/// 각은 정수(도), 길이 · 넓이도 정수로 둔다. 그림은 실제 좌표로 그린다(mid2_geo_kit.dart).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

/// 평행사변형 ABCD: B(0, 0), C([w], 0), ∠B = [theta]°, AB = [s]. A 왼쪽 위, D 오른쪽 위.
Map<String, GeoPt> _para(num theta, num w, num s) {
  final a = gPolar(s, theta);
  final p = <String, GeoPt>{'A': a, 'B': (0, 0), 'C': (w.toDouble(), 0), 'D': gAdd(a, (w.toDouble(), 0))};
  return p;
}

/// 평행사변형 + 대각선의 교점 O.
Map<String, GeoPt> _paraO(num theta, num w, num s) {
  final p = _para(theta, w, s);
  p['O'] = gMid(p['A']!, p['C']!);
  return p;
}

/// 직사각형 ABCD (A(0, h), B(0, 0), C(w, 0), D(w, h)).
Map<String, GeoPt> _rect(num w, num h) =>
    {'A': (0, h.toDouble()), 'B': (0, 0), 'C': (w.toDouble(), 0), 'D': (w.toDouble(), h.toDouble())};

/// 마름모 ABCD (대각선 AC 가로 [p], BD 세로 [q], 교점 O 원점).
Map<String, GeoPt> _rhombus(num p, num q) => {
      'A': (-p / 2, 0), 'B': (0, -q / 2), 'C': (p / 2, 0), 'D': (0, q / 2), 'O': (0, 0),
    };

/// AD // BC 인 사다리꼴: B(0, 0), C([bc], 0), A · D 는 높이 [h] 에서 x = [ax], [ax] + [ad].
Map<String, GeoPt> _trap(num bc, num h, num ax, num ad) => {
      'A': (ax.toDouble(), h.toDouble()), 'B': (0, 0), 'C': (bc.toDouble(), 0), 'D': ((ax + ad).toDouble(), h.toDouble()),
    };

const _jong = [true, true, false, true, false, false, true, true, true, false];

/// 수로 끝나는 말 뒤의 「이에요/예요」.
String _yo(String s) => '$s${_jong[int.parse(s[s.length - 1])] ? '이에요' : '예요'}';

/// 수 뒤의 「이/가」.
String _ig(int n) => _jong[n % 10] ? '이' : '가';

String _lin(int k, int m) => '${k == 1 ? '' : k}x ${m < 0 ? '−' : '+'} ${m.abs()}';

/// ax + b = cx + d 의 자연수 해 x 와 두 식 (값이 양수).
(int, int, int, int, int) _linPair(Random r) {
  while (true) {
    final x = rnd(r, 2, 9), a = rnd(r, 2, 5), c = rnd(r, 1, a - 1), b = rnd(r, -3, 6);
    final d = (a - c) * x + b;
    if (b == 0 || d <= 0 || a * x + b <= 0) continue;
    return (x, a, b, c, d);
  }
}

// ───────────────────────── 01 평행사변형의 성질 ─────────────────────────

final ElemTree _m2Quad1 = manuscriptTree(
  id: '중2-사각형-01',
  title: '평행사변형의 성질',
  codes: const ['9수03-11'],
  summary: '평행사변형은 두 쌍의 대변의 길이와 두 쌍의 대각의 크기가 각각 같고, 두 대각선은 서로 다른 것을 이등분해요.',
  legacy: const ['M-GEO-42'],
  stages: [
    stage('중2-사각형-01', 'compute', _c, '평행사변형의 변과 각', 14, 'M2-QUAD-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          int a;
          do {
            a = rnd(r, 50, 130);
          } while (a == 90);
          return numQ('평행사변형 ABCD에서 ∠A = $a°일 때, ∠B의 크기는?', 180 - a,
              '이웃한 두 각의 크기의 합은 180°예요(AD // BC의 동측내각). ∠B = 180° − $a° = ${180 - a}°',
              figure: geoFig(_para(180 - a, 10, geoShape(a, 6, 9)), poly: 'ABCD', ang: [('DAB', '$a°'), ('ABC', '?')]));
        case 1:
          int b;
          do {
            b = rnd(r, 50, 130);
          } while (b == 90);
          return numQ('평행사변형 ABCD에서 ∠B = $b°일 때, ∠D의 크기는?', b, '두 쌍의 대각의 크기는 각각 같아요. ∠D = ∠B = $b°',
              figure: geoFig(_para(b, 10, geoShape(b, 6, 9)), poly: 'ABCD', ang: [('ABC', '$b°'), ('CDA', '?')]));
        case 2:
          while (true) {
            final p = rnd(r, 3, 12), q = rnd(r, 4, 15);
            if (p == q) continue;
            return numQ('평행사변형 ABCD에서 AB = $p cm, BC = $q cm일 때, 둘레의 길이는 몇 cm일까요?', 2 * (p + q),
                '대변의 길이가 같아요. CD = $p cm, DA = $q cm이므로 ($p + $q) × 2 = ${2 * (p + q)} (cm)',
                figure: geoFig(_para(geoShape(p + q, 55, 75), q, p), poly: 'ABCD', side: [('AB', '$p cm'), ('BC', '$q cm')]));
          }
        default:
          final n = rnd(r, 2, 12), oa = r.nextBool();
          final (half, whole) = oa ? ('OA', 'AC') : ('OB', 'BD');
          return numQ('평행사변형 ABCD의 두 대각선의 교점을 O라 할 때, $half = $n cm이면 $whole의 길이는 몇 cm일까요?', 2 * n,
              '두 대각선은 서로 다른 것을 이등분해요. $whole = $n × 2 = ${2 * n} (cm)',
              figure: geoFig(_paraO(geoShape(n, 55, 75), 10, 7), poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O'], side: [(half, '$n cm')]));
      }
    }),
    stage('중2-사각형-01', 'compute2', _c, '평행사변형의 성질 활용', 16, 'M2-QUAD-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final (x, a, b, c, d) = _linPair(r);
          if (r.nextBool()) {
            return numQ('평행사변형 ABCD에서 변 AB의 길이는 ${_lin(a, b)}, 변 DC의 길이는 ${_lin(c, d)}일 때, x의 값은?', x,
                '대변의 길이가 같아요. ${_lin(a, b)} = ${_lin(c, d)}, x = $x',
                figure: geoFig(_para(geoShape(x + a, 55, 75), 10, 7), poly: 'ABCD', side: [('AB', _lin(a, b)), ('DC', _lin(c, d))]));
          }
          return numQ('평행사변형 ABCD의 두 대각선의 교점을 O라 할 때, OA의 길이는 ${_lin(a, b)}, OC의 길이는 ${_yo(_lin(c, d))}. x의 값은?', x,
              '두 대각선은 서로 다른 것을 이등분해서 OA = OC예요. ${_lin(a, b)} = ${_lin(c, d)}, x = $x',
              figure: geoFig(_paraO(geoShape(x + a, 55, 75), 10, 7), poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O'], side: [('OA', _lin(a, b)), ('OC', _lin(c, d))]));
        case 1:
          while (true) {
            final p = rnd(r, 3, 11), q = rnd(r, 5, 16);
            if (q <= p + 1) continue;
            final pts = _para(geoShape(p * q, 50, 75), q, p)..['E'] = (p.toDouble(), 0);
            return numQ('평행사변형 ABCD에서 AB = $p cm, BC = $q cm이고 ∠A의 이등분선이 변 BC와 만나는 점을 E라 할 때, EC의 길이는 몇 cm일까요?', q - p,
                'AD // BC라서 ∠DAE = ∠AEB(엇각)이고 ∠BAE = ∠DAE이므로 △ABE는 이등변삼각형이에요. BE = AB = $p cm, EC = $q − $p = ${q - p} (cm)',
                figure: geoFig(pts, poly: 'ABCD', seg: const ['AE'], ang: const [('BAE', '•'), ('EAD', '•')], side: [('AB', '$p cm'), ('BC', '$q cm')]));
          }
        case 2:
          const pairs = [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2), (1, 4), (4, 1), (1, 5), (5, 1), (4, 5), (5, 4), (2, 7), (7, 2), (3, 7), (7, 3), (5, 7), (7, 5), (4, 11), (11, 4), (5, 13), (13, 5), (7, 11), (11, 7), (7, 8), (8, 7)];
          final (m, n) = _pick(r, pairs);
          final a = 180 * m ~/ (m + n), b = 180 - a;
          final askC = r.nextBool();
          return numQ('평행사변형 ABCD에서 ∠A : ∠B = $m : $n일 때, ${askC ? '∠C' : '∠D'}의 크기는?', askC ? a : b,
              '∠A + ∠B = 180°이므로 ∠A = 180° × {$m/${m + n}} = $a°, ∠B = $b°. ${askC ? '∠C = ∠A = $a°' : '∠D = ∠B = $b°'}',
              figure: geoFig(_para(b, 10, 7), poly: 'ABCD', ang: [(askC ? 'BCD' : 'CDA', '?')]));
        default:
          final p = rnd(r, 20, 70), q = rnd(r, 20, 140 - p);
          final b = 180 - p - q;
          final a = gApex(b, q);
          final pts = <String, GeoPt>{'A': a, 'B': (0, 0), 'C': (10, 0), 'D': gAdd(a, (10, 0))};
          return numQ('평행사변형 ABCD에서 ∠BAC = $p°, ∠ACB = $q°일 때, ∠D의 크기는?', b,
              '△ABC에서 ∠B = 180° − $p° − $q° = $b°이고, 대각의 크기가 같아서 ∠D = ∠B = $b°',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['AC'], ang: [('BAC', '$p°'), ('ACB', '$q°'), ('CDA', '?')]));
      }
    }),
  ],
);

// ───────────────────────── 02 평행사변형이 되는 조건 ─────────────────────────

const _isPara = '평행사변형이다';
const _notPara = '평행사변형이라고 할 수 없다';
const _whyNames = ['두 쌍의 대변의 길이가 각각 같다', '두 쌍의 대각의 크기가 각각 같다', '두 대각선이 서로 다른 것을 이등분한다', '한 쌍의 대변이 평행하고 그 길이가 같다'];
const _whyExtra = '한 쌍의 대각만 같다'; // 평행사변형 조건이 아님

/// 평행사변형이 되는 조건 글(kind 0~3)과 되지 않는 글(kind 4~7).
(String, String) _condText(Random r, int kind) {
  int two(int lo, int hi) => rnd(r, lo, hi);
  final p = two(3, 12);
  var q = two(3, 12);
  while (q == p) {
    q = two(3, 12);
  }
  var a = two(50, 130);
  while (a == 90) {
    a = two(50, 130);
  }
  final b = 180 - a;
  return switch (kind) {
    0 => ('□ABCD에서 AB = $p cm, BC = $q cm, CD = $p cm, DA = $q cm', '두 쌍의 대변의 길이가 각각 같아요.'),
    1 => ('□ABCD에서 ∠A = $a°, ∠B = $b°, ∠C = $a°, ∠D = $b°', '두 쌍의 대각의 크기가 각각 같아요.'),
    2 => ('□ABCD의 두 대각선의 교점 O에 대하여 OA = $p cm, OB = $q cm, OC = $p cm, OD = $q cm', '두 대각선이 서로 다른 것을 이등분해요.'),
    3 => ('□ABCD에서 AD // BC이고 AD = $p cm, BC = $p cm', '한 쌍의 대변이 평행하고 그 길이가 같아요.'),
    4 => ('□ABCD에서 AB = $p cm, BC = $p cm, CD = $q cm, DA = $q cm', '같은 것은 이웃한 두 변끼리예요. 연 모양처럼 평행하지 않을 수 있어요.'),
    5 => ('□ABCD에서 AD // BC이고 AB = $p cm, CD = $p cm', '평행한 변(AD와 BC)과 길이가 같은 변(AB와 CD)이 서로 달라요. 등변사다리꼴일 수도 있어요.'),
    6 => ('□ABCD에서 ∠A = $a°, ∠B = $a°, ∠C = $b°, ∠D = $b°', '같은 것은 이웃한 두 각끼리예요. 등변사다리꼴일 수도 있어요.'),
    _ => ('□ABCD의 두 대각선의 교점 O에 대하여 OA = $p cm, OB = $p cm, OC = $q cm, OD = $q cm', '대각선이 서로를 이등분하지 않아요(OA와 OC가 달라요). 등변사다리꼴일 수도 있어요.'),
  };
}

final ElemTree _m2Quad2 = manuscriptTree(
  id: '중2-사각형-02',
  title: '평행사변형이 되는 조건',
  codes: const ['9수03-11'],
  summary: '두 쌍의 대변이 각각 평행하거나, 대변 · 대각이 각각 같거나, 대각선이 서로 이등분하거나, 한 쌍의 대변이 평행하고 길이가 같으면 평행사변형이에요.',
  legacy: const ['M-GEO-43'],
  stages: [
    stage('중2-사각형-02', 'compute', _c, '평행사변형이 되는 조건', 16, 'M2-QUAD-02-C', (r, i) {
      if (i.isEven) {
        final kind = r.nextInt(8);
        final (cond, why) = _condText(r, kind);
        final yes = kind < 4;
        return choiceQ(r, '$cond일 때, □ABCD는 평행사변형일까요?', yes ? _isPara : _notPara, [yes ? _notPara : _isPara], why, count: 2);
      }
      final (x, a, b, c, d) = _linPair(r);
      if (r.nextBool()) {
        return numQ('□ABCD에서 AB // DC이고 변 AB의 길이는 ${_lin(a, b)}, 변 DC의 길이는 ${_yo(_lin(c, d))}. □ABCD가 평행사변형이 되도록 하는 x의 값은?', x,
            '한 쌍의 대변이 평행하니 그 길이도 같으면 돼요. ${_lin(a, b)} = ${_lin(c, d)}, x = $x',
            figure: geoFig(_para(geoShape(x + a, 55, 75), 10, 7), poly: 'ABCD', side: [('AB', _lin(a, b)), ('DC', _lin(c, d))]));
      }
      final n = rnd(r, 3, 9);
      return numQ('□ABCD의 두 대각선의 교점 O에 대하여 OB = $n cm, OD = $n cm이고, OA의 길이는 ${_lin(a, b)}, OC의 길이는 ${_yo(_lin(c, d))}. □ABCD가 평행사변형이 되도록 하는 x의 값은?', x,
          'OB = OD이니 OA = OC이면 두 대각선이 서로 다른 것을 이등분해요. ${_lin(a, b)} = ${_lin(c, d)}, x = $x',
          figure: geoFig(_paraO(geoShape(x + n, 55, 75), 10, 7), poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O'], tick: const [('OB', 1), ('OD', 1)]));
    }),
    stage('중2-사각형-02', 'compute2', _c, '평행사변형이 되는 까닭', 16, 'M2-QUAD-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final p = rnd(r, 3, 12), q = rnd(r, 3, 12);
          final pts = _paraO(geoShape(p + 3 * q, 50, 70), 10, 7);
          pts['E'] = gLerp(pts['B']!, pts['D']!, 0.25);
          pts['F'] = gLerp(pts['B']!, pts['D']!, 0.75);
          return numQ('평행사변형 ABCD의 대각선 BD 위에 BE와 DF의 길이가 같도록 두 점 E, F를 잡았어요. AE = $p cm, AF = $q cm일 때, □AECF의 둘레의 길이는 몇 cm일까요?', 2 * (p + q),
              'OA = OC이고 OE = OB − BE = OD − DF = OF라서 □AECF는 두 대각선이 서로 다른 것을 이등분하는 평행사변형이에요. 둘레 = ($p + $q) × 2 = ${2 * (p + q)} (cm)',
                              figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['AE', 'EC', 'CF', 'FA'], dash: const ['BD'], tick: const [('BE', 1), ('DF', 1)], dot: const ['E', 'F'])))
            .withSolution(geoFig(pts, poly: 'ABCD', seg: const ['AE', 'EC', 'CF', 'FA'], dash: const ['BD', 'AC'], tick: const [('BE', 1), ('DF', 1)], dot: const ['E', 'F']));
        case 1:
          final p = rnd(r, 4, 13), q = rnd(r, 3, 10);
          final pts = _para(geoShape(p * q, 50, 75), 10, 7);
          pts['M'] = gMid(pts['A']!, pts['D']!);
          pts['N'] = gMid(pts['B']!, pts['C']!);
          return numQ('평행사변형 ABCD에서 변 AD, BC의 중점을 각각 M, N이라 할 때, AN = $p cm, AM = $q cm이면 □ANCM의 둘레의 길이는 몇 cm일까요?', 2 * (p + q),
              'AM // NC이고 AM = NC(AD와 BC의 절반)라서 □ANCM은 평행사변형이에요. 둘레 = ($p + $q) × 2 = ${2 * (p + q)} (cm)',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['AN', 'CM'], tick: const [('AM', 1), ('MD', 1), ('BN', 1), ('NC', 1)], dot: const ['M', 'N']));
        case 2:
          final kind = r.nextInt(4);
          final (cond, _) = _condText(r, kind);
          return midChoiceQ(r, '$cond예요. □ABCD가 평행사변형인 까닭으로 알맞은 것은?', _whyNames[kind], [for (var k = 0; k < 4; k++) if (k != kind) _whyNames[k], _whyExtra],
              '주어진 것은 「${_whyNames[kind]}」예요.');
        default:
          while (true) {
            final p = rnd(r, 3, 10), q = rnd(r, 5, 15);
            if (q <= p + 1) continue;
            final pts = _para(geoShape(p * q, 50, 75), q, p);
            pts['E'] = gAdd(pts['A']!, (p.toDouble(), 0));
            pts['F'] = (q - p.toDouble(), 0);
            return numQ('평행사변형 ABCD에서 ∠B와 ∠D의 이등분선이 변 AD, BC와 만나는 점을 각각 E, F라 할 때, AB = $p cm, BC = $q cm이면 ED의 길이는 몇 cm일까요?', q - p,
                'AD // BC라서 ∠AEB = ∠EBF = ∠ABE, 즉 △ABE는 이등변삼각형이에요. AE = AB = $p cm, ED = $q − $p = ${q - p} (cm)',
                figure: geoFig(pts, poly: 'ABCD', seg: const ['BE', 'DF'], ang: const [('ABE', '•'), ('EBC', '•')], side: [('AB', '$p cm'), ('BC', '$q cm')]));
          }
      }
    }),
  ],
);

// ───────────────────────── 03 여러 가지 사각형 ─────────────────────────

final ElemTree _m2Quad3 = manuscriptTree(
  id: '중2-사각형-03',
  title: '여러 가지 사각형',
  codes: const ['9수03-11'],
  summary: '직사각형의 두 대각선은 길이가 같고, 마름모의 두 대각선은 서로 수직이등분해요. 정사각형은 둘을 모두 가지고, 등변사다리꼴은 두 대각선의 길이가 같아요.',
  legacy: const ['M-GEO-44', 'M-GEO-45'],
  stages: [
    stage('중2-사각형-03', 'compute', _c, '직사각형 · 마름모', 16, 'M2-QUAD-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final n = rnd(r, 2, 12), oa = r.nextBool();
          final (half, whole) = oa ? ('OA', 'BD') : ('OB', 'AC');
          final pts = _rect(geoShape(n, 9, 13), 6)..['O'] = (geoShape(n, 9, 13) / 2, 3);
          return numQ('직사각형 ABCD의 두 대각선의 교점을 O라 할 때, $half = $n cm이면 $whole의 길이는 몇 cm일까요?', 2 * n,
              '직사각형의 두 대각선은 길이가 같고 서로 다른 것을 이등분해요. $whole = $n × 2 = ${2 * n} (cm)',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O'], right: const ['ABC'], side: [(half, '$n cm')]));
        case 1:
          int a;
          do {
            a = rnd(r, 25, 65);
          } while (a == 45);
          final pts = _rect(6 * tan(a * geoDeg), 6)..['O'] = (3 * tan(a * geoDeg), 3);
          return numQ('직사각형 ABCD의 두 대각선의 교점을 O라 할 때, ∠OAB = $a°이면 ∠AOB의 크기는?', 180 - 2 * a,
              'OA = OB이므로 △OAB는 이등변삼각형이에요. ∠OBA = $a°, ∠AOB = 180° − $a° × 2 = ${180 - 2 * a}°',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O'], right: const ['ABC'], ang: [('OAB', '$a°'), ('AOB', '?')]));
        case 2:
          int b;
          do {
            b = 2 * rnd(r, 20, 70);
          } while (b == 90);
          // ∠ABC = b → 대각선 비: AC : BD = tan(b/2)
          final pts = _rhombus(10 * tan(b / 2 * geoDeg), 10);
          if (r.nextBool()) {
            return numQ('마름모 ABCD에서 ∠ABC = $b°일 때, ∠BAC의 크기는?', (180 - b) ~/ 2,
                'AB = BC이므로 △ABC는 이등변삼각형이에요. ∠BAC = (180° − $b°) ÷ 2 = ${(180 - b) ~/ 2}°',
                figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['AC'], tick: const [('AB', 1), ('BC', 1), ('CD', 1), ('DA', 1)], ang: [('ABC', '$b°'), ('BAC', '?')])));
          }
          return numQ('마름모 ABCD에서 ∠ABC = $b°일 때, ∠ABD의 크기는?', b ~/ 2,
              '마름모의 대각선은 꼭지각을 이등분해요(△ABD ≡ △CBD). ∠ABD = $b° ÷ 2 = ${b ~/ 2}°',
              figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['BD'], tick: const [('AB', 1), ('BC', 1), ('CD', 1), ('DA', 1)], ang: [('ABC', '$b°'), ('ABD', '?')])));
        default:
          while (true) {
            final p = rnd(r, 4, 16), q = rnd(r, 4, 16);
            if (p == q || p * q % 2 != 0) continue;
            return numQ('두 대각선의 길이가 각각 $p cm, $q cm인 마름모의 넓이는 몇 cm²일까요?', p * q ~/ 2,
                '마름모의 대각선은 서로 수직이등분해서 네 직각삼각형으로 나뉘어요. 넓이 = $p × $q ÷ 2 = ${p * q ~/ 2} (cm²)',
                figure: geoFig(_rhombus(p, q), poly: 'ABCD', seg: const ['AC', 'BD'], right: const ['AOB'], side: [('AC', '$p cm'), ('BD', '$q cm')]));
          }
      }
    }),
    stage('중2-사각형-03', 'compute2', _c, '정사각형 · 등변사다리꼴', 16, 'M2-QUAD-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final a = rnd(r, 10, 40);
          final pts = _rect(10, 10);
          pts['P'] = gMeet(pts['A']!, (sin(a * geoDeg), -cos(a * geoDeg)), (0, 0), (1, 1));
          return numQ('정사각형 ABCD의 대각선 BD 위에 ∠BAP의 크기가 $a°가 되도록 점 P를 잡을 때, ∠APD의 크기는?', 45 + a,
              '정사각형의 대각선은 꼭지각을 이등분해서 ∠ABP = 45°예요. ∠APD는 △ABP의 외각이라 45° + $a° = ${45 + a}°',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['BD', 'AP'], right: const ['ABC'], ang: [('BAP', '$a°'), ('APD', '?')]));
        case 1:
          final n = rnd(r, 2, 15);
          final pts = _rect(10, 10)..['O'] = (5, 5);
          return numQ('정사각형 ABCD의 대각선 AC의 길이가 ${2 * n} cm일 때, 정사각형의 넓이는 몇 cm²일까요?', 2 * n * n,
              '정사각형은 마름모이기도 해서 넓이 = (대각선) × (대각선) ÷ 2 = ${2 * n} × ${2 * n} ÷ 2 = ${2 * n * n} (cm²)',
                              figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['AC'], right: const ['ABC'], side: [('AC', '${2 * n} cm')])))
            .withSolution(geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], right: const ['ABC', 'AOB'], side: [('AC', '${2 * n} cm')]));
        case 2:
          final b = rnd(r, 50, 85), askD = r.nextBool();
          final l = 6 / sin(b * geoDeg);
          final pts = _trap(14, 6, l * cos(b * geoDeg), 14 - 2 * l * cos(b * geoDeg));
          return numQ('AD // BC인 등변사다리꼴 ABCD에서 ∠B = $b°일 때, ${askD ? '∠D' : '∠C'}의 크기는?', askD ? 180 - b : b,
              askD ? '두 밑각이 같아 ∠C = $b°이고, AD // BC라서 ∠C + ∠D = 180°예요. ∠D = ${180 - b}°' : '등변사다리꼴의 두 밑각의 크기는 같아요. ∠C = ∠B = $b°',
              figure: geoFig(pts, poly: 'ABCD', tick: const [('AB', 1), ('DC', 1)], ang: [('ABC', '$b°'), (askD ? 'CDA' : 'BCD', '?')]));
        default:
          while (true) {
            final a = rnd(r, 15, 40), beta = geoShape(a, 55, 80);
            final d = gMeet((0, 0), gPolar(1, a), (14, 0), gPolar(1, 180 - beta));
            final aPt = (14 - d.$1, d.$2);
            if (aPt.$1 >= d.$1 - 1) continue;
            final pts = <String, GeoPt>{'A': aPt, 'B': (0, 0), 'C': (14, 0), 'D': d};
            return numQ('AD // BC인 등변사다리꼴 ABCD에서 ∠DBC = $a°일 때, ∠ACB의 크기는?', a,
                '△ABC와 △DCB는 AB = DC, ∠ABC = ∠DCB, BC 공통이라 SAS 합동이에요. ∠ACB = ∠DBC = $a°',
                figure: geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], tick: const [('AB', 1), ('DC', 1)], ang: [('DBC', '$a°'), ('ACB', '?')]));
          }
      }
    }),
  ],
);

// ───────────────────────── 04 사각형 사이의 관계 · 평행선과 넓이 ─────────────────────────

const _kinds4 = ['직사각형', '마름모', '정사각형'];

final ElemTree _m2Quad4 = manuscriptTree(
  id: '중2-사각형-04',
  title: '여러 사각형 사이의 관계와 넓이',
  codes: const ['9수03-11'],
  summary: '평행사변형에 조건을 더하면 직사각형 · 마름모 · 정사각형이 되고, 밑변이 같고 높이가 같은 두 삼각형은 넓이가 같아요.',
  legacy: const ['M-GEO-46'],
  stages: [
    stage('중2-사각형-04', 'compute', _c, '여러 사각형 사이의 관계', 14, 'M2-QUAD-04-C', (r, i) {
      if (i.isEven) {
        final p = rnd(r, 3, 15);
        var q = rnd(r, 3, 15);
        while (q == p) {
          q = rnd(r, 3, 15);
        }
        final (cond, ans, why) = switch (r.nextInt(7)) {
          0 => ('평행사변형 ABCD에서 AB = $p cm, BC = $p cm', '마름모', '이웃한 두 변의 길이가 같은 평행사변형은 네 변의 길이가 모두 같아요.'),
          1 => ('평행사변형 ABCD에서 AC = $p cm, BD = $p cm', '직사각형', '두 대각선의 길이가 같은 평행사변형은 직사각형이에요.'),
          2 => ('평행사변형 ABCD에서 AB = $p cm, BC = $q cm이고 ∠A = 90°', '직사각형', '한 내각이 직각인 평행사변형은 네 각이 모두 직각이에요.'),
          3 => ('평행사변형 ABCD의 두 대각선이 서로 수직이고 AB = $p cm', '마름모', '두 대각선이 서로 수직인 평행사변형은 마름모예요.'),
          4 => ('직사각형 ABCD에서 AB = $p cm, BC = $p cm', '정사각형', '이웃한 두 변의 길이가 같은 직사각형은 정사각형이에요.'),
          5 => ('마름모 ABCD에서 AC = $p cm, BD = $p cm', '정사각형', '두 대각선의 길이가 같은 마름모는 정사각형이에요.'),
          _ => ('마름모 ABCD에서 AB = $p cm이고 ∠A = 90°', '정사각형', '한 내각이 직각인 마름모는 정사각형이에요.'),
        };
        return choiceQ(r, '$cond일 때, □ABCD는 어떤 사각형일까요?', ans, [for (final k in _kinds4) if (k != ans) k], why);
      }
      while (true) {
        final p = rnd(r, 4, 16), q = rnd(r, 4, 16);
        if (p == q) continue;
        if (r.nextBool()) {
          if (p * q % 2 != 0) continue;
          final pts = _rect(p, q);
          pts['E'] = gMid(pts['A']!, pts['B']!);
          pts['F'] = gMid(pts['B']!, pts['C']!);
          pts['G'] = gMid(pts['C']!, pts['D']!);
          pts['H'] = gMid(pts['D']!, pts['A']!);
          return numQ('가로 $p cm, 세로 $q cm인 직사각형의 네 변의 중점을 차례로 이어 만든 사각형의 넓이는 몇 cm²일까요?', p * q ~/ 2,
              '네 변의 중점을 이은 사각형은 마름모이고, 대각선의 길이가 $p cm, $q cm예요. 넓이 = $p × $q ÷ 2 = ${p * q ~/ 2} (cm²)',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['EF', 'FG', 'GH', 'HE'], right: const ['ABC'], side: [('BC', '$p cm'), ('AB', '$q cm')]));
        }
        if (p * q % 4 != 0) continue;
        final pts = _rhombus(p, q);
        pts['E'] = gMid(pts['A']!, pts['B']!);
        pts['F'] = gMid(pts['B']!, pts['C']!);
        pts['G'] = gMid(pts['C']!, pts['D']!);
        pts['H'] = gMid(pts['D']!, pts['A']!);
        return numQ('두 대각선의 길이가 각각 $p cm, $q cm인 마름모의 네 변의 중점을 차례로 이어 만든 사각형의 넓이는 몇 cm²일까요?', p * q ~/ 4,
            '네 변의 중점을 이은 사각형은 가로 $p의 절반, 세로 $q의 절반인 직사각형이에요. 넓이 = $p ÷ 2 × $q ÷ 2 = ${p * q ~/ 4} (cm²)',
            figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['EF', 'FG', 'GH', 'HE'], dash: const ['AC', 'BD'], side: [('AC', '$p cm'), ('BD', '$q cm')])));
      }
    }),
    stage('중2-사각형-04', 'compute2', _c, '평행선과 넓이', 14, 'M2-QUAD-04-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final s = rnd(r, 6, 60);
          final pts = _trap(12, 6, geoShape(s, 2, 4), geoShape(s, 4, 7));
          return numQ('AD // BC인 사다리꼴 ABCD에서 △ABC의 넓이가 $s cm²일 때, △DBC의 넓이는 몇 cm²일까요?', s,
              '두 삼각형은 밑변 BC가 같고, A와 D가 BC에 평행한 직선 위에 있어 높이도 같아요. △DBC = △ABC = $s cm²',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD']));
        case 1:
          while (true) {
            final s = rnd(r, 12, 60), t = rnd(r, 6, 50);
            if (t >= s - 2) continue;
            final pts = _trap(12, 6, geoShape(s + t, 2, 4), geoShape(s, 4, 7));
            pts['O'] = gMeet(pts['A']!, gSub(pts['C']!, pts['A']!), pts['B']!, gSub(pts['D']!, pts['B']!));
            return numQ('AD // BC인 사다리꼴 ABCD의 두 대각선의 교점을 O라 할 때, △ABC의 넓이가 $s cm², △OBC의 넓이가 $t cm²이면 △DOC의 넓이는 몇 cm²일까요?', s - t,
                '△DBC = △ABC = $s cm²(밑변과 높이가 같다)이므로 △DOC = △DBC − △OBC = $s − $t = ${s - t} (cm²)',
                figure: geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O']));
          }
        case 2:
          while (true) {
            final s = 2 * rnd(r, 10, 50), t = rnd(r, 3, 45);
            if (t >= s ~/ 2) continue;
            final pts = _para(geoShape(s, 55, 75), 12, 7)..['P'] = (geoShape(t, 5, 8).toDouble(), geoShape(s + t, 2, 4).toDouble());
            return numQ('넓이가 $s cm²인 평행사변형 ABCD의 내부의 한 점 P에 대하여 △PAB의 넓이가 $t cm²일 때, △PCD의 넓이는 몇 cm²일까요?', s ~/ 2 - t,
                '△PAB + △PCD는 밑변 AB(= DC)에 높이의 합이 평행사변형의 높이라서 평행사변형의 절반이에요. $s ÷ 2 − $t = ${s ~/ 2 - t} (cm²)',
                figure: geoFig(pts, poly: 'ABCD', seg: const ['PA', 'PB', 'PC', 'PD'], dot: const ['P']));
          }
        default:
          final s = 4 * rnd(r, 4, 25), abc = r.nextBool();
          return numQ('넓이가 $s cm²인 평행사변형 ABCD의 두 대각선의 교점을 O라 할 때, ${abc ? '△ABC' : '△OBC'}의 넓이는 몇 cm²일까요?', abc ? s ~/ 2 : s ~/ 4,
              abc ? '대각선 AC가 평행사변형을 합동인 두 삼각형으로 나눠요. $s ÷ 2 = ${s ~/ 2} (cm²)' : '두 대각선이 평행사변형을 넓이가 같은 네 삼각형으로 나눠요. $s ÷ 4 = ${s ~/ 4} (cm²)',
              figure: geoFig(_paraO(geoShape(s, 55, 75), 12, 7), poly: 'ABCD', seg: const ['AC', 'BD'], dot: const ['O']));
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m2QuadApplied = appliedTree(
  id: '중2-사각형-응용',
  title: '사각형의 성질 응용·심화',
  codes: const ['9수03-11'],
  summary: '평행사변형이 되는 조건으로 미지수를 구하고, 여러 사각형의 각과 평행선 사이의 넓이를 이어서 구해요.',
  legacy: const ['M-GEO-80'],
  remember: '평행사변형: 대변 · 대각이 같고 대각선은 서로 이등분 · 밑변과 높이가 같으면 넓이가 같다',
  core: '평행선이 보이면 엇각과 넓이, 같은 길이가 보이면 이등변삼각형',
  typePrefix: 'M2-QUADX',
  titles: const ['□ 안의 수', '사각형이 되는 조건', '여러 사각형의 각', '평행선과 넓이', '시간 단축 도전'],
  blank: (r, i) {
    int a;
    do {
      a = rnd(r, 20, 70);
    } while (a == 45);
    // ∠BAC = a → ∠ABC = 180 − 2a, 대각선 비 AC : BD = 2cos a : 2sin a
    final pts = _rhombus(10 * cos(a * geoDeg), 10 * sin(a * geoDeg));
    return numQ('마름모 ABCD에서 ∠BAC = $a°일 때, ∠ABC = □°예요. □에 알맞은 수는?', 180 - 2 * a,
        'AB = BC라서 ∠BCA = ∠BAC = $a°예요. ∠ABC = 180° − $a° × 2 = ${180 - 2 * a}°',
        figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['AC'], tick: const [('AB', 1), ('BC', 1), ('CD', 1), ('DA', 1)], ang: [('BAC', '$a°'), ('ABC', '□°')])));
  },
  reverse: (r, i) {
    final (x, a, b, c, d) = _linPair(r);
    final (y, a2, b2, c2, d2) = _linPair(r);
    String ly(int k, int m) => _lin(k, m).replaceFirst('x', 'y');
    return numQ('□ABCD에서 변 AB의 길이는 ${_lin(a, b)}, 변 DC의 길이는 ${_lin(c, d)}, 변 AD의 길이는 ${ly(a2, b2)}, 변 BC의 길이는 ${_yo(ly(c2, d2))}. □ABCD가 평행사변형이 되도록 하는 x + y의 값은?', x + y,
        '두 쌍의 대변의 길이가 각각 같으면 돼요. ${_lin(a, b)} = ${_lin(c, d)}에서 x = $x, ${ly(a2, b2)} = ${ly(c2, d2)}에서 y = $y, x + y = ${x + y}',
        figure: geoFig(_para(geoShape(x + y, 55, 75), 10, 7), poly: 'ABCD', side: [('AB', _lin(a, b)), ('DC', _lin(c, d)), ('AD', ly(a2, b2)), ('BC', ly(c2, d2))]));
  },
  mix: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 10, 40);
      final pts = _rect(10, 10)..['E'] = (10 * tan(a * geoDeg), 0);
      // A(0, 10), B(0, 0): ∠BAE = a → E = (10 tan a, 0)
      return numQ('정사각형 ABCD의 변 BC 위에 ∠BAE의 크기가 $a°가 되도록 점 E를 잡을 때, ∠AEC의 크기는?', 90 + a,
          '△ABE에서 ∠B = 90°이고 ∠AEC는 그 외각이라 90° + $a° = ${90 + a}°',
          figure: geoFig(pts, poly: 'ABCD', seg: const ['AE'], right: const ['ABC'], ang: [('BAE', '$a°'), ('AEC', '?')]));
    }
    final a = 2 * rnd(r, 28, 62);
    final s = geoShape(a, 5, 8);
    final pts = _para(180 - a, 12, s)..['E'] = (12.0 - s, 0);
    return numQ('평행사변형 ABCD에서 ∠A = $a°이고 ∠D의 이등분선이 변 BC와 만나는 점을 E라 할 때, ∠DEC의 크기는?', (180 - a) ~/ 2,
        '∠ADC = ∠B = ${180 - a}°, ∠ADE = ${(180 - a) ~/ 2}°. AD // BC라서 ∠DEC = ∠ADE(엇각) = ${(180 - a) ~/ 2}°',
        figure: geoFig(pts, poly: 'ABCD', seg: const ['DE'], ang: [('DAB', '$a°'), ('DEC', '?')]));
  },
  twoStep: (r, i) {
    while (true) {
      if (i.isEven) {
        final m = rnd(r, 1, 4), n = rnd(r, 1, 4), k = rnd(r, 2, 8);
        if (m == n) continue;
        final s = 2 * (m + n) * k;
        final pts = _para(geoShape(s, 55, 75), 2.0 * (m + n), 6)..['E'] = (2.0 * m, 0);
        return numQ('넓이가 $s cm²인 평행사변형 ABCD의 변 BC 위에 BE와 EC의 길이의 비가 $m : $n${_ig(n)} 되도록 점 E를 잡을 때, △ABE의 넓이는 몇 cm²일까요?', m * k,
            '△ABC = 평행사변형의 절반 = ${s ~/ 2} cm². △ABE는 △ABC와 높이가 같고 밑변이 {$m/${m + n}}배라서 ${s ~/ 2} × {$m/${m + n}} = ${m * k} (cm²)',
                            figure: geoFig(pts, poly: 'ABCD', seg: const ['AE'], dot: const ['E']))
            .withSolution(geoFig(pts, poly: 'ABCD', seg: const ['AE', 'AC'], dot: const ['E']));
      }
      final p = rnd(r, 3, 10), q = rnd(r, 6, 16), h = rnd(r, 3, 10);
      if (q <= p || q * h % 2 != 0) continue;
      return numQ('AD // BC인 사다리꼴 ABCD에서 AD = $p cm, BC = $q cm이고 높이가 $h cm일 때, △DBC의 넓이는 몇 cm²일까요?', q * h ~/ 2,
          '△DBC는 밑변 BC = $q cm, 높이는 사다리꼴의 높이 $h cm예요. $q × $h ÷ 2 = ${q * h ~/ 2} (cm²)',
          figure: geoFig(_trap(q, h, (q - p) / 2, p), poly: 'ABCD', seg: const ['BD'], side: [('AD', '$p cm'), ('BC', '$q cm')]));
    }
  },
  speed: (r, i) {
    if (i.isEven) {
      int a;
      do {
        a = rnd(r, 50, 130);
      } while (a == 90);
      return numQ('평행사변형 ABCD에서 ∠A = $a°일 때, ∠B의 크기는?', 180 - a, '180° − $a° = ${180 - a}°');
    }
    while (true) {
      final p = rnd(r, 4, 16), q = rnd(r, 4, 16);
      if (p == q || p * q % 2 != 0) continue;
      return numQ('두 대각선의 길이가 각각 $p cm, $q cm인 마름모의 넓이는 몇 cm²일까요?', p * q ~/ 2, '$p × $q ÷ 2 = ${p * q ~/ 2}');
    }
  },
);

final ElemUnit unitM2Quad = ElemUnit(
  id: 'm2-quad',
  grade: 8,
  term: 2,
  title: '사각형의 성질',
  achievementCodes: const ['9수03-11'],
  trees: [_m2Quad1, _m2Quad2, _m2Quad3, _m2Quad4],
  applied: _m2QuadApplied,
);
