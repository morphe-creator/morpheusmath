/// 휴게실 블록깨기 타격감 연출 모음.
///
/// - 스킬 8종: 오른쪽 프로필 사진(origin)에서 보드 대상 칸(cellRects)으로 에너지가
///   날아가 강타하는 [LoungeSkillEffectLayer] / [LoungeSkillEffectPainter].
///   (ColorBurst `skill_effect_painter`의 "기원 → 전달 → 임팩트 → 잔광" 흐름을 참고해
///   모페스쿨 규칙·이름으로 새로 그렸다.)
/// - 타일 파괴: 섬광 + 색 파편 + 충격파 링([LoungeTileBurstPainter]),
///   강철 균열 스파크, 색 변환 오라, 떠오르는 점수/콤보 글자, 보드 흔들림.
/// - 장애물 등장: 낙하·착지 바운스([LoungeObstacleDrop]) + 바위 돌먼지/강철 글린트 이펙트
///   ([LoungeObstacleSpawnPainter]).
/// - 통합 스킬 게이지 원형 링([LoungeSkillGaugeRing]).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

/// 개인·대결 모드가 함께 쓰는 타일 파괴 연출의 시간과 강도 규칙.
/// 두 모드가 이후에도 서로 다른 속도로 바뀌지 않도록 한곳에서 관리한다.
abstract final class LoungeBlockClearFxSpec {
  static const int burstMs = 560;
  static const int crackMs = 520;
  static const int waveMs = 520;
  static const int stepFloatDelayMs = 180;

  static double delayForStep(int index) => math.min(0.6, index * 0.22);

  static double powerForCombo(int combo, {double basePower = 1}) =>
      (basePower + 0.15 * (combo - 1)).clamp(1.0, 2.0);
}

double _clamp01(double v) => v.clamp(0.0, 1.0);

double _phase(double t, double start, double end) {
  final x = _clamp01((t - start) / (end - start));
  return x * x * (3 - 2 * x);
}

/// 스킬 색·아이콘.
abstract final class LoungeSkillVisuals {
  static Color colorOf(LoungeSkillKind k) => switch (k) {
        LoungeSkillKind.red => const Color(0xFFFF4D3A),
        LoungeSkillKind.blue => const Color(0xFF3FA7FF),
        LoungeSkillKind.yellow => const Color(0xFFFFE04A),
        LoungeSkillKind.green => const Color(0xFF4BE08A),
        LoungeSkillKind.pink => const Color(0xFFFF7AC8),
        LoungeSkillKind.orange => const Color(0xFFFF9A2E),
        LoungeSkillKind.blackHole => const Color(0xFF9B6BFF),
        LoungeSkillKind.whiteHole => const Color(0xFFF4F7FF),
      };

  static Color glowOf(LoungeSkillKind k) => switch (k) {
        LoungeSkillKind.red => const Color(0xFFFFB199),
        LoungeSkillKind.blue => const Color(0xFFB6E4FF),
        LoungeSkillKind.yellow => const Color(0xFFFFF7C2),
        LoungeSkillKind.green => const Color(0xFFC8FFD9),
        LoungeSkillKind.pink => const Color(0xFFFFD1EC),
        LoungeSkillKind.orange => const Color(0xFFFFD39A),
        LoungeSkillKind.blackHole => const Color(0xFF2A1450),
        LoungeSkillKind.whiteHole => const Color(0xFFFFFFFF),
      };

  static IconData iconOf(LoungeSkillKind k) => switch (k) {
        LoungeSkillKind.red => Icons.flare_rounded,
        LoungeSkillKind.blue => Icons.waves_rounded,
        LoungeSkillKind.yellow => Icons.bolt_rounded,
        LoungeSkillKind.green => Icons.eco_rounded,
        LoungeSkillKind.pink => Icons.local_florist_rounded,
        LoungeSkillKind.orange => Icons.auto_awesome_rounded,
        LoungeSkillKind.blackHole => Icons.cyclone_rounded,
        LoungeSkillKind.whiteHole => Icons.brightness_7_rounded,
      };
}

// ---------------------------------------------------------------------------
// 스킬 연출
// ---------------------------------------------------------------------------

/// 스킬 한 번의 시각 파라미터(스택 좌표계).
@immutable
class LoungeSkillPlayback {
  const LoungeSkillPlayback({
    required this.id,
    required this.kind,
    required this.stage,
    required this.level,
    required this.origin,
    required this.boardRect,
    required this.cellRects,
    required this.target,
    this.sparkCenters = const [],
    this.chainArms = const [],
    this.dir,
  });

  final int id;
  final LoungeSkillKind kind;
  final int stage;
  final int level;

  /// 프로필 사진 중심.
  final Offset origin;
  final Rect boardRect;

  /// 닿는 칸들.
  final List<Rect> cellRects;

  /// 강타 중심(고른 칸 중심, 주황은 보드 중심).
  final Offset target;

  /// 주황 유성 낙하점.
  final List<Offset> sparkCenters;
  final List<int> chainArms;
  final LoungeSkillDir? dir;

  /// 단계가 높을수록 묵직하게 길어진다.
  /// 별빛 폭발·유성 스파크는 입자·빔이 읽히도록 전체 길이를 1.5배로 늘린다.
  Duration get duration {
    final base = switch (kind) {
          LoungeSkillKind.blackHole => 860,
          LoungeSkillKind.orange => 820,
          LoungeSkillKind.yellow => 760,
          _ => 700,
        } +
        110 * (stage - 1);
    final ms = switch (kind) {
      LoungeSkillKind.red || LoungeSkillKind.orange => (base * 1.5).round(),
      _ => base,
    };
    return Duration(milliseconds: ms);
  }

  /// 보드에 실제로 맞는 시점(0..1).
  double get impactAt => switch (kind) {
        LoungeSkillKind.orange => 0.42,
        LoungeSkillKind.blackHole => 0.5,
        _ => 0.4,
      };

  /// 보드 흔들림 세기(0..1).
  double get shake => (0.35 + 0.22 * (stage - 1) + 0.04 * (level - 1)).clamp(0.0, 1.0);
}

/// 전체 화면 오버레이로 스킬 연출을 한 번 재생한다. 입력은 막지 않는다(IgnorePointer).
class LoungeSkillEffectLayer extends StatefulWidget {
  const LoungeSkillEffectLayer({
    super.key,
    required this.playback,
    this.onImpact,
    this.onFinished,
  });

  final LoungeSkillPlayback playback;
  final VoidCallback? onImpact;
  final VoidCallback? onFinished;

  @override
  State<LoungeSkillEffectLayer> createState() => _LoungeSkillEffectLayerState();
}

