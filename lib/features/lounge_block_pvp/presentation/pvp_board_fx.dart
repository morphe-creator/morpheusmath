/// 대전 화면 내 보드의 타일 연출. 개인모드(`lounge_block_game_screen.dart`)와 같은 효과를 그대로 쓴다.
///
/// - 깨지는 칸: 섬광 → 부풀며 사라짐 → 색 파편([LoungeTileBurstPainter])
/// - 금 간 강철: 균열·스파크([LoungeSteelCrackPainter])
/// - 여러 칸이 깨질 때 중심 충격파([LoungeShockwavePainter]), 점수·콤보·STEEL BREAK 떠오르는 글자
/// - 함정(벽돌·금속)이 떨어질 때: 위에서 낙하 → 쿵 착지 바운스([LoungeObstacleDrop]) + 착지 이펙트
///   ([LoungeObstacleSpawnPainter]) + 금속은 STEEL! 글자와 흔들림
///
/// 연출 길이·지연·세기는 개인모드 화면과 같은 값이다. 보드 그림 자체는 대전 전용 스프라이트를 그대로 쓴다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_game_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';

/// 한 번 놓은 뒤 화면이 해야 할 흔들림(없으면 null)과 소리 목록.
class PvpFxPlan {
  const PvpFxPlan({this.shake = 0, this.shakeDelay = Duration.zero, this.sounds = const []});

  /// 0..1. 0이면 흔들지 않는다.
  final double shake;
  final Duration shakeDelay;

  /// (소리, 지연). 개인모드와 같은 소리·타이밍.
  final List<(LoungeBlockSound, Duration)> sounds;
}

enum _FxKind { burst, crack }

class _Fx {
  _Fx(this.id, this.pos, this.kind, this.code, {this.power = 1, this.delay = 0});
  final int id;
  final LoungeBlockPos pos;
  final _FxKind kind;
  final int code;
  final double power;
  final double delay;
}

class _Wave {
  _Wave(this.id, this.center, this.color, this.power, {this.delay = 0});
  final int id;
  final Offset center;
  final Color color;
  final double power;
  final double delay;
}

class _Float {
  _Float(this.id, this.text, this.center, this.color, this.size, {this.delayMs = 0});
  final int id;
  final String text;
  final Offset center;
  final Color color;
  final double size;
  final int delayMs;
}

/// 새로 떨어진 함정 한 칸의 등장 연출(개인모드 `_Spawn`과 같다).
class _Spawn {
  _Spawn(this.id, this.pos, this.code, this.delayMs);
  final int id;
  final LoungeBlockPos pos;
  final int code;
  final int delayMs;

  bool get steel => code == LoungeBlockCell.steel || code == LoungeBlockCell.crackedSteel;
  int get dropMs => loungeSpawnDropDuration(steel: steel).inMilliseconds;
  int get landMs => delayMs + (dropMs * loungeSpawnLandAt).round();
  int get fxMs => steel ? 700 : 620;
}

class _SpawnTilePainter extends CustomPainter {
  _SpawnTilePainter(this.code);
  final int code;

  @override
  void paint(Canvas canvas, Size size) {
    paintPvpCell(canvas, (Offset.zero & size).deflate(size.width * 0.03), code);
  }

  @override
  bool shouldRepaint(_SpawnTilePainter old) => old.code != code;
}

LoungeTileFxKind _fxKindOf(int code) => switch (code) {
  LoungeBlockCell.stone => LoungeTileFxKind.rock,
  LoungeBlockCell.steel || LoungeBlockCell.crackedSteel => LoungeTileFxKind.steel,
  _ => LoungeTileFxKind.color,
};

/// 보드 위에 겹쳐 연출만 그리는 레이어(터치는 통과). 보드 크기 = 한 칸 [cell] × 8.
class PvpBoardFxLayer extends StatefulWidget {
  const PvpBoardFxLayer({super.key, required this.cell, required this.hidden});

  final double cell;

  /// 낙하 연출 중이라 보드 그림이 숨겨야 하는 칸(레이어가 대신 그린다).
  final ValueNotifier<Set<LoungeBlockPos>> hidden;

  @override
  State<PvpBoardFxLayer> createState() => PvpBoardFxLayerState();
}

class PvpBoardFxLayerState extends State<PvpBoardFxLayer> {
  final List<_Fx> _fx = [];
  final List<_Wave> _waves = [];
  final List<_Float> _floats = [];
  final List<_Spawn> _spawns = [];
  int _seed = 0;

  int get activeCount => _fx.length + _waves.length + _floats.length + _spawns.length;

