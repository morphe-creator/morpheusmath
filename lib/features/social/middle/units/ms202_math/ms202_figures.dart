/// 중사2-02 헌법과 국가 기관 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:soc_xxx:값 | 설명` 으로 부른다. [registerMidSocMs202Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(법률안이 국회 안을 옮겨 감 · 판결에 불복해 위 법원으로)은 짧은 애니메이션,
///   나머지(기관 짜임 · 정부 형태 · 민주주의 발전 · 표결 막대 · 연관관계)는 정지 그림(삽화)이다.
///   움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다.
/// - 직접 해 보기(법률안 보내기 · 재판 다시 청하기)는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다(질문은 호롱이 말에서).
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다(사람 대신 점 · 표 · 건물).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms202_devices.dart';

/// 사회② 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색).
final Color _acc = Color(midSocCourseAccent(2));

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _line = Color(0xFFD9CDB8);

/// 기관 색: 국회 · 정부 · 법원 · 헌법재판소.
const _cAssembly = Color(0xFF2F5D8A);
const _cGov = Color(0xFFA0521A);
const _cCourt = Color(0xFF2E7D32);
const _cConst = Color(0xFF6A4C93);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSocMs202FigureNames = [
  'soc_powers', 'soc_class', 'soc_demo', 'soc_law', 'soc_court', 'soc_gov', 'soc_vote', 'soc_links',
  'soc_chain', 'soc_contrast', 'soc_whatif',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs202Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('soc_powers', (c, f) => _Still(painter: _PowersPainter(_arg(f, 0, 'plain'))));
  ElemExternalFigures.register('soc_class', (c, f) => const _Still(painter: _ClassPainter()));
  ElemExternalFigures.register('soc_demo', (c, f) => _Still(painter: _DemoPainter(int.tryParse(_arg(f, 0, '3')) ?? 3)));
  ElemExternalFigures.register('soc_law', (c, f) => const _LawFigure());
  ElemExternalFigures.register('soc_court', (c, f) => const _CourtFigure());
  ElemExternalFigures.register('soc_gov', (c, f) => const _Still(painter: _GovPainter()));
  ElemExternalFigures.register('soc_vote', (c, f) => _Still(
        painter: _VotePainter(
          int.tryParse(_arg(f, 0, '300')) ?? 300,
          int.tryParse(_arg(f, 1, '240')) ?? 240,
          int.tryParse(_arg(f, 2, '160')) ?? 160,
        ),
      ));
  ElemExternalFigures.register('soc_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('soc_chain', (c, f) {
    final spec = ms202Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('soc-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('soc_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms202Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('soc_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms202WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 400 × 260 설계 칸을 비율 그대로 줄이거나 늘린다(폰 · 태블릿 같은 모양).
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
        key: ValueKey('soc-do-$label'),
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

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

/// 그림 안 글꼴: 앱에서는 null(앱 기본 글꼴 + 대체 글꼴). 시험 · 미리보기만 한글 글꼴 이름을 넣는다.
String? ms202FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms202FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

/// 기둥 있는 건물(관청) 그림. [r] 안에 꽉 차게.
void _building(Canvas c, Rect r, Color col, String name, {String? sub}) {
  final roof = Path()
    ..moveTo(r.left - 4, r.top + r.height * .32)
    ..lineTo(r.center.dx, r.top)
    ..lineTo(r.right + 4, r.top + r.height * .32)
    ..close();
  c.drawPath(roof, _fill(col));
  final body = Rect.fromLTRB(r.left, r.top + r.height * .32, r.right, r.bottom - 6);
  c.drawRect(body, _fill(Colors.white));
  c.drawRect(body, _stroke(col, 2));
  const cols = 4;
  for (var i = 0; i < cols; i++) {
    final x = body.left + body.width * (i + .5) / cols;
    c.drawLine(Offset(x, body.top + 4), Offset(x, body.bottom - 2), _stroke(col.withValues(alpha: .35), 5));
  }
  c.drawRect(Rect.fromLTRB(r.left - 4, r.bottom - 7, r.right + 4, r.bottom), _fill(col));
  _text(c, name, Offset(r.center.dx, r.bottom + 13), size: 15, color: col, maxW: r.width + 40);
  if (sub != null) _text(c, sub, Offset(r.center.dx, r.bottom + 31), size: 11.5, color: _soft, w: FontWeight.w700, maxW: r.width + 50);
}

void _pill(Canvas c, Rect r, Color col, String s, {bool solid = false, double size = 13}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, 2));
  _text(c, s, r.center, size: size, color: solid ? Colors.white : col, maxW: r.width - 6);
}

// ───────────────────────── 국가 기관 짜임 ─────────────────────────

class _PowersPainter extends CustomPainter {
  _PowersPainter(this.mode);
  final String mode;

  @override
  void paint(Canvas c, Size s) {
    switch (mode) {
      case 'assembly':
        _assembly(c);
      case 'gov':
        _gov(c);
      case 'court':
        _court(c);
      default:
        _three(c, checks: mode == 'checks');
    }
  }

  void _three(Canvas c, {required bool checks}) {
    final a = Rect.fromLTWH(30, 40, 90, 70), g = Rect.fromLTWH(155, 40, 90, 70), j = Rect.fromLTWH(280, 40, 90, 70);
    _building(c, a, _cAssembly, '국회', sub: checks ? null : '법을 만든다');
    _building(c, g, _cGov, '정부', sub: checks ? null : '법대로 집행한다');
    _building(c, j, _cCourt, '법원', sub: checks ? null : '법으로 판단한다');
    if (!checks) {
      _pill(c, const Rect.fromLTWH(120, 200, 160, 34), _cConst, '헌법재판소 · 헌법을 지킨다', size: 12.5);
      return;
    }
    // 견제 화살표
    _arrow(c, const Offset(122, 72), const Offset(152, 72), _cAssembly, w: 2.4);
    _text(c, '국정 감사', const Offset(137, 30), size: 10.5, color: _cAssembly);
    _arrow(c, const Offset(158, 96), const Offset(124, 96), _cGov, w: 2.4);
    _text(c, '거부권', const Offset(140, 110), size: 10.5, color: _cGov);
    _arrow(c, const Offset(278, 84), const Offset(248, 84), _cCourt, w: 2.4);
    _text(c, '명령 · 규칙 심사', const Offset(263, 30), size: 10.5, color: _cCourt, maxW: 90);
    final p = Path()
      ..moveTo(200, 168)
      ..quadraticBezierTo(270, 200, 320, 170);
    c.drawPath(p, _stroke(_cGov, 2.2));
    _arrow(c, const Offset(315, 173), const Offset(322, 168), _cGov, w: 2.2);
    _text(c, '대법원장 임명', const Offset(262, 168), size: 10.5, color: _cGov);
    _pill(c, const Rect.fromLTWH(80, 214, 240, 34), _cConst, '헌법재판소: 위헌 법률 · 탄핵 심판', size: 12);
    _arrow(c, const Offset(150, 214), const Offset(90, 176), _cConst, w: 2);
  }

  void _assembly(Canvas c) {
    // 국민(점 무리) → 선거 → 국회
    for (var i = 0; i < 18; i++) {
      final x = 30.0 + (i % 6) * 16, y = 95.0 + (i ~/ 6) * 18;
      c.drawCircle(Offset(x, y), 6, _fill(const Color(0xFF8D7B62)));
    }
    _text(c, '국민', const Offset(70, 160), size: 15);
    _arrow(c, const Offset(130, 115), const Offset(196, 115), _acc, w: 3);
    _text(c, '선거', const Offset(162, 98), size: 13, color: _acc);
    _building(c, const Rect.fromLTWH(220, 60, 140, 95), _cAssembly, '국회', sub: '지역구 · 비례 대표 · 임기 4년');
  }

  void _gov(Canvas c) {
    _pill(c, const Rect.fromLTWH(140, 14, 120, 36), _cGov, '대통령', solid: true, size: 15);
    _text(c, '국가 원수 · 행정부 수반', const Offset(200, 62), size: 11, color: _soft);
    _pill(c, const Rect.fromLTWH(30, 90, 110, 32), _cGov, '감사원');
    _pill(c, const Rect.fromLTWH(145, 90, 110, 32), _cGov, '국무총리');
    _pill(c, const Rect.fromLTWH(260, 90, 110, 32), _cGov, '국무 회의');
    c.drawLine(const Offset(200, 70), const Offset(200, 90), _stroke(_cGov, 2));
    c.drawLine(const Offset(85, 80), const Offset(315, 80), _stroke(_cGov, 2));
    c.drawLine(const Offset(85, 80), const Offset(85, 90), _stroke(_cGov, 2));
    c.drawLine(const Offset(315, 80), const Offset(315, 90), _stroke(_cGov, 2));
    c.drawLine(const Offset(200, 122), const Offset(200, 150), _stroke(_cGov, 2));
    const parts = ['교육부', '국방부', '보건 복지부', '외교부'];
    c.drawLine(const Offset(65, 150), const Offset(335, 150), _stroke(_cGov, 2));
    for (var i = 0; i < parts.length; i++) {
      final x = 20.0 + i * 92;
      c.drawLine(Offset(x + 45, 150), Offset(x + 45, 160), _stroke(_cGov, 2));
      _pill(c, Rect.fromLTWH(x, 160, 88, 30), _cGov, parts[i], size: 12);
    }
    _text(c, '행정 각부: 분야별로 법을 집행해요', const Offset(200, 214), size: 12, color: _soft, maxW: 360);
  }

  void _court(Canvas c) {
    // 계단 모양 법원 짜임
    const steps = [('지방 법원', 0), ('고등 법원', 1), ('대법원', 2)];
    for (final (name, i) in steps) {
      final r = Rect.fromLTWH(40.0 + i * 100, 170.0 - i * 50, 110, 40);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _fill(i == 2 ? _cCourt : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _stroke(_cCourt, 2));
      _text(c, name, r.center, size: 14, color: i == 2 ? Colors.white : _cCourt);
    }
    _text(c, '최고 법원', const Offset(295, 54), size: 12, color: _cCourt);
    _pill(c, const Rect.fromLTWH(40, 222, 100, 28), _cCourt, '가정 법원', size: 12);
    _pill(c, const Rect.fromLTWH(150, 222, 100, 28), _cCourt, '행정 법원', size: 12);
    _text(c, '전문 법원', const Offset(300, 236), size: 12, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _PowersPainter o) => o.mode != mode;
}

// ───────────────────────── 교실: 반 티셔츠 색 정하기 ─────────────────────────

class _ClassPainter extends CustomPainter {
  const _ClassPainter();
  @override
  void paint(Canvas c, Size s) {
    final board = RRect.fromRectAndRadius(const Rect.fromLTWH(40, 20, 320, 150), const Radius.circular(10));
    c.drawRRect(board, _fill(const Color(0xFF2F4F3A)));
    c.drawRRect(board, _stroke(const Color(0xFF8D6E4A), 6));
    _text(c, '반 티셔츠 색은?', const Offset(200, 44), size: 16, color: Colors.white);
    void shirt(Offset o, Color col) {
      final p = Path()
        ..moveTo(o.dx - 30, o.dy - 22)
        ..lineTo(o.dx - 12, o.dy - 30)
        ..lineTo(o.dx + 12, o.dy - 30)
        ..lineTo(o.dx + 30, o.dy - 22)
        ..lineTo(o.dx + 24, o.dy - 8)
        ..lineTo(o.dx + 16, o.dy - 12)
        ..lineTo(o.dx + 16, o.dy + 28)
        ..lineTo(o.dx - 16, o.dy + 28)
        ..lineTo(o.dx - 16, o.dy - 12)
        ..lineTo(o.dx - 24, o.dy - 8)
        ..close();
      c.drawPath(p, _fill(col));
    }
    shirt(const Offset(130, 105), const Color(0xFF3D7BD9));
    shirt(const Offset(270, 105), const Color(0xFFF2C230));
    _text(c, '파랑  正正正', const Offset(130, 152), size: 13, color: Colors.white);
    _text(c, '노랑  正正丅', const Offset(270, 152), size: 13, color: Colors.white);
    // 책상 줄
    for (var i = 0; i < 5; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(40.0 + i * 66, 196, 56, 22), const Radius.circular(4)), _fill(const Color(0xFFC9A77C)));
      c.drawCircle(Offset(68.0 + i * 66, 236), 8, _fill(const Color(0xFF8D7B62)));
    }
    _text(c, '생각이 다를 때 → 의견을 모아 함께 정해요', const Offset(200, 254), size: 11.5, color: _soft, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant _ClassPainter o) => false;
}

// ───────────────────────── 민주주의 발전(세 칸) ─────────────────────────

class _DemoPainter extends CustomPainter {
  _DemoPainter(this.shown);
  final int shown;

  static const _cols = [
    ('고대 아테네', '직접 민주주의', '시민이 광장에\n모여 직접', .25),
    ('근대 시민 혁명 뒤', '대의 민주주의', '재산 있는 남성만 투표', .45),
    ('오늘날', '보통 선거', '일정 나이면 누구나 한 표', 1.0),
  ];

  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < _cols.length; i++) {
      final (era, kind, desc, share) = _cols[i];
      final on = i < shown;
      final focus = i == shown - 1;
      final r = Rect.fromLTWH(10.0 + i * 130, 16, 120, 228);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(14)), _fill(on ? (focus ? _acc.withValues(alpha: .12) : _paper) : const Color(0xFFF1ECE2)));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(14)), _stroke(on ? _acc : _line, focus ? 2.6 : 1.4));
      if (!on) {
        _text(c, '?', r.center, size: 34, color: _line);
        continue;
      }
      _text(c, era, Offset(r.center.dx, r.top + 20), size: 13, color: _soft);
      _text(c, kind, Offset(r.center.dx, r.top + 44), size: 14.5, color: _acc, maxW: 112);
      // 투표할 수 있는 사람(점 20개 중 몇 개)
      final n = (20 * share).round();
      for (var k = 0; k < 20; k++) {
        final x = r.left + 18 + (k % 5) * 21.0, y = r.top + 78 + (k ~/ 5) * 22.0;
        c.drawCircle(Offset(x, y), 7, _fill(k < n ? _acc : const Color(0xFFD8D0C2)));
      }
      _text(c, '투표할 수 있는 사람', Offset(r.center.dx, r.top + 176), size: 10.5, color: _soft, maxW: 112);
      _text(c, desc, Offset(r.center.dx, r.top + 204), size: 11.5, color: _ink, maxW: 110);
      if (i > 0) _arrow(c, Offset(r.left - 12, 130), Offset(r.left - 2, 130), on ? _acc : _line, w: 2.4, head: 6);
    }
  }

  @override
  bool shouldRepaint(covariant _DemoPainter o) => o.shown != shown;
}

