/// 중2 (9) 지권의 변화 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u9_xxx:이름 | 설명` 으로 부른다. [registerMidSciG2u09Figures] 가 등록한다.
/// 지구 단면은 반지름 6400 km 를 105 px 로 줄여 그림(층의 경계는 비율에 맞고, 지각은 너무 얇아 선으로 표시).
/// 판이 벌어지는 그래프: 거리 = v × 시간(년). 지진 막대: 판의 경계로부터 거리별 지진 수(전체 500회).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g2.color;

const kMidSciG2u09FigureNames = [
  'u9_photo', 'u9_graph', 'u9_bars', 'u9_diagram', 'u9_links', 'u9_chain',
];

bool _registered = false;

const _crustC = Color(0xFF8D6E4F);
const _mantleC = Color(0xFFD2622A);
const _outerC = Color(0xFFEE9A1E);
const _innerC = Color(0xFFF3C93F);
const _seaC = Color(0xFF5B7A92);
const _paper = Color(0xFFFBF8F0);
const _edge = Color(0xFFD8CDB8);

/// 두 대륙 사이가 벌어진 거리 = v × t (t = 0 · 2 · 4 · 6 · 8 · 10년).
SciGraphSpec _spreadV(int v) => SciGraphSpec(
      xLabel: '시간(년)',
      yLabel: '벌어진 거리(cm)',
      xMax: 10,
      yMax: 50,
      xTicks: const [0, 2, 4, 6, 8, 10],
      yTicks: const [0, 10, 20, 30, 40, 50],
      series: [
        SciSeries('', const Color(0xFF0E96A3), [for (var t = 0; t <= 10; t += 2) Offset(t.toDouble(), (v * t).toDouble())], dots: true),
      ],
      note: '두 대륙 사이의 거리(측정값)',
    );

const _bins = ['0~100\nkm', '100~200\nkm', '200~300\nkm', '300 이상\nkm'];
const _binC = [Color(0xFFD9442B), Color(0xFFE0762B), Color(0xFFD9A441), Color(0xFF8DB04A)];
const _quakeSets = {
  'q0': [260, 140, 60, 40],
  'q1': [240, 120, 80, 60],
  'q2': [280, 100, 70, 50],
};

SciBarsSpec _quakeV(List<int> c) => SciBarsSpec(
      title: '경계로부터 거리별 지진 수(전체 500회)',
      items: [for (var i = 0; i < 4; i++) (_bins[i], c[i].toDouble(), _binC[i])],
      max: 300,
      unit: '회',
    );

final _graphs = <String, SciGraphSpec>{'spread': _spreadV(3)};
final _bars = <String, SciBarsSpec>{'quake': _quakeV(_quakeSets['q0']!)};

List<SciPart> _line(List<Offset> pts, Color c, {double w = 1.8}) => [
      for (var i = 0; i < pts.length - 1; i++) SciCurvePart([pts[i], pts[i + 1]], c, w: w),
    ];

/// 알갱이 격자: 영역 [r] 안에 가로 [cols] × 세로 [rows] 칸(색은 돌아가며).
List<SciPart> _grains(Rect r, int cols, int rows, List<Color> cs) {
  final w = r.width / cols, h = r.height / rows;
  return [
    for (var j = 0; j < rows; j++)
      for (var i = 0; i < cols; i++)
        SciRectPart(Rect.fromLTWH(r.left + i * w, r.top + j * h, w, h).deflate(.8), cs[(i * 2 + j * 3) % cs.length], line: const Color(0xFF6B5E4E), radius: 2),
  ];
}

