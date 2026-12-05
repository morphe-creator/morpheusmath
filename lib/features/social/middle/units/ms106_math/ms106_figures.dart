/// 중사1-06 자연재해와 인간 생활 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:dz_xxx:값 | 설명` 으로 부른다. [registerMidSocMs106Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(빗물이 스며들거나 흘러가는 길 · 태풍의 이동 · 황사 먼지의 이동)은 짧은 애니메이션,
///   나머지(재해 달력 · 두 갈래 · 계절 지도 · 폭설 · 지진 지도 · 연관관계)는 정지 그림(삽화)이다.
///   움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다.
/// - 직접 해 보기(비 내리기 · 태풍 따라가기 · 바람 불기)는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다(사람 대신 집 · 차 · 점).
/// - 공용 그림판 [ElemFigureStage] 로 그려, 작은 화면에서도 이름표가 최소 크기 아래로 줄지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../math_style/mid_soc_geo.dart';
import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms106_devices.dart';

/// 사회① 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색).
final Color _acc = Color(midSocCourseAccent(1));

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _line = Color(0xFFD9CDB8);

const _cRain = Color(0xFF2F6FB0);
const _cHeat = Color(0xFFC0392B);
const _cCold = Color(0xFF3C7DC4);
const _cDust = Color(0xFFB8862E);
const _cDry = Color(0xFFA0602A);
const _cTyph = Color(0xFF6A4C93);
const _cLand = Color(0xFFE9E1C9);
const _cLandLine = Color(0xFF9C8B6A);
const _cSea = Color(0xFFDCEBF5);
const _cQuake = Color(0xFFB5432E);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSocMs106FigureNames = [
  'dz_cal', 'dz_kinds', 'dz_map', 'dz_rain', 'dz_typhoon', 'dz_snow', 'dz_dust', 'dz_quake', 'dz_links',
  'dz_chain', 'dz_contrast', 'dz_whatif',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs106Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('dz_cal', (c, f) => _Still(painter: _CalPainter(int.tryParse(_arg(f, 0, '6')) ?? 6)));
  ElemExternalFigures.register('dz_kinds', (c, f) => const _Still(painter: _KindsPainter()));
  ElemExternalFigures.register('dz_map', (c, f) => _arg(f, 0, 'winter') == 'flood' ? const _Still(painter: _FloodTownPainter()) : _Still(painter: _SeasonMapPainter(_arg(f, 0, 'winter'))));
  ElemExternalFigures.register('dz_rain', (c, f) => const _RainFigure());
  ElemExternalFigures.register('dz_typhoon', (c, f) => const _TyphoonFigure());
  ElemExternalFigures.register('dz_snow', (c, f) => _Still(painter: _SnowPainter(int.tryParse(_arg(f, 0, '4')) ?? 4)));
  ElemExternalFigures.register('dz_dust', (c, f) => const _DustFigure());
  ElemExternalFigures.register('dz_quake', (c, f) => _Still(painter: _QuakePainter(_arg(f, 0, 'kr'))));
  ElemExternalFigures.register('dz_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('dz_chain', (c, f) {
    final spec = ms106Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('dz-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('dz_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms106Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('dz_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms106WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('dz-do-$label'),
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
String? ms106FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms106FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

/// 실제 경위도 한반도(공용 mid_soc_geo: Natural Earth 단순화 윤곽 · 압록강 · 두만강은 가는 선).
/// 돌려주는 함수는 (경도, 위도) → 그림 좌표.
Offset Function(double, double) _korea(Canvas c, MsGeoProj g, {bool neighbors = true, bool rivers = false}) {
  msGeoDrawKorea(c, g, land: _cLand, coast: _cLandLine, sea: false, neighbors: neighbors, rivers: rivers);
  return g.at;
}

const _stageRect = Rect.fromLTWH(0, 0, 400, 260);

void _seaStage(Canvas c, [Color sea = _cSea]) {
  final rr = RRect.fromRectAndRadius(_stageRect, const Radius.circular(10));
  c.drawRRect(rr, _fill(sea));
  c.clipRRect(rr);
}

void _snowflake(Canvas c, Offset o, double r, Color col) {
  for (var k = 0; k < 3; k++) {
    final a = k * math.pi / 3;
    c.drawLine(o + Offset(math.cos(a) * r, math.sin(a) * r), o - Offset(math.cos(a) * r, math.sin(a) * r), _stroke(col, 1.6));
  }
}

void _cloud(Canvas c, Offset o, double s, Color col) {
  final p = _fill(col);
  c.drawCircle(o + Offset(-s * .5, 0), s * .45, p);
  c.drawCircle(o + Offset(0, -s * .25), s * .55, p);
  c.drawCircle(o + Offset(s * .55, 0), s * .42, p);
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - s * .9, o.dy - s * .05, o.dx + s * .95, o.dy + s * .42), Radius.circular(s * .3)), p);
}

// ───────────────────────── 재해 달력 ─────────────────────────

class _CalPainter extends CustomPainter {
  _CalPainter(this.rows);
  final int rows;

  // (이름, 달 목록, 색)
  static const _rows = <(String, List<int>, Color)>[
    ('황사', [3, 4, 5], _cDust),
    ('가뭄', [3, 4, 5, 6], _cDry),
    ('장마 · 집중 호우', [6, 7, 8], _cRain),
    ('폭염', [7, 8], _cHeat),
    ('태풍', [7, 8, 9], _cTyph),
    ('한파 · 폭설', [12, 1, 2], _cCold),
  ];

  @override
  void paint(Canvas c, Size s) {
    const left = 104.0, right = 392.0, top = 40.0, rowH = 33.0;
    const w = (right - left) / 12;
    // 계절 띠
    const seasons = [('겨울', 1, 2), ('봄', 3, 5), ('여름', 6, 8), ('가을', 9, 11), ('겨울', 12, 12)];
    const seasonCol = [Color(0xFFE3EEF8), Color(0xFFF7EFD8), Color(0xFFFBE3DD), Color(0xFFF2E8D8), Color(0xFFE3EEF8)];
    for (var i = 0; i < seasons.length; i++) {
      final (name, a, b) = seasons[i];
      final r = Rect.fromLTRB(left + (a - 1) * w, 6, left + b * w, top + rowH * 6 + 4);
      c.drawRect(r, _fill(seasonCol[i]));
      if (b - a >= 1) _text(c, name, Offset(r.center.dx, 15), size: 11, color: _soft);
    }
    for (var m = 1; m <= 12; m++) {
      _text(c, '$m', Offset(left + (m - .5) * w, 31), size: 10.5, color: _soft, w: FontWeight.w700);
    }
    _text(c, '월', const Offset(left - 10, 31), size: 10.5, color: _soft, w: FontWeight.w700);
    for (var i = 0; i < _rows.length; i++) {
      final (name, months, col) = _rows[i];
      final y = top + i * rowH + rowH / 2;
      final on = i < rows;
      _text(c, name, Offset(52, y), size: 12.5, color: on ? col : _line, maxW: 98);
      c.drawLine(Offset(left, y), Offset(right, y), _stroke(_line, 1));
      if (!on) continue;
      // 이어진 달끼리 한 막대로
      final sorted = [...months]..sort();
      var start = sorted.first, prev = sorted.first;
      void bar(int a, int b) {
        final r = Rect.fromLTRB(left + (a - 1) * w + 2, y - 10, left + b * w - 2, y + 10);
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _fill(col.withValues(alpha: .85)));
      }
      for (final m in sorted.skip(1)) {
        if (m != prev + 1) {
          bar(start, prev);
          start = m;
        }
        prev = m;
      }
      bar(start, prev);
    }
    _text(c, '막대 = 그 재해가 잦은 달(대략)', const Offset(248, 250), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 290);
  }

  @override
  bool shouldRepaint(covariant _CalPainter o) => o.rows != rows;
}

