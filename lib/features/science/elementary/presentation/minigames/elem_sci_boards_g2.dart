/// 초2 미니게임 보드: 자석 낚시 · 밀기·당기기 · 물의 변신 · 화분 키우기 · 동물 집 · 아기와 어른.
///
/// 여섯 게임 모두 초1과 같은 [ElemSciTimeAttackBoard](좌우 2단 45:55 · 제한시간 ·
/// 연속 라운드 · S/A/B 등급 · 즉시 재도전)를 쓴다. 이 파일에는 게임마다 다른
/// 왼쪽 체험 무대와 오른쪽 보기 단추만 둔다. 무대는 모두 `Stack`·`Positioned`로만
/// 쌓아 세로 폴백처럼 좁은 칸에서도 넘침(overflow)이 생기지 않게 했다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g2_games.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g2_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 공용 조각
// ------------------------------------------------------------------

/// 보기 단추 세로 줄(보기 2개는 크게, 3개는 조금 낮게).
Widget _choiceColumn(ElemSciTimeAttackView v, List<Color> colors) {
  final three = v.options.length >= 3;
  return Column(
    children: [
      for (var i = 0; i < v.options.length; i++) ...[
        if (i > 0) SizedBox(height: three ? 8 : 10),
        ElemSciTaChoice(
          v: v,
          index: i,
          color: colors[i % colors.length],
          height: three ? 60 : 76,
          emojiSize: three ? 32 : 36,
        ),
      ],
    ],
  );
}

/// 흰 바탕 이름표.
class _Tag extends StatelessWidget {
  const _Tag(this.text, {super.key, this.ink = ElemSciColors.ink, this.size = 18});

  final String text;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: ink),
      ),
    );
  }
}

/// 맞힌 물건이 차곡차곡 쌓이는 칸. `Stack`이라 아무리 작아져도 넘치지 않는다.
class _Tray extends StatelessWidget {
  const _Tray({super.key, required this.label, required this.color, required this.emojis, this.emojiSize = 26});

  final String label;
  final Color color;
  final List<String> emojis;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            Positioned(
              left: 6,
              right: 6,
              top: 4,
              height: 24,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
              ),
            ),
            Positioned.fill(
              top: 28,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < emojis.length; i++)
                      ElemSciPop(key: ValueKey('tray-$label-$i'), child: _AnimalIcon(emojis[i], size: emojiSize)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 이모지 하나. 올챙이처럼 알맞은 이모지가 없으면 직접 그린다.
class _AnimalIcon extends StatelessWidget {
  const _AnimalIcon(this.emoji, {required this.size});

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (emoji == kElemSciTadpole) {
      return SizedBox(width: size * 1.2, height: size * 1.1, child: CustomPaint(painter: _TadpolePainter()));
    }
    return ElemSciEmoji(emoji, size: size);
  }
}

class _TadpolePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = Paint()..color = const Color(0xFF37474F);
    final head = Offset(size.width * 0.32, size.height * 0.5);
    final tail = Path()
      ..moveTo(head.dx + size.width * 0.12, head.dy - size.height * 0.08)
      ..quadraticBezierTo(size.width * 0.62, size.height * 0.2, size.width * 0.78, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.9, size.height * 0.62, size.width * 0.98, size.height * 0.5)
      ..quadraticBezierTo(size.width * 0.86, size.height * 0.8, size.width * 0.66, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.52, size.height * 0.56, head.dx + size.width * 0.12, head.dy + size.height * 0.1)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFF546E7A));
    canvas.drawOval(Rect.fromCenter(center: head, width: size.width * 0.5, height: size.height * 0.62), body);
    canvas.drawCircle(head.translate(-size.width * 0.08, -size.height * 0.1), size.width * 0.06, Paint()..color = Colors.white);
    canvas.drawCircle(head.translate(-size.width * 0.08, -size.height * 0.1), size.width * 0.03, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(covariant _TadpolePainter oldDelegate) => false;
}

/// 정답을 맞힐 때마다 0→1로 한 번 흐르는 값과 늘 도는 값을 무대에 준다.
mixin _StageMotion<T extends StatefulWidget> on State<T>, TickerProviderStateMixin<T> {
  ElemSciTimeAttackView get motionView;

  late final AnimationController loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat();
  late final AnimationController reveal = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: math.max(300, motionView.spec.flashMs - 80)),
  );

  void motionUpdated(ElemSciTimeAttackView old) {
    if (motionView.correctCount != old.correctCount) reveal.forward(from: 0);
  }

  void disposeMotion() {
    loop.dispose();
    reveal.dispose();
  }
}

// ------------------------------------------------------------------
// 1단원: 자석 낚시 놀이 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciMagnetSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFFC62828),
  grades: [
    ElemSciGrade('S', '번개 자석 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '철컥 탐험가', '🧲', 2, 24000),
    ElemSciGrade('B', '자석 친구', '🙂', 1, 35000),
  ],
  mission: '자석 낚싯대에 철컥 붙을지 빨리 맞혀 볼까요?',
  readyTip: '장난감을 보고 자석에 붙을지, 안 붙을지 골라요. 맞히면 낚싯대가 움직여요!',
  principle: '자석은 철로 된 물체만 끌어당겨요.',
  cheer: '🧲 철컥! 맞았어요!',
);

const _magnetRed = Color(0xFFE53935);
const _magnetGray = Color(0xFF78909C);

class ElemSciMagnetBoard extends StatelessWidget {
  const ElemSciMagnetBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciMagnetSpec,
      stage: (context, v) => _MagnetStage(v: v),
      controls: (context, v) => _choiceColumn(v, const [_magnetRed, _magnetGray]),
    );
  }
}

/// 왼쪽 무대: 장난감 방 · 위에서 내려온 자석 낚싯대 · 바닥의 장난감 · 아래 두 상자.
/// 붙는 물건은 맞히면 자석으로 철컥 끌려 올라가고, 안 붙는 물건은 그대로 남는다.
class _MagnetStage extends StatefulWidget {
  const _MagnetStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_MagnetStage> createState() => _MagnetStageState();
}

