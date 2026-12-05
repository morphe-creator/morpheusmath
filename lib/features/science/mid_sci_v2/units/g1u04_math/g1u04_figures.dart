/// 중과 (4) 물질의 상태 변화 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u4_xxx:이름 | 설명` 으로 부른다. [registerMidSciG1u04Figures] 가 등록한다.
/// 입자 그림은 세 상태 모두 같은 크기의 입자(반지름 7)로 그리고, 배열 · 간격만 다르게 한다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g1.color;
const _water = Color(0xFF5FA8E8);
const _ink = Color(0xFF2F4FB8);
const _glass = Color(0xFF8C8478);
const _p = Color(0xFF6A8FD8);

const kMidSciG1u04FigureNames = [
  'u4_photo', 'u4_graph', 'u4_bars', 'u4_diagram', 'u4_links', 'u4_chain',
];

bool _registered = false;

/// 가열 곡선: 20 °C → [mp] (t1 분) → [mp] 유지 [dur] 분 → +20 °C(2분). 일정한 불이라 직선.
SciGraphSpec _meltV(int mp, int t1, int dur) {
  final t2 = t1 + dur;
  final xMax = t2 + 4; // 데이터 끝(t2 + 2) + 한 눈금
  return SciGraphSpec(
    xLabel: '가열 시간(분)',
    yLabel: '온도(°C)',
    xMax: xMax.toDouble(),
    yMax: 100,
    xTicks: [for (var x = 0; x <= xMax; x += 2) x.toDouble()],
    yTicks: const [0, 20, 40, 60, 80, 100],
    series: [
      SciSeries('', _acc, [const Offset(0, 20), Offset(t1.toDouble(), mp.toDouble()), Offset(t2.toDouble(), mp.toDouble()), Offset(t2 + 2.0, mp + 20.0)]),
      SciSeries('고체', kSciSoft, const [], labelAt: Offset(t1 / 2 - .2, (20 + mp) / 2 + 9)),
      SciSeries('고체 + 액체', kSciSoft, const [], labelAt: Offset((t1 + t2) / 2, mp + 8.0)),
      SciSeries('액체', kSciSoft, const [], labelAt: Offset(t2 + .3, mp + 18.0)),
    ],
    note: '약한 불로 일정하게 가열',
  );
}

/// 냉각 곡선: 70 °C → 50 °C(2분, 점점 느리게) → 50 °C 유지(2~8분) → 실온 쪽으로 점점 느리게.
SciGraphSpec _coolV() => SciGraphSpec(
      xLabel: '식힌 시간(분)',
      yLabel: '온도(°C)',
      xMax: 14,
      yMax: 100,
      xTicks: const [0, 2, 4, 6, 8, 10, 12, 14],
      yTicks: const [0, 20, 40, 60, 80, 100],
      series: [
        SciSeries('', _acc, [
          for (var i = 0; i <= 8; i++) Offset(i / 4, 50 + 20 * (math.exp(-1.2 * i / 4) - math.exp(-2.4)) / (1 - math.exp(-2.4))),
          const Offset(8, 50),
          for (var i = 1; i <= 24; i++) Offset(8 + i / 4, 20 + 30 * math.exp(-.28 * i / 4)),
        ]),
        const SciSeries('액체', kSciSoft, [], labelAt: Offset(1.2, 70)),
        const SciSeries('액체 + 고체', kSciSoft, [], labelAt: Offset(5, 58)),
        const SciSeries('고체', kSciSoft, [], labelAt: Offset(11.5, 44)),
      ],
      note: '실온(20 °C)에서 식힘',
    );

/// 온도별 1시간 증발량(g).
SciBarsSpec _evapV(List<int> g) => SciBarsSpec(
      title: '온도에 따른 1시간 증발량',
      items: [for (var i = 0; i < 4; i++) ('${10 + 10 * i} °C', g[i].toDouble(), Color.lerp(const Color(0xFF9CC7EE), const Color(0xFFD9442B), i / 3)!)],
      max: 10,
      unit: 'g',
    );

/// 입자(같은 크기).
List<SciPart> _dots(List<Offset> at, Color c) => [for (final o in at) SciCirclePart(o, 7, c)];

