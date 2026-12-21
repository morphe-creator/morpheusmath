/// 중3 (18) 수권과 해수의 순환 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u18_xxx:이름 | 설명` 으로 부른다. [registerMidSciG3u18Figures] 가 등록한다.
/// 수온 그래프: 혼합층(0~d m) 수온 ts 일정 → 수온 약층(d~300 m) → 심해층(300 m~) 4 ℃. 그림은 낮고 넓게(h 190 안팎) 그려 폰에서도 글자가 커진다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g3.color;

const kMidSciG3u18FigureNames = [
  'u18_photo', 'u18_graph', 'u18_bars', 'u18_diagram', 'u18_links', 'u18_chain',
];

bool _registered = false;

const _blue = Color(0xFF3E7FD0);
const _deep = Color(0xFF2B5FA8);
const _red = Color(0xFFD9442B);
const _orange = Color(0xFFE0A100);
const _green = Color(0xFF2E9E6B);
const _seaL = Color(0xFFDCEBFA);

// ───────────── 그래프 · 막대 ─────────────

SciGraphSpec _tempV(int ts, int d) => SciGraphSpec(
      xLabel: '깊이(m)',
      yLabel: '수온(℃)',
      xMax: 500,
      yMax: 30,
      xTicks: const [0, 100, 200, 300, 400, 500],
      yTicks: const [0, 5, 10, 15, 20, 25, 30],
      series: [
        SciSeries('', _blue, [Offset(0, ts.toDouble()), Offset(d.toDouble(), ts.toDouble()), const Offset(300, 4), const Offset(500, 4)], dots: true),
      ],
      note: '어느 여름 바다에서 깊이에 따라 잰 수온',
    );

SciBarsSpec _salV(List<int> v) => SciBarsSpec(
      title: '해수 A · B · C의 염분',
      items: [for (final (i, x) in v.indexed) ('해수 ${'ABC'[i]}', x.toDouble(), [_blue, _orange, _red][i])],
      max: 48,
      unit: ' psu',
    );

final _graphs = <String, SciGraphSpec>{'temp': _tempV(25, 50)};
final _bars = <String, SciBarsSpec>{
  'water': const SciBarsSpec(title: '수권의 물 분포', items: [('해수', 97, _blue), ('빙하', 2, _orange), ('지하수', 1, _green)], max: 110, unit: ' %'),
  'sal': _salV(const [30, 35, 40]),
};

// ───────────── 그림 ─────────────

SciPart _t(String s, double x, double y, {double size = 12, Color color = kSciInk, double maxW = 380}) => SciTextPart(s, Offset(x, y), size: size, color: color, maxW: maxW);