class _MagnetStageState extends State<_MagnetStage> with TickerProviderStateMixin, _StageMotion<_MagnetStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _MagnetStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final stuck = v.celebrating && r.answer == 0;
    final solved = elemSciSolvedRounds(v);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final item = math.min(h * 0.15, w * 0.2);
        final magnet = item * 1.05;
        final floorY = h * 0.68;
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final bob = math.sin(loop.value * math.pi * 2) * 6;
            final magnetTop = h * 0.08 + (stuck ? -4 : bob);
            final magnetBottom = magnetTop + magnet * 0.95;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MagnetRoomPainter(
                      magnetTop: magnetTop,
                      floorY: floorY,
                      field: stuck ? reveal.value : 0,
                      magnetBottom: magnetBottom,
                    ),
                  ),
                ),
                Positioned(
                  key: const ValueKey('g2-magnet-rod'),
                  left: w * 0.5 - magnet / 2,
                  top: magnetTop,
                  child: ElemSciEmoji('🧲', size: magnet),
                ),
                AnimatedPositioned(
                  key: ValueKey('g2-magnet-item-${r.id}-${v.c.index}'),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  left: w * 0.5 - item / 2,
                  top: stuck ? magnetBottom - item * 0.15 : floorY - item * 1.05,
                  child: ElemSciShake(
                    trigger: v.c.tapCount,
                    active: v.c.lastOk == false,
                    child: ElemSciPop(key: ValueKey('magnet-pop-${r.id}-${v.c.index}'), child: ElemSciEmoji(r.emoji, size: item)),
                  ),
                ),
                if (stuck)
                  Positioned(
                    left: w * 0.5 + item * 0.6,
                    top: magnetBottom - 6,
                    child: const _Tag('철컥!', key: ValueKey('g2-magnet-stuck'), ink: _magnetRed),
                  ),
                if (v.celebrating && r.answer == 1)
                  Positioned(
                    left: w * 0.5 + item * 0.6,
                    top: floorY - item,
                    child: const _Tag('꿈쩍 안 해요', key: ValueKey('g2-magnet-stay'), ink: _magnetGray, size: 16),
                  ),
                Positioned(right: 10, top: 10, child: _Tag('${r.emoji} ${r.label}', size: 19)),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  height: h * 0.24,
                  child: Row(
                    children: [
                      for (var i = 0; i < 2; i++) ...[
                        if (i == 1) const SizedBox(width: 10),
                        Expanded(
                          child: _Tray(
                            key: ValueKey('g2-magnet-tray-$i'),
                            label: i == 0 ? '🧲 붙는 것' : '🚫 안 붙는 것',
                            color: i == 0 ? _magnetRed : _magnetGray,
                            emojis: [for (final s in solved) if (s.answer == i) s.emoji],
                          ),
                        ),
                      ],
                    ],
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

class _MagnetRoomPainter extends CustomPainter {
  _MagnetRoomPainter({required this.magnetTop, required this.floorY, required this.field, required this.magnetBottom});

  final double magnetTop;
  final double floorY;
  final double field;
  final double magnetBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFF4DC));
    // 벽지 물방울 무늬.
    final dot = Paint()..color = const Color(0xFFFFE0A3);
    for (var y = 18.0; y < floorY; y += 34) {
      for (var x = (y ~/ 34).isEven ? 14.0 : 31.0; x < w; x += 34) {
        canvas.drawCircle(Offset(x, y), 4, dot);
      }
    }
    // 나무 바닥.
    canvas.drawRect(Rect.fromLTWH(0, floorY, w, h - floorY), Paint()..color = const Color(0xFFD7A86E));
    final plank = Paint()
      ..color = const Color(0xFFB98A52)
      ..strokeWidth = 2;
    for (var y = floorY + 16; y < h; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(w, y), plank);
    }
    // 낚싯대(왼쪽 위에서 가운데로) + 줄.
    final rod = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-6, h * 0.02), Offset(w * 0.52, h * 0.03), rod);
    canvas.drawLine(
      Offset(w * 0.5, h * 0.03),
      Offset(w * 0.5, magnetTop + 4),
      Paint()
        ..color = const Color(0xFF5D4037)
        ..strokeWidth = 2,
    );
    // 철컥 붙을 때 자기력 선.
    if (field > 0) {
      final line = Paint()
        ..color = _magnetRed.withValues(alpha: 0.55 * (1 - field * 0.5))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      for (var i = 1; i <= 3; i++) {
        final r = 16.0 + i * 14 * field;
        canvas.drawArc(Rect.fromCircle(center: Offset(w * 0.5, magnetBottom), radius: r), 0.15, math.pi - 0.3, false, line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MagnetRoomPainter old) =>
      old.magnetTop != magnetTop || old.field != field || old.floorY != floorY || old.magnetBottom != magnetBottom;
}

// ------------------------------------------------------------------
// 2단원: 놀이터 밀기·당기기 대장 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciPushPullSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 650,
  color: Color(0xFFEF6C00),
  grades: [
    ElemSciGrade('S', '번개 힘 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '힘센 탐험가', '💪', 2, 24000),
    ElemSciGrade('B', '놀이터 친구', '🙂', 1, 35000),
  ],
  mission: '밀기일까요, 당기기일까요? 빨리 골라 볼까요?',
  readyTip: '물건이 나에게서 멀어지면 밀기, 내 쪽으로 오면 당기기예요.',
  principle: '밀면 멀어지고, 당기면 가까워져요. 둘 다 힘이에요.',
  cheer: '💪 영차! 맞았어요!',
);

const _pushColor = Color(0xFFF57C00);
const _pullColor = Color(0xFF1E88E5);

class ElemSciPushPullBoard extends StatelessWidget {
  const ElemSciPushPullBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciPushPullSpec,
      stage: (context, v) => _PushPullStage(v: v),
      controls: (context, v) => _choiceColumn(v, const [_pushColor, _pullColor]),
    );
  }
}

