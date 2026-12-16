/// 미니게임 보드 2: 수조 실험실 · 손전등 그림자 놀이 · 낮과 밤 하늘 채우기.
///
/// 수조·하늘은 공용 [ElemSciTimeAttackBoard]를 쓰고, 그림자 놀이는 슬라이더로
/// 움직이는 같은 구조의 첫 번째 시간 도전 보드다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 4단원: 뜰까? 가라앉을까? 수조 실험실 (5판 · 30초)
// ------------------------------------------------------------------

const kElemSciTankSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 700,
  color: Color(0xFF0277BD),
  grades: [
    ElemSciGrade('S', '번개 실험 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '퐁당 탐험가', '💦', 2, 20000),
    ElemSciGrade('B', '수조 친구', '🙂', 1, 30000),
  ],
  mission: '물건이 둥둥 뜰지 꼬르륵 가라앉을지 빨리 맞혀 볼까요?',
  readyTip: '물건을 보고 둥둥 뜰지, 꼬르륵 가라앉을지 골라요. 맞히면 풍덩!',
  principle: '가볍고 속이 빈 물건은 뜨고, 쇠붙이나 돌처럼 무거운 물건은 가라앉아요.',
  cheer: '💦 풍덩! 맞았어요!',
);

const _settleSlots = [0.27, 0.73, 0.38, 0.62, 0.22, 0.78, 0.33, 0.67, 0.45, 0.55];

class ElemSciTankBoard extends StatelessWidget {
  const ElemSciTankBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciTankSpec,
      stage: (context, v) => _TankStage(v: v),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            ElemSciTaChoice(
              v: v,
              index: i,
              color: i == 0 ? const Color(0xFF29B6F6) : const Color(0xFF5C6BC0),
              height: 76,
              emojiSize: 36,
            ),
          ],
        ],
      ),
    );
  }
}

/// 왼쪽 무대: 파란 물 수조. 맞히면 물건이 풍덩 빠져 둥둥 뜨거나 바닥으로 가라앉고,
/// 앞서 맞힌 물건은 그 자리에 그대로 남는다.
class _TankStage extends StatefulWidget {
  const _TankStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_TankStage> createState() => _TankStageState();
}

