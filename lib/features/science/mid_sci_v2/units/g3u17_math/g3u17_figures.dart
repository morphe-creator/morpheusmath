/// 중과 (17) 날씨와 기후변화 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:u17_xxx:값 | 설명` 으로 부른다. [registerMidSciG3u17Figures] 가 등록한다.
/// 이름은 모두 `u17_` 로 시작한다(등록표가 앱 전체에서 하나라서 다른 단원 그림과 겹치지 않게).
/// - 움직임이 있어야 이해되는 곳(열기구 올라가기 · 에너지 흐름 · 대기 대순환 · 페트병 구름 · 공기 덩어리 상승 · 해륙풍 · 전선)은
///   그림 밖 단추로 움직이고, 값을 바꿔 보는 곳(온실 기체 양 · 기온 · 지표 기온 · 낮과 밤 · 전선 종류)은 −/+ 단추로 바꾼다.
///   나머지는 정지 그림(삽화)이다.
/// - 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 단추를 눌렀을 때 끝 모습만 바로 그린다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 사람은 그리지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../common.dart' show gFont, gFontFallback;
import '../../graph.dart' show plotPath;
import '../../template/branch.dart';
import '../../template/spec.dart' show SciGrade;
import 'g3u17_math.dart' show g3u17BranchReflectPlan, g3u17BranchCo2Plan;
import 'g3u17_devices.dart';

/// 과학 3 학년 색(단원 지도 · 노드와 같은 색).
final Color _acc = SciGrade.g3.color;

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _sky = Color(0xFFE3F0FB);
const _skyDeep = Color(0xFFB9D7F2);
const _land = Color(0xFFC9A46A);
const _sea = Color(0xFF5B9BD5);
const _cold = Color(0xFF2F6FDE);
const _warm = Color(0xFFE0762B);
const _sun = Color(0xFFF2B620);
const _heat = Color(0xFFD9442B);
const _cloud = Color(0xFFF4F6F8);
const _cloudLine = Color(0xFF9AA7B4);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSciG3u17FigureNames = [
  'u17_layers', 'u17_budget', 'u17_greenhouse', 'u17_co2', 'u17_energy', 'u17_cells', 'u17_jet', 'u17_sat', 'u17_bottle',
  'u17_cloud', 'u17_rain', 'u17_column', 'u17_breeze', 'u17_airmass', 'u17_front', 'u17_map', 'u17_highlow', 'u17_links',
  'u17_chain', 'u17_contrast', 'u17_tshirt', 'u17_flow', 'u17_cup', 'u17_warm',
  // 공통(틀): 「알아요 / 잘 모르겠어요」 갈림 카드 — template/branch.dart
  'msci_branch',
];

/// 포화 수증기량 표(공기 1 kg, 어림값) — 원고 · 기존 Step 과 같은 값.
const kU17SatTemps = [10, 15, 20, 25, 30];
const kU17SatGrams = [8, 10, 15, 20, 27];

/// 온실 기체 양 이름(−/+).
const kU17GasLevels = ['없음', '지금', '많아짐'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSciG3u17Figures() {
  if (_registered) return;
  _registered = true;
  // 1차시 문제: 층별 에너지 출입(열수지) · 복사 평형 실험 · 온난화 결과 · 대기권 그래프 다 그린 모습
  ElemExternalFigures.register('u17_flow', (c, f) => _Still(
        painter: _FlowPainter(U17Flow.of(_arg(f, 0, 'base')), hide: _arg(f, 1, 'none'), hl: _arg(f, 2, 'none')),
        h: _FlowPainter.H,
        w: _FlowPainter.W,
      ));
  ElemExternalFigures.register('u17_cup', (c, f) => _Still(painter: _CupPainter(f.args.isEmpty ? '20,30' : f.args.join(','))));
  ElemExternalFigures.register('u17_warm', (c, f) => const _Still(painter: _WarmPainter()));
  ElemExternalFigures.register('u17_layers', (c, f) => _arg(f, 0, '') == 'full'
      ? _Still(painter: _LayersPainter(1), h: 250)
      : _arg(f, 0, '') == 'heat'
      ? _Still(painter: _LayersPainter(1, heat: true), h: 250)
      : _PlayFigure(
        key: ValueKey('layers-${f.args}'), h: 250,
        interactive: _arg(f, 0, '') == 'try',
        ctls: const [],
        doLabel: '올라가 보기',
        ms: 6000,
        paint: (v, t) => _LayersPainter(t),
      ));
  // 흰 · 검은 티셔츠: 기본 = 처음 모습, :try = 「햇볕 쬐기」, :end = 다 데워진 모습(정지).
  ElemExternalFigures.register('u17_tshirt', (c, f) => _PlayFigure(
        key: ValueKey('tshirt-${f.args}'),
        interactive: _arg(f, 0, '') == 'try',
        ctls: const [],
        doLabel: '햇볕 쬐기',
        ms: 4000,
        still: _arg(f, 0, '') == 'end' ? 1 : 0,
        paint: (v, t) => _TshirtPainter(t),
      ));
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u17_reflect', topic: '반사 · 흡수', plan: g3u17BranchReflectPlan));
  midSciRegisterBranch(MidSciBranch(
    id: 'u17_co2why',
    topic: '이산화 탄소가 중요한 까닭',
    ask: '더 알아볼까요?',
    knowLabel: '넘어갈게요',
    unsureLabel: '궁금해요',
    learnedLabel: '알아봤어요',
    backLabel: '원래 흐름으로',
    enterFirst: true,
    plan: g3u17BranchCo2Plan,
  ));
  ElemExternalFigures.register('u17_budget', (c, f) => _Still(painter: _BudgetPainter(hi: _arg(f, 0, '') == 'hi')));
  ElemExternalFigures.register('u17_greenhouse', (c, f) => _PlayFigure(
        key: ValueKey('greenhouse-${f.args}'), h: 240,
        interactive: _arg(f, 1, '') == 'try',
        ctls: [_Ctl('온실 기체', 0, 2, 1, _int(f, 0, 1), fmt: (n) => kU17GasLevels[n])],
        doLabel: '에너지 흘려 보기',
        ms: 3600,
        still: 1,
        paint: (v, t) => _GreenhousePainter(v[0], t),
      ));
  ElemExternalFigures.register('u17_co2', (c, f) => const _Still(painter: _Co2Painter()));
  ElemExternalFigures.register('u17_energy', (c, f) => const _Still(painter: _EnergyPainter()));
  ElemExternalFigures.register('u17_cells', (c, f) => _PlayFigure(
        key: ValueKey('cells-${f.args}'), h: 250,
        interactive: _arg(f, 0, '') == 'try',
        ctls: const [],
        doLabel: '공기 돌리기',
        ms: 6400,
        still: _arg(f, 0, '') == 'end' ? 1 : 0,
        paint: (v, t) => _CellsPainter(t),
      ));
  ElemExternalFigures.register('u17_jet', (c, f) => const _Still(painter: _JetPainter()));
  ElemExternalFigures.register('u17_sat', (c, f) {
    if (_arg(f, 0, '') == 'try') {
      return _PlayFigure(
        key: ValueKey('sat-${f.args}'), h: 240,
        interactive: true,
        ctls: [_Ctl('기온', 10, 30, 5, 25, unit: '°C')],
        paint: (v, t) => _SatPainter(mode: 'try', temp: v[0], vapor: 10),
      );
    }
    if (_arg(f, 0, '') == 'curve') return const _Still(painter: _SatPainter(mode: 'curve', temp: 25, vapor: 15), h: 240);
    if (_arg(f, 0, '') == 'proposal' || _arg(f, 0, '') == 'check') return _Still(painter: _SatPainter(mode: _arg(f, 0, ''), temp: 25, vapor: 15), h: 240);
    final vapor = _int(f, 0, 15), temp = _int(f, 1, 25);
    return _Still(painter: _SatPainter(mode: _arg(f, 2, 'dew'), temp: temp, vapor: vapor), h: 240);
  });
  ElemExternalFigures.register('u17_bottle', (c, f) => _PlayFigure(
        key: ValueKey('bottle-${f.args}'), h: 240,
        interactive: _arg(f, 0, '') == 'try',
        ctls: const [],
        doLabel: '뚜껑 열기',
        ms: 3000,
        paint: (v, t) => _BottlePainter(t),
      ));
  ElemExternalFigures.register('u17_cloud', (c, f) {
    final mode = _arg(f, 1, '');
    final t0 = _int(f, 0, 24);
    if (mode == 'try') {
      return _PlayFigure(
        key: ValueKey('cloud-${f.args}'), h: 250,
        interactive: true,
        ctls: [_Ctl('지표 기온', 18, 28, 2, t0, unit: '°C')],
        doLabel: '공기 올려 보내기',
        ms: 5200,
        paint: (v, t) => _CloudPainter(v[0], 16, t),
      );
    }
    if (mode == 'q') return _Still(painter: _CloudPainter(t0, t0 == 26 ? 18 : 16, 0, quiz: true), h: 250);
    // 예제 그림: 지표 t0 · 이슬점(20 → 14)으로 끝 모습.
    return _Still(painter: _CloudPainter(t0, t0 == 20 ? 14 : 16, 1), h: 250);
  });
  ElemExternalFigures.register('u17_rain', (c, f) => const _Still(painter: _RainPainter(), h: 250));
  ElemExternalFigures.register('u17_column', (c, f) => const _Still(painter: _ColumnPainter(), h: 240));
  ElemExternalFigures.register('u17_breeze', (c, f) => _PlayFigure(
        key: ValueKey('breeze-${f.args}'), h: 240,
        interactive: _arg(f, 1, '') == 'try',
        ctls: [_Ctl('때', 0, 1, 1, _int(f, 0, 0), fmt: (n) => n == 0 ? '낮' : '밤')],
        doLabel: '바람 불기',
        ms: 3600,
        paint: (v, t) => _BreezePainter(night: v[0] == 1, t: t),
      ));
  ElemExternalFigures.register('u17_airmass', (c, f) => const _Still(painter: _AirmassPainter(), h: 250));
  ElemExternalFigures.register('u17_front', (c, f) => _PlayFigure(
        key: ValueKey('front-${f.args}'), h: 240,
        interactive: _arg(f, 1, '') == 'try',
        ctls: [_Ctl('전선', 0, 1, 1, _int(f, 0, 0), fmt: (n) => n == 0 ? '한랭 전선' : '온난 전선')],
        doLabel: '전선 움직이기',
        ms: 4400,
        still: 1,
        paint: (v, t) => _FrontPainter(v[0], t),
      ));
  ElemExternalFigures.register('u17_map', (c, f) => const _Still(painter: _MapPainter(), h: 250));
  ElemExternalFigures.register('u17_highlow', (c, f) => const _Still(painter: _HighLowPainter(), h: 240));
  ElemExternalFigures.register('u17_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(_int(f, 0, 11), wide: w)));
  ElemExternalFigures.register('u17_chain', (c, f) {
    final spec = g3u17Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('u17_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: g3u17Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;
int _int(ElemExternalFigure f, int i, int d) => int.tryParse(_arg(f, i, '')) ?? d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}


class _Still extends StatelessWidget {
  const _Still({required this.painter, this.h = 260, this.w = 400});
  final CustomPainter painter;

  /// 그림 설계 너비.
  final double w;

  /// 그림 설계 높이(400 × h).
  final double h;
  @override
  Widget build(BuildContext context) => ElemFigureStage(painter: painter, design: Size(w, h));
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
          _btn('u17-dec-$i', Icons.remove_rounded, '${ctl.label} 줄이기', v > ctl.min ? () => onSet(v - ctl.step) : null),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * k),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(ctl.label, style: _ui(11 * k, color: _soft)),
              Text(ctl.show(v), key: ValueKey('u17-val-$i'), style: _ui(14 * k, color: _acc, w: FontWeight.w900)),
            ]),
          ),
          _btn('u17-inc-$i', Icons.add_rounded, '${ctl.label} 늘리기', v < ctl.max ? () => onSet(v + ctl.step) : null),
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
        key: ValueKey('u17-do-$label'),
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


double _ease(double t) => Curves.easeInOut.transform(t.clamp(0.0, 1.0));

void _sunAt(Canvas c, Offset at, double r) {
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    c.drawLine(at + Offset(math.cos(a), math.sin(a)) * (r + 3), at + Offset(math.cos(a), math.sin(a)) * (r + 9), _stroke(_sun, 2.4));
  }
  c.drawCircle(at, r, _fill(_sun));
}

void _cloudAt(Canvas c, Offset at, double w, {double alpha = 1, Color fill = _cloud}) {
  if (alpha <= 0) return;
  final h = w * .45;
  final p = Paint()..color = fill.withValues(alpha: alpha);
  final l = Paint()
    ..color = _cloudLine.withValues(alpha: alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4;
  final blobs = [Offset(-w * .28, h * .1), Offset(0, -h * .18), Offset(w * .28, h * .08)];
  for (final b in blobs) {
    c.drawCircle(at + b, h * .55, l);
  }
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: at + Offset(0, h * .25), width: w, height: h * .55), Radius.circular(h * .3)), l);
  for (final b in blobs) {
    c.drawCircle(at + b, h * .55, p);
  }
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: at + Offset(0, h * .25), width: w, height: h * .55), Radius.circular(h * .3)), p);
}