/// 왼쪽 무대: 조용한 놀이터 배경 위에 판마다 실제 장면 그림 카드 한 장.
/// 맞히면 힘 화살표가 나타나고, 밀기는 카드가 멀리(오른쪽으로), 당기기는 내 쪽(왼쪽)으로 끌려온다.
/// WebP가 없으면 차분한 하늘·풀밭 바탕과 이모지 카드로 돌아간다(공용 놀이터 심볼 그림은 쓰지 않는다).
class _PushPullStage extends StatefulWidget {
  const _PushPullStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_PushPullStage> createState() => _PushPullStageState();
}

class _PushPullStageState extends State<_PushPullStage> with TickerProviderStateMixin, _StageMotion<_PushPullStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _PushPullStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final solved = elemSciSolvedRounds(v);
    final push = r.answer == 0;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final trayH = h * 0.2;
        final topBand = math.min(52.0, h * 0.14);
        final room = math.max(0.0, h - trayH - 16 - topBand - 8);
        final cardW = math.max(0.0, math.min(w * 0.56, room * 4 / 3));
        final cardH = cardW * 3 / 4;
        final cardTop = topBand + (room - cardH) / 2;
        final margin = w * 0.03;
        final double cardLeft;
        if (!v.celebrating) {
          cardLeft = (w - cardW) / 2;
        } else if (push) {
          cardLeft = w - cardW - margin;
        } else {
          cardLeft = margin;
        }
        return Stack(
          children: [
            const Positioned.fill(child: _PushPullBackdrop()),
            AnimatedPositioned(
              key: ValueKey('g2-push-item-${r.id}-${v.c.index}'),
              duration: const Duration(milliseconds: 480),
              curve: Curves.easeOutCubic,
              left: cardLeft,
              top: cardTop,
              width: cardW,
              height: cardH,
              child: ElemSciShake(
                trigger: v.c.tapCount,
                active: v.c.lastOk == false,
                child: ElemSciPop(
                  key: ValueKey('push-pop-${r.id}-${v.c.index}'),
                  child: ElemSciBounce(
                    trigger: v.c.tapCount,
                    active: v.c.lastOk == true,
                    child: _PushPullCard(round: r),
                  ),
                ),
              ),
            ),
            if (v.celebrating)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: reveal,
                    builder: (context, _) => CustomPaint(
                      key: ValueKey(push ? 'g2-push-arrow' : 'g2-pull-arrow'),
                      painter: _ForceArrowPainter(
                        push: push,
                        t: reveal.value,
                        y: cardTop + cardH + 4 + math.min(10.0, h * 0.02),
                        fromX: w * 0.08,
                        toX: w * 0.92,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(right: 10, top: 10, child: _Tag('${r.emoji} ${r.label}', size: 19)),
            if (v.celebrating)
              Positioned(
                left: 10,
                top: 10,
                child: ElemSciPop(
                  key: ValueKey('push-word-${v.c.index}'),
                  child: _Tag(push ? '✋ 밀어요 → 멀어져요' : '🪢 당겨요 → 가까워져요', ink: push ? _pushColor : _pullColor, size: 17),
                ),
              ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              height: trayH,
              child: Row(
                children: [
                  for (var i = 0; i < 2; i++) ...[
                    if (i == 1) const SizedBox(width: 10),
                    Expanded(
                      child: _Tray(
                        key: ValueKey('g2-push-tally-$i'),
                        label: i == 0 ? '✋ 밀기' : '🪢 당기기',
                        color: i == 0 ? _pushColor : _pullColor,
                        emojis: [for (final s in solved) if (s.answer == i) s.emoji],
                        emojiSize: 22,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 무대 배경: 사람·글자 없는 조용한 놀이터 WebP. 없으면 차분한 하늘·풀밭 두 색 바탕.
class _PushPullBackdrop extends StatelessWidget {
  const _PushPullBackdrop();

  static const _calm = DecoratedBox(
    key: ValueKey('g2-push-backdrop-calm'),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE3F2FD), Color(0xFFF1F8E9), Color(0xFFDCEDC8)],
        stops: [0, 0.62, 1],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final path = elemSciG2WebpFor('g2-push-backdrop');
    if (path == null) return _calm;
    return Image.asset(
      path,
      key: const ValueKey('g2-push-backdrop-webp'),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _calm,
    );
  }
}

/// 판 그림 카드: 그 판의 실제 장면 WebP. 없으면 흰 카드 위 큰 이모지 하나.
class _PushPullCard extends StatelessWidget {
  const _PushPullCard({required this.round});

  final ElemSciGameRound round;

  @override
  Widget build(BuildContext context) {
    final path = elemSciG2WebpFor(round.id);
    final fallback = LayoutBuilder(
      builder: (context, c) => ColoredBox(
        color: Colors.white.withValues(alpha: 0.9),
        child: Center(child: ElemSciEmoji(round.emoji, size: math.max(24.0, c.maxHeight * 0.5))),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: path == null
            ? fallback
            : Image.asset(
                // 그림을 읽는 동안에도 빈 액자가 아니라 흰 카드로 보인다.
                frameBuilder: (context, child, frame, sync) => ColoredBox(color: Colors.white, child: child),
                path,
                key: ValueKey('g2-push-webp-${round.id}'),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

class _ForceArrowPainter extends CustomPainter {
  _ForceArrowPainter({
    required this.push,
    required this.t,
    required this.y,
    required this.fromX,
    required this.toX,
  });

  final bool push;
  final double t;
  final double y;
  final double fromX;
  final double toX;

  @override
  void paint(Canvas canvas, Size size) {
    final color = push ? _pushColor : _pullColor;
    final p = Curves.easeOut.transform(t.clamp(0.0, 1.0));
    final start = push ? fromX : toX;
    final end = push ? fromX + (toX - fromX) * p : toX - (toX - fromX) * p;
    final dir = push ? 1.0 : -1.0;
    final head = Path()
      ..moveTo(end + dir * 16, y)
      ..lineTo(end - dir * 6, y - 14)
      ..lineTo(end - dir * 6, y + 14)
      ..close();
    // 그림 위에서도 잘 보이도록 흰 테두리를 먼저 그린다.
    final halo = Paint()
      ..color = Colors.white
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset(start, y), Offset(end, y), halo);
    canvas.drawPath(head, halo..style = PaintingStyle.stroke..strokeWidth = 6);
    canvas.drawLine(
      Offset(start, y),
      Offset(end, y),
      Paint()
        ..color = color
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(head, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ForceArrowPainter old) => old.t != t || old.push != push || old.y != y;
}

// ------------------------------------------------------------------
// 3단원: 얼음·물·수증기 변신 부엌 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciWaterSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF0288D1),
  grades: [
    ElemSciGrade('S', '번개 변신 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '물방울 탐험가', '💧', 2, 24000),
    ElemSciGrade('B', '부엌 친구', '🙂', 1, 35000),
  ],
  mission: '물이 얼음·물·수증기 중 무엇이 될지 맞혀 볼까요?',
  readyTip: '차가우면 얼고, 따뜻하면 녹고, 끓거나 마르면 수증기가 되어 날아가요.',
  principle: '물은 차가우면 얼음, 데우면 물과 수증기로 모습이 바뀌어요.',
  cheer: '✨ 짠! 변신 성공!',
);

const _waterColors = [Color(0xFF4FC3F7), Color(0xFF1E88E5), Color(0xFFEF5350)];

class ElemSciWaterBoard extends StatelessWidget {
  const ElemSciWaterBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciWaterSpec,
      stage: (context, v) => _WaterStage(v: v),
      controls: (context, v) => _choiceColumn(v, _waterColors),
    );
  }
}

/// 왼쪽 무대: 부엌 · 위에 지금 상황(냉동실·끓는 냄비…), 가운데 유리컵, 오른쪽 온도계.
/// 맞히면 컵 속 물이 얼음 조각 · 찰랑이는 물 · 피어오르는 수증기로 변신한다.
class _WaterStage extends StatefulWidget {
  const _WaterStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_WaterStage> createState() => _WaterStageState();
}

class _WaterStageState extends State<_WaterStage> with TickerProviderStateMixin, _StageMotion<_WaterStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _WaterStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final form = v.celebrating ? r.answer : null;
    final opts = v.c.game.options;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final glassW = math.min(w * 0.46, h * 0.42);
        final glassH = glassW * 1.15;
        final glassTop = h * 0.3;
        final thermoH = glassH * 1.05;
        final level = switch (form) {
          0 => 0.14,
          1 => 0.5,
          2 => 0.92,
          _ => 0.34,
        };
        final levelColor = switch (form) {
          0 => const Color(0xFF29B6F6),
          1 => const Color(0xFF26A69A),
          2 => const Color(0xFFE53935),
          _ => const Color(0xFFB0BEC5),
        };
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: ElemSciScenePainter(bg: ElemSciBg.kitchen))),
            Positioned(
              left: w * 0.5 - glassW * 0.38,
              top: h * 0.07,
              child: ElemSciShake(
                trigger: v.c.tapCount,
                active: v.c.lastOk == false,
                child: ElemSciPop(
                  key: ValueKey('water-scene-${r.id}-${v.c.index}'),
                  child: _Tag('${r.emoji} ${r.label}', size: 19),
                ),
              ),
            ),
            Positioned(
              key: ValueKey(form == null ? 'g2-water-glass' : 'g2-water-form-$form'),
              left: w * 0.46 - glassW / 2,
              top: glassTop,
              width: glassW,
              height: glassH,
              child: AnimatedBuilder(
                animation: Listenable.merge([loop, reveal]),
                builder: (context, _) => CustomPaint(
                  painter: _GlassPainter(form: form, t: loop.value, reveal: form == null ? 0 : reveal.value),
                ),
              ),
            ),
            if (form == null)
              Positioned(
                left: w * 0.46 - glassW / 2,
                top: glassTop,
                width: glassW,
                height: glassH,
                child: Center(
                  child: Text('?', style: TextStyle(fontSize: glassW * 0.42, fontWeight: FontWeight.w900, color: const Color(0x660277BD))),
                ),
              ),
            // 온도계.
            Positioned(
              key: const ValueKey('g2-water-thermo'),
              left: w * 0.46 + glassW / 2 + 14,
              top: glassTop + glassH - thermoH,
              width: 22,
              height: thermoH,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFF90A4AE), width: 2),
                ),
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.all(3),
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 450),
                  heightFactor: level,
                  widthFactor: 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 450),
                    decoration: BoxDecoration(color: levelColor, borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ),
            if (form != null)
              Positioned(
                left: w * 0.46 - glassW / 2,
                top: glassTop + glassH + 6,
                width: glassW,
                child: Center(
                  child: ElemSciPop(
                    key: ValueKey('water-word-${v.c.index}'),
                    child: _Tag('${opts[form].emoji} ${opts[form].label}!', ink: _waterColors[form], size: 18),
                  ),
                ),
              ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 6,
              height: 34,
              child: ClipRect(
                child: Wrap(
                  key: const ValueKey('g2-water-history'),
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    for (final s in v.c.rounds.take(v.c.index))
                      _Tag('${s.emoji}→${opts[s.answer].emoji}', size: 15),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({required this.form, required this.t, required this.reveal});

  final int? form;
  final double t;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final glass = Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.84, h * 0.86);
    final inner = glass.deflate(5);
    final shape = RRect.fromRectAndCorners(glass, bottomLeft: const Radius.circular(18), bottomRight: const Radius.circular(18));
    canvas.drawRRect(shape, Paint()..color = Colors.white.withValues(alpha: 0.55));
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndCorners(inner, bottomLeft: const Radius.circular(14), bottomRight: const Radius.circular(14)));
    final p = Curves.easeOut.transform(reveal.clamp(0.0, 1.0));
    switch (form) {
      case 0:
        // 얼음 조각.
        final cube = inner.width * 0.36;
        final ice = Paint()..color = const Color(0xFFB3E5FC);
        final shine = Paint()..color = Colors.white.withValues(alpha: 0.8);
        final spots = [
          Offset(inner.left + inner.width * 0.27, inner.bottom - cube * 0.55),
          Offset(inner.left + inner.width * 0.7, inner.bottom - cube * 0.6),
          Offset(inner.left + inner.width * 0.48, inner.bottom - cube * 1.35),
          Offset(inner.left + inner.width * 0.26, inner.bottom - cube * 1.6),
        ];
        for (var i = 0; i < spots.length; i++) {
          final s = cube * (0.3 + 0.7 * p);
          final o = spots[i].translate(0, -(1 - p) * 30);
          canvas.save();
          canvas.translate(o.dx, o.dy);
          canvas.rotate((i.isEven ? 1 : -1) * 0.18);
          final rr = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s), Radius.circular(s * 0.18));
          canvas.drawRRect(rr, ice);
          canvas.drawRRect(rr, Paint()
            ..color = const Color(0xFF4FC3F7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
          canvas.drawRect(Rect.fromLTWH(-s * 0.3, -s * 0.32, s * 0.18, s * 0.42), shine);
          canvas.restore();
        }
      case 1:
        // 찰랑이는 물.
        final top = inner.bottom - inner.height * 0.62 * p;
        final path = Path()..moveTo(inner.left, inner.bottom);
        for (var x = 0.0; x <= inner.width; x += 4) {
          path.lineTo(inner.left + x, top + math.sin(x / inner.width * math.pi * 2 + t * math.pi * 2) * 4);
        }
        path
          ..lineTo(inner.right, inner.bottom)
          ..close();
        canvas.drawPath(path, Paint()..color = const Color(0xFF42A5F5).withValues(alpha: 0.75));
      case 2:
        // 바닥에 조금 남은 물 + 피어오르는 수증기.
        final low = inner.bottom - inner.height * 0.12 * (1 - p * 0.6);
        canvas.drawRect(Rect.fromLTRB(inner.left, low, inner.right, inner.bottom), Paint()..color = const Color(0xFF42A5F5).withValues(alpha: 0.7));
      default:
        canvas.drawRect(
          Rect.fromLTRB(inner.left, inner.bottom - inner.height * 0.35, inner.right, inner.bottom),
          Paint()..color = const Color(0xFFCFD8DC).withValues(alpha: 0.55),
        );
    }
    canvas.restore();
    canvas.drawRRect(shape, Paint()
      ..color = const Color(0xFF90A4AE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4);
    if (form == 2) {
      final steam = Paint()
        ..color = const Color(0xFF90A4AE).withValues(alpha: 0.7 * p)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final x0 = glass.left + glass.width * (0.28 + i * 0.22);
        final q = (t + i * 0.3) % 1.0;
        final path = Path()..moveTo(x0, glass.top + glass.height * 0.75 - q * 20);
        for (var k = 1; k <= 12; k++) {
          final y = glass.top + glass.height * 0.75 - q * 20 - k * h * 0.07;
          path.lineTo(x0 + math.sin(k * 0.9 + t * math.pi * 2 + i) * 6, y);
        }
        canvas.drawPath(path, steam);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlassPainter old) => old.form != form || old.t != t || old.reveal != reveal;
}

// ------------------------------------------------------------------
// 4단원: 새싹 화분 키우기 (5판 · 30초)
// ------------------------------------------------------------------

const kElemSciPlantSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 650,
  color: Color(0xFF43A047),
  grades: [
    ElemSciGrade('S', '번개 식물 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '새싹 지킴이', '🌱', 2, 20000),
    ElemSciGrade('B', '화분 친구', '🙂', 1, 30000),
  ],
  mission: '화분에게 꼭 필요한 돌봄을 골라 꽃을 피워 볼까요?',
  readyTip: '흙이 마르면 물, 어두우면 햇빛, 비좁으면 큰 화분이에요. 맞힐 때마다 쑥쑥 자라요!',
  principle: '식물은 물과 햇빛, 뿌리 뻗을 자리가 있어야 잘 자라요.',
  cheer: '🌱 쑥쑥 자랐어요!',
);

const _plantColors = [Color(0xFF1E88E5), Color(0xFFFFA000), Color(0xFF8D6E63)];

class ElemSciPlantBoard extends StatelessWidget {
  const ElemSciPlantBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciPlantSpec,
      stage: (context, v) => _PlantStage(v: v),
      controls: (context, v) => _choiceColumn(v, _plantColors),
    );
  }
}

/// 왼쪽 무대: 창가 화분. 맞힐 때마다 강낭콩이 한 뼘씩 자라고(새싹 → 잎 → 꽃),
/// 고른 돌봄(물방울 · 햇살 · 큰 화분)이 화분에 바로 보인다. 시든 동안에는 잎이 처진다.
class _PlantStage extends StatefulWidget {
  const _PlantStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_PlantStage> createState() => _PlantStageState();
}

class _PlantStageState extends State<_PlantStage> with TickerProviderStateMixin, _StageMotion<_PlantStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _PlantStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final total = math.max(1, v.c.rounds.length);
    final done = v.solvedCount;
    final bloom = done >= total;
    final playing = v.phase == ElemSciTaPhase.playing;
    final earlierBig = v.c.rounds.take(v.c.index).any((s) => s.answer == 2);
    final care = v.celebrating ? r.answer : null;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final p = care == null ? 0.0 : Curves.easeOut.transform(reveal.value);
            final growth = (v.c.index + (care == null ? 0 : p)) / total;
            final big = earlierBig ? 1.0 : (care == 2 ? p : 0.0);
            final geo = _PlantGeo(Size(w, h), growth: growth, big: big, droop: playing && care == null, sway: loop.value);
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: ElemSciScenePainter(bg: ElemSciBg.room))),
                Positioned.fill(
                  child: CustomPaint(
                    key: ValueKey('g2-plant-stage-$done'),
                    painter: _PlantPainter(geo: geo, care: care, p: p),
                  ),
                ),
                if (bloom)
                  Positioned(
                    key: const ValueKey('g2-plant-flower'),
                    left: geo.top.dx - h * 0.06,
                    top: geo.top.dy - h * 0.1,
                    child: ElemSciPop(child: ElemSciEmoji('🌷', size: h * 0.12)),
                  ),
                if (care != null)
                  Positioned(
                    key: ValueKey('g2-plant-care-$care'),
                    left: care == 1 ? w * 0.7 : (care == 0 ? geo.top.dx - h * 0.2 : geo.potRect.right - h * 0.02),
                    top: care == 1 ? h * 0.06 : (care == 0 ? geo.top.dy - h * 0.16 : geo.potRect.top - h * 0.04),
                    child: ElemSciPop(child: ElemSciEmoji(v.options[care].emoji, size: h * 0.1)),
                  ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: ElemSciShake(
                    trigger: v.c.tapCount,
                    active: v.c.lastOk == false,
                    child: _Tag('${r.emoji} ${r.label}', size: 19),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: _Tag('🌱 $done/$total', key: const ValueKey('g2-plant-count'), ink: const Color(0xFF2E7D32), size: 17),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// 화분·줄기 자리 계산(그림과 꽃·돌봄 이모지가 같은 자리를 쓴다).
class _PlantGeo {
  _PlantGeo(Size s, {required this.growth, required this.big, required this.droop, required this.sway}) {
    final potW = s.width * (0.3 + 0.12 * big);
    final potH = s.height * (0.16 + 0.04 * big);
    potRect = Rect.fromLTWH(s.width * 0.5 - potW / 2, s.height * 0.93 - potH, potW, potH);
    base = Offset(s.width * 0.5, potRect.top + 4);
    stemH = s.height * (0.06 + 0.44 * growth.clamp(0.0, 1.0));
    final bend = droop ? stemH * 0.35 : math.sin(sway * math.pi * 2) * 4;
    top = Offset(base.dx + bend, base.dy - stemH + (droop ? stemH * 0.12 : 0));
  }

  final double growth;
  final double big;
  final bool droop;
  final double sway;
  late final Rect potRect;
  late final Offset base;
  late final double stemH;
  late final Offset top;
}

class _PlantPainter extends CustomPainter {
  _PlantPainter({required this.geo, required this.care, required this.p});

  final _PlantGeo geo;
  final int? care;
  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    final pot = geo.potRect;
    // 햇살.
    if (care == 1) {
      final ray = Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.55 * p)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      final sun = Offset(size.width * 0.78, size.height * 0.12);
      for (var i = 0; i < 5; i++) {
        final to = Offset(geo.top.dx - 30 + i * 18, geo.top.dy + 10 + i * 6);
        canvas.drawLine(sun, Offset.lerp(sun, to, p)!, ray);
      }
    }
    // 화분.
    final body = Path()
      ..moveTo(pot.left, pot.top)
      ..lineTo(pot.right, pot.top)
      ..lineTo(pot.right - pot.width * 0.12, pot.bottom)
      ..lineTo(pot.left + pot.width * 0.12, pot.bottom)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFD9774B));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(pot.left - 6, pot.top - 8, pot.width + 12, 16), const Radius.circular(6)),
      Paint()..color = const Color(0xFFB85C35),
    );
    canvas.drawOval(Rect.fromLTWH(pot.left + 4, pot.top - 6, pot.width - 8, 12), Paint()..color = const Color(0xFF6D4C41));
    // 줄기.
    final green = geo.droop ? const Color(0xFF9E9D24) : const Color(0xFF43A047);
    final stem = Path()
      ..moveTo(geo.base.dx, geo.base.dy)
      ..quadraticBezierTo(geo.base.dx, geo.base.dy - geo.stemH * 0.6, geo.top.dx, geo.top.dy);
    canvas.drawPath(stem, Paint()
      ..color = green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round);
    // 잎(자랄수록 늘어난다).
    final leaves = 1 + (geo.growth * 4).floor().clamp(0, 4);
    final leafPaint = Paint()..color = geo.droop ? const Color(0xFFC0CA33) : const Color(0xFF66BB6A);
    for (var i = 0; i < leaves; i++) {
      final f = (i + 1) / (leaves + 1);
      final at = Offset.lerp(geo.base, geo.top, f)!;
      final side = i.isEven ? 1.0 : -1.0;
      final len = 18 + geo.stemH * 0.18;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(side * (geo.droop ? 1.25 : 0.65));
      canvas.drawOval(Rect.fromLTWH(0, -len * 0.22, len * side, len * 0.44), leafPaint);
      canvas.restore();
    }
    // 물방울.
    if (care == 0) {
      final drop = Paint()..color = const Color(0xFF29B6F6).withValues(alpha: 0.85);
      for (var i = 0; i < 6; i++) {
        final x = pot.left + pot.width * (0.15 + i * 0.14);
        final y = geo.top.dy - 20 + (pot.top - geo.top.dy + 20) * ((p + i * 0.17) % 1.0);
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 7, height: 11), drop);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PlantPainter old) => true;
}

