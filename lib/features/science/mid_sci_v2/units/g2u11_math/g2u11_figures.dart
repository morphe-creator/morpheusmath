/// 중과 (11) 물질의 구성 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:u11_xxx:값 | 설명` 으로 부른다. [registerMidSciG2u11Figures] 가 등록한다.
/// 이름은 모두 `u11_` 로 시작한다(등록표가 앱 전체에서 하나라서, 물질의 특성 `sci_` 그림과 겹치지 않게).
/// - 움직임이 있어야 이해되는 곳(물 전기 분해 · 1족 금속과 물 · 분자 쪼개기 · 전자 옮기기 · 전류 · 이온 이동)은
///   그림 안 「직접 해 보기」 단추로 움직이고, 나머지는 정지 그림(삽화)이다.
/// - 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 단추를 눌렀을 때 끝 모습만 바로 그린다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다.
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
import 'g2u11_devices.dart';

/// 과학 2 학년 색(단원 지도 · 노드와 같은 색).
final Color _acc = SciGrade.g2.color;

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _glass = Color(0xFF9DB3C4);
const _water = Color(0xFFBFDDF2);
const _red = Color(0xFFD9442B);
const _blue = Color(0xFF2F6FDE);
const _purple = Color(0xFF7B3FB8);
const _proton = Color(0xFFE0574A);
const _electron = Color(0xFF2F6FDE);
const _paper = Color(0xFFFFFDF8);