// ───────────────────────── 입법 과정(움직임) ─────────────────────────

class _LawFigure extends StatefulWidget {
  const _LawFigure();
  @override
  State<_LawFigure> createState() => _LawFigureState();
}

class _LawFigureState extends State<_LawFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  bool _sent = false;

  void _go() {
    if (_sent) {
      setState(() => _sent = false);
      _c.value = 0;
      return;
    }
    setState(() => _sent = true);
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _stage(
          _LawPainter(Curves.easeInOut.transform(_c.value), sent: _sent),
          overlay: Positioned(left: 0, right: 0, bottom: 4, child: Center(child: _DoButton(label: '법률안 보내기', done: _sent && _c.value >= 1, onTap: _go))),
        ),
      );
}

class _LawPainter extends CustomPainter {
  _LawPainter(this.t, {required this.sent});
  final double t;
  final bool sent;

  static const _stations = [('발의', '의원 10명↑ · 정부'), ('상임 위원회', '분야별 심사'), ('본회의', '과반 출석 · 과반 찬성'), ('공포', '대통령 · 15일 안')];

  @override
  void paint(Canvas c, Size s) {
    const y = 96.0;
    final xs = [50.0, 150.0, 250.0, 350.0];
    c.drawLine(Offset(xs.first, y), Offset(xs.last, y), _stroke(_line, 6));
    final reached = sent ? (t * 3).floor().clamp(0, 3) + (t >= 1 ? 1 : 0) : 0;
    for (var i = 0; i < 4; i++) {
      final done = sent && i <= (t * 3 + .02).floor();
      final col = i == 3 ? _cGov : _cAssembly;
      c.drawCircle(Offset(xs[i], y), 26, _fill(done ? col : Colors.white));
      c.drawCircle(Offset(xs[i], y), 26, _stroke(col, 2.4));
      _text(c, '${i + 1}', Offset(xs[i], y), size: 18, color: done ? Colors.white : col);
      _text(c, _stations[i].$1, Offset(xs[i], y + 44), size: 13.5, color: col, maxW: 96);
      _text(c, _stations[i].$2, Offset(xs[i], y + 64), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 96);
    }
    _text(c, '국회 안', const Offset(150, 30), size: 12, color: _cAssembly);
    c.drawLine(const Offset(30, 42), const Offset(290, 42), _stroke(_cAssembly.withValues(alpha: .4), 1.6));
    _text(c, '정부', const Offset(388, 62), size: 12, color: _cGov);
    // 법률안 서류
    final x = sent ? xs.first + (xs.last - xs.first) * t : xs.first;
    final doc = Rect.fromCenter(center: Offset(x, y - 46), width: 34, height: 40);
    c.drawRRect(RRect.fromRectAndRadius(doc, const Radius.circular(4)), _fill(Colors.white));
    c.drawRRect(RRect.fromRectAndRadius(doc, const Radius.circular(4)), _stroke(_ink, 1.6));
    for (var k = 0; k < 3; k++) {
      c.drawLine(Offset(doc.left + 6, doc.top + 10 + k * 8.0), Offset(doc.right - 6, doc.top + 10 + k * 8.0), _stroke(_soft, 1.4));
    }
    if (sent && t >= 1) {
      c.drawCircle(Offset(doc.right - 2, doc.top + 4), 9, _fill(_cCourt));
      _text(c, '법', Offset(doc.right - 2, doc.top + 4), size: 10, color: Colors.white);
    }
    if (reached == 0 && !sent) _text(c, '법률안이 아직 출발 전이에요', const Offset(200, 190), size: 12, color: _soft, maxW: 300);
  }

