import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/pile_work.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/pile_lab_controls.dart';
import 'package:morpheusmath/features/science/presentation/widgets/pile_lab_graphs.dart';
import 'package:morpheusmath/features/science/presentation/widgets/pile_lab_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/pile_face_popup.dart';

/// 말뚝 한 일 실험 — 조건 / 그래프 / 결과. 자유낙하와 같은 크롬.
class PileLabScreen extends StatefulWidget {
  const PileLabScreen({super.key});

  @override
  State<PileLabScreen> createState() => _PileLabScreenState();
}

class _PileLabScreenState extends State<PileLabScreen>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final TabController _tabs;
  Duration _lastTick = Duration.zero;

  final PileWorkRun _run = PileWorkRun();
  var _running = false;
  var _completed = false;
  var _flashT = 1.0;
  var _eunFlashed = false;
  var _heukFlashed = false;
  bool? _faceEun;
  var _faceHeavy = false;
  var _faceSeq = 0;
  var _brokeAnnounced = false;
  var _slipAnnounced = false;

  bool get _finished => _run.bothDone;

  bool get _canSeeResults => _completed || _finished;

  @override
  void initState() {
    super.initState();
    _run.resetBodies();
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
    if (!_running && _flashT >= 0.7) {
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
        _run.step(dt / PileWork.visualScale);
        if ((_run.eun.driving || _run.eun.done) && !_eunFlashed) {
          _eunFlashed = true;
          _flashT = 0;
        }
        if ((_run.heuk.driving || _run.heuk.done) && !_heukFlashed) {
          _heukFlashed = true;
          _flashT = 0;
        }
        if (!_run.anyMoving) {
          _running = false;
          if (_run.bothDone) {
            _completed = true;
          }
        }
        _queueOutcomeMessages();
      }
    });
    if (!_running && _flashT >= 0.7) {
      _ticker.stop();
      _lastTick = Duration.zero;
    }
  }

  void _applyDraft() {
    if (_running) return;
    _run.resetBodies();
    _completed = false;
    _flashT = 1;
    _eunFlashed = false;
    _heukFlashed = false;
    _brokeAnnounced = false;
    _slipAnnounced = false;
  }

  void _queueOutcomeMessages() {
    if (_run.anyBroken && !_brokeAnnounced) {
      _brokeAnnounced = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showBrokeDialog();
      });
    }
    final slipped = (_run.eun.done &&
            _run.eunOutcome == PileOutcome.unmeasurable) ||
        (_run.heuk.done && _run.heukOutcome == PileOutcome.unmeasurable);
    if (slipped && !_slipAnnounced && !_run.anyBroken) {
      _slipAnnounced = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('측정할 수 없어요.'),
            duration: Duration(seconds: 3),
          ),
        );
      });
    }
  }

  Future<void> _showBrokeDialog() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A2233),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFFFB74D), width: 1.3),
          ),
          title: const Text(
            '기구 파손',
            style: TextStyle(
              color: Color(0xFFFFE082),
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            '기구가 파손되서 선생님한테 혼났어요...',
            style: TextStyle(
              color: Color(0xFFE8E0D0),
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('다시 하기'),
            ),
          ],
        );
      },
    );
    if (mounted) _reset();
  }

  void _kick(void Function() arm) {
    if (_finished) return;
    if (_run.samples.isEmpty || _run.t == 0) {
      _run.resetBodies();
    }
    arm();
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

  void _startBoth() => _kick(_run.startBoth);

  void _startEun() => _kick(_run.startEun);

  void _startHeuk() => _kick(_run.startHeuk);

  void _reset() {
    setState(() {
      _running = false;
      _applyDraft();
      _lastTick = Duration.zero;
    });
    _ticker.stop();
  }

  void _showResults() {
    if (!_canSeeResults) return;
    _tabs.animateTo(2);
  }

  @override
  Widget build(BuildContext context) {
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '말뚝 한 일 실험',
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
        final scene = PileLabScene(run: _run, flashT: _flashT);
        final body = wide
            ? Row(
                children: [
                  Expanded(flex: 6, child: scene),
                  SizedBox(width: scaledSpacing(context, 8)),
                  Expanded(flex: 4, child: tabs),
                ],
              )
            : Column(
                children: [
                  Expanded(flex: 5, child: scene),
                  SizedBox(height: scaledSpacing(context, 4)),
                  Expanded(flex: 5, child: tabs),
                ],
              );
        return Stack(
          fit: StackFit.expand,
          children: [
            body,
            if (_faceEun != null)
              PileFacePopup(
                key: ValueKey('pile-face-$_faceSeq'),
                eun: _faceEun!,
                heavy: _faceHeavy,
                onFinished: () {
                  if (!mounted) return;
                  setState(() => _faceEun = null);
                },
              ),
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
            child: PileLabControls(
              eunHeightM: _run.eunHeightM,
              heukHeightM: _run.heukHeightM,
              eunMassKg: _run.eunMassKg,
              heukMassKg: _run.heukMassKg,
              eunFrictionN: _run.eunFrictionN,
              heukFrictionN: _run.heukFrictionN,
              sharedFriction: _run.sharedFriction,
              running: _running,
              finished: _finished,
              eunDone: _run.eun.done,
              heukDone: _run.heuk.done,
              eunHolding: _run.eun.holding,
              heukHolding: _run.heuk.holding,
              onEunHeight: (v) => setState(() {
                _run.eunHeightM = v.roundToDouble();
                _applyDraft();
              }),
              onHeukHeight: (v) => setState(() {
                _run.heukHeightM = v.roundToDouble();
                _applyDraft();
              }),
              onEunMass: (v) => setState(() {
                _run.eunMassKg = v.roundToDouble();
                _applyDraft();
                if (!_running) {
                  _faceEun = true;
                  _faceHeavy = _run.eunMassKg >= PileWork.strainMassKg;
                  _faceSeq++;
                }
              }),
              onHeukMass: (v) => setState(() {
                _run.heukMassKg = v.roundToDouble();
                _applyDraft();
                if (!_running) {
                  _faceEun = false;
                  _faceHeavy = _run.heukMassKg >= PileWork.strainMassKg;
                  _faceSeq++;
                }
              }),
              onEunFriction: (v) => setState(() {
                _run.eunFrictionN = v.roundToDouble();
                if (_run.sharedFriction) {
                  _run.heukFrictionN = _run.eunFrictionN;
                }
                _applyDraft();
              }),
              onHeukFriction: (v) => setState(() {
                _run.heukFrictionN = v.roundToDouble();
                _applyDraft();
              }),
              onSharedFriction: (v) => setState(() {
                _run.sharedFriction = v;
                if (v) _run.heukFrictionN = _run.eunFrictionN;
                _applyDraft();
              }),
              onStartBoth: _startBoth,
              onStartEun: _startEun,
              onStartHeuk: _startHeuk,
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
          Expanded(child: PileLabGraphPair(run: _run)),
          if (_canSeeResults) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: LabAccentButton(
                label: '결과확인',
                onPressed: _showResults,
              ),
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
          '둘 다 박힌 뒤 그래프 탭의 「결과확인」을 누르면 여기로 옵니다.',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _run.anyBroken
              ? '기구가 파손되서 선생님한테 혼났어요...'
              : ((_run.eunOutcome == PileOutcome.unmeasurable ||
                      _run.heukOutcome == PileOutcome.unmeasurable)
                  ? '측정할 수 없어요.'
                  : '측정 결과'),
          style: LabChrome.titleStyle(context),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('은설 mgh', '${PileWork.formatNumber(_run.eunE0)} J'),
            _chip(
              '은설 충돌 KE',
              '${PileWork.formatNumber(_run.eun.hitKe)} J',
            ),
            _chip(
              '은설 d',
              '${PileWork.formatNumber(_run.eun.depth, maxDecimals: 2)} m',
            ),
            _chip(
              '은설 W=fd',
              '${PileWork.formatNumber(_run.eun.work)} J',
            ),
            _chip('흑설 mgh', '${PileWork.formatNumber(_run.heukE0)} J'),
            _chip(
              '흑설 충돌 KE',
              '${PileWork.formatNumber(_run.heuk.hitKe)} J',
            ),
            _chip(
              '흑설 d',
              '${PileWork.formatNumber(_run.heuk.depth, maxDecimals: 2)} m',
            ),
            _chip(
              '흑설 W=fd',
              '${PileWork.formatNumber(_run.heuk.work)} J',
            ),
            _chip('은설 f', '${PileWork.formatNumber(_run.eunF)} N'),
            _chip('흑설 f', '${PileWork.formatNumber(_run.heukF)} N'),
          ],
        ),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x33FFB74D),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFFB74D)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text(
              '한 일 = 위치에너지가 땅과 한 일. W = f·d = mgh.',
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
          '한 일 = 위치에너지가 땅과 한 일',
          style: TextStyle(
            color: const Color(0xFFFFF59D),
            fontSize: scaledFont(context, 14.5),
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 10),
        _speech(
          '은설',
          '떨어질 때 PE가 KE로 가고, 말뚝을 박으면 그 KE가 한 일이 돼요. d = mgh / f.',
          soft: true,
        ),
        const SizedBox(height: 6),
        _speech(
          '흑설',
          '무거운 쪽이, 또는 높은 쪽이, 같은 땅에서 더 깊이 박혀. W는 결국 처음 PE와 같아요.',
          soft: false,
        ),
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
              style: TextStyle(
                color: soft ? const Color(0xFF80CBC4) : const Color(0xFFFFB74D),
                fontSize: scaledFont(context, 13),
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              line,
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