void _pill(Canvas c, String s, Offset at, Color col, {double size = 12, double w = 0, bool filled = false}) {
  final ww = w > 0 ? w : s.length * size * .95 + 14;
  final r = Rect.fromCenter(center: at, width: ww, height: size + 10);
  c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)), _fill(filled ? col : _paper));
  c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)), _stroke(col, 1.6));
  _text(c, s, at, size: size, color: filled ? Colors.white : col, maxW: ww - 6);
}

// ───────────────────────── 대기권 네 층 · 열기구 ─────────────────────────

/// 높이(km)에 따른 기온(°C) 어림 꺾은선.
const _layerProfile = <(double, double)>[(0, 15), (11, -56), (20, -56), (50, -2), (80, -90), (90, -90), (100, -70)];

double u17LayerTemp(double km) {
  for (var i = 1; i < _layerProfile.length; i++) {
    final (h0, t0) = _layerProfile[i - 1];
    final (h1, t1) = _layerProfile[i];
    if (km <= h1) return _lerp(t0, t1, ((km - h0) / (h1 - h0)).clamp(0.0, 1.0));
  }
  return _layerProfile.last.$2;
}

/// 높이(km)의 층 이름.
String u17LayerName(double km) => km < 11 ? '대류권' : (km < 50 ? '성층권' : (km < 80 ? '중간권' : '열권'));

class _LayersPainter extends CustomPainter {
  _LayersPainter(this.t, {this.heat = false});
  final double t;

  /// 'heat': 공기를 데우는 「난로」 두 곳(지표 · 오존층)을 칠해 보여 준다(열기구 없이 정지 그림).
  final bool heat;
  static const _y0 = 232.0, _y1 = 28.0; // 0 km · 100 km
  static double y(double km) => _lerp(_y0, _y1, km / 100);
  static double x(double temp) => _lerp(222, 382, (temp + 100) / 130);

  @override
  void paint(Canvas c, Size s) {
    final km = 100 * _ease(t);
    // 왼쪽: 하늘 기둥(층 띠는 지나간 만큼만 이름이 보인다)
    const bands = [(0.0, 11.0, '대류권', Color(0xFFDDEEFB)), (11.0, 50.0, '성층권', Color(0xFFCFE3F6)), (50.0, 80.0, '중간권', Color(0xFFC3D6EE)), (80.0, 100.0, '열권', Color(0xFFB6C7E6))];
    for (final (a, b, name, col) in bands) {
      final r = Rect.fromLTRB(20, y(b), 190, y(a));
      c.drawRect(r, _fill(col));
      c.drawLine(Offset(20, y(b)), Offset(190, y(b)), _stroke(Colors.white, 1.2));
      if (km >= a + 1 || t >= 1) _text(c, name, Offset(70, (y(a) + y(b)) / 2), size: 12.5, color: _ink, maxW: 90);
    }
    if (heat) {
      c.drawRect(Rect.fromLTRB(20, y(30), 190, y(20)), _fill(_warm.withValues(alpha: .45)));
    }
    if (km > 18 || t >= 1) _text(c, '오존층', Offset(150, y(25)), size: 11, color: const Color(0xFF6A4FB0), maxW: 70);
    if (km > 85 || t >= 1) _text(c, '오로라', Offset(150, y(92)), size: 11, color: const Color(0xFF2E8B57), maxW: 70);
    if (km > 3 || t >= 1) _cloudAt(c, Offset(150, y(4)), 46);
    c.drawRect(Rect.fromLTRB(16, _y0, 194, _y0 + 10), _fill(_land));
    if (heat) {
      c.drawLine(const Offset(18, _y0 - 1), const Offset(192, _y0 - 1), _stroke(_heat, 4));
      _pill(c, '난로 ② 오존층 · 자외선 흡수', Offset(105, y(43)), _heat, size: 11.5, w: 166, filled: true);
      _arrow(c, Offset(32, y(38)), Offset(32, y(29)), _heat, w: 2);
      _pill(c, '난로 ① 지표 · 햇빛 흡수', Offset(98, y(15)), _heat, size: 11.5, w: 146, filled: true);
      _arrow(c, Offset(32, y(10)), Offset(32, _y0 - 2), _heat, w: 2);
    }
    // 높이 눈금
    for (final h in [0, 20, 40, 60, 80, 100]) {
      _text(c, '$h', Offset(206, y(h.toDouble())), size: 10.5, color: _soft, maxW: 28);
    }
    _text(c, 'km', Offset(206, _y1 - 14), size: 10.5, color: _soft, maxW: 28);
    // 열기구(난로 그림에서는 그리지 않는다)
    if (!heat) {
      final by = y(km);
      const bx = 110.0;
      c.drawCircle(Offset(bx, by - 18), 11, _fill(_warm));
      c.drawCircle(Offset(bx, by - 18), 11, _stroke(const Color(0xFF9A4A12), 1.4));
      c.drawLine(Offset(bx - 7, by - 10), Offset(bx - 4, by - 2), _stroke(_ink, 1.2));
      c.drawLine(Offset(bx + 7, by - 10), Offset(bx + 4, by - 2), _stroke(_ink, 1.2));
      c.drawRect(Rect.fromCenter(center: Offset(bx, by), width: 9, height: 6), _fill(const Color(0xFF8A5A2B)));
    }
    // 오른쪽: 기온 그래프(지나간 높이까지만)
    final axis = _stroke(_soft, 1.2);
    c.drawLine(Offset(222, _y0), Offset(386, _y0), axis);
    c.drawLine(Offset(x(0), _y0), Offset(x(0), _y1), _stroke(_soft.withValues(alpha: .35), 1));
    for (final tt in [-90, -60, -30, 0, 30]) {
      _text(c, '$tt', Offset(x(tt.toDouble()), _y0 + 11), size: 10, color: _soft, maxW: 30);
    }
    _text(c, '기온(°C)', Offset(300, _y0 + 24), size: 10.5, color: _soft, maxW: 80);
    final path = Path()..moveTo(x(u17LayerTemp(0)), y(0));
    for (var h = 1.0; h <= km; h += 1) {
      path.lineTo(x(u17LayerTemp(h)), y(h));
    }
    c.drawPath(path, _stroke(_heat, 2.6));
    if (heat) {
      // 난로 가까이가 따뜻하다: 지표(0 km)와 오존층 위쪽(약 50 km)
      for (final h in [0.0, 50.0]) {
        c.drawCircle(Offset(x(u17LayerTemp(h)), y(h)), 6, _fill(_warm));
        c.drawCircle(Offset(x(u17LayerTemp(h)), y(h)), 6, _stroke(_heat, 1.6));
      }
      _pill(c, '난로에 가까울수록 따뜻해요', const Offset(300, 14), _acc, size: 12, w: 170);
    } else if (t > 0) {
      final tt = u17LayerTemp(km).round();
      c.drawCircle(Offset(x(tt.toDouble()), y(km)), 4, _fill(_heat));
      _pill(c, '${km.round()} km · ${tt < 0 ? '−${-tt}' : '$tt'} °C · ${u17LayerName(km)}', const Offset(312, 14), _acc, size: 12, w: 170);
    } else {
      _pill(c, '땅 · 15 °C', const Offset(300, 14), _acc, size: 12, w: 120);
    }
  }

  @override
  bool shouldRepaint(covariant _LayersPainter o) => o.t != t || o.heat != heat;
}

// ───────────────────────── 태양 복사 에너지 100의 행방 ─────────────────────────

class _BudgetPainter extends CustomPainter {
  const _BudgetPainter({this.hi = false});
  final bool hi;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 260), _fill(const Color(0xFF1F2E4A)));
    _text(c, '우주', const Offset(370, 16), size: 12, color: Colors.white, maxW: 50);
    c.drawRect(const Rect.fromLTWH(0, 92, 400, 100), _fill(_sky));
    _text(c, '대기', const Offset(30, 104), size: 12, color: _soft, maxW: 50);
    c.drawRect(const Rect.fromLTWH(0, 192, 400, 68), _fill(_land));
    _text(c, '지표', const Offset(30, 240), size: 12, color: Colors.white, maxW: 50);
    _sunAt(c, const Offset(46, 40), 18);
    // 들어옴 100
    _arrow(c, const Offset(80, 50), const Offset(150, 200), _sun, w: 7);
    _pill(c, '태양 복사 100', const Offset(132, 22), const Color(0xFFB8860B), size: 12, w: 112, filled: true);
    // 반사 30
    _arrow(c, const Offset(150, 150), const Offset(200, 40), const Color(0xFFBFD3E6), w: 4);
    _pill(c, '반사 30', const Offset(214, 56), const Color(0xFF6B8FB3), size: 12, w: 70);
    // 흡수
    c.drawCircle(const Offset(128, 140), 6, _fill(_warm));
    _pill(c, '대기 흡수 20', const Offset(110, 168), _warm, size: 11.5, w: 96);
    c.drawCircle(const Offset(150, 202), 7, _fill(_warm));
    _pill(c, '지표 흡수 50', const Offset(150, 222), _warm, size: 11.5, w: 96);
    // 지구 복사 70 방출
    _arrow(c, const Offset(300, 200), const Offset(320, 32), _heat, w: 6);
    _pill(c, '지구 복사 70', const Offset(320, 120), _heat, size: 12, w: 100, filled: hi);
    if (hi) {
      final r = const Rect.fromLTWH(232, 62, 160, 26);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(13)), _fill(_acc));
      _text(c, '흡수 70 = 방출 70', r.center, size: 13, color: Colors.white, maxW: 150);
    }
  }

  @override
  bool shouldRepaint(covariant _BudgetPainter o) => o.hi != hi;
}

// ───────────────────────── 온실 효과(온실 기체 양 바꾸기) ─────────────────────────

/// 온실 기체 양(0 없음 · 1 지금 · 2 많아짐)에 따른 평균 기온 표시.
String u17GreenhouseTemp(int level) => switch (level) { 0 => '약 −18 °C', 1 => '약 15 °C', _ => '15 °C보다 높아짐' };

/// 지표에서 나간 화살 4개 가운데 되돌아오는 수.
int u17GreenhouseBack(int level) => const [0, 2, 3][level];

