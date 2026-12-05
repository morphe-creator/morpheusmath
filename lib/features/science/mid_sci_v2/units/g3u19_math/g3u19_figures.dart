/// 중과 (19) 운동과 에너지 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u19_xxx:이름 | 설명` 으로 부른다. [registerMidSciG3u19Figures] 가 등록한다.
/// 그래프 · 막대 · 도식은 ../sci_kit/sci_concept_kit.dart, 인과 카드는 sci_fig_kit.dart 의 sciRegisterCausal 을 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g3.color;
const _pe = kSciCold; // 위치 에너지
const _ke = kSciHot; // 운동 에너지
const _me = kSciGreen; // 역학적 에너지

const kMidSciG3u19FigureNames = [
  'u19_photo', 'u19_graph', 'u19_bars', 'u19_diagram', 'u19_links', 'u19_chain', 'u19_contrast', 'u19_whatif',
];

bool _registered = false;

List<Offset> _f(double Function(double) y, double a, double b, {int n = 24}) => [for (var i = 0; i <= n; i++) Offset(a + (b - a) * i / n, y(a + (b - a) * i / n))];

final _graphs = <String, SciGraphSpec>{
  'dist': SciGraphSpec(xLabel: '시간(s)', yLabel: '이동 거리(m)', xMax: 10, yMax: 60, xTicks: const [0, 2, 4, 6, 8, 10], yTicks: const [0, 20, 40, 60], series: const [
    SciSeries('서연 5 m/s', kSciHot, [Offset(0, 0), Offset(10, 50)], labelAt: Offset(5.2, 38)),
    SciSeries('민준 2 m/s', kSciCold, [Offset(0, 0), Offset(10, 20)], labelAt: Offset(8.2, 8)),
  ], note: '기울기가 클수록 빨라요'),
  'speed': SciGraphSpec(xLabel: '시간(s)', yLabel: '속력(m/s)', xMax: 10, yMax: 6, xTicks: const [0, 2, 4, 6, 8, 10], yTicks: const [0, 2, 4, 6], series: const [
    SciSeries('서연 5 m/s', kSciHot, [Offset(0, 5), Offset(10, 5)], labelAt: Offset(5, 5.5)),
    SciSeries('', kSciHot, [Offset(10, 0), Offset(10, 5)], dashed: true),
    SciSeries('넓이 = 50 m', kSciHot, [Offset(5, 2.5), Offset(5, 2.5)], labelAt: Offset(5, 2.5)),
  ], note: '넓이 5 × 10 = 50 m = 이동 거리'),
  'accel': SciGraphSpec(xLabel: '시간(s)', yLabel: '속력(m/s)', xMax: 4, yMax: 8, xTicks: const [0, 1, 2, 3, 4], yTicks: const [0, 2, 4, 6, 8], series: const [
    SciSeries('미끄럼틀', kSciWarm, [Offset(0, 0), Offset(4, 8)], dots: true, labelAt: Offset(2.6, 6.4)),
  ], note: '1초마다 2 m/s씩 일정하게 빨라져요'),
  'fall': SciGraphSpec(xLabel: '시간(s)', yLabel: '속력(m/s)', xMax: 3, yMax: 30, xTicks: const [0, 1, 2, 3], yTicks: const [0, 9.8, 19.6, 29.4], series: const [
    SciSeries('자유 낙하', kSciHot, [Offset(0, 0), Offset(3, 29.4)], dots: true, labelAt: Offset(1.9, 25)),
  ], note: '기울기 9.8: 1초마다 9.8 m/s씩'),
  'falld': SciGraphSpec(xLabel: '시간(s)', yLabel: '떨어진 거리(m)', xMax: 3, yMax: 45, xTicks: const [0, 1, 2, 3], yTicks: const [0, 15, 30, 45], series: [
    SciSeries('떨어진 거리', kSciHot, _f((t) => 4.9 * t * t, 0, 3), smooth: true, labelAt: const Offset(1.4, 30)),
  ], marks: const [(Offset(1, 4.9), '4.9 m', kSciInk), (Offset(2, 19.6), '19.6 m', kSciInk), (Offset(3, 44.1), '44.1 m', kSciInk)], note: '시간이 2배면 거리는 4배(곡선)'),
  'energy': SciGraphSpec(xLabel: '높이(m)', yLabel: '에너지(J)', xMax: 10, yMax: 100, xTicks: const [0, 5, 10], yTicks: const [0, 49, 98], series: const [
    SciSeries('위치 에너지', _pe, [Offset(0, 0), Offset(10, 98)], labelAt: Offset(7.6, 58)),
    SciSeries('운동 에너지', _ke, [Offset(0, 98), Offset(10, 0)], labelAt: Offset(2.4, 58)),
    SciSeries('역학적 에너지', _me, [Offset(0, 98), Offset(10, 98)], labelAt: Offset(3.6, 92)),
  ], note: '두 에너지의 합은 늘 98 J'),
  'damp': SciGraphSpec(xLabel: '시간', yLabel: '역학적 에너지(상댓값)', xMax: 10, yMax: 100, xTicks: const [0, 5, 10], yTicks: const [0, 50, 100], series: [
    const SciSeries('마찰 없음', _me, [Offset(0, 90), Offset(10, 90)], dashed: true, labelAt: Offset(6.4, 96)),
    SciSeries('실제 그네', kSciWarm, _f((t) => 90 * _exp(-0.28 * t), 0, 10), smooth: true, labelAt: const Offset(6.8, 30)),
  ], note: '줄어든 몫은 열 · 소리 에너지로'),
};

