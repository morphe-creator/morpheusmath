/// 중과 (10) 빛과 파동 — 개념 틀에 끼워 넣는 과학 그림(선언형 + 빛 합성 그림 하나).
///
/// 원고에서 `그림: ext:u10_xxx:이름 | 설명` 으로 부른다. [registerMidSciG2u10Figures] 가 등록한다.
/// 각도 · 굴절 경로는 실제 값으로 계산한 좌표(입사각 30°, 물 → 공기 38.7° → 56.3°, 굴절률 1.33)다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g2.color;
const _ray = Color(0xFFE0A21B);
const _r = Color(0xFFE5322D);
const _g = Color(0xFF2EA84A);
const _b = Color(0xFF2F5FDE);
const _water = Color(0xFFDCEBFA);
const _faint = Color(0xFFB9B0A3);

const kMidSciG2u10FigureNames = [
  'u10_photo', 'u10_graph', 'u10_bars', 'u10_diagram', 'u10_rgb', 'u10_links', 'u10_chain', 'u10_contrast',
];

bool _registered = false;

List<Offset> _sine(double amp, double period, {double x0 = 0, double x1 = 8, double y0 = 0, int n = 64, double Function(double)? shape}) => [
      for (var i = 0; i <= n; i++)
        Offset(x0 + (x1 - x0) * i / n, y0 + amp * (shape ?? (p) => math.sin(p))(2 * math.pi * (x0 + (x1 - x0) * i / n) / period)),
    ];

double _rich(double p) => (math.sin(p) + .45 * math.sin(2 * p) + .25 * math.sin(3 * p)) / 1.35;

final _graphs = <String, SciGraphSpec>{
  'wave': SciGraphSpec(xLabel: '위치(cm)', yLabel: '높이(cm)', xMax: 8, yMin: -4, yMax: 4, xTicks: const [0, 1, 2, 3, 4, 5, 6, 7, 8], yTicks: const [-3, 0, 3], series: [
    const SciSeries('진동 중심', kSciSoft, [Offset(0, 0), Offset(8, 0)], dashed: true, labelAt: Offset(7.2, 0.7)),
    SciSeries('', _acc, _sine(3, 4), smooth: true),
  ], marks: const [(Offset(1, 3), '마루', kSciHot), (Offset(5, 3), '마루', kSciHot), (Offset(3, -3), '골', kSciCold), (Offset(7, -3), '골', kSciCold)]),
  'loud': SciGraphSpec(xLabel: '시간(ms)', yLabel: '공기의 떨림', xMax: 8, yMin: -4, yMax: 4, xTicks: const [0, 2, 4, 6, 8], yTicks: const [], series: [
    SciSeries('큰 소리', kSciHot, _sine(3, 4), smooth: true, labelAt: const Offset(1, 3.6)),
    SciSeries('작은 소리', kSciCold, _sine(1, 4), smooth: true, labelAt: const Offset(7, 1.8)),
  ], note: '진폭만 달라요'),
  'pitch': SciGraphSpec(xLabel: '시간(ms)', yLabel: '공기의 떨림', xMax: 8, yMin: -8, yMax: 8, xTicks: const [0, 2, 4, 6, 8], yTicks: const [], series: [
    SciSeries('낮은 소리(4 ms에 1번)', kSciCold, _sine(2.5, 4, y0: 4), smooth: true, labelAt: const Offset(4, 7.6)),
    SciSeries('높은 소리(4 ms에 2번)', kSciHot, _sine(2.5, 2, y0: -4), smooth: true, labelAt: const Offset(4, -0.6)),
  ], note: '진동 횟수만 달라요'),
  'timbre': SciGraphSpec(xLabel: '시간(ms)', yLabel: '공기의 떨림', xMax: 8, yMin: -8, yMax: 8, xTicks: const [0, 2, 4, 6, 8], yTicks: const [], series: [
    SciSeries('소리굽쇠', kSciCold, _sine(2.5, 4, y0: 4), smooth: true, labelAt: const Offset(4, 7.6)),
    SciSeries('바이올린(예시)', kSciWarm, _sine(2.5, 4, y0: -4, shape: _rich, n: 96), smooth: true, labelAt: const Offset(4, -0.6)),
  ], note: '파형만 달라요'),
};

