/// 대전 화면(16:9 가로). 왼쪽: 내 함정 예고 바 + 큰 내 보드 + 손패 트레이,
/// 가운데: 남은 시간·점수·스킬 자리, 오른쪽: 상대 보드·예고·점수·콤보·스킬 단계.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_bgm_scope.dart';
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
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_skill_visuals.dart';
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

  factory PvpBattleLayout.of(double w, double h, {bool skills = false}) {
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
    // 스킬전은 내 보드 크기는 그대로 두고 오른쪽의 남는 폭 일부를 가운데에 준다.
    final extra = skills
        ? math.max(
            0.0,
            math.min(
              (w * 0.18).clamp(150.0, 235.0) - centerW,
              right(board) - 170.0,
            ),
          )
        : 0.0;
    return PvpBattleLayout._(
      w,
      h,
      queueH,
      board,
      tray(board),
      centerW + extra,
      right(board) - extra,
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
    settings: const ViewportRouteSettings(backgroundColor: PvpPalette.bg),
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
  int? _armedSkill;
  LoungeBlockPos? _skillTarget;
  LoungeSkillResult? _skillPlayback;
  bool _actionBusy = false;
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
                settings: const ViewportRouteSettings(
                  backgroundColor: PvpPalette.bg,
                ),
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

  bool get _locked =>
      _countdownMs > 0 || c.finished || _actionBusy || _skillPlayback != null;

  void _cancelAim() {
    _armedSkill = null;
    _skillTarget = null;
  }

  void _chooseSkill(int index) {
    if (_locked || !c.canUseSkill) return;
    final s = c.board.equippedSkills[index];
    if (s.kind.targeting == LoungeSkillTargeting.instant) {
      unawaited(_castSkill(index));
      return;
    }
    setState(() {
      _selected = null;
      _hover = null;
      _hoverIndex = null;
      if (_armedSkill == index) {
        _cancelAim();
      } else {
        _armedSkill = index;
        _skillTarget = null;
      }
    });
  }

  Future<void> _castSkill(
    int index, {
    LoungeBlockPos? target,
    LoungeSkillDir? dir,
  }) async {
    if (_locked || !c.canUseSkill) return;
    setState(() {
      _actionBusy = true;
      _cancelAim();
      _selected = null;
    });
    LoungeSkillResult? result;
    try {
      result = await c.castSkill(index, target: target, dir: dir);
    } finally {
      if (mounted)
        setState(() {
          _actionBusy = false;
          _skillPlayback = result;
        });
    }
    if (!mounted || result == null) return;
    unawaited(HapticFeedback.mediumImpact());
    playLoungeBlockSound(ref, LoungeBlockSound.castOf(result.kind));
  }

  List<LoungeBlockPos> _previewCells() {
    final i = _armedSkill;
    final t = _skillTarget;
    if (i == null || t == null) return const [];
    final skill = c.board.equippedSkills[i];
    if (skill.kind.targeting == LoungeSkillTargeting.cellAndDirection) {
      return {
        for (final d in LoungeSkillDir.values)
          ...c.board.previewSkill(i, t, dir: d),
      }.toList();
    }
    return c.board.previewSkill(i, t);
  }

  Widget _skillFx(PvpBattleLayout l, LoungeSkillResult result) {
    Rect rectOf(LoungeBlockPos p) =>
        Rect.fromLTWH(p.x * l.cell, p.y * l.cell, l.cell, l.cell);
    final rect = Offset.zero & Size.square(l.boardSide);
    return LoungeSkillEffectLayer(
      key: ValueKey('pvp-skill-fx-${c.skillCastCount}'),
      playback: LoungeSkillPlayback(
        id: c.skillCastCount,
        kind: result.kind,
        stage: result.stage,
        level: result.level,
        origin: rect.centerRight,
        boardRect: rect,
        cellRects: result.area.map(rectOf).toList(),
        target: result.target == null
            ? rect.center
            : rectOf(result.target!).center,
        sparkCenters: result.sparkCenters.map((p) => rectOf(p).center).toList(),
        chainArms: result.chainArms,
        dir: result.dir,
      ),
      onImpact: () {
        if (!mounted) return;
        playLoungeBlockSound(ref, LoungeBlockSound.impactOf(result.kind));
        unawaited(HapticFeedback.heavyImpact());
        final step = LoungeBlockClearStep(
          combo: 1,
          cleared: result.destroyed,
          colors: result.destroyedCodes,
          cracked: result.cracked,
          points: result.skillPoints + result.bonusPoints,
        );
        _fxKey.currentState?.play(
          PvpMoveResult(
            steps: [step, ...result.chain],
            gained: result.gained,
            comboEnded: false,
            endedCombo: 0,
          ),
        );
        setState(() {
          _shakeToken++;
          _shakeIntensity = 0.35 + 0.2 * (result.stage - 1);
          _shakeDelay = Duration.zero;
        });
      },
      onFinished: () {
        if (mounted) setState(() => _skillPlayback = null);
      },
    );
  }

  Future<void> _place(int index, int x, int y) async {
    if (_locked || _armedSkill != null) return;
    setState(() => _actionBusy = true);
    PvpMoveResult? r;
    try {
      r = await c.place(index, x, y);
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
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
    if (_locked) return;
    final armed = _armedSkill;
    if (armed != null) {
      if (!c.canUseSkill) {
        setState(_cancelAim);
        return;
      }
      final target = LoungeBlockPos(x, y);
      final skill = c.board.equippedSkills[armed];
      if (skill.kind.targeting == LoungeSkillTargeting.cell &&
          target == _skillTarget) {
        unawaited(_castSkill(armed, target: target));
      } else {
        setState(() => _skillTarget = target);
      }
      return;
    }
    final i = _selected;
    if (i == null) return;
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
              final l = PvpBattleLayout.of(
                box.maxWidth,
                box.maxHeight,
                skills: c.settings.rule == PvpBattleRule.skills,
              );
              return Stack(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (c.settings.rule == PvpBattleRule.skills)
                        SizedBox(
                          width: l.rightW,
                          height: l.height,
                          child: _rival(l),
                        )
                      else
                        _myArea(l),
                      const SizedBox(width: PvpBattleLayout.gap),
                      SizedBox(
                        width: l.centerW,
                        height: l.height,
                        child: _center(l),
                      ),
                      const SizedBox(width: PvpBattleLayout.gap),
                      if (c.settings.rule == PvpBattleRule.skills)
                        _myArea(l)
                      else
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

  // ---------- 내 보드: 스킬전은 오른쪽, 콤보전은 왼쪽 ----------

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
                  label:
                      freshIncoming && c.settings.rule == PvpBattleRule.skills
                      ? '→ 받을 함정'
                      : '받을 함정',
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
    // 스킬 연출은 흔들림(LoungeShake) 바깥에 둔다. 안에 두면 흔들림이 시작·종료될 때
    // 감싸는 위젯이 바뀌면서 연출이 처음부터 다시 재생되고, 맞는 순간 다시 흔들려
    // 연출이 끝없이 반복되며 조작이 잠긴다(개인 모드처럼 연출을 흔들림 밖에 둔다).
    return Stack(
      children: [
        LoungeShake(
          token: _shakeToken,
          intensity: _shakeIntensity,
          delay: _shakeDelay,
          child: _myBoardTarget(l, b, ghost, ghostOk),
        ),
        if (_skillPlayback != null)
          Positioned.fill(
            child: IgnorePointer(child: _skillFx(l, _skillPlayback!)),
          ),
        if (_skillPlayback != null && _skillPlayback!.kind != LoungeSkillKind.yellow)
          Positioned.fill(
            key: ValueKey('pvp-skill-burst-${c.skillCastCount}'),
            child: PvpSkillActivationBurst(
              kind: _skillPlayback!.kind,
              center: _skillPlayback!.target == null
                  ? Offset(l.boardSide / 2, l.boardSide / 2)
                  : Offset(
                      (_skillPlayback!.target!.x + 0.5) * l.cell,
                      (_skillPlayback!.target!.y + 0.5) * l.cell,
                    ),
            ),
          ),
      ],
    );
  }

  Widget _myBoardTarget(
    PvpBattleLayout l,
    LoungePvpBoard b,
    Map<LoungeBlockPos, int> ghost,
    bool ghostOk,
  ) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => !_locked && _armedSkill == null,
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
            if (_armedSkill != null)
              for (final p in _previewCells())
                Positioned(
                  left: p.x * l.cell,
                  top: p.y * l.cell,
                  width: l.cell,
                  height: l.cell,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        color: LoungeSkillVisuals.colorOf(
                          b.equippedSkills[_armedSkill!].kind,
                        ).withValues(alpha: 0.26),
                        border: Border.all(
                          color: Colors.white70,
                          width: p == _skillTarget ? 2 : 1,
                        ),
                      ),
                    ),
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
                  onTap: () {
                    if (!_locked && _armedSkill == null) c.rotate(i);
                  },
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
              setState(() {
                _cancelAim();
                _selected = i;
              });
            }
          },
          child: Draggable<int>(
            data: i,
            maxSimultaneousDrags: _locked || _armedSkill != null ? 0 : 1,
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
    var w = 200.0;
    var designH = math.max(470.0, w * l.height / l.centerW);
    if (s.rule == PvpBattleRule.skills) {
      // 작은 가로 화면이나 큰 글자에서도 가운데 열이 넘치지 않도록
      // 설계 캔버스 비율을 유지한 채 필요한 세로 공간을 확보한다.
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final minH = 580.0 + math.max(0.0, scale - 1.0) * 350.0;
      if (designH < minH) {
        designH = minH;
        w = designH * l.centerW / l.height;
      }
    }
    final timerContent = Column(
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
    );
    final content = SizedBox(
      width: w,
      height: designH,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: s.rule == PvpBattleRule.skills ? 5 : 3,
            child: PvpPanel(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              border: low ? PvpPalette.warn : null,
              child: s.rule == PvpBattleRule.skills
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(width: w - 18, child: timerContent),
                    )
                  : timerContent,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PvpBadge(
                  '${s.mode.label} · ${s.rule.label}',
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
                        if (s.rule == PvpBattleRule.skills)
                          Expanded(
                            flex: math.max(1, ((1 - ratio) * 1000).round()),
                            child: Container(
                              key: const ValueKey('pvp-score-meter-rival'),
                              color: PvpPalette.rival,
                            ),
                          ),
                        Expanded(
                          flex: math.max(1, (ratio * 1000).round()),
                          child: Container(
                            key: const ValueKey('pvp-score-meter-me'),
                            color: PvpPalette.me,
                          ),
                        ),
                        if (s.rule != PvpBattleRule.skills)
                          Expanded(
                            flex: math.max(1, ((1 - ratio) * 1000).round()),
                            child: Container(
                              key: const ValueKey('pvp-score-meter-rival'),
                              color: PvpPalette.rival,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            flex: s.rule == PvpBattleRule.skills ? 12 : 4,
            child: _skillPanel(),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('pvp-shuffle'),
                  onPressed:
                      b.shufflesLeft > 0 && !_locked && _armedSkill == null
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
              const SizedBox(width: 4),
              const _PvpBattleSettingsButton(),
            ],
          ),
          const SizedBox(height: 4),
          FilledButton(
            key: const ValueKey('pvp-forfeit'),
            onPressed: c.finished ? null : () => c.forfeit(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0x66D32F2F),
              disabledForegroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const PvpFitText(
              '그만하기(기권)',
              alignment: Alignment.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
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
    if (c.settings.rule == PvpBattleRule.combo) {
      return PvpPanel(
        key: const ValueKey('pvp-skill-panel'),
        padding: const EdgeInsets.all(8),
        child: Column(
          key: const ValueKey('pvp-combo-only'),
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            Icon(Icons.extension_rounded, color: PvpPalette.accent, size: 24),
            PvpFitText(
              '콤보전',
              alignment: Alignment.center,
              style: TextStyle(
                color: PvpPalette.ink,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            PvpFitText(
              '스킬 없이 콤보로 승부해요',
              alignment: Alignment.center,
              style: TextStyle(color: PvpPalette.soft, fontSize: 11),
            ),
            PvpFitText(
              '스킬을 쓰려면 로비에서 스킬전을 시작하세요.',
              alignment: Alignment.center,
              style: TextStyle(color: PvpPalette.soft, fontSize: 11),
            ),
          ],
        ),
      );
    }
    final b = c.board;
    final equipped = b.equippedSkills;
    final armed = _armedSkill;
    final selected = armed == null ? null : equipped[armed];
    final directions =
        selected?.kind.targeting == LoungeSkillTargeting.cellAndDirection &&
        _skillTarget != null;
    final text = !c.skillsCompatible
        ? (c.opponent == null ? '상대 연결 확인 중' : '상대 앱 업데이트 필요')
        : equipped.isEmpty
        ? '장착된 스킬 없음'
        : selected != null
        ? (directions
              ? '방향 선택'
              : _skillTarget == null
              ? '내 보드 칸 선택'
              : selected.kind == LoungeSkillKind.yellow
              ? '한 번 더 눌러 발동 (충격파 무작위)'
              : '한 번 더 눌러 발동')
        : b.skillStage == 0
        ? '블록을 깨서 충전'
        : '${b.skillStage}단계 발동 가능';
    Widget slot(int i) =>
        _skillSlot(i, i < equipped.length ? equipped[i] : null);
    // 2행 2열: 왼쪽 위 원형 게이지, 나머지 세 칸에 스킬 슬롯 3개.
    Widget row(Widget left, Widget right) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 6),
          Expanded(child: right),
        ],
      ),
    );
    return PvpPanel(
      key: const ValueKey('pvp-skill-panel'),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvpFitText(
            text,
            alignment: Alignment.center,
            style: const TextStyle(
              color: PvpPalette.soft,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (directions)
            Row(
              children: [
                for (final d in LoungeSkillDir.values)
                  Expanded(
                    child: InkWell(
                      key: ValueKey('pvp-skill-dir-${d.name}'),
                      onTap: _locked
                          ? null
                          : () => _castSkill(
                              armed!,
                              target: _skillTarget,
                              dir: d,
                            ),
                      child: Icon(
                        switch (d) {
                          LoungeSkillDir.up => Icons.keyboard_arrow_up,
                          LoungeSkillDir.down => Icons.keyboard_arrow_down,
                          LoungeSkillDir.left => Icons.keyboard_arrow_left,
                          LoungeSkillDir.right => Icons.keyboard_arrow_right,
                        },
                        color: PvpPalette.accent,
                        size: 26,
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 4),
          row(
            PvpSkillRingGauge(
              key: const ValueKey('pvp-skill-gauge'),
              charge: b.skillCharge,
              stage: b.skillStage,
            ),
            slot(0),
          ),
          const SizedBox(height: 6),
          row(slot(1), slot(2)),
        ],
      ),
    );
  }

  Widget _skillSlot(int index, LoungeEquippedSkill? skill) {
    final label = skill == null ? '빈 슬롯' : skill.kind.title;
    final enabled =
        skill != null &&
        c.canUseSkill &&
        !_locked &&
        c.board.emptyCells < PvpRules.boardSize * PvpRules.boardSize;
    final selected = _armedSkill == index;
    final levelText = skill == null ? '' : 'Lv.${skill.level}';
    return Semantics(
      button: true,
      enabled: enabled,
      label:
          '스킬 ${index + 1}: $label $levelText, ${enabled ? "발동 가능" : "충전 중"}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: enabled ? () => _chooseSkill(index) : null,
        behavior: HitTestBehavior.opaque,
        child: PvpSkillCard(
          key: ValueKey('pvp-skill-card-$index'),
          slotKey: ValueKey('pvp-skill-slot-$index'),
          skill: skill,
          enabled: enabled,
          selected: selected,
          charging: c.board.skillStage == 0,
          fallbackIcon: skill == null
              ? Icons.lock_outline_rounded
              : LoungeSkillVisuals.iconOf(skill.kind),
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
        transitionBuilder: (child, animation) {
          final fade = FadeTransition(opacity: animation, child: child);
          // 상대가 왼쪽인 스킬전: 오른쪽에서 왼쪽으로 전송 표시가 진입.
          if (c.settings.rule != PvpBattleRule.skills) return fade;
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.18, 0),
              end: Offset.zero,
            ).animate(animation),
            child: fade,
          );
        },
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
                      if (e.count > 0)
                        c.settings.rule == PvpBattleRule.skills
                            ? '← 전송 ${e.count}'
                            : '전송 ${e.count}',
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

  // ---------- 상대 실시간: 스킬전은 왼쪽, 콤보전은 오른쪽 ----------

  Widget _rival(PvpBattleLayout l) {
    final o = c.opponent;
    final board =
        o?.board ?? PvpBoardSnapshot.decodeBoard(PvpBoardSnapshot.emptyCells);
    final alive = o?.alive ?? true;
    final recentSkill =
        c.opponentSkillAt != null &&
        c.elapsed - c.opponentSkillAt! < const Duration(seconds: 2);
    final rivalSkill = LoungeSkillInfo.fromId(o?.lastSkillKind);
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
        Flexible(
          child: Center(
            heightFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: CustomPaint(
                key: const ValueKey('pvp-rival-mini-board'),
                size: Size.square(l.miniSide),
                painter: PvpBoardPainter(board: board, dim: !alive),
              ),
            ),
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
        // 상대 점수·콤보·스킬 단계: 가운데 내 점수판과 같은 모양의 판 + 작은 원형 스킬 게이지.
        PvpPanel(
          key: const ValueKey('pvp-rival-stats'),
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: small ? 3 : 5,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: PvpPalette.rival,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: PvpFitText(
                            '상대 점수',
                            style: TextStyle(
                              color: PvpPalette.rival,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Expanded(
                          child: PvpFitText(
                            _fmt(o?.score ?? 0),
                            key: const ValueKey('pvp-rival-score'),
                            alignment: Alignment.centerRight,
                            style: const TextStyle(
                              color: PvpPalette.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: small ? 1 : 3),
                    PvpFitText(
                      recentSkill && rivalSkill != null
                          ? '${rivalSkill.title} ${o?.lastSkillStage}단계 발동!'
                          : '${o?.combo ?? 0}콤보 · 최대 ${o?.maxCombo ?? 0}콤보',
                      key: const ValueKey('pvp-rival-combo'),
                      style: TextStyle(
                        color: recentSkill && rivalSkill != null
                            ? PvpPalette.attack
                            : PvpPalette.soft,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (c.settings.rule == PvpBattleRule.skills) ...[
                const SizedBox(width: 6),
                SizedBox.square(
                  dimension: small ? 38 : 50,
                  child: PvpSkillRingGauge(
                    key: const ValueKey('pvp-rival-skill-gauge'),
                    stage: o?.skillStage ?? 0,
                    color: PvpPalette.rival,
                    caption: '스킬',
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(height: small ? 24 : 30, child: _comboStatus()),
        const SizedBox(height: 4),
        SizedBox(height: small ? 23 : 26, child: _attackFlash()),
      ],
    );
  }

  /// 소리 설정 창. 기존 함정 기록 창과 같이 경기를 멈추지 않고, 경기가 끝나면 함께 닫힌다.
  void _showSettings() {
    if (c.finished || _historyRoute != null) return;
    final route = DialogRoute<void>(
      context: context,
      builder: (_) => const _PvpBattleSettingsDialog(),
    );
    _historyRoute = route;
    unawaited(
      Navigator.of(context).push<void>(route).whenComplete(() {
        if (identical(_historyRoute, route)) _historyRoute = null;
      }),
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

/// 원형 스킬 게이지. 테두리가 12시에서 시계 방향으로 한 바퀴 찰 때마다
/// 단계가 1 → 2 → 3으로 오르고, 가운데에 현재 단계를 크게 보여 준다.
/// 값은 기존 [skillCharge]·[skillStage] 규칙을 그대로 쓴다.
/// [charge]가 없으면(상대 스냅숏은 단계만 보낸다) 단계 비율만큼 테두리를 채운다.
class PvpSkillRingGauge extends StatefulWidget {
  const PvpSkillRingGauge({
    super.key,
    required this.stage,
    this.charge,
    this.color = PvpPalette.accent,
    this.caption,
  });

  final int stage;
  final double? charge;
  final Color color;
  final String? caption;

  @override
  State<PvpSkillRingGauge> createState() => _PvpSkillRingGaugeState();
}

class _PvpSkillRingGaugeState extends State<PvpSkillRingGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant PvpSkillRingGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stage > oldWidget.stage &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  double get _progress {
    final st = widget.stage.clamp(0, LoungeSkillRules.maxStage);
    final ch = widget.charge;
    if (ch == null) return st / LoungeSkillRules.maxStage;
    if (st >= LoungeSkillRules.maxStage) return 1;
    return ((ch - st * LoungeSkillRules.stageSize) /
            LoungeSkillRules.stageSize)
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.stage.clamp(0, LoungeSkillRules.maxStage);
    final caption = widget.caption;
    return Semantics(
      label: '스킬 게이지 $st단계',
      child: LayoutBuilder(
        builder: (context, box) {
          final side = math.min(box.maxWidth, box.maxHeight);
          return Center(
            child: RepaintBoundary(
              child: SizedBox.square(
                dimension: side.isFinite ? side : 48,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) => CustomPaint(
                    painter: _PvpSkillRingPainter(
                      progress: _progress,
                      color: widget.color,
                      stroke: (side * 0.1).clamp(3.0, 9.0),
                      stage: st,
                      pulse: _pulse.value,
                    ),
                    child: child,
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(side * 0.2),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (caption != null)
                              Text(
                                caption,
                                style: const TextStyle(
                                  color: PvpPalette.soft,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  height: 1,
                                ),
                              ),
                            Text(
                              '$st',
                              key: caption == null
                                  ? const ValueKey('pvp-skill-gauge-stage')
                                  : null,
                              style: TextStyle(
                                color: st >= 1 ? PvpPalette.ink : PvpPalette.soft,
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                height: 1,
                                shadows: st >= 1
                                    ? [Shadow(color: widget.color.withValues(alpha: 0.85), blurRadius: 12)]
                                    : null,
                              ),
                            ),
                            if (caption == null)
                              const Text(
                                '단계',
                                style: TextStyle(
                                  color: PvpPalette.soft,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  height: 1.1,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PvpSkillRingPainter extends CustomPainter {
  _PvpSkillRingPainter({
    required this.progress,
    required this.color,
    required this.stroke,
    required this.stage,
    required this.pulse,
  });

  final double progress;
  final Color color;
  final double stroke;
  final int stage;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final ringR = radius - stroke / 2 - math.max(2.0, radius * 0.10);
    if (ringR <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: ringR);
    final active = stage >= 1;
    final tone = active ? color : Color.lerp(PvpPalette.soft, color, 0.45)!;
    final light = Color.lerp(tone, Colors.white, 0.6)!;
    final deep = Color.lerp(tone, const Color(0xFFFF7A32), 0.35)!;

    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(PvpPalette.panel, tone, active ? 0.38 : 0.10)!,
            const Color(0xFF21170F),
            const Color(0xFF130D09),
          ],
          stops: const [0, 0.72, 1],
        ).createShader(rect),
    );
    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 2
        ..color = const Color(0xFF100B07),
    );
    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = PvpPalette.line.withValues(alpha: 0.55),
    );

    final pr = progress.clamp(0.0, 1.0);
    Offset point(double fraction, double r) {
      final a = -math.pi / 2 + 2 * math.pi * fraction;
      return c + Offset(math.cos(a) * r, math.sin(a) * r);
    }
    if (pr > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * pr,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 1.45
          ..strokeCap = StrokeCap.round
          ..color = tone.withValues(alpha: active ? 0.65 : 0.3)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(2, stroke * 0.65)),
      );
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * pr,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            colors: [deep, tone, Color.lerp(tone, light, 0.5)!, light],
            stops: const [0, 0.35, 0.7, 1],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(rect),
      );
      final tip = point(pr, ringR);
      canvas.drawCircle(tip, stroke * 0.42, Paint()..color = light);
    }

    // 바깥 눈금과 단계 표시.
    final ticks = 12;
    for (var i = 0; i < ticks; i++) {
      final f = i / ticks;
      final major = i % 4 == 0;
      canvas.drawLine(
        point(f, ringR + stroke / 2 + 1),
        point(f, math.min(radius, ringR + stroke / 2 + (major ? radius * 0.095 : radius * 0.05))),
        Paint()
          ..strokeWidth = major ? 1.6 : 1
          ..color = (f <= pr && pr > 0 ? light : PvpPalette.soft).withValues(alpha: major ? 0.8 : 0.4),
      );
    }
    final innerR = ringR - stroke / 2 - math.max(1.5, radius * 0.055);
    canvas.drawCircle(
      c,
      innerR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = tone.withValues(alpha: 0.35),
    );
    for (var level = 1; level <= LoungeSkillRules.maxStage; level++) {
      final f = level / LoungeSkillRules.maxStage;
      final a = point(f == 1 ? 0 : f, innerR);
      final d = math.max(1.8, radius * 0.065);
      final gem = Path()
        ..moveTo(a.dx, a.dy - d)
        ..lineTo(a.dx + d, a.dy)
        ..lineTo(a.dx, a.dy + d)
        ..lineTo(a.dx - d, a.dy)
        ..close();
      canvas.drawPath(gem, Paint()..color = stage >= level ? light : const Color(0xFF5B4938));
      canvas.drawPath(
        gem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFF21170F),
      );
    }

    if (pulse < 1) {
      final fade = 1 - pulse;
      canvas.drawCircle(
        c,
        ringR * (0.75 + 0.25 * Curves.easeOutCubic.transform(pulse)),
        Paint()..color = light.withValues(alpha: 0.28 * fade),
      );
      canvas.drawCircle(
        c,
        ringR + (radius - ringR) * pulse,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 + stroke * 0.65 * fade
          ..color = light.withValues(alpha: 0.95 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PvpSkillRingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.stroke != stroke ||
      old.stage != stage ||
      old.pulse != pulse;
}

/// 대전 화면 설정(톱니바퀴). 배경음·효과음을 각각 켜고 끄고 크기를 조절한다.
/// 값은 앱 설정과 같은 저장소([backgroundMusicEnabledProvider] 등)를 써서 다음 실행에도 유지된다.
/// 기존 함정 기록 창처럼 창을 열어도 경기는 멈추지 않는다.
class _PvpBattleSettingsButton extends ConsumerWidget {
  const _PvpBattleSettingsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 대전 중 타일게임 배경음이 이어지도록 구역을 잡는다(예전 소리 토글과 같은 역할).
    return LoungeBlockBgmScope(
      child: IconButton(
        key: const ValueKey('pvp-settings-open'),
        tooltip: '설정',
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
        padding: EdgeInsets.zero,
        iconSize: 22,
        color: PvpPalette.ink,
        icon: const Icon(Icons.settings_rounded),
        onPressed: () {
          final battle = context
              .findAncestorStateOfType<_LoungePvpBattleScreenState>();
          battle?._showSettings();
        },
      ),
    );
  }
}

class _PvpBattleSettingsDialog extends ConsumerWidget {
  const _PvpBattleSettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bgm = ref.watch(backgroundMusicEnabledProvider);
    final sfx = ref.watch(soundEffectsEnabledProvider);
    final bgmVol = ref.watch(backgroundMusicVolumeProvider);
    final sfxVol = ref.watch(soundEffectsVolumeProvider);
    Widget section({
      required Key toggleKey,
      required Key sliderKey,
      required String label,
      required IconData icon,
      required bool enabled,
      required double volume,
      required ValueChanged<bool> onToggle,
      required ValueChanged<double> onVolume,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: PvpPalette.ink, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: PvpPalette.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            Switch(
              key: toggleKey,
              value: enabled,
              activeThumbColor: PvpPalette.accent,
              onChanged: onToggle,
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                key: sliderKey,
                value: volume.clamp(0.0, 1.0),
                onChanged: enabled ? onVolume : null,
                activeColor: PvpPalette.accent,
              ),
            ),
            SizedBox(
              width: 42,
              child: Text(
                '${(volume * 100).round()}%',
                textAlign: TextAlign.right,
                style: const TextStyle(color: PvpPalette.soft, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
    final width = MediaQuery.sizeOf(context).width;
    final sideBySide = width >= 560;
    final bgmSection = section(
                toggleKey: const ValueKey('pvp-bgm-toggle'),
                sliderKey: const ValueKey('pvp-bgm-volume'),
                label: '배경음',
                icon: Icons.music_note_rounded,
                enabled: bgm,
                volume: bgmVol,
                onToggle: (v) => ref
                    .read(backgroundMusicEnabledProvider.notifier)
                    .setEnabled(v),
                onVolume: (v) => ref
                    .read(backgroundMusicVolumeProvider.notifier)
                    .setVolume(v),
              );
    final sfxSection = section(
                toggleKey: const ValueKey('pvp-sfx-toggle'),
                sliderKey: const ValueKey('pvp-sfx-volume'),
                label: '효과음',
                icon: Icons.volume_up_rounded,
                enabled: sfx,
                volume: sfxVol,
                onToggle: (v) =>
                    ref.read(soundEffectsEnabledProvider.notifier).setEnabled(v),
                onVolume: (v) =>
                    ref.read(soundEffectsVolumeProvider.notifier).setVolume(v),
              );
    return AlertDialog(
      key: const ValueKey('pvp-settings-dialog'),
      backgroundColor: PvpPalette.panel,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      titlePadding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      title: const Text(
        '소리 설정',
        style: TextStyle(
          color: PvpPalette.ink,
          fontWeight: FontWeight.w900,
          fontSize: 20,
        ),
      ),
      content: SizedBox(
        width: sideBySide ? 600 : 340,
        child: SingleChildScrollView(
          child: sideBySide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: bgmSection),
                    const SizedBox(width: 24),
                    Expanded(child: sfxSection),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [bgmSection, const Divider(height: 12), sfxSection],
                ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('pvp-settings-close'),
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: PvpPalette.accent),
          child: const Text('닫기'),
        ),
      ],
    );
  }
}
