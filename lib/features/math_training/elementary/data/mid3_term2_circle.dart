/// 중3 2학기 — 원의 성질(원의 중심과 현, 원의 접선, 원주각, 심화: 원에 내접하는 사각형 · 접선과 현이 이루는 각) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-circle.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수03-18] · [9수03-19]. 원과 비례에 관한 성질(방멱 등)은 다루지 않는다.
/// 원에 내접하는 사각형 · 접선과 현이 이루는 각은 2022 개정에서 빠진 내용이라 04 트리를 「심화」로 둔다.
/// 그림은 실제 좌표(중심 O 는 원점)로 만들고, 표시한 각 · 길이는 테스트가 직접 잰다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_geo3_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

/// 모든 점을 원점(중심 O) 둘레로 [deg]도 돌린다.
Map<String, GeoPt> _turn(Map<String, GeoPt> pts, num deg) => {for (final e in pts.entries) e.key: gRot(e.value, deg)};

/// 글에서 정한 돌림 각(0 · 30 · … · 330).
int _spin(String text) => textSeed(text) % 12 * 30;

/// 원 그림: 중심 O(점 찍기) · 반지름 [r] 의 원과 표시들.
ElemGeoFigure _cfig(Map<String, GeoPt> pts, num r,
        {List<String> seg = const [],
        List<String> dash = const [],
        List<(String, int)> tick = const [],
        List<(String, String)> side = const [],
        List<(String, String)> ang = const [],
        List<String> right = const [],
        String poly = '',
        bool center = true}) =>
    geoFig(pts, poly: poly, seg: seg, dash: dash, tick: tick, side: side, ang: ang, right: right, circle: [('O', r.toDouble())], dot: [if (center) 'O']);

/// 반지름 r, 중심에서 현까지 거리 d, 현의 절반 h 인 그림(현 AB, 수선의 발 M).
ElemGeoFigure _chordFig(num r, num d, num h, String text, {required List<(String, String)> side}) {
  final pts = _turn({'O': (0, 0), 'A': (-h.toDouble(), -d.toDouble()), 'B': (h.toDouble(), -d.toDouble()), 'M': (0, -d.toDouble())}, _spin(text));
  return _cfig(pts, r, seg: const ['AB', 'OA', 'OM'], right: const ['OMB'], side: side);
}

/// 문제용 현 그림: 글에 없는 수선의 발은 이름표 없이(m) 두고, 반지름은 현의 끝이 아닌 다른 점 r 까지 그어 [radius] 로 적는다.
/// 현의 끝 A 까지 그은 반지름 OA 는 직각삼각형 OAM 을 만드는 풀이 단서라 해설 그림([_chordFig])에만 둔다.
ElemGeoFigure _chordQ(num r, num d, num h, String text, {required String chord, required String dist, required String radius}) {
  final pts = _turn({'O': (0, 0), 'A': (-h.toDouble(), -d.toDouble()), 'B': (h.toDouble(), -d.toDouble()), 'm': (0, -d.toDouble()), 'r': (-d.toDouble(), h.toDouble())}, _spin(text));
  return _cfig(pts, r, seg: const ['AB', 'Om', 'Or'], right: const ['OmB'], side: [('AB', chord), ('Om', dist), ('Or', radius)]);
}

/// 세 수 (d, h, r): d^{2} + h^{2} = r^{2}.
(int, int, int) _dhr(Random r, {int maxR = 30}) {
  while (true) {
    final (a, b, c) = pyTriples[r.nextInt(4)];
    final k = rnd(r, 1, 3);
    if (c * k > maxR) continue;
    return r.nextBool() ? (a * k, b * k, c * k) : (b * k, a * k, c * k);
  }
}

/// 원 위의 점 [deg]° (반지름 [r]).
GeoPt _on(num r, num deg) => onCircle(r, deg);

// ───────────────────────── 01 원의 중심과 현 ─────────────────────────

/// 이등변삼각형 ABC(AB = AC)가 원 O 에 내접: 꼭지각 A = [a]°. 중심에서 AB · AC 까지의 거리 OM = ON.
ElemGeoFigure _isoInCircle(int a, String text, {required List<(String, String)> ang}) {
  const r = 5.0;
  final pts = <String, GeoPt>{
    'O': (0, 0),
    'A': _on(r, 90),
    'B': _on(r, -90 - a),
    'C': _on(r, -90 + a),
  };
  pts['M'] = gMid(pts['A']!, pts['B']!);
  pts['N'] = gMid(pts['A']!, pts['C']!);
  return _cfig(_turn(pts, _spin(text)), r,
      poly: 'ABC', seg: const ['OM', 'ON'], right: const ['OMA', 'ONA'], tick: const [('OM', 1), ('ON', 1)], ang: ang);
}