class _LoungeSkillEffectLayerState extends State<LoungeSkillEffectLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _impacted = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.playback.duration)
      ..addListener(_tick)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          _fireImpact();
          widget.onFinished?.call();
        }
      })
      ..forward();
  }

  void _tick() {
    if (!_impacted && _c.value >= widget.playback.impactAt) _fireImpact();
  }

  void _fireImpact() {
    if (_impacted) return;
    _impacted = true;
    widget.onImpact?.call();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            key: const ValueKey('lounge-skill-effect'),
            size: Size.infinite,
            painter: LoungeSkillEffectPainter(playback: widget.playback, t: _c.value),
          ),
        ),
      ),
    );
  }
}

/// 통합 스킬 연출: 프로필 기원 충전 → 탄도 → 임팩트 → 잔광.
class LoungeSkillEffectPainter extends CustomPainter {
  LoungeSkillEffectPainter({required this.playback, required this.t});

  final LoungeSkillPlayback playback;
  final double t;

  int get _st => playback.stage.clamp(1, 3);
  double get _impactAt => playback.impactAt;
  double get _travel => _phase(t, 0.08, _impactAt);
  double get _impact => _clamp01((t - _impactAt) / (1 - _impactAt));
  Color get _color => LoungeSkillVisuals.colorOf(playback.kind);
  Color get _glow => LoungeSkillVisuals.glowOf(playback.kind);

  @override
  void paint(Canvas canvas, Size size) {
    final o = playback.origin;
    final target = playback.target;
    // 3단계: 보드 위가 잠깐 어두워지며 묵직하게.
    if (_st >= 2) {
      final dim = _phase(t, 0.05, _impactAt) * (1 - _phase(t, _impactAt + 0.25, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(playback.boardRect, const Radius.circular(12)),
        Paint()..color = Colors.black.withValues(alpha: (_st >= 3 ? 0.38 : 0.22) * dim),
      );
    }
    _originCharge(canvas, o);
    if (t < _impactAt + 0.02) _travelPath(canvas, o, target);
    if (_impact > 0) {
      switch (playback.kind) {
        case LoungeSkillKind.red:
          _impactRed(canvas, target);
        case LoungeSkillKind.blue:
          _impactBlue(canvas, target);
        case LoungeSkillKind.yellow:
          _impactYellow(canvas, target);
        case LoungeSkillKind.green:
          _impactGreen(canvas, target);
        case LoungeSkillKind.pink:
          _impactPink(canvas, target);
        case LoungeSkillKind.orange:
          _impactOrange(canvas);
        case LoungeSkillKind.blackHole:
          _impactBlackHole(canvas, target);
        case LoungeSkillKind.whiteHole:
          _impactWhiteHole(canvas, target);
      }
      _cellFlashes(canvas);
      // 임팩트 순간 보드 전체 섬광.
      final flash = (1 - _impact / 0.18).clamp(0.0, 1.0);
      if (flash > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(playback.boardRect, const Radius.circular(12)),
          Paint()
            ..color = (playback.kind == LoungeSkillKind.blackHole ? _color : _glow)
                .withValues(alpha: (0.18 + 0.1 * _st) * flash),
        );
      }
    }
  }

  // ---- 공통 ----