// ───────────────────────── 재해의 두 갈래 ─────────────────────────

class _KindsPainter extends CustomPainter {
  const _KindsPainter();

  @override
  void paint(Canvas c, Size s) {
    const a = Rect.fromLTWH(8, 10, 236, 240), b = Rect.fromLTWH(254, 10, 138, 240);
    for (final (r, col) in [(a, _cRain), (b, _cQuake)]) {
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(14)), _fill(_paper));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(14)), _stroke(col, 2.2));
    }
    _cloud(c, Offset(a.left + 30, a.top + 30), 18, _cRain.withValues(alpha: .35));
    _text(c, '기후적 재해', Offset(a.center.dx + 14, a.top + 24), size: 16, color: _cRain);
    _text(c, '날씨 · 기후 때문', Offset(a.center.dx + 14, a.top + 46), size: 11.5, color: _soft, w: FontWeight.w700);
    const items = ['집중 호우', '홍수', '태풍', '가뭄', '폭염', '한파', '폭설', '황사'];
    for (var i = 0; i < items.length; i++) {
      final x = a.left + 14 + (i % 2) * 110.0, y = a.top + 68 + (i ~/ 2) * 42.0;
      _pill(c, Rect.fromLTWH(x, y, 100, 32), _cRain, items[i], size: 13.5);
    }
    // 갈라진 땅
    final crack = Path()
      ..moveTo(b.left + 18, b.top + 38)
      ..lineTo(b.left + 28, b.top + 28)
      ..lineTo(b.left + 24, b.top + 22)
      ..lineTo(b.left + 34, b.top + 12);
    c.drawPath(crack, _stroke(_cQuake, 2.4));
    _text(c, '지형적 재해', Offset(b.center.dx + 10, b.top + 24), size: 15, color: _cQuake, maxW: 110);
    _text(c, '땅의 움직임 때문', Offset(b.center.dx, b.top + 46), size: 11.5, color: _soft, w: FontWeight.w700, maxW: 130);
    const items2 = ['지진', '화산 활동', '지진 해일'];
    for (var i = 0; i < items2.length; i++) {
      _pill(c, Rect.fromLTWH(b.left + 14, b.top + 68 + i * 42.0, 110, 32), _cQuake, items2[i], size: 13.5);
    }
  }

  @override
  bool shouldRepaint(covariant _KindsPainter o) => false;
}