class _GreenhousePainter extends CustomPainter {
  _GreenhousePainter(this.level, this.t);
  final int level;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 240), _fill(const Color(0xFF1F2E4A)));
    c.drawRect(const Rect.fromLTWH(0, 70, 330, 110), _fill(_sky));
    _text(c, '대기', const Offset(26, 82), size: 12, color: _soft, maxW: 50);
    c.drawRect(const Rect.fromLTWH(0, 180, 330, 60), _fill(_land));
    _text(c, '지표', const Offset(26, 224), size: 12, color: Colors.white, maxW: 50);
    _sunAt(c, const Offset(40, 32), 14);
    // 온실 기체 알갱이
    final n = const [0, 7, 16][level];
    final rnd = math.Random(7);
    for (var i = 0; i < n; i++) {
      final p = Offset(60 + rnd.nextDouble() * 260, 86 + rnd.nextDouble() * 80);
      c.drawCircle(p, 4.2, _fill(const Color(0xFF6E7F8C)));
      c.drawCircle(p + const Offset(5, 0), 3, _fill(const Color(0xFF9AA7B4)));
    }
    _text(c, '온실 기체 ${kU17GasLevels[level]}', const Offset(250, 82), size: 11.5, color: _soft, maxW: 130);
    // 햇빛은 통과
    _arrow(c, const Offset(70, 48), Offset(_lerp(70, 120, 1), 178), _sun, w: 5);
    // 지구 복사 화살 4개: 위로 → (되돌아오는 것은) 아래로
    final back = u17GreenhouseBack(level);
    final k = _ease(t);
    for (var i = 0; i < 4; i++) {
      final x0 = 150.0 + i * 42;
      final returns = i < back;
      final up = _seg(k, 0, returns ? .55 : 1);
      final top = returns ? 110.0 : 20.0;
      final yUp = _lerp(178, top, up);
      if (k > 0) _arrow(c, Offset(x0, 178), Offset(x0, yUp), _heat, w: 3.4);
      if (returns && k > .55) {
        final dn = _seg(k, .55, 1);
        _arrow(c, Offset(x0 + 10, 110), Offset(x0 + 10, _lerp(110, 176, dn)), const Color(0xFFF08A5D), w: 3.4);
      }
    }
    if (k == 0) _text(c, '지구 복사 에너지', const Offset(220, 200), size: 11.5, color: Colors.white, maxW: 140);
    // 온도계
    final tr = Rect.fromLTWH(352, 60, 26, 150);
    c.drawRRect(RRect.fromRectAndRadius(tr, const Radius.circular(13)), _fill(Colors.white));
    final lv = k < 1 ? .45 : const [.18, .55, .8][level];
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(358, _lerp(200, 70, lv), 372, 204), const Radius.circular(7)), _fill(_heat));
    if (k >= 1) _pill(c, u17GreenhouseTemp(level), Offset(level == 2 ? 300 : 330, 40), _heat, size: 12, w: level == 2 ? 140 : 84, filled: true);
  }

  @override
  bool shouldRepaint(covariant _GreenhousePainter o) => o.level != level || o.t != t;
}

// ───────────────────────── 이산화 탄소 농도 · 기온 ─────────────────────────

/// (해, 이산화 탄소 농도 ppm, 평균 기온 변화 °C) — 깔끔한 어림값(1960년 320 → 2020년 410 ppm, 90 ppm 증가).
const kU17Co2 = <(int, double, double)>[(1960, 320, 0.0), (1970, 325, 0.0), (1980, 340, .2), (1990, 355, .4), (2000, 370, .4), (2010, 390, .7), (2020, 410, 1.0)];
const _co2 = kU17Co2;

class _Co2Painter extends CustomPainter {
  const _Co2Painter();
  static double x(int yr) => _lerp(56, 344, (yr - 1960) / 60);

