/// 초5 미니게임 보드: 열 이동 · 행성 순서 · 용액 분류 · 물방울 날씨 · 속력 비교 · 산성·염기성 분류.
///
/// 여섯 게임 모두 초1~초4와 같은 [ElemSciTimeAttackBoard](좌우 2단 45:55 · 제한시간 ·
/// 연속 라운드 · S/A/B 등급 · 즉시 재도전)를 쓴다. 이 파일에는 게임마다 다른 왼쪽 체험 무대와
/// 오른쪽 보기 단추만 둔다. 무대는 모두 `Stack`·`Positioned`로만 쌓아 세로 폴백처럼 좁은
/// 칸에서도 넘침(overflow)이 생기지 않게 했다.
///
/// 정답을 맞히기 전에는 무대에 정답 단서(이동한 카드 · 바뀐 ? 카드 · 지시약 색 · 앞서 나간 말)를 보여 주지 않는다.
library;


import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g5_props_patch.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 공용 조각
// ------------------------------------------------------------------

/// 이모지 또는 `@소품` 하나를 [size] 높이로 그린다.
class _G5Icon extends StatelessWidget {
  const _G5Icon(this.code, {required this.size});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (ElemSciProp.isProp(code)) {
      return SizedBox(
        width: ElemSciProp.widthFor(code, size),
        height: size,
        child: ElemSciProp(ElemSciProp.codeOf(code)),
      );
    }
    return ElemSciEmoji(code, size: size);
  }
}

/// 보기 단추 세로 줄(보기 2개는 크게, 3개는 조금 낮게). 공통 [ElemSciTaChoice]를 쓴다.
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
  const _Tray({super.key, required this.label, required this.color, required this.codes});

  final String label;
  final Color color;
  final List<String> codes;

  static const iconSize = 26.0;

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
                    for (var i = 0; i < codes.length; i++)
                      ElemSciPop(key: ValueKey('g5-tray-$label-$i'), child: _G5Icon(codes[i], size: iconSize)),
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