// ───────────────────────── 계절 지도(겨울 · 봄) ─────────────────────────

class _SeasonMapPainter extends CustomPainter {
  _SeasonMapPainter(this.mode);
  final String mode;

  /// 동아시아(경도 107~136.5 · 위도 31~46).
  static final _g = MsGeoProj(_stageRect, lon0: 107, lon1: 136.5, lat0: 31, lat1: 46);

  @override
  void paint(Canvas c, Size s) {
    _seaStage(c);
    final at = _korea(c, _g);
    _text(c, '서해', at(123.6, 35.4), size: 12, color: _cRain);
    _text(c, '동해', at(133.2, 39.8), size: 12, color: _cRain);
    if (mode == 'spring') {
      _text(c, '중국 · 몽골 사막', at(112.5, 45.0), size: 13, color: _cDust, maxW: 140);
      for (var i = 0; i < 26; i++) {
        c.drawCircle(at(108.5 + (i * 37) % 100 / 10, 40.6 + (i * 23) % 33 / 10), 2.6, _fill(_cDust));
      }
      _arrow(c, at(114, 39.6), at(124.6, 37.6), _cDust, w: 4, head: 12);
      _text(c, '편서풍', at(118.8, 37.6), size: 13, color: _cDust);
      for (var i = 0; i < 14; i++) {
        c.drawCircle(at(126.9 + (i % 5) * .45, 37.9 - (i ~/ 5) * .9), 2.2, _fill(_cDust.withValues(alpha: .8)));
      }
      _pill(c, const Rect.fromLTWH(272, 8, 120, 30), _cDust, '봄 · 황사', size: 13);
      _pill(c, const Rect.fromLTWH(8, 222, 130, 30), _cDry, '비가 적음 → 가뭄', size: 12);
      return;
    }
    // 겨울
    _text(c, '시베리아 찬 공기', at(113.5, 45.0), size: 13, color: _cCold, maxW: 140);
    for (final (a, b) in [((110.0, 43.2), (124.4, 37.4)), ((117.0, 45.4), (126.0, 41.0)), ((126.5, 45.6), (132.6, 41.6))]) {
      _arrow(c, at(a.$1, a.$2), at(b.$1, b.$2), _cCold, w: 3.6, head: 11);
    }
    _text(c, '찬 북서 계절풍', at(114.5, 38.6), size: 12.5, color: _cCold, maxW: 120);
    _pill(c, const Rect.fromLTWH(8, 222, 120, 30), _cCold, '겨울 · 한파', size: 13);
    for (final o in [at(126.75, 35.55), at(126.5, 35.05), at(127.0, 35.95), at(130.87, 38.05)]) {
      _snowflake(c, o, 6, _cCold);
    }
    _text(c, '폭설', at(124.9, 34.6), size: 12, color: _cCold);
    _text(c, '울릉도', at(130.9, 36.7), size: 11, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _SeasonMapPainter o) => o.mode != mode;
}

// ───────────────────────── 호우 경보 밤의 동네(단면) ─────────────────────────

class _FloodTownPainter extends CustomPainter {
  const _FloodTownPainter();

