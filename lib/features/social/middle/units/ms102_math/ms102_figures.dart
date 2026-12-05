/// 중사1-02 열대·건조 기후와 주민 생활 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:tr_xxx:값 | 설명` 으로 부른다. [registerMidSocMs102Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(열두 달 막대와 꺾은선이 차례로 그려지는 기후 그래프 · 비구름 띠가 해를 따라 오가며 우기와 건기가 바뀌는 모습)은 짧은 애니메이션,
///   나머지(두 도시 그래프 견주기 · 아프리카의 기후 띠 · 문제 ②의 가나다 지도 · 연관관계)는 정지 그림(삽화)이다.
/// - 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다. 직접 해 보기는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다.
/// - 공용 그림판 [ElemFigureStage] 로 그려, 작은 화면에서도 이름표가 최소 크기 아래로 줄지 않는다.
///   연관 지도는 [ElemFigureStageAdaptive] 로 낮고 넓은 칸(가로 폰 · 큰 글씨)에서 넓은 배치를 쓴다.
/// (공용 틀 · 연관 지도 꼴은 중사2-01 ms201_figures.dart 와 같다 — batch/tool/mk_figs.py 로 만든다.)
library;

// ignore_for_file: unused_element, unused_import

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../math_style/mid_soc_geo.dart';
import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms102_devices.dart';

/// 사회① 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색, #2E6B4F).
final Color _acc = Color(midSocCourseAccent(1));

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _line = Color(0xFFD9CDB8);
const _sea = Color(0xFF3F7FB5);
const _seaSoft = Color(0xFFD6E8F5);
const _land = Color(0xFF9C7A4E);
const _landSoft = Color(0xFFEADCC2);
const _green = Color(0xFF5E8F4E);
const _warm = Color(0xFFC0562B);
const _cold = Color(0xFF2F6DB5);
const _ok = Color(0xFF2E7D4F);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSocMs102FigureNames = ['tr_graph', 'tr_belt', 'tr_two', 'tr_africa', 'tr_map', 'tr_links', 'tr_chain', 'tr_contrast', 'tr_whatif'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs102Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('tr_graph', (c, f) => const _GraphFigure());
  ElemExternalFigures.register('tr_belt', (c, f) => const _BeltFigure());
  ElemExternalFigures.register('tr_two', (c, f) => const _Still(painter: _TwoPainter()));
  ElemExternalFigures.register('tr_africa', (c, f) => const _Still(painter: _AfricaPainter()));
  ElemExternalFigures.register('tr_map', (c, f) => const _Still(painter: _AfricaPainter(marks: true)));
  ElemExternalFigures.register('tr_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('tr_chain', (c, f) {
    final spec = ms102Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('tr-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('tr_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms102Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('tr_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms102WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 400 × 260 설계 칸(공용 [ElemFigureStage]: 작은 화면에서 이름표 최소 크기 · 단추 키움).
Widget _stage(CustomPainter p, {Widget? overlay}) => ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 그림 안 「직접 해 보기」 단추.
class _DoButton extends StatelessWidget {
  const _DoButton({required this.label, required this.onTap, this.done = false});
  final String label;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) => _build(ElemFigureBoost.of(context));

  Widget _build(double k) => FilledButton.icon(
        key: ValueKey('tr-do-$label'),
        style: FilledButton.styleFrom(
          backgroundColor: done ? const Color(0xFFE5F4EC) : _acc,
          foregroundColor: done ? const Color(0xFF1B5E20) : Colors.white,
          minimumSize: Size(0, 40 * k),
          padding: EdgeInsets.symmetric(horizontal: 14 * k),
          shape: const StadiumBorder(),
        ),
        onPressed: onTap,
        icon: Icon(done ? Icons.replay_rounded : Icons.touch_app_rounded, size: 18 * k),
        label: Text(done ? '처음부터' : label, style: TextStyle(fontFamilyFallback: AppTypography.fontFallback, fontSize: 15 * k, fontWeight: FontWeight.w900)),
      );
}

/// 단추 하나로 한 번 움직이는 그림의 공통 상태(움직임 줄이기면 곧바로 끝 모습).
mixin _OneShot<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController ctl = AnimationController(vsync: this, duration: duration);
  bool started = false;
  Duration get duration;

  double get t => Curves.easeInOut.transform(ctl.value);
  bool get finished => started && ctl.value >= 1;

  void run() {
    if (started) {
      setState(() => started = false);
      ctl.value = 0;
      return;
    }
    setState(() => started = true);
    if (ElemPageMotion.off(context)) {
      ctl.value = 1;
    } else {
      ctl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }
}

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

/// 그림 안 글꼴: 앱에서는 null(앱 기본 글꼴 + 대체 글꼴). 시험 · 미리보기만 한글 글꼴 이름을 넣는다.
String? ms102FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms102FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

void _arrow(Canvas c, Offset a, Offset b, Color col, {double w = 2.6, double head = 8}) {
  c.drawLine(a, b, _stroke(col, w));
  final d = (b - a);
  final n = d / d.distance;
  final p = Offset(-n.dy, n.dx);
  final path = Path()
    ..moveTo(b.dx, b.dy)
    ..lineTo(b.dx - n.dx * head + p.dx * head * .55, b.dy - n.dy * head + p.dy * head * .55)
    ..lineTo(b.dx - n.dx * head - p.dx * head * .55, b.dy - n.dy * head - p.dy * head * .55)
    ..close();
  c.drawPath(path, _fill(col));
}

void _pill(Canvas c, Rect r, Color col, String s, {bool solid = false, double size = 13}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, 2));
  _text(c, s, r.center, size: size, color: solid ? Colors.white : col, maxW: r.width - 6);
}



void _box(Canvas c, Rect r, Color col, {bool solid = false, double radius = 10, double stroke = 2}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, stroke));
}

