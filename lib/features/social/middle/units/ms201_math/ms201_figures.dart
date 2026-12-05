/// 중사2-01 인권과 헌법 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:hr_xxx:값 | 설명` 으로 부른다. [registerMidSocMs201Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(시대를 따라 인권이 넓어지는 연표 · 근로자가 모일수록 저울이 수평이 되는 단결)은 짧은 애니메이션,
///   나머지(교실 속 인권 침해 · 기본권 다섯 가지 · 제한의 네 조건 · 구제 기관 · 근로 계약서 · 연관관계)는 정지 그림(삽화)이다.
///   움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다.
/// - 직접 해 보기(인권 넓히기 · 함께 모이기)는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다(사람 대신 점 · 문서 · 저울).
/// - 공용 그림판 [ElemFigureStage] 로 그려, 작은 화면에서도 이름표가 최소 크기 아래로 줄지 않는다.
///   연관 지도는 [ElemFigureStageAdaptive] 로 낮고 넓은 칸(가로 폰 · 큰 글씨)에서 넓은 배치를 쓴다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms201_devices.dart';

/// 사회② 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색, #2F5D8A).
final Color _acc = Color(midSocCourseAccent(2));

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _line = Color(0xFFD9CDB8);

const _cFree = Color(0xFF2F6DB5);
const _cEqual = Color(0xFF7A4FB0);
const _cVote = Color(0xFF2E8B6E);
const _cSocial = Color(0xFFC0702A);
const _cClaim = Color(0xFFB5432E);
const _cCompany = Color(0xFF5A6B7D);
const _cWorker = Color(0xFFC0562B);
const _cOk = Color(0xFF2E7D4F);

/// 기본권 다섯 가지(이름, 국가에 바라는 것, 색).
const ms201Rights = <(String, String, Color)>[
  ('자유권', '간섭하지 마', _cFree), // 11:21 「말아 / 줘」가 세 줄로 갈라지던 것 → 2차시 규칙 말(간섭하지 마)과 같게
  ('평등권', '똑같이 대해 줘', _cEqual),
  ('참정권', '나도 참여할게', _cVote),
  ('사회권', '도와줘', _cSocial),
  ('청구권', '지켜 줘', _cClaim),
];

