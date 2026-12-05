/// 중과 (1) 과학과 인류의 지속가능한 삶 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u1_xxx:이름 | 설명` 으로 부른다. [registerMidSciG1u01Figures] 가 등록한다.
/// 각설탕 그래프: 걸린 시간 = a − b × 온도(10~40 °C). 컵 막대: 주마다 센 일회용 컵 수.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g1.color;
const _green = Color(0xFF229B64);

const kMidSciG1u01FigureNames = [
  'u1_photo', 'u1_graph', 'u1_bars', 'u1_diagram', 'u1_links', 'u1_chain',
];

bool _registered = false;

/// 각설탕이 다 녹는 시간 = a − b × 온도 (온도 10 · 20 · 30 · 40 °C).
SciGraphSpec _sugarV(int a, int b) {
  final step = a > 180 ? 30 : (a > 100 ? 20 : 10);
  return SciGraphSpec(
    xLabel: '물의 온도(°C)',
    yLabel: '다 녹는 데 걸린 시간(초)',
    xMax: 50,
    yMax: a.toDouble(),
    xTicks: const [0, 10, 20, 30, 40, 50],
    yTicks: [for (var v = 0; v <= a; v += step) v.toDouble()],
    series: [
      SciSeries('', _green, [for (var t = 10; t <= 40; t += 10) Offset(t.toDouble(), (a - b * t).toDouble())], dots: true),
    ],
    note: '같은 양의 물 · 각설탕 1개',
  );
}

const _weeks = ['1주', '2주', '3주', '4주'];
const _cupSets = {
  50: [50, 44, 37, 30],
  40: [40, 37, 33, 30],
  60: [60, 50, 40, 30],
};
const _cupC = [Color(0xFFE0762B), Color(0xFFD9A441), Color(0xFF8DB04A), Color(0xFF3E8E5A)];

SciBarsSpec _cupsV(int w1) => SciBarsSpec(
      title: '주마다 버린 일회용 플라스틱 컵',
      items: [for (var i = 0; i < 4; i++) (_weeks[i], _cupSets[w1]![i].toDouble(), _cupC[i])],
      max: ((w1 / 10).ceil() * 10 + 10).toDouble(),
      unit: '개',
    );

final _graphs = <String, SciGraphSpec>{'sugar': _sugarV(180, 3)};
final _bars = <String, SciBarsSpec>{
  'cups': _cupsV(50),
  'power': const SciBarsSpec(
    title: '전기 1 kWh를 만들 때 나오는 이산화 탄소(평균)',
    items: [('석탄', 820, Color(0xFF6B5E4E)), ('천연가스', 490, Color(0xFFD9A441)), ('태양광', 45, Color(0xFF3E8E5A)), ('풍력', 12, Color(0xFF5B8FD6))],
    max: 900,
    unit: 'g',
  ),
};

const _hot = kSciHot;
const _cold = kSciCold;
const _warm = kSciWarm;