/// 원자 번호 1 ~ 20: (기호, 이름, 족, 주기, 금속?)
const kU11Elements = <(String, String, int, int, bool)>[
  ('H', '수소', 1, 1, false), ('He', '헬륨', 18, 1, false),
  ('Li', '리튬', 1, 2, true), ('Be', '베릴륨', 2, 2, true), ('B', '붕소', 13, 2, false), ('C', '탄소', 14, 2, false),
  ('N', '질소', 15, 2, false), ('O', '산소', 16, 2, false), ('F', '플루오린', 17, 2, false), ('Ne', '네온', 18, 2, false),
  ('Na', '나트륨', 1, 3, true), ('Mg', '마그네슘', 2, 3, true), ('Al', '알루미늄', 13, 3, true), ('Si', '규소', 14, 3, false),
  ('P', '인', 15, 3, false), ('S', '황', 16, 3, false), ('Cl', '염소', 17, 3, false), ('Ar', '아르곤', 18, 3, false),
  ('K', '칼륨', 1, 4, true), ('Ca', '칼슘', 2, 4, true),
];

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSciG2u11FigureNames = [
  'u11_water', 'u11_atom', 'u11_scale', 'u11_build', 'u11_ptable', 'u11_alkali', 'u11_split', 'u11_mol', 'u11_formula',
  'u11_ionize', 'u11_conduct', 'u11_migrate', 'u11_migline', 'u11_links', 'u11_chain', 'u11_contrast',
  'u11_br_balloon', 'u11_br_jam',
  'u11_br_shell',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSciG2u11Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  ElemExternalFigures.register('u11_water', (c, f) => _DoFigure(key: ValueKey('water-${f.args}'), label: '전원 켜기', interactive: _arg(f, 0, 'off') == 'on', ms: 3600, paint: (t) => _WaterPainter(t)));
  ElemExternalFigures.register('u11_atom', (c, f) => _Still(painter: _AtomsPainter([for (final a in f.args) int.tryParse(a) ?? 1])));
  ElemExternalFigures.register('u11_scale', (c, f) => const _Still(painter: _ScalePainter()));
  ElemExternalFigures.register('u11_build', (c, f) => _BuildFigure(key: ValueKey('build-${f.args}'), start: int.tryParse(_arg(f, 0, '1')) ?? 1, interactive: _arg(f, 1, '') == 'try'));
  ElemExternalFigures.register('u11_ptable', (c, f) => _Still(painter: _PTablePainter(_arg(f, 0, 'all'))));
  ElemExternalFigures.register('u11_alkali', (c, f) => _DoFigure(key: ValueKey('alkali-${f.args}'), label: '물에 넣기', interactive: _arg(f, 0, 'off') == 'on', ms: 3400, paint: (t) => _AlkaliPainter(t)));
  ElemExternalFigures.register('u11_split', (c, f) => _DoFigure(key: ValueKey('split-${f.args}'), label: '쪼개 보기', interactive: _arg(f, 0, 'off') == 'on', ms: 2200, paint: (t) => _SplitPainter(t)));
  ElemExternalFigures.register('u11_mol', (c, f) => _Still(painter: _MolPainter(f.args.isEmpty ? const ['h2o'] : f.args)));
  ElemExternalFigures.register('u11_formula', (c, f) => const _Still(painter: _FormulaPainter()));
  ElemExternalFigures.register('u11_ionize', (c, f) {
    final el = _arg(f, 0, 'na');
    final mode = _arg(f, 1, 'atom');
    if (mode == 'try') {
      return _DoFigure(key: ValueKey('ionize-${f.args}'), label: '전자 옮기기', interactive: true, ms: 2400, paint: (t) => _IonizePainter(el, t, quiz: false));
    }
    return _Still(painter: _IonizePainter(el, mode == 'atom' ? -1 : 1, quiz: mode == 'q'));
  });
  ElemExternalFigures.register('u11_conduct', (c, f) => _DoFigure(key: ValueKey('conduct-${f.args}'), label: '스위치 켜기', interactive: _arg(f, 0, 'off') == 'on', ms: 3200, paint: (t) => _ConductPainter(t)));
  ElemExternalFigures.register('u11_migrate', (c, f) => _DoFigure(key: ValueKey('migrate-${f.args}'), label: '전원 켜기', interactive: _arg(f, 0, 'off') == 'on', ms: 4000, paint: (t) => _MigratePainter(t)));
  ElemExternalFigures.register('u11_migline', (c, f) => _Still(
        painter: _MigLinePainter(int.tryParse(_arg(f, 0, '2')) ?? 2, int.tryParse(_arg(f, 1, '1')) ?? 1, at: int.tryParse(_arg(f, 2, ''))),
      ));
  ElemExternalFigures.register('u11_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '10')) ?? 10, wide: w)));
  ElemExternalFigures.register('u11_chain', (c, f) {
    final spec = g2u11Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('u11_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: g2u11Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 400 × 260 설계 칸을 비율 그대로 줄이거나 늘린다.
Widget _stage(CustomPainter p, {Widget? overlay}) => ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 단추를 눌러야 움직이는 그림. [interactive] 가 아니면 처음 모습(t = 0)만 그린다(예상하기 쪽).
/// 움직임 줄이기면 단추를 누를 때 끝 모습(t = 1)으로 바로 간다.
class _DoFigure extends StatefulWidget {
  const _DoFigure({super.key, required this.label, required this.interactive, required this.ms, required this.paint});
  final String label;
  final bool interactive;
  final int ms;
  final CustomPainter Function(double t) paint;
  @override
  State<_DoFigure> createState() => _DoFigureState();
}

class _DoFigureState extends State<_DoFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms));
  bool _did = false;

  void _run() {
    setState(() => _did = true);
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
          widget.paint(_did ? _c.value : 0),
          overlay: widget.interactive
              ? Positioned(left: 0, right: 0, bottom: 2, child: Center(child: _DoButton(label: widget.label, done: _did && _c.value >= 1, onTap: _run)))
              : null,
        ),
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
        key: ValueKey('u11-do-$label'),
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

void _beaker(Canvas c, Rect r) {
  final p = Path()
    ..moveTo(r.left, r.top)
    ..lineTo(r.left, r.bottom - 8)
    ..quadraticBezierTo(r.left, r.bottom, r.left + 8, r.bottom)
    ..lineTo(r.right - 8, r.bottom)
    ..quadraticBezierTo(r.right, r.bottom, r.right, r.bottom - 8)
    ..lineTo(r.right, r.top);
  c.drawPath(p, _stroke(_glass, 3));
}

/// 원자 모형: 가운데 원자핵(+Z), 둘레 고리 위에 전자 [e]개.
void _atom(Canvas c, Offset o, int z, {int? e, double r = 46, String? sym, double nucleus = 15, int ghost = 0, double ghostT = 0, bool ghostIn = false}) {
  final ne = e ?? z;
  c.drawCircle(o, r, _stroke(_glass, 1.6));
  c.drawCircle(o, nucleus, _fill(_proton));
  _text(c, '+$z', o, size: nucleus > 13 ? 13 : 11, color: Colors.white, w: FontWeight.w900);
  final total = ne + (ghostIn ? ghost : 0) + (ghostIn ? 0 : ghost);
  for (var i = 0; i < total; i++) {
    final a = -math.pi / 2 + 2 * math.pi * i / math.max(total, 1);
    var p = o + Offset(math.cos(a), math.sin(a)) * r;
    final isGhost = ghostIn ? i >= ne : i >= ne;
    if (isGhost && ghost > 0) {
      // 떠나는(또는 들어오는) 전자: 고리 밖 오른쪽 멀리 ↔ 고리 위
      final far = o + Offset(r + 34, -30.0 + (i - ne) * 20);
      p = ghostIn ? Offset.lerp(far, p, ghostT)! : Offset.lerp(p, far, ghostT)!;
    }
    c.drawCircle(p, 5, _fill(_electron));
    _text(c, '−', p, size: 9, color: Colors.white, w: FontWeight.w900);
  }
  if (sym != null) _text(c, sym, o + Offset(0, r + 16), size: 14, w: FontWeight.w900);
}

// ───────────────────────── 물의 전기 분해 ─────────────────────────

class _WaterPainter extends CustomPainter {
  _WaterPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    // 물통
    const trough = Rect.fromLTWH(80, 124, 240, 76);
    c.drawRect(trough.deflate(2), _fill(_water));
    _beaker(c, trough);
    // 거꾸로 세운 관 두 개
    final k = _seg(t, .05, .95);
    for (final (i, x, gas, name, pole) in [(0, 150.0, 2.0, '수소', '(−)극'), (1, 250.0, 1.0, '산소', '(+)극')]) {
      final tube = Rect.fromLTWH(x - 18, 34, 36, 150);
      c.drawRect(tube.deflate(2), _fill(_water));
      final gasH = 50 * gas * k;
      if (gasH > 0) c.drawRect(Rect.fromLTRB(tube.left + 2, tube.top + 2, tube.right - 2, tube.top + 2 + gasH), _fill(const Color(0xFFF5FAFF)));
      c.drawRRect(RRect.fromRectAndCorners(tube, topLeft: const Radius.circular(14), topRight: const Radius.circular(14)), _stroke(_glass, 2.6));
      // 전극
      c.drawRect(Rect.fromLTWH(x - 3, 168, 6, 26), _fill(const Color(0xFF555555)));
      _text(c, pole, Offset(x + (i == 0 ? -58 : 58), 30), size: 15, color: i == 0 ? _blue : _red, w: FontWeight.w900);
      // 올라가는 방울
      if (t > 0 && t < 1) {
        final rng = math.Random(3 + i);
        final n = i == 0 ? 10 : 5;
        for (var j = 0; j < n; j++) {
          final ph = (t * 3 + rng.nextDouble()) % 1;
          final y = 168 - ph * (130 - gasH);
          c.drawCircle(Offset(x - 8 + rng.nextDouble() * 16, y), 2.6, _stroke(const Color(0xFF7FA6C2), 1.2));
        }
      }
      if (k > .55) _text(c, name, Offset(x + (i == 0 ? -46 : 46), 56), size: 16, color: i == 0 ? _blue : _red, w: FontWeight.w900);
    }
    // 전원 장치(위 가운데)와 두 극
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(180, 6, 40, 20), const Radius.circular(4)), _fill(const Color(0xFF444444)));
    _text(c, '전원', const Offset(200, 16), size: 10, color: Colors.white);
    final lw = Path()
      ..moveTo(180, 16)
      ..lineTo(112, 16)
      ..lineTo(112, 192)
      ..lineTo(147, 192);
    final rw = Path()
      ..moveTo(220, 16)
      ..lineTo(288, 16)
      ..lineTo(288, 192)
      ..lineTo(253, 192);
    c.drawPath(lw, _stroke(_blue, 1.8));
    c.drawPath(rw, _stroke(_red, 1.8));
    if (k >= 1) _text(c, '2 : 1', const Offset(200, 100), size: 18, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _WaterPainter o) => o.t != t;
}

// ───────────────────────── 원자 모형 ─────────────────────────

class _AtomsPainter extends CustomPainter {
  _AtomsPainter(this.zs);
  final List<int> zs;
  @override
  void paint(Canvas c, Size s) {
    final n = zs.length.clamp(1, 3);
    final r = n == 1 ? 70.0 : (n == 2 ? 58.0 : 48.0);
    for (var i = 0; i < n; i++) {
      final z = zs[i].clamp(1, 20);
      final x = 400 * (i + .5) / n;
      final el = kU11Elements[z - 1];
      _atom(c, Offset(x, 112), z, r: r, nucleus: n == 1 ? 20 : 16);
      _text(c, '${el.$2} ${el.$1} · 원자 번호 $z', Offset(x, 112 + r + 22), size: n == 3 ? 12 : 14, w: FontWeight.w900, maxW: 130);
      _text(c, '전자 $z개', Offset(x, 112 + r + 40), size: 11, color: _soft);
    }
  }

  @override
  bool shouldRepaint(covariant _AtomsPainter o) => o.zs.join() != zs.join();
}

/// 원자를 운동장만큼 키우면 원자핵은 가운데 구슬만 하다.
class _ScalePainter extends CustomPainter {
  const _ScalePainter();
  @override
  void paint(Canvas c, Size s) {
    final field = Rect.fromCenter(center: const Offset(200, 120), width: 330, height: 190);
    c.drawOval(field, _fill(const Color(0xFFDCEFD5)));
    c.drawOval(field, _stroke(const Color(0xFF6B8E5A), 2.4));
    c.drawOval(field.deflate(26), _stroke(Colors.white, 2));
    c.drawCircle(const Offset(200, 120), 3, _fill(_proton));
    c.drawLine(const Offset(204, 116), const Offset(250, 84), _stroke(_proton, 1.4));
    _text(c, '원자핵 = 구슬 하나', const Offset(282, 76), size: 13, color: _proton, w: FontWeight.w900);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + .4;
      c.drawCircle(Offset(200 + math.cos(a) * 150, 120 + math.sin(a) * 84), 2.4, _fill(_electron));
    }
    _text(c, '전자가 움직이는 범위 = 운동장', const Offset(200, 236), size: 13, color: _soft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 양성자를 하나씩 넣어 보는 원자 만들기(1 ~ 10). 전자도 따라 들어와 중성.
class _BuildFigure extends StatefulWidget {
  const _BuildFigure({super.key, required this.start, required this.interactive});
  final int start;
  final bool interactive;
  @override
  State<_BuildFigure> createState() => _BuildFigureState();
}

class _BuildFigureState extends State<_BuildFigure> {
  late int _z = widget.start.clamp(1, 10);

  @override
  Widget build(BuildContext context) {
    final el = kU11Elements[_z - 1];
    return _stage(
      _BuildPainter(_z, el.$1, el.$2),
      overlay: widget.interactive
          ? Positioned(
              left: 0,
              right: 0,
              bottom: 2,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton.outlined(
                  key: const ValueKey('u11-build-minus'),
                  tooltip: '양성자 빼기',
                  onPressed: _z > 1 ? () => setState(() => _z--) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                const SizedBox(width: 8),
                _DoButton(label: '양성자 넣기', onTap: () => setState(() => _z = _z >= 10 ? 1 : _z + 1)),
              ]),
            )
          : null,
    );
  }
}

class _BuildPainter extends CustomPainter {
  _BuildPainter(this.z, this.sym, this.name);
  final int z;
  final String sym;
  final String name;
  @override
  void paint(Canvas c, Size s) {
    _atom(c, const Offset(130, 108), z, r: 72, nucleus: 22);
    // 오른쪽 이름표
    final card = RRect.fromRectAndRadius(const Rect.fromLTWH(238, 34, 136, 150), const Radius.circular(12));
    c.drawRRect(card, _fill(_paper));
    c.drawRRect(card, _stroke(_acc, 2));
    _text(c, '원자 번호 $z', const Offset(306, 56), size: 13, color: _soft);
    _text(c, sym, const Offset(306, 100), size: 40, color: _acc, w: FontWeight.w900);
    _text(c, name, const Offset(306, 140), size: 17, w: FontWeight.w900);
    _text(c, '양성자 $z · 전자 $z', const Offset(306, 166), size: 12, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _BuildPainter o) => o.z != z;
}

// ───────────────────────── 주기율표(1 ~ 20번) ─────────────────────────

class _PTablePainter extends CustomPainter {
  _PTablePainter(this.mode);
  final String mode; // cell · all · period · metal · k · g1g18
  static const _x0 = 22.0, _y0 = 40.0, _w = 20.8, _h = 34.0;

  Rect _cell(int group, int period) => Rect.fromLTWH(_x0 + (group - 1) * _w, _y0 + (period - 1) * _h, _w - 1.5, _h - 1.5);

  @override
  void paint(Canvas c, Size s) {
    if (mode == 'cell') {
      _bigCell(c);
      return;
    }
    // 족 번호 · 주기 번호
    for (final g in [1, 2, 13, 14, 15, 16, 17, 18]) {
      _text(c, '$g', Offset(_x0 + (g - .5) * _w, _y0 - 10), size: 10, color: _soft);
    }
    for (var p = 1; p <= 4; p++) {
      _text(c, '$p', Offset(_x0 - 10, _y0 + (p - .5) * _h), size: 10, color: _soft);
    }
    // 빈 가운데(3 ~ 12족)는 4주기에만 옅게
    for (var g = 3; g <= 12; g++) {
      c.drawRect(_cell(g, 4), _stroke(const Color(0xFFE2DACB), 1));
    }
    for (var i = 0; i < kU11Elements.length; i++) {
      final (sym, _, g, p, metal) = kU11Elements[i];
      final r = _cell(g, p);
      var bg = Colors.white;
      var border = const Color(0xFFBFB3A0);
      switch (mode) {
        case 'metal':
          bg = metal ? const Color(0xFFDCE3F7) : const Color(0xFFFCE6C9);
        case 'period':
          if (p == 2) bg = const Color(0xFFFCE6C9);
          if (g == 1) bg = Color.alphaBlend(_acc.withValues(alpha: .22), bg);
        case 'g1g18':
          if (g == 1 && i > 0) bg = const Color(0xFFF7D9D4);
          if (g == 18) bg = const Color(0xFFD9ECF7);
        case 'k':
          if (g == 1) bg = _acc.withValues(alpha: .18);
          if (i == 18) {
            bg = _acc;
            border = _acc;
          }
      }
      c.drawRect(r, _fill(bg));
      c.drawRect(r, _stroke(border, 1));
      _text(c, '${i + 1}', Offset(r.center.dx, r.top + 7), size: 7.5, color: (mode == 'k' && i == 18) ? Colors.white : _soft, w: FontWeight.w700);
      _text(c, sym, Offset(r.center.dx, r.center.dy + 4), size: 11, color: (mode == 'k' && i == 18) ? Colors.white : _ink, w: FontWeight.w900);
    }
    // 아래 설명 띠
    switch (mode) {
      case 'metal':
        _legend(c, const Color(0xFFDCE3F7), '금속', const Offset(90, 210));
        _legend(c, const Color(0xFFFCE6C9), '비금속', const Offset(200, 210));
        _text(c, '수소 H는 1족이지만 비금속', const Offset(200, 240), size: 12, color: _soft);
      case 'period':
        _text(c, '가로줄(2주기)', const Offset(150, 196), size: 13, color: const Color(0xFFB0702A), w: FontWeight.w900);
        _text(c, '세로줄(1족)', Offset(_x0 + 10, 196), size: 13, color: _acc, w: FontWeight.w900, center: false);
        _text(c, '가로줄 = 주기 · 세로줄 = 족', const Offset(200, 232), size: 14, w: FontWeight.w900);
      case 'g1g18':
        _legend(c, const Color(0xFFF7D9D4), '1족 알칼리 금속', const Offset(70, 214));
        _legend(c, const Color(0xFFD9ECF7), '18족 비활성 기체', const Offset(230, 214));
      case 'k':
        c.drawLine(Offset(_cell(18, 3).center.dx, _cell(18, 3).bottom + 2), Offset(_cell(1, 4).right + 4, _cell(1, 4).center.dy), _stroke(_red.withValues(alpha: .8), 1.6));
        _text(c, '18번 다음 → 새 줄 첫 칸 = 1족', const Offset(230, 214), size: 14, color: _red, w: FontWeight.w900, maxW: 300);
      default:
        _text(c, '원자 번호(양성자 수) 순서로 칸을 채워요', const Offset(200, 214), size: 14, color: _soft, maxW: 380);
    }
  }

  void _legend(Canvas c, Color col, String s, Offset at) {
    c.drawRect(Rect.fromLTWH(at.dx, at.dy - 8, 18, 16), _fill(col));
    c.drawRect(Rect.fromLTWH(at.dx, at.dy - 8, 18, 16), _stroke(const Color(0xFFBFB3A0), 1));
    _text(c, s, Offset(at.dx + 24, at.dy - 8), size: 13, center: false, w: FontWeight.w900);
  }

  void _bigCell(Canvas c) {
    final r = RRect.fromRectAndRadius(const Rect.fromLTWH(140, 30, 120, 170), const Radius.circular(10));
    c.drawRRect(r, _fill(Colors.white));
    c.drawRRect(r, _stroke(_acc, 3));
    _text(c, '8', const Offset(200, 58), size: 22, color: _soft);
    _text(c, 'O', const Offset(200, 112), size: 56, color: _acc, w: FontWeight.w900);
    _text(c, '산소', const Offset(200, 172), size: 20, w: FontWeight.w900);
    for (final (y, s) in [(58.0, '원자 번호(양성자 수)'), (112.0, '원소 기호'), (172.0, '원소 이름')]) {
      c.drawLine(Offset(262, y), Offset(290, y), _stroke(_soft, 1.4));
      _text(c, s, Offset(294, y - 8), size: 13, center: false, color: _soft, maxW: 110);
    }
  }

  @override
  bool shouldRepaint(covariant _PTablePainter o) => o.mode != mode;
}

// ───────────────────────── 1족 금속과 물 ─────────────────────────

class _AlkaliPainter extends CustomPainter {
  _AlkaliPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    for (final (i, sym, name) in [(0, 'Li', '리튬'), (1, 'Na', '나트륨'), (2, 'K', '칼륨')]) {
      final cx = 72.0 + i * 128;
      final dish = Rect.fromCenter(center: Offset(cx, 150), width: 110, height: 70);
      c.drawRect(Rect.fromLTRB(dish.left + 2, dish.top + 18, dish.right - 2, dish.bottom - 2), _fill(_water));
      _beaker(c, dish);
      // 금속 조각: 넣기 전에는 위에, 넣은 뒤에는 물 위를 돌아다님
      final drop = _seg(t, 0, .2);
      final wander = t <= .2 ? 0.0 : math.sin((t - .2) * 14 + i) * 30 * (1 - _seg(t, .9, 1) * .5);
      final y = 60 + (dish.top + 18 - 60) * drop;
      final p = Offset(cx + wander, y);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 16, height: 10), const Radius.circular(3)), _fill(const Color(0xFFB9BEC6)));
      _text(c, sym, Offset(cx, 46), size: 15, w: FontWeight.w900, color: _acc);
      _text(c, name, Offset(cx, 200), size: 14, color: _soft);
      if (t > .2) {
        final rng = math.Random(11 + i);
        for (var j = 0; j < 7; j++) {
          final ph = ((t - .2) * 4 + rng.nextDouble()) % 1;
          c.drawCircle(p + Offset(-10 + rng.nextDouble() * 20, -6 - ph * 34), 2.4 + rng.nextDouble(), _stroke(const Color(0xFF7FA6C2), 1.2));
        }
      }
    }
    if (t >= 1) _text(c, '셋 다 수소 기체가 나와요', const Offset(200, 16), size: 15, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _AlkaliPainter o) => o.t != t;
}