/// 사람 하나(점 머리 + 몸).
void _person(Canvas c, Offset o, Color col, {double s = 1}) {
  c.drawCircle(o.translate(0, -7 * s), 4.2 * s, _fill(col));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, 3 * s), width: 9 * s, height: 11 * s), Radius.circular(3 * s)), _fill(col));
}

void _check(Canvas c, Offset o, Color col, {double s = 7}) {
  final p = Path()
    ..moveTo(o.dx - s, o.dy)
    ..lineTo(o.dx - s * .3, o.dy + s * .7)
    ..lineTo(o.dx + s, o.dy - s * .8);
  c.drawPath(p, _stroke(col, 2.6)..style = PaintingStyle.stroke);
}

// ───────────────────────── 그래프 그리기: 열두 달 막대와 꺾은선(움직임) ─────────────────────────

/// 연습용 열대 우림 도시(싱가포르 꼴): 월 강수량(mm) · 월평균 기온(도). 어림한 깔끔한 수.
const _rfRain = [240.0, 160.0, 180.0, 180.0, 170.0, 160.0, 160.0, 170.0, 170.0, 190.0, 250.0, 280.0];
const _rfTemp = [26.0, 27.0, 27.0, 28.0, 28.0, 28.0, 28.0, 28.0, 27.0, 27.0, 27.0, 26.0];

/// 연습용 사바나 도시: 5~10월 우기.
const _svRain = [5.0, 5.0, 15.0, 40.0, 120.0, 180.0, 220.0, 240.0, 180.0, 90.0, 10.0, 5.0];
const _svTemp = [22.0, 24.0, 27.0, 28.0, 28.0, 27.0, 26.0, 26.0, 26.0, 26.0, 24.0, 22.0];

