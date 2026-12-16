import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/boat_buoyancy.dart';
import 'package:morpheusmath/features/science/presentation/widgets/boat_lab_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 부력 실험 — 왼쪽 그림, 오른쪽 조절. 그래프 없음.
class BoatLabScreen extends StatefulWidget {
  const BoatLabScreen({super.key});

  @override
  State<BoatLabScreen> createState() => _BoatLabScreenState();
}

class _BoatLabScreenState extends State<BoatLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  var _cargo = 0;
  var _rho = BoatBuoyancy.rhoMin;
  var _draft = BoatBuoyancy.draftFractionAtRho(0, BoatBuoyancy.rhoMin);
  var _animating = false;
  var _rising = false;
  var _fromDraft = BoatBuoyancy.draftFractionAtRho(0, BoatBuoyancy.rhoMin);
  var _toDraft = BoatBuoyancy.draftFractionAtRho(0, BoatBuoyancy.rhoMin);
  var _elapsed = 0.0;
  var _duration = BoatBuoyancy.settleSeconds;
  var _fxTime = 0.0;
  Duration _lastTick = Duration.zero;

  bool get _settled => !_animating;

  bool get _wrecking => BoatBuoyancy.isWreckAtRho(_cargo, _rho);

  double get _sinkProgress {
    if (!_wrecking) return 0;
    final start = 1.0;
    if (_draft <= start) return 0;
    return ((_draft - start) / (2.08 - start)).clamp(0.0, 1.0);
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.1) return;
    setState(() {
      _fxTime += dt;
      if (_animating) {
        _elapsed += dt;
        final t = (_elapsed / _duration).clamp(0.0, 1.0);
        final eased = _rising ? (1 - (1 - t) * (1 - t)) : (t * t * (3 - 2 * t));
        _draft = _fromDraft + (_toDraft - _fromDraft) * eased;
        if (t >= 1) {
          _draft = _toDraft;
          _animating = false;
        }
      }
    });
  }

  void _settleToward({required bool rising}) {
    _fromDraft = _draft;
    _toDraft = BoatBuoyancy.draftFractionAtRho(_cargo, _rho);
    _duration = BoatBuoyancy.settleDurationAtRho(
      cargoCount: _cargo,
      rho: _rho,
      rising: rising,
    );
    if ((_toDraft - _fromDraft).abs() < 0.002) {
      setState(() {
        _draft = _toDraft;
        _animating = false;
      });
      return;
    }
    setState(() {
      _rising = rising;
      _elapsed = 0;
      _animating = true;
    });
    _lastTick = Duration.zero;
  }

  void _load() {
    if (_animating || _cargo >= BoatBuoyancy.maxCargo) return;
    setState(() => _cargo += 1);
    _settleToward(rising: false);
  }

  void _unload() {
    if (_animating || _cargo <= 0) return;
    setState(() => _cargo -= 1);
    _settleToward(rising: true);
  }

  void _setRho(double value) {
    if (_animating) return;
    final next = BoatBuoyancy.clampRho(value);
    if ((next - _rho).abs() < 0.004) return;
    setState(() => _rho = next);
    final nextDraft = BoatBuoyancy.draftFractionAtRho(_cargo, next);
    _settleToward(rising: nextDraft < _draft);
  }

  void _showAnalysis() {
    final body = BoatBuoyancy.analysisKo(cargoCount: _cargo, rho: _rho);
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A2233),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: LabChrome.teal, width: 1.3),
          ),
          title: const Text(
            '분석',
            style: TextStyle(
              color: LabChrome.cream,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              body,
              style: const TextStyle(
                color: Color(0xFFE8E0D0),
                height: 1.45,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LabChrome.tealFill,
                foregroundColor: LabChrome.creamSoft,
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('닫기'),
            ),
          ],
        );
      },
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final wreck = _wrecking;
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '실험 · 부력',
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
              onPressed: _showAnalysis,
              child: const Text(
                '분석',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(scaledSpacing(context, tablet ? 10 : 6)),
            child: Column(
              children: [
                const _PremiseStrip(),
                SizedBox(height: scaledSpacing(context, 6)),
                Expanded(
                  child: tablet || MediaQuery.sizeOf(context).width >= 560
                      ? Row(
                          children: [
                            Expanded(flex: 6, child: _scene(wreck)),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls(wreck)),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(flex: 5, child: _scene(wreck)),
                            SizedBox(height: scaledSpacing(context, 6)),
                            Expanded(flex: 4, child: _controls(wreck)),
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

  Widget _scene(bool wreck) {
    return BoatLabScene(
      cargoCount: _cargo,
      density: _rho,
      draft: _draft,
      settled: _settled,
      wreck: wreck,
      fxTime: _fxTime,
      sinkProgress: _sinkProgress,
    );
  }

  Widget _controls(bool wreck) {
    final weight = BoatBuoyancy.weightN(_cargo);
    final vol = BoatBuoyancy.displacedVolumeAtRho(_cargo, _rho);
    final buoy = BoatBuoyancy.buoyancyAtRho(_cargo, _rho);
    final left = BoatBuoyancy.remainingDownAtRho(_cargo, _rho);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '물의 밀도  ρ=${_rho.toStringAsFixed(2)}',
                  style: LabChrome.titleStyle(context),
                ),
                Text(
                  '${BoatBuoyancy.densityLabel(_rho)} · 오른쪽일수록 진하다',
                  style: LabChrome.labelStyle(context),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: LabChrome.teal,
                    inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
                    thumbColor: LabChrome.cream,
                  ),
                  child: Slider(
                    value: _rho,
                    min: BoatBuoyancy.rhoMin,
                    max: BoatBuoyancy.rhoMax,
                    onChanged: _animating ? null : _setRho,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '짐 상자 $_cargo / ${BoatBuoyancy.maxCargo}',
                  style: LabChrome.titleStyle(context),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LabFilledButton(
                        label: '짐 올리기',
                        onPressed: (_animating ||
                                _cargo >= BoatBuoyancy.maxCargo)
                            ? null
                            : _load,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LabOutlinedButton(
                        label: '짐 덜기',
                        onPressed: (_animating || _cargo <= 0) ? null : _unload,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _animating
                      ? (_rising
                          ? '배가 천천히 떠오른다'
                          : (wreck ? '배가 물 속으로 가라앉는다' : '배가 천천히 잠긴다'))
                      : (wreck
                          ? '선체가 잠겼는데도 부력이 물중보다 작다. 가라앉는다.'
                          : '뜨고 있다. 부력과 물중이 같다.'),
                  style: TextStyle(
                    color: LabChrome.cream.withValues(alpha: 0.82),
                    height: 1.35,
                    fontSize: scaledFont(context, 13.5),
                  ),
                ),
                if (_settled) ...[
                  const SizedBox(height: 12),
                  _NumRow(
                    label: '물중',
                    value: '${BoatBuoyancy.formatNum(weight)} N',
                  ),
                  _NumRow(
                    label: '밀려난 부피',
                    value: '${BoatBuoyancy.formatNum(vol)} L',
                  ),
                  _NumRow(
                    label: '부력',
                    value: '${BoatBuoyancy.formatNum(buoy)} N',
                  ),
                  _NumRow(
                    label: '남은 힘',
                    value: '${BoatBuoyancy.formatNum(left)} N',
                  ),
                ],
                const SizedBox(height: 10),
                const DensityDropStrip(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PremiseStrip extends StatelessWidget {
  const _PremiseStrip();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LabChrome.navyDeep.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LabChrome.cream.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: scaledSpacing(context, 10),
          vertical: scaledSpacing(context, 6),
        ),
        child: Text(
          BoatBuoyancy.labPremiseKo,
          style: TextStyle(
            color: LabChrome.cream.withValues(alpha: 0.94),
            fontWeight: FontWeight.w700,
            fontSize: scaledFont(context, 13),
            height: 1.3,
          ),
        ),
      ),
    );
  }
}

class _NumRow extends StatelessWidget {
  const _NumRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: LabChrome.labelStyle(context),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: LabChrome.creamSoft,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 14),
            ),
          ),
        ],
      ),
    );
  }
}
