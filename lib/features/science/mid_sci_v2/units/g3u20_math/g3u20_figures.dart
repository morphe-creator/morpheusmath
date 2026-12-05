/// 중3 (20) 자극과 반응 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u20_xxx:이름 | 설명` 으로 부른다. [registerMidSciG3u20Figures] 가 등록한다.
/// 혈당 그래프: 90에서 시작해 [tp]분에 [p]까지 올랐다가 [tr]분에 90으로 돌아옴. 그림은 낮고 넓게(h 120~170) 그림.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g3.color;

const kMidSciG3u20FigureNames = [
  'u20_photo', 'u20_graph', 'u20_bars', 'u20_diagram', 'u20_links', 'u20_chain',
];

bool _registered = false;

const _blue = Color(0xFF3E7FD0);
const _red = Color(0xFFD9442B);
const _orange = Color(0xFFD9822B);
const _green = Color(0xFF2E9E6B);
const _gray = Color(0xFF7A7A7A);
const _purple = Color(0xFF7A5CC8);

// ───────────── 그래프 · 막대 ─────────────

SciGraphSpec _sugarV(int p, int tp, int tr) => SciGraphSpec(
      xLabel: '식사 후 시간(분)',
      yLabel: '혈당량(mg/100 mL)',
      xMax: 210,
      yMax: 180,
      xTicks: const [0, 30, 60, 90, 120, 150, 180],
      yTicks: const [0, 30, 60, 90, 120, 150, 180],
      series: [
        SciSeries('', _green, [const Offset(0, 90), Offset(tp.toDouble(), p.toDouble()), Offset(tr.toDouble(), 90), const Offset(210, 90)], smooth: true, dots: true),
      ],
      note: '건강한 사람이 식사한 뒤의 혈당량',
    );

SciBarsSpec _skinV(List<int> v) => SciBarsSpec(
      title: '피부 1 cm²당 감각점 수(어림)',
      items: [for (final (i, x) in v.indexed) (['통점', '압점', '냉점', '온점'][i], x.toDouble(), [_red, _orange, _blue, _green][i])],
      max: 120,
      unit: '개',
    );

final _graphs = <String, SciGraphSpec>{'sugar': _sugarV(150, 60, 150)};
final _bars = <String, SciBarsSpec>{'skin': _skinV(const [100, 25, 10, 2])};

// ───────────── 그림 ─────────────

SciPart _t(String s, double x, double y, {double size = 12, Color color = kSciInk, double maxW = 380}) => SciTextPart(s, Offset(x, y), size: size, color: color, maxW: maxW);

/// 가로 줄: [labels] 를 [y] 높이에 상자로 나란히 + 화살표.
List<SciPart> _row(double y, List<String> labels, {int hi = -1, Color col = _blue, double w = 68}) {
  final n = labels.length;
  final step = (400 - 2 * (w / 2 + 4)) / (n - 1);
  final out = <SciPart>[];
  for (var i = 0; i < n; i++) {
    final x = w / 2 + 4 + step * i;
    out.add(SciBoxPart(labels[i], Offset(x, y), i == hi ? _red : col, w: w, h: 44, size: 12, filled: i == hi));
    if (i < n - 1) out.add(SciArrowPart(Offset(x + w / 2 + 1, y), Offset(x + step - w / 2 - 1, y), kSciInk, w: 1.8));
  }
  return out;
}