final _diagrams = <String, SciDiagramSpec>{
  'layers': SciDiagramSpec([
    const SciCirclePart(Offset(120, 125), 105, _mantleC),
    const SciCirclePart(Offset(120, 125), 57, _outerC),
    const SciCirclePart(Offset(120, 125), 21, _innerC),
    const SciCirclePart(Offset(120, 125), 105, _crustC, filled: false),
    for (final (i, (name, depth, col)) in const [
      ('지각 · 고체', '0 ~ 35 km', _crustC),
      ('맨틀 · 고체', '35 ~ 2900 km', _mantleC),
      ('외핵 · 액체', '2900 ~ 5100 km', _outerC),
      ('내핵 · 고체', '5100 ~ 6400 km', _innerC),
    ].indexed) ...[
      SciTextPart(name, Offset(318, 34.0 + i * 50), size: 13, color: i == 3 ? const Color(0xFFB7791F) : col, maxW: 130),
      SciTextPart(depth, Offset(318, 52.0 + i * 50), size: 11, color: kSciSoft, maxW: 130),
    ],
    SciArrowPart(const Offset(250, 34), const Offset(184, 40), kSciSoft, w: 1.2),
    SciArrowPart(const Offset(250, 84), const Offset(196, 108), kSciSoft, w: 1.2),
    SciArrowPart(const Offset(250, 134), const Offset(158, 132), kSciSoft, w: 1.2),
    SciArrowPart(const Offset(250, 184), const Offset(130, 133), kSciSoft, w: 1.2),
    const SciTextPart('지구 반지름 약 6400 km · 지각은 너무 얇아 선으로 그림', Offset(200, 238), size: 11, color: kSciSoft),
  ]),
  'grain': SciDiagramSpec([
    SciRectPart(const Rect.fromLTRB(10, 34, 195, 176), _paper, line: _edge, radius: 8),
    SciRectPart(const Rect.fromLTRB(205, 34, 390, 176), _paper, line: _edge, radius: 8),
    const SciTextPart('깊은 곳 · 천천히 식음', Offset(102, 20), size: 12, color: _crustC),
    const SciTextPart('지표 근처 · 빨리 식음', Offset(298, 20), size: 12, color: _crustC),
    ..._grains(const Rect.fromLTWH(24, 48, 156, 114), 3, 2, const [Color(0xFFE8B4A8), Color(0xFFD0D0D0), Color(0xFFF4EFE6), Color(0xFFB9B2A6)]),
    ..._grains(const Rect.fromLTWH(219, 48, 156, 114), 9, 6, const [Color(0xFF4A4A4A), Color(0xFF6B6B6B), Color(0xFF3A3A3A), Color(0xFF585858)]),
    const SciTextPart('알갱이가 큼 → 화강암', Offset(102, 196), size: 12, maxW: 180),
    const SciTextPart('알갱이가 작음 → 현무암', Offset(298, 196), size: 12, maxW: 180),
    const SciTextPart('식는 시간이 길수록 알갱이가 자라요', Offset(200, 230), size: 12, color: kSciSoft),
  ]),
  'cycle': SciDiagramSpec([
    const SciBoxPart('마그마', Offset(200, 30), _mantleC, w: 84, h: 32, filled: true),
    const SciBoxPart('화성암', Offset(345, 95), _crustC, w: 80, h: 32),
    const SciBoxPart('퇴적물', Offset(290, 200), _crustC, w: 80, h: 32),
    const SciBoxPart('퇴적암', Offset(110, 200), _crustC, w: 80, h: 32),
    const SciBoxPart('변성암', Offset(55, 95), _crustC, w: 80, h: 32),
    SciArrowPart(const Offset(243, 40), const Offset(312, 82), kSciSoft, w: 2),
    SciArrowPart(const Offset(338, 115), const Offset(305, 182), kSciSoft, w: 2),
    SciArrowPart(const Offset(250, 200), const Offset(152, 200), kSciSoft, w: 2),
    SciArrowPart(const Offset(95, 182), const Offset(62, 118), kSciSoft, w: 2),
    SciArrowPart(const Offset(78, 76), const Offset(158, 38), kSciSoft, w: 2),
    const SciTextPart('식어서 굳음', Offset(312, 44), size: 11, color: kSciSoft),
    const SciTextPart('풍화 · 침식\n· 퇴적', Offset(364, 150), size: 11, color: kSciSoft),
    const SciTextPart('굳음', Offset(200, 186), size: 11, color: kSciSoft),
    const SciTextPart('열 · 압력', Offset(38, 150), size: 11, color: kSciSoft),
    const SciTextPart('녹음', Offset(96, 44), size: 11, color: kSciSoft),
    const SciTextPart('암석의\n순환', Offset(200, 115), size: 14, color: _crustC),
    const SciTextPart('세 암석은 서로 바뀌어요', Offset(200, 240), size: 12, color: kSciSoft),
  ]),
  'evidence': SciDiagramSpec([
    for (final x in const [10.0, 140.0, 270.0]) SciRectPart(Rect.fromLTWH(x, 30, 120, 150), _paper, line: _edge, radius: 8),
    const SciTextPart('① 해안선', Offset(70, 20), size: 12, color: _crustC),
    const SciTextPart('② 화석', Offset(200, 20), size: 12, color: _crustC),
    const SciTextPart('③ 빙하 흔적', Offset(330, 20), size: 12, color: _crustC),
    // ① 해안선: 톱니 모양이 맞는 두 대륙
    SciCurvePart(const [Offset(24, 60), Offset(70, 68), Offset(76, 90), Offset(68, 112), Offset(74, 132), Offset(70, 160), Offset(24, 160)], _crustC, closed: true, fill: Color(0xFFD8C39A)),
    SciCurvePart(const [Offset(84, 68), Offset(124, 58), Offset(124, 160), Offset(84, 160), Offset(88, 132), Offset(82, 112), Offset(90, 90)], _crustC, closed: true, fill: Color(0xFFD8C39A)),
    // ② 같은 화석
    const SciRectPart(Rect.fromLTWH(150, 66, 38, 90), Color(0xFFD8C39A), line: _crustC, radius: 4),
    const SciRectPart(Rect.fromLTWH(212, 66, 38, 90), Color(0xFFD8C39A), line: _crustC, radius: 4),
    const SciCirclePart(Offset(169, 100), 8, kSciGreen),
    const SciCirclePart(Offset(231, 100), 8, kSciGreen),
    SciCurvePart(const [Offset(177, 100), Offset(223, 100)], kSciSoft, w: 1),
    const SciTextPart('같은 화석', Offset(200, 128), size: 11, color: kSciGreen),
    // ③ 같은 빙하 흔적
    const SciRectPart(Rect.fromLTWH(280, 66, 38, 90), Color(0xFFD8C39A), line: _crustC, radius: 4),
    const SciRectPart(Rect.fromLTWH(342, 66, 38, 90), Color(0xFFD8C39A), line: _crustC, radius: 4),
    SciArrowPart(const Offset(318, 100), const Offset(290, 82), kSciCold, w: 1.8),
    SciArrowPart(const Offset(318, 112), const Offset(290, 118), kSciCold, w: 1.8),
    SciArrowPart(const Offset(318, 124), const Offset(290, 140), kSciCold, w: 1.8),
    SciArrowPart(const Offset(342, 100), const Offset(370, 82), kSciCold, w: 1.8),
    SciArrowPart(const Offset(342, 112), const Offset(370, 118), kSciCold, w: 1.8),
    SciArrowPart(const Offset(342, 124), const Offset(370, 140), kSciCold, w: 1.8),
    const SciTextPart('해안선이\n퍼즐처럼 맞음', Offset(70, 204), size: 12, maxW: 120),
    const SciTextPart('떨어진 대륙에서\n같은 화석 발견', Offset(200, 204), size: 12, maxW: 124),
    const SciTextPart('빙하가 움직인\n흔적이 이어짐', Offset(330, 204), size: 12, maxW: 124),
    const SciTextPart('떨어진 대륙이 한때 붙어 있었다는 증거', Offset(200, 242), size: 11, color: kSciSoft),
  ]),
  'plates': SciDiagramSpec([
    const SciTextPart('판 = 지각 + 맨틀의 윗부분', Offset(200, 18), size: 13, color: _crustC),
    const SciRectPart(Rect.fromLTRB(20, 114, 380, 222), Color(0xFFF2B27A)),
    const SciRectPart(Rect.fromLTRB(20, 88, 202, 114), _crustC),
    const SciRectPart(Rect.fromLTRB(206, 98, 380, 114), _seaC),
    const SciRectPart(Rect.fromLTRB(206, 78, 380, 98), Color(0xFFBFD8EA)),
    const SciTextPart('대륙 지각', Offset(111, 101), size: 11, color: Colors.white),
    const SciTextPart('바다', Offset(293, 88), size: 11, color: kSciCold),
    const SciTextPart('해양 지각', Offset(293, 106), size: 11, color: Colors.white),
    ..._line(const [Offset(18, 74), Offset(203, 74), Offset(203, 152), Offset(18, 152), Offset(18, 74)], kSciHot),
    ..._line(const [Offset(207, 74), Offset(382, 74), Offset(382, 152), Offset(207, 152), Offset(207, 74)], kSciCold),
    const SciTextPart('판 A', Offset(111, 60), size: 12, color: kSciHot),
    const SciTextPart('판 B', Offset(294, 60), size: 12, color: kSciCold),
    const SciTextPart('맨틀', Offset(200, 190), size: 14, color: Color(0xFF7A3A12)),
    const SciTextPart('판은 대륙과 바다를 모두 싣고 움직여요', Offset(200, 240), size: 12, color: kSciSoft),
  ]),
  'bound': SciDiagramSpec([
    for (final x in const [6.0, 138.0, 270.0]) SciRectPart(Rect.fromLTWH(x, 30, 124, 140), _paper, line: _edge, radius: 8),
    const SciTextPart('발산형(멀어짐)', Offset(68, 20), size: 12, color: kSciCold),
    const SciTextPart('수렴형(가까워짐)', Offset(200, 20), size: 12, color: kSciHot),
    const SciTextPart('보존형(어긋남)', Offset(332, 20), size: 12, color: _crustC),
    // 발산형
    const SciRectPart(Rect.fromLTRB(14, 80, 58, 112), _crustC),
    const SciRectPart(Rect.fromLTRB(80, 80, 124, 112), _crustC),
    const SciRectPart(Rect.fromLTRB(58, 96, 80, 130), _mantleC),
    SciArrowPart(const Offset(44, 62), const Offset(18, 62), kSciCold, w: 2),
    SciArrowPart(const Offset(94, 62), const Offset(120, 62), kSciCold, w: 2),
    // 수렴형
    SciCurvePart(const [Offset(146, 88), Offset(196, 92), Offset(228, 124), Offset(246, 146)], _seaC, w: 7),
    const SciRectPart(Rect.fromLTRB(206, 72, 256, 100), _crustC),
    SciCurvePart(const [Offset(222, 72), Offset(231, 54), Offset(240, 72)], kSciHot, closed: true, fill: kSciHot),
    SciArrowPart(const Offset(152, 66), const Offset(186, 66), kSciHot, w: 2),
    // 보존형
    const SciRectPart(Rect.fromLTRB(278, 62, 330, 138), _crustC),
    const SciRectPart(Rect.fromLTRB(334, 62, 386, 138), Color(0xFFB8956A)),
    SciArrowPart(const Offset(304, 126), const Offset(304, 76), kSciInk, w: 2),
    SciArrowPart(const Offset(360, 76), const Offset(360, 126), kSciInk, w: 2),
    const SciTextPart('해령 · 새 지각', Offset(68, 156), size: 12, maxW: 116),
    const SciTextPart('해구 · 화산', Offset(200, 156), size: 12, maxW: 116),
    const SciTextPart('지진', Offset(332, 156), size: 12, maxW: 116),
    const SciTextPart('판의 경계에서는 힘이 모여 지진 · 화산이 잘 생겨요', Offset(200, 214), size: 12, color: kSciSoft),
  ]),
  'core': SciDiagramSpec([
    const SciTextPart('지표에서 지구 중심까지(깊이)', Offset(200, 18), size: 12, color: kSciSoft),
    const SciBoxPart('지각', Offset(44, 56), _crustC, w: 48, h: 34, filled: true, size: 11),
    const SciBoxPart('맨틀', Offset(134, 56), _mantleC, w: 128, h: 34, filled: true, size: 12),
    const SciBoxPart('외핵', Offset(250, 56), _outerC, w: 100, h: 34, filled: true, size: 12),
    const SciBoxPart('내핵', Offset(334, 56), Color(0xFFB7791F), w: 68, h: 34, filled: true, size: 12),
    const SciTextPart('온도: 깊을수록 높아져요', Offset(200, 102), size: 12, color: kSciHot),
    SciArrowPart(const Offset(30, 122), const Offset(370, 122), kSciHot, w: 3),
    const SciTextPart('압력: 깊을수록 커져요', Offset(200, 154), size: 12, color: kSciCold),
    SciArrowPart(const Offset(30, 174), const Offset(370, 174), kSciCold, w: 3),
    const SciTextPart('내핵: 온도도 압력도 가장 커요 → 압력이 입자를 눌러 고체', Offset(200, 214), size: 12, color: kSciInk),
  ]),
  'atlantic': SciDiagramSpec([
    for (final (i, (gap, label)) in const [
      (14.0, '지금'),
      (56.0, '100년 뒤 · 3 m 벌어짐'),
      (130.0, '10만 년 뒤 · 3 km 벌어짐'),
    ].indexed) ...[
      SciRectPart(Rect.fromLTWH(20, 22.0 + i * 76, 100, 32), _crustC),
      SciRectPart(Rect.fromLTWH(120 + gap, 22.0 + i * 76, 100, 32), _crustC),
      SciRectPart(Rect.fromLTWH(122, 24.0 + i * 76, gap - 4, 28), const Color(0xFFBFD8EA)),
      SciTextPart(label, Offset(200, 70.0 + i * 76), size: 12, color: i == 0 ? kSciSoft : kSciHot, maxW: 300),
    ],
    const SciTextPart('1년에 3 cm씩 일정하게 · 간격은 과장한 모식도', Offset(200, 242), size: 11, color: kSciSoft),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '지구 속에서 땅의 움직임까지', nodes: [
    CausalNode(CausalRole.cause, '지구 속은\n층으로 나뉨', detail: '지각 · 맨틀 · 외핵 · 내핵'),
    CausalNode(CausalRole.process, '겉의 판이\n움직임', detail: '1년에 수 cm씩'),
    CausalNode(CausalRole.process, '판이 만나는\n경계', detail: '발산 · 수렴 · 보존'),
    CausalNode(CausalRole.result, '지진 · 화산\n이 일어남', detail: '지진대 · 화산대'),
  ]),
};

final _links = sciLinkNodes(const [
  '지권의 변화', '광물과 암석', '지권의 구조', '대륙 이동과 판', '지진과 화산', '암석의 순환',
  '초5 · 지층과 화석', '초4 · 화산과 지진', '고 · 지구과학', '고 · 통합과학', '중3 · 재해와 안전',
]);

void _addVariants() {
  for (final v in const [2, 3, 4, 5]) {
    _graphs['spread@v$v'] = _spreadV(v);
  }
  for (final e in _quakeSets.entries) {
    _bars['quake@${e.key}'] = _quakeV(e.value);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG2u09Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u9', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g2u9_egg_analogy.webp',
        'assets/images/mid_science/v2/msci_g2u9_earth_layers.webp',
        'assets/images/mid_science/v2/msci_g2u9_minerals.webp',
        'assets/images/mid_science/v2/msci_g2u9_rocks_coast.webp',
        'assets/images/mid_science/v2/msci_g2u9_plate_volcano.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u9', _acc, chains: _chains);
  sciRegisterLinks('u9', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (2, 8), (3, 9), (4, 10)]);
}
