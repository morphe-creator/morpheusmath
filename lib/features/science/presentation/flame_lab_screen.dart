import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/flame_test.dart';
import 'package:morpheusmath/features/science/presentation/widgets/flame_lab_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 불꽃 반응. 금속 시약을 겉불꽃에 넣으면 색이 바뀌고 은설·흑설이 놀란다.
class FlameLabScreen extends StatefulWidget {
  const FlameLabScreen({super.key});

  @override
  State<FlameLabScreen> createState() => _FlameLabScreenState();
}

class _FlameLabScreenState extends State<FlameLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _run = FlameTestRun();
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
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
    if (!_run.running) return;
    _run.step(dt);
    setState(() {});
  }

  void _pickMetal(FlameMetal metal) {
    if (_run.running) return;
    setState(() => _run.apply(metal: metal));
  }

  void _pickActor(FlameActor actor) {
    if (_run.running) return;
    setState(() => _run.apply(actor: actor));
  }

  void _start() {
    if (_run.running) return;
    setState(_run.start);
  }

  void _reset() {
    setState(_run.reset);
  }

  String get _who =>
      _run.actor == FlameActor.heukseol ? '흑설' : '은설';

  String get _premise {
    if (_run.finished || _run.showingColor) {
      return '$_who이 눈을 크게 떴다. ${runColorLine()}';
    }
    if (_run.running) {
      return '$_who이 ${_object(_run.spec.saltKo)} 묻힌 선을 겉불꽃에 넣는다.';
    }
    return '금속 시약을 고르고 실험 시작을 누르면, 선이 겉불꽃에 들어가 색이 바뀐다. 교사 시범·소량.';
  }

  String runColorLine() {
    return '${_run.spec.colorKo} 불꽃. 색을 낸 손은 ${_run.spec.nameKo}(${_run.spec.symbol})이다.';
  }

  String get _readout {
    if (_run.finished || _run.showingColor) {
      if (_run.metal == FlameMetal.lithium ||
          _run.metal == FlameMetal.strontium) {
        return '리튬과 스트론튬은 둘 다 빨강에 가깝다. 가르려면 분광기의 선이 필요하다.';
      }
      if (_run.metal == FlameMetal.potassium) {
        return '칼륨의 보라는 나트륨이 섞이면 노랑에 가려진다. 코발트 유리로 노랑을 가리면 보인다.';
      }
      return '염화든 질산이든 ${_run.spec.nameKo}이면 같은 색이다. 음이온이 아니라 금속이 색을 낸다.';
    }
    return '${_object(_run.spec.saltKo)} 고른 상태. 겉불꽃은 온도가 높고 제 색이 거의 없어 관찰하기 좋다.';
  }

  String _object(String noun) {
    final last = noun.codeUnitAt(noun.length - 1);
    final hasBatchim =
        last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 != 0;
    return hasBatchim ? '$noun을' : '$noun를';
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
            '실험 · 불꽃 반응',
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
                _strip(_premise),
                SizedBox(height: scaledSpacing(context, 6)),
                Expanded(
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 6, child: FlameLabScene(run: _run)),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(flex: 5, child: FlameLabScene(run: _run)),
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
            Text(
              '겉불꽃에 선을 넣는다. 색은 금속 원소의 것.',
              style: LabChrome.hintStyle(context),
            ),
            const SizedBox(height: 10),
            Text('누가 넣나', style: LabChrome.labelStyle(context)),
            const SizedBox(height: 6),
            SegmentedButton<FlameActor>(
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
                ButtonSegment(
                  value: FlameActor.heukseol,
                  label: Text('흑설'),
                ),
                ButtonSegment(
                  value: FlameActor.eunseol,
                  label: Text('은설'),
                ),
              ],
              selected: {_run.actor},
              onSelectionChanged:
                  locked ? null : (s) => _pickActor(s.first),
            ),
            const SizedBox(height: 12),
            Text('금속 시약', style: LabChrome.labelStyle(context)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final spec in FlameMetalSpec.all)
                  _chip(
                    label: '${spec.nameKo} ${spec.symbol}',
                    selected: spec.metal == _run.metal,
                    color: spec.flame,
                    onTap: locked ? null : () => _pickMetal(spec.metal),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _meter('시약', _run.spec.saltKo),
            _meter(
              '불꽃색',
              _run.showingColor ? _run.spec.colorKo : '아직 옅은 겉불꽃',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LabAccentButton(
                    label: '불꽃에 넣기',
                    onPressed: _run.running ? null : _start,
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
            ),
            const SizedBox(height: 10),
            Text(_readout, style: LabChrome.hintStyle(context)),
          ],
        ),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: selected ? LabChrome.tealFill : LabChrome.navy.withValues(alpha: 0.7),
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
}
