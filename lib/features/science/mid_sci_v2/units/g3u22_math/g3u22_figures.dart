/// 중3 (22) 재해 · 재난과 안전 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u22_xxx:이름 | 설명` 으로 부른다. [registerMidSciG3u22Figures] 가 등록한다.
/// P파 초속 6 km · S파 초속 3 km → 진앙 거리 = 6 × PS시. 수위 = 2 m + r × 시간. 그림은 낮고 넓게 그림.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g3.color;

const kMidSciG3u22FigureNames = [
  'u22_photo', 'u22_graph', 'u22_bars', 'u22_diagram', 'u22_links', 'u22_chain',
];

bool _registered = false;

const _blue = Color(0xFF3E7FD0);
const _red = Color(0xFFD9442B);
const _green = Color(0xFF2E9E6B);
const _orange = Color(0xFFD9822B);
const _sand = Color(0xFFEAD9B5);
const _seaL = Color(0xFFDCEBFA);

// ───────────── 그래프 · 막대 ─────────────

/// PS시(초)에 따른 진앙 거리(km) = 6 × PS시.
SciGraphSpec _distV(List<int> xs) => SciGraphSpec(
      xLabel: 'PS시(초)',
      yLabel: '진앙 거리(km)',
      xMax: 20,
      yMax: 120,
      xTicks: const [0, 5, 10, 15, 20],
      yTicks: const [0, 30, 60, 90, 120],
      series: [
        SciSeries('', _red, [const Offset(0, 0), for (final x in xs) Offset(x.toDouble(), x * 6.0)], dots: true),
      ],
      note: '원점을 지나는 직선',
    );

/// 하천 수위(m) = 2 + r × 시간(시간). 처음 4시간은 관측, 점선은 같은 속도로 오를 때.
SciGraphSpec _riverV(double r, double until) => SciGraphSpec(
      xLabel: '관측 시작 후 시간(시간)',
      yLabel: '하천 수위(m)',
      xMax: 12,
      yMax: 20,
      xTicks: const [0, 2, 4, 6, 8, 10, 12],
      yTicks: const [0, 4, 8, 12, 16, 20],
      series: [
        SciSeries('', _blue, [for (var t = 0; t <= 4; t++) Offset(t.toDouble(), 2 + r * t)], dots: true),
        SciSeries('', const Color(0x883E7FD0), [Offset(4, 2 + r * 4), Offset(until, 2 + r * until)], dashed: true),
      ],
      note: '처음 4시간 관측 값',
    );

final _graphs = <String, SciGraphSpec>{'dist': _distV(const [5, 10, 15]), 'river': _riverV(3, 6)};
final _bars = <String, SciBarsSpec>{
  'tsu': const SciBarsSpec(title: '수심에 따른 쓰나미 속력', items: [('4000 m', 200, _blue), ('1000 m', 100, _green), ('100 m', 30, _orange), ('10 m', 10, _red)], max: 240, unit: ' m/초'),
};

// ───────────── 그림 ─────────────

SciPart _t(String s, double x, double y, {double size = 12, Color color = kSciInk, double maxW = 380}) => SciTextPart(s, Offset(x, y), size: size, color: color, maxW: maxW);

