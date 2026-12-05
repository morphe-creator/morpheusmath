/// 중과 (21) 생식과 유전 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:u21_xxx:값 | 설명` 으로 부른다. [registerMidSciG3u21Figures] 가 등록한다.
/// 이름은 모두 `u21_` 로 시작한다(등록표가 앱 전체에서 하나라서 다른 단원 그림과 겹치지 않게).
/// - 움직임이 있어야 이해되는 곳(체세포 분열 · 생식세포 분열 · 난할 · 교배 · 가계도 따라가기)은 그림 밖 단추로 움직이고,
///   값을 바꿔 보는 곳(세포 모형 한 변 · 난할 횟수 · 부모 유전자형)은 −/+ 단추로 바꾼다. 나머지는 정지 그림(삽화)이다.
/// - 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 단추를 눌렀을 때 끝 모습만 바로 그린다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다(사람은 가계도 기호 □ · ○ 로만).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../common.dart' show gFont, gFontFallback;
import '../../template/spec.dart' show SciGrade;
import 'g3u21_devices.dart';

/// 과학 3 학년 색(단원 지도 · 노드와 같은 색).
final Color _acc = SciGrade.g3.color;

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _cell = Color(0xFFFBEFD9);
const _cellLine = Color(0xFFB98A55);
const _nuc = Color(0xFFF1DCC0);
const _pa = Color(0xFF2F6FDE); // 아버지 쪽 염색체
const _ma = Color(0xFFD9442B); // 어머니 쪽 염색체
const _green = Color(0xFF3F8F4E);
const _pea = Color(0xFFE2C34A);
const _peaLine = Color(0xFF9A7A1C);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSciG3u21FigureNames = [
  'u21_cube', 'u21_dna', 'u21_pair', 'u21_karyo', 'u21_mitosis', 'u21_onion', 'u21_meiosis', 'u21_fert', 'u21_cleave',
  'u21_terms', 'u21_cross', 'u21_punnett', 'u21_pedigree', 'u21_xlink', 'u21_links', 'u21_chain', 'u21_contrast',
  'u21_br_pair', 'u21_br_coin',
  'u21_br_dist',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSciG3u21Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  ElemExternalFigures.register('u21_cube', (c, f) {
    final a = _int(f, 0, 1);
    final mode = _arg(f, 1, '');
    if (mode == 'cut') return const _Still(painter: _CutPainter());
    return _PlayFigure(
      key: ValueKey('cube-${f.args}'), h: 220,
      interactive: mode == 'try',
      ctls: [_Ctl('한 변', 1, 3, 1, a, unit: 'cm')],
      paint: (v, t) => _CubePainter(v[0]),
    );
  });
  ElemExternalFigures.register('u21_dna', (c, f) => const _Still(painter: _DnaPainter()));
  ElemExternalFigures.register('u21_pair', (c, f) => const _Still(painter: _PairPainter()));
  ElemExternalFigures.register('u21_karyo', (c, f) => _Still(painter: _KaryoPainter(male: _arg(f, 0, 'm') == 'm')));
  ElemExternalFigures.register('u21_mitosis', (c, f) => _PlayFigure(
        key: ValueKey('mitosis-${f.args}'), h: 236,
        interactive: _arg(f, 0, '') == 'try',
        ctls: const [],
        doLabel: '분열시키기',
        ms: 6000,
        paint: (v, t) => _MitosisPainter(t),
      ));
  ElemExternalFigures.register('u21_onion', (c, f) => const _Still(painter: _OnionPainter()));
  ElemExternalFigures.register('u21_meiosis', (c, f) => _PlayFigure(
        key: ValueKey('meiosis-${f.args}'), h: 236,
        interactive: _arg(f, 0, '') == 'try',
        ctls: const [],
        doLabel: '분열시키기',
        ms: 6000,
        paint: (v, t) => _MeiosisPainter(t),
      ));
  ElemExternalFigures.register('u21_fert', (c, f) => const _Still(painter: _FertPainter()));
  ElemExternalFigures.register('u21_cleave', (c, f) {
    final on = _arg(f, 1, '') == 'try';
    return _PlayFigure(
      key: ValueKey('cleave-${f.args}'), h: 220,
      interactive: on,
      ctls: [_Ctl('분열 횟수', 1, 4, 1, _int(f, 0, 3), unit: '번')],
      doLabel: '난할시키기',
      ms: 3200,
      still: 1,
      paint: (v, t) => _CleavePainter(v[0], t, quiz: _arg(f, 1, '') == 'q'),
    );
  });
  ElemExternalFigures.register('u21_terms', (c, f) => const _Still(painter: _TermsPainter()));
  ElemExternalFigures.register('u21_cross', (c, f) {
    final a = kU21Genotypes.indexOf(_arg(f, 0, 'Rr')), b = kU21Genotypes.indexOf(_arg(f, 1, 'Rr'));
    return _PlayFigure(
      key: ValueKey('cross-${f.args}'), h: 236,
      interactive: _arg(f, 2, '') == 'try',
      ctls: [
        _Ctl('부모 ①', 0, 2, 1, a < 0 ? 1 : a, fmt: (n) => kU21Genotypes[n]),
        _Ctl('부모 ②', 0, 2, 1, b < 0 ? 1 : b, fmt: (n) => kU21Genotypes[n]),
      ],
      doLabel: '교배하기',
      ms: 3600,
      still: 1,
      paint: (v, t) => _CrossPainter(kU21Genotypes[v[0]], kU21Genotypes[v[1]], t),
    );
  });
  ElemExternalFigures.register('u21_punnett', (c, f) => _Still(painter: _PunnettPainter(_arg(f, 0, 'Rr'), _arg(f, 1, 'Rr'), round: _arg(f, 2, '') == 'round')));
  ElemExternalFigures.register('u21_pedigree', (c, f) => _PlayFigure(
        key: ValueKey('pedigree-${f.args}'), h: 236,
        interactive: _arg(f, 1, '') == 'try',
        ctls: const [],
        doLabel: '유전자 따라가기',
        ms: 4200,
        paint: (v, t) => _PedigreePainter(t),
      ));
  ElemExternalFigures.register('u21_xlink', (c, f) => _Still(painter: _XLinkPainter(quiz: _arg(f, 0, '') == 'q')));
  ElemExternalFigures.register('u21_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(_int(f, 0, 11), wide: w)));
  ElemExternalFigures.register('u21_chain', (c, f) {
    final spec = g3u21Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('u21_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: g3u21Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
}

/// 교배 그림에서 고르는 부모 유전자형.
const kU21Genotypes = ['RR', 'Rr', 'rr'];

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;
int _int(ElemExternalFigure f, int i, int d) => int.tryParse(_arg(f, i, '')) ?? d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

Widget _stage(CustomPainter p, {Widget? overlay}) => ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 그림 밖 조절 단추 하나(−/+).
class _Ctl {
  const _Ctl(this.label, this.min, this.max, this.step, this.init, {this.unit = '', this.fmt});
  final String label;
  final int min, max, step, init;
  final String unit;
  final String Function(int v)? fmt;
  String show(int v) => fmt?.call(v) ?? '$v${unit.isEmpty ? '' : ' $unit'}';
}

/// 값을 바꾸고(−/+ · 켜기) · 단추로 움직여 보는 그림. [interactive] 가 아니면 처음 값 · 처음 모습(예상하기 쪽)만 그린다.
/// [still] 이 1 이면 단추 없이 끝 모습을 그린다(확인 쪽 정지 그림).
/// 값을 바꾸면 움직임은 처음으로 돌아간다. 움직임 줄이기면 단추를 누를 때 끝 모습(t = 1)으로 바로 간다.
class _PlayFigure extends StatefulWidget {
  const _PlayFigure({super.key, required this.interactive, required this.ctls, required this.paint, this.doLabel, this.ms = 2400, this.still = 0, this.h = 260});
  final bool interactive;

  /// 그림 설계 높이(400 × h). 조절 단추는 그림 밖 아래 줄에 실제 크기로 둔다(가로 폰에서도 읽히게).
  final double h;
  final List<_Ctl> ctls;
  final String? doLabel;
  final int ms;
  final double still;
  final CustomPainter Function(List<int> v, double t) paint;
  @override
  State<_PlayFigure> createState() => _PlayFigureState();
}

class _PlayFigureState extends State<_PlayFigure> with SingleTickerProviderStateMixin {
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
      kids.add(_Stepper(i: i, ctl: ctl, v: _v[i], k: k, onSet: (nv) => _set(i, nv)));
    }
    if (widget.doLabel != null) {
      if (kids.isNotEmpty) kids.add(gap(10));
      kids.add(_DoButton(label: widget.doLabel!, done: _did && _c.value >= 1, onTap: _run));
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
      // 그림 밖 단추 줄: 칸 너비에 맞춘 실제 크기(그림 축소에 끌려 작아지지 않게).
      final k = c.hasBoundedWidth ? (c.maxWidth / 430).clamp(.9, 1.35).toDouble() : 1.0;
      final bar = Padding(
        padding: const EdgeInsets.only(top: 4),
        child: ElemFigureBoost(boost: k, child: AnimatedBuilder(animation: _c, builder: (context, _) => Builder(builder: _controls))),
      );
      if (!c.hasBoundedHeight) {
        return Column(mainAxisSize: MainAxisSize.min, children: [AspectRatio(aspectRatio: design.width / design.height, child: stage), bar]);
      }
      // 낮고 넓은 칸(가로 폰): 단추를 오른쪽에 세로로 세워 그림이 칸 높이를 다 쓰게 한다.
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

TextStyle _ui(double size, {Color color = _ink, FontWeight w = FontWeight.w800}) =>
    TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: size, fontWeight: w, color: color, height: 1.1);

class _Stepper extends StatelessWidget {
  const _Stepper({required this.i, required this.ctl, required this.v, required this.k, required this.onSet});
  final int i;
  final _Ctl ctl;
  final int v;
  final double k;
  final ValueChanged<int> onSet;

  Widget _btn(String key, IconData icon, String tip, VoidCallback? on) => SizedBox(
        width: 34 * k,
        height: 34 * k,
        child: IconButton.outlined(
          key: ValueKey(key),
          tooltip: tip,
          padding: EdgeInsets.zero,
          iconSize: 18 * k,
          onPressed: on,
          icon: Icon(icon),
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 4 * k, vertical: 2 * k),
        decoration: BoxDecoration(color: _paper, borderRadius: BorderRadius.circular(20 * k), border: Border.all(color: _acc.withValues(alpha: .5))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _btn('u21-dec-$i', Icons.remove_rounded, '${ctl.label} 줄이기', v > ctl.min ? () => onSet(v - ctl.step) : null),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * k),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(ctl.label, style: _ui(11 * k, color: _soft)),
              Text(ctl.show(v), key: ValueKey('u21-val-$i'), style: _ui(14 * k, color: _acc, w: FontWeight.w900)),
            ]),
          ),
          _btn('u21-inc-$i', Icons.add_rounded, '${ctl.label} 늘리기', v < ctl.max ? () => onSet(v + ctl.step) : null),
        ]),
      );
}