  @override
  void paint(Canvas c, Size s) {
    final ax = _stroke(_soft, 1.2);
    c.drawLine(const Offset(56, 220), const Offset(344, 220), ax);
    c.drawLine(const Offset(56, 30), const Offset(56, 220), ax);
    c.drawLine(const Offset(344, 30), const Offset(344, 220), ax);
    for (final yr in [1960, 1980, 2000, 2020]) {
      _text(c, '$yr', Offset(x(yr), 232), size: 10.5, color: _soft, maxW: 40);
    }
    double yc(double ppm) => _lerp(220, 40, (ppm - 300) / 120);
    double yt(double d) => _lerp(220, 40, (d + .2) / 1.4);
    for (final p in [300, 340, 380, 420]) {
      _text(c, '$p', Offset(36, yc(p.toDouble())), size: 10, color: _cold, maxW: 34);
    }
    for (final d in [0.0, 0.4, 0.8, 1.2]) {
      _text(c, '+${d.toStringAsFixed(1)}', Offset(366, yt(d)), size: 10, color: _heat, maxW: 34);
    }
    final pc = Path(), pt = Path();
    for (var i = 0; i < _co2.length; i++) {
      final (yr, ppm, d) = _co2[i];
      if (i == 0) {
        pc.moveTo(x(yr), yc(ppm));
        pt.moveTo(x(yr), yt(d));
      } else {
        pc.lineTo(x(yr), yc(ppm));
        pt.lineTo(x(yr), yt(d));
      }
    }
    c.drawPath(pc, _stroke(_cold, 2.6));
    c.drawPath(pt, _stroke(_heat, 2.6));
    for (final (yr, ppm, d) in _co2) {
      c.drawCircle(Offset(x(yr), yc(ppm)), 3, _fill(_cold));
      c.drawCircle(Offset(x(yr), yt(d)), 3, _fill(_heat));
    }
    _pill(c, '이산화 탄소 농도(ppm)', const Offset(140, 16), _cold, size: 11, w: 150);
    _pill(c, '평균 기온 변화(°C)', const Offset(290, 16), _heat, size: 11, w: 132);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 위도별 에너지 불균형 ─────────────────────────

/// 위도(°)별 흡수 · 방출(어림, 같은 넓이 기준). 햇빛 각도(cos 위도)를 따라 휘는 곡선이고 약 38° 에서 만난다.
/// 흡수는 고위도로 갈수록 빠르게 줄고, 방출은 완만하게 준다.
double u17Absorb(double lat) => 40 + 280 * math.pow(math.cos(lat * math.pi / 180), 1.74).toDouble();
double u17Emit(double lat) => 150 + 95 * math.cos(lat * math.pi / 180);

/// 흡수 = 방출인 위도(°, 약 38).
double u17EnergyCross() {
  var lo = 0.0, hi = 90.0;
  for (var i = 0; i < 40; i++) {
    final m = (lo + hi) / 2;
    if (u17Absorb(m) > u17Emit(m)) {
      lo = m;
    } else {
      hi = m;
    }
  }
  return lo;
}

class _EnergyPainter extends CustomPainter {
  const _EnergyPainter();
  static double x(double lat) => _lerp(50, 380, lat / 90);
  static double y(double e) => _lerp(220, 30, (e - 40) / 300);

  @override
  void paint(Canvas c, Size s) {
    final cross = u17EnergyCross();
    // 남음 · 모자람 칠하기
    final surplus = Path()..moveTo(x(0), y(u17Absorb(0)));
    for (var l = 0.0; l <= cross; l += .5) {
      surplus.lineTo(x(l), y(u17Absorb(l)));
    }
    for (var l = cross; l >= 0; l -= .5) {
      surplus.lineTo(x(l), y(u17Emit(l)));
    }
    c.drawPath(surplus..close(), _fill(_warm.withValues(alpha: .25)));
    final deficit = Path()..moveTo(x(cross), y(u17Emit(cross)));
    for (var l = cross; l <= 90; l += .5) {
      deficit.lineTo(x(l), y(u17Emit(l)));
    }
    for (var l = 90.0; l >= cross; l -= .5) {
      deficit.lineTo(x(l), y(u17Absorb(l)));
    }
    c.drawPath(deficit..close(), _fill(_cold.withValues(alpha: .18)));
    final ax = _stroke(_soft, 1.2);
    c.drawLine(Offset(x(0), 220), Offset(x(90), 220), ax);
    c.drawLine(Offset(x(0), 220), Offset(x(0), 26), ax);
    for (final l in [0, 30, 60, 90]) {
      _text(c, '$l°', Offset(x(l.toDouble()), 232), size: 10.5, color: _soft, maxW: 30);
    }
    _text(c, '위도', const Offset(372, 246), size: 10.5, color: _soft, maxW: 40);
    _text(c, '에너지', const Offset(30, 18), size: 10.5, color: _soft, maxW: 50);
    Path curve(double Function(double) f) {
      final p = Path()..moveTo(x(0), y(f(0)));
      for (var l = .5; l <= 90; l += .5) {
        p.lineTo(x(l), y(f(l)));
      }
      return p;
    }

    c.drawPath(curve(u17Absorb), _stroke(_warm, 3)..strokeJoin = StrokeJoin.round);
    c.drawPath(curve(u17Emit), _stroke(_heat, 2.4)..strokeJoin = StrokeJoin.round);
    _pill(c, '흡수', Offset(x(8), y(u17Absorb(8)) - 16), _warm, size: 11.5, w: 46, filled: true);
    _pill(c, '방출', Offset(x(84), y(u17Emit(84)) - 16), _heat, size: 11.5, w: 46, filled: true);
    _text(c, '남음', Offset(x(16), y(260)), size: 13, color: const Color(0xFF9A4A12), maxW: 60);
    _text(c, '모자람', Offset(x(70), y(150)), size: 13, color: _cold, maxW: 70);
    c.drawLine(Offset(x(cross), 220), Offset(x(cross), y(u17Emit(cross))), _stroke(_soft, 1)..strokeCap = StrokeCap.butt);
    _text(c, '약 38°', Offset(x(cross), 206), size: 10.5, color: _soft, maxW: 50);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 대기 대순환(북반구) ─────────────────────────

/// 위도 띠별 지상 바람(이름, 서 → 동이면 true).
const kU17Winds = <(String, bool)>[('무역풍', false), ('편서풍', true), ('극동풍', false)];

class _CellsPainter extends CustomPainter {
  _CellsPainter(this.t);
  final double t;
  // 띠: 0 저위도(0 ~ 30°) · 1 중위도 · 2 고위도. 위가 극.
  static double bandTop(int i) => 210 - (i + 1) * 60.0;
  static double bandBot(int i) => 210 - i * 60.0;

  @override
  void paint(Canvas c, Size s) {
    _text(c, '지상 바람(위에서 본 모습)', const Offset(118, 12), size: 11.5, color: _soft, maxW: 210);
    _text(c, '공기의 순환(옆에서 본 모습)', const Offset(318, 12), size: 11.5, color: _soft, maxW: 160);
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTRB(16, bandTop(i), 226, bandBot(i));
      c.drawRect(r, _fill([const Color(0xFFFBE7CF), const Color(0xFFE5F1DC), const Color(0xFFE1ECF8)][i]));
      c.drawRect(r, _stroke(Colors.white, 1.4));
    }
    for (var i = 0; i <= 3; i++) {
      _text(c, '${i * 30}°', Offset(236, 210 - i * 60.0), size: 10.5, color: _soft, maxW: 30);
    }
    // 우리나라 위치(약 37°)
    final ky = 210 - 37 / 30 * 60;
    c.drawCircle(Offset(190, ky), 5, _fill(_acc));
    _text(c, '우리나라', Offset(190, ky + 14), size: 10.5, color: _acc, maxW: 60);
    // 오른쪽 옆모습: 지표선(x = 252) · 높이는 오른쪽
    c.drawLine(const Offset(252, 30), const Offset(252, 214), _stroke(_land, 4));
    final k = _ease(t);
    for (var i = 0; i < 3; i++) {
      final on = _seg(k, i * .25, i * .25 + .25);
      if (on <= 0) continue;
      final r = Rect.fromLTRB(262, bandTop(i) + 8, 380, bandBot(i) - 8);
      c.drawOval(r, _stroke(_acc.withValues(alpha: .65), 2));
      // 도는 방향: 0 · 2 는 지표에서 적도 쪽(아래로), 1 은 극 쪽(위로)
      final down = i != 1;
      final a = on * 2 * math.pi;
      final ang = down ? math.pi + a : math.pi - a; // 왼쪽(지표) 가운데에서 출발
      final dot = r.center + Offset(math.cos(ang) * r.width / 2, math.sin(ang) * r.height / 2);
      c.drawCircle(dot, 5, _fill(_heat));
      _arrow(c, Offset(r.left + 2, r.center.dy + (down ? -8 : 8)), Offset(r.left + 2, r.center.dy + (down ? 10 : -10)), _acc, w: 2.4);
    }
    if (k > 0) {
      _text(c, '상승', const Offset(372, 202), size: 10.5, color: _heat, maxW: 40);
      if (k > .25) _text(c, '하강', Offset(372, bandTop(0) + 2), size: 10.5, color: _cold, maxW: 40);
      if (k > .5) _text(c, '상승', Offset(372, bandTop(1) + 2), size: 10.5, color: _heat, maxW: 40);
      if (k > .75) _text(c, '하강', Offset(372, bandTop(2) + 4), size: 10.5, color: _cold, maxW: 40);
    }
    // 지상 바람 화살 · 이름(마지막에)
    final w = _seg(k, .75, 1);
    if (w > 0) {
      for (var i = 0; i < 3; i++) {
        final (name, east) = kU17Winds[i];
        final cy = (bandTop(i) + bandBot(i)) / 2;
        for (final dx in [40.0, 110.0]) {
          final a = Offset(dx + (east ? 0 : 50), cy - 8), b = Offset(dx + (east ? 50 : 0), cy - 8);
          _arrow(c, a, _olerp(a, b, w), [_warm, const Color(0xFF3F8F4E), _cold][i], w: 3);
        }
        _text(c, '$name ${east ? '서 → 동' : '동 → 서'}', Offset(110, cy + 14), size: 12, color: _ink, maxW: 190);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CellsPainter o) => o.t != t;
}

// ───────────────────────── 편서풍과 비행 ─────────────────────────

class _JetPainter extends CustomPainter {
  const _JetPainter();

  void _plane(Canvas c, Offset at, bool east) {
    final d = east ? 1.0 : -1.0;
    final p = Path()
      ..moveTo(at.dx + 22 * d, at.dy)
      ..lineTo(at.dx - 18 * d, at.dy - 5)
      ..lineTo(at.dx - 18 * d, at.dy + 5)
      ..close();
    c.drawPath(p, _fill(_ink));
    c.drawLine(at + Offset(-2 * d, 0), at + Offset(-8 * d, -14), _stroke(_ink, 4));
    c.drawLine(at + Offset(-2 * d, 0), at + Offset(-8 * d, 14), _stroke(_ink, 4));
  }

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 260), _fill(_sky));
    _pill(c, '인천', const Offset(40, 130), _acc, size: 12, w: 54, filled: true);
    _pill(c, '미국 서부', const Offset(352, 130), _acc, size: 12, w: 80, filled: true);
    for (final y in [110.0, 150.0]) {
      for (final x in [110.0, 200.0, 290.0]) {
        _arrow(c, Offset(x - 26, y), Offset(x + 26, y), const Color(0xFF7FA6C9), w: 2.4);
      }
    }
    _text(c, '편서풍 시속 100 km (서 → 동)', const Offset(200, 130), size: 12, color: const Color(0xFF3D6A93), maxW: 230);
    _plane(c, const Offset(200, 56), true);
    _arrow(c, const Offset(80, 56), const Offset(170, 56), _warm, w: 3);
    _text(c, '동쪽으로: 뒷바람 → 시속 800 + 100 = 900 km', const Offset(200, 28), size: 12, color: const Color(0xFF9A4A12), maxW: 380);
    _plane(c, const Offset(200, 204), false);
    _arrow(c, const Offset(320, 204), const Offset(230, 204), _cold, w: 3);
    _text(c, '서쪽으로: 맞바람 → 시속 800 − 100 = 700 km', const Offset(200, 236), size: 12, color: _cold, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 포화 수증기량 곡선 ─────────────────────────

/// 포화 수증기량 곡선 = 지수 함수 g = a·e^(bT) × (표 점을 정확히 지나게 하는 작은 보정).
///
/// 실제 포화 수증기량(Magnus/Tetens 식, 1기압 공기 1 kg)은 10 °C 7.6 · 15 °C 10.6 · 20 °C 14.7 · 25 °C 20.0 · 30 °C 27.2 g으로
/// 기온이 5 °C 오를 때마다 약 1.36배씩 늘어나는 지수 꼴이다. 표 값([kU17SatTemps] · [kU17SatGrams])에 로그 최소제곱으로
/// a · b 를 맞추고, 표 점에서의 비(표 값 ÷ 지수 값, 1 근처)를 매끄럽게 이어 곱한다. 비가 모두 1에 가까우면(표가 지수 꼴이면)
/// 곡선은 지수 곡선과 겹친다.
class U17SatCurve {
  U17SatCurve(this.temps, this.grams) {
    final n = temps.length;
    final xs = [for (final t in temps) t.toDouble()];
    final ys = [for (final g in grams) math.log(g.toDouble())];
    final mx = xs.reduce((p, q) => p + q) / n, my = ys.reduce((p, q) => p + q) / n;
    var sxy = 0.0, sxx = 0.0;
    for (var i = 0; i < n; i++) {
      sxy += (xs[i] - mx) * (ys[i] - my);
      sxx += (xs[i] - mx) * (xs[i] - mx);
    }
    b = sxy / sxx;
    a = math.exp(my - b * mx);
    ratios = [for (var i = 0; i < n; i++) grams[i] / base(xs[i])];
    // 비의 기울기: 가운데 차분(양 끝은 한쪽 차분)
    slopes = [
      for (var i = 0; i < n; i++)
        i == 0
            ? (ratios[1] - ratios[0]) / (xs[1] - xs[0])
            : i == n - 1
                ? (ratios[n - 1] - ratios[n - 2]) / (xs[n - 1] - xs[n - 2])
                : (ratios[i + 1] - ratios[i - 1]) / (xs[i + 1] - xs[i - 1]),
    ];
  }

  final List<int> temps;
  final List<int> grams;
  late final double a, b;
  late final List<double> ratios, slopes;

  /// 순수 지수 곡선.
  double base(double t) => a * math.exp(b * t);

  /// 보정 비(표 점에서 표 값 ÷ 지수 값).
  double ratio(double t) {
    if (t <= temps.first) return ratios.first;
    for (var i = 1; i < temps.length; i++) {
      if (t <= temps[i]) {
        final x0 = temps[i - 1].toDouble(), h = temps[i] - x0, s = (t - x0) / h;
        final s2 = s * s, s3 = s2 * s;
        return (2 * s3 - 3 * s2 + 1) * ratios[i - 1] + (s3 - 2 * s2 + s) * h * slopes[i - 1] + (-2 * s3 + 3 * s2) * ratios[i] + (s3 - s2) * h * slopes[i];
      }
    }
    return ratios.last;
  }

  double at(double t) => base(t) * ratio(t);

  /// 표 점이 순수 지수 곡선에서 벗어난 정도(g) — 미리보기 · 점검용.
  List<double> get misfit => [for (var i = 0; i < temps.length; i++) grams[i] - base(temps[i].toDouble())];
}

final kU17SatCurve = U17SatCurve(kU17SatTemps, kU17SatGrams);

/// 제안(15 °C 10 g → 11 g): 표가 지수 꼴에 거의 그대로 놓인다(미리보기 'u17_sat:proposal' 전용).
final kU17SatCurveProposal = U17SatCurve(kU17SatTemps, const [8, 11, 15, 20, 27]);

/// 포화 수증기량(g, 10 ~ 30 °C). 표 점(10 °C 8 g … 30 °C 27 g)을 정확히 지난다.
double u17Sat(double temp) => kU17SatCurve.at(temp.clamp(kU17SatTemps.first.toDouble(), kU17SatTemps.last.toDouble()));

/// 포화 수증기량 곡선 경로(0.25 °C 간격으로 함수 값을 이어 그린다 — 꺾이는 곳 없이 매끄럽다).
Path u17SatPath(Offset Function(double t, double g) at, {U17SatCurve? curve}) {
  final cv = curve ?? kU17SatCurve;
  final p = Path();
  final t0 = cv.temps.first.toDouble(), t1 = cv.temps.last.toDouble();
  for (var t = t0; t <= t1 + 1e-9; t += .25) {
    final o = at(t, cv.at(t));
    if (t == t0) {
      p.moveTo(o.dx, o.dy);
    } else {
      p.lineTo(o.dx, o.dy);
    }
  }
  return p;
}

/// 상대습도(%) — 포화를 넘으면 100.
double u17Rh(double vapor, double temp) => math.min(100, vapor / u17Sat(temp) * 100);

class _SatPainter extends CustomPainter {
  const _SatPainter({required this.mode, required this.temp, required this.vapor});

  /// 'try' 기온 바꾸기 · 'dew' 이슬점 예 · 'q' 문제(식히기 전) · 'cool' 식힌 뒤 응결량.
  final String mode;
  final int temp, vapor;
  static double x(double t) => _lerp(60, 370, (t - 5) / 30);
  static double y(double g) => _lerp(210, 30, g / 30);

  @override
  void paint(Canvas c, Size s) {
    final ax = _stroke(_soft, 1.2);
    c.drawLine(Offset(x(5), 210), Offset(x(35), 210), ax);
    c.drawLine(Offset(x(5), 210), Offset(x(5), 24), ax);
    for (final t in [10, 15, 20, 25, 30]) {
      _text(c, '$t', Offset(x(t.toDouble()), 222), size: 10.5, color: _soft, maxW: 30);
    }
    for (final g in [0, 10, 20, 30]) {
      _text(c, '$g', Offset(x(5) - 16, y(g.toDouble())), size: 10.5, color: _soft, maxW: 26);
    }
    _text(c, '기온(°C)', const Offset(330, 236), size: 10.5, color: _soft, maxW: 70);
    _text(c, '수증기량(g)', const Offset(70, 14), size: 10.5, color: _soft, maxW: 90);
    final cv = mode == 'proposal' ? kU17SatCurveProposal : kU17SatCurve;
    c.drawPath(u17SatPath((t, g) => Offset(x(t), y(g)), curve: cv), _stroke(_cold, 2.8)..strokeJoin = StrokeJoin.round);
    for (var i = 0; i < cv.temps.length; i++) {
      c.drawCircle(Offset(x(cv.temps[i].toDouble()), y(cv.grams[i].toDouble())), 3.2, _fill(_cold));
    }
    if (mode == 'proposal' || mode == 'check') {
      // 점검용: 실제 값(Magnus 식) 점선과 표 점의 값
      final real = Path();
      for (var t = 10.0; t <= 30.0 + 1e-9; t += .25) {
        final es = 6.112 * math.exp(17.67 * t / (t + 243.5));
        final o = Offset(x(t), y(622 * es / (1013.25 - es)));
        t == 10 ? real.moveTo(o.dx, o.dy) : real.lineTo(o.dx, o.dy);
      }
      c.drawPath(real, _stroke(_heat.withValues(alpha: .6), 1.4));
      for (var i = 0; i < cv.temps.length; i++) {
        _text(c, '${cv.grams[i]}', Offset(x(cv.temps[i].toDouble()) - 12, y(cv.grams[i].toDouble()) - 10), size: 10, color: _cold, maxW: 24);
      }
      _pill(c, mode == 'proposal' ? '제안: 15 °C 11 g' : '지금 표: 15 °C 10 g', const Offset(150, 46), _acc, size: 11.5, w: 140, filled: true);
      _text(c, '빨간 가는 선: 실제 값(Magnus 식)', const Offset(150, 70), size: 10, color: _heat, maxW: 200);
    }
    _text(c, '포화 수증기량', Offset(x(29), y(28.5)), size: 11, color: _cold, maxW: 90);
    final pt = Offset(x(temp.toDouble()), y(vapor.toDouble()));
    switch (mode) {
      case 'try':
        final rh = u17Rh(vapor.toDouble(), temp.toDouble());
        final sat = u17Sat(temp.toDouble());
        c.drawLine(Offset(x(temp.toDouble()), y(sat)), Offset(x(temp.toDouble()), 210), _stroke(_soft.withValues(alpha: .5), 1)..strokeCap = StrokeCap.butt);
        c.drawCircle(pt, 6, _fill(_acc));
        final over = vapor > sat;
        final rhs = rh == rh.roundToDouble() ? '${rh.round()} %' : '약 ${rh.round()} %';
        _pill(c, over ? '포화 · ${(vapor - sat).round()} g 응결' : '상대습도 $rhs', const Offset(170, 46), _acc, size: 13, w: 150, filled: true);
        _text(c, '수증기 $vapor g · 포화 ${sat.round()} g', const Offset(170, 72), size: 11.5, color: _soft, maxW: 170);
      case 'q':
        c.drawCircle(pt, 6, _fill(_acc));
        _arrow(c, pt, Offset(x(10), y(vapor.toDouble())), _acc, w: 2.4);
        _pill(c, '10 °C까지 식히면 응결량 = ? g', const Offset(162, 54), _acc, size: 11.5, w: 180);
      case 'cool':
        c.drawCircle(pt, 6, _fill(_acc));
        c.drawLine(pt, Offset(x(10), y(vapor.toDouble())), _stroke(_acc, 2)..strokeCap = StrokeCap.butt);
        c.drawLine(Offset(x(10), y(vapor.toDouble())), Offset(x(10), y(8)), _stroke(_heat, 3));
        _text(c, '응결', Offset(x(10) + 22, (y(vapor.toDouble()) + y(8)) / 2), size: 12, color: _heat, maxW: 40);
      case 'curve' || 'proposal' || 'check': // 곡선만(욕실 예시와 함께) · 점검용
        break;
      default: // dew
        final dew = kU17SatTemps[kU17SatGrams.indexOf(vapor).clamp(0, 4)].toDouble();
        c.drawCircle(pt, 6, _fill(_acc));
        _arrow(c, pt, Offset(x(dew) + 6, y(vapor.toDouble())), _acc, w: 2.4);
        c.drawCircle(Offset(x(dew), y(vapor.toDouble())), 5, _fill(_heat));
        c.drawLine(Offset(x(dew), y(vapor.toDouble())), Offset(x(dew), 210), _stroke(_heat, 1.4)..strokeCap = StrokeCap.butt);
        _pill(c, '이슬점 ${dew.round()} °C', Offset(x(dew) - 10, y(vapor.toDouble()) - 22), _heat, size: 12, w: 96, filled: true);
    }
  }

  @override
  bool shouldRepaint(covariant _SatPainter o) => o.temp != temp || o.mode != mode || o.vapor != vapor;
}

// ───────────────────────── 페트병 구름 실험 ─────────────────────────

class _BottlePainter extends CustomPainter {
  _BottlePainter(this.t);
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final k = _ease(t);
    final body = RRect.fromRectAndRadius(const Rect.fromLTRB(130, 60, 230, 220), const Radius.circular(22));
    c.drawRRect(body, _fill(const Color(0xFFEFF6FB)));
    // 김 서림
    final fog = _seg(k, .25, 1);
    if (fog > 0) {
      final rnd = math.Random(3);
      for (var i = 0; i < 70; i++) {
        final p = Offset(140 + rnd.nextDouble() * 80, 70 + rnd.nextDouble() * 120);
        c.drawCircle(p, 3 + rnd.nextDouble() * 3, _fill(Colors.white.withValues(alpha: .75 * fog)));
      }
      c.drawRRect(body, _fill(const Color(0xFFDCE3EA).withValues(alpha: .55 * fog)));
    }
    c.drawRect(const Rect.fromLTRB(132, 196, 228, 218), _fill(_sea.withValues(alpha: .5)));
    c.drawRRect(body, _stroke(_cloudLine, 2.4));
    c.drawRect(const Rect.fromLTRB(162, 40, 198, 60), _fill(const Color(0xFFEFF6FB)));
    c.drawRect(const Rect.fromLTRB(162, 40, 198, 60), _stroke(_cloudLine, 2));
    // 뚜껑(펌프)
    final lift = 46 * _seg(k, 0, .25);
    final cap = Rect.fromLTRB(156, 24 - lift, 204, 42 - lift);
    c.drawRRect(RRect.fromRectAndRadius(cap, const Radius.circular(4)), _fill(_acc));
    _text(c, '펌프 뚜껑', Offset(180, 33 - lift), size: 10.5, color: Colors.white, maxW: 60);
    if (k == 0) {
      _pill(c, '압축된 공기 · 향 연기 조금', const Offset(320, 90), _soft, size: 11.5, w: 150);
      _pill(c, '병이 단단해요', const Offset(320, 120), _soft, size: 11.5, w: 110);
    } else {
      // 부피가 커지는 방향(병 바깥쪽) 화살표: 왼쪽 셋, 오른쪽 아래 하나(말풍선과 겹치지 않게).
      for (final dy in [80.0, 130.0, 180.0]) {
        _arrow(c, Offset(120, dy), Offset(_lerp(120, 92, k), dy), _cold, w: 2.4);
      }
      _arrow(c, const Offset(240, 180), Offset(_lerp(240, 268, k), 180), _cold, w: 2.4);
      _pill(c, '부피 커짐 → 온도 내려감', const Offset(320, 90), _cold, size: 11.5, w: 150);
      if (fog > .5) _pill(c, '이슬점 아래 → 뿌옇게!', const Offset(320, 130), _acc, size: 12, w: 150, filled: true);
    }
  }

  @override
  bool shouldRepaint(covariant _BottlePainter o) => o.t != t;
}

// ───────────────────────── 공기 덩어리 상승 · 구름 밑면 ─────────────────────────

/// 구름 밑면 높이(m): (지표 기온 − 이슬점) × 100.
int u17CloudBase(int t0, int dew) => (t0 - dew) * 100;

class _CloudPainter extends CustomPainter {
  _CloudPainter(this.t0, this.dew, this.t, {this.quiz = false});
  final int t0, dew;
  final double t;
  final bool quiz;
  static const _top = 1400.0;
  static double y(double h) => _lerp(226, 36, h / _top);
  static double xAt(double h) => _lerp(40, 300, h / _top);

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 250), _fill(_sky));
    final hill = Path()
      ..moveTo(0, 236)
      ..lineTo(20, 226)
      ..lineTo(xAt(_top), y(_top))
      ..lineTo(340, 236)
      ..close();
    c.drawPath(hill, _fill(const Color(0xFF8DB07A)));
    c.drawRect(const Rect.fromLTWH(0, 236, 400, 14), _fill(_land));
    for (final h in [0, 400, 800, 1200]) {
      c.drawLine(Offset(352, y(h.toDouble())), Offset(360, y(h.toDouble())), _stroke(_soft, 1.2));
      _text(c, '$h m', Offset(380, y(h.toDouble())), size: 10, color: _soft, maxW: 40);
    }
    final base = u17CloudBase(t0, dew).toDouble();
    final k = _ease(t);
    final h = _top * k;
    if (!quiz && k > 0 && h >= base) {
      // 밑면 위로 구름
      _cloudAt(c, Offset(xAt(base) + 50, y(base) - 18), 90, alpha: _seg(h, base, base + 200));
      c.drawLine(Offset(0, y(base)), Offset(352, y(base)), _stroke(_heat, 1.4)..strokeCap = StrokeCap.butt);
      _pill(c, '구름 밑면 ${base.round()} m', Offset(110, y(base) - 14), _heat, size: 11.5, w: 116, filled: true);
    }
    // 공기 덩어리
    final at = Offset(xAt(h), y(h) - 14);
    c.drawCircle(at, 13, _fill(Colors.white.withValues(alpha: .85)));
    c.drawCircle(at, 13, _stroke(_acc, 2));
    final temp = h < base ? t0 - h / 100 : dew.toDouble();
    final label = quiz
        ? '지표 $t0 °C · 이슬점 $dew °C'
        : (h < base || k == 0 ? '공기 ${temp.round()} °C · 이슬점 $dew °C' : '이슬점 도달 → 응결');
    _pill(c, label, const Offset(130, 18), _acc, size: 12, w: 220);
    if (quiz) _pill(c, '구름 밑면 = ? m', Offset(xAt(700), y(700) - 30), _heat, size: 12, w: 120);
  }

  @override
  bool shouldRepaint(covariant _CloudPainter o) => o.t != t || o.t0 != t0 || o.dew != dew;
}

// ───────────────────────── 빙정설 · 병합설 ─────────────────────────

class _RainPainter extends CustomPainter {
  const _RainPainter();

