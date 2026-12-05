/// 중등 과학(새 23단원) 수학학습소 흐름 — 단원 그림에서 함께 쓰는 틀(과학 폴더 안 전용).
///
/// g3u17 그림 틀(그림 밖 −/+ 단추 · 움직임 단추 · 움직임 줄이기 · 가로 폰 세로 단추)을 그대로 옮겨
/// 단원마다 [prefix](단추 키 앞말)와 [accent](학년 색)만 바꿔 쓴다.
/// - 움직임 줄이기([ElemPageMotion.off])면 단추를 눌렀을 때 끝 모습(t = 1)만 바로 그린다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../common.dart' show gFont, gFontFallback;

const kSciInk = Color(0xFF2A241C);
const kSciSoft = Color(0xFF6B5E4E);
const kSciPaper = Color(0xFFFFFDF8);
const kSciHot = Color(0xFFD9442B);
const kSciCold = Color(0xFF2F6FDE);
const kSciWarm = Color(0xFFE0762B);
const kSciSun = Color(0xFFF2B620);
const kSciGreen = Color(0xFF3E8E5A);

String sciArg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;
int sciInt(ElemExternalFigure f, int i, int d) => int.tryParse(sciArg(f, i, '')) ?? d;

/// 원인 사슬 · 대비 · 만약 카드를 [prefix]_chain · _contrast · _whatif 이름으로 등록한다.
void sciRegisterCausal(String prefix, Color acc,
    {Map<String, CausalChainSpec> chains = const {}, Map<String, CausalContrastSpec> contrasts = const {}, Map<String, CausalWhatIfSpec> whatIfs = const {}}) {
  ElemExternalFigures.register('${prefix}_chain', (c, f) {
    final spec = chains[sciArg(f, 0, '')]!;
    final n = int.tryParse(sciArg(f, 1, '')) ?? spec.nodes.length;
    return SciCard(child: CausalChainCard(key: ValueKey('chain-${f.args}'), spec: spec, revealed: n, accent: acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('${prefix}_contrast', (c, f) =>
      SciCard(child: CausalContrastCard(spec: contrasts[sciArg(f, 0, '')]!, accent: acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('${prefix}_whatif', (c, f) =>
      SciCard(child: CausalWhatIfCard(spec: whatIfs[sciArg(f, 0, '')]!, accent: acc, reduceMotion: ElemPageMotion.off(c))));
}

class SciCard extends StatelessWidget {
  const SciCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 정지 그림(설계 400 × h).
class SciStill extends StatelessWidget {
  const SciStill({super.key, required this.painter, this.h = 260});
  final CustomPainter painter;
  final double h;
  @override
  Widget build(BuildContext context) => ElemFigureStage(painter: painter, design: Size(400, h));
}

/// 그림 밖 조절 단추 하나(−/+).
class SciCtl {
  const SciCtl(this.label, this.min, this.max, this.step, this.init, {this.unit = '', this.fmt});
  final String label;
  final int min, max, step, init;
  final String unit;
  final String Function(int v)? fmt;
  String show(int v) => fmt?.call(v) ?? '$v${unit.isEmpty ? '' : ' $unit'}';
}

/// 값을 바꾸고 · 단추로 움직여 보는 그림. [interactive] 가 아니면 처음 값 · [still] 모습만 그린다(예상하기 쪽 · 확인 쪽 정지 그림).
class SciPlayFigure extends StatefulWidget {
  const SciPlayFigure({
    super.key,
    required this.prefix,
    required this.accent,
    required this.interactive,
    required this.ctls,
    required this.paint,
    this.doLabel,
    this.ms = 2400,
    this.still = 0,
    this.h = 260,
  });
  final String prefix;
  final Color accent;
  final bool interactive;
  final double h;
  final List<SciCtl> ctls;
  final String? doLabel;
  final int ms;
  final double still;
  final CustomPainter Function(List<int> v, double t) paint;
  @override
  State<SciPlayFigure> createState() => _SciPlayFigureState();
}

class _SciPlayFigureState extends State<SciPlayFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms));
  late final List<int> _v = [for (final k in widget.ctls) k.init];
  bool _did = false;

  void _run() {
    setState(() => _did = true);
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  void _set(int i, int v) => setState(() {
        _v[i] = v.clamp(widget.ctls[i].min, widget.ctls[i].max);
        _did = false;
        _c.value = 0;
      });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _controls(BuildContext context, {bool vertical = false}) {
    final k = ElemFigureBoost.of(context);
    final kids = <Widget>[];
    Widget gap(double d) => vertical ? SizedBox(height: d * .7 * k) : SizedBox(width: d * k);
    for (var i = 0; i < widget.ctls.length; i++) {
      final ctl = widget.ctls[i];
      if (i > 0) kids.add(gap(8));
      kids.add(_Stepper(prefix: widget.prefix, acc: widget.accent, i: i, ctl: ctl, v: _v[i], k: k, onSet: (nv) => _set(i, nv)));
    }
    if (widget.doLabel != null) {
      if (kids.isNotEmpty) kids.add(gap(10));
      kids.add(_DoButton(prefix: widget.prefix, acc: widget.accent, label: widget.doLabel!, done: _did && _c.value >= 1, onTap: _run));
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: vertical ? Column(mainAxisSize: MainAxisSize.min, children: kids) : Row(mainAxisSize: MainAxisSize.min, children: kids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = Size(400, widget.h);
    final stage = AnimatedBuilder(
      animation: _c,
      builder: (context, _) => ElemFigureStage(painter: widget.paint(_v, widget.interactive ? (_did ? _c.value : 0) : widget.still), design: design),
    );
    if (!widget.interactive) return stage;
    return LayoutBuilder(builder: (context, c) {
      final k = c.hasBoundedWidth ? (c.maxWidth / 430).clamp(.9, 1.35).toDouble() : 1.0;
      final bar = Padding(
        padding: const EdgeInsets.only(top: 4),
        child: ElemFigureBoost(boost: k, child: AnimatedBuilder(animation: _c, builder: (context, _) => Builder(builder: _controls))),
      );
      if (!c.hasBoundedHeight) {
        return Column(mainAxisSize: MainAxisSize.min, children: [AspectRatio(aspectRatio: design.width / design.height, child: stage), bar]);
      }
      if (c.maxWidth / c.maxHeight >= 2.2) {
        final kv = (c.maxHeight / 150).clamp(.85, 1.2).toDouble();
        return Row(children: [
          Expanded(child: stage),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth * .36),
            child: ElemFigureBoost(boost: kv, child: AnimatedBuilder(animation: _c, builder: (context, _) => Builder(builder: (context) => _controls(context, vertical: true)))),
          ),
        ]);
      }
      return Column(children: [Expanded(child: stage), bar]);
    });
  }
}

TextStyle _ui(double size, {Color color = kSciInk, FontWeight w = FontWeight.w800}) =>
    TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: size, fontWeight: w, color: color, height: 1.1);

class _Stepper extends StatelessWidget {
  const _Stepper({required this.prefix, required this.acc, required this.i, required this.ctl, required this.v, required this.k, required this.onSet});
  final String prefix;
  final Color acc;
  final int i;
  final SciCtl ctl;
  final int v;
  final double k;
  final ValueChanged<int> onSet;

  Widget _btn(String key, IconData icon, String tip, VoidCallback? on) => SizedBox(
        width: 34 * k,
        height: 34 * k,
        child: IconButton.outlined(key: ValueKey(key), tooltip: tip, padding: EdgeInsets.zero, iconSize: 18 * k, onPressed: on, icon: Icon(icon)),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 4 * k, vertical: 2 * k),
        decoration: BoxDecoration(color: kSciPaper, borderRadius: BorderRadius.circular(20 * k), border: Border.all(color: acc.withValues(alpha: .5))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _btn('$prefix-dec-$i', Icons.remove_rounded, '${ctl.label} 줄이기', v > ctl.min ? () => onSet(v - ctl.step) : null),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * k),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(ctl.label, style: _ui(11 * k, color: kSciSoft)),
              Text(ctl.show(v), key: ValueKey('$prefix-val-$i'), style: _ui(14 * k, color: acc, w: FontWeight.w900)),
            ]),
          ),
          _btn('$prefix-inc-$i', Icons.add_rounded, '${ctl.label} 늘리기', v < ctl.max ? () => onSet(v + ctl.step) : null),
        ]),
      );
}