class _DoButton extends StatelessWidget {
  const _DoButton({required this.label, required this.onTap, this.done = false});
  final String label;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) => _build(ElemFigureBoost.of(context));

  Widget _build(double k) => FilledButton.icon(
        key: ValueKey('u21-do-$label'),
        style: FilledButton.styleFrom(
          backgroundColor: done ? const Color(0xFFE5F4EC) : _acc,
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

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 380}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, [double w = 2]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
double _lerp(double a, double b, double t) => a + (b - a) * t;
Offset _olerp(Offset a, Offset b, double t) => Offset(_lerp(a.dx, b.dx, t), _lerp(a.dy, b.dy, t));

void _arrow(Canvas c, Offset from, Offset to, Color col, {double w = 3}) {
  final d = to - from;
  final len = d.distance;
  if (len < 1) return;
  final u = d / len;
  final head = math.min(11.0, len * .5);
  final base = to - u * head;
  c.drawLine(from, base, _stroke(col, w)..strokeCap = StrokeCap.butt);
  final n = Offset(-u.dy, u.dx);
  final p = Path()
    ..moveTo(to.dx, to.dy)
    ..lineTo(base.dx + n.dx * head * .55, base.dy + n.dy * head * .55)
    ..lineTo(base.dx - n.dx * head * .55, base.dy - n.dy * head * .55)
    ..close();
  c.drawPath(p, _fill(col));
}

/// 염색 분체 한 가닥(세로 막대).
void _rod(Canvas c, Offset at, double len, Color col, {double w = 6, double alpha = 1}) {
  if (alpha <= 0) return;
  c.drawLine(at - Offset(0, len / 2), at + Offset(0, len / 2), _stroke(col.withValues(alpha: alpha), w));
}

/// 복제된 염색체(염색 분체 두 가닥 + 동원체).
void _dup(Canvas c, Offset at, double len, Color col, {double gap = 4.5, double alpha = 1}) {
  _rod(c, at - Offset(gap, 0), len, col, alpha: alpha);
  _rod(c, at + Offset(gap, 0), len, col, alpha: alpha);
  if (alpha > 0) c.drawCircle(at, 3.4, _fill(_ink.withValues(alpha: .8 * alpha)));
}

/// 가운데 [center] 의 세포가 가로로 둘로 나뉘는 모습(k = 0 하나 · 1 완전히 둘). 두 타원의 바깥 테두리만 그린다.
void _splitCell(Canvas c, Offset center, double w, double h, double k, {double move = 90, double shrink = 125}) {
  final cw = w - shrink * k;
  final a = Rect.fromCenter(center: center - Offset(move * k, 0), width: cw, height: h);
  final b = Rect.fromCenter(center: center + Offset(move * k, 0), width: cw, height: h);
  c.drawOval(a, _fill(_cell));
  c.drawOval(b, _fill(_cell));
  final full = Path()..addRect(const Rect.fromLTWH(-50, -50, 800, 500));
  final pa = Path()..addOval(a);
  final pb = Path()..addOval(b);
  c.save();
  c.clipPath(Path.combine(PathOperation.difference, full, pb));
  c.drawOval(a, _stroke(_cellLine, 2.4));
  c.restore();
  c.save();
  c.clipPath(Path.combine(PathOperation.difference, full, pa));
  c.drawOval(b, _stroke(_cellLine, 2.4));
  c.restore();
}

/// 아래 단계 칩 줄(지금 단계는 학년 색으로 채움).
void _chips(Canvas c, List<String> names, int now, double y, {double x0 = 8, double x1 = 392}) {
  // 긴 이름(「세포질 분열」)은 칸을 넓게: 글자 수에 따라 몫을 나눈다.
  double share(String n) => n.length <= 3 ? 1 : 1 + (n.length - 3) * .22;
  final total = names.fold<double>(0, (a, n) => a + share(n));
  var x = x0;
  for (var i = 0; i < names.length; i++) {
    final w = (x1 - x0) * share(names[i]) / total;
    final r = Rect.fromLTWH(x + 2, y - 12, w - 4, 24);
    x += w;
    final on = i == now;
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _fill(on ? _acc : _paper));
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _stroke(_acc.withValues(alpha: on ? 1 : .45), 1.4));
    _text(c, names[i], r.center, size: 12, color: on ? Colors.white : _soft, maxW: w - 8);
  }
}

void _banner(Canvas c, String s, {double y = 16}) => _text(c, s, Offset(200, y), size: 14, color: _acc, w: FontWeight.w900, maxW: 384);

