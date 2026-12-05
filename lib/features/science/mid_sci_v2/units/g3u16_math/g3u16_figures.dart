/// 중3 (16) 화학 반응의 규칙성 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u16_xxx:이름 | 설명` 으로 부른다. [registerMidSciG3u16Figures] 가 등록한다.
/// 질량비: 구리 : 산소 = 4 : 1, 마그네슘 : 산소 = 3 : 2, 물 수소 : 산소 = 1 : 8. 부피비 2 : 1 : 2.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g3.color;

const kMidSciG3u16FigureNames = [
  'u16_photo', 'u16_graph', 'u16_bars', 'u16_diagram', 'u16_links', 'u16_chain',
];

bool _registered = false;

const _blue = Color(0xFF3E7FD0);
const _red = Color(0xFFD9442B);
const _green = Color(0xFF2E9E6B);
const _orange = Color(0xFFD9822B);
const _gray = Color(0xFF7A7A7A);

// ───────────── 그래프 · 막대 ─────────────

/// 마그네슘 질량(g)에 따른 산화 마그네슘(5/3 배) · 산소(2/3 배)의 질량.
SciGraphSpec _mgV(List<int> xs) => SciGraphSpec(
      xLabel: '마그네슘의 질량(g)',
      yLabel: '질량(g)',
      xMax: 12,
      yMax: 20,
      xTicks: const [0, 3, 6, 9, 12],
      yTicks: const [0, 5, 10, 15, 20],
      series: [
        SciSeries('산화 마그네슘', _orange, [const Offset(0, 0), for (final x in xs) Offset(x.toDouble(), x * 5 / 3)], dots: true, labelAt: const Offset(6.2, 12.6)),
        SciSeries('산소', _blue, [const Offset(0, 0), for (final x in xs) Offset(x.toDouble(), x * 2 / 3)], dots: true, labelAt: const Offset(9, 4.2)),
      ],
      note: '원점을 지나는 직선',
    );

/// 구리 질량(g)에 따른 산화 구리(5/4 배) · 산소(1/4 배)의 질량.
SciGraphSpec _cuV(List<int> xs) => SciGraphSpec(
      xLabel: '구리의 질량(g)',
      yLabel: '질량(g)',
      xMax: 16,
      yMax: 20,
      xTicks: const [0, 4, 8, 12, 16],
      yTicks: const [0, 5, 10, 15, 20],
      series: [
        SciSeries('산화 구리', _orange, [const Offset(0, 0), for (final x in xs) Offset(x.toDouble(), x * 5 / 4)], dots: true, labelAt: const Offset(8, 11.6)),
        SciSeries('산소', _blue, [const Offset(0, 0), for (final x in xs) Offset(x.toDouble(), x / 4)], dots: true, labelAt: const Offset(12, 4.4)),
      ],
      note: '원점을 지나는 직선',
    );

SciBarsSpec _gasV(int h) => SciBarsSpec(
      title: '반응하는 기체와 생성 기체의 부피',
      items: [
        ('수소', h.toDouble(), _blue),
        ('산소', h / 2, _red),
        ('수증기', h.toDouble(), _green),
      ],
      max: h * 1.2,
      unit: ' mL',
    );

final _graphs = <String, SciGraphSpec>{'mg': _mgV(const [3, 6, 9, 12]), 'cu': _cuV(const [4, 8, 12, 16])};
final _bars = <String, SciBarsSpec>{'gas': _gasV(20)};

// ───────────── 그림 ─────────────

SciPart _t(String s, double x, double y, {double size = 12, Color color = kSciInk, double maxW = 380}) => SciTextPart(s, Offset(x, y), size: size, color: color, maxW: maxW);

SciPart _h(double x, double y) => SciCirclePart(Offset(x, y), 10, _blue, label: 'H', size: 11);
SciPart _o(double x, double y) => SciCirclePart(Offset(x, y), 14, _red, label: 'O', size: 12);

