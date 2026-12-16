/// 대전 화면(16:9 가로). 왼쪽: 내 함정 예고 바 + 큰 내 보드 + 손패 트레이,
/// 가운데: 남은 시간·점수·스킬 자리, 오른쪽: 상대 보드·예고·콤보 요약과 함정 기록.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_horong_progress.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_friend_invite.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_board_fx.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_result_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';

/// 화면 크기에 맞춘 대전 화면 배치 값(테스트에서도 쓴다).
class PvpBattleLayout {
  PvpBattleLayout._(
    this.width,
    this.height,
    this.queueH,
    this.boardSide,
    this.trayW,
    this.centerW,
    this.rightW,
  );

  factory PvpBattleLayout.of(double w, double h) {
    const gap = PvpBattleLayout.gap;
    final queueH = (h * 0.05).clamp(22.0, 34.0);
    final centerW = (w * 0.14).clamp(118.0, 190.0);
    // 내 보드는 화면 높이를 거의 다 쓴다(가로는 최대 52%).
    var board = math.min(h - queueH - 6, w * 0.52);
    double tray(double b) => (b * 0.2).clamp(72.0, 140.0);
    double right(double b) => w - (b + 6 + tray(b)) - centerW - 2 * gap;
    while (right(board) < 150 && board > 120) {
      board -= 4;
    }
    return PvpBattleLayout._(
      w,
      h,
      queueH,
      board,
      tray(board),
      centerW,
      right(board),
    );
  }

  static const double gap = 8;
  final double width;
  final double height;
  final double queueH;
  final double boardSide;
  final double trayW;
  final double centerW;
  final double rightW;

  double get cell => boardSide / PvpRules.boardSize;
  double get miniSide => math.min(rightW - 4, height * 0.5);
}

/// 「호롱이와 대결」 [level] 한 판을 연다. [replace]면 지금 화면(결과 화면)을 바꿔 끼운다.
Future<void> startPvpHorongBattle(
  BuildContext context, {
  required PvpMatchSettings settings,
  required String myName,
  required PvpHorongLevel level,
  bool replace = false,
}) async {
  final setup = await createPvpPracticeMatch(
    settings: settings.copyWith(mode: PvpMatchMode.practiceAi),
    myName: myName,
    horongLevel: level,
  );
  if (!context.mounted) return;
  final route = MaterialPageRoute<void>(
    builder: (_) => LoungePvpBattleScreen(
      controller: setup.controller,
      ai: setup.ai,
      aiInterval: setup.aiInterval,
    ),
  );
  final nav = Navigator.of(context);
  if (replace) {
    await nav.pushReplacement(route);
  } else {
    await nav.push(route);
  }
}

class LoungePvpBattleScreen extends ConsumerStatefulWidget {
  const LoungePvpBattleScreen({
    super.key,
    required this.controller,
    this.ai,
    this.countdown = true,
    this.tickInterval = const Duration(milliseconds: 250),
    this.aiInterval = const Duration(milliseconds: 1500),
    this.autoResult = true,
    this.disposeControllers = true,
    this.onFinished,
    this.previewEffectAlways = false,
  });

  final PvpMatchController controller;

  /// 「호롱이와 대결」이면 상대 AI(같은 인메모리 서버에 붙어 있다).
  /// [PvpAiOpponent.horongLevel]이 있으면 끝날 때 단계 진행도·최초 보상을 기록한다.
  final PvpAiOpponent? ai;
  final bool countdown;
  final Duration tickInterval;
  final Duration aiInterval;

  /// 끝나면 결과 화면으로 바꿀지(토너먼트는 [onFinished]로 돌려받는다).
  final bool autoResult;
  final bool disposeControllers;
  final void Function(PvpMatchSummary summary)? onFinished;

  /// 미리보기용: 마지막 공격 연출을 시간과 상관없이 보여 준다.
  final bool previewEffectAlways;

  @override
  ConsumerState<LoungePvpBattleScreen> createState() =>
      _LoungePvpBattleScreenState();
}