class _DoButton extends StatelessWidget {
  const _DoButton({required this.prefix, required this.acc, required this.label, required this.onTap, this.done = false});
  final String prefix;
  final Color acc;
  final String label;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) {
    final k = ElemFigureBoost.of(context);
    return FilledButton.icon(
      key: ValueKey('$prefix-do-$label'),
      style: FilledButton.styleFrom(
        backgroundColor: done ? const Color(0xFFE5F4EC) : acc,
        foregroundColor: done ? const Color(0xFF1B5E20) : Colors.white,
        minimumSize: Size(0, 40 * k),
        padding: EdgeInsets.symmetric(horizontal: 14 * k),
        shape: const StadiumBorder(),
      ),
      onPressed: onTap,
      icon: Icon(done ? Icons.replay_rounded : Icons.touch_app_rounded, size: 18 * k),
      label: Text(done ? '다시 해 보기' : label, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: 15 * k, fontWeight: FontWeight.w900)),
    );
  }
}

// ───────────────────────── 그리기 도우미 ─────────────────────────

void sciText(Canvas c, String s, Offset at, {double size = 13, Color color = kSciInk, FontWeight w = FontWeight.w800, bool center = true, double maxW = 380}) {
  final tp = ElemFigureLabels.fit(
      (sz) => TextSpan(text: s, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size,
      maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

Paint sciFill(Color c) => Paint()..color = c;
Paint sciStroke(Color c, [double w = 2]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

double sciSeg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
double sciLerp(double a, double b, double t) => a + (b - a) * t;
Offset sciOlerp(Offset a, Offset b, double t) => Offset(sciLerp(a.dx, b.dx, t), sciLerp(a.dy, b.dy, t));
double sciEase(double t) => Curves.easeInOut.transform(t.clamp(0.0, 1.0));

void sciArrow(Canvas c, Offset from, Offset to, Color col, {double w = 3}) {
  final d = to - from;
  final len = d.distance;
  if (len < 1) return;
  final u = d / len;
  final head = math.min(11.0, len * .5);
  final base = to - u * head;
  c.drawLine(from, base, sciStroke(col, w)..strokeCap = StrokeCap.butt);
  final n = Offset(-u.dy, u.dx);
  final p = Path()
    ..moveTo(to.dx, to.dy)
    ..lineTo(base.dx + n.dx * head * .55, base.dy + n.dy * head * .55)
    ..lineTo(base.dx - n.dx * head * .55, base.dy - n.dy * head * .55)
    ..close();
  c.drawPath(p, sciFill(col));
}

void sciPill(Canvas c, String s, Offset at, Color col, {double size = 12, double w = 0, bool filled = false}) {
  final ww = w > 0 ? w : s.length * size * .95 + 14;
  final r = Rect.fromCenter(center: at, width: ww, height: size + 10);
  c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)), sciFill(filled ? col : kSciPaper));
  c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)), sciStroke(col, 1.6));
  sciText(c, s, at, size: size, color: filled ? Colors.white : col, maxW: ww - 6);
}

