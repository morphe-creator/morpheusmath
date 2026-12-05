/// 중과 (6) 기체의 성질 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u6_xxx:이름 | 설명` 으로 부른다. [registerMidSciG1u06Figures] 가 등록한다.
/// 입자는 모든 그림에서 같은 크기(반지름 6)이고 수도 앞뒤가 같다(일정량의 기체). 빠르기는 화살표 길이로만 나타낸다.
/// 샤를 그래프는 0 °C에서 273 mL(1 °C마다 1 mL) — 실제 비율(0 °C 부피의 1/273)과 맞춘 값.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g1.color;
const _accC = Color(0xFF1E7F6E);
const _p = Color(0xFF6A8FD8);
const _glass = Color(0xFF8C8478);
const _gasFill = Color(0xFFF1F5FB);
const _hotW = Color(0x33E8857A);
const _coldW = Color(0x335FA8E8);
const _rubber = Color(0xFFE07A5F);

const kMidSciG1u06FigureNames = [
  'u6_photo', 'u6_graph', 'u6_bars', 'u6_diagram', 'u6_links', 'u6_chain',
];

bool _registered = false;

/// 보일: 부피 = k ÷ 압력. 측정점은 1 · 2 · 3기압만(4기압 값은 곡선으로 읽게, 답 표시 없음).
SciGraphSpec _boyleV(int k) => SciGraphSpec(
      xLabel: '압력(기압)',
      yLabel: '부피(mL)',
      xMax: 5,
      yMax: k * 1.25,
      xTicks: const [0, 1, 2, 3, 4, 5],
      yTicks: [for (var i = 0; i <= 5; i++) k * i / 4],
      series: [
        SciSeries('', _accC, [for (var i = 0; i <= 74; i++) Offset(.8 + i * .05, k / (.8 + i * .05))], smooth: true),
        for (var x = 1; x <= 3; x++) SciSeries('', _accC, [Offset(x.toDouble(), k / x)], dots: true),
      ],
      note: '온도 일정 · 점: 측정값',
    );

/// 샤를: 0 °C에서 [v0] mL, 1 °C마다 v0/273 mL. 측정점 0 · 10 · 20 · 30 °C.
SciGraphSpec _charlesV(int v0) {
  final s = v0 / 273;
  // 눈금을 측정점(10 °C 간격)에 맞춰 값을 바로 읽게 한다.
  final lo = v0 - 10 * s, step = 10 * s;
  return SciGraphSpec(
    xLabel: '온도(°C)',
    yLabel: '부피(mL)',
    xMax: 60,
    yMin: lo,
    yMax: lo + 8 * step,
    xTicks: const [0, 10, 20, 30, 40, 50, 60],
    yTicks: [for (var i = 0; i <= 8; i++) lo + i * step],
    series: [
      SciSeries('', _accC, [Offset(0, v0.toDouble()), Offset(60, v0 + 60 * s)]),
      for (var t = 0; t <= 30; t += 10) SciSeries('', _accC, [Offset(t.toDouble(), v0 + t * s)], dots: true),
    ],
    note: '압력 일정 · 점: 측정값 · 세로축 ${lo.round()}부터',
  );
}

/// 같은 용기 · 같은 온도: 입자 수 10 · 20 · 30 · 40개 → 압력 k · 2k · 3k · 4k 기압.
SciBarsSpec _pressV(int k) => SciBarsSpec(
      title: '입자 수에 따른 기체의 압력',
      items: [for (var i = 1; i <= 4; i++) ('입자 ${10 * i}개', (k * i).toDouble(), Color.lerp(const Color(0xFF9CC7EE), const Color(0xFF3E6FC2), (i - 1) / 3)!)],
      max: k * 5.0,
      unit: '기압',
    );

/// 움직이는 입자: 점 + 운동 방향 화살표(길이 [len] 이 빠르기).
List<SciPart> _moving(List<(Offset, double)> ps, double len, {Color c = _p}) => [
      for (final (o, a) in ps) ...[
        SciCirclePart(o, 6, c),
        SciArrowPart(Offset(o.dx + 8 * math.cos(a), o.dy + 8 * math.sin(a)), Offset(o.dx + (8 + len) * math.cos(a), o.dy + (8 + len) * math.sin(a)), kSciHot, w: 1.6),
      ],
    ];

/// 고정 배치(0~1 좌표, 각도) 8개 — 상자 [r] 안에 펼친다.
const _eight = [(.15, .2, .3), (.55, .12, 2.6), (.85, .3, 1.9), (.3, .55, 5.6), (.7, .6, .9), (.12, .85, 4.4), (.5, .85, 3.5), (.88, .82, 5.0)];
List<(Offset, double)> _spread(Rect r) => [for (final (x, y, a) in _eight) (Offset(r.left + 14 + x * (r.width - 28), r.top + 14 + y * (r.height - 28)), a)];

