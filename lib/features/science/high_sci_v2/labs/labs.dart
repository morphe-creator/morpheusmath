// ════════════════════════════════════════════════════════════════════
//  중간 인터랙션 노드 (Step 1 → 실험실 → Step 2)
//   · LabNodeScreen      UnitSpec.lab 종류에 따라 아래 두 실험실 중 하나를 띄운다.
//   · TorqueLab          돌림힘(토크) 시소 평형 실험실 — 질량·거리 조절 → 토크 즉시 계산 · 시소 기울기 · 호롱이 피드백
//   · ProjectileLab      포물선 발사대 — 각도(30°·45°·60°)·처음 속력 조절 → 발사 궤적 · 명중 판정 · 호롱이 피드백
// ════════════════════════════════════════════════════════════════════
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../common.dart';
import '../template/spec.dart';
import '../template/template.dart';
import 'lab_logic.dart';

export 'lab_logic.dart';

class LabNodeScreen extends StatelessWidget {
  const LabNodeScreen({super.key, required this.unit});
  final UnitSpec unit;
  @override
  Widget build(BuildContext context) => switch (unit.lab!.kind) {
        LabKind.torqueSeesaw => TorqueLab(unit: unit),
        LabKind.projectileLauncher => ProjectileLab(unit: unit),
      };
}

// ───────── 공용 조각 ─────────
Widget _labStrip(UnitSpec unit, int mission, Set<int> cleared, ValueChanged<int> onMission, int count) => Row(children: [
      nodePill('실험실', kOrange, icon: unit.lab!.icon),
      SizedBox(width: u(12)),
      Expanded(child: MT(unit.lab!.title, size: 22, weight: FontWeight.w800, height: 1.2)),
      for (var i = 0; i < count; i++) ...[
        if (i > 0) SizedBox(width: u(6)),
        GestureDetector(key: ValueKey('mission_$i'), onTap: () => onMission(i), child: miniPhase('미션 ${i + 1}', cur: i == mission, done: cleared.contains(i) && i != mission, accent: unit.area.color)),
      ],
    ]);

Widget _stepper(String label, String value, {required Key down, required Key up, required VoidCallback? onDown, required VoidCallback? onUp}) {
  Widget btn(Key k, IconData i, VoidCallback? f) => GestureDetector(
        key: k,
        onTap: f,
        child: Container(
          width: u(compact ? 40 : 44),
          height: u(compact ? 40 : 44),
          decoration: BoxDecoration(shape: BoxShape.circle, color: f == null ? const Color(0xFFF1EFF0) : Colors.white, border: Border.all(color: f == null ? const Color(0xFFE0DDE0) : kInk, width: 2)),
          child: Icon(i, size: u(22), color: f == null ? kGrey : kInk),
        ),
      );
  return Row(children: [
    Expanded(child: MT(label, size: 19, weight: FontWeight.w800, height: 1.2)),
    btn(down, Icons.remove_rounded, onDown),
    Container(
      constraints: BoxConstraints(minWidth: u(compact ? 96 : 110)),
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: u(8)),
      child: MT(value, size: 22, weight: FontWeight.w800, height: 1.2, color: const Color(0xFF1A2332)),
    ),
    btn(up, Icons.add_rounded, onUp),
  ]);
}

/// 실험실 오른쪽: 호롱이 피드백(스크롤) → 조작 카드 → 버튼
Widget _labRight({required String feedback, required Widget goal, required Widget controls, required Widget actions}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: SingleChildScrollView(
          key: const ValueKey('rightScroll'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            HoroBubble(children: [MT(feedback, size: compact ? 20 : 21, height: 1.45)]),
            SizedBox(height: u(compact ? 6 : 10)),
            goal,
          ]),
        ),
      ),
      SizedBox(height: u(compact ? 6 : 8)),
      controls,
      SizedBox(height: u(8)),
      actions,
    ]);

Widget _goalCard(String text, Color tone, {String? badge, String? note}) => CardBox(
      pad: compact ? 8 : 12,
      color: tone.withValues(alpha: .07),
      line: tone.withValues(alpha: .5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.flag_rounded, size: u(24), color: tone),
        SizedBox(width: u(8)),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            MT(text, size: 19, height: 1.4),
            if (note != null) MT(note, size: 16, color: kTableMuted, weight: FontWeight.w700, height: 1.35),
          ]),
        ),
        if (badge != null) ...[SizedBox(width: u(8)), Chip2(badge, color: kGreen, filled: true, size: 15)],
      ]),
    );