  void _originCharge(Canvas canvas, Offset o) {
    final up = _phase(t, 0, 0.12);
    final down = 1 - _phase(t, _impactAt, _impactAt + 0.2);
    final s = up * down;
    if (s <= 0) return;
    final r = 34.0 + 10 * _st;
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [_glow.withValues(alpha: 0.85 * s), _color.withValues(alpha: 0.4 * s), _color.withValues(alpha: 0)],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: o, radius: r)),
    );
    // 모이는 빛 입자.
    final rng = math.Random(playback.id);
    for (var i = 0; i < 10 + 4 * _st; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final dist = r * (1.6 - 1.4 * up) * (0.7 + rng.nextDouble() * 0.6);
      canvas.drawCircle(
        o + Offset(math.cos(a), math.sin(a)) * dist,
        1.6 + rng.nextDouble() * 1.6,
        Paint()..color = _glow.withValues(alpha: 0.8 * s),
      );
    }
    // 회전하는 마법진 고리.
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(t * math.pi * 2);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _color.withValues(alpha: 0.75 * s);
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r * 0.8), i * 2.1, 1.2, false, ring);
    }
    canvas.restore();
  }

  Offset _lerp(Offset a, Offset b, double p) => Offset(a.dx + (b.dx - a.dx) * p, a.dy + (b.dy - a.dy) * p);

  /// 살짝 휘는 탄도(위로 볼록).
  Offset _arc(Offset a, Offset b, double p, {double bend = 0.18}) {
    final base = _lerp(a, b, p);
    final dist = (b - a).distance;
    final lift = math.sin(p * math.pi) * dist * bend;
    return base + Offset(0, -lift);
  }

  void _travelPath(Canvas canvas, Offset o, Offset target) {
    final p = Curves.easeInCubic.transform(_travel);
    if (_travel <= 0) return;
    switch (playback.kind) {
      case LoungeSkillKind.yellow:
        _lightning(canvas, o, _lerp(o, target, p), _color, width: 3.0 + _st, seed: playback.id);
        _orb(canvas, _lerp(o, target, p), 9 + 2.0 * _st);
      case LoungeSkillKind.orange:
        // 유성 여러 개가 각자 낙하점으로.
        final centers = playback.sparkCenters.isEmpty ? [target] : playback.sparkCenters;
        for (var i = 0; i < centers.length; i++) {
          final delay = i / math.max(1, centers.length) * 0.35;
          final q = _clamp01((p - delay) / (1 - delay));
          if (q <= 0) continue;
          _comet(canvas, o, centers[i], Curves.easeIn.transform(q), 5 + 1.5 * _st, bend: 0.3);
        }
      case LoungeSkillKind.blackHole:
        _comet(canvas, o, target, p, 10 + 2.0 * _st, dark: true);
      default:
        _comet(canvas, o, target, p, 8 + 2.5 * _st);
    }
  }

  void _orb(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 2.2,
      Paint()
        ..shader = RadialGradient(colors: [_glow.withValues(alpha: 0.7), _color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: r * 2.2)),
    );
    canvas.drawCircle(c, r * 0.7, Paint()..color = Colors.white);
  }

  void _comet(Canvas canvas, Offset from, Offset to, double p, double r, {double bend = 0.18, bool dark = false}) {
    // 꼬리.
    const steps = 14;
    for (var i = steps; i >= 0; i--) {
      final q = (p - i * 0.022).clamp(0.0, 1.0);
      final pos = _arc(from, to, q, bend: bend);
      final k = 1 - i / steps;
      canvas.drawCircle(
        pos,
        r * (0.25 + 0.75 * k),
        Paint()..color = (dark ? _color : _glow).withValues(alpha: 0.12 + 0.5 * k * k),
      );
    }
    final head = _arc(from, to, p, bend: bend);
    if (dark) {
      canvas.drawCircle(head, r * 1.8, Paint()..color = _color.withValues(alpha: 0.35));
      canvas.drawCircle(head, r, Paint()..color = const Color(0xFF0B0418));
      canvas.drawCircle(
        head,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _color,
      );
    } else {
      _orb(canvas, head, r);
    }
  }

  void _lightning(Canvas canvas, Offset a, Offset b, Color color, {required double width, required int seed}) {
    final rng = math.Random(seed);
    final path = Path()..moveTo(a.dx, a.dy);
    const seg = 9;
    final dir = b - a;
    final normal = dir.distance == 0 ? Offset.zero : Offset(-dir.dy, dir.dx) / dir.distance;
    for (var i = 1; i < seg; i++) {
      final base = _lerp(a, b, i / seg);
      final j = (rng.nextDouble() - 0.5) * 2 * math.min(22, dir.distance * 0.08);
      final pt = base + normal * j;
      path.lineTo(pt.dx, pt.dy);
    }
    path.lineTo(b.dx, b.dy);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 3
        ..color = color.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  void _shockRings(Canvas canvas, Offset c, double maxR, {int rings = 2, Color? color}) {
    final col = color ?? _color;
    for (var i = 0; i < rings; i++) {
      final q = _clamp01(_impact * 1.4 - i * 0.18);
      if (q <= 0) continue;
      final r = maxR * Curves.easeOutCubic.transform(q);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (6.0 - 4 * q) * (1 + 0.25 * _st)
          ..color = (i.isEven ? col : _glow).withValues(alpha: 0.8 * (1 - q)),
      );
    }
  }

  void _cellFlashes(Canvas canvas) {
    final a = (1 - _impact / 0.6).clamp(0.0, 1.0);
    if (a <= 0) return;
    for (final r in playback.cellRects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(1.5), Radius.circular(r.width * 0.16)),
        Paint()..color = _glow.withValues(alpha: 0.55 * a),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(1.5), Radius.circular(r.width * 0.16)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _color.withValues(alpha: 0.9 * a),
      );
    }
  }

  double get _cell => playback.boardRect.width / 8;

  // ---- 스킬별 임팩트 ----

  void _impactRed(Canvas canvas, Offset c) {
    final e = _impact;
    final maxR = _cell * (1.8 + 0.9 * _st);
    // 화염 구.
    final fire = (1 - e).clamp(0.0, 1.0);
    canvas.drawCircle(
      c,
      maxR * (0.35 + 0.55 * Curves.easeOut.transform(e)),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: fire),
            const Color(0xFFFFD27A).withValues(alpha: 0.9 * fire),
            _color.withValues(alpha: 0.6 * fire),
            _color.withValues(alpha: 0),
          ],
          stops: const [0, 0.25, 0.6, 1],
        ).createShader(Rect.fromCircle(center: c, radius: maxR)),
    );
    _shockRings(canvas, c, maxR * 1.25, rings: 2 + _st);
    // 방사형 불꽃 줄기.
    final rays = 10 + 4 * _st;
    for (var i = 0; i < rays; i++) {
      final a = i / rays * math.pi * 2 + 0.3;
      final len = maxR * (0.4 + 0.9 * Curves.easeOut.transform(e));
      final start = c + Offset(math.cos(a), math.sin(a)) * len * 0.35;
      final end = c + Offset(math.cos(a), math.sin(a)) * len;
      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = 3.0 * fire + 0.5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFB74D).withValues(alpha: 0.85 * fire),
      );
    }
    _embers(canvas, c, maxR, const Color(0xFFFF7043));
  }

  void _embers(Canvas canvas, Offset c, double maxR, Color color, {int count = 18}) {
    final rng = math.Random(playback.id * 7 + 1);
    final e = _impact;
    for (var i = 0; i < count + 6 * _st; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final sp = 0.5 + rng.nextDouble() * 0.8;
      final d = maxR * sp * Curves.easeOutCubic.transform(e);
      final pos = c + Offset(math.cos(a), math.sin(a)) * d + Offset(0, 30 * e * e);
      canvas.drawCircle(pos, (2.6 + rng.nextDouble() * 2) * (1 - e), Paint()..color = color.withValues(alpha: 1 - e));
    }
  }

  void _impactBlue(Canvas canvas, Offset c) {
    final e = _impact;
    final board = playback.boardRect;
    // 가로/세로 물결 전면이 중심에서 양쪽으로 쓸고 나간다.
    final front = Curves.easeOutCubic.transform(e);
    final rows = <double>{};
    final cols = <double>{};
    for (final r in playback.cellRects) {
      rows.add(r.center.dy);
      cols.add(r.center.dx);
    }
    final paintBand = Paint()
      ..shader = LinearGradient(colors: [_glow.withValues(alpha: 0), _glow.withValues(alpha: 0.85), _color.withValues(alpha: 0)])
          .createShader(board);
    final fade = 1 - e;
    // 가로줄 물결.
    for (final y in rows) {
      final hits = playback.cellRects.where((r) => (r.center.dy - y).abs() < 1).length;
      if (hits < 6) continue;
      final left = c.dx - board.width * front;
      final right = c.dx + board.width * front;
      final rect = Rect.fromLTRB(math.max(board.left, left), y - _cell * 0.42, math.min(board.right, right), y + _cell * 0.42);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(_cell * 0.4)),
        Paint()..color = _color.withValues(alpha: 0.35 * fade),
      );
      canvas.drawRect(rect.deflate(_cell * 0.25), paintBand..color = _glow.withValues(alpha: 0.6 * fade));
      _splash(canvas, Offset(math.max(board.left, left), y), fade);
      _splash(canvas, Offset(math.min(board.right, right), y), fade);
    }
    // 세로줄 물결.
    for (final x in cols) {
      final hits = playback.cellRects.where((r) => (r.center.dx - x).abs() < 1).length;
      if (hits < 6) continue;
      final top = c.dy - board.height * front;
      final bottom = c.dy + board.height * front;
      final rect = Rect.fromLTRB(x - _cell * 0.42, math.max(board.top, top), x + _cell * 0.42, math.min(board.bottom, bottom));
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(_cell * 0.4)),
        Paint()..color = _color.withValues(alpha: 0.35 * fade),
      );
      _splash(canvas, Offset(x, math.max(board.top, top)), fade);
      _splash(canvas, Offset(x, math.min(board.bottom, bottom)), fade);
    }
    _shockRings(canvas, c, _cell * (1.5 + 0.6 * _st), rings: 2);
  }

  void _splash(Canvas canvas, Offset p, double fade) {
    final rng = math.Random(p.dx.toInt() * 31 + p.dy.toInt());
    for (var i = 0; i < 6; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final d = _cell * 0.5 * (1 - fade) + 4;
      canvas.drawCircle(
        p + Offset(math.cos(a), math.sin(a)) * d,
        2.5 * fade + 0.5,
        Paint()..color = Colors.white.withValues(alpha: 0.9 * fade),
      );
    }
  }

  void _impactYellow(Canvas canvas, Offset c) {
    final e = _impact;
    final centers = playback.sparkCenters.isEmpty ? [c] : playback.sparkCenters;
    final cell = _cell;
    final endFade = (1 - ((e - 0.82) / 0.18)).clamp(0.0, 1.0);
    canvas.save();
    canvas.clipRect(playback.boardRect.inflate(4));

    void bolt(Offset a, Offset b, double alpha, int seed) {
      final d = b - a;
      final n = d.distance == 0 ? Offset.zero : Offset(-d.dy, d.dx) / d.distance;
      final rng = math.Random(seed);
      final path = Path()..moveTo(a.dx, a.dy);
      const seg = 7;
      for (var k = 1; k < seg; k++) {
        final side = k.isEven ? 1.0 : -1.0;
        final p = Offset.lerp(a, b, k / seg)! +
            n * side * cell * (0.10 + rng.nextDouble() * 0.22);
        path.lineTo(p.dx, p.dy);
      }
      path.lineTo(b.dx, b.dy);
      for (final (w, col) in [
        (cell * 0.28, _color.withValues(alpha: 0.18 * alpha)),
        (cell * 0.13, _color.withValues(alpha: 0.55 * alpha)),
        (cell * 0.05, Colors.white.withValues(alpha: alpha)),
      ]) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = col,
        );
      }
    }

    for (var i = 0; i < centers.length; i++) {
      final start = centers.length <= 1 ? 0.0 : i / (centers.length - 1) * 0.48;
      if (e < start) continue;
      final age = e - start;
      final arm = i < playback.chainArms.length ? playback.chainArms[i] : 1;
      final at = centers[i];
      final flicker = 0.82 + 0.18 * math.sin(age * 45 + i);
      final boltFade = (1 - age / 0.75).clamp(0.25, 1.0) * endFade;
      final from = i == 0 ? at + Offset(cell * 0.35, -cell * 1.8) : centers[i - 1];
      bolt(from, at, boltFade * flicker, playback.id * 31 + i);

      final scale = arm == 0 ? 0.50 : arm == 1 ? 0.95 : 1.50;
      final flash = (1 - age / 0.30).clamp(0.0, 1.0) * 0.62;
      if (flash > 0) {
        final r = cell * scale * (0.75 + 0.25 * flash);
        canvas.drawCircle(
          at,
          r,
          Paint()
            ..shader = RadialGradient(
              colors: [
                Colors.white.withValues(alpha: 0.95 * flash),
                _color.withValues(alpha: 0.65 * flash),
                _color.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: at, radius: r)),
        );
      }
      if (arm > 0) {
        for (var ring = 0; ring < 2; ring++) {
          final q = ((age - ring * 0.08) / 0.5).clamp(0.0, 1.0);
          if (q <= 0 || q >= 1) continue;
          final reach = cell * (0.35 + (arm + 0.2) * Curves.easeOutCubic.transform(q));
          // 네 방향으로 퍼지는 십자 충격파.
          final path = Path()
            ..moveTo(at.dx - reach, at.dy)
            ..lineTo(at.dx + reach, at.dy)
            ..moveTo(at.dx, at.dy - reach)
            ..lineTo(at.dx, at.dy + reach);
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = cell * (ring == 0 ? 0.38 : 0.12) * (1 - q * 0.6)
              ..color = (ring == 0 ? _color : _glow).withValues(alpha: (ring == 0 ? 0.22 : 0.75) * (1 - q) * endFade),
          );
          canvas.drawCircle(
            at,
            reach * 0.8,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = _color.withValues(alpha: 0.45 * (1 - q) * endFade),
          );
        }
      }
    }
    canvas.restore();
  }

  void _impactGreen(Canvas canvas, Offset c) {
    final e = _impact;
    final maxR = _cell * (1.5 + 1.0 * _st);
    final fade = 1 - e;
    // 마름모 오라.
    final r = maxR * Curves.easeOutBack.transform(_clamp01(e * 1.3));
    final diamond = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = _color.withValues(alpha: 0.22 * fade));
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _glow.withValues(alpha: 0.9 * fade),
    );
    // 잎사귀가 소용돌이치며 퍼진다.
    final rng = math.Random(playback.id + 5);
    for (var i = 0; i < 14 + 4 * _st; i++) {
      final a = rng.nextDouble() * math.pi * 2 + e * 2.4;
      final d = maxR * (0.3 + 0.7 * rng.nextDouble()) * Curves.easeOut.transform(e);
      final pos = c + Offset(math.cos(a), math.sin(a)) * d;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(a + e * 6);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 10, height: 5),
        Paint()..color = (i.isEven ? _color : const Color(0xFFB7F5A0)).withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  void _impactPink(Canvas canvas, Offset c) {
    final e = _impact;
    final fade = 1 - e;
    final len = _cell * (LoungeSkillRules.pinkLength(playback.level, _st) + 0.5);
    final reach = len * Curves.easeOutCubic.transform(_clamp01(e * 1.4));
    // 4방향 가루 줄기.
    for (final d in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)]) {
      final end = c + d * reach;
      canvas.drawLine(
        c,
        end,
        Paint()
          ..strokeWidth = _cell * 0.55
          ..strokeCap = StrokeCap.round
          ..color = _color.withValues(alpha: 0.28 * fade),
      );
      final rng = math.Random(playback.id + d.dx.toInt() * 3 + d.dy.toInt() * 7);
      for (var i = 0; i < 12 + 3 * _st; i++) {
        final k = rng.nextDouble();
        final side = (rng.nextDouble() - 0.5) * _cell * 0.8;
        final pos = c + d * reach * k + Offset(d.dy, d.dx) * side;
        canvas.drawCircle(
          pos,
          1.5 + rng.nextDouble() * 2.5,
          Paint()..color = (i.isEven ? Colors.white : _glow).withValues(alpha: fade),
        );
      }
    }
    // 꽃잎 고리.
    for (var i = 0; i < 6; i++) {
      final a = i / 6 * math.pi * 2 + e * 1.5;
      final pos = c + Offset(math.cos(a), math.sin(a)) * _cell * (0.4 + 0.8 * e);
      canvas.drawCircle(pos, _cell * 0.18 * fade, Paint()..color = _color.withValues(alpha: 0.9 * fade));
    }
  }

  void _impactOrange(Canvas canvas) {
    final e = _impact;
    final centers = playback.sparkCenters;
    for (var i = 0; i < centers.length; i++) {
      final delay = i / math.max(1, centers.length) * 0.35;
      final q = _clamp01((e - delay) / 0.55);
      if (q <= 0 || q >= 1) continue;
      final c = centers[i];
      final fade = 1 - q;
      final arm = _cell * (0.6 + 1.0 * Curves.easeOut.transform(q)) * (_st >= 2 || playback.level >= 4 ? 1.4 : 0.8);
      final p = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5 * fade + 1
        ..color = const Color(0xFFFFE0A0).withValues(alpha: fade);
      canvas.drawLine(c - Offset(arm, 0), c + Offset(arm, 0), p);
      canvas.drawLine(c - Offset(0, arm), c + Offset(0, arm), p);
      canvas.drawCircle(
        c,
        _cell * 0.7 * (0.5 + q),
        Paint()
          ..shader = RadialGradient(colors: [Colors.white.withValues(alpha: fade), _color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: c, radius: _cell)),
      );
      final rng = math.Random(playback.id + i * 13);
      for (var k = 0; k < 8; k++) {
        final a = rng.nextDouble() * math.pi * 2;
        final d = _cell * 1.1 * q;
        canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * d, 2.2 * fade, Paint()..color = _color);
      }
    }
  }

  void _impactBlackHole(Canvas canvas, Offset c) {
    final e = _impact;
    final grow = Curves.easeOutBack.transform(_clamp01(e * 2));
    final collapse = _phase(e, 0.7, 1.0);
    final r = _cell * (0.6 + 0.45 * _st) * grow * (1 - collapse);
    // 빨려드는 궤적: 칸 중심 → 소용돌이 중심.
    for (final cell in playback.cellRects) {
      final from = cell.center;
      final q = Curves.easeIn.transform(_clamp01(e * 1.5));
      final pos = _lerp(from, c, q);
      canvas.drawLine(
        _lerp(from, c, math.max(0, q - 0.25)),
        pos,
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = _color.withValues(alpha: 0.7 * (1 - q)),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: pos, width: _cell * 0.5 * (1 - q), height: _cell * 0.5 * (1 - q)), const Radius.circular(3)),
        Paint()..color = _glow.withValues(alpha: 0.9 * (1 - q)),
      );
    }
    if (r <= 0) return;
    // 소용돌이 팔.
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-e * math.pi * 5);
    for (var arm = 0; arm < 4; arm++) {
      final path = Path();
      for (var k = 0; k <= 30; k++) {
        final tt = k / 30;
        final a = arm * math.pi / 2 + tt * math.pi * 1.6;
        final rr = r * 2.2 * tt;
        final pt = Offset(math.cos(a) * rr, math.sin(a) * rr);
        if (k == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _color.withValues(alpha: 0.8),
      );
    }
    canvas.restore();
    canvas.drawCircle(
      c,
      r * 1.6,
      Paint()
        ..shader = RadialGradient(colors: [_color.withValues(alpha: 0.6), _color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: r * 1.6)),
    );
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF07020F));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFFE2D4FF),
    );
    // 붕괴 순간 섬광.
    if (collapse > 0) {
      _shockRings(canvas, c, _cell * (2 + _st), rings: 2, color: const Color(0xFFE2D4FF));
    }
  }

  void _impactWhiteHole(Canvas canvas, Offset c) {
    final e = _impact;
    final fade = 1 - e;
    final maxR = _cell * (1.6 + 0.8 * _st);
    canvas.drawCircle(
      c,
      maxR * Curves.easeOut.transform(e),
      Paint()
        ..shader = RadialGradient(colors: [Colors.white.withValues(alpha: 0.95 * fade), const Color(0xFFBFD8FF).withValues(alpha: 0.4 * fade), Colors.white.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: maxR)),
    );
    // 십자 광선.
    final beam = Paint()
      ..strokeWidth = 6 * fade + 1
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.9 * fade);
    final l = maxR * 1.3 * Curves.easeOut.transform(e);
    canvas.drawLine(c - Offset(l, 0), c + Offset(l, 0), beam);
    canvas.drawLine(c - Offset(0, l), c + Offset(0, l), beam);
    // 정화 링(회전하는 6각).
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(e * math.pi);
    final hex = Path();
    for (var i = 0; i <= 6; i++) {
      final a = i / 6 * math.pi * 2;
      final pt = Offset(math.cos(a), math.sin(a)) * maxR * 0.8 * Curves.easeOutBack.transform(_clamp01(e * 1.5));
      if (i == 0) {
        hex.moveTo(pt.dx, pt.dy);
      } else {
        hex.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFFBFD8FF).withValues(alpha: fade),
    );
    canvas.restore();
    _shockRings(canvas, c, maxR * 1.2, rings: 3, color: const Color(0xFFBFD8FF));
  }

  @override
  bool shouldRepaint(covariant LoungeSkillEffectPainter old) => old.t != t || old.playback != playback;
}

