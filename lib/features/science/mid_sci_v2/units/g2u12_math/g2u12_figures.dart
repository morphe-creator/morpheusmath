/// 중2 (12) 식물과 에너지 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u12_xxx:이름 | 설명` 으로 부른다. [registerMidSciG2u12Figures] 가 등록한다.
/// 빛의 세기 그래프: 기포 수 = 6 × 단계(광포화 단계 k 이후에는 6k로 일정).
/// 온도 그래프: 광합성량 = 90 − 0.2 × (온도 − 알맞은 온도)² (0 아래는 0으로 자름).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g2.color;

const kMidSciG2u12FigureNames = [
  'u12_photo', 'u12_graph', 'u12_bars', 'u12_diagram', 'u12_links', 'u12_chain',
];

bool _registered = false;

const _leafC = Color(0xFF4E9B4B);
const _edge = Color(0xFFD8CDB8);
const _earth = Color(0xFF8D6E4F);

/// 빛의 세기(단계 0~10)와 1분 동안의 기포 수. 광포화 단계 [k].
SciGraphSpec _satV(int k) => SciGraphSpec(
      xLabel: '빛의 세기(단계)',
      yLabel: '1분 동안 기포 수(개)',
      xMax: 10,
      yMax: 40,
      xTicks: const [0, 2, 4, 6, 8, 10],
      yTicks: const [0, 10, 20, 30, 40],
      series: [
        SciSeries('', const Color(0xFF0E96A3), [for (var x = 0; x <= 10; x += 1) Offset(x.toDouble(), 6.0 * (x < k ? x : k))], dots: true),
      ],
      note: '같은 수초 · 같은 온도',
    );

SciGraphSpec _tempV(int p) => SciGraphSpec(
      xLabel: '온도(°C)',
      yLabel: '광합성량(상대값)',
      xMax: 50,
      yMax: 100,
      xTicks: const [0, 10, 20, 30, 40, 50],
      yTicks: const [0, 20, 40, 60, 80, 100],
      series: [
        SciSeries('', const Color(0xFFD9822B), [
          for (var t = 0; t <= 50; t += 10) Offset(t.toDouble(), (90 - 0.2 * (t - p) * (t - p)).clamp(0.0, 100.0).toDouble()),
        ], dots: true),
      ],
      note: '빛 · 이산화 탄소는 충분',
    );

const _transSets = {
  't0': [50, 30, 12, 3],
  't1': [48, 28, 10, 2],
  't2': [54, 33, 15, 4],
};
const _transNames = ['맑고 건조한 낮', '맑고 습한 낮', '흐리고 습한 날', '밤'];
const _transC = [Color(0xFFE0762B), Color(0xFFD9A441), Color(0xFF8DB04A), Color(0xFF5B7A92)];

SciBarsSpec _transV(List<int> c) => SciBarsSpec(
      title: '한 시간 동안 증산된 물의 양',
      items: [for (var i = 0; i < 4; i++) (_transNames[i].replaceFirst(' ', '\n'), c[i].toDouble(), _transC[i])],
      max: 60,
      unit: 'g',
    );

SciBarsSpec _o2V(int p, int r) => SciBarsSpec(
      title: '1시간 동안의 산소(빛이 있을 때)',
      items: [
        ('광합성으로\n만든 산소', p.toDouble(), const Color(0xFF4E9B4B)),
        ('호흡으로\n쓴 산소', r.toDouble(), const Color(0xFFD9822B)),
        ('밖으로 나온\n산소', (p - r).toDouble(), const Color(0xFF3E7FD0)),
      ],
      max: 20,
      unit: '개',
    );

final _graphs = <String, SciGraphSpec>{'sat': _satV(6), 'temp': _tempV(30)};
final _bars = <String, SciBarsSpec>{'trans': _transV(_transSets['t0']!), 'o2': _o2V(12, 2)};

List<SciPart> _bean(List<Offset> pts, {double dx = 0}) => [
      SciCurvePart([for (final p in pts) p.translate(dx, 0)], _leafC, closed: true, fill: const Color(0xFFBFE0B0), w: 1.8),
    ];