// ───────────────────────── 분자 ─────────────────────────

const _cH = Color(0xFFF4F4F4), _cO = Color(0xFFE0574A), _cC = Color(0xFF4A4A4A), _cN = Color(0xFF4F78D6), _cNa = Color(0xFF9C6ADE), _cCl = Color(0xFF5DBB63);

void _ball(Canvas c, Offset p, double r, Color col, String sym) {
  c.drawCircle(p, r, _fill(col));
  c.drawCircle(p, r, _stroke(const Color(0xFF7D7365), 1.2));
  _text(c, sym, p, size: r > 12 ? 12 : 10, color: col == _cH ? _ink : Colors.white, w: FontWeight.w900);
}

/// 분자 모형 하나를 [o] 둘레에 그린다. 너비 약 90.
void _molecule(Canvas c, String k, Offset o) {
  switch (k) {
    case 'h2':
      _ball(c, o + const Offset(-10, 0), 12, _cH, 'H');
      _ball(c, o + const Offset(10, 0), 12, _cH, 'H');
    case 'o2':
      _ball(c, o + const Offset(-13, 0), 16, _cO, 'O');
      _ball(c, o + const Offset(13, 0), 16, _cO, 'O');
    case 'o3':
      _ball(c, o + const Offset(-24, 10), 15, _cO, 'O');
      _ball(c, o + const Offset(0, -6), 15, _cO, 'O');
      _ball(c, o + const Offset(24, 10), 15, _cO, 'O');
    case 'h2o':
      _ball(c, o + const Offset(-20, 12), 11, _cH, 'H');
      _ball(c, o + const Offset(20, 12), 11, _cH, 'H');
      _ball(c, o, 17, _cO, 'O');
    case 'co2':
      _ball(c, o + const Offset(-27, 0), 15, _cO, 'O');
      _ball(c, o + const Offset(27, 0), 15, _cO, 'O');
      _ball(c, o, 15, _cC, 'C');
    case 'nh3':
      _ball(c, o + const Offset(-20, 13), 10, _cH, 'H');
      _ball(c, o + const Offset(20, 13), 10, _cH, 'H');
      _ball(c, o + const Offset(0, 22), 10, _cH, 'H');
      _ball(c, o, 16, _cN, 'N');
    case 'ch4':
      for (final d in const [Offset(-20, -14), Offset(20, -14), Offset(-20, 14), Offset(20, 14)]) {
        _ball(c, o + d, 10, _cH, 'H');
      }
      _ball(c, o, 16, _cC, 'C');
  }
}