String _n(double d) {
  final r = (d * 10).round();
  return r % 10 == 0 ? '${r ~/ 10}' : '${r ~/ 10}.${r % 10}';
}

double _exp(double x) {
  // 작은 범위에서 쓰는 지수 함수(dart:math 없이).
  var s = 1.0, t = 1.0;
  for (var i = 1; i < 30; i++) {
    t *= x / i;
    s += t;
  }
  return s;
}

final _bars = <String, SciBarsSpec>{
  'brake': const SciBarsSpec(title: '같은 브레이크 힘에서 멈출 때까지 거리', items: [('속력 1배', 1, kSciCold), ('속력 2배', 4, kSciWarm)], max: 5, unit: '배'),
};

final _diagrams = <String, SciDiagramSpec>{
  'kmh': SciDiagramSpec([
    SciBoxPart('1 m/s', Offset(70, 60), kSciCold, filled: true),
    SciArrowPart(Offset(122, 60), Offset(270, 60), kSciInk, label: '× 3600(1시간 = 3600초)'),
    SciBoxPart('3600 m/h', Offset(330, 60), kSciWarm, w: 110),
    SciArrowPart(Offset(330, 80), Offset(330, 150), kSciInk, label: '÷ 1000'),
    SciBoxPart('3.6 km/h', Offset(330, 175), kSciHot, filled: true),
    SciTextPart('그래서 m/s → km/h는 × 3.6', Offset(140, 175), size: 14, maxW: 220),
  ], h: 240),
  'strobe': SciDiagramSpec([
    SciRectPart(Rect.fromLTWH(150, 10, 100, 230), Color(0xFF26313F)),
    SciCirclePart(Offset(200, 24), 9, kSciSun),
    SciCirclePart(Offset(200, 29), 9, kSciSun),
    SciCirclePart(Offset(200, 44), 9, kSciSun),
    SciCirclePart(Offset(200, 68), 9, kSciSun),
    SciCirclePart(Offset(200, 102), 9, kSciSun),
    SciCirclePart(Offset(200, 146), 9, kSciSun),
    SciCirclePart(Offset(200, 200), 9, kSciSun),
    SciTextPart('0.1초마다 한 장', Offset(325, 30)),
    SciTextPart('간격이 점점 넓어짐', Offset(330, 90), color: kSciHot, maxW: 130),
    SciArrowPart(Offset(270, 110), Offset(270, 210), kSciHot),
  ], h: 250),
  'feather': SciDiagramSpec([
    SciTextPart('공기 중', Offset(100, 14), size: 13),
    SciRectPart(Rect.fromLTWH(60, 28, 80, 200), Color(0xFFEAF2FB), line: kSciSoft, radius: 14),
    SciCirclePart(Offset(84, 190), 8, Color(0xFF7D8590), label: '쇠'),
    SciTextPart('깃털', Offset(116, 70), color: kSciWarm),
    SciTextPart('공기를 뺀 관', Offset(290, 14), size: 13),
    SciRectPart(Rect.fromLTWH(250, 28, 80, 200), Color(0xFFF4F4F4), line: kSciSoft, radius: 14),
    SciCirclePart(Offset(274, 190), 8, Color(0xFF7D8590), label: '쇠'),
    SciTextPart('깃털', Offset(306, 190), color: kSciWarm),
    SciTextPart('나란히 떨어짐', Offset(290, 244), color: kSciHot),
  ], h: 256),
  'mass': SciDiagramSpec([
    SciBoxPart('빈 카트', Offset(140, 50), kSciCold),
    SciArrowPart(Offset(20, 50), Offset(88, 50), kSciInk, label: '작은 힘'),
    SciTextPart('가벼워서 작은 힘으로도 잘 빨라짐', Offset(295, 50), maxW: 200),
    SciBoxPart('꽉 찬 카트', Offset(140, 140), kSciWarm, filled: true),
    SciArrowPart(Offset(20, 140), Offset(88, 140), kSciInk, label: '큰 힘', w: 5),
    SciTextPart('무거워서 큰 힘이 있어야 빨라짐', Offset(295, 140), maxW: 200),
    SciTextPart('중력: 질량 2배 → 힘 2배, 빨라지기 어려움도 2배 → 빨라지는 정도는 같음', Offset(200, 205), color: kSciHot, maxW: 370),
  ], h: 240),
  'work': SciDiagramSpec([
    SciTextPart('들어 올리기: 일을 함', Offset(100, 14), size: 13, color: kSciGreen),
    SciBoxPart('처음', Offset(80, 205), kSciSoft, w: 70),
    SciBoxPart('가방', Offset(80, 75), kSciWarm, w: 70, filled: true),
    SciArrowPart(Offset(80, 185), Offset(80, 97), kSciGreen, label: '이동(위)'),
    SciArrowPart(Offset(150, 200), Offset(150, 90), kSciHot, label: '힘(위)'),
    SciTextPart('메고 걷기: 가방에 한 일 0', Offset(300, 14), size: 13, color: kSciHot),
    SciBoxPart('가방', Offset(260, 110), kSciWarm, w: 70, filled: true),
    SciArrowPart(Offset(260, 200), Offset(260, 132), kSciHot, label: '힘(위)'),
    SciArrowPart(Offset(300, 110), Offset(385, 110), kSciGreen, label: '이동(옆)'),
    SciTextPart('힘과 이동 방향이 직각', Offset(320, 225), maxW: 150),
  ], h: 250),
  'cart': SciDiagramSpec([
    SciCurvePart([Offset(10, 60), Offset(150, 190)], kSciSoft, w: 4),
    SciCurvePart([Offset(150, 190), Offset(390, 190)], kSciSoft, w: 4),
    SciBoxPart('수레', Offset(70, 108), kSciWarm, w: 60, filled: true),
    SciArrowPart(Offset(170, 170), Offset(230, 170), kSciHot, label: '빠를수록'),
    SciBoxPart('나무 도막', Offset(270, 174), Color(0xFF8A6A3A), w: 70, h: 28),
    SciArrowPart(Offset(310, 150), Offset(380, 150), kSciGreen, label: '밀려난 거리'),
    SciTextPart('빗면이 높을수록 속력이 빨라요', Offset(200, 224)),
  ], h: 240),
  'pendulum': SciDiagramSpec([
    // 실 길이 160 으로 A · O · B 가 모두 받침점에서 같은 거리(원호).
    SciRectPart(Rect.fromLTWH(150, 10, 100, 8), kSciSoft),
    SciCurvePart([Offset(200, 18), Offset(110, 150)], kSciSoft, w: 1.6),
    SciCurvePart([Offset(200, 18), Offset(200, 178)], kSciSoft, w: 1.6),
    SciCurvePart([Offset(200, 18), Offset(290, 150)], kSciSoft, w: 1.6),
    SciCurvePart([Offset(110, 150), Offset(150, 170), Offset(200, 178), Offset(250, 170), Offset(290, 150)], kSciWarm, w: 2),
    SciCirclePart(Offset(110, 150), 12, kSciCold, label: 'A'),
    SciCirclePart(Offset(200, 178), 12, kSciHot, label: 'O'),
    SciCirclePart(Offset(290, 150), 12, kSciCold, label: 'B'),
    SciTextPart('양 끝: 순간 멈춤, 위치 에너지 최대', Offset(62, 196), maxW: 120),
    SciTextPart('가장 낮은 곳: 가장 빠름, 운동 에너지 최대', Offset(220, 226), maxW: 320),
  ], h: 250),
  'coaster': SciDiagramSpec([
    // 지면 y = 236, 1 m = 10 칸: A 20 m(y 36) · B 5 m(y 186) · C 15 m(y 86).
    SciCurvePart([Offset(20, 36), Offset(50, 37), Offset(100, 90), Offset(150, 170), Offset(200, 186), Offset(250, 160), Offset(290, 100), Offset(320, 86), Offset(350, 100), Offset(390, 160)], kSciHot, w: 4),
    SciCirclePart(Offset(40, 36), 10, kSciCold, label: 'A'),
    SciTextPart('20 m', Offset(40, 16)),
    SciCirclePart(Offset(200, 186), 10, kSciCold, label: 'B'),
    SciTextPart('5 m', Offset(200, 208)),
    SciCirclePart(Offset(320, 86), 10, kSciCold, label: 'C'),
    SciTextPart('15 m', Offset(320, 64)),
    SciCurvePart([Offset(10, 236), Offset(390, 236)], kSciSoft, w: 2),
    SciTextPart('기준면(지면)', Offset(340, 250)),
  ], h: 260),
};
final _chains = <String, CausalChainSpec>{
  'fall': const CausalChainSpec(title: '떨어질수록 빨라지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '중력이 계속 아래로 작용', detail: '떨어지는 동안 내내 같은 방향이에요.'),
    CausalNode(CausalRole.process, '힘의 방향 = 운동 방향', detail: '미는 방향으로 움직여요.'),
    CausalNode(CausalRole.result, '1초마다 9.8 m/s씩 빨라짐', detail: '시간-속력 그래프가 기울어진 직선'),
  ]),
  'pe': const CausalChainSpec(title: '들어 올린 일이 위치 에너지가 되는 까닭', nodes: [
    CausalNode(CausalRole.cause, '중력을 거슬러 들어 올림', detail: '무게만큼의 힘으로 높이만큼 이동'),
    CausalNode(CausalRole.process, '한 일 = 9.8 × 질량 × 높이', detail: '2 kg, 5 m면 98 J'),
    CausalNode(CausalRole.result, '그만큼 위치 에너지로 저장', detail: '떨어지며 다시 일을 할 수 있어요.'),
  ]),
  'damp': const CausalChainSpec(title: '그네가 결국 멈추는 까닭', nodes: [
    CausalNode(CausalRole.cause, '공기 저항 · 고리의 마찰', detail: '운동을 방해해요.'),
    CausalNode(CausalRole.process, '역학적 에너지 일부가 열 · 소리로', detail: '고리가 살짝 따뜻해지고 삐걱 소리가 나요.'),
    CausalNode(CausalRole.process, '양 끝 높이가 조금씩 낮아짐', detail: '역학적 에너지가 줄었어요.'),
    CausalNode(CausalRole.result, '결국 멈춤(에너지 전체는 보존)', detail: '사라진 것이 아니라 바뀐 거예요.'),
  ]),
  'answer': const CausalChainSpec(title: '속력에서 에너지 보존까지', nodes: [
    CausalNode(CausalRole.cause, '속력 = 거리 ÷ 시간', detail: '1 m/s = 3.6 km/h'),
    CausalNode(CausalRole.process, '중력이 계속 작용 → 자유 낙하', detail: '1초마다 9.8 m/s'),
    CausalNode(CausalRole.process, '중력이 한 일 → 운동 에너지', detail: '위치 에너지가 줄어든 만큼'),
    CausalNode(CausalRole.result, '역학적 에너지 보존', detail: '마찰이 있으면 일부는 열 · 소리로'),
  ]),
};