/// 상자 안 고체 · 액체 · 기체 입자 좌표.
List<Offset> _solid(double x0, double y0) => [for (var r = 0; r < 5; r++) for (var c = 0; c < 5; c++) Offset(x0 + 22 + c * 16, y0 + 54 + r * 16)];
List<Offset> _liquid(double x0, double y0) => const [
      Offset(24, 112), Offset(41, 108), Offset(58, 115), Offset(76, 110), Offset(93, 114),
      Offset(30, 128), Offset(47, 125), Offset(65, 131), Offset(83, 127), Offset(100, 130),
      Offset(22, 144), Offset(40, 142), Offset(57, 147), Offset(74, 144), Offset(92, 146),
      Offset(30, 160), Offset(48, 158), Offset(66, 162), Offset(84, 159), Offset(101, 161),
      Offset(24, 176), Offset(42, 175), Offset(60, 177), Offset(78, 176), Offset(96, 176),
    ].map((o) => Offset(o.dx + x0, o.dy + y0)).toList();
List<Offset> _gas(double x0, double y0) => const [
      Offset(24, 34), Offset(86, 46), Offset(52, 78), Offset(98, 100), Offset(28, 116), Offset(76, 140),
    ].map((o) => Offset(o.dx + x0, o.dy + y0)).toList();

/// 비커(위가 열린 사각형).
List<SciPart> _beaker(double x0, double y0, double w, double h, {double level = .8, Color fill = const Color(0x335FA8E8)}) => [
      SciRectPart(Rect.fromLTWH(x0, y0 + h * (1 - level), w, h * level), fill, radius: 2),
      SciCurvePart([Offset(x0, y0), Offset(x0, y0 + h), Offset(x0 + w, y0 + h), Offset(x0 + w, y0)], _glass, w: 2.4),
    ];

/// 잉크 입자(퍼진 정도 [spread] 0~1).
List<SciPart> _inkCloud(Offset c, double spread, int n) {
  final r = math.Random(7);
  return [
    for (var i = 0; i < n; i++)
      SciCirclePart(Offset(c.dx + (r.nextDouble() * 2 - 1) * (8 + 52 * spread), c.dy + (r.nextDouble() * 2 - 1) * (6 + 44 * spread)), 3.2, _ink),
  ];
}

double dm(double a, double b) => math.min(a, b);

/// 확대 원 안 벌집 배열(꼭짓점 = 입자, 원 반지름 [r] 안쪽만).
List<Offset> _hexMag(Offset c, double r) {
  const e = 12.0; // 육각형 한 변
  final w = math.sqrt(3) * e;
  final p = <Offset>[];
  for (var row = -3; row <= 3; row++) {
    for (var col = -3; col <= 3; col++) {
      final cx = c.dx + col * w + (row.isOdd ? w / 2 : 0), cy = c.dy + row * 1.5 * e;
      for (var k = 0; k < 6; k++) {
        final o = Offset(cx + e * math.cos(k * math.pi / 3 + math.pi / 6), cy + e * math.sin(k * math.pi / 3 + math.pi / 6));
        if ((o - c).distance < r && p.every((q) => (q - o).distance > 3)) p.add(o);
      }
    }
  }
  return p;
}

List<SciPart> _hexBonds(List<Offset> p) => [
      for (var i = 0; i < p.length; i++)
        for (var j = i + 1; j < p.length; j++)
          if ((p[i] - p[j]).distance < 13.5) SciCurvePart([p[i], p[j]], const Color(0xFF8FB8E8), w: 2),
    ];

final _graphs = <String, SciGraphSpec>{'melt': _meltV(50, 2, 6), 'cool': _coolV()};

final _bars = <String, SciBarsSpec>{'evap': _evapV(const [2, 3, 5, 8])};