final ElemTree _m3Ci1 = manuscriptTree(
  id: '중3-원의성질-01',
  title: '원의 중심과 현',
  codes: const ['9수03-18'],
  summary: '원의 중심에서 현에 내린 수선은 그 현을 이등분해요. 원의 중심을 찾으려면 서로 평행하지 않은 두 현의 수직이등분선이 만나는 점을 구해요. '
      '한 원에서 중심으로부터 같은 거리에 있는 두 현의 길이는 같고, 길이가 같은 두 현은 중심으로부터 같은 거리에 있어요.',
  legacy: const ['M-GEO-47', 'M-GEO-79'],
  stages: [
    stage('중3-원의성질-01', 'compute', _c, '현의 길이 · 반지름 · 거리', 20, 'M3-CIR-01-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final (d, h, rr) = _dhr(r);
            final pr = '원 O에서 현 AB에 내린 수선의 발이 M이고 OA = $rr cm, OM = $d cm일 때, AB의 길이는 몇 cm일까요?';
            return numQ(pr, 2 * h, 'OM ⊥ AB이니까 AM = BM이에요. AM^{2} = $rr^{2} − $d^{2} = ${h * h}, AM = ${yo('$h')}. AB = 2 × $h = ${2 * h}',
                figure: _chordFig(rr, d, h, pr, side: [('OA', cm(rr)), ('OM', cm(d)), ('AB', '?')]));
          case 1:
            final (d, h, rr) = _dhr(r);
            final pr = '원 O에서 길이가 ${2 * h} cm인 현 AB와 중심 O 사이의 거리가 $d cm일 때, 원 O의 반지름의 길이는 몇 cm일까요?';
            return numQ(pr, rr, '중심에서 현에 내린 수선은 현을 이등분하니까 AM = ${yo('$h')}. OA^{2} = $h^{2} + $d^{2} = ${rr * rr}, OA = $rr',
                figure: _chordQ(rr, d, h, pr, chord: cm(2 * h), dist: cm(d), radius: '?'))
                .withSolution(_chordFig(rr, d, h, pr, side: [('AM', cm(h)), ('OM', cm(d)), ('OA', cm(rr))]));
          case 2:
            final (d, h, rr) = _dhr(r);
            final pr = '반지름의 길이가 $rr cm인 원 O에서 길이가 ${2 * h} cm인 현 AB와 중심 O 사이의 거리는 몇 cm일까요?';
            return numQ(pr, d, 'AM = ${2 * h} ÷ 2 = ${yo('$h')}. OM^{2} = $rr^{2} − $h^{2} = ${d * d}, OM = $d',
                figure: _chordQ(rr, d, h, pr, chord: cm(2 * h), dist: '?', radius: cm(rr)))
                .withSolution(_chordFig(rr, d, h, pr, side: [('OA', cm(rr)), ('AM', cm(h)), ('OM', cm(d))]));
          default:
            // 중심에서 같은 거리의 두 현은 길이가 같다 → 이등변삼각형.
            final a = rnd(r, 10, 40) * 2;
            final b = (180 - a) ~/ 2;
            if (i % 8 < 4) {
              final pr = '△ABC가 원 O에 내접하고 OM ⊥ AB, ON ⊥ AC, OM = ON이에요. ∠A = $a°일 때, ∠B의 크기는 몇 도일까요?';
              return numQ(pr, b, 'OM = ON이니까 AB = AC, △ABC는 이등변삼각형이에요. ∠B = (180° − $a°) ÷ 2 = $b°',
                  figure: _isoInCircle(a, pr, ang: [('BAC', '$a°'), ('ABC', 'x')]));
            }
            final pr = '△ABC가 원 O에 내접하고 OM ⊥ AB, ON ⊥ AC, OM = ON이에요. ∠B = $b°일 때, ∠A의 크기는 몇 도일까요?';
            return numQ(pr, a, 'OM = ON이니까 AB = AC이고 ∠C = ∠B = $b°예요. ∠A = 180° − $b° × 2 = $a°',
                figure: _isoInCircle(a, pr, ang: [('ABC', '$b°'), ('BAC', 'x')]));
        }
      }
    }),
    stage('중3-원의성질-01', 'compute2', _c, '근호가 나오는 현 · 깨진 접시 · 두 현', 20, 'M3-CIR-01-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final rr = rnd(r, 2, 10), d = rnd(r, 1, rr - 1);
            final hh = rr * rr - d * d;
            if (isSq(hh)) continue;
            final (k, s) = simpRad(2, hh);
            final h = sqrt(hh);
            final pr = '원 O에서 현 AB에 내린 수선의 발이 M이고 OA = $rr cm, OM = $d cm일 때, AB의 길이는 몇 cm일까요?';
            final (k1, s1) = simpRad(1, hh);
            return strQ(pr, rad(k, s), 'AM^{2} = $rr^{2} − $d^{2} = ${yo('$hh')}. AM = ${k1 == 1 ? '√{$hh}' : '√{$hh} = ${rad(k1, s1)}'}이니까 AB = 2 × AM = ${rad(k, s)}',
                figure: _chordFig(rr, d, h, pr, side: [('OA', cm(rr)), ('OM', cm(d)), ('AB', '?')]));
          case 1:
            // 깨진 접시: 현 AB = c, 현의 가운데 M 에서 호까지 높이 h → 반지름 = ((c/2)^{2} + h^{2}) ÷ 2h.
            const plates = [(8, 2), (16, 4), (24, 8), (24, 6), (30, 9), (12, 2), (6, 1), (10, 1), (18, 3), (20, 4), (32, 8), (40, 10), (36, 6), (48, 18)];
            final (c, h) = plates[r.nextInt(plates.length)];
            final nm = (c ~/ 2) * (c ~/ 2) + h * h;
            if (nm % (2 * h) != 0) continue;
            final rr = nm ~/ (2 * h);
            final d = rr - h;
            final pr = '원 모양 접시의 깨진 조각에서 현 AB의 길이가 $c cm이고, AB의 수직이등분선이 호 AB와 만나는 점 C에 대하여 CM = $h cm예요. 이 접시의 반지름의 길이는 몇 cm일까요?';
            final pts = _turn({'O': (0, 0), 'A': (-c / 2, -d.toDouble()), 'B': (c / 2, -d.toDouble()), 'M': (0, -d.toDouble()), 'C': (0, -rr.toDouble())}, _spin(pr));
            return numQ(pr, rr,
                '현의 수직이등분선 CM은 원의 중심 O를 지나요. 반지름을 r라 하면 OM = r − $h, AM = ${yo('${c ~/ 2}')}. r^{2} = (r − $h)^{2} + ${c ~/ 2}^{2}을 풀면 r = $rr',
                figure: geoFig({for (final e in pts.entries) e.key == 'O' ? 'o' : e.key: e.value}, seg: const ['AB', 'CM'], right: const ['CMB'], tick: const [('AM', 1), ('MB', 1)], side: [('AB', cm(c)), ('CM', cm(h))], circle: [('o', rr.toDouble())]))
                .withSolution(_cfig(pts, rr, seg: const ['AB', 'OA'], dash: const ['OC'], right: const ['OMB'], side: [('AB', cm(c)), ('CM', cm(h))]));
          case 2:
            // 같은 원의 두 현 AB, CD 와 중심 거리 OM, ON.
            const rs = {5: [(3, 4), (4, 3)], 10: [(6, 8), (8, 6)], 13: [(5, 12), (12, 5)], 15: [(9, 12), (12, 9)], 17: [(8, 15), (15, 8)], 25: [(7, 24), (24, 7), (15, 20), (20, 15)]};
            final rr = rs.keys.elementAt(r.nextInt(rs.length));
            final ps = rs[rr]!;
            final (d1, h1) = ps[r.nextInt(ps.length)];
            final (d2, h2) = ps[r.nextInt(ps.length)];
            if (d1 == d2) continue;
            final pr = '원 O에서 길이가 ${2 * h1} cm인 현 AB와 중심 사이의 거리 OM이 $d1 cm예요. 같은 원에서 길이가 ${2 * h2} cm인 현 CD와 중심 사이의 거리 ON은 몇 cm일까요?';
            final pts = _turn({
              'O': (0, 0),
              'A': (-h1.toDouble(), -d1.toDouble()), 'B': (h1.toDouble(), -d1.toDouble()), 'M': (0, -d1.toDouble()),
              'C': gRot((-h2.toDouble(), -d2.toDouble()), 150), 'D': gRot((h2.toDouble(), -d2.toDouble()), 150), 'N': gRot((0, -d2.toDouble()), 150),
            }, _spin(pr));
            return numQ(pr, d2,
                '반지름을 먼저 구해요. OA^{2} = $h1^{2} + $d1^{2} = ${rr * rr}, 반지름은 $rr. CN = $h2이니까 ON^{2} = $rr^{2} − $h2^{2} = ${d2 * d2}, ON = $d2',
                figure: _cfig(pts, rr, seg: const ['AB', 'CD', 'OM', 'ON'], right: const ['OMB', 'OND'], side: [('AB', cm(2 * h1)), ('OM', cm(d1)), ('CD', cm(2 * h2)), ('ON', '?')]))
                .withSolution(_cfig(pts, rr, seg: const ['AB', 'CD', 'OA', 'OM', 'ON'], right: const ['OMB', 'OND'], side: [('AB', cm(2 * h1)), ('OM', cm(d1)), ('CD', cm(2 * h2)), ('ON', '?')]));
          default:
            // 같은 거리 → 같은 길이: AB = CD, 길이 구하기.
            final (d, h, rr) = _dhr(r);
            final pr = '원 O에서 두 현 AB, CD까지의 거리가 OM = ON = $d cm이고 반지름의 길이가 $rr cm일 때, CD의 길이는 몇 cm일까요?';
            final pts = _turn({
              'O': (0, 0),
              'A': (-h.toDouble(), -d.toDouble()), 'B': (h.toDouble(), -d.toDouble()), 'M': (0, -d.toDouble()),
              'C': gRot((-h.toDouble(), -d.toDouble()), 140), 'D': gRot((h.toDouble(), -d.toDouble()), 140), 'N': gRot((0, -d.toDouble()), 140),
              'r': gPolar(rr, 160),
            }, _spin(pr));
            return numQ(pr, 2 * h,
                'OM = ON이니까 AB = CD예요. AM^{2} = $rr^{2} − $d^{2} = ${h * h}, AM = $h이니까 CD = AB = ${2 * h}',
                figure: _cfig(pts, rr, seg: const ['AB', 'CD', 'OM', 'ON', 'Or'], right: const ['OMB', 'OND'], tick: const [('OM', 1), ('ON', 1)], side: [('Or', cm(rr)), ('CD', '?')]))
                .withSolution(_cfig({...pts}..remove('r'), rr, seg: const ['AB', 'CD', 'OA', 'OM', 'ON'], right: const ['OMB', 'OND'], tick: const [('OM', 1), ('ON', 1)], side: [('OA', cm(rr)), ('CD', '?')]));
        }
      }
    }),
  ],
);