/// 막대(강수량) + 꺾은선(기온) 기후 그래프 한 장. [shown] 달까지만 그린다(0~12, 소수면 마지막 달을 자라게).
void _climateGraph(Canvas c, Rect r, List<double> rain, List<double> temp, double shown, {bool axes = true, double label = 11, bool left = true, bool right = true}) {
  c.drawRect(r, _fill(Colors.white));
  c.drawLine(r.bottomLeft, r.bottomRight, _stroke(_soft, 1.4));
  c.drawLine(r.bottomLeft, r.topLeft, _stroke(_sea.withValues(alpha: .7), 1.2));
  c.drawLine(r.bottomRight, r.topRight, _stroke(_warm.withValues(alpha: .7), 1.2));
  final bw = r.width / 12;
  double yRain(double mm) => r.bottom - mm / 300 * r.height;
  double yTemp(double d) => r.bottom - d / 40 * r.height;
  // 눈금(18도 기준선)
  final y18 = yTemp(18);
  for (var x = r.left; x < r.right; x += 8) {
    c.drawLine(Offset(x, y18), Offset(math.min(x + 4, r.right), y18), _stroke(_warm.withValues(alpha: .45), 1));
  }
  // 눈금: 왼쪽 강수량 0~300mm(100마다) · 오른쪽 기온 0~40℃(10마다) · 아래 달(1~12월)
  for (final mm in [0, 100, 200, 300]) {
    final y = yRain(mm.toDouble());
    c.drawLine(Offset(r.left - 4, y), Offset(r.left, y), _stroke(_sea, 1.2));
    if (axes && left) _text(c, '$mm', Offset(r.left - 15, y), size: label - 2, color: _sea);
  }
  for (final d in [0, 10, 20, 30, 40]) {
    final y = yTemp(d.toDouble());
    c.drawLine(Offset(r.right, y), Offset(r.right + 4, y), _stroke(_warm, 1.2));
    if (axes && right) _text(c, '$d', Offset(r.right + 13, y), size: label - 2, color: _warm);
  }
  for (var m = 0; m <= 12; m++) {
    final x = r.left + m * bw;
    c.drawLine(Offset(x, r.bottom), Offset(x, r.bottom + 3), _stroke(_soft, 1));
  }
  if (axes && left) _text(c, '(mm)', Offset(r.left - 12, r.top - 12), size: label - 2.5, color: _sea);
  if (axes && right) _text(c, '(℃)', Offset(r.right + 12, r.top - 12), size: label - 2.5, color: _warm);
  final full = shown.floor();
  for (var m = 0; m < 12; m++) {
    if (m > full || (m == full && shown - full <= 0)) break;
    final grow = m < full ? 1.0 : (shown - full);
    final top = r.bottom - (r.bottom - yRain(rain[m])) * grow;
    c.drawRect(Rect.fromLTRB(r.left + m * bw + bw * .18, top, r.left + (m + 1) * bw - bw * .18, r.bottom), _fill(_sea.withValues(alpha: .65)));
  }
  final path = Path();
  final last = math.min(11, shown.ceil() - 1);
  for (var m = 0; m <= last; m++) {
    final p = Offset(r.left + (m + .5) * bw, yTemp(temp[m]));
    if (m == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
    c.drawCircle(p, 2.6, _fill(_warm));
  }
  if (last >= 1) c.drawPath(path, _stroke(_warm, 2.4));
  _text(c, '1월', Offset(r.left + bw * .5, r.bottom + 10), size: label - 1.5, color: _soft);
  _text(c, '12월', Offset(r.right - bw * .5, r.bottom + 10), size: label - 1.5, color: _soft);
}

class _GraphFigure extends StatefulWidget {
  const _GraphFigure();
  @override
  State<_GraphFigure> createState() => _GraphFigureState();
}

class _GraphFigureState extends State<_GraphFigure> with SingleTickerProviderStateMixin, _OneShot<_GraphFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3600);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _GraphPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '그래프 그리기', done: finished, onTap: run))),
        ),
      );
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.t, {required this.started});
  final double t;
  final bool started;

  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(36, 58, 250, 222);
    _climateGraph(c, r, _rfRain, _rfTemp, started ? (t / .8 * 12).clamp(0.0, 12.0) : 0);
    _text(c, '막대 = 비(mm)', const Offset(338, 84), size: 12, color: _sea, maxW: 110);
    _text(c, '꺾은선 = 기온', const Offset(338, 108), size: 12, color: _warm, maxW: 110);
    _text(c, '점선 = 18℃', const Offset(338, 130), size: 11, color: _warm, maxW: 110);
    if (started && t >= .98) {
      _pill(c, const Rect.fromLTWH(286, 150, 108, 26), _warm, '선 높고 평평', size: 11.5);
      _pill(c, const Rect.fromLTWH(286, 186, 108, 26), _sea, '막대 늘 김', solid: true, size: 11.5);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 계절 바꾸기: 비구름 띠가 해를 따라 오감(움직임) ─────────────────────────

class _BeltFigure extends StatefulWidget {
  const _BeltFigure();
  @override
  State<_BeltFigure> createState() => _BeltFigureState();
}

class _BeltFigureState extends State<_BeltFigure> with SingleTickerProviderStateMixin, _OneShot<_BeltFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4000);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _BeltPainter(started ? t : 0),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '계절 바꾸기', done: finished, onTap: run))),
        ),
      );
}

class _BeltPainter extends CustomPainter {
  _BeltPainter(this.t);
  final double t;

