/// 중과 (7) 태양계 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u7_xxx:이름 | 설명` 으로 부른다. [registerMidSciG1u07Figures] 가 등록한다.
/// 행성 크기 그림은 행성 반지름만 실제 비율(지구 = 3.5칸), 태양 크기 · 거리는 실제와 다름(그림 안에 적음).
/// 달의 위상 그림은 햇빛이 오른쪽에서 오고 북극 위에서 내려다본 모습(달은 시계 반대 방향 공전).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g1.color;
const _accC = Color(0xFFD9822B);
const _sunC = Color(0xFFF5B94A);
const _sunFill = Color(0xFFFAD27A);
const _night = Color(0xFF5A6273);
const _moonLit = Color(0xFFFFF4C9);
const _earthC = Color(0xFF4A8FD8);
const _line = Color(0xFF9A8F80);
const _rock = Color(0xFFB98A62);
const _gas = Color(0xFF7FA6D6);

const kMidSciG1u07FigureNames = [
  'u7_photo', 'u7_graph', 'u7_bars', 'u7_diagram', 'u7_links', 'u7_chain',
];

bool _registered = false;

Offset _pol(Offset c, double r, double degCcw) => Offset(c.dx + r * math.cos(degCcw * math.pi / 180), c.dy - r * math.sin(degCcw * math.pi / 180));

/// 타원(가로 반지름 a, 세로 b) 꼭짓점.
List<Offset> _ell(Offset c, double a, double b, {int n = 48}) => [for (var i = 0; i < n; i++) Offset(c.dx + a * math.cos(2 * math.pi * i / n), c.dy + b * math.sin(2 * math.pi * i / n))];

/// 원호(시계 반대 방향 각도, 도).
List<Offset> _arc(Offset c, double r, double from, double to, {int n = 24}) => [for (var i = 0; i <= n; i++) _pol(c, r, from + (to - from) * i / n)];

/// 달 하나: 오른쪽(태양 쪽) 절반이 밝음.
List<SciPart> _litMoon(Offset c, double r) => [
      SciCirclePart(c, r, _night),
      SciCurvePart(_arc(c, r, -90, 90), _moonLit, w: 1, closed: true, fill: _moonLit),
      SciCirclePart(c, r, _line, filled: false),
    ];

/// 지구에서 보이는 달 모양: k = 밝은 부분(0 삭 · .25 초승 · .5 반달 · 1 망), [right] 오른쪽이 밝은지.
List<SciPart> _seen(Offset c, double r, double k, {bool right = true}) {
  final parts = <SciPart>[SciCirclePart(c, r, _night)];
  if (k >= 1) {
    parts.add(SciCirclePart(c, r, _moonLit));
  } else if (k > 0) {
    final s = right ? 1.0 : -1.0;
    // 밝은 쪽 반원 + 경계 타원(가로 반지름 |1 - 2k| r, 초승은 밝은 쪽으로 볼록).
    final rim = [for (var i = 0; i <= 20; i++) Offset(c.dx + s * r * math.cos(-math.pi / 2 + math.pi * i / 20), c.dy + r * math.sin(-math.pi / 2 + math.pi * i / 20))];
    final t = (1 - 2 * k) * r;
    final term = [for (var i = 20; i >= 0; i--) Offset(c.dx + s * t * math.cos(-math.pi / 2 + math.pi * i / 20), c.dy + r * math.sin(-math.pi / 2 + math.pi * i / 20))];
    parts.add(SciCurvePart([...rim, ...term], _moonLit, w: .8, closed: true, fill: _moonLit));
  }
  parts.add(SciCirclePart(c, r, _line, filled: false));
  return parts;
}

/// 가장자리 [b] 에서 바깥([deg] 방향)으로 솟은 아치(바깥 16 · 안 8).
List<Offset> _arch(Offset b, double deg) => [
      for (var t = 0; t <= 12; t++) _pol(b, 16, deg - 90 + 15.0 * t),
      for (var t = 12; t >= 0; t--) _pol(b, 8, deg - 90 + 15.0 * t),
    ];