final _diagrams = <String, SciDiagramSpec>{
  'inquiry': SciDiagramSpec([
    SciBoxPart('① 문제 인식', const Offset(62, 50), _green, w: 108, h: 40),
    SciBoxPart('② 가설 설정', const Offset(200, 50), _green, w: 108, h: 40),
    SciBoxPart('③ 탐구 설계\n· 수행', const Offset(338, 50), _green, w: 108, h: 46),
    SciArrowPart(const Offset(118, 50), const Offset(144, 50), kSciSoft, w: 2),
    SciArrowPart(const Offset(256, 50), const Offset(282, 50), kSciSoft, w: 2),
    SciArrowPart(const Offset(338, 76), const Offset(338, 114), kSciSoft, w: 2),
    SciBoxPart('④ 자료 해석', const Offset(338, 136), _green, w: 108, h: 40),
    SciBoxPart('⑤ 결론 도출', const Offset(200, 136), _green, w: 108, h: 40),
    SciArrowPart(const Offset(282, 136), const Offset(256, 136), kSciSoft, w: 2),
    SciArrowPart(const Offset(144, 136), const Offset(118, 136), _warm, w: 2),
    SciBoxPart('가설을 고쳐\n다시 탐구', const Offset(62, 136), _warm, w: 108, h: 46, filled: true),
    SciArrowPart(const Offset(100, 112), const Offset(160, 72), _warm, w: 2),
    const SciTextPart('결론이 가설과 다르면', Offset(200, 176), color: _warm, size: 12),
    const SciTextPart('가설을 고치거나 탐구를 다시 설계해요', Offset(200, 204), color: _warm, size: 12),
  ]),
  'vars': SciDiagramSpec([
    SciBoxPart('독립 변인\n물의 양', const Offset(95, 50), _warm, w: 130, h: 50, filled: true),
    SciBoxPart('종속 변인\n콩나물 키', const Offset(305, 50), _cold, w: 130, h: 50, filled: true),
    SciArrowPart(const Offset(165, 50), const Offset(235, 50), kSciSoft, w: 2.2),
    const SciTextPart('일부러 바꿔요', Offset(95, 92), size: 12, color: _warm),
    const SciTextPart('결과로 재요', Offset(305, 92), size: 12, color: _cold),
    SciRectPart(const Rect.fromLTRB(20, 112, 380, 202), const Color(0xFFEAF5EC), line: _green, radius: 10),
    const SciTextPart('통제 변인 · 모두 같게 해요', Offset(200, 132), size: 13, color: _green),
    const SciTextPart('화분 크기 · 콩 수', Offset(110, 168), size: 12),
    const SciTextPart('햇빛 · 온도', Offset(290, 168), size: 12),
    const SciTextPart('바꾸는 조건은 하나만 → 원인을 가릴 수 있어요', Offset(200, 228), size: 12, color: kSciSoft),
  ]),
  'tech': SciDiagramSpec([
    SciRectPart(const Rect.fromLTRB(14, 30, 194, 204), const Color(0xFFEAF5EC), line: _green, radius: 10),
    SciRectPart(const Rect.fromLTRB(206, 30, 386, 204), const Color(0xFFFCEDE8), line: _hot, radius: 10),
    const SciTextPart('좋은 점', Offset(104, 50), size: 14, color: _green),
    const SciTextPart('문제점', Offset(296, 50), size: 14, color: _hot),
    for (final (i, t) in const ['백신 · 질병 예방', '냉장고 · 식품 보관', '인터넷 · 통신', '비료 · 식량 증산'].indexed)
      SciTextPart(t, Offset(104, 86.0 + i * 31), size: 12, maxW: 170),
    for (final (i, t) in const ['화석 연료 · 기후 변화', '플라스틱 쓰레기', '환경 오염', '자원 고갈'].indexed)
      SciTextPart(t, Offset(296, 86.0 + i * 31), size: 12, maxW: 170),
    const SciTextPart('둘을 함께 따져서 써요', Offset(200, 228), size: 13, color: kSciInk),
  ]),
  'cycle': SciDiagramSpec([
    SciBoxPart('① 생산', const Offset(200, 36), _green, w: 100, h: 36),
    SciBoxPart('② 사용', const Offset(335, 118), _green, w: 100, h: 36),
    SciBoxPart('③ 분리배출', const Offset(200, 200), _green, w: 110, h: 36),
    SciBoxPart('④ 재활용', const Offset(65, 118), _green, w: 100, h: 36),
    SciArrowPart(const Offset(252, 48), const Offset(312, 98), kSciSoft, w: 2.2),
    SciArrowPart(const Offset(312, 138), const Offset(252, 188), kSciSoft, w: 2.2),
    SciArrowPart(const Offset(148, 188), const Offset(88, 138), kSciSoft, w: 2.2),
    SciArrowPart(const Offset(88, 98), const Offset(148, 48), kSciSoft, w: 2.2),
    const SciTextPart('자원\n순환', Offset(200, 118), size: 14, color: _green),
    const SciTextPart('섞어 버리면 고리가 끊겨요', Offset(200, 236), size: 12, color: _hot),
  ]),
  'retry': SciDiagramSpec([
    SciBoxPart('가설', const Offset(65, 36), _green, w: 100, h: 36),
    SciBoxPart('실험 · 관찰', const Offset(200, 36), _green, w: 100, h: 36),
    SciBoxPart('결과', const Offset(335, 36), _green, w: 100, h: 36),
    SciArrowPart(const Offset(117, 36), const Offset(148, 36), kSciSoft, w: 2),
    SciArrowPart(const Offset(252, 36), const Offset(283, 36), kSciSoft, w: 2),
    SciBoxPart('가설과\n다름', const Offset(200, 120), _warm, w: 100, h: 46),
    SciBoxPart('가설과\n같음', const Offset(335, 120), _green, w: 100, h: 46),
    SciArrowPart(const Offset(310, 56), const Offset(228, 96), kSciSoft, w: 2),
    SciArrowPart(const Offset(335, 56), const Offset(335, 96), kSciSoft, w: 2),
    SciBoxPart('가설을 고쳐\n다시 탐구', const Offset(65, 120), _warm, w: 108, h: 46, filled: true),
    SciArrowPart(const Offset(150, 120), const Offset(120, 120), _warm, w: 2),
    SciArrowPart(const Offset(65, 96), const Offset(65, 56), _warm, w: 2),
    SciBoxPart('결론 도출', const Offset(335, 204), _green, w: 100, h: 36),
    SciArrowPart(const Offset(335, 144), const Offset(335, 184), kSciSoft, w: 2),
    const SciTextPart('다른 결과도 새 정보예요', Offset(150, 204), size: 12, color: _warm),
  ]),
  'mean': SciDiagramSpec([
    const SciTextPart('평균 11 cm', Offset(190, 28), size: 13, color: _hot),
    SciArrowPart(const Offset(190, 40), const Offset(190, 90), _hot, w: 2.4),
    SciCirclePart(const Offset(140, 120), 16, _warm, label: '1회'),
    SciCirclePart(const Offset(240, 120), 16, _cold, label: '2회'),
    SciCirclePart(const Offset(190, 120), 16, _green, label: '3회'),
    SciCurvePart(const [Offset(30, 156), Offset(380, 156)], kSciInk, w: 1.4),
    for (var v = 8; v <= 14; v++) ...[
      SciCurvePart([Offset(40.0 + (v - 8) * 50, 152), Offset(40.0 + (v - 8) * 50, 160)], kSciInk, w: 1.2),
      SciTextPart('$v', Offset(40.0 + (v - 8) * 50, 175), size: 11),
    ],
    const SciTextPart('콩나물 키(cm)', Offset(200, 198), size: 12, color: kSciSoft),
    const SciTextPart('높게 잰 값과 낮게 잰 값이 서로 메워져요', Offset(200, 232), size: 12, color: kSciInk),
  ]),
  'rrr': SciDiagramSpec([
    SciRectPart(const Rect.fromLTRB(15, 30, 135, 180), const Color(0xFFD4EBDA), line: _green, radius: 8),
    SciRectPart(const Rect.fromLTRB(145, 70, 265, 180), const Color(0xFFE5F0D2), line: const Color(0xFF8DB04A), radius: 8),
    SciRectPart(const Rect.fromLTRB(275, 110, 395, 180), const Color(0xFFF6EBCB), line: const Color(0xFFD9A441), radius: 8),
    const SciTextPart('① 줄이기', Offset(75, 52), size: 14, color: _green),
    const SciTextPart('덜 쓰고\n덜 버려요', Offset(75, 100), size: 12),
    const SciTextPart('② 다시 쓰기', Offset(205, 92), size: 14, color: Color(0xFF5E8A2E)),
    const SciTextPart('여러 번\n써요', Offset(205, 135), size: 12),
    const SciTextPart('③ 재활용', Offset(335, 132), size: 14, color: Color(0xFFB7791F)),
    const SciTextPart('원료로\n되돌려요', Offset(335, 160), size: 12),
    SciArrowPart(const Offset(40, 204), const Offset(360, 204), kSciSoft, w: 2),
    const SciTextPart('아끼는 효과: 큼 → 작음', Offset(200, 230), size: 12),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '탐구에서 지속가능한 삶까지', nodes: [
    CausalNode(CausalRole.cause, '가설을\n세움', detail: '물이 많을수록 잘 자란다'),
    CausalNode(CausalRole.process, '변인 통제\n반복 측정', detail: '물의 양만 바꾸고 평균을 냄'),
    CausalNode(CausalRole.process, '자료 해석\n가설 수정', detail: '40 mL에서 덜 자람'),
    CausalNode(CausalRole.result, '기술의 장단점\n따져 실천', detail: '지속가능한 삶'),
  ]),
};

final _links = sciLinkNodes(const [
  '탐구와 삶', '탐구 과정', '지속가능한 삶', '과학 기술', '변인 통제', '반복 측정',
  '초5 · 탐구 활동', '초6 · 에너지와 생활', '고 · 통합과학', '중3 · 에너지 전환', '중2 · 물질의 특성',
]);

void _addVariants() {
  for (final (a, b) in const [(180, 3), (160, 2), (210, 3)]) {
    _graphs['sugar@a${a}b$b'] = _sugarV(a, b);
  }
  for (final w in const [50, 40, 60]) {
    _bars['cups@w$w'] = _cupsV(w);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG1u01Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u1', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g1u1_inquiry.webp', 'assets/images/mid_science/v2/msci_g1u1_sustain.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u1', _acc, chains: _chains);
  sciRegisterLinks('u1', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (2, 8), (3, 9), (4, 10)]);
}