/// 완두 한 알(둥근 · 주름진).
void _peaDraw(Canvas c, Offset at, double r, {bool wrinkled = false}) {
  if (!wrinkled) {
    c.drawCircle(at, r, _fill(_pea));
    c.drawCircle(at, r, _stroke(_peaLine, 1.6));
    c.drawCircle(at - Offset(r * .35, r * .35), r * .22, _fill(Colors.white.withValues(alpha: .55)));
    return;
  }
  final p = Path();
  const n = 9;
  for (var i = 0; i <= n * 4; i++) {
    final a = i / (n * 4) * math.pi * 2;
    final rr = r * (.86 + .1 * math.sin(a * n));
    final o = at + Offset(math.cos(a) * rr, math.sin(a) * rr);
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  p.close();
  c.drawPath(p, _fill(const Color(0xFFCDB04A)));
  c.drawPath(p, _stroke(_peaLine, 1.6));
  for (var i = 0; i < 3; i++) {
    final a = i * 2.1;
    c.drawLine(at + Offset(math.cos(a) * r * .2, math.sin(a) * r * .2), at + Offset(math.cos(a) * r * .6, math.sin(a) * r * .6), _stroke(_peaLine.withValues(alpha: .6), 1.2));
  }
}

/// 가계도 기호(□ 남자 · ○ 여자). [shade] 형질이 나타남 · [carrier] 보인자(가운데 점).
void _person(Canvas c, Offset at, {required bool male, bool shade = false, bool carrier = false, double r = 13, bool unknown = false}) {
  final col = unknown ? _soft.withValues(alpha: .5) : _ink;
  final fill = shade ? _acc : _paper;
  if (male) {
    final rect = Rect.fromCenter(center: at, width: r * 2, height: r * 2);
    c.drawRect(rect, _fill(fill));
    c.drawRect(rect, _stroke(col, 2)..strokeCap = StrokeCap.butt);
  } else {
    c.drawCircle(at, r, _fill(fill));
    c.drawCircle(at, r, _stroke(col, 2));
  }
  if (carrier) c.drawCircle(at, r * .38, _fill(_acc));
  if (unknown) _text(c, '?', at, size: 13, color: _soft);
}

// ───────────────────────── 세포 모형(표면적 ÷ 부피) ─────────────────────────

/// 정육면체(앞면 왼쪽 아래 [o], 한 변 [s] 픽셀, 면마다 [n] × [n] 칸).
void _isoCube(Canvas c, Offset o, double s, int n, {Color face = const Color(0xFFF6D9B0), Color line = _cellLine}) {
  final d = Offset(s * .42, -s * .32);
  final front = Rect.fromLTWH(o.dx, o.dy - s, s, s);
  final top = Path()
    ..moveTo(o.dx, o.dy - s)
    ..lineTo(o.dx + d.dx, o.dy - s + d.dy)
    ..lineTo(o.dx + s + d.dx, o.dy - s + d.dy)
    ..lineTo(o.dx + s, o.dy - s)
    ..close();
  final side = Path()
    ..moveTo(o.dx + s, o.dy)
    ..lineTo(o.dx + s + d.dx, o.dy + d.dy)
    ..lineTo(o.dx + s + d.dx, o.dy - s + d.dy)
    ..lineTo(o.dx + s, o.dy - s)
    ..close();
  c.drawRect(front, _fill(face));
  c.drawPath(top, _fill(Color.lerp(face, Colors.white, .35)!));
  c.drawPath(side, _fill(Color.lerp(face, _cellLine, .25)!));
  final g = _stroke(line.withValues(alpha: .45), 1);
  for (var i = 1; i < n; i++) {
    final f = i / n;
    c.drawLine(Offset(o.dx + s * f, o.dy), Offset(o.dx + s * f, o.dy - s), g);
    c.drawLine(Offset(o.dx, o.dy - s * f), Offset(o.dx + s, o.dy - s * f), g);
    c.drawLine(Offset(o.dx + s * f, o.dy - s), Offset(o.dx + s * f + d.dx, o.dy - s + d.dy), g);
    c.drawLine(Offset(o.dx + d.dx * f, o.dy - s + d.dy * f), Offset(o.dx + s + d.dx * f, o.dy - s + d.dy * f), g);
    c.drawLine(Offset(o.dx + s + d.dx * f, o.dy + d.dy * f), Offset(o.dx + s + d.dx * f, o.dy - s + d.dy * f), g);
    c.drawLine(Offset(o.dx + s, o.dy - s * f), Offset(o.dx + s + d.dx, o.dy - s * f + d.dy), g);
  }
  final b = _stroke(line, 1.8);
  c.drawRect(front, b..strokeCap = StrokeCap.butt);
  c.drawPath(top, b);
  c.drawPath(side, b);
}

class _CubePainter extends CustomPainter {
  _CubePainter(this.a);
  final int a;
  static int area(int a) => 6 * a * a;
  static int vol(int a) => a * a * a;

  @override
  void paint(Canvas c, Size s) {
    const u = 36.0;
    final side = a * u;
    _isoCube(c, Offset(96 - side / 2, 186), side, a);
    _text(c, '한 변 $a cm', const Offset(104, 204), size: 14, color: _acc, w: FontWeight.w900);
    final sa = area(a), v = vol(a);
    final r = sa ~/ v;
    const x0 = 214.0;
    _text(c, '표면적 = $a × $a × 6 = $sa cm²', const Offset(x0, 30), size: 13, center: false, maxW: 182);
    _text(c, '부피 = $a × $a × $a = $v cm³', const Offset(x0, 90), size: 13, center: false, maxW: 182);
    // 막대 비교(최대 54)
    void bar(double y, int val, Color col) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x0, y, 176, 14), const Radius.circular(7)), _fill(const Color(0xFFF0E6D6)));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x0, y, math.max(6, 176 * val / 54), 14), const Radius.circular(7)), _fill(col));
    }

    bar(54, sa, const Color(0xFFE0A04A));
    bar(114, v, const Color(0xFF8C6BC8));
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(x0, 146, 178, 54), const Radius.circular(12));
    c.drawRRect(box, _fill(_acc.withValues(alpha: .1)));
    c.drawRRect(box, _stroke(_acc, 1.6));
    _text(c, '표면적 ÷ 부피', const Offset(x0 + 89, 162), size: 12, color: _soft);
    _text(c, '$sa ÷ $v = $r', const Offset(x0 + 89, 184), size: 17, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _CubePainter o) => o.a != a;
}

