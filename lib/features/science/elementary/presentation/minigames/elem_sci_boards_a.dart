/// 미니게임 보드 1: 오감 탐정 · 계절 옷장 · 생물/무생물 바구니.
///
/// 세 게임 모두 [ElemSciTimeAttackBoard]의 좌우 2단 시간 도전 구조를 쓴다.
/// 이 파일에는 게임마다 다른 왼쪽 실험 무대와 오른쪽 보기 단추만 둔다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 1단원: 오감 탐정 짝꿍 찾기 (5판 · 30초)
// ------------------------------------------------------------------

const kElemSciSensesSpec = ElemSciTimeSpec(
  limitMs: 30000,
  color: Color(0xFF6A1B9A),
  grades: [
    ElemSciGrade('S', '번개 오감 탐정', '⚡', 3, 12000),
    ElemSciGrade('A', '눈치 빠른 탐정', '🔎', 2, 20000),
    ElemSciGrade('B', '꼼꼼 탐정 친구', '🙂', 1, 30000),
  ],
  mission: '오감 탐정이 되어 단서를 빨리 찾아 볼까요?',
  readyTip: '사물을 보고 눈·귀·코·혀·손 중 알맞은 단추를 눌러요. 틀려도 괜찮아요!',
  principle: '눈·귀·코·혀·손으로 보고, 듣고, 맡고, 맛보고, 만져요.',
  cheer: '🔎 단서를 찾았어요!',
);

const _senseColors = [
  Color(0xFF42A5F5),
  Color(0xFFAB47BC),
  Color(0xFF66BB6A),
  Color(0xFFEF5350),
  Color(0xFFFFA726),
];