final _bars = <String, SciBarsSpec>{
  'shirt': const SciBarsSpec(title: '한낮 햇볕 30분 뒤 티셔츠 표면 온도(예시)', items: [('흰 티셔츠', 34, Color(0xFFD9D4CA)), ('검은 티셔츠', 46, Color(0xFF2E2A26))], max: 50, unit: '°C'),
  'sound': const SciBarsSpec(title: '매질에 따른 소리의 속력(약)', items: [('공기', 340, kSciCold), ('물', 1500, Color(0xFF3AA0C8)), ('철', 5000, Color(0xFF7D8590))], max: 5500, unit: 'm/s'),
};

final _diagrams = <String, SciDiagramSpec>{
  'see': const SciDiagramSpec([
    SciCirclePart(Offset(60, 50), 22, kSciSun, label: '전등'),
    SciBoxPart('책', Offset(200, 200), Color(0xFF8A6A3A), w: 80, h: 30, filled: true),
    SciCirclePart(Offset(345, 70), 20, kSciInk, label: '눈', filled: false),
    SciArrowPart(Offset(78, 66), Offset(185, 182), _ray, label: '① 빛이 곧게'),
    SciArrowPart(Offset(215, 182), Offset(330, 84), _ray, label: '② 책에서 반사'),
    SciTextPart('③ 눈에 들어와 보임', Offset(352, 122), maxW: 110),
    SciTextPart('광원', Offset(60, 86), color: kSciSoft),
  ], h: 240),
  'reflect': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(60, 200, 280, 10), Color(0xFFBFD3E6), line: kSciSoft, radius: 2),
    const SciCurvePart([Offset(200, 200), Offset(200, 40)], _faint, w: 1.6),
    const SciArrowPart(Offset(120, 61), Offset(200, 200), _ray),
    const SciArrowPart(Offset(200, 200), Offset(280, 61), _ray),
    SciCurvePart([for (var a = 0; a <= 30; a += 5) Offset(200 - 48 * math.sin(a * math.pi / 180), 200 - 48 * math.cos(a * math.pi / 180))], kSciHot, w: 2),
    SciCurvePart([for (var a = 0; a <= 30; a += 5) Offset(200 + 48 * math.sin(a * math.pi / 180), 200 - 48 * math.cos(a * math.pi / 180))], kSciCold, w: 2),
    const SciTextPart('입사각 30°', Offset(138, 176), color: kSciHot, size: 11),
    const SciTextPart('반사각 30°', Offset(262, 176), color: kSciCold, size: 11),
    const SciTextPart('법선', Offset(200, 28), color: kSciSoft),
    const SciTextPart('입사 광선', Offset(102, 92)),
    const SciTextPart('반사 광선', Offset(300, 92)),
    const SciTextPart('거울', Offset(320, 226), color: kSciSoft),
  ], h: 240),
  'diffuse': const SciDiagramSpec([
    SciTextPart('정반사(매끄러운 면)', Offset(100, 16), size: 13),
    SciRectPart(Rect.fromLTWH(20, 180, 160, 8), Color(0xFFBFD3E6), line: kSciSoft, radius: 2),
    SciArrowPart(Offset(10, 90), Offset(70, 180), _ray),
    SciArrowPart(Offset(40, 90), Offset(100, 180), _ray),
    SciArrowPart(Offset(70, 90), Offset(130, 180), _ray),
    SciArrowPart(Offset(70, 180), Offset(130, 90), kSciHot),
    SciArrowPart(Offset(100, 180), Offset(160, 90), kSciHot),
    SciArrowPart(Offset(130, 180), Offset(190, 90), kSciHot),
    SciTextPart('나란히 한 방향', Offset(100, 214), color: kSciHot),
    SciTextPart('난반사(거친 면)', Offset(300, 16), size: 13),
    SciCurvePart([Offset(220, 182), Offset(240, 172), Offset(260, 186), Offset(280, 174), Offset(300, 188), Offset(320, 172), Offset(340, 186), Offset(360, 174), Offset(380, 184)], kSciSoft, w: 3),
    SciArrowPart(Offset(210, 90), Offset(270, 180), _ray),
    SciArrowPart(Offset(240, 90), Offset(300, 182), _ray),
    SciArrowPart(Offset(270, 90), Offset(330, 180), _ray),
    SciArrowPart(Offset(270, 180), Offset(240, 100), kSciHot),
    SciArrowPart(Offset(300, 182), Offset(375, 120), kSciHot),
    SciArrowPart(Offset(330, 180), Offset(330, 92), kSciHot),
    SciTextPart('여러 방향으로 흩어짐', Offset(300, 214), color: kSciHot),
  ], h: 236),
  'rough': const SciDiagramSpec([
    // 작은 면 세 개(기울기 20° · −25° · 10°), 빛은 모두 위에서 수직으로 들어옴, 반사 광선은 각 면의 법선에 대칭.
    SciCurvePart([Offset(67, 168), Offset(133, 192)], kSciInk, w: 4),
    SciCurvePart([Offset(168, 195), Offset(232, 165)], kSciInk, w: 4),
    SciCurvePart([Offset(266, 174), Offset(334, 186)], kSciInk, w: 4),
    SciCurvePart([Offset(100, 180), Offset(117, 133)], kSciGreen, w: 1.6),
    SciCurvePart([Offset(200, 180), Offset(179, 135)], kSciGreen, w: 1.6),
    SciCurvePart([Offset(300, 180), Offset(309, 131)], kSciGreen, w: 1.6),
    SciArrowPart(Offset(100, 60), Offset(100, 178), _ray),
    SciArrowPart(Offset(200, 60), Offset(200, 178), _ray),
    SciArrowPart(Offset(300, 60), Offset(300, 178), _ray),
    SciArrowPart(Offset(100, 180), Offset(164, 103), kSciHot),
    SciArrowPart(Offset(200, 180), Offset(123, 116), kSciHot),
    SciArrowPart(Offset(300, 180), Offset(334, 86), kSciHot),
    SciTextPart('초록 선: 작은 면마다의 법선', Offset(200, 226), color: kSciGreen),
    SciTextPart('들어오는 빛(나란함)', Offset(200, 36), color: _ray),
  ], h: 240),
  'pool': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(20, 120, 360, 125), _water, radius: 0),
    const SciCurvePart([Offset(20, 120), Offset(380, 120)], Color(0xFF6E9CC8), w: 2),
    const SciCurvePart([Offset(200, 60), Offset(200, 200)], _faint, w: 1.4),
    const SciCurvePart([Offset(200, 120), Offset(120, 173)], _faint, w: 1.6),
    const SciArrowPart(Offset(120, 220), Offset(200, 120), _ray),
    const SciArrowPart(Offset(200, 120), Offset(304, 51), _ray),
    const SciCirclePart(Offset(120, 222), 9, Color(0xFFC9A227), label: ''),
    SciCirclePart(const Offset(120, 173), 9, const Color(0xFFC9A227).withValues(alpha: .45), label: ''),
    const SciCirclePart(Offset(318, 42), 14, kSciInk, label: '눈', filled: false, size: 11),
    const SciTextPart('실제 동전', Offset(64, 222), size: 11),
    const SciTextPart('떠 보이는 위치', Offset(62, 168), size: 11, color: kSciSoft),
    const SciTextPart('물', Offset(350, 232), color: Color(0xFF4F7FB0)),
    const SciTextPart('공기', Offset(350, 104), color: kSciSoft),
    const SciTextPart('법선', Offset(200, 48), color: kSciSoft, size: 11),
  ], h: 250),
  'march': const SciDiagramSpec([
    SciRectPart(Rect.fromLTWH(10, 140, 380, 100), Color(0xFFEFD9A8), radius: 0),
    SciCurvePart([Offset(10, 140), Offset(390, 140)], kSciSoft, w: 2),
    SciCurvePart([Offset(170, 70), Offset(170, 220)], _faint, w: 1.4),
    SciCurvePart([Offset(76, 103), Offset(143, 43)], kSciCold, w: 5),
    SciCurvePart([Offset(106, 137), Offset(173, 76)], kSciCold, w: 5),
    SciCurvePart([Offset(146, 190), Offset(225, 146)], kSciCold, w: 5),
    SciCurvePart([Offset(162, 218), Offset(240, 174)], kSciCold, w: 5),
    SciArrowPart(Offset(80, 40), Offset(170, 140), kSciHot),
    SciArrowPart(Offset(170, 140), Offset(220, 230), kSciHot),
    SciTextPart('운동장(빨리 걸음)', Offset(320, 60)),
    SciTextPart('모래밭(느리게 걸음)', Offset(320, 200)),
    SciTextPart('파란 선: 팔짱 낀 줄', Offset(320, 110), color: kSciCold, size: 11),
    SciTextPart('법선 쪽으로 꺾임', Offset(280, 236), color: kSciHot, size: 11),
  ], h: 250),
  'plane': const SciDiagramSpec([
    SciRectPart(Rect.fromLTWH(196, 40, 8, 180), Color(0xFFBFD3E6), line: kSciSoft, radius: 2),
    SciArrowPart(Offset(110, 200), Offset(110, 100), kSciHot, w: 5),
    SciArrowPart(Offset(290, 200), Offset(290, 100), Color(0x80D9442B), w: 5),
    SciTextPart('물체', Offset(110, 86), color: kSciHot),
    SciTextPart('상(크기 같음)', Offset(290, 86), color: kSciSoft),
    SciArrowPart(Offset(110, 222), Offset(196, 222), kSciInk, label: '거리 a', w: 1.6),
    SciArrowPart(Offset(204, 222), Offset(290, 222), kSciInk, label: '거리 a', w: 1.6),
    SciTextPart('거울', Offset(200, 28), color: kSciSoft),
  ], h: 240),
  'lens': const SciDiagramSpec([
    SciTextPart('볼록 렌즈: 모음', Offset(100, 16), size: 13),
    SciCurvePart([Offset(80, 60), Offset(93, 120), Offset(80, 180), Offset(67, 120)], Color(0xFF7FB2E0), closed: true, fill: Color(0x557FB2E0)),
    SciArrowPart(Offset(10, 80), Offset(80, 80), _ray),
    SciArrowPart(Offset(10, 120), Offset(80, 120), _ray),
    SciArrowPart(Offset(10, 160), Offset(80, 160), _ray),
    SciArrowPart(Offset(80, 80), Offset(158, 118), _ray),
    SciArrowPart(Offset(80, 120), Offset(158, 120), _ray),
    SciArrowPart(Offset(80, 160), Offset(158, 122), _ray),
    SciCirclePart(Offset(160, 120), 4, kSciHot),
    SciTextPart('한 점에 모임', Offset(160, 146), color: kSciHot, size: 11),
    SciTextPart('오목 렌즈: 퍼뜨림', Offset(300, 16), size: 13),
    SciCurvePart([Offset(268, 60), Offset(292, 60), Offset(285, 120), Offset(292, 180), Offset(268, 180), Offset(275, 120)], Color(0xFF7FB2E0), closed: true, fill: Color(0x557FB2E0)),
    SciArrowPart(Offset(210, 80), Offset(278, 80), _ray),
    SciArrowPart(Offset(210, 120), Offset(280, 120), _ray),
    SciArrowPart(Offset(210, 160), Offset(278, 160), _ray),
    SciArrowPart(Offset(282, 80), Offset(390, 46), _ray),
    SciArrowPart(Offset(282, 120), Offset(390, 120), _ray),
    SciArrowPart(Offset(282, 160), Offset(390, 194), _ray),
    SciTextPart('가운데가 두꺼움', Offset(80, 206), color: kSciSoft, size: 11),
    SciTextPart('가장자리가 두꺼움', Offset(280, 206), color: kSciSoft, size: 11),
  ], h: 230),
  'apple': const SciDiagramSpec([
    SciTextPart('햇빛(여러 색이 섞인 빛)', Offset(90, 24), size: 12),
    SciArrowPart(Offset(30, 60), Offset(162, 134), _r),
    SciArrowPart(Offset(30, 84), Offset(160, 146), _g),
    SciArrowPart(Offset(30, 108), Offset(162, 158), _b),
    SciCirclePart(Offset(200, 155), 42, Color(0xFFD3302B), label: '사과'),
    SciArrowPart(Offset(232, 128), Offset(330, 66), _r, label: '빨간빛만 반사'),
    SciCirclePart(Offset(348, 54), 16, kSciInk, label: '눈', filled: false, size: 11),
    SciTextPart('초록 · 파랑 빛은 흡수', Offset(200, 218), color: kSciSoft),
  ], h: 240),
  'leaf': SciDiagramSpec([
    SciCurvePart(_sinePts(20, 380, 130, 30, 120), const Color(0xFF4F8FC8), w: 3),
    const SciCirclePart(Offset(200, 130), 10, kSciGreen, label: ''),
    const SciArrowPart(Offset(220, 124), Offset(220, 92), kSciGreen, w: 2),
    const SciArrowPart(Offset(220, 136), Offset(220, 168), kSciGreen, w: 2),
    const SciTextPart('나뭇잎: 제자리에서 오르내림', Offset(300, 214), color: kSciGreen),
    const SciArrowPart(Offset(240, 40), Offset(370, 40), kSciHot, label: '물결(에너지)이 퍼지는 방향'),
    const SciTextPart('수면', Offset(40, 176), color: kSciSoft, size: 11),
  ], h: 240),
  'pixel': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(40, 20, 320, 200), Color(0xFF15171C), radius: 6),
    for (var row = 0; row < 3; row++)
      for (var col = 0; col < 4; col++)
        for (var k = 0; k < 3; k++)
          SciRectPart(Rect.fromLTWH(56.0 + col * 76 + k * 22, 34.0 + row * 62, 18, 50),
              [_r, _g, _b][k].withValues(alpha: _pixOn[(row * 4 + col) % _pixOn.length][k] ? 1 : .18), radius: 3),
    const SciTextPart('화소 하나 = 빨강 · 초록 · 파랑 작은 빛 세 개', Offset(200, 232), size: 12),
  ], h: 246),
  'yellow': SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(40, 20, 320, 140), Color(0xFF15171C), radius: 6),
    for (var col = 0; col < 4; col++)
      for (var row = 0; row < 2; row++)
        for (var k = 0; k < 3; k++)
          SciRectPart(Rect.fromLTWH(56.0 + col * 76 + k * 22, 34.0 + row * 62, 18, 50), [_r, _g, _b][k].withValues(alpha: k == 2 ? .14 : 1), radius: 3),
    const SciTextPart('켜짐: 빨강 · 초록   꺼짐: 파랑', Offset(200, 182)),
    const SciTextPart('멀리서 보면 노란색', Offset(200, 210), color: Color(0xFFC79A00)),
  ], h: 230),
};