class _CutPainter extends CustomPainter {
  const _CutPainter();
  @override
  void paint(Canvas c, Size s) {
    _isoCube(c, const Offset(36, 170), 84, 2);
    _text(c, '한 변 2 cm · 1개', const Offset(90, 196), size: 13, color: _ink);
    _text(c, '24 cm² · 8 cm³', const Offset(90, 216), size: 13, color: _acc, w: FontWeight.w900);
    _arrow(c, const Offset(158, 118), const Offset(206, 118), _acc, w: 3.4);
    _text(c, '자르기', const Offset(182, 100), size: 12, color: _soft);
    // 8조각(2 × 2 × 2, 조금씩 띄움)
    const cs = 36.0;
    for (final (dx, dy) in const [(1.0, 1.0), (0.0, 1.0), (1.0, 0.0), (0.0, 0.0)]) {
      for (final back in [1.0, 0.0]) {
        final o = Offset(222 + dx * (cs + 12) + back * 18, 170 - dy * (cs + 10) - back * 14);
        _isoCube(c, o, cs, 1);
      }
    }
    _text(c, '한 변 1 cm · 8개', const Offset(300, 196), size: 13, color: _ink);
    _text(c, '6 × 8 = 48 cm² · 8 cm³', const Offset(300, 216), size: 13, color: _acc, w: FontWeight.w900, maxW: 190);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 핵 → 염색체 → DNA → 유전자 ─────────────────────────

class _DnaPainter extends CustomPainter {
  const _DnaPainter();
  @override
  void paint(Canvas c, Size s) {
    // ① 세포와 핵
    c.drawCircle(const Offset(52, 112), 42, _fill(_cell));
    c.drawCircle(const Offset(52, 112), 42, _stroke(_cellLine, 2));
    c.drawCircle(const Offset(52, 112), 22, _fill(_nuc));
    c.drawCircle(const Offset(52, 112), 22, _stroke(_cellLine, 1.6));
    for (final (o, col) in const [(Offset(44, 106), _pa), (Offset(58, 118), _ma), (Offset(56, 102), _pa)]) {
      _dup(c, o, 10, col, gap: 2.2);
    }
    _text(c, '세포 · 핵', const Offset(52, 172), size: 13, color: _ink);
    _arrow(c, const Offset(98, 112), const Offset(124, 112), _soft);
    // ② 염색체
    _dup(c, const Offset(158, 112), 70, _pa, gap: 7);
    _text(c, '염색체', const Offset(158, 172), size: 13, color: _ink);
    _text(c, 'DNA + 단백질', const Offset(148, 192), size: 11, color: _soft);
    // 확대 표시
    c.drawRect(const Rect.fromLTWH(144, 90, 14, 16), _stroke(_acc, 1.6)..strokeCap = StrokeCap.butt);
    c.drawLine(const Offset(158, 90), const Offset(210, 52), _stroke(_acc.withValues(alpha: .6), 1.2));
    c.drawLine(const Offset(158, 106), const Offset(210, 172), _stroke(_acc.withValues(alpha: .6), 1.2));
    // ③ DNA 이중 나선(가로)
    final top = Path(), bot = Path();
    for (var i = 0; i <= 160; i++) {
      final x = 214 + i * 1.12;
      final y = 112 + math.sin(i / 160 * math.pi * 4) * 22;
      final y2 = 112 - math.sin(i / 160 * math.pi * 4) * 22;
      i == 0 ? top.moveTo(x, y) : top.lineTo(x, y);
      i == 0 ? bot.moveTo(x, y2) : bot.lineTo(x, y2);
    }
    // 유전자 구간 강조
    final gene = RRect.fromRectAndRadius(const Rect.fromLTWH(286, 80, 58, 64), const Radius.circular(10));
    c.drawRRect(gene, _fill(_acc.withValues(alpha: .14)));
    for (var i = 0; i <= 160; i += 8) {
      final x = 214 + i * 1.12;
      final y = 112 + math.sin(i / 160 * math.pi * 4) * 22;
      c.drawLine(Offset(x, y), Offset(x, 224 - y), _stroke(_soft.withValues(alpha: .5), 1.4));
    }
    c.drawPath(top, _stroke(_pa, 3));
    c.drawPath(bot, _stroke(_green, 3));
    c.drawRRect(gene, _stroke(_acc, 2));
    _text(c, 'DNA', const Offset(276, 172), size: 13, color: _ink);
    _text(c, '유전 정보를 담은 물질', const Offset(276, 192), size: 11, color: _soft, maxW: 130);
    _text(c, '유전자', const Offset(315, 66), size: 14, color: _acc, w: FontWeight.w900);
    _text(c, 'DNA의 한 부분', const Offset(315, 44), size: 11, color: _acc, maxW: 110);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 상동 염색체 · 염색 분체 ─────────────────────────

class _PairPainter extends CustomPainter {
  const _PairPainter();
  @override
  void paint(Canvas c, Size s) {
    // 복제 전
    _text(c, '복제 전', const Offset(92, 18), size: 13, color: _soft);
    _rod(c, const Offset(62, 110), 110, _pa, w: 9);
    _rod(c, const Offset(122, 110), 110, _ma, w: 9);
    for (final (x, g, dx) in const [(62.0, 'A', -16.0), (122.0, 'a', 16.0)]) {
      c.drawRect(Rect.fromCenter(center: Offset(x, 92), width: 13, height: 10), _fill(Colors.white));
      _text(c, g, Offset(x + dx, 92), size: 13, color: _ink, w: FontWeight.w900);
    }
    _text(c, '아버지', const Offset(56, 178), size: 11, color: _pa);
    _text(c, '어머니', const Offset(128, 178), size: 11, color: _ma);
    _text(c, '같은 자리 · 대립 유전자', const Offset(92, 202), size: 11, color: _soft, maxW: 170);
    _arrow(c, const Offset(152, 110), const Offset(204, 110), _acc);
    _text(c, 'DNA 복제', const Offset(178, 132), size: 12, color: _acc);
    // 복제 뒤
    _text(c, '복제 뒤', const Offset(292, 18), size: 13, color: _soft);
    for (final (x, col) in const [(250.0, _pa), (334.0, _ma)]) {
      _rod(c, Offset(x - 8, 110), 110, col, w: 9);
      _rod(c, Offset(x + 8, 110), 110, col, w: 9);
      c.drawCircle(Offset(x, 110), 5, _fill(_ink));
    }
    // 염색 분체 괄호(파란 염색체 두 가닥)
    c.drawLine(const Offset(236, 44), const Offset(264, 44), _stroke(_green, 2));
    c.drawLine(const Offset(236, 44), const Offset(236, 52), _stroke(_green, 2));
    c.drawLine(const Offset(264, 44), const Offset(264, 52), _stroke(_green, 2));
    _text(c, '염색 분체 · 정보 같음', const Offset(250, 32), size: 11, color: _green, maxW: 150);
    // 상동 염색체 괄호(두 염색체)
    c.drawLine(const Offset(236, 178), const Offset(348, 178), _stroke(_acc, 2));
    c.drawLine(const Offset(236, 178), const Offset(236, 170), _stroke(_acc, 2));
    c.drawLine(const Offset(348, 178), const Offset(348, 170), _stroke(_acc, 2));
    _text(c, '상동 염색체 · 정보 다를 수 있음', const Offset(292, 196), size: 11, color: _acc, maxW: 190);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 사람의 염색체 23쌍 ─────────────────────────

class _KaryoPainter extends CustomPainter {
  const _KaryoPainter({required this.male});
  final bool male;
  @override
  void paint(Canvas c, Size s) {
    const rows = [(1, 8), (9, 16), (17, 22)];
    for (var r = 0; r < rows.length; r++) {
      final (a, b) = rows[r];
      final y = 40.0 + r * 60;
      for (var n = a; n <= b; n++) {
        final i = n - a;
        final x = 30.0 + i * 46;
        final len = 36 - (n - 1) * 1.1;
        _rod(c, Offset(x - 5, y), len, const Color(0xFF8A7A66), w: 5);
        _rod(c, Offset(x + 5, y), len, const Color(0xFF8A7A66), w: 5);
        _text(c, '$n', Offset(x, y + 26), size: 11, color: _soft);
      }
    }
    // 성염색체
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(300, 158, 92, 64), const Radius.circular(12));
    c.drawRRect(box, _fill(_acc.withValues(alpha: .1)));
    c.drawRRect(box, _stroke(_acc, 1.8));
    _rod(c, const Offset(334, 184), 30, _ma, w: 5);
    if (male) {
      _rod(c, const Offset(352, 192), 14, _pa, w: 5);
    } else {
      _rod(c, const Offset(352, 184), 30, _ma, w: 5);
    }
    _text(c, male ? 'X  Y' : 'X  X', const Offset(344, 210), size: 12, color: _acc, w: FontWeight.w900);
    _text(c, '성염색체', const Offset(346, 148), size: 12, color: _acc, w: FontWeight.w900);
    _text(c, '상염색체 22쌍(44개)', const Offset(150, 214), size: 13, color: _ink, maxW: 240);
  }

  @override
  bool shouldRepaint(covariant _KaryoPainter o) => o.male != male;
}

// ───────────────────────── 체세포 분열 ─────────────────────────

/// 염색체 4개(긴 것 한 쌍 · 짧은 것 한 쌍, 파랑 = 아버지 · 빨강 = 어머니).
const _chromLen = [30.0, 30.0, 18.0, 18.0];
const _chromCol = [_pa, _ma, _pa, _ma];

class _MitosisPainter extends CustomPainter {
  _MitosisPainter(this.t);
  final double t;

  static const phases = ['간기', '전기', '중기', '후기', '말기', '세포질 분열'];
  static const notes = [
    '간기 · DNA를 복제해요',
    '전기 · 핵막이 사라지고 염색체가 나타나요',
    '중기 · 염색체가 가운데에 한 줄로',
    '후기 · 염색 분체가 양쪽 끝으로',
    '말기 · 핵막이 다시 생겨 핵이 2개',
    '세포질 분열 · 딸세포 2개(염색체 4개씩)',
  ];
  static const scatter = [Offset(160, 96), Offset(240, 132), Offset(178, 146), Offset(236, 90)];
  static const plate = [Offset(200, 70), Offset(200, 104), Offset(200, 134), Offset(200, 158)];

  /// 지금 단계(0 ~ 5).
  static int phaseOf(double t) => math.min(5, (t * 6).floor());

  @override
  void paint(Canvas c, Size s) {
    final p = t * 6;
    final pro = _seg(p, 1, 1.7), meta = _seg(p, 2, 2.7), ana = _seg(p, 3, 3.7), telo = _seg(p, 4, 4.7), cyto = _seg(p, 5, 5.7);
    const center = Offset(200, 114);
    _splitCell(c, center, 300, 150, telo * .6 + cyto * .4);
    // 간기 핵(실 모양 염색사) → 전기에 사라짐
    final nucA = 1 - pro;
    if (nucA > 0) {
      c.drawCircle(center, 50, _fill(_nuc.withValues(alpha: nucA)));
      c.drawCircle(center, 50, _stroke(_cellLine.withValues(alpha: nucA), 1.6));
      for (var k = 0; k < 4; k++) {
        final path = Path();
        for (var i = 0; i <= 40; i++) {
          final x = 166 + i * 1.7;
          final y = 92 + k * 14 + math.sin(i / 40 * math.pi * 3 + k) * 6;
          i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        c.drawPath(path, _stroke(_chromCol[k].withValues(alpha: .55 * nucA), 1.4));
      }
    }
    // 말기 · 세포질 분열: 새 핵막
    if (telo > 0) {
      for (final x in [105.0, 295.0]) {
        c.drawCircle(Offset(x, 112), 40, _fill(_nuc.withValues(alpha: .8 * telo)));
        c.drawCircle(Offset(x, 112), 40, _stroke(_cellLine.withValues(alpha: telo), 1.6));
      }
    }
    // 염색체
    if (pro > 0) {
      for (var i = 0; i < 4; i++) {
        final base = _olerp(scatter[i], plate[i], meta);
        final len = _chromLen[i] * (1 - .3 * telo);
        final y = 112 + (base.dy - 112) * (1 - .5 * telo);
        if (ana <= 0) {
          _dup(c, Offset(base.dx, y), len, _chromCol[i], alpha: pro);
        } else {
          for (final side in [-1.0, 1.0]) {
            // 말기에는 새 핵 안에서 염색체가 옆으로 퍼진다(한 줄로 겹쳐 보이지 않게).
            final x = base.dx + side * (4.5 + 90.5 * ana) + (i - 1.5) * 15 * telo;
            _rod(c, Offset(x, y), len, _chromCol[i]);
            c.drawCircle(Offset(x, y), 3, _fill(_ink.withValues(alpha: .8)));
          }
        }
      }
      // 중기: 가운데 선(적도판 자리)
      if (meta > 0 && ana < 1) {
        c.drawLine(const Offset(200, 46), const Offset(200, 182), _stroke(_acc.withValues(alpha: .35 * meta * (1 - ana)), 1.4)..strokeCap = StrokeCap.butt);
      }
    }
    if (cyto >= 1) {
      _text(c, '4개', const Offset(105, 170), size: 13, color: _acc, w: FontWeight.w900);
      _text(c, '4개', const Offset(295, 170), size: 13, color: _acc, w: FontWeight.w900);
    }
    final now = phaseOf(t);
    _banner(c, notes[now]);
    _chips(c, phases, now, 220);
  }

  @override
  bool shouldRepaint(covariant _MitosisPainter o) => o.t != t;
}

// ───────────────────────── 양파 뿌리 끝 관찰 ─────────────────────────

class _OnionPainter extends CustomPainter {
  const _OnionPainter();
  static const steps = [('고정', '고정액', '모습 그대로'), ('해리', '묽은 염산', '조직 물렁하게'), ('염색', '아세트산 카민', '핵을 붉게'), ('분리', '해부 침', '잘게 찢기'), ('압착', '덮개 유리', '한 층으로 펴기')];
  @override
  void paint(Canvas c, Size s) {
    const w = 72.0;
    for (var i = 0; i < steps.length; i++) {
      final x = 8 + i * 79.0;
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, 14, w, 192), const Radius.circular(12));
      c.drawRRect(r, _fill(_paper));
      c.drawRRect(r, _stroke(_acc.withValues(alpha: .55), 1.6));
      final cx = x + w / 2;
      c.drawCircle(Offset(cx, 34), 12, _fill(_acc));
      _text(c, '${i + 1}', Offset(cx, 34), size: 13, color: Colors.white, w: FontWeight.w900);
      _text(c, steps[i].$1, Offset(cx, 60), size: 15, color: _acc, w: FontWeight.w900);
      _icon(c, i, Offset(cx, 100));
      _text(c, steps[i].$2, Offset(cx, 142), size: 12, color: _ink, w: FontWeight.w700, maxW: w - 4);
      _text(c, steps[i].$3, Offset(cx, 188), size: 11, color: _soft, maxW: w - 4);
      if (i < steps.length - 1) _arrow(c, Offset(x + w + 1, 100), Offset(x + w + 7, 100), _acc, w: 2);
    }
  }

  void _icon(Canvas c, int i, Offset o) {
    switch (i) {
      case 0: // 병 속 뿌리 끝
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 26, height: 40), const Radius.circular(5)), _fill(const Color(0xFFDDEBF5)));
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 26, height: 40), const Radius.circular(5)), _stroke(_soft, 1.6));
        c.drawLine(o + const Offset(-4, -6), o + const Offset(2, 12), _stroke(const Color(0xFFF3EBD6), 4));
      case 1: // 비커
        final b = Path()
          ..moveTo(o.dx - 16, o.dy - 18)
          ..lineTo(o.dx - 14, o.dy + 18)
          ..lineTo(o.dx + 14, o.dy + 18)
          ..lineTo(o.dx + 16, o.dy - 18);
        c.drawRect(Rect.fromLTRB(o.dx - 14.5, o.dy, o.dx + 14, o.dy + 18), _fill(const Color(0xFFCFE3F0)));
        c.drawPath(b, _stroke(_soft, 1.8));
      case 2: // 스포이트 · 붉은 방울
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o - const Offset(0, 10), width: 10, height: 28), const Radius.circular(4)), _fill(const Color(0xFFE6E0D6)));
        c.drawCircle(o - const Offset(0, 26), 7, _fill(_soft));
        c.drawCircle(o + const Offset(0, 14), 5, _fill(const Color(0xFFC0263B)));
      case 3: // 해부 침
        c.drawLine(o + const Offset(-16, -16), o + const Offset(12, 12), _stroke(_soft, 2.2));
        c.drawLine(o + const Offset(-18, -18), o + const Offset(-8, -8), _stroke(_ink, 5));
        c.drawRect(Rect.fromCenter(center: o + const Offset(0, 18), width: 40, height: 6), _fill(const Color(0xFFDDEBF5)));
      default: // 덮개 유리 누르기
        c.drawRect(Rect.fromCenter(center: o + const Offset(0, 14), width: 44, height: 7), _fill(const Color(0xFFDDEBF5)));
        c.drawRect(Rect.fromCenter(center: o + const Offset(0, 8), width: 26, height: 3), _fill(_soft));
        _arrow(c, o - const Offset(0, 22), o + const Offset(0, 2), _acc);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 생식세포 분열 ─────────────────────────