final _diagrams = <String, SciDiagramSpec>{
  'diffuse': SciDiagramSpec([
    ..._beaker(50, 50, 120, 150),
    ..._inkCloud(const Offset(110, 92), 0, 26),
    const SciTextPart('떨어뜨린 직후', Offset(110, 230)),
    ..._beaker(230, 50, 120, 150),
    ..._inkCloud(const Offset(290, 136), 1, 26),
    const SciTextPart('10분 뒤(젓지 않음)', Offset(290, 230)),
    const SciArrowPart(Offset(180, 125), Offset(220, 125), kSciInk),
    const SciTextPart('파란 점: 잉크 입자(물 입자는 생략)', Offset(200, 20), color: kSciSoft, size: 11),
  ], h: 240),
  'states': SciDiagramSpec([
    for (final (x0, t) in const [(10.0, '고체'), (145.0, '액체'), (280.0, '기체')]) ...[
      SciRectPart(Rect.fromLTWH(x0, 40, 115, 160), const Color(0xFFF6F2EA), line: kSciSoft),
      SciTextPart(t, Offset(x0 + 57, 22), size: 14),
    ],
    ..._dots(_solid(10, 40), _p),
    ..._dots(_liquid(145, 0), _p),
    ..._dots(_gas(280, 40), _p),
    for (final (a, b) in const [(Offset(312, 70), Offset(330, 58)), (Offset(372, 82), Offset(384, 64)), (Offset(340, 114), Offset(360, 124)), (Offset(386, 136), Offset(388, 156)), (Offset(316, 152), Offset(298, 164)), (Offset(364, 176), Offset(384, 184))])
      SciArrowPart(a, b, kSciHot, w: 1.6),
    const SciTextPart('규칙적 · 제자리 진동', Offset(67, 218), size: 11, maxW: 120),
    const SciTextPart('불규칙 · 자리 바꿈', Offset(202, 218), size: 11, maxW: 120),
    const SciTextPart('멀리 · 빠르게 운동', Offset(337, 218), size: 11, maxW: 120),
  ], h: 236),
  'syringe': SciDiagramSpec([
    for (final (y0, t, gas) in const [(30.0, '공기', true), (140.0, '물', false)]) ...[
      SciRectPart(Rect.fromLTWH(90, y0, 220, 50), gas ? const Color(0xFFF6F2EA) : const Color(0x335FA8E8), line: _glass, radius: 4),
      SciRectPart(Rect.fromLTWH(310, y0 + 18, 26, 14), _glass, radius: 2),
      SciRectPart(Rect.fromLTWH(gas ? 150 : 98, y0 + 4, 10, 42), const Color(0xFF7D7366), radius: 2),
      SciRectPart(Rect.fromLTWH(gas ? 40 : 0, y0 + 20, gas ? 110 : 98, 10), const Color(0xFF7D7366), radius: 2),
      SciTextPart(t, Offset(360, y0 + 25), size: 13),
    ],
    ..._dots(const [Offset(178, 44), Offset(206, 66), Offset(232, 42), Offset(258, 64), Offset(286, 46), Offset(296, 68)], _p),
    ..._dots([for (var c = 0; c < 12; c++) for (var r = 0; r < 3; r++) Offset(116 + c * 16.0 + (r.isOdd ? 6 : 0), 152 + r * 13.0)], _water),
    const SciArrowPart(Offset(10, 55), Offset(36, 55), kSciHot, label: '누름'),
    const SciTextPart('쑥 들어감: 입자 사이 빈 공간이 줄어듦', Offset(200, 104), color: kSciHot, size: 11),
    const SciTextPart('거의 안 들어감: 입자 사이가 이미 가까움', Offset(200, 214), color: _ink, size: 11),
  ], h: 230),
  'cycle': const SciDiagramSpec([
    SciBoxPart('고체', Offset(200, 34), Color(0xFF6A8FD8), w: 80, filled: true, size: 14),
    SciBoxPart('액체', Offset(70, 200), Color(0xFF5FA8E8), w: 80, filled: true, size: 14),
    SciBoxPart('기체', Offset(330, 200), Color(0xFFB0A0D8), w: 80, filled: true, size: 14),
    SciArrowPart(Offset(170, 54), Offset(84, 180), kSciHot),
    SciArrowPart(Offset(100, 180), Offset(186, 54), _ink),
    SciTextPart('융해', Offset(100, 104), color: kSciHot),
    SciTextPart('응고', Offset(172, 116), color: _ink),
    SciArrowPart(Offset(112, 192), Offset(288, 192), kSciHot),
    SciArrowPart(Offset(288, 212), Offset(112, 212), _ink),
    SciTextPart('기화', Offset(200, 178), color: kSciHot),
    SciTextPart('액화', Offset(200, 228), color: _ink),
    SciArrowPart(Offset(230, 54), Offset(316, 180), kSciHot),
    SciArrowPart(Offset(300, 180), Offset(214, 54), _ink),
    SciTextPart('승화(고체 → 기체)', Offset(332, 104), color: kSciHot, size: 11),
    SciTextPart('승화(기체 → 고체)', Offset(222, 152), color: _ink, size: 11),
    SciTextPart('빨강: 열 흡수 · 파랑: 열 방출', Offset(200, 252), color: kSciSoft, size: 11),
  ], h: 262),
  'candle': SciDiagramSpec([
    ..._beaker(50, 60, 110, 120, level: 0),
    const SciCurvePart([Offset(52, 100), Offset(80, 104), Offset(105, 124), Offset(130, 104), Offset(158, 100), Offset(158, 178), Offset(52, 178)], Color(0xFFC9A86A), closed: true, fill: Color(0xFFF2DFA8)),
    const SciCurvePart([Offset(46, 100), Offset(164, 100)], kSciHot, w: 1.4),
    const SciTextPart('녹았을 때 높이', Offset(105, 46), color: kSciHot, size: 11),
    const SciTextPart('양초: 굳으면 가운데가 꺼짐(부피 줄어듦)', Offset(105, 212), size: 11, maxW: 190),
    ..._beaker(240, 60, 110, 120, level: 0),
    const SciCurvePart([Offset(242, 100), Offset(270, 94), Offset(295, 84), Offset(320, 94), Offset(348, 100), Offset(348, 178), Offset(242, 178)], Color(0xFF7FB2E0), closed: true, fill: Color(0xFFDCEBFA)),
    const SciCurvePart([Offset(236, 110), Offset(354, 110)], kSciHot, w: 1.4),
    const SciTextPart('물이었을 때 높이', Offset(295, 46), color: kSciHot, size: 11),
    const SciTextPart('물: 얼면 위로 볼록(부피 늘어남)', Offset(295, 212), size: 11, maxW: 190),
  ], h: 232),
  'warm': SciDiagramSpec([
    ..._beaker(50, 50, 120, 150, fill: const Color(0x335FA8E8)),
    ..._inkCloud(const Offset(110, 96), .25, 26),
    const SciTextPart('찬물 10 °C', Offset(110, 230)),
    ..._beaker(230, 50, 120, 150, fill: const Color(0x33E8857A)),
    ..._inkCloud(const Offset(290, 128), .95, 26),
    const SciTextPart('뜨거운 물 60 °C', Offset(290, 230)),
    const SciTextPart('같은 시간(1분) 뒤', Offset(200, 24), color: kSciSoft),
  ], h: 240),
  // 같은 용기 두 개: 물 높이 H = 100, 얼음 높이 1.1H = 110(실제 부피 비율). 빈틈은 오른쪽 확대 원에서 따로.
  'ice': SciDiagramSpec([
    SciRectPart(const Rect.fromLTWH(20, 110, 100, 100), const Color(0xFF9CC7EE), radius: 0),
    SciRectPart(const Rect.fromLTWH(140, 100, 100, 110), const Color(0xFFDCEBFA), radius: 0),
    SciRectPart(const Rect.fromLTWH(20, 40, 100, 170), const Color(0x00FFFFFF), line: _glass, radius: 2),
    SciRectPart(const Rect.fromLTWH(140, 40, 100, 170), const Color(0x00FFFFFF), line: _glass, radius: 2),
    // 물 높이(H) 점선을 두 용기에 같이 그어 차이를 보이게
    for (var x = 14.0; x < 250; x += 10) SciCurvePart([Offset(x, 110), Offset(dm(x + 5, 250), 110)], kSciSoft, w: 1.4),
    const SciCurvePart([Offset(244, 100), Offset(252, 100), Offset(252, 110), Offset(244, 110)], kSciHot, w: 1.6),
    const SciTextPart('+0.1H', Offset(258, 88), color: kSciHot, size: 11),
    const SciTextPart('높이 H', Offset(70, 160), size: 13),
    const SciTextPart('약 1.1H', Offset(190, 160), size: 13),
    const SciTextPart('물(액체)', Offset(70, 24), size: 13),
    const SciTextPart('얼음(고체)', Offset(190, 24), size: 13),
    // 확대 표시: 얼음 속 작은 원 → 오른쪽 큰 원
    const SciCirclePart(Offset(214, 178), 13, kSciSoft, filled: false),
    const SciCurvePart([Offset(226, 172), Offset(276, 160)], kSciSoft, w: 1.2),
    const SciCirclePart(Offset(334, 150), 58, Color(0xFFF4F8FD)),
    ..._hexBonds(_hexMag(const Offset(334, 150), 50)),
    for (final o in _hexMag(const Offset(334, 150), 50)) SciCirclePart(o, 4.5, const Color(0xFF6A9BD8)),
    const SciCirclePart(Offset(334, 150), 58, kSciSoft, filled: false),
    const SciTextPart('확대: 얼음 속 입자 배열', Offset(334, 80), size: 11),
    const SciTextPart('입자 수는 물과 같아요', Offset(334, 224), size: 11, color: kSciSoft),
    const SciTextPart('육각형 사이에 빈틈', Offset(334, 238), size: 11, color: kSciSoft),
    const SciTextPart('같은 질량의 물이 얼면 부피가 약 1.1배', Offset(130, 232), size: 11, color: kSciSoft, maxW: 240),
  ], h: 250),
};

