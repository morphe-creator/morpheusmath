import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/projectile_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/projectile_lab_graphs.dart';
import 'package:morpheusmath/features/science/presentation/widgets/projectile_lab_scene.dart';

enum _RightMode { setup, live, done }

enum _DoneTab { result, graph }

class ProjectileLabScreen extends StatefulWidget {
  const ProjectileLabScreen({super.key});

  @override
  State<ProjectileLabScreen> createState() => _ProjectileLabScreenState();
}

class _ProjectileLabScreenState extends State<ProjectileLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _run = ProjectileRun();
  Duration _lastTick = Duration.zero;
  var _live = false;
  var _doneTab = _DoneTab.result;
  String? _predH;
  String? _predR;
  String? _predTPeak;
  String? _predTFlight;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  _RightMode get _mode {
    if (_run.inMotion) return _RightMode.live;
    if (_run.showOutcome) return _RightMode.done;
    return _RightMode.setup;
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    var dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.08) dt = 0.016;
    _run.step(dt / ProjectileMotion.visualScaleFor(_run.flight));
    _run.followCamera();
    setState(() {});
    if (!_run.inMotion) {
      _ticker.stop();
      _lastTick = Duration.zero;
      _live = false;
      _doneTab = _DoneTab.result;
    }
  }

  void _start() {
    if (!_run.canThrow) return;
    setState(() {
      _run.start();
      _live = true;
      _lastTick = Duration.zero;
    });
    if (!_ticker.isActive) _ticker.start();
  }

  void _reset() {
    _ticker.stop();
    _lastTick = Duration.zero;
    setState(() {
      _live = false;
      _doneTab = _DoneTab.result;
      _run.reset();
    });
  }

  String get _premise {
    if (_run.phase == ProjectilePhase.surprise) {
      return '유리창이 깨졌다. 결과는 오른쪽에서 확인하고, 그래프로 vx·vy를 다시 볼 수 있다.';
    }
    if (_run.phase == ProjectilePhase.shatter ||
        _run.phase == ProjectilePhase.returning) {
      return '공이 학교 유리창까지 갔다. 시점이 은설에게 돌아온다.';
    }
    if (_run.phase == ProjectilePhase.flying) {
      return '슬로우. 수평속력은 일정, 연직속력만 g=10으로 변한다. 오른쪽 vx-t · vy-t.';
    }
    if (_run.showOutcome) {
      return '실험이 끝났다. 예측한 값과 최고 높이·수평거리·시간을 맞춰 보자.';
    }
    return '각·속력·지평선 경사를 정한 뒤 예측하기. 식을 쓰고 던지기로 확인한다.';
  }

  @override
  Widget build(BuildContext context) {
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final wide = tablet || MediaQuery.sizeOf(context).width >= 640;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '실험 · 포물선',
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
          actions: [
            const WalletStarAppBarAction(focus: StarKind.blue),
            TextButton(
              onPressed: _openPredict,
              child: const Text('예측하기'),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(scaledSpacing(context, tablet ? 10 : 6)),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: LabChrome.panel(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(_premise, style: LabChrome.labelStyle(context)),
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 6)),
                Expanded(
                  child: wide
                      ? Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: ProjectileLabScene(run: _run),
                            ),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _rightPane()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(
                              flex: 5,
                              child: ProjectileLabScene(run: _run),
                            ),
                            const SizedBox(height: 6),
                            Expanded(flex: 5, child: _rightPane()),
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

  Widget _rightPane() {
    return Column(
      children: [
        if (_mode == _RightMode.done) ...[
          _doneTabs(),
          const SizedBox(height: 6),
        ],
        Expanded(child: _rightBody()),
        const SizedBox(height: 8),
        _actionRow(),
      ],
    );
  }

  Widget _doneTabs() {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Row(
        children: [
          Expanded(child: _tabChip('결과', _DoneTab.result)),
          Expanded(child: _tabChip('그래프', _DoneTab.graph)),
        ],
      ),
    );
  }

  Widget _tabChip(String label, _DoneTab tab) {
    final on = _doneTab == tab;
    return Material(
      color: on ? LabChrome.tealFill : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => setState(() => _doneTab = tab),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: on ? LabChrome.creamSoft : LabChrome.cream.withValues(alpha: 0.75),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _rightBody() {
    switch (_mode) {
      case _RightMode.setup:
        return _settings();
      case _RightMode.live:
        return ProjectileLabGraphs(run: _run);
      case _RightMode.done:
        if (_doneTab == _DoneTab.graph) {
          return ProjectileLabGraphs(run: _run);
        }
        return _results();
    }
  }

  Widget _settings() {
    final locked = _live && _run.inMotion;
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('설정', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 4),
            Text(
              '값을 정한 뒤 오른쪽 위 예측하기에서 식을 보고, 던지기로 확인한다.',
              style: LabChrome.hintStyle(context),
            ),
            const SizedBox(height: 10),
            Text('던지는 각', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 6),
            SegmentedButton<int>(
              showSelectedIcon: false,
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((s) {
                  return s.contains(WidgetState.selected)
                      ? LabChrome.creamSoft
                      : LabChrome.cream;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((s) {
                  return s.contains(WidgetState.selected)
                      ? LabChrome.tealFill
                      : LabChrome.navy.withValues(alpha: 0.55);
                }),
              ),
              segments: const [
                ButtonSegment(value: 30, label: Text('30°')),
                ButtonSegment(value: 45, label: Text('45°')),
                ButtonSegment(value: 60, label: Text('60°')),
              ],
              selected: {_run.angleDeg},
              onSelectionChanged: locked
                  ? null
                  : (s) => setState(() => _run.apply(angleDeg: s.first)),
            ),
            const SizedBox(height: 10),
            Text(
              '속력  ${ProjectileMotion.format(_run.speed)} m/s',
              style: LabChrome.labelStyle(context),
            ),
            Slider(
              value: _run.speed,
              min: ProjectileMotion.speedMin,
              max: ProjectileMotion.speedMax,
              divisions: 9,
              onChanged: locked
                  ? null
                  : (v) => setState(() => _run.apply(speed: v)),
            ),
            Text(
              '지평선 경사  ${_run.slopeDeg}°'
              '${_run.slopeDeg > 0 ? '  ·  오르막' : (_run.slopeDeg < 0 ? '  ·  내리막' : '  ·  수평')}',
              style: LabChrome.labelStyle(context),
            ),
            Slider(
              value: _run.slopeDeg.toDouble(),
              min: ProjectileMotion.slopeMin.toDouble(),
              max: ProjectileMotion.slopeMax.toDouble(),
              divisions: (ProjectileMotion.slopeMax - ProjectileMotion.slopeMin) ~/
                  ProjectileMotion.slopeStep,
              onChanged: locked
                  ? null
                  : (v) => setState(() => _run.apply(slopeDeg: v.round())),
            ),
            if (!_run.canThrow)
              Text(
                '경사가 너무 가파르다. 공이 지면에 닿지 않는다. 각을 키우거나 경사를 낮추자.',
                style: LabChrome.hintStyle(context).copyWith(
                  color: const Color(0xFFFFCC80),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              'g = 10 m/s²  ·  vx = v cosθ  ·  vy = v sinθ − gt',
              style: LabChrome.hintStyle(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results() {
    final h = _run.peakH;
    final r = _run.range;
    final tp = _run.tPeak;
    final tf = _run.flight;
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('실험 결과', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 8),
            _meter('최고 높이', '${ProjectileMotion.format(h)} m', _predH),
            _meter('수평 거리', '${ProjectileMotion.format(r)} m', _predR),
            _meter('최고 높이 도달 시간', '${ProjectileMotion.format(tp)} s', _predTPeak),
            _meter('총 운동 시간', '${ProjectileMotion.format(tf)} s', _predTFlight),
            if (_run.slopeDeg != 0)
              _meter(
                '경사면 거리',
                '${ProjectileMotion.format(_run.slopeRange)} m',
                null,
              ),
            _meter(
              '처음 vx',
              '${ProjectileMotion.format(_run.vxLaunch)} m/s',
              null,
            ),
            _meter(
              '처음 vy',
              '${ProjectileMotion.format(_run.vyLaunch)} m/s',
              null,
            ),
            const SizedBox(height: 8),
            Text(
              _run.slopeDeg == 0
                  ? '같은 속력이면 45°가 수평으로 가장 멀다. 그래프 탭에서 vx는 수평선, vy는 내려가는 직선이다.'
                  : '지면이 y = x tanβ 이다. 착지는 공이 그 직선과 만날 때다.',
              style: LabChrome.hintStyle(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _meter(String label, String value, String? predicted) {
    final match = predicted != null &&
        predicted.trim().isNotEmpty &&
        _closeEnough(predicted, value);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
          if (predicted != null && predicted.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                '예측 ${predicted.trim()}',
                style: LabChrome.hintStyle(context).copyWith(
                  color: match
                      ? const Color(0xFF80CBC4)
                      : const Color(0xFFFFCC80),
                ),
              ),
            ),
          Text(value, style: LabChrome.titleStyle(context)),
        ],
      ),
    );
  }

  bool _closeEnough(String predicted, String actual) {
    final p = double.tryParse(predicted.replaceAll(RegExp(r'[^0-9.\-]'), ''));
    final a = double.tryParse(actual.replaceAll(RegExp(r'[^0-9.\-]'), ''));
    if (p == null || a == null) return false;
    return (p - a).abs() <= mathMax(0.15, a.abs() * 0.08);
  }

  double mathMax(double a, double b) => a > b ? a : b;

  Widget _actionRow() {
    final locked = _run.inMotion;
    return Row(
      children: [
        Expanded(
          child: LabAccentButton(
            label: '던지기',
            onPressed: locked || !_run.canThrow ? null : _start,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LabOutlinedButton(
            label: '다시',
            onPressed: _reset,
          ),
        ),
      ],
    );
  }

  Future<void> _openPredict() async {
    final v = _run.speed;
    final th = _run.angleDeg;
    final b = _run.slopeDeg;
    final vx = _run.vxLaunch;
    final vy0 = _run.vyLaunch;
    final hCtrl = TextEditingController(text: _predH ?? '');
    final rCtrl = TextEditingController(text: _predR ?? '');
    final tpCtrl = TextEditingController(text: _predTPeak ?? '');
    final tfCtrl = TextEditingController(text: _predTFlight ?? '');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LabChrome.navyDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('예측하기', style: LabChrome.titleStyle(ctx)),
                const SizedBox(height: 6),
                Text(
                  '계산에 쓰는 값만 적혀 있다. 답을 채운 뒤 던지기로 확인하자.',
                  style: LabChrome.hintStyle(ctx),
                ),
                const SizedBox(height: 10),
                _kv(ctx, '중력가속도 g', '10 m/s²'),
                _kv(ctx, '처음 속력 v', '${ProjectileMotion.format(v)} m/s'),
                _kv(ctx, '던지는 각 θ', '$th°'),
                _kv(ctx, '지평선 경사 β', '$b°'),
                _kv(ctx, '처음 수평속력 vx', '${ProjectileMotion.format(vx)} m/s  (= v cosθ)'),
                _kv(ctx, '처음 연직속력 vy₀', '${ProjectileMotion.format(vy0)} m/s  (= v sinθ)'),
                const SizedBox(height: 10),
                Text('식', style: LabChrome.titleStyle(ctx).copyWith(fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  'vx는 변하지 않는다.\n'
                  'vy = vy₀ − 10 t\n'
                  '최고 높이 시간  t_H = vy₀ / g\n'
                  '최고 높이  H = vy₀² / (2g)\n'
                  '지면  y = x tanβ\n'
                  '총 시간  t = 2v (sinθ − cosθ tanβ) / g\n'
                  '수평 거리  R_x = vx · t',
                  style: LabChrome.labelStyle(ctx).copyWith(height: 1.45),
                ),
                const SizedBox(height: 12),
                Text('내 예측 (선택)', style: LabChrome.titleStyle(ctx).copyWith(fontSize: 15)),
                const SizedBox(height: 6),
                _predField(hCtrl, '최고 높이 H (m)'),
                _predField(rCtrl, '수평 거리 R_x (m)'),
                _predField(tpCtrl, '최고 높이 도달 시간 t_H (s)'),
                _predField(tfCtrl, '총 운동 시간 t (s)'),
                const SizedBox(height: 8),
                LabAccentButton(
                  label: '예측 저장',
                  onPressed: () {
                    setState(() {
                      _predH = hCtrl.text;
                      _predR = rCtrl.text;
                      _predTPeak = tpCtrl.text;
                      _predTFlight = tfCtrl.text;
                    });
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    hCtrl.dispose();
    rCtrl.dispose();
    tpCtrl.dispose();
    tfCtrl.dispose();
  }

  Widget _kv(BuildContext context, String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(k, style: LabChrome.hintStyle(context)),
          ),
          Expanded(child: Text(v, style: LabChrome.labelStyle(context))),
        ],
      ),
    );
  }

  Widget _predField(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: LabChrome.creamSoft, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: LabChrome.cream),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: LabChrome.cream.withValues(alpha: 0.35)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: LabChrome.teal),
          ),
        ),
      ),
    );
  }
}