class _MeiosisPainter extends CustomPainter {
  _MeiosisPainter(this.t);
  final double t;

  static const phases = ['시작', '짝짓기', '1분열', '2분열'];
  static const k0 = [Offset(152, 96), Offset(248, 138), Offset(172, 148), Offset(236, 88)];
  // 짝짓기(2가 염색체): 긴 쌍은 위, 짧은 쌍은 아래. 왼쪽으로 갈 것: 0(파랑 긴) · 3(빨강 짧은)
  static const k1 = [Offset(189, 90), Offset(211, 90), Offset(211, 142), Offset(189, 142)];
  static const k2 = [Offset(110, 96), Offset(290, 96), Offset(290, 138), Offset(110, 138)];

  /// 지금 단계(0 시작 · 1 짝짓기 · 2 1분열 · 3 2분열).
  static int phaseOf(double t) {
    final p = t * 4;
    if (p <= 0) return 0;
    if (p < 1) return 1;
    if (p < 2.3) return 2;
    return 3;
  }

  @override
  void paint(Canvas c, Size s) {
    final p = t * 4;
    final pair = _seg(p, .1, .9), m1 = _seg(p, 1, 1.8), m2 = _seg(p, 2.3, 3.1);
    if (m2 <= 0) {
      _splitCell(c, const Offset(200, 114), 300, 150, m1);
    } else {
      for (final x in [110.0, 290.0]) {
        _splitCell(c, Offset(x, 114), 175, 150 - 30 * m2, m2, move: 45, shrink: 87);
      }
    }
    for (var i = 0; i < 4; i++) {
      final at = m1 > 0 ? _olerp(k1[i], k2[i], m1) : _olerp(k0[i], k1[i], pair);
      if (m2 <= 0) {
        _dup(c, at, _chromLen[i], _chromCol[i]);
      } else {
        for (final side in [-1.0, 1.0]) {
          final x = at.dx + side * (4.5 + 40.5 * m2);
          _rod(c, Offset(x, at.dy), _chromLen[i], _chromCol[i]);
          c.drawCircle(Offset(x, at.dy), 3, _fill(_ink.withValues(alpha: .8)));
        }
      }
    }
    if (pair >= 1 && m1 <= 0) {
      for (final y in [90.0, 142.0]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(200, y), width: 46, height: 42), const Radius.circular(10)), _stroke(_acc, 1.6));
      }
      _text(c, '2가 염색체', const Offset(266, 116), size: 12, color: _acc, w: FontWeight.w900);
    }
    if (m1 >= 1 && m2 <= 0) {
      _text(c, '2개', const Offset(110, 174), size: 13, color: _acc, w: FontWeight.w900);
      _text(c, '2개', const Offset(290, 174), size: 13, color: _acc, w: FontWeight.w900);
    }
    if (m2 >= 1) {
      for (final x in [65.0, 155.0, 245.0, 335.0]) {
        _text(c, '2개', Offset(x, 172), size: 13, color: _acc, w: FontWeight.w900);
      }
    }
    final now = phaseOf(t);
    final note = switch (now) {
      0 => '생식세포 분열 전 · 염색체 4개(복제됨)',
      1 => '상동 염색체끼리 짝 · 2가 염색체',
      2 => '1분열 · 상동 염색체가 갈라져요 → 2개씩',
      _ => m2 >= 1 ? '딸세포 4개 · 염색체 2개씩(절반)' : '2분열 · 염색 분체가 갈라져요',
    };
    _banner(c, note);
    _chips(c, phases, now, 220, x0: 60, x1: 340);
  }

  @override
  bool shouldRepaint(covariant _MeiosisPainter o) => o.t != t;
}