// ---------------------------------------------------------------------------
// 타일 파괴·균열·변환
// ---------------------------------------------------------------------------

enum LoungeTileFxKind { color, rock, steel }

/// 깨질 때 연출: 섬광 → 블록이 부풀며 사라짐 → 색 파편 분사 + 충격파 링.
class LoungeTileBurstPainter extends CustomPainter {
  LoungeTileBurstPainter({
    required this.t,
    required this.color,
    required this.seed,
    this.kind = LoungeTileFxKind.color,
    this.power = 1,
  });

  final double t;
  final Color color;
  final int seed;
  final LoungeTileFxKind kind;

  /// 1(보통) ~ 2(콤보·스킬). 파편 수·거리·링 크기가 커진다.
  final double power;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final cell = size.width / 2.4;
    final fade = (1 - t).clamp(0.0, 1.0);
    // 1) 하얀 섬광(앞 18%).
    final flash = (1 - t / 0.18).clamp(0.0, 1.0);
    if (flash > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: cell * (1 + 0.25 * (1 - flash)), height: cell * (1 + 0.25 * (1 - flash))),
          Radius.circular(cell * 0.18),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.95 * flash),
      );
    }
    // 2) 본체: 부풀며 사라짐.
    final body = (1 - t / 0.35).clamp(0.0, 1.0);
    if (body > 0 && flash < 1) {
      final side = cell * (0.95 + 0.35 * (1 - body));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: side, height: side), Radius.circular(side * 0.16)),
        Paint()..color = color.withValues(alpha: body * 0.9),
      );
    }
    // 3) 충격파 링.
    final ringT = Curves.easeOutCubic.transform(t);
    canvas.drawCircle(
      c,
      cell * (0.35 + 0.75 * power * ringT),
      Paint()
        ..color = (kind == LoungeTileFxKind.color ? color : Colors.white).withValues(alpha: 0.7 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2 * fade + 0.5,
    );
    // 4) 파편(중력 낙하 + 회전).
    final rng = math.Random(seed);
    final shards = (kind == LoungeTileFxKind.color ? 8 : 10) + (power * 3).round();
    final shardColor = switch (kind) {
      LoungeTileFxKind.color => color,
      LoungeTileFxKind.rock => const Color(0xFFBDB3A4),
      LoungeTileFxKind.steel => const Color(0xFFD6E2EC),
    };
    for (var i = 0; i < shards; i++) {
      final a = (i / shards) * math.pi * 2 + rng.nextDouble() * 0.7;
      final speed = 0.6 + rng.nextDouble() * 0.7;
      final dist = cell * (0.2 + 0.85 * power * speed * Curves.easeOut.transform(t));
      final o = c + Offset(math.cos(a), math.sin(a)) * dist + Offset(0, cell * 0.6 * t * t);
      final r = cell * (0.07 + rng.nextDouble() * 0.07) * (1 - 0.5 * t);
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(a + t * 6 * speed);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 1.3),
        Paint()..color = (i % 3 == 0 ? Color.lerp(shardColor, Colors.white, 0.5)! : shardColor).withValues(alpha: fade),
      );
      canvas.restore();
    }
    // 5) 반짝이 불꽃(강철은 금속 스파크 줄).
    final sparks = kind == LoungeTileFxKind.steel ? 10 : 5;
    for (var i = 0; i < sparks; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final d0 = cell * 0.2 * t;
      final d1 = cell * (0.4 + 0.7 * power) * Curves.easeOut.transform(t);
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * d0,
        c + Offset(math.cos(a), math.sin(a)) * d1,
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = (kind == LoungeTileFxKind.steel ? const Color(0xFFFFF2B0) : Colors.white).withValues(alpha: 0.85 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LoungeTileBurstPainter old) => old.t != t;
}