/// 흑점 수: 극대 p1 · p1+11 · p1+22년(높이 150 · 190 · 130), 0~28년.
SciGraphSpec _spotV(int p1) {
  const per = 11.0, hs = [150.0, 190.0, 130.0];
  double n(double t) {
    final i = ((t - p1 + per / 2) / per).floor().clamp(0, 2);
    return 12 + hs[i] * (1 + math.cos(2 * math.pi * (t - p1) / per)) / 2;
  }

  final peaks = [for (var i = 0; i < 3; i++) p1 + 11 * i];
  return SciGraphSpec(
    xLabel: '지난 기간(년)',
    yLabel: '흑점 수(개)',
    xMax: 28,
    yMax: 220,
    xTicks: const [0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28],
    yTicks: const [0, 50, 100, 150, 200],
    series: [
      SciSeries('', _accC, [for (var i = 0; i <= 112; i++) Offset(i / 4, n(i / 4))], smooth: true),
    ],
    marks: [for (final p in peaks) (Offset(p.toDouble(), n(p.toDouble())), '$p년', kSciHot)],
    note: '빨간 점: 흑점 수 극대 · 단순화한 자료',
  );
}

/// 매일 같은 시각 별자리 이동 각도: d · 2d · 3d 일 뒤 → 하루 1°.
SciBarsSpec _shiftV(int d) => SciBarsSpec(
      title: '같은 시각 별자리가 서쪽으로 이동한 각도(°)',
      items: [for (var i = 1; i <= 3; i++) ('${d * i}일 뒤', (d * i).toDouble(), Color.lerp(const Color(0xFFB9C7EA), const Color(0xFF4B63B8), (i - 1) / 2)!)],
      max: d * 4.0,
      unit: '°',
    );

const _names8 = ['수성', '금성', '지구', '화성', '목성', '토성', '천왕성', '해왕성'];

final _bars = <String, SciBarsSpec>{
  'radius': SciBarsSpec(
    title: '행성의 반지름(지구 = 1)',
    items: [for (final (i, v) in const [0.4, 0.9, 1.0, 0.5, 11.2, 9.4, 4.0, 3.9].indexed) (_names8[i], v, i < 4 ? _rock : _gas)],
    max: 13,
  ),
  'density': SciBarsSpec(
    title: '행성의 밀도(g/cm³)',
    items: [for (final (i, v) in const [5.4, 5.2, 5.5, 3.9, 1.3, 0.7, 1.3, 1.6].indexed) (_names8[i], v, i < 4 ? _rock : _gas)],
    max: 6.5,
  ),
  'shift': _shiftV(10),
};

final _graphs = <String, SciGraphSpec>{'spot': _spotV(2)};

/// 행성 크기 비교(지구 반지름 = 3.5칸).
List<SciPart> _planets() {
  const y = 120.0;
  const inner = [(60.0, 1.6, Color(0xFF9C8F84)), (78.0, 3.3, Color(0xFFD9B26F)), (96.0, 3.5, _earthC), (114.0, 1.9, Color(0xFFC8643C))];
  const labelX = [46.0, 74.0, 102.0, 130.0];
  return [
    SciCurvePart(_arc(const Offset(-70, y), 105, -60, 60), _sunC, w: 2, closed: true, fill: _sunFill),
    const SciTextPart('태양', Offset(14, y), size: 11),
    for (final (i, (x, r, c)) in inner.indexed) ...[
      SciCurvePart([Offset(labelX[i], y - 30), Offset(x, y - r - 3)], _line, w: 1),
      SciTextPart(_names8[i], Offset(labelX[i], y - 38), size: 11),
      SciCirclePart(Offset(x, y), r, c),
    ],
    const SciCirclePart(Offset(172, y), 39.2, Color(0xFFD8A878)),
    const SciCirclePart(Offset(258, y), 32.9, Color(0xFFE6CC8F)),
    SciCurvePart(_ell(const Offset(258, y), 46, 9), const Color(0xFFA88B55), w: 2.4, closed: true),
    const SciCirclePart(Offset(330, y), 14, Color(0xFF9FD8DC)),
    const SciCirclePart(Offset(368, y), 13.6, Color(0xFF5B7FD6)),
    for (final (x, n) in const [(172.0, '목성'), (258.0, '토성'), (330.0, '천왕성'), (368.0, '해왕성')]) SciTextPart(n, Offset(x, y + 56), size: 11),
    SciCurvePart(const [Offset(44, 196), Offset(44, 202), Offset(136, 202), Offset(136, 196)], kSciSoft, w: 1.4),
    SciCurvePart(const [Offset(148, 196), Offset(148, 202), Offset(384, 202), Offset(384, 196)], kSciSoft, w: 1.4),
    const SciTextPart('지구형 행성\n작고 밀도 큼', Offset(90, 222), size: 11, color: Color(0xFF8A5A33)),
    const SciTextPart('목성형 행성: 크고 밀도 작음 · 고리 · 위성 많음', Offset(266, 218), size: 11, color: Color(0xFF3F67A8)),
    const SciTextPart('행성 크기는 실제 비율 · 태양 크기와 거리는 실제와 다름', Offset(266, 18), size: 11, color: kSciSoft),
  ];
}