  @override
  void paint(Canvas c, Size s) {
    // 비
    for (var i = 0; i < 40; i++) {
      final x = 8.0 + (i * 41) % 390, y = 6.0 + (i * 29) % 90;
      c.drawLine(Offset(x, y), Offset(x - 4, y + 12), _stroke(_cRain.withValues(alpha: .55), 1.6));
    }
    _pill(c, const Rect.fromLTWH(140, 6, 120, 28), _cHeat, '호우 경보', solid: true, size: 13);
    // 땅 단면: 높은 곳(왼쪽) → 둔치 · 하천(가운데) → 지하 차도(오른쪽)
    final ground = Path()
      ..moveTo(0, 130)
      ..lineTo(110, 130)
      ..lineTo(130, 180)
      ..lineTo(150, 196)
      ..lineTo(230, 196)
      ..lineTo(250, 178)
      ..lineTo(290, 150)
      ..lineTo(305, 150)
      ..lineTo(320, 200)
      ..lineTo(370, 200)
      ..lineTo(385, 150)
      ..lineTo(400, 150)
      ..lineTo(400, 260)
      ..lineTo(0, 260)
      ..close();
    c.drawPath(ground, _fill(const Color(0xFFD9CBB0)));
    c.drawPath(ground, _stroke(_cLandLine, 1.6));
    // 하천 물
    c.drawRect(const Rect.fromLTRB(172, 202, 228, 232), _fill(_cRain.withValues(alpha: .55)));
    // 둔치 주차장(차)
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(150, 180, 22, 12), const Radius.circular(3)), _fill(const Color(0xFF7A8899)));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(230, 172, 22, 12), const Radius.circular(3)), _fill(const Color(0xFF7A8899)));
    // 높은 곳 집
    final house = Path()
      ..moveTo(30, 100)
      ..lineTo(55, 78)
      ..lineTo(80, 100)
      ..close();
    c.drawPath(house, _fill(_cDry));
    c.drawRect(const Rect.fromLTWH(36, 100, 38, 30), _fill(Colors.white));
    c.drawRect(const Rect.fromLTWH(36, 100, 38, 30), _stroke(_cDry, 1.6));
    // 지하 차도 지붕
    c.drawLine(const Offset(300, 150), const Offset(390, 150), _stroke(_soft, 3));
    _text(c, '높은 곳의 집', const Offset(56, 146), size: 12.5, color: _ink);
    _text(c, '하천 둔치 주차장', const Offset(200, 244), size: 12.5, color: _ink, maxW: 160);
    _text(c, '하천', const Offset(200, 217), size: 11, color: Colors.white);
    _text(c, '지하 차도', const Offset(345, 222), size: 12.5, color: _ink);
  }

  @override
  bool shouldRepaint(covariant _FloodTownPainter o) => false;
}

// ───────────────────────── 비 내리기(숲 vs 도시, 움직임) ─────────────────────────

class _RainFigure extends StatefulWidget {
  const _RainFigure();
  @override
  State<_RainFigure> createState() => _RainFigureState();
}

class _RainFigureState extends State<_RainFigure> with SingleTickerProviderStateMixin, _OneShot<_RainFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3600);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _RainPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '비 내리기', done: finished, onTap: run))),
        ),
      );
}

class _RainPainter extends CustomPainter {
  _RainPainter(this.t, {required this.started});
  final double t;
  final bool started;

  @override
  void paint(Canvas c, Size s) {
    // 위쪽 64칸은 「비 내리기」 단추 자리(작은 화면에서 단추가 커져도 제목을 가리지 않게).
    _panel(c, const Rect.fromLTWH(6, 64, 190, 192), forest: true);
    _panel(c, const Rect.fromLTWH(204, 64, 190, 192), forest: false);
  }