/// 강철 1타: 금속 균열 섬광 + 스파크.
class LoungeSteelCrackPainter extends CustomPainter {
  LoungeSteelCrackPainter({required this.t, required this.seed});

  final double t;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final cell = size.width / 2.4;
    final fade = (1 - t).clamp(0.0, 1.0);
    final flash = (1 - t / 0.25).clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: cell, height: cell), Radius.circular(cell * 0.16)),
      Paint()..color = const Color(0xFFE8F4FF).withValues(alpha: 0.85 * flash),
    );
    // 번개 모양 균열.
    final rng = math.Random(seed);
    final crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = Colors.white.withValues(alpha: fade);
    for (var k = 0; k < 3; k++) {
      final path = Path()..moveTo(c.dx, c.dy);
      var p = c;
      final a = rng.nextDouble() * math.pi * 2;
      for (var s = 0; s < 3; s++) {
        p = p + Offset(math.cos(a + (rng.nextDouble() - 0.5)), math.sin(a + (rng.nextDouble() - 0.5))) * cell * 0.16 * Curves.easeOut.transform(_clamp01(t * 3));
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, crack);
    }
    // 금속 스파크.
    for (var i = 0; i < 12; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final d = cell * (0.3 + 0.9 * rng.nextDouble()) * Curves.easeOut.transform(t);
      final o = c + Offset(math.cos(a), math.sin(a)) * d + Offset(0, cell * 0.4 * t * t);
      canvas.drawLine(
        o,
        o - Offset(math.cos(a), math.sin(a)) * 5,
        Paint()
          ..strokeWidth = 1.8
          ..color = const Color(0xFFFFE08A).withValues(alpha: fade),
      );
    }
    canvas.drawCircle(
      c,
      cell * (0.3 + 0.6 * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFB8D4EA).withValues(alpha: 0.8 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant LoungeSteelCrackPainter old) => old.t != t;
}