final _diagrams = <String, SciDiagramSpec>{
  'planets': SciDiagramSpec(_planets()),
  'sun': SciDiagramSpec([
    const SciCirclePart(Offset(150, 130), 108, Color(0x33F5D27A)),
    const SciCirclePart(Offset(150, 130), 88, _sunFill),
    const SciCirclePart(Offset(150, 130), 88, _sunC, filled: false),
    // 홍염: 가장자리에서 솟은 고리(아치)
    SciCurvePart(_arch(_pol(const Offset(150, 130), 86, 58), 58), kSciHot, w: 1.2, closed: true, fill: const Color(0xFFEF8A5C)),
    const SciCirclePart(Offset(118, 112), 9, Color(0xFF6B4A2A)),
    const SciCirclePart(Offset(132, 120), 5, Color(0xFF6B4A2A)),
    const SciCirclePart(Offset(176, 160), 6, Color(0xFF6B4A2A)),
    // 쌀알 무늬 확대
    SciCurvePart(const [Offset(205, 98), Offset(296, 84)], _line, w: 1.2),
    const SciCirclePart(Offset(205, 98), 7, _line, filled: false),
    const SciCirclePart(Offset(335, 84), 40, Color(0xFFF7C35C)),
    for (final (dx, dy) in const [(-22.0, -18.0), (-4.0, -22.0), (14.0, -16.0), (-26.0, 2.0), (-8.0, -2.0), (10.0, 2.0), (26.0, -2.0), (-18.0, 20.0), (0.0, 18.0), (18.0, 20.0)])
      SciCirclePart(Offset(335 + dx, 84 + dy), 8, const Color(0xFFFCE2A0)),
    const SciCirclePart(Offset(335, 84), 40, _sunC, filled: false),
    const SciTextPart('쌀알 무늬(대류)', Offset(335, 140), size: 11, color: kSciSoft),
    SciArrowPart(const Offset(62, 58), const Offset(108, 104), kSciInk, w: 1.4),
    const SciTextPart('흑점: 주변보다\n온도 낮아 어두움', Offset(54, 36), size: 11),
    SciArrowPart(const Offset(250, 30), const Offset(205, 40), kSciHot, w: 1.4),
    const SciTextPart('홍염', Offset(270, 28), size: 11, color: kSciHot),
    SciArrowPart(const Offset(60, 222), const Offset(82, 206), kSciSoft, w: 1.4),
    const SciTextPart('코로나(대기)', Offset(48, 236), size: 11, color: kSciSoft),
    const SciTextPart('흑점 수 많음 = 태양 활동 활발', Offset(320, 200), size: 11, color: _accC, maxW: 150),
  ]),
  'rotate': SciDiagramSpec([
    SciCurvePart(const [Offset(20, 226), Offset(380, 226)], kSciSoft, w: 2),
    const SciTextPart('북쪽 지평선', Offset(200, 240), size: 11, color: kSciSoft),
    for (final r in const [40.0, 70.0, 100.0]) ...[
      SciCurvePart(_arc(const Offset(200, 110), r, 160, 205), const Color(0xFF8A9BC8), w: 2),
      SciArrowPart(_pol(const Offset(200, 110), r, 198), _pol(const Offset(200, 110), r, 207), const Color(0xFF8A9BC8), w: 2),
      SciCirclePart(_pol(const Offset(200, 110), r, 160), 3, const Color(0xFFB8C2DA)),
      SciCirclePart(_pol(const Offset(200, 110), r, 205), 4, kSciSun),
    ],
    SciCurvePart([const Offset(200, 110), _pol(const Offset(200, 110), 110, 160)], kSciSoft, w: 1),
    SciCurvePart([const Offset(200, 110), _pol(const Offset(200, 110), 110, 205)], kSciSoft, w: 1),
    SciCurvePart(_arc(const Offset(200, 110), 22, 160, 205, n: 8), kSciHot, w: 1.8),
    SciTextPart('45°\n(3시간)', _pol(const Offset(200, 110), 132, 182), size: 11, color: kSciHot),
    const SciCirclePart(Offset(200, 110), 5, kSciSun),
    const SciTextPart('북극성', Offset(200, 94), size: 11),
    const SciTextPart('회색 점 → 노란 점:\n같은 별의 3시간 뒤 위치', Offset(296, 170), size: 11, color: kSciSoft, maxW: 190),
    const SciTextPart('시계 반대 방향 · 1시간에 15°', Offset(296, 40), size: 12, color: Color(0xFF3F67A8), maxW: 190),
    const SciTextPart('까닭: 지구가 서 → 동으로 자전', Offset(296, 66), size: 11, color: kSciSoft, maxW: 190),
  ]),
  'orbit': SciDiagramSpec([
    SciCurvePart(_ell(const Offset(200, 125), 105, 62), _line, w: 1.6, closed: true),
    SciArrowPart(_ell(const Offset(200, 125), 105, 62)[10], _ell(const Offset(200, 125), 105, 62)[8], _line, w: 1.6),
    const SciCirclePart(Offset(200, 125), 18, _sunFill),
    const SciTextPart('태양', Offset(200, 125), size: 11),
    for (final (e, b, n) in const [
      (Offset(305, 125), Offset(366, 125), '전갈자리'),
      (Offset(95, 125), Offset(34, 125), '오리온자리'),
      (Offset(200, 63), Offset(200, 18), '사자자리'),
      (Offset(200, 187), Offset(200, 232), '페가수스자리'),
    ]) ...[
      SciCirclePart(e, 7, _earthC),
      SciArrowPart(e + (b - e) / (b - e).distance * 10, e + (b - e) * .62, kSciCold, w: 1.6),
      SciBoxPart(n, b, kSciCold, w: n.length > 4 ? 76 : 62, h: 24, size: 11),
    ],
    const SciTextPart('파란 화살표:\n한밤중에 바라보는 쪽', Offset(322, 205), size: 11, color: kSciCold, maxW: 160),
    const SciTextPart('1년에 360°\n→ 하루에 약 1°', Offset(78, 205), size: 11, color: kSciSoft, maxW: 130),
  ]),
  'phase': SciDiagramSpec([
    for (final y in const [40.0, 90.0, 130.0, 170.0, 220.0]) SciArrowPart(Offset(398, y), Offset(352, y), kSciSun, w: 2),
    const SciTextPart('햇빛', Offset(375, 18), size: 11, color: Color(0xFFB8860B)),
    SciCurvePart(_ell(const Offset(200, 130), 60, 60), _line, w: 1.2, closed: true),
    const SciCirclePart(Offset(200, 130), 14, _earthC),
    SciCurvePart(_arc(const Offset(200, 130), 14, 90, 270), _night, w: 1, closed: true, fill: const Color(0x99303848)),
    const SciTextPart('지구', Offset(200, 154), size: 11),
    for (final (deg, k, right, name, above) in const [
      (0.0, 0.0, true, '삭', false),
      (45.0, .22, true, '초승달', true),
      (90.0, .5, true, '상현달', true),
      (180.0, 1.0, true, '망(보름달)', false),
      (270.0, .5, false, '하현달', false),
      (315.0, .22, false, '그믐달', false),
    ]) ...[
      ..._litMoon(_pol(const Offset(200, 130), 60, deg), 8),
      ..._seen(_pol(const Offset(200, 130), 98, deg), 9, k, right: right),
      SciTextPart(name, _pol(const Offset(200, 130), 98, deg).translate(0, above ? -18 : 18), size: 11),
    ],
    const SciTextPart('안쪽: 달의 위치\n바깥: 지구에서 본 모양', Offset(66, 30), size: 11, color: kSciSoft, maxW: 120),
  ], h: 260),
  'eclipse': SciDiagramSpec([
    for (final (y, title, moonX, earthX) in const [(68.0, '일식: 태양 – 달 – 지구 (삭)', 230.0, 330.0), (185.0, '월식: 태양 – 지구 – 달 (망)', 340.0, 240.0)]) ...[
      SciCurvePart(_arc(Offset(0, y), 42, -90, 90), _sunC, w: 1.5, closed: true, fill: _sunFill),
      SciTextPart(title, Offset(200, y - 50), size: 12, color: kSciInk),
      for (final dy in const [-30.0, 0.0, 30.0]) SciCurvePart([Offset(46, y + dy * .8), Offset(moonX < earthX ? moonX - 12 : earthX - 26, y + dy * .4)], const Color(0x66F2B620), w: 1.2),
      if (moonX < earthX) SciCurvePart([Offset(moonX, y - 7), Offset(earthX - 20, y - 3), Offset(earthX - 20, y + 3), Offset(moonX, y + 7)], const Color(0x88303848), w: 1, closed: true, fill: const Color(0x66303848)),
      if (moonX > earthX) SciCurvePart([Offset(earthX, y - 22), Offset(earthX + 130, y - 8), Offset(earthX + 130, y + 8), Offset(earthX, y + 22)], const Color(0x88303848), w: 1, closed: true, fill: const Color(0x55303848)),
      SciCirclePart(Offset(earthX, y), 22, _earthC),
      SciCirclePart(Offset(moonX, y), 7, moonX > earthX ? const Color(0xFF9A5A4A) : const Color(0xFFB8B2A6)),
      SciTextPart('지구', Offset(earthX, y + 34), size: 11),
      SciTextPart('달', Offset(moonX, y + 20), size: 11),
      SciTextPart('태양', Offset(22, y + 50), size: 11),
    ],
    const SciTextPart('달 그림자', Offset(282, 96), size: 11, color: kSciSoft),
    const SciTextPart('지구 그림자', Offset(300, 214), size: 11, color: kSciSoft),
  ]),
  'spotmove': SciDiagramSpec([
    const SciCirclePart(Offset(200, 118), 95, _sunFill),
    const SciCirclePart(Offset(200, 118), 95, _sunC, filled: false),
    for (final (x, d) in const [(135.0, '1일'), (182.0, '4일'), (229.0, '7일')]) ...[
      SciCirclePart(Offset(x, 112), 7, const Color(0xFF6B4A2A)),
      SciTextPart(d, Offset(x, 134), size: 11),
    ],
    SciArrowPart(const Offset(140, 160), const Offset(232, 160), kSciHot, w: 2),
    const SciTextPart('동', Offset(88, 118), size: 12, color: kSciSoft),
    const SciTextPart('서', Offset(312, 118), size: 12, color: kSciSoft),
    const SciTextPart('흑점이 날마다 서쪽으로 이동 → 태양이 자전', Offset(200, 236), size: 12, color: kSciHot),
  ]),
  'season': SciDiagramSpec([
    SciCurvePart(_ell(const Offset(200, 118), 95, 55), _line, w: 1.6, closed: true),
    SciArrowPart(_ell(const Offset(200, 118), 95, 55)[37], _ell(const Offset(200, 118), 95, 55)[35], _line, w: 1.6),
    const SciCirclePart(Offset(200, 118), 18, _sunFill),
    const SciTextPart('태양', Offset(200, 118), size: 11),
    for (final (e, b, n, s) in const [(Offset(295, 118), Offset(362, 118), '전갈자리', '여름 한밤중'), (Offset(105, 118), Offset(38, 118), '오리온자리', '겨울 한밤중')]) ...[
      SciCirclePart(e, 8, _earthC),
      SciArrowPart(e + (b - e) / (b - e).distance * 11, e + (b - e) * .55, kSciCold, w: 1.8),
      SciBoxPart(n, b, kSciCold, w: 70, h: 26, size: 11),
      SciTextPart(s, e.translate(0, 22), size: 11, color: kSciCold),
    ],
    const SciTextPart('여름에 오리온자리는 태양 쪽 → 낮에 떠 있어 보이지 않음', Offset(200, 214), size: 11, color: kSciSoft),
    const SciTextPart('6개월(반 바퀴) 뒤 한밤중에 보는 쪽이 정반대', Offset(200, 236), size: 11, color: kSciInk),
  ]),
  'tilt': SciDiagramSpec([
    SciCurvePart(_arc(const Offset(-14, 140), 44, -90, 90), _sunC, w: 1.5, closed: true, fill: _sunFill),
    const SciTextPart('태양 쪽', Offset(22, 196), size: 11),
    SciCurvePart(const [Offset(36, 140), Offset(392, 140)], _line, w: 1.4),
    const SciTextPart('지구 공전 궤도면', Offset(92, 152), size: 11, color: kSciSoft),
    SciCurvePart(const [Offset(96, 116), Offset(304, 164)], const Color(0xFF8A7FB8), w: 1.8),
    const SciTextPart('달의 궤도(기울기를 크게 그림 · 실제 약 5°)', Offset(200, 214), size: 11, color: Color(0xFF6A5FA0)),
    // 삭 달 그림자: 지구 위로 지나감
    SciRectPart(const Rect.fromLTRB(104, 110, 260, 122), const Color(0x44303848), radius: 2),
    const SciCirclePart(Offset(200, 140), 14, _earthC),
    const SciCirclePart(Offset(104, 116), 6, Color(0xFFB8B2A6)),
    const SciTextPart('삭: 달 그림자가 지구 위로 → 일식 없음', Offset(150, 92), size: 11, color: kSciInk),
    // 망: 지구 그림자 아래로 지나감
    SciRectPart(const Rect.fromLTRB(214, 127, 330, 153), const Color(0x33303848), radius: 2),
    const SciCirclePart(Offset(304, 164), 6, Color(0xFFB8B2A6)),
    const SciTextPart('망: 지구 그림자 아래로 → 월식 없음', Offset(290, 186), size: 11, color: kSciInk),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '지구와 달의 운동으로 보는 하늘', nodes: [
    CausalNode(CausalRole.cause, '지구 자전\n1시간 15°', detail: '별의 일주 운동'),
    CausalNode(CausalRole.process, '지구 공전\n하루 약 1°', detail: '계절별 별자리'),
    CausalNode(CausalRole.process, '달의 공전\n약 한 달', detail: '위상 변화'),
    CausalNode(CausalRole.result, '일직선이면\n일식 · 월식', detail: '삭: 일식 · 망: 월식'),
  ]),
};

final _links = sciLinkNodes(const [
  '태양계', '태양계의 구성', '태양의 활동', '달의 운동', '자전과 공전', '일식과 월식',
  '초6 · 지구와 달', '초5 · 태양계와 별', '중3 · 기권(오로라)', '고등 · 지구과학', '중2 · 별과 우주',
]);

void _addVariants() {
  for (final p in const [2, 3, 4]) {
    _graphs['spot@p$p'] = _spotV(p);
  }
  for (final d in const [10, 15, 20]) {
    _bars['shift@d$d'] = _shiftV(d);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG1u07Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u7', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g1u7_solar.webp', 'assets/images/mid_science/v2/msci_g1u7_night.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u7', _acc, chains: _chains);
  sciRegisterLinks('u7', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (4, 6), (1, 7), (2, 8), (3, 9), (4, 10)]);
}