/// 화소 예시: (빨강, 초록, 파랑) 켜짐.
const _pixOn = [
  [true, true, true], [true, false, false], [false, true, false], [false, false, true],
  [true, true, false], [false, true, true], [true, false, true], [true, true, true],
  [false, false, false], [true, true, false], [true, false, false], [false, true, true],
];

List<Offset> _sinePts(double x0, double x1, double y0, double amp, double wl) => [
      for (var x = x0; x <= x1; x += 6) Offset(x, y0 - amp * math.sin(2 * math.pi * (x - x0) / wl)),
    ];

const _chains = <String, CausalChainSpec>{
  'answer': CausalChainSpec(title: '빛과 파동이 물질을 만날 때', nodes: [
    CausalNode(CausalRole.cause, '빛 · 소리가 에너지를 싣고 나아감', detail: '빛은 곧게, 소리는 매질을 따라'),
    CausalNode(CausalRole.process, '표면을 만나면 반사', detail: '입사각 = 반사각'),
    CausalNode(CausalRole.process, '다른 물질로 들어가면 굴절', detail: '속력이 바뀌어 꺾임'),
    CausalNode(CausalRole.result, '일부만 반사하면 색 · 흡수하면 열', detail: '검은 티셔츠가 뜨거운 까닭'),
  ]),
};