/// 색 변환 오라(초록·핑크 스킬).
class LoungeConvertGlowPainter extends CustomPainter {
  LoungeConvertGlowPainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final cell = size.width / 2.4;
    final fade = (1 - t).clamp(0.0, 1.0);
    canvas.drawCircle(
      c,
      cell * (0.5 + 0.5 * t),
      Paint()
        ..shader = RadialGradient(colors: [Colors.white.withValues(alpha: 0.8 * fade), color.withValues(alpha: 0.5 * fade), color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: cell)),
    );
    for (var i = 0; i < 4; i++) {
      final a = i / 4 * math.pi * 2 + t * 4;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * cell * 0.55, 2.4 * fade + 0.4, Paint()..color = Colors.white.withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(covariant LoungeConvertGlowPainter old) => old.t != t;
}

/// 여러 칸이 한꺼번에 깨질 때 중심에서 퍼지는 큰 충격파.
class LoungeShockwavePainter extends CustomPainter {
  LoungeShockwavePainter({required this.t, required this.color, required this.power});

  final double t;
  final Color color;
  final double power;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    final fade = (1 - t).clamp(0.0, 1.0);
    for (var i = 0; i < 2; i++) {
      final q = _clamp01(t * 1.25 - i * 0.2);
      if (q <= 0) continue;
      canvas.drawCircle(
        c,
        maxR * Curves.easeOutCubic.transform(q) * (0.6 + 0.4 * power),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (8 - 6 * q) * power
          ..color = (i == 0 ? color : Colors.white).withValues(alpha: 0.6 * (1 - q)),
      );
    }
    canvas.drawCircle(
      c,
      maxR * 0.35 * (1 - t),
      Paint()..color = Colors.white.withValues(alpha: 0.35 * fade * fade),
    );
  }

  @override
  bool shouldRepaint(covariant LoungeShockwavePainter old) => old.t != t;
}

/// 떠오르는 점수/콤보 글자. 튀어나오듯 커졌다가 위로 떠오르며 사라진다.
class LoungeFloatingText extends StatelessWidget {
  const LoungeFloatingText({
    super.key,
    required this.text,
    required this.color,
    required this.fontSize,
    this.onEnd,
    this.duration = const Duration(milliseconds: 950),
    this.rise = 46,
    this.delay = Duration.zero,
  });

  final String text;
  final Color color;
  final double fontSize;
  final VoidCallback? onEnd;
  final Duration duration;
  final double rise;