/// 지금 판 물건 카드(이모지/소품 + 이름). 오답이면 흔들린다.
class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.v, required this.size, required this.border});

  final ElemSciTimeAttackView v;
  final double size;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final r = v.round;
    return ElemSciShake(
      trigger: v.c.tapCount,
      active: v.c.lastOk == false,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 3),
          boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _G5Icon(r.emoji, size: size * 0.8),
                Text(r.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
// 구역 무대(1·3·4단원 공용): 위에서 기다리던 카드가 맞히면 알맞은 구역으로 쏙 들어간다.
// ------------------------------------------------------------------

typedef _ZoneRect = Rect Function(int index, Size size);
typedef _ScenePainterBuilder = CustomPainter Function(double t);

class _ZoneStage extends StatefulWidget {
  const _ZoneStage({
    required this.v,
    required this.keyPrefix,
    required this.colors,
    required this.zone,
    required this.painter,
    required this.home,
  });

  final ElemSciTimeAttackView v;
  final String keyPrefix;
  final List<Color> colors;
  final _ZoneRect zone;
  final _ScenePainterBuilder painter;

  /// 카드가 기다리는 자리(무대 비율).
  final Alignment home;

  @override
  State<_ZoneStage> createState() => _ZoneStageState();
}

class _ZoneStageState extends State<_ZoneStage> with TickerProviderStateMixin, _StageMotion<_ZoneStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _ZoneStage oldWidget) {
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
        final home = widget.home.alongSize(size);
        final at = v.celebrating ? widget.zone(r.answer, size).center : home;
        return Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: loop,
                builder: (context, _) => CustomPaint(painter: widget.painter(loop.value)),
              ),
            ),
            for (var i = 0; i < opts.length; i++)
              Positioned.fromRect(
                rect: widget.zone(i, size),
                child: Stack(
                  key: ValueKey('${widget.keyPrefix}-zone-$i'),
                  children: [
                    Positioned(left: 0, top: 0, child: _Tag('${opts[i].emoji} ${opts[i].label}', ink: widget.colors[i], size: 15)),
                    Positioned.fill(
                      top: 30,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              for (final s in settled)
                                if (s.answer == i)
                                  ElemSciPop(key: ValueKey('${widget.keyPrefix}-home-${s.id}'), child: _G5Icon(s.emoji, size: math.min(30, card * 0.5))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            AnimatedPositioned(
              key: ValueKey('${widget.keyPrefix}-card-${r.id}-${v.c.index}'),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeInOutBack,
              left: at.dx - cardW / 2,
              top: at.dy - card * 0.7,
              width: cardW,
              height: card * 1.4,
              child: AnimatedScale(
                scale: v.celebrating ? 0.7 : 1,
                duration: const Duration(milliseconds: 520),
                child: _ItemCard(v: v, size: card, border: v.celebrating ? widget.colors[r.answer] : const Color(0xFFFFCC80)),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 아래쪽에 가로로 세 칸을 나란히 놓는 구역(카드는 위 가운데에서 기다린다).
Rect _threeColumns(int i, Size s) => Rect.fromLTWH(s.width * (0.02 + i * 0.33), s.height * 0.46, s.width * 0.3, s.height * 0.5);

Paint _vGradient(Rect r, List<Color> colors) =>
    Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors).createShader(r);


/// 보기 단추(이모지 대신 `@소품`도 그린다). 흔들림·통통·정답 표시는 [ElemSciTaChoice]와 같다.
class _G5Choice extends StatelessWidget {
  const _G5Choice({required this.v, required this.index, required this.color});

  final ElemSciTimeAttackView v;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final o = v.options[index];
    final isAnswer = v.celebrating && index == v.round.answer;
    return ElemSciShake(
      trigger: v.c.tapCount,
      active: v.wrongPicked(index),
      child: ElemSciBounce(
        trigger: v.c.tapCount,
        active: isAnswer,
        child: Material(
          color: isAnswer ? ElemSciColors.goodFill : Colors.white,
          borderRadius: BorderRadius.circular(22),
          elevation: 2,
          child: InkWell(
            key: ValueKey('elem-sci-game-opt-$index'),
            borderRadius: BorderRadius.circular(22),
            onTap: v.canPick ? () => v.pick(index) : null,
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: isAnswer ? ElemSciColors.good : color, width: 4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _G5Icon(o.emoji, size: 32),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      o.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: isAnswer ? ElemSciColors.good : color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


/// 왼쪽 무대(2단원 행성 순서): 「지금 → ?」 두 카드. 맞히면 ? 카드가 정답 모습으로 바뀌고 화살표가 채워진다.
/// [reversed]인 판(「바로 전」 묻기)은 「? → 지금」으로 놓는다. 맞힌 짝은 아래 줄에 순서대로 모인다.
class _NextStage extends StatefulWidget {
  const _NextStage({
    required this.v,
    required this.keyPrefix,
    required this.color,
    required this.questionLabel,
    required this.trayTitle,
    required this.background,
    this.reversed = _never,
  });

  final ElemSciTimeAttackView v;
  final String keyPrefix;
  final Color color;
  final String questionLabel;
  final String trayTitle;
  final CustomPainter Function(double t) background;
  final bool Function(ElemSciGameRound r) reversed;

  static bool _never(ElemSciGameRound r) => false;

  @override
  State<_NextStage> createState() => _NextStageState();
}

class _NextStageState extends State<_NextStage> with TickerProviderStateMixin, _StageMotion<_NextStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _NextStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    motionUpdated(oldWidget.v);
  }

  @override
  void dispose() {
    disposeMotion();
    super.dispose();
  }

  Widget _card(String code, String label, double size, Color border, {Key? key, bool question = false}) {
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (question)
                Text('?', style: TextStyle(fontSize: size * 0.7, fontWeight: FontWeight.w900, color: const Color(0xFFBDBDBD)))
              else
                _G5Icon(code, size: size * 0.75),
              Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    final r = v.round;
    final solved = elemSciSolvedRounds(v);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final size = math.min(h * 0.26, w * 0.3);
        final next = v.c.options[r.answer];
        final back = widget.reversed(r);
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final fill = v.celebrating ? reveal.value : 0.0;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: widget.background(loop.value))),
                Positioned.fill(child: CustomPaint(painter: _ArrowPainter(arrow: fill, y: h * 0.38, from: w * 0.4, to: w * 0.6, color: widget.color))),
                Positioned(
                  left: back ? null : w * 0.04,
                  right: back ? w * 0.04 : null,
                  top: h * 0.38 - size * 0.62,
                  width: w * 0.36,
                  height: size * 1.24,
                  child: ElemSciShake(
                    trigger: v.c.tapCount,
                    active: v.c.lastOk == false,
                    child: _card(r.emoji, r.label, size, const Color(0xFFFFCC80), key: ValueKey('${widget.keyPrefix}-now-${r.id}-${v.c.index}')),
                  ),
                ),
                Positioned(
                  left: back ? w * 0.04 : null,
                  right: back ? null : w * 0.04,
                  top: h * 0.38 - size * 0.62,
                  width: w * 0.36,
                  height: size * 1.24,
                  child: v.celebrating
                      ? ElemSciPop(
                          key: ValueKey('${widget.keyPrefix}-next-${r.id}-${v.c.index}'),
                          child: _card(next.emoji, next.label, size, widget.color),
                        )
                      : _card('', widget.questionLabel, size, const Color(0xFFE0E0E0), key: ValueKey('${widget.keyPrefix}-question'), question: true),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  height: h * 0.26,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: widget.color, width: 3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 8,
                            top: 4,
                            child: Text(widget.trayTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: widget.color)),
                          ),
                          Positioned.fill(
                            top: 28,
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              children: [
                                for (final s in solved)
                                  ElemSciPop(
                                    key: ValueKey('${widget.keyPrefix}-pair-${s.id}'),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _G5Icon(widget.reversed(s) ? v.c.game.optionsFor(s)[s.answer].emoji : s.emoji, size: 24),
                                        const Text('→', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
                                        _G5Icon(widget.reversed(s) ? s.emoji : v.c.game.optionsFor(s)[s.answer].emoji, size: 24),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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

/// 두 카드 사이 화살표: 회색 바탕, 맞히면 [color]로 채워진다.
class _ArrowPainter extends CustomPainter {
  _ArrowPainter({required this.arrow, required this.y, required this.from, required this.to, required this.color});

  final double arrow;
  final double y;
  final double from;
  final double to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(from + 6, y), Offset(to - 6, y), base);
    if (arrow > 0) {
      final end = from + 6 + (to - from - 12) * arrow;
      final paint = Paint()
        ..color = color
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(from + 6, y), Offset(end, y), paint);
      canvas.drawPath(
        Path()
          ..moveTo(end + 10, y)
          ..lineTo(end - 6, y - 12)
          ..lineTo(end - 6, y + 12)
          ..close(),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) => old.arrow != arrow || old.y != y || old.from != from || old.to != to || old.color != color;
}

// ------------------------------------------------------------------
// 두 갈래 무대(5·6단원 공용): 가운데 물건 카드 + 실험 장면. 고르기 전에는 결과 장면이 없고,
// 맞히면 [results] 말과 함께 장면이 움직인 뒤 알맞은 상자에 쌓인다.
// ------------------------------------------------------------------

typedef _BinaryPainter = CustomPainter Function(double t, double amp, bool shown, int answer, double y);

class _BinaryStage extends StatefulWidget {
  const _BinaryStage({
    required this.v,
    required this.keyPrefix,
    required this.colors,
    required this.results,
    required this.painter,
  });

  final ElemSciTimeAttackView v;
  final String keyPrefix;
  final List<Color> colors;
  final List<String> results;
  final _BinaryPainter painter;

  @override
  State<_BinaryStage> createState() => _BinaryStageState();
}

class _BinaryStageState extends State<_BinaryStage> with TickerProviderStateMixin, _StageMotion<_BinaryStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _BinaryStage oldWidget) {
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
    final solved = elemSciSolvedRounds(v);
    final p = widget.keyPrefix;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final item = math.min(h * 0.15, w * 0.2);
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final amp = v.celebrating ? Curves.easeOutCubic.transform(reveal.value.clamp(0.0, 1.0)) : 0.0;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: widget.painter(loop.value, amp, v.celebrating, r.answer, h * 0.56))),
                Positioned(
                  key: ValueKey('$p-item-${r.id}-${v.c.index}'),
                  left: w * 0.5 - item * 1.2,
                  top: h * 0.03,
                  width: item * 2.4,
                  height: item * 1.4,
                  child: _ItemCard(v: v, size: item, border: v.celebrating ? widget.colors[r.answer] : const Color(0xFFFFCC80)),
                ),
                if (v.celebrating)
                  Positioned(
                    right: 10,
                    top: h * 0.62,
                    child: _Tag(widget.results[r.answer], key: ValueKey('$p-result'), ink: widget.colors[r.answer], size: 15),
                  ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  height: h * 0.22,
                  child: Row(
                    children: [
                      for (var i = 0; i < 2; i++) ...[
                        if (i == 1) const SizedBox(width: 10),
                        Expanded(
                          child: _Tray(
                            key: ValueKey('$p-tray-$i'),
                            label: '${opts[i].emoji} ${opts[i].label}',
                            color: widget.colors[i],
                            codes: [for (final s in solved) if (s.answer == i) s.emoji],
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

/// 원 안의 점 몇 개가 빙글 도는 모양(대류 표시, 글자·화살표 없음).
void _swirl(Canvas c, Offset o, double r, double t, Color color) {
  c.drawCircle(o, r, Paint()
    ..color = color.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2);
  for (var i = 0; i < 4; i++) {
    final a = (t + i / 4) * math.pi * 2;
    c.drawCircle(o + Offset(math.cos(a) * r, math.sin(a) * r * 0.8), 3.5, Paint()..color = color);
  }
}

// ------------------------------------------------------------------
// 1단원: 열 이동 탐정 (6판 · 35초 · 전도/대류/복사)
// ------------------------------------------------------------------

const kElemSciHeatMoveSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFFD84315),
  grades: [
    ElemSciGrade('S', '번개 열 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '열 이동 탐정', '🔍', 2, 24000),
    ElemSciGrade('B', '따끈 친구', '🙂', 1, 35000),
  ],
  mission: '열이 전도, 대류, 복사 중 어떻게 옮겨 가는지 맞혀 볼까요?',
  readyTip: '고체를 따라가면 전도, 물이나 공기가 돌면 대류, 바로 날아오면 복사예요. 맞히면 칸으로 쏙!',
  principle: '열은 전도·대류·복사로 온도가 높은 곳에서 낮은 곳으로 옮겨 가요.',
  cheer: '🔥 열을 따라잡았어요!',
);

const _heatColors = [Color(0xFF6D4C41), Color(0xFF0277BD), Color(0xFFF9A825)];

class ElemSciHeatMoveBoard extends StatelessWidget {
  const ElemSciHeatMoveBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciHeatMoveSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g5-heat',
        colors: _heatColors,
        zone: _threeColumns,
        painter: (t) => _HeatPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _heatColors),
    );
  }
}

/// 전도 칸(데워지는 쇠막대) · 대류 칸(도는 물) · 복사 칸(빛살).
class _HeatPainter extends CustomPainter {
  _HeatPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFFFF3E0), Color(0xFFFBE9E7)]));
    paintElemSciThermometer(canvas, Rect.fromLTWH(size.width * 0.03, size.height * 0.05, size.width * 0.05, size.height * 0.3), level: 0.4 + 0.2 * math.sin(t * math.pi * 2).abs());
    // 전도: 한쪽 끝이 붉게 달아오른 쇠막대.
    final a = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(14)), Paint()..color = const Color(0xFFEFEBE9));
    final rod = Rect.fromLTWH(a.left + a.width * 0.1, a.bottom - a.height * 0.22, a.width * 0.8, a.height * 0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rod, const Radius.circular(6)),
      Paint()..shader = LinearGradient(colors: [Color.lerp(const Color(0xFFFF7043), const Color(0xFFE53935), (t * 2 % 1))!, const Color(0xFF9E9E9E)]).createShader(rod),
    );
    // 대류: 물 칸 속 빙글 도는 점.
    final b = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(14)), _vGradient(b, const [Color(0xFFE1F5FE), Color(0xFF81D4FA)]));
    _swirl(canvas, Offset(b.center.dx, b.bottom - b.height * 0.3), b.width * 0.22, t, const Color(0xFF0277BD));
    // 복사: 작은 해와 퍼지는 빛살.
    final cRect = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(cRect, const Radius.circular(14)), Paint()..color = const Color(0xFFFFFDE7));
    final sun = Offset(cRect.center.dx, cRect.bottom - cRect.height * 0.3);
    canvas.drawCircle(sun, cRect.width * 0.1, Paint()..color = const Color(0xFFFFB300));
    final ray = Paint()
      ..color = const Color(0xFFFFCA28).withValues(alpha: 0.8)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final ang = i * math.pi / 4;
      final r0 = cRect.width * (0.14 + 0.04 * math.sin(t * math.pi * 2));
      canvas.drawLine(sun + Offset(math.cos(ang), math.sin(ang)) * r0, sun + Offset(math.cos(ang), math.sin(ang)) * (r0 + cRect.width * 0.08), ray);
    }
  }

  @override
  bool shouldRepaint(covariant _HeatPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 2단원: 행성 순서 퀴즈 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const kElemSciPlanetOrderSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 700,
  color: Color(0xFF311B92),
  grades: [
    ElemSciGrade('S', '번개 우주 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '태양계 탐험가', '🚀', 2, 20000),
    ElemSciGrade('B', '별빛 친구', '🙂', 1, 30000),
  ],
  mission: '태양에서 바로 바깥, 바로 안쪽을 도는 행성을 찾아 줄까요?',
  readyTip: '수성, 금성, 지구, 화성, 목성, 토성, 천왕성, 해왕성! 맞히면 물음표가 행성으로 바뀌어요.',
  principle: '행성은 태양에서 가까운 순서로 수성, 금성, 지구, 화성, 목성, 토성, 천왕성, 해왕성이에요.',
  cheer: '🪐 순서를 찾았어요!',
);

const _planetColors = [Color(0xFF311B92), Color(0xFF00838F), Color(0xFFAD1457)];

class ElemSciPlanetOrderBoard extends StatelessWidget {
  const ElemSciPlanetOrderBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciPlanetOrderSpec,
      stage: (context, v) => _NextStage(
        v: v,
        keyPrefix: 'g5-planet',
        color: _planetColors[0],
        questionLabel: '어떤 행성?',
        trayTitle: '🪐 찾은 이웃 (안쪽 → 바깥)',
        background: (t) => _SpacePainter(t: t),
        reversed: (r) => r.label.endsWith('안쪽'),
      ),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _G5Choice(v: v, index: i, color: _planetColors[i % _planetColors.length]),
          ],
        ],
      ),
    );
  }
}