// ------------------------------------------------------------------
// 5단원: 동물 집 찾아 주기 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciHabitatSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF6D4C41),
  grades: [
    ElemSciGrade('S', '번개 동물 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '동물 집 탐험가', '🐾', 2, 24000),
    ElemSciGrade('B', '동물 친구', '🙂', 1, 35000),
  ],
  mission: '길 잃은 동물을 알맞은 집으로 보내 볼까요?',
  readyTip: '땅 위, 땅속, 물속 중 동물이 사는 곳을 골라요. 맞히면 동물이 집으로 쏙!',
  principle: '동물은 몸 생김새에 맞는 곳에서 살아요.',
  cheer: '🏠 집을 찾았어요!',
);

const _habitatColors = [Color(0xFF43A047), Color(0xFF8D6E63), Color(0xFF1E88E5)];

class ElemSciHabitatBoard extends StatelessWidget {
  const ElemSciHabitatBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciHabitatSpec,
      stage: (context, v) => _HabitatStage(v: v),
      controls: (context, v) => _choiceColumn(v, _habitatColors),
    );
  }
}

/// 땅 위·땅속·물속 구역(무대 비율).
Rect _habitatZone(int i, Size s) => switch (i) {
  0 => Rect.fromLTWH(s.width * 0.03, s.height * 0.12, s.width * 0.55, s.height * 0.3),
  1 => Rect.fromLTWH(s.width * 0.03, s.height * 0.5, s.width * 0.55, s.height * 0.46),
  _ => Rect.fromLTWH(s.width * 0.63, s.height * 0.5, s.width * 0.35, s.height * 0.46),
};