  /// 나타나기 전 대기. 대기 중엔 그리지 않는다.
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final pre = delay.inMicroseconds / math.max(1, duration.inMicroseconds);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -pre, end: 1),
      duration: duration + delay,
      onEnd: onEnd,
      builder: (context, t, _) {
        if (t < 0) return const SizedBox.shrink();
        final pop = t < 0.22 ? Curves.easeOutBack.transform(t / 0.22) : 1.0;
        final scale = 0.4 + 0.75 * pop - 0.12 * _clamp01((t - 0.22) / 0.3);
        final opacity = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, -rise * Curves.easeOut.transform(t)),
            child: Transform.scale(
              scale: scale,
              child: Text(
                text,
                textAlign: TextAlign.center,
                softWrap: false,
                style: TextStyle(
                  color: color,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  height: 1,
                  shadows: [
                    const Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 2)),
                    Shadow(color: color.withValues(alpha: 0.8), blurRadius: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// [token]이 바뀔 때마다 [intensity]만큼 자식을 흔든다(감쇠 진동).
class LoungeShake extends StatefulWidget {
  const LoungeShake({
    super.key,
    required this.token,
    required this.intensity,
    required this.child,
    this.delay = Duration.zero,
  });

  final int token;

  /// 흔들림 시작 전 대기(예: 장애물 착지 순간에 맞춘다).
  final Duration delay;

  /// 0..1 (1이면 최대 약 9px).
  final double intensity;
  final Widget child;

  @override
  State<LoungeShake> createState() => _LoungeShakeState();
}

class _LoungeShakeState extends State<LoungeShake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));

  @override
  void didUpdateWidget(covariant LoungeShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.token != oldWidget.token && widget.intensity > 0) {
      _c.duration = const Duration(milliseconds: 380) + widget.delay;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final total = _c.duration?.inMicroseconds ?? 1;
        final pre = widget.delay.inMicroseconds / total;
        final v = _c.value;
        if (v <= pre || v == 1) return child!;
        final t = (v - pre) / (1 - pre);
        final amp = 9 * widget.intensity.clamp(0.0, 1.0) * (1 - t) * (1 - t);
        final dx = math.sin(t * math.pi * 14) * amp;
        final dy = math.cos(t * math.pi * 11) * amp * 0.6;
        return Transform.translate(offset: Offset(dx, dy), child: child);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 통합 스킬 게이지(원형 링)
// ---------------------------------------------------------------------------

/// 3칸으로 나뉜 원형 링. 가운데에 도달 단계, 칸이 가득 차면 빛나고 새 단계마다 맥동한다.
class LoungeSkillGaugeRing extends StatefulWidget {
  const LoungeSkillGaugeRing({
    super.key,
    required this.ratio,
    required this.stage,
    this.size = 64,
    this.color = const Color(0xFF7CE7FF),
  });

  /// 전체 비율(0..1, 3단계 = 1).
  final double ratio;
  final int stage;
  final double size;
  final Color color;

  @override
  State<LoungeSkillGaugeRing> createState() => _LoungeSkillGaugeRingState();
}

class _LoungeSkillGaugeRingState extends State<LoungeSkillGaugeRing> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didUpdateWidget(covariant LoungeSkillGaugeRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 새 단계에 도달하면 한 번 크게 맥동한다(무한 반복 없이).
    if (widget.stage > oldWidget.stage) _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.ratio.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, ratio, _) => AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _GaugeRingPainter(
            ratio: ratio,
            stage: widget.stage,
            color: widget.color,
            pulse: math.sin(_pulse.value * math.pi),
          ),
          child: SizedBox.square(
            dimension: widget.size,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.stage}',
                    style: TextStyle(
                      color: widget.stage >= 1 ? Colors.white : Colors.white54,
                      fontWeight: FontWeight.w900,
                      fontSize: widget.size * 0.32,
                      height: 1,
                      shadows: [Shadow(color: widget.color, blurRadius: widget.stage >= 1 ? 10 : 0)],
                    ),
                  ),
                  Text(
                    '단계',
                    style: TextStyle(color: Colors.white70, fontSize: widget.size * 0.14, height: 1.1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugeRingPainter extends CustomPainter {
  _GaugeRingPainter({required this.ratio, required this.stage, required this.color, required this.pulse});

  final double ratio;
  final int stage;
  final Color color;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = size.width * 0.12;
    final r = size.width / 2 - stroke / 2 - 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    const gap = 0.12;
    const segSweep = (math.pi * 2) / 3;
    // 배경.
    canvas.drawCircle(c, r + stroke / 2 + 1, Paint()..color = const Color(0xFF0E0B22));
    for (var i = 0; i < 3; i++) {
      final start = -math.pi / 2 + i * segSweep + gap / 2;
      canvas.drawArc(
        rect,
        start,
        segSweep - gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.1),
      );
      final fill = (ratio * 3 - i).clamp(0.0, 1.0);
      if (fill <= 0) continue;
      final segColor = [color, const Color(0xFFB98BFF), const Color(0xFFFFD25A)][i];
      if (fill >= 1) {
        canvas.drawArc(
          rect,
          start,
          segSweep - gap,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke + 4 + 6 * pulse
            ..strokeCap = StrokeCap.round
            ..color = segColor.withValues(alpha: 0.35 + 0.45 * pulse)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
      canvas.drawArc(
        rect,
        start,
        (segSweep - gap) * fill,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = segColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugeRingPainter old) =>
      old.ratio != ratio || old.stage != stage || old.pulse != pulse || old.color != color;
}

// ---------------------------------------------------------------------------
// 장애물 등장(바위·강철): 낙하 → 쿵 착지 바운스 + 착지 이펙트
// ---------------------------------------------------------------------------

/// 등장 낙하 중 착지 순간(0..1 비율). 이 지점에서 스케일이 가장 눌리고 이펙트가 터진다.
const double loungeSpawnLandAt = 0.55;

/// 등장 애니메이션 길이: 바위 380ms, 강철 460ms(더 묵직하게).
Duration loungeSpawnDropDuration({required bool steel}) =>
    Duration(milliseconds: steel ? 460 : 380);

/// 낙하 스케일: 1.45(공중) → 0.92(착지 눌림) → 1.0(복원).
double loungeSpawnDropScale(double t) {
  final x = _clamp01(t);
  if (x <= loungeSpawnLandAt) {
    final q = Curves.easeInCubic.transform(x / loungeSpawnLandAt);
    return 1.45 + (0.92 - 1.45) * q;
  }
  final q = (x - loungeSpawnLandAt) / (1 - loungeSpawnLandAt);
  return 0.92 + 0.08 * Curves.elasticOut.transform(q).clamp(0.0, 1.6);
}

/// 낙하 Y 오프셋(px): -[lift] → 0, 착지 후 아주 작은 되튐.
double loungeSpawnDropDy(double t, {double lift = 20}) {
  final x = _clamp01(t);
  if (x <= loungeSpawnLandAt) {
    final q = Curves.easeInQuad.transform(x / loungeSpawnLandAt);
    return -lift * (1 - q);
  }
  final q = (x - loungeSpawnLandAt) / (1 - loungeSpawnLandAt);
  return -lift * 0.12 * math.sin(q * math.pi) * (1 - q);
}

/// 새 장애물 타일을 위에서 떨어뜨려 쿵 착지시키는 래퍼. 한 번만 재생한다.
class LoungeObstacleDrop extends StatelessWidget {
  const LoungeObstacleDrop({
    super.key,
    required this.steel,
    required this.child,
    this.delayMs = 0,
    this.lift = 20,
  });

  final bool steel;
  final int delayMs;
  final double lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = loungeSpawnDropDuration(steel: steel).inMilliseconds;
    final pre = delayMs / base;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -pre, end: 1),
      duration: Duration(milliseconds: base + delayMs),
      child: child,
      builder: (context, t, child) {
        if (t <= 0) return const SizedBox.shrink();
        final s = loungeSpawnDropScale(t);
        final dy = loungeSpawnDropDy(t, lift: lift);
        final fadeIn = _clamp01(t / 0.2);
        return Opacity(
          opacity: fadeIn,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: s, child: child),
          ),
        );
      },
    );
  }
}