final _diagrams = <String, SciDiagramSpec>{
  'type': SciDiagramSpec([
    const SciBoxPart('자연 재난', Offset(100, 24), _blue, w: 170, h: 34, size: 14, filled: true),
    const SciBoxPart('사회 재난', Offset(300, 24), _red, w: 170, h: 34, size: 14, filled: true),
    const SciRectPart(Rect.fromLTWH(14, 48, 172, 64), Color(0xFFEAF2FC), line: _blue),
    const SciRectPart(Rect.fromLTWH(214, 48, 172, 64), Color(0xFFFBEAE6), line: _red),
    _t('지진 · 화산 · 태풍\n홍수 · 가뭄 · 폭염', 100, 80, size: 13, maxW: 160),
    _t('화재 · 교통사고\n감염병', 300, 80, size: 13, maxW: 160),
    _t('원인: 자연 현상', 100, 134, size: 13, color: _blue, maxW: 170),
    _t('원인: 사람의 부주의 · 기술 문제', 300, 134, size: 12, color: _red, maxW: 180),
  ], h: 150),
  'waves': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(10, 56, 380, 96), _sand),
    SciCurvePart(const [Offset(10, 56), Offset(390, 56)], const Color(0xFF8A6D3B), w: 3),
    for (final r in const [22.0, 44.0, 66.0]) SciCirclePart(Offset(200, 118), r, const Color(0xFFD9442B), filled: false),
    SciCurvePart(const [Offset(200, 118), Offset(200, 62)], kSciSoft, w: 1.6),
    const SciCirclePart(Offset(200, 118), 7, _red),
    const SciCirclePart(Offset(200, 56), 7, _blue),
    _t('진원', 246, 118, size: 14, color: _red, maxW: 60),
    _t('진앙', 246, 36, size: 14, color: _blue, maxW: 60),
    SciArrowPart(const Offset(240, 46), const Offset(212, 52), _blue, w: 1.6),
    _t('땅속', 40, 134, size: 13, color: kSciSoft, maxW: 60),
    _t('지표면', 40, 40, size: 13, color: kSciSoft, maxW: 60),
    _t('지진파는 진원에서 사방으로 퍼져요', 320, 12, size: 12, color: _red, maxW: 160),
  ], h: 160),
  'ps': SciDiagramSpec([
    _t('진앙에서 60 km 떨어진 관측소', 200, 12, size: 13, color: kSciSoft),
    const SciRectPart(Rect.fromLTWH(70, 30, 150, 28), Color(0xFFDDF1E7), line: _green),
    const SciRectPart(Rect.fromLTWH(70, 72, 300, 28), Color(0xFFFBEAE6), line: _red),
    _t('P파', 36, 44, size: 14, color: _green, maxW: 50),
    _t('S파', 36, 86, size: 14, color: _red, maxW: 50),
    _t('10초 (초속 6 km)', 145, 44, size: 12, color: _green, maxW: 140),
    _t('20초 (초속 3 km)', 220, 86, size: 12, color: _red, maxW: 140),
    SciArrowPart(const Offset(222, 118), const Offset(366, 118), _orange, w: 2.2),
    _t('PS시 = 10초', 294, 136, size: 14, color: _orange, maxW: 140),
  ], h: 150),
  'typh': SciDiagramSpec([
    const SciBoxPart('태풍이 오기 전', Offset(100, 22), _blue, w: 170, h: 34, size: 14, filled: true),
    const SciBoxPart('태풍이 올 때', Offset(300, 22), _red, w: 170, h: 34, size: 14, filled: true),
    const SciRectPart(Rect.fromLTWH(14, 46, 172, 66), Color(0xFFEAF2FC), line: _blue),
    const SciRectPart(Rect.fromLTWH(214, 46, 172, 66), Color(0xFFFBEAE6), line: _red),
    _t('창문 · 문 단단히 닫기\n비상 가방 챙기기', 100, 80, size: 13, maxW: 160),
    _t('튼튼한 건물 안에 머물기\n낮은 곳은 미리 대피', 300, 80, size: 13, maxW: 160),
  ], h: 126),
  'act': SciDiagramSpec([
    for (final (i, s) in const ['책상 아래에서\n머리 보호', '계단으로\n넓은 곳 대피', '해안이면\n높은 곳으로'].indexed) ...[
      SciBoxPart(s, Offset(62 + i * 138.0, 46), [_blue, _green, _red][i], w: 112, h: 56, size: 13),
      if (i < 2) SciArrowPart(Offset(120 + i * 138.0, 46), Offset(144 + i * 138.0, 46), kSciInk, w: 2),
    ],
    _t('1', 62, 90, size: 12, color: kSciSoft, maxW: 20),
    _t('2', 200, 90, size: 12, color: kSciSoft, maxW: 20),
    _t('3', 338, 90, size: 12, color: kSciSoft, maxW: 20),
    _t('흔들리는 동안 → 멈춘 뒤 → 해안에서 바로', 200, 112, size: 12, color: kSciSoft),
  ], h: 126),
  'tsu': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(10, 30, 380, 86), _seaL),
    SciCurvePart(const [Offset(10, 150), Offset(10, 104), Offset(190, 104), Offset(290, 78), Offset(390, 60), Offset(390, 150)], const Color(0xFFB59A5C), closed: true, fill: _sand),
    SciArrowPart(const Offset(30, 58), const Offset(160, 58), _blue, w: 3),
    _t('깊은 바다: 빠르고 낮아요', 100, 40, size: 12, color: _blue, maxW: 180),
    SciCurvePart(const [Offset(300, 62), Offset(325, 36), Offset(355, 62)], _red, w: 3),
    SciArrowPart(const Offset(256, 74), const Offset(296, 74), _red, w: 3),
    _t('해안: 느리고 높아요', 330, 20, size: 12, color: _red, maxW: 120),
    _t('수심이 얕아질수록 속력이 줄어요', 200, 136, size: 13, color: kSciInk),
  ], h: 152),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '재난의 원인에서 안전한 대처까지', nodes: [
    CausalNode(CausalRole.cause, '원인에 따라\n재난 구분', detail: '자연 · 사회'),
    CausalNode(CausalRole.process, 'PS시로\n진앙 거리', detail: '6 × PS시'),
    CausalNode(CausalRole.process, '수위 · 속력\n규칙 계산', detail: '대피 시간'),
    CausalNode(CausalRole.result, '미리\n안전하게 대피', detail: '계단 · 고지대'),
  ]),
};

final _links = sciLinkNodes(const [
  '재해와 안전', '지진과 지진파', '재난의 종류', '안전한 대처', '태풍과 집중 호우', '쓰나미',
  '초4 · 화산과 지진', '중2 · 빛과 파동', '고 · 통합과학', '고 · 지구과학',
]);

void _addVariants() {
  const d = {'a': [5, 10, 15], 'b': [4, 8, 12], 'c': [6, 12, 18]};
  for (final e in d.entries) {
    _graphs['dist@${e.key}'] = _distV(e.value);
  }
  const r = {'a': (3.0, 6.0), 'b': (2.0, 9.0), 'c': (1.5, 12.0)};
  for (final e in r.entries) {
    _graphs['river@${e.key}'] = _riverV(e.value.$1, e.value.$2);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG3u22Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u22', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g3u22_quake.webp',
        'assets/images/mid_science/v2/msci_g3u22_storm.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u22', _acc, chains: _chains);
  sciRegisterLinks('u22', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (3, 8), (5, 9)]);
}