void sciBox(Canvas c, Rect r, Color fill, {Color? line, double radius = 8, double w = 1.6}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  c.drawRRect(rr, sciFill(fill));
  if (line != null) c.drawRRect(rr, sciStroke(line, w));
}

void sciSunAt(Canvas c, Offset at, double r) {
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    c.drawLine(at + Offset(math.cos(a), math.sin(a)) * (r + 3), at + Offset(math.cos(a), math.sin(a)) * (r + 9), sciStroke(kSciSun, 2.4));
  }
  c.drawCircle(at, r, sciFill(kSciSun));
}

/// 점들을 지나는 매끄러운 곡선(Catmull-Rom → 3차 베지어). 물리적으로 휘는 양(포화 · 비선형 그래프)은 꺾은선 대신 이것으로 그린다.
Path sciSmoothPath(List<Offset> p) {
  final path = Path();
  if (p.isEmpty) return path;
  path.moveTo(p.first.dx, p.first.dy);
  for (var i = 0; i < p.length - 1; i++) {
    final p0 = i == 0 ? p[i] : p[i - 1];
    final p1 = p[i], p2 = p[i + 1];
    final p3 = i + 2 < p.length ? p[i + 2] : p2;
    final c1 = p1 + (p2 - p0) / 6, c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path;
}

/// 단원 끝 연관 지도(낮고 넓은 칸이면 640 × 220 배치). 노드 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등.
class SciLinksPainter extends CustomPainter {
  SciLinksPainter({required this.nodes, required this.links, required this.revealed, required this.acc, this.wide = false});
  final List<(String, Offset, Offset, int)> nodes;
  final List<(int, int)> links;
  final int revealed;
  final Color acc;
  final bool wide;

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), sciStroke(acc.withValues(alpha: .55), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFF2F6F9E), _ => acc };
      final w = wide ? (i == 0 ? 130.0 : 132.0) : (i == 0 ? 120.0 : (kind == 1 ? 128.0 : 120.0));
      final h = wide ? 44.0 : 34.0;
      final r = Rect.fromCenter(center: at(i), width: w, height: h);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), sciFill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), sciStroke(col, 2));
      sciText(c, name, at(i), size: wide ? 13 : 12, color: i == 0 ? Colors.white : col, maxW: w - 12);
    }
  }

  @override
  bool shouldRepaint(covariant SciLinksPainter o) => o.revealed != revealed || o.wide != wide;
}
