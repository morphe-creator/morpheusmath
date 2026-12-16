import 'dart:math' as math;

enum CastawayFacing {
  east,
  southEast,
  south,
  southWest,
  west,
  northWest,
  north,
  northEast,
}

typedef WorldPoint = ({double x, double y});

/// A seamless, low-amplitude breeze shared across the scenery.
double castawayBreeze(double cycle, {double phase = 0}) {
  if (!cycle.isFinite || !phase.isFinite) return 0;
  final t = (cycle % 1) * 2 * math.pi + phase;
  return .72 * math.sin(t) + .28 * math.sin(3 * t + .4);
}

/// Positions traced in world tiles from the painted water contours. The
/// offshore band and the stream bank are shared with walk collision.
abstract final class CastawayShore {
  static const beachEdge = [
    (0.0, 1.34),
    (1.02, 1.48),
    (2.31, 1.37),
    (3.91, 1.53),
    (5.20, 1.32),
    (6.48, 1.50),
    (8.05, 1.33),
    (9.27, 1.13),
    (10.0, 1.15),
  ];
  static const creekCenter = [
    (1.03, 9.41),
    (1.81, 9.72),
    (2.48, 9.32),
    (3.08, 9.42),
    (3.88, 9.63),
    (4.67, 9.25),
    (5.28, 9.14),
    (6.0, 9.27),
  ];
  static double _sample(List<(double, double)> knots, double t) {
    if (t <= knots.first.$1) return knots.first.$2;
    for (var i = 1; i < knots.length; i++) {
      final (end, value) = knots[i];
      if (t <= end) {
        final (start, prior) = knots[i - 1];
        return prior + (value - prior) * (t - start) / (end - start);
      }
    }
    return knots.last.$2;
  }

  static double beachY(double x) => _sample(beachEdge, x);
  static double creekX(double y) => _sample(creekCenter, y);
  static bool dry(WorldPoint p) =>
      p.y >= beachY(p.x) + .04 && p.y < 6.67 && p.x <= creekX(p.y) - .29;
}

/// One map can use independently drawn scenery and collision geometry.
final class CastawayMap {
  CastawayMap({
    required this.width,
    required this.height,
    required Iterable<({int x, int y})> blocked,
    required Iterable<CastawayHotspot> hotspots,
    this.ground,
  }) : blocked = Set.unmodifiable(blocked),
       hotspots = List.unmodifiable(hotspots) {
    if (width < 1 ||
        height < 1 ||
        this.hotspots.map((h) => h.id).toSet().length != this.hotspots.length ||
        this.hotspots.any(
          (h) => !h.radius.isFinite || h.radius <= 0 || !canStand(h.position),
        )) {
      throw ArgumentError('Invalid castaway map');
    }
  }

  final int width, height;
  final Set<({int x, int y})> blocked;
  final List<CastawayHotspot> hotspots;
  final bool Function(WorldPoint)? ground;

  bool canStand(WorldPoint p) =>
      p.x.isFinite &&
      p.y.isFinite &&
      p.x >= 0 &&
      p.y >= 0 &&
      p.x < width &&
      p.y < height &&
      !blocked.contains((x: p.x.floor(), y: p.y.floor())) &&
      (ground?.call(p) ?? true);
}

final class CastawayHotspot {
  const CastawayHotspot(
    this.id,
    this.scene,
    this.position, {
    this.radius = 0.9,
  });
  final String id, scene;
  final WorldPoint position;
  final double radius;
}

/// Renderer-independent island runtime, with world distances in tile units.
final class CastawayEngine {
  CastawayEngine(this.map, WorldPoint spawn) : _position = spawn {
    if (!map.canStand(spawn)) throw ArgumentError.value(spawn, 'spawn');
  }

  final CastawayMap map;
  final Set<String> _completed = {};
  WorldPoint _position;
  CastawayFacing _facing = CastawayFacing.south;
  CastawayHotspot? _active;
  double _runTime = 0;
  bool _moving = false;

  WorldPoint get position => _position;
  CastawayFacing get facing => _facing;
  int get frame => _moving ? (_runTime * 20).floor() % 8 : 0;
  bool get moving => _moving;
  String? get activeScene => _active?.scene;