/// 인권 보장의 역사(해, 문서, 이때 더해진 권리 — 빈칸이면 앞과 같음).
const ms201Timeline = <(String, String, String)>[
  ('1689년', '영국 권리 장전', '자유권'),
  ('1776년', '미국 독립 선언', ''),
  ('1789년', '프랑스 인권 선언', '평등권'),
  ('1919년', '바이마르 헌법', '사회권'),
  ('1948년', '세계 인권 선언', '모든 사람'),
];

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSocMs201FigureNames = [
  'hr_cases', 'hr_timeline', 'hr_rights5', 'hr_limit', 'hr_remedy', 'hr_union', 'hr_contract', 'hr_links',
  'hr_chain', 'hr_contrast', 'hr_whatif',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs201Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('hr_cases', (c, f) => const _Still(painter: _CasesPainter()));
  ElemExternalFigures.register('hr_timeline', (c, f) => const _TimelineFigure());
  ElemExternalFigures.register('hr_rights5', (c, f) => const _Still(painter: _Rights5Painter()));
  ElemExternalFigures.register('hr_limit', (c, f) => _Still(painter: _LimitPainter(int.tryParse(_arg(f, 0, '4')) ?? 4)));
  ElemExternalFigures.register('hr_remedy', (c, f) => const _Still(painter: _RemedyPainter()));
  ElemExternalFigures.register('hr_union', (c, f) => const _UnionFigure());
  ElemExternalFigures.register('hr_contract', (c, f) => const _Still(painter: _ContractPainter()));
  ElemExternalFigures.register('hr_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('hr_chain', (c, f) {
    final spec = ms201Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('hr-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('hr_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms201Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('hr_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms201WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('hr-do-$label'),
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
String? ms201FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms201FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

// ───────────────────────── 우리 곁의 인권 침해(삽화) ─────────────────────────

class _CasesPainter extends CustomPainter {
  const _CasesPainter();

  @override
  void paint(Canvas c, Size s) {
    const cards = <(String, String, String)>[
      ('교실', '허락 없이\n일기장 읽기', '사생활의 비밀'),
      ('단체 대화방', '외모 놀리는\n사진 돌리기', '명예 · 인격'),
      ('모둠 활동', '말이 서툴다고\n모둠에서 빼기', '차별받지 않기'),
    ];
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(8 + i * 131.0, 14, 122, 232);
      _box(c, r, _line, radius: 12);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width, 30), const Radius.circular(12)), _fill(_acc.withValues(alpha: .12)));
      _text(c, cards[i].$1, Offset(r.center.dx, r.top + 15), size: 13, color: _acc);
      final mid = Offset(r.center.dx, r.top + 92);
      switch (i) {
        case 0: // 가방과 펼친 일기장
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: mid.translate(-18, 6), width: 40, height: 46), const Radius.circular(8)), _fill(const Color(0xFF8C6A4A)));
          c.drawRect(Rect.fromCenter(center: mid.translate(22, 0), width: 40, height: 30), _fill(Colors.white));
          c.drawRect(Rect.fromCenter(center: mid.translate(22, 0), width: 40, height: 30), _stroke(_soft, 1.4));
          c.drawLine(mid.translate(22, -15), mid.translate(22, 15), _stroke(_soft, 1));
          for (var k = 0; k < 3; k++) {
            c.drawLine(mid.translate(5, -7.0 + k * 7), mid.translate(18, -7.0 + k * 7), _stroke(_line, 1.4));
          }
          _arrow(c, mid.translate(-40, -38), mid.translate(10, -12), _cClaim, w: 2.2, head: 7);
        case 1: // 휴대 전화 + 말풍선
          final ph = Rect.fromCenter(center: mid, width: 50, height: 82);
          c.drawRRect(RRect.fromRectAndRadius(ph, const Radius.circular(9)), _fill(const Color(0xFF3F4A55)));
          c.drawRect(ph.deflate(5), _fill(Colors.white));
          for (var k = 0; k < 3; k++) {
            final b = Rect.fromLTWH(ph.left + 9 + (k.isOdd ? 8 : 0), ph.top + 12 + k * 20.0, 24, 13);
            c.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(6)), _fill(k == 1 ? _cClaim.withValues(alpha: .8) : _line));
          }
        default: // 모둠 셋 + 떨어진 한 사람
          for (var k = 0; k < 3; k++) {
            _person(c, mid.translate(-28 + k * 18.0, -4), _soft, s: 1.3);
          }
          _person(c, mid.translate(38, 18), _cWorker, s: 1.3);
          c.drawLine(mid.translate(24, -20), mid.translate(24, 30), _stroke(_cClaim, 2)..strokeCap = StrokeCap.butt);
      }
      _text(c, cards[i].$2, Offset(r.center.dx, r.top + 160), size: 12, color: _ink, maxW: r.width - 10);
      _pill(c, Rect.fromLTWH(r.left + 6, r.top + 190, r.width - 12, 30), _cClaim, cards[i].$3, size: 11.5);
    }
  }

  @override
  bool shouldRepaint(covariant _CasesPainter o) => false;
}

// ───────────────────────── 인권 넓히기(연표, 움직임) ─────────────────────────

class _TimelineFigure extends StatefulWidget {
  const _TimelineFigure();
  @override
  State<_TimelineFigure> createState() => _TimelineFigureState();
}