void _txt(Canvas c, String s, Offset at, double size, Color color, {Alignment anchor = Alignment.center, FontWeight w = FontWeight.w800}) {
  final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: size, color: color, fontWeight: w)), textDirection: TextDirection.ltr)..layout();
  final dx = at.dx - tp.width * (anchor.x + 1) / 2, dy = at.dy - tp.height * (anchor.y + 1) / 2;
  tp.paint(c, Offset(dx, dy));
}

/// 근호가 들어간 그림 글자: prefix + coef√rad + suffix (근호 윗줄을 직접 그린다)
void _txtSurd(Canvas c, String prefix, Surd v, String suffix, Offset at, double size, Color color, {Alignment anchor = Alignment.center}) {
  TextPainter tp(String t) => TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: size, color: color, fontWeight: FontWeight.w800)), textDirection: TextDirection.ltr)..layout();
  if (v.rad == 1) {
    _txt(c, '$prefix${v.coef}$suffix', at, size, color, anchor: anchor);
    return;
  }
  final a = tp('$prefix${v.coef == 1 ? '' : v.coef}\u221A'), b = tp('${v.rad}'), d = tp(suffix);
  final w = a.width + b.width + d.width, h = a.height;
  final x0 = at.dx - w * (anchor.x + 1) / 2, y0 = at.dy - h * (anchor.y + 1) / 2;
  a.paint(c, Offset(x0, y0));
  b.paint(c, Offset(x0 + a.width, y0));
  d.paint(c, Offset(x0 + a.width + b.width, y0));
  c.drawLine(Offset(x0 + a.width - size * .05, y0 + h * .16), Offset(x0 + a.width + b.width + size * .05, y0 + h * .16), Paint()
    ..color = color
    ..strokeWidth = math.max(1.2, size * .08));
}

// ════════════════════════════ 돌림힘(토크) 시소 평형 실험실 ════════════════════════════
class TorqueLab extends StatefulWidget {
  const TorqueLab({super.key, required this.unit, this.mission = 0, this.kg = 1, this.dist = 1});
  final UnitSpec unit;
  final int mission, kg, dist;
  @override
  State<TorqueLab> createState() => TorqueLabState();
}

class TorqueLabState extends State<TorqueLab> {
  late int mission = widget.mission, kg = widget.kg, dist = widget.dist;
  final found = <int, Set<String>>{};
  TorqueMission get ms => torqueMissions[mission];
  Weight get right => Weight(kg, dist);

  void _set(int k, int d) => setState(() {
        kg = k;
        dist = d;
        if (tiltOf(ms, right) == Tilt.balanced) (found[mission] ??= {}).add('$kg-$dist');
      });

  @override
  void initState() {
    super.initState();
    if (tiltOf(ms, right) == Tilt.balanced) (found[mission] ??= {}).add('$kg-$dist');
  }

  /// 다음 미션. 마지막 미션 뒤에는 앱 흐름([SciFlowScope.onLabDone])이 있으면 실험실을 마친다.
  void _next(BuildContext context) {
    final onDone = SciFlowScope.maybeOf(context)?.onLabDone;
    if (mission == torqueMissions.length - 1 && onDone != null) {
      onDone(found.values.where((e) => e.isNotEmpty).length, torqueMissions.length);
      return;
    }
    setState(() => mission = (mission + 1) % torqueMissions.length);
  }

