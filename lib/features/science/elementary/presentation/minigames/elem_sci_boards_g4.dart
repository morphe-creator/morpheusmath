/// 초4 미니게임 보드: 자석 밀당 · 물의 변신 · 땅의 변화 · 작은 생물 분류 · 달 모양 순서 · 먹이 사슬.
///
/// 여섯 게임 모두 초1~초3과 같은 [ElemSciTimeAttackBoard](좌우 2단 45:55 · 제한시간 ·
/// 연속 라운드 · S/A/B 등급 · 즉시 재도전)를 쓴다. 이 파일에는 게임마다 다른 왼쪽 체험 무대와
/// 오른쪽 보기 단추만 둔다. 무대는 모두 `Stack`·`Positioned`로만 쌓아 세로 폴백처럼 좁은
/// 칸에서도 넘침(overflow)이 생기지 않게 했다.
///
/// 정답을 맞히기 전에는 무대에 정답 단서(자석 색 · 이동한 카드 · 바뀐 ? 카드)를 보여 주지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g4_props_patch.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 공용 조각
// ------------------------------------------------------------------

/// 이모지 또는 `@소품` 하나를 [size] 높이로 그린다.
class _G4Icon extends StatelessWidget {
  const _G4Icon(this.code, {required this.size});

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
                      ElemSciPop(key: ValueKey('g4-tray-$label-$i'), child: _G4Icon(codes[i], size: iconSize)),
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
                _G4Icon(r.emoji, size: size * 0.8),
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
// 구역 무대(2·3·4단원 공용): 위에서 기다리던 카드가 맞히면 알맞은 구역으로 쏙 들어간다.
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
                                  ElemSciPop(key: ValueKey('${widget.keyPrefix}-home-${s.id}'), child: _G4Icon(s.emoji, size: math.min(30, card * 0.5))),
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
class _G4Choice extends StatelessWidget {
  const _G4Choice({required this.v, required this.index, required this.color});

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
                  _G4Icon(o.emoji, size: 32),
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


/// 왼쪽 무대(5·6단원 공용): 「지금 → ?」 두 카드. 맞히면 ? 카드가 정답 모습으로 바뀌고 화살표가 채워진다.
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
                _G4Icon(code, size: size * 0.75),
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
                                        _G4Icon(widget.reversed(s) ? v.c.game.optionsFor(s)[s.answer].emoji : s.emoji, size: 24),
                                        const Text('→', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
                                        _G4Icon(widget.reversed(s) ? s.emoji : v.c.game.optionsFor(s)[s.answer].emoji, size: 24),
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
// 1단원: 자석 밀당 실험실 (6판 · 35초 · 끌어당겨요/밀어내요)
// ------------------------------------------------------------------

const kElemSciMagnetPoleSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFFC62828),
  grades: [
    ElemSciGrade('S', '번개 자석 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '자석 탐험가', '🧲', 2, 24000),
    ElemSciGrade('B', '자석 친구', '🙂', 1, 35000),
  ],
  mission: '두 자석이 끌어당길지 밀어낼지 맞혀 볼까요?',
  readyTip: '마주 보는 극이 같은지 다른지 생각해요. 맞히면 자석이 착 붙거나 휙 밀려나요!',
  principle: '다른 극끼리는 끌어당기고, 같은 극끼리는 밀어내요.',
  cheer: '🧲 딱 맞았어요!',
);

const _magnetColors = [Color(0xFFC62828), Color(0xFF1565C0)];

class ElemSciMagnetPoleBoard extends StatelessWidget {
  const ElemSciMagnetPoleBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciMagnetPoleSpec,
      stage: (context, v) => _MagnetStage(v: v),
      controls: (context, v) => _choiceColumn(v, _magnetColors),
    );
  }
}