  void _panel(Canvas c, Rect r, {required bool forest}) {
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _fill(_paper));
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _stroke(_line, 1.4));
    _text(c, forest ? '숲 · 흙 땅' : '도시 · 포장된 땅', Offset(r.center.dx - 18, r.top + 14), size: 13, color: forest ? const Color(0xFF2E7D32) : _soft);
    final groundY = r.top + 112;
    // 하천(오른쪽 끝)과 물 높이
    final river = Rect.fromLTRB(r.right - 40, groundY - 4, r.right - 8, r.bottom - 10);
    c.drawRect(river, _fill(const Color(0xFFEFF5FA)));
    c.drawRect(river, _stroke(_cRain.withValues(alpha: .5), 1.2));
    final level = started ? (forest ? .28 : .9) * t : 0.0;
    c.drawRect(Rect.fromLTRB(river.left, river.bottom - river.height * level, river.right, river.bottom), _fill(_cRain.withValues(alpha: .75)));
    if (started && !forest && t > .8) _text(c, '넘쳐요!', Offset(river.center.dx - 16, river.top - 12), size: 11, color: _cHeat);
    _text(c, '하천', Offset(river.center.dx, r.bottom - 2), size: 10, color: _cRain);
    // 땅
    final g = Rect.fromLTRB(r.left + 6, groundY, r.right - 42, r.bottom - 10);
    if (forest) {
      c.drawRect(g, _fill(const Color(0xFFC9A77C)));
      // 스며든 물(흙이 아래부터 젖음)
      if (started) {
        final wet = g.height * .85 * t;
        c.drawRect(Rect.fromLTRB(g.left, g.top, g.right, g.top + wet), _fill(_cRain.withValues(alpha: .28)));
        for (var i = 0; i < 6; i++) {
          final x = g.left + 14 + i * 22.0;
          final y = g.top + 6 + ((t * 60 + i * 9) % (g.height - 12));
          c.drawCircle(Offset(x, y), 2.4, _fill(_cRain));
        }
      }
      for (var i = 0; i < 3; i++) {
        final x = g.left + 22 + i * 46.0;
        c.drawRect(Rect.fromLTWH(x - 3, groundY - 26, 6, 26), _fill(const Color(0xFF7B5A3A)));
        c.drawCircle(Offset(x, groundY - 36), 16, _fill(const Color(0xFF4E9A5A)));
      }
    } else {
      c.drawRect(g, _fill(const Color(0xFF9DA3A8)));
      for (var i = 0; i < 3; i++) {
        final x = g.left + 6 + i * 46.0;
        final h = 40.0 + (i % 2) * 22;
        c.drawRect(Rect.fromLTWH(x, groundY - h, 34, h), _fill(const Color(0xFFB9BEC4)));
        c.drawRect(Rect.fromLTWH(x, groundY - h, 34, h), _stroke(const Color(0xFF7D848B), 1.2));
      }
      if (started) {
        // 땅 위로 흘러가는 물
        final x0 = g.left, x1 = g.right + 30;
        c.drawRect(Rect.fromLTRB(x0, groundY - 5, x0 + (x1 - x0) * t, groundY), _fill(_cRain.withValues(alpha: .7)));
        for (var i = 0; i < 4; i++) {
          final x = x0 + ((t * 300 + i * 34) % (x1 - x0));
          _arrow(c, Offset(x, groundY - 10), Offset(x + 12, groundY - 10), _cRain, w: 1.8, head: 5);
        }
      }
    }
    // 빗방울
    if (started && t < 1) {
      for (var i = 0; i < 14; i++) {
        final x = r.left + 10 + (i * 29) % (r.width - 20);
        final y = r.top + 26 + ((t * 400 + i * 17) % (groundY - r.top - 30));
        c.drawLine(Offset(x, y), Offset(x - 3, y + 9), _stroke(_cRain, 1.6));
      }
    }
    final say = !started ? '비가 오기 전' : (forest ? '빗물이 스며들어요' : '한꺼번에 하천으로');
    _text(c, say, Offset(r.center.dx - 18, r.top + 34), size: 11.5, color: started ? _cRain : _soft, maxW: 150);
  }

  @override
  bool shouldRepaint(covariant _RainPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 태풍 따라가기(움직임) ─────────────────────────

class _TyphoonFigure extends StatefulWidget {
  const _TyphoonFigure();
  @override
  State<_TyphoonFigure> createState() => _TyphoonFigureState();
}

class _TyphoonFigureState extends State<_TyphoonFigure> with SingleTickerProviderStateMixin, _OneShot<_TyphoonFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _TyphoonPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 6, bottom: 4, child: _DoButton(label: '태풍 따라가기', done: finished, onTap: run)),
        ),
      );
}

class _TyphoonPainter extends CustomPainter {
  _TyphoonPainter(this.t, {required this.started});
  final double t;
  final bool started;

  /// 동아시아 · 북서 태평양(경도 102~152 · 위도 16~44).
  static final _g = MsGeoProj(_stageRect, lon0: 102, lon1: 152, lat0: 16, lat1: 44);

  // 열대 바다 → 북서쪽 → 우리나라 남해안 · 동쪽을 지나 → 편서풍에 밀려 북동쪽.
  static final _p0 = _g.at(139, 16), _p1 = _g.at(118, 25), _p2 = _g.at(124.5, 39.5), _p3 = _g.at(141, 41.5);

  static Offset at(double u) {
    final a = 1 - u;
    return _p0 * (a * a * a) + _p1 * (3 * a * a * u) + _p2 * (3 * a * u * u) + _p3 * (u * u * u);
  }