// ───────────────────────── 수정 ─────────────────────────

class _FertPainter extends CustomPainter {
  const _FertPainter();
  @override
  void paint(Canvas c, Size s) {
    const y = 104.0;
    // 정자
    c.drawOval(Rect.fromCenter(center: const Offset(46, y), width: 22, height: 15), _fill(const Color(0xFFDCE7F7)));
    c.drawOval(Rect.fromCenter(center: const Offset(46, y), width: 22, height: 15), _stroke(_pa, 1.8));
    final tail = Path()..moveTo(35, y);
    for (var i = 0; i <= 20; i++) {
      tail.lineTo(35 - i * 1.3, y + math.sin(i / 20 * math.pi * 3) * 4);
    }
    c.drawPath(tail, _stroke(_pa, 1.6));
    _text(c, '정자', const Offset(34, 140), size: 13);
    _text(c, '23개', const Offset(34, 160), size: 13, color: _pa, w: FontWeight.w900);
    _text(c, '+', const Offset(78, y), size: 20, color: _soft);
    // 난자
    c.drawCircle(const Offset(124, y), 34, _fill(const Color(0xFFFBE3DD)));
    c.drawCircle(const Offset(124, y), 34, _stroke(_ma, 1.8));
    c.drawCircle(const Offset(124, y), 10, _fill(_nuc));
    _text(c, '난자', const Offset(124, 160), size: 13);
    _text(c, '23개', const Offset(124, 180), size: 13, color: _ma, w: FontWeight.w900);
    _arrow(c, const Offset(164, y), const Offset(190, y), _acc);
    _text(c, '수정', const Offset(177, y - 16), size: 11, color: _acc);
    // 수정란
    c.drawCircle(const Offset(232, y), 34, _fill(_cell));
    c.drawCircle(const Offset(232, y), 34, _stroke(_cellLine, 1.8));
    c.drawCircle(const Offset(232, y), 11, _fill(_nuc));
    _text(c, '수정란', const Offset(232, 160), size: 13);
    _text(c, '46개', const Offset(232, 180), size: 13, color: _acc, w: FontWeight.w900);
    _arrow(c, const Offset(272, y), const Offset(298, y), _acc);
    _text(c, '난할', const Offset(285, y - 16), size: 11, color: _acc);
    // 2세포 · 4세포
    c.drawCircle(const Offset(346, y), 34, _stroke(_cellLine.withValues(alpha: .6), 1.4));
    for (final o in const [Offset(-15, -15), Offset(15, -15), Offset(-15, 15), Offset(15, 15)]) {
      c.drawCircle(const Offset(346, y) + o, 15, _fill(_cell));
      c.drawCircle(const Offset(346, y) + o, 15, _stroke(_cellLine, 1.4));
    }
    _text(c, '발생 시작', const Offset(346, 160), size: 13);
    _text(c, '46개씩', const Offset(346, 180), size: 13, color: _acc, w: FontWeight.w900);
    _text(c, '염색체 수', const Offset(200, 24), size: 12, color: _soft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 난할 ─────────────────────────

class _CleavePainter extends CustomPainter {
  _CleavePainter(this.n, this.t, {this.quiz = false});
  final int n;
  final double t;

  /// 문제 그림: 세포 하나의 염색체 수를 가린다(답을 미리 보이지 않게).
  final bool quiz;

  /// 지금 보여 주는 분열 횟수.
  static int shown(int n, double t) => t <= 0 ? 0 : math.min(n, (t * n + 1e-6).floor());

  @override
  void paint(Canvas c, Size s) {
    final d = shown(n, t);
    final cnt = 1 << d;
    const o = Offset(112, 112);
    c.drawCircle(o, 84, _stroke(_cellLine.withValues(alpha: .6), 1.6));
    final frac = t <= 0 || d >= n ? 0.0 : t * n - d;
    final pop = 1 - .12 * math.sin(math.pi * frac);
    if (cnt == 1) {
      c.drawCircle(o, 74 * pop, _fill(_cell));
      c.drawCircle(o, 74 * pop, _stroke(_cellLine, 1.8));
      c.drawCircle(o, 16, _fill(_nuc));
    } else {
      final cols = cnt == 2 ? 2 : (math.sqrt(cnt)).ceil();
      final rows = (cnt / cols).ceil();
      final span = cnt == 2 ? 148.0 : (cnt <= 4 ? 132.0 : 120.0);
      final cell = span / math.max(cols, rows);
      final r = cell / 2 * .94 * pop;
      var k = 0;
      for (var row = 0; row < rows; row++) {
        final inRow = math.min(cols, cnt - row * cols);
        for (var col = 0; col < inRow; col++) {
          final x = o.dx + (col - (inRow - 1) / 2) * cell;
          final y = o.dy + (row - (rows - 1) / 2) * cell;
          c.drawCircle(Offset(x, y), r, _fill(_cell));
          c.drawCircle(Offset(x, y), r, _stroke(_cellLine, 1.6));
          c.drawCircle(Offset(x, y), math.max(2.5, r * .22), _fill(_nuc));
          k++;
        }
      }
      assert(k == cnt);
    }
    const x0 = 222.0;
    _text(c, d == 0 ? '수정란' : '분열 $d번', const Offset(x0, 26), size: 15, color: _acc, w: FontWeight.w900, center: false);
    _text(c, '세포 수 · $cnt개', const Offset(x0, 62), size: 14, center: false);
    _text(c, '세포 하나 크기', const Offset(x0, 96), size: 13, color: _soft, center: false);
    final bw = 160.0 / math.sqrt(cnt.toDouble());
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x0, 120, 160, 12), const Radius.circular(6)), _fill(const Color(0xFFF0E6D6)));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x0, 120, bw, 12), const Radius.circular(6)), _fill(_acc));
    _text(c, d == 0 ? '가장 커요' : '점점 작아져요', const Offset(x0, 148), size: 12, color: _soft, center: false);
    _text(c, quiz ? '세포 하나의 염색체 · ?' : '염색체 · 46개씩', const Offset(x0, 182), size: 14, color: _acc, w: FontWeight.w900, center: false, maxW: 172);
  }

  @override
  bool shouldRepaint(covariant _CleavePainter o) => o.n != n || o.t != t || o.quiz != quiz;
}

// ───────────────────────── 형질 · 대립 형질 · 대립 유전자 ─────────────────────────