/// 왼쪽 끝에 해가 빛나는 우주(행성은 그리지 않아 정답 단서가 없다).
class _SpacePainter extends CustomPainter {
  _SpacePainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFF0D0A2E), Color(0xFF311B92)]));
    final rnd = math.Random(5);
    for (var i = 0; i < 46; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h;
      final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * math.pi * 2 + i));
      canvas.drawCircle(Offset(x, y), 1 + (i % 3) * 0.5, Paint()..color = Colors.white.withValues(alpha: tw.clamp(0.0, 1.0)));
    }
    final sun = Offset(-w * 0.06, h * 0.38);
    final glow = Rect.fromCircle(center: sun, radius: w * 0.22);
    canvas.drawCircle(sun, w * 0.22, Paint()..shader = const RadialGradient(colors: [Color(0xFFFFF59D), Color(0xFFFFB300), Color(0x00FFB300)]).createShader(glow));
    final orbit = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(sun, w * 0.26 * i, orbit);
    }
  }

  @override
  bool shouldRepaint(covariant _SpacePainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 3단원: 용액 분류 연구소 (6판 · 35초 · 용질/용매/용액)
// ------------------------------------------------------------------

const kElemSciSolutionPartSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF00838F),
  grades: [
    ElemSciGrade('S', '번개 용액 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '용해 연구원', '🧪', 2, 24000),
    ElemSciGrade('B', '달콤 친구', '🙂', 1, 35000),
  ],
  mission: '녹는 것(용질), 녹이는 것(용매), 섞인 것(용액)을 나눠 볼까요?',
  readyTip: '설탕처럼 녹는 것은 용질, 물처럼 녹이는 것은 용매, 다 녹아 섞인 것은 용액이에요.',
  principle: '용질이 용매에 녹아 골고루 섞인 것이 용액이에요.',
  cheer: '🧂 잘 나눴어요!',
);