  double get _cell => widget.cell;

  Offset _cellCenter(LoungeBlockPos p) => Offset((p.x + 0.5) * _cell, (p.y + 0.5) * _cell);

  Offset _centroid(List<LoungeBlockPos> cells) {
    if (cells.isEmpty) return Offset(_cell * 4, _cell * 4);
    var sx = 0.0;
    var sy = 0.0;
    for (final p in cells) {
      sx += p.x + 0.5;
      sy += p.y + 0.5;
    }
    return Offset(sx / cells.length * _cell, sy / cells.length * _cell);
  }

  void _syncHidden() {
    widget.hidden.value = {for (final s in _spawns) s.pos};
  }

  /// 한 번 놓은 결과를 연출로 바꾼다. 화면은 돌려받은 [PvpFxPlan]으로 흔들고 소리를 낸다.
  PvpFxPlan play(PvpMoveResult r) {
    final cell = _cell;
    final sounds = <(LoungeBlockSound, Duration)>[];
    var shake = 0.0;
    var shakeDelay = Duration.zero;
    setState(() {
      _addStepFx(r.steps, cell);
      final clearedCount = r.steps.fold<int>(0, (a, s) => a + s.cleared.length);
      if (r.steps.isNotEmpty) {
        final combo = r.steps.last.combo;
        shake = (0.12 + 0.1 * combo + clearedCount / 40).clamp(0.0, 0.8);
      }
      if (r.dropped.isNotEmpty) {
        final base = r.steps.isNotEmpty ? 240 : 60;
        _Spawn? firstSteel;
        for (var i = 0; i < r.dropped.length; i++) {
          final code = i < r.droppedCodes.length ? r.droppedCodes[i] : LoungeBlockCell.stone;
          final sp = _Spawn(++_seed, r.dropped[i], code, base + i * 80);
          _spawns.add(sp);
          if (sp.steel) firstSteel ??= sp;
          sounds.add((LoungeBlockSound.obstacleLand, Duration(milliseconds: sp.landMs)));
          if (sp.steel) sounds.add((LoungeBlockSound.steelGlint, Duration(milliseconds: sp.landMs)));
        }
        if (firstSteel != null) {
          _floats.add(
            _Float(
              ++_seed,
              'STEEL!',
              _cellCenter(firstSteel.pos) + Offset(0, -cell * 0.7),
              const Color(0xFFCFE6FF),
              cell * 0.36,
              delayMs: firstSteel.landMs,
            ),
          );
          if (r.steps.isNotEmpty) {
            shake = math.max(shake, 0.3);
          } else {
            shake = 0.3;
            shakeDelay = Duration(milliseconds: firstSteel.landMs);
          }
        }
        _floats.add(
          _Float(
            ++_seed,
            '함정 ${r.dropped.length}개가 떨어졌어요!',
            Offset(cell * 4, cell * 4),
            LoungeBlockPalette.ink,
            cell * 0.42,
            delayMs: 120,
          ),
        );
      }
      _syncHidden();
    });
    for (final (snd, ms) in loungeStepSounds(r.steps)) {
      sounds.add((snd, Duration(milliseconds: ms)));
    }
    return PvpFxPlan(shake: shake, shakeDelay: shakeDelay, sounds: sounds);
  }