  String get feedback {
    final l = ms.ccw, r = right.torque;
    switch (tiltOf(ms, right)) {
      case Tilt.balanced:
        final n = found[mission]?.length ?? 1, all = ms.solutions.length;
        final more = n < all ? ' 같은 $l N·m 를 만드는 **다른 조합**도 있어요. 찾아볼까요? ($n / $all)' : ' 가능한 조합 **$all가지**를 모두 찾았어요!';
        return '**평형 성공!** 반시계 방향 토크 $l N·m = 시계 방향 토크 $r N·m 라서 \$\\Sigma \\tau = 0\$ 이에요. 받침점은 추의 무게를 모두 합한 **N = ${pivotNormal(ms, right)} N** 으로 위로 떠받쳐 \$\\Sigma F = 0\$ 도 성립해요.$more';
      case Tilt.left:
        return '시소가 **왼쪽(반시계 방향)**으로 기울어요. 반시계 토크가 **${l - r} N·m** 더 커요. 오른쪽 추를 **더 무겁게** 하거나 받침점에서 **더 멀리** 놓아 보세요. 토크는 **질량 × g × 거리**라서 거리를 2배로 하면 토크도 2배예요.';
      case Tilt.right:
        return '시소가 **오른쪽(시계 방향)**으로 기울어요. 시계 토크가 **${r - l} N·m** 더 커요. 오른쪽 추를 **더 가볍게** 하거나 받침점에 **더 가깝게** 옮겨 보세요.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final tilt = tiltOf(ms, right);
    final cleared = {for (final e in found.entries) if (e.value.isNotEmpty) e.key};
    final left = CardBox(
      pad: MatLayout.cardPad,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: CustomPaint(key: const ValueKey('seesawCanvas'), painter: SeesawPainter(ms, right))),
        SizedBox(height: u(compact ? 4 : 8)),
        Row(children: [
          Expanded(child: _torqueBox('반시계 방향 토크', '${ms.left.map((w) => w.formula).join(' + ')} = **${ms.ccw}** N·m', kBlue, tilt == Tilt.left)),
          SizedBox(width: u(8)),
          Expanded(child: _torqueBox('시계 방향 토크', '${right.formula} = **${right.torque}** N·m', kOrange, tilt == Tilt.right)),
        ]),
      ]),
    );
    final done = tilt == Tilt.balanced;
    final rightCol = _labRight(
      feedback: feedback,
      goal: _goalCard('**미션 ${mission + 1}** · ${ms.goal}', unit.area.color, badge: done ? '평형' : null, note: '토크 = 질량 × \$g\$ × 거리  (\$g = 10\$ \$\\text{m/s}^{2}\$, 판의 질량 무시)'),
      controls: CardBox(
        pad: compact ? 6 : 10,
        child: Column(children: [
          _stepper('오른쪽 추 질량', '$kg kg', down: const ValueKey('kgDown'), up: const ValueKey('kgUp'), onDown: kg > TorqueLabRange.kgMin ? () => _set(kg - 1, dist) : null, onUp: kg < TorqueLabRange.kgMax ? () => _set(kg + 1, dist) : null),
          SizedBox(height: u(compact ? 4 : 8)),
          _stepper('받침점에서 거리', '$dist m', down: const ValueKey('distDown'), up: const ValueKey('distUp'), onDown: dist > TorqueLabRange.dMin ? () => _set(kg, dist - 1) : null, onUp: dist < TorqueLabRange.dMax ? () => _set(kg, dist + 1) : null),
        ]),
      ),
      actions: Row(children: [
        Expanded(child: GestureDetector(key: const ValueKey('labReset'), onTap: () => _set(1, 1), child: const OptBtn('처음으로', icon: Icons.replay_rounded, size: 19))),
        SizedBox(width: u(8)),
        Expanded(
          flex: 2,
          child: GestureDetector(
            key: const ValueKey('nextMission'),
            onTap: done ? () => _next(context) : null,
            child: OptBtn(done ? (mission < torqueMissions.length - 1 ? '다음 미션  ›' : '실험 완료 · Step 2 로  ›') : '평형을 맞추면 다음 미션', primary: done, state: done ? OptState.normal : OptState.muted, size: 19),
          ),
        ),
      ]),
    );
    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: mission + 1,
      total: torqueMissions.length,
      strip: _labStrip(unit, mission, cleared, (i) => setState(() => mission = i), torqueMissions.length),
      body: twoCol(left, rightCol),
    );
  }

  Widget _torqueBox(String title, String body, Color c, bool strong) => Container(
        padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(compact ? 4 : 8)),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(12)), border: Border.all(color: c, width: strong ? 3 : 2)),
        child: Row(children: [
          Container(width: u(4), height: u(compact ? 30 : 40), color: c),
          SizedBox(width: u(8)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              MT(title, size: 15, color: c, weight: FontWeight.w800, height: 1.2),
              MT(body, size: 17, color: const Color(0xFF1A2332), weight: FontWeight.w700, height: 1.25),
            ]),
          ),
        ]),
      );
}