const _solutionColors = [Color(0xFFAD1457), Color(0xFF0277BD), Color(0xFF00897B)];

class ElemSciSolutionPartBoard extends StatelessWidget {
  const ElemSciSolutionPartBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciSolutionPartSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g5-solution',
        colors: _solutionColors,
        zone: _threeColumns,
        painter: (t) => _SolutionPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _solutionColors),
    );
  }
}

/// 알갱이 접시 · 맑은 물 · 고르게 물든 용액.
class _SolutionPainter extends CustomPainter {
  _SolutionPainter({required this.t});

  final double t;

  void _glass(Canvas canvas, Rect col, Color? liquid) {
    final g = Rect.fromLTWH(col.left + col.width * 0.28, col.bottom - col.height * 0.46, col.width * 0.44, col.height * 0.4);
    if (liquid != null) {
      final top = g.top + g.height * (0.25 + 0.03 * math.sin(t * math.pi * 2));
      canvas.drawRect(Rect.fromLTRB(g.left, top, g.right, g.bottom), Paint()..color = liquid);
    }
    canvas.drawRRect(RRect.fromRectAndCorners(g, bottomLeft: const Radius.circular(8), bottomRight: const Radius.circular(8)), Paint()
      ..color = const Color(0xFF607D8B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE0F7FA), Color(0xFFF5F5F5)]));
    for (var i = 0; i < 3; i++) {
      final col = _threeColumns(i, size);
      canvas.drawRRect(RRect.fromRectAndRadius(col, const Radius.circular(14)), Paint()..color = Colors.white.withValues(alpha: 0.7));
    }
    // 용질: 접시 위 알갱이.
    final a = _threeColumns(0, size);
    final dish = Rect.fromLTWH(a.left + a.width * 0.2, a.bottom - a.height * 0.18, a.width * 0.6, a.height * 0.08);
    canvas.drawOval(dish, Paint()..color = const Color(0xFFCFD8DC));
    final rnd = math.Random(3);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(dish.left + dish.width * (0.2 + 0.6 * rnd.nextDouble()), dish.top - 2 - rnd.nextDouble() * dish.height * 1.4),
        2.2,
        Paint()..color = Colors.white,
      );
    }
    canvas.drawOval(dish, Paint()
      ..color = const Color(0xFF90A4AE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);
    // 용매: 맑은 물.
    _glass(canvas, _threeColumns(1, size), const Color(0xFFB3E5FC));
    // 용액: 고르게 물든 물.
    _glass(canvas, _threeColumns(2, size), const Color(0xFF80CBC4));
  }

  @override
  bool shouldRepaint(covariant _SolutionPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 4단원: 물방울 날씨 탐정 (6판 · 35초 · 이슬/안개/구름)
// ------------------------------------------------------------------

const kElemSciCondensationSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF1565C0),
  grades: [
    ElemSciGrade('S', '번개 날씨 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '날씨 탐정', '🔍', 2, 24000),
    ElemSciGrade('B', '물방울 친구', '🙂', 1, 35000),
  ],
  mission: '수증기가 응결해 생긴 것이 이슬, 안개, 구름 중 무엇인지 맞혀 볼까요?',
  readyTip: '물체 표면에 맺히면 이슬, 땅 가까이 떠 있으면 안개, 하늘 높이 떠 있으면 구름이에요.',
  principle: '이슬, 안개, 구름은 모두 수증기가 응결해 생겨요. 생기는 곳이 달라요.',
  cheer: '☁️ 날씨를 읽었어요!',
);

