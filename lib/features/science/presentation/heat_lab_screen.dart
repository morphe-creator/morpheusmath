import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/heat_flow.dart';
import 'package:morpheusmath/features/science/presentation/widgets/heat_lab_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 열 실험. 전도·대류·복사, 또는 팽창·비열. 식은 쓰지 않는다.
class HeatLabScreen extends StatefulWidget {
  const HeatLabScreen({super.key, this.initialMode = HeatLabMode.paths});

  final HeatLabMode initialMode;

  @override
  State<HeatLabScreen> createState() => _HeatLabScreenState();
}

class _HeatLabScreenState extends State<HeatLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final HeatLabRun _run;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _run = HeatLabRun(mode: widget.initialMode)..spawnFluid();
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

  void _setPath(HeatPath path) {
    setState(() {
      _run.path = path;
      _run.reset();
    });
  }

  void _setExpandKind(HeatExpandKind kind) {
    setState(() {
      _run.expandKind = kind;
      _run.reset();
    });
  }

  String get _premise {
    if (_run.mode == HeatLabMode.expand) {
      return switch (_run.expandKind) {
        HeatExpandKind.bimetal => _run.heating
            ? '아래 불이 바이메탈을 데운다. 구리가 더 늘어나 철 쪽으로 휜다.'
            : '두 금속을 붙여 아래를 가열한다. 잘 늘어나는 쪽이 바깥으로 휜다.',
        HeatExpandKind.rail => _run.heating
            ? '레일이 더워져 늘어난다. 미리 둔 틈이 줄어든다.'
            : '여름에 맞닿지 말라고 틈을 둔다. 가열을 시작하면 틈이 좁아진다.',
        HeatExpandKind.cups => _run.heating
            ? '같은 불인데 물은 천천히, 기름은 빨리 뜨거워진다.'
            : '같은 불로 물과 기름을 데운다. 비열이 큰 물은 온도가 잘 안 변한다.',
      };
    }
    if (_run.heating) {
      return switch (_run.path) {
        HeatPath.conduction =>
          '같은 열원인데 금속은 이웃으로 빨리 넘기고, 나무는 느리다. 열원에서 멀수록 온도가 낮다.',
        HeatPath.convection =>
          '아래 불꽃이 열원이다. 가까울수록 뜨겁고 멀수록 식는다. 뜨거운 공기는 올라가고 식으면 내려온다.',
        HeatPath.radiation =>
          _run.radiationBalanced
              ? '들어오고 나감이 비슷하다. 적도·중위도·고위도 순으로 일사가 약해진다.'
              : '태양복사가 지구를 데운다. 적도는 강하고 고위도는 약하다. 지구도 우주로 내보낸다.',
      };
    }
    return switch (_run.path) {
      HeatPath.conduction =>
        '왼쪽 열원으로 막대 끝을 달군다. 거리마다 온도를 읽어 금속과 나무를 가른다.',
      HeatPath.convection =>
        '열원 온도를 정한 뒤 가열을 시작한다. 세기는 아래 불꽃에서의 거리로 줄어든다.',
      HeatPath.radiation =>
        '태양복사 세기를 정한 뒤 가열을 시작한다. 지구도 우주로 에너지를 내보내 열평형을 만든다.',
    };
  }

  String get _readout {
    if (_run.mode == HeatLabMode.expand) {
      return switch (_run.expandKind) {
        HeatExpandKind.bimetal => _run.bimetalBend > 0.35
            ? '구리가 더 늘어나 철 쪽으로 휜다. 마법이 아니라 팽창 차이다.'
            : '식을 계산하지 않는다. 잘 늘어나는 금속이 바깥 칸이다.',
        HeatExpandKind.rail => _run.railGap < 0.1
            ? '틈이 거의 맞닿는다. 그래서 미리 자리를 비워 둔다.'
            : '더워지면 레일이 늘어나 틈이 줄어든다.',
        HeatExpandKind.cups =>
          '물은 비열이 커서 온도가 잘 안 변한다. 기름은 같은 불에 빨리 뜨거워진다.',
      };
    }
    return switch (_run.path) {
      HeatPath.conduction =>
        '고체는 자리를 지키고 흔들림만 이웃에게 넘긴다. 손잡이를 나무로 두는 이유다.',
      HeatPath.convection =>
        '공기·물은 덩어리째 움직인다. 온풍기가 방을 데우는 것도 이 길이다.',
      HeatPath.radiation =>
        _run.radiationBalanced
            ? '들어오는 양과 나가는 양이 비슷하다. 온도가 한자리에 머물려 한다.'
            : '맞닿지 않았고 바람이 없어도 옮긴다. 태양이 주고 지구가 내보낸다.',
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
            '실험 · 열',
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
                            Expanded(
                              flex: 6,
                              child: HeatLabScene(run: _run),
                            ),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(
                              flex: 5,
                              child: HeatLabScene(run: _run),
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
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_run.mode == HeatLabMode.paths) ...[
              SegmentedButton<HeatPath>(
                showSelectedIcon: false,
                style: _segStyle(),
                segments: const [
                  ButtonSegment(value: HeatPath.conduction, label: Text('전도')),
                  ButtonSegment(value: HeatPath.convection, label: Text('대류')),
                  ButtonSegment(value: HeatPath.radiation, label: Text('복사')),
                ],
                selected: {_run.path},
                onSelectionChanged: (s) => _setPath(s.first),
              ),
              const SizedBox(height: 12),
              if (_run.path == HeatPath.convection) ...[
                Text(
                  '열원 온도  ${_run.heaterCelsius}℃',
                  style: LabChrome.titleStyle(context),
                ),
                Text(
                  '아래 불꽃의 세기. 멀수록 온도가 낮아진다',
                  style: LabChrome.labelStyle(context),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: LabChrome.teal,
                    inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
                    thumbColor: LabChrome.cream,
                  ),
                  child: Slider(
                    value: _run.heaterPower,
                    min: HeatLabRun.heaterPowerMin,
                    max: HeatLabRun.heaterPowerMax,
                    onChanged: (v) => setState(() => _run.applyHeaterPower(v)),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              if (_run.path == HeatPath.radiation) ...[
                Text(
                  '태양복사에너지  ${_run.solarWm2.round()} W/m²',
                  style: LabChrome.titleStyle(context),
                ),
                Text(
                  '세기를 정한 뒤 가열을 시작한다',
                  style: LabChrome.labelStyle(context),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: LabChrome.teal,
                    inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
                    thumbColor: LabChrome.cream,
                  ),
                  child: Slider(
                    value: _run.solarWm2,
                    min: HeatLabRun.solarMin,
                    max: HeatLabRun.solarMax,
                    onChanged: (v) => setState(() => _run.applySolar(v)),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              ..._pathMeters(),
            ] else ...[
              SegmentedButton<HeatExpandKind>(
                showSelectedIcon: false,
                style: _segStyle(),
                segments: const [
                  ButtonSegment(
                    value: HeatExpandKind.bimetal,
                    label: Text('바이메탈'),
                  ),
                  ButtonSegment(
                    value: HeatExpandKind.rail,
                    label: Text('철길'),
                  ),
                  ButtonSegment(
                    value: HeatExpandKind.cups,
                    label: Text('물·기름'),
                  ),
                ],
                selected: {_run.expandKind},
                onSelectionChanged: (s) => _setExpandKind(s.first),
              ),
              const SizedBox(height: 12),
              ..._expandMeters(),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LabAccentButton(
                    label: _run.heating
                        ? '실험 중'
                        : (_run.path == HeatPath.radiation
                            ? '복사 실험 시작'
                            : '가열 시작'),
                    onPressed: _run.heating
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
            Text(_readout, style: LabChrome.hintStyle(context)),
          ],
        ),
      ),
    );
  }

  List<Widget> _expandMeters() {
    switch (_run.expandKind) {
      case HeatExpandKind.bimetal:
        return [
          _meter('휨', _run.bimetalBend > 0.3 ? '철 쪽으로 휨' : '아직 곧음'),
          _meter('구리', '잘 늘어남'),
          _meter('철', '덜 늘어남'),
        ];
      case HeatExpandKind.rail:
        return [
          _meter('틈', _run.railGap < 0.1 ? '거의 맞닿음' : '여름을 위한 자리'),
          _meter('레일', _run.heating ? '늘어나는 중' : '아직 차가움'),
        ];
      case HeatExpandKind.cups:
        return [
          _meter('물 온도', _feel(_run.waterT)),
          _meter('기름 온도', _feel(_run.oilT)),
        ];
    }
  }

  List<Widget> _pathMeters() {
    switch (_run.path) {
      case HeatPath.conduction:
        return [
          _meter('금속 끝', '${HeatLabRun.celsiusOf(_run.metal.last)}℃'),
          _meter('나무 끝', '${HeatLabRun.celsiusOf(_run.wood.last)}℃'),
          _meter('금속 20cm', '${HeatLabRun.celsiusOf(_run.metal[8])}℃'),
          _meter('나무 20cm', '${HeatLabRun.celsiusOf(_run.wood[8])}℃'),
        ];
      case HeatPath.convection:
        final hot = _run.fluid.where((p) => p.t > 0.35).length;
        return [
          _meter('열원(불꽃)', '${_run.heaterCelsius}℃'),
          _meter(
            '가까이',
            '${HeatLabRun.celsiusOf(_run.convectionFieldAt(0.50, 0.70))}℃',
          ),
          _meter(
            '위쪽',
            '${HeatLabRun.celsiusOf(_run.convectionFieldAt(0.50, 0.42))}℃',
          ),
          _meter(
            '옆',
            '${HeatLabRun.celsiusOf(_run.convectionFieldAt(0.18, 0.70))}℃',
          ),
          _meter('뜨거운 공기', hot > 6 ? '올라가는 중' : '아직 차가움'),
          _meter('순환', _run.heating && hot > 8 ? '자리가 바뀐다' : '대기'),
        ];
      case HeatPath.radiation:
        return [
          _meter('태양복사', '${_run.solarWm2.round()} W/m²'),
          _meter(
            '지구가 받는 양',
            '${_run.heating ? _run.meanSolarAbsorbedWm2.round() : 0} W/m²',
          ),
          _meter('지구복사', '${_run.meanEarthEmittedWm2.round()} W/m²'),
          _meter(
            '열평형',
            _run.radiationBalanced ? '들어오고 나감이 비슷' : '아직 맞추는 중',
          ),
          _meter('적도', '${HeatLabRun.celsiusOf(_run.equatorT)}℃'),
          _meter('중위도', '${HeatLabRun.celsiusOf(_run.midLatitudeT)}℃'),
          _meter('고위도', '${HeatLabRun.celsiusOf(_run.highLatitudeT)}℃'),
        ];
    }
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
          Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
          Text(value, style: LabChrome.titleStyle(context)),
        ],
      ),
    );
  }

  String _feel(double t) {
    if (t > 0.7) return '뜨겁다';
    if (t > 0.35) return '따뜻하다';
    return '아직 미지근';
  }
}