class _TermsPainter extends CustomPainter {
  const _TermsPainter();
  @override
  void paint(Canvas c, Size s) {
    _peaDraw(c, const Offset(70, 96), 32);
    _peaDraw(c, const Offset(188, 96), 32, wrinkled: true);
    _text(c, '둥근 모양', const Offset(70, 148), size: 13);
    _text(c, 'R · 우성', const Offset(70, 168), size: 13, color: _acc, w: FontWeight.w900);
    _text(c, '주름진 모양', const Offset(188, 148), size: 13);
    _text(c, 'r · 열성', const Offset(188, 168), size: 13, color: _acc, w: FontWeight.w900);
    c.drawLine(const Offset(40, 46), const Offset(218, 46), _stroke(_acc, 2));
    c.drawLine(const Offset(40, 46), const Offset(40, 54), _stroke(_acc, 2));
    c.drawLine(const Offset(218, 46), const Offset(218, 54), _stroke(_acc, 2));
    _text(c, '대립 형질 · 콩 모양', const Offset(129, 30), size: 13, color: _acc, w: FontWeight.w900);
    // 상동 염색체의 같은 자리
    _rod(c, const Offset(298, 110), 120, _pa, w: 10);
    _rod(c, const Offset(346, 110), 120, _ma, w: 10);
    for (final (x, g) in const [(298.0, 'R'), (346.0, 'r')]) {
      c.drawRect(Rect.fromCenter(center: Offset(x, 96), width: 14, height: 12), _fill(Colors.white));
      _text(c, g, Offset(x + 16, 96), size: 14, color: _ink, w: FontWeight.w900);
    }
    _text(c, '대립 유전자', const Offset(326, 186), size: 13, color: _acc, w: FontWeight.w900);
    _text(c, '상동 염색체의 같은 자리', const Offset(322, 206), size: 11, color: _soft, maxW: 160);
    _text(c, '유전자형 RR · Rr → 둥근 · rr → 주름진', const Offset(200, 238), size: 12, color: _soft, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 교배 · 네 칸 ─────────────────────────

List<String> _gametes(String g) => [g[0], g[1]];
String _child(String a, String b) => a.toUpperCase() == a ? '$a$b' : '$b$a';
bool _dominant(String g) => g.contains(RegExp('[A-Z]'));

/// 시험용: 두 부모의 자손 4칸 유전자형 개수(정렬된 표기 → 칸 수).
Map<String, int> u21CrossCounts(String p1, String p2) {
  final m = <String, int>{};
  for (final b in _gametes(p2)) {
    for (final a in _gametes(p1)) {
      final k = _child(a, b);
      m[k] = (m[k] ?? 0) + 1;
    }
  }
  return m;
}

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

/// 시험용: 표현형 비 문장(예: 「둥근 : 주름진 = 3 : 1」 · 「모두 둥근」).
String u21PhenoLine(String p1, String p2, {String dom = '둥근', String rec = '주름진'}) {
  var d = 0, r = 0;
  u21CrossCounts(p1, p2).forEach((k, v) => _dominant(k) ? d += v : r += v);
  if (r == 0) return '모두 $dom';
  if (d == 0) return '모두 $rec';
  final g = _gcd(d, r);
  return '$dom : $rec = ${d ~/ g} : ${r ~/ g}';
}

/// 시험용: 유전자형 비 문장(예: 「RR : Rr : rr = 1 : 2 : 1」).
String u21GenoLine(String p1, String p2) {
  final m = u21CrossCounts(p1, p2);
  final up = p1[0].toUpperCase(), lo = up.toLowerCase();
  final keys = ['$up$up', '$up$lo', '$lo$lo'].where(m.containsKey).toList();
  if (keys.length == 1) return '모두 ${keys.single}';
  final g = keys.map((k) => m[k]!).reduce(_gcd);
  return '${keys.join(' : ')} = ${keys.map((k) => m[k]! ~/ g).join(' : ')}';
}

/// 네 칸(위 = 부모 ① 의 생식세포, 왼쪽 = 부모 ② 의 생식세포). [fill] 칸이 채워진 정도(0 ~ 4).
void _grid(Canvas c, String p1, String p2, double fill, {bool peas = true, Set<int> hi = const {}, double gAlpha = 1}) {
  const o = Offset(150, 92), cs = 58.0;
  final g1 = _gametes(p1), g2 = _gametes(p2);
  for (var i = 0; i < 2; i++) {
    for (final (at, g, col) in [(Offset(o.dx + cs * (i + .5), o.dy - 20), g1[i], _pa), (Offset(o.dx - 22, o.dy + cs * (i + .5)), g2[i], _ma)]) {
      c.drawCircle(at, 13, _fill(col.withValues(alpha: .12 * gAlpha)));
      c.drawCircle(at, 13, _stroke(col.withValues(alpha: gAlpha), 1.6));
      if (gAlpha > 0) _text(c, g, at, size: 14, color: col.withValues(alpha: gAlpha), w: FontWeight.w900);
    }
  }
  for (var row = 0; row < 2; row++) {
    for (var col = 0; col < 2; col++) {
      final k = row * 2 + col;
      final r = Rect.fromLTWH(o.dx + col * cs, o.dy + row * cs, cs, cs);
      final a = (fill - k).clamp(0.0, 1.0);
      final g = _child(g1[col], g2[row]);
      c.drawRect(r, _fill(a > 0 ? (_dominant(g) ? const Color(0xFFFFF3C9) : const Color(0xFFEFE3C2)) : _paper));
      c.drawRect(r, _stroke(hi.contains(k) ? _acc : _soft.withValues(alpha: .6), hi.contains(k) ? 3 : 1.4)..strokeCap = StrokeCap.butt);
      if (a > 0) {
        if (peas) _peaDraw(c, r.center - const Offset(0, 9), 11 * a, wrinkled: !_dominant(g));
        _text(c, g, r.center + Offset(0, peas ? 17 : 0), size: peas ? 13 : 16, color: _ink.withValues(alpha: a), w: FontWeight.w900);
      } else {
        _text(c, '?', r.center, size: 14, color: _soft.withValues(alpha: .6));
      }
    }
  }
}

/// 비 문장을 「앞 = 」 / 「뒤」 두 줄로 나눠 그린다(좁은 칸에서 줄이 엉키지 않게).
void _ratio(Canvas c, String line, Offset at, Color col) {
  final i = line.indexOf(' = ');
  if (i < 0) {
    _text(c, line, at, size: 13, color: col, w: FontWeight.w900, maxW: 112);
    return;
  }
  _text(c, line.substring(0, i), at, size: 13, color: col, w: FontWeight.w900, maxW: 112);
  _text(c, '= ${line.substring(i + 3)}', at + const Offset(0, 20), size: 13, color: col, w: FontWeight.w900, maxW: 112);
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.p1, this.p2, this.t);
  final String p1, p2;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    // 부모
    _peaDraw(c, const Offset(170, 24), 13, wrinkled: !_dominant(p1));
    _text(c, '부모 ①  $p1', const Offset(232, 24), size: 14, color: _pa, w: FontWeight.w900);
    _peaDraw(c, const Offset(40, 130), 13, wrinkled: !_dominant(p2));
    _text(c, '부모 ②', const Offset(44, 158), size: 13, color: _ma, w: FontWeight.w900);
    _text(c, p2, const Offset(44, 178), size: 14, color: _ma, w: FontWeight.w900);
    final gA = _seg(t, 0, .3);
    _grid(c, p1, p2, t <= 0 ? 0 : _seg(t, .3, 1) * 4, gAlpha: t <= 0 ? .25 : gA);
    if (t <= 0) {
      _text(c, '생식세포는?', const Offset(208, 72), size: 11, color: _soft);
    }
    const x = 338.0;
    if (t >= 1) {
      _text(c, '유전자형', const Offset(x, 82), size: 12, color: _soft);
      _ratio(c, u21GenoLine(p1, p2), const Offset(x, 106), _ink);
      _text(c, '표현형', const Offset(x, 150), size: 12, color: _soft);
      _ratio(c, u21PhenoLine(p1, p2), const Offset(x, 174), _acc);
    } else {
      _text(c, '네 칸을 채워 봐요', const Offset(x, 140), size: 12, color: _soft, maxW: 108);
    }
  }

  @override
  bool shouldRepaint(covariant _CrossPainter o) => o.p1 != p1 || o.p2 != p2 || o.t != t;
}

class _PunnettPainter extends CustomPainter {
  _PunnettPainter(this.p1, this.p2, {this.round = false});
  final String p1, p2;
  final bool round;

  @override
  void paint(Canvas c, Size s) {
    final peas = p1[0].toUpperCase() == 'R';
    final hi = <int>{};
    if (round) {
      final g1 = _gametes(p1), g2 = _gametes(p2);
      for (var k = 0; k < 4; k++) {
        if (_dominant(_child(g1[k % 2], g2[k ~/ 2]))) hi.add(k);
      }
    }
    _grid(c, p1, p2, 4, peas: peas, hi: hi);
    _text(c, '부모 ①  $p1', const Offset(208, 24), size: 14, color: _pa, w: FontWeight.w900);
    _text(c, '부모 ②', const Offset(44, 140), size: 13, color: _ma, w: FontWeight.w900);
    _text(c, p2, const Offset(44, 160), size: 14, color: _ma, w: FontWeight.w900);
    const x = 338.0;
    if (round) {
      _text(c, '굵은 칸 = 둥근', const Offset(x, 110), size: 12, color: _acc, w: FontWeight.w900, maxW: 108);
      _text(c, '둥근 완두', const Offset(x, 146), size: 12, color: _soft);
      _text(c, '600개', const Offset(x, 168), size: 16, color: _acc, w: FontWeight.w900);
    } else {
      _ratio(c, u21GenoLine(p1, p2), const Offset(x, 104), _ink);
      _ratio(c, peas ? u21PhenoLine(p1, p2) : u21PhenoLine(p1, p2, dom: '분리형', rec: '부착형'), const Offset(x, 160), _acc);
    }
  }

  @override
  bool shouldRepaint(covariant _PunnettPainter o) => o.p1 != p1 || o.p2 != p2 || o.round != round;
}

// ───────────────────────── 가계도(귓불 모양) ─────────────────────────

class _PedigreePainter extends CustomPainter {
  _PedigreePainter(this.t);
  final double t;

