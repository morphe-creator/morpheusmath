import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';

enum LobbyHollongBlinkFrame { open, half, closed }

/// 1층 로비 호롱 안경 안을 덮는 깜박임 레이어.
///
/// 배경 명판을 다시 구울 때 손실 압축으로 눈 픽셀이 달라질 수 있어,
/// 쉬고 있을 때는 원본에서 자른 뜬 눈([openAsset])을 같은 자리에 올린다.
/// 반쯤/다 감은 프레임은 그 위에 겹친다. 입력은 통과([IgnorePointer]).
class LobbyHollongBlinkLayer extends StatefulWidget {
  const LobbyHollongBlinkLayer({
    super.key,
    required this.painted,
    this.random,
    this.debugWait,
  });

  final Rect painted;

  /// 테스트에서 대기·연속 깜박임 난수를 고정하려고 넣을 수 있다.
  final math.Random? random;

  /// 테스트용. 넣으면 3~6초 대기 대신 이 시간만 기다린다.
  final Duration? debugWait;

  static const Size backgroundSize = Size(1536, 1024);

  /// 배경 픽셀 `Rect.fromLTRB(168, 338, 258, 384)` 를 1536×1024로 나눈 값.
  static const Rect overlayNorm = Rect.fromLTRB(
    0.109375,
    0.330078125,
    0.16796875,
    0.375,
  );

  static const String openAsset = 'assets/image/intro/hollong_eyes_open.webp';
  static const String halfAsset = 'assets/image/intro/hollong_blink_half.webp';
  static const String closedAsset =
      'assets/image/intro/hollong_blink_closed.webp';

  static const Duration minWait = Duration(seconds: 3);
  static const Duration maxWait = Duration(seconds: 6);
  static const Duration halfDuration = Duration(milliseconds: 50);
  static const Duration closedDuration = Duration(milliseconds: 50);
  static const Duration blinkTotal = Duration(milliseconds: 150);
  static const Duration doubleBlinkGap = Duration(milliseconds: 80);
  static const double doubleBlinkChance = 0.22;

  static Rect overlayOn(Rect painted) =>
      mapLobbyCoverRect(painted, overlayNorm);

  @override
  State<LobbyHollongBlinkLayer> createState() => _LobbyHollongBlinkLayerState();
}

class _LobbyHollongBlinkLayerState extends State<LobbyHollongBlinkLayer>
    with WidgetsBindingObserver {
  Timer? _timer;
  late final math.Random _random;
  LobbyHollongBlinkFrame _frame = LobbyHollongBlinkFrame.open;

  @override
  void initState() {
    super.initState();
    _random = widget.random ?? math.Random();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncLoop();
    });
  }

  @override
  void didUpdateWidget(covariant LobbyHollongBlinkLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncLoop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncLoop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimer();
    super.dispose();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  bool get _canAnimate {
    if (!mounted) return false;
    if (MediaQuery.disableAnimationsOf(context)) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life == AppLifecycleState.paused ||
        life == AppLifecycleState.inactive ||
        life == AppLifecycleState.hidden) {
      return false;
    }
    return true;
  }

  void _syncLoop() {
    if (!_canAnimate) {
      _cancelTimer();
      if (_frame != LobbyHollongBlinkFrame.open && mounted) {
        setState(() => _frame = LobbyHollongBlinkFrame.open);
      } else {
        _frame = LobbyHollongBlinkFrame.open;
      }
      return;
    }
    if (_timer == null && _frame == LobbyHollongBlinkFrame.open) {
      _scheduleWait();
    }
  }

  Duration _waitDuration() {
    final forced = widget.debugWait;
    if (forced != null) return forced;
    final span =
        LobbyHollongBlinkLayer.maxWait.inMilliseconds -
        LobbyHollongBlinkLayer.minWait.inMilliseconds;
    final ms =
        LobbyHollongBlinkLayer.minWait.inMilliseconds +
        _random.nextInt(span + 1);
    return Duration(milliseconds: ms);
  }

  void _scheduleWait() {
    _cancelTimer();
    _timer = Timer(_waitDuration(), () {
      if (!_canAnimate) return;
      unawaited(_runBlink());
    });
  }

  Future<void> _runBlink() async {
    final again =
        _random.nextDouble() < LobbyHollongBlinkLayer.doubleBlinkChance;
    await _oneBlink();
    if (!mounted || !_canAnimate) return;
    if (again) {
      await Future<void>.delayed(LobbyHollongBlinkLayer.doubleBlinkGap);
      if (!mounted || !_canAnimate) return;
      await _oneBlink();
    }
    if (!mounted) return;
    if (_canAnimate) {
      _scheduleWait();
    }
  }

  Future<void> _oneBlink() async {
    await _show(
      LobbyHollongBlinkFrame.half,
      LobbyHollongBlinkLayer.halfDuration,
    );
    if (!mounted || !_canAnimate) return;
    await _show(
      LobbyHollongBlinkFrame.closed,
      LobbyHollongBlinkLayer.closedDuration,
    );
    if (!mounted || !_canAnimate) return;
    await _show(
      LobbyHollongBlinkFrame.half,
      LobbyHollongBlinkLayer.halfDuration,
    );
    if (!mounted) return;
    if (mounted) {
      setState(() => _frame = LobbyHollongBlinkFrame.open);
    }
  }

  Future<void> _show(LobbyHollongBlinkFrame frame, Duration hold) async {
    if (!mounted) return;
    setState(() => _frame = frame);
    await Future<void>.delayed(hold);
  }

  @override
  Widget build(BuildContext context) {
    final rect = LobbyHollongBlinkLayer.overlayOn(widget.painted);
    return Positioned.fromRect(
      rect: rect,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: SizedBox(
            key: const ValueKey('lobby-hollong-blink'),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Image(
                  image: AssetImage(LobbyHollongBlinkLayer.openAsset),
                  key: ValueKey('lobby-hollong-blink-open'),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.low,
                  gaplessPlayback: true,
                ),
                if (_frame == LobbyHollongBlinkFrame.half)
                  const Image(
                    image: AssetImage(LobbyHollongBlinkLayer.halfAsset),
                    key: ValueKey('lobby-hollong-blink-half'),
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.low,
                    gaplessPlayback: true,
                  ),
                if (_frame == LobbyHollongBlinkFrame.closed)
                  const Image(
                    image: AssetImage(LobbyHollongBlinkLayer.closedAsset),
                    key: ValueKey('lobby-hollong-blink-closed'),
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.low,
                    gaplessPlayback: true,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
