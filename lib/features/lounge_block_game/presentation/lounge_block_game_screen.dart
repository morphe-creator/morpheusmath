/// 4층 휴게실 블록깨기 · 무한 모드 (가로 화면).
///
/// 왼쪽: 정사각형 8×8 보드. 오른쪽: 내 프로필 사진·이름, 점수, 장애물(다음 턴·위험도),
/// 통합 스킬 게이지(원형 링)와 장착 스킬 3개, 손패 3개, 손패 바꾸기·힌트·강화 상태.
/// 최고 점수를 넘기면 「최고점수 갱신!」 연출을 한 판에 한 번 띄운다(기록은 그대로 저장).
///
/// 스킬을 쓰면 프로필 사진에서 보드로 에너지가 날아가 강타하고(임팩트 순간 보드가
/// 바뀐다), 타일이 깨질 때마다 섬광·파편·충격파·떠오르는 점수·보드 흔들림이 붙는다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_free_plays.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_drag.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_tile_upgrade_screen.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 색 블록 색상과 색약 학생을 위한 작은 모양 표시.
abstract final class LoungeBlockColors {
  static const List<Color> fills = [
    Color(0xFFE05A47), // 1 다홍
    Color(0xFFF2C14E), // 2 노랑
    Color(0xFF4CAF7A), // 3 초록
    Color(0xFF3D7DD8), // 4 파랑
    Color(0xFF9B6BD3), // 5 보라
  ];
  static const List<String> glyphs = ['●', '▲', '■', '◆', '★'];
  static const Color stone = Color(0xFF7D7468);
  static const Color steel = Color(0xFF8FA3B5);
  static const Color crackedSteel = Color(0xFF6F7F8E);

  static Color of(int code) {
    if (LoungeBlockCell.isColor(code)) return fills[code - 1];
    return switch (code) {
      LoungeBlockCell.steel => steel,
      LoungeBlockCell.crackedSteel => crackedSteel,
      _ => stone,
    };
  }
}

const _defaultSkills = [LoungeEquippedSkill(LoungeSkillKind.red, 1)];

/// 한 판에서 「최고점수 갱신!」을 띄울지. 시작 최고점이 0이면(첫 판) 띄우지 않고, 한 번만 띄운다.
bool loungeShouldAnnounceBestScore({
  required int initialBestScore,
  required int score,
  required bool alreadyAnnounced,
}) => !alreadyAnnounced && initialBestScore > 0 && score > initialBestScore;

class LoungeBlockGameScreen extends ConsumerStatefulWidget {
  const LoungeBlockGameScreen({
    super.key,
    this.boosts = const LoungeBlockBoosts(),
    this.engine,
    this.speedMode = false,
    this.skills = _defaultSkills,
  });

  final LoungeBlockBoosts boosts;

  /// 테스트에서 보드를 정해 넣을 때.
  final LoungeBlockEngine? engine;
  final bool speedMode;

  /// 장착한 스킬(최대 3개, 슬롯 순서).
  final List<LoungeEquippedSkill> skills;

  @override
  ConsumerState<LoungeBlockGameScreen> createState() =>
      _LoungeBlockGameScreenState();
}

enum _FxKind { burst, crack, convert }

class _Fx {
  _Fx(
    this.id,
    this.pos,
    this.kind,
    this.code, {
    this.power = 1,
    this.delay = 0,
    this.color,
  });
  final int id;
  final LoungeBlockPos pos;
  final _FxKind kind;
  final int code;
  final double power;

  /// 0..0.6 시작 지연(애니메이션 비율).
  final double delay;
  final Color? color;
}

class _Wave {
  _Wave(this.id, this.center, this.color, this.power, {this.delay = 0});
  final int id;
  final Offset center;
  final Color color;
  final double power;
  final double delay;
}

/// 새로 나타난 장애물(바위·강철) 한 칸의 등장 연출.
class _Spawn {
  _Spawn(this.id, this.pos, this.steel, this.delayMs);
  final int id;
  final LoungeBlockPos pos;
  final bool steel;

  /// 낙하 시작까지 대기(ms). 여러 개면 차례로 떨어진다.
  final int delayMs;

  int get dropMs => loungeSpawnDropDuration(steel: steel).inMilliseconds;

  /// 착지 순간(ms, 연출 시작 기준).
  int get landMs => delayMs + (dropMs * loungeSpawnLandAt).round();

  /// 착지 이펙트 길이.
  int get fxMs => steel ? 700 : 620;
}

class _Float {
  _Float(
    this.id,
    this.text,
    this.center,
    this.color,
    this.size, {
    this.delayMs = 0,
  });
  final int id;
  final String text;
  final Offset center;
  final Color color;
  final double size;
  final int delayMs;
}