  @override
  bool shouldRepaint(covariant _LawPainter o) => o.t != t || o.sent != sent;
}

// ───────────────────────── 3심제(단추로 한 칸씩 올라감) ─────────────────────────

class _CourtFigure extends StatefulWidget {
  const _CourtFigure();
  @override
  State<_CourtFigure> createState() => _CourtFigureState();
}

class _CourtFigureState extends State<_CourtFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  int _level = 0;

  void _up() {
    if (_level >= 2) {
      setState(() => _level = 0);
      _c.value = 1;
      return;
    }
    setState(() => _level++);
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void initState() {
    super.initState();
    _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _stage(
          _CourtPainter(_level, Curves.easeOut.transform(_c.value)),
          overlay: Positioned(left: 8, top: 6, child: _DoButton(label: '재판 다시 청하기', done: _level >= 2, onTap: _up)),
        ),
      );
}

class _CourtPainter extends CustomPainter {
  _CourtPainter(this.level, this.t);
  final int level;
  final double t;

  static const _names = ['1심 · 지방 법원', '2심 · 고등 법원', '3심 · 대법원'];
  static const _moves = ['항소', '상고'];

  Rect _r(int i) => Rect.fromLTWH(30.0 + i * 120, 168.0 - i * 62, 120, 44);

  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < 3; i++) {
      final r = _r(i);
      final on = i <= level;
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _fill(on ? _cCourt.withValues(alpha: i == level ? .9 : .18) : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _stroke(_cCourt, 2));
      _text(c, _names[i], r.center, size: 13, color: i == level ? Colors.white : _cCourt, maxW: 116);
      if (i > 0) {
        final a = Offset(_r(i - 1).right - 20, _r(i - 1).top - 2), b = Offset(r.left + 14, r.bottom + 2);
        _arrow(c, a, b, i <= level ? _cCourt : _line, w: 2.4, head: 7);
        _text(c, _moves[i - 1], Offset((a.dx + b.dx) / 2 - 22, (a.dy + b.dy) / 2 - 4), size: 12.5, color: i <= level ? _cCourt : _soft);
      }
    }
    // 사건 서류(지금 칸 위로 올라감)
    final from = _r((level - 1).clamp(0, 2)).topCenter, to = _r(level).topCenter;
    final p = Offset.lerp(level == 0 ? to : from, to, t)! + const Offset(0, -16);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 26, height: 30), const Radius.circular(3)), _fill(Colors.white));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 26, height: 30), const Radius.circular(3)), _stroke(_ink, 1.4));
    _text(c, '사건', p, size: 9.5, color: _ink);
    _text(c, '잘못된 판결을 바로잡을 기회', const Offset(300, 236), size: 11.5, color: _soft, maxW: 190);
  }

  @override
  bool shouldRepaint(covariant _CourtPainter o) => o.level != level || o.t != t;
}