/// 왼쪽 무대: 실험대 위 회색 자석 두 개. 맞히기 전에는 색(극)이 없고, 맞히면 극 색이 칠해지며
/// 끌어당기는 판은 착 붙고, 밀어내는 판은 양쪽으로 휙 밀려난다.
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
    final opts = v.c.game.options;
    final solved = elemSciSolvedRounds(v);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final item = math.min(h * 0.15, w * 0.2);
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final amp = v.celebrating ? Curves.easeOutBack.transform(reveal.value.clamp(0.0, 1.0)) : 0.0;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MagnetPainter(t: loop.value, amp: amp, shown: v.celebrating, attract: r.answer == 0, y: h * 0.52),
                  ),
                ),
                Positioned(
                  key: ValueKey('g4-magnet-item-${r.id}-${v.c.index}'),
                  left: w * 0.5 - item * 0.9,
                  top: h * 0.04,
                  width: item * 1.8,
                  height: item * 1.4,
                  child: _ItemCard(v: v, size: item, border: v.celebrating ? _magnetColors[r.answer] : const Color(0xFFFFCC80)),
                ),
                if (v.celebrating)
                  Positioned(
                    right: 10,
                    top: h * 0.6,
                    child: _Tag(
                      r.answer == 0 ? '착!' : '휙!',
                      key: const ValueKey('g4-magnet-result'),
                      ink: _magnetColors[r.answer],
                      size: 15,
                    ),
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
                            key: ValueKey('g4-magnet-tray-$i'),
                            label: '${opts[i].emoji} ${opts[i].label}',
                            color: _magnetColors[i],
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

class _MagnetPainter extends CustomPainter {
  _MagnetPainter({required this.t, required this.amp, required this.shown, required this.attract, required this.y});

  final double t;
  final double amp;
  final bool shown;
  final bool attract;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFFFF3E0), Color(0xFFFFEBEE)]));
    // 실험대.
    canvas.drawRect(Rect.fromLTWH(0, y + h * 0.06, w, h * 0.04), Paint()..color = const Color(0xFFBCAAA4));
    final mw = w * 0.3;
    final mh = math.min(h * 0.1, mw * 0.34);
    // 처음 간격 → 붙거나(0) 멀어짐(더 넓게).
    final gap0 = w * 0.12;
    final gap = attract ? gap0 * (1 - amp).clamp(0.0, 1.0) : gap0 + (w * 0.22) * amp;
    final cx = w / 2;
    final left = Rect.fromLTWH(math.max(w * 0.02, cx - gap / 2 - mw), y - mh, mw, mh);
    final right = Rect.fromLTWH(math.min(w * 0.98 - mw, cx + gap / 2), y - mh, mw, mh);
    const grey = Color(0xFF9E9E9E);
    const greyDark = Color(0xFF757575);
    if (!shown) {
      paintElemSciBarMagnet(canvas, left, north: grey, south: greyDark);
      paintElemSciBarMagnet(canvas, right, north: greyDark, south: grey);
      // 물음표 대신 깜빡이는 점 세 개.
      final dot = Paint()..color = const Color(0xFFBDBDBD).withValues(alpha: 0.5 + 0.5 * math.sin(t * math.pi * 2).abs());
      for (var i = -1; i <= 1; i++) {
        canvas.drawCircle(Offset(cx + i * 10.0, y - mh / 2), 3, dot);
      }
      return;
    }
    // 왼쪽 자석은 N|S, 오른쪽 자석은 끌어당기면 N|S(마주 보는 극 S·N), 밀어내면 S|N(마주 보는 극 S·S).
    paintElemSciBarMagnet(canvas, left);
    if (attract) {
      paintElemSciBarMagnet(canvas, right);
    } else {
      paintElemSciBarMagnet(canvas, right, north: kElemSciSouthBlue, south: kElemSciNorthRed);
    }
    // 힘을 보여 주는 작은 선(글자·화살표 없이).
    final lines = Paint()
      ..color = (attract ? const Color(0xFF43A047) : const Color(0xFFFB8C00)).withValues(alpha: 0.7 * amp.clamp(0.0, 1.0))
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final mid = (left.right + right.left) / 2;
    for (var i = -1; i <= 1; i++) {
      final yy = y - mh / 2 + i * mh * 0.6;
      if (attract) {
        canvas.drawLine(Offset(mid - 14, yy - 6), Offset(mid + 14, yy - 6), lines);
      } else {
        canvas.drawLine(Offset(left.right + 4, yy), Offset(left.right + 16, yy - 8), lines);
        canvas.drawLine(Offset(right.left - 4, yy), Offset(right.left - 16, yy - 8), lines);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MagnetPainter old) =>
      old.t != t || old.amp != amp || old.shown != shown || old.attract != attract || old.y != y;
}