const _weatherColors = [Color(0xFF2E7D32), Color(0xFF78909C), Color(0xFF1565C0)];

class ElemSciCondensationBoard extends StatelessWidget {
  const ElemSciCondensationBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciCondensationSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g5-weather',
        colors: _weatherColors,
        zone: _threeColumns,
        painter: (t) => _CondensePainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _weatherColors),
    );
  }
}

/// 이슬 칸(잎과 물방울) · 안개 칸(낮게 깔린 띠) · 구름 칸(높이 뜬 구름).
class _CondensePainter extends CustomPainter {
  _CondensePainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFBBDEFB), Color(0xFFE8F5E9)]));
    final a = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(14)), Paint()..color = const Color(0xFFF1F8E9));
    final leaf = Path()
      ..moveTo(a.left + a.width * 0.15, a.bottom - a.height * 0.15)
      ..quadraticBezierTo(a.center.dx, a.bottom - a.height * 0.55, a.right - a.width * 0.12, a.bottom - a.height * 0.3)
      ..quadraticBezierTo(a.center.dx, a.bottom - a.height * 0.05, a.left + a.width * 0.15, a.bottom - a.height * 0.15)
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFF66BB6A));
    for (var i = 0; i < 3; i++) {
      final shine = 0.6 + 0.4 * math.sin(t * math.pi * 2 + i);
      canvas.drawCircle(Offset(a.left + a.width * (0.35 + i * 0.18), a.bottom - a.height * (0.26 + (i % 2) * 0.05)), 4, Paint()..color = Colors.white.withValues(alpha: shine.clamp(0.0, 1.0)));
    }
    final b = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(14)), Paint()..color = const Color(0xFFECEFF1));
    for (var i = 0; i < 3; i++) {
      final y = b.bottom - b.height * (0.12 + i * 0.1);
      final dx = math.sin(t * math.pi * 2 + i) * 6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(b.left + b.width * 0.08 + dx, y - 6, b.width * 0.84, 12), const Radius.circular(6)),
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
    final cRect = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(cRect, const Radius.circular(14)), Paint()..color = const Color(0xFFE3F2FD));
    final cloud = Paint()..color = Colors.white;
    final cy = cRect.top + cRect.height * 0.45 + math.sin(t * math.pi * 2) * 3;
    for (final (dx, r) in [(-0.18, 0.13), (0.0, 0.18), (0.18, 0.13)]) {
      canvas.drawCircle(Offset(cRect.center.dx + cRect.width * dx, cy), cRect.width * r, cloud);
    }
  }

  @override
  bool shouldRepaint(covariant _CondensePainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 5단원: 속력 비교 레이스 (6판 · 35초 · 더 빨라요/더 느려요)
// ------------------------------------------------------------------

const kElemSciSpeedRaceSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF2E7D32),
  grades: [
    ElemSciGrade('S', '번개 속력 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '레이스 심판', '🏁', 2, 24000),
    ElemSciGrade('B', '달리기 친구', '🙂', 1, 35000),
  ],
  mission: '1초에 5m 달리는 친구보다 빠른지 느린지 맞혀 볼까요?',
  readyTip: '이동 거리를 걸린 시간으로 나누면 1초에 간 거리(속력)가 나와요. 5m보다 크면 더 빨라요!',
  principle: '속력은 이동 거리를 걸린 시간으로 나눈 값이에요. 속력이 클수록 빨라요.',
  cheer: '🏁 속력 계산 성공!',
);