// ───────────────────────── 정부 형태(두 그림) ─────────────────────────

class _GovPainter extends CustomPainter {
  const _GovPainter();
  @override
  void paint(Canvas c, Size s) {
    void people(Offset o) {
      for (var i = 0; i < 7; i++) {
        c.drawCircle(o + Offset((i - 3) * 13.0, 0), 5.5, _fill(const Color(0xFF8D7B62)));
      }
      _text(c, '국민', o + const Offset(0, 16), size: 12);
    }

    // 대통령제
    _text(c, '대통령제', const Offset(100, 16), size: 15, color: _acc);
    people(const Offset(100, 210));
    _pill(c, const Rect.fromLTWH(14, 70, 76, 34), _cAssembly, '의회', size: 13);
    _pill(c, const Rect.fromLTWH(110, 70, 76, 34), _cGov, '대통령', size: 13);
    _arrow(c, const Offset(80, 200), const Offset(55, 108), _soft, w: 2);
    _arrow(c, const Offset(120, 200), const Offset(146, 108), _soft, w: 2);
    _text(c, '따로 선거', const Offset(100, 158), size: 11, color: _soft);
    c.drawLine(const Offset(100, 58), const Offset(100, 116), _stroke(_ink, 2.4));
    _text(c, '엄격한 분립', const Offset(100, 46), size: 11, color: _ink);
    c.drawLine(const Offset(200, 30), const Offset(200, 240), _stroke(_line, 1.6));
    // 의원 내각제
    _text(c, '의원 내각제', const Offset(300, 16), size: 15, color: _acc);
    people(const Offset(300, 210));
    _pill(c, const Rect.fromLTWH(250, 120, 100, 34), _cAssembly, '의회', size: 13);
    _pill(c, const Rect.fromLTWH(232, 44, 136, 34), _cGov, '내각 · 총리', size: 13);
    _arrow(c, const Offset(300, 198), const Offset(300, 158), _soft, w: 2);
    _text(c, '선거', const Offset(322, 180), size: 11, color: _soft);
    _arrow(c, const Offset(284, 118), const Offset(284, 82), _cAssembly, w: 2);
    _arrow(c, const Offset(316, 82), const Offset(316, 118), _cGov, w: 2);
    _text(c, '다수당이\n구성 · 불신임', const Offset(244, 100), size: 9.5, color: _cAssembly, maxW: 70);
    _text(c, '의회\n해산', const Offset(345, 100), size: 9.5, color: _cGov, maxW: 50);
  }