class _LoungeBlockGameScreenState extends ConsumerState<LoungeBlockGameScreen>
    with SingleTickerProviderStateMixin {
  static const _gold = Color(0xFFFFD25A);
  // Match the ordinary combo/floating-score type and glow.
  static const _cleanShadows = [
    Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 2)),
    Shadow(color: Color(0xCCFFD25A), blurRadius: 12),
  ];
  final _scoreAnchor = GlobalKey();
  late final AnimationController _celebration;
  Timer? _staticBonus;
  int _bonus = 0;
  Offset? _origin;
  Offset? _destination;
  late final LoungeBlockEngine _engine;
  final _boardKey = GlobalKey();
  final _stackKey = GlobalKey();
  final _profileKey = GlobalKey();
  int _selected = 0;
  LoungeBlockPos? _previewAnchor;
  int? _previewHand;
  List<LoungeBlockPos> _hintCells = const [];
  final List<_Fx> _fx = [];
  final List<_Wave> _waves = [];
  final List<_Float> _floats = [];
  final List<_Spawn> _spawns = [];
  int _fxSeed = 0;
  int _popupToken = 0;
  String _popupText = '';
  int _shakeToken = 0;
  double _shakeIntensity = 0;
  Duration _shakeDelay = Duration.zero;
  int _bestAtStart = 0;
  bool _bestAnnounced = false;
  int _bestAnnounceToken = 0;
  bool _submitted = false;
  LoungeBlockSubmitResult? _result;
  Timer? _speedTimer;
  int _speedSeconds = 180;
  bool _speedTimedOut = false;
  BuildContext? _quitDialogContext;

  bool get _isSpeed => _engine.speed != null;

  void _tickSpeed() {
    if (!mounted) return;
    final speed = _engine.speed!;
    final remaining = speed.remainingSeconds;
    if (remaining == 0 && !_submitted) {
      setState(() {
        _speedTimedOut = true;
        _speedSeconds = 0;
        _engine.finish();
        _previewAnchor = null;
        _previewHand = null;
      });
      final dialog = _quitDialogContext;
      if (dialog != null && dialog.mounted && ModalRoute.of(dialog)?.isCurrent == true) {
        Navigator.of(dialog).pop(false);
      }
      _onGameOver();
    } else if (remaining != _speedSeconds) {
      setState(() => _speedSeconds = remaining);
    }
  }

  // 스킬.
  int? _armed;
  LoungeBlockPos? _skillTarget;
  LoungeSkillPlayback? _playback;
  LoungeSkillResult? _pendingSkill;
  List<List<int>>? _frozenBoard;
  List<List<bool>>? _frozenLantern;

  List<LoungeEquippedSkill> get _skills =>
      widget.skills.take(LoungeSkillRules.maxEquipped).toList();

  @override
  void initState() {
    super.initState();
    _celebration =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 880),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _bonus = 0);
          }
        });
    _engine =
        widget.engine ??
        LoungeBlockEngine(
          speed: widget.speedMode ? LoungeBlockSpeedRun() : null,
          boosts: widget.skills.isEmpty
              ? LoungeBlockBoosts(
                  stoneIntervalBonus: widget.boosts.stoneIntervalBonus,
                  comboBoost: widget.boosts.comboBoost,
                  lanternChance: widget.boosts.lanternChance,
                  shuffles: widget.boosts.shuffles,
                  hints: widget.boosts.hints,
                  skillChargeRate: widget.boosts.skillChargeRate,
                  comboSkillChargeBoost: widget.boosts.comboSkillChargeBoost,
                  skillsEnabled: false,
                )
              : widget.boosts,
        );
    if (_isSpeed) {
      if (_engine.gameOver) {
        _speedTimedOut = _engine.speed!.remainingSeconds == 0;
      } else {
        _speedSeconds = _engine.speed!.remainingSeconds;
        _speedTimer = Timer.periodic(
          const Duration(milliseconds: 100),
          (_) => _tickSpeed(),
        );
      }
    } else {
      _bestAtStart = ref.read(loungeBlockRankingRepositoryProvider).myBestScore;
    }
    if (_engine.gameOver) _onGameOver();
    Future.microtask(() {
      if (mounted) _syncLoungeBgm();
    });
  }

  @override
  void dispose() {
    _speedTimer?.cancel();
    _staticBonus?.cancel();
    _celebration.dispose();
    _restoreAppBgm();
    super.dispose();
  }

  /// 게임 전용 배경음을 설정(켜기/끄기·볼륨)에 맞춰 루프한다.
  void _syncLoungeBgm() {
    try {
      final sound = ref.read(quizSoundServiceProvider);
      unawaited(
        sound.setBackgroundVolume(ref.read(backgroundMusicVolumeProvider)),
      );
      if (ref.read(backgroundMusicEnabledProvider)) {
        unawaited(sound.startBackground(asset: LoungeBlockBgm.asset));
      } else {
        unawaited(sound.stopBackground());
      }
    } catch (e) {
      debugPrint('LoungeBlockGameScreen._syncLoungeBgm skipped: $e');
    }
  }

  /// 화면을 떠나면 앱 기본 배경음으로 되돌린다.
  void _restoreAppBgm() {
    try {
      final sound = ref.read(quizSoundServiceProvider);
      if (ref.read(backgroundMusicEnabledProvider)) {
        unawaited(sound.startBackground());
      } else {
        unawaited(sound.stopBackground());
      }
    } catch (_) {}
  }

  LoungeBlockPlayer get _player => loungeBlockPlayerFrom(
    ref.read(sharedPreferencesProvider),
    ref.read(profileRepositoryProvider),
    signedInUid: ref.read(loungeBlockSignedInUidProvider),
  );

  bool get _busy => _playback != null;

  // ---------- 놓기 ----------

  LoungeBlockPos _anchorFromLocal(
    Offset local,
    LoungeBlockPiece p,
    double cell,
  ) {
    return LoungeBlockPos(
      (local.dx / cell - p.width / 2).round(),
      (local.dy / cell - p.height / 2).round(),
    );
  }

  void _tapBoard(Offset local, double cell) {
    if (_engine.gameOver || _busy) return;
    final armed = _armed;
    if (armed != null) {
      _tapBoardForSkill(armed, local, cell);
      return;
    }
    final p = _engine.hand[_selected];
    final a = _anchorFromLocal(local, p, cell);
    _placeAt(_selected, a.x, a.y);
  }

  Offset _cellCenter(LoungeBlockPos p, double cell) =>
      Offset((p.x + 0.5) * cell, (p.y + 0.5) * cell);

  Offset _centroid(List<LoungeBlockPos> cells, double cell) {
    if (cells.isEmpty) return Offset(cell * 4, cell * 4);
    var sx = 0.0;
    var sy = 0.0;
    for (final p in cells) {
      sx += p.x + 0.5;
      sy += p.y + 0.5;
    }
    return Offset(sx / cells.length * cell, sy / cells.length * cell);
  }

  double get _boardCell {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize
        ? 40.0
        : box.size.width / LoungeBlockRules.boardSize;
  }

  LoungeTileFxKind _fxKindOf(int code) => switch (code) {
    LoungeBlockCell.stone => LoungeTileFxKind.rock,
    LoungeBlockCell.steel ||
    LoungeBlockCell.crackedSteel => LoungeTileFxKind.steel,
    _ => LoungeTileFxKind.color,
  };

  /// 연쇄 단계마다 파괴 연출(파편·균열·충격파·점수 글자)을 쌓는다.
  void _addStepFx(
    List<LoungeBlockClearStep> steps,
    double cell, {
    double basePower = 1,
    int startIndex = 0,
  }) {
    for (var si = 0; si < steps.length; si++) {
      final s = steps[si];
      final delay = LoungeBlockClearFxSpec.delayForStep(si + startIndex);
      final power = LoungeBlockClearFxSpec.powerForCombo(
        s.combo,
        basePower: basePower,
      );
      for (var i = 0; i < s.cleared.length; i++) {
        _fx.add(
          _Fx(
            ++_fxSeed,
            s.cleared[i],
            _FxKind.burst,
            s.colors[i],
            power: power,
            delay: delay,
          ),
        );
      }
      for (final p in s.cracked) {
        _fx.add(
          _Fx(++_fxSeed, p, _FxKind.crack, LoungeBlockCell.steel, delay: delay),
        );
      }
      final center = _centroid(s.cleared, cell);
      if (s.cleared.length >= LoungeBlockRules.minGroup) {
        final mainColor = s.colors.firstWhere(
          LoungeBlockCell.isColor,
          orElse: () => 1,
        );
        _waves.add(
          _Wave(
            ++_fxSeed,
            center,
            LoungeBlockColors.of(mainColor),
            power,
            delay: delay,
          ),
        );
      }
      final delayMs =
          (si + startIndex) * LoungeBlockClearFxSpec.stepFloatDelayMs;
      _floats.add(
        _Float(
          ++_fxSeed,
          '+${formatLoungeScore(s.points)}',
          center,
          LoungeBlockPalette.ink,
          cell * 0.5,
          delayMs: delayMs,
        ),
      );
      if (s.combo >= 2) {
        _floats.add(
          _Float(
            ++_fxSeed,
            '${s.combo} COMBO!',
            center + Offset(0, -cell * 0.62),
            const Color(0xFFFFD25A),
            cell * (0.48 + 0.04 * math.min(6, s.combo)),
            delayMs: delayMs + 60,
          ),
        );
      }
      if (s.brokeSteel) {
        _floats.add(
          _Float(
            ++_fxSeed,
            'STEEL BREAK!',
            center + Offset(0, cell * 0.6),
            const Color(0xFFBFE3FF),
            cell * 0.42,
            delayMs: delayMs + 90,
          ),
        );
      } else if (s.cracked.isNotEmpty) {
        _floats.add(
          _Float(
            ++_fxSeed,
            'CRACK!',
            _cellCenter(s.cracked.first, cell),
            const Color(0xFFD6E2EC),
            cell * 0.34,
            delayMs: delayMs + 40,
          ),
        );
      }
    }
  }

  void _placeAt(int hand, int x, int y) {
    if (_engine.gameOver) return;
    final res = _engine.place(hand, x, y);
    if (res == null) {
      HapticFeedback.selectionClick();
      setState(() {
        _previewHand = hand;
        _previewAnchor = LoungeBlockPos(x, y);
      });
      return;
    }
    final cell = _boardCell;
    final clearedCount = res.steps.fold(0, (a, s) => a + s.cleared.length);
    if (_engine.combo >= 2 || clearedCount >= 8) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _previewAnchor = null;
      _previewHand = null;
      _hintCells = const [];
      _selected = hand;
      _addStepFx(res.steps, cell);
      if (res.chain > 0) {
        _shakeToken++;
        _shakeDelay = Duration.zero;
        _shakeIntensity = (0.12 + 0.1 * _engine.combo + clearedCount / 40)
            .clamp(0.0, 0.8);
      }
      if (res.spawnedStones.isNotEmpty) {
        _addSpawnFx(res, cell);
        final steel = res.spawnedCodes
            .where((c) => c == LoungeBlockCell.steel)
            .length;
        final rock = res.spawnedStones.length - steel;
        _popupToken++;
        _popupText = steel > 0
            ? (rock > 0
                  ? '강철 $steel개 · 바위 $rock개가 나타났어요!'
                  : '강철 타일 $steel개가 나타났어요!')
            : '바위 $rock개가 나타났어요';
      }
      _maybeAnnounceBestScore();
    });
    if (res.cleanBonus > 0) _showCleanBonus(res.cleanBonus);
    _playStepSounds(res.steps);
    for (final sp in _spawns.where((x) => res.spawnedStones.contains(x.pos))) {
      final at = Duration(milliseconds: sp.landMs);
      _sound(LoungeBlockSound.obstacleLand, delay: at);
      if (sp.steel) _sound(LoungeBlockSound.steelGlint, delay: at);
    }
    if (res.gameOver) _onGameOver();
  }

  void _sound(LoungeBlockSound s, {Duration delay = Duration.zero}) =>
      playLoungeBlockSound(ref, s, delay: delay);

  void _playStepSounds(List<LoungeBlockClearStep> steps, {int startIndex = 0}) {
    for (final (snd, ms) in loungeStepSounds(steps, startIndex: startIndex)) {
      _sound(snd, delay: Duration(milliseconds: ms));
    }
  }

  /// 장애물 등장: 낙하·착지 바운스 + 바위 돌먼지 / 강철 글린트·이중 링·흔들림·STEEL! 글자.
  void _addSpawnFx(LoungeBlockMoveResult res, double cell) {
    final base = res.chain > 0 ? 240 : 60;
    _Spawn? firstSteel;
    for (var i = 0; i < res.spawnedStones.length; i++) {
      final code = i < res.spawnedCodes.length
          ? res.spawnedCodes[i]
          : LoungeBlockCell.stone;
      final steel = code == LoungeBlockCell.steel;
      final sp = _Spawn(++_fxSeed, res.spawnedStones[i], steel, base + i * 80);
      _spawns.add(sp);
      if (steel) firstSteel ??= sp;
    }
    if (firstSteel != null) {
      _floats.add(
        _Float(
          ++_fxSeed,
          'STEEL!',
          _cellCenter(firstSteel.pos, cell) + Offset(0, -cell * 0.7),
          const Color(0xFFCFE6FF),
          cell * 0.36,
          delayMs: firstSteel.landMs,
        ),
      );
      if (res.chain > 0) {
        _shakeIntensity = math.max(_shakeIntensity, 0.3);
      } else {
        _shakeToken++;
        _shakeIntensity = 0.3;
        _shakeDelay = Duration(milliseconds: firstSteel.landMs);
      }
    }
  }

  void _rotateSelected() {
    if (_engine.gameOver || _busy) return;
    setState(() {
      _engine.rotateHand(_selected);
      _hintCells = const [];
    });
  }

  void _shuffle() {
    if (_busy || !_engine.shuffleHand()) return;
    setState(() {
      _hintCells = const [];
      _previewAnchor = null;
    });
    if (_engine.gameOver) _onGameOver();
  }

  void _hint() {
    if (_busy) return;
    final h = _engine.useHint();
    if (h == null) return;
    setState(() {
      _armed = null;
      _skillTarget = null;
      for (var i = 0; i < h.rotations; i++) {
        _engine.rotateHand(h.handIndex);
      }
      _selected = h.handIndex;
      final p = _engine.hand[h.handIndex];
      _hintCells = [
        for (final c in p.cells) LoungeBlockPos(h.x + c.x, h.y + c.y),
      ];
    });
  }

  // ---------- 스킬 ----------

  void _pressSkill(int index) {
    if (_engine.gameOver || _busy || !_engine.canUseSkill) return;
    final s = _skills[index];
    if (s.kind.targeting == LoungeSkillTargeting.instant) {
      _cast(index);
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _armed = _armed == index ? null : index;
      _skillTarget = null;
      _hintCells = const [];
      _previewAnchor = null;
      _previewHand = null;
    });
  }

  void _cancelSkill() => setState(() {
    _armed = null;
    _skillTarget = null;
  });

  void _tapBoardForSkill(int armed, Offset local, double cell) {
    final s = _skills[armed];
    final p = LoungeBlockPos(
      (local.dx / cell).floor().clamp(0, LoungeBlockRules.boardSize - 1),
      (local.dy / cell).floor().clamp(0, LoungeBlockRules.boardSize - 1),
    );
    if (s.kind.targeting == LoungeSkillTargeting.cell && p == _skillTarget) {
      _cast(armed, target: p);
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _skillTarget = p);
  }

  /// 스택 좌표계의 보드 사각형과 프로필 사진 중심.
  (Rect, Offset)? _fxGeometry() {
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final board = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    final prof = _profileKey.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || board == null || prof == null) return null;
    if (!stack.hasSize || !board.hasSize || !prof.hasSize) return null;
    final tl = stack.globalToLocal(board.localToGlobal(Offset.zero));
    final origin = stack.globalToLocal(
      prof.localToGlobal(prof.size.center(Offset.zero)),
    );
    return (tl & board.size, origin);
  }

  void _cast(int index, {LoungeBlockPos? target, LoungeSkillDir? dir}) {
    final s = _skills[index];
    final frozen = _engine.boardSnapshot;
    final frozenL = _engine.lanternSnapshot;
    final res = _engine.castSkill(
      s.kind,
      level: s.level,
      target: target,
      dir: dir,
    );
    if (res == null) return;
    HapticFeedback.mediumImpact();
    _sound(LoungeBlockSound.castOf(s.kind));
    final geo = _fxGeometry();
    if (geo == null) {
      // 화면 배치를 못 읽으면 연출 없이 바로 반영한다.
      setState(() {
        _armed = null;
        _skillTarget = null;
        _pendingSkill = res;
      });
      _applySkillImpact();
      _finishSkill();
      return;
    }
    final (boardRect, origin) = geo;
    final cell = boardRect.width / LoungeBlockRules.boardSize;
    Rect rectOf(LoungeBlockPos p) => Rect.fromLTWH(
      boardRect.left + p.x * cell,
      boardRect.top + p.y * cell,
      cell,
      cell,
    );
    final t = res.target;
    setState(() {
      _armed = null;
      _skillTarget = null;
      _hintCells = const [];
      _frozenBoard = frozen;
      _frozenLantern = frozenL;
      _pendingSkill = res;
      _playback = LoungeSkillPlayback(
        id: ++_fxSeed,
        kind: res.kind,
        stage: res.stage,
        level: res.level,
        origin: origin,
        boardRect: boardRect,
        cellRects: [for (final p in res.area) rectOf(p)],
        target: t == null ? boardRect.center : rectOf(t).center,
        sparkCenters: [for (final p in res.sparkCenters) rectOf(p).center],
        dir: res.dir,
      );
    });
  }

  /// 연출이 보드에 닿는 순간: 실제 보드를 보여 주고 파편·흔들림·점수를 터뜨린다.
  void _applySkillImpact() {
    final res = _pendingSkill;
    if (res == null || !mounted) return;
    final cell = _boardCell;
    final color = LoungeSkillVisuals.colorOf(res.kind);
    HapticFeedback.heavyImpact();
    setState(() {
      _frozenBoard = null;
      _frozenLantern = null;
      final power = 1.4 + 0.2 * res.stage;
      final t = res.target;
      for (var i = 0; i < res.destroyed.length; i++) {
        final p = res.destroyed[i];
        final ring = t == null
            ? 0
            : math.max((p.x - t.x).abs(), (p.y - t.y).abs());
        _fx.add(
          _Fx(
            ++_fxSeed,
            p,
            _FxKind.burst,
            res.destroyedCodes[i],
            power: power,
            delay: math.min(0.4, ring * 0.06),
          ),
        );
      }
      for (final p in res.cracked) {
        _fx.add(_Fx(++_fxSeed, p, _FxKind.crack, LoungeBlockCell.steel));
      }
      for (final p in res.converted) {
        _fx.add(
          _Fx(++_fxSeed, p, _FxKind.convert, res.convertColor, color: color),
        );
      }
      final center = t == null
          ? Offset(cell * 4, cell * 4)
          : _cellCenter(t, cell);
      _waves.add(_Wave(++_fxSeed, center, color, 1.2 + 0.3 * res.stage));
      _floats.add(
        _Float(
          ++_fxSeed,
          '${res.kind.title} ${res.stage}단계!',
          center + Offset(0, -cell * 0.8),
          color,
          cell * (0.46 + 0.06 * res.stage),
        ),
      );
      final direct = res.skillPoints + res.bonusPoints;
      if (direct > 0) {
        _floats.add(
          _Float(
            ++_fxSeed,
            '+${formatLoungeScore(direct)}',
            center,
            LoungeBlockPalette.ink,
            cell * 0.52,
            delayMs: 80,
          ),
        );
      }
      if (res.bonusPoints > 0) {
        _floats.add(
          _Float(
            ++_fxSeed,
            'BONUS +${formatLoungeScore(res.bonusPoints)}',
            center + Offset(0, cell * 0.7),
            const Color(0xFFE8F0FF),
            cell * 0.36,
            delayMs: 160,
          ),
        );
      }
      if (res.destroyedCodes.any(
        (c) => c == LoungeBlockCell.steel || c == LoungeBlockCell.crackedSteel,
      )) {
        _floats.add(
          _Float(
            ++_fxSeed,
            'STEEL BREAK!',
            center + Offset(0, cell * 0.62),
            const Color(0xFFBFE3FF),
            cell * 0.42,
            delayMs: 120,
          ),
        );
      }
      _addStepFx(res.chain, cell, basePower: 1.3, startIndex: 1);
      _shakeToken++;
      _shakeDelay = Duration.zero;
      _shakeIntensity =
          ((_playback?.shake ?? 0.5) + (res.chain.isEmpty ? 0 : 0.1)).clamp(
            0.0,
            1.0,
          );
      _maybeAnnounceBestScore();
    });
    _sound(LoungeBlockSound.impactOf(res.kind));
    if (res.destroyedCodes.any(
      (c) => c == LoungeBlockCell.steel || c == LoungeBlockCell.crackedSteel,
    )) {
      _sound(
        LoungeBlockSound.steelBreak,
        delay: const Duration(milliseconds: 60),
      );
    } else if (res.cracked.isNotEmpty) {
      _sound(
        LoungeBlockSound.steelCrack,
        delay: const Duration(milliseconds: 60),
      );
    }
    if (res.destroyedCodes.contains(LoungeBlockCell.stone)) {
      _sound(
        LoungeBlockSound.rockBreak,
        delay: const Duration(milliseconds: 40),
      );
    }
    _playStepSounds(res.chain, startIndex: 1);
  }

  void _maybeAnnounceBestScore() {
    if (_isSpeed) return;
    if (!loungeShouldAnnounceBestScore(
      initialBestScore: _bestAtStart,
      score: _engine.score,
      alreadyAnnounced: _bestAnnounced,
    )) {
      return;
    }
    _bestAnnounced = true;
    _bestAnnounceToken++;
    HapticFeedback.heavyImpact();
    _sound(LoungeBlockSound.combo8);
  }

  void _finishSkill() {
    if (!mounted) return;
    final over = _engine.gameOver;
    setState(() {
      _playback = null;
      _pendingSkill = null;
      _frozenBoard = null;
      _frozenLantern = null;
    });
    if (over) _onGameOver();
  }

  Future<void> _quit() async {
    if (_engine.gameOver) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        _quitDialogContext = ctx;
        return AlertDialog(
        key: const ValueKey('lounge-game-quit-dialog'),
        title: const Text('여기서 그만할까요?'),
        content: Text(
          _isSpeed
              ? '지금 점수로 스피드 모드를 끝내요.'
              : '지금 점수 ${formatLoungeScore(_engine.score)}점으로 랭킹보드에 올려요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('계속하기'),
          ),
          FilledButton(
            key: const ValueKey('lounge-game-quit-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('그만하기'),
          ),
        ],
        );
      },
    );
    _quitDialogContext = null;
    if (ok != true || !mounted || _engine.gameOver) return;
    setState(_engine.finish);
    _onGameOver();
  }

  /// 판이 끝나면 한 번만 랭킹보드에 점수를 보낸다.
  void _onGameOver() {
    if (_submitted) return;
    _submitted = true;
    if (_isSpeed) {
      _speedTimer?.cancel();
      if (_engine.speed!.remainingSeconds == 0) {
        _speedTimedOut = true;
        _speedSeconds = 0;
      }
      return;
    }
    unawaited(() async {
      final r = await ref
          .read(loungeBlockRankingRepositoryProvider)
          .submitRun(score: _engine.score, maxCombo: _engine.maxCombo);
      if (!mounted) return;
      ref.read(loungeBlockRankingRevisionProvider.notifier).bump();
      setState(() => _result = r);
    }());
  }

  // ---------- 화면 ----------

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(backgroundMusicEnabledProvider, (prev, next) {
      _syncLoungeBgm();
    });
    ref.listen<double>(backgroundMusicVolumeProvider, (prev, next) {
      unawaited(ref.read(quizSoundServiceProvider).setBackgroundVolume(next));
    });
    final best = math.max(_bestAtStart, _engine.score);
    final pb = _playback;
    return PopScope(
      canPop: _engine.gameOver,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_quit());
      },
      child: Scaffold(
        backgroundColor: LoungeBlockPalette.bg,
        body: SafeArea(
          child: Stack(
            key: _stackKey,
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final boardSide = math.min(c.maxHeight, c.maxWidth * 0.55);
                    return Row(
                      key: const ValueKey('lounge-game-landscape'),
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        LoungeShake(
                          token: _shakeToken,
                          intensity: _shakeIntensity,
                          delay: _shakeDelay,
                          child: SizedBox.square(
                            dimension: boardSide,
                            child: _buildBoard(boardSide),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPanel(
                            boardSide / LoungeBlockRules.boardSize,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (pb != null)
                Positioned.fill(
                  child: LoungeSkillEffectLayer(
                    key: ValueKey('skill-fx-${pb.id}'),
                    playback: pb,
                    onImpact: _applySkillImpact,
                    onFinished: _finishSkill,
                  ),
                ),
              if (_engine.gameOver && (_speedTimedOut || pb == null))
                Positioned.fill(child: _buildResult(best)),
              if (_bestAnnounceToken > 0) _bestScoreBurst(),
              if (_bonus > 0) _cleanCelebration(),
            ],
          ),
        ),
      ),
    );
  }

  int _codeAt(int x, int y) => _frozenBoard?[y][x] ?? _engine.cellAt(x, y);
  bool _lanternAt(int x, int y) =>
      _frozenLantern?[y][x] ?? _engine.lanternAt(x, y);

  List<LoungeBlockPos> _skillPreviewCells() {
    final armed = _armed;
    final t = _skillTarget;
    if (armed == null || t == null) return const [];
    final s = _skills[armed];
    final stage = math.max(1, _engine.skillStage);
    if (s.kind == LoungeSkillKind.blackHole && stage < 3) {
      // 방향을 고르기 전: 고를 수 있는 모든 방향을 흐리게.
      return {
        for (final d in LoungeSkillDir.values)
          ..._engine.previewSkill(
            s.kind,
            level: s.level,
            stage: stage,
            target: t,
            dir: d,
          ),
      }.toList();
    }
    return _engine.previewSkill(
      s.kind,
      level: s.level,
      stage: stage,
      target: t,
    );
  }

  Widget _buildBoard(double side) {
    const n = LoungeBlockRules.boardSize;
    final cell = side / n;
    final previewCells = <LoungeBlockPos, int>{};
    var previewValid = false;
    final ph = _previewHand;
    final pa = _previewAnchor;
    if (ph != null && pa != null && ph < _engine.hand.length) {
      final p = _engine.hand[ph];
      previewValid = _engine.canPlace(p, pa.x, pa.y);
      for (var i = 0; i < p.cells.length; i++) {
        previewCells[LoungeBlockPos(pa.x + p.cells[i].x, pa.y + p.cells[i].y)] =
            p.colors[i];
      }
    }
    final hint = _hintCells.toSet();
    final armed = _armed;
    final armedSkill = armed == null ? null : _skills[armed];
    final skillCells = _skillPreviewCells();
    final skillColor = armedSkill == null
        ? Colors.white
        : LoungeSkillVisuals.colorOf(armedSkill.kind);
    final dirTarget = _skillTarget;
    final spawnAt = {for (final sp in _spawns) sp.pos: sp};

    return DragTarget<int>(
      onMove: (d) => _dragMove(d, cell),
      onLeave: (_) => setState(() {
        _previewAnchor = null;
        _previewHand = null;
      }),
      onAcceptWithDetails: (d) {
        if (_busy) return;
        final a = _dragAnchor(d.offset, d.data, cell);
        if (a == null) return;
        _placeAt(d.data, a.x, a.y);
      },
      builder: (context, _, _) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _tapBoard(d.localPosition, cell),
        child: Container(
          key: _boardKey,
          decoration: BoxDecoration(
            color: const Color(0xFF1A130D),
            borderRadius: BorderRadius.circular(12),
            boxShadow: armedSkill == null
                ? null
                : [
                    BoxShadow(
                      color: skillColor.withValues(alpha: 0.45),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: armedSkill == null ? LoungeBlockPalette.line : skillColor,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              key: const ValueKey('lounge-game-board'),
              children: [
                for (var y = 0; y < n; y++)
                  for (var x = 0; x < n; x++)
                    Positioned(
                      left: x * cell,
                      top: y * cell,
                      width: cell,
                      height: cell,
                      child: Padding(
                        key: ValueKey('lounge-cell-$x-$y'),
                        padding: EdgeInsets.all(cell * 0.04),
                        child: _codeAt(x, y) == LoungeBlockCell.empty
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  color: hint.contains(LoungeBlockPos(x, y))
                                      ? LoungeBlockPalette.accent.withValues(
                                          alpha: 0.35,
                                        )
                                      : const Color(0xFF2B2017),
                                  borderRadius: BorderRadius.circular(
                                    cell * 0.14,
                                  ),
                                  border: hint.contains(LoungeBlockPos(x, y))
                                      ? Border.all(
                                          color: LoungeBlockPalette.accent,
                                          width: 2,
                                        )
                                      : null,
                                ),
                              )
                            : _tileAt(x, y, cell, spawnAt),
                      ),
                    ),
                for (final e in previewCells.entries)
                  if (e.key.x >= 0 &&
                      e.key.y >= 0 &&
                      e.key.x < n &&
                      e.key.y < n)
                    Positioned(
                      left: e.key.x * cell,
                      top: e.key.y * cell,
                      width: cell,
                      height: cell,
                      child: IgnorePointer(
                        child: Padding(
                          padding: EdgeInsets.all(cell * 0.04),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: previewValid
                                  ? LoungeBlockColors.of(
                                      e.value,
                                    ).withValues(alpha: 0.45)
                                  : const Color(0x66FF3B30),
                              borderRadius: BorderRadius.circular(cell * 0.14),
                              border: Border.all(
                                color: previewValid
                                    ? Colors.white70
                                    : const Color(0xFFFF6B5E),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                // 스킬 범위 미리보기(네온 하이라이트).
                for (final p in skillCells)
                  Positioned(
                    key: ValueKey('lounge-skill-preview-${p.x}-${p.y}'),
                    left: p.x * cell,
                    top: p.y * cell,
                    width: cell,
                    height: cell,
                    child: IgnorePointer(
                      child: Padding(
                        padding: EdgeInsets.all(cell * 0.03),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: skillColor.withValues(
                              alpha: p == _skillTarget ? 0.5 : 0.28,
                            ),
                            borderRadius: BorderRadius.circular(cell * 0.14),
                            border: Border.all(
                              color: skillColor,
                              width: p == _skillTarget ? 2.6 : 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: skillColor.withValues(alpha: 0.5),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                for (final f in _fx) _fxWidget(f, cell),
                for (final w in _waves) _waveWidget(w, cell),
                for (final sp in _spawns) _spawnFxWidget(sp, cell),
                for (final f in _floats) _floatWidget(f, cell),
                if (_popupToken > 0) _popupWidget(side),
                if (armedSkill != null) _skillBanner(armedSkill),
                if (armed != null &&
                    armedSkill?.kind == LoungeSkillKind.blackHole &&
                    dirTarget != null)
                  ..._directionButtons(armed, dirTarget, cell),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Offset? _centerInStack(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    final stack = _stackKey.currentContext?.findRenderObject();
    if (box is! RenderBox ||
        !box.hasSize ||
        stack is! RenderBox ||
        !stack.hasSize)
      return null;
    return box.localToGlobal(box.size.center(Offset.zero), ancestor: stack);
  }

  void _showCleanBonus(int amount) {
    _staticBonus?.cancel();
    _celebration.stop();
    final origin = _centerInStack(_boardKey);
    final destination = _centerInStack(_scoreAnchor);
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        origin != null &&
        destination != null;
    setState(() {
      _bonus = amount;
      _origin = origin;
      _destination = animate ? destination : null;
    });
    if (animate) {
      _celebration.forward(from: 0);
    } else {
      _staticBonus = Timer(const Duration(milliseconds: 1050), () {
        if (mounted) setState(() => _bonus = 0);
      });
    }
  }

  Widget _cleanCelebration() => Positioned.fill(
    child: IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final origin = _origin ?? constraints.biggest.center(Offset.zero);
          final destination = MediaQuery.disableAnimationsOf(context)
              ? null
              : _destination;
          return AnimatedBuilder(
            animation: _celebration,
            builder: (context, _) {
              final t = _celebration.value;
              final travel = destination == null
                  ? 0.0
                  : ((t - 0.27) / 0.45).clamp(0.0, 1.0);
              final pop = destination == null
                  ? 1.0
                  : Curves.easeOutBack.transform((t / 0.23).clamp(0.0, 1.0));
              final position =
                  Offset.lerp(
                    origin,
                    destination ?? origin,
                    Curves.easeInOutCubic.transform(travel),
                  )! -
                  Offset(0, 24 * math.sin(travel * math.pi));
              final scale = (0.55 + 0.45 * pop) * (1 - 0.80 * travel);
              return Stack(
                children: [
                  if (destination != null && t < 0.48)
                    for (var i = 0; i < 8; i++)
                      Positioned(
                        left:
                            origin.dx +
                            math.cos(i * math.pi / 4) * (26 + 140 * t) -
                            6,
                        top:
                            origin.dy +
                            math.sin(i * math.pi / 4) * (22 + 100 * t) -
                            6,
                        child: Opacity(
                          opacity: (1 - t / 0.48).clamp(0.0, 1.0),
                          child: const Icon(
                            Icons.auto_awesome,
                            size: 12,
                            color: _gold,
                          ),
                        ),
                      ),
                  if (travel < 1)
                    Positioned(
                      left: position.dx - 90,
                      top: position.dy - 40,
                      width: 180,
                      height: 80,
                      child: Transform.scale(
                        scaleX:
                            scale *
                            (destination != null && t < 0.23
                                ? 1 + 0.16 * (1 - t / 0.23)
                                : 1),
                        scaleY: scale,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'CLEAN BONUS',
                                  softWrap: false,
                                  style: TextStyle(
                                    color: _gold,
                                    fontSize: 12,
                                    height: 1,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                    shadows: _cleanShadows,
                                  ),
                                ),
                                Text(
                                  '+${formatLoungeScore(_bonus)}',
                                  key: const ValueKey('lounge-clean-flight'),
                                  softWrap: false,
                                  style: const TextStyle(
                                    color: _gold,
                                    fontSize: 36,
                                    height: 1,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                    shadows: _cleanShadows,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    ),
  );

  Widget _pulseScore(Widget value) => AnimatedBuilder(
    animation: _celebration,
    child: value,
    builder: (context, child) {
      if (_bonus == 0 ||
          _destination == null ||
          MediaQuery.disableAnimationsOf(context))
        return child!;
      final phase = ((_celebration.value - 0.72) / 0.28).clamp(0.0, 1.0);
      if (phase == 0 || phase == 1) return child!;
      return Transform.scale(
        key: const ValueKey('lounge-clean-score-pulse'),
        scale: 1 + 0.20 * math.sin(phase * math.pi),
        child: child!,
      );
    },
  );

  Widget _bestScoreBurst() => Positioned.fill(
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey('best-announce-$_bestAnnounceToken'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1800),
        onEnd: () {
          if (mounted) setState(() => _bestAnnounceToken = 0);
        },
        builder: (context, t, _) {
          final appear = Curves.easeOutBack.transform(
            (t / 0.22).clamp(0.0, 1.0),
          );
          final fade = t < 0.72 ? 1.0 : (1 - (t - 0.72) / 0.28).clamp(0.0, 1.0);
          final pulse = 1 + 0.04 * math.sin(t * math.pi * 6);
          return Opacity(
            opacity: fade,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFD25A).withValues(alpha: 0.32 * fade),
                    const Color(0x00FFD25A),
                  ],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(320, 320),
                    painter: _BestScoreBurstPainter(t: t, fade: fade),
                  ),
                  Transform.scale(
                    scale: (0.62 + 0.38 * appear) * pulse,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '최고점수 갱신!',
                          key: ValueKey('lounge-game-best-announce'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFFF3C4),
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(color: Color(0xFFFFD25A), blurRadius: 28),
                              Shadow(color: Colors.black, blurRadius: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${formatLoungeScore(_engine.score)}점',
                          style: const TextStyle(
                            color: Color(0xFFFFD25A),
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 6),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _tileAt(
    int x,
    int y,
    double cell,
    Map<LoungeBlockPos, _Spawn> spawnAt,
  ) {
    final code = _codeAt(x, y);
    final tile = LoungeBlockTile(
      code: code,
      lantern: _lanternAt(x, y),
      size: cell,
    );
    final sp = spawnAt[LoungeBlockPos(x, y)];
    if (sp == null || !LoungeBlockCell.isObstacle(code)) return tile;
    return LoungeObstacleDrop(
      key: ValueKey('lounge-spawn-drop-$x-$y-${sp.id}'),
      steel: sp.steel,
      delayMs: sp.delayMs,
      lift: math.min(20.0, cell * 0.45) + cell * 0.1,
      child: tile,
    );
  }

  Widget _spawnFxWidget(_Spawn sp, double cell) {
    final preMs = sp.landMs;
    final total = preMs + sp.fxMs;
    return Positioned(
      key: ValueKey('lounge-spawn-fx-${sp.pos.x}-${sp.pos.y}'),
      left: sp.pos.x * cell - cell * 0.7,
      top: sp.pos.y * cell - cell * 0.7,
      width: cell * 2.4,
      height: cell * 2.4,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: -preMs / sp.fxMs, end: 1),
          duration: Duration(milliseconds: total),
          onEnd: () {
            if (mounted) {
              setState(() => _spawns.removeWhere((x) => x.id == sp.id));
            }
          },
          builder: (context, t, _) => t <= 0
              ? const SizedBox.shrink()
              : CustomPaint(
                  painter: LoungeObstacleSpawnPainter(
                    t: t,
                    steel: sp.steel,
                    seed: sp.id,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _waveWidget(_Wave w, double cell) => Positioned(
    key: ValueKey('wave-${w.id}'),
    left: w.center.dx - cell * 2.5,
    top: w.center.dy - cell * 2.5,
    width: cell * 5,
    height: cell * 5,
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: -w.delay, end: 1),
        duration: Duration(
          milliseconds: (LoungeBlockClearFxSpec.waveMs * (1 + w.delay)).round(),
        ),
        onEnd: () {
          if (mounted) setState(() => _waves.removeWhere((x) => x.id == w.id));
        },
        builder: (context, t, _) => t <= 0
            ? const SizedBox.shrink()
            : CustomPaint(
                painter: LoungeShockwavePainter(
                  t: t,
                  color: w.color,
                  power: w.power.clamp(0.8, 2.0),
                ),
              ),
      ),
    ),
  );

  Widget _floatWidget(_Float f, double cell) => Positioned(
    key: ValueKey('float-${f.id}'),
    left: f.center.dx - cell * 3,
    top: f.center.dy - f.size,
    width: cell * 6,
    height: f.size * 2,
    child: IgnorePointer(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: LoungeFloatingText(
            text: f.text,
            color: f.color,
            fontSize: f.size,
            delay: Duration(milliseconds: f.delayMs),
            onEnd: () {
              if (mounted) {
                setState(() => _floats.removeWhere((x) => x.id == f.id));
              }
            },
          ),
        ),
      ),
    ),
  );

  Widget _popupWidget(double side) => Positioned.fill(
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey('popup-$_popupToken'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        builder: (context, t, _) => Opacity(
          opacity: t < 0.75 ? 1 : (1 - (t - 0.75) / 0.25).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -16 * t),
            child: Center(
              child: Text(
                _popupText,
                key: const ValueKey('lounge-game-popup'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LoungeBlockPalette.ink,
                  fontSize: side * 0.05,
                  fontWeight: FontWeight.w900,
                  shadows: const [Shadow(color: Colors.black, blurRadius: 6)],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _fxWidget(_Fx f, double cell) {
    final dur = switch (f.kind) {
      _FxKind.burst => LoungeBlockClearFxSpec.burstMs,
      _FxKind.crack => LoungeBlockClearFxSpec.crackMs,
      _FxKind.convert => 480,
    };
    return Positioned(
      key: ValueKey('fx-${f.id}'),
      left: f.pos.x * cell - cell * 0.7,
      top: f.pos.y * cell - cell * 0.7,
      width: cell * 2.4,
      height: cell * 2.4,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: -f.delay, end: 1),
          duration: Duration(milliseconds: (dur * (1 + f.delay)).round()),
          onEnd: () {
            if (mounted) setState(() => _fx.removeWhere((x) => x.id == f.id));
          },
          builder: (context, t, _) {
            if (t <= 0) return const SizedBox.shrink();
            return CustomPaint(
              painter: switch (f.kind) {
                _FxKind.burst => LoungeTileBurstPainter(
                  t: t,
                  color: LoungeBlockColors.of(f.code),
                  seed: f.id,
                  kind: _fxKindOf(f.code),
                  power: f.power,
                ),
                _FxKind.crack => LoungeSteelCrackPainter(t: t, seed: f.id),
                _FxKind.convert => LoungeConvertGlowPainter(
                  t: t,
                  color: f.color ?? LoungeBlockColors.of(f.code),
                ),
              },
            );
          },
        ),
      ),
    );
  }

  Widget _skillBanner(LoungeEquippedSkill s) {
    final color = LoungeSkillVisuals.colorOf(s.kind);
    final needDir = s.kind == LoungeSkillKind.blackHole && _skillTarget != null;
    final text = needDir
        ? '화살표를 눌러 끌어당길 방향을 골라요.'
        : (_skillTarget != null && s.kind.targeting == LoungeSkillTargeting.cell
              ? '같은 칸을 한 번 더 누르면 발동!'
              : s.kind.guide);
    return Positioned(
      top: 6,
      left: 6,
      right: 6,
      child: Container(
        key: const ValueKey('lounge-skill-banner'),
        padding: const EdgeInsets.fromLTRB(10, 5, 4, 5),
        decoration: BoxDecoration(
          color: const Color(0xE6120E26),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.9), width: 1.4),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            Icon(LoungeSkillVisuals.iconOf(s.kind), color: color, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${s.kind.title} ${math.max(1, _engine.skillStage)}단계 · $text',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(
              width: 28,
              height: 28,
              child: IconButton(
                key: const ValueKey('lounge-skill-cancel'),
                padding: EdgeInsets.zero,
                tooltip: '스킬 취소',
                onPressed: _cancelSkill,
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white70,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _directionButtons(int armed, LoungeBlockPos t, double cell) {
    const n = LoungeBlockRules.boardSize;
    final color = LoungeSkillVisuals.colorOf(LoungeSkillKind.blackHole);
    final size = math.max(30.0, cell * 0.8);
    Widget btn(LoungeSkillDir d, IconData icon) {
      final (vx, vy) = loungeSkillDirVector(d);
      final cx = ((t.x + 0.5 + vx) * cell).clamp(size / 2, n * cell - size / 2);
      final cy = ((t.y + 0.5 + vy) * cell).clamp(
        size / 2 + 34,
        n * cell - size / 2,
      );
      return Positioned(
        left: cx - size / 2,
        top: cy - size / 2,
        width: size,
        height: size,
        child: Material(
          color: const Color(0xEE1A0F33),
          shape: CircleBorder(side: BorderSide(color: color, width: 2)),
          child: InkWell(
            key: ValueKey('lounge-skill-dir-${d.name}'),
            customBorder: const CircleBorder(),
            onTap: () => _cast(armed, target: t, dir: d),
            child: Icon(icon, color: Colors.white, size: size * 0.6),
          ),
        ),
      );
    }

    return [
      btn(LoungeSkillDir.up, Icons.keyboard_arrow_up_rounded),
      btn(LoungeSkillDir.down, Icons.keyboard_arrow_down_rounded),
      btn(LoungeSkillDir.left, Icons.keyboard_arrow_left_rounded),
      btn(LoungeSkillDir.right, Icons.keyboard_arrow_right_rounded),
    ];
  }

  LoungeBlockPos? _dragAnchor(Offset globalTopLeft, int hand, double cell) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || hand >= _engine.hand.length) return null;
    final p = _engine.hand[hand];
    final local = box.globalToLocal(globalTopLeft);
    return loungeDragAnchor(
      topLeftXCells: local.dx / cell,
      topLeftYCells: local.dy / cell,
      pieceWidth: p.width,
      pieceHeight: p.height,
    );
  }

  void _dragMove(DragTargetDetails<int> d, double cell) {
    if (_engine.gameOver || _busy) return;
    final a = _dragAnchor(d.offset, d.data, cell);
    if (a == null) return;
    if (a == _previewAnchor && _previewHand == d.data) return;
    setState(() {
      _previewAnchor = a;
      _previewHand = d.data;
    });
  }

  Widget _buildPanel(double boardCell) {
    final player = _player;
    final b = _engine.boosts;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LoungeBlockPalette.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LoungeBlockPalette.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: LayoutBuilder(
          builder: (context, c) {
            final handCell = math.min(22.0, (c.maxWidth - 40) / 3 / 3.4);
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      KeyedSubtree(
                        key: _profileKey,
                        child: LoungeBlockProfileAvatar.player(
                          player,
                          key: const ValueKey('lounge-game-profile-photo'),
                          height: 58,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              player.name,
                              key: const ValueKey('lounge-game-player-name'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: LoungeBlockPalette.ink,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const LoungeOrbChip(dense: true),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('lounge-game-quit'),
                        tooltip: '그만하기',
                        onPressed: _engine.gameOver ? null : _quit,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: LoungeBlockPalette.soft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_isSpeed) ...[
                    _speedStatus(),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    children: [
                      _Stat(
                        label: '점수',
                        value: formatLoungeScore(_engine.score),
                        valueKey: 'lounge-game-score',
                        valueAnchor: _scoreAnchor,
                        decorateValue: _pulseScore,
                      ),
                      const SizedBox(width: 6),
                      _Stat(
                        label: '장애물',
                        value:
                            '${_engine.turnsUntilStones}턴 · Lv.${_engine.wave}',
                        valueKey: 'lounge-game-stone-turns',
                        valueColor: _engine.steelChance > 0
                            ? const Color(0xFFBFE3FF)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSkillBar(),
                  const SizedBox(height: 8),
                  const Text(
                    '손패 (누르면 고르고, 한 번 더 누르면 돌려요)',
                    style: TextStyle(
                      color: LoungeBlockPalette.soft,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      for (var i = 0; i < _engine.hand.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(child: _handSlot(i, handCell, boardCell)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _PanelButton(
                        keyName: 'lounge-game-rotate',
                        icon: Icons.rotate_right_rounded,
                        label: '돌리기',
                        onTap: _engine.gameOver ? null : _rotateSelected,
                      ),
                      _PanelButton(
                        keyName: 'lounge-game-shuffle',
                        icon: Icons.shuffle_rounded,
                        label: '바꾸기 ${_engine.shufflesLeft}',
                        onTap: _engine.shufflesLeft > 0 && !_engine.gameOver
                            ? _shuffle
                            : null,
                      ),
                      _PanelButton(
                        keyName: 'lounge-game-hint',
                        icon: Icons.lightbulb_outline_rounded,
                        label: '힌트 ${_engine.hintsLeft}',
                        onTap: _engine.hintsLeft > 0 && !_engine.gameOver
                            ? _hint
                            : null,
                      ),
                    ],
                  ),
                  if (!_engine.gameOver && !_engine.hasAnyMove)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _engine.canUseSkill && _engine.shufflesLeft <= 0
                            ? '놓을 곳이 없어요! 스킬로 자리를 만들어 보세요.'
                            : '놓을 곳이 없어요! 「바꾸기」로 손패를 새로 받아 보세요.',
                        key: const ValueKey('lounge-game-stuck'),
                        style: const TextStyle(
                          color: LoungeBlockPalette.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    '능력치 강화: 장애물 ${_engine.currentInterval}턴마다 · 콤보 ×${b.comboBoost.toStringAsFixed(2)} · '
                    '콤보 충전 ×${b.comboSkillChargeBoost.toStringAsFixed(2)} · '
                    '등불 ${(b.lanternChance * 100).round()}% · 충전 ×${b.skillChargeRate.toStringAsFixed(2)}',
                    key: const ValueKey('lounge-game-boosts'),
                    style: const TextStyle(
                      color: LoungeBlockPalette.soft,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSkillBar() {
    final stage = _engine.skillStage;
    final ready = _engine.canUseSkill && !_busy;
    return Container(
      key: const ValueKey('lounge-skill-bar'),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B1538), Color(0xFF120E26)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ready ? const Color(0xFF7CE7FF) : const Color(0xFF3A3466),
          width: ready ? 1.6 : 1,
        ),
        boxShadow: ready
            ? const [BoxShadow(color: Color(0x557CE7FF), blurRadius: 10)]
            : null,
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoungeSkillGaugeRing(
                key: const ValueKey('lounge-skill-gauge'),
                ratio: _engine.skillGaugeRatio,
                stage: stage,
                size: 58,
              ),
              const SizedBox(height: 2),
              Text(
                stage >= 3
                    ? 'MAX'
                    : '${(_engine.skillStageProgress * 100).round()}%',
                key: const ValueKey('lounge-skill-gauge-label'),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          for (var i = 0; i < LoungeSkillRules.maxEquipped; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: i < _skills.length
                  ? _SkillButton(
                      skill: _skills[i],
                      armed: _armed == i,
                      enabled: ready,
                      onTap: () => _pressSkill(i),
                    )
                  : const _EmptySkillSlot(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _handSlot(int i, double cell, double boardCell) {
    final p = _engine.hand[i];
    final selected = i == _selected && _armed == null;
    final view = LoungeBlockPieceView(piece: p, cell: cell);
    // 손가락에 가리지 않게 살짝 들어 올린다(1칸 높이 타일은 낮게: 맨 아래줄 보정).
    final lift = boardCell * loungeDragLiftCells(p.height);
    return GestureDetector(
      key: ValueKey('lounge-hand-$i'),
      onTap: _engine.gameOver || _busy
          ? null
          : () => setState(() {
              _armed = null;
              _skillTarget = null;
              if (_selected == i) {
                _engine.rotateHand(i);
              } else {
                _selected = i;
              }
              _hintCells = const [];
            }),
      child: Draggable<int>(
        data: i,
        maxSimultaneousDrags: _engine.gameOver || _busy ? 0 : 1,
        dragAnchorStrategy: (d, ctx, pos) =>
            Offset(p.width * boardCell / 2, p.height * boardCell / 2 + lift),
        feedback: Opacity(
          opacity: 0.85,
          child: LoungeBlockPieceView(piece: p, cell: boardCell),
        ),
        onDragStarted: () => setState(() {
          _selected = i;
          _armed = null;
          _skillTarget = null;
        }),
        onDraggableCanceled: (_, _) => setState(() {
          _previewAnchor = null;
          _previewHand = null;
        }),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: _slotFrame(view, selected),
        ),
        child: _slotFrame(view, selected),
      ),
    );
  }

  Widget _slotFrame(Widget child, bool selected) => Container(
    height: 86,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: LoungeBlockPalette.panelSoft,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: selected ? LoungeBlockPalette.accent : LoungeBlockPalette.line,
        width: selected ? 2.4 : 1,
      ),
    ),
    child: child,
  );

  Widget _speedStatus() {
    final clock = '${_speedSeconds ~/ 60}:${(_speedSeconds % 60).toString().padLeft(2, '0')}';
    final phase = _engine.speed!.phase;
    final boost = phase.multiplier == 2;
    return Text(
      '스피드 · $clock · ${phase.colors}색 · ×${boost ? 2 : 1}',
      key: const ValueKey('lounge-speed-status'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w900,
        color: boost ? _gold : LoungeBlockPalette.ink,
      ),
    );
  }

  Widget _buildResult(int best) {
    final r = _result;
    final isNew = r?.isNewBest ?? false;
    return ColoredBox(
      color: const Color(0xB3000000),
      child: Center(
        child: Container(
          key: const ValueKey('lounge-game-result'),
          width: 460,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          decoration: BoxDecoration(
            color: LoungeBlockPalette.panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LoungeBlockPalette.accent, width: 2),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isSpeed
                      ? (_speedTimedOut ? '스피드 · 시간 종료!' : '스피드 · 한 판 끝!')
                      : '한 판 끝!',
                  style: const TextStyle(
                    color: LoungeBlockPalette.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatLoungeScore(_engine.score)}점',
                  key: const ValueKey('lounge-result-score'),
                  style: const TextStyle(
                    color: LoungeBlockPalette.accent,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (isNew)
                  const Text(
                    '새 최고 기록이에요!',
                    key: ValueKey('lounge-result-new-best'),
                    style: TextStyle(
                      color: LoungeBlockPalette.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${_isSpeed ? '' : '최고 점수 ${formatLoungeScore(r?.bestScore ?? best)}점 · '}'
                  '최고 콤보 ${_engine.maxCombo} · 깬 블록 ${_engine.blocksCleared}개 · 위험도 Lv.${_engine.wave}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: LoungeBlockPalette.soft,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isSpeed
                      ? '스피드 점수는 일반 랭킹에 반영되지 않아요.'
                      : r == null
                      ? '랭킹보드에 올리는 중…'
                      : (r.synced
                            ? '랭킹보드에 올렸어요.'
                            : '기기에 기록했어요. 인터넷·로그인이 되면 랭킹보드에 올라가요.'),
                  key: const ValueKey('lounge-result-sync'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: LoungeBlockPalette.soft,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (!_isSpeed)
                    OutlinedButton.icon(
                      key: const ValueKey('lounge-game-ranking'),
                      onPressed: r == null
                          ? null
                          : () => showLoungeBlockRankingDialog(
                              context,
                              highlightScore: _engine.score,
                            ),
                      icon: const Icon(Icons.emoji_events_rounded),
                      label: const Text('랭킹보드'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LoungeBlockPalette.ink,
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('lounge-game-tile-upgrade'),
                      onPressed: () => openLoungeTileUpgradeScreen(context),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('능력치 강화'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LoungeBlockPalette.ink,
                      ),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('lounge-game-again'),
                      onPressed: () =>
                          startLoungeBlockRun(context, ref, replace: true, speedMode: _isSpeed),
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(
                        loungeBlockAgainButtonLabel(
                          adminFree: ref.watch(horongOrbAdminBypassProvider),
                          freeRemaining: ref.watch(
                            loungeBlockFreePlaysRemainingProvider,
                          ),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: LoungeBlockPalette.accent,
                        foregroundColor: LoungeBlockPalette.bg,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('lounge-game-exit'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text(
                        '휴게실로',
                        style: TextStyle(color: LoungeBlockPalette.ink),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkillButton extends StatelessWidget {
  const _SkillButton({
    required this.skill,
    required this.armed,
    required this.enabled,
    required this.onTap,
  });

  final LoungeEquippedSkill skill;
  final bool armed;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = LoungeSkillVisuals.colorOf(skill.kind);
    final active = enabled || armed;
    return Semantics(
      button: true,
      label: '${skill.kind.title} 스킬 Lv.${skill.level}',
      child: GestureDetector(
        key: ValueKey('lounge-skill-btn-${skill.kind.id}'),
        onTap: active ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            color: armed
                ? color.withValues(alpha: 0.28)
                : const Color(0xFF0E0B22),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: armed
                  ? Colors.white
                  : (active ? color : color.withValues(alpha: 0.3)),
              width: armed ? 2.2 : 1.3,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: armed ? 0.75 : 0.4),
                      blurRadius: armed ? 14 : 8,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: active ? 0.9 : 0.3),
                      color.withValues(alpha: active ? 1 : 0.35),
                      color.withValues(alpha: 0.05),
                    ],
                    stops: const [0, 0.45, 1],
                  ),
                ),
                child: Icon(
                  LoungeSkillVisuals.iconOf(skill.kind),
                  size: 19,
                  color: skill.kind == LoungeSkillKind.whiteHole
                      ? const Color(0xFF3A4A7A)
                      : Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${skill.kind.title} Lv.${skill.level}',
                    style: TextStyle(
                      color: active ? Colors.white : Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySkillSlot extends StatelessWidget {
  const _EmptySkillSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: const Color(0xFF0E0B22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF3A3466)),
      ),
      child: const Center(
        child: Icon(Icons.add_rounded, color: Color(0xFF3A3466)),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.valueKey,
    this.valueColor,
    this.valueAnchor,
    this.decorateValue,
  });

  final String label;
  final String value;
  final String valueKey;
  final Color? valueColor;
  final Key? valueAnchor;
  final Widget Function(Widget)? decorateValue;

  @override
  Widget build(BuildContext context) {
    final valueText = Text(
      value,
      key: ValueKey(valueKey),
      style: TextStyle(
        color: valueColor ?? LoungeBlockPalette.ink,
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    );
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: LoungeBlockPalette.panelSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LoungeBlockPalette.soft,
                fontSize: 11,
              ),
            ),
            FittedBox(
              key: valueAnchor,
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: decorateValue?.call(valueText) ?? valueText,
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({
    required this.keyName,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String keyName;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: ValueKey(keyName),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: LoungeBlockPalette.ink,
        side: const BorderSide(color: LoungeBlockPalette.line),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// 손패 하나를 그린다.
class LoungeBlockPieceView extends StatelessWidget {
  const LoungeBlockPieceView({
    super.key,
    required this.piece,
    required this.cell,
  });

  final LoungeBlockPiece piece;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: piece.width * cell,
      height: piece.height * cell,
      child: Stack(
        children: [
          for (var i = 0; i < piece.cells.length; i++)
            Positioned(
              left: piece.cells[i].x * cell,
              top: piece.cells[i].y * cell,
              width: cell,
              height: cell,
              child: Padding(
                padding: EdgeInsets.all(cell * 0.04),
                child: LoungeBlockTile(
                  code: piece.colors[i],
                  lantern: piece.lanterns[i],
                  size: cell,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 블록 한 칸(색 블록·바위·강철·금 간 강철·등불).
class LoungeBlockTile extends StatelessWidget {
  const LoungeBlockTile({
    super.key,
    required this.code,
    required this.size,
    this.lantern = false,
  });

  final int code;
  final double size;
  final bool lantern;

  @override
  Widget build(BuildContext context) {
    final rock = code == LoungeBlockCell.stone;
    final steel =
        code == LoungeBlockCell.steel || code == LoungeBlockCell.crackedSteel;
    final cracked = code == LoungeBlockCell.crackedSteel;
    final base = LoungeBlockColors.of(code);
    return DecoratedBox(
      decoration: loungeBlockTileDecoration(
        code: code,
        size: size,
        lantern: lantern,
      ),
      child: rock
          ? CustomPaint(painter: LoungeStoneCrackPainter())
          : steel
          ? CustomPaint(painter: LoungeSteelPainter(cracked: cracked))
          : lantern
          ? CustomPaint(
              key: const ValueKey('lounge-lantern-symbol'),
              painter: LoungeLanternPainter(base: base),
            )
          : Center(
              child: Text(
                LoungeBlockColors.glyphs[code - 1],
                style: TextStyle(
                  fontSize: size * 0.32,
                  color: Colors.white.withValues(alpha: 0.55),
                  height: 1,
                ),
              ),
            ),
    );
  }
}

/// 개인·대결 모드가 함께 쓰는 블록 외형이다.
BoxDecoration loungeBlockTileDecoration({
  required int code,
  required double size,
  bool lantern = false,
}) {
  final steel =
      code == LoungeBlockCell.steel || code == LoungeBlockCell.crackedSteel;
  final base = LoungeBlockColors.of(code);
  final light = Color.lerp(base, Colors.white, steel ? 0.55 : 0.35)!;
  final dark = Color.lerp(base, Colors.black, steel ? 0.4 : 0.25)!;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: steel ? [light, base, dark, base] : [light, base, dark],
      stops: steel ? const [0, 0.35, 0.7, 1] : null,
    ),
    borderRadius: BorderRadius.circular(size * (steel ? 0.1 : 0.16)),
    border: Border.all(
      color: lantern
          ? const Color(0xFFFFC928)
          : (steel ? const Color(0xFF3C4A56) : dark),
      width: lantern ? math.max(2.0, size * 0.06) : (steel ? 2 : 1),
    ),
    boxShadow: lantern
        ? const [
            BoxShadow(
              color: Color(0xCCFFB300),
              blurRadius: 10,
              spreadRadius: 1.5,
            ),
            BoxShadow(color: Color(0x66FFF3C4), blurRadius: 3),
          ]
        : null,
  );
}

/// [LoungeBlockTile]과 같은 모양을 CustomPainter 기반 보드에도 그린다.
void paintLoungeBlockTile(
  Canvas canvas,
  Rect rect,
  int code, {
  bool lantern = false,
  bool glyph = true,
  double alpha = 1,
}) {
  if (rect.isEmpty || alpha <= 0 || code == LoungeBlockCell.empty) return;
  final size = rect.shortestSide;
  canvas.save();
  if (alpha < 1) {
    canvas.saveLayer(
      rect.inflate(size * 0.28),
      Paint()..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
  }
  final decoration = loungeBlockTileDecoration(
    code: code,
    size: size,
    lantern: lantern,
  );
  final boxPainter = decoration.createBoxPainter();
  boxPainter.paint(canvas, rect.topLeft, ImageConfiguration(size: rect.size));
  boxPainter.dispose();

  canvas.save();
  canvas.translate(rect.left, rect.top);
  final paintSize = rect.size;
  if (code == LoungeBlockCell.stone) {
    LoungeStoneCrackPainter().paint(canvas, paintSize);
  } else if (code == LoungeBlockCell.steel ||
      code == LoungeBlockCell.crackedSteel) {
    LoungeSteelPainter(
      cracked: code == LoungeBlockCell.crackedSteel,
    ).paint(canvas, paintSize);
  } else if (lantern) {
    LoungeLanternPainter(
      base: LoungeBlockColors.of(code),
    ).paint(canvas, paintSize);
  } else if (glyph) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: LoungeBlockColors.glyphs[code - 1],
        style: TextStyle(
          fontSize: size * 0.32,
          color: Colors.white.withValues(alpha: 0.55),
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        (paintSize.width - textPainter.width) / 2,
        (paintSize.height - textPainter.height) / 2,
      ),
    );
  }
  canvas.restore();
  if (alpha < 1) canvas.restore();
  canvas.restore();
}

/// 호롱 등불 타일 심볼: 황금 이중 테두리(안쪽 선) + 따뜻한 광채 + 큼직한 호롱 실루엣과 불꽃 + 반짝 하이라이트.
/// 바탕은 블록 색 그대로 두어 같은 색 매치를 한눈에 볼 수 있다.
class LoungeLanternPainter extends CustomPainter {
  LoungeLanternPainter({required this.base});

  final Color base;

  static const _gold = Color(0xFFFFC928);
  static const _goldDeep = Color(0xFF8A5A00);
  static const _paper = Color(0xFFFFF4D6);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final c = Offset(w / 2, h * 0.54);

    // 안쪽 황금 테두리(바깥 테두리와 함께 이중 테두리).
    final inset = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.09, h * 0.09, w * 0.82, h * 0.82),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(
      inset,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * 0.035)
        ..color = _gold.withValues(alpha: 0.9),
    );

    // 따뜻한 광채.
    canvas.drawCircle(
      c,
      w * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE08A).withValues(alpha: 0.85),
            const Color(0x00FFC928),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.42)),
    );

    // 고리 + 뚜껑.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.04)
      ..color = _goldDeep;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.2),
        width: w * 0.16,
        height: h * 0.12,
      ),
      math.pi,
      math.pi,
      false,
      line,
    );
    final cap = Path()
      ..moveTo(w * 0.36, h * 0.3)
      ..lineTo(w * 0.64, h * 0.3)
      ..lineTo(w * 0.7, h * 0.36)
      ..lineTo(w * 0.3, h * 0.36)
      ..close();
    canvas.drawPath(cap, Paint()..color = _goldDeep);

    // 몸통(종이 갓) + 살.
    final body = Rect.fromLTRB(w * 0.29, h * 0.35, w * 0.71, h * 0.76);
    final bodyR = RRect.fromRectAndRadius(body, Radius.circular(w * 0.16));
    canvas.drawRRect(bodyR, Paint()..color = _paper.withValues(alpha: 0.92));
    canvas.drawRRect(
      bodyR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * 0.035)
        ..color = _goldDeep,
    );
    final rib = Paint()
      ..strokeWidth = math.max(0.8, w * 0.02)
      ..color = Color.lerp(base, Colors.black, 0.25)!.withValues(alpha: 0.75);
    for (final fx in [0.4, 0.6]) {
      canvas.drawLine(
        Offset(w * fx, body.top + h * 0.03),
        Offset(w * fx, body.bottom - h * 0.03),
        rib,
      );
    }

    // 받침.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.36, h * 0.76, w * 0.64, h * 0.82),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = _goldDeep,
    );

    // 불꽃(주황 → 노랑 → 흰 심지).
    final fc = Offset(w / 2, h * 0.58);
    Path flame(double k) => Path()
      ..moveTo(fc.dx, fc.dy - h * 0.15 * k)
      ..quadraticBezierTo(
        fc.dx + w * 0.11 * k,
        fc.dy - h * 0.02 * k,
        fc.dx,
        fc.dy + h * 0.09 * k,
      )
      ..quadraticBezierTo(
        fc.dx - w * 0.11 * k,
        fc.dy - h * 0.02 * k,
        fc.dx,
        fc.dy - h * 0.15 * k,
      )
      ..close();
    canvas.drawPath(flame(1), Paint()..color = const Color(0xFFFF7A1A));
    canvas.drawPath(flame(0.68), Paint()..color = const Color(0xFFFFD23F));
    canvas.drawPath(flame(0.34), Paint()..color = Colors.white);

    // 반짝 하이라이트(왼쪽 위 4각 별).
    final sp = Offset(w * 0.22, h * 0.22);
    final r = w * 0.09;
    final star = Path()
      ..moveTo(sp.dx, sp.dy - r)
      ..quadraticBezierTo(sp.dx, sp.dy, sp.dx + r, sp.dy)
      ..quadraticBezierTo(sp.dx, sp.dy, sp.dx, sp.dy + r)
      ..quadraticBezierTo(sp.dx, sp.dy, sp.dx - r, sp.dy)
      ..quadraticBezierTo(sp.dx, sp.dy, sp.dx, sp.dy - r)
      ..close();
    canvas.drawPath(
      star,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
  }

  @override
  bool shouldRepaint(covariant LoungeLanternPainter old) => old.base != base;
}

class LoungeStoneCrackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF3E3830)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(s.width * 0.2, s.height * 0.25)
      ..lineTo(s.width * 0.45, s.height * 0.45)
      ..lineTo(s.width * 0.38, s.height * 0.7)
      ..moveTo(s.width * 0.45, s.height * 0.45)
      ..lineTo(s.width * 0.78, s.height * 0.55);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 강철판: 리벳 4개 + 광택 띠, 금이 가면 균열선.
class LoungeSteelPainter extends CustomPainter {
  LoungeSteelPainter({required this.cracked});

  final bool cracked;

  @override
  void paint(Canvas canvas, Size s) {
    final rivet = Paint()..color = const Color(0xFF2F3A44);
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.55);
    final r = s.width * 0.06;
    for (final o in [
      Offset(s.width * 0.2, s.height * 0.2),
      Offset(s.width * 0.8, s.height * 0.2),
      Offset(s.width * 0.2, s.height * 0.8),
      Offset(s.width * 0.8, s.height * 0.8),
    ]) {
      canvas.drawCircle(o, r, rivet);
      canvas.drawCircle(o - Offset(r * 0.35, r * 0.35), r * 0.4, shine);
    }
    canvas.drawLine(
      Offset(s.width * 0.18, s.height * 0.62),
      Offset(s.width * 0.62, s.height * 0.18),
      Paint()
        ..strokeWidth = s.width * 0.07
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.28),
    );
    if (!cracked) return;
    final path = Path()
      ..moveTo(s.width * 0.5, s.height * 0.05)
      ..lineTo(s.width * 0.42, s.height * 0.35)
      ..lineTo(s.width * 0.58, s.height * 0.52)
      ..lineTo(s.width * 0.46, s.height * 0.95)
      ..moveTo(s.width * 0.58, s.height * 0.52)
      ..lineTo(s.width * 0.9, s.height * 0.62)
      ..moveTo(s.width * 0.42, s.height * 0.35)
      ..lineTo(s.width * 0.12, s.height * 0.42);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFF1C242B),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFFFD27A).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant LoungeSteelPainter old) =>
      old.cracked != cracked;
}

class _BestScoreBurstPainter extends CustomPainter {
  _BestScoreBurstPainter({required this.t, required this.fade});

  final double t;
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = size.shortestSide * 0.48;
    for (var i = 0; i < 3; i++) {
      final p = ((t - i * 0.08) / 0.7).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final r = maxR * (0.25 + 0.9 * Curves.easeOut.transform(p));
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 - i * 0.7
          ..color = const Color(
            0xFFFFE08A,
          ).withValues(alpha: (1 - p) * 0.85 * fade),
      );
    }
    final rng = math.Random(7);
    for (var i = 0; i < 16; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final dist =
          maxR *
          (0.2 + 0.85 * Curves.easeOutCubic.transform(t.clamp(0.0, 1.0)));
      final spark = c + Offset(math.cos(a), math.sin(a)) * dist;
      final s = 2.0 + rng.nextDouble() * 3.2;
      canvas.drawCircle(
        spark,
        s * (1 - t * 0.35),
        Paint()
          ..color =
              (i.isEven ? const Color(0xFFFFF3C4) : const Color(0xFFFFD25A))
                  .withValues(alpha: 0.9 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BestScoreBurstPainter old) =>
      old.t != t || old.fade != fade;
}