// ───────────────────────── 02 원의 접선 ─────────────────────────

/// 원 밖의 점 P 에서 그은 접선의 접점 A(· B). |OP| = [d], 반지름 [r].
Map<String, GeoPt> _tanPts(num r, num d, {bool both = true}) {
  final ax = r * r / d, ay = r * sqrt(d * d - r * r) / d;
  return {'O': (0, 0), 'P': (d.toDouble(), 0), 'A': (ax, ay), if (both) 'B': (ax, -ay)};
}

/// 두 접선이 이루는 각 ∠APB = [theta]° 가 되도록 OP 를 정한다(반지름 5).
Map<String, GeoPt> _tanAngle(int theta) => _tanPts(5, 5 / sin(theta / 2 * pi / 180));

/// 세 변 a = BC, b = CA, c = AB 인 삼각형과 내접원(중심 I), 접점 D(AB) · E(BC) · F(CA).
(Map<String, GeoPt>, double) _incircle(int a, int b, int c) {
  final pA = gApexBySides(a, b, c);
  final pts = <String, GeoPt>{'A': pA, 'B': (0, 0), 'C': (a.toDouble(), 0)};
  final p = (a + b + c).toDouble();
  final i = ((a * pA.$1 + c * a) / p, (a * pA.$2) / p);
  final s = p / 2;
  final area = sqrt(s * (s - a) * (s - b) * (s - c));
  pts['I'] = i;
  pts['D'] = gLerp(pts['A']!, pts['B']!, (s - a) / c);
  pts['E'] = gLerp(pts['B']!, pts['C']!, (s - b) / a);
  pts['F'] = gLerp(pts['C']!, pts['A']!, (s - c) / b);
  return (pts, area / s);
}

/// 원에 외접하는 사각형 ABCD: 꼭짓점에서 그은 접선의 길이 [t] (A · B · C · D 순). 반지름은 Σ atan(t/r) = π 로 정한다.
Map<String, GeoPt> _tangQuad(List<int> t) {
  var lo = 0.01, hi = 100.0;
  for (var k = 0; k < 80; k++) {
    final m = (lo + hi) / 2;
    final sum = t.fold(0.0, (a, x) => a + atan(x / m));
    if (sum > pi) {
      lo = m;
    } else {
      hi = m;
    }
  }
  final r = (lo + hi) / 2;
  final pts = <String, GeoPt>{'O': (0, 0)};
  const names = ['A', 'B', 'C', 'D'];
  // 꼭짓점과 그 옆 접점 사이의 중심각은 atan(t/r): 이웃한 두 꼭짓점의 방향은 atan(t1/r) + atan(t2/r) 만큼 벌어진다.
  var ang = 200.0;
  for (var k = 0; k < 4; k++) {
    if (k > 0) ang += (atan(t[k - 1] / r) + atan(t[k] / r)) * 180 / pi;
    pts[names[k]] = gPolar(sqrt(r * r + t[k] * t[k]), ang);
  }
  pts['_r'] = (r, 0);
  return pts;
}

