/// 중사2-08 일상생활과 법 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:lw_xxx:값 | 설명` 으로 부른다. [registerMidSocMs208Figures] 가 등록한다.
/// - 이 단원은 움직임보다 짜임(개념 · 종류 · 절차)을 보는 그림이 많아 모두 정지 그림(삽화)이다.
///   흐름은 공용 사슬 장치로 보인다.
/// - 그림 안 글자는 폰 가로에서 12px 이상(칸 크기 그대로 그림 · _Direct).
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

import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms208_devices.dart';

/// 사회② 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색, #2F5D8A).
final Color _acc = Color(midSocCourseAccent(2));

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
const kMidSocMs208FigureNames = [
  'lw_norm',
  'lw_civil',
  'lw_crime',
  'lw_social',
  'lw_court',
  'lw_links',
  'lw_chain',
  'lw_contrast',
  'lw_whatif',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs208Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register(
    'lw_norm',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'norm')),
  );
  ElemExternalFigures.register(
    'lw_civil',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'civil')),
  );
  ElemExternalFigures.register(
    'lw_crime',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'crime')),
  );
  ElemExternalFigures.register(
    'lw_social',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'social')),
  );
  ElemExternalFigures.register(
    'lw_court',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'court')),
  );
  ElemExternalFigures.register(
    'lw_links',
    (c, f) => _Direct(
      painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9),
    ),
  );
  ElemExternalFigures.register('lw_chain', (c, f) {
    final spec = ms208Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(
      child: CausalChainCard(
        key: ValueKey('lw-chain-${f.args}'),
        spec: spec,
        revealed: n,
        accent: _acc,
        reduceMotion: ElemPageMotion.off(c),
      ),
    );
  });
  ElemExternalFigures.register(
    'lw_contrast',
    (c, f) => _Card(
      child: CausalContrastCard(
        spec: ms208Contrasts[_arg(f, 0, '')]!,
        accent: _acc,
        reduceMotion: ElemPageMotion.off(c),
        sideBySideMin: 380,
      ),
    ),
  );
  ElemExternalFigures.register(
    'lw_whatif',
    (c, f) => _Card(
      child: CausalWhatIfCard(
        spec: ms208WhatIfs[_arg(f, 0, '')]!,
        accent: _acc,
        reduceMotion: ElemPageMotion.off(c),
      ),
    ),
  );
}

String _arg(ElemExternalFigure f, int i, String d) =>
    f.args.length > i ? f.args[i] : d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 400 × 260 설계 칸(공용 [ElemFigureStage]: 작은 화면에서 이름표 최소 크기 · 단추 키움).
Widget _stage(CustomPainter p, {Widget? overlay}) =>
    ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 그림 안 「직접 해 보기」 단추.
class _DoButton extends StatelessWidget {
  const _DoButton({
    required this.label,
    required this.onTap,
    this.done = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) => _build(ElemFigureBoost.of(context));

  Widget _build(double k) => FilledButton.icon(
    key: ValueKey('lw-do-$label'),
    style: FilledButton.styleFrom(
      backgroundColor: done ? const Color(0xFFE5F4EC) : _acc,
      foregroundColor: done ? const Color(0xFF1B5E20) : Colors.white,
      minimumSize: Size(0, 40 * k),
      padding: EdgeInsets.symmetric(horizontal: 14 * k),
      shape: const StadiumBorder(),
    ),
    onPressed: onTap,
    icon: Icon(
      done ? Icons.replay_rounded : Icons.touch_app_rounded,
      size: 18 * k,
    ),
    label: Text(
      done ? '처음부터' : label,
      style: TextStyle(
        fontFamilyFallback: AppTypography.fontFallback,
        fontSize: 15 * k,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

/// 단추 하나로 한 번 움직이는 그림의 공통 상태(움직임 줄이기면 곧바로 끝 모습).
mixin _OneShot<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController ctl = AnimationController(
    vsync: this,
    duration: duration,
  );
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
String? ms208FigureFont;

void _text(
  Canvas c,
  String s,
  Offset at, {
  double size = 13,
  Color color = _ink,
  FontWeight w = FontWeight.w800,
  bool center = true,
  double maxW = 200,
}) {
  final tp = ElemFigureLabels.fit(
    (sz) => TextSpan(
      text: s,
      style: TextStyle(
        fontFamily: ms208FigureFont,
        fontFamilyFallback: AppTypography.fontFallback,
        fontSize: sz,
        color: color,
        fontWeight: w,
        height: 1.15,
      ),
    ),
    size,
    maxW: maxW,
    align: center ? TextAlign.center : TextAlign.left,
  );
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

void _arrow(
  Canvas c,
  Offset a,
  Offset b,
  Color col, {
  double w = 2.6,
  double head = 8,
}) {
  c.drawLine(a, b, _stroke(col, w));
  final d = (b - a);
  final n = d / d.distance;
  final p = Offset(-n.dy, n.dx);
  final path = Path()
    ..moveTo(b.dx, b.dy)
    ..lineTo(
      b.dx - n.dx * head + p.dx * head * .55,
      b.dy - n.dy * head + p.dy * head * .55,
    )
    ..lineTo(
      b.dx - n.dx * head - p.dx * head * .55,
      b.dy - n.dy * head - p.dy * head * .55,
    )
    ..close();
  c.drawPath(path, _fill(col));
}

void _pill(
  Canvas c,
  Rect r,
  Color col,
  String s, {
  bool solid = false,
  double size = 13,
}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, 2));
  _text(
    c,
    s,
    r.center,
    size: size,
    color: solid ? Colors.white : col,
    maxW: r.width - 6,
  );
}

void _box(
  Canvas c,
  Rect r,
  Color col, {
  bool solid = false,
  double radius = 10,
  double stroke = 2,
}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, stroke));
}

/// 사람 하나(점 머리 + 몸).
void _person(Canvas c, Offset o, Color col, {double s = 1}) {
  c.drawCircle(o.translate(0, -7 * s), 4.2 * s, _fill(col));
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: o.translate(0, 3 * s),
        width: 9 * s,
        height: 11 * s,
      ),
      Radius.circular(3 * s),
    ),
    _fill(col),
  );
}