// ------------------------------------------------------------------
// 2단원: 물의 변신 탐정 (6판 · 35초 · 얼음/물/수증기)
// ------------------------------------------------------------------

const kElemSciWaterStateSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF0277BD),
  grades: [
    ElemSciGrade('S', '번개 물 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '변신 탐정', '🔍', 2, 24000),
    ElemSciGrade('B', '물방울 친구', '🙂', 1, 35000),
  ],
  mission: '물이 얼음, 물, 수증기 중 무엇이 될지 맞혀 볼까요?',
  readyTip: '차가워지면 얼고, 따뜻해지면 녹고, 마르거나 끓으면 수증기가 돼요. 맞히면 칸으로 쏙!',
  principle: '물은 온도에 따라 얼음, 물, 수증기로 모습이 바뀌어요.',
  cheer: '💧 변신 성공!',
);

const _waterColors = [Color(0xFF4FC3F7), Color(0xFF1565C0), Color(0xFF78909C)];

class ElemSciWaterStateBoard extends StatelessWidget {
  const ElemSciWaterStateBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciWaterStateSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g4-water',
        colors: _waterColors,
        zone: _threeColumns,
        painter: (t) => _WaterPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _waterColors),
    );
  }
}

/// 얼음 칸 · 물 칸 · 수증기 칸.
class _WaterPainter extends CustomPainter {
  _WaterPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE1F5FE), Color(0xFFF5F5F5)]));
    // 얼음 칸: 얼음 조각.
    final ice = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(ice, const Radius.circular(14)), _vGradient(ice, const [Color(0xFFE3F2FD), Color(0xFFB3E5FC)]));
    final cube = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final cubeEdge = Paint()
      ..color = const Color(0xFF81D4FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(ice.left + ice.width * (0.12 + i * 0.27), ice.bottom - ice.height * 0.3, ice.width * 0.2, ice.width * 0.2);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), cube);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), cubeEdge);
    }
    // 물 칸: 출렁이는 물.
    final water = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(water, const Radius.circular(14)), Paint()..color = const Color(0xFFE3F2FD));
    final surface = water.top + water.height * 0.45;
    final p = Path()..moveTo(water.left, surface);
    for (var x = 0.0; x <= water.width; x += 4) {
      p.lineTo(water.left + x, surface + math.sin(x / 16 + t * math.pi * 2) * 4);
    }
    p
      ..lineTo(water.right, water.bottom)
      ..lineTo(water.left, water.bottom)
      ..close();
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(water, const Radius.circular(14)));
    canvas.drawPath(p, _vGradient(water, const [Color(0xFF4FC3F7), Color(0xFF0277BD)]));
    canvas.restore();
    // 수증기 칸: 피어오르는 김(보이지 않는 수증기를 연한 물결로).
    final steam = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(steam, const Radius.circular(14)), _vGradient(steam, const [Color(0xFFFAFAFA), Color(0xFFECEFF1)]));
    final puff = Paint()
      ..color = const Color(0xFFB0BEC5).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = steam.left + steam.width * (0.25 + i * 0.25);
      final phase = (t + i / 3) % 1;
      final y0 = steam.bottom - 10 - phase * steam.height * 0.35;
      final q = Path()..moveTo(x, y0);
      for (var k = 1; k <= 6; k++) {
        q.lineTo(x + math.sin(k + t * math.pi * 2) * 5, y0 - k * 6);
      }
      canvas.drawPath(q, puff);
    }
  }

  @override
  bool shouldRepaint(covariant _WaterPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 3단원: 땅의 변화 조사대 (6판 · 35초 · 화산/지진/지층과 화석)
// ------------------------------------------------------------------

const kElemSciLandChangeSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF6D4C41),
  grades: [
    ElemSciGrade('S', '번개 지구 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '땅 조사대장', '🧭', 2, 24000),
    ElemSciGrade('B', '땅 친구', '🙂', 1, 35000),
  ],
  mission: '땅이 보내는 단서가 무엇을 말하는지 찾아 볼까요?',
  readyTip: '뜨거운 용암과 재는 화산, 흔들림과 갈라짐은 지진, 층과 흔적은 지층과 화석이에요!',
  principle: '화산과 지진은 땅을 바꾸고, 지층과 화석은 오랜 시간을 알려 줘요.',
  cheer: '🧭 단서를 찾았어요!',
);