  /// 연쇄 단계마다 파괴 연출(파편·균열·충격파·점수 글자)을 쌓는다. 개인모드 `_addStepFx`와 같다.
  void _addStepFx(List<LoungeBlockClearStep> steps, double cell) {
    for (var si = 0; si < steps.length; si++) {
      final s = steps[si];
      final delay = LoungeBlockClearFxSpec.delayForStep(si);
      final power = LoungeBlockClearFxSpec.powerForCombo(s.combo);
      for (var i = 0; i < s.cleared.length; i++) {
        _fx.add(_Fx(++_seed, s.cleared[i], _FxKind.burst, s.colors[i], power: power, delay: delay));
      }
      for (final p in s.cracked) {
        _fx.add(_Fx(++_seed, p, _FxKind.crack, LoungeBlockCell.steel, delay: delay));
      }
      final center = _centroid(s.cleared);
      if (s.cleared.length >= LoungeBlockRules.minGroup) {
        final mainColor = s.colors.firstWhere(LoungeBlockCell.isColor, orElse: () => 1);
        _waves.add(_Wave(++_seed, center, LoungeBlockColors.of(mainColor), power, delay: delay));
      }
      final delayMs = si * LoungeBlockClearFxSpec.stepFloatDelayMs;
      _floats.add(
        _Float(++_seed, '+${formatLoungeScore(s.points)}', center, LoungeBlockPalette.ink, cell * 0.5, delayMs: delayMs),
      );
      if (s.combo >= 2) {
        _floats.add(
          _Float(
            ++_seed,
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
            ++_seed,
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
            ++_seed,
            'CRACK!',
            _cellCenter(s.cracked.first),
            const Color(0xFFD6E2EC),
            cell * 0.34,
            delayMs: delayMs + 40,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cell = _cell;
    final side = cell * LoungeBlockRules.boardSize;
    return IgnorePointer(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(cell * 0.25),
        child: SizedBox(
          width: side,
          height: side,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (final sp in _spawns) _spawnTile(sp, cell),
              for (final f in _fx) _fxWidget(f, cell),
              for (final w in _waves) _waveWidget(w, cell),
              for (final sp in _spawns) _spawnFxWidget(sp, cell),
              for (final f in _floats) _floatWidget(f, cell),
            ],
          ),
        ),
      ),
    );
  }

  Widget _spawnTile(_Spawn sp, double cell) => Positioned(
    key: ValueKey('pvp-spawn-tile-${sp.id}'),
    left: sp.pos.x * cell,
    top: sp.pos.y * cell,
    width: cell,
    height: cell,
    child: LoungeObstacleDrop(
      key: ValueKey('pvp-spawn-drop-${sp.id}'),
      steel: sp.steel,
      delayMs: sp.delayMs,
      lift: math.min(20.0, cell * 0.45) + cell * 0.1,
      child: CustomPaint(painter: _SpawnTilePainter(sp.code)),
    ),
  );

  Widget _spawnFxWidget(_Spawn sp, double cell) {
    final preMs = sp.landMs;
    final total = preMs + sp.fxMs;
    return Positioned(
      key: ValueKey('pvp-spawn-fx-${sp.id}'),
      left: sp.pos.x * cell - cell * 0.7,
      top: sp.pos.y * cell - cell * 0.7,
      width: cell * 2.4,
      height: cell * 2.4,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: -preMs / sp.fxMs, end: 1),
        duration: Duration(milliseconds: total),
        onEnd: () {
          if (!mounted) return;
          setState(() {
            _spawns.removeWhere((x) => x.id == sp.id);
            _syncHidden();
          });
        },
        builder: (context, t, _) => t <= 0
            ? const SizedBox.shrink()
            : CustomPaint(
                painter: LoungeObstacleSpawnPainter(t: t, steel: sp.steel, seed: sp.id),
              ),
      ),
    );
  }

  Widget _fxWidget(_Fx f, double cell) {
    final dur = switch (f.kind) {
      _FxKind.burst => LoungeBlockClearFxSpec.burstMs,
      _FxKind.crack => LoungeBlockClearFxSpec.crackMs,
    };
    return Positioned(
      key: ValueKey('pvp-fx-${f.id}'),
      left: f.pos.x * cell - cell * 0.7,
      top: f.pos.y * cell - cell * 0.7,
      width: cell * 2.4,
      height: cell * 2.4,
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
            },
          );
        },
      ),
    );
  }

  Widget _waveWidget(_Wave w, double cell) => Positioned(
    key: ValueKey('pvp-wave-${w.id}'),
    left: w.center.dx - cell * 2.5,
    top: w.center.dy - cell * 2.5,
    width: cell * 5,
    height: cell * 5,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: -w.delay, end: 1),
      duration: Duration(
        milliseconds:
            (LoungeBlockClearFxSpec.waveMs * (1 + w.delay)).round(),
      ),
      onEnd: () {
        if (mounted) setState(() => _waves.removeWhere((x) => x.id == w.id));
      },
      builder: (context, t, _) => t <= 0
          ? const SizedBox.shrink()
          : CustomPaint(
              painter: LoungeShockwavePainter(t: t, color: w.color, power: w.power.clamp(0.8, 2.0)),
            ),
    ),
  );

  Widget _floatWidget(_Float f, double cell) => Positioned(
    key: ValueKey('pvp-float-${f.id}'),
    left: f.center.dx - cell * 3,
    top: f.center.dy - f.size,
    width: cell * 6,
    height: f.size * 2,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: LoungeFloatingText(
          text: f.text,
          color: f.color,
          fontSize: f.size,
          delay: Duration(milliseconds: f.delayMs),
          onEnd: () {
            if (mounted) setState(() => _floats.removeWhere((x) => x.id == f.id));
          },
        ),
      ),
    ),
  );
}
