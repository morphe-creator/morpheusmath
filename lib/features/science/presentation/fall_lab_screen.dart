import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/free_fall_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/free_fall_controls.dart';
import 'package:morpheusmath/features/science/presentation/widgets/free_fall_graphs.dart';
import 'package:morpheusmath/features/science/presentation/widgets/free_fall_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 자유낙하 실험 — 조건 / 그래프 / 결과. 카트 랩과 같은 크롬.
class FallLabScreen extends StatefulWidget {
  const FallLabScreen({super.key});

  @override
  State<FallLabScreen> createState() => _FallLabScreenState();
}

class _FallLabScreenState extends State<FallLabScreen>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final TabController _tabs;
  late final TabController _axisTabs;
  Duration _lastTick = Duration.zero;

  final FreeFallRun _run = FreeFallRun();
  var _running = false;
  var _completed = false;
  var _reviewing = false;
  var _reviewT = 0.0;
  var _flashT = 1.0;
  var _eunFlashed = false;
  var _heukFlashed = false;

  bool get _finished => _run.bothLanded;

  bool get _canSeeResults => _completed || _finished;

  double get _playheadT => _running ? _run.t : _reviewT;

  FreeFallSceneEmphasis get _sceneEmphasis {
    if (_tabs.index != 1) return FreeFallSceneEmphasis.none;
    return _axisTabs.index == 0
        ? FreeFallSceneEmphasis.horizontal
        : FreeFallSceneEmphasis.vertical;
  }

  @override
  void initState() {
    super.initState();
    _run.resetBodies();
    _ticker = createTicker(_onTick);
    _tabs = TabController(length: 3, vsync: this);
    _axisTabs = TabController(length: 2, vsync: this);
    _tabs.addListener(_onTabs);
    _axisTabs.addListener(_onTabs);
  }

  void _onTabs() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _axisTabs.removeListener(_onTabs);
    _tabs.removeListener(_onTabs);
    _axisTabs.dispose();
    _tabs.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (!_running && !_reviewing && _flashT >= 0.7) {
      _lastTick = elapsed;
      return;
    }
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.1) return;
    setState(() {
      if (_eunFlashed || _heukFlashed) {
        _flashT = (_flashT + dt).clamp(0.0, 1.0);
      }
      if (_running) {
        _run.step(dt / FreeFallMotion.visualScale);
        _reviewT = _run.t;
        if (_run.eun.landed && !_eunFlashed) {
          _eunFlashed = true;
          _flashT = 0;
        }
        if (_run.heuk.landed && !_heukFlashed) {
          _heukFlashed = true;
          _flashT = 0;
        }
        if (_run.bothLanded) {
          _running = false;
          _completed = true;
          _reviewT = _run.recordedT;
        }
      } else if (_reviewing) {
        final end = _run.recordedT;
        final next = _reviewT +
            dt * FreeFallMotion.slowReplayOfVisual / FreeFallMotion.visualScale;
        if (next >= end) {
          _reviewT = end;
          _reviewing = false;
          _run.seek(end);
        } else {
          _reviewT = next;
          _run.seek(_reviewT);
        }
      }
    });
    if (!_running && !_reviewing && _flashT >= 0.7) {
      _ticker.stop();
      _lastTick = Duration.zero;
    }
  }

  void _applyDraft() {
    if (_running) return;
    _run.resetBodies();
    _completed = false;
    _reviewing = false;
    _reviewT = 0;
    _flashT = 1;
    _eunFlashed = false;
    _heukFlashed = false;
  }

  void _start() {
    if (_completed || _finished) return;
    if (_run.samples.isEmpty || _run.t == 0) {
      _run.resetBodies();
    }
    setState(() {
      _running = true;
      _completed = false;
      _lastTick = Duration.zero;
    });
    if (!_ticker.isActive) _ticker.start();
    if (_tabs.index != 1) {
      _tabs.animateTo(1);
    }
  }

  void _reset() {
    setState(() {
      _running = false;
      _applyDraft();
      _lastTick = Duration.zero;
    });
    _ticker.stop();
  }

  @override
  Widget build(BuildContext context) {
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '실험 · 자유낙하',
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
          actions: const [
            WalletStarAppBarAction(focus: StarKind.blue),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(scaledSpacing(context, tablet ? 10 : 6)),
            child: _workspace(forceWide: tablet),
          ),
        ),
      ),
    );
  }

  Widget _workspace({bool forceWide = false}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = forceWide || constraints.maxWidth >= 560;
        final tabs = _tabsPanel();
        final scene = FreeFallScene(
          run: _run,
          flashT: _flashT,
          emphasis: _sceneEmphasis,
          showGhosts: true,
        );
        if (wide) {
          return Row(
            children: [
              Expanded(flex: 1, child: scene),
              SizedBox(width: scaledSpacing(context, 8)),
              Expanded(flex: 1, child: tabs),
            ],
          );
        }
        return Column(
          children: [
            Expanded(flex: 1, child: scene),
            SizedBox(height: scaledSpacing(context, 4)),
            Expanded(flex: 1, child: tabs),
          ],
        );
      },
    );
  }

  Widget _tabsPanel() {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Column(
        children: [
          LabChrome.tabBar(
            controller: _tabs,
            labels: const ['조건 설정', '그래프', '결과'],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _conditionTab(),
                _graphTab(),
                _resultTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conditionTab() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: FreeFallControls(
              heightM: _run.heightM,
              eunMassKg: _run.eunMassKg,
              heukMassKg: _run.heukMassKg,
              eunV0x: _run.eunV0x,
              heukV0x: _run.heukV0x,
              eunV0y: _run.eunV0y,
              heukV0y: _run.heukV0y,
              airOn: _run.airOn,
              strongDrag: _run.strongDrag,
              running: _running,
              finished: _completed || _finished,
              onHeight: (v) => setState(() {
                _run.heightM = v.roundToDouble();
                _applyDraft();
              }),
              onEunMass: (v) => setState(() {
                _run.eunMassKg = v.roundToDouble();
                _applyDraft();
              }),
              onHeukMass: (v) => setState(() {
                _run.heukMassKg = v.roundToDouble();
                _applyDraft();
              }),
              onEunV0x: (v) => setState(() {
                _run.eunV0x = v.roundToDouble();
                _applyDraft();
              }),
              onHeukV0x: (v) => setState(() {
                _run.heukV0x = v.roundToDouble();
                _applyDraft();
              }),
              onEunV0y: (v) => setState(() {
                _run.eunV0y = v.roundToDouble();
                _applyDraft();
              }),
              onHeukV0y: (v) => setState(() {
                _run.heukV0y = v.roundToDouble();
                _applyDraft();
              }),
              onAir: (v) => setState(() {
                _run.airOn = v;
                _applyDraft();
              }),
              onStrongDrag: (v) => setState(() {
                _run.strongDrag = v;
                _applyDraft();
              }),
              onStart: _start,
              onReset: _reset,
            ),
          ),
        );
      },
    );
  }

  void _startSlowReplay() {
    if (!_completed || _run.samples.isEmpty) return;
    setState(() {
      _reviewing = true;
      _reviewT = 0;
      _run.seek(0);
      _lastTick = Duration.zero;
    });
    if (!_ticker.isActive) _ticker.start();
  }

  void _scrubSlow(double t) {
    if (!_completed) return;
    setState(() {
      _reviewing = false;
      _reviewT = t;
      _run.seek(t);
    });
  }

  Widget _graphTab() {
    final vx = _axisTabs.index == 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      child: Column(
        children: [
          LabChrome.tabBar(
            controller: _axisTabs,
            labels: const ['x축 이동', 'y축 이동'],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
            child: Text(
              vx ? '은설 +x · 흑설 −x. 부딪치면 수평 속력이 바뀐다' : '둘 다 연직은 중력을 받음',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFF59D),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _axisTabs,
              children: [
                FreeFallAxisGraph(
                  run: _run,
                  kind: FreeFallGraphKind.vx,
                  playheadT: _playheadT,
                ),
                FreeFallAxisGraph(
                  run: _run,
                  kind: FreeFallGraphKind.vy,
                  playheadT: _playheadT,
                ),
              ],
            ),
          ),
          if (_completed) _slowControls(),
        ],
      ),
    );
  }

  Widget _slowControls() {
    final maxT = math.max(_run.recordedT, 0.01);
    final t = _reviewT.clamp(0.0, maxT);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        SizedBox(
          height: 36,
          child: LabOutlinedButton(
            label: '슬로우 다시보기',
            onPressed: _startSlowReplay,
          ),
        ),
        SizedBox(
          height: 36,
          child: Row(
            children: [
              Text(
                '슬로우 t',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LabChrome.creamSoft,
                  fontSize: scaledFont(context, 12),
                  fontWeight: FontWeight.w800,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: LabChrome.teal,
                    inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
                    thumbColor: LabChrome.cream,
                    overlayColor: LabChrome.teal.withValues(alpha: 0.18),
                  ),
                  child: Slider(
                    value: t,
                    min: 0,
                    max: maxT,
                    onChanged: _scrubSlow,
                  ),
                ),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  '${FreeFallMotion.formatNumber(t, maxDecimals: 2)} s',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LabChrome.cream,
                    fontSize: scaledFont(context, 12),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultTab() {
    if (!_canSeeResults) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          '둘 다 땅에 닿은 뒤 「결과」 탭에서 측정값을 봅니다.',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: LabChrome.hintStyle(context),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: _resultCard(),
    );
  }

  Widget _resultCard() {
    final te = _run.eun.landTime ?? _run.t;
    final th = _run.heuk.landTime ?? _run.t;
    final same = _run.timesMatch;
    final air = _run.airOn;
    final eunLine = air
        ? '공기가 속도를 붙는 걸 막아서… 조금 늦게 닿았어요.'
        : (same
            ? '놓아 줬을 뿐인데… 무게가 달라도 같이 닿아요.'
            : '내가 아래로 던진 만큼, 조금 먼저 닿았어요.');
    final heukLine = air
        ? '종단속도. 공기저항이 있으면 빨라지는 게 꺾인다.'
        : '수평으로 던져도 연직은 같아. 시간은 질량이 안 가린다.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '측정 결과',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LabChrome.titleStyle(context),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('은설 시간', '${FreeFallMotion.formatNumber(te, maxDecimals: 2)} s'),
            _chip('흑설 시간', '${FreeFallMotion.formatNumber(th, maxDecimals: 2)} s'),
            _chip('은설 질량', '${FreeFallMotion.formatNumber(_run.eunMassKg)} kg'),
            _chip('흑설 질량', '${FreeFallMotion.formatNumber(_run.heukMassKg)} kg'),
            _chip('도착', same ? '같음' : '다름'),
            _chip('충돌', _run.collided ? '있음' : '없음'),
            _chip('공기', air ? '켜짐' : '없음'),
          ],
        ),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: (air ? const Color(0x33FFB74D) : const Color(0x3380CBC4)),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: air ? const Color(0xFFFFB74D) : const Color(0xFF80CBC4),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text(
              !air && same
                  ? '질량이 달라도 같이 닿음. 연직 시간은 질량을 안 가린다.'
                  : (air
                      ? '공기저항 켜면 도착이 늦어짐. 종단속도 쪽으로 vy가 꺾인다.'
                      : '은설을 아래로 던지면 시간이 갈린다. 놓으면 같이 닿는다.'),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.creamSoft,
                fontSize: scaledFont(context, 13.5),
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '질량은 안 가린다. 공기저항이 있으면 빨라지는 게 막힌다.',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFFFFF59D),
            fontSize: scaledFont(context, 14.5),
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 10),
        _speech('은설', eunLine, soft: true),
        const SizedBox(height: 6),
        _speech('흑설', heukLine, soft: false),
      ],
    );
  }

  Widget _chip(String label, String value) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LabChrome.navy.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LabChrome.cream.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.cream.withValues(alpha: 0.72),
                fontSize: scaledFont(context, 13),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFFFFF59D),
                fontSize: scaledFont(context, 16),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _speech(String who, String line, {required bool soft}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LabChrome.navyDeep.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (soft ? const Color(0xFF80CBC4) : const Color(0xFFFFB74D))
              .withValues(alpha: 0.7),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              who,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: soft ? const Color(0xFF80CBC4) : const Color(0xFFFFB74D),
                fontSize: scaledFont(context, 13),
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              line,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.creamSoft,
                fontSize: scaledFont(context, 13.5),
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