const _chains = <String, CausalChainSpec>{
  'flat': CausalChainSpec(title: '가열하는 동안 받은 열이 쓰이는 곳', nodes: [
    CausalNode(CausalRole.cause, '일정한 불로 가열', detail: '열이 계속 들어옴'),
    CausalNode(CausalRole.process, '고체: 운동 활발 → 온도 ↑', detail: '받은 열이 입자 운동에 쓰임'),
    CausalNode(CausalRole.process, '녹는 동안: 온도 일정', detail: '받은 열이 배열을 흐트러뜨리는 데 쓰임'),
    CausalNode(CausalRole.result, '다 녹은 뒤: 다시 온도 ↑', detail: '액체 입자 운동이 활발해짐'),
  ]),
  'answer': CausalChainSpec(title: '입자로 보는 상태 변화', nodes: [
    CausalNode(CausalRole.cause, '입자는 스스로 움직임', detail: '확산 · 증발'),
    CausalNode(CausalRole.process, '배열이 상태를 정함', detail: '고체 · 액체 · 기체'),
    CausalNode(CausalRole.process, '열이 출입하면 배열이 바뀜', detail: '흡수 · 방출'),
    CausalNode(CausalRole.result, '상태 변화(질량 그대로)', detail: '바뀌는 동안 온도 일정'),
  ]),
};

final _links = sciLinkNodes(const [
  '물질의 상태 변화', '세 가지 상태', '상태 변화', '열에너지 출입', '녹는점 · 끓는점', '입자의 운동',
  '초3 · 물질의 상태', '초4 · 물의 상태변화', '중1 · 열', '중1 · 기체의 성질', '고등 · 화학',
]);

void _addVariants() {
  for (final (mp, t1, dur) in const [(50, 2, 6), (40, 2, 4), (60, 4, 4), (40, 4, 6)]) {
    _graphs['melt@m${mp}t${t1}d$dur'] = _meltV(mp, t1, dur);
  }
  _bars['evap@a'] = _evapV(const [2, 3, 5, 8]);
  _bars['evap@b'] = _evapV(const [1, 2, 4, 6]);
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG1u04Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u4', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g1u4_diffusion.webp', 'assets/images/mid_science/v2/msci_g1u4_states.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u4', _acc, chains: _chains);
  sciRegisterLinks('u4', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (5, 9), (4, 10)]);
}