class _TimelineFigureState extends State<_TimelineFigure> with SingleTickerProviderStateMixin, _OneShot<_TimelineFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 5000);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _TimelinePainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '인권 넓히기', done: finished, onTap: run))),
        ),
      );
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter(this.t, {required this.started});
  final double t;
  final bool started;

  static const _xs = [44.0, 120.0, 196.0, 280.0, 358.0];

  @override
  void paint(Canvas c, Size s) {
    // 위쪽 56칸은 단추 자리. 축 · 점 · 문서 이름표 · 아래 권리 띠.
    const y = 118.0;
    c.drawLine(const Offset(16, y), const Offset(386, y), _stroke(_line, 3));
    _arrow(c, const Offset(370, y), const Offset(392, y), _line, w: 3, head: 8);
    final shown = started ? (t * 5.2).floor().clamp(0, 5) : 0;
    for (var i = 0; i < 5; i++) {
      final on = i < shown;
      final x = _xs[i];
      c.drawCircle(Offset(x, y), on ? 7 : 5, _fill(on ? _acc : _line));
      _text(c, on ? ms201Timeline[i].$1 : '?', Offset(x, y - 22), size: 12.5, color: on ? _acc : _soft);
      // 나라 이름과 문서 이름을 두 줄로 나눠 낱말이 쪼개지지 않게 한다.
      if (on) _text(c, ms201Timeline[i].$2.replaceFirst(' ', '\n'), Offset(x, y + 30), size: 11.5, color: _ink, maxW: 74);
    }
    // 권리 띠: 문서가 나올 때마다 더해진다.
    _text(c, '누리는 인권', const Offset(44, 196), size: 11, color: _soft, w: FontWeight.w700, maxW: 76);
    const add = <(String, int, Color)>[('자유권', 1, _cFree), ('평등권', 3, _cEqual), ('사회권', 4, _cSocial), ('모든 사람', 5, _cVote)];
    for (var k = 0; k < add.length; k++) {
      final (name, at, col) = add[k];
      final r = Rect.fromLTWH(88 + k * 76.0, 182, 70, 28);
      if (shown >= at) {
        _pill(c, r, col, name, solid: true, size: 12);
      } else {
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(14)), _stroke(_line, 1.4));
      }
    }
    if (shown >= 5) _text(c, '시대가 바뀌며 인권이 점점 넓어졌어요', const Offset(220, 236), size: 12, color: _acc, maxW: 300);
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 기본권 다섯 가지(삽화) ─────────────────────────

class _Rights5Painter extends CustomPainter {
  const _Rights5Painter();

  @override
  void paint(Canvas c, Size s) {
    final state = Rect.fromCenter(center: const Offset(200, 30), width: 120, height: 36);
    _box(c, state, _ink, solid: true, radius: 18);
    _text(c, '국가에 바라는 것', state.center, size: 12.5, color: Colors.white, maxW: 112);
    for (var i = 0; i < 5; i++) {
      final (name, ask, col) = ms201Rights[i];
      final r = Rect.fromLTWH(6 + i * 78.4, 92, 72, 156);
      _arrow(c, Offset(r.center.dx, r.top - 2), Offset(state.center.dx + (r.center.dx - 200) * .35, state.bottom + 4), col.withValues(alpha: .6), w: 2, head: 7);
      _box(c, r, col, radius: 12);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width, 32), const Radius.circular(12)), _fill(col));
      _text(c, name, Offset(r.center.dx, r.top + 16), size: 13, color: Colors.white, maxW: r.width - 6);
      final ic = Offset(r.center.dx, r.top + 70);
      switch (i) {
        case 0: // 막는 손: 금지 표시
          c.drawCircle(ic, 16, _stroke(col, 3));
          c.drawLine(ic.translate(-11, 11), ic.translate(11, -11), _stroke(col, 3));
        case 1: // 같음표
          c.drawLine(ic.translate(-14, -6), ic.translate(14, -6), _stroke(col, 4));
          c.drawLine(ic.translate(-14, 6), ic.translate(14, 6), _stroke(col, 4));
        case 2: // 투표함
          c.drawRect(Rect.fromCenter(center: ic.translate(0, 6), width: 34, height: 24), _fill(col.withValues(alpha: .2)));
          c.drawRect(Rect.fromCenter(center: ic.translate(0, 6), width: 34, height: 24), _stroke(col, 2));
          c.drawRect(Rect.fromCenter(center: ic.translate(0, -10), width: 16, height: 14), _fill(Colors.white));
          c.drawRect(Rect.fromCenter(center: ic.translate(0, -10), width: 16, height: 14), _stroke(col, 1.6));
        case 3: // 집 + 받침 손
          final p = Path()
            ..moveTo(ic.dx - 15, ic.dy - 2)
            ..lineTo(ic.dx, ic.dy - 16)
            ..lineTo(ic.dx + 15, ic.dy - 2)
            ..close();
          c.drawPath(p, _fill(col));
          c.drawRect(Rect.fromLTWH(ic.dx - 11, ic.dy - 2, 22, 14), _fill(col.withValues(alpha: .35)));
          c.drawArc(Rect.fromCenter(center: ic.translate(0, 12), width: 40, height: 18), 0, math.pi, false, _stroke(col, 3));
        default: // 방패
          final p = Path()
            ..moveTo(ic.dx, ic.dy - 17)
            ..lineTo(ic.dx + 14, ic.dy - 11)
            ..quadraticBezierTo(ic.dx + 13, ic.dy + 9, ic.dx, ic.dy + 17)
            ..quadraticBezierTo(ic.dx - 13, ic.dy + 9, ic.dx - 14, ic.dy - 11)
            ..close();
          c.drawPath(p, _fill(col.withValues(alpha: .25)));
          c.drawPath(p, _stroke(col, 2.2));
          _check(c, ic.translate(0, 1), col, s: 6);
      }
      // 띄어쓰기에서만 줄을 나눠 「간섭하지 / 마」처럼 낱말이 쪼개지지 않게 한다.
      _text(c, ask.length > 4 ? ask.replaceFirst(' ', '\n') : ask, Offset(r.center.dx, r.top + 124), size: 12, color: col, maxW: r.width - 4);
    }
  }

  @override
  bool shouldRepaint(covariant _Rights5Painter o) => false;
}