/// 왼쪽 무대: 땅 위(풀밭) · 땅속(굴) · 물속(연못) 단면. 오른쪽 위 하늘에서 기다리던
/// 동물 카드가 맞히면 알맞은 구역으로 쏙 들어가고, 들어간 동물은 그 구역에 남는다.
class _HabitatStage extends StatefulWidget {
  const _HabitatStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_HabitatStage> createState() => _HabitatStageState();
}

class _HabitatStageState extends State<_HabitatStage> with TickerProviderStateMixin, _StageMotion<_HabitatStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _HabitatStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final opts = v.c.game.options;
    final settled = v.c.rounds.take(v.c.index).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        final card = math.min(size.height * 0.15, size.width * 0.2);
        final cardW = card * 1.5;
        final target = _habitatZone(r.answer, size).center;
        final home = Offset(size.width * 0.805, size.height * 0.04 + card * 0.7);
        final at = v.celebrating ? target : home;
        return Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: loop,
                builder: (context, _) => CustomPaint(painter: _HabitatPainter(t: loop.value)),
              ),
            ),
            for (var i = 0; i < 3; i++)
              Positioned.fromRect(
                rect: _habitatZone(i, size),
                child: Stack(
                  key: ValueKey('g2-habitat-zone-$i'),
                  children: [
                    Positioned(left: 0, top: 0, child: _Tag('${opts[i].emoji} ${opts[i].label}', ink: _habitatColors[i], size: 15)),
                    Positioned.fill(
                      top: 30,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              for (final s in settled)
                                if (s.answer == i) ElemSciPop(key: ValueKey('home-${s.id}'), child: ElemSciEmoji(s.emoji, size: math.min(30, card * 0.5))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            AnimatedPositioned(
              key: ValueKey('g2-habitat-card-${r.id}-${v.c.index}'),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeInOutBack,
              left: at.dx - cardW / 2,
              top: at.dy - card * 0.7,
              width: cardW,
              height: card * 1.4,
              child: AnimatedScale(
                scale: v.celebrating ? 0.7 : 1,
                duration: const Duration(milliseconds: 520),
                child: ElemSciShake(
                  trigger: v.c.tapCount,
                  active: v.c.lastOk == false,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: v.celebrating ? _habitatColors[r.answer] : const Color(0xFFFFCC80), width: 3),
                      boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 4))],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElemSciEmoji(r.emoji, size: card * 0.8),
                            Text(r.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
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
      },
    );
  }
}

class _HabitatPainter extends CustomPainter {
  _HabitatPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final groundY = h * 0.44;
    final pondX = w * 0.6;
    // 하늘.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, groundY),
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF81D4FA), Color(0xFFE1F5FE)]).createShader(Rect.fromLTWH(0, 0, w, groundY)),
    );
    canvas.drawCircle(Offset(w * 0.08, h * 0.07), h * 0.04, Paint()..color = const Color(0xFFFFD54F));
    // 땅속(흙 단면).
    canvas.drawRect(Rect.fromLTWH(0, groundY, pondX, h - groundY), Paint()..color = const Color(0xFF8D6E63));
    final tunnel = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final tun = Path()
      ..moveTo(pondX * 0.12, groundY + 6)
      ..quadraticBezierTo(pondX * 0.2, h * 0.7, pondX * 0.45, h * 0.66)
      ..quadraticBezierTo(pondX * 0.75, h * 0.62, pondX * 0.82, h * 0.9);
    canvas.drawPath(tun, tunnel);
    final pebble = Paint()..color = const Color(0xFFA1887F);
    final rnd = math.Random(7);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(Offset(rnd.nextDouble() * pondX, groundY + 14 + rnd.nextDouble() * (h - groundY - 18)), 2 + rnd.nextDouble() * 3, pebble);
    }
    // 풀밭(땅 위).
    canvas.drawRect(Rect.fromLTWH(0, groundY - 8, pondX + 6, 14), Paint()..color = const Color(0xFF66BB6A));
    final blade = Paint()
      ..color = const Color(0xFF43A047)
      ..strokeWidth = 3;
    for (var x = 4.0; x < pondX; x += 11) {
      canvas.drawLine(Offset(x, groundY - 6), Offset(x + 3, groundY - 16), blade);
    }
    // 나무.
    final treeX = w * 0.5;
    canvas.drawRect(Rect.fromLTWH(treeX - 5, groundY - h * 0.16, 10, h * 0.16), Paint()..color = const Color(0xFF795548));
    canvas.drawCircle(Offset(treeX, groundY - h * 0.19), h * 0.065, Paint()..color = const Color(0xFF388E3C));
    // 연못(물속 단면).
    final waterTop = h * 0.42;
    canvas.drawRect(Rect.fromLTWH(pondX, groundY - 4, w - pondX, h), Paint()..color = const Color(0xFF795548));
    final water = Rect.fromLTWH(pondX + 8, waterTop, w - pondX - 8, h - waterTop);
    canvas.drawRect(
      water,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4FC3F7), Color(0xFF0277BD)]).createShader(water),
    );
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..moveTo(water.left, waterTop + 4);
    for (var x = 0.0; x <= water.width; x += 4) {
      path.lineTo(water.left + x, waterTop + 4 + math.sin(x / 18 + t * math.pi * 2) * 3);
    }
    canvas.drawPath(path, wave);
    // 물풀.
    final weed = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    for (var i = 0; i < 3; i++) {
      final x = water.left + water.width * (0.2 + i * 0.3);
      final p = Path()..moveTo(x, h);
      for (var k = 1; k <= 6; k++) {
        p.lineTo(x + math.sin(k + t * math.pi * 2 + i) * 5, h - k * h * 0.04);
      }
      canvas.drawPath(p, weed);
    }
  }

  @override
  bool shouldRepaint(covariant _HabitatPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 6단원: 아기와 어른 짝 찾기 (5판 · 30초)
// ------------------------------------------------------------------

const kElemSciGrowSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 650,
  color: Color(0xFF8E24AA),
  grades: [
    ElemSciGrade('S', '번개 한살이 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '쑥쑥 탐험가', '🐣', 2, 20000),
    ElemSciGrade('B', '아기 동물 친구', '🙂', 1, 30000),
  ],
  mission: '아기 동물이 자란 모습을 찾아 짝을 지어 볼까요?',
  readyTip: '아기 때 모습이 어른과 많이 다른 동물도 있어요. 잘 보고 골라요.',
  principle: '동물은 태어나 자라면서 모습이 바뀌어요.',
  cheer: '💞 짝을 찾았어요!',
);

const _growColors = [Color(0xFF8E24AA), Color(0xFF5E35B1), Color(0xFFD81B60)];

class ElemSciGrowBoard extends StatelessWidget {
  const ElemSciGrowBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciGrowSpec,
      stage: (context, v) => _GrowStage(v: v),
      controls: (context, v) => _choiceColumn(v, _growColors),
    );
  }
}