final _diagrams = <String, SciDiagramSpec>{
  'path': SciDiagramSpec([
    ..._row(34, const ['자극\n(공)', '감각\n신경', '연합\n뉴런', '운동\n신경', '반응\n(손 뻗기)'], hi: 2),
    _t('들어오는 길', 119, 76, color: _blue, maxW: 100),
    _t('판단', 200, 76, color: _red, maxW: 70),
    _t('나가는 길', 281, 76, color: _blue, maxW: 100),
    _t('감각 기관(눈)이 받아들인 정보가 뇌를 거쳐 근육에 전달돼요', 200, 108, size: 13, color: kSciInk),
  ], h: 126),
  'neuron': SciDiagramSpec([
    for (final p in const [Offset(62, 20), Offset(54, 54), Offset(62, 88)]) SciCurvePart([p, const Offset(128, 54)], _gray, w: 2.6),
    const SciCirclePart(Offset(150, 54), 24, _green),
    _t('세포체', 150, 54, size: 12, color: Colors.white, maxW: 60),
    SciCurvePart(const [Offset(174, 54), Offset(330, 54)], _orange, w: 5),
    for (final p in const [Offset(350, 30), Offset(356, 54), Offset(350, 78)]) SciCurvePart([const Offset(330, 54), p], _orange, w: 2.6),
    _t('가지 돌기', 56, 108, size: 13, color: _gray, maxW: 90),
    _t('신경 세포체', 150, 98, size: 13, color: _green, maxW: 90),
    _t('축삭 돌기', 250, 34, size: 13, color: _orange, maxW: 90),
    SciArrowPart(const Offset(190, 80), const Offset(310, 80), _red, w: 2.2),
    _t('신호가 가는 방향', 250, 100, size: 12, color: _red, maxW: 120),
  ], h: 126),
  'nsys': SciDiagramSpec([
    _t('중추 신경계', 80, 12, size: 13, color: _red, maxW: 120),
    _t('말초 신경계', 300, 12, size: 13, color: _blue, maxW: 120),
    const SciBoxPart('뇌', Offset(80, 46), _red, w: 90, h: 34, size: 14, filled: true),
    const SciBoxPart('척수', Offset(80, 96), _red, w: 90, h: 34, size: 14, filled: true),
    const SciBoxPart('감각 신경', Offset(300, 46), _blue, w: 110, h: 34, size: 13),
    const SciBoxPart('운동 신경', Offset(300, 96), _blue, w: 110, h: 34, size: 13),
    SciArrowPart(const Offset(243, 46), const Offset(129, 46), kSciInk, w: 2),
    SciArrowPart(const Offset(129, 96), const Offset(243, 96), kSciInk, w: 2),
    _t('자극 전달', 186, 32, size: 11, color: kSciSoft, maxW: 70),
    _t('명령 전달', 186, 82, size: 11, color: kSciSoft, maxW: 70),
    _t('중추가 판단하고 말초가 전달해요', 200, 140, size: 13, color: kSciInk),
  ], h: 156),
  'reflex': SciDiagramSpec([
    _t('의식적 반응 (느림)', 80, 10, size: 13, color: _blue, maxW: 150),
    ..._row(40, const ['자극', '감각\n신경', '대뇌', '운동\n신경', '반응'], hi: 2, col: _blue),
    _t('반사 (빠름)', 60, 82, size: 13, color: _red, maxW: 110),
    ..._row(112, const ['자극', '감각\n신경', '척수', '운동\n신경', '반응'], hi: 2, col: _blue),
  ], h: 138),
  'horm': SciDiagramSpec([
    const SciBoxPart('내분비샘', Offset(62, 40), _purple, w: 104, h: 44, size: 14),
    SciArrowPart(const Offset(116, 40), const Offset(146, 40), kSciInk, w: 2),
    const SciBoxPart('혈액', Offset(200, 40), _red, w: 90, h: 44, size: 14, filled: true),
    SciArrowPart(const Offset(248, 40), const Offset(278, 40), kSciInk, w: 2),
    const SciBoxPart('표적 기관', Offset(338, 40), _green, w: 104, h: 44, size: 14),
    _t('호르몬을\n만들어 분비', 62, 86, size: 12, color: _purple, maxW: 110),
    _t('온몸으로\n이동', 200, 86, size: 12, color: _red, maxW: 100),
    _t('맞는 기관에서만\n작용', 338, 86, size: 12, color: _green, maxW: 120),
  ], h: 120),
  'homeo': SciDiagramSpec([
    const SciBoxPart('혈당량 높아짐', Offset(62, 34), _red, w: 104, h: 40, size: 12),
    SciArrowPart(const Offset(116, 34), const Offset(144, 34), kSciInk, w: 2),
    const SciBoxPart('인슐린 분비', Offset(200, 34), _purple, w: 100, h: 40, size: 12),
    SciArrowPart(const Offset(252, 34), const Offset(280, 34), kSciInk, w: 2),
    const SciBoxPart('혈당량 낮아짐', Offset(338, 34), _blue, w: 104, h: 40, size: 12, filled: true),
    const SciBoxPart('혈당량 낮아짐', Offset(62, 96), _blue, w: 104, h: 40, size: 12),
    SciArrowPart(const Offset(116, 96), const Offset(144, 96), kSciInk, w: 2),
    const SciBoxPart('글루카곤 분비', Offset(200, 96), _orange, w: 100, h: 40, size: 12),
    SciArrowPart(const Offset(252, 96), const Offset(280, 96), kSciInk, w: 2),
    const SciBoxPart('혈당량 높아짐', Offset(338, 96), _red, w: 104, h: 40, size: 12, filled: true),
    _t('두 호르몬이 반대로 일해 혈당량이 일정하게 유지돼요', 200, 140, size: 13, color: kSciInk),
  ], h: 156),
  'tempreg': SciDiagramSpec([
    _t('추울 때', 100, 12, size: 14, color: _blue, maxW: 150),
    _t('더울 때', 300, 12, size: 14, color: _red, maxW: 150),
    SciCurvePart(const [Offset(200, 6), Offset(200, 130)], const Color(0xFFD8CDB8), w: 1.4),
    const SciBoxPart('근육 떨림\n열 발생 ↑', Offset(100, 52), _blue, w: 150, h: 40, size: 12),
    const SciBoxPart('피부 혈관 수축\n열 방출 ↓', Offset(100, 100), _blue, w: 150, h: 40, size: 12),
    const SciBoxPart('땀을 흘림\n열 방출 ↑', Offset(300, 52), _red, w: 150, h: 40, size: 12),
    const SciBoxPart('피부 혈관 확장\n열 방출 ↑', Offset(300, 100), _red, w: 150, h: 40, size: 12),
    _t('체온을 약 36.5 ℃로 일정하게 유지해요', 200, 144, size: 13, color: kSciInk),
  ], h: 160),
  'ruler': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(90, 30, 56, 100), Color(0xFFFBEAE6), line: _red),
    const SciRectPart(Rect.fromLTWH(254, 50, 56, 80), Color(0xFFE5F5EC), line: _green),
    _t('25 cm', 118, 16, size: 14, color: _red, maxW: 70),
    _t('20 cm', 282, 36, size: 14, color: _green, maxW: 70),
    _t('연습 전', 118, 148, size: 13, color: _red, maxW: 80),
    _t('연습 후', 282, 148, size: 13, color: _green, maxW: 80),
    _t('자를 잡은 거리가\n짧을수록 반응이 빨라요', 200, 84, size: 12, color: kSciInk, maxW: 110),
  ], h: 164),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '자극에서 항상성까지', nodes: [
    CausalNode(CausalRole.cause, '감각 기관이\n자극 수용', detail: '눈 · 귀 · 코 · 혀 · 피부'),
    CausalNode(CausalRole.process, '신경이\n빠르게 전달', detail: '감각 → 뇌 · 척수 → 운동'),
    CausalNode(CausalRole.process, '호르몬이\n오래 조절', detail: '혈액 · 표적 기관'),
    CausalNode(CausalRole.result, '몸의 상태\n일정 유지', detail: '항상성'),
  ]),
};

final _links = sciLinkNodes(const [
  '자극과 반응', '호르몬', '감각 기관', '항상성', '반사', '신경계',
  '초6 · 우리 몸', '중2 · 동물과 에너지', '고 · 통합과학', '고 · 생명과학',
]);

void _addVariants() {
  const g = {'a': (150, 60, 150), 'b': (140, 30, 120), 'c': (130, 60, 180)};
  for (final e in g.entries) {
    _graphs['sugar@${e.key}'] = _sugarV(e.value.$1, e.value.$2, e.value.$3);
  }
  const s = {'a': [100, 25, 10, 2], 'b': [90, 30, 12, 3], 'c': [80, 20, 8, 2]};
  for (final e in s.entries) {
    _bars['skin@${e.key}'] = _skinV(e.value);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG3u20Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u20', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g3u20_sense.webp',
        'assets/images/mid_science/v2/msci_g3u20_nerve.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u20', _acc, chains: _chains);
  sciRegisterLinks('u20', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (3, 8), (5, 9)]);
}