const _landColors = [Color(0xFFE64A19), Color(0xFF5D4037), Color(0xFFF9A825)];

class ElemSciLandChangeBoard extends StatelessWidget {
  const ElemSciLandChangeBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciLandChangeSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g4-land',
        colors: _landColors,
        zone: _threeColumns,
        painter: (t) => _LandPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _landColors),
    );
  }
}

/// 화산 칸 · 갈라진 땅 칸 · 지층 칸.
class _LandPainter extends CustomPainter {
  _LandPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFFFF8E1), Color(0xFFEFEBE9)]));
    // 화산.
    final v = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(v, const Radius.circular(14)), _vGradient(v, const [Color(0xFFFFE0B2), Color(0xFFFFCCBC)]));
    final cone = Path()
      ..moveTo(v.left + v.width * 0.08, v.bottom)
      ..lineTo(v.left + v.width * 0.4, v.top + v.height * 0.45)
      ..lineTo(v.left + v.width * 0.6, v.top + v.height * 0.45)
      ..lineTo(v.right - v.width * 0.08, v.bottom)
      ..close();
    canvas.drawPath(cone, Paint()..color = const Color(0xFF6D4C41));
    final lava = Paint()
      ..color = const Color(0xFFFF7043)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(v.left + v.width * 0.48, v.top + v.height * 0.47), Offset(v.left + v.width * 0.38, v.top + v.height * (0.6 + 0.04 * math.sin(t * math.pi * 2))), lava);
    final ash = Paint()..color = const Color(0xFF9E9E9E).withValues(alpha: 0.6);
    for (var i = 0; i < 3; i++) {
      final phase = (t + i / 3) % 1;
      canvas.drawCircle(Offset(v.left + v.width * (0.45 + i * 0.06), v.top + v.height * (0.42 - phase * 0.12)), 6 + phase * 6, ash);
    }
    // 지진: 갈라진 땅.
    final q = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(14)), _vGradient(q, const [Color(0xFFD7CCC8), Color(0xFFA1887F)]));
    final shake = math.sin(t * math.pi * 8) * 1.5;
    final crack = Path()..moveTo(q.left + q.width * 0.5 + shake, q.top + q.height * 0.4);
    const zig = [(0.42, 0.52), (0.56, 0.62), (0.44, 0.74), (0.58, 0.86), (0.5, 1.0)];
    for (final (x, y) in zig) {
      crack.lineTo(q.left + q.width * x + shake, q.top + q.height * y);
    }
    canvas.drawPath(
      crack,
      Paint()
        ..color = const Color(0xFF3E2723)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );
    // 지층.
    final s = _threeColumns(2, size);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(s, const Radius.circular(14)));
    const bands = [Color(0xFFFFE0B2), Color(0xFFBCAAA4), Color(0xFFFFCC80), Color(0xFF8D6E63), Color(0xFFD7CCC8), Color(0xFF6D4C41)];
    for (var i = 0; i < bands.length; i++) {
      final top = s.top + s.height * (0.3 + i * 0.12);
      canvas.drawRect(Rect.fromLTWH(s.left, top, s.width, s.height * 0.13), Paint()..color = bands[i]);
    }
    canvas.drawRect(Rect.fromLTWH(s.left, s.top, s.width, s.height * 0.3), Paint()..color = const Color(0xFFFFF8E1));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LandPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 4단원: 작은 생물 분류 연구소 (6판 · 35초 · 균류/원생생물/세균)