  @override
  bool shouldRepaint(covariant _GovPainter o) => false;
}

// ───────────────────────── 재의결 표결 막대 ─────────────────────────

class _VotePainter extends CustomPainter {
  _VotePainter(this.total, this.present, this.yes);
  final int total, present, yes;

  @override
  void paint(Canvas c, Size s) {
    const left = 96.0, w = 280.0;
    double x(int n) => left + w * n / total;
    void bar(double y, int n, Color col, String name, String value) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, y, w, 26), const Radius.circular(6)), _fill(const Color(0xFFEDE5D6)));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, y, x(n) - left, 26), const Radius.circular(6)), _fill(col));
      _text(c, name, Offset(50, y + 13), size: 13, color: _ink, maxW: 90);
      _text(c, value, Offset(x(n) - 4, y + 13), size: 12, color: Colors.white, center: false, maxW: 80);
    }

    bar(28, total, _soft, '재적', '');
    _text(c, '$total명', Offset(left + w - 30, 41), size: 12, color: Colors.white);
    bar(92, present, _cAssembly, '출석', '');
    _text(c, '$present명', Offset(x(present) - 24, 105), size: 12, color: Colors.white);
    final half = total ~/ 2 + 1;
    c.drawLine(Offset(x(half), 84), Offset(x(half), 126), _stroke(_ink, 2));
    _text(c, '과반수 $half명', Offset(x(half), 136), size: 11, color: _ink);
    bar(160, yes, present >= half && yes * 3 >= present * 2 ? _cCourt : const Color(0xFFB4541C), '찬성', '');
    _text(c, '$yes명', Offset(x(yes) - 24, 173), size: 12, color: Colors.white);
    final need = (present * 2 / 3).ceil();
    c.drawLine(Offset(x(need), 152), Offset(x(need), 194), _stroke(_ink, 2));
    _text(c, '출석의 3분의 2 = ?', Offset(x(need), 206), size: 11, color: _ink, maxW: 130);
    _text(c, '선 두 개를 모두 넘어야 법률로 확정', const Offset(220, 244), size: 12, color: _soft, maxW: 360);
  }

  @override
  bool shouldRepaint(covariant _VotePainter o) => o.total != total || o.present != present || o.yes != yes;
}