/// 착지 이펙트. [t]는 착지 순간 0에서 시작해 1로 끝난다.
/// - 바위: 갈색·회색 돌먼지 파편 링 + 퍼지는 충격파 링.
/// - 강철: 은청색 십자 글린트 + 메탈릭 스윕 + 묵직한 이중 충격 링 + 불꽃.
class LoungeObstacleSpawnPainter extends CustomPainter {
  LoungeObstacleSpawnPainter({required this.t, required this.steel, required this.seed});

  final double t;
  final bool steel;
  final int seed;

  static const _rockDust = [Color(0xFF8A6A4A), Color(0xFFA08B73), Color(0xFF6E6862), Color(0xFFB9A58C)];
  static const _steelBlue = Color(0xFFBFDFFF);
  static const _steelDeep = Color(0xFF7FA6C9);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final c = size.center(Offset.zero);
    // 이 레이어는 2.4칸 크기, 가운데가 타일.
    final cell = size.shortestSide / 2.4;
    final rnd = math.Random(seed);
    if (steel) {
      _paintSteel(canvas, c, cell, rnd);
    } else {
      _paintRock(canvas, c, cell, rnd);
    }
  }

  void _paintRock(Canvas canvas, Offset c, double cell, math.Random rnd) {
    final ground = c + Offset(0, cell * 0.38);
    // 충격파 링(납작한 타원 — 바닥에 퍼지는 느낌).
    final q = Curves.easeOutCubic.transform(_clamp01(t * 1.3));
    final ringFade = 1 - _clamp01(t * 1.3);
    canvas.drawOval(
      Rect.fromCenter(center: ground, width: cell * (0.8 + 1.4 * q), height: cell * (0.3 + 0.5 * q)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - q) + 1
        ..color = const Color(0xFFD9C3A3).withValues(alpha: 0.7 * ringFade),
    );
    // 돌먼지 구름(옆으로 퍼짐).
    for (var i = 0; i < 9; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      final spread = 0.25 + rnd.nextDouble() * 0.75;
      final dx = side * cell * spread * Curves.easeOutQuad.transform(_clamp01(t * 1.1));
      final dy = -cell * (0.05 + 0.25 * rnd.nextDouble()) * t;
      final r = cell * (0.1 + 0.12 * rnd.nextDouble()) * (0.6 + 0.8 * t);
      final col = _rockDust[i % _rockDust.length];
      canvas.drawCircle(
        ground + Offset(dx, dy),
        r,
        Paint()..color = col.withValues(alpha: 0.5 * (1 - t)),
      );
    }
    // 작은 돌 파편(포물선).
    for (var i = 0; i < 8; i++) {
      final a = -math.pi * (0.1 + 0.8 * rnd.nextDouble());
      final v = cell * (0.6 + 0.7 * rnd.nextDouble());
      final p = ground +
          Offset(math.cos(a) * v * t, math.sin(a) * v * t + cell * 1.1 * t * t);
      final s = cell * (0.05 + 0.05 * rnd.nextDouble()) * (1 - 0.5 * t);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(t * 6 + i);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s * 2, height: s * 1.4),
        Paint()..color = _rockDust[(i + 1) % _rockDust.length].withValues(alpha: 1 - t),
      );
      canvas.restore();
    }
  }

  void _paintSteel(Canvas canvas, Offset c, double cell, math.Random rnd) {
    // 묵직한 이중 충격 링.
    for (var i = 0; i < 2; i++) {
      final q = _clamp01(t * 1.25 - i * 0.18);
      if (q <= 0) continue;
      final e = Curves.easeOutCubic.transform(q);
      canvas.drawCircle(
        c,
        cell * (0.45 + 0.75 * e),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (i == 0 ? 6.0 : 3.5) * (1 - q) + 0.8
          ..color = (i == 0 ? _steelBlue : _steelDeep).withValues(alpha: 0.75 * (1 - q)),
      );
    }
    // 메탈릭 스윕: 타일 위를 대각선 빛줄기가 훑고 지나간다.
    final sweep = _phase(t, 0.05, 0.6);
    if (sweep > 0 && sweep < 1) {
      final tile = Rect.fromCenter(center: c, width: cell * 0.92, height: cell * 0.92);
      canvas.save();
      canvas.clipRRect(RRect.fromRectAndRadius(tile, Radius.circular(cell * 0.14)));
      final x = tile.left - cell * 0.6 + (tile.width + cell * 1.2) * sweep;
      final path = Path()
        ..moveTo(x, tile.top)
        ..lineTo(x + cell * 0.28, tile.top)
        ..lineTo(x - cell * 0.12, tile.bottom)
        ..lineTo(x - cell * 0.4, tile.bottom)
        ..close();
      canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - sweep * 0.5)));
      canvas.restore();
    }
    // 십자 글린트(우상단에서 반짝).
    final g = _phase(t, 0.0, 0.25) * (1 - _phase(t, 0.35, 0.8));
    if (g > 0) {
      final gc = c + Offset(cell * 0.22, -cell * 0.22);
      final len = cell * (0.25 + 0.45 * g);
      canvas.save();
      canvas.translate(gc.dx, gc.dy);
      canvas.rotate(t * 0.6);
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.95 * g)
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < 2; k++) {
        paint.strokeWidth = k == 0 ? 3 : 1.6;
        final l = k == 0 ? len : len * 0.55;
        final a = k == 0 ? 0.0 : math.pi / 4;
        for (final dir in [a, a + math.pi / 2]) {
          final v = Offset(math.cos(dir), math.sin(dir)) * l;
          canvas.drawLine(-v, v, paint);
        }
      }
      canvas.drawCircle(Offset.zero, cell * 0.08 * g, Paint()..color = _steelBlue.withValues(alpha: g));
      canvas.restore();
    }
    // 착지 불꽃.
    for (var i = 0; i < 8; i++) {
      final a = math.pi * 2 * i / 8 + rnd.nextDouble() * 0.4;
      final d = cell * (0.4 + 0.6 * Curves.easeOutQuad.transform(_clamp01(t * 1.4)));
      final p = c + Offset(math.cos(a), math.sin(a)) * d;
      final tail = Offset(math.cos(a), math.sin(a)) * cell * 0.12 * (1 - t);
      canvas.drawLine(
        p - tail,
        p,
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = (i.isEven ? Colors.white : _steelBlue).withValues(alpha: 1 - _clamp01(t * 1.4)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LoungeObstacleSpawnPainter old) => old.t != t || old.steel != steel;
}