const _contrasts = <String, CausalContrastSpec>{
  'mirror': CausalContrastSpec(
    situation: '가운데가 휜 거울',
    a: CausalContrastSide(title: '볼록 거울', rows: [('면', '바깥으로 볼록'), ('빛', '퍼지게 반사'), ('상', '작고 똑바로, 넓은 범위'), ('쓰임', '편의점 · 도로 반사경')]),
    b: CausalContrastSide(title: '오목 거울', rows: [('면', '안으로 오목'), ('빛', '모이게 반사'), ('상', '가까우면 크고 똑바로'), ('쓰임', '치과 거울 · 확대 거울')]),
    punch: '바깥으로 휘면 퍼뜨리고, 안으로 휘면 모아요.',
  ),
};

final _links = sciLinkNodes(const [
  '빛과 파동', '빛의 반사', '굴절 · 거울 · 렌즈', '색과 빛의 합성', '파동', '소리',
  '초4 · 거울', '초등 · 빛과 렌즈', '중1 · 열', '고등 · 물리학', '중3 · 운동과 에너지',
]);

/// 빛의 삼원색 겹침(더하기 섞기 · BlendMode.plus 로 실제 합성색).
class _RgbPainter extends CustomPainter {
  const _RgbPainter();
  @override
  void paint(Canvas c, Size s) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(10, 6, 380, 238), const Radius.circular(8)), Paint()..color = const Color(0xFF111111));
    c.saveLayer(const Rect.fromLTWH(0, 0, 400, 250), Paint());
    for (final (o, col) in [(const Offset(170, 100), const Color(0xFFFF0000)), (const Offset(230, 100), const Color(0xFF00FF00)), (const Offset(200, 152), const Color(0xFF0000FF))]) {
      c.drawCircle(o, 62, Paint()
        ..color = col
        ..blendMode = BlendMode.plus);
    }
    c.restore();
    for (final (t, o, col) in [
      ('빨강', const Offset(128, 84), Colors.white), ('초록', const Offset(272, 84), Colors.black), ('파랑', const Offset(200, 196), Colors.white),
      ('노랑', const Offset(200, 66), Colors.black), ('자홍', const Offset(160, 150), Colors.black), ('청록', const Offset(240, 150), Colors.black), ('흰색', const Offset(200, 118), Colors.black),
    ]) {
      sciText(c, t, o, size: 12, color: col);
    }
  }

  @override
  bool shouldRepaint(covariant _RgbPainter o) => false;
}

