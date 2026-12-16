import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/pressure_lab.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/pressure_lab_scene.dart';

class PressureLabScreen extends StatefulWidget {
  const PressureLabScreen({super.key});

  @override
  State<PressureLabScreen> createState() => _PressureLabScreenState();
}

class _PressureLabScreenState extends State<PressureLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _run = PressureLabRun();
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _run.start();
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
    _run.step(dt);
    setState(() {});
  }

  String get _premise {
    if (_run.mode == PressureMode.gas) {
      return '칸은 그대로인데 입자가 늘면 벽을 더 자주 친다. 축구공에 공기를 넣는 장면.';
    }
    return '같은 힘으로 못을 나무에 댄다. 끝이 좁아 깊이 들어간다.';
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
            '실험 · 압력',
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
            child: Column(
              children: [
                DecoratedBox(
                  decoration: LabChrome.panel(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                              child: PressureLabScene(run: _run),
                            ),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(
                              flex: 5,
                              child: PressureLabScene(run: _run),
                            ),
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

  Widget _controls() {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<PressureMode>(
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
                ButtonSegment(value: PressureMode.area, label: Text('못')),
                ButtonSegment(value: PressureMode.gas, label: Text('기체')),
              ],
              selected: {_run.mode},
              onSelectionChanged: (s) {
                setState(() {
                  _run.mode = s.first;
                  _run.reset();
                  _run.start();
                });
              },
            ),
            const SizedBox(height: 12),
            if (_run.mode == PressureMode.area) ...[
              _formula(),
              const SizedBox(height: 10),
              Text('같은 힘 F', style: LabChrome.labelStyle(context)),
              Slider(
                value: _run.force,
                min: PressureLabRun.forceMin,
                max: PressureLabRun.forceMax,
                onChanged: (v) => setState(() => _run.applyForce(v)),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  _run.force.toStringAsFixed(2),
                  style: LabChrome.titleStyle(context),
                ),
              ),
              const SizedBox(height: 8),
              _sideCard(
                title: '못',
                areaLabel: '면적 ${PressureLabRun.nailArea}',
                pressure: _run.nailPressure,
                depthLabel: '끝이 좁아 깊이 큼',
                accent: const Color(0xFFFFB74D),
              ),
              const SizedBox(height: 10),
              Text(
                '같은 힘도 면적이 좁으면 한 칸이 세다. P = F ÷ A.',
                style: LabChrome.hintStyle(context),
              ),
            ] else ...[
              _meter('벽에 치는 횟수', '${_run.hitsPerSec} / 초'),
              Text('넣는 공기', style: LabChrome.labelStyle(context)),
              Slider(
                value: _run.n,
                min: PressureLabRun.nMin,
                max: PressureLabRun.nMax,
                onChanged: (v) => setState(() => _run.applyMoles(v)),
              ),
              Text(
                '온도는 붙잡았다. 칸이 같고 입자만 늘면 충돌이 잦아 압력이 커진다.',
                style: LabChrome.hintStyle(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _formula() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LabChrome.navy.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LabChrome.teal.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('P = F ÷ A', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 4),
            Text(
              '교실 단위. 같은 힘, 다른 면적. 좁을수록 한 칸이 세다.',
              style: LabChrome.hintStyle(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sideCard({
    required String title,
    required String areaLabel,
    required double pressure,
    required String depthLabel,
    required Color accent,
  }) {
    final maxP = _maxPressure;
    final u = (pressure / maxP).clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LabChrome.navy.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(areaLabel, style: LabChrome.hintStyle(context)),
            const SizedBox(height: 6),
            Text(
              'P  ${pressure.toStringAsFixed(2)}',
              style: LabChrome.titleStyle(context),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: LabChrome.cream.withValues(alpha: 0.12)),
                    FractionallySizedBox(
                      widthFactor: u,
                      alignment: Alignment.centerLeft,
                      child: ColoredBox(color: accent),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(depthLabel, style: LabChrome.hintStyle(context)),
          ],
        ),
      ),
    );
  }

  double get _maxPressure =>
      PressureLabRun.forceMax / PressureLabRun.nailArea;

  Widget _meter(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
          Text(value, style: LabChrome.titleStyle(context)),
        ],
      ),
    );
  }
}