class _TankStageState extends State<_TankStage> with TickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..repeat();
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.v.spec.flashMs),
  );

  @override
  void didUpdateWidget(covariant _TankStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.v.correctCount != oldWidget.v.correctCount) _drop.forward(from: 0);
  }

  @override
  void dispose() {
    _wave.dispose();
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final c = v.c;
    final r = v.round;
    final floats = r.answer == 0;
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        final tank = ElemSciScenePainter.tankRect(size);
        final wt = ElemSciScenePainter.waterTop(size);
        final item = size.height * 0.15;
        return AnimatedBuilder(
          animation: Listenable.merge([_wave, _drop]),
          builder: (context, _) {
            final phase = _wave.value;
            final dropping = v.celebrating;
            final p = dropping ? _drop.value : 0.0;
            final cx = tank.left + tank.width * _settleSlots[c.index % _settleSlots.length];
            final hover = size.height * 0.07 + math.sin(phase * math.pi * 2) * 4;
            double y;
            if (!dropping) {
              y = hover;
            } else if (p < 0.3) {
              y = hover + (wt - hover) * Curves.easeIn.transform(p / 0.3);
            } else if (floats) {
              final q = (p - 0.3) / 0.7;
              y = wt - item * 0.12 + math.sin(q * math.pi * 2) * item * 0.3 * (1 - q) + math.sin(phase * math.pi * 2) * 3;
            } else {
              final q = Curves.easeInOut.transform((p - 0.3) / 0.7);
              y = wt + (tank.bottom - item * 0.55 - wt) * q;
            }
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TankFxPainter(phase: phase, drop: p, sinking: dropping && !floats, itemY: y, itemX: cx),
                  ),
                ),
                for (var k = 0; k < c.index; k++)
                  Positioned(
                    left: tank.left + tank.width * _settleSlots[k % _settleSlots.length] - item * 0.45,
                    top: (c.rounds[k].answer == 0
                            ? wt - item * 0.12 + math.sin((phase + _settleSlots[k % _settleSlots.length]) * math.pi * 2) * 3
                            : tank.bottom - item * 0.4) -
                        item * 0.45,
                    child: ElemSciEmoji(c.rounds[k].emoji, size: item * 0.75),
                  ),
                Positioned(
                  left: cx - item * 0.6,
                  top: y - item * 0.6,
                  child: ElemSciShake(
                    trigger: c.tapCount,
                    active: c.lastOk == false,
                    child: ElemSciPop(key: ValueKey('tank-item-${r.id}-${c.index}'), child: ElemSciEmoji(r.emoji, size: item)),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Text(r.label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TankFxPainter extends CustomPainter {
  _TankFxPainter({
    required this.phase,
    required this.drop,
    required this.sinking,
    required this.itemY,
    required this.itemX,
  });

  final double phase;
  final double drop;
  final bool sinking;
  final double itemY;
  final double itemX;

  @override
  void paint(Canvas canvas, Size size) {
    ElemSciScenePainter.paintTank(canvas, size, phase);
    final tank = ElemSciScenePainter.tankRect(size);
    final wt = ElemSciScenePainter.waterTop(size);
    // 늘 올라오는 작은 거품.
    final bubble = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < 6; i++) {
      final x = tank.left + tank.width * (0.12 + i * 0.15);
      final q = (phase + i * 0.17) % 1.0;
      final y = tank.bottom - 10 - q * (tank.bottom - wt - 14);
      canvas.drawCircle(Offset(x + math.sin(q * 6) * 4, y), 3 + i % 3, bubble);
    }
    // 첨벙! 물방울과 물결 고리.
    if (drop > 0.28 && drop < 0.7) {
      final q = (drop - 0.28) / 0.42;
      final splash = Paint()..color = const Color(0xFFB3E5FC).withValues(alpha: 1 - q);
      for (var i = 0; i < 9; i++) {
        final a = math.pi + (i + 0.5) / 9 * math.pi;
        final dist = 18 + q * 60;
        final o = Offset(itemX + math.cos(a) * dist, wt + math.sin(a) * dist * 0.9 + q * q * 50);
        canvas.drawCircle(o, 5 * (1 - q) + 2, splash);
      }
      canvas.drawOval(
        Rect.fromCenter(center: Offset(itemX, wt + 4), width: 40 + q * 150, height: 10 + q * 18),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.8 * (1 - q))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    // 가라앉을 때 뽀글뽀글 거품.
    if (sinking && drop > 0.35) {
      final rnd = math.Random(4);
      for (var i = 0; i < 7; i++) {
        final q = ((drop - 0.35) * 2.2 + i / 7) % 1.0;
        final y = itemY - q * (itemY - wt);
        if (y < wt) continue;
        canvas.drawCircle(Offset(itemX + (rnd.nextDouble() - 0.5) * 40, y), 3 + rnd.nextDouble() * 4, bubble);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TankFxPainter old) =>
      old.phase != phase || old.drop != drop || old.itemY != itemY || old.sinking != sinking;
}

// ------------------------------------------------------------------
// 5단원: 손전등 그림자 놀이
// ------------------------------------------------------------------

/// 그림자 크기 계산(닮은 삼각형). 화면 가로를 1로 본 위치.
///
/// 위치를 모두 같은 비율로 줄여도 배율은 그대로라서, 벽 쪽 칸을 넓게 쓰도록
/// 가로 위치만 0.8배로 맞췄다(좌우 2단의 왼쪽 무대가 좁아도 그림자가 들어가게).
abstract final class ElemSciShadowMath {
  static const wallX = 0.64;
  static const objectX = 0.496;
  static const nearHead = 0.4;
  static const farHead = 0.032;
  static const tolerance = 0.13;

  /// 시간 도전: 총 제한시간 · 틀 안에 머물러야 하는 시간 · 성공 반짝임 시간.
  static const limitMs = 30000;
  static const tickMs = 50;
  static const holdMs = 400;
  static const flashMs = 700;

  static double headX(double v) => farHead + (nearHead - farHead) * v.clamp(0.0, 1.0);

  static double scaleFor(double v) {
    final h = headX(v);
    return (wallX - h) / (objectX - h);
  }

  /// 목표 배율이 되는 슬라이더 값.
  static double sliderFor(double scale) {
    final h = (objectX * scale - wallX) / (scale - 1);
    return ((h - farHead) / (nearHead - farHead)).clamp(0.0, 1.0);
  }

  static double startFor(double target) => target > 1.7 ? 0.12 : 0.88;

  static bool matches(double v, double target) => (scaleFor(v) - target).abs() <= tolerance;

  static String sizeName(double target) => target < 1.7 ? '작은 틀' : (target > 2.1 ? '큰 틀' : '중간 틀');

  /// 걸린 시간(ms)으로 등급을 정한다. 제한시간을 넘으면 null.
  static ElemSciShadowGrade? gradeFor(int ms) {
    for (final g in ElemSciShadowGrade.all) {
      if (ms <= g.maxMs) return g;
    }
    return null;
  }

  static String seconds(int ms) => (ms / 1000).toStringAsFixed(1);
}

/// 시간 도전 등급(S/A/B).
class ElemSciShadowGrade {
  const ElemSciShadowGrade(this.letter, this.title, this.emoji, this.stars, this.maxMs, this.color);

  final String letter;
  final String title;
  final String emoji;
  final int stars;
  final int maxMs;
  final Color color;

  static const s = ElemSciShadowGrade('S', '번개 그림자 박사', '⚡', 3, 10000, Color(0xFFE65100));
  static const a = ElemSciShadowGrade('A', '빛의 탐험가', '🔦', 2, 18000, Color(0xFF6A1B9A));
  static const b = ElemSciShadowGrade('B', '그림자 친구', '🙂', 1, 30000, Color(0xFF00897B));
  static const all = [s, a, b];
}

enum _ShadowPhase { ready, playing, done, timeout }

/// 손전등 그림자 시간 도전: 30초 안에 서로 다른 크기의 틀 3개를 연달아 맞춘다.
///
/// 가로 화면은 좌우 2단: 왼쪽 = 손전등·물체·벽(목표 틀+그림자) 무대,
/// 오른쪽 = 미션 안내 · 남은 시간 · 슬라이더 · 성공 피드백 · 등급 · 시작/재도전 단추.
class ElemSciShadowBoard extends StatefulWidget {
  const ElemSciShadowBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  State<ElemSciShadowBoard> createState() => _ElemSciShadowBoardState();
}

class _ElemSciShadowBoardState extends State<ElemSciShadowBoard> {
  static const _mission = '그림자를 틀에 딱 들어가게 만들어 볼까요?';
  static const _principle = '손전등이 가까울수록 그림자가 커지고, 멀수록 작아져요.';

  var _v = 0.5;
  var _roundKey = '';
  var _phase = _ShadowPhase.ready;
  var _elapsedMs = 0;
  var _holdMs = 0;
  var _flashLeft = 0;
  ElemSciShadowGrade? _grade;
  Timer? _timer;

  ElemSciGameController get c => widget.c;
  double get _target => c.round.target ?? 1.6;
  bool get _inFrame => ElemSciShadowMath.matches(_v, _target);
  bool get _flashing => _flashLeft > 0;
  bool get _canMove => !_flashing && (_phase == _ShadowPhase.ready || _phase == _ShadowPhase.playing);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  void _sync() {
    final key = '${identityHashCode(c.rounds)}-${c.index}';
    if (key != _roundKey) {
      _roundKey = key;
      _v = ElemSciShadowMath.startFor(_target);
      _holdMs = 0;
    }
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// 「도전 시작!」「다시 도전!」: 시간을 0으로 돌리고 1/3 라운드부터 시작한다.
  void _start() {
    _stopTimer();
    if (_phase != _ShadowPhase.ready) c.restart();
    setState(() {
      _phase = _ShadowPhase.playing;
      _elapsedMs = 0;
      _holdMs = 0;
      _flashLeft = 0;
      _grade = null;
      _v = ElemSciShadowMath.startFor(_target);
    });
    _timer = Timer.periodic(const Duration(milliseconds: ElemSciShadowMath.tickMs), (_) => _tick());
  }

  void _tick() {
    if (!mounted) {
      _stopTimer();
      return;
    }
    if (_flashing) {
      _flashLeft -= ElemSciShadowMath.tickMs;
      if (_flashLeft <= 0) {
        _flashLeft = 0;
        c.next();
        setState(() {
          _v = ElemSciShadowMath.startFor(_target);
          _holdMs = 0;
        });
      } else {
        setState(() {});
      }
      return;
    }
    _elapsedMs += ElemSciShadowMath.tickMs;
    if (_elapsedMs >= ElemSciShadowMath.limitMs) {
      _stopTimer();
      setState(() {
        _elapsedMs = ElemSciShadowMath.limitMs;
        _phase = _ShadowPhase.timeout;
      });
      return;
    }
    if (_inFrame) {
      _holdMs += ElemSciShadowMath.tickMs;
      if (_holdMs >= ElemSciShadowMath.holdMs) {
        _clearStage();
        return;
      }
    } else {
      _holdMs = 0;
    }
    setState(() {});
  }

  void _clearStage() {
    final last = c.index + 1 >= c.rounds.length;
    if (last) {
      _stopTimer();
      final grade = ElemSciShadowMath.gradeFor(_elapsedMs) ?? ElemSciShadowGrade.b;
      c.starsOverride = grade.stars;
      c.summary = '${ElemSciShadowMath.seconds(_elapsedMs)}초 만에 해냈어요! ${grade.letter}등급 ${grade.title}';
      c.submit(true, picked: 0);
      setState(() {
        _grade = grade;
        _phase = _ShadowPhase.done;
      });
    } else {
      c.submit(true, picked: 0);
      setState(() {
        _flashLeft = ElemSciShadowMath.flashMs;
        _holdMs = 0;
      });
    }
  }

  void _finish() {
    if (c.solved) c.next();
  }

  void _drag(double dx, double w) {
    if (!_canMove) return;
    setState(() {
      _v = (_v + dx / (w * (ElemSciShadowMath.nearHead - ElemSciShadowMath.farHead))).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    return ElemSciSplit(
      leftFlex: 11,
      rightFlex: 9,
      left: _stage(),
      right: _panel(context),
    );
  }

  // ---------------- 왼쪽: 체험 무대 ----------------

  Widget _stage() {
    final r = c.round;
    final glow = _inFrame || _flashing || _phase == _ShadowPhase.done;
    return AnimatedContainer(
      key: const ValueKey('elem-sci-shadow-stage'),
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: glow ? ElemSciColors.good : Colors.transparent, width: 4),
        boxShadow: glow ? [BoxShadow(color: ElemSciColors.good.withValues(alpha: 0.45), blurRadius: 16)] : const [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final y = h * 0.52;
            final obj = math.min(h * 0.17, w * 0.115);
            final scale = ElemSciShadowMath.scaleFor(_v);
            final shadow = obj * scale;
            final wallCx = w * (ElemSciShadowMath.wallX + 1) / 2;
            final headX = w * ElemSciShadowMath.headX(_v);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: _canMove ? (d) => _drag(d.delta.dx, w) : null,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ShadowStagePainter(
                        headX: headX,
                        y: y,
                        wallX: w * ElemSciShadowMath.wallX,
                        spread: shadow * 0.62,
                        targetSize: obj * _target,
                        wallCx: wallCx,
                        matched: glow,
                      ),
                    ),
                  ),
                  Positioned(
                    left: w * ElemSciShadowMath.objectX - obj * 0.6,
                    top: y - obj * 0.66,
                    child: ElemSciEmoji(r.emoji, size: obj),
                  ),
                  Positioned(
                    left: wallCx - shadow * 0.6,
                    top: y - shadow * 0.66,
                    child: ElemSciEmoji(r.emoji, size: shadow, silhouette: true),
                  ),
                  Positioned(
                    left: 12,
                    top: 10,
                    child: Container(
                      key: const ValueKey('elem-sci-shadow-frame-chip'),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(14)),
                      child: Text(
                        '🎯 ${ElemSciShadowMath.sizeName(_target)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
                      ),
                    ),
                  ),
                  if (_flashing || _phase == _ShadowPhase.done)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 14,
                      child: Center(
                        child: ElemSciPop(
                          key: ValueKey('shadow-ok-${c.index}-${c.tapCount}'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: ElemSciColors.goodFill, borderRadius: BorderRadius.circular(18)),
                            child: const Text(
                              '✨ 딱 맞았어요!',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ElemSciColors.good),
                            ),
                          ),
                        ),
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

  // ---------------- 오른쪽: 미션 · 컨트롤 · 피드백 ----------------

  Widget _panel(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          _mission,
          key: ValueKey('elem-sci-game-prompt'),
          style: TextStyle(color: ElemSciColors.ink, fontSize: 24, height: 1.35, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        ..._content(context),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => ElemSciScrollPane(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: math.max(0.0, box.maxHeight - 18)),
                child: body,
              ),
            ),
          ),
        ),
        ..._actions(),
      ],
    );
  }

  List<Widget> _content(BuildContext context) {
    switch (_phase) {
      case _ShadowPhase.ready:
        return [
          ElemSciBubble(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('「도전 시작!」을 누르면 30초가 시작돼요. 틀 3개를 이어서 맞춰 봐요!', style: _talkStyle),
                SizedBox(height: 6),
                Text('손전등이 가까우면 그림자가 커지고, 멀면 작아져요.', style: _talkStyle),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('먼저 손전등을 움직여 연습해 봐요', style: _smallStyle),
          _slider(context),
        ];
      case _ShadowPhase.playing:
        return [
          _timerCard(),
          const SizedBox(height: 10),
          _stageChips(),
          const SizedBox(height: 10),
          _flashing ? _feedbackCard() : _liveHint(),
          const SizedBox(height: 6),
          _slider(context),
        ];
      case _ShadowPhase.done:
        return [_resultCard(), const SizedBox(height: 10), _feedbackCard()];
      case _ShadowPhase.timeout:
        return [_timeoutCard()];
    }
  }

  static const _talkStyle = TextStyle(color: ElemSciColors.ink, fontSize: 19, height: 1.4, fontWeight: FontWeight.w700);
  static const _smallStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ElemSciColors.inkSoft);

  Widget _timerCard() {
    final left = ElemSciShadowMath.limitMs - _elapsedMs;
    final urgent = left <= 8000;
    final color = urgent ? const Color(0xFFD84315) : const Color(0xFF6A1B9A);
    return Container(
      key: const ValueKey('elem-sci-shadow-timer'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('⏱️', style: TextStyle(fontSize: urgent ? 30 : 26)),
              const SizedBox(width: 8),
              Text(
                '${ElemSciShadowMath.seconds(left)}초',
                key: const ValueKey('elem-sci-shadow-time-left'),
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: color),
              ),
              const Spacer(),
              const Text('남은 시간', style: _smallStyle),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: left / ElemSciShadowMath.limitMs,
              minHeight: 12,
              color: color,
              backgroundColor: const Color(0xFFEDE7DC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stageChips() {
    final total = c.rounds.length;
    return Row(
      key: const ValueKey('elem-sci-shadow-stages'),
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < c.index || (i == c.index && _flashing)
                    ? ElemSciColors.goodFill
                    : (i == c.index ? const Color(0xFFFFF3D6) : const Color(0xFFF1ECE2)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: i < c.index || (i == c.index && _flashing)
                      ? ElemSciColors.good
                      : (i == c.index ? ElemSciColors.sun : const Color(0xFFE0D7C6)),
                  width: 2.5,
                ),
              ),
              child: Text(
                i < c.index || (i == c.index && _flashing) ? '✅ ${i + 1}/$total' : '${i + 1}/$total',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _liveHint() {
    final s = ElemSciShadowMath.scaleFor(_v);
    final String text;
    final Color color;
    if (_inFrame) {
      text = '좋아요! 그대로 잠깐 멈춰 보세요!';
      color = ElemSciColors.good;
    } else if (s < _target) {
      text = '그림자가 조금 작아요. 손전등을 물체 쪽으로 가까이!';
      color = ElemSciColors.soft;
    } else {
      text = '그림자가 조금 커요. 손전등을 뒤로 멀리!';
      color = ElemSciColors.soft;
    }
    return Container(
      key: const ValueKey('elem-sci-shadow-hint'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: _inFrame ? ElemSciColors.goodFill : ElemSciColors.softFill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text('${c.round.emoji} $text', style: TextStyle(fontSize: 19, height: 1.35, fontWeight: FontWeight.w800, color: color)),
    );
  }

  Widget _feedbackCard() {
    final fb = c.feedback;
    if (fb == null) return const SizedBox.shrink();
    return ElemSciPop(
      key: ValueKey('fb-${c.index}-${c.tapCount}'),
      child: Container(
        key: const ValueKey('elem-sci-game-feedback'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: ElemSciColors.goodFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ElemSciColors.good, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('🎉 ${fb.title}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ElemSciColors.good)),
            const SizedBox(height: 4),
            Text(fb.body, style: const TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w700, color: ElemSciColors.ink)),
          ],
        ),
      ),
    );
  }

  Widget _resultCard() {
    final g = _grade ?? ElemSciShadowGrade.b;
    return Container(
      key: const ValueKey('elem-sci-shadow-result'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: g.color, width: 3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${ElemSciShadowMath.seconds(_elapsedMs)}초',
            key: const ValueKey('elem-sci-shadow-total-time'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: g.color),
          ),
          const Text('걸린 시간', textAlign: TextAlign.center, style: _smallStyle),
          const SizedBox(height: 8),
          Text(
            '${g.emoji} ${g.letter}등급',
            key: const ValueKey('elem-sci-shadow-grade'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: g.color),
          ),
          Text(
            g.title,
            key: const ValueKey('elem-sci-shadow-grade-title'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
          ),
          const SizedBox(height: 6),
          Center(child: ElemSciStarStamp(stars: g.stars, size: 40)),
          const SizedBox(height: 6),
          const Text(
            _principle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w700, color: ElemSciColors.inkSoft),
          ),
        ],
      ),
    );
  }

  Widget _timeoutCard() {
    return Container(
      key: const ValueKey('elem-sci-shadow-timeout'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: ElemSciColors.softFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ElemSciColors.soft, width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('⏰ 시간이 다 됐어요!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ElemSciColors.soft)),
          const SizedBox(height: 8),
          Text(
            '틀을 ${c.index}개 맞췄어요. 괜찮아요! 손전등을 쓱쓱 움직여 다시 도전해 봐요.',
            textAlign: TextAlign.center,
            style: _talkStyle,
          ),
          const SizedBox(height: 6),
          const Text(_principle, textAlign: TextAlign.center, style: _smallStyle),
        ],
      ),
    );
  }

  Widget _slider(BuildContext context) {
    return Row(
      children: [
        const Text('멀리', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 14,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 18),
              activeTrackColor: const Color(0xFFFFB300),
              inactiveTrackColor: const Color(0xFFFFE0B2),
              thumbColor: const Color(0xFFFF7043),
            ),
            child: Slider(
              key: const ValueKey('elem-sci-shadow-slider'),
              value: _v,
              onChanged: _canMove ? (v) => setState(() => _v = v) : null,
            ),
          ),
        ),
        const Text('가까이', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
      ],
    );
  }

  /// 오른쪽 아래에 고정되는 큰 단추들.
  List<Widget> _actions() {
    const gap = SizedBox(height: 8);
    switch (_phase) {
      case _ShadowPhase.ready:
        return [
          gap,
          ElemSciBigButton(
            key: const ValueKey('elem-sci-shadow-start'),
            label: '도전 시작!',
            icon: Icons.play_arrow_rounded,
            color: const Color(0xFF6A1B9A),
            onPressed: _start,
          ),
        ];
      case _ShadowPhase.playing:
        return const [];
      case _ShadowPhase.timeout:
        return [
          gap,
          ElemSciBigButton(
            key: const ValueKey('elem-sci-shadow-retry'),
            label: '다시 도전!',
            icon: Icons.refresh_rounded,
            color: const Color(0xFF6A1B9A),
            onPressed: _start,
          ),
        ];
      case _ShadowPhase.done:
        return [
          gap,
          Row(
            children: [
              Expanded(
                child: ElemSciBigButton(
                  key: const ValueKey('elem-sci-shadow-retry'),
                  label: '다시 도전!',
                  icon: Icons.refresh_rounded,
                  color: const Color(0xFF8D8A94),
                  onPressed: _start,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElemSciBigButton(
                  key: const ValueKey('elem-sci-game-next'),
                  label: '결과 보기',
                  icon: Icons.arrow_forward_rounded,
                  color: const Color(0xFF6A1B9A),
                  onPressed: _finish,
                ),
              ),
            ],
          ),
        ];
    }
  }
}

class _ShadowStagePainter extends CustomPainter {
  _ShadowStagePainter({
    required this.headX,
    required this.y,
    required this.wallX,
    required this.spread,
    required this.targetSize,
    required this.wallCx,
    required this.matched,
  });

  final double headX;
  final double y;
  final double wallX;
  final double spread;
  final double targetSize;
  final double wallCx;
  final bool matched;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF1F2733));
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.8, wallX, size.height * 0.2), Paint()..color = const Color(0xFF2E3A48));
    canvas.drawRect(Rect.fromLTWH(wallX, 0, size.width - wallX, size.height), Paint()..color = const Color(0xFFF2E3C4));
    // 빛줄기와 벽의 밝은 원.
    final beam = Path()
      ..moveTo(headX, y - 8)
      ..lineTo(wallX, y - spread - 18)
      ..lineTo(wallX, y + spread + 18)
      ..lineTo(headX, y + 8)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFFFFF59D).withValues(alpha: 0.75), const Color(0xFFFFF59D).withValues(alpha: 0.18)],
        ).createShader(Rect.fromLTRB(headX, 0, wallX, size.height)),
    );
    canvas.drawCircle(Offset(wallCx, y), spread + 26, Paint()..color = const Color(0xFFFFF9C4).withValues(alpha: 0.85));
    // 목표 점선 틀.
    final frame = Rect.fromCenter(center: Offset(wallCx, y), width: targetSize * 1.05, height: targetSize * 1.05);
    final dash = Paint()
      ..color = matched ? const Color(0xFF2E7D32) : const Color(0xFFE65100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = matched ? 5 : 3.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(frame, const Radius.circular(12)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 16) {
        canvas.drawPath(metric.extractPath(d, d + 9), dash);
      }
    }
    ElemSciScenePainter.paintFlashlight(canvas, Offset(headX, y), size.height * 0.11);
  }

  @override
  bool shouldRepaint(covariant _ShadowStagePainter old) =>
      old.headX != headX || old.spread != spread || old.targetSize != targetSize || old.matched != matched;
}

