/// 중과 (13) 동물과 에너지 — 개념 틀에 끼워 넣는 과학 그림(선언형).
///
/// 원고에서 `그림: ext:u13_xxx:이름 | 설명` 으로 부른다. [registerMidSciG2u13Figures] 가 등록한다.
/// 심장 · 혈관 그림은 마주 본 모습(그림 왼쪽 = 몸의 오른쪽). 녹말 그래프는 반감 시간(35 °C 5분 · 20 °C 10분)으로 계산한 매끄러운 곡선.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import '../sci_kit/sci_concept_kit.dart';
import '../sci_kit/sci_fig_kit.dart';

final Color _acc = SciGrade.g2.color;
const _accC = Color(0xFF5B4FCF);
const _oxy = Color(0xFFD9442B); // 산소가 많은 혈액
const _low = Color(0xFF3A6FD8); // 산소가 적은 혈액
const _oxyF = Color(0xFFF6CDC6);
const _lowF = Color(0xFFCAD9F6);
const _line = Color(0xFFB9B0A3);
const _gut = Color(0xFFE79A8E);

const kMidSciG2u13FigureNames = [
  'u13_photo', 'u13_graph', 'u13_bars', 'u13_diagram', 'u13_links', 'u13_chain', 'u13_contrast',
];

bool _registered = false;

/// 남은 녹말(%) = 100 × (1/2)^(t / 반감 시간). 35 °C 반감 [h] 분, 20 °C 는 2[h] 분.
SciGraphSpec _starchV(int h) {
  List<Offset> pts(double half) => [for (var i = 0; i <= 80; i++) Offset(i / 4, 100 * math.pow(.5, (i / 4) / half).toDouble())];
  return SciGraphSpec(
    xLabel: '시간(분)',
    yLabel: '남은 녹말(%)',
    xMax: 20,
    yMax: 100,
    // 눈금은 반감 시간의 배수(답 글자 표시 없이 눈금으로 읽게).
    xTicks: [for (var t = 0; t <= 20; t += h) t.toDouble()],
    yTicks: const [0, 25, 50, 75, 100],
    series: [
      SciSeries('35 °C', const Color(0xFFD9822B), pts(h.toDouble()), smooth: true, labelAt: Offset(h * .55, 22)),
      SciSeries('20 °C', _low, pts(2.0 * h), smooth: true, labelAt: Offset(math.min(18.0, h * 2.6), 58 + (h > 5 ? 0 : 0))),
      const SciSeries('', _line, [Offset(0, 50), Offset(20, 50)], dashed: true),
    ],
  );
}

/// 1분 동안 내보내는 혈액(쉴 때 70 × 70, 운동 [b] × [v]).
SciBarsSpec _heartV(int b, int v) => SciBarsSpec(
      title: '1분 동안 심장이 내보내는 혈액',
      items: [('쉴 때(70번 × 70 mL)', 4900, _lowF.withValues(alpha: 1)), ('운동 직후($b번 × $v mL)', (b * v).toDouble(), _oxy)],
      max: 15000,
      unit: 'mL',
    );

final _graphs = <String, SciGraphSpec>{'starch': _starchV(5)};

final _bars = <String, SciBarsSpec>{
  'air': const SciBarsSpec(title: '들숨과 날숨의 기체 비율(어림값) · 들숨 이산화 탄소는 약 0.04 %', items: [('들숨 산소', 21, Color(0xFF5FA8E8)), ('날숨 산소', 16, Color(0xFF9CC7EE)), ('날숨 이산화 탄소', 4, Color(0xFF7D7366))], max: 24, unit: '%'),
  'heart': _heartV(120, 100),
};

/// 원 위의 점.
Offset _on(Offset c, double r, double deg) => Offset(c.dx + r * math.cos(deg * math.pi / 180), c.dy + r * math.sin(deg * math.pi / 180));