// ───────────────────────── 연관관계(칸 · 선이 쪽마다 늘어남) ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('헌법과 국가 기관', Offset(200, 130), Offset(316, 110), 1),
    ('국회 · 입법', Offset(80, 70), Offset(406, 32), 1),
    ('대통령 · 행정부', Offset(320, 70), Offset(226, 32), 1),
    ('법원 · 3심제', Offset(80, 190), Offset(406, 188), 1),
    ('헌법재판소', Offset(320, 190), Offset(226, 188), 1),
    ('중2 인권과 헌법', Offset(200, 28), Offset(72, 72), 0),
    ('민주주의 · 권력 분립', Offset(200, 232), Offset(72, 148), 0),
    ('정치 과정 · 선거', Offset(64, 130), Offset(566, 72), 2),
    ('일상생활과 법\n고등 정법', Offset(336, 130), Offset(566, 148), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (0, 6), (1, 7), (3, 8)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (var i = 0; i < links.length; i++) {
      final (a, b) = links[i];
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .5), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final r = wide
          ? Rect.fromCenter(center: at(i), width: kind == 1 ? 166 : 140, height: kind == 2 ? 54 : 50)
          : Rect.fromCenter(center: at(i), width: i == 0 ? 132 : (kind == 1 ? 112 : 124), height: 34);
      final rad = Radius.circular(wide ? 22 : 17);
      c.drawRRect(RRect.fromRectAndRadius(r, rad), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, rad), _stroke(col, 2));
      // 넓은 배치: 키운 이름표가 1.2배까지 넓어져도 상자 안에 들게 폭을 미리 줄여 둔다.
      _text(c, name, at(i), size: wide ? 13 : (i == 0 ? 13.5 : 12), color: i == 0 ? Colors.white : col, maxW: wide ? (r.width - 12) / 1.2 : r.width - 8);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}