// ------------------------------------------------------------------
// 6단원: 낮과 밤 하늘 채우기 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciSkySpec = ElemSciTimeSpec(
  limitMs: 35000,
  color: Color(0xFF3949AB),
  grades: [
    ElemSciGrade('S', '번개 하늘 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '별빛 탐험가', '⭐', 2, 24000),
    ElemSciGrade('B', '하늘 친구', '🙂', 1, 35000),
  ],
  mission: '해·구름·달·별을 알맞은 하늘에 빨리 채워 볼까요?',
  readyTip: '밝은 낮에 보이면 낮 하늘, 깜깜한 밤에 보이면 밤 하늘로 보내요.',
  principle: '낮에는 해와 구름이, 밤에는 달과 별이 잘 보여요.',
  cheer: '🌤️ 하늘이 채워졌어요!',
);

/// 한 하늘에 채워지는 그림 자리(하늘 칸 비율). 위쪽 이름표와 겹치지 않게 아래쪽에 모은다.
const _skySlots = [
  Alignment(-0.7, 0.05),
  Alignment(0.7, 0.05),
  Alignment(0.0, 0.5),
  Alignment(-0.45, 0.8),
  Alignment(0.45, 0.8),
  Alignment(0.0, -0.2),
  Alignment(-0.85, 0.5),
  Alignment(0.85, 0.5),
];