final ElemTree _m3Ci2 = manuscriptTree(
  id: '중3-원의성질-02',
  title: '원의 접선',
  codes: const ['9수03-18'],
  summary: '원의 접선은 그 접점을 지나는 반지름에 수직이에요. 원 밖의 한 점에서 그은 두 접선의 길이는 같아요. '
      '이 성질로 접선의 길이, 두 접선이 이루는 각, 삼각형의 내접원과 원에 외접하는 사각형의 변의 길이를 구해요.',
  legacy: const ['M-GEO-48', 'M-GEO-51'],
  stages: [
    stage('중3-원의성질-02', 'compute', _c, '접선의 길이 · 두 접선이 이루는 각', 20, 'M3-CIR-02-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final (rr, t, d) = _dhr(r);
            final pr = '점 P에서 원 O에 그은 접선의 접점이 A이고 OA = $rr cm, OP = $d cm일 때, PA의 길이는 몇 cm일까요?';
            final pts = _turn(_tanPts(rr, d, both: false), _spin(pr));
            return numQ(pr, t, '접선은 접점을 지나는 반지름에 수직이니까 ∠OAP = 90°. PA^{2} = $d^{2} − $rr^{2} = ${t * t}, PA = $t',
                figure: _cfig(pts, rr, seg: const ['OA', 'OP', 'PA'], side: [('OA', cm(rr)), ('OP', cm(d)), ('PA', '?')]))
                .withSolution(_cfig(pts, rr, seg: const ['OA', 'OP', 'PA'], right: const ['OAP'], side: [('OA', cm(rr)), ('OP', cm(d)), ('PA', '?')]));
          case 1:
            final th = rnd(r, 4, 14) * 10;
            if (th == 90) continue; // ∠AOB = ∠APB = 90°이면 답이 그림의 각과 같아져요
            final pr = '점 P에서 원 O에 그은 두 접선의 접점이 A, B이고 ∠APB = $th°일 때, ∠AOB의 크기는 몇 도일까요?';
            final pts = _turn(_tanAngle(th), _spin(pr));
            return numQ(pr, 180 - th, '∠OAP = ∠OBP = 90°이니까 사각형 AOBP에서 ∠AOB = 360° − 90° − 90° − $th° = ${180 - th}°',
                figure: _cfig(pts, 5, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('APB', '$th°'), ('AOB', 'x')]))
                .withSolution(_cfig(pts, 5, seg: const ['OA', 'OB', 'PA', 'PB'], right: const ['OAP', 'OBP'], ang: [('APB', '$th°'), ('AOB', 'x')]));
          case 2:
            final th = rnd(r, 2, 7) * 20;
            final b = (180 - th) ~/ 2;
            final pr = '점 P에서 원 O에 그은 두 접선의 접점이 A, B이고 ∠APB = $th°일 때, ∠PAB의 크기는 몇 도일까요?';
            final pts = _turn(_tanAngle(th), _spin(pr));
            return numQ(pr, b, 'PA = PB이니까 △PAB는 이등변삼각형이에요. ∠PAB = (180° − $th°) ÷ 2 = $b°',
                figure: _cfig(pts, 5, seg: const ['PA', 'PB', 'AB'], ang: [('APB', '$th°'), ('PAB', 'x')]))
                .withSolution(_cfig(pts, 5, seg: const ['OA', 'OB', 'PA', 'PB', 'AB'], right: const ['OAP', 'OBP'], tick: const [('PA', 1), ('PB', 1)], ang: [('APB', '$th°'), ('PAB', 'x')]));
          default:
            final a = rnd(r, 5, 14), b = rnd(r, 5, 14), c = rnd(r, 5, 14);
            if ((a + b + c).isOdd || b + c - a < 4 || a + c - b < 4 || a + b - c < 4 || a == b) continue;
            final ad = (b + c - a) ~/ 2;
            if (ad == a || ad == b || ad == c) continue; // 답이 그림의 변 표시와 같으면 다시
            final pr = '△ABC의 내접원이 세 변 AB, BC, CA와 각각 점 D, E, F에서 접하고 AB = $c cm, BC = $a cm, CA = $b cm일 때, AD의 길이는 몇 cm일까요?';
            final (pts, ir) = _incircle(a, b, c);
            final f = geoFig(pts, poly: 'ABC', side: [('AB', cm(c)), ('BC', cm(a)), ('CA', cm(b))], circle: [('I', ir)], dot: const ['D', 'E', 'F']);
            return numQ(pr, ad,
                'AD = AF = x로 놓으면 BD = BE = $c − x, CF = CE = $b − x예요. BC = ($c − x) + ($b − x) = $a이니까 x = $ad',
                figure: f);
        }
      }
    }),
    stage('중3-원의성질-02', 'compute2', _c, '외접사각형 · 근호 접선 · 내접원의 반지름', 20, 'M3-CIR-02-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final t0 = [for (var k = 0; k < 4; k++) rnd(r, 2, 9)];
            final ab = t0[0] + t0[1], bc = t0[1] + t0[2], cd = t0[2] + t0[3], da = t0[3] + t0[0];
            // 답 AD 가 그림의 다른 변 길이 표시와 같으면 안 된다.
            if (da == ab || da == bc || da == cd) continue;
            final pr = '사각형 ABCD가 원 O에 외접하고 AB = $ab cm, BC = $bc cm, CD = $cd cm일 때, AD의 길이는 몇 cm일까요?';
            // 그림은 글로 정한다: 접선의 길이 t1 을 가능한 범위에서 글의 수로 고른다.
            final cands = [for (var x = 2; x <= ab - 2; x++) if (bc - x >= 2 && cd - (bc - x) >= 2) x];
            final t1 = cands[textSeed(pr) % cands.length];
            final t = [ab - t1, t1, bc - t1, cd - bc + t1];
            final pts = _tangQuad(t)..remove('_r');
            final rr = gDist((0, 0), gLerp(pts['A']!, pts['B']!, t[0] / ab));
            return numQ(pr, da, '원 밖의 한 점에서 그은 두 접선의 길이는 같으니까 AB + CD = AD + BC예요. AD = $ab + $cd − $bc = $da',
                figure: _cfig(_turn(pts, _spin(pr)), rr, poly: 'ABCD', side: [('AB', cm(ab)), ('BC', cm(bc)), ('CD', cm(cd)), ('DA', '?')], center: true));
          case 1:
            final rr = rnd(r, 2, 9), d = rnd(r, rr + 1, rr + 8);
            final tt = d * d - rr * rr;
            if (isSq(tt)) continue;
            final (k, s) = simpRad(1, tt);
            final pr = '점 P에서 원 O에 그은 접선의 접점이 A이고 반지름의 길이가 $rr cm, OP = $d cm일 때, PA의 길이는 몇 cm일까요?';
            final pts = _turn(_tanPts(rr, d, both: false), _spin(pr));
            final rq = <String, GeoPt>{...pts, 'r': gRot(pts['A']!, 135)};
            return strQ(pr, rad(k, s), '∠OAP = 90°이니까 PA^{2} = $d^{2} − $rr^{2} = ${yo('$tt')}. PA = ${rad(k, s)}',
                figure: _cfig(rq, rr, seg: const ['Or', 'OP', 'PA'], side: [('Or', cm(rr)), ('OP', cm(d)), ('PA', '?')]))
                .withSolution(_cfig(pts, rr, seg: const ['OA', 'OP', 'PA'], right: const ['OAP'], side: [('OA', cm(rr)), ('OP', cm(d)), ('PA', '?')]));
          case 2:
            final g = rnd(r, 4, 14) * 10;
            final pr = '점 P에서 원 O에 그은 두 접선의 접점이 A, B이고 ∠AOB = $g°일 때, ∠APB의 크기는 몇 도일까요?';
            final pts = _turn(_tanAngle(180 - g), _spin(pr));
            return numQ(pr, 180 - g, '∠OAP = ∠OBP = 90°이니까 ∠APB = 180° − $g° = ${180 - g}°',
                figure: _cfig(pts, 5, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('AOB', '$g°'), ('APB', 'x')]))
                .withSolution(_cfig(pts, 5, seg: const ['OA', 'OB', 'PA', 'PB'], right: const ['OAP', 'OBP'], ang: [('AOB', '$g°'), ('APB', 'x')]));
          default:
            final (p0, q0, h0) = pyTriples[r.nextInt(pyTriples.length)];
            final k = rnd(r, 1, 3);
            final p = p0 * k, q = q0 * k, h = h0 * k;
            if (h > 40) continue;
            final ir = (p + q - h) ~/ 2;
            final pr = '∠C = 90°인 직각삼각형 ABC에서 BC = $p cm, CA = $q cm, AB = $h cm일 때, 내접원의 반지름의 길이는 몇 cm일까요?';
            final (pts, rIn) = _incircle(p, q, h);
            return numQ(pr, ir,
                '내접원의 반지름을 r라 하면 C에서 그은 두 접선의 길이가 r예요. AB = ($p − r) + ($q − r) = $h이니까 r = ${yo('$ir')}',
                figure: geoUsed(geoFig(pts, poly: 'ABC', right: const ['BCA'], side: [('BC', cm(p)), ('CA', cm(q)), ('AB', cm(h))], circle: [('I', rIn)])));
        }
      }
    }),
  ],
);