/// 둥근 플라스크(바닥 원 + 목) — 외곽선.
List<SciPart> _flask(Offset c, double r) => [
      SciCirclePart(c, r, const Color(0xFFF7FAFD)),
      SciCirclePart(c, r, _glass, filled: false),
      SciRectPart(Rect.fromLTWH(c.dx - 9, c.dy - r - 34, 18, 38), const Color(0xFFF7FAFD), line: _glass, radius: 1),
    ];

/// 풍선(입구에 씌운 모양): 크기 [s].
List<SciPart> _balloon(Offset neck, double s) => [
      SciCurvePart([
        Offset(neck.dx - 8, neck.dy),
        Offset(neck.dx - s * .9, neck.dy - s * .9),
        Offset(neck.dx - s * .6, neck.dy - s * 1.8),
        Offset(neck.dx, neck.dy - s * 2.05),
        Offset(neck.dx + s * .6, neck.dy - s * 1.8),
        Offset(neck.dx + s * .9, neck.dy - s * .9),
        Offset(neck.dx + 8, neck.dy),
      ], _rubber, closed: true, fill: const Color(0xFFF6C3B5)),
    ];

/// 세운 실린더(피스톤 높이 [top]).
List<SciPart> _cyl(double x, double bottom, double top, {bool weight = false, bool flame = false}) => [
      SciRectPart(Rect.fromLTRB(x, top, x + 70, bottom), _gasFill, radius: 0),
      SciCurvePart([Offset(x, bottom - 150), Offset(x, bottom), Offset(x + 70, bottom), Offset(x + 70, bottom - 150)], _glass, w: 2.4),
      SciRectPart(Rect.fromLTRB(x + 1, top - 8, x + 69, top), const Color(0xFF7D7366), radius: 1),
      if (weight) SciRectPart(Rect.fromLTRB(x + 18, top - 30, x + 52, top - 8), const Color(0xFF4A4038), radius: 3),
      if (flame)
        SciCurvePart([Offset(x + 25, bottom + 26), Offset(x + 30, bottom + 10), Offset(x + 35, bottom + 4), Offset(x + 40, bottom + 10), Offset(x + 45, bottom + 26)], kSciWarm, closed: true, fill: const Color(0xFFF7C66B)),
    ];

List<(Offset, double)> _inCyl(double x, double bottom, double top) => [
      for (final (fx, fy, a) in const [(.2, .2, .4), (.7, .25, 2.4), (.4, .5, 5.5), (.8, .7, 1.2), (.25, .8, 4.2), (.6, .9, 3.4)])
        (Offset(x + 10 + fx * 50, top + 8 + fy * (bottom - top - 16)), a),
    ];

final _graphs = <String, SciGraphSpec>{'boyle': _boyleV(120), 'charles': _charlesV(273)};

final _bars = <String, SciBarsSpec>{'press': _pressV(1)};