/// 꼬불꼬불한 소장(가로 줄을 오가는 사인 곡선).
List<Offset> _coil() {
  final p = <Offset>[];
  for (var row = 0; row < 4; row++) {
    final y = 200.0 + row * 16;
    for (var i = 0; i <= 20; i++) {
      final t = i / 20;
      final x = row.isEven ? 158 + 84 * t : 242 - 84 * t;
      p.add(Offset(x, y + 5 * math.sin(t * 6 * math.pi)));
    }
  }
  return p;
}

final _diagrams = <String, SciDiagramSpec>{
  // 소화 기관(마주 본 모습: 간은 그림 왼쪽, 위는 그림 오른쪽).
  'digest': SciDiagramSpec([
    const SciCurvePart([Offset(184, 16), Offset(200, 10), Offset(216, 16), Offset(200, 24)], Color(0xFFD9776B), closed: true, fill: Color(0xFFF2B5AC)),
    const SciCurvePart([Offset(200, 24), Offset(202, 60), Offset(210, 98)], Color(0xFFD9776B), w: 6),
    const SciCurvePart([Offset(120, 100), Offset(160, 92), Offset(204, 96), Offset(208, 112), Offset(190, 128), Offset(152, 138), Offset(124, 128)], Color(0xFF8E4A2E), closed: true, fill: Color(0xFFB8664A)),
    const SciCurvePart([Offset(208, 100), Offset(238, 94), Offset(262, 106), Offset(270, 128), Offset(258, 148), Offset(230, 154), Offset(212, 146), Offset(206, 130), Offset(214, 116)], Color(0xFFC0645A), closed: true, fill: Color(0xFFF0A79C)),
    const SciCirclePart(Offset(168, 142), 7, Color(0xFF4E9A4A)),
    const SciCurvePart([Offset(192, 160), Offset(248, 158), Offset(268, 164), Offset(248, 172), Offset(196, 172)], Color(0xFFC99A3A), closed: true, fill: Color(0xFFF2D58A)),
    const SciCurvePart([Offset(150, 272), Offset(132, 256), Offset(130, 184), Offset(270, 184), Offset(272, 256), Offset(244, 270), Offset(214, 274), Offset(206, 286)], Color(0xFFC98A5A), w: 12),
    SciCurvePart(_coil(), _gut, w: 6),
    const SciCurvePart([Offset(206, 286), Offset(206, 298)], Color(0xFFC98A5A), w: 8),
    // 지시선과 이름.
    for (final (t, a, b) in const [
      ('입', Offset(312, 16), Offset(218, 16)),
      ('식도', Offset(312, 60), Offset(206, 60)),
      ('위', Offset(312, 112), Offset(266, 116)),
      ('이자', Offset(312, 166), Offset(266, 166)),
      ('소장', Offset(312, 224), Offset(244, 224)),
      ('항문', Offset(312, 296), Offset(210, 296)),
      ('간', Offset(66, 108), Offset(124, 108)),
      ('쓸개', Offset(66, 146), Offset(160, 144)),
      ('대장', Offset(66, 220), Offset(124, 220)),
    ]) ...[
      SciCurvePart([b, Offset(a.dx + (a.dx > 200 ? -18 : 18), a.dy)], _line, w: 1.2),
      SciTextPart(t, a),
    ],
  ], h: 304),
  // 융털 한 개.
  'villi': const SciDiagramSpec([
    SciCurvePart([Offset(140, 222), Offset(140, 92), Offset(150, 58), Offset(175, 40), Offset(200, 36), Offset(225, 40), Offset(250, 58), Offset(260, 92), Offset(260, 222)], Color(0xFFD9776B), fill: Color(0xFFF8D3CC)),
    SciCurvePart([Offset(156, 218), Offset(156, 90), Offset(170, 64), Offset(200, 54), Offset(230, 64), Offset(244, 90), Offset(244, 218)], _oxy, w: 2.4),
    SciCurvePart([Offset(156, 120), Offset(244, 150)], _oxy, w: 1.4),
    SciCurvePart([Offset(156, 160), Offset(244, 128)], _oxy, w: 1.4),
    SciCurvePart([Offset(156, 196), Offset(244, 180)], _oxy, w: 1.4),
    SciCurvePart([Offset(200, 220), Offset(200, 78)], Color(0xFFE0B83A), w: 9),
    SciTextPart('융털', Offset(200, 18), size: 13),
    SciCurvePart([Offset(246, 100), Offset(296, 100)], _line, w: 1.2),
    SciTextPart('모세 혈관', Offset(334, 100)),
    SciCurvePart([Offset(204, 150), Offset(296, 150)], _line, w: 1.2),
    SciTextPart('암죽관', Offset(330, 150)),
    SciTextPart('포도당 · 아미노산 → 모세 혈관', Offset(200, 244), color: _oxy),
    SciTextPart('지방산 · 모노글리세리드 → 암죽관', Offset(200, 264), color: Color(0xFFB08A1E)),
  ], h: 276),
  // 심장(마주 본 모습: 그림 왼쪽 = 몸의 오른쪽).
  'heart': const SciDiagramSpec([
    SciRectPart(Rect.fromLTWH(110, 56, 82, 62), _lowF, line: _low),
    SciRectPart(Rect.fromLTWH(110, 124, 82, 96), _lowF, line: _low),
    SciRectPart(Rect.fromLTWH(208, 56, 82, 62), _oxyF, line: _oxy),
    SciRectPart(Rect.fromLTWH(202, 118, 94, 108), _oxy, line: _oxy),
    SciRectPart(Rect.fromLTWH(212, 128, 74, 88), _oxyF, line: _oxy),
    SciTextPart('우심방', Offset(151, 87), color: _low, size: 13),
    SciTextPart('우심실', Offset(151, 172), color: _low, size: 13),
    SciTextPart('좌심방', Offset(249, 87), color: _oxy, size: 13),
    SciTextPart('좌심실', Offset(249, 172), color: _oxy, size: 13),
    // 판막(심방 → 심실 쪽으로만 열리는 V).
    SciCurvePart([Offset(136, 118), Offset(151, 132), Offset(166, 118)], kSciInk, w: 2.2),
    SciCurvePart([Offset(234, 118), Offset(249, 134), Offset(264, 118)], kSciInk, w: 2.2),
    SciArrowPart(Offset(24, 80), Offset(108, 80), _low),
    SciTextPart('대정맥(온몸에서)', Offset(62, 64), color: _low, size: 11),
    SciArrowPart(Offset(108, 176), Offset(24, 176), _low),
    SciTextPart('폐동맥(폐로)', Offset(62, 160), color: _low, size: 11),
    SciArrowPart(Offset(376, 80), Offset(292, 80), _oxy),
    SciTextPart('폐정맥(폐에서)', Offset(338, 64), color: _oxy, size: 11),
    SciArrowPart(Offset(298, 176), Offset(376, 176), _oxy),
    SciTextPart('대동맥(온몸으로)', Offset(346, 160), color: _oxy, size: 11),
    SciTextPart('판막', Offset(70, 122), color: kSciInk, size: 11),
    SciCurvePart([Offset(86, 121), Offset(134, 120)], _line, w: 1.2),
    SciTextPart('좌심실 벽이 가장 두꺼움 · 마주 본 모습(그림 왼쪽 = 몸의 오른쪽)', Offset(200, 244), color: kSciSoft, size: 11),
  ], h: 256),
  // 온몸 순환 · 폐순환(빨강: 산소 많음, 파랑: 산소 적음).
  'circ': const SciDiagramSpec([
    SciBoxPart('폐(모세 혈관)', Offset(200, 34), Color(0xFF8A7BC8), w: 104, h: 36),
    SciRectPart(Rect.fromLTWH(140, 104, 50, 34), _lowF, line: _low, radius: 4),
    SciRectPart(Rect.fromLTWH(210, 104, 50, 34), _oxyF, line: _oxy, radius: 4),
    SciRectPart(Rect.fromLTWH(140, 142, 58, 42), _lowF, line: _low, radius: 4),
    SciRectPart(Rect.fromLTWH(202, 142, 58, 42), _oxyF, line: _oxy, radius: 4),
    SciTextPart('우심방', Offset(165, 121), color: _low, size: 11),
    SciTextPart('좌심방', Offset(235, 121), color: _oxy, size: 11),
    SciTextPart('우심실', Offset(169, 163), color: _low, size: 11),
    SciTextPart('좌심실', Offset(231, 163), color: _oxy, size: 11),
    SciBoxPart('온몸(모세 혈관)', Offset(200, 246), Color(0xFF8A7BC8), w: 124, h: 36),
    // 폐순환: 우심실 → 폐동맥 → 폐 → 폐정맥 → 좌심방.
    SciCurvePart([Offset(192, 142), Offset(200, 132), Offset(200, 96)], _low, w: 2.6),
    SciArrowPart(Offset(200, 96), Offset(200, 54), _low),
    SciCurvePart([Offset(252, 34), Offset(300, 34), Offset(300, 121)], _oxy, w: 2.6),
    SciArrowPart(Offset(300, 121), Offset(262, 121), _oxy),
    // 온몸 순환: 좌심실 → 대동맥 → 온몸 → 대정맥 → 우심방.
    SciCurvePart([Offset(260, 168), Offset(336, 168), Offset(336, 246)], _oxy, w: 2.6),
    SciArrowPart(Offset(336, 246), Offset(264, 246), _oxy),
    SciCurvePart([Offset(138, 246), Offset(68, 246), Offset(68, 121)], _low, w: 2.6),
    SciArrowPart(Offset(68, 121), Offset(138, 121), _low),
    SciTextPart('폐동맥', Offset(170, 78), color: _low, size: 11),
    SciTextPart('폐정맥', Offset(338, 78), color: _oxy, size: 11),
    SciTextPart('대동맥', Offset(372, 206), color: _oxy, size: 11),
    SciTextPart('대정맥', Offset(36, 184), color: _low, size: 11),
    SciTextPart('폐순환', Offset(256, 78), color: _accC, size: 13),
    SciTextPart('온몸 순환', Offset(200, 210), color: _accC, size: 13),
  ], h: 270),
  // 호흡 운동 모형(왼쪽 들숨: 막 당김 · 오른쪽 날숨: 막 놓음).
  'bell': SciDiagramSpec([
    for (final (x0, inhale) in const [(100.0, true), (300.0, false)]) ...[
      SciCurvePart([Offset(x0 - 60, 200), Offset(x0 - 60, 82), Offset(x0 - 40, 52), Offset(x0 - 12, 42), Offset(x0 - 12, 26)], kSciSoft, w: 2.4),
      SciCurvePart([Offset(x0 + 60, 200), Offset(x0 + 60, 82), Offset(x0 + 40, 52), Offset(x0 + 12, 42), Offset(x0 + 12, 26)], kSciSoft, w: 2.4),
      SciCurvePart([Offset(x0, 14), Offset(x0, 92)], kSciInk, w: 4),
      SciCurvePart([Offset(x0, 92), Offset(x0 - 20, 110)], kSciInk, w: 4),
      SciCurvePart([Offset(x0, 92), Offset(x0 + 20, 110)], kSciInk, w: 4),
      SciCirclePart(Offset(x0 - 24, inhale ? 132 : 120), inhale ? 22 : 11, const Color(0xFFE8857A)),
      SciCirclePart(Offset(x0 + 24, inhale ? 132 : 120), inhale ? 22 : 11, const Color(0xFFE8857A)),
      SciCurvePart(inhale ? [Offset(x0 - 60, 200), Offset(x0, 228), Offset(x0 + 60, 200)] : [Offset(x0 - 60, 200), Offset(x0, 194), Offset(x0 + 60, 200)], const Color(0xFF7D5A3A), w: 3.2),
      SciArrowPart(inhale ? Offset(x0, 232) : Offset(x0, 236), inhale ? Offset(x0, 256) : Offset(x0, 208), kSciHot),
      SciArrowPart(inhale ? Offset(x0 + 26, 4) : Offset(x0 + 26, 40), inhale ? Offset(x0 + 26, 40) : Offset(x0 + 26, 4), _low, w: 2),
    ],
    const SciTextPart('들숨: 막을 당김 → 풍선 부풂', Offset(100, 272), color: kSciHot),
    const SciTextPart('날숨: 막을 놓음 → 풍선 오므라듦', Offset(300, 272), color: _low),
    const SciTextPart('병 속 = 가슴 속', Offset(200, 66), size: 11, color: kSciSoft, maxW: 76),
    const SciTextPart('풍선 = 폐', Offset(200, 126), size: 11, color: kSciSoft, maxW: 76),
    const SciTextPart('고무 막 = 가로막', Offset(200, 212), size: 11, color: kSciSoft, maxW: 76),
  ], h: 284),
  // 폐포와 모세 혈관.
  'alveolus': const SciDiagramSpec([
    SciCirclePart(Offset(160, 120), 80, Color(0xFFF8D3CC)),
    SciTextPart('폐포', Offset(120, 120), size: 15, color: Color(0xFFB0473A)),
    SciRectPart(Rect.fromLTWH(242, 16, 40, 104), _lowF, line: _low, radius: 4),
    SciRectPart(Rect.fromLTWH(242, 120, 40, 104), _oxyF, line: _oxy, radius: 4),
    SciArrowPart(Offset(262, 30), Offset(262, 210), kSciSoft, w: 1.6),
    SciTextPart('모세 혈관', Offset(334, 30), size: 11),
    SciTextPart('혈액 흐름', Offset(334, 210), size: 11, color: kSciSoft),
    SciArrowPart(Offset(196, 92), Offset(276, 92), _oxy),
    SciTextPart('산소', Offset(306, 80), color: _oxy, size: 12),
    SciArrowPart(Offset(276, 150), Offset(196, 150), _low),
    SciTextPart('이산화 탄소', Offset(318, 150), color: _low, size: 12),
    SciArrowPart(Offset(6, 120), Offset(78, 120), kSciSoft),
    SciTextPart('들숨 공기', Offset(40, 104), size: 11, color: kSciSoft),
    SciTextPart('농도가 높은 쪽 → 낮은 쪽으로 이동(확산)', Offset(200, 240), color: kSciInk, size: 12),
  ], h: 252),
  // 배설 기관.
  'kidney': const SciDiagramSpec([
    SciCurvePart([Offset(110, 34), Offset(140, 40), Offset(150, 62), Offset(138, 80), Offset(150, 100), Offset(140, 122), Offset(110, 128), Offset(88, 110), Offset(84, 80), Offset(88, 50)], Color(0xFF8E3A2E), closed: true, fill: Color(0xFFC0574A)),
    SciCurvePart([Offset(290, 34), Offset(260, 40), Offset(250, 62), Offset(262, 80), Offset(250, 100), Offset(260, 122), Offset(290, 128), Offset(312, 110), Offset(316, 80), Offset(312, 50)], Color(0xFF8E3A2E), closed: true, fill: Color(0xFFC0574A)),
    SciCurvePart([Offset(144, 88), Offset(166, 130), Offset(184, 186)], Color(0xFFE0B83A), w: 4),
    SciCurvePart([Offset(256, 88), Offset(234, 130), Offset(216, 186)], Color(0xFFE0B83A), w: 4),
    SciCurvePart([Offset(176, 186), Offset(224, 186), Offset(232, 206), Offset(218, 226), Offset(182, 226), Offset(168, 206)], Color(0xFFC99A3A), closed: true, fill: Color(0xFFF2D58A)),
    SciCurvePart([Offset(200, 226), Offset(200, 252)], Color(0xFFC99A3A), w: 4),
    SciArrowPart(Offset(210, 58), Offset(252, 66), _oxy, w: 2),
    SciArrowPart(Offset(254, 96), Offset(210, 104), _low, w: 2),
    SciTextPart('콩팥 동맥', Offset(196, 44), color: _oxy, size: 11),
    SciTextPart('콩팥 정맥', Offset(196, 116), color: _low, size: 11),
    SciTextPart('콩팥', Offset(52, 80)),
    SciCurvePart([Offset(70, 80), Offset(84, 80)], _line, w: 1.2),
    SciTextPart('오줌관', Offset(118, 160)),
    SciCurvePart([Offset(138, 160), Offset(166, 150)], _line, w: 1.2),
    SciTextPart('방광', Offset(280, 206)),
    SciCurvePart([Offset(232, 206), Offset(262, 206)], _line, w: 1.2),
    SciTextPart('요도', Offset(244, 246)),
    SciCurvePart([Offset(204, 246), Offset(226, 246)], _line, w: 1.2),
  ], h: 262),
  // 오줌 생성(사구체 → 보먼주머니 → 세뇨관 → 집합관).
  'nephron': SciDiagramSpec([
    SciCurvePart([for (var a = -60; a <= 240; a += 10) _on(const Offset(90, 80), 34, a.toDouble() + 90)], const Color(0xFFC99A3A), w: 3),
    SciCurvePart([for (var i = 0; i <= 48; i++) _on(const Offset(90, 82), 12 + 8 * math.sin(i * .9), i * 37.0)], _oxy, w: 2),
    const SciArrowPart(Offset(30, 18), Offset(78, 62), _oxy, w: 2),
    const SciCurvePart([Offset(120, 104), Offset(150, 112), Offset(172, 92), Offset(200, 112), Offset(228, 92), Offset(256, 112), Offset(290, 104), Offset(320, 104)], Color(0xFFC99A3A), w: 5),
    const SciArrowPart(Offset(324, 100), Offset(324, 236), Color(0xFFC99A3A), w: 5),
    const SciCurvePart([Offset(110, 170), Offset(160, 160), Offset(210, 172), Offset(260, 160), Offset(300, 168)], _oxy, w: 2.4),
    const SciArrowPart(Offset(172, 118), Offset(172, 156), Color(0xFF2EA84A), label: '재흡수'),
    const SciArrowPart(Offset(228, 118), Offset(228, 158), Color(0xFF2EA84A), label: '재흡수'),
    const SciArrowPart(Offset(284, 158), Offset(284, 116), Color(0xFF8A5CC8), label: '분비'),
    const SciTextPart('사구체', Offset(28, 92)),
    const SciTextPart('여과', Offset(140, 58), color: kSciHot, size: 12),
    const SciArrowPart(Offset(104, 74), Offset(122, 62), kSciHot, w: 1.6),
    const SciTextPart('보먼주머니', Offset(84, 136)),
    const SciTextPart('세뇨관', Offset(214, 76)),
    const SciTextPart('모세 혈관', Offset(200, 190), color: _oxy, size: 11),
    const SciTextPart('오줌 → 방광', Offset(364, 230), size: 11),
    const SciTextPart('여과 → 재흡수 → 분비', Offset(160, 246), color: _accC, size: 13),
  ], h: 258),
  // 기관계의 협력.
  'team': const SciDiagramSpec([
    SciBoxPart('소화계', Offset(80, 40), Color(0xFFD9822B), w: 90),
    SciBoxPart('호흡계', Offset(320, 40), Color(0xFF3A8FD8), w: 90),
    SciBoxPart('순환계(혈액)', Offset(200, 128), Color(0xFFD9442B), w: 120, filled: true),
    SciBoxPart('배설계', Offset(320, 216), Color(0xFFC99A3A), w: 90),
    SciBoxPart('온몸의 세포(세포 호흡)', Offset(84, 216), Color(0xFF2EA84A), w: 150),
    SciArrowPart(Offset(96, 58), Offset(160, 110), Color(0xFFD9822B)),
    SciTextPart('영양소', Offset(96, 92), size: 11, color: Color(0xFFD9822B)),
    SciArrowPart(Offset(292, 58), Offset(244, 108), _oxy),
    SciTextPart('산소', Offset(244, 76), size: 11, color: _oxy),
    SciArrowPart(Offset(262, 112), Offset(316, 60), _low),
    SciTextPart('이산화 탄소', Offset(342, 90), size: 11, color: _low),
    SciArrowPart(Offset(250, 146), Offset(300, 198), Color(0xFFC99A3A)),
    SciTextPart('요소', Offset(300, 162), size: 11, color: Color(0xFFB08A1E)),
    SciArrowPart(Offset(170, 146), Offset(118, 198), _oxy),
    SciTextPart('산소 · 영양소', Offset(108, 160), size: 11, color: _oxy),
    SciArrowPart(Offset(150, 202), Offset(196, 148), _low),
    SciTextPart('노폐물', Offset(208, 178), size: 11, color: _low),
  ], h: 240),
  // 갈림: 같은 길이의 벽(매끈 vs 주름 · 융털).
  'fold': SciDiagramSpec([
    const SciTextPart('매끈한 벽', Offset(60, 40), color: kSciSoft),
    const SciCurvePart([Offset(110, 50), Offset(370, 50)], Color(0xFFD9776B), w: 4),
    const SciTextPart('주름 + 융털', Offset(60, 160), color: kSciHot),
    SciCurvePart([
      for (var i = 0; i <= 260; i++) Offset(110 + i.toDouble(), 170 - 26 * math.max(0, math.sin(i * math.pi / 65)) - 9 * math.pow(math.sin(i * math.pi / 6.5).abs(), 3).toDouble()),
    ], const Color(0xFFD9776B), w: 2.4),
    const SciArrowPart(Offset(110, 210), Offset(370, 210), kSciInk, w: 1.4),
    const SciArrowPart(Offset(370, 210), Offset(110, 210), kSciInk, w: 1.4),
    const SciTextPart('같은 길이', Offset(240, 196), size: 11, color: kSciSoft),
  ], h: 230),
  // 갈림: 판막.
  'valve': SciDiagramSpec([
    for (final (x0, open) in const [(110.0, true), (290.0, false)]) ...[
      SciCurvePart([Offset(x0 - 40, 30), Offset(x0 - 40, 210)], kSciSoft, w: 3),
      SciCurvePart([Offset(x0 + 40, 30), Offset(x0 + 40, 210)], kSciSoft, w: 3),
      SciCurvePart(open ? [Offset(x0 - 40, 140), Offset(x0 - 30, 96)] : [Offset(x0 - 40, 140), Offset(x0 - 2, 112)], const Color(0xFF7D5A3A), w: 4),
      SciCurvePart(open ? [Offset(x0 + 40, 140), Offset(x0 + 30, 96)] : [Offset(x0 + 40, 140), Offset(x0 + 2, 112)], const Color(0xFF7D5A3A), w: 4),
    ],
    const SciArrowPart(Offset(110, 200), Offset(110, 44), _oxy, w: 3),
    const SciArrowPart(Offset(290, 44), Offset(290, 100), _low, w: 3),
    const SciTextPart('앞으로 흐름 → 판막이 밀려 열림', Offset(110, 230), color: _oxy, size: 11),
    const SciTextPart('거꾸로 흐르려 함 → 판막이 닫힘', Offset(290, 230), color: _low, size: 11),
  ], h: 244),
};

