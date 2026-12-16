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
import 'package:morpheusmath/features/science/domain/neutralization.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/titration_lab_scene.dart';

/// 중화 적정. 방울이 액면에 닿은 뒤, 빠른 반응을 천천히 보여 전도도가 꺾이는 자리를 본다.
class TitrationLabScreen extends StatefulWidget {
  const TitrationLabScreen({super.key, this.returnToLesson = false});

  final bool returnToLesson;

  @override
  State<TitrationLabScreen> createState() => _TitrationLabScreenState();
}

class _TitrationLabScreenState extends State<TitrationLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _rng = math.Random(11);
  final _run = TitrationRun();
  final _particles = <TitrationParticle>[];
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _syncParticles(force: true);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    var dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.08) dt = 0.016;

    final drop = _run.step(dt);
    if (drop != null) {
      _spawnIncoming(drop.ion, drop.count);
    }
    final slow = _run.dropPhase == TitrationDropPhase.reacting ? 0.28 : 1.0;
    _moveParticles(dt * slow);
    _collide(dt * slow);
    _syncParticles();
    setState(() {});
  }

  void _spawnIncoming(SolutionIon ion, int count) {
    for (var i = 0; i < count; i++) {
      _particles.add(
        TitrationParticle(
          x: 0.36 + _rng.nextDouble() * 0.28,
          y: 0.06 + _rng.nextDouble() * 0.10,
          vx: (_rng.nextDouble() - 0.5) * 0.10,
          vy: 0.04 + _rng.nextDouble() * 0.08,
          ion: ion,
          fresh: true,
        ),
      );
    }
  }

  void _moveParticles(double dt) {
    for (final p in _particles) {
      p.age += dt;
      if (p.dying) {
        p.fade = (p.fade - dt * 0.9).clamp(0.0, 1.0);
        p.x += p.vx * dt * 0.25;
        p.y += p.vy * dt * 0.25;
        continue;
      }
      p.vx += (_rng.nextDouble() - 0.5) * 1.2 * dt;
      p.vy += (_rng.nextDouble() - 0.5) * 1.2 * dt;
      p.vx *= 0.992;
      p.vy *= 0.992;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (p.x < 0.02) {
        p.x = 0.02;
        p.vx = p.vx.abs();
      } else if (p.x > 0.98) {
        p.x = 0.98;
        p.vx = -p.vx.abs();
      }
      if (p.y < 0.02) {
        p.y = 0.02;
        p.vy = p.vy.abs();
      } else if (p.y > 0.98) {
        p.y = 0.98;
        p.vy = -p.vy.abs();
      }
      if (p.fresh && p.age > 0.9) p.fresh = false;
    }
    _particles.removeWhere((p) => p.dying && p.fade <= 0.02);
  }

  void _collide(double dt) {
    if (_run.dropPhase != TitrationDropPhase.reacting) return;
    const reach = 0.052;
    for (var i = 0; i < _particles.length; i++) {
      final a = _particles[i];
      if (a.dying || !_isReactant(a.ion)) continue;
      for (var j = i + 1; j < _particles.length; j++) {
        final b = _particles[j];
        if (b.dying || !titrationPartners(a.ion, b.ion)) continue;
        if (!a.fresh && !b.fresh) continue;
        final dx = b.x - a.x;
        final dy = b.y - a.y;
        final d2 = dx * dx + dy * dy;
        if (d2 < 0.0004) continue;
        final d = math.sqrt(d2);
        final pull = 0.42 * dt / d;
        a.vx += dx * pull;
        a.vy += dy * pull;
        b.vx -= dx * pull;
        b.vy -= dy * pull;
        if (d < reach) {
          a.dying = true;
          b.dying = true;
          a.vx = 0;
          a.vy = 0;
          b.vx = 0;
          b.vy = 0;
        }
      }
    }
  }

  bool _isReactant(SolutionIon ion) =>
      ion == SolutionIon.hydrogen ||
      ion == SolutionIon.hydroxide ||
      ion == SolutionIon.acetic ||
      ion == SolutionIon.ammonia;

  void _syncParticles({bool force = false}) {
    if (force) {
      _particles
        ..clear()
        ..addAll([
          for (final ion in SolutionIon.values)
            for (var i = 0; i < _run.particleTarget(ion); i++)
              TitrationParticle(
                x: _rng.nextDouble(),
                y: 0.12 + _rng.nextDouble() * 0.86,
                vx: (_rng.nextDouble() - 0.5) * 0.25,
                vy: (_rng.nextDouble() - 0.5) * 0.25,
                ion: ion,
              ),
        ]);
      return;
    }
    for (final ion in SolutionIon.values) {
      final target = _run.particleTarget(ion);
      final alive = _particles
          .where((p) => p.ion == ion && !p.dying)
          .toList(growable: false);
      final extras = [
        for (final p in alive)
          if (!p.fresh && p.age > 0.9) p,
      ];
      final over = extras.length - target;
      if (over > 0) {
        final kill = _isReactant(ion) ? math.min(over, 2) : over;
        for (var i = 0; i < kill && i < extras.length; i++) {
          extras[i].dying = true;
        }
      } else if (alive.length < target && ion != _run.titrantIon) {
        final need = target - alive.length;
        for (var i = 0; i < need; i++) {
          _particles.add(
            TitrationParticle(
              x: _rng.nextDouble(),
              y: 0.2 + _rng.nextDouble() * 0.7,
              vx: (_rng.nextDouble() - 0.5) * 0.2,
              vy: (_rng.nextDouble() - 0.5) * 0.2,
              ion: ion,
            ),
          );
        }
      }
    }
  }

  void _setConfig(TitrationConfig next) {
    if (_run.running) return;
    setState(() {
      _run.apply(next);
      _syncParticles(force: true);
    });
  }

  void _start() {
    if (_run.finished || _run.running) return;
    setState(_run.start);
  }

  void _reset() {
    setState(() {
      _run.reset();
      _syncParticles(force: true);
    });
  }

  String get _premise {
    if (_run.finished) {
      return _run.strongStrong
          ? '뷰렛의 용액을 다 넣었다. 전도도가 꺾인 자리가 중화점이다.'
          : '뷰렛의 용액을 다 넣었다. 넣은 양이 중화점에 이른 자리를 전도도와 함께 본다.';
    }
    if (_run.running) {
      return _run.dropPhase == TitrationDropPhase.falling
          ? '방울이 액면을 향해 떨어진다. 아직 반응은 시작되지 않았다.'
          : _run.dropPhase == TitrationDropPhase.reacting
          ? '액면에 닿았다. ${_run.buretteFormula}이(가) ${_run.flaskFormula}과 만나는 빠른 반응을 천천히 본다.'
          : '다음 방울을 기다린다. 반응이 끝난 뒤에 한 방울이 더 떨어진다.';
    }
    return '비커와 뷰렛에 산·염기를 고른다. 반대 방향(비커↔뷰렛)으로도 실험할 수 있다.';
  }

  String get _readout {
    if (_run.nearEquivalence) {
      return _run.strongStrong
          ? '중화점 근처. 수소 이온과 수산화 이온이 거의 없고, 전기 전도도가 가장 낮다.'
          : '중화점 근처. 산과 염기가 거의 같은 양이 되어 더 넣을 이온이 바뀐다.';
    }
    if (_run.passedEquivalence) {
      return _run.acidInFlask
          ? '중화점을 지났다. 염기가 남아 전도도가 다시 오른다. 용액이 분홍으로 기운다.'
          : '중화점을 지났다. 산이 남아 전도도가 다시 오른다.';
    }
    if (!_run.strongAcid && _run.acidInFlask) {
      return '약산은 이온이 적게 쪼개져 처음 전도도가 작다. 염기를 넣으면 염이 생기며 전기가 통하기 시작한다.';
    }
    if (!_run.strongBase && !_run.acidInFlask) {
      return '약염기는 이온이 적게 쪼개져 처음 전도도가 작다. 산을 넣으면 염이 생기며 전기가 통하기 시작한다.';
    }
    if (_run.acidInFlask) {
      return '수소 이온이 많아 전도도가 크다. 염기를 넣으면 둘이 만나 물로 사라지고 온도가 오른다.';
    }
    return '수산화 이온이 많아 전도도가 크다. 산을 넣으면 둘이 만나 사라지고 온도가 오른다.';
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
            '실험 · 중화 적정',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.appBarTitle(context),
          ),
          leading: IconButton(
            tooltip: widget.returnToLesson ? '수업으로 돌아가기' : null,
            icon: Icon(widget.returnToLesson ? Icons.close : Icons.arrow_back),
            onPressed: () {
              if (widget.returnToLesson) {
                Navigator.of(context).pop();
              } else if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.scienceLab);
              }
            },
          ),
          actions: widget.returnToLesson
              ? null
              : const [WalletStarAppBarAction(focus: StarKind.blue)],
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
    return TitrationLabScene(run: _run, particles: _particles);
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
            Text('비커', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 6),
            _chipWrap(
              children: [
                _chip(
                  '염산',
                  selected: _run.acidInFlask && _run.strongAcid,
                  onTap: locked
                      ? null
                      : () => _setConfig(
                          _run.config.copyWith(
                            role: TitrationRole.acidFlask,
                            acid: AcidKind.hcl,
                          ),
                        ),
                ),
                _chip(
                  '아세트산',
                  selected: _run.acidInFlask && !_run.strongAcid,
                  onTap: locked
                      ? null
                      : () => _setConfig(
                          _run.config.copyWith(
                            role: TitrationRole.acidFlask,
                            acid: AcidKind.acetic,
                          ),
                        ),
                ),
                _chip(
                  'NaOH',
                  selected: !_run.acidInFlask && _run.strongBase,
                  onTap: locked
                      ? null
                      : () => _setConfig(
                          _run.config.copyWith(
                            role: TitrationRole.baseFlask,
                            base: BaseKind.naoh,
                          ),
                        ),
                ),
                _chip(
                  '암모니아',
                  selected: !_run.acidInFlask && !_run.strongBase,
                  onTap: locked
                      ? null
                      : () => _setConfig(
                          _run.config.copyWith(
                            role: TitrationRole.baseFlask,
                            base: BaseKind.ammonia,
                          ),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('뷰렛 · 반대쪽', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 6),
            _chipWrap(
              children: _run.acidInFlask
                  ? [
                      _chip(
                        'NaOH',
                        selected: _run.strongBase,
                        onTap: locked
                            ? null
                            : () => _setConfig(
                                _run.config.copyWith(base: BaseKind.naoh),
                              ),
                      ),
                      _chip(
                        '암모니아',
                        selected: !_run.strongBase,
                        onTap: locked
                            ? null
                            : () => _setConfig(
                                _run.config.copyWith(base: BaseKind.ammonia),
                              ),
                      ),
                    ]
                  : [
                      _chip(
                        '염산',
                        selected: _run.strongAcid,
                        onTap: locked
                            ? null
                            : () => _setConfig(
                                _run.config.copyWith(acid: AcidKind.hcl),
                              ),
                      ),
                      _chip(
                        '아세트산',
                        selected: !_run.strongAcid,
                        onTap: locked
                            ? null
                            : () => _setConfig(
                                _run.config.copyWith(acid: AcidKind.acetic),
                              ),
                      ),
                    ],
            ),
            const SizedBox(height: 8),
            LabOutlinedButton(
              label: '비커 ↔ 뷰렛 바꾸기',
              onPressed: locked
                  ? null
                  : () => _setConfig(_run.config.swapped()),
            ),
            const SizedBox(height: 10),
            _meter('전기 전도도', _run.conductivity.toStringAsFixed(1)),
            _meter('온도', '${_run.temperatureC.toStringAsFixed(1)} ℃'),
            _meter('넣은 양', '${_run.addedMl.toStringAsFixed(1)} mL'),
            _meter('중화점', '${_run.equivalenceMl.toStringAsFixed(1)} mL'),
            const SizedBox(height: 6),
            TitrationTraceGraph(run: _run),
            const SizedBox(height: 10),
            Text('조건 설정', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 4),
            SliderTheme(
              data: _sliderTheme(context),
              child: Column(
                children: [
                  _sliderRow(
                    '비커 농도',
                    '${_run.config.flaskM.toStringAsFixed(2)} M',
                    _run.config.flaskM,
                    TitrationRun.concMin,
                    TitrationRun.concMax,
                    locked
                        ? null
                        : (v) => _setConfig(_run.config.copyWith(flaskM: v)),
                  ),
                  _sliderRow(
                    '비커 부피',
                    '${_run.config.flaskMl.round()} mL',
                    _run.config.flaskMl,
                    TitrationRun.flaskMlMin,
                    TitrationRun.flaskMlMax,
                    locked
                        ? null
                        : (v) => _setConfig(_run.config.copyWith(flaskMl: v)),
                  ),
                  _sliderRow(
                    '넣는 농도',
                    '${_run.config.titrantM.toStringAsFixed(2)} M',
                    _run.config.titrantM,
                    TitrationRun.concMin,
                    TitrationRun.concMax,
                    locked
                        ? null
                        : (v) => _setConfig(_run.config.copyWith(titrantM: v)),
                  ),
                  _sliderRow(
                    '한방울',
                    '${_run.config.dropMl.toStringAsFixed(1)} mL',
                    _run.config.dropMl,
                    TitrationRun.dropMlMin,
                    TitrationRun.dropMlMax,
                    locked
                        ? null
                        : (v) => _setConfig(_run.config.copyWith(dropMl: v)),
                  ),
                  _sliderRow(
                    '넣는 간격',
                    '${_run.config.intervalS.toStringAsFixed(1)} 초',
                    _run.config.intervalS,
                    TitrationRun.intervalMin,
                    TitrationRun.intervalMax,
                    locked
                        ? null
                        : (v) => _setConfig(_run.config.copyWith(intervalS: v)),
                  ),
                ],
              ),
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

  Widget _chipWrap({required List<Widget> children}) {
    return Wrap(spacing: 6, runSpacing: 6, children: children);
  }

  Widget _chip(String label, {required bool selected, VoidCallback? onTap}) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onTap == null ? null : (_) => onTap(),
      showCheckmark: false,
      selectedColor: LabChrome.tealFill,
      backgroundColor: LabChrome.navy.withValues(alpha: 0.55),
      labelStyle: TextStyle(
        color: selected ? LabChrome.creamSoft : LabChrome.cream,
        fontWeight: FontWeight.w800,
        fontSize: 13,
      ),
      side: BorderSide(
        color: selected
            ? LabChrome.tealFill
            : LabChrome.cream.withValues(alpha: 0.28),
      ),
    );
  }

  Widget _meter(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
          Text(value, style: LabChrome.titleStyle(context)),
        ],
      ),
    );
  }

  Widget _sliderRow(
    String label,
    String value,
    double v,
    double min,
    double max,
    ValueChanged<double>? onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
            Text(value, style: LabChrome.hintStyle(context)),
          ],
        ),
        Slider(value: v, min: min, max: max, onChanged: onChanged),
      ],
    );
  }

  SliderThemeData _sliderTheme(BuildContext context) {
    return SliderTheme.of(context).copyWith(
      activeTrackColor: LabChrome.teal,
      inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
      thumbColor: LabChrome.cream,
      disabledActiveTrackColor: LabChrome.teal.withValues(alpha: 0.35),
      disabledThumbColor: LabChrome.cream.withValues(alpha: 0.4),
    );
  }
}