// ───────────────────────── 03 원주각 ─────────────────────────

const double _cR = 5;

/// 아래쪽 작은 호 AB 의 중심각이 [th]° 가 되게 A · B 를 두고, P 는 큰 호(또는 [minor] 이면 작은 호) 위에 둔다.
Map<String, GeoPt> _arcAB(int th, String text, {bool minor = false}) {
  final off = textSeed(text) % 5 - 2;
  return _turn({
    'O': (0, 0),
    'A': _on(_cR, 270 - th / 2),
    'B': _on(_cR, 270 + th / 2),
    'P': minor ? _on(_cR, 270 + off * th / 12) : _on(_cR, 90 + off * 15),
  }, _spin(text));
}

ElemProblem _ci3a(Random r, int i) {
  while (true) {
    switch (i % 4) {
      case 0:
        final th = rnd(r, 20, 80) * 2;
        if (i % 8 < 4) {
          final pr = '원 O에서 ∠AOB = $th°일 때, 호 AB에 대한 원주각 ∠APB의 크기는 몇 도일까요?';
          return numQ(pr, th ~/ 2, '원주각의 크기는 같은 호에 대한 중심각의 크기의 {1/2}이에요. ∠APB = $th° ÷ 2 = ${th ~/ 2}°',
              figure: _cfig(_arcAB(th, pr), _cR, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('AOB', '$th°'), ('APB', 'x')]));
        }
        final pr = '원 O에서 호 AB에 대한 원주각 ∠APB = ${th ~/ 2}°일 때, 중심각 ∠AOB의 크기는 몇 도일까요?';
        return numQ(pr, th, '중심각의 크기는 원주각의 크기의 2배예요. ∠AOB = ${th ~/ 2}° × 2 = $th°',
            figure: _cfig(_arcAB(th, pr), _cR, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('APB', '${th ~/ 2}°'), ('AOB', 'x')]));
      case 1:
        final a = rnd(r, 15, 60);
        if (i % 8 < 4) {
          final pr = '원 O에서 두 점 P, Q가 호 AB가 아닌 쪽의 원 위에 있고 ∠APB = $a°일 때, ∠AQB의 크기는 몇 도일까요?';
          final pts = _turn({'O': (0, 0), 'A': _on(_cR, 270 - a), 'B': _on(_cR, 270 + a), 'P': _on(_cR, 140), 'Q': _on(_cR, 50)}, _spin(pr));
          return numQ(pr, a, '한 호에 대한 원주각의 크기는 모두 같아요. ∠AQB = ∠APB = $a°',
              figure: _cfig(pts, _cR, seg: const ['PA', 'PB', 'QA', 'QB'], ang: [('APB', '$a°'), ('AQB', 'x')]));
        }
        final b = rnd(r, 15, 50);
        if (a + b > 100) continue;
        final pr = '원 위의 다섯 점 A, B, C, P, Q에서 ∠APB = $a°, ∠BPC = $b°일 때, ∠AQC의 크기는 몇 도일까요?';
        final pts = _turn({'O': (0, 0), 'A': _on(_cR, 270 - a - b), 'B': _on(_cR, 270 + a - b), 'C': _on(_cR, 270 + a + b), 'P': _on(_cR, 130), 'Q': _on(_cR, 60)}, _spin(pr));
        return numQ(pr, a + b, '∠AQC는 호 AC에 대한 원주각이고 ∠APC = $a° + $b° = ${a + b}°와 같은 호에 대한 원주각이에요. ∠AQC = ${a + b}°',
            figure: _cfig(pts, _cR, seg: const ['PA', 'PB', 'PC', 'QA', 'QC'], ang: [('APB', '$a°'), ('BPC', '$b°'), ('AQC', 'x')], center: false));
      case 2:
        final a = rnd(r, 15, 75);
        final pr = '선분 AB가 원 O의 지름이고 점 P가 원 위에 있어요. ∠PAB = $a°일 때, ∠PBA의 크기는 몇 도일까요?';
        final pts = _turn({'O': (0, 0), 'A': (-_cR, 0), 'B': (_cR, 0), 'P': _on(_cR, 2 * a)}, _spin(pr));
        return numQ(pr, 90 - a, '반원에 대한 원주각은 90°이니까 ∠APB = 90°예요. ∠PBA = 180° − 90° − $a° = ${90 - a}°',
            figure: _cfig(pts, _cR, poly: 'APB', seg: const ['AB'], ang: [('PAB', '$a°'), ('PBA', 'x')]))
            .withSolution(_cfig(pts, _cR, poly: 'APB', seg: const ['AB'], right: const ['APB'], ang: [('PAB', '$a°'), ('PBA', 'x')]));
      default:
        final a = rnd(r, 2, 12) * 5, b = rnd(r, 2, 12) * 5, l = rnd(r, 2, 12);
        if (a == b || a + b > 130 || (l * b) % a != 0 || l * b ~/ a > 60) continue;
        final pr = '한 원에서 호 AB에 대한 원주각 ∠APB = $a°이고 호 AB의 길이가 $l cm예요. 원주각 ∠CQD = $b°인 호 CD의 길이는 몇 cm일까요?';
        final pts = _turn({
          'O': (0, 0),
          'A': _on(_cR, 200), 'B': _on(_cR, 200 + 2 * a),
          'C': _on(_cR, 220 + 2 * a), 'D': _on(_cR, 220 + 2 * a + 2 * b),
          'P': _on(_cR, 140), 'Q': _on(_cR, 160),
        }, _spin(pr));
        return numQ(pr, l * b ~/ a, '한 원에서 호의 길이는 그 호에 대한 원주각의 크기에 정비례해요. $a° : $b° = $l : x이니까 x = ${l * b ~/ a}',
            figure: _cfig(pts, _cR, seg: const ['PA', 'PB', 'QC', 'QD'], ang: [('APB', '$a°'), ('CQD', '$b°')], center: false));
    }
  }
}