const _molName = {
  'h2': ('수소', 'H₂'), 'o2': ('산소', 'O₂'), 'o3': ('오존', 'O₃'), 'h2o': ('물', 'H₂O'), 'co2': ('이산화 탄소', 'CO₂'),
  'nh3': ('암모니아', 'NH₃'), 'ch4': ('메테인', 'CH₄'),
};

class _MolPainter extends CustomPainter {
  _MolPainter(this.keys);
  final List<String> keys;
  @override
  void paint(Canvas c, Size s) {
    if (keys.first == 'nacl') {
      _nacl(c);
      return;
    }
    if (keys.first == 'nh3x2') {
      _molecule(c, 'nh3', const Offset(140, 110));
      _molecule(c, 'nh3', const Offset(260, 110));
      _text(c, '2NH₃ = 암모니아 분자 2개', const Offset(200, 180), size: 16, w: FontWeight.w900);
      _text(c, '수소 H: 3개 × 2 = 6개', const Offset(200, 210), size: 14, color: _acc, w: FontWeight.w900);
      return;
    }
    final n = keys.length;
    for (var i = 0; i < n; i++) {
      final x = 400 * (i + .5) / n;
      _molecule(c, keys[i], Offset(x, 108));
      final (name, f) = _molName[keys[i]] ?? (keys[i], keys[i]);
      _text(c, f, Offset(x, 166), size: 17, w: FontWeight.w900, color: _acc);
      _text(c, name, Offset(x, 192), size: 13, color: _soft, maxW: 96);
    }
  }

