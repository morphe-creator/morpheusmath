/// 중2 (15) 별과 우주 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u15_xxx:이름 | 설명` 으로 부른다. [registerMidSciG2u15Figures] 가 등록한다.
/// 밝기 막대: 밝기 = 기준 밝기 ÷ 거리배수². 허블 그래프: 속력 = 기울기 × 거리(원점을 지나는 직선).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g2.color;

const kMidSciG2u15FigureNames = [
  'u15_photo', 'u15_graph', 'u15_bars', 'u15_diagram', 'u15_links', 'u15_chain',
];

bool _registered = false;

const _star = Color(0xFFE0A100);
const _blue = Color(0xFF3E7FD0);
const _red = Color(0xFFD9442B);
const _earthC = Color(0xFF2F6FB5);
const _sunC = Color(0xFFF3C93F);
const _edge = Color(0xFFD8CDB8);

// ───────────── 그래프 · 막대 ─────────────

/// 은하까지의 거리(억 광년)와 멀어지는 속력(천 km/초): 속력 = [k] × 거리.
SciGraphSpec _hubV(double k) => SciGraphSpec(
      xLabel: '은하까지의 거리(억 광년)',
      yLabel: '멀어지는 속력(천 km/초)',
      xMax: 12,
      yMax: 28,
      xTicks: const [0, 2, 4, 6, 8, 10, 12],
      yTicks: const [0, 4, 8, 12, 16, 20, 24, 28],
      series: [
        SciSeries('', const Color(0xFF7A5CC8), [for (var x = 2; x <= 12; x += 2) Offset(x.toDouble(), k * x)], dots: true),
        SciSeries('', const Color(0x887A5CC8), [const Offset(0, 0), Offset(12, 12 * k)], dashed: true),
      ],
      note: '관측 값(어림)',
    );

SciBarsSpec _brightV(int base, List<int> d) => SciBarsSpec(
      title: '같은 별을 볼 때 관측되는 밝기(상대값)',
      items: [
        for (final (i, k) in d.indexed)
          (i == 0 ? '거리\n1배' : '거리\n$k배', (base / (k * k)).toDouble(), const [Color(0xFFE0A100), Color(0xFFD9822B), Color(0xFFC0623B), Color(0xFF8C5A8C)][i]),
      ],
      max: base * 1.15,
      unit: '',
    );

final _graphs = <String, SciGraphSpec>{'hub': _hubV(2)};
final _bars = <String, SciBarsSpec>{'bright': _brightV(36, const [1, 2, 3, 6])};

// ───────────── 그림 만드는 도우미 ─────────────

List<Offset> _arm(double phase, {double cx = 200, double cy = 112}) => [
      for (var i = 0; i <= 14; i++)
        () {
          final t = i / 14;
          final r = 14 + 82 * t;
          final a = phase + 2.7 * t;
          return Offset(cx + r * math.cos(a), cy + r * math.sin(a) * .92);
        }(),
    ];

List<Offset> _ellipse(Offset c, double rx, double ry, double rot, {int n = 12}) => [
      for (var i = 0; i < n; i++)
        () {
          final a = 2 * math.pi * i / n;
          final x = rx * math.cos(a), y = ry * math.sin(a);
          return Offset(c.dx + x * math.cos(rot) - y * math.sin(rot), c.dy + x * math.sin(rot) + y * math.cos(rot));
        }(),
    ];

/// 산개 성단(느슨) · 구상 성단(빽빽) 별 점.
List<SciPart> _cluster({required Offset c, required int n, required double spread, required Color col, required int seed, double r = 3}) {
  final rnd = math.Random(seed);
  final out = <SciPart>[];
  for (var i = 0; i < n; i++) {
    final a = rnd.nextDouble() * 2 * math.pi;
    final d = spread * math.sqrt(rnd.nextDouble());
    out.add(SciCirclePart(c + Offset(d * math.cos(a), d * .85 * math.sin(a)), r, col));
  }
  return out;
}

/// 풍선 위의 점: 기준(풍선 가운데) 상대 위치 [rel] 을 [k] 배.
const _balRel = {'A': Offset(-32, 0), 'B': Offset(-8, 0), 'C': Offset(32, 0)};

