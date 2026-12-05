/// 중사1-08 세계화와 지역화, 문화 변동 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:gc_xxx:값 | 설명` 으로 부른다. [registerMidSocMs108Figures] 가 등록한다.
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
import 'ms108_devices.dart';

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
const kMidSocMs108FigureNames = [
  'gc_glob',
  'gc_local',
  'gc_glocal',
  'gc_cause',
  'gc_contact',
  'gc_links',
  'gc_chain',
  'gc_contrast',
  'gc_whatif',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs108Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register(
    'gc_glob',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'glob')),
  );
  ElemExternalFigures.register(
    'gc_local',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'local')),
  );
  ElemExternalFigures.register(
    'gc_glocal',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'glocal')),
  );
  ElemExternalFigures.register(
    'gc_cause',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'cause')),
  );
  ElemExternalFigures.register(
    'gc_contact',
    (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'contact')),
  );
  ElemExternalFigures.register(
    'gc_links',
    (c, f) => _Direct(
      painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9),
    ),
  );
  ElemExternalFigures.register('gc_chain', (c, f) {
    final spec = ms108Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(
      child: CausalChainCard(
        key: ValueKey('gc-chain-${f.args}'),
        spec: spec,
        revealed: n,
        accent: _acc,
        reduceMotion: ElemPageMotion.off(c),
      ),
    );
  });
  ElemExternalFigures.register(
    'gc_contrast',
    (c, f) => _Card(
      child: CausalContrastCard(
        spec: ms108Contrasts[_arg(f, 0, '')]!,
        accent: _acc,
        reduceMotion: ElemPageMotion.off(c),
        sideBySideMin: 380,
      ),
    ),
  );
  ElemExternalFigures.register(
    'gc_whatif',
    (c, f) => _Card(
      child: CausalWhatIfCard(
        spec: ms108WhatIfs[_arg(f, 0, '')]!,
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
    key: ValueKey('gc-do-$label'),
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
String? ms108FigureFont;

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
        fontFamily: ms108FigureFont,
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

// ───────────────────────── 환경이 다르면 문화도 달라요(삽화) ─────────────────────────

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
        fontFamily: ms108FigureFont,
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

// ───────────────────────── 환경에 따라 달라지는 의식주 ─────────────────────────

// ───────────────────────── 줄 그림: 경제 활동 · 희소성 · 기회비용 · 체제 · 자산 ─────────────────────────

class _RowsPainter extends CustomPainter {
  const _RowsPainter(this.s, this.kind);
  final Size s;
  final String kind;

  static const _short = {'세계화 배경': '배경', '지리적 표시제': '지리적 표시', '내재적 요인': '내재적'};

  // (이름, 긴 설명, 짧은 설명)
  static const data = <String, List<(String, String, String)>>{
    'glob': [
      ('세계화 배경', '교통 · 통신 발달 · 장벽 완화', '교통 통신 무역'),
      ('긍정 영향', '다양한 상품 · 문화 접함', '선택의 폭'),
      ('부정 영향', '약한 산업 어려움 · 획일화', '획일화'),
      ('다국적 기업', '여러 나라에 공장 · 지사', '공장 지사'),
    ],
    'local': [
      ('지역 브랜드', '특산물 · 이미지를 상표처럼', '상표처럼'),
      ('지리적 표시제', '품질과 지역의 관계 인정', '지역 이름 표시'),
      ('장소 마케팅', '장소 · 이미지를 알림', '관광객 기업'),
    ],
    'glocal': [
      ('세계화', '세계적 기준을 유지', '세계 기준'),
      ('지역화', '현지 문화에 맞게 바꿈', '현지 맞춤'),
      ('세계 지역화', '둘이 함께 나타남', '글로컬'),
    ],
    'cause': [
      ('내재적 요인', '사회 안의 발명 · 발견', '발명 발견'),
      ('직접 전파', '전쟁 · 이주 · 교역', '직접 만남'),
      ('간접 전파', '책 · 방송 · 인터넷', '매체'),
      ('자극 전파', '아이디어만 얻어 새것을', '아이디어'),
    ],
    'contact': [
      ('문화 동화', '한 문화가 흡수됨', '고유성 잃음'),
      ('문화 병존', '특성을 유지하며 공존', '함께 있음'),
      ('문화 융합', '섞여서 새 문화', '새 문화'),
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
    '세계화와 문화',
    '세계화',
    '지역화',
    '세계 지역화',
    '문화 변동',
    '문화의 의미',
    '고등 문화와 다양성',
    '고등 세계화와 평화',
    '고등 국제 사회',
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
