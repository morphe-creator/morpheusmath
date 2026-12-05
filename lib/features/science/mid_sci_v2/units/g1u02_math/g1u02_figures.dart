/// 중과 (2) 생물의 구성과 다양성 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u2_xxx:이름 | 설명` 으로 부른다. [registerMidSciG1u02Figures] 가 등록한다.
/// 세포 그림은 모식도(실제 크기 비율 아님). 현미경 시야 그림은 배율 2.5배 → 지름 방향 세포 수 2.5분의 1(10개 → 4개)로 정확히 맞춘다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g1.color;
const _accC = Color(0xFF229B64);
const _wall = Color(0xFF7A9A3A);
const _mem = Color(0xFF8C8478);
const _nuc = Color(0xFF8E6BBF);
const _chl = Color(0xFF3FA34D);
const _mito = Color(0xFFE08A3C);
const _cyto = Color(0xFFF6F3E8);
const _plantOnly = kSciGreen;

const kMidSciG1u02FigureNames = [
  'u2_photo', 'u2_graph', 'u2_bars', 'u2_diagram', 'u2_links', 'u2_chain',
];

bool _registered = false;

/// 습지 복원 뒤 새의 종 수: s0 + d × t (t = 0 · 2 · 4 · 6 · 8년).
SciGraphSpec _birdV(int s0, int d) {
  final top = ((s0 + 8 * d) / 10).ceil() * 10 + 10;
  return SciGraphSpec(
    xLabel: '복원 후 지난 기간(년)',
    yLabel: '새의 종 수(종)',
    xMax: 10,
    yMax: top.toDouble(),
    xTicks: const [0, 2, 4, 6, 8, 10],
    yTicks: [for (var v = 0; v <= top; v += 10) v.toDouble()],
    series: [
      SciSeries('', _accC, [for (var t = 0; t <= 8; t += 2) Offset(t.toDouble(), (s0 + d * t).toDouble())], dots: true),
    ],
    note: '같은 계절 · 같은 구역 조사',
  );
}

const _animals = ['참개구리', '청둥오리', '왜가리', '소금쟁이'];
const _counts = [
  [10, 15, 5, 20],
  [20, 10, 5, 15],
  [5, 20, 15, 10],
];
const _barC = [Color(0xFF6DB56D), Color(0xFF5B8FD6), Color(0xFF9A8CC8), Color(0xFFD9A441)];

SciBarsSpec _countV(int set) => SciBarsSpec(
      title: '습지 조사 구역의 동물(모두 50마리)',
      items: [for (var i = 0; i < 4; i++) (_animals[i], _counts[set][i].toDouble(), _barC[i])],
      max: 25,
      unit: '마리',
    );

final _graphs = <String, SciGraphSpec>{'bird': _birdV(40, 5)};
final _bars = <String, SciBarsSpec>{'count': _countV(0)};

/// 무당벌레: 등딱지 [shell], 점 [n]개(대칭 배치).
List<SciPart> _bug(Offset c, double r, int n, {Color shell = const Color(0xFFD9442B), Color dot = const Color(0xFF2A241C)}) {
  const spots = [(-.45, -.2), (.45, -.2), (-.4, .35), (.4, .35), (0, .55), (-.15, -.5), (.15, -.5), (-.6, .1), (.6, .1)];
  return [
    SciCirclePart(c.translate(0, -r * .95), r * .42, const Color(0xFF2A241C)),
    SciCirclePart(c, r, shell),
    SciCurvePart([c.translate(0, -r), c.translate(0, r)], const Color(0xFF2A241C), w: 1.2),
    for (final (x, y) in spots.take(n)) SciCirclePart(c.translate(x * r, y * r), r * .17, dot),
  ];
}