void _check(Canvas c, Offset o, Color col, {double s = 7}) {
  final p = Path()
    ..moveTo(o.dx - s, o.dy)
    ..lineTo(o.dx - s * .3, o.dy + s * .7)
    ..lineTo(o.dx + s, o.dy - s * .8);
  c.drawPath(p, _stroke(col, 2.6)..style = PaintingStyle.stroke);
}

// ───────────────────────── 그림 모음: 일상생활과 법 ─────────────────────────

/// 그림 안 글자 기준(2026-12-05): 폰에서 최소 12px · 그림 칸 여백 최소 → 설계 칸으로 줄이지 않고
/// 칸 크기 그대로(논리 px) 그린다. 글자는 칸 너비에 따라 12~17px.
class _Direct extends StatelessWidget {
  const _Direct({required this.painter});
  final CustomPainter Function(Size s) painter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final s = Size(
        c.hasBoundedWidth ? c.maxWidth : 400,
        c.hasBoundedHeight ? c.maxHeight : 260,
      );
      return SizedBox(
        width: s.width,
        height: s.height,
        child: CustomPaint(size: s, painter: painter(s)),
      );
    },
  );
}

double _fs(Size s) => (s.width / 31).clamp(12.5, 26.0);

void _dt(
  Canvas c,
  String t,
  Offset at, {
  required double size,
  Color color = _ink,
  double maxW = 200,
  FontWeight w = FontWeight.w800,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(
        fontFamily: ms208FigureFont,
        fontFamilyFallback: AppTypography.fontFallback,
        fontSize: size,
        color: color,
        fontWeight: w,
        height: 1.15,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: maxW);
  tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
}

void _dpill(Canvas c, Rect r, Color col, String t, double size) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
  c.drawRRect(rr, _fill(col));
  _dt(c, t, r.center, size: size, color: Colors.white, maxW: r.width);
}

// ───────────────────────── 그림 보조 ─────────────────────────

// ───────────────────────── 줄 그림: 규범 · 민법 · 형법 · 사회법 · 재판 ─────────────────────────

class _RowsPainter extends CustomPainter {
  const _RowsPainter(this.s, this.kind);
  final Size s;
  final String kind;

  static const _short = {
    '죄형 법정주의': '죄형 법정',
    '미성년자 보호': '미성년 보호',
    '형사 미성년자': '형사 미성년',
  };