const _speedColors = [Color(0xFFD84315), Color(0xFF2E7D32)];

class ElemSciSpeedRaceBoard extends StatelessWidget {
  const ElemSciSpeedRaceBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciSpeedRaceSpec,
      stage: (context, v) => _BinaryStage(
        v: v,
        keyPrefix: 'g5-speed',
        colors: _speedColors,
        results: const ['쌩!', '느릿느릿'],
        painter: (t, amp, shown, answer, y) => _RacePainter(t: t, amp: amp, shown: shown, faster: answer == 0, y: y),
      ),
      controls: (context, v) => _choiceColumn(v, _speedColors),
    );
  }
}

/// 두 줄 달리기 길: 위 줄은 기준 친구(주황), 아래 줄은 이번 판 물체(초록).
/// 고르기 전에는 둘 다 출발선에 서 있고, 맞히면 정답에 따라 앞서거나 뒤처진다.
class _RacePainter extends CustomPainter {
  _RacePainter({required this.t, required this.amp, required this.shown, required this.faster, required this.y});

  final double t;
  final double amp;
  final bool shown;
  final bool faster;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE8F5E9), Color(0xFFC8E6C9)]));
    final laneH = math.min(h * 0.09, 34.0);
    final lanes = [y - laneH * 1.1, y + laneH * 0.1];
    final track = Paint()..color = const Color(0xFFD7A86E);
    for (final top in lanes) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, top, w * 0.92, laneH), const Radius.circular(8)), track);
    }
    final start = w * 0.1;
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = 3;
    canvas.drawLine(Offset(start, lanes[0]), Offset(start, lanes[1] + laneH), line);
    // 결승 깃발 무늬(체크).
    final fx = w * 0.9;
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(fx, lanes[0] + i * (laneH * 2.1 / 6), 6, laneH * 2.1 / 6), Paint()..color = i.isEven ? Colors.black87 : Colors.white);
    }
    final refX = start + (w * 0.45 - start) * amp;
    final moverX = start + ((faster ? w * 0.84 : w * 0.2) - start) * amp;
    canvas.drawCircle(Offset(refX, lanes[0] + laneH / 2), laneH * 0.36, Paint()..color = const Color(0xFFFF8F00));
    canvas.drawCircle(Offset(moverX, lanes[1] + laneH / 2), laneH * 0.36, Paint()..color = shown ? const Color(0xFF2E7D32) : const Color(0xFF9E9E9E));
    if (!shown) {
      final dot = Paint()..color = const Color(0xFF8D6E63).withValues(alpha: 0.4 + 0.6 * math.sin(t * math.pi * 2).abs());
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(w * 0.5 + (i - 1) * 10.0, lanes[1] + laneH * 1.5), 3, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RacePainter old) =>
      old.t != t || old.amp != amp || old.shown != shown || old.faster != faster || old.y != y;
}