  void _nacl(Canvas c) {
    for (var r = 0; r < 4; r++) {
      for (var q = 0; q < 6; q++) {
        final p = Offset(100 + q * 40.0, 50 + r * 40.0);
        final na = (r + q).isEven;
        _ball(c, p, na ? 11 : 17, na ? _cNa : _cCl, na ? 'Na⁺' : 'Cl⁻');
      }
    }
    _text(c, 'Na⁺ : Cl⁻ = 1 : 1 → NaCl', const Offset(200, 228), size: 15, w: FontWeight.w900, color: _acc);
  }

  @override
  bool shouldRepaint(covariant _MolPainter o) => o.keys.join() != keys.join();
}

/// 물 분자를 쪼개면 수소 원자 2 · 산소 원자 1만 남는다.
class _SplitPainter extends CustomPainter {
  _SplitPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = Curves.easeOut.transform(_seg(t, .1, .8));
    const o = Offset(200, 96);
    _ball(c, o + Offset(-24 - 70 * k, 14 + 20 * k), 14, _cH, 'H');
    _ball(c, o + Offset(24 + 70 * k, 14 + 20 * k), 14, _cH, 'H');
    _ball(c, o + Offset(0, -12 * k), 22, _cO, 'O');
    if (k < .5) {
      _text(c, '물 분자 H₂O', const Offset(200, 166), size: 18, w: FontWeight.w900, color: _acc);
    } else {
      _text(c, '수소 원자 2개 + 산소 원자 1개', const Offset(200, 164), size: 16, w: FontWeight.w900);
      _text(c, '→ 더는 물이 아니에요', const Offset(200, 190), size: 15, color: _red, w: FontWeight.w900);
    }
  }

  @override
  bool shouldRepaint(covariant _SplitPainter o) => o.t != t;
}