/// 왼쪽 무대: 풀밭 위 「아기 → 쑥쑥 → ?」 카드. 맞히면 ? 카드가 자란 모습으로 바뀌고
/// 성장 화살표가 채워진다. 짝 지은 동물은 아래 줄에 「아기→어른」으로 모인다.
class _GrowStage extends StatefulWidget {
  const _GrowStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_GrowStage> createState() => _GrowStageState();
}

class _GrowStageState extends State<_GrowStage> with TickerProviderStateMixin, _StageMotion<_GrowStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _GrowStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final adult = v.celebrating ? v.options[r.answer] : null;
    final pairs = v.c.rounds.take(v.c.index).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final cs = math.min(w * 0.3, h * 0.3);
        final cardTop = h * 0.2;
        Widget card({required Key key, required Widget child, required Color border}) => Container(
          key: key,
          width: cs,
          height: cs,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border, width: 4),
            boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 4))],
          ),
          alignment: Alignment.center,
          child: child,
        );
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: ElemSciScenePainter(bg: ElemSciBg.garden))),
            Positioned(
              left: w * 0.06,
              top: cardTop,
              child: ElemSciShake(
                trigger: v.c.tapCount,
                active: v.c.lastOk == false,
                child: card(
                  key: const ValueKey('g2-grow-baby'),
                  border: const Color(0xFFFFCC80),
                  child: ElemSciPop(key: ValueKey('baby-${r.id}-${v.c.index}'), child: _AnimalIcon(r.emoji, size: cs * 0.55)),
                ),
              ),
            ),
            Positioned(
              left: w * 0.06 + cs,
              width: w * 0.88 - cs * 2,
              top: cardTop,
              height: cs,
              child: AnimatedBuilder(
                animation: Listenable.merge([loop, reveal]),
                builder: (context, _) => CustomPaint(
                  painter: _GrowArrowPainter(fill: adult == null ? 0 : reveal.value, t: loop.value),
                ),
              ),
            ),
            Positioned(
              right: w * 0.06,
              top: cardTop,
              child: card(
                key: ValueKey(adult == null ? 'g2-grow-adult-unknown' : 'g2-grow-adult-${r.answer}'),
                border: adult == null ? const Color(0xFFCE93D8) : ElemSciColors.good,
                child: adult == null
                    ? Text('?', style: TextStyle(fontSize: cs * 0.5, fontWeight: FontWeight.w900, color: const Color(0xFFAB47BC)))
                    : ElemSciPop(key: ValueKey('adult-${r.id}-${v.c.index}'), child: ElemSciEmoji(adult.emoji, size: cs * 0.58)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: cardTop + cs + 10,
              child: Center(
                child: _Tag('${r.label} → ${adult?.label ?? '?'}', ink: const Color(0xFF6A1B9A), size: 19),
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              height: h * 0.2,
              child: _PairTray(key: const ValueKey('g2-grow-pairs'), pairs: pairs, game: v.c.game),
            ),
          ],
        );
      },
    );
  }
}