/// 원 [c] · 반지름 [r] 안에 들어가는 벽돌 세포(지름 방향 [n]개).
List<SciPart> _field(Offset c, double r, int n) {
  final w = 2 * r / n, h = w * .62;
  final parts = <SciPart>[SciCirclePart(c, r, const Color(0xFFFBF7EC))];
  for (var row = -12; row <= 12; row++) {
    final y0 = c.dy - h / 2 + row * h;
    final shift = row.isOdd ? w / 2 : 0.0;
    for (var col = -n; col <= n; col++) {
      final x0 = c.dx - r + col * w + shift;
      final rect = Rect.fromLTWH(x0, y0, w, h);
      if ([rect.topLeft, rect.topRight, rect.bottomLeft, rect.bottomRight].every((p) => (p - c).distance <= r + 1.5)) {
        parts.add(SciRectPart(rect.deflate(.6), const Color(0xFFF1E3C0), line: const Color(0xFFB8A27A), radius: 1));
        parts.add(SciCirclePart(rect.center, math.max(1.2, w * .09), const Color(0xFFA77FC9)));
      }
    }
  }
  parts.add(SciCirclePart(c, r, kSciInk, filled: false));
  return parts;
}

List<SciPart> _arrowPair(Offset label, Offset a, Offset b, double gap) => [
      SciArrowPart(label.translate(-gap, 0), a, kSciSoft, w: 1.2),
      SciArrowPart(label.translate(gap, 0), b, kSciSoft, w: 1.2),
    ];