  // (이름, 긴 설명, 짧은 설명)
  static const data = <String, List<(String, String, String)>>{
    'norm': [
      ('도덕', '어기면 양심의 가책 · 비난', '양심 · 비난'),
      ('관습', '오랜 생활 방식', '생활 방식'),
      ('종교 규범', '믿음의 가르침', '믿음'),
      ('법', '국가의 강제력', '국가 강제력'),
    ],
    'civil': [
      ('계약', '청약과 승낙이 일치', '뜻의 일치'),
      ('미성년자 보호', '동의 없으면 취소 가능', '취소 가능'),
      ('불법 행위', '고의나 과실로 손해 → 배상', '손해 배상'),
    ],
    'crime': [
      ('죄형 법정주의', '범죄와 형벌을 미리 법률로', '미리 법률로'),
      ('형벌', '징역 · 벌금 등', '징역 · 벌금'),
      ('형사 미성년자', '14세 미만은 형벌 없음', '14세 미만'),
    ],
    'social': [
      ('노동법', '근로 조건의 최저 기준', '근로 조건'),
      ('사회 보장법', '인간다운 생활 보장', '생활 보장'),
      ('경제법', '독과점 · 불공정 거래 규제', '거래 규제'),
    ],
    'court': [
      ('민사', '개인 사이의 재산 다툼', '재산 다툼'),
      ('형사', '범죄와 형벌', '범죄 · 형벌'),
      ('행정', '행정 처분이 위법한지', '행정 처분'),
      ('가사', '가족 사이의 일', '가족 일'),
    ],
  };

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final rows = data[kind] ?? data['flow']!;
    final roomy = s.width >= 330;
    const g = 5.0;
    final n = rows.length;
    final rh = (s.height - g * (n + 1)) / n;
    final pw = roomy
        ? (fs * 8.6).clamp(0.0, s.width * .34)
        : (fs * 6.2).clamp(0.0, s.width * .42);
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTWH(g, g + i * (rh + g), s.width - g * 2, rh);
      _dpill(
        c,
        Rect.fromLTWH(r.left, r.top, pw, rh),
        _acc,
        roomy ? rows[i].$1 : (_short[rows[i].$1] ?? rows[i].$1),
        fs - .5,
      );
      final ex = Rect.fromLTWH(r.left + pw + 6, r.top, r.width - pw - 6, rh);
      _box(c, ex, _line, radius: rh / 2.4);
      _dt(
        c,
        roomy ? rows[i].$2 : rows[i].$3,
        ex.center,
        size: math.max(fs - 1, 12.0),
        color: _ink,
        maxW: ex.width - 10,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RowsPainter o) => o.s != s || o.kind != kind;
}

// ───────────────────────── 연관 지도(칸 크기 그대로) ─────────────────────────

class _LinksDirect extends CustomPainter {
  const _LinksDirect(this.s, this.revealed);
  final Size s;
  final int revealed;

  static const names = [
    '일상생활과 법',
    '법의 의미',
    '민법',
    '형법',
    '사회법 · 재판',
    '초등 규칙과 법',
    '고등 법과 정의',
    '고등 사법 제도',
    '고등 사회 정의',
  ];
  static const kinds = [1, 1, 1, 1, 1, 0, 2, 2, 2];
  static const cells = [
    (1, 1),
    (0, 0),
    (2, 0),
    (0, 2),
    (2, 2),
    (1, 0),
    (1, 2),
    (0, 1),
    (2, 1),
  ];
  static const links = <(int, int)>[
    (0, 1),
    (0, 2),
    (0, 3),
    (0, 4),
    (1, 5),
    (4, 6),
    (4, 7),
    (3, 8),
  ];

  @override
  void paint(Canvas c, Size size) {
    final fs = (s.width / 36).clamp(12.0, 22.0);
    Offset at(int i) => Offset(
      s.width * (cells[i].$1 * 2 + 1) / 6,
      s.height * (cells[i].$2 * 2 + 1) / 6,
    );
    final bw = s.width / 3 - 8;
    final bh = (s.height / 3 - 8).clamp(30.0, 48.0);
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .5), 2.2));
    }
    for (var i = 0; i < names.length && i < revealed; i++) {
      final col = switch (kinds[i]) {
        0 => const Color(0xFF6B8E5A),
        2 => const Color(0xFFB0702A),
        _ => _acc,
      };
      final r = Rect.fromCenter(center: at(i), width: bw, height: bh);
      final rr = RRect.fromRectAndRadius(r, Radius.circular(bh / 2));
      c.drawRRect(rr, _fill(i == 0 ? col : Colors.white));
      c.drawRRect(rr, _stroke(col, 2));
      _dt(
        c,
        names[i],
        r.center,
        size: fs,
        color: i == 0 ? Colors.white : col,
        maxW: bw - 12,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LinksDirect o) =>
      o.s != s || o.revealed != revealed;
}