class _PairTray extends StatelessWidget {
  const _PairTray({super.key, required this.pairs, required this.game});

  final List<ElemSciGameRound> pairs;
  final ElemScienceMiniGame game;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCE93D8), width: 3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            const Positioned(
              left: 8,
              right: 8,
              top: 4,
              height: 22,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('💞 짝 지은 친구', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF8E24AA))),
              ),
            ),
            Positioned.fill(
              top: 26,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                children: [
                  for (final s in pairs)
                    ElemSciPop(
                      key: ValueKey('pair-${s.id}'),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            WidgetSpan(alignment: PlaceholderAlignment.middle, child: _AnimalIcon(s.emoji, size: 22)),
                            const TextSpan(text: '→', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF8E24AA))),
                            WidgetSpan(alignment: PlaceholderAlignment.middle, child: ElemSciEmoji(game.optionsFor(s)[s.answer].emoji, size: 24)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GrowArrowPainter extends CustomPainter {
  _GrowArrowPainter({required this.fill, required this.t});

  final double fill;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.5;
    const left = 10.0;
    final right = size.width - 14;
    const dots = 4;
    for (var i = 0; i < dots; i++) {
      final f = (i + 0.5) / dots;
      final on = fill >= f;
      final pulse = on ? 1.0 : 0.8 + 0.2 * math.sin((t + i * 0.2) * math.pi * 2);
      canvas.drawCircle(
        Offset(left + (right - left) * f, y),
        (on ? 8 : 6) * pulse,
        Paint()..color = on ? const Color(0xFF66BB6A) : const Color(0xFFE1BEE7),
      );
    }
    final head = Path()
      ..moveTo(right + 10, y)
      ..lineTo(right - 6, y - 12)
      ..lineTo(right - 6, y + 12)
      ..close();
    canvas.drawPath(head, Paint()..color = fill >= 1 ? const Color(0xFF66BB6A) : const Color(0xFFCE93D8));
  }

  @override
  bool shouldRepaint(covariant _GrowArrowPainter old) => old.fill != fill || old.t != t;
}
