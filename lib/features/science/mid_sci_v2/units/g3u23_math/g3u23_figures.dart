/// 중3 (23) 과학과 나의 미래 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u23_xxx:이름 | 설명` 으로 부른다. [registerMidSciG3u23Figures] 가 등록한다.
/// 일자리 지수(가상 자료): 2020년 = 100, 해마다 r씩 커짐. 공부 계획 합계는 늘 200분. 그림은 낮고 넓게 그림.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g3.color;

const kMidSciG3u23FigureNames = [
  'u23_photo', 'u23_graph', 'u23_bars', 'u23_diagram', 'u23_links', 'u23_chain',
];

bool _registered = false;

const _blue = Color(0xFF3E7FD0);
const _red = Color(0xFFD9442B);
const _green = Color(0xFF2E9E6B);
const _orange = Color(0xFFD9822B);
const _purple = Color(0xFF7A5CC8);

// ───────────── 그래프 · 막대 ─────────────

SciGraphSpec _jobsV(int r) => SciGraphSpec(
      xLabel: '2020년부터 지난 해(년)',
      yLabel: '일자리 지수',
      xMax: 10,
      yMax: 320,
      xTicks: const [0, 2, 4, 6, 8, 10],
      yTicks: const [0, 100, 200, 300],
      series: [
        SciSeries('', _orange, [for (var t = 0; t <= 10; t += 2) Offset(t.toDouble(), 100.0 + r * t)], dots: true),
      ],
      note: '가상 자료: 2020년 = 100',
    );

SciBarsSpec _planV(List<int> v) => SciBarsSpec(
      title: '한 주의 과학 공부 계획(합계 200분)',
      items: [for (final (i, x) in v.indexed) (['물리', '화학', '생명과학', '지구과학'][i], x.toDouble(), [_blue, _green, _red, _orange][i])],
      max: 90,
      unit: '분',
    );

final _graphs = <String, SciGraphSpec>{'jobs': _jobsV(20)};
final _bars = <String, SciBarsSpec>{'plan': _planV(const [60, 40, 60, 40])};

// ───────────── 그림 ─────────────

SciPart _t(String s, double x, double y, {double size = 12, Color color = kSciInk, double maxW = 380}) => SciTextPart(s, Offset(x, y), size: size, color: color, maxW: maxW);

/// 가로 줄: [labels] 를 [y] 높이에 상자로 나란히 + 화살표.
List<SciPart> _row(double y, List<String> labels, {Color col = _blue, double w = 84, double h = 44}) {
  final n = labels.length;
  final step = (400 - 2 * (w / 2 + 4)) / (n - 1);
  final out = <SciPart>[];
  for (var i = 0; i < n; i++) {
    final x = w / 2 + 4 + step * i;
    out.add(SciBoxPart(labels[i], Offset(x, y), col, w: w, h: h, size: 12));
    if (i < n - 1) out.add(SciArrowPart(Offset(x + w / 2 + 1, y), Offset(x + step - w / 2 - 1, y), kSciInk, w: 1.8));
  }
  return out;
}