class SeesawPainter extends CustomPainter {
  SeesawPainter(this.ms, this.right);
  final TorqueMission ms;
  final Weight right;

  /// 기울기 (라디안, + = 시계 방향 = 오른쪽이 내려감)
  double get angle {
    final net = right.torque - ms.ccw;
    return (net / 40 * 4).clamp(-13.0, 13.0) * math.pi / 180;
  }

  @override
  void paint(Canvas c, Size s) {
    final half = math.min(s.width * .44, s.height * 1.15);
    final unit = half / 4; // 1 m
    final pivot = Offset(s.width / 2, s.height * .66);
    final th = unit * .16;
    // 바닥 · 받침대
    final ground = Paint()..color = const Color(0xFFD9CFC6);
    c.drawRect(Rect.fromLTWH(0, pivot.dy + unit * .9, s.width, unit * .06), ground);
    final tri = Path()
      ..moveTo(pivot.dx, pivot.dy)
      ..lineTo(pivot.dx - unit * .55, pivot.dy + unit * .9)
      ..lineTo(pivot.dx + unit * .55, pivot.dy + unit * .9)
      ..close();
    c.drawPath(tri, Paint()..color = const Color(0xFF5B6475));
    final balanced = right.torque == ms.ccw;
    if (balanced) {
      // 받침점 수직항력 N (위 방향 화살표)
      final ap = Paint()
        ..color = kGreen
        ..strokeWidth = unit * .08
        ..strokeCap = StrokeCap.round;
      final top = pivot.dy - unit * 1.9;
      c.drawLine(Offset(pivot.dx, pivot.dy - th), Offset(pivot.dx, top), ap);
      c.drawPath(Path()..moveTo(pivot.dx, top - unit * .2)..lineTo(pivot.dx - unit * .16, top + unit * .05)..lineTo(pivot.dx + unit * .16, top + unit * .05)..close(), Paint()..color = kGreen);
      _txt(c, 'N = ${pivotNormal(ms, right)} N', Offset(pivot.dx + unit * .2, top), unit * .3, kGreen, anchor: Alignment.centerLeft);
    }
    c.save();
    c.translate(pivot.dx, pivot.dy);
    c.rotate(angle);
    // 판
    final plank = RRect.fromRectAndRadius(Rect.fromLTRB(-half - unit * .15, -th, half + unit * .15, 0), Radius.circular(th / 2));
    c.drawRRect(plank, Paint()..color = const Color(0xFFC79A5B));
    c.drawRRect(plank, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF8A6332));
    // 눈금 (받침점에서 1 m 마다)
    for (var i = -4; i <= 4; i++) {
      final x = i * unit;
      c.drawLine(Offset(x, -th), Offset(x, -th * .35), Paint()
        ..color = const Color(0xFF6B4A22)
        ..strokeWidth = 1.6);
      if (i != 0) _txt(c, '${i.abs()}', Offset(x, th * 1.4), unit * .26, const Color(0xFF5B6475));
    }
    void box(Weight w, int side, Color col) {
      final sz = unit * (.42 + w.kg * .07);
      final x = side * w.m * unit;
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, -th - sz / 2), width: sz, height: sz), Radius.circular(sz * .14));
      c.drawRRect(r, Paint()..color = col);
      _txt(c, '${w.kg} kg', Offset(x, -th - sz / 2), math.min(sz * .34, unit * .34), Colors.white);
    }

    for (final w in ms.left) {
      box(w, -1, kBlue);
    }
    box(right, 1, kOrange);
    c.restore();
    // 회전 방향 표시
    _txt(c, '↺ 반시계', Offset(pivot.dx - half * .62, s.height * .08), unit * .3, kBlue);
    _txt(c, '시계 ↻', Offset(pivot.dx + half * .62, s.height * .08), unit * .3, kOrange);
    if (balanced) _txt(c, '평형', Offset(pivot.dx, s.height * .08), unit * .34, kGreen);
  }

  @override
  bool shouldRepaint(covariant SeesawPainter o) => o.right.kg != right.kg || o.right.m != right.m || o.ms != ms;
}