/// 〔재료〕 + 〔재료〕 → 〔생성〕 한 줄.
List<SciPart> _eqRow(double y, String a, String b, String c, {double bw = 86}) => [
      SciBoxPart(a, Offset(58, y), _orange, w: bw, h: 38, size: 13),
      _t('+', 120, y, size: 18),
      SciBoxPart(b, Offset(182, y), _blue, w: bw, h: 38, size: 13),
      SciArrowPart(Offset(236, y), Offset(266, y), kSciInk, w: 2),
      SciBoxPart(c, Offset(338, y), _green, w: 110, h: 38, size: 13, filled: true),
    ];

final _diagrams = <String, SciDiagramSpec>{
  'change': SciDiagramSpec([
    _t('물리 변화', 100, 18, size: 14, color: _blue),
    _t('화학 변화', 300, 18, size: 14, color: _red),
    SciCurvePart(const [Offset(200, 8), Offset(200, 230)], const Color(0xFFD8CDB8), w: 1.4),
    const SciBoxPart('얼음', Offset(52, 70), _blue, w: 66, h: 36, size: 13),
    SciArrowPart(const Offset(88, 70), const Offset(116, 70), kSciInk, w: 2),
    const SciBoxPart('물', Offset(152, 70), _blue, w: 56, h: 36, size: 13),
    _t('물 분자는 그대로여서\n물의 성질이 같아요', 100, 130, color: kSciInk, maxW: 180),
    _t('모양 · 상태만 변해요', 100, 190, color: kSciSoft, maxW: 180),
    const SciBoxPart('철', Offset(250, 70), _red, w: 52, h: 36, size: 13),
    SciArrowPart(const Offset(280, 70), const Offset(306, 70), kSciInk, w: 2),
    const SciBoxPart('산화 철', Offset(346, 70), _red, w: 70, h: 36, size: 13, filled: true),
    _t('성질이 다른\n새 물질이 생겨요', 300, 130, color: kSciInk, maxW: 180),
    _t('원자의 짝이 바뀌어요', 300, 190, color: kSciSoft, maxW: 180),
  ]),
  'atoms': SciDiagramSpec([
    _t('반응 전', 100, 18, size: 13, color: kSciSoft, maxW: 150),
    _t('반응 후', 310, 18, size: 13, color: kSciSoft, maxW: 150),
    _h(45, 62), _h(65, 62), _h(45, 100), _h(65, 100),
    _o(125, 82), _o(153, 82),
    SciArrowPart(const Offset(186, 82), const Offset(222, 82), kSciInk, w: 2.4),
    _o(270, 70), _h(250, 88), _h(290, 88),
    _o(350, 70), _h(330, 88), _h(370, 88),
    _t('수소 원자 4개 · 산소 원자 2개', 100, 150, color: kSciInk, maxW: 190),
    _t('수소 원자 4개 · 산소 원자 2개', 310, 150, color: kSciInk, maxW: 190),
    _t('원자의 종류와 수는 그대로, 결합하는 짝만 바뀌어요', 200, 205, size: 13, color: _red, maxW: 390),
  ]),
  'closed': SciDiagramSpec([
    _t('닫힌 용기', 100, 14, size: 14, color: _blue),
    _t('열린 용기', 300, 14, size: 14, color: _red),
    SciCurvePart(const [Offset(200, 8), Offset(200, 232)], const Color(0xFFD8CDB8), w: 1.4),
    const SciRectPart(Rect.fromLTWH(60, 60, 80, 62), Color(0xFFE6F0FB), line: _blue),
    const SciRectPart(Rect.fromLTWH(260, 60, 80, 62), Color(0xFFFBEAE6), line: _red),
    SciArrowPart(const Offset(300, 60), const Offset(300, 36), _red, w: 2),
    _t('기체 4 g', 350, 44, color: _red, maxW: 70),
    _t('반응 용기', 100, 91, color: _blue, maxW: 80),
    _t('반응 용기', 300, 91, color: _red, maxW: 80),
    _t('반응 전 100 g', 100, 148, color: kSciInk, maxW: 150),
    _t('반응 후 100 g', 100, 174, color: kSciInk, maxW: 150),
    _t('질량이 같아요', 100, 208, size: 13, color: _blue, maxW: 150),
    _t('반응 전 100 g', 300, 148, color: kSciInk, maxW: 150),
    _t('반응 후 96 g', 300, 174, color: kSciInk, maxW: 150),
    _t('기체가 빠져나가요', 300, 208, size: 13, color: _red, maxW: 160),
  ]),
  'cu': SciDiagramSpec([
    ..._eqRow(50, '구리 4 g', '산소 1 g', '산화 구리 5 g'),
    ..._eqRow(120, '구리 8 g', '산소 2 g', '산화 구리 10 g'),
    _t('구리 : 산소 = 4 : 1', 200, 178, size: 15, color: _red),
    _t('구리가 2배가 되면 산소 · 산화 구리도 2배가 돼요', 200, 208, color: kSciInk),
  ]),
  'water': SciDiagramSpec([
    const SciBoxPart('물 9 g', Offset(200, 28), _green, w: 110, h: 34, size: 14, filled: true),
    SciArrowPart(const Offset(170, 46), const Offset(120, 82), kSciInk, w: 2),
    SciArrowPart(const Offset(230, 46), const Offset(280, 82), kSciInk, w: 2),
    const SciBoxPart('수소 1 g', Offset(100, 102), _blue, w: 90, h: 34, size: 13),
    const SciBoxPart('산소 8 g', Offset(300, 102), _red, w: 90, h: 34, size: 13),
    const SciRectPart(Rect.fromLTWH(60, 150, 20, 26), _blue),
    const SciRectPart(Rect.fromLTWH(84, 150, 160, 26), _red),
    _t('수소', 40, 163, color: _blue, maxW: 40),
    _t('산소', 266, 163, color: _red, maxW: 40),
    _t('수소 : 산소 = 1 : 8 (질량비)', 200, 204, size: 15, color: kSciInk),
    _t('물을 이루는 질량비는 늘 같아요', 200, 230, color: kSciSoft),
  ]),
  'eq': SciDiagramSpec([
    const SciBoxPart('2H₂', Offset(58, 50), _blue, w: 80, h: 42, size: 18),
    _t('+', 120, 50, size: 20),
    const SciBoxPart('O₂', Offset(182, 50), _red, w: 80, h: 42, size: 18),
    SciArrowPart(const Offset(236, 50), const Offset(266, 50), kSciInk, w: 2.2),
    const SciBoxPart('2H₂O', Offset(338, 50), _green, w: 110, h: 42, size: 18, filled: true),
    _t('수소 분자\n2개', 58, 100, color: _blue, maxW: 80),
    _t('산소 분자\n1개', 182, 100, color: _red, maxW: 80),
    _t('물 분자\n2개', 338, 100, color: _green, maxW: 100),
    _t('왼쪽: 수소 원자 4개 · 산소 원자 2개', 200, 150, color: kSciInk),
    _t('오른쪽: 수소 원자 4개 · 산소 원자 2개', 200, 174, color: kSciInk),
    _t('양쪽의 원자 수가 같도록 계수를 맞춰요', 200, 212, size: 14, color: _red),
  ]),
  'cells': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(20, 50, 100, 80), Color(0xFFE6F0FB), line: _blue),
    const SciRectPart(Rect.fromLTWH(150, 90, 100, 40), Color(0xFFFBEAE6), line: _red),
    const SciRectPart(Rect.fromLTWH(280, 50, 100, 80), Color(0xFFE5F5EC), line: _green),
    for (final p in const [Offset(46, 74), Offset(96, 74), Offset(46, 108), Offset(96, 108)]) SciCirclePart(p, 14, _blue, label: 'H₂', size: 12),
    for (final p in const [Offset(176, 110), Offset(226, 110)]) SciCirclePart(p, 14, _red, label: 'O₂', size: 12),
    for (final p in const [Offset(306, 74), Offset(356, 74), Offset(306, 108), Offset(356, 108)]) SciCirclePart(p, 14, _green, label: '물', size: 12),
    _t('+', 135, 100, size: 20),
    _t('→', 265, 100, size: 20),
    _t('수소 20 mL', 70, 150, color: _blue, maxW: 110),
    _t('산소 10 mL', 200, 150, color: _red, maxW: 110),
    _t('수증기 20 mL', 330, 150, color: _green, maxW: 110),
    _t('분자 4개', 70, 174, color: kSciInk, maxW: 90),
    _t('분자 2개', 200, 174, color: kSciInk, maxW: 90),
    _t('분자 4개', 330, 174, color: kSciInk, maxW: 90),
    _t('부피비 = 분자 수의 비 = 2 : 1 : 2', 200, 214, size: 14, color: kSciInk),
  ]),
  'heat': SciDiagramSpec([
    _t('발열 반응', 100, 16, size: 14, color: _red),
    _t('흡열 반응', 300, 16, size: 14, color: _blue),
    SciCurvePart(const [Offset(200, 8), Offset(200, 232)], const Color(0xFFD8CDB8), w: 1.4),
    const SciRectPart(Rect.fromLTWH(60, 78, 80, 56), Color(0xFFFBEAE6), line: _red),
    SciArrowPart(const Offset(60, 60), const Offset(30, 42), _red, w: 2.2),
    SciArrowPart(const Offset(140, 60), const Offset(170, 42), _red, w: 2.2),
    _t('열 방출', 100, 50, color: _red, maxW: 80),
    _t('주변 온도 올라감', 100, 162, color: kSciInk, maxW: 170),
    _t('20 ℃ → 28 ℃', 100, 190, size: 14, color: _red, maxW: 150),
    const SciRectPart(Rect.fromLTWH(260, 78, 80, 56), Color(0xFFE6F0FB), line: _blue),
    SciArrowPart(const Offset(230, 42), const Offset(260, 60), _blue, w: 2.2),
    SciArrowPart(const Offset(370, 42), const Offset(340, 60), _blue, w: 2.2),
    _t('열 흡수', 300, 50, color: _blue, maxW: 80),
    _t('주변 온도 내려감', 300, 162, color: kSciInk, maxW: 170),
    _t('20 ℃ → 12 ℃', 300, 190, size: 14, color: _blue, maxW: 150),
  ]),
  'steel': SciDiagramSpec([
    ..._eqRow(50, '철 10 g', '산소 4 g', '산화 철 14 g'),
    _t('타기 전 10 g → 탄 뒤 14 g', 200, 112, size: 14, color: kSciInk),
    const SciRectPart(Rect.fromLTWH(110, 140, 40, 34), Color(0xFFD9D9D9)),
    const SciRectPart(Rect.fromLTWH(250, 124, 40, 50), Color(0xFFE8BFB5)),
    _t('10 g', 130, 188, color: kSciSoft, maxW: 50),
    _t('14 g', 270, 188, color: kSciSoft, maxW: 50),
    _t('늘어난 4 g = 공기에서 결합한 산소의 질량', 200, 216, size: 13, color: _red),
  ]),
  'volmass': SciDiagramSpec([
    _t('부피비 (분자 수의 비)', 100, 16, size: 13, color: _blue, maxW: 190),
    _t('질량비', 300, 16, size: 13, color: _red, maxW: 150),
    SciCurvePart(const [Offset(200, 8), Offset(200, 176)], const Color(0xFFD8CDB8), w: 1.4),
    SciCirclePart(const Offset(40, 68), 16, _blue, label: 'H₂', size: 12),
    SciCirclePart(const Offset(78, 68), 16, _blue, label: 'H₂', size: 12),
    SciCirclePart(const Offset(150, 68), 16, _red, label: 'O₂', size: 12),
    _t('수소 2 : 산소 1', 100, 108, color: kSciInk, maxW: 170),
    _t('2 : 1', 100, 142, size: 17, color: _blue, maxW: 100),
    _t('수소', 232, 68, color: _blue, maxW: 40),
    _t('산소', 232, 100, color: _red, maxW: 40),
    const SciRectPart(Rect.fromLTWH(256, 58, 14, 20), _blue),
    const SciRectPart(Rect.fromLTWH(256, 90, 112, 20), _red),
    _t('4', 288, 68, color: _blue, maxW: 20),
    _t('32', 312, 100, color: Colors.white, maxW: 30),
    _t('1 : 8', 300, 142, size: 17, color: _red, maxW: 100),
    _t('분자 수는 수소가 더 많아도 산소 분자 하나가 훨씬 무거워요', 200, 208, color: kSciInk),
  ]),
  'hand': SciDiagramSpec([
    const SciBoxPart('철가루', Offset(44, 54), _gray, w: 72, h: 36, size: 13),
    _t('+', 92, 54, size: 18),
    const SciBoxPart('산소', Offset(136, 54), _blue, w: 60, h: 36, size: 13),
    SciArrowPart(const Offset(172, 54), const Offset(200, 54), kSciInk, w: 2),
    const SciBoxPart('산화 철', Offset(248, 54), _red, w: 72, h: 36, size: 13, filled: true),
    _t('+', 300, 54, size: 18),
    const SciBoxPart('열', Offset(348, 54), _orange, w: 56, h: 36, size: 14, filled: true),
    const SciRectPart(Rect.fromLTWH(130, 104, 140, 62), Color(0xFFF6EBDD), line: _gray),
    _t('손난로 봉지', 200, 135, color: kSciInk, maxW: 120),
    SciArrowPart(const Offset(60, 135), const Offset(124, 135), _blue, w: 2.2),
    _t('공기', 36, 118, color: _blue, maxW: 50),
    SciArrowPart(const Offset(276, 135), const Offset(340, 135), _orange, w: 2.2),
    _t('열 방출', 346, 118, color: _orange, maxW: 70),
    _t('봉지를 열어 산소가 닿으면 반응이 시작돼요', 200, 200, size: 13, color: kSciInk),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '원자에서 열의 출입까지', nodes: [
    CausalNode(CausalRole.cause, '원자 그대로\n짝만 바뀜', detail: '질량 보존 법칙'),
    CausalNode(CausalRole.process, '일정한\n질량비', detail: '구리 : 산소 = 4 : 1'),
    CausalNode(CausalRole.process, '간단한\n부피비', detail: '2 : 1 : 2'),
    CausalNode(CausalRole.result, '열이 드나듦', detail: '발열 · 흡열 반응'),
  ]),
};

final _links = sciLinkNodes(const [
  '화학 반응의 규칙성', '질량 보존', '일정 성분비 법칙', '기체 반응 법칙', '화학 반응식', '발열 · 흡열',
  '초6 · 연소와 소화', '중2 · 원자와 이온', '고 · 통합과학', '고 · 화학',
]);

void _addVariants() {
  _graphs['mg@a'] = _mgV(const [3, 6, 9, 12]);
  _graphs['mg@b'] = _mgV(const [2, 4, 6, 8, 10]);
  _graphs['mg@c'] = _mgV(const [6, 12]);
  _graphs['cu@a'] = _cuV(const [4, 8, 12, 16]);
  _graphs['cu@b'] = _cuV(const [2, 6, 10, 14]);
  for (final e in const {'a': 20, 'b': 40, 'c': 60, 'd': 30}.entries) {
    _bars['gas@${e.key}'] = _gasV(e.value);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG3u16Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u16', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g3u16_reaction.webp',
        'assets/images/mid_science/v2/msci_g3u16_heat.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u16', _acc, chains: _chains);
  sciRegisterLinks('u16', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (3, 8), (5, 9)]);
}