  @override
  void paint(Canvas c, Size s) {
    _seaStage(c);
    // 열대 바다(북위 23도 남쪽)
    c.drawRect(Rect.fromLTRB(0, _g.at(0, 23).dy, 400, 260), _fill(const Color(0xFFF6D9C9)));
    _text(c, '뜨거운 열대 바다 · 수증기가 많아요', const Offset(250, 250), size: 11.5, color: _cHeat, maxW: 260);
    // 한반도와 둘레(실제 경위도)
    _korea(c, _g);
    _text(c, '우리나라', _g.at(121.8, 34.4), size: 11.5, color: _ink);
    // 길
    final path = Path()..moveTo(_p0.dx, _p0.dy);
    path.cubicTo(_p1.dx, _p1.dy, _p2.dx, _p2.dy, _p3.dx, _p3.dy);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        final seg = m.extractPath(d, d + 6);
        c.drawPath(seg, _stroke(_cTyph.withValues(alpha: .5), 2));
      }
    }
    _text(c, '북서쪽으로', _g.at(133.5, 22.5), size: 11.5, color: _cTyph);
    _text(c, '편서풍을 만나 북동쪽으로', _g.at(147.0, 35.4), size: 11.5, color: _cTyph, maxW: 80);
    _pill(c, const Rect.fromLTWH(300, 204, 92, 26), _cTyph, '7~9월', size: 12);
    // 태풍 소용돌이
    final u = started ? t : 0.0;
    final o = at(u);
    final grow = u < .55 ? 10 + 16 * (u / .55) : 26 - 12 * ((u - .55) / .45);
    final spin = u * 10;
    for (var k = 0; k < 3; k++) {
      final arc = Rect.fromCircle(center: o, radius: grow * (1 - k * .25));
      c.drawArc(arc, spin + k * 2.1, 3.6, false, _stroke(_cTyph, 3 - k * .6));
    }
    c.drawCircle(o, 3, _fill(_cTyph));
    if (started && t >= 1) _text(c, '땅과 찬 바다에서 약해져요', _g.at(147.0, 30.6), size: 11, color: _soft, maxW: 80);
  }

  @override
  bool shouldRepaint(covariant _TyphoonPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 서해안 · 울릉도 폭설(단계 그림) ─────────────────────────

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.stage);
  final int stage;

  /// 황해 · 한반도 · 동해(경도 109~135 · 위도 32~45).
  static final _g = MsGeoProj(_stageRect, lon0: 109, lon1: 135, lat0: 32, lat1: 45);

  @override
  void paint(Canvas c, Size s) {
    _seaStage(c);
    final at = _korea(c, _g);
    _text(c, '서해', at(120.6, 35.5), size: 13, color: _cRain);
    _text(c, '동해', at(133.0, 39.6), size: 13, color: _cRain);
    _text(c, '① 시베리아 찬 공기 (메마름)', at(116.5, 44.2), size: 12, color: _cCold, maxW: 170);
    _arrow(c, at(112.5, 43.2), at(118.6, 39.8), _cCold, w: 4, head: 11);
    if (stage >= 2) {
      _arrow(c, at(118.6, 39.8), at(125.4, 36.4), _cCold, w: 4, head: 11);
      _text(c, '② 따뜻한 바다 위로', at(114.6, 37.9), size: 11.5, color: _cCold, maxW: 110);
      for (var i = 0; i < 5; i++) {
        final o = at(122.6 + i * .75, 34.4);
        final p = Path()..moveTo(o.dx, o.dy);
        for (var k = 0; k < 4; k++) {
          p.relativeQuadraticBezierTo(4, -5, 0, -10);
        }
        c.drawPath(p, _stroke(_cRain.withValues(alpha: .6), 1.6));
      }
    }
    if (stage >= 3) {
      _cloud(c, at(124.9, 36.9), 20, const Color(0xFFB9C3CC));
      _text(c, '③ 수증기 → 눈구름', at(121.6, 33.0), size: 11.5, color: _cRain, maxW: 150);
    }
    if (stage >= 4) {
      for (final o in [at(126.75, 35.7), at(126.55, 35.25), at(126.95, 36.15), at(130.87, 38.0), at(131.3, 37.6)]) {
        _snowflake(c, o, 7, _cCold);
      }
      _pill(c, const Rect.fromLTWH(296, 6, 98, 28), _cCold, '④ 폭설', solid: true, size: 13);
      _text(c, '호남 서해안', at(126.6, 34.15), size: 11, color: _ink);
      _text(c, '울릉도', at(130.9, 36.75), size: 11, color: _ink);
      _arrow(c, at(132.0, 42.2), at(131.1, 38.6), _cCold, w: 2.4, head: 8);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter o) => o.stage != stage;
}

// ───────────────────────── 바람 불기(황사, 움직임) ─────────────────────────

class _DustFigure extends StatefulWidget {
  const _DustFigure();
  @override
  State<_DustFigure> createState() => _DustFigureState();
}

class _DustFigureState extends State<_DustFigure> with SingleTickerProviderStateMixin, _OneShot<_DustFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3800);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _DustPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 6, top: 4, child: _DoButton(label: '바람 불기', done: finished, onTap: run)),
        ),
      );
}