class ElemSciSensesBoard extends StatelessWidget {
  const ElemSciSensesBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciSensesSpec,
      stage: (context, v) => _SensesStage(v: v),
      controls: (context, v) => LayoutBuilder(
        builder: (context, box) {
          const gap = 8.0;
          final w = (box.maxWidth - gap * 2) / 3 - 0.5;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < v.options.length; i++)
                SizedBox(
                  width: w,
                  child: ElemSciTaChoice(
                    v: v,
                    index: i,
                    color: _senseColors[i % _senseColors.length],
                    height: 88,
                    vertical: true,
                    emojiSize: 38,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 왼쪽 무대: 탐정 돋보기 속 사물 카드 + 찾은 단서 줄.
class _SensesStage extends StatelessWidget {
  const _SensesStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  Widget build(BuildContext context) {
    final r = v.round;
    final solved = v.celebrating;
    final found = v.solvedCount;
    final total = v.c.rounds.length;
    return LayoutBuilder(
      builder: (context, box) {
        return Column(
          children: [
            Expanded(
              child: ElemSciShake(
                trigger: v.c.tapCount,
                active: v.c.lastOk == false,
                child: ElemSciBounce(
                  trigger: v.c.tapCount,
                  active: v.c.lastOk == true,
                  child: CustomPaint(
                    painter: _DetectivePainter(solved: solved),
                    child: Center(
                      child: ElemSciPop(
                        key: ValueKey('sense-item-${r.id}-${v.c.index}'),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElemSciEmoji(r.emoji, size: math.min(104, box.maxHeight * 0.24)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                              child: Text(
                                r.label,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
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
            Container(
              key: const ValueKey('elem-sci-senses-clues'),
              color: const Color(0xFFFFF3D6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  const Text('🔎 찾은 단서', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 6,
                      children: [
                        for (var i = 0; i < total; i++)
                          SizedBox(
                            width: 38,
                            height: 38,
                            child: Center(
                              child: i < found
                                  ? ElemSciPop(key: ValueKey('clue-$i-${v.c.rounds[i].id}'), child: ElemSciEmoji(v.c.rounds[i].emoji, size: 30))
                                  : const Text('❔', style: TextStyle(fontSize: 24, color: Color(0xFFBDB6A8))),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DetectivePainter extends CustomPainter {
  _DetectivePainter({required this.solved});

  final bool solved;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: solved
              ? const [Color(0xFFF1FFF2), Color(0xFFC8EFCB)]
              : const [Color(0xFFFFFDF5), Color(0xFFFFE6B8)],
        ).createShader(rect),
    );
    final dot = Paint()..color = const Color(0x22B07A2A);
    for (var x = 12.0; x < size.width; x += 28) {
      for (var y = 12.0; y < size.height; y += 28) {
        canvas.drawCircle(Offset(x, y), 2, dot);
      }
    }
    // 돋보기 테두리.
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.38;
    canvas.drawCircle(c, r, Paint()..color = Colors.white.withValues(alpha: 0.6));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );
    final handle = Paint()
      ..color = const Color(0xFF6D4C41)
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final a = Offset(math.cos(math.pi / 4), math.sin(math.pi / 4));
    canvas.drawLine(c + a * (r + 4), c + a * (r + r * 0.45), handle);
  }

  @override
  bool shouldRepaint(covariant _DetectivePainter old) => old.solved != solved;
}

// ------------------------------------------------------------------
// 2단원: 계절 옷장 꾸미기 (5판 · 30초)
// ------------------------------------------------------------------

const kElemSciWardrobeSpec = ElemSciTimeSpec(
  limitMs: 30000,
  color: Color(0xFF00897B),
  grades: [
    ElemSciGrade('S', '번개 옷장 요정', '⚡', 3, 12000),
    ElemSciGrade('A', '날씨 척척 코디', '🧥', 2, 20000),
    ElemSciGrade('B', '옷장 친구', '🙂', 1, 30000),
  ],
  mission: '창밖 날씨를 보고 친구에게 꼭 맞는 것을 골라 줘요!',
  readyTip: '계절과 날씨에 맞는 옷이나 물건을 옷장에서 골라요.',
  principle: '계절과 날씨에 따라 입고 챙기는 것이 달라져요.',
  cheer: '👕 꼭 맞는 옷이에요!',
);

ElemSciBg _seasonBg(String emoji) => switch (emoji) {
  '❄️' || '⛄' => ElemSciBg.winter,
  '☀️' || '🏖️' => ElemSciBg.summer,
  '🌧️' => ElemSciBg.rain,
  '🍂' || '🍁' => ElemSciBg.autumn,
  _ => ElemSciBg.spring,
};

class ElemSciWardrobeBoard extends StatelessWidget {
  const ElemSciWardrobeBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciWardrobeSpec,
      stage: (context, v) => _WardrobeStage(v: v),
      controls: (context, v) => _WardrobeControls(v: v),
    );
  }
}

/// 왼쪽 무대: 계절·날씨 창문 + 친구 캐릭터(맞히면 고른 옷이 입혀진다).
class _WardrobeStage extends StatelessWidget {
  const _WardrobeStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  Widget build(BuildContext context) {
    final r = v.round;
    final worn = v.celebrating ? v.options[r.answer] : null;
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: ElemSciScenePainter(bg: _seasonBg(r.emoji)))),
        Positioned(
          left: 0,
          right: 0,
          bottom: 8,
          top: 46,
          child: ElemSciShake(
            trigger: v.c.tapCount,
            active: v.c.lastOk == false,
            child: ElemSciBounce(
              trigger: v.c.tapCount,
              active: v.c.lastOk == true,
              child: CustomPaint(painter: _KidPainter()),
            ),
          ),
        ),
        if (worn != null)
          Align(
            alignment: const Alignment(0.0, 0.2),
            child: ElemSciPop(
              key: ValueKey('worn-${r.id}-${v.c.index}'),
              duration: const Duration(milliseconds: 600),
              child: ElemSciEmoji(worn.emoji, size: 70),
            ),
          ),
        Positioned(
          left: 10,
          top: 10,
          child: Container(
            key: const ValueKey('elem-sci-wardrobe-weather'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(14)),
            child: Text('${r.emoji} ${r.label}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
          ),
        ),
      ],
    );
  }
}

/// 오른쪽 옷장: 문이 열린 옷장 안에 3지선다 카드.
class _WardrobeControls extends StatelessWidget {
  const _WardrobeControls({required this.v});

  final ElemSciTimeAttackView v;

  @override
  Widget build(BuildContext context) {
    return ElemSciBounce(
      trigger: v.c.tapCount,
      active: v.c.lastOk == true,
      child: CustomPaint(
        painter: _WardrobePainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 34, 26, 22),
          child: Column(
            children: [
              for (var i = 0; i < v.options.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                ElemSciTaChoice(v: v, index: i, color: const Color(0xFF8D6E63), height: 58, emojiSize: 34),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 옷장 그림(나무 틀 · 열린 문 · 옷걸이 봉).
class _WardrobePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(10, 8, size.width - 20, size.height - 16), const Radius.circular(18));
    canvas.drawRRect(body, Paint()..color = const Color(0xFFA1754C));
    canvas.drawRRect(body.deflate(12), Paint()..color = const Color(0xFFF6E7CF));
    final rod = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(30, 30), Offset(size.width - 30, 30), rod);
    final door = Paint()..color = const Color(0xFF8B5E3C);
    canvas.drawPath(
      Path()
        ..moveTo(10, 14)
        ..lineTo(0, 0)
        ..lineTo(0, size.height)
        ..lineTo(10, size.height - 14)
        ..close(),
      door,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - 10, 14)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width - 10, size.height - 14)
        ..close(),
      door,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 옷을 입혀 줄 친구(사람 귀, 동그란 얼굴).
class _KidPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final h = size.height;
    final head = h * 0.17;
    final headC = Offset(cx, h * 0.24);
    final skin = Paint()..color = const Color(0xFFFFD7B5);
    // 몸.
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.6), width: head * 1.9, height: h * 0.4), Radius.circular(head * 0.5)),
      Paint()..color = const Color(0xFF90CAF9),
    );
    final leg = Paint()
      ..color = const Color(0xFF5C6BC0)
      ..strokeWidth = head * 0.35
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - head * 0.4, h * 0.78), Offset(cx - head * 0.45, h * 0.95), leg);
    canvas.drawLine(Offset(cx + head * 0.4, h * 0.78), Offset(cx + head * 0.45, h * 0.95), leg);
    final arm = Paint()
      ..color = const Color(0xFFFFD7B5)
      ..strokeWidth = head * 0.28
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - head * 0.9, h * 0.48), Offset(cx - head * 1.4, h * 0.66), arm);
    canvas.drawLine(Offset(cx + head * 0.9, h * 0.48), Offset(cx + head * 1.4, h * 0.66), arm);
    // 머리(사람 귀는 얼굴 옆).
    canvas.drawCircle(headC.translate(-head * 0.98, head * 0.1), head * 0.2, skin);
    canvas.drawCircle(headC.translate(head * 0.98, head * 0.1), head * 0.2, skin);
    canvas.drawCircle(headC, head, skin);
    canvas.drawArc(Rect.fromCircle(center: headC, radius: head * 1.02), math.pi * 1.02, math.pi * 0.96, true,
        Paint()..color = const Color(0xFF5D4037));
    final eye = Paint()..color = const Color(0xFF3E2723);
    canvas.drawCircle(headC.translate(-head * 0.36, head * 0.15), head * 0.1, eye);
    canvas.drawCircle(headC.translate(head * 0.36, head * 0.15), head * 0.1, eye);
    canvas.drawCircle(headC.translate(-head * 0.6, head * 0.45), head * 0.12, Paint()..color = const Color(0x55FF8A80));
    canvas.drawCircle(headC.translate(head * 0.6, head * 0.45), head * 0.12, Paint()..color = const Color(0x55FF8A80));
    canvas.drawArc(
      Rect.fromCenter(center: headC.translate(0, head * 0.45), width: head * 0.6, height: head * 0.35),
      0,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFD84315)
        ..style = PaintingStyle.stroke
        ..strokeWidth = head * 0.08
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ------------------------------------------------------------------
// 3단원: 생물·무생물 분류 놀이 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciLivingSpec = ElemSciTimeSpec(
  limitMs: 35000,
  color: Color(0xFF2E7D32),
  grades: [
    ElemSciGrade('S', '생명 지킴이 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '분류 탐험가', '🌱', 2, 24000),
    ElemSciGrade('B', '분류 친구', '🙂', 1, 35000),
  ],
  mission: '카드를 살아 있는 것과 살아 있지 않은 것으로 나눠 볼까요?',
  readyTip: '살아 있으면 초록 바구니, 살아 있지 않으면 회색 바구니로 보내요.',
  principle: '살아 있는 것은 먹고 자라고, 살아 있지 않은 것은 자라지 않아요.',
  cheer: '🧺 쏙 들어갔어요!',
);

class ElemSciLivingBoard extends StatelessWidget {
  const ElemSciLivingBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciLivingSpec,
      stage: (context, v) => _LivingStage(v: v),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            ElemSciTaChoice(
              v: v,
              index: i,
              color: _basketColor(i),
              height: 74,
              emojiSize: 38,
            ),
          ],
        ],
      ),
    );
  }
}

Color _basketColor(int i) => i == 0 ? const Color(0xFF43A047) : const Color(0xFF78909C);

/// 왼쪽 무대: 위에 지금 카드, 아래에 초록(생물)·회색(무생물) 바구니.
/// 맞힌 카드가 바구니에 차곡차곡 쌓인다(바구니 안 그림은 맞힌 판에서 그대로 계산).
class _LivingStage extends StatelessWidget {
  const _LivingStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  Widget build(BuildContext context) {
    final r = v.round;
    final solved = v.celebrating;
    final target = r.answer == 0 ? const Alignment(-0.5, 0.55) : const Alignment(0.5, 0.55);
    final solvedRounds = v.c.rounds.take(v.solvedCount).toList();
    return Container(
      color: const Color(0xFFFFF7E2),
      child: LayoutBuilder(
        builder: (context, box) {
          return Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: box.maxHeight * 0.58,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        for (var i = 0; i < 2; i++) ...[
                          if (i == 1) const SizedBox(width: 12),
                          Expanded(
                            child: _Basket(
                              index: i,
                              label: '${v.c.game.options[i].emoji} ${v.c.game.options[i].label}',
                              items: [for (final s in solvedRounds) if (s.answer == i) s],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedAlign(
                key: ValueKey('living-item-${r.id}-${v.c.index}'),
                alignment: solved ? target : const Alignment(0, -0.8),
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeInBack,
                child: AnimatedScale(
                  scale: solved ? 0.35 : 1,
                  duration: const Duration(milliseconds: 520),
                  child: AnimatedOpacity(
                    opacity: solved ? 0 : 1,
                    duration: const Duration(milliseconds: 520),
                    child: ElemSciShake(
                      trigger: v.c.tapCount,
                      active: v.c.lastOk == false,
                      child: ElemSciPop(
                        key: ValueKey('living-pop-${r.id}-${v.c.index}'),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: const Color(0xFFFFCC80), width: 3),
                            boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 5))],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElemSciEmoji(r.emoji, size: math.min(80, box.maxHeight * 0.19)),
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
        },
      ),
    );
  }
}

class _Basket extends StatelessWidget {
  const _Basket({required this.index, required this.label, required this.items});

  final int index;
  final String label;
  final List<ElemSciGameRound> items;

  @override
  Widget build(BuildContext context) {
    final color = _basketColor(index);
    return CustomPaint(
      key: ValueKey('elem-sci-basket-$index'),
      painter: _BasketPainter(color),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
                child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              ),
            ),
            const Spacer(),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final s in items) ElemSciPop(key: ValueKey('basket-$index-${s.id}'), child: ElemSciEmoji(s.emoji, size: 28)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 엮은 바구니 그림.
class _BasketPainter extends CustomPainter {
  _BasketPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * 0.28;
    final body = Path()
      ..moveTo(0, top)
      ..lineTo(size.width, top)
      ..lineTo(size.width * 0.9, size.height)
      ..lineTo(size.width * 0.1, size.height)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFD7A86E));
    final weave = Paint()
      ..color = const Color(0xFFB07D45)
      ..strokeWidth = 3;
    for (var y = top + 12; y < size.height; y += 14) {
      canvas.drawLine(Offset(size.width * 0.04, y), Offset(size.width * 0.96, y), weave);
    }
    for (var x = size.width * 0.12; x < size.width * 0.9; x += 22) {
      canvas.drawLine(Offset(x, top), Offset(x + (x < size.width / 2 ? 4 : -4), size.height), weave);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-4, top - 8, size.width + 8, 16), const Radius.circular(8)),
      Paint()..color = color,
    );
    final handle = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    canvas.drawArc(Rect.fromLTWH(size.width * 0.22, 0, size.width * 0.56, top * 1.6), math.pi, math.pi, false, handle);
  }

  @override
  bool shouldRepaint(covariant _BasketPainter old) => old.color != color;
}