  static double _y(double lat) => 140 - lat * 3.6;

  @override
  void paint(Canvas c, Size s) {
    // 위선
    for (final (lat, name) in [(20.0, '북위 20도'), (0.0, '적도'), (-20.0, '남위 20도')]) {
      c.drawLine(Offset(60, _y(lat)), Offset(300, _y(lat)), _stroke(lat == 0 ? _warm.withValues(alpha: .7) : _line, lat == 0 ? 1.6 : 1.2));
      _text(c, name, Offset(30, _y(lat)), size: 10.5, color: lat == 0 ? _warm : _soft);
    }
    // 비구름 띠: 1월 남위 10도 → 7월 북위 10도
    final lat = -10 + 20 * Curves.easeInOut.transform(t);
    final yb = _y(lat);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(172, yb - 14, 300, yb + 14), const Radius.circular(14)), _fill(_sea.withValues(alpha: .28)));
    for (var x = 186.0; x < 296; x += 22) {
      c.drawLine(Offset(x, yb + 6), Offset(x - 4, yb + 14), _stroke(_sea, 1.6));
    }
    _text(c, '비구름 띠', Offset(268, yb - 22), size: 11, color: _sea);
    // 해(오른쪽, 띠와 같은 위도)
    c.drawCircle(Offset(336, yb), 13, _fill(const Color(0xFFF4C542)));
    _text(c, '해가 머리 위', Offset(352, yb + 24), size: 10, color: _soft, maxW: 90);
    // 세 곳
    for (final (plat, name) in [(10.0, '북쪽 사바나'), (0.0, '적도'), (-10.0, '남쪽 사바나')]) {
      final p = Offset(214, _y(plat));
      final wet = (plat - lat).abs() <= 6;
      c.drawCircle(p, 6, _fill(wet ? _sea : _land));
      c.drawCircle(p, 6, _stroke(Colors.white, 1.6));
      _pill(c, Rect.fromLTWH(70, p.dy - 11, 128, 22), wet ? _sea : _land, '$name ${wet ? '우기' : '건기'}', solid: wet, size: 10.5);
    }
    final month = t < .5 ? '1월' : '7월';
    _pill(c, const Rect.fromLTWH(16, 226, 64, 26), _ink, month, size: 12);
    if (t >= .98) _pill(c, const Rect.fromLTWH(92, 226, 220, 26), _acc, '띠가 오면 우기 · 떠나면 건기', solid: true, size: 11.5);
  }

  @override
  bool shouldRepaint(covariant _BeltPainter o) => o.t != t;
}

// ───────────────────────── 두 도시의 기후 그래프(삽화) ─────────────────────────

class _TwoPainter extends CustomPainter {
  const _TwoPainter();

  @override
  void paint(Canvas c, Size s) {
    for (final (i, name, rain, temp) in [(0, '가 도시', _rfRain, _rfTemp), (1, '나 도시', _svRain, _svTemp)]) {
      final ox = 34.0 + i * 192;
      _text(c, name, Offset(ox + 75, 40), size: 13, color: _ink);
      _climateGraph(c, Rect.fromLTWH(ox, 58, 150, 150), rain, temp, 12, label: 10.5, left: i == 0, right: i == 1);
    }
    _text(c, '막대 = 비(mm) · 꺾은선 = 기온(℃) · 점선 = 18℃ · 두 그래프 눈금 같음', const Offset(200, 240), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 390);
  }

  @override
  bool shouldRepaint(covariant _TwoPainter o) => false;
}

// ───────────────────────── 아프리카의 기후 띠 · 가나다 지도(삽화) ─────────────────────────

/// 아프리카 윤곽은 공용 실제 경위도(mid_soc_geo · Natural Earth 단순화)를 써요.

class _AfricaPainter extends CustomPainter {
  const _AfricaPainter({this.marks = false});

  /// true: 기후 띠 없이 가 · 나 · 다 지점만(문제 ②). false: 기후 띠 + 범례.
  final bool marks;

  /// 경도 −20~55 · 위도 −36~38(적도 둘레라 가로 · 세로 비율이 거의 같아요).
  static final _g = MsGeoProj(const Rect.fromLTWH(52, 8, 200, 244), lon0: -20, lon1: 55, lat0: -36, lat1: 38);
  static double _y(double lat) => _g.at(0, lat).dy;

