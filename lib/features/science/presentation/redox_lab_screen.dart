import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/metal_redox.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/redox_lab_scene.dart';

/// 금속 산화환원. 조각에 이온을 넣어 자리바꿈이 일어나는지 본다.
class RedoxLabScreen extends StatefulWidget {
  const RedoxLabScreen({super.key});

  @override
  State<RedoxLabScreen> createState() => _RedoxLabScreenState();
}

class _RedoxLabScreenState extends State<RedoxLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _rng = math.Random(3);
  final _run = RedoxRun();
  final _particles = <RedoxParticle>[];
  final _sparks = <RedoxSpark>[];
  final _pendingParticles = <RedoxParticle>[];
  Duration _lastTick = Duration.zero;
  var _frameLoop = false;
  var _disposed = false;
  var _warmup = 0.0;

  static const _series = 'Mg > Zn > Fe > Cu > Ag > Au';

  /// 배속 1에서 한 번의 전자 교환이 끝나는 시간. 슬라이더가 같은 순서를 빨리 한다.
  static const _handoffSeconds = 2.55;
  static const _stickAt = 0.36;
  @override
  void initState() {
    super.initState();
    _syncParticles(force: true);
    _ticker = createTicker(_onTick);
    _ensureClock();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureClock();
  }

  @override
  void dispose() {
    _disposed = true;
    _frameLoop = false;
    _ticker.dispose();
    super.dispose();
  }

  /// TickerMode가 예전 틱커를 죽어도 running 동안 진행이 멈추지 않게 한다.
  void _ensureClock() {
    if (!mounted || _disposed) return;
    final muted = _ticker.muted;
    if (!_ticker.isActive || muted) {
      _lastTick = Duration.zero;
      if (_ticker.isActive) _ticker.stop();
      if (!muted) _ticker.start();
    }
    _kickFrameLoop();
  }

  void _kickFrameLoop() {
    if (_frameLoop || !mounted || _disposed) return;
    _frameLoop = true;
    WidgetsBinding.instance.scheduleFrameCallback(_onFrame);
    if (!_ticker.isActive || _ticker.muted) {
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  void _onFrame(Duration elapsed) {
    _frameLoop = false;
    if (!mounted || _disposed) return;
    final tickerSilent = !_ticker.isActive || _ticker.muted;
    if (tickerSilent) {
      _onTick(elapsed);
    }
    if (!mounted || _disposed) return;
    _kickFrameLoop();
    if (tickerSilent) {
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    var dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.08) dt = 0.016;

    if (_warmup > 0) {
      _warmup = (_warmup - dt * _run.pace).clamp(0.0, 2.0);
    }
    _run.step(dt);
    _moveParticles(dt);
    _syncParticles();
    for (final s in _sparks) {
      s.life = (s.life - dt * 0.7).clamp(0.0, 1.0);
    }
    _sparks.removeWhere((s) => s.life <= 0.02);
    setState(() {});
  }

  void _moveParticles(double dt) {
    final pace = _run.pace;
    for (final p in _particles) {
      p.age += dt;
      if (p.handoff >= 0 && !p.fromStrip) {
        _advanceHandoff(p, dt, pace);
        continue;
      }
      if (p.leaving >= 0) {
        _advanceLeaving(p, dt, pace);
        continue;
      }
      if (p.bounce >= 0) {
        _advanceBounce(p, dt, pace);
        continue;
      }
      if (p.dying) {
        p.fade = (p.fade - dt * 1.6).clamp(0.0, 1.0);
        p.x += p.vx * dt * 0.35;
        p.y += p.vy * dt * 0.35;
        continue;
      }

      final reacting =
          _run.running && _run.reacts && p.metal == _run.ion && !p.fromStrip;
      final rejecting = _run.running && !_run.reacts && !p.fromStrip;
      final jitter = reacting || rejecting ? 0.28 : 1.6;
      p.vx += (_rng.nextDouble() - 0.5) * jitter * dt;
      p.vy += (_rng.nextDouble() - 0.5) * jitter * dt;

      if ((p.x - 0.5).abs() > 0.26) p.armed = true;

      if (reacting) {
        _driftTowardStrip(p, dt, pace, hold: _handoffBusy());
      } else if (rejecting) {
        _driftTowardStrip(p, dt, pace * 0.85, hold: false);
      } else if (p.fromStrip) {
        final side = p.x < 0.5 ? -1.0 : 1.0;
        p.vx += side * 0.28 * dt * math.max(1.0, pace * 0.5);
        _keepSpeed(p, min: 0.08, max: 0.28 * math.max(1.0, pace * 0.45));
      } else {
        _keepSpeed(p, min: 0.10, max: 0.26);
      }

      p.x += p.vx * dt;
      p.y += p.vy * dt;
      _bounceWalls(p);

      if (!_run.running || p.fromStrip) continue;
      final close = (p.x - 0.5).abs() < 0.148 && (p.y - 0.5).abs() < 0.34;
      if (!close) continue;
      if (reacting &&
          p.armed &&
          _warmup <= 0 &&
          !_handoffBusy() &&
          !_run.finished) {
        _beginHandoff(p);
      } else if (rejecting) {
        _beginBounce(p);
      } else if (reacting) {
        final side = p.x < 0.5 ? -1.0 : 1.0;
        p.x = 0.5 + side * 0.17;
        p.vx = side * 0.04;
      }
    }
    // Do not append released ions while iterating the active list.
    _particles.addAll(_pendingParticles);
    _pendingParticles.clear();
    _particles.removeWhere((p) => p.dying && p.fade <= 0.02 && p.handoff < 0);
    _particles.removeWhere((p) => p.handoff >= 1 && p.fade <= 0.04);
  }

  bool _handoffBusy() {
    for (final p in _particles) {
      if (p.exchanging && p.handoff < 0.90) return true;
    }
    return false;
  }

  void _driftTowardStrip(
    RedoxParticle p,
    double dt,
    double pace, {
    required bool hold,
  }) {
    final side = p.x < 0.5 ? -1.0 : 1.0;
    final tx = 0.5 + side * 0.125;
    final ty = p.y * 0.78 + 0.5 * 0.22;
    final haste = 1 + _run.rankGap * 0.05;
    final want = 0.092 * haste * pace;
    final dx = tx - p.x;
    final dy = ty - p.y;
    final dist = math.sqrt(dx * dx + dy * dy).clamp(0.04, 1.4);
    final blend = math.min(1.0, 2.4 * dt * pace);
    p.vx += (dx / dist * want - p.vx) * blend;
    p.vy += (dy / dist * want - p.vy) * blend;
    if (hold && (p.x - 0.5).abs() < 0.20) {
      p.x = 0.5 + side * math.max((p.x - 0.5).abs(), 0.175);
      p.vx = side * 0.03;
    }
  }

  void _beginHandoff(RedoxParticle p) {
    final side = p.x < 0.5 ? -1.0 : 1.0;
    p.handoff = 0;
    p.contactSide = side;
    p.contactU = ((p.y - 0.5) / 0.32).clamp(-1.0, 1.0);
    p.anchorX = 0.5 + side * 0.118;
    p.anchorY = (0.5 + p.contactU * 0.28).clamp(0.16, 0.84);
    p.stuck = false;
    p.released = false;
    p.vx = 0;
    p.vy = 0;
    p.x = p.anchorX;
    p.y = p.anchorY;
  }

  void _advanceHandoff(RedoxParticle p, double dt, double pace) {
    final haste = 1 + _run.rankGap * 0.05;
    final dur = _handoffSeconds / haste;
    p.handoff = (p.handoff + dt * pace / dur).clamp(0.0, 1.2);
    final sink = p.handoff < 0.2
        ? 0.0
        : ((p.handoff - 0.2) / 0.28).clamp(0.0, 1.0);
    p.x = p.anchorX - p.contactSide * 0.018 * _easeOut(sink);
    p.y = p.anchorY;

    if (!p.stuck && p.handoff >= _stickAt) {
      p.stuck = true;
      final n = _run.noteDeposit(u: p.contactU, side: p.contactSide);
      _spawnLeaving(p, n);
      p.released = true;
      p.dying = true;
    }
    if (p.dying) {
      final fadeU = ((p.handoff - _stickAt) / 0.42).clamp(0.0, 1.0);
      p.fade = (1 - _easeOut(fadeU)).clamp(0.0, 1.0);
    }
    if (p.handoff >= 1) {
      p.fade = 0;
      p.dying = true;
    }
  }

  void _spawnLeaving(RedoxParticle src, int n) {
    final count = n.clamp(0, 3);
    for (var i = 0; i < count; i++) {
      final side = src.contactSide;
      final y = (src.anchorY + (i - (count - 1) / 2) * 0.045).clamp(0.14, 0.86);
      _pendingParticles.add(
        RedoxParticle(
            x: 0.50 + side * 0.132,
            y: y,
            vx: 0,
            vy: 0,
            metal: _run.solid,
            fromStrip: true,
          )
          ..leaving = 0
          ..contactSide = side
          ..anchorX = 0.50 + side * 0.132
          ..anchorY = y
          ..fade = 0.35,
      );
    }
  }

  void _advanceLeaving(RedoxParticle p, double dt, double pace) {
    p.leaving = (p.leaving + dt * pace / 0.88).clamp(0.0, 1.0);
    final e = _easeOut(p.leaving);
    p.x = p.anchorX + p.contactSide * (0.03 + 0.22 * e);
    p.y = p.anchorY + math.sin(p.leaving * math.pi) * 0.012;
    p.fade = 0.42 + 0.58 * e;
    if (p.leaving >= 1) {
      p.leaving = -1;
      p.vx = p.contactSide * (0.08 + _rng.nextDouble() * 0.05);
      p.vy = (_rng.nextDouble() - 0.5) * 0.08;
    }
  }

  void _beginBounce(RedoxParticle p) {
    final side = p.x < 0.5 ? -1.0 : 1.0;
    p.bounce = 0;
    p.contactSide = side;
    p.anchorX = p.x;
    p.anchorY = p.y.clamp(0.16, 0.84);
    p.vx = 0;
    p.vy = 0;
    _sparks.add(RedoxSpark(p.x, p.y, 0.5, reject: true));
  }

  void _advanceBounce(RedoxParticle p, double dt, double pace) {
    p.bounce = (p.bounce + dt * pace / 0.78).clamp(0.0, 1.0);
    final contactX = 0.5 + p.contactSide * 0.112;
    final farX = 0.5 + p.contactSide * 0.34;
    if (p.bounce < 0.34) {
      final a = _easeOut(p.bounce / 0.34);
      p.x = p.anchorX + (contactX - p.anchorX) * a;
      p.y = p.anchorY;
    } else {
      final a = _easeOut((p.bounce - 0.34) / 0.66);
      p.x = contactX + (farX - contactX) * a;
      p.y = p.anchorY + math.sin(a * math.pi) * 0.018;
    }
    if (p.bounce >= 1) {
      p.bounce = -1;
      p.armed = false;
      p.vx = p.contactSide * 0.14;
      p.vy = (_rng.nextDouble() - 0.5) * 0.08;
    }
  }

  void _bounceWalls(RedoxParticle p) {
    if (p.x < 0.03) {
      p.x = 0.03;
      p.vx = p.vx.abs();
    } else if (p.x > 0.97) {
      p.x = 0.97;
      p.vx = -p.vx.abs();
    }
    if (p.y < 0.04) {
      p.y = 0.04;
      p.vy = p.vy.abs();
    } else if (p.y > 0.96) {
      p.y = 0.96;
      p.vy = -p.vy.abs();
    }
  }

  void _keepSpeed(RedoxParticle p, {required double min, required double max}) {
    final sp = math.sqrt(p.vx * p.vx + p.vy * p.vy);
    if (sp < 0.001) {
      final a = _rng.nextDouble() * math.pi * 2;
      p.vx = math.cos(a) * min;
      p.vy = math.sin(a) * min;
      return;
    }
    if (sp < min) {
      p.vx *= min / sp;
      p.vy *= min / sp;
    } else if (sp > max) {
      p.vx *= max / sp;
      p.vy *= max / sp;
    }
  }

  Offset _sideSpawn() {
    final left = _rng.nextBool();
    return Offset(
      left ? 0.08 + _rng.nextDouble() * 0.22 : 0.70 + _rng.nextDouble() * 0.22,
      0.12 + _rng.nextDouble() * 0.76,
    );
  }

  void _syncParticles({bool force = false}) {
    if (force) {
      _pendingParticles.clear();
      _particles
        ..clear()
        ..addAll([
          for (var i = 0; i < _run.solutionIonTarget; i++)
            RedoxParticle(
              x: _rng.nextBool()
                  ? 0.08 + _rng.nextDouble() * 0.24
                  : 0.68 + _rng.nextDouble() * 0.24,
              y: 0.10 + _rng.nextDouble() * 0.80,
              vx: (_rng.nextDouble() - 0.5) * 0.22,
              vy: (_rng.nextDouble() - 0.5) * 0.22,
              metal: _run.ion,
            ),
        ]);
      _sparks.clear();
      return;
    }
    if (_run.running && _run.reacts) return;
    final sol = _particles
        .where((p) => p.metal == _run.ion && !p.dying && !p.fromStrip)
        .length;
    final solNeed = _run.solutionIonTarget - sol;
    if (solNeed > 0 && !_run.running) {
      final n = solNeed > 8 ? 4 : 1;
      for (var i = 0; i < n && i < solNeed; i++) {
        final o = _sideSpawn();
        _particles.add(
          RedoxParticle(
            x: o.dx,
            y: o.dy,
            vx: (_rng.nextDouble() - 0.5) * 0.22,
            vy: (_rng.nextDouble() - 0.5) * 0.22,
            metal: _run.ion,
          ),
        );
      }
    }
  }

  void _pickSolid(LabMetal metal) {
    if (_run.running) return;
    setState(() {
      _run.apply(solid: metal, ion: _run.ion);
      _syncParticles(force: true);
    });
  }

  void _pickIon(LabMetal metal) {
    if (_run.running) return;
    setState(() {
      _run.apply(solid: _run.solid, ion: metal);
      _syncParticles(force: true);
    });
  }

  void _start() {
    if (_run.finished || _run.running) return;
    setState(() {
      _run.start();
      _warmup = 0.55;
      _sparks.clear();
      for (final p in _particles) {
        p.handoff = -1;
        p.bounce = -1;
        p.leaving = p.fromStrip ? -1 : p.leaving;
        p.stuck = false;
        p.armed = !p.fromStrip;
        p.dying = false;
        p.fade = 1;
        if (!p.fromStrip && (p.x - 0.5).abs() < 0.22) {
          p.x = p.x < 0.5 ? 0.20 : 0.80;
        }
      }
      if (_run.reacts) {
        RedoxParticle? nearest;
        var best = 99.0;
        for (final p in _particles) {
          if (p.fromStrip || p.metal != _run.ion) continue;
          final d = (p.x - 0.5).abs();
          if (d < best) {
            best = d;
            nearest = p;
          }
        }
        if (nearest != null) {
          final side = nearest.x < 0.5 ? -1.0 : 1.0;
          nearest.vx = -side * 0.05;
          nearest.vy *= 0.25;
        }
      }
    });
    _ensureClock();
  }

  void _reset() {
    setState(() {
      _warmup = 0;
      _run.reset();
      _syncParticles(force: true);
    });
  }

  String get _premise {
    if (_run.finished && _run.reacts) {
      return '${_run.ionSpec.nameKo}이 조각 표면에 석출되었다. '
          '${_run.solidSpec.ionLabel}은 용액으로 녹아 나왔다.';
    }
    if (_run.running && !_run.reacts) {
      return '${_run.solidSpec.topicKo} ${_run.ionSpec.ionLabel}보다 전자를 잘 내놓지 않는다. 석출이 없다.';
    }
    if (_run.running) {
      return '${_run.ionSpec.ionLabel}이 조각으로 모여 ${_run.ionSpec.nameKo}로 붙고, '
          '${_run.solidSpec.symbol}은 ${_run.solidSpec.ionLabel}이 되어 용액으로 퍼진다.';
    }
    return '금속 조각과 이온을 고른다. 위 금속이 아래 이온을 밀어내면 표면에 석출된다. $_series';
  }

  String get _readout {
    if (_run.solid == _run.ion) {
      return '같은 금속의 이온이다. 자리바꿈·석출이 일어나지 않는다.';
    }
    if (_run.reacts) {
      final extra = _run.ion == LabMetal.silver
          ? ' 은은 바늘처럼 자라 붙는 경우가 많다.'
          : (_run.ion == LabMetal.copper
                ? ' 구리는 붉은 껍질로 앉고, 푸른 구리 이온은 줄어든다.'
                : '');
      return '${_run.solidSpec.subjectKo} ${_run.ionSpec.nameKo}보다 위다. '
          '${_run.ionSpec.ionLabel} → ${_run.ionSpec.nameKo}(석출), '
          '${_run.solidSpec.symbol} → ${_run.solidSpec.ionLabel}(용해).$extra';
    }
    return '${_run.solidSpec.topicKo} ${_run.ionSpec.nameKo}보다 아래라서 ${_run.ionSpec.ionLabel}을 밀어내지 못한다. 석출 없음.';
  }

  @override
  Widget build(BuildContext context) {
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final wide = tablet || MediaQuery.sizeOf(context).width >= 560;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '실험 · 금속 산화환원',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.appBarTitle(context),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.scienceLab);
              }
            },
          ),
          actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(scaledSpacing(context, tablet ? 10 : 6)),
            child: Column(
              children: [
                _strip(_premise),
                SizedBox(height: scaledSpacing(context, 6)),
                Expanded(
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 6, child: _scene()),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(flex: 5, child: _scene()),
                            SizedBox(height: scaledSpacing(context, 6)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _strip(String text) {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(text, style: LabChrome.labelStyle(context)),
      ),
    );
  }

  Widget _scene() {
    return RedoxLabScene(run: _run, particles: _particles, sparks: _sparks);
  }

  Widget _controls() {
    final locked = _run.running;
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('조건 설정', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 4),
            Text('반응성  $_series', style: LabChrome.hintStyle(context)),
            const SizedBox(height: 10),
            Text('금속 조각', style: LabChrome.labelStyle(context)),
            const SizedBox(height: 6),
            _metalWrap(
              selected: _run.solid,
              onPick: locked ? null : _pickSolid,
            ),
            const SizedBox(height: 10),
            Text('용액의 이온', style: LabChrome.labelStyle(context)),
            const SizedBox(height: 6),
            _metalWrap(
              selected: _run.ion,
              onPick: locked ? null : _pickIon,
              ion: true,
            ),
            const SizedBox(height: 12),
            Text(
              '진행 속도  ${_run.pace.toStringAsFixed(1)}×',
              style: LabChrome.titleStyle(context),
            ),
            Text('실험이 시작된 뒤에도 바꿀 수 있다', style: LabChrome.hintStyle(context)),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: LabChrome.teal,
                inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
                thumbColor: LabChrome.cream,
              ),
              child: Slider(
                value: _run.pace,
                min: RedoxRun.paceMin,
                max: RedoxRun.paceMax,
                onChanged: (v) => setState(() => _run.setPace(v)),
              ),
            ),
            const SizedBox(height: 8),
            _meter('자리바꿈', _run.reacts ? '일어난다' : '일어나지 않는다'),
            _meter('용액 이온', '${_run.ionSpec.ionLabel}  $_solutionCount'),
            _meter(
              '녹아 나온 이온',
              _run.reacts
                  ? '${_run.solidSpec.ionLabel}  $_dissolvedCount'
                  : '없음',
            ),
            _meter(
              '석출',
              _run.reacts
                  ? '${_run.ionSpec.nameKo} ${_run.grains.length} 알갱이'
                  : '없음',
            ),
            _meter(
              '진행',
              _run.reacts ? '${(_run.progress * 100).round()} %' : '이온만 떠다님',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LabAccentButton(
                    label: '실험 시작',
                    onPressed: _run.finished || _run.running ? null : _start,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LabOutlinedButton(label: '다시', onPressed: _reset),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(_readout, style: LabChrome.hintStyle(context)),
          ],
        ),
      ),
    );
  }

  Widget _metalWrap({
    required LabMetal selected,
    required ValueChanged<LabMetal>? onPick,
    bool ion = false,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final spec in LabMetalSpec.all)
          _chip(
            label: ion ? spec.ionLabel : spec.nameKo,
            selected: spec.metal == selected,
            color: spec.metalColor,
            onTap: onPick == null ? null : () => onPick(spec.metal),
          ),
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: selected
          ? LabChrome.tealFill
          : LabChrome.navy.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? color : LabChrome.cream.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? LabChrome.creamSoft : LabChrome.cream,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  int get _solutionCount => _particles
      .where((p) => p.metal == _run.ion && !p.dying && !p.fromStrip)
      .length;

  int get _dissolvedCount => _particles
      .where((p) => p.metal == _run.solid && !p.dying && p.fromStrip)
      .length;

  Widget _meter(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: LabChrome.titleStyle(context),
            ),
          ),
        ],
      ),
    );
  }
}

double _easeOut(double t) {
  final u = t.clamp(0.0, 1.0);
  final inv = 1 - u;
  return 1 - inv * inv * inv;
}