  /// Normalized input avoids faster diagonal motion. Small steps prevent tunneling.
  void advance(double x, double y, double seconds) {
    if (!x.isFinite || !y.isFinite || !seconds.isFinite || seconds <= 0) return;
    final length = math.sqrt(x * x + y * y);
    if (_active != null || length == 0 || !length.isFinite) {
      _stop();
      return;
    }
    _facing =
        CastawayFacing.values[(math.atan2(y, x) / (math.pi / 4)).round() % 8];
    final dt = math.min(seconds, 0.1);
    final distance = 3.0 * dt * math.min(1.0, length);
    final count = (distance / 0.04).ceil();
    if (count == 0) return;
    final dx = x / length * distance / count;
    final dy = y / length * distance / count;
    final before = _position;
    for (var i = 0; i < count; i++) {
      final h = (x: _position.x + dx, y: _position.y);
      final v = (x: _position.x, y: _position.y + dy);
      final next = (x: h.x, y: v.y);
      if (map.canStand(h) && map.canStand(v) && map.canStand(next)) {
        _position = next;
      } else if (dx != 0 && map.canStand(h)) {
        _position = h;
      } else if (dy != 0 && map.canStand(v)) {
        _position = v;
      }
    }
    _moving = _position != before;
    _runTime = _moving ? _runTime + dt : 0;
  }

  void _stop() {
    _moving = false;
    _runTime = 0;
  }

  String? interact({bool Function(String scene)? available}) {
    if (_active != null) return null;
    CastawayHotspot? nearest;
    var best = double.infinity;
    for (final h in map.hotspots) {
      if (_completed.contains(h.id) || !(available?.call(h.scene) ?? true))
        continue;
      final dx = h.position.x - _position.x;
      final dy = h.position.y - _position.y;
      final d2 = dx * dx + dy * dy;
      if (d2 > h.radius * h.radius || d2 >= best) continue;
      // A nearby object on the other side of a blocked tile is not reachable.
      final samples = (math.sqrt(d2) / 0.05).ceil();
      if (List.generate(samples, (i) => (i + 1) / samples).any(
        (t) =>
            !map.canStand((x: _position.x + dx * t, y: _position.y + dy * t)),
      )) {
        continue;
      }
      best = d2;
      nearest = h;
    }
    _active = nearest;
    if (nearest != null) _stop();
    return nearest?.scene;
  }

  void closeScene({required bool completed}) {
    final h = _active;
    if (completed && h != null) _completed.add(h.id);
    _active = null;
  }
}

typedef CastawayFoot = ({WorldPoint point, double lift});

typedef CastawayStep = ({WorldPoint point, bool left, double born});

/// Presentation-only motion driven by the actual, collision-resolved position.
final class CastawayBeachMotion {
  CastawayBeachMotion(WorldPoint spawn)
    : companion = (x: spawn.x - .65, y: spawn.y + .35),
      leftFoot = (point: (x: spawn.x - .055, y: spawn.y), lift: 0),
      rightFoot = (point: (x: spawn.x + .055, y: spawn.y), lift: 0);
  final List<CastawayStep> _steps = [];
  Iterable<CastawayStep> get steps => _steps;
  WorldPoint companion;
  CastawayFoot leftFoot, rightFoot;
  double heading = math.pi / 2;
  double _wantedHeading = math.pi / 2;
  double wingPhase = 0;
  double travel = 0;
  double stillTime = 1;
  double ribbon = 0;
  double ribbonY = 0;
  double _ribbonVelocityY = 0;
  WorldPoint? _swingStart;
  double _swingLift = 0;
  double _ribbonVelocity = 0;
  double age = 0;
  double _stride = 0;
  bool _left = false;