  void _ice(Canvas c, Offset at, double r) {
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      c.drawLine(at + Offset(math.cos(a), math.sin(a)) * r, at - Offset(math.cos(a), math.sin(a)) * r, _stroke(_cold, 1.8));
    }
  }

  void _drop(Canvas c, Offset at, double r) => c.drawCircle(at, r, _fill(_sea));

  @override
  void paint(Canvas c, Size s) {
    // 왼쪽: 차가운 구름
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(6, 30, 188, 210), const Radius.circular(12)), _fill(const Color(0xFFEAF2FB)));
    _text(c, '차가운 구름 · 빙정설', const Offset(100, 18), size: 12.5, color: _cold, maxW: 190);
    _cloudAt(c, const Offset(100, 74), 150);
    _ice(c, const Offset(70, 70), 6);
    _ice(c, const Offset(122, 66), 5);
    for (final p in [const Offset(90, 84), const Offset(140, 80), const Offset(56, 86)]) {
      _drop(c, p, 2.4);
    }
    _arrow(c, const Offset(90, 84), const Offset(76, 74), _soft, w: 1.6);
    _text(c, '얼음 알갱이가 커짐', const Offset(100, 116), size: 11, color: _ink, maxW: 170);
    c.drawLine(const Offset(14, 168), const Offset(186, 168), _stroke(_soft, 1)..strokeCap = StrokeCap.butt);
    _text(c, '0 °C', const Offset(28, 160), size: 10, color: _soft, maxW: 34);
    _ice(c, const Offset(70, 146), 7);
    _text(c, '눈', const Offset(88, 146), size: 11.5, color: _cold, maxW: 30);
    _drop(c, const Offset(130, 200), 5);
    _arrow(c, const Offset(130, 140), const Offset(130, 190), _soft, w: 1.6);
    _text(c, '녹으면 비', const Offset(130, 224), size: 11.5, color: _sea, maxW: 80);
    // 오른쪽: 따뜻한 구름
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(206, 30, 188, 210), const Radius.circular(12)), _fill(const Color(0xFFFDF0E2)));
    _text(c, '따뜻한 구름 · 병합설', const Offset(300, 18), size: 12.5, color: _warm, maxW: 190);
    _cloudAt(c, const Offset(300, 74), 150, fill: const Color(0xFFF8F8F8));
    _drop(c, const Offset(268, 70), 3);
    _drop(c, const Offset(292, 78), 5);
    _drop(c, const Offset(330, 68), 2.6);
    _arrow(c, const Offset(270, 72), const Offset(286, 77), _soft, w: 1.6);
    _text(c, '물방울이 부딪쳐 합쳐짐', const Offset(300, 116), size: 11, color: _ink, maxW: 180);
    _drop(c, const Offset(300, 160), 8);
    _arrow(c, const Offset(300, 172), const Offset(300, 200), _soft, w: 1.6);
    _text(c, '커져서 비', const Offset(300, 224), size: 11.5, color: _sea, maxW: 80);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 공기 기둥과 기압 ─────────────────────────

class _ColumnPainter extends CustomPainter {
  const _ColumnPainter();