List<SciPart> _balloon(Offset c, double r, double k, Color tint) {
  final a = c + _balRel['A']! * k, b = c + _balRel['B']! * k, d = c + _balRel['C']! * k;
  return [
    SciCirclePart(c, r, const Color(0xFFFBE3E3)),
    SciCirclePart(c, r, _red, filled: false),
    SciCurvePart([a.translate(0, 20), b.translate(0, 20)], _blue, w: 3),
    SciCurvePart([a.translate(0, 34), d.translate(0, 34)], _star, w: 3),
    SciCirclePart(a, 10, _acc, label: 'A', size: 11),
    SciCirclePart(b, 10, _blue, label: 'B', size: 11),
    SciCirclePart(d, 10, _star, label: 'C', size: 11),
  ];
}

final _sunSpot = () {
  const t = (26.0 / 50.0 * 96 - 14) / 82; // 반지름 96 = 5만 광년 → 2만 6천 광년
  final a = 0.3 + 2.7 * t;
  final r = 14 + 82 * t;
  return Offset(200 + r * math.cos(a), 112 + r * math.sin(a) * .92);
}();

const _starNames = [('리겔', '파란색', '1만 K 이상', Color(0xFF6C9BFF)), ('시리우스', '흰색', '약 1만 K', Color(0xFFE8EEF8)), ('태양', '노란색', '약 5800 K', Color(0xFFFFD94A)), ('아르크투루스', '주황색', '약 4300 K', Color(0xFFFF9B3D)), ('베텔게우스', '붉은색', '약 3500 K', Color(0xFFE5472E))];