final _diagrams = <String, SciDiagramSpec>{
  'collide': SciDiagramSpec([
    SciRectPart(const Rect.fromLTWH(70, 30, 260, 170), _gasFill, line: _glass, radius: 4),
    ..._moving(_spread(const Rect.fromLTWH(70, 30, 260, 170)), 20),
    // 벽에서 바깥으로 미는 힘
    for (final (a, b) in const [(Offset(200, 28), Offset(200, 8)), (Offset(200, 202), Offset(200, 222)), (Offset(68, 115), Offset(46, 115)), (Offset(332, 115), Offset(354, 115))])
      SciArrowPart(a, b, kSciHot, w: 2.6),
    const SciTextPart('벽을 미는 힘', Offset(375, 98), color: kSciHot, size: 11, maxW: 60),
    const SciTextPart('입자가 벽에 부딪쳐 모든 방향으로 밂 = 압력', Offset(200, 240), size: 12),
  ], h: 254),
  'syringe': SciDiagramSpec([
    for (final (y0, px, t) in const [(28.0, 110.0, '누르기 전 · 1기압'), (138.0, 220.0, '누른 뒤 · 2기압')]) ...[
      SciRectPart(Rect.fromLTRB(px, y0, 330, y0 + 56), _gasFill, radius: 0),
      SciRectPart(Rect.fromLTRB(90, y0, 330, y0 + 56), const Color(0x00FFFFFF), line: _glass, radius: 4),
      SciRectPart(Rect.fromLTWH(330, y0 + 22, 18, 12), const Color(0xFF4A4038), radius: 2),
      SciRectPart(Rect.fromLTWH(px - 10, y0 + 3, 10, 50), const Color(0xFF7D7366), radius: 2),
      SciRectPart(Rect.fromLTRB(px - 110, y0 + 23, px - 10, y0 + 33), const Color(0xFF7D7366), radius: 2),
      SciTextPart(t, Offset(210, y0 - 12), size: 12),
    ],
    ..._moving([for (final (o, a) in _spread(const Rect.fromLTRB(110, 28, 330, 84))) (o, a)], 10),
    ..._moving([for (final (o, a) in _spread(const Rect.fromLTRB(220, 138, 330, 194))) (o, a)], 10),
    const SciArrowPart(Offset(60, 166), Offset(96, 166), kSciInk, label: '누름'),
    const SciTextPart('부피 V', Offset(380, 56), size: 12),
    const SciTextPart('부피 V/2', Offset(380, 166), size: 12),
    const SciTextPart('입구를 막아 입자 8개 그대로', Offset(210, 220), size: 11, color: kSciSoft),
  ], h: 232),
  'charles': SciDiagramSpec([
    for (final (x0, w, t) in const [(20.0, _hotW, '뜨거운 물'), (215.0, _coldW, '얼음물')]) ...[
      SciRectPart(Rect.fromLTWH(x0, 150, 165, 80), w, radius: 0),
      SciCurvePart([Offset(x0, 120), Offset(x0, 230), Offset(x0 + 165, 230), Offset(x0 + 165, 120)], _glass, w: 2.4),
      SciTextPart(t, Offset(x0 + 82, 254), size: 12),
    ],
    ..._flask(const Offset(102, 180), 38),
    ..._flask(const Offset(297, 180), 38),
    ..._balloon(const Offset(102, 108), 30),
    ..._balloon(const Offset(297, 108), 12),
    ..._moving(const [(Offset(86, 168), 3.6), (Offset(116, 172), .3), (Offset(100, 196), 1.9), (Offset(100, 62), 0.3), (Offset(92, 78), 2.4)], 16),
    ..._moving(const [(Offset(281, 168), 3.6), (Offset(311, 172), .3), (Offset(295, 196), 1.9), (Offset(285, 150), 4.9), (Offset(310, 152), 2.4)], 5),
    const SciTextPart('입자 운동 활발 → 풍선이 부풂', Offset(102, 20), color: kSciHot, size: 11),
    const SciTextPart('입자 운동 둔함 → 풍선이 쭈그러듦', Offset(297, 20), color: kSciCold, size: 11),
  ], h: 268),
  'compare': SciDiagramSpec([
    const SciTextPart('보일 법칙(온도 일정)', Offset(100, 14), size: 13),
    const SciTextPart('샤를 법칙(압력 일정)', Offset(300, 14), size: 13),
    ..._cyl(20, 200, 70),
    ..._moving(_inCyl(20, 200, 70), 9),
    ..._cyl(110, 200, 135, weight: true),
    ..._moving(_inCyl(110, 200, 135), 9),
    const SciArrowPart(Offset(94, 130), Offset(106, 130), kSciInk),
    const SciTextPart('압력 ↑ → 부피 ↓', Offset(100, 236), size: 12, color: kSciHot),
    ..._cyl(220, 200, 135),
    ..._moving(_inCyl(220, 200, 135), 5),
    ..._cyl(310, 200, 70, flame: true),
    ..._moving(_inCyl(310, 200, 70), 16),
    const SciArrowPart(Offset(294, 130), Offset(306, 130), kSciInk),
    const SciTextPart('온도 ↑ → 부피 ↑', Offset(300, 236), size: 12, color: kSciHot),
    const SciTextPart('입자 수 6개는 모두 그대로', Offset(200, 256), size: 11, color: kSciSoft),
  ], h: 268),
  'allway': SciDiagramSpec([
    const SciCirclePart(Offset(200, 120), 86, Color(0xFFF6C3B5)),
    const SciCirclePart(Offset(200, 120), 86, _rubber, filled: false),
    const SciCurvePart([Offset(194, 206), Offset(200, 222), Offset(206, 206)], _rubber, w: 3),
    ..._moving(_spread(const Rect.fromLTWH(140, 62, 120, 116)), 14),
    for (var k = 0; k < 8; k++)
      SciArrowPart(Offset(200 + 90 * math.cos((k + .5) * math.pi / 4), 120 + 90 * math.sin((k + .5) * math.pi / 4)), Offset(200 + 112 * math.cos((k + .5) * math.pi / 4), 120 + 112 * math.sin((k + .5) * math.pi / 4)), kSciHot, w: 2.4),
    const SciTextPart('모든 방향으로 같은 크기로 밂', Offset(200, 244), size: 12, color: kSciHot),
  ], h: 256),
  'chip': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(40, 90, 120, 62), Color(0xFFF2D58A), line: Color(0xFFC99A3A), radius: 14),
    const SciRectPart(Rect.fromLTWH(240, 66, 120, 110), Color(0xFFF2D58A), line: Color(0xFFC99A3A), radius: 40),
    for (final (a, b) in const [(Offset(100, 56), Offset(100, 84)), (Offset(100, 186), Offset(100, 158)), (Offset(8, 121), Offset(34, 121)), (Offset(192, 121), Offset(166, 121))]) SciArrowPart(a, b, kSciCold, w: 3),
    for (final (a, b) in const [(Offset(300, 44), Offset(300, 60)), (Offset(300, 198), Offset(300, 182)), (Offset(218, 121), Offset(234, 121)), (Offset(382, 121), Offset(366, 121))]) SciArrowPart(a, b, kSciCold, w: 2),
    ..._moving(_spread(const Rect.fromLTWH(40, 90, 120, 62)), 6),
    ..._moving(_spread(const Rect.fromLTWH(240, 66, 120, 110)), 6),
    const SciTextPart('산 아래 · 1기압', Offset(100, 220), size: 12),
    const SciTextPart('산 정상 · 약 0.8기압', Offset(300, 220), size: 12),
    const SciTextPart('파란 화살표: 바깥 공기가 누르는 힘', Offset(200, 18), size: 11, color: kSciCold),
    const SciTextPart('봉지 속 입자 수 · 온도는 같음', Offset(200, 244), size: 11, color: kSciSoft),
  ], h: 256),
  'pingpong': SciDiagramSpec([
    const SciCurvePart([Offset(52, 120), Offset(64, 80), Offset(100, 60), Offset(136, 80), Offset(148, 120), Offset(136, 160), Offset(110, 168), Offset(100, 150), Offset(84, 168), Offset(64, 160)], Color(0xFFB9B0A3), closed: true, fill: Color(0xFFFFFFFF)),
    ..._moving(const [(Offset(82, 100), .4), (Offset(118, 96), 2.6), (Offset(100, 124), 5.3), (Offset(76, 138), 1.2), (Offset(126, 136), 3.8)], 5),
    const SciTextPart('넣기 전: 찌그러짐', Offset(100, 200), size: 12),
    const SciArrowPart(Offset(170, 120), Offset(220, 120), kSciInk, label: '뜨거운 물'),
    const SciRectPart(Rect.fromLTWH(236, 130, 150, 80), _hotW, radius: 0),
    const SciCurvePart([Offset(236, 100), Offset(236, 210), Offset(386, 210), Offset(386, 100)], _glass, w: 2.4),
    const SciCirclePart(Offset(311, 120), 46, Color(0xFFFFFFFF)),
    const SciCirclePart(Offset(311, 120), 46, Color(0xFFB9B0A3), filled: false),
    ..._moving(const [(Offset(293, 100), .4), (Offset(329, 96), 2.6), (Offset(311, 124), 5.3), (Offset(287, 138), 1.2), (Offset(337, 138), 3.8)], 14),
    const SciTextPart('넣은 뒤: 둥글게 펴짐', Offset(311, 232), size: 12),
    const SciTextPart('입자 수 5개 그대로 · 화살표 길이 = 빠르기', Offset(200, 20), size: 11, color: kSciSoft),
  ], h: 246),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '입자로 보는 기체의 성질', nodes: [
    CausalNode(CausalRole.cause, '입자 충돌\n= 압력', detail: '모든 방향으로 작용'),
    CausalNode(CausalRole.process, '산 위 기압↓\n→ 부피↑', detail: '보일 법칙(온도 일정)'),
    CausalNode(CausalRole.process, '물 온도↑\n→ 부피↑', detail: '샤를 법칙(압력 일정)'),
    CausalNode(CausalRole.result, '봉지가 부풀고\n공이 펴짐', detail: '입자 크기 · 수는 그대로'),
  ]),
};

final _links = sciLinkNodes(const [
  '기체의 성질', '기체의 압력', '압력과 부피', '온도와 부피', '생활 속 기체', '입자의 운동',
  '초3 · 물질의 상태', '중3 · 날씨(기압)', '중1 · 열', '중1 · 상태 변화', '고등 · 화학',
]);

void _addVariants() {
  for (final k in const [60, 120, 240]) {
    _graphs['boyle@k$k'] = _boyleV(k);
  }
  for (final v in const [273, 546]) {
    _graphs['charles@v$v'] = _charlesV(v);
  }
  for (final k in const [1, 2]) {
    _bars['press@k$k'] = _pressV(k);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG1u06Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u6', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g1u6_gas.webp', 'assets/images/mid_science/v2/msci_g1u6_mountain.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u6', _acc, chains: _chains);
  sciRegisterLinks('u6', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (5, 9), (4, 10)]);
}