final _diagrams = <String, SciDiagramSpec>{
  'fields': SciDiagramSpec([
    for (final (i, e) in const [('물리 · 공학', '로봇 공학자\n반도체 기술자', _blue), ('화학', '신소재 연구원\n신약 연구원', _green), ('생명과학', '의사\n유전 상담사', _red), ('지구과학', '기상 예보관\n천문학자', _orange)].indexed) ...[
      SciBoxPart(e.$1, Offset(48 + i * 101.0, 24), e.$3, w: 92, h: 34, size: 13, filled: true),
      SciRectPart(Rect.fromLTWH(2 + i * 101.0, 48, 92, 62), Colors.white, line: e.$3),
      _t(e.$2, 48 + i * 101.0, 79, size: 12, maxW: 90),
    ],
    _t('분야마다 이어지는 직업이 달라요', 200, 130, size: 13, color: kSciSoft),
  ], h: 146),
  'fusion': SciDiagramSpec([
    const SciBoxPart('인공지능', Offset(60, 34), _blue, w: 96, h: 40, size: 13),
    _t('+', 118, 34, size: 18),
    const SciBoxPart('의학', Offset(176, 34), _red, w: 96, h: 40, size: 13),
    SciArrowPart(const Offset(230, 34), const Offset(262, 34), kSciInk, w: 2),
    const SciBoxPart('인공지능\n의료 전문가', Offset(332, 34), _green, w: 120, h: 44, size: 13, filled: true),
    const SciBoxPart('빅데이터', Offset(60, 98), _blue, w: 96, h: 40, size: 13),
    _t('+', 118, 98, size: 18),
    const SciBoxPart('환경', Offset(176, 98), _red, w: 96, h: 40, size: 13),
    SciArrowPart(const Offset(230, 98), const Offset(262, 98), kSciInk, w: 2),
    const SciBoxPart('환경 데이터\n분석가', Offset(332, 98), _green, w: 120, h: 44, size: 13, filled: true),
    _t('여러 분야를 합쳐 새로운 직업이 생겨요', 200, 140, size: 13, color: kSciInk),
  ], h: 156),
  'newjob': SciDiagramSpec([
    for (final (i, e) in const [('드론', '드론 조종사'), ('인공지능', '인공지능 전문가'), ('로봇', '로봇 정비사')].indexed) ...[
      SciBoxPart(e.$1, Offset(90, 24 + i * 46.0), _blue, w: 120, h: 34, size: 13),
      SciArrowPart(Offset(154, 24 + i * 46.0), Offset(214, 24 + i * 46.0), kSciInk, w: 2),
      SciBoxPart(e.$2, Offset(300, 24 + i * 46.0), _green, w: 150, h: 34, size: 13, filled: true),
    ],
    _t('새로운 기술이 나오면 새로운 직업이 생겨요', 200, 160, size: 13, color: kSciSoft),
  ], h: 176),
  'ethic': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(10, 14, 182, 80), Color(0xFFE5F5EC), line: _green),
    const SciRectPart(Rect.fromLTWH(208, 14, 182, 80), Color(0xFFFBEAE6), line: _red),
    _t('편리한 점', 101, 32, size: 14, color: _green, maxW: 160),
    _t('말로 쉽게 명령\n빠른 배달 · 편한 운전', 101, 66, size: 12, maxW: 170),
    _t('걱정되는 점', 299, 32, size: 14, color: _red, maxW: 160),
    _t('개인 정보 유출\n환경 오염 · 사고 책임', 299, 66, size: 12, maxW: 170),
    _t('두 가지를 함께 따져 봐요', 200, 118, size: 14, color: kSciInk),
  ], h: 134),
  'research': SciDiagramSpec([
    const SciBoxPart('정직한\n자료 기록', Offset(66, 40), _blue, w: 112, h: 52, size: 13),
    const SciBoxPart('출처 밝히기', Offset(200, 40), _green, w: 112, h: 52, size: 13),
    const SciBoxPart('사람 · 환경\n해치지 않기', Offset(334, 40), _red, w: 112, h: 52, size: 13),
    _t('연구 윤리의 기본', 200, 92, size: 14, color: kSciInk),
  ], h: 108),
  'steps': SciDiagramSpec([
    ..._row(36, const ['1\n관심 분야', '2\n직업 조사', '3\n역량 알아보기', '4\n실천 계획'], w: 88),
    _t('순서대로 차근차근 탐색해요', 200, 84, size: 13, color: kSciSoft),
  ], h: 100),
  'skills': SciDiagramSpec([
    const SciBoxPart('과학 지식', Offset(100, 24), _blue, w: 172, h: 34, size: 14),
    const SciBoxPart('과학적 사고력', Offset(300, 24), _green, w: 172, h: 34, size: 14),
    const SciBoxPart('협력', Offset(100, 70), _orange, w: 172, h: 34, size: 14),
    const SciBoxPart('윤리', Offset(300, 70), _purple, w: 172, h: 34, size: 14),
    _t('여러 역량을 고르게 키워요', 200, 112, size: 13, color: kSciSoft),
  ], h: 124),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '과학과 직업에서 나의 진로까지', nodes: [
    CausalNode(CausalRole.cause, '과학 지식은\n직업의 바탕', detail: '여러 분야'),
    CausalNode(CausalRole.process, '기술 발달\n융합 직업', detail: '인공지능 · 빅데이터'),
    CausalNode(CausalRole.process, '윤리와 책임을\n생각함', detail: '편리함 · 문제'),
    CausalNode(CausalRole.result, '단계적\n진로 준비', detail: '관심 → 계획'),
  ]),
};

final _links = sciLinkNodes(const [
  '과학과 나의 미래', '과학과 직업', '새로운 직업', '과학기술 윤리', '진로 탐색', '실천 계획',
  '초3 · 탐구', '초6 · 띠그래프', '고 · 통합과학', '고 · 탐구실험',
]);

void _addVariants() {
  const j = {'a': 20, 'b': 10, 'c': 15};
  for (final e in j.entries) {
    _graphs['jobs@${e.key}'] = _jobsV(e.value);
  }
  const p = {'a': [60, 40, 60, 40], 'b': [50, 50, 50, 50], 'c': [80, 40, 40, 40]};
  for (final e in p.entries) {
    _bars['plan@${e.key}'] = _planV(e.value);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG3u23Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u23', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g3u23_jobs.webp',
        'assets/images/mid_science/v2/msci_g3u23_future.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u23', _acc, chains: _chains);
  sciRegisterLinks('u23', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (3, 8), (5, 9)]);
}