ElemProblem _ci3b(Random r, int i) {
  while (true) {
    switch (i % 4) {
      case 0:
        final th = rnd(r, 40, 80) * 2;
        final pr = '원 O에서 ∠AOB = $th°이고 점 P가 작은 호 AB 위에 있을 때, ∠APB의 크기는 몇 도일까요?';
        return numQ(pr, 180 - th ~/ 2,
            '∠APB는 큰 호 AB에 대한 원주각이에요. 큰 호에 대한 중심각은 360° − $th° = ${360 - th}°이니까 ∠APB = ${360 - th}° ÷ 2 = ${180 - th ~/ 2}°',
            figure: _cfig(_arcAB(th, pr, minor: true), _cR, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('AOB', '$th°'), ('APB', 'x')]));
      case 1:
        // 네 점 A, B, C, D (시계 반대 방향), 현 AC 와 BD 의 교점 P.
        final a = rnd(r, 15, 55), b = rnd(r, 15, 55);
        if (2 * a + 2 * b > 250) continue;
        final pr = '원 위의 네 점 A, B, C, D에서 두 현 AC, BD의 교점을 P라 해요. ∠BDC = $a°, ∠ABD = $b°일 때, ∠BPC의 크기는 몇 도일까요?';
        // 호 AB 의 중심각 u 는 글로 정한다(남는 호 CD 도 40° 이상).
        final u = 60 + textSeed(pr) % ((320 - 2 * a - 2 * b - 60) ~/ 10 + 1) * 10;
        final pA = _on(_cR, 180), pB = _on(_cR, 180 + u), pC = _on(_cR, 180 + u + 2 * a), pD = _on(_cR, 180 - 2 * b);
        final pts = _turn({'O': (0, 0), 'A': pA, 'B': pB, 'C': pC, 'D': pD, 'P': gMeet(pA, gSub(pC, pA), pB, gSub(pD, pB))}, _spin(pr));
        return numQ(pr, a + b,
            '∠BAC와 ∠BDC는 호 BC에 대한 원주각이니까 ∠BAC = $a°예요. ∠BPC는 △ABP의 한 외각이니까 ∠BPC = $a° + $b° = ${a + b}°',
            figure: _cfig(pts, _cR, seg: const ['AB', 'CD', 'AC', 'BD'], ang: [('BDC', '$a°'), ('ABD', '$b°'), ('BPC', 'x')], center: false));
      case 2:
        final a = rnd(r, 15, 70);
        final pr = '선분 AB가 원 O의 지름이고 ∠CAB = $a°예요. 점 D가 호 AC를 포함하지 않는 쪽 원 위에 있을 때, ∠ADC의 크기는 몇 도일까요?';
        final pts = _turn({'O': (0, 0), 'A': (-_cR, 0), 'B': (_cR, 0), 'C': _on(_cR, 2 * a), 'D': _on(_cR, 290)}, _spin(pr));
        return numQ(pr, 90 - a,
            '∠ACB = 90°(반원에 대한 원주각)이니까 ∠ABC = 90° − $a° = ${90 - a}°. ∠ADC는 ∠ABC와 같은 호 AC에 대한 원주각이니까 ${90 - a}°',
            figure: _cfig(pts, _cR, seg: const ['AB', 'AC', 'AD', 'CD'], ang: [('CAB', '$a°'), ('ADC', 'x')]))
            .withSolution(_cfig(pts, _cR, seg: const ['AB', 'AC', 'BC', 'AD', 'CD'], right: const ['ACB'], ang: [('CAB', '$a°'), ('ADC', 'x')]));
      default:
        final p = rnd(r, 1, 6), q = rnd(r, 1, 6), s = rnd(r, 1, 6);
        final n = p + q + s;
        if ((180 * p) % n != 0 || {p, q, s}.length < 2 || p * 360 ~/ n > 170) continue;
        final x = 180 * p ~/ n;
        final pr = '△ABC의 세 꼭짓점이 원을 나누는 세 호의 길이의 비가 호 AB : 호 BC : 호 CA = $p : $q : $s일 때, ∠ACB의 크기는 몇 도일까요?';
        final aA = 90.0 + 180 * q / n; // 호 BC 의 가운데가 아래.
        final pA = _on(_cR, aA), pB = _on(_cR, aA + 360 * p / n), pC = _on(_cR, aA + 360 * (p + q) / n);
        return numQ(pr, x, '호 AB에 대한 중심각은 360° × {$p/$n} = ${360 * p ~/ n}°이고 원주각 ∠ACB는 그 절반인 $x°예요',
            figure: _cfig(_turn({'O': (0, 0), 'A': pA, 'B': pB, 'C': pC}, _spin(pr)), _cR, poly: 'ABC', ang: [('ACB', 'x')], center: false));
    }
  }
}

final ElemTree _m3Ci3 = manuscriptTree(
  id: '중3-원의성질-03',
  title: '원주각',
  codes: const ['9수03-19'],
  summary: '한 호에 대한 원주각의 크기는 그 호에 대한 중심각의 크기의 {1/2}이고, 한 호에 대한 원주각의 크기는 모두 같아요. '
      '반원에 대한 원주각은 90°이고, 한 원에서 호의 길이는 그 호에 대한 원주각의 크기에 정비례해요.',
  legacy: const ['M-GEO-49', 'M-GEO-26'],
  stages: [
    stage('중3-원의성질-03', 'compute', _c, '중심각과 원주각 · 반원 · 호의 길이', 20, 'M3-CIR-03-C', _ci3a),
    stage('중3-원의성질-03', 'compute2', _c, '작은 호 위의 점 · 두 현의 교점 · 호의 비', 20, 'M3-CIR-03-C2', _ci3b),
  ],
);

// ───────────────────────── 04 (심화) 원에 내접하는 사각형 · 접선과 현이 이루는 각 ─────────────────────────

/// 원에 내접하는 사각형 ABCD: ∠A = [a]° (호 BCD 의 중심각이 2a).
Map<String, GeoPt> _cyc(int a, String text) {
  final off = textSeed(text) % 5 - 2;
  final m = (a - 20).clamp(5, 60);
  final m2 = (160 - a).clamp(5, 60);
  return _turn({
    'O': (0, 0),
    'A': _on(_cR, 90 + off * m2 / 3),
    'B': _on(_cR, 270 - a),
    'C': _on(_cR, 270 - off * m / 3),
    'D': _on(_cR, 270 + a),
  }, _spin(text));
}