  void advance(
    WorldPoint before,
    WorldPoint after,
    double dt, {
    bool reduced = false,
    bool Function(WorldPoint point)? canPlace,
  }) {
    if (!dt.isFinite || dt <= 0) return;
    dt = math.min(dt, .05);
    age += dt;
    final dx = after.x - before.x, dy = after.y - before.y;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist > .000001) {
      stillTime = 0;
      _wantedHeading = math.atan2(dy, dx);
      travel = (travel + dist) % 2040;
    } else {
      stillTime = math.min(1, stillTime + dt);
    }
    final difference = _wantedHeading - heading;
    final shortTurn = math.atan2(math.sin(difference), math.cos(difference));
    heading += shortTurn * (reduced ? 1 : 1 - math.exp(-dt * 18));
    wingPhase = (wingPhase + dt * (dist > .000001 ? 14 : 7)) % (math.pi * 2);
    if (reduced) {
      ribbon = 0;
      _ribbonVelocity = 0;
      ribbonY = 0;
      _ribbonVelocityY = 0;
      leftFoot = (point: (x: after.x - .055, y: after.y), lift: 0);
      rightFoot = (point: (x: after.x + .055, y: after.y), lift: 0);
      _swingStart = null;
      _steps.clear();
      _stride = 0;
    } else {
      // The character stops instantly. Only the scarf tip keeps its momentum.
      final target = (-dx / (dt * 3)).clamp(-1.0, 1.0);
      _ribbonVelocity += (105 * (target - ribbon) - 15 * _ribbonVelocity) * dt;
      ribbon += _ribbonVelocity * dt;
      final targetY = (-dy / (dt * 3)).clamp(-1.0, 1.0);
      _ribbonVelocityY +=
          (105 * (targetY - ribbonY) - 15 * _ribbonVelocityY) * dt;
      ribbonY += _ribbonVelocityY * dt;
      _steps.removeWhere((step) => age - step.born >= 3.2);
      if (dist > .000001) {
        const stepLength = .28;
        const epsilon = 1e-9;
        final forward = (x: dx / dist, y: dy / dist);
        var travelled = 0.0;
        // Preserve any movement beyond a landing, even on a slow frame.
        while (dist - travelled > epsilon) {
          final active = _left ? leftFoot : rightFoot;
          if (_swingStart == null) {
            _swingStart = active.point;
            _swingLift = active.lift;
          }
          final advance = math.min(stepLength - _stride, dist - travelled);
          travelled += advance;
          _stride += advance;
          final alpha = travelled / dist;
          final centre = (x: before.x + dx * alpha, y: before.y + dy * alpha);
          final lateral = _left ? -.075 : .075;
          final landing = (
            x: centre.x + forward.x * .12 - forward.y * lateral,
            y: centre.y + forward.y * .12 + forward.x * lateral,
          );
          final target = (canPlace?.call(landing) ?? true) ? landing : centre;
          final landed = stepLength - _stride < epsilon;
          final phase = landed ? 1.0 : (_stride / stepLength).clamp(0.0, 1.0);
          final blend = phase * phase * (3 - 2 * phase);
          final start = _swingStart!;
          final foot = (
            point: (
              x: start.x + (target.x - start.x) * blend,
              y: start.y + (target.y - start.y) * blend,
            ),
            lift: landed
                ? 0.0
                : _swingLift * (1 - phase) + .13 * math.sin(phase * math.pi),
          );
          if (_left) {
            leftFoot = foot;
          } else {
            rightFoot = foot;
          }
          if (landed) {
            _steps.add((
              point: target,
              left: _left,
              born: age - dt + dt * alpha,
            ));
            if (_steps.length > 30) _steps.removeAt(0);
            _stride = 0;
            _swingStart = null;
            _left = !_left;
          }
        }
      } else {
        // Lose lift smoothly, but never let the planted sole slide.
        CastawayFoot settle(CastawayFoot foot) {
          final lift = foot.lift * math.exp(-dt * 30);
          return (point: foot.point, lift: lift < .001 ? 0.0 : lift);
        }

        leftFoot = settle(leftFoot);
        rightFoot = settle(rightFoot);
        _stride = 0;
        _swingStart = null;
      }
    }
    // Leave the bird room to approach, but don't snap it onto the avatar.
    final vx = after.x - .55 - companion.x;
    final vy = after.y + .36 - companion.y;
    final blend = 1 - math.exp(-dt * 5.5);
    companion = (x: companion.x + vx * blend, y: companion.y + vy * blend);
  }
}