  // (번호, 자리, 남자, 부착형, 밝혀지는 때, 유전자형)
  static const people = [
    (1, Offset(150, 58), true, false, .75, 'A_'),
    (2, Offset(230, 58), false, true, .6, 'aa'),
    (3, Offset(190, 132), true, false, .35, 'Aa'),
    (4, Offset(290, 132), false, false, .35, 'Aa'),
    (5, Offset(180, 204), true, false, .9, 'A_'),
    (6, Offset(240, 204), false, false, .9, 'A_'),
    (7, Offset(300, 204), false, true, .08, 'aa'),
  ];

  /// 시험용: 밝혀진 유전자형(번호 → 유전자형).
  static Map<int, String> revealed(double t) => {for (final p in people) if (t >= p.$5) p.$1: p.$6};

  @override
  void paint(Canvas c, Size s) {
    final line = _stroke(_ink, 1.8)..strokeCap = StrokeCap.butt;
    c.drawLine(const Offset(163, 58), const Offset(217, 58), line);
    c.drawLine(const Offset(190, 58), const Offset(190, 119), line);
    c.drawLine(const Offset(203, 132), const Offset(277, 132), line);
    c.drawLine(const Offset(240, 132), const Offset(240, 170), line);
    c.drawLine(const Offset(180, 170), const Offset(300, 170), line);
    for (final x in [180.0, 240.0, 300.0]) {
      c.drawLine(Offset(x, 170), Offset(x, 191), line);
    }
    for (final (i, y) in const [(1, 58.0), (2, 132.0), (3, 204.0)]) {
      _text(c, '$i대', Offset(36, y), size: 12, color: _soft);
    }
    // 따라가기 강조: 7 → 3 · 4
    if (t >= .35) {
      final hl = _stroke(_acc.withValues(alpha: .55), 5);
      c.drawLine(const Offset(300, 191), const Offset(300, 170), hl);
      c.drawLine(const Offset(300, 170), const Offset(240, 170), hl);
      c.drawLine(const Offset(240, 170), const Offset(240, 132), hl);
    }
    final rev = revealed(t);
    for (final (n, at, male, shade, _, _) in people) {
      _person(c, at, male: male, shade: shade);
      _text(c, '$n', at + const Offset(-22, -14), size: 11, color: _soft);
      final g = rev[n];
      if (g != null) {
        // 기호 바로 아래(혼인선 · 자손선과 겹치지 않게)
        final box = RRect.fromRectAndRadius(Rect.fromCenter(center: at + const Offset(0, 25), width: 36, height: 19), const Radius.circular(8));
        c.drawRRect(box, _fill(_acc.withValues(alpha: .14)));
        _text(c, g, at + const Offset(0, 25), size: 13, color: _acc, w: FontWeight.w900);
      }
    }
    // 범례
    _person(c, const Offset(352, 48), male: true, r: 8);
    _text(c, '남자', const Offset(378, 48), size: 11, color: _soft);
    _person(c, const Offset(352, 72), male: false, r: 8);
    _text(c, '여자', const Offset(378, 72), size: 11, color: _soft);
    _person(c, const Offset(352, 96), male: false, shade: true, r: 8);
    _text(c, '부착형', const Offset(380, 96), size: 11, color: _soft);
    final msg = t <= 0
        ? '색칠한 사람 = 부착형 귓불'
        : t < .35
            ? '7은 부착형 → aa'
            : t < .6
                ? '3 · 4는 분리형인데 a를 줌 → Aa'
                : t < .9
                    ? '2는 부착형 → aa · 1은 분리형 → A_'
                    : '5 · 6은 분리형 → A_ (AA 또는 Aa)';
    _text(c, msg, const Offset(200, 14), size: 13, color: _acc, w: FontWeight.w900, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant _PedigreePainter o) => o.t != t;
}

// ───────────────────────── 적록 색맹(반성 유전) ─────────────────────────

class _XLinkPainter extends CustomPainter {
  const _XLinkPainter({this.quiz = false});
  final bool quiz;

  @override
  void paint(Canvas c, Size s) {
    final line = _stroke(_ink, 1.8)..strokeCap = StrokeCap.butt;
    _person(c, const Offset(150, 46), male: false, carrier: true);
    _person(c, const Offset(250, 46), male: true);
    c.drawLine(const Offset(163, 46), const Offset(237, 46), line);
    c.drawLine(const Offset(200, 46), const Offset(200, 98), line);
    c.drawLine(const Offset(70, 98), const Offset(340, 98), line);
    _text(c, '어머니', const Offset(100, 38), size: 12, color: _soft);
    _text(c, "X'X · 보인자", const Offset(100, 58), size: 12, color: _ma, w: FontWeight.w900);
    _text(c, '아버지', const Offset(302, 38), size: 12, color: _soft);
    _text(c, 'XY · 정상', const Offset(302, 58), size: 12, color: _pa, w: FontWeight.w900);
    const kids = [(70.0, false, false, true, "X'X", '딸 · 보인자'), (160.0, false, false, false, 'XX', '딸 · 정상'), (250.0, true, true, false, "X'Y", '아들 · 색맹'), (340.0, true, false, false, 'XY', '아들 · 정상')];
    for (final (x, male, shade, carrier, g, label) in kids) {
      c.drawLine(Offset(x, 98), Offset(x, 133), line);
      if (quiz) {
        _person(c, Offset(x, 146), male: male, unknown: true);
        _text(c, male ? '아들' : '딸', Offset(x, 176), size: 12, color: _soft);
      } else {
        _person(c, Offset(x, 146), male: male, shade: shade, carrier: carrier);
        _text(c, g, Offset(x, 176), size: 13, color: g.contains("'") ? _ma : _ink, w: FontWeight.w900);
        _text(c, label, Offset(x, 196), size: 11, color: shade ? _acc : _soft);
      }
    }
    _text(c, "X' = 색맹 유전자가 있는 X · ■ 색맹 · ◉ 보인자", const Offset(200, 222), size: 11, color: _soft, maxW: 384);
  }

  @override
  bool shouldRepaint(covariant _XLinkPainter o) => o.quiz != quiz;
}

// ───────────────────────── 연관관계 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치.
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('생식과 유전', Offset(200, 130), Offset(320, 110), 1),
    ('세포 분열 · 염색체', Offset(90, 70), Offset(230, 30), 1),
    ('체세포 · 생식세포 분열', Offset(310, 70), Offset(410, 30), 1),
    ('수정 · 난할', Offset(310, 190), Offset(320, 190), 1),
    ('멘델의 원리', Offset(90, 190), Offset(180, 110), 1),
    ('사람의 유전', Offset(200, 236), Offset(456, 110), 1),
    ('중1 세포 · 변이', Offset(72, 130), Offset(62, 40), 0),
    ('초등 동식물의 한살이', Offset(334, 236), Offset(62, 180), 0),
    ('중3 자극과 반응', Offset(330, 130), Offset(578, 40), 0),
    ('고등 통합과학', Offset(200, 24), Offset(578, 110), 2),
    ('고등 생명과학', Offset(66, 236), Offset(578, 180), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (3, 7), (2, 8), (1, 9), (5, 10)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .55), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFF2F6F9E), _ => _acc };
      final w = wide ? (i == 0 ? 140.0 : (i <= 3 ? 150.0 : 120.0)) : (i == 0 ? 120.0 : (kind == 1 ? 128.0 : 120.0));
      final h = wide ? 44.0 : 34.0;
      final r = Rect.fromCenter(center: at(i), width: w, height: h);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), _stroke(col, 2));
      _text(c, name, at(i), size: wide ? 13 : 12, color: i == 0 ? Colors.white : col, maxW: w - 12);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}

/// 시험용: 세포 모형 (표면적, 부피, 표면적 ÷ 부피).
(int, int, int) u21Cube(int a) => (_CubePainter.area(a), _CubePainter.vol(a), _CubePainter.area(a) ~/ _CubePainter.vol(a));

/// 시험용: 체세포 분열 · 생식세포 분열 단계 이름(t = 0 · 1).
String u21MitosisPhase(double t) => _MitosisPainter.phases[_MitosisPainter.phaseOf(t)];
String u21MeiosisPhase(double t) => _MeiosisPainter.phases[_MeiosisPainter.phaseOf(t)];

/// 시험용: 난할 횟수 n 을 고르고 t 만큼 움직였을 때 보이는 세포 수.
int u21CleaveCells(int n, double t) => 1 << _CleavePainter.shown(n, t);

/// 시험용: 가계도 따라가기에서 밝혀진 유전자형.
Map<int, String> u21PedigreeRevealed(double t) => _PedigreePainter.revealed(t);