// ------------------------------------------------------------------
// 6단원: 산성·염기성 분류 실험실 (6판 · 35초 · 산성/염기성)
// ------------------------------------------------------------------

const kElemSciAcidBaseSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF6A1B9A),
  grades: [
    ElemSciGrade('S', '번개 지시약 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '용액 감별사', '🧪', 2, 24000),
    ElemSciGrade('B', '실험실 친구', '🙂', 1, 35000),
  ],
  mission: '이 용액이 산성인지 염기성인지 맞혀 볼까요?',
  readyTip: '신맛 나는 음료와 식초는 산성, 비누·세제·석회수는 염기성이 많아요. 맞히면 지시약 색이 바뀌어요!',
  principle: '붉은 양배추 지시약은 산성에서 붉은색, 염기성에서 푸른색이나 노란색 계열이 돼요.',
  cheer: '🧪 색이 딱 바뀌었어요!',
);

const _acidColors = [Color(0xFFC62828), Color(0xFF1565C0)];

class ElemSciAcidBaseBoard extends StatelessWidget {
  const ElemSciAcidBaseBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciAcidBaseSpec,
      stage: (context, v) => _BinaryStage(
        v: v,
        keyPrefix: 'g5-acid',
        colors: _acidColors,
        results: const ['붉은색!', '푸른색!'],
        painter: (t, amp, shown, answer, y) => _IndicatorPainter(t: t, amp: amp, shown: shown, acid: answer == 0, y: y),
      ),
      controls: (context, v) => _choiceColumn(v, _acidColors),
    );
  }
}