class _DustPainter extends CustomPainter {
  _DustPainter(this.t, {required this.started});
  final double t;
  final bool started;

  /// 중국 북부 · 몽골 · 한반도(경도 92~136 · 위도 28~50).
  static final _g = MsGeoProj(_stageRect, lon0: 92, lon1: 136, lat0: 28, lat1: 50);

  @override
  void paint(Canvas c, Size s) {
    _seaStage(c, const Color(0xFFEAF2F8));
    final at = _korea(c, _g);
    // 고비 사막 · 내몽골 메마른 땅(대략)
    final desert = _g.path(const [(96.0, 40.5), (100.0, 43.6), (106.0, 45.2), (112.0, 45.0), (116.0, 43.4), (112.5, 41.2), (106.0, 40.4), (100.0, 39.2)])..close();
    c.drawPath(desert, _fill(const Color(0xFFEBD3A0)));
    c.drawPath(desert, _stroke(const Color(0xFFDDBE7E), 1.4));
    _text(c, '중국 · 몽골 사막 · 메마른 땅', at(106, 36.6), size: 12, color: _cDust, maxW: 200);
    _text(c, '봄: 녹은 땅이 메말라 부서져요', at(106, 34.6), size: 11, color: _soft, w: FontWeight.w700, maxW: 200);
    _text(c, '서해', at(123.6, 35.2), size: 11, color: _cRain);
    _text(c, '우리나라', at(132.6, 39.6), size: 11.5, color: _ink);
    // 위 왼쪽은 「바람 불기」 단추 자리
    _arrow(c, at(101, 46.6), at(126.5, 41.6), _cDust.withValues(alpha: .7), w: 3.4, head: 11);
    _text(c, '편서풍(서 → 동)', at(116, 47.6), size: 12, color: _cDust);
    // 먼지: 사막에서 떠올라 우리나라 쪽으로
    final rnd = math.Random(7);
    for (var i = 0; i < 28; i++) {
      final from = at(99 + rnd.nextDouble() * 14, 40.6 + rnd.nextDouble() * 3.4);
      final to = at(126.4 + rnd.nextDouble() * 2.6, 35.4 + rnd.nextDouble() * 3.2);
      final lift = started ? (t / .35).clamp(0.0, 1.0) : 0.0;
      final move = started ? ((t - .3) / .7).clamp(0.0, 1.0) : 0.0;
      final o = Offset.lerp(from, to, move)! + Offset(0, -lift * (24 + rnd.nextDouble() * 14) * (1 - move));
      c.drawCircle(o, 2.6, _fill(_cDust.withValues(alpha: .85)));
    }
    if (started) _text(c, '강한 바람에 떠올라요', at(113, 39.0), size: 11, color: _cDust);
    if (started && t >= 1) _pill(c, const Rect.fromLTWH(292, 6, 102, 28), _cDust, '우리나라 황사', solid: true, size: 12);
  }

  @override
  bool shouldRepaint(covariant _DustPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 우리나라 지진 · (심화) 판의 경계 ─────────────────────────

class _QuakePainter extends CustomPainter {
  _QuakePainter(this.mode);
  final String mode;

  @override
  void paint(Canvas c, Size s) {
    if (mode == 'plate') {
      _plate(c);
      return;
    }
    _seaStage(c);
    final at = _korea(c, MsGeoProj(_stageRect, lon0: 118.6, lon1: 137.0, lat0: 32.0, lat1: 43.4));
    void quake(Offset o, String label, Offset lp) {
      for (var k = 1; k <= 3; k++) {
        c.drawCircle(o, k * 4.0, _stroke(_cQuake.withValues(alpha: 1 - k * .25), 1.6));
      }
      c.drawCircle(o, 3.4, _fill(_cQuake));
      _text(c, label, lp, size: 12, color: _cQuake, maxW: 130);
    }
    // 경주(129.19, 35.77) · 포항(129.37, 36.11): 실제로 아주 가까워서 고리를 작게 그려요.
    quake(at(129.19, 35.77), '경주 2016 · 규모 5.8', const Offset(62, 196));
    quake(at(129.37, 36.11), '포항 2017 · 규모 5.4', const Offset(334, 150));
    c.drawLine(at(129.19, 35.77), const Offset(112, 196), _stroke(_cQuake.withValues(alpha: .5), 1.2));
    c.drawLine(at(129.37, 36.11), const Offset(278, 150), _stroke(_cQuake.withValues(alpha: .5), 1.2));
    // 동해 지진 해일
    for (var k = 0; k < 3; k++) {
      final y = 64.0 + k * 16;
      final p = Path()..moveTo(390, y);
      for (var i = 0; i < 4; i++) {
        p.relativeQuadraticBezierTo(-8, -6, -16, 0);
      }
      c.drawPath(p, _stroke(_cRain, 2));
    }
    _arrow(c, const Offset(330, 100), at(129.7, 37.3), _cRain, w: 2.6, head: 9);
    _text(c, '1983년 지진 해일\n→ 동해안', const Offset(330, 40), size: 11.5, color: _cRain, maxW: 140);
    // 화산
    void volcano(Offset o, String label, Offset lp) {
      c.drawPath(
          Path()
            ..moveTo(o.dx - 9, o.dy + 6)
            ..lineTo(o.dx, o.dy - 8)
            ..lineTo(o.dx + 9, o.dy + 6)
            ..close(),
          _fill(const Color(0xFF8D6E4A)));
      _text(c, label, lp, size: 11, color: _soft, maxW: 120);
    }
    volcano(at(128.08, 42.0), '백두산', at(128.08, 42.0) + const Offset(-50, 2));
    volcano(at(126.53, 33.36), '한라산', at(126.53, 33.36) + const Offset(-50, 2));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(22, 240, 356, 20), const Radius.circular(8)), _fill(Colors.white.withValues(alpha: .88)));
    _text(c, '판의 경계에서 떨어져 있지만 안전지대는 아니에요', const Offset(200, 250), size: 11, color: _soft, w: FontWeight.w700, maxW: 380);
  }