ElemProblem _ci4a(Random r, int i) {
  while (true) {
    switch (i % 4) {
      case 0:
        final a = rnd(r, 50, 130);
        if (a == 90) continue;
        final pr = '사각형 ABCD가 원에 내접하고 ∠A = $a°일 때, ∠C의 크기는 몇 도일까요?';
        return numQ(pr, 180 - a, '원에 내접하는 사각형에서 한 쌍의 대각의 크기의 합은 180°예요. ∠C = 180° − $a° = ${180 - a}°',
            figure: _cfig(_cyc(a, pr), _cR, poly: 'ABCD', ang: [('DAB', '$a°'), ('BCD', 'x')], center: false));
      case 1:
        final a = rnd(r, 50, 130);
        if (a == 90) continue;
        final pr = '사각형 ABCD가 원에 내접하고 변 BC의 연장선 위에 점 E가 있어요. ∠BAD = $a°일 때, ∠DCE의 크기는 몇 도일까요?';
        final pts = _cyc(a, pr);
        pts['E'] = gLerp(pts['B']!, pts['C']!, 1.6);
        return numQ(pr, a, '원에 내접하는 사각형의 한 외각의 크기는 그 내대각의 크기와 같아요. ∠DCE = ∠BAD = $a°',
            figure: _cfig(pts, _cR, poly: 'ABCD', seg: const ['CE'], ang: [('DAB', '$a°'), ('DCE', 'x')], center: false));
      case 2:
        final a = rnd(r, 15, 40) * 2;
        final pr = '사각형 ABCD가 원 O에 내접하고 ∠BOD = ${2 * a}°일 때, ∠BCD의 크기는 몇 도일까요? (∠BOD는 점 C 쪽의 중심각)';
        return numQ(pr, 180 - a, '∠BAD는 호 BCD에 대한 원주각이니까 ∠BAD = ${2 * a}° ÷ 2 = $a°. ∠BCD = 180° − $a° = ${180 - a}°',
            figure: _cfig(_cyc(a, pr), _cR, poly: 'ABCD', seg: const ['OB', 'OD'], ang: [('BOD', '${2 * a}°'), ('BCD', 'x')]));
      default:
        final p = rnd(r, 20, 70), q = rnd(r, 20, 70);
        if (p + q < 50 || p + q > 140 || p + q == 90) continue;
        final pr = '사각형 ABCD가 원에 내접하고 ∠BAC = $p°, ∠BCA = $q°일 때, ∠ADC의 크기는 몇 도일까요?';
        // ∠ADC = p + q: 호 ABC 의 중심각 2(p + q) 를 아래쪽에 둔다(A · C 가 양 끝, B 는 그 사이 · D 는 반대쪽).
        final s = p + q;
        final pts = _turn({
          'O': (0, 0),
          'A': _on(_cR, 270 - s),
          'C': _on(_cR, 270 + s),
          'B': _on(_cR, 270 - s + 2 * q),
          'D': _on(_cR, 90 + (textSeed(pr) % 3 - 1) * 15),
        }, _spin(pr));
        return numQ(pr, s, '△ABC에서 ∠ABC = 180° − $p° − $q° = ${180 - s}°이고 ∠ADC는 그 대각이니까 ∠ADC = 180° − ${180 - s}° = $s°',
            figure: _cfig(pts, _cR, poly: 'ABCD', seg: const ['AC'], ang: [('BAC', '$p°'), ('BCA', '$q°'), ('ADC', 'x')], center: false));
    }
  }
}

/// 접선 TT′ 대신 접선 위의 두 점 S(왼쪽) · T(오른쪽), 접점 A(아래), B 는 ∠BAT = [th]° 가 되게, C 는 큰 호 위.
Map<String, GeoPt> _tc(int th, String text, {int? phi}) => _turn({
      'O': (0, 0),
      'A': _on(_cR, 270),
      'S': (-_cR * 1.5, -_cR),
      'T': (_cR * 1.5, -_cR),
      'B': _on(_cR, 270 + 2 * th),
      'C': phi != null ? _on(_cR, 270 - 2 * phi) : _on(_cR, 90 + th + (textSeed(text) % 3 - 1) * 10),
    }, _spin(text));

ElemProblem _ci4b(Random r, int i) {
  while (true) {
    switch (i % 4) {
      case 0:
        final th = rnd(r, 25, 80);
        final pr = '직선 ST는 원의 접선이고 점 A는 접점이에요. ∠BAT = $th°일 때, ∠ACB의 크기는 몇 도일까요?';
        return numQ(pr, th, '접선과 현이 이루는 각의 크기는 그 각의 내부에 있는 호에 대한 원주각의 크기와 같아요. ∠ACB = ∠BAT = $th°',
            figure: _cfig(_tc(th, pr), _cR, poly: 'ABC', seg: const ['ST'], ang: [('BAT', '$th°'), ('ACB', 'x')], center: false));
      case 1:
        final th = rnd(r, 25, 80);
        final pr = '직선 ST는 원의 접선이고 점 A는 접점이에요. ∠ACB = $th°일 때, ∠BAT의 크기는 몇 도일까요?';
        return numQ(pr, th, '∠BAT는 그 각의 내부에 있는 호 AB에 대한 원주각 ∠ACB와 크기가 같아요. ∠BAT = $th°',
            figure: _cfig(_tc(th, pr), _cR, poly: 'ABC', seg: const ['ST'], ang: [('ACB', '$th°'), ('BAT', 'x')], center: false));
      case 2:
        final th = rnd(r, 30, 80), ph = rnd(r, 30, 80);
        if (th + ph > 150) continue;
        final pr = '직선 ST는 원의 접선이고 점 A는 접점이에요. ∠BAT = $th°, ∠ABC = $ph°일 때, ∠BAC의 크기는 몇 도일까요?';
        return numQ(pr, 180 - th - ph, '∠ACB = ∠BAT = $th°예요. △ABC에서 ∠BAC = 180° − $th° − $ph° = ${180 - th - ph}°',
            figure: _cfig(_tc(th, pr, phi: ph), _cR, poly: 'ABC', seg: const ['ST'], ang: [('BAT', '$th°'), ('ABC', '$ph°'), ('BAC', 'x')], center: false));
      default:
        final th = rnd(r, 20, 80);
        final pr = '직선 ST는 원 O의 접선이고 점 A는 접점이에요. ∠BAT = $th°일 때, ∠AOB의 크기는 몇 도일까요?';
        return numQ(pr, 2 * th, '∠BAT는 호 AB에 대한 원주각과 크기가 같아요. 중심각은 원주각의 2배이니까 ∠AOB = $th° × 2 = ${2 * th}°',
            figure: geoUsed(_cfig(_tc(th, pr), _cR, seg: const ['ST', 'AB', 'OA', 'OB'], ang: [('BAT', '$th°'), ('AOB', 'x')])))
            .withSolution(_cfig(_tc(th, pr), _cR, seg: const ['ST', 'AB', 'OA', 'OB'], right: const ['OAT'], ang: [('BAT', '$th°'), ('AOB', 'x')]));
    }
  }
}