// ── 문제 그림 변형(문항 bank 의 @var 와 1:1) ──
String _n(num v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// 반사: 입사각 [deg]°, 광선 길이 160 px, 각도 그대로.
SciDiagramSpec _reflectV(int deg) {
  final r = deg * math.pi / 180;
  final inc = Offset(200 - 160 * math.sin(r), 200 - 160 * math.cos(r));
  final out = Offset(200 + 160 * math.sin(r), 200 - 160 * math.cos(r));
  final mid = Offset(200 - 85 * math.sin(r), 200 - 85 * math.cos(r));
  return SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(60, 200, 280, 10), Color(0xFFBFD3E6), line: kSciSoft, radius: 2),
    const SciCurvePart([Offset(200, 200), Offset(200, 30)], _faint, w: 1.6),
    SciArrowPart(inc, const Offset(200, 200), _ray),
    SciArrowPart(const Offset(200, 200), out, _ray),
    SciCurvePart([for (var a = 0; a <= deg; a += 5) Offset(200 - 48 * math.sin(a * math.pi / 180), 200 - 48 * math.cos(a * math.pi / 180))], kSciHot, w: 2),
    SciCurvePart([for (var a = 0; a <= deg; a += 5) Offset(200 + 48 * math.sin(a * math.pi / 180), 200 - 48 * math.cos(a * math.pi / 180))], kSciCold, w: 2),
    SciTextPart('입사각 $deg°', const Offset(128, 188), color: kSciHot, size: 11),
    const SciTextPart('반사각 ?', Offset(272, 188), color: kSciCold, size: 11),
    const SciTextPart('법선', Offset(200, 20), color: kSciSoft),
    SciTextPart('입사 광선', mid + const Offset(-52, 0)),
    SciTextPart('반사 광선', Offset(400 - mid.dx, mid.dy) + const Offset(52, 0)),
    const SciTextPart('거울', Offset(320, 226), color: kSciSoft),
  ], h: 240);
}