// ───────────────────────── 기본권 제한의 네 조건(삽화) ─────────────────────────

class _LimitPainter extends CustomPainter {
  const _LimitPainter(this.revealed);
  final int revealed;

  static const gates = <(String, String)>[
    ('① 목적', '국가 안전 보장 · 질서 유지 · 공공복리'),
    ('② 방법', '국회가 만든\n법률로'),
    ('③ 정도', '꼭 필요한\n만큼만'),
    ('④ 한계', '본질은 건드리지 않기'),
  ];

  @override
  void paint(Canvas c, Size s) {
    _text(c, '헌법 제37조 제2항', const Offset(200, 18), size: 13.5, color: _acc);
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(8 + i * 98.0, 40, 90, 138);
      final on = i < revealed;
      _box(c, r, on ? _acc : _line, radius: 12);
      if (on) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width, 32), const Radius.circular(12)), _fill(_acc));
        _text(c, gates[i].$1, Offset(r.center.dx, r.top + 16), size: 13, color: Colors.white, maxW: r.width - 6);
        _text(c, gates[i].$2, Offset(r.center.dx, r.top + 84), size: 12, color: _ink, maxW: r.width - 10);
      } else {
        _text(c, '?', r.center, size: 20, color: _soft);
      }
    }
    _arrow(c, const Offset(14, 204), const Offset(250, 204), revealed >= 4 ? _cOk : _line, w: 3, head: 9);
    final res = Rect.fromLTWH(256, 188, 138, 32);
    if (revealed >= 4) {
      _pill(c, res, _cOk, '헌법에 맞는 제한', solid: true, size: 12.5);
      _text(c, '하나라도 무너지면 위헌이에요', const Offset(200, 240), size: 12, color: _cClaim, maxW: 300);
    } else {
      c.drawRRect(RRect.fromRectAndRadius(res, const Radius.circular(16)), _stroke(_line, 1.4));
    }
  }

  @override
  bool shouldRepaint(covariant _LimitPainter o) => o.revealed != revealed;
}

// ───────────────────────── 구제 기관 찾기(삽화) ─────────────────────────

class _RemedyPainter extends CustomPainter {
  const _RemedyPainter();

  static const rows = <(String, List<(String, String)>)>[
    ('개인 · 회사', [('법원', '재판'), ('국가인권위원회', '차별 조사 · 권고')]),
    ('행정 기관', [('국민권익위원회', '고충 민원'), ('법원', '행정 재판')]),
    ('국가 권력', [('헌법재판소', '헌법 소원 심판'), ('국가인권위원회', '인권 침해 조사')]),
  ];