const _chains = <String, CausalChainSpec>{
  'urea': CausalChainSpec(title: '노폐물이 생겨 나가는 길', nodes: [
    CausalNode(CausalRole.cause, '세포가\n영양소 분해', detail: '세포 호흡'),
    CausalNode(CausalRole.process, '탄수화물 · 지방\n→ 이산화 탄소\n+ 물', detail: '이산화 탄소는 날숨으로'),
    CausalNode(CausalRole.process, '단백질 →\n암모니아', detail: '간에서 요소로 바뀜'),
    CausalNode(CausalRole.result, '요소 → 콩팥\n→ 오줌', detail: '오줌관 → 방광 → 요도'),
  ]),
  'cell': CausalChainSpec(title: '세포 호흡', nodes: [
    CausalNode(CausalRole.cause, '포도당\n(소화계)', detail: '혈장에 실려 옴'),
    CausalNode(CausalRole.cause, '산소\n(호흡계)', detail: '적혈구에 실려 옴'),
    CausalNode(CausalRole.process, '세포에서\n포도당 분해', detail: '세포 호흡'),
    CausalNode(CausalRole.result, '에너지\n+ 이산화 탄소\n+ 물', detail: '생명 활동 · 체온'),
  ]),
  'answer': CausalChainSpec(title: '밥 한 숟가락이 에너지가 되기까지', nodes: [
    CausalNode(CausalRole.cause, '녹말 →\n포도당', detail: '소화 · 융털 흡수'),
    CausalNode(CausalRole.process, '혈액으로\n세포까지', detail: '순환 · 모세 혈관'),
    CausalNode(CausalRole.process, '폐포의 산소와\n만남', detail: '호흡 · 세포 호흡'),
    CausalNode(CausalRole.result, '에너지 ·\n노폐물 배설', detail: '날숨 · 오줌'),
  ]),
};