/// 수면파: 진폭 [a] cm, 파장 [l] cm(0~8 cm).
SciGraphSpec _waveV(int a, int l) {
  final marks = <(Offset, String, Color)>[
    for (var x = l / 4; x < 8; x += l) (Offset(x, a.toDouble()), '마루', kSciHot),
    for (var x = 3 * l / 4; x < 8; x += l) (Offset(x, -a.toDouble()), '골', kSciCold),
  ];
  return SciGraphSpec(xLabel: '위치(cm)', yLabel: '높이(cm)', xMax: 8, yMin: -5, yMax: 5, xTicks: const [0, 1, 2, 3, 4, 5, 6, 7, 8], yTicks: [-a.toDouble(), 0, a.toDouble()], series: [
    const SciSeries('', kSciSoft, [Offset(0, 0), Offset(8, 0)], dashed: true),
    SciSeries('', _acc, _sine(a.toDouble(), l.toDouble(), n: 96), smooth: true),
  ], marks: marks, note: '점선: 진동 중심');
}

/// 티셔츠 온도 막대(예시 값).
SciBarsSpec _shirtV(int w, int b) => SciBarsSpec(title: '한낮 햇볕 30분 뒤 티셔츠 표면 온도(예시)', items: [('흰 티셔츠', w.toDouble(), const Color(0xFFD9D4CA)), ('검은 티셔츠', b.toDouble(), const Color(0xFF2E2A26))], max: 60, unit: '°C');