final _diagrams = <String, SciDiagramSpec>{
  'cells': SciDiagramSpec([
    // 식물 세포
    SciRectPart(const Rect.fromLTRB(20, 45, 150, 195), _wall.withValues(alpha: .25), line: _wall, radius: 4),
    SciRectPart(const Rect.fromLTRB(26, 51, 144, 189), _cyto, line: _mem, radius: 3),
    const SciCirclePart(Offset(85, 110), 16, _nuc),
    for (final o in const [Offset(46, 72), Offset(124, 74), Offset(48, 166), Offset(116, 160), Offset(128, 124)]) SciCirclePart(o, 7, _chl),
    for (final o in const [Offset(60, 136), Offset(128, 180)]) ...[SciCirclePart(o, 5, _mito)],
    // 동물 세포
    SciCurvePart([for (var i = 0; i < 48; i++) Offset(315 + 70 * math.cos(2 * math.pi * i / 48), 120 + 62 * math.sin(2 * math.pi * i / 48))], _mem, w: 2, closed: true, fill: _cyto),
    const SciCirclePart(Offset(315, 112), 16, _nuc),
    for (final o in const [Offset(285, 160), Offset(350, 150), Offset(296, 82), Offset(345, 90)]) SciCirclePart(o, 5, _mito),
    // 가운데 이름(양쪽 모두)
    const SciTextPart('핵', Offset(200, 110), size: 12),
    ..._arrowPair(const Offset(200, 110), const Offset(103, 110), const Offset(297, 112), 12),
    const SciTextPart('세포막', Offset(200, 146), size: 11),
    ..._arrowPair(const Offset(200, 146), const Offset(146, 146), const Offset(256, 146), 22),
    const SciTextPart('미토콘드리아', Offset(200, 184), size: 11),
    ..._arrowPair(const Offset(200, 184), const Offset(135, 181), const Offset(290, 163), 38),
    // 식물 세포에만
    const SciTextPart('세포벽', Offset(40, 24), size: 11, color: _plantOnly),
    SciArrowPart(const Offset(40, 32), const Offset(30, 46), _plantOnly, w: 1.2),
    const SciTextPart('엽록체', Offset(124, 24), size: 11, color: _plantOnly),
    SciArrowPart(const Offset(124, 32), const Offset(124, 65), _plantOnly, w: 1.2),
    const SciTextPart('초록 글자: 식물 세포에만 있음', Offset(315, 24), size: 11, color: _plantOnly),
    const SciTextPart('식물 세포', Offset(85, 216), size: 12),
    const SciTextPart('동물 세포', Offset(315, 216), size: 12),
    const SciTextPart('모식도(실제 크기 비율 아님)', Offset(200, 240), size: 11, color: kSciSoft),
  ]),
  'levels': SciDiagramSpec([
    for (final (row, title, names, eg, diff) in const [
      (0, '동물 (예: 사람)', ['세포', '조직', '기관', '기관계', '개체'], ['근육 세포', '근육 조직', '위', '소화계', '사람'], [2, 3]),
      (1, '식물 (예: 식물 한 그루)', ['세포', '조직', '조직계', '기관', '개체'], ['표피 세포', '표피 조직', '표피 조직계', '잎', '식물'], [2, 3]),
    ]) ...[
      SciTextPart(title, Offset(200, 28.0 + row * 104), size: 12, color: kSciInk),
      for (var i = 0; i < 5; i++) ...[
        SciBoxPart(names[i], Offset(44.0 + 78 * i, 60.0 + row * 104), diff.contains(i) ? kSciWarm : _accC, w: 64, h: 30, filled: diff.contains(i), size: 12),
        SciTextPart(eg[i], Offset(44.0 + 78 * i, 88.0 + row * 104), size: 11, color: kSciSoft),
        if (i < 4) SciArrowPart(Offset(77.0 + 78 * i, 60.0 + row * 104), Offset(89.0 + 78 * i, 60.0 + row * 104), kSciSoft, w: 1.6),
      ],
    ],
    const SciTextPart('주황: 동물과 식물이 다른 단계(기관계는 동물만 · 조직계는 식물만)', Offset(200, 236), size: 11, color: kSciWarm),
  ]),
  'scope': SciDiagramSpec([
    ..._field(const Offset(105, 115), 80, 10),
    ..._field(const Offset(295, 115), 80, 4),
    SciCurvePart(const [Offset(25, 115), Offset(185, 115)], kSciHot, w: 1.4),
    SciCurvePart(const [Offset(215, 115), Offset(375, 115)], kSciHot, w: 1.4),
    const SciTextPart('총배율 40배 · 지름에 10개', Offset(105, 212), size: 11),
    const SciTextPart('총배율 100배 · 지름에 4개', Offset(295, 212), size: 11),
    const SciTextPart('배율 2.5배 → 지름 방향 세포 수 2.5분의 1 (빨간 선: 시야 지름)', Offset(200, 238), size: 11, color: kSciHot),
  ]),
  'diversity': SciDiagramSpec([
    for (final (x, t) in const [(70.0, '종 다양성'), (200.0, '유전적 다양성'), (330.0, '생태계 다양성')]) ...[
      SciRectPart(Rect.fromLTWH(x - 60, 40, 120, 150), const Color(0xFFFBF8F0), line: const Color(0xFFD8CDB8), radius: 8),
      SciTextPart(t, Offset(x, 24), size: 12, color: _accC),
    ],
    // 종: 서로 다른 생물(모양 · 색)
    const SciCirclePart(Offset(45, 75), 12, Color(0xFF6DB56D)),
    SciCurvePart(const [Offset(95, 62), Offset(108, 86), Offset(82, 86)], const Color(0xFF5B8FD6), closed: true, fill: Color(0xFF5B8FD6)),
    const SciRectPart(Rect.fromLTWH(34, 108, 22, 22), Color(0xFFD9A441), radius: 3),
    ..._bug(const Offset(95, 122), 11, 7),
    SciCurvePart(const [Offset(36, 168), Offset(46, 150), Offset(56, 168)], const Color(0xFF3E8E5A), closed: true, fill: Color(0xFF3E8E5A)),
    const SciCirclePart(Offset(95, 162), 9, Color(0xFF9A8CC8)),
    // 유전적: 같은 종 무당벌레, 무늬 다름
    ..._bug(const Offset(172, 75), 12, 2),
    ..._bug(const Offset(228, 75), 12, 7),
    ..._bug(const Offset(172, 125), 12, 0),
    ..._bug(const Offset(228, 125), 12, 4, shell: const Color(0xFF2A241C), dot: const Color(0xFFD9442B)),
    ..._bug(const Offset(200, 168), 12, 9, shell: const Color(0xFFE8A33C)),
    // 생태계
    for (final (i, (n, c)) in const [('숲', Color(0xFF6DB56D)), ('습지', Color(0xFF7FC4B8)), ('바다', Color(0xFF5B8FD6))].indexed) ...[
      SciRectPart(Rect.fromLTWH(280, 50.0 + 46 * i, 100, 38), c, radius: 6),
      SciTextPart(n, Offset(330, 69.0 + 46 * i), size: 12, color: Colors.white),
    ],
    const SciTextPart('서로 다른 종이\n많고 고르게', Offset(70, 214), size: 11, color: kSciSoft),
    const SciTextPart('같은 종 안의 차이\n(변이)', Offset(200, 214), size: 11, color: kSciSoft),
    const SciTextPart('여러 종류의\n생태계', Offset(330, 214), size: 11, color: kSciSoft),
  ]),
  'taxa': SciDiagramSpec([
    for (final (i, t) in const ['계: 동물계', '문: 척삭동물문', '강: 포유강', '목: 식육목', '과: 개과', '속: 개속', '종: 늑대'].indexed) ...[
      SciRectPart(Rect.fromLTRB(10.0 + 16 * i, 8.0 + 22 * i, 390.0 - 16 * i, 242.0 - 6 * i), Color.lerp(const Color(0xFFF3F7EE), const Color(0xFFBFE0C4), i / 6)!, line: const Color(0xFF8DBF95), radius: 6),
      SciTextPart(t, i < 6 ? Offset(62.0 + 16 * i, 19.0 + 22 * i) : const Offset(200, 175), size: i < 6 ? 10 : 14, color: i < 6 ? kSciInk : const Color(0xFF1E6B3A)),
    ],
    const SciTextPart('바깥일수록 큰 무리 · 안쪽일수록 가까운 생물', Offset(286, 19), size: 11, color: kSciSoft),
  ]),
  'kingdoms': SciDiagramSpec([
    for (final (x0, x1) in const [(8.0, 74.0), (86.0, 388.0)]) ...[
      SciCurvePart([Offset(x0, 38), Offset(x1, 38)], kSciSoft, w: 1.4),
      SciCurvePart([Offset(x0, 38), Offset(x0, 46)], kSciSoft, w: 1.4),
      SciCurvePart([Offset(x1, 38), Offset(x1, 46)], kSciSoft, w: 1.4),
    ],
    const SciTextPart('핵막 없음', Offset(42, 26), size: 11, color: kSciSoft),
    const SciTextPart('핵막 있음', Offset(238, 26), size: 11, color: kSciSoft),
    for (final (i, (n, f, e, c)) in const [
      ('원핵생물계', '핵막 없음\n단세포', '세균\n대장균', Color(0xFF9A8CC8)),
      ('원생생물계', '대부분 단세포\n기관 발달 X', '짚신벌레\n미역', Color(0xFF5BA8C8)),
      ('균계', '포자 · 분해해\n양분 얻음', '버섯\n곰팡이', Color(0xFFC8945B)),
      ('식물계', '광합성\n세포벽', '소나무\n고사리', Color(0xFF3E8E5A)),
      ('동물계', '먹이 섭취\n운동', '사람 · 개구리', Color(0xFFD9442B)),
    ].indexed) ...[
      SciBoxPart(n, Offset(42.0 + 78 * i, 70), c, w: 72, h: 30, filled: true, size: 11),
      SciTextPart(f, Offset(42.0 + 78 * i, 118), size: 11, maxW: 74),
      SciTextPart(e, Offset(42.0 + 78 * i, 162), size: 11, color: kSciSoft, maxW: 76),
    ],
    const SciTextPart('분류 기준: 핵막 · 세포 수 · 양분을 얻는 방법', Offset(200, 214), size: 11, color: _accC),
  ]),
  'mule': SciDiagramSpec([
    const SciBoxPart('말', Offset(100, 60), Color(0xFF8A5A33), w: 90, h: 36, size: 14),
    const SciBoxPart('당나귀', Offset(300, 60), Color(0xFF7D7366), w: 90, h: 36, size: 14),
    const SciTextPart('×', Offset(200, 60), size: 20, color: kSciHot),
    SciArrowPart(const Offset(110, 82), const Offset(180, 132), kSciSoft, w: 1.8),
    SciArrowPart(const Offset(290, 82), const Offset(220, 132), kSciSoft, w: 1.8),
    const SciBoxPart('노새', Offset(200, 152), Color(0xFF9A6B4A), w: 100, h: 36, filled: true, size: 14),
    SciArrowPart(const Offset(200, 174), const Offset(200, 196), kSciHot, w: 1.8),
    const SciTextPart('새끼를 낳지 못함(번식 능력 없음) → 말과 당나귀는 다른 종', Offset(200, 216), size: 12, color: kSciHot),
  ]),
  'onion': SciDiagramSpec([
    for (final (x0, chl) in const [(24.0, false), (214.0, true)]) ...[
      for (var i = 0; i < 3; i++) ...[
        SciRectPart(Rect.fromLTWH(x0 + 54.0 * i, 70, 54, 90), _wall.withValues(alpha: .2), line: _wall, radius: 2),
        SciCirclePart(Offset(x0 + 27 + 54.0 * i, 100), 7, _nuc),
        if (chl) for (final (dx, dy) in const [(-14.0, 130.0), (12.0, 128.0), (-10.0, 148.0), (14.0, 146.0), (0.0, 82.0)]) SciCirclePart(Offset(x0 + 27 + 54.0 * i + dx, dy), 5, _chl),
      ],
    ],
    const SciTextPart('양파 비늘잎 표피 세포', Offset(105, 52), size: 12),
    const SciTextPart('잎의 세포', Offset(295, 52), size: 12),
    const SciTextPart('세포벽 있음 · 엽록체 거의 없음\n땅속이라 빛을 받지 않음', Offset(105, 190), size: 11, color: kSciSoft, maxW: 180),
    const SciTextPart('세포벽 있음 · 엽록체 많음\n햇빛을 받아 광합성', Offset(295, 190), size: 11, color: _chl, maxW: 180),
    for (final x in const [262.0, 295.0, 328.0]) SciArrowPart(Offset(x, 14), Offset(x, 34), kSciSun, w: 2),
    const SciTextPart('둘 다 세포벽이 있어 식물 세포', Offset(200, 236), size: 11, color: kSciInk),
  ]),
  'ladybug': SciDiagramSpec([
    for (final (i, (n, shell, dot, label)) in const [
      (2, Color(0xFFD9442B), Color(0xFF2A241C), '점 2개'),
      (7, Color(0xFFD9442B), Color(0xFF2A241C), '점 7개'),
      (0, Color(0xFFD9442B), Color(0xFF2A241C), '점 없음'),
      (4, Color(0xFF2A241C), Color(0xFFD9442B), '검은 바탕 · 빨간 점'),
      (9, Color(0xFFE8A33C), Color(0xFF2A241C), '주황 바탕 · 점 9개'),
      (2, Color(0xFF2A241C), Color(0xFFE8A33C), '검은 바탕 · 주황 점'),
    ].indexed) ...[
      ..._bug(Offset(70.0 + 130 * (i % 3), i < 3 ? 70 : 158), 22, n, shell: shell, dot: dot),
      SciTextPart(label, Offset(70.0 + 130 * (i % 3), i < 3 ? 106 : 194), size: 11, color: kSciSoft),
    ],
    const SciTextPart('모두 같은 종(서로 짝짓기해 번식 가능) · 무늬 차이 = 변이', Offset(200, 234), size: 11, color: _accC),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '세포에서 생물다양성까지', nodes: [
    CausalNode(CausalRole.cause, '세포\n기본 단위', detail: '핵 · 세포막 · 미토콘드리아'),
    CausalNode(CausalRole.process, '세포가 모여\n개체를 이룸', detail: '조직 · 기관(계) · 조직계'),
    CausalNode(CausalRole.process, '같은 종도\n변이가 있음', detail: '유전적 다양성'),
    CausalNode(CausalRole.result, '종 · 생태계가\n어우러짐', detail: '생물다양성'),
  ]),
};

final _links = sciLinkNodes(const [
  '구성과 다양성', '세포', '분류와 보전', '구성 단계', '생물다양성', '변이',
  '초6 · 식물의 구조', '초5 · 다양한 생물', '중2 · 동물과 에너지', '중2 · 식물과 에너지', '중3 · 생식과 유전',
]);

void _addVariants() {
  for (final (s0, d) in const [(30, 5), (40, 5), (20, 10)]) {
    _graphs['bird@s${s0}d$d'] = _birdV(s0, d);
  }
  for (var k = 0; k < 3; k++) {
    _bars['count@c$k'] = _countV(k);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG1u02Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u2', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g1u2_cells.webp', 'assets/images/mid_science/v2/msci_g1u2_wetland.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u2', _acc, chains: _chains);
  sciRegisterLinks('u2', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (3, 9), (5, 10)]);
}