/// 3H₂O 읽기: 계수 · 원소 기호 · 아래 첨자.
class _FormulaPainter extends CustomPainter {
  const _FormulaPainter();
  @override
  void paint(Canvas c, Size s) {
    // 큰 글씨 3 H ₂ O 를 한 글자씩
    _text(c, '3', const Offset(150, 60), size: 44, color: _red, w: FontWeight.w900);
    _text(c, 'H', const Offset(186, 60), size: 44, w: FontWeight.w900);
    _text(c, '2', const Offset(212, 76), size: 24, color: _blue, w: FontWeight.w900);
    _text(c, 'O', const Offset(242, 60), size: 44, w: FontWeight.w900);
    _text(c, '분자 수', const Offset(122, 22), size: 12, color: _red, w: FontWeight.w900);
    _text(c, '원자 수(H 2개)', const Offset(258, 102), size: 12, color: _blue, w: FontWeight.w900);
    for (var i = 0; i < 3; i++) {
      _molecule(c, 'h2o', Offset(110.0 + i * 90, 160));
    }
    _text(c, 'H 2 × 3 = 6개 · O 1 × 3 = 3개 · 모두 9개', const Offset(200, 222), size: 14, color: _acc, w: FontWeight.w900, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 이온이 되는 모습 ─────────────────────────

/// (원자 번호, 기호, 전하): 양수 = 전자를 잃음, 음수 = 얻음.
const _ionOf = {'na': (11, 'Na', 1), 'cl': (17, 'Cl', -1), 'mg': (12, 'Mg', 2), 'ca': (20, 'Ca', 2), 'o': (8, 'O', -2)};

String _sup(int q) => switch (q) { 1 => '⁺', 2 => '²⁺', -1 => '⁻', -2 => '²⁻', _ => '' };
String _chg(int q) => q == 0 ? '0' : (q > 0 ? '+$q' : '−${-q}');

class _IonizePainter extends CustomPainter {
  _IonizePainter(this.el, this.t, {required this.quiz});
  final String el;

  /// −1 = 원자 그대로, 0 ~ 1 = 전자가 옮겨 가는 중, 1 = 이온.
  final double t;
  final bool quiz;
  @override
  void paint(Canvas c, Size s) {
    final (z, sym, q) = _ionOf[el] ?? (11, 'Na', 1);
    final k = t < 0 ? 0.0 : Curves.easeInOut.transform(t.clamp(0.0, 1.0));
    final moved = q.abs();
    final done = k >= 1;
    if (q > 0) {
      // 전자가 떠난다: 남는 전자 z − q, 떠나는 전자 q
      _atom(c, const Offset(118, 112), z, e: z - moved, r: 72, nucleus: 22, ghost: moved, ghostT: k);
    } else {
      _atom(c, const Offset(118, 112), z, e: z, r: 72, nucleus: 22, ghost: moved, ghostT: k, ghostIn: true);
    }
    final e = t < 0 ? z : (done ? z - q : z);
    final charge = z - e;
    final name = t < 0 ? '$sym 원자' : (done ? '$sym${_sup(q)} ${q > 0 ? '양이온' : '음이온'}' : '$sym …');
    // 오른쪽 표
    final card = RRect.fromRectAndRadius(const Rect.fromLTWH(236, 30, 150, 160), const Radius.circular(12));
    c.drawRRect(card, _fill(_paper));
    c.drawRRect(card, _stroke(_acc, 2));
    _text(c, quiz ? '$sym 이온' : name, const Offset(311, 52), size: 16, color: _acc, w: FontWeight.w900, maxW: 140);
    for (final (i, label, v) in [(0, '양성자 수', '$z'), (1, '전자 수', quiz ? '${z - q}' : '$e'), (2, '전하', quiz ? '?' : _chg(charge))]) {
      final y = 88.0 + i * 32;
      _text(c, label, Offset(248, y - 9), size: 15, color: _soft, center: false);
      _text(c, v, Offset(362, y), size: 21, w: FontWeight.w900, color: i == 2 ? (quiz ? _red : (charge > 0 ? _red : (charge < 0 ? _blue : _ink))) : _ink);
    }
  }

  @override
  bool shouldRepaint(covariant _IonizePainter o) => o.t != t || o.el != el;
}

// ───────────────────────── 전류가 흐르는 물 ─────────────────────────

class _ConductPainter extends CustomPainter {
  _ConductPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final on = t > 0;
    for (final (i, name) in [(0, '증류수'), (1, '설탕물'), (2, '소금물')]) {
      final cx = 72.0 + i * 128;
      final b = Rect.fromCenter(center: Offset(cx, 146), width: 100, height: 72);
      c.drawRect(Rect.fromLTRB(b.left + 2, b.top + 12, b.right - 2, b.bottom - 2), _fill(_water));
      _beaker(c, b);
      // 전극 두 개
      final l = Offset(cx - 22, b.top - 4), r = Offset(cx + 22, b.top - 4);
      c.drawRect(Rect.fromLTWH(l.dx - 3, l.dy, 6, 52), _fill(const Color(0xFF555555)));
      c.drawRect(Rect.fromLTWH(r.dx - 3, r.dy, 6, 52), _fill(const Color(0xFF555555)));
      // 도선 + 전구
      final bulb = Offset(cx, 56);
      c.drawLine(l, Offset(l.dx, bulb.dy), _stroke(_ink, 1.4));
      c.drawLine(r, Offset(r.dx, bulb.dy), _stroke(_ink, 1.4));
      c.drawLine(Offset(l.dx, bulb.dy), bulb - const Offset(12, 0), _stroke(_ink, 1.4));
      c.drawLine(Offset(r.dx, bulb.dy), bulb + const Offset(12, 0), _stroke(_ink, 1.4));
      final lit = on && i == 2;
      if (lit) c.drawCircle(bulb, 26 * _seg(t, 0, .3), _fill(const Color(0x55FFD54F)));
      c.drawCircle(bulb, 12, _fill(lit ? const Color(0xFFFFD54F) : const Color(0xFFEDEDED)));
      c.drawCircle(bulb, 12, _stroke(const Color(0xFF8A8A8A), 1.4));
      _text(c, name, Offset(cx, 198), size: 15, color: _ink, w: FontWeight.w900);
      // 속 입자
      final rng = math.Random(5 + i);
      if (i == 1) {
        for (var j = 0; j < 5; j++) {
          final p = Offset(b.left + 18 + rng.nextDouble() * 64, b.top + 26 + rng.nextDouble() * 40);
          c.drawCircle(p, 5, _fill(const Color(0xFFD9C9A6)));
        }
      } else if (i == 2) {
        for (var j = 0; j < 6; j++) {
          final pos = j.isEven;
          final base = Offset(b.left + 24 + rng.nextDouble() * 52, b.top + 26 + rng.nextDouble() * 40);
          // 양이온은 (−)극(왼쪽), 음이온은 (+)극(오른쪽)으로 조금씩
          final drift = on ? (t * 3 % 1) * 14 : 0.0;
          final p = base + Offset(pos ? -drift : drift, 0);
          c.drawCircle(p, 5.5, _fill(pos ? _cNa : _cCl));
          _text(c, pos ? '+' : '−', p, size: 9, color: Colors.white, w: FontWeight.w900);
        }
      }
      _text(c, '(−)', Offset(l.dx - 12, b.top - 2), size: 11, color: _blue, w: FontWeight.w900);
      _text(c, '(+)', Offset(r.dx + 12, b.top - 2), size: 11, color: _red, w: FontWeight.w900);
    }
    if (t >= 1) _text(c, '소금물만 켜져요: 이온이 움직여 전류가 흘러요', const Offset(200, 14), size: 14, color: _acc, w: FontWeight.w900, maxW: 390);
  }

  @override
  bool shouldRepaint(covariant _ConductPainter o) => o.t != t;
}

// ───────────────────────── 이온의 이동 ─────────────────────────

class _MigratePainter extends CustomPainter {
  _MigratePainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    const paper = Rect.fromLTWH(50, 70, 300, 100);
    c.drawRRect(RRect.fromRectAndRadius(paper.inflate(10), const Radius.circular(6)), _fill(const Color(0xFFE8EEF2)));
    c.drawRect(paper, _fill(Colors.white));
    c.drawRect(paper, _stroke(const Color(0xFFCFC6B8), 1.4));
    // 집게 전극
    c.drawRect(const Rect.fromLTWH(36, 100, 18, 40), _fill(const Color(0xFF555555)));
    c.drawRect(const Rect.fromLTWH(346, 100, 18, 40), _fill(const Color(0xFF555555)));
    _text(c, '(−)극', const Offset(45, 188), size: 14, color: _blue, w: FontWeight.w900);
    _text(c, '(+)극', const Offset(355, 188), size: 14, color: _red, w: FontWeight.w900);
    final k = Curves.easeOut.transform(_seg(t, .05, 1));
    const mid = Offset(200, 120);
    // 파랑(Cu²⁺)은 왼쪽으로, 보라(MnO₄⁻)는 오른쪽으로 번진다
    final blue = Paint()..color = _blue.withValues(alpha: .55);
    final purple = Paint()..color = _purple.withValues(alpha: .55);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(mid.dx - 6 - 110 * k, mid.dy - 9, mid.dx + 2, mid.dy + 9), const Radius.circular(9)), blue);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(mid.dx - 2, mid.dy - 9, mid.dx + 6 + 110 * k, mid.dy + 9), const Radius.circular(9)), purple);
    c.drawLine(const Offset(200, 84), const Offset(200, 156), _stroke(_soft.withValues(alpha: .5), 1));
    if (k > .5) {
      _text(c, '파랑 Cu²⁺ (양이온)', Offset(200 - 70 * k, 94), size: 12, color: _blue, w: FontWeight.w900);
      _text(c, '보라 MnO₄⁻ (음이온)', Offset(200 + 70 * k, 148), size: 12, color: _purple, w: FontWeight.w900);
    }
    // 전지
    c.drawRect(const Rect.fromLTWH(186, 14, 28, 16), _fill(const Color(0xFF444444)));
    c.drawLine(const Offset(186, 22), const Offset(45, 22), _stroke(_ink, 1.4));
    c.drawLine(const Offset(45, 22), const Offset(45, 100), _stroke(_ink, 1.4));
    c.drawLine(const Offset(214, 22), const Offset(355, 22), _stroke(_ink, 1.4));
    c.drawLine(const Offset(355, 22), const Offset(355, 100), _stroke(_ink, 1.4));
    _text(c, '질산 칼륨 수용액에 적신 거름종이', const Offset(200, 46), size: 12, color: _soft, maxW: 300);
  }

  @override
  bool shouldRepaint(covariant _MigratePainter o) => o.t != t;
}