const _contrasts = <String, CausalContrastSpec>{
  'liftfall': CausalContrastSpec(
    situation: '공사장 추를 들어 올렸다가 떨어뜨릴 때',
    a: CausalContrastSide(title: '들어 올릴 때', rows: [('일을 하는 쪽', '사람(기계)'), ('힘 방향', '위(중력과 반대)'), ('늘어나는 것', '위치 에너지')]),
    b: CausalContrastSide(title: '떨어질 때', rows: [('일을 하는 쪽', '중력'), ('힘 방향', '아래(운동 방향)'), ('늘어나는 것', '운동 에너지')]),
    punch: '들어 올린 일만큼 저장되고, 떨어지며 중력이 한 일만큼 운동 에너지가 돼요.',
  ),
};

final _whatIfs = <String, CausalWhatIfSpec>{
  'pe': CausalWhatIfSpec(
    title: '만약 질량과 높이를 바꾸면?',
    knobs: const [
      CausalKnob(label: '질량', min: 1, max: 4, divisions: 3, initial: 1, unit: ' kg'),
      CausalKnob(label: '높이', min: 5, max: 20, divisions: 3, initial: 5, unit: ' m'),
    ],
    gauges: [CausalGauge(label: '위치 에너지', value: (v) => 9.8 * v[0] * v[1], max: 784, format: (d) => '${_n(d)} J')],
    caption: (v) => '9.8 × ${v[0].round()} × ${v[1].round()} = ${_n(9.8 * v[0] * v[1])} J. 질량이나 높이가 2배면 위치 에너지도 2배예요.',
    note: '기준면(지면)에서 잰 높이예요.',
    goal: (v) => v[0] >= 2 && v[1] >= 10,
  ),
};