class _LoungePvpBattleScreenState extends ConsumerState<LoungePvpBattleScreen> {
  PvpMatchController get c => widget.controller;
  Timer? _timer;
  int _countdownMs = 0;
  Duration _aiAcc = Duration.zero;
  int? _selected;
  int? _hoverIndex;
  LoungeBlockPos? _hover;
  final _fxKey = GlobalKey<PvpBoardFxLayerState>();
  final _hidden = ValueNotifier<Set<LoungeBlockPos>>(<LoungeBlockPos>{});
  int _shakeToken = 0;
  double _shakeIntensity = 0;
  Duration _shakeDelay = Duration.zero;
  bool _resultShown = false;
  DialogRoute<void>? _historyRoute;
  final _boardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // 대전 플레이 중에는 친구 초대 팝업을 띄우지 않는다(호롱이 대전·친구 대전·일반전 모두).
    PvpBattlePresence.enter();
    _countdownMs = widget.countdown ? PvpRules.countdownSeconds * 1000 : 0;
    c.addListener(_onChange);
    unawaited(c.start());
    final ai = widget.ai;
    if (ai != null) unawaited(ai.controller.start());
    _timer = Timer.periodic(widget.tickInterval, (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    PvpBattlePresence.leave();
    c.removeListener(_onChange);
    _hidden.dispose();
    if (widget.disposeControllers) {
      c.dispose();
      widget.ai?.controller.dispose();
    }
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    setState(() {});
    if (c.finished && !_resultShown) {
      _resultShown = true;
      _timer?.cancel();
      // A history dialog must not be replaced instead of the battle route.
      final history = _historyRoute;
      if (history != null && history.isActive) {
        history.navigator?.removeRoute(history);
      }
      final summary = c.summary();
      widget.onFinished?.call(summary);
      final horong = widget.ai?.horongLevel;
      // 결과 화면으로 넘어가기 전에(나가더라도) 바로 기록한다. 보상은 단계마다 1회만.
      final Future<PvpHorongMatchRecord?> record = horong == null
          ? Future.value(null)
          : ref
                .read(pvpHorongProgressProvider.notifier)
                .recordMatch(
                  level: horong.level,
                  won: summary.outcome == PvpOutcome.win,
                  score: summary.me.score,
                )
                .then<PvpHorongMatchRecord?>((r) => r)
                .catchError((Object e) {
                  debugPrint('horong progress record skipped: $e');
                  return null;
                });
      if (widget.autoResult) {
        Future.delayed(const Duration(milliseconds: 700), () async {
          final rec = await record;
          if (!mounted) return;
          unawaited(
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => LoungePvpResultScreen(
                  summary: summary,
                  horongLevel: horong,
                  horongRecord: rec,
                ),
              ),
            ),
          );
        });
      }
    }
  }

  void _tick() {
    if (!mounted || c.finished) return;
    if (_countdownMs > 0) {
      setState(() => _countdownMs -= widget.tickInterval.inMilliseconds);
      return;
    }
    c.tick(widget.tickInterval);
    final ai = widget.ai;
    if (ai != null && !ai.controller.finished) {
      ai.controller.tick(widget.tickInterval);
      _aiAcc += widget.tickInterval;
      if (_aiAcc >= widget.aiInterval) {
        // 남은 시간을 넘겨 250ms 틱에 안 맞는 간격(예: 1.1초)도 평균 속도가 맞게 한다.
        _aiAcc -= widget.aiInterval;
        unawaited(ai.step());
      }
    }
  }

  bool get _locked => _countdownMs > 0 || c.finished;

  Future<void> _place(int index, int x, int y) async {
    if (_locked) return;
    final r = await c.place(index, x, y);
    if (!mounted || r == null) return;
    // 개인모드와 같은 연출·소리·진동: 파편·충격파·떠오르는 글자·함정 낙하 + 흔들림.
    final plan = _fxKey.currentState?.play(r);
    final clearedCount = r.steps.fold<int>(0, (a, s) => a + s.cleared.length);
    if (r.steps.isNotEmpty && (r.steps.last.combo >= 2 || clearedCount >= 8)) {
      unawaited(HapticFeedback.mediumImpact());
    } else {
      unawaited(HapticFeedback.lightImpact());
    }
    if (plan != null) {
      for (final (snd, delay) in plan.sounds) {
        playLoungeBlockSound(ref, snd, delay: delay);
      }
    }
    setState(() {
      _selected = null;
      if (plan != null && plan.shake > 0) {
        _shakeToken++;
        _shakeIntensity = plan.shake;
        _shakeDelay = plan.shakeDelay;
      }
    });
  }

  void _tapCell(int x, int y) {
    final i = _selected;
    if (i == null || _locked) return;
    final p = c.board.hand[i];
    final ax = (x - (p.width - 1) ~/ 2).clamp(0, PvpRules.boardSize - p.width);
    final ay = (y - (p.height - 1) ~/ 2).clamp(
      0,
      PvpRules.boardSize - p.height,
    );
    unawaited(_place(i, ax, ay));
  }

  LoungeBlockPos? _cellFromGlobal(Offset topLeft) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(topLeft);
    final cell = box.size.width / PvpRules.boardSize;
    return LoungeBlockPos((local.dx / cell).round(), (local.dy / cell).round());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PvpPalette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: LayoutBuilder(
            builder: (context, box) {
              final l = PvpBattleLayout.of(box.maxWidth, box.maxHeight);
              return Stack(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _myArea(l),
                      const SizedBox(width: PvpBattleLayout.gap),
                      SizedBox(
                        width: l.centerW,
                        height: l.height,
                        child: _center(l),
                      ),
                      const SizedBox(width: PvpBattleLayout.gap),
                      SizedBox(
                        width: l.rightW,
                        height: l.height,
                        child: _rival(l),
                      ),
                    ],
                  ),
                  if (_countdownMs > 0) _countdownOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------- 왼쪽: 내 보드 ----------

  Widget _myArea(PvpBattleLayout l) {
    final b = c.board;
    final incoming = c.lastIncoming;
    final freshIncoming =
        incoming != null &&
        (c.elapsed - incoming.at) < const Duration(seconds: 2);
    return SizedBox(
      key: const ValueKey('pvp-my-area'),
      width: l.boardSide + 6 + l.trayW,
      height: l.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: l.boardSide,
            child: Column(
              children: [
                PvpTrapQueueBar(
                  key: const ValueKey('pvp-my-trap-queue'),
                  tiles: b.pendingTiles,
                  total: b.pendingTraps,
                  height: l.queueH,
                  label: '받을 함정',
                  highlight: freshIncoming,
                ),
                const SizedBox(height: 6),
                _myBoard(l),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: l.trayW,
            height: l.queueH + 6 + l.boardSide,
            child: _tray(l),
          ),
        ],
      ),
    );
  }

  Widget _myBoard(PvpBattleLayout l) {
    final b = c.board;
    final ghost = <LoungeBlockPos, int>{};
    var ghostOk = true;
    final hi = _hoverIndex;
    final hv = _hover;
    if (hi != null && hv != null && hi < b.hand.length) {
      final p = b.hand[hi];
      ghostOk = b.canPlace(p, hv.x, hv.y);
      for (var i = 0; i < p.cells.length; i++) {
        final pos = LoungeBlockPos(hv.x + p.cells[i].x, hv.y + p.cells[i].y);
        if (pos.x >= 0 &&
            pos.y >= 0 &&
            pos.x < PvpRules.boardSize &&
            pos.y < PvpRules.boardSize) {
          ghost[pos] = p.colors[i];
        }
      }
    }
    return LoungeShake(
      token: _shakeToken,
      intensity: _shakeIntensity,
      delay: _shakeDelay,
      child: _myBoardTarget(l, b, ghost, ghostOk),
    );
  }

  Widget _myBoardTarget(
    PvpBattleLayout l,
    LoungePvpBoard b,
    Map<LoungeBlockPos, int> ghost,
    bool ghostOk,
  ) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => !_locked,
      onMove: (d) {
        final pos = _cellFromGlobal(d.offset);
        if (pos != _hover || d.data != _hoverIndex) {
          setState(() {
            _hover = pos;
            _hoverIndex = d.data;
          });
        }
      },
      onLeave: (_) => setState(() {
        _hover = null;
        _hoverIndex = null;
      }),
      onAcceptWithDetails: (d) {
        final pos = _cellFromGlobal(d.offset);
        setState(() {
          _hover = null;
          _hoverIndex = null;
        });
        if (pos != null) unawaited(_place(d.data, pos.x, pos.y));
      },
      builder: (context, cand, rej) => GestureDetector(
        key: const ValueKey('pvp-my-board'),
        onTapUp: (d) => _tapCell(
          (d.localPosition.dx / l.cell).floor().clamp(
            0,
            PvpRules.boardSize - 1,
          ),
          (d.localPosition.dy / l.cell).floor().clamp(
            0,
            PvpRules.boardSize - 1,
          ),
        ),
        child: Stack(
          children: [
            ValueListenableBuilder<Set<LoungeBlockPos>>(
              valueListenable: _hidden,
              builder: (context, hidden, _) => CustomPaint(
                key: _boardKey,
                size: Size.square(l.boardSide),
                painter: PvpBoardPainter(
                  board: b.boardSnapshot,
                  lanterns: [
                    for (var y = 0; y < PvpRules.boardSize; y++)
                      [
                        for (var x = 0; x < PvpRules.boardSize; x++)
                          b.lanternAt(x, y),
                      ],
                  ],
                  ghost: ghost,
                  ghostOk: ghostOk,
                  hidden: hidden,
                ),
              ),
            ),
            Positioned.fill(
              child: PvpBoardFxLayer(
                key: _fxKey,
                cell: l.cell,
                hidden: _hidden,
              ),
            ),
            if (b.ko)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  alignment: Alignment.center,
                  child: PvpFitText(
                    'K.O.',
                    alignment: Alignment.center,
                    style: TextStyle(
                      color: PvpPalette.warn,
                      fontSize: l.boardSide * 0.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tray(PvpBattleLayout l) {
    final b = c.board;
    return Column(
      key: const ValueKey('pvp-tray'),
      children: [
        for (var i = 0; i < b.hand.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          Expanded(child: _traySlot(l, i)),
        ],
      ],
    );
  }

  Widget _traySlot(PvpBattleLayout l, int i) {
    final piece = c.board.hand[i];
    final selected = _selected == i;
    return LayoutBuilder(
      builder: (context, box) {
        final cell = math.min(box.maxWidth, box.maxHeight) / 3.2;
        final slot = Container(
          decoration: BoxDecoration(
            color: selected ? PvpPalette.panelSoft : PvpPalette.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? PvpPalette.accent : PvpPalette.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: PvpPiecePainter(piece, cell: cell)),
              ),
              Positioned(
                right: 2,
                top: 2,
                child: GestureDetector(
                  key: ValueKey('pvp-rotate-$i'),
                  onTap: () => c.rotate(i),
                  child: Icon(
                    Icons.rotate_right_rounded,
                    size: math.max(14, cell * 0.8),
                    color: PvpPalette.soft,
                  ),
                ),
              ),
            ],
          ),
        );
        final fw = piece.width * l.cell;
        final fh = piece.height * l.cell;
        return GestureDetector(
          key: ValueKey('pvp-hand-$i'),
          onTap: () {
            if (_locked) return;
            if (_selected == i) {
              c.rotate(i);
            } else {
              setState(() => _selected = i);
            }
          },
          child: Draggable<int>(
            data: i,
            maxSimultaneousDrags: _locked ? 0 : 1,
            dragAnchorStrategy: (d, ctx, pos) => Offset(fw / 2, fh / 2),
            feedback: IgnorePointer(
              child: CustomPaint(
                size: Size(fw, fh),
                painter: PvpPiecePainter(piece, cell: l.cell, alpha: 0.85),
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.35, child: slot),
            child: slot,
          ),
        );
      },
    );
  }

  // ---------- 가운데: 시간·점수·스킬 자리 ----------

  Widget _center(PvpBattleLayout l) {
    final b = c.board;
    final s = c.settings;
    final low = c.remaining < const Duration(seconds: 30);
    final my = b.score;
    final op = c.opponentScore;
    final ratio = (my + op) == 0 ? 0.5 : my / (my + op);
    // 가운데 열은 200px 폭 설계 캔버스를 열 높이 비율에 맞춰 만들고 통째로 맞춘다(여백 없이 꽉 채움).
    const w = 200.0;
    final designH = math.max(470.0, w * l.height / l.centerW);
    final content = SizedBox(
      width: w,
      height: designH,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: PvpPanel(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              border: low ? PvpPalette.warn : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const PvpFitText(
                    '남은 시간',
                    alignment: Alignment.center,
                    style: TextStyle(
                      color: PvpPalette.soft,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  PvpFitText(
                    pvpClock(c.remaining),
                    key: const ValueKey('pvp-timer'),
                    alignment: Alignment.center,
                    style: TextStyle(
                      color: low ? PvpPalette.warn : PvpPalette.ink,
                      fontSize: 58,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  PvpFitText(
                    '${s.timeLimit.label} 경기',
                    alignment: Alignment.center,
                    style: const TextStyle(
                      color: PvpPalette.soft,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PvpBadge(
                  s.mode.label,
                  key: const ValueKey('pvp-badge-mode'),
                  color: s.mode == PvpMatchMode.ranked
                      ? PvpPalette.accent
                      : PvpPalette.me,
                  fontSize: 12,
                ),
                const SizedBox(width: 4),
                PvpBadge(
                  s.colors.label,
                  key: const ValueKey('pvp-badge-colors'),
                  color: const Color(0xFF8FD3FF),
                  fontSize: 12,
                ),
                const SizedBox(width: 4),
                PvpBadge(b.stats.label, color: PvpPalette.soft, fontSize: 12),
              ],
            ),
          ),
          const SizedBox(height: 6),
          PvpPanel(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _scoreRow(
                  c.myName,
                  my,
                  PvpPalette.me,
                  const ValueKey('pvp-score-me'),
                ),
                const SizedBox(height: 2),
                _scoreRow(
                  c.opponentName,
                  op,
                  PvpPalette.rival,
                  const ValueKey('pvp-score-rival'),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    height: 8,
                    child: Row(
                      children: [
                        Expanded(
                          flex: math.max(1, (ratio * 1000).round()),
                          child: Container(color: PvpPalette.me),
                        ),
                        Expanded(
                          flex: math.max(1, ((1 - ratio) * 1000).round()),
                          child: Container(color: PvpPalette.rival),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(flex: 4, child: _skillPanel()),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('pvp-shuffle'),
                  onPressed: b.shufflesLeft > 0 && !_locked
                      ? () => c.shuffle()
                      : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PvpPalette.ink,
                    side: const BorderSide(color: PvpPalette.line),
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: PvpFitText(
                    '손패 바꾸기 ${b.shufflesLeft}',
                    alignment: Alignment.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const PvpSoundToggles(size: 18),
            ],
          ),
          TextButton(
            key: const ValueKey('pvp-forfeit'),
            onPressed: c.finished ? null : () => c.forfeit(),
            style: TextButton.styleFrom(
              foregroundColor: PvpPalette.soft,
              visualDensity: VisualDensity.compact,
            ),
            child: const PvpFitText(
              '그만하기(기권)',
              alignment: Alignment.center,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
    return FittedBox(
      fit: BoxFit.contain,
      alignment: Alignment.topCenter,
      child: content,
    );
  }

  Widget _scoreRow(String name, int score, Color color, Key key) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: PvpFitText(
          name,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
      PvpFitText(
        _fmt(score),
        key: key,
        alignment: Alignment.centerRight,
        style: const TextStyle(
          color: PvpPalette.ink,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      ),
    ],
  );

  Widget _skillPanel() {
    final equipped = ref.watch(loungeSkillControllerProvider).equippedSkills;
    // PvP rules do not yet support charging/casting solo-mode skills.
    // Show the current loadout without presenting a working control.
    return PvpPanel(
      key: const ValueKey('pvp-skill-panel'),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PvpFitText(
            '스킬 게이지',
            alignment: Alignment.center,
            style: TextStyle(
              color: PvpPalette.ink,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          const PvpFitText(
            '대전 스킬 준비 중',
            alignment: Alignment.center,
            style: TextStyle(color: PvpPalette.soft, fontSize: 11),
          ),
          const SizedBox(height: 5),
          Row(
            key: const ValueKey('pvp-skill-gauge'),
            children: [
              for (var i = 0; i < LoungeSkillRules.maxStage; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Expanded(
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: PvpPalette.boardBg,
                      border: Border.all(color: PvpPalette.line),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 7),
          Flexible(
            child: Row(
              children: [
                for (var i = 0; i < LoungeSkillRules.maxEquipped; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: _skillSlot(
                      i,
                      i < equipped.length ? equipped[i] : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillSlot(int index, LoungeEquippedSkill? skill) {
    final label = skill == null ? '빈 슬롯' : skill.kind.title;
    final tone = skill == null
        ? PvpPalette.soft
        : LoungeSkillVisuals.colorOf(skill.kind);
    return Semantics(
      enabled: false,
      label: '스킬 ${index + 1}: $label, 대전에서 사용 불가',
      excludeSemantics: true,
      child: Container(
        key: ValueKey('pvp-skill-slot-$index'),
        decoration: BoxDecoration(
          color: PvpPalette.boardBg,
          border: Border.all(color: tone.withValues(alpha: 0.36)),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                skill == null
                    ? Icons.lock_outline_rounded
                    : LoungeSkillVisuals.iconOf(skill.kind),
                color: tone.withValues(alpha: 0.72),
                size: 20,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: PvpPalette.soft,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _comboStatus() {
    final b = c.board;
    final active = b.combo > 0;
    return PvpPanel(
      key: const ValueKey('pvp-combo-gauge'),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      border: active ? PvpPalette.attack : null,
      child: Row(
        children: [
          Expanded(
            child: PvpFitText(
              active ? '${b.combo} COMBO' : '콤보 대기',
              key: const ValueKey('pvp-combo-label'),
              style: TextStyle(
                color: active ? PvpPalette.attack : PvpPalette.soft,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (active && b.chainAttack > 0) ...[
            const SizedBox(width: 4),
            Expanded(
              child: PvpFitText(
                '함정 ${b.chainAttack}개 예고',
                alignment: Alignment.centerRight,
                style: const TextStyle(color: PvpPalette.ink, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _attackFlash() {
    final e = c.lastSent;
    final show =
        e != null &&
        (widget.previewEffectAlways ||
            (c.elapsed - e.at) < const Duration(seconds: 2));
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        child: !show
            ? const SizedBox.shrink()
            : PvpPanel(
                key: ObjectKey(e),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                border: PvpPalette.attack,
                child: Semantics(
                  liveRegion: true,
                  child: PvpFitText(
                    [
                      if (e.offset > 0) '상쇄 ${e.offset}',
                      if (e.count > 0) '전송 ${e.count}',
                    ].join(' · '),
                    key: const ValueKey('pvp-attack-banner'),
                    alignment: Alignment.center,
                    style: const TextStyle(
                      color: PvpPalette.attack,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  // ---------- 오른쪽: 상대 실시간 ----------

  Widget _rival(PvpBattleLayout l) {
    final o = c.opponent;
    final board =
        o?.board ?? PvpBoardSnapshot.decodeBoard(PvpBoardSnapshot.emptyCells);
    final alive = o?.alive ?? true;
    final small = l.height < 420;
    return Column(
      key: const ValueKey('pvp-rival-area'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: small ? 22 : 28,
          child: Row(
            children: [
              Icon(
                Icons.person_rounded,
                color: PvpPalette.rival,
                size: small ? 16 : 20,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: PvpFitText(
                  c.opponentName,
                  style: const TextStyle(
                    color: PvpPalette.rival,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              PvpBadge(
                o == null ? '연결 중' : (alive ? '실시간' : 'K.O.'),
                key: const ValueKey('pvp-rival-status'),
                color: alive ? PvpPalette.me : PvpPalette.warn,
                fontSize: small ? 10 : 12,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: CustomPaint(
            key: const ValueKey('pvp-rival-mini-board'),
            size: Size.square(l.miniSide),
            painter: PvpBoardPainter(board: board, dim: !alive),
          ),
        ),
        const SizedBox(height: 4),
        PvpTrapQueueBar(
          key: const ValueKey('pvp-rival-trap-queue'),
          tiles: o?.pendingPreview ?? const [],
          total: o?.pendingTraps ?? 0,
          height: small ? 20 : 26,
          label: '상대 예고',
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: small ? 18 : 22,
          child: PvpFitText(
            '점수 ${_fmt(o?.score ?? 0)} · ${o?.combo ?? 0}콤보 · 최대 ${o?.maxCombo ?? 0} · 보낸 함정 ${o?.trapsSent ?? 0}',
            key: const ValueKey('pvp-rival-stats'),
            style: const TextStyle(
              color: PvpPalette.ink,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(height: small ? 24 : 30, child: _comboStatus()),
        const SizedBox(height: 4),
        SizedBox(height: small ? 23 : 26, child: _attackFlash()),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const ValueKey('pvp-trap-history'),
            onPressed: _showTrapHistory,
            icon: const Icon(Icons.history_rounded, size: 15),
            label: const Text('함정 기록', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
              foregroundColor: PvpPalette.soft,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              minimumSize: const Size(0, 38),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
      ],
    );
  }

  void _showTrapHistory() {
    if (c.finished || _historyRoute != null) return;
    // Opening history never pauses the match.
    final route = DialogRoute<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: PvpPalette.panel,
        title: const Text('함정 기록', style: TextStyle(color: PvpPalette.ink)),
        content: SizedBox(width: 360, height: 165, child: _serverLog()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: PvpPalette.accent),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
    _historyRoute = route;
    unawaited(
      Navigator.of(context).push<void>(route).whenComplete(() {
        if (identical(_historyRoute, route)) _historyRoute = null;
      }),
    );
  }

  Widget _serverLog() {
    final rows = <(int, bool, PvpTrapPacket)>[
      for (final p in c.sentPackets) (p.sentAtMs, true, p),
      for (final p in c.receivedPackets) (p.sentAtMs, false, p),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return PvpPanel(
      key: const ValueKey('pvp-server-trap-log'),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: rows.isEmpty
                ? const Align(
                    alignment: Alignment.topLeft,
                    child: PvpFitText(
                      '아직 오간 함정이 없어요',
                      style: TextStyle(color: PvpPalette.soft, fontSize: 11),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: rows.length,
                    itemExtent: 26,
                    itemBuilder: (_, i) {
                      final (_, out, p) = rows[i];
                      final t = pvpClock(Duration(milliseconds: p.sentAtMs));
                      return PvpFitText(
                        out
                            ? '#${p.seq} $t  나 ▶ 상대  함정 ${p.count} (${p.combo}콤보)'
                            : '#${p.seq} $t  상대 ▶ 나  함정 ${p.count} (${p.combo}콤보)',
                        style: TextStyle(
                          color: out
                              ? PvpPalette.attack
                              : const Color(0xFFFFB3A8),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _countdownOverlay() {
    final n = (_countdownMs / 1000).ceil();
    return Positioned.fill(
      child: Container(
        key: const ValueKey('pvp-countdown'),
        color: Colors.black54,
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            n > 0 ? '$n' : '시작!',
            style: const TextStyle(
              color: PvpPalette.accent,
              fontSize: 96,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

String _fmt(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String formatPvpScore(int v) => _fmt(v);