  @override
  void paint(Canvas c, Size s) {
    final path = Path();
    for (final r in kMsGeoAfrica) {
      path.addPath(_g.path(r)..close(), Offset.zero);
    }
    c.drawPath(path, _fill(_landSoft));
    if (!marks) {
      c.save();
      c.clipPath(path);
      const bands = <(double, double, Color)>[
        (38, 17, Color(0xFFE9C46A)), (17, 5, Color(0xFFB5CF7A)), (5, -5, Color(0xFF4F8F4E)),
        (-5, -17, Color(0xFFB5CF7A)), (-17, -29, Color(0xFFE9C46A)), (-29, -36, Color(0xFFD8CBB0)),
      ];
      for (final (a, b, col) in bands) {
        c.drawRect(Rect.fromLTRB(0, _y(a), 300, _y(b)), _fill(col));
      }
      c.restore();
    }
    c.drawPath(path, _stroke(_land, 1.4));
    // 적도 · 북위 · 남위
    for (final (lat, name) in [(0.0, '적도'), (25.0, '북위 25도'), (-25.0, '남위 25도')]) {
      c.drawLine(Offset(52, _y(lat)), Offset(250, _y(lat)), _stroke(lat == 0 ? _warm : _soft.withValues(alpha: .6), lat == 0 ? 1.6 : 1));
      _text(c, name, Offset(30, _y(lat) - 9), size: 10, color: lat == 0 ? _warm : _soft);
    }
    if (marks) {
      for (final (name, lon, lat) in [('가', 22.0, 0.0), ('나', 15.0, 10.0), ('다', 12.0, 25.0)]) {
        final p = _g.at(lon, lat);
        c.drawCircle(p, 11, _fill(_acc));
        _text(c, name, p, size: 12, color: Colors.white);
      }
      _text(c, '가 · 나 · 다 지역의 생활을 떠올려 봐요', const Offset(330, 132), size: 11, color: _soft, w: FontWeight.w700, maxW: 120);
      return;
    }
    const legend = <(String, Color)>[('사막', Color(0xFFE9C46A)), ('사바나', Color(0xFFB5CF7A)), ('열대 우림', Color(0xFF4F8F4E))];
    for (var i = 0; i < legend.length; i++) {
      final y = 52.0 + i * 30;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(296, y - 9, 20, 18), const Radius.circular(4)), _fill(legend[i].$2));
      _text(c, legend[i].$1, Offset(354, y), size: 11.5, color: _ink);
    }
    _pill(c, const Rect.fromLTWH(270, 190, 128, 26), _acc, '적도를 두고 거울', solid: true, size: 11);
  }

  @override
  bool shouldRepaint(covariant _AfricaPainter o) => o.marks != marks;
}

// ───────────────────────── 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('비와 더위', Offset(200, 130), Offset(316, 110), 1),
    ('기후 그래프', Offset(92, 72), Offset(226, 32), 1),
    ('열대의 세 기후', Offset(308, 72), Offset(406, 32), 1),
    ('사막 · 스텝', Offset(92, 188), Offset(226, 188), 1),
    ('열대림 · 사막화', Offset(308, 188), Offset(406, 188), 1),
    ('중1 내가 사는 세계\n(위도)', Offset(200, 26), Offset(72, 110), 0),
    ('중1 온대 · 냉대 · 한대 · 고산', Offset(62, 130), Offset(566, 46), 2),
    ('중1 환경 문제', Offset(338, 130), Offset(566, 110), 2),
    ('고등 세계지리', Offset(200, 234), Offset(566, 174), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (3, 6), (4, 7), (0, 8)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .5), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final r = wide
          ? Rect.fromCenter(center: at(i), width: i == 0 ? 176 : (kind == 1 ? 166 : 140), height: 50)
          : Rect.fromCenter(center: at(i), width: i == 0 ? 150 : (kind == 1 ? 150 : 116), height: kind == 2 || i == 0 ? 44 : 34);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(wide ? 22 : 17)), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(wide ? 22 : 17)), _stroke(col, 2));
      // 넓은 배치: 키운 이름표가 1.2배까지 넓어져도 상자 안에 들게 폭을 미리 줄여 둔다.
      _text(c, name, at(i), size: wide ? 13 : (i == 0 ? 12.5 : 11.5), color: i == 0 ? Colors.white : col, maxW: wide ? (r.width - 12) / 1.2 : r.width - 10);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}