final _links = sciLinkNodes(const [
  '운동과 에너지', '속력 · 그래프', '자유 낙하', '일 · 위치 에너지', '운동 에너지', '역학적 에너지 보존',
  '초등 · 물체의 운동', '중1 · 힘의 작용', '중2 · 전기 에너지', '고등 · 발전기', '고등 · 물리학',
]);


// ── 진술 은행 상황(변형) 그림: content/banks/g3u19.bank.txt 의 @var 와 이름을 맞춘다(`이름@상황`). ──

double _ceilTo(double v, double step) => (v / step).ceil() * step;

SciGraphSpec _distV(int a, int b) {
  final ym = _ceilTo(a * 10.0, 20);
  return SciGraphSpec(xLabel: '시간(s)', yLabel: '이동 거리(m)', xMax: 10, yMax: ym, xTicks: const [0, 2, 4, 6, 8, 10], yTicks: [for (var y = 0.0; y <= ym; y += 20) y], series: [
    SciSeries('서연 $a m/s', kSciHot, [Offset.zero, Offset(10, a * 10.0)], labelAt: Offset(5.2, a * 5.0 + ym * .12)),
    SciSeries('민준 $b m/s', kSciCold, [Offset.zero, Offset(10, b * 10.0)], labelAt: Offset(8.2, b * 8.2 - ym * .1)),
  ]);
}

