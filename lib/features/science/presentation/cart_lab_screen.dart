import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/data/cart_practice_items.dart';
import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/cart_concept_pane.dart';
import 'package:morpheusmath/features/science/presentation/widgets/cart_lab_controls.dart';
import 'package:morpheusmath/features/science/presentation/widgets/cart_practice_pane.dart';
import 'package:morpheusmath/features/science/presentation/widgets/kinematics_graphs.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/road_world_canvas.dart';

/// 등가속 · 가로수 — 개념 / 실험 / 연습 한 화면.
class CartLabScreen extends ConsumerStatefulWidget {
  const CartLabScreen({super.key, this.initialPane = CartLabPane.experiment});

  final CartLabPane initialPane;

  @override
  ConsumerState<CartLabScreen> createState() => _CartLabScreenState();
}

class _CartLabScreenState extends ConsumerState<CartLabScreen>
    with TickerProviderStateMixin {
  void _playAnswerSound(bool correct) {
    final effectsEnabled = ref.read(soundEffectsEnabledProvider);
    if (!effectsEnabled) return;
    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      unawaited(sound.playCorrect());
    } else {
      unawaited(sound.playWrong());
    }
  }

  late CartLabPane _pane;
  late final Ticker _ticker;
  late final TabController _tabs;
  Duration _lastTick = Duration.zero;

  double _forceN = CartKinematics.defaultForceN;
  double _massKg = CartKinematics.defaultMassKg;
  double _frictionN = CartKinematics.defaultFrictionN;
  double _initialVelocity = CartKinematics.defaultInitialVelocity;
  double _durationS = CartKinematics.defaultDurationS;
  double _timeS = 0;
  var _running = false;
  var _completedRun = false;
  var _explainPage = 0;
  var _practiceIndex = 0;
  int? _practiceSelected;
  var _practiceAnswered = false;

  double get _a => CartKinematics.acceleration(
    forceN: _forceN,
    massKg: _massKg,
    frictionN: _frictionN,
  );

  double get _v => CartKinematics.velocity(
    acceleration: _a,
    timeS: _timeS,
    initialVelocity: _initialVelocity,
  );

  double get _x => CartKinematics.position(
    acceleration: _a,
    timeS: _timeS,
    initialVelocity: _initialVelocity,
  );

  double get _vAvg => CartKinematics.averageSpeed(
    positionM: _x,
    timeS: _timeS,
    initialVelocity: _initialVelocity,
  );

  bool get _finished => _timeS >= _durationS - 1e-6;

  bool get _canSeeResults => _completedRun || _finished;

  @override
  void initState() {
    super.initState();
    _pane = widget.initialPane;
    _ticker = createTicker(_onTick);
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (!_running) {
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
      _timeS = (_timeS + dt).clamp(0, _durationS);
      if (_finished) {
        _running = false;
        _completedRun = true;
        _ticker.stop();
      }
    });
  }

  void _pauseFromSlider() {
    if (!_running) return;
    _running = false;
    _ticker.stop();
    _lastTick = Duration.zero;
  }

  void _onForce(double v) {
    setState(() {
      _pauseFromSlider();
      _forceN = v.roundToDouble().clamp(
        CartKinematics.minForceN,
        CartKinematics.maxForceN,
      );
      _frictionN = CartKinematics.clampFriction(
        forceN: _forceN,
        frictionN: _frictionN,
      );
    });
  }

  void _onMass(double v) {
    setState(() {
      _pauseFromSlider();
      _massKg = v.roundToDouble().clamp(1, 6);
    });
  }

  void _onFriction(double v) {
    setState(() {
      _pauseFromSlider();
      _frictionN = CartKinematics.clampFriction(
        forceN: _forceN,
        frictionN: v.roundToDouble(),
      );
    });
  }

  void _onInitialVelocity(double v) {
    setState(() {
      _pauseFromSlider();
      _initialVelocity = v.roundToDouble().clamp(0, 8);
    });
  }

  void _onDuration(double v) {
    setState(() {
      _pauseFromSlider();
      _durationS = v.roundToDouble().clamp(
        CartKinematics.minDurationS,
        CartKinematics.maxDurationS,
      );
      if (_timeS > _durationS) {
        _timeS = _durationS;
      }
      if (_finished) {
        _completedRun = true;
      }
    });
  }

  void _start() {
    if (_finished) return;
    setState(() {
      _running = true;
      _completedRun = false;
      _lastTick = Duration.zero;
    });
    if (!_ticker.isActive) _ticker.start();
    if (_tabs.index != 1) {
      _tabs.animateTo(1);
    }
  }

  void _pause() {
    setState(() {
      _running = false;
      _lastTick = Duration.zero;
    });
    _ticker.stop();
  }

  void _reset() {
    setState(() {
      _running = false;
      _timeS = 0;
      _completedRun = false;
      _lastTick = Duration.zero;
    });
    _ticker.stop();
  }

  void _showResults() {
    if (!_canSeeResults) return;
    _tabs.animateTo(2);
  }

  void _goPane(CartLabPane pane) {
    setState(() => _pane = pane);
  }

  @override
  Widget build(BuildContext context) {
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final title = switch (_pane) {
      CartLabPane.concept => '등가속 · 가로수 · 개념',
      CartLabPane.experiment => '등가속 · 가로수 · 실험',
      CartLabPane.practice => '등가속 · 가로수 · 연습',
    };

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            title,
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
            child: switch (_pane) {
              CartLabPane.concept => _conceptPane(),
              CartLabPane.practice => _practicePane(),
              CartLabPane.experiment => _experimentWorkspace(forceWide: tablet),
            },
          ),
        ),
      ),
    );
  }

  Widget _canvas() {
    return RoadWorldCanvas(
      cameraX: _x,
      velocity: _v,
      timeS: _timeS,
      acceleration: _a,
    );
  }

  /// 태블릿/넓은 화면: 왼쪽 도로, 오른쪽 탭. 휴대폰: 위 도로, 아래 탭.
  Widget _experimentWorkspace({bool forceWide = false}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = forceWide || constraints.maxWidth >= 560;
        final tabs = _experimentTabs();
        if (wide) {
          return Row(
            children: [
              Expanded(flex: 6, child: _canvas()),
              SizedBox(width: scaledSpacing(context, 8)),
              Expanded(flex: 4, child: tabs),
            ],
          );
        }
        return Column(
          children: [
            Expanded(flex: 5, child: _canvas()),
            SizedBox(height: scaledSpacing(context, 4)),
            Expanded(flex: 5, child: tabs),
          ],
        );
      },
    );
  }

  Widget _experimentTabs() {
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
              children: [_conditionTab(), _graphTab(), _resultTab()],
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
            child: CartLabControls(
              forceN: _forceN,
              massKg: _massKg,
              frictionN: _frictionN,
              initialVelocity: _initialVelocity,
              durationS: _durationS,
              running: _running,
              finished: _finished,
              onForce: _onForce,
              onMass: _onMass,
              onFriction: _onFriction,
              onInitialVelocity: _onInitialVelocity,
              onDuration: _onDuration,
              onStart: _start,
              onPause: _pause,
              onReset: _reset,
            ),
          ),
        );
      },
    );
  }

  Widget _graphTab() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Column(
        children: [
          Expanded(
            child: KinematicsGraphPair(
              acceleration: _a,
              timeS: _timeS,
              maxTimeS: _durationS,
              initialVelocity: _initialVelocity,
              enlarge: true,
              vertical: true,
              finished: _canSeeResults,
            ),
          ),
          if (_canSeeResults) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: LabAccentButton(label: '결과확인', onPressed: _showResults),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultTab() {
    if (!_canSeeResults) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          '달리기를 끝낸 뒤 그래프 탭의 「결과확인」을 누르면 여기로 옵니다.',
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
    final t = CartKinematics.formatNumber(_timeS);
    final vAvg = CartKinematics.formatNumber(_vAvg);
    final a = CartKinematics.formatNumber(_a);
    final x = CartKinematics.formatNumber(_x);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('측정 결과', style: LabChrome.titleStyle(context)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _ResultChip(label: '시간', value: '$t s'),
            _ResultChip(label: '평균속도', value: '$vAvg m/s'),
            _ResultChip(label: '가속도', value: '$a m/s²'),
            _ResultChip(label: '거리', value: '$x m'),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: LabOutlinedButton(
            label: '예측 문제',
            expanded: false,
            onPressed: () => _goPane(CartLabPane.practice),
          ),
        ),
      ],
    );
  }

  Widget _conceptPane() {
    return CartConceptPane(
      forceN: _forceN,
      massKg: _massKg,
      frictionN: _frictionN,
      acceleration: _a,
      initialVelocity: _initialVelocity,
      pageIndex: _explainPage,
      onPageChanged: (i) => setState(() => _explainPage = i),
    );
  }

  Widget _practicePane() {
    final items = CartPracticeItems.all;
    return CartPracticePane(
      itemIndex: _practiceIndex,
      selected: _practiceSelected,
      answered: _practiceAnswered,
      onSelect: (i) {
        setState(() {
          if (_practiceAnswered) return;
          _practiceSelected = i;
        });
      },
      onPrev: () {
        setState(() {
          _practiceIndex = (_practiceIndex - 1).clamp(0, items.length - 1);
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
      onNext: () {
        setState(() {
          if (!_practiceAnswered) {
            _practiceAnswered = true;
            if (items.isNotEmpty) {
              final item = items[_practiceIndex.clamp(0, items.length - 1)];
              _playAnswerSound(_practiceSelected == item.correctIndex);
            }
            return;
          }
          if (_practiceIndex >= items.length - 1) {
            _practiceIndex = 0;
          } else {
            _practiceIndex += 1;
          }
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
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
              style: TextStyle(
                color: LabChrome.cream.withValues(alpha: 0.72),
                fontSize: scaledFont(context, 13),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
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
}