class ElemSciSkyBoard extends StatelessWidget {
  const ElemSciSkyBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciSkySpec,
      stage: (context, v) => _SkyStage(v: v),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            ElemSciTaChoice(
              v: v,
              index: i,
              color: i == 0 ? const Color(0xFF1E88E5) : const Color(0xFF3949AB),
              height: 74,
              emojiSize: 38,
            ),
          ],
        ],
      ),
    );
  }
}

/// 왼쪽 무대: 위 = 낮 하늘, 아래 = 밤 하늘. 맞힐 때마다 그림이 알맞은 하늘로 날아가 하나씩 채워진다.
class _SkyStage extends StatefulWidget {
  const _SkyStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_SkyStage> createState() => _SkyStageState();
}

class _SkyStageState extends State<_SkyStage> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final c = v.c;
    final r = v.round;
    final solved = v.celebrating;
    final placed = c.rounds.take(v.solvedCount).toList();
    return Stack(
      children: [
        Column(
          children: [
            Expanded(child: _panel(0, placed)),
            const SizedBox(height: 6),
            Expanded(child: _panel(1, placed)),
          ],
        ),
        AnimatedAlign(
          key: ValueKey('sky-fly-${r.id}-${c.index}'),
          alignment: solved ? (r.answer == 0 ? const Alignment(0, -0.55) : const Alignment(0, 0.55)) : Alignment.center,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeIn,
          child: AnimatedScale(
            scale: solved ? 0.4 : 1,
            duration: const Duration(milliseconds: 450),
            child: AnimatedOpacity(
              opacity: solved ? 0 : 1,
              duration: const Duration(milliseconds: 450),
              child: ElemSciShake(
                trigger: c.tapCount,
                active: c.lastOk == false,
                child: ElemSciPop(
                  key: ValueKey('sky-item-${r.id}-${c.index}'),
                  child: Container(
                    key: const ValueKey('elem-sci-sky-card'),
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF9FA8DA), width: 3),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElemSciEmoji(r.emoji, size: 50),
                        const SizedBox(width: 8),
                        Text(r.label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panel(int i, List<ElemSciGameRound> placed) {
    final day = i == 0;
    final o = widget.v.c.game.options[i];
    final mine = [for (final s in placed) if (s.answer == i) s];
    return ClipRRect(
      key: ValueKey('elem-sci-sky-panel-$i'),
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _t,
              builder: (context, _) => CustomPaint(painter: _SkyPainter(day: day, t: _t.value)),
            ),
          ),
          for (var k = 0; k < mine.length; k++)
            Align(
              alignment: _skySlots[k % _skySlots.length],
              child: ElemSciPop(
                key: ValueKey('sky-placed-$i-${mine[k].id}'),
                duration: const Duration(milliseconds: 750),
                child: ElemSciEmoji(mine[k].emoji, size: 40),
              ),
            ),
          Positioned(
            left: 10,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: day ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF1A237E).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${o.emoji} ${o.label}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: day ? const Color(0xFF0D47A1) : const Color(0xFFFFF59D)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.day, required this.t});

  final bool day;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: day
              ? const [Color(0xFF42A5F5), Color(0xFFB3E5FC)]
              : const [Color(0xFF0B1240), Color(0xFF283593)],
        ).createShader(rect),
    );
    if (day) {
      final glow = 0.25 + 0.1 * math.sin(t * math.pi * 2);
      canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.85), size.shortestSide * 0.2,
          Paint()..color = const Color(0xFFFFF176).withValues(alpha: glow));
      for (var i = 0; i < 3; i++) {
        final x = ((t + i / 3) % 1.0) * (size.width + 120) - 60;
        final cy = size.height * (0.2 + i * 0.25);
        final p = Paint()..color = Colors.white.withValues(alpha: 0.85);
        canvas.drawCircle(Offset(x, cy), 16, p);
        canvas.drawCircle(Offset(x + 18, cy - 8), 20, p);
        canvas.drawCircle(Offset(x + 38, cy), 15, p);
      }
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.9, size.width, size.height * 0.1), Paint()..color = const Color(0xFF7CB342));
    } else {
      final rnd = math.Random(31);
      for (var i = 0; i < 34; i++) {
        final o = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height * 0.88);
        final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin((t * 2 + rnd.nextDouble()) * math.pi * 2));
        final r = 1.2 + rnd.nextDouble() * 2;
        canvas.drawCircle(o, r * 2.4, Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: 0.12 * tw));
        canvas.drawCircle(o, r, Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: tw));
      }
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.9, size.width, size.height * 0.1), Paint()..color = const Color(0xFF111845));
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => old.t != t || old.day != day;
}