  @override
  void paint(Canvas c, Size s) {
    final m = Path()
      ..moveTo(150, 220)
      ..lineTo(290, 110)
      ..lineTo(400, 220)
      ..close();
    c.drawPath(m, _fill(const Color(0xFF8DB07A)));
    c.drawRect(const Rect.fromLTWH(0, 220, 400, 20), _fill(_land));
    // 공기 기둥 두 개
    final rnd = math.Random(5);
    void column(Rect r, int n) {
      c.drawRect(r, _fill(_skyDeep.withValues(alpha: .45)));
      c.drawRect(r, _stroke(_cold.withValues(alpha: .6), 1.4));
      for (var i = 0; i < n; i++) {
        final p = Offset(r.left + 6 + rnd.nextDouble() * (r.width - 12), r.top + 6 + rnd.nextDouble() * (r.height - 12));
        c.drawCircle(p, 2.6, _fill(_cold));
      }
    }
    column(const Rect.fromLTRB(60, 20, 110, 220), 46);
    column(const Rect.fromLTRB(265, 20, 315, 110), 18);
    _pill(c, '바닷가 · 약 1013 hPa', const Offset(86, 232), _acc, size: 11.5, w: 140, filled: true);
    _pill(c, '산 정상 · 기압 더 낮음', const Offset(290, 124), _acc, size: 11.5, w: 150, filled: true);
    // 부푼 과자 봉지
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(330, 60, 372, 96), const Radius.circular(14)), _fill(_warm));
    _text(c, '빵빵', const Offset(351, 78), size: 11, color: Colors.white, maxW: 40);
    _text(c, '위에 쌓인 공기', const Offset(160, 40), size: 11.5, color: _soft, maxW: 120);
    _arrow(c, const Offset(118, 40), const Offset(110, 40), _soft, w: 1.4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 해륙풍 ─────────────────────────

class _BreezePainter extends CustomPainter {
  _BreezePainter({required this.night, required this.t});
  final bool night;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 240), _fill(night ? const Color(0xFF2B3A58) : _sky));
    c.drawRect(const Rect.fromLTWH(0, 180, 200, 60), _fill(_land));
    c.drawRect(const Rect.fromLTWH(200, 186, 200, 54), _fill(_sea));
    _text(c, '육지', const Offset(100, 222), size: 12.5, color: Colors.white, maxW: 60);
    _text(c, '바다', const Offset(300, 222), size: 12.5, color: Colors.white, maxW: 60);
    if (night) {
      c.drawCircle(const Offset(40, 36), 14, _fill(const Color(0xFFF4E9B5)));
      c.drawCircle(const Offset(47, 31), 12, _fill(const Color(0xFF2B3A58)));
    } else {
      _sunAt(c, const Offset(40, 36), 14);
    }
    final k = _ease(t);
    // 더 따뜻한 쪽: 낮 = 육지 · 밤 = 바다
    final warmX = night ? 300.0 : 100.0, coolX = night ? 100.0 : 300.0;
    final lbl = night ? Colors.white : _ink;
    if (k == 0) {
      _text(c, night ? '밤: 육지가 빨리 식어요' : '낮: 육지가 빨리 데워져요', const Offset(220, 30), size: 12.5, color: lbl, maxW: 240);
      return;
    }
    final a = _seg(k, 0, .35);
    _arrow(c, Offset(warmX, 170), Offset(warmX, _lerp(170, 80, a)), _heat, w: 3.4);
    _pill(c, '저기압', Offset(warmX, 160), _heat, size: 11.5, w: 62, filled: true);
    _pill(c, '고기압', Offset(coolX, 160), _cold, size: 11.5, w: 62, filled: true);
    final b = _seg(k, .35, 1);
    if (b > 0) {
      // 위쪽은 반대로, 아래(지상)는 차가운 쪽 → 따뜻한 쪽
      _arrow(c, Offset(warmX, 76), _olerp(Offset(warmX, 76), Offset(coolX, 76), b), _soft, w: 2.2);
      _arrow(c, Offset(coolX, 80), _olerp(Offset(coolX, 80), Offset(coolX, 150), b), _cold, w: 2.2);
      _arrow(c, Offset(coolX, 140), _olerp(Offset(coolX, 140), Offset(warmX, 140), b), _acc, w: 4.2);
    }
    if (k >= 1) _pill(c, night ? '육풍: 육지 → 바다' : '해풍: 바다 → 육지', const Offset(200, 112), _acc, size: 13, w: 150, filled: true);
  }

  @override
  bool shouldRepaint(covariant _BreezePainter o) => o.t != t || o.night != night;
}

// ───────────────────────── 우리나라 주변 기단 ─────────────────────────

class _AirmassPainter extends CustomPainter {
  const _AirmassPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(160, 100, 80, 50), const Radius.circular(14)), _fill(_land));
    _text(c, '한반도', const Offset(200, 125), size: 13, color: Colors.white, maxW: 70);
    final items = <(String, String, Offset, Color, bool)>[
      ('시베리아 기단', '한랭 건조 · 겨울', const Offset(80, 40), _cold, false),
      ('오호츠크해 기단', '한랭 다습 · 초여름', const Offset(320, 40), _cold, true),
      ('양쯔강 기단', '온난 건조 · 봄 가을', const Offset(80, 210), _warm, false),
      ('북태평양 기단', '고온 다습 · 여름', const Offset(320, 210), _heat, true),
    ];
    for (final (name, prop, at, col, wet) in items) {
      final r = Rect.fromCenter(center: at, width: 150, height: 58);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)), _fill(col.withValues(alpha: wet ? .28 : .14)));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)), _stroke(col, wet ? 2.4 : 1.6));
      _text(c, name, at - const Offset(0, 11), size: 12.5, color: col, maxW: 140);
      _text(c, prop, at + const Offset(0, 11), size: 11, color: _ink, maxW: 140);
      final to = Offset(200 + (at.dx < 200 ? -30 : 30), 125 + (at.dy < 125 ? -18 : 18));
      _arrow(c, _olerp(at, to, .45), to, col, w: 2.4);
    }
    _text(c, '대륙 → 건조 · 바다 → 습함', const Offset(200, 82), size: 10.5, color: _soft, maxW: 170);
    _text(c, '북쪽 → 차가움 · 남쪽 → 따뜻함', const Offset(200, 170), size: 10.5, color: _soft, maxW: 190);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 한랭 전선 · 온난 전선 ─────────────────────────

class _FrontPainter extends CustomPainter {
  _FrontPainter(this.kind, this.t);

  /// 0 한랭 전선 · 1 온난 전선.
  final int kind;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 240), _fill(_sky));
    c.drawRect(const Rect.fromLTWH(0, 214, 400, 26), _fill(_land));
    final k = _ease(t);
    final cold = kind == 0;
    // 전선 위치(땅과 만나는 점)가 오른쪽으로 움직인다.
    final fx = _lerp(150, 230, k);
    final wedge = Path();
    if (cold) {
      // 찬 공기(왼쪽)가 가파른 쐐기로 파고듦
      wedge
        ..moveTo(0, 214)
        ..lineTo(fx, 214)
        ..quadraticBezierTo(fx - 30, 150, fx - 70, 70)
        ..lineTo(0, 70)
        ..close();
    } else {
      // 찬 공기(오른쪽) 위로 따뜻한 공기가 완만하게 올라탐
      wedge
        ..moveTo(400, 214)
        ..lineTo(fx, 214)
        ..lineTo(400, 120)
        ..close();
    }
    c.drawPath(wedge, _fill(_cold.withValues(alpha: .28)));
    c.drawPath(wedge, _stroke(_cold, 2));
    _text(c, '찬 공기', cold ? const Offset(60, 180) : const Offset(350, 196), size: 12.5, color: _cold, maxW: 70);
    _text(c, '따뜻한 공기', cold ? const Offset(320, 190) : const Offset(90, 190), size: 12.5, color: _warm, maxW: 90);
    // 미는 쪽 화살
    if (cold) {
      _arrow(c, Offset(fx - 110, 200), Offset(fx - 50, 200), _cold, w: 3);
      _arrow(c, Offset(fx + 6, 200), Offset(fx + 26, 120), _warm, w: 2.6);
    } else {
      _arrow(c, Offset(fx - 120, 200), Offset(fx - 60, 200), _warm, w: 3);
      _arrow(c, Offset(fx + 10, 196), Offset(fx + 150, 132), _warm, w: 2.6);
    }
    final cl = _seg(k, .45, 1);
    if (cl > 0) {
      if (cold) {
        // 높이 솟은 적운형 + 좁은 소나기
        for (var i = 0; i < 3; i++) {
          _cloudAt(c, Offset(fx + 20, 110 - i * 26.0), 74 - i * 8.0, alpha: cl);
        }
        for (var i = 0; i < 5; i++) {
          final x = fx + 4 + i * 8.0;
          c.drawLine(Offset(x, 140), Offset(x - 4, 206), _stroke(_sea.withValues(alpha: cl), 2));
        }
      } else {
        // 넓게 퍼진 층운형 + 넓은 이슬비
        for (var i = 0; i < 4; i++) {
          _cloudAt(c, Offset(fx + 30 + i * 42.0, 168 - i * 12.0), 64, alpha: cl);
        }
        for (var i = 0; i < 12; i++) {
          final x = fx + 14 + i * 13.0;
          c.drawLine(Offset(x, 190 - i * 3.0), Offset(x - 2, 210), _stroke(_sea.withValues(alpha: cl * .8), 1.2));
        }
      }
    }
    _pill(c, cold ? '한랭 전선' : '온난 전선', const Offset(70, 20), _acc, size: 12.5, w: 96, filled: true);
    if (k >= 1) _pill(c, cold ? '적운형 · 좁은 곳 소나기' : '층운형 · 넓은 곳 이슬비', const Offset(270, 20), cold ? _cold : _warm, size: 12, w: 180);
  }

  @override
  bool shouldRepaint(covariant _FrontPainter o) => o.t != t || o.kind != kind;
}

// ───────────────────────── 일기도 ─────────────────────────

class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 250), _fill(const Color(0xFFF7FAFD)));
    const h = Offset(110, 125), l = Offset(292, 125);
    for (var i = 0; i < 3; i++) {
      final r = 26.0 + i * 30;
      c.drawCircle(h, r, _stroke(_soft, 1.4));
      _text(c, '${1024 - i * 4}', h + Offset(0, -r - 1), size: 10.5, color: _soft, maxW: 40);
    }
    for (var i = 0; i < 4; i++) {
      final r = 18.0 + i * 24;
      c.drawCircle(l, r, _stroke(_soft, 1.4));
      _text(c, '${1000 + i * 4}', l + Offset(0, r + 1), size: 10.5, color: _soft, maxW: 40);
    }
    _text(c, '고', h, size: 22, color: _cold, w: FontWeight.w900, maxW: 40);
    _text(c, '저', l, size: 22, color: _heat, w: FontWeight.w900, maxW: 40);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + .3;
      final u = Offset(math.cos(a), math.sin(a));
      _arrow(c, h + u * 34, h + u * 52, _cold, w: 2);
      _arrow(c, l + u * 100, l + u * 80, _heat, w: 2);
    }
    _text(c, '단위 hPa · 4 hPa 간격', const Offset(200, 238), size: 10.5, color: _soft, maxW: 170);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 고기압 · 저기압 공기 흐름 ─────────────────────────

class _HighLowPainter extends CustomPainter {
  const _HighLowPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 240), _fill(_sky));
    c.drawRect(const Rect.fromLTWH(0, 200, 400, 40), _fill(_land));
    // 고기압: 내려와 퍼짐
    _arrow(c, const Offset(100, 50), const Offset(100, 170), _cold, w: 3.4);
    _arrow(c, const Offset(96, 190), const Offset(30, 190), _cold, w: 2.6);
    _arrow(c, const Offset(104, 190), const Offset(170, 190), _cold, w: 2.6);
    _sunAt(c, const Offset(150, 46), 12);
    _pill(c, '고기압 · 하강 기류 · 맑음', const Offset(100, 222), _cold, size: 11.5, w: 170, filled: true);
    // 저기압: 모여 올라감
    _arrow(c, const Offset(230, 190), const Offset(292, 190), _heat, w: 2.6);
    _arrow(c, const Offset(370, 190), const Offset(308, 190), _heat, w: 2.6);
    _arrow(c, const Offset(300, 176), const Offset(300, 86), _heat, w: 3.4);
    _cloudAt(c, const Offset(300, 62), 110);
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(270 + i * 18.0, 96), Offset(264 + i * 18.0, 130), _stroke(_sea, 1.8));
    }
    _pill(c, '저기압 · 상승 기류 · 구름 · 비', const Offset(300, 222), _heat, size: 11.5, w: 190, filled: true);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 최종정리 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치.
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('날씨와 기후변화', Offset(200, 130), Offset(320, 110), 1),
    ('복사 평형 · 온실 효과', Offset(90, 70), Offset(230, 30), 1),
    ('대기 대순환', Offset(310, 70), Offset(410, 30), 1),
    ('상대습도 · 구름', Offset(310, 190), Offset(320, 190), 1),
    ('대기권 네 층', Offset(90, 190), Offset(180, 110), 1),
    ('기압 · 기단 · 전선', Offset(200, 236), Offset(456, 110), 1),
    ('중1 열', Offset(72, 130), Offset(62, 40), 0),
    ('중1 기체의 성질', Offset(334, 236), Offset(62, 180), 0),
    ('중3 수권과 해수의 순환', Offset(330, 130), Offset(578, 40), 2),
    ('고등 통합과학', Offset(200, 24), Offset(578, 110), 2),
    ('고등 지구과학', Offset(66, 236), Offset(578, 180), 2),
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


// ───────────────────────── 흰 티셔츠 · 검은 티셔츠 (반사와 흡수) ─────────────────────────

/// 시작 25 °C → 흰 30 °C, 검은 40 °C (깔끔한 어림값).
int u17ShirtTemp({required bool black, required double t}) => (25 + (black ? 15 : 5) * t.clamp(0.0, 1.0)).round();

class _TshirtPainter extends CustomPainter {
  const _TshirtPainter(this.t);
  final double t;