// ════════════════════════════ 포물선 발사대 궤적 맞추기 ════════════════════════════
class ProjectileLab extends StatefulWidget {
  const ProjectileLab({super.key, required this.unit, this.mission = 0, this.angle = 30, this.speed = 10, this.launched = false, this.preHits = const {}});
  final UnitSpec unit;
  final int mission, angle, speed;
  final bool launched;
  final Set<int> preHits; // 미션 2 에서 이미 명중한 각도 (미리보기용)
  @override
  State<ProjectileLab> createState() => ProjectileLabState();
}

class ProjectileLabState extends State<ProjectileLab> with SingleTickerProviderStateMixin {
  late int mission = widget.mission, angle = widget.angle, speed = widget.speed;
  late bool launched = widget.launched;
  late final hitAngles = <int, Set<int>>{mission: {...widget.preHits}};
  late final anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: widget.launched ? 1 : 0);
  LaunchMission get ms => launchMissions[mission];
  Shot get shot => Shot(angle, speed);
  bool get hit => shot.range == ms.target;
  Set<int> get hits => hitAngles[mission] ??= {};
  bool get cleared => hits.length >= ms.needAngles;

  @override
  void initState() {
    super.initState();
    if (launched && hit) hits.add(angle);
  }

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  void _change(VoidCallback f) => setState(() {
        f();
        launched = false;
        anim.value = 0;
      });

  /// 다음 미션. 마지막 미션 뒤에는 앱 흐름([SciFlowScope.onLabDone])이 있으면 실험실을 마친다.
  void _next(BuildContext context) {
    final onDone = SciFlowScope.maybeOf(context)?.onLabDone;
    if (mission == launchMissions.length - 1 && onDone != null) {
      var ok = 0;
      for (var i = 0; i < launchMissions.length; i++) {
        if ((hitAngles[i]?.length ?? 0) >= launchMissions[i].needAngles) ok++;
      }
      onDone(ok, launchMissions.length);
      return;
    }
    _change(() => mission = (mission + 1) % launchMissions.length);
  }

  void launch() {
    setState(() {
      launched = true;
      if (hit) hits.add(angle);
    });
    anim.forward(from: 0);
  }

  String get feedback {
    if (!launched) {
      return '각도와 처음 속력을 고르고 **발사!** 를 눌러요. 공은 수평으로는 **등속 운동**, 연직으로는 **등가속도 운동**을 따로 해요. 그래서 도달 거리는 \$R = v_{x} \\times T\$ 로 구해요.';
    }
    final s = shot;
    final calc = '비행 시간 \$T\$ = \$${s.flightTime.tex}\$ s 동안 수평으로 \$v_{x}\$ = \$${s.vx.tex}\$ m/s 로 날아가 \$R\$ = \$${s.range.tex}\$ m 예요.';
    if (hit) {
      if (ms.needAngles > 1) {
        if (hits.length < ms.needAngles) return '**$angle° 로 명중!** $calc 이번엔 **다른 각도**로 같은 과녁을 맞혀 볼까요? 더해서 90° 가 되는 짝을 떠올려 보세요.';
        return '**30° 와 60° 모두 명중!** $calc 두 각도의 합이 90° 이면 \$\\text{sin}\\,2\\theta\$ 가 같아서 도달 거리가 같아요. 대신 60° 는 더 **높이**, 더 **오래** 날아가요.';
      }
      return '**명중!** $calc ${angle == 45 ? '같은 속력이면 **45°** 일 때 가장 멀리 날아가요.' : ''}';
    }
    final short = s.range.value < ms.target.value;
    return short
        ? '과녁보다 **짧아요**. $calc 처음 속력을 **높이거나** 각도를 **45°** 쪽으로 바꿔 보세요.'
        : '과녁을 **넘어갔어요**. $calc 처음 속력을 **낮추거나** 각도를 **45° 에서 멀어지게** 바꿔 보세요.';
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final s = shot;
    final doneSet = {for (final e in hitAngles.entries) if (e.value.length >= launchMissions[e.key].needAngles) e.key};
    String cell(Surd v) => launched ? '\$${v.tex}\$' : '?';
    final left = CardBox(
      pad: MatLayout.cardPad,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: AnimatedBuilder(
            animation: anim,
            builder: (c, _) => CustomPaint(key: const ValueKey('launchCanvas'), painter: LaunchPainter(s, ms, launched ? anim.value : 0, launched && hit)),
          ),
        ),
        SizedBox(height: u(compact ? 4 : 8)),
        _readout([
          ('수평 속도 \$v_{x}\$', '\$${s.vx.tex}\$ m/s'),
          ('연직 속도 \$v_{y}\$', '\$${s.vy.tex}\$ m/s'),
          ('비행 시간 \$T\$', '${cell(s.flightTime)} s'),
          ('도달 거리 \$R\$', '${cell(s.range)} m'),
        ], unit.area.color),
      ]),
    );
    final rightCol = _labRight(
      feedback: feedback,
      goal: _goalCard('**미션 ${mission + 1}** · ${ms.goal}', unit.area.color, badge: cleared ? '명중' : null, note: '\$g = 10\$ \$\\text{m/s}^{2}\$ · 공기 저항 무시 · 같은 높이에 떨어짐'),
      controls: CardBox(
        pad: compact ? 6 : 10,
        child: Column(children: [
          Row(children: [
            Expanded(child: MT('발사 각도', size: 19, weight: FontWeight.w800, height: 1.2)),
            for (final a in launchAngles) ...[
              SizedBox(width: u(6)),
              GestureDetector(
                key: ValueKey('angle_$a'),
                onTap: () => _change(() => angle = a),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: u(compact ? 10 : 14), vertical: u(compact ? 4 : 7)),
                  decoration: BoxDecoration(
                    color: a == angle ? unit.area.color : Colors.white,
                    borderRadius: BorderRadius.circular(u(14)),
                    border: Border.all(color: a == angle ? unit.area.color : kPinkLine, width: 2),
                  ),
                  child: MT('$a°', size: 20, color: a == angle ? Colors.white : kInk, weight: FontWeight.w800, height: 1.2),
                ),
              ),
            ],
          ]),
          SizedBox(height: u(compact ? 4 : 8)),
          _stepper('처음 속력', '$speed m/s',
              down: const ValueKey('speedDown'),
              up: const ValueKey('speedUp'),
              onDown: speed > launchSpeeds.first ? () => _change(() => speed -= 10) : null,
              onUp: speed < launchSpeeds.last ? () => _change(() => speed += 10) : null),
        ]),
      ),
      actions: Row(children: [
        Expanded(child: GestureDetector(key: const ValueKey('launch'), onTap: launch, child: const OptBtn('발사!', icon: Icons.rocket_launch_rounded, size: 19, primary: true))),
        SizedBox(width: u(8)),
        Expanded(
          flex: 2,
          child: GestureDetector(
            key: const ValueKey('nextMission'),
            onTap: cleared ? () => _next(context) : null,
            child: OptBtn(cleared ? (mission < launchMissions.length - 1 ? '다음 미션  ›' : '실험 완료 · Step 2 로  ›') : '과녁을 맞히면 다음 미션', state: cleared ? OptState.correct : OptState.muted, size: 19),
          ),
        ),
      ]),
    );
    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: mission + 1,
      total: launchMissions.length,
      strip: _labStrip(unit, mission, doneSet, (i) => _change(() => mission = i), launchMissions.length),
      body: twoCol(left, rightCol),
    );
  }

  /// 결과 표: 흰 바탕 · 연한 회색 머리칸 · 과목색 테두리 (공용 표 디자인과 같은 규칙)
  Widget _readout(List<(String, String)> cells, Color accent) {
    const ink = Color(0xFF1A2332);
    Widget cellW((String, String) c, {bool first = false}) => Expanded(
          child: Container(
            decoration: BoxDecoration(border: Border(left: first ? BorderSide.none : BorderSide(color: accent.withValues(alpha: .45)))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: double.infinity,
                color: const Color(0xFFF8FAFC),
                padding: EdgeInsets.symmetric(vertical: u(compact ? 2 : 4)),
                child: MT(c.$1, size: 15, color: ink, weight: FontWeight.w800, height: 1.25, align: TextAlign.center),
              ),
              Container(height: 1.5, color: accent),
              Padding(padding: EdgeInsets.symmetric(vertical: u(compact ? 2 : 5)), child: MT(c.$2, size: 19, color: ink, weight: FontWeight.w800, height: 1.3, align: TextAlign.center)),
            ]),
          ),
        );
    return Container(
      key: const ValueKey('launchReadout'),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(12)), border: Border.all(color: accent, width: 2)),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (var i = 0; i < cells.length; i++) cellW(cells[i], first: i == 0)])),
    );
  }
}