final _diagrams = <String, SciDiagramSpec>{
  'ratio': SciDiagramSpec([
    _t('지구의 물 100칸', 200, 18, size: 13, color: kSciSoft),
    const SciRectPart(Rect.fromLTWH(20, 40, 350, 44), _blue),
    const SciRectPart(Rect.fromLTWH(370, 40, 10, 44), _green),
    _t('해수 97칸 (약 97 %)', 195, 62, size: 15, color: Colors.white),
    SciArrowPart(const Offset(330, 118), const Offset(373, 90), _green, w: 2),
    _t('담수 약 3칸', 300, 134, size: 13, color: _green, maxW: 130),
    _t('담수 3칸 = 빙하 2칸 + 지하수 1칸 등', 150, 150, size: 13, color: kSciInk, maxW: 280),
  ], h: 170),
  'salt': SciDiagramSpec([
    _t('해수 1 kg = 1000 g', 200, 18, size: 13, color: kSciSoft),
    const SciRectPart(Rect.fromLTWH(20, 40, 360, 40), _seaL, line: _blue),
    const SciRectPart(Rect.fromLTWH(20, 40, 13, 40), _red),
    SciArrowPart(const Offset(60, 118), const Offset(30, 86), _red, w: 2),
    _t('염류 35 g', 90, 128, size: 14, color: _red, maxW: 100),
    _t('물 965 g', 250, 60, size: 14, color: _deep, maxW: 100),
    _t('바닷물 1 kg에 녹은 염류의 질량 = 35 g', 200, 164, size: 14, color: kSciInk),
  ], h: 184),
  'salt2': SciDiagramSpec([
    _t('증발이 많은 바다', 100, 12, size: 13, color: _red, maxW: 180),
    _t('강물 · 비가 많은 바다', 300, 12, size: 13, color: _blue, maxW: 180),
    SciCurvePart(const [Offset(200, 6), Offset(200, 176)], const Color(0xFFD8CDB8), w: 1.4),
    SciArrowPart(const Offset(66, 84), const Offset(66, 40), _red, w: 2.2),
    SciArrowPart(const Offset(134, 84), const Offset(134, 40), _red, w: 2.2),
    const SciRectPart(Rect.fromLTWH(30, 92, 140, 44), _seaL, line: _blue),
    _t('염분 높음', 100, 114, size: 13, color: _deep, maxW: 120),
    _t('물만 날아가고 염류는 남아요', 100, 156, size: 12, color: kSciInk, maxW: 190),
    SciArrowPart(const Offset(266, 40), const Offset(266, 84), _blue, w: 2.2),
    SciArrowPart(const Offset(334, 40), const Offset(334, 84), _blue, w: 2.2),
    const SciRectPart(Rect.fromLTWH(230, 92, 140, 44), Color(0xFFEEF5FD), line: _blue),
    _t('염분 낮음', 300, 114, size: 13, color: _deep, maxW: 120),
    _t('물이 늘어 염류가 묽어져요', 300, 156, size: 12, color: kSciInk, maxW: 190),
  ], h: 176),
  'layers': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(14, 8, 170, 40), Color(0xFFFFE0B8)),
    const SciRectPart(Rect.fromLTWH(14, 48, 170, 80), Color(0xFFDCD8E8)),
    const SciRectPart(Rect.fromLTWH(14, 128, 170, 50), Color(0xFFB8CCEA)),
    _t('혼합층 (0~50 m)', 99, 28, size: 13),
    _t('수온 약층 (50~300 m)', 99, 88, size: 13),
    _t('심해층 (300 m~)', 99, 153, size: 13),
    _t('약 25 ℃로 거의 일정', 290, 28, size: 13, color: _red, maxW: 190),
    _t('깊어질수록\n수온이 급격히 낮아짐', 290, 88, size: 13, color: kSciInk, maxW: 190),
    _t('약 4 ℃로 거의 일정', 290, 153, size: 13, color: _deep, maxW: 190),
  ], h: 186),
  'wind': SciDiagramSpec([
    _t('바람이 약할 때', 100, 12, size: 13, color: kSciInk, maxW: 170),
    _t('바람이 강할 때', 300, 12, size: 13, color: kSciInk, maxW: 170),
    const SciRectPart(Rect.fromLTWH(30, 28, 140, 30), Color(0xFFFFE0B8)),
    const SciRectPart(Rect.fromLTWH(30, 58, 140, 100), Color(0xFFDCD8E8)),
    const SciRectPart(Rect.fromLTWH(230, 28, 140, 80), Color(0xFFFFE0B8)),
    const SciRectPart(Rect.fromLTWH(230, 108, 140, 50), Color(0xFFDCD8E8)),
    _t('혼합층 얇음', 100, 44, size: 12),
    _t('수온 약층', 100, 108, size: 12),
    _t('혼합층 두꺼움', 300, 68, size: 12),
    _t('수온 약층', 300, 133, size: 12),
    SciCurvePart(const [Offset(200, 6), Offset(200, 166)], const Color(0xFFD8CDB8), w: 1.4),
  ], h: 172),
  'lat': SciDiagramSpec([
    const SciBoxPart('저위도\n약 28 ℃', Offset(62, 54), _red, w: 104, h: 56, size: 14),
    SciArrowPart(const Offset(118, 54), const Offset(144, 54), kSciInk, w: 2),
    const SciBoxPart('중위도\n약 15 ℃', Offset(200, 54), _orange, w: 104, h: 56, size: 14),
    SciArrowPart(const Offset(256, 54), const Offset(282, 54), kSciInk, w: 2),
    const SciBoxPart('고위도\n약 0 ℃', Offset(338, 54), _blue, w: 104, h: 56, size: 14),
    _t('햇빛을 많이 받는 저위도일수록 표층 수온이 높아요', 200, 116, size: 13, color: kSciInk),
  ], h: 136),
  'curdef': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(14, 12, 178, 100), _seaL, line: _blue),
    const SciRectPart(Rect.fromLTWH(208, 12, 178, 100), _seaL, line: _blue),
    _t('주변 바닷물 10 ℃', 103, 32, size: 13, color: _deep, maxW: 160),
    _t('주변 바닷물 20 ℃', 297, 32, size: 13, color: _deep, maxW: 160),
    const SciBoxPart('해류 15 ℃', Offset(103, 76), _red, w: 112, h: 34, size: 14, filled: true),
    const SciBoxPart('해류 15 ℃', Offset(297, 76), _blue, w: 112, h: 34, size: 14, filled: true),
    _t('주변보다 따뜻 → 난류', 103, 138, size: 14, color: _red, maxW: 180),
    _t('주변보다 차가움 → 한류', 297, 138, size: 14, color: _blue, maxW: 180),
  ], h: 158),
  'current': SciDiagramSpec([
    SciCurvePart(const [Offset(110, 8), Offset(196, 8), Offset(206, 52), Offset(176, 104), Offset(160, 172), Offset(124, 172), Offset(106, 96)], const Color(0xFF8FB07A), closed: true, fill: Color(0xFFDDEBD0)),
    _t('한반도', 150, 70, size: 13, maxW: 70),
    _t('황해', 50, 24, size: 12, color: kSciSoft, maxW: 60),
    _t('동해', 330, 90, size: 12, color: kSciSoft, maxW: 60),
    SciArrowPart(const Offset(236, 172), const Offset(246, 110), _red, w: 3),
    _t('동한 난류', 322, 150, size: 13, color: _red, maxW: 110),
    SciArrowPart(const Offset(268, 14), const Offset(256, 76), _blue, w: 3),
    _t('북한 한류', 336, 34, size: 13, color: _blue, maxW: 110),
    SciArrowPart(const Offset(68, 172), const Offset(68, 112), _red, w: 3),
    _t('황해 난류', 52, 94, size: 13, color: _red, maxW: 100),
    _t('동해 가운데쯤에서 만나요', 316, 122, size: 12, color: kSciSoft, maxW: 150),
  ], h: 180),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '수권에서 해수의 순환까지', nodes: [
    CausalNode(CausalRole.cause, '물의 대부분은\n해수', detail: '약 97 %'),
    CausalNode(CausalRole.process, '넓은 바다에서\n주요 염류 비율은\n거의 일정', detail: '염분비 일정'),
    CausalNode(CausalRole.process, '수온은\n세 층', detail: '혼합층 · 약층 · 심해층'),
    CausalNode(CausalRole.result, '해류가\n열을 옮김', detail: '난류 · 한류'),
  ]),
};

final _links = sciLinkNodes(const [
  '수권과 해수의 순환', '수권의 분포', '해수의 염분', '연직 수온 분포', '표층 해류', '해수의 순환',
  '초5 · 물의 여행', '초4 · 열 전달', '고 · 통합과학', '고 · 지구과학',
]);

void _addVariants() {
  const t = {'a': (25, 50), 'b': (20, 100), 'c': (15, 150)};
  for (final e in t.entries) {
    _graphs['temp@${e.key}'] = _tempV(e.value.$1, e.value.$2);
  }
  const s = {'a': [30, 35, 40], 'b': [20, 30, 25], 'c': [36, 33, 38]};
  for (final e in s.entries) {
    _bars['sal@${e.key}'] = _salV(e.value);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG3u18Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u18', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g3u18_water.webp',
        'assets/images/mid_science/v2/msci_g3u18_ocean.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u18', _acc, chains: _chains);
  sciRegisterLinks('u18', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (3, 8), (5, 9)]);
}