  Path _shirt(Offset c, double w) {
    final h = w * .9;
    final x0 = c.dx - w / 2, y0 = c.dy - h / 2;
    return Path()
      ..moveTo(x0 + w * .32, y0)
      ..quadraticBezierTo(c.dx, y0 + h * .14, x0 + w * .68, y0)
      ..lineTo(x0 + w, y0 + h * .16)
      ..lineTo(x0 + w * .9, y0 + h * .38)
      ..lineTo(x0 + w * .78, y0 + h * .32)
      ..lineTo(x0 + w * .78, y0 + h)
      ..lineTo(x0 + w * .22, y0 + h)
      ..lineTo(x0 + w * .22, y0 + h * .32)
      ..lineTo(x0 + w * .1, y0 + h * .38)
      ..lineTo(x0, y0 + h * .16)
      ..close();
  }

  void _thermo(Canvas c, Offset top, double frac, int temp) {
    const h = 96.0;
    final tube = RRect.fromRectAndRadius(Rect.fromLTWH(top.dx - 5, top.dy, 10, h), const Radius.circular(5));
    c.drawRRect(tube, _fill(Colors.white));
    c.drawRRect(tube, _stroke(_soft, 1.4));
    final lv = h * (.25 + .7 * frac);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(top.dx - 3, top.dy + h - lv, 6, lv), const Radius.circular(3)), _fill(_heat));
    c.drawCircle(top + const Offset(0, h + 6), 9, _fill(_heat));
    c.drawCircle(top + const Offset(0, h + 6), 9, _stroke(_soft, 1.4));
    _pill(c, '$temp °C', top + const Offset(0, -14), _heat, size: 13, w: 58);
  }

  @override
  void paint(Canvas c, Size size) {
    c.drawRect(Offset.zero & size, _fill(_sky));
    c.drawRect(Rect.fromLTWH(0, 222, size.width, size.height - 222), _fill(_land));
    const sun = Offset(200, 30);
    _sunAt(c, sun, 17);
    const white = Offset(112, 160), black = Offset(288, 160);
    final ray = _seg(t, 0, .35);
    // 들어오는 햇빛(노란 화살표)
    for (final (target, dx) in [(white, -10.0), (black, 10.0)]) {
      final from = sun + Offset(dx * 2.4, 22);
      final to = target + Offset(dx * .4, -44);
      _arrow(c, from, _olerp(from, to, t > 0 ? math.max(.25, ray) : 1), _sun, w: 3.4);
    }
    // 흰 티셔츠: 튕겨 나가는 빛(반사)
    final bounce = _seg(t, .3, .6);
    final wHit = white + const Offset(-4, -44);
    if (bounce > 0) {
      final end = wHit + const Offset(-66, -50);
      _arrow(c, wHit, _olerp(wHit, end, bounce), _sun, w: 3.4);
      _pill(c, '반사', wHit + const Offset(-6, -58), _cold, size: 13, w: 52);
    }
    // 검은 티셔츠: 들어가는 빛(흡수) — 안쪽 물결
    final soak = _seg(t, .3, .7);
    final bHit = black + const Offset(4, -44);
    final into = soak;
    if (into > 0) {
      _arrow(c, bHit, _olerp(bHit, black + const Offset(4, -6), into), _warm, w: 3.4);
      _pill(c, '흡수', bHit + const Offset(58, -50), _heat, size: 13, w: 52);
    }
    c.drawPath(_shirt(white, 92), _fill(Colors.white));
    c.drawPath(_shirt(white, 92), _stroke(_soft, 1.8));
    c.drawPath(_shirt(black, 92), _fill(const Color(0xFF2B2B2E)));
    c.drawPath(_shirt(black, 92), _stroke(_ink, 1.8));
    final warmth = _ease(_seg(t, .4, 1));
    if (warmth > 0) {
      for (var i = 0; i < 3; i++) {
        final x = black.dx - 18 + i * 18.0;
        final p = Path()..moveTo(x, black.dy + 30);
        for (var k = 1; k <= 4; k++) {
          p.quadraticBezierTo(x + (k.isOdd ? 5 : -5), black.dy + 30 - k * 9 + 4.5, x, black.dy + 30 - k * 9);
        }
        c.drawPath(p, _stroke(_heat.withValues(alpha: .85 * warmth), 2));
      }
    }
    final heatT = _ease(_seg(t, .35, 1));
    _thermo(c, white + const Offset(-74, -34), heatT * 5 / 15, u17ShirtTemp(black: false, t: heatT));
    _thermo(c, black + const Offset(74, -34), heatT, u17ShirtTemp(black: true, t: heatT));
    _text(c, '흰 티셔츠', white + const Offset(0, 78), size: 14);
    _text(c, '검은 티셔츠', black + const Offset(0, 78), size: 14);
  }

  @override
  bool shouldRepaint(_TshirtPainter o) => o.t != t;
}


// ───────────────────────── 1차시 문제 · 층별 에너지 출입(열수지) ─────────────────────────
//
// 중3 교과서 · 기출에서 널리 쓰는 정수 한 벌(반사 30 = 대기·구름 25 + 지표 5, 대기 흡수 20, 지표 흡수 50,
// 지표 복사 114 = 대기로 102 + 우주로 12, 전도·대류 7, 숨은열 23, 대기 재복사 지표로 94 · 우주로 58).
// 지구 전체 · 대기 · 지표 모두 들어온 양 = 나간 양. 바뀐 경우(구름 증가 · 빙하 감소 · 온실 기체 증가)도
// 새 복사 평형에서 세 곳이 모두 맞도록 고른 정수다.

class U17Flow {
  const U17Flow({
    required this.id,
    required this.name,
    required this.ra,
    required this.rs,
    required this.aa,
    required this.as_,
    required this.sAtm,
    required this.sSp,
    required this.conv,
    required this.lat,
    required this.back,
    required this.aSp,
  });

  final String id;

  /// 상황 이름(예: 「지금」 「구름이 늘었을 때」).
  final String name;

  /// 대기·구름 반사 · 지표 반사 · 대기 흡수 · 지표 흡수(태양 복사).
  final int ra, rs, aa, as_;

  /// 지표 복사 가운데 대기로 · 우주로.
  final int sAtm, sSp;

  /// 전도·대류 · 숨은열(물의 증발).
  final int conv, lat;

  /// 대기 재복사: 지표로 · 우주로.
  final int back, aSp;

  int get reflect => ra + rs;
  int get absorbed => aa + as_;
  int get earthRad => sSp + aSp;
  int get sTot => sAtm + sSp;
  int get surfIn => as_ + back;
  int get surfOut => sTot + conv + lat;
  int get atmIn => aa + sAtm + conv + lat;
  int get atmOut => back + aSp;
  int get spaceOut => reflect + earthRad;

  bool get balanced => reflect + absorbed == 100 && spaceOut == 100 && surfIn == surfOut && atmIn == atmOut && absorbed == earthRad;

  int value(String key) => switch (key) {
        'ra' => ra,
        'rs' => rs,
        'aa' => aa,
        'as' => as_,
        'in' => 100,
        'sAtm' => sAtm,
        'sSp' => sSp,
        'conv' => conv,
        'lat' => lat,
        'back' => back,
        'aSp' => aSp,
        'sTot' => sTot,
        'reflect' => reflect,
        'absorbed' => absorbed,
        'earthRad' => earthRad,
        _ => 0,
      };

  static const base = U17Flow(id: 'base', name: '지금', ra: 25, rs: 5, aa: 20, as_: 50, sAtm: 102, sSp: 12, conv: 7, lat: 23, back: 94, aSp: 58);
  static const cloud = U17Flow(id: 'cloud', name: '구름이 늘었을 때', ra: 30, rs: 5, aa: 20, as_: 45, sAtm: 97, sSp: 11, conv: 7, lat: 23, back: 93, aSp: 54);
  static const ice = U17Flow(id: 'ice', name: '빙하 · 눈이 줄었을 때', ra: 23, rs: 2, aa: 20, as_: 55, sAtm: 107, sSp: 13, conv: 7, lat: 23, back: 95, aSp: 62);
  static const ghg = U17Flow(id: 'ghg', name: '온실 기체가 늘었을 때', ra: 25, rs: 5, aa: 20, as_: 50, sAtm: 111, sSp: 9, conv: 7, lat: 23, back: 100, aSp: 61);
  static const all = [base, cloud, ice, ghg];

  static U17Flow of(String id) => all.firstWhere((e) => e.id == id, orElse: () => base);
}

/// 화살표 이름(문장 · 풀이에서 쓴다).
const kU17FlowNames = {
  'ra': '대기·구름 반사',
  'rs': '지표 반사',
  'aa': '대기가 흡수한 태양 복사',
  'as': '지표가 흡수한 태양 복사',
  'sAtm': '지표 복사 가운데 대기가 흡수한 양',
  'sSp': '지표 복사 가운데 우주로 나간 양',
  'conv': '전도·대류',
  'lat': '숨은열(물의 증발)',
  'back': '대기가 지표로 재복사한 양',
  'aSp': '대기가 우주로 방출한 양',
};

class _FlowPainter extends CustomPainter {
  _FlowPainter(this.f, {this.hide = 'none', this.hl = 'none'});
  final U17Flow f;
  final String hide;
  final String hl;

  // 폰(800x360) 자료 칸(약 410x130)에 거의 그대로 들어가도록 420x148 로 설계한다 → 폰에서 글자 약 11~12px.
  static const W = 420.0;
  static const H = 148.0;
  static const _sp1 = 30.0, _at0 = 30.0, _gr0 = 104.0, _gr1 = 126.0;
  static const _solar = Color(0xFFE0A100);
  static const _earth = Color(0xFFD9442B);
  static const _heatMove = Color(0xFF2E8B57);