  void _plate(Canvas c) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 400, 260), const Radius.circular(10)), _fill(_cSea));
    _pill(c, const Rect.fromLTWH(8, 8, 96, 26), _acc, '심화과정', solid: true, size: 12);
    // 태평양 둘레 고리
    final ring = Rect.fromCenter(center: const Offset(250, 140), width: 230, height: 170);
    final m = (Path()..addOval(ring)).computeMetrics().first;
    for (var d = 0.0; d < m.length; d += 9) {
      final p = m.getTangentForOffset(d)!.position;
      c.drawCircle(p, 3, _fill(_cQuake.withValues(alpha: .85)));
    }
    _text(c, '태평양', const Offset(250, 140), size: 15, color: _cRain);
    _text(c, '환태평양 조산대 (불의 고리)', const Offset(250, 44), size: 12.5, color: _cQuake, maxW: 220);
    // 알프스-히말라야 띠
    for (var x = 10.0; x < 128; x += 9) {
      c.drawCircle(Offset(x, 150 + math.sin(x / 18) * 8), 2.6, _fill(const Color(0xFFD08A3A)));
    }
    _text(c, '알프스-히말라야 조산대', const Offset(66, 180), size: 11.5, color: const Color(0xFFB0702A), maxW: 120);
    _text(c, '판과 판이 부딪치거나 · 갈라지거나 · 스치는 경계', const Offset(200, 246), size: 11, color: _soft, w: FontWeight.w700, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant _QuakePainter o) => o.mode != mode;
}

// ───────────────────────── 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('자연재해와 인간 생활', Offset(200, 130), Offset(316, 110), 1),
    ('여름: 홍수 · 태풍 · 폭염', Offset(92, 72), Offset(226, 32), 1),
    ('겨울 · 봄: 한파 · 폭설 · 황사', Offset(308, 72), Offset(406, 32), 1),
    ('지진 · 지진 해일', Offset(92, 188), Offset(226, 188), 1),
    ('대비: 국가 · 지역 · 개인', Offset(308, 188), Offset(406, 188), 1),
    ('중1 우리나라 자연환경 · 계절풍', Offset(200, 26), Offset(72, 72), 0),
    ('중1 세계의 지형 · 화산', Offset(200, 234), Offset(72, 148), 0),
    ('도시 문제 · 중3 과학 재해', Offset(62, 130), Offset(566, 72), 2),
    ('고등 통합사회\n한국지리', Offset(338, 130), Offset(566, 148), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (0, 6), (1, 7), (4, 8)];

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
          ? Rect.fromCenter(center: at(i), width: kind == 1 ? 166 : 140, height: 50)
          : Rect.fromCenter(center: at(i), width: i == 0 ? 150 : (kind == 1 ? 150 : 116), height: kind == 2 ? 44 : 34);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(wide ? 22 : 17)), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(wide ? 22 : 17)), _stroke(col, 2));
      // 넓은 배치: 키운 이름표가 1.2배까지 넓어져도 상자 안에 들게 폭을 미리 줄여 둔다.
      _text(c, name, at(i), size: wide ? 13 : (i == 0 ? 12.5 : 11.5), color: i == 0 ? Colors.white : col, maxW: wide ? (r.width - 12) / 1.2 : r.width - 10);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}