// ------------------------------------------------------------------

const kElemSciMicrobeSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF00897B),
  grades: [
    ElemSciGrade('S', '번개 생물 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '현미경 연구원', '🔬', 2, 24000),
    ElemSciGrade('B', '연구소 친구', '🙂', 1, 35000),
  ],
  mission: '작은 생물을 균류, 원생생물, 세균으로 나눠 볼까요?',
  readyTip: '버섯과 곰팡이는 균류, 연못 물속 생물은 원생생물, 유산균과 충치균은 세균이에요!',
  principle: '작은 생물은 생김새와 사는 곳에 따라 균류, 원생생물, 세균으로 나눠요.',
  cheer: '🔬 잘 나눴어요!',
);

const _microbeColors = [Color(0xFF8D6E63), Color(0xFF0097A7), Color(0xFF7B1FA2)];

class ElemSciMicrobeBoard extends StatelessWidget {
  const ElemSciMicrobeBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciMicrobeSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g4-microbe',
        colors: _microbeColors,
        zone: _threeColumns,
        painter: (t) => _MicrobePainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _microbeColors),
    );
  }
}

/// 연구소 탁자 위 관찰 접시 세 개(숲 흙 · 연못 물 · 배양 접시).
class _MicrobePainter extends CustomPainter {
  _MicrobePainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE0F2F1), Color(0xFFFAFAFA)]));
    const fills = [Color(0xFFD7CCC8), Color(0xFFB2EBF2), Color(0xFFF3E5F5)];
    const rims = [Color(0xFF8D6E63), Color(0xFF0097A7), Color(0xFF7B1FA2)];
    for (var i = 0; i < 3; i++) {
      final z = _threeColumns(i, size);
      canvas.drawRRect(RRect.fromRectAndRadius(z, const Radius.circular(14)), Paint()..color = Colors.white.withValues(alpha: 0.7));
      final dish = Rect.fromCenter(center: Offset(z.center.dx, z.bottom - z.height * 0.28), width: z.width * 0.86, height: z.height * 0.36);
      canvas.drawOval(dish, Paint()..color = fills[i]);
      canvas.drawOval(
        dish,
        Paint()
          ..color = rims[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      // 접시 속 작은 점들이 천천히 움직인다.
      final dot = Paint()..color = rims[i].withValues(alpha: 0.45);
      for (var k = 0; k < 5; k++) {
        final a = t * math.pi * 2 + k * 1.3 + i;
        canvas.drawCircle(Offset(dish.center.dx + math.cos(a) * dish.width * 0.28, dish.center.dy + math.sin(a) * dish.height * 0.25), 3, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MicrobePainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 5단원: 달 모양 순서 퀴즈 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const kElemSciMoonPhaseSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 700,
  color: Color(0xFF283593),
  grades: [
    ElemSciGrade('S', '번개 달 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '밤하늘 관찰가', '🔭', 2, 20000),
    ElemSciGrade('B', '달님 친구', '🙂', 1, 30000),
  ],
  mission: '다음에 보일 달, 바로 전에 보이던 달을 찾아 줄까요?',
  readyTip: '초승달, 상현달, 보름달, 하현달, 그믐달 순서를 떠올려요. 맞히면 물음표가 달로 바뀌어요!',
  principle: '달은 초승달, 상현달, 보름달, 하현달, 그믐달 순서로 모양이 바뀌어요.',
  cheer: '🌙 달을 찾았어요!',
);

const _moonColors = [Color(0xFF283593), Color(0xFF6A1B9A), Color(0xFF00838F)];

class ElemSciMoonPhaseBoard extends StatelessWidget {
  const ElemSciMoonPhaseBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciMoonPhaseSpec,
      stage: (context, v) => _NextStage(
        v: v,
        keyPrefix: 'g4-moon',
        color: _moonColors[0],
        questionLabel: '어떤 달?',
        trayTitle: '🌙 찾은 순서',
        background: (t) => _NightSkyPainter(t: t),
        reversed: (r) => r.label.endsWith('바로 전'),
      ),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _G4Choice(v: v, index: i, color: _moonColors[i % _moonColors.length]),
          ],
        ],
      ),
    );
  }
}