/// 버스 곡선을 평균 [v] 가 되게 비례 확대 · 축소(그래프 아래 넓이 ÷ 10분 = v).
SciGraphSpec _busV(double v) {
  const base = [Offset(0, 0), Offset(0.5, 12), Offset(1.2, 24), Offset(2.2, 30), Offset(2.8, 22), Offset(3.4, 8), Offset(3.9, 1.5), Offset(4.2, 0), Offset(5, 0), Offset(5.3, 1.5), Offset(5.8, 10), Offset(6.6, 26), Offset(7.6, 32), Offset(8.6, 24), Offset(9.4, 10), Offset(10, 0)];
  final k = v / 16.09, ym = _ceilTo(32 * k + 4, 20); // 꺾은선 넓이 평균 16.09 → 정확히 평균 v 가 되게
  String n(double x) => x == x.roundToDouble() ? '${x.round()}' : x.toStringAsFixed(1);
  return SciGraphSpec(xLabel: '시간(분)', yLabel: '속력(km/h)', xMax: 10, yMax: ym, xTicks: const [0, 2, 4, 6, 8, 10], yTicks: [0, ym / 2, ym], series: [
    SciSeries('버스', kSciWarm, [for (final p in base) Offset(p.dx, p.dy * k)], smooth: true, labelAt: Offset(7.6, 32 * k + ym * .08)),
    SciSeries('평균 ${n(v)} km/h', kSciInk, [Offset(0, v), Offset(10, v)], dashed: true, labelAt: Offset(4.6, v + ym * .1)),
  ]);
}