/// 평면거울: 물체-거울 거리 [d] m(1 m = 50 px).
SciDiagramSpec _planeV(double d) {
  final x0 = 196 - 50 * d;
  return SciDiagramSpec([
    const SciRectPart(Rect.fromLTWH(196, 40, 8, 180), Color(0xFFBFD3E6), line: kSciSoft, radius: 2),
    SciArrowPart(Offset(x0, 200), Offset(x0, 110), kSciHot, w: 5),
    SciTextPart('물체', Offset(x0, 96), color: kSciHot),
    SciArrowPart(Offset(x0, 222), const Offset(196, 222), kSciInk, label: '${_n(d)} m', w: 1.6),
    const SciTextPart('상은 어디에?', Offset(300, 120), color: kSciSoft),
    const SciTextPart('거울', Offset(200, 28), color: kSciSoft),
  ], h: 240);
}

void _addVariants() {
  for (final d in const [20, 30, 45]) {
    _diagrams['reflect@i$d'] = _reflectV(d);
  }
  for (final (a, l) in const [(3, 4), (2, 4), (3, 8), (2, 2)]) {
    _graphs['wave@a${a}l$l'] = _waveV(a, l);
  }
  for (final (w, b) in const [(34, 46), (31, 42), (36, 52)]) {
    _bars['shirt@w$w'] = _shirtV(w, b);
  }
  for (final (id, d) in const [('d1', 1.0), ('d1_5', 1.5), ('d2', 2.0)]) {
    _diagrams['plane@$id'] = _planeV(d);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG2u10Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u10', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g2u10_light.webp', 'assets/images/mid_science/v2/msci_g2u10_sound.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  ElemExternalFigures.register('u10_rgb', (c, ElemExternalFigure f) => const SciStill(painter: _RgbPainter(), h: 250));
  sciRegisterCausal('u10', _acc, chains: _chains, contrasts: _contrasts);
  sciRegisterLinks('u10', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (4, 10), (5, 9)]);
}