class _NightSkyPainter extends CustomPainter {
  _NightSkyPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFF1A237E), Color(0xFF3949AB)]));
    final rnd = math.Random(11);
    for (var i = 0; i < 40; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h * 0.7;
      final twinkle = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * math.pi * 2 + i)).clamp(0.0, 1.0);
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 3) * 0.5, Paint()..color = Colors.white.withValues(alpha: twinkle));
    }
    // 언덕.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.72)
        ..quadraticBezierTo(w * 0.3, h * 0.62, w * 0.6, h * 0.7)
        ..quadraticBezierTo(w * 0.85, h * 0.76, w, h * 0.68)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF1B5E20),
    );
  }

  @override
  bool shouldRepaint(covariant _NightSkyPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 6단원: 먹이 사슬 잇기 (6판 · 35초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const kElemSciFoodChainSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF2E7D32),
  grades: [
    ElemSciGrade('S', '번개 생태 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '숲 지킴이', '🌳', 2, 24000),
    ElemSciGrade('B', '생태 친구', '🙂', 1, 35000),
  ],
  mission: '먹이를 먹는 생물을 찾아 먹이 사슬을 이어 볼까요?',
  readyTip: '누가 무엇을 먹고 사는지 떠올려 골라요. 맞히면 물음표가 먹는 생물로 바뀌어요!',
  principle: '생물은 먹고 먹히는 관계로 이어져 먹이 사슬과 먹이 그물을 이뤄요.',
  cheer: '🌳 사슬이 이어졌어요!',
);

const _foodColors = [Color(0xFF2E7D32), Color(0xFFEF6C00), Color(0xFF5D4037)];

class ElemSciFoodChainBoard extends StatelessWidget {
  const ElemSciFoodChainBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciFoodChainSpec,
      stage: (context, v) => _NextStage(
        v: v,
        keyPrefix: 'g4-food',
        color: _foodColors[0],
        questionLabel: '먹는 생물',
        trayTitle: '🌳 이은 사슬',
        background: (t) => _ForestPainter(t: t),
      ),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _G4Choice(v: v, index: i, color: _foodColors[i % _foodColors.length]),
          ],
        ],
      ),
    );
  }
}

class _ForestPainter extends CustomPainter {
  _ForestPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE8F5E9), Color(0xFFFFFDE7)]));
    // 뒤쪽 나무들.
    for (var i = 0; i < 5; i++) {
      final x = w * (0.08 + i * 0.21);
      final sway = math.sin(t * math.pi * 2 + i) * 2;
      canvas.drawRect(Rect.fromLTWH(x - 3, h * 0.48, 6, h * 0.14), Paint()..color = const Color(0xFF8D6E63));
      canvas.drawCircle(Offset(x + sway, h * 0.44), math.min(w, h) * 0.07, Paint()..color = const Color(0xFFA5D6A7));
    }
    canvas.drawRect(Rect.fromLTWH(0, h * 0.6, w, h * 0.4), Paint()..color = const Color(0xFFC5E1A5));
  }

  @override
  bool shouldRepaint(covariant _ForestPainter old) => old.t != t;
}