final ElemTree _m3Ci4 = manuscriptTree(
  id: '중3-원의성질-04',
  title: '(심화) 원에 내접하는 사각형 · 접선과 현이 이루는 각',
  codes: const ['9수03-19'],
  summary: '(심화) 원에 내접하는 사각형에서 한 쌍의 대각의 크기의 합은 180°이고, 한 외각의 크기는 그 내대각의 크기와 같아요. '
      '원의 접선과 그 접점을 지나는 현이 이루는 각의 크기는 그 각의 내부에 있는 호에 대한 원주각의 크기와 같아요.',
  legacy: const ['M-GEO-50'],
  stages: [
    stage('중3-원의성질-04', 'compute', _c, '원에 내접하는 사각형', 20, 'M3-CIR-04-C', _ci4a),
    stage('중3-원의성질-04', 'compute2', _c, '접선과 현이 이루는 각', 20, 'M3-CIR-04-C2', _ci4b),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m3CiApplied = appliedTree(
  id: '중3-원의성질-응용',
  title: '원의 성질 응용',
  codes: const ['9수03-18', '9수03-19'],
  summary: '현의 수직이등분선 · 접선의 성질 · 원주각을 함께 써서 길이와 각의 크기를 구해요. 직각이 보이면 피타고라스 정리, 같은 호가 보이면 원주각을 떠올려요.',
  legacy: const [],
  remember: '중심에서 현에 내린 수선은 현을 이등분 · 접선 ⊥ 반지름 · 원주각 = 중심각의 {1/2}',
  core: '보조선(반지름, 중심에서 현에 내린 수선, 접점까지의 반지름)을 그어 직각삼각형이나 같은 호를 만든다',
  typePrefix: 'M3-CIRX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '섞어 풀기', '두 단계', '시간 단축 도전'],
  blank: (r, i) {
    final th = rnd(r, 20, 80) * 2;
    if (i.isEven) {
      // □ = 중심각: 원주각을 보고 중심각을 거꾸로 채워요 (답이 문제에 그대로 나오지 않게).
      final c = th ~/ 2;
      final pr = '원 O에서 호 AB에 대한 원주각 ∠APB = $c°일 때, ∠APB = {1/2} × ∠AOB이니까 {1/2} × □° = $c°예요. □ 안에 알맞은 수는?';
      return numQ(pr, th, '원주각은 같은 호에 대한 중심각의 {1/2}이니까 ∠AOB = $c° × 2 = $th°, □ = $th',
          figure: _cfig(_arcAB(th, pr), _cR, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('APB', '$c°'), ('AOB', '□')]));
    }
    final g = th ~/ 2 + 20;
    final pr = '점 P에서 원 O에 그은 두 접선의 접점이 A, B이고 ∠APB = $g°예요. 사각형 AOBP에서 ∠AOB = 360° − 90° − 90° − $g° = □°일 때, □ 안에 알맞은 수는?';
    return numQ(pr, 180 - g, '∠OAP = ∠OBP = 90°이니까 ∠AOB = 360° − 90° − 90° − $g° = ${180 - g}°, □ = ${180 - g}',
        figure: _cfig(_turn(_tanAngle(g), _spin(pr)), _cR, seg: const ['OA', 'OB', 'PA', 'PB'], right: const ['OAP', 'OBP'], ang: [('APB', '$g°'), ('AOB', '□')]));
  },
  reverse: (r, i) => switch (i % 3) {
    0 => _stageGen(_m3Ci1, 'compute')(r, 1),
    1 => _ci3a(r, 4),
    _ => _ci4b(r, 1),
  },
  mix: (r, i) => switch (i % 4) {
    0 => _stageGen(_m3Ci1, 'compute')(r, i ~/ 4),
    1 => _stageGen(_m3Ci2, 'compute')(r, i ~/ 4),
    2 => _ci3a(r, i ~/ 4),
    _ => _ci4a(r, i ~/ 4),
  },
  twoStep: (r, i) {
    if (i.isEven) {
      final th = rnd(r, 2, 8) * 20;
      final x = (180 - th) ~/ 2;
      final pr = '점 P에서 원 O에 그은 두 접선의 접점이 A, B이고 점 C는 큰 호 AB 위에 있어요. ∠APB = $th°일 때, ∠ACB의 크기는 몇 도일까요?';
      final pts = _tanAngle(th)..['C'] = _on(_cR, 180 + (textSeed('$th') % 3 - 1) * 20);
      return numQ(pr, x, '∠AOB = 180° − $th° = ${180 - th}°이고 ∠ACB는 호 AB에 대한 원주각이니까 ${180 - th}° ÷ 2 = $x°',
          figure: _cfig(_turn(pts, _spin(pr)), _cR, seg: const ['PA', 'PB', 'CA', 'CB'], ang: [('APB', '$th°'), ('ACB', 'x')]))
          .withSolution(_cfig(_turn(pts, _spin(pr)), _cR, seg: const ['OA', 'OB', 'PA', 'PB', 'CA', 'CB'], right: const ['OAP', 'OBP'], ang: [('APB', '$th°'), ('ACB', 'x')]));
    }
    return i % 4 == 1 ? _ci3b(r, 1) : _stageGen(_m3Ci1, 'compute2')(r, 2);
  },
  speed: (r, i) {
    final th = rnd(r, 20, 85) * 2;
    final pr = '∠AOB = $th°일 때, 호 AB에 대한 원주각의 크기는 몇 도일까요?';
    return numQ(pr, th ~/ 2, '원주각 = 중심각 ÷ 2 = ${th ~/ 2}°', figure: _cfig(_arcAB(th, pr), _cR, seg: const ['OA', 'OB', 'PA', 'PB'], ang: [('AOB', '$th°'), ('APB', 'x')]));
  },
);

/// 트리 [t] 의 단계 [key] 생성기.
ElemGen _stageGen(ElemTree t, String key) => t.stages.firstWhere((s) => s.id.endsWith('/$key')).gen;

final ElemUnit unitM3Circle = ElemUnit(
  id: 'm3-circle',
  grade: 9,
  term: 2,
  title: '원의 성질',
  achievementCodes: const ['9수03-18', '9수03-19'],
  trees: [_m3Ci1, _m3Ci2, _m3Ci3, _m3Ci4],
  applied: _m3CiApplied,
);