  @override
  void paint(Canvas c, Size s) {
    _text(c, '누가 침해했나?', const Offset(60, 16), size: 12.5, color: _soft, w: FontWeight.w700, maxW: 110);
    _text(c, '찾아갈 곳', const Offset(270, 16), size: 12.5, color: _soft, w: FontWeight.w700, maxW: 110);
    for (var i = 0; i < 3; i++) {
      final y = 62.0 + i * 74;
      final who = Rect.fromCenter(center: Offset(60, y), width: 104, height: 40);
      _pill(c, who, _cClaim, rows[i].$1, size: 12.5);
      for (var k = 0; k < 2; k++) {
        final r = Rect.fromLTWH(150 + k * 126.0, y - 28, 118, 56);
        _arrow(c, Offset(who.right + 2, y), Offset(r.left - 2, y + (k == 0 ? 0 : 0)), _acc.withValues(alpha: k == 0 ? .8 : .35), w: k == 0 ? 2.4 : 1.6, head: 7);
        _box(c, r, _acc, solid: k == 0, radius: 10);
        _text(c, rows[i].$2[k].$1, Offset(r.center.dx, r.top + 18), size: 12, color: k == 0 ? Colors.white : _acc, maxW: r.width - 8);
        _text(c, rows[i].$2[k].$2, Offset(r.center.dx, r.top + 40), size: 10.5, color: k == 0 ? Colors.white : _soft, w: FontWeight.w700, maxW: r.width - 8);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RemedyPainter o) => false;
}

// ───────────────────────── 함께 모이기(단결, 움직임) ─────────────────────────

class _UnionFigure extends StatefulWidget {
  const _UnionFigure();
  @override
  State<_UnionFigure> createState() => _UnionFigureState();
}

class _UnionFigureState extends State<_UnionFigure> with SingleTickerProviderStateMixin, _OneShot<_UnionFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _UnionPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '함께 모이기', done: finished, onTap: run))),
        ),
      );
}

/// 모인 근로자 수(1~10)에 따른 저울 기울기(라디안, +면 회사 쪽(왼쪽)이 내려감).
double ms201UnionTilt(int workers) => (10 - workers.clamp(1, 10)) / 9 * .26;

class _UnionPainter extends CustomPainter {
  _UnionPainter(this.t, {required this.started});
  final double t;
  final bool started;

  @override
  void paint(Canvas c, Size s) {
    final n = started ? 1 + (t * 9).round() : 1;
    final a = ms201UnionTilt(n);
    const pivot = Offset(200, 120);
    // 받침
    final base = Path()
      ..moveTo(pivot.dx, pivot.dy)
      ..lineTo(pivot.dx - 22, 214)
      ..lineTo(pivot.dx + 22, 214)
      ..close();
    c.drawPath(base, _fill(_line));
    c.drawLine(const Offset(150, 214), const Offset(250, 214), _stroke(_soft, 3));
    // 막대
    const half = 150.0;
    final l = pivot + Offset(-half * math.cos(a), half * math.sin(a));
    final r = pivot + Offset(half * math.cos(a), -half * math.sin(a));
    c.drawLine(l, r, _stroke(_ink, 5));
    c.drawCircle(pivot, 6, _fill(_ink));
    // 접시
    Rect pan(Offset o) => Rect.fromCenter(center: o.translate(0, 18), width: 88, height: 10);
    for (final o in [l, r]) {
      c.drawLine(o, o.translate(-34, 14), _stroke(_soft, 1.4));
      c.drawLine(o, o.translate(34, 14), _stroke(_soft, 1.4));
      c.drawRRect(RRect.fromRectAndRadius(pan(o), const Radius.circular(5)), _fill(_soft));
    }
    // 회사: 무거운 건물
    final lp = pan(l);
    c.drawRect(Rect.fromLTWH(lp.left + 16, lp.top - 44, 56, 44), _fill(_cCompany));
    for (var k = 0; k < 3; k++) {
      c.drawRect(Rect.fromLTWH(lp.left + 22 + k * 17.0, lp.top - 36, 9, 9), _fill(const Color(0xFFE8EEF4)));
    }
    _text(c, '회사', Offset(lp.center.dx, lp.bottom + 14), size: 13, color: _cCompany);
    // 근로자: 모인 만큼 사람
    final rp = pan(r);
    for (var k = 0; k < n; k++) {
      final row = k ~/ 5, col = k % 5;
      _person(c, Offset(rp.left + 12 + col * 16.0, rp.top - 10 - row * 22.0), _cWorker, s: 1.1);
    }
    _text(c, n == 1 ? '근로자 한 사람' : '근로자 $n명 · 노동조합', Offset(rp.center.dx, rp.bottom + 14), size: 12.5, color: _cWorker, maxW: 140);
    final msg = n <= 2 ? '혼자서는 회사 쪽으로 크게 기울어요' : (n < 10 ? '모일수록 저울이 수평에 가까워져요' : '함께 모이니 대등하게 협상할 수 있어요');
    _text(c, msg, const Offset(200, 244), size: 12, color: n >= 10 ? _cOk : _soft, maxW: 320);
  }