const _openL = [Offset(96, 60), Offset(80, 80), Offset(76, 110), Offset(80, 140), Offset(96, 160), Offset(90, 140), Offset(88, 110), Offset(90, 80)];
const _openR = [Offset(104, 60), Offset(120, 80), Offset(124, 110), Offset(120, 140), Offset(104, 160), Offset(110, 140), Offset(112, 110), Offset(110, 80)];
const _shutL = [Offset(96, 60), Offset(89, 80), Offset(91, 110), Offset(89, 140), Offset(96, 160), Offset(98, 140), Offset(99, 110), Offset(98, 80)];
const _shutR = [Offset(104, 60), Offset(111, 80), Offset(109, 110), Offset(111, 140), Offset(104, 160), Offset(102, 140), Offset(101, 110), Offset(102, 80)];

final _diagrams = <String, SciDiagramSpec>{
  'photosyn': SciDiagramSpec([
    const SciRectPart(Rect.fromLTRB(140, 56, 260, 160), Color(0xFFD8EBC9), line: _leafC, radius: 28),
    const SciTextPart('엽록체\n(광합성 장소)', Offset(200, 108), size: 12, color: _leafC, maxW: 110),
    const SciCirclePart(Offset(26, 34), 12, Color(0xFFF3C93F)),
    const SciTextPart('빛에너지', Offset(80, 32), size: 12, color: Color(0xFFB7791F), maxW: 60),
    SciArrowPart(const Offset(52, 44), const Offset(142, 78), Color(0xFFB7791F), w: 2),
    const SciTextPart('물', Offset(56, 108), size: 12, color: kSciCold, maxW: 60),
    SciArrowPart(const Offset(76, 108), const Offset(140, 108), kSciCold, w: 2),
    const SciTextPart('이산화 탄소', Offset(52, 170), size: 12, color: kSciSoft, maxW: 80),
    SciArrowPart(const Offset(78, 160), const Offset(142, 140), kSciSoft, w: 2),
    SciArrowPart(const Offset(260, 84), const Offset(310, 62), _leafC, w: 2),
    const SciTextPart('포도당', Offset(348, 62), size: 12, color: _leafC, maxW: 70),
    SciArrowPart(const Offset(260, 134), const Offset(310, 158), kSciCold, w: 2),
    const SciTextPart('산소', Offset(348, 160), size: 12, color: kSciCold, maxW: 70),
    const SciTextPart('물 + 이산화 탄소 → 포도당 + 산소', Offset(200, 204), size: 13, color: kSciInk),
    const SciTextPart('빛에너지는 포도당 속에 화학 에너지로 저장돼요', Offset(200, 232), size: 12, color: kSciSoft),
  ]),
  'starch': SciDiagramSpec([
    const SciTextPart('은박지로 가린 잎', Offset(105, 20), size: 12, color: kSciSoft),
    const SciTextPart('빛을 받은 잎', Offset(295, 20), size: 12, color: _leafC),
    const SciRectPart(Rect.fromLTRB(30, 36, 180, 130), Color(0xFFD8C39A), line: _earth, radius: 14),
    const SciRectPart(Rect.fromLTRB(220, 36, 370, 130), Color(0xFF5A4B9B), line: Color(0xFF3F3470), radius: 14),
    SciCurvePart(const [Offset(46, 83), Offset(164, 83)], _earth, w: 1.4),
    SciCurvePart(const [Offset(236, 83), Offset(354, 83)], const Color(0xFFB9B0E0), w: 1.4),
    const SciTextPart('갈색', Offset(105, 160), size: 13, color: _earth),
    const SciTextPart('청람색', Offset(295, 160), size: 13, color: Color(0xFF5A4B9B)),
    const SciTextPart('녹말이 없어요', Offset(105, 182), size: 12, color: kSciSoft),
    const SciTextPart('녹말이 있어요', Offset(295, 182), size: 12, color: kSciSoft),
    const SciTextPart('요오드 용액을 떨어뜨린 결과', Offset(200, 214), size: 11, color: kSciSoft),
    const SciTextPart('빛을 받아 광합성한 곳에만 녹말이 생겨요', Offset(200, 236), size: 12, color: kSciInk),
  ]),
  'stoma': SciDiagramSpec([
    const SciTextPart('열림', Offset(100, 24), size: 13, color: _leafC),
    const SciTextPart('닫힘', Offset(300, 24), size: 13, color: kSciSoft),
    ..._bean(_openL),
    ..._bean(_openR),
    ..._bean(_shutL, dx: 200),
    ..._bean(_shutR, dx: 200),
    const SciCirclePart(Offset(83, 100), 3, _leafC),
    const SciCirclePart(Offset(83, 120), 3, _leafC),
    const SciCirclePart(Offset(117, 100), 3, _leafC),
    const SciCirclePart(Offset(117, 120), 3, _leafC),
    const SciTextPart('공변세포', Offset(38, 84), size: 12, color: _leafC, maxW: 64),
    SciArrowPart(const Offset(62, 92), const Offset(77, 104), _leafC, w: 1.2),
    SciArrowPart(const Offset(100, 152), const Offset(100, 74), kSciCold, w: 2.4),
    const SciTextPart('수증기', Offset(100, 176), size: 12, color: kSciCold),
    const SciTextPart('기공', Offset(160, 64), size: 12, color: kSciInk),
    SciArrowPart(const Offset(148, 70), const Offset(106, 100), kSciSoft, w: 1.2),
    const SciTextPart('물이 들어가 팽팽해져요', Offset(100, 206), size: 12, color: kSciSoft, maxW: 190),
    const SciTextPart('물이 빠져 쭈글해져요', Offset(300, 206), size: 12, color: kSciSoft, maxW: 190),
    const SciTextPart('수증기 나감 · 이산화 탄소 들어옴', Offset(100, 232), size: 11, color: kSciInk, maxW: 196),
    const SciTextPart('기체가 거의 드나들지 않아요', Offset(300, 232), size: 11, color: kSciInk, maxW: 196),
  ]),
  'water': SciDiagramSpec([
    SciArrowPart(const Offset(246, 52), const Offset(50, 52), kSciHot, w: 2.4),
    const SciTextPart('증산 작용이 물을 끌어올려요', Offset(150, 34), size: 12, color: kSciHot, maxW: 260),
    for (final (i, (name, desc, col)) in const [
      ('뿌리', '물을\n흡수', _earth),
      ('줄기', '물관으로\n올라감', _earth),
      ('잎', '기공에서\n증산', _leafC),
      ('공기', '수증기가\n됨', kSciCold),
    ].indexed) ...[
      SciBoxPart(name, Offset(46.0 + i * 102, 112), col, w: 78, h: 40, filled: true, size: 13),
      SciTextPart(desc, Offset(46.0 + i * 102, 162), size: 12, color: kSciInk, maxW: 90),
      if (i < 3) SciArrowPart(Offset(88.0 + i * 102, 112), Offset(104.0 + i * 102, 112), kSciInk, w: 2),
    ],
    const SciTextPart('물이 지나가는 길: 뿌리 → 줄기 → 잎 → 공기', Offset(200, 222), size: 12, color: kSciSoft),
  ]),
  'day': SciDiagramSpec([
    const SciRectPart(Rect.fromLTRB(10, 34, 195, 206), Color(0xFFFFF4CC), line: _edge, radius: 10),
    const SciRectPart(Rect.fromLTRB(205, 34, 390, 206), Color(0xFFDCE4F2), line: _edge, radius: 10),
    const SciTextPart('낮 · 광합성 + 호흡', Offset(102, 20), size: 12, color: Color(0xFFB7791F)),
    const SciTextPart('밤 · 호흡만', Offset(298, 20), size: 12, color: Color(0xFF3F5F8F)),
    const SciCirclePart(Offset(102, 118), 28, _leafC),
    const SciTextPart('식물', Offset(102, 118), size: 12, color: Colors.white),
    const SciCirclePart(Offset(298, 118), 28, _leafC),
    const SciTextPart('식물', Offset(298, 118), size: 12, color: Colors.white),
    const SciTextPart('이산화 탄소', Offset(50, 58), size: 12, color: kSciSoft, maxW: 80),
    SciArrowPart(const Offset(50, 70), const Offset(78, 104), kSciSoft, w: 2),
    const SciTextPart('산소', Offset(152, 58), size: 12, color: kSciCold),
    SciArrowPart(const Offset(126, 104), const Offset(152, 70), kSciCold, w: 2),
    const SciTextPart('산소', Offset(250, 58), size: 12, color: kSciCold),
    SciArrowPart(const Offset(250, 70), const Offset(274, 104), kSciCold, w: 2),
    const SciTextPart('이산화 탄소', Offset(346, 58), size: 12, color: kSciSoft, maxW: 80),
    SciArrowPart(const Offset(322, 104), const Offset(346, 70), kSciSoft, w: 2),
    const SciTextPart('광합성량 > 호흡량', Offset(102, 172), size: 12, color: kSciInk, maxW: 170),
    const SciTextPart('광합성은 멈추고\n호흡만 일어나요', Offset(298, 176), size: 12, color: kSciInk, maxW: 170),
    const SciTextPart('낮에는 산소가 나가고 밤에는 산소가 들어와요', Offset(200, 232), size: 12, color: kSciSoft),
  ]),
  'btb': SciDiagramSpec([
    for (final (i, (name, col, sub)) in const [
      ('노란색', Color(0xFFF2D34A), '이산화 탄소\n많음'),
      ('초록색', Color(0xFF6DB56B), '이산화 탄소\n보통'),
      ('파란색', Color(0xFF3E7FD0), '이산화 탄소\n적음'),
    ].indexed) ...[
      SciRectPart(Rect.fromLTWH(54.0 + i * 120, 26, 52, 70), col, line: kSciSoft, radius: 8),
      SciTextPart('$name\n$sub', Offset(80.0 + i * 120, 128), size: 12, color: kSciInk, maxW: 110),
    ],
    SciArrowPart(const Offset(90, 170), const Offset(310, 170), kSciCold, w: 2),
    const SciTextPart('수초 + 빛(광합성): 이산화 탄소가 줄어요', Offset(200, 186), size: 12, color: kSciCold, maxW: 330),
    SciArrowPart(const Offset(310, 208), const Offset(90, 208), kSciHot, w: 2),
    const SciTextPart('입김을 불어 넣음: 이산화 탄소가 늘어요', Offset(200, 226), size: 12, color: kSciHot, maxW: 330),
  ]),
};

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '빛에서 밤의 에너지까지', nodes: [
    CausalNode(CausalRole.cause, '빛 + 물 +\n이산화 탄소', detail: '엽록체에서 광합성'),
    CausalNode(CausalRole.process, '포도당과\n산소 생성', detail: '빛에너지를 화학 에너지로'),
    CausalNode(CausalRole.process, '호흡으로\n에너지 얻음', detail: '낮과 밤 모두'),
    CausalNode(CausalRole.result, '밤에도\n살아감', detail: '남은 양분은 저장'),
  ]),
};

final _links = sciLinkNodes(const [
  '식물과 에너지', '광합성', '광합성 조건', '증산 작용', '호흡과 저장', '양분의 저장',
  '초6 · 식물의 구조', '중1 · 생물의 구성', '중2 · 동물과 에너지', '중3 · 생식과 유전', '고 · 생명과학',
]);

void _addVariants() {
  for (final k in const [4, 5, 6]) {
    _graphs['sat@k$k'] = _satV(k);
  }
  for (final p in const [20, 30]) {
    _graphs['temp@p$p'] = _tempV(p);
  }
  for (final e in _transSets.entries) {
    _bars['trans@${e.key}'] = _transV(e.value);
  }
  for (final e in const {'a': (12, 2), 'b': (15, 3), 'c': (14, 4), 'd': (18, 6)}.entries) {
    _bars['o2@${e.key}'] = _o2V(e.value.$1, e.value.$2);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG2u12Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u12', _acc,
      photos: const [
        'assets/images/mid_science/v2/msci_g2u12_leaf.webp',
        'assets/images/mid_science/v2/msci_g2u12_store.webp',
      ],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u12', _acc, chains: _chains);
  sciRegisterLinks('u12', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (1, 7), (0, 8), (5, 9), (4, 10)]);
}