/// 이동 거리 그래프(0 ~ 12분): 보라 a mm/분, 파랑 b mm/분.
class _MigLinePainter extends CustomPainter {
  _MigLinePainter(this.a, this.b, {this.at});
  final int a;
  final int b;
  final int? at;
  static const _x0 = 56.0, _x1 = 360.0, _y0 = 220.0, _y1 = 24.0;
  @override
  void paint(Canvas c, Size s) {
    final vMax = (a > b ? a : b) * 12.0;
    double px(double t) => _x0 + (_x1 - _x0) * t / 12;
    double py(double v) => _y0 - (_y0 - _y1) * v / vMax;
    final ax = _stroke(_soft, 1.4);
    c.drawLine(const Offset(_x0, _y0), const Offset(_x1, _y0), ax);
    c.drawLine(const Offset(_x0, _y0), const Offset(_x0, _y1), ax);
    for (var t = 0; t <= 12; t += 2) {
      _text(c, '$t', Offset(px(t.toDouble()), _y0 + 10), size: 10, color: _soft);
    }
    final step = vMax / 4;
    for (var i = 0; i <= 4; i++) {
      final v = step * i;
      c.drawLine(Offset(_x0, py(v)), Offset(_x1, py(v)), _stroke(const Color(0x22000000), 1));
      _text(c, v.round().toString(), Offset(_x0 - 14, py(v)), size: 10, color: _soft);
    }
    _text(c, '이동한 거리(mm)', const Offset(_x0 + 4, 6), size: 11, color: _soft, center: false);
    _text(c, '시간(분)', const Offset(_x1 - 10, _y0 + 26), size: 11, color: _soft);
    c.drawLine(Offset(px(0), py(0)), Offset(px(12), py(a * 12.0)), _stroke(_purple, 3));
    c.drawLine(Offset(px(0), py(0)), Offset(px(12), py(b * 12.0)), _stroke(_blue, 3));
    _text(c, '보라 1분에 $a mm', Offset(px(10), py(a * 12.0) - 4), size: 11, color: _purple, w: FontWeight.w900);
    _text(c, '파랑 1분에 $b mm', Offset(px(10.6), py(b * 10.6) + 16), size: 11, color: _blue, w: FontWeight.w900);
    if (at != null) {
      final x = px(at!.toDouble());
      c.drawLine(Offset(x, _y0), Offset(x, py(a * at!.toDouble())), _stroke(_red, 1.6));
      _text(c, '$at분: ${a * at!} + ${b * at!} = ${(a + b) * at!} mm', Offset(x, _y1 + 8), size: 12, color: _red, w: FontWeight.w900, maxW: 240);
    }
  }

