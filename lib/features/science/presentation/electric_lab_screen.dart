import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/electric_lab.dart';
import 'package:morpheusmath/features/science/presentation/widgets/electric_induction_graphs.dart';
import 'package:morpheusmath/features/science/presentation/widgets/electric_lab_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_actor.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'widgets/induction_energy_dialog.dart';

class ElectricLabScreen extends StatefulWidget {
  const ElectricLabScreen({super.key, this.initialMode = ElectricMode.charge});

  final ElectricMode initialMode;

  bool get lockMode => true;

  @override
  State<ElectricLabScreen> createState() => _ElectricLabScreenState();
}

class _ElectricLabScreenState extends State<ElectricLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final ElectricLabRun _run;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _run = ElectricLabRun(mode: widget.initialMode)..reset();
    // Charge stays locked until 실험시작; do not auto-start.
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

  void _setMode(ElectricMode mode) {
    setState(() {
      _run.mode = mode;
      _run.reset();
    });
  }

  void _setFocus(CircuitFocus focus) {
    setState(() => _run.setCircuitFocus(focus));
  }

  LabActorPose get _pose =>
      _run.mode == ElectricMode.circuit && _run.closed
          ? LabActorPose.press
          : LabActorPose.idle;

  String get _premise {
    return switch (_run.mode) {
      ElectricMode.charge => !_run.chargeUnlocked
          ? '전하량을 정한 뒤 실험시작. 같은 양도 된다. 힘은 k|q₁q₂|/r².'
          : (_run.repel
              ? '같은 부호는 민다. 쿨롱 힘이 거리를 벌린다.'
              : (_run.attract
                  ? '다른 부호는 당긴다. 닿으면 전하가 나뉘어 평형이 된다.'
                  : '한쪽이 중성이면 힘이 거의 없다.')),
      ElectricMode.circuit => switch (_run.circuitFocus) {
          CircuitFocus.path => _run.closed
              ? '길이 이어졌다. 전구가 켜지고 전류가 고리를 돈다.'
              : '스위치를 켜면 닫힌 길이 된다. 끊기면 전류는 0이다.',
          CircuitFocus.voltage =>
            '같은 길에서 전지가 더 세게 밀면 전류가 커지고 전구가 밝아진다.',
          CircuitFocus.resistance =>
            '도선이 길거나 가늘거나 니크롬이면 저항이 커져, 같은 전지에서도 전류가 작아진다.',
        },
      ElectricMode.magnet => _run.induction == InductionKind.drop
          ? (_run.running
              ? '슬로우로 떨어진다. 코일을 지나며 유도전압·유도전류가 생겼다 사라진다.'
              : '자석을 코일 속으로 떨어뜨린다. 자속이 변할 때만 전류가 생긴다.')
          : '자석이 돌면 자속이 계속 변한다. rpm이 클수록 유도전류가 크다.',
    };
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
            switch (widget.initialMode) {
              ElectricMode.charge => '실험 · 전하',
              ElectricMode.circuit => '실험 · 회로',
              ElectricMode.magnet => '실험 · 유도',
            },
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
            if (widget.initialMode == ElectricMode.magnet)
              IconButton(
                key: const ValueKey('electric-lab-induction-energy'),
                tooltip: '유도 에너지 실험',
                icon: const Icon(Icons.science_outlined),
                onPressed: () => showInductionEnergyLab(context),
              ),
            const WalletStarAppBarAction(focus: StarKind.blue),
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
                              child: ElectricLabScene(run: _run, pose: _pose),
                            ),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(
                              flex: 5,
                              child: ElectricLabScene(run: _run, pose: _pose),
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
            if (!widget.lockMode) ...[
              SegmentedButton<ElectricMode>(
                showSelectedIcon: false,
                style: _segStyle(),
                segments: const [
                  ButtonSegment(value: ElectricMode.charge, label: Text('전하')),
                  ButtonSegment(value: ElectricMode.circuit, label: Text('회로')),
                  ButtonSegment(value: ElectricMode.magnet, label: Text('유도')),
                ],
                selected: {_run.mode},
                onSelectionChanged: (s) => _setMode(s.first),
              ),
              const SizedBox(height: 12),
            ],
            if (_run.mode == ElectricMode.charge) ...[
              Text(
                _run.chargeUnlocked
                    ? '실험 중 · 전하 고정'
                    : '전하 설정 (실험시작 전)',
                style: LabChrome.titleStyle(context),
              ),
              const SizedBox(height: 8),
              Text('왼쪽', style: LabChrome.labelStyle(context)),
              const SizedBox(height: 4),
              _signs(
                (v) => setState(() => _run.setLeftCharge(v)),
                _run.left,
                locked: _run.chargeUnlocked,
              ),
              const SizedBox(height: 8),
              Text('오른쪽', style: LabChrome.labelStyle(context)),
              const SizedBox(height: 4),
              _signs(
                (v) => setState(() => _run.setRightCharge(v)),
                _run.right,
                locked: _run.chargeUnlocked,
              ),
              const SizedBox(height: 10),
              _meter('쿨롱 힘', _run.forceLabel),
              _meter(
                '상태',
                !_run.chargeUnlocked
                    ? '대기'
                    : (_run.chargeContacted
                        ? '접촉 후 평형 분배'
                        : (_run.repel
                            ? '밀어내는 중'
                            : (_run.attract ? '당기는 중' : '힘 약함'))),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: LabAccentButton(
                      label: '실험시작',
                      onPressed: _run.chargeUnlocked
                          ? null
                          : () => setState(_run.start),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LabOutlinedButton(
                      label: '다시',
                      onPressed: () => setState(_run.reset),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '같은 부호·같은 양도 된다. 다른 부호는 닿을 때까지 다가온 뒤 '
                '전하가 (q₁+q₂)/2 로 나뉜다. F = k|q₁q₂|/r².',
                style: LabChrome.hintStyle(context),
              ),
            ] else if (_run.mode == ElectricMode.circuit) ...[
              ..._circuitControls(),
            ] else ...[
              SegmentedButton<InductionKind>(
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
                    value: InductionKind.drop,
                    label: Text('떨어뜨리기'),
                  ),
                  ButtonSegment(
                    value: InductionKind.spin,
                    label: Text('회전'),
                  ),
                ],
                selected: {_run.induction},
                onSelectionChanged: (s) {
                  setState(() {
                    _run.induction = s.first;
                    _run.reset();
                  });
                },
              ),
              const SizedBox(height: 10),
              if (_run.induction == InductionKind.spin) ...[
                Text(
                  '회전 ${_run.rpm.round()} rpm',
                  style: LabChrome.labelStyle(context),
                ),
                Slider(
                  value: _run.rpm,
                  min: ElectricLabRun.rpmMin,
                  max: ElectricLabRun.rpmMax,
                  onChanged: (v) => setState(() => _run.setRpm(v)),
                ),
              ],
              Row(
                children: [
                  Expanded(
                    child: LabAccentButton(
                      label: _run.induction == InductionKind.drop
                          ? '떨어뜨리기'
                          : '회전 시작',
                      onPressed: _run.running
                          ? null
                          : () => setState(_run.start),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LabOutlinedButton(
                      label: '다시',
                      onPressed: () => setState(_run.reset),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _meter(
                '유도전압',
                _run.emf.abs() < 0.02
                    ? '거의 없음'
                    : _run.emf.toStringAsFixed(2),
              ),
              _meter(
                '유도전류',
                _run.inducedI.abs() < 0.02
                    ? '거의 없음'
                    : _run.inducedI.toStringAsFixed(2),
              ),
              const SizedBox(height: 8),
              ElectricInductionGraphs(run: _run),
              const SizedBox(height: 8),
              Text(
                _run.induction == InductionKind.drop
                    ? '들어갈 때와 나올 때 부호가 반대다. 자속이 변할 때만 전류가 생긴다.'
                    : 'rpm이 클수록 한 바퀴에 자속이 더 빨리 변해 유도전류가 크다.',
                style: LabChrome.hintStyle(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _circuitControls() {
    return [
      SegmentedButton<CircuitFocus>(
        showSelectedIcon: false,
        style: _segStyle(),
        segments: const [
          ButtonSegment(value: CircuitFocus.path, label: Text('닫힌 길')),
          ButtonSegment(value: CircuitFocus.voltage, label: Text('전압')),
          ButtonSegment(value: CircuitFocus.resistance, label: Text('저항')),
        ],
        selected: {_run.circuitFocus},
        onSelectionChanged: (s) => _setFocus(s.first),
      ),
      const SizedBox(height: 12),
      _meter('전류', _run.currentLabel),
      _meter('전압', _run.voltageLabel),
      _meter('저항', _run.resistanceLabel),
      _meter('전구', _run.bulbFeel),
      const SizedBox(height: 8),
      if (_run.circuitFocus == CircuitFocus.voltage) ...[
        Text('전지의 밀기', style: LabChrome.labelStyle(context)),
        Slider(
          value: _run.voltage,
          min: ElectricLabRun.voltMin,
          max: ElectricLabRun.voltMax,
          onChanged: (v) => setState(() => _run.applyVoltage(v)),
        ),
      ] else if (_run.circuitFocus == CircuitFocus.resistance) ...[
        Text('도선의 길이', style: LabChrome.labelStyle(context)),
        Slider(
          value: _run.wireLength,
          min: ElectricLabRun.lengthMin,
          max: ElectricLabRun.lengthMax,
          onChanged: (v) => setState(() => _run.applyLength(v)),
        ),
        Text('도선의 굵기', style: LabChrome.labelStyle(context)),
        Slider(
          value: _run.wireArea,
          min: ElectricLabRun.areaMin,
          max: ElectricLabRun.areaMax,
          onChanged: (v) => setState(() => _run.applyArea(v)),
        ),
        const SizedBox(height: 4),
        Text('도선의 종류', style: LabChrome.labelStyle(context)),
        const SizedBox(height: 6),
        SegmentedButton<WireKind>(
          showSelectedIcon: false,
          style: _segStyle(),
          segments: const [
            ButtonSegment(value: WireKind.copper, label: Text('구리')),
            ButtonSegment(value: WireKind.iron, label: Text('철')),
            ButtonSegment(value: WireKind.nichrome, label: Text('니크롬')),
          ],
          selected: {_run.wireKind},
          onSelectionChanged: (s) => setState(() => _run.applyKind(s.first)),
        ),
        const SizedBox(height: 8),
      ],
      LabAccentButton(
        label: _run.closed ? '스위치 끄기' : '스위치 켜기',
        onPressed: () => setState(_run.toggleSwitch),
      ),
      const SizedBox(height: 8),
      Text(_circuitHint, style: LabChrome.hintStyle(context)),
    ];
  }

  String get _circuitHint {
    return switch (_run.circuitFocus) {
      CircuitFocus.path =>
        '스위치를 켜야 닫힌 길이 된다. 끊기면 전류는 0 A, 전구는 꺼진다.',
      CircuitFocus.voltage =>
        '같은 저항에서 전압이 세면 전류가 커진다. 전구가 밝아지는 것이 그 결과다.',
      CircuitFocus.resistance =>
        '길거나 가늘거나 니크롬이면 저항이 커져 전류가 작아진다.',
    };
  }

  ButtonStyle _segStyle() {
    return ButtonStyle(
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
    );
  }

  Widget _meter(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label, style: LabChrome.labelStyle(context)),
          const SizedBox(width: 8),
          // 값 글자가 길어도 좁은 패널에서 넘치지 않게 줄여 맞춘다.
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(value, style: LabChrome.titleStyle(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signs(
    ValueChanged<ChargeSign> onPick,
    ChargeSign selected, {
    bool locked = false,
  }) {
    const items = [
      (ChargeSign.plus, '+'),
      (ChargeSign.minus, '−'),
      (ChargeSign.none, '0'),
    ];
    return Row(
      children: [
        for (final item in items) ...[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: LabFilledButton(
                label: item.$2,
                onPressed: locked || selected == item.$1
                    ? null
                    : () => onPick(item.$1),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