SciGraphSpec _energyV(int m, int hTop) {
  final e = 9.8 * m * hTop;
  String n(double x) => x == x.roundToDouble() ? '${x.round()}' : x.toStringAsFixed(1);
  return SciGraphSpec(xLabel: '높이(m)', yLabel: '에너지(J)', xMax: hTop.toDouble(), yMax: e * 1.02, xTicks: [0, hTop / 2, hTop.toDouble()], yTicks: [0, e / 2, e], series: [
    SciSeries('위치 에너지', _pe, [Offset.zero, Offset(hTop.toDouble(), e)], labelAt: Offset(hTop * .76, e * .58)),
    SciSeries('운동 에너지', _ke, [Offset(0, e), Offset(hTop.toDouble(), 0)], labelAt: Offset(hTop * .24, e * .58)),
    SciSeries('역학적 에너지', _me, [Offset(0, e), Offset(hTop.toDouble(), e)], labelAt: Offset(hTop * .36, e * .93)),
  ], note: '두 에너지의 합은 늘 ${n(e)} J');
}

/// 롤러코스터: 지면 y 236, 가장 높은 A 가 y 36 이 되게 비례(1 m = 200 ÷ a 칸).
SciDiagramSpec _coasterV(int a, int b, int c) {
  final k = 200 / a;
  double y(num h) => 236 - h * k;
  final yb = y(b), yc = y(c);
  return SciDiagramSpec([
    SciCurvePart([Offset(20, y(a)), Offset(50, y(a) + 1), Offset(100, (y(a) + yb) / 2), Offset(150, yb - 14), Offset(200, yb), Offset(250, yb - (yb - yc) * .3), Offset(290, yc + 12), Offset(320, yc), Offset(350, yc + 12), Offset(390, yc + 60)], kSciHot, w: 4),
    SciCirclePart(Offset(40, y(a)), 10, kSciCold, label: 'A'),
    SciTextPart('$a m', Offset(40, y(a) - 20)),
    SciCirclePart(Offset(200, yb), 10, kSciCold, label: 'B'),
    SciTextPart('$b m', Offset(200, yb + 22)),
    SciCirclePart(Offset(320, yc), 10, kSciCold, label: 'C'),
    SciTextPart('$c m', Offset(320, yc - 22)),
    const SciCurvePart([Offset(10, 236), Offset(390, 236)], kSciSoft, w: 2),
    const SciTextPart('기준면(지면)', Offset(340, 250)),
  ], h: 260);
}

/// 위치 에너지 자료: 질량 [m] kg 상자가 기준면에서 [h] m 높이(20 m = 180 칸 비례).
SciDiagramSpec _peV(int m, int h) {
  final y = 220 - h * 9.0;
  return SciDiagramSpec([
    const SciCurvePart([Offset(30, 220), Offset(370, 220)], kSciSoft, w: 2),
    const SciTextPart('기준면(지면)', Offset(320, 234), color: kSciSoft),
    SciRectPart(Rect.fromLTWH(120, y + 14, 120, 220 - y - 14), const Color(0xFFEDE6DA), radius: 2),
    SciBoxPart('$m kg', Offset(180, y), kSciWarm, w: 64, h: 28, filled: true),
    SciArrowPart(Offset(280, 220), Offset(280, y), kSciCold, label: '$h m', w: 2),
    const SciTextPart('선반', Offset(180, 214), color: kSciSoft, size: 11),
  ], h: 250);
}

void _addVariants() {
  _graphs['bus'] = _busV(18);
  for (final (m, h) in const [(2, 5), (1, 10), (4, 5)]) {
    _diagrams['pe@m${m}h$h'] = _peV(m, h);
  }
  for (final (a, b) in const [(5, 2), (4, 1), (6, 3)]) {
    _graphs['dist@s${a}_$b'] = _distV(a, b);
  }
  for (final (id, v) in const [('d3', 18.0), ('d6', 36.0), ('d1_5', 9.0)]) {
    _graphs['bus@$id'] = _busV(v);
  }
  for (final (m, h) in const [(1, 10), (2, 10), (1, 20)]) {
    _graphs['energy@m${m}h$h'] = _energyV(m, h);
  }
  for (final (a, b, c) in const [(20, 5, 15), (30, 10, 20), (25, 5, 15)]) {
    _diagrams['coaster@h${a}_${b}_$c'] = _coasterV(a, b, c);
  }
}

/// 단원 그림을 등록하고(한 번만) 쓰이는 이름 목록을 확정한다.
void registerMidSciG3u19Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u19', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g3u19_fall.webp', 'assets/images/mid_science/v2/msci_g3u19_swing.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u19', _acc, chains: _chains, contrasts: _contrasts, whatIfs: _whatIfs);
  sciRegisterLinks('u19', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (4, 10), (5, 9)]);
}