  @override
  bool shouldRepaint(covariant _MigLinePainter o) => o.a != a || o.b != b || o.at != at;
}

// ───────────────────────── 연관관계 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('물질의 구성', Offset(200, 130), Offset(310, 110), 1),
    ('원소 · 원자', Offset(90, 66), Offset(220, 34), 1),
    ('분자 · 화학식', Offset(310, 66), Offset(400, 34), 1),
    ('이온', Offset(310, 196), Offset(400, 186), 1),
    ('주기율표', Offset(90, 196), Offset(220, 186), 1),
    ('중1 입자 · 상태', Offset(62, 130), Offset(72, 72), 0),
    ('중2 물질의 특성', Offset(200, 24), Offset(72, 148), 0),
    ('중2 전기와 자기', Offset(338, 130), Offset(566, 40), 2),
    ('중3 화학 반응', Offset(200, 238), Offset(566, 110), 2),
    ('고등 통합과학', Offset(330, 238), Offset(566, 180), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (0, 6), (3, 7), (2, 8), (4, 9)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .55), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final w = wide ? (kind == 1 ? 160.0 : 140.0) : (i == 0 ? 120.0 : 112.0);
      final h = wide ? 46.0 : 32.0;
      final r = Rect.fromCenter(center: at(i), width: w, height: h);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), _stroke(col, 2));
      _text(c, name, at(i), size: wide ? 15 : 12.5, color: i == 0 ? Colors.white : col, maxW: wide ? w - 12 : 108);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}