final _diagrams = <String, SciDiagramSpec>{
  'parallax': SciDiagramSpec([
    for (final x in const [50.0, 105.0, 300.0, 350.0]) SciCirclePart(Offset(x, 24), 3, kSciSoft),
    const SciCirclePart(Offset(163, 24), 5, _star),
    const SciCirclePart(Offset(237, 24), 5, _star),
    const SciTextPart('멀리 있는 배경 별', Offset(78, 46), size: 12, color: kSciSoft, maxW: 120),
    SciCurvePart(const [Offset(140, 176), Offset(237, 24)], kSciSoft, w: 1.4),
    SciCurvePart(const [Offset(260, 176), Offset(163, 24)], kSciSoft, w: 1.4),
    SciCurvePart(_ellipse(const Offset(200, 176), 60, 16, 0, n: 14), kSciSoft, w: 1.2, closed: true),
    const SciCirclePart(Offset(200, 176), 12, _sunC),
    const SciCirclePart(Offset(140, 176), 8, _earthC),
    const SciCirclePart(Offset(260, 176), 8, _earthC),
    const SciCirclePart(Offset(200, 80), 7, _star),
    const SciTextPart('가까운 별', Offset(262, 82), size: 12, color: _star, maxW: 100),
    const SciTextPart('지구(처음)', Offset(112, 204), size: 12, color: _earthC, maxW: 90),
    const SciTextPart('지구(6개월 뒤)', Offset(292, 204), size: 12, color: _earthC, maxW: 110),
    const SciTextPart('태양', Offset(200, 204), size: 12, color: kSciInk, maxW: 50),
    const SciTextPart('6개월 간격으로 본 위치 변화각의 절반 = 연주 시차', Offset(200, 234), size: 12, color: kSciInk, maxW: 390),
  ]),
  'pc': SciDiagramSpec([
    const SciCirclePart(Offset(70, 176), 11, _sunC),
    const SciCirclePart(Offset(70, 116), 8, _earthC),
    SciCurvePart(const [Offset(70, 116), Offset(70, 176)], kSciSoft, w: 1.6),
    const SciTextPart('태양', Offset(70, 200), size: 12, color: kSciInk, maxW: 50),
    const SciTextPart('지구', Offset(44, 108), size: 12, color: _earthC, maxW: 40),
    const SciTextPart('지구~태양 거리', Offset(110, 148), size: 12, color: kSciSoft, maxW: 100),
    SciCurvePart(const [Offset(70, 116), Offset(332, 176)], kSciSoft, w: 1.6),
    SciCurvePart(const [Offset(70, 176), Offset(332, 176)], kSciSoft, w: 1.6),
    const SciCirclePart(Offset(332, 176), 7, _star),
    const SciTextPart('연주 시차 1″', Offset(300, 142), size: 12, color: _red, maxW: 110),
    SciArrowPart(const Offset(300, 154), const Offset(322, 170), _red, w: 1.4),
    const SciTextPart('별 (시차 1″)', Offset(332, 200), size: 12, color: _star, maxW: 90),
    const SciTextPart('이 별까지의 거리가 1 pc (약 3.26광년)', Offset(200, 228), size: 13, color: kSciInk, maxW: 390),
    const SciTextPart('실제 비율로 그린 것은 아니에요', Offset(200, 18), size: 12, color: kSciSoft, maxW: 260),
  ]),
  'mag': SciDiagramSpec([
    SciCurvePart(const [Offset(198, 30), Offset(198, 190)], _edge, w: 1.4),
    const SciTextPart('겉보기 등급', Offset(100, 20), size: 13, color: _blue, maxW: 170),
    const SciTextPart('절대 등급', Offset(300, 20), size: 13, color: _red, maxW: 170),
    const SciCirclePart(Offset(30, 110), 12, _earthC),
    const SciTextPart('지구', Offset(30, 134), size: 12, color: _earthC, maxW: 40),
    const SciCirclePart(Offset(100, 110), 7, _star),
    const SciTextPart('가까운 별', Offset(100, 78), size: 12, color: kSciInk, maxW: 70),
    const SciCirclePart(Offset(172, 110), 7, _star),
    const SciTextPart('먼 별', Offset(172, 78), size: 12, color: kSciInk, maxW: 40),
    SciArrowPart(const Offset(50, 150), const Offset(160, 150), kSciSoft, w: 1.6),
    const SciTextPart('거리가 서로 달라요', Offset(105, 168), size: 12, color: kSciSoft, maxW: 160),
    const SciCirclePart(Offset(300, 100), 60, kSciSoft, filled: false),
    const SciCirclePart(Offset(300, 100), 12, _earthC),
    const SciCirclePart(Offset(360, 100), 7, _star),
    const SciCirclePart(Offset(270, 48), 7, _star),
    const SciCirclePart(Offset(270, 152), 7, _star),
    const SciTextPart('반지름 10 pc', Offset(300, 176), size: 12, color: kSciSoft, maxW: 100),
    const SciTextPart('눈에 보이는 그대로의 밝기', Offset(100, 214), size: 12, color: kSciInk, maxW: 185),
    const SciTextPart('모든 별을 10 pc에 둔 밝기', Offset(300, 214), size: 12, color: kSciInk, maxW: 185),
    const SciTextPart('(거리의 영향이 없어요)', Offset(300, 234), size: 12, color: kSciSoft, maxW: 185),
  ]),
  'magscale': SciDiagramSpec([
    for (final (i, r) in const [22.0, 18.0, 14.0, 11.0, 8.0, 5.0].indexed) ...[
      SciCirclePart(Offset(44.0 + i * 62, 96), r, _star),
      SciTextPart('${i + 1}등급', Offset(44.0 + i * 62, 140), size: 12, color: kSciInk, maxW: 56),
    ],
    SciArrowPart(const Offset(44, 40), const Offset(356, 40), kSciSoft, w: 2),
    const SciTextPart('밝다', Offset(30, 24), size: 12, color: _star, maxW: 40),
    const SciTextPart('어둡다', Offset(370, 24), size: 12, color: kSciSoft, maxW: 50),
    const SciTextPart('등급이 작을수록 밝은 별이에요', Offset(200, 188), size: 13, color: kSciInk, maxW: 380),
    const SciTextPart('1등급 차이 ≈ 밝기 2.5배 · 5등급 차이 = 100배', Offset(200, 218), size: 12, color: kSciSoft, maxW: 380),
  ]),
  'color': SciDiagramSpec([
    for (final (i, s) in _starNames.indexed) ...[
      SciCirclePart(Offset(40.0 + i * 80, 64), 24, s.$4),
      SciCirclePart(Offset(40.0 + i * 80, 64), 24, kSciSoft, filled: false),
      SciTextPart(s.$1, Offset(40.0 + i * 80, 108), size: 12, color: kSciInk, maxW: 78),
      SciTextPart(s.$2, Offset(40.0 + i * 80, 128), size: 12, color: kSciInk, maxW: 78),
      SciTextPart(s.$3, Offset(40.0 + i * 80, 148), size: 12, color: kSciSoft, maxW: 78),
    ],
    SciArrowPart(const Offset(330, 186), const Offset(70, 186), kSciSoft, w: 2),
    const SciTextPart('표면 온도: 높음 → 낮음', Offset(200, 212), size: 13, color: kSciInk, maxW: 380),
    const SciTextPart('파란색일수록 뜨겁고 붉은색일수록 차가워요', Offset(200, 236), size: 12, color: kSciSoft, maxW: 380),
  ]),
  'galaxy': SciDiagramSpec([
    SciCirclePart(const Offset(200, 112), 100, const Color(0xFFEFEAF6)),
    SciCurvePart(_arm(0.3), const Color(0xFF7A5CC8), w: 7),
    SciCurvePart(_arm(0.3 + math.pi), const Color(0xFF7A5CC8), w: 7),
    SciCurvePart(_ellipse(const Offset(200, 112), 28, 11, 0.4), const Color(0xFFE0A100), closed: true, fill: const Color(0xFFFFE08A), w: 1.6),
    SciCirclePart(_sunSpot, 6, _red),
    const SciTextPart('태양계', Offset(150, 176), size: 12, color: _red, maxW: 60),
    SciArrowPart(const Offset(172, 174), Offset(_sunSpot.dx - 7, _sunSpot.dy + 1), _red, w: 1.4),
    const SciTextPart('중심부', Offset(255, 108), size: 12, color: kSciInk, maxW: 50),
    SciArrowPart(const Offset(236, 109), const Offset(222, 112), kSciInk, w: 1.2),
    const SciTextPart('나선팔', Offset(80, 78), size: 12, color: Color(0xFF7A5CC8), maxW: 50),
    SciArrowPart(const Offset(96, 90), const Offset(124, 112), Color(0xFF7A5CC8), w: 1.2),
    SciArrowPart(const Offset(100, 232), const Offset(300, 232), kSciInk, w: 1.6),
    SciArrowPart(const Offset(300, 232), const Offset(100, 232), kSciInk, w: 1.6),
    const SciTextPart('지름 약 10만 광년', Offset(200, 220), size: 12, color: kSciInk, maxW: 180),
    SciCurvePart([const Offset(200, 112), _sunSpot], _red, w: 1.2),
    const SciTextPart('태양계는\n중심에서\n약 2만 6천 광년', Offset(352, 168), size: 12, color: _red, maxW: 96),
  ]),
  'hier': SciDiagramSpec([
    SciBoxPart('별', const Offset(56, 62), _star, w: 80, h: 40, filled: true, size: 14),
    SciBoxPart('성단 · 성운', const Offset(200, 62), _blue, w: 108, h: 40, filled: true, size: 14),
    SciBoxPart('은하', const Offset(344, 62), const Color(0xFF7A5CC8), w: 80, h: 40, filled: true, size: 14),
    SciArrowPart(const Offset(98, 62), const Offset(144, 62), kSciInk, w: 2),
    SciArrowPart(const Offset(256, 62), const Offset(300, 62), kSciInk, w: 2),
    const SciTextPart('스스로 빛나는\n천체', Offset(56, 112), size: 12, color: kSciInk, maxW: 100),
    const SciTextPart('성단: 별의 모임\n성운: 가스와 먼지', Offset(200, 112), size: 12, color: kSciInk, maxW: 130),
    const SciTextPart('별 · 성단 · 성운\n(수천억 개의 별)', Offset(344, 112), size: 12, color: kSciInk, maxW: 120),
    SciArrowPart(const Offset(50, 172), const Offset(350, 172), kSciSoft, w: 2),
    const SciTextPart('점점 커져요', Offset(200, 194), size: 13, color: kSciInk, maxW: 200),
    const SciTextPart('은하가 가장 큰 단위예요', Offset(200, 224), size: 12, color: kSciSoft, maxW: 300),
  ]),
  'cluster': SciDiagramSpec([
    const SciTextPart('산개 성단', Offset(100, 20), size: 13, color: _blue, maxW: 150),
    const SciTextPart('구상 성단', Offset(300, 20), size: 13, color: _red, maxW: 150),
    ..._cluster(c: const Offset(100, 108), n: 16, spread: 62, col: _blue, seed: 3, r: 4),
    ..._cluster(c: const Offset(300, 108), n: 70, spread: 62, col: _red, seed: 5, r: 3),
    const SciTextPart('젊고 푸른 별이\n느슨하게 모여요', Offset(100, 202), size: 12, color: kSciInk, maxW: 180),
    const SciTextPart('늙고 붉은 별이\n공 모양으로 빽빽해요', Offset(300, 202), size: 12, color: kSciInk, maxW: 180),
  ]),
  'balloon': SciDiagramSpec([
    const SciTextPart('풍선이 작을 때', Offset(100, 18), size: 13, color: kSciInk, maxW: 170),
    const SciTextPart('풍선이 부풀었을 때', Offset(300, 18), size: 13, color: kSciInk, maxW: 170),
    ..._balloon(const Offset(100, 112), 50, 1, _blue),
    ..._balloon(const Offset(300, 112), 70, 1.6, _blue),
    const SciTextPart('파란 선: A~B 사이 · 주황 선: A~C 사이', Offset(200, 196), size: 12, color: kSciSoft, maxW: 380),
    const SciTextPart('점 사이가 가까워요', Offset(100, 226), size: 12, color: kSciSoft, maxW: 180),
    const SciTextPart('모든 점이 멀어지고\n먼 점(C)일수록 더 많이 멀어져요', Offset(300, 228), size: 12, color: kSciInk, maxW: 190),
  ]),
  'center': SciDiagramSpec([
    const SciCirclePart(Offset(200, 112), 92, Color(0xFFFBE3E3)),
    const SciCirclePart(Offset(200, 112), 92, _red, filled: false),
    SciArrowPart(const Offset(160, 122), const Offset(134, 142), _acc, w: 2.4),
    SciArrowPart(const Offset(236, 140), const Offset(256, 170), _star, w: 2.4),
    SciCirclePart(Offset(160, 122), 11, _acc, label: 'A', size: 12),
    const SciCirclePart(Offset(210, 82), 11, _blue, label: 'B', size: 12),
    const SciCirclePart(Offset(236, 140), 11, _star, label: 'C', size: 12),
    const SciTextPart('B에서 보면 A와 C가 모두 멀어져요', Offset(200, 220), size: 13, color: kSciInk, maxW: 380),
    const SciTextPart('어느 점에서 보아도 같아서 중심이 따로 없어요', Offset(200, 242), size: 12, color: kSciSoft, maxW: 380),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '거리에서 팽창하는 우주까지', nodes: [
    CausalNode(CausalRole.cause, '연주 시차로\n거리 재기', detail: '거리(pc) = 1 ÷ 연주 시차'),
    CausalNode(CausalRole.process, '거리 빼고\n밝기 비교', detail: '절대 등급'),
    CausalNode(CausalRole.process, '별이 모여\n은하를 이룸', detail: '성단 · 성운 · 은하'),
    CausalNode(CausalRole.result, '은하가 멀어져\n우주가 팽창', detail: '허블 법칙'),
  ]),
};

final _links = sciLinkNodes(const [
  '별과 우주', '연주 시차', '별의 밝기와 색', '팽창하는 우주', '성운 · 성단', '우리은하',
  '초5 · 태양계와 별', '중1 · 태양계', '고 · 통합과학', '고 · 지구과학',
]);

void _addVariants() {
  for (final k in const [1.0, 1.5]) {
    _graphs['hub@k${(k * 10).round()}'] = _hubV(k);
  }
  _graphs['hub@k20'] = _hubV(2);
  const sets = {'a': (36, [1, 2, 3, 6]), 'b': (64, [1, 2, 4, 8]), 'c': (144, [1, 2, 3, 6])};
  for (final e in sets.entries) {
    _bars['bright@${e.key}'] = _brightV(e.value.$1, e.value.$2);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG2u15Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u15', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g2u15_stars.webp',
        'assets/images/mid_science/v2/msci_g2u15_galaxy.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u15', _acc, chains: _chains);
  sciRegisterLinks('u15', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (3, 8), (5, 9)]);
}