/// 실험대 위 비커 하나. 붉은 양배추 지시약(보라색)이 담겨 있고, 맞히면 산성은 붉게, 염기성은 청록으로 바뀐다.
class _IndicatorPainter extends CustomPainter {
  _IndicatorPainter({required this.t, required this.amp, required this.shown, required this.acid, required this.y});

  final double t;
  final double amp;
  final bool shown;
  final bool acid;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFF3E5F5), Color(0xFFEDE7F6)]));
    final bench = y + h * 0.1;
    canvas.drawRect(Rect.fromLTWH(0, bench, w, h * 0.03), Paint()..color = const Color(0xFFB0BEC5));
    final bw = math.min(w * 0.3, h * 0.3);
    final beaker = Rect.fromLTWH(w * 0.5 - bw / 2, bench - bw * 1.05, bw, bw * 1.05);
    const purple = Color(0xFF7B1FA2);
    final target = acid ? const Color(0xFFE53935) : const Color(0xFF00897B);
    final liquid = shown ? Color.lerp(purple, target, amp.clamp(0.0, 1.0))! : purple;
    final surface = beaker.top + beaker.height * (0.35 + 0.02 * math.sin(t * math.pi * 2));
    canvas.drawRect(Rect.fromLTRB(beaker.left + 2, surface, beaker.right - 2, beaker.bottom - 2), Paint()..color = liquid.withValues(alpha: 0.85));
    canvas.drawRRect(
      RRect.fromRectAndCorners(beaker, bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF546E7A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    for (var i = 1; i <= 3; i++) {
      final yy = beaker.bottom - beaker.height * i / 4;
      canvas.drawLine(Offset(beaker.left, yy), Offset(beaker.left + bw * 0.18, yy), Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = 2);
    }
    // 스포이트에서 떨어지는 방울(맞히기 전에는 투명한 물방울).
    final dropY = beaker.top - bw * 0.25 + (surface - beaker.top + bw * 0.25) * ((t * 1.5) % 1);
    canvas.drawCircle(Offset(beaker.center.dx, dropY), 4, Paint()..color = const Color(0xFFB3E5FC));
  }

  @override
  bool shouldRepaint(covariant _IndicatorPainter old) =>
      old.t != t || old.amp != amp || old.shown != shown || old.acid != acid || old.y != y;
}