class LaunchPainter extends CustomPainter {
  LaunchPainter(this.shot, this.ms, this.progress, this.hit);
  final Shot shot;
  final LaunchMission ms;
  final double progress;
  final bool hit;
  static const xMax = 100.0, yMax = 36.0;

  @override
  void paint(Canvas c, Size s) {
    final padL = s.width * .05, padR = s.width * .04, padB = s.height * .14, padT = s.height * .06;
    final k = math.min((s.width - padL - padR) / xMax, (s.height - padB - padT) / yMax);
    final o = Offset(padL, s.height - padB);
    Offset p(double x, double y) => o + Offset(x * k, -y * k);
    final fs = math.max(10.0, k * 4.2);
    // 하늘 격자 · 바닥
    final grid = Paint()
      ..color = const Color(0xFFEDF1F7)
      ..strokeWidth = 1;
    for (var x = 10.0; x <= xMax; x += 10) {
      c.drawLine(p(x, 0), p(x, yMax), grid);
    }
    for (var y = 10.0; y <= yMax; y += 10) {
      c.drawLine(p(0, y), p(xMax, y), grid);
    }
    c.drawLine(p(0, 0), p(xMax, 0), Paint()
      ..color = const Color(0xFF5B6475)
      ..strokeWidth = 2.4);
    for (var x = 0; x <= 100; x += 20) {
      c.drawLine(p(x.toDouble(), 0), p(x.toDouble(), 0) + Offset(0, k * 1.4), Paint()
        ..color = const Color(0xFF5B6475)
        ..strokeWidth = 1.6);
      _txt(c, x == 100 ? '100 m' : '$x', p(x.toDouble(), 0) + Offset(0, k * 2.2), fs, const Color(0xFF3A3F48), anchor: Alignment.topCenter, w: FontWeight.w700);
    }
    // 과녁
    final tx = ms.target.value;
    final tc = p(tx, 0);
    for (final (r, col) in [(3.4, kRed), (2.3, Colors.white), (1.2, kRed)]) {
      c.drawOval(Rect.fromCenter(center: tc, width: r * 2 * k, height: r * .8 * k), Paint()..color = col);
    }
    c.drawLine(tc, tc + Offset(0, -9 * k), Paint()
      ..color = const Color(0xFF3A3F48)
      ..strokeWidth = 2);
    c.drawPath(Path()..moveTo(tc.dx, tc.dy - 9 * k)..lineTo(tc.dx + 5 * k, tc.dy - 7.6 * k)..lineTo(tc.dx, tc.dy - 6.2 * k)..close(), Paint()..color = hit ? kGreen : kRed);
    _txtSurd(c, '과녁 ', ms.target, ' m', tc + Offset(0, -10.5 * k), fs, hit ? kGreen : kRed, anchor: Alignment.bottomCenter);
    // 발사대 (각도만큼 기울인 포신)
    final th = shot.angle * math.pi / 180;
    final barrel = Paint()
      ..color = const Color(0xFF1A2332)
      ..strokeWidth = k * 1.8
      ..strokeCap = StrokeCap.round;
    c.drawLine(o, o + Offset(math.cos(th) * 7 * k, -math.sin(th) * 7 * k), barrel);
    c.drawCircle(o, k * 2.2, Paint()..color = const Color(0xFF5B6475));
    // 각도 호
    c.drawArc(Rect.fromCircle(center: o, radius: 10 * k), -th, th, false, Paint()
      ..style = PaintingStyle.stroke
      ..color = kOrange
      ..strokeWidth = 2);
    _txt(c, '${shot.angle}°', o + Offset(math.cos(th / 2) * 12.5 * k, -math.sin(th / 2) * 12.5 * k), fs, const Color(0xFFC96A00), anchor: Alignment.centerLeft);
    // 처음 속도 분해 그림 (위쪽 빈 공간): v → 수평 v cos θ + 연직 v sin θ
    final free = o.dy - yMax * k - padT;
    if (free > s.height * .22) {
      final len = math.min(free * .62, s.width * .2);
      final base = Offset(padL + s.width * .04, padT + free * .12 + len * math.sin(th));
      final tip = base + Offset(math.cos(th) * len, -math.sin(th) * len);
      final dash = Paint()
        ..color = const Color(0xFF8A8791)
        ..strokeWidth = 2;
      void dashed(Offset a, Offset b, Paint p) {
        final d = b - a, n = (d.distance / 8).floor();
        for (var i = 0; i < n; i += 2) {
          c.drawLine(a + d * (i / n), a + d * ((i + 1) / n), p);
        }
      }

      void arrow(Offset a, Offset b, Color col, double w) {
        final p = Paint()
          ..color = col
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round;
        c.drawLine(a, b, p);
        final dir = (b - a) / (b - a).distance, nrm = Offset(-dir.dy, dir.dx), hs = w * 3.2;
        c.drawPath(Path()..moveTo(b.dx + dir.dx * hs * .4, b.dy + dir.dy * hs * .4)..lineTo(b.dx - dir.dx * hs + nrm.dx * hs * .6, b.dy - dir.dy * hs + nrm.dy * hs * .6)..lineTo(b.dx - dir.dx * hs - nrm.dx * hs * .6, b.dy - dir.dy * hs - nrm.dy * hs * .6)..close(), Paint()..color = col);
      }

      final hx = Offset(tip.dx, base.dy);
      dashed(hx, tip, dash);
      arrow(base, hx, kOrange, 3);
      arrow(base, Offset(base.dx, tip.dy), kGreen, 3);
      dashed(Offset(base.dx, tip.dy), tip, dash);
      arrow(base, tip, const Color(0xFF3557D6), 3.6);
      final ls = math.max(11.0, fs * .9);
      _txt(c, '처음 속도 ${shot.speed} m/s', tip + Offset(0, -ls * .4), ls, const Color(0xFF3557D6), anchor: Alignment.bottomCenter);
      _txtSurd(c, '수평 ', shot.vx, ' m/s', Offset((base.dx + hx.dx) / 2, base.dy + ls * .3), ls, const Color(0xFFC96A00), anchor: Alignment.topCenter);
      _txtSurd(c, '연직 ', shot.vy, ' m/s', Offset(tip.dx + ls * .5, (base.dy + tip.dy) / 2), ls, const Color(0xFF136B43), anchor: Alignment.centerLeft);
    }
    // 궤적
    final total = shot.flightTime.value;
    final path = Path();
    final dots = <Offset>[];
    const n = 60;
    if (progress > 0) {
      for (var i = 0; i <= n; i++) {
        final t = total * progress * i / n;
        final (x, y) = shot.at(t);
        final q = p(x, math.max(0, y));
        i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
        if (i % 10 == 0) dots.add(q);
      }
      c.drawPath(path, Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFF3557D6)
        ..strokeWidth = 3.2);
      for (final d in dots) {
        c.drawCircle(d, 2.6, Paint()..color = const Color(0x993557D6));
      }
      final (bx, by) = shot.at(total * progress);
      c.drawCircle(p(bx, math.max(0, by)), k * 1.6, Paint()..color = kOrange);
      if (progress >= 1) {
        // 최고점 · 도달 거리 표시
        final (px, _) = shot.at(total / 2);
        c.drawLine(p(px, 0), p(px, shot.peak), Paint()
          ..color = const Color(0x553557D6)
          ..strokeWidth = 1.4);
        if (hit) _txt(c, '명중!', p(tx, 0) + Offset(0, -16 * k), fs * 1.3, kGreen, anchor: Alignment.bottomCenter);
      }
    } else {
      // 조준선 (점선)
      final dir = Offset(math.cos(th), -math.sin(th));
      for (var d = 9.0; d < 26; d += 3) {
        c.drawLine(o + dir * d * k, o + dir * (d + 1.6) * k, Paint()
          ..color = const Color(0xFF8A8791)
          ..strokeWidth = 2);
      }
    }
  }

  @override
  bool shouldRepaint(covariant LaunchPainter o) => o.progress != progress || o.shot.angle != shot.angle || o.shot.speed != shot.speed || o.ms != ms || o.hit != hit;
}