  void _badge(Canvas c, String key, Offset at, Color col) {
    final q = hide == key;
    final txt = q ? '?' : '${f.value(key)}';
    final w = txt.length * 7.8 + 11;
    final r = Rect.fromCenter(center: at, width: w, height: 19);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(9.5)), _fill(q ? _acc : Colors.white));
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(9.5)), _stroke(q ? _acc : col, 1.6));
    _text(c, txt, at, size: 13, color: q ? Colors.white : col, maxW: w + 10);
  }

  /// 화살표 이름표: 가로 두 줄(글자 12px). 세로 글자는 쓰지 않는다.
  void _tag(Canvas c, List<String> lines, Offset at, {double w = 35}) {
    final h = lines.length * 13.0 + 2;
    final r = Rect.fromCenter(center: at, width: w, height: h);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), _fill(const Color(0xCCF4F9FE)));
    for (var i = 0; i < lines.length; i++) {
      _text(c, lines[i], Offset(at.dx, r.top + 1 + 6.5 + i * 13), size: 12, color: _ink, maxW: w + 8);
    }
  }

  @override
  void paint(Canvas c, Size s) {
    final tint = _acc.withValues(alpha: .16);
    c.drawRect(const Rect.fromLTWH(0, 0, W, _sp1), _fill(const Color(0xFF1F2E4A)));
    c.drawRect(const Rect.fromLTWH(0, _at0, W, _gr0 - _at0), _fill(_sky));
    c.drawRect(const Rect.fromLTWH(0, _gr0, W, _gr1 - _gr0), _fill(_land));
    c.drawRect(const Rect.fromLTWH(0, _gr1, W, H - _gr1), _fill(_paper));
    if (hl == 'atm') c.drawRect(const Rect.fromLTWH(0, _at0, W, _gr0 - _at0), _fill(tint));
    if (hl == 'surf') c.drawRect(const Rect.fromLTWH(0, _gr0, W, _gr1 - _gr0), _fill(tint));
    if (hl == 'earth') c.drawRect(const Rect.fromLTWH(1.5, _at0, W - 3, _gr1 - _at0), _stroke(_acc, 3));
    _text(c, '우주', const Offset(11, 6), size: 11, color: Colors.white, maxW: 24);
    _text(c, '대기', const Offset(11, 66), size: 11, color: _soft, maxW: 24);
    _text(c, '지표', const Offset(11, 115), size: 11, color: Colors.white, maxW: 24);
    const top = 1.0, gIn = 102.0, gOut = 106.0, bus = 38.0, by = 20.0;
    // ── 태양 복사(노랑): 100 = 반사(대기·구름, 지표) + 흡수(대기, 지표) ──
    const xs = [38.0, 73.0, 108.0, 143.0, 178.0];
    _arrow(c, const Offset(38, top), const Offset(38, bus), _solar, w: 5);
    c.drawLine(const Offset(38, bus), const Offset(178, bus), _stroke(_solar, 3));
    _badge(c, 'in', const Offset(38, by), _solar);
    _arrow(c, Offset(xs[1], 46), Offset(xs[1], top), _solar, w: 3.2);
    _cloudAt(c, Offset(xs[1], 52), 22);
    _badge(c, 'ra', Offset(xs[1], by), _solar);
    _tag(c, const ['대기·구름', '반사'], Offset(65, 78), w: 50);
    _arrow(c, Offset(xs[2], gIn - 2), Offset(xs[2], top), _solar, w: 3.2);
    _badge(c, 'rs', Offset(xs[2], by), _solar);
    _tag(c, const ['지표', '반사'], Offset(xs[2] + 2, 80));
    _arrow(c, Offset(xs[3], bus), Offset(xs[3], 68), _solar, w: 3.2);
    c.drawCircle(Offset(xs[3], 72), 4, _fill(_solar));
    _badge(c, 'aa', Offset(xs[3], 51), _solar);
    _tag(c, const ['대기', '흡수'], Offset(xs[3], 90));
    _arrow(c, Offset(xs[4], bus), Offset(xs[4], gIn), _solar, w: 4);
    _badge(c, 'as', Offset(xs[4], 51), _solar);
    _tag(c, const ['지표', '흡수'], Offset(xs[4], 78));
    // ── 지구 복사(빨강) · 전도·대류 · 숨은열(초록) ──
    const xr = [224.0, 259.0, 294.0, 329.0, 364.0, 399.0];
    _arrow(c, Offset(xr[0], gOut), Offset(xr[0], 50), _earth, w: 4);
    c.drawCircle(Offset(xr[0], 46), 4, _fill(_earth));
    _tag(c, const ['지표→', '대기'], Offset(xr[0], 70));
    _badge(c, 'sAtm', Offset(xr[0], 94), _earth);
    _arrow(c, Offset(xr[1], gOut), Offset(xr[1], top), _earth, w: 3.2);
    _badge(c, 'sSp', Offset(xr[1], by), _earth);
    _tag(c, const ['지표→', '우주'], Offset(xr[1], 62));
    _arrow(c, Offset(xr[2], gOut), Offset(xr[2], 50), _heatMove, w: 3.2);
    _tag(c, const ['전도·', '대류'], Offset(xr[2], 70));
    _badge(c, 'conv', Offset(xr[2], 94), _heatMove);
    _arrow(c, Offset(xr[3], gOut), Offset(xr[3], 50), _heatMove, w: 3.2);
    _tag(c, const ['숨은', '열'], Offset(xr[3], 70));
    _badge(c, 'lat', Offset(xr[3], 94), _heatMove);
    _arrow(c, Offset(xr[4], 44), Offset(xr[4], _gr0), _earth, w: 4);
    _badge(c, 'back', Offset(xr[4], 56), _earth);
    _tag(c, const ['재복사', '→지표'], Offset(xr[4], 82));
    _arrow(c, Offset(xr[5], 72), Offset(xr[5], top), _earth, w: 3.2);
    _badge(c, 'aSp', Offset(xr[5], by), _earth);
    _tag(c, const ['대기→', '우주'], Offset(xr[5], 52));
    _text(c, '지표 복사 ${hide == 'sAtm' || hide == 'sSp' ? '?' : f.sTot}', const Offset(241, 115), size: 12, color: Colors.white, maxW: 100);
    if (f.id != 'base') _text(c, f.name, const Offset(112, 115), size: 12, color: Colors.white, maxW: 150);
    // ── 아래 띠: 층별 수지(한 줄 · 글자 12px) ──
    String n(String k) => hide == k ? '?' : '${f.value(k)}';
    final line = switch (hl) {
      'surf' => '지표 들어옴 ${n('as')}+${n('back')}=${f.surfIn} · 나감 ${n('sAtm')}+${n('sSp')}+${n('conv')}+${n('lat')}=${f.surfOut}',
      'atm' => '대기 들어옴 ${n('aa')}+${n('sAtm')}+${n('conv')}+${n('lat')}=${f.atmIn} · 나감 ${n('back')}+${n('aSp')}=${f.atmOut}',
      'earth' => '지구 흡수 ${n('aa')}+${n('as')}=${f.absorbed} · 방출 ${n('sSp')}+${n('aSp')}=${f.earthRad}',
      _ => '노랑 태양 복사 · 빨강 지구 복사 · 초록 열 이동',
    };
    _text(c, line, const Offset(W / 2, 137), size: 12.5, color: hl == 'none' ? _soft : _ink, maxW: W - 8);
  }

  @override
  bool shouldRepaint(covariant _FlowPainter o) => o.f != f || o.hide != hide || o.hl != hl;
}

// ───────────────────────── 1차시 문제 · 복사 평형 실험(적외선등 · 검은 알루미늄 컵) ─────────────────────────

/// 거리(cm)별 컵 속 온도(°C) — 2분 간격 측정 어림값. 8분부터 일정(복사 평형).
const kU17Cup = <int, List<(double, double)>>{
  20: [(0, 20), (2, 28), (4, 34), (6, 38), (8, 40), (10, 40), (12, 40), (16, 40), (20, 40)],
  30: [(0, 20), (2, 25), (4, 29), (6, 31), (8, 32), (10, 32), (12, 32), (16, 32), (20, 32)],
};

/// 거리 [d] cm, [t]분일 때 온도(측정 점에서만 쓴다).
double u17CupTemp(int d, double t) => kU17Cup[d]!.firstWhere((p) => p.$1 == t).$2;

class _CupPainter extends CustomPainter {
  _CupPainter(this.spec);
  final String spec;

  @override
  void paint(Canvas c, Size s) {
    final parts = spec.split(',');
    final ds = [for (final p in parts) if (int.tryParse(p) != null && kU17Cup.containsKey(int.parse(p))) int.parse(p)];
    final ab = parts.contains('ab');
    // 장치
    c.drawRect(const Rect.fromLTWH(0, 0, 150, 260), _fill(_paper));
    c.drawCircle(const Offset(30, 110), 16, _fill(const Color(0xFFE85D3A)));
    c.drawRect(const Rect.fromLTWH(22, 126, 16, 70), _fill(_soft));
    for (var i = 0; i < 3; i++) {
      _arrow(c, Offset(52, 100.0 + i * 10), Offset(84, 104.0 + i * 8), _heat.withValues(alpha: .7), w: 2);
    }
    final cup = Path()
      ..moveTo(92, 120)
      ..lineTo(132, 120)
      ..lineTo(128, 176)
      ..lineTo(96, 176)
      ..close();
    c.drawPath(cup, _fill(const Color(0xFF2B2B2E)));
    c.drawRect(const Rect.fromLTWH(88, 114, 48, 7), _fill(_soft));
    c.drawLine(const Offset(112, 96), const Offset(112, 150), _stroke(_heat, 3));
    c.drawCircle(const Offset(112, 152), 4, _fill(_heat));
    c.drawLine(const Offset(30, 210), const Offset(112, 210), _stroke(_soft, 1.4));
    _text(c, ds.length == 1 ? '${ds.first} cm' : '거리', const Offset(71, 222), size: 12, color: _soft, maxW: 80);
    _text(c, '적외선등', const Offset(30, 76), size: 11, color: _soft, maxW: 70);
    _text(c, '검은 컵', const Offset(112, 190), size: 11, color: _soft, maxW: 70);
    // 그래프
    double x(double t) => _lerp(186, 380, t / 20);
    double y(double v) => _lerp(220, 40, (v - 15) / 30);
    final ax = _stroke(_soft, 1.2);
    c.drawLine(const Offset(186, 220), const Offset(386, 220), ax);
    c.drawLine(const Offset(186, 30), const Offset(186, 220), ax);
    for (final t in [0, 4, 8, 12, 16, 20]) {
      _text(c, '$t', Offset(x(t.toDouble()), 232), size: 10.5, color: _soft, maxW: 30);
    }
    for (final v in [20, 25, 30, 35, 40, 45]) {
      c.drawLine(Offset(186, y(v.toDouble())), Offset(386, y(v.toDouble())), _stroke(_soft.withValues(alpha: .18), 1));
      _text(c, '$v', Offset(170, y(v.toDouble())), size: 10.5, color: _soft, maxW: 30);
    }
    _text(c, '시간(분)', const Offset(352, 250), size: 11, color: _soft, maxW: 70);
    _text(c, '온도(°C)', const Offset(206, 18), size: 11, color: _soft, maxW: 70);
    if (ab) {
      c.drawRect(Rect.fromLTRB(x(0), 30, x(8), 220), _fill(_warm.withValues(alpha: .10)));
      c.drawRect(Rect.fromLTRB(x(8), 30, x(20), 220), _fill(_cold.withValues(alpha: .08)));
      _pill(c, 'A 구간', Offset(x(4), 206), _warm, size: 11, w: 58);
      _pill(c, 'B 구간', Offset(x(14), 206), _cold, size: 11, w: 58);
    }
    final cols = {20: _heat, 30: _cold};
    for (final d in ds) {
      final pts = kU17Cup[d]!;
      final path = plotPath(pts, (t, v) => Offset(x(t), y(v)), smooth: true);
      c.drawPath(path, _stroke(cols[d]!, 2.8));
      for (final (t, v) in pts) {
        c.drawCircle(Offset(x(t), y(v)), 3, _fill(cols[d]!));
      }
      final last = pts.last;
      _pill(c, '$d cm', Offset(x(last.$1) - 24, y(last.$2) - 16), cols[d]!, size: 11, w: 50);
    }
  }

  @override
  bool shouldRepaint(covariant _CupPainter o) => o.spec != spec;
}

// ───────────────────────── 1차시 문제 · 지구 온난화의 결과(해수면 · 북극 바다 얼음) ─────────────────────────

/// (해, 1900년보다 높아진 평균 해수면 cm) — 깔끔한 어림값.
const kU17Sea = <(int, int)>[(1900, 0), (1940, 5), (1980, 10), (2000, 15), (2020, 20)];

/// (해, 9월 북극 바다 얼음 넓이 백만 km²) — 깔끔한 어림값.
const kU17Ice = <(int, int)>[(1980, 7), (1990, 6), (2000, 6), (2010, 5), (2020, 4)];

class _WarmPainter extends CustomPainter {
  const _WarmPainter();

  void _panel(Canvas c, double x0, String title, String unit, List<(int, int)> pts, int y0, int y1, int vMax, Color col) {
    final w = 170.0;
    double x(int yr) => _lerp(x0 + 26, x0 + w, (yr - y0) / (y1 - y0));
    double y(num v) => _lerp(214, 50, v / vMax);
    final ax = _stroke(_soft, 1.2);
    c.drawLine(Offset(x0 + 26, 214), Offset(x0 + w + 6, 214), ax);
    c.drawLine(Offset(x0 + 26, 44), Offset(x0 + 26, 214), ax);
    for (var v = 0; v <= vMax; v += vMax ~/ 4) {
      c.drawLine(Offset(x0 + 26, y(v)), Offset(x0 + w, y(v)), _stroke(_soft.withValues(alpha: .18), 1));
      _text(c, '$v', Offset(x0 + 12, y(v)), size: 10.5, color: _soft, maxW: 26);
    }
    double? lastX;
    for (final (yr, _) in pts.reversed) {
      if (lastX != null && lastX - x(yr) < 34) continue;
      lastX = x(yr);
      _text(c, '$yr', Offset(x(yr), 228), size: 9.5, color: _soft, maxW: 34);
    }
    final p = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = Offset(x(pts[i].$1), y(pts[i].$2));
      if (i == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
    }
    c.drawPath(p, _stroke(col, 2.8));
    for (final (yr, v) in pts) {
      c.drawCircle(Offset(x(yr), y(v)), 3.2, _fill(col));
    }
    _text(c, title, Offset(x0 + w / 2 + 12, 16), size: 12.5, color: _ink, maxW: w + 10);
    _text(c, unit, Offset(x0 + 44, 34), size: 10, color: _soft, maxW: 90);
  }

  @override
  void paint(Canvas c, Size s) {
    _panel(c, 4, '평균 해수면 변화', '(cm, 1900년 기준)', kU17Sea, 1900, 2020, 20, _cold);
    _panel(c, 210, '9월 북극 바다 얼음 넓이', '(백만 km²)', kU17Ice, 1980, 2020, 8, _heat);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