const _contrasts = <String, CausalContrastSpec>{
  'vessel': CausalContrastSpec(
    situation: '심장을 오가는 두 혈관',
    a: CausalContrastSide(title: '동맥', rows: [('방향', '심장 → 온몸'), ('벽', '두껍고 탄력이 큼'), ('혈압', '높음 · 맥박이 느껴짐'), ('위치', '몸 깊숙이')]),
    b: CausalContrastSide(title: '정맥', rows: [('방향', '온몸 → 심장'), ('벽', '얇음'), ('혈압', '낮음 · 판막이 있음'), ('위치', '피부 가까이')]),
    punch: '나가는 길은 튼튼하게, 돌아오는 길은 판막으로 막아요.',
  ),
};

final _links = sciLinkNodes(const [
  '동물과 에너지', '소화', '순환', '호흡', '배설', '세포 호흡',
  '초6 · 우리 몸', '중1 · 생물의 구성', '중2 · 식물과 에너지', '중3 · 항상성', '고등 · 생명과학',
]);

void _addVariants() {
  for (final h in const [4, 5, 6]) {
    _graphs['starch@h$h'] = _starchV(h);
  }
  for (final (b, v) in const [(120, 100), (100, 90), (140, 90)]) {
    _bars['heart@b$b'] = _heartV(b, v);
  }
}

/// 단원 그림을 등록한다(한 번만).
void registerMidSciG2u13Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  _addVariants();
  sciRegisterConcept('u13', _acc,
      photos: const ['assets/images/mid_science/v2/msci_g2u13_food.webp', 'assets/images/mid_science/v2/msci_g2u13_body.webp'],
      graphs: _graphs,
      bars: _bars,
      diagrams: _diagrams);
  sciRegisterCausal('u13', _acc, chains: _chains, contrasts: _contrasts);
  sciRegisterLinks('u13', _acc, _links, const [(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (5, 9), (4, 10)]);
}