  @override
  bool shouldRepaint(covariant _UnionPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 청소년 근로 계약서(삽화) ─────────────────────────

class _ContractPainter extends CustomPainter {
  const _ContractPainter();

  @override
  void paint(Canvas c, Size s) {
    final doc = Rect.fromLTWH(10, 10, 176, 240);
    c.drawRect(doc.shift(const Offset(4, 4)), _fill(_line));
    c.drawRect(doc, _fill(_paper));
    c.drawRect(doc, _stroke(_soft, 1.6));
    _text(c, '근로 계약서', Offset(doc.center.dx, doc.top + 20), size: 14, color: _ink);
    const items = ['임금', '일하는 시간', '쉬는 날', '하는 일'];
    for (var i = 0; i < items.length; i++) {
      final y = doc.top + 56 + i * 36.0;
      _text(c, items[i], Offset(doc.left + 14, y - 8), size: 12, color: _ink, center: false, maxW: 80);
      c.drawLine(Offset(doc.left + 96, y + 4), Offset(doc.right - 30, y + 4), _stroke(_line, 1.6));
      _check(c, Offset(doc.right - 16, y), _cOk, s: 6);
    }
    _text(c, '서명 · 한 장씩 나눠 갖기', Offset(doc.center.dx, doc.bottom - 22), size: 11, color: _acc, maxW: doc.width - 12);
    final rules = <(String, Color)>[
      ('만 15세부터 일할 수 있음', _acc),
      ('18세 미만: 부모님 동의서', _acc),
      ('하루 7시간 · 일주일 35시간', _acc),
      ('밤 10시~아침 6시 일은\n원칙적으로 안 됨', _cClaim),
      ('최저 임금은 어른과 똑같이', _cOk),
    ];
    for (var i = 0; i < rules.length; i++) {
      final r = Rect.fromLTWH(198, 12 + i * 48.0, 194, 40);
      _box(c, r, rules[i].$2, radius: 10, stroke: 1.8);
      _text(c, rules[i].$1, r.center, size: 11.5, color: rules[i].$2, maxW: r.width - 10);
    }
  }

  @override
  bool shouldRepaint(covariant _ContractPainter o) => false;
}

// ───────────────────────── 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('인권을 지키는 약속, 헌법', Offset(200, 130), Offset(316, 110), 1),
    ('인권의 의미 · 역사', Offset(92, 72), Offset(226, 32), 1),
    ('헌법과 기본권 5종', Offset(308, 72), Offset(406, 32), 1),
    ('기본권 제한 · 구제', Offset(92, 188), Offset(226, 188), 1),
    ('근로자 권리 · 차별', Offset(308, 188), Offset(406, 188), 1),
    ('중1 문화의 다양성', Offset(200, 26), Offset(72, 110), 0),
    ('중2 헌법과 국가 기관', Offset(62, 130), Offset(566, 46), 2),
    ('중2 일상생활과 법', Offset(338, 130), Offset(566, 110), 2),
    ('고등 통합사회 인권', Offset(200, 234), Offset(566, 174), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (4, 5), (0, 6), (4, 7), (0, 8)];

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
