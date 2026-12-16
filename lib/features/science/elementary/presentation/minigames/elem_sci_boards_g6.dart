/// 초6 미니게임 보드: 달 모양 순서 · 산소·이산화 탄소 분류 · 식물 기관 · 빛의 길 · 직렬·병렬 판정 · 불 끄기 작전.
///
/// 여섯 게임 모두 초1~초5와 같은 [ElemSciTimeAttackBoard](좌우 2단 45:55 · 제한시간 ·
/// 연속 라운드 · S/A/B 등급 · 즉시 재도전)를 쓴다. 이 파일에는 게임마다 다른 왼쪽 체험 무대와
/// 오른쪽 보기 단추만 둔다. 무대는 모두 `Stack`·`Positioned`로만 쌓아 세로 폴백처럼 좁은
/// 칸에서도 넘침(overflow)이 생기지 않게 했다.
///
/// 정답을 맞히기 전에는 무대에 정답 단서(이동한 카드 · 바뀐 ? 카드 · 실험 결과 · 이어진 전선)를 보여 주지 않는다.
library;


import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 공용 조각
// ------------------------------------------------------------------

/// 이모지 또는 `@소품` 하나를 [size] 높이로 그린다.
class _G6Icon extends StatelessWidget {
  const _G6Icon(this.code, {required this.size});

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
                      ElemSciPop(key: ValueKey('g6-tray-$label-$i'), child: _G6Icon(codes[i], size: iconSize)),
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
                _G6Icon(r.emoji, size: size * 0.8),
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
// 구역 무대(3·4·6단원 공용): 위에서 기다리던 카드가 맞히면 알맞은 구역으로 쏙 들어간다.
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
                                  ElemSciPop(key: ValueKey('${widget.keyPrefix}-home-${s.id}'), child: _G6Icon(s.emoji, size: math.min(30, card * 0.5))),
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
class _G6Choice extends StatelessWidget {
  const _G6Choice({required this.v, required this.index, required this.color});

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
                  _G6Icon(o.emoji, size: 32),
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


/// 왼쪽 무대(1단원 달 모양 순서): 「지금 → ?」 두 카드. 맞히면 ? 카드가 정답 모습으로 바뀌고 화살표가 채워진다.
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
                _G6Icon(code, size: size * 0.75),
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
                                        _G6Icon(widget.reversed(s) ? v.c.game.optionsFor(s)[s.answer].emoji : s.emoji, size: 24),
                                        const Text('→', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
                                        _G6Icon(widget.reversed(s) ? s.emoji : v.c.game.optionsFor(s)[s.answer].emoji, size: 24),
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
// 두 갈래 무대(2·5단원 공용): 가운데 물건 카드 + 실험 장면. 고르기 전에는 결과 장면이 없고,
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

// ------------------------------------------------------------------
// 1단원: 달 모양 순서 퀴즈 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const kElemSciMoonCycleSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 700,
  color: Color(0xFF283593),
  grades: [
    ElemSciGrade('S', '번개 달 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '달 관측 대장', '🔭', 2, 20000),
    ElemSciGrade('B', '달빛 친구', '🙂', 1, 30000),
  ],
  mission: '이 달 바로 다음, 또는 바로 앞에 보이는 달 모양을 찾아 줄까요?',
  readyTip: '초승달, 상현달, 보름달, 하현달, 그믐달, 그리고 다시 초승달! 맞히면 물음표가 달로 바뀌어요.',
  principle: '달이 지구 둘레를 돌면서 햇빛을 받아 밝게 보이는 부분이 날마다 달라져요.',
  cheer: '🌙 달 순서를 찾았어요!',
);

const _moonColors = [Color(0xFF283593), Color(0xFF00838F), Color(0xFF6A1B9A)];

class ElemSciMoonCycleBoard extends StatelessWidget {
  const ElemSciMoonCycleBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciMoonCycleSpec,
      stage: (context, v) => _NextStage(
        v: v,
        keyPrefix: 'g6-moon',
        color: _moonColors[0],
        questionLabel: '어떤 달?',
        trayTitle: '🌙 찾은 이웃 (앞 → 뒤)',
        background: (t) => _NightSkyPainter(t: t),
        reversed: (r) => r.label.endsWith('이전'),
      ),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _G6Choice(v: v, index: i, color: _moonColors[i % _moonColors.length]),
          ],
        ],
      ),
    );
  }
}

/// 별이 반짝이는 저녁 하늘과 낮은 지붕선(달은 그리지 않아 정답 단서가 없다).
class _NightSkyPainter extends CustomPainter {
  _NightSkyPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFF0B1033), Color(0xFF283593)]));
    final rnd = math.Random(11);
    for (var i = 0; i < 40; i++) {
      final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * math.pi * 2 + i));
      canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.7), 1 + (i % 3) * 0.5, Paint()..color = Colors.white.withValues(alpha: tw.clamp(0.0, 1.0)));
    }
    final roof = Path()..moveTo(0, h);
    final n = 7;
    for (var i = 0; i <= n; i++) {
      final x = w * i / n;
      final top = h * (0.86 - 0.05 * ((i * 37) % 3));
      roof
        ..lineTo(x, top)
        ..lineTo(x + w / n * 0.8, top);
    }
    roof
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF1A1A40));
  }

  @override
  bool shouldRepaint(covariant _NightSkyPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 2단원: 산소·이산화 탄소 분류 실험실 (6판 · 35초 · 산소/이산화 탄소)
// ------------------------------------------------------------------

const kElemSciGasTypeSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF00838F),
  grades: [
    ElemSciGrade('S', '번개 기체 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '기체 감별사', '🧪', 2, 24000),
    ElemSciGrade('B', '실험실 친구', '🙂', 1, 35000),
  ],
  mission: '타는 것을 돕는 산소일까요, 석회수를 흐리는 이산화 탄소일까요?',
  readyTip: '향불이 살아나고 숨 쉬는 데 쓰이면 산소, 석회수가 뿌예지고 불을 끄면 이산화 탄소예요.',
  principle: '산소는 타는 것을 돕고, 이산화 탄소는 석회수를 뿌옇게 흐리며 불을 끄는 성질이 있어요.',
  cheer: '🧪 기체를 딱 알아냈어요!',
);

const _gasColors = [Color(0xFF1565C0), Color(0xFF2E7D32)];

class ElemSciGasTypeBoard extends StatelessWidget {
  const ElemSciGasTypeBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciGasTypeSpec,
      stage: (context, v) => _BinaryStage(
        v: v,
        keyPrefix: 'g6-gas',
        colors: _gasColors,
        results: const ['활활!', '뿌옇게!'],
        painter: (t, amp, shown, answer, y) => _GasPainter(t: t, amp: amp, shown: shown, oxygen: answer == 0, y: y),
      ),
      controls: (context, v) => _choiceColumn(v, _gasColors),
    );
  }
}

/// 실험대 위 집기병(왼쪽)과 석회수 비커(오른쪽). 고르기 전에는 꺼질 듯한 불씨와 맑은 석회수뿐이고,
/// 맞히면 산소는 불씨가 활활 살아나고, 이산화 탄소는 석회수가 뿌옇게 흐려진다.
class _GasPainter extends CustomPainter {
  _GasPainter({required this.t, required this.amp, required this.shown, required this.oxygen, required this.y});

  final double t;
  final double amp;
  final bool shown;
  final bool oxygen;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE0F7FA), Color(0xFFF1F8E9)]));
    final bench = y + h * 0.1;
    canvas.drawRect(Rect.fromLTWH(0, bench, w, h * 0.03), Paint()..color = const Color(0xFFB0BEC5));
    final glassLine = Paint()
      ..color = const Color(0xFF546E7A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final bw = math.min(w * 0.24, h * 0.26);
    // 집기병 + 향.
    final jar = Rect.fromLTWH(w * 0.28 - bw / 2, bench - bw * 1.3, bw, bw * 1.3);
    canvas.drawRRect(RRect.fromRectAndCorners(jar, bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10)), Paint()..color = const Color(0x3390CAF9));
    canvas.drawRRect(RRect.fromRectAndCorners(jar, bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10)), glassLine);
    final stickTop = Offset(jar.center.dx, jar.top + jar.height * 0.35);
    canvas.drawLine(Offset(jar.center.dx, jar.top - bw * 0.3), stickTop, Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 3);
    final flame = shown && oxygen ? 4 + bw * 0.16 * amp : 3.0;
    canvas.drawCircle(stickTop, flame, Paint()..color = shown && oxygen ? const Color(0xFFFF9800) : const Color(0xFFE57373).withValues(alpha: 0.6 + 0.3 * math.sin(t * math.pi * 2).abs()));
    // 석회수 비커.
    final beaker = Rect.fromLTWH(w * 0.72 - bw / 2, bench - bw, bw, bw);
    const clear = Color(0xFFB3E5FC);
    final liquid = shown && !oxygen ? Color.lerp(clear, const Color(0xFFF5F5F5), amp.clamp(0.0, 1.0))! : clear;
    final surface = beaker.top + beaker.height * (0.35 + 0.02 * math.sin(t * math.pi * 2));
    canvas.drawRect(Rect.fromLTRB(beaker.left + 2, surface, beaker.right - 2, beaker.bottom - 2), Paint()..color = liquid.withValues(alpha: 0.9));
    canvas.drawRRect(RRect.fromRectAndCorners(beaker, bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10)), glassLine);
  }

  @override
  bool shouldRepaint(covariant _GasPainter old) =>
      old.t != t || old.amp != amp || old.shown != shown || old.oxygen != oxygen || old.y != y;
}

// ------------------------------------------------------------------
// 3단원: 식물 기관 탐정 (6판 · 35초 · 뿌리/줄기/잎)
// ------------------------------------------------------------------

const kElemSciPlantOrganSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF2E7D32),
  grades: [
    ElemSciGrade('S', '번개 식물 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '식물 기관 탐정', '🔍', 2, 24000),
    ElemSciGrade('B', '초록 친구', '🙂', 1, 35000),
  ],
  mission: '이 일은 뿌리, 줄기, 잎 가운데 누가 할까요?',
  readyTip: '물을 빨아들이고 받치면 뿌리, 물이 오가는 통로면 줄기, 양분을 만들고 물을 내보내면 잎이에요.',
  principle: '뿌리는 흡수·지지, 줄기는 통로·지지, 잎은 광합성과 증산 작용을 해요.',
  cheer: '🌱 기관을 딱 찾았어요!',
);

const _plantColors = [Color(0xFF6D4C41), Color(0xFF558B2F), Color(0xFF2E7D32)];

class ElemSciPlantOrganBoard extends StatelessWidget {
  const ElemSciPlantOrganBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciPlantOrganSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g6-plant',
        colors: _plantColors,
        zone: _threeColumns,
        painter: (t) => _PlantPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _plantColors),
    );
  }
}

/// 흙 속 뿌리 · 곧은 줄기 · 흔들리는 잎 세 칸.
class _PlantPainter extends CustomPainter {
  _PlantPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFE8F5E9), Color(0xFFF1F8E9)]));
    // 뿌리 칸: 흙과 갈래 뿌리.
    final a = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(14)), _vGradient(a, const [Color(0xFFD7CCC8), Color(0xFFA1887F)]));
    final root = Paint()
      ..color = const Color(0xFFFFF8E1)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final top = Offset(a.center.dx, a.top + a.height * 0.45);
    for (final dx in [-0.3, -0.12, 0.0, 0.14, 0.3]) {
      canvas.drawLine(top, Offset(a.center.dx + a.width * dx, a.bottom - a.height * 0.1), root);
    }
    // 줄기 칸: 마디가 있는 줄기.
    final b = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(14)), Paint()..color = Colors.white.withValues(alpha: 0.75));
    final stem = Rect.fromCenter(center: Offset(b.center.dx, b.center.dy + b.height * 0.12), width: b.width * 0.14, height: b.height * 0.7);
    canvas.drawRRect(RRect.fromRectAndRadius(stem, const Radius.circular(6)), Paint()..color = const Color(0xFF7CB342));
    for (var i = 1; i < 4; i++) {
      final yy = stem.top + stem.height * i / 4;
      canvas.drawLine(Offset(stem.left, yy), Offset(stem.right, yy), Paint()
        ..color = const Color(0xFF558B2F)
        ..strokeWidth = 2);
    }
    // 잎 칸: 살랑이는 잎 두 장과 작은 해.
    final cRect = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(cRect, const Radius.circular(14)), Paint()..color = const Color(0xFFFFFDE7));
    canvas.drawCircle(Offset(cRect.right - cRect.width * 0.18, cRect.top + cRect.height * 0.5), cRect.width * 0.07, Paint()..color = const Color(0xFFFFB300));
    final sway = 0.15 * math.sin(t * math.pi * 2);
    for (final (dx, ang) in [(-0.14, -0.5), (0.1, 0.4)]) {
      canvas.save();
      canvas.translate(cRect.center.dx + cRect.width * dx, cRect.bottom - cRect.height * 0.25);
      canvas.rotate(ang + sway);
      canvas.drawOval(Rect.fromCenter(center: Offset(0, -cRect.height * 0.12), width: cRect.width * 0.22, height: cRect.height * 0.26), Paint()..color = const Color(0xFF43A047));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PlantPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 4단원: 빛의 길 탐정 (6판 · 35초 · 반사/굴절/분산)
// ------------------------------------------------------------------

const kElemSciLightPathSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF6A1B9A),
  grades: [
    ElemSciGrade('S', '번개 빛 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '빛의 길 탐정', '🔍', 2, 24000),
    ElemSciGrade('B', '반짝 친구', '🙂', 1, 35000),
  ],
  mission: '빛이 튕겨 나왔는지, 꺾였는지, 여러 색으로 나뉘었는지 맞혀 볼까요?',
  readyTip: '거울처럼 튕기면 반사, 물이나 렌즈를 지나며 꺾이면 굴절, 일곱 빛깔로 나뉘면 분산이에요.',
  principle: '빛은 거울에서 반사하고, 다른 물질로 들어갈 때 굴절하며, 프리즘이나 물방울에서 여러 색으로 나뉘어요.',
  cheer: '🌈 빛의 길을 찾았어요!',
);

const _lightColors = [Color(0xFF455A64), Color(0xFF0277BD), Color(0xFF8E24AA)];

class ElemSciLightPathBoard extends StatelessWidget {
  const ElemSciLightPathBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciLightPathSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g6-light',
        colors: _lightColors,
        zone: _threeColumns,
        painter: (t) => _LightPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _lightColors),
    );
  }
}

/// 거울에서 튕기는 빛 · 물에서 꺾이는 빛 · 프리즘에서 나뉘는 빛 세 칸.
class _LightPainter extends CustomPainter {
  _LightPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFF263238), Color(0xFF37474F)]));
    final beam = Paint()
      ..color = const Color(0xFFFFF59D).withValues(alpha: 0.6 + 0.4 * math.sin(t * math.pi * 2).abs())
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // 반사: 바닥 거울에서 V자로 튕긴다.
    final a = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(14)), Paint()..color = const Color(0xFF455A64));
    final mirrorY = a.bottom - a.height * 0.15;
    canvas.drawLine(Offset(a.left + a.width * 0.15, mirrorY), Offset(a.right - a.width * 0.15, mirrorY), Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 5);
    final hit = Offset(a.center.dx, mirrorY - 3);
    canvas.drawLine(Offset(a.left + a.width * 0.15, a.top + a.height * 0.45), hit, beam);
    canvas.drawLine(hit, Offset(a.right - a.width * 0.15, a.top + a.height * 0.45), beam);
    // 굴절: 물 경계에서 꺾인다.
    final b = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(14)), Paint()..color = const Color(0xFF455A64));
    final waterTop = b.top + b.height * 0.62;
    canvas.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTRB(b.left, waterTop, b.right, b.bottom), bottomLeft: const Radius.circular(14), bottomRight: const Radius.circular(14)),
      Paint()..color = const Color(0xFF4FC3F7).withValues(alpha: 0.55),
    );
    final edge = Offset(b.center.dx, waterTop);
    canvas.drawLine(Offset(b.left + b.width * 0.12, b.top + b.height * 0.4), edge, beam);
    canvas.drawLine(edge, Offset(b.center.dx + b.width * 0.14, b.bottom - b.height * 0.06), beam);
    // 분산: 프리즘을 지나 여러 색 띠로 퍼진다.
    final cRect = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(cRect, const Radius.circular(14)), Paint()..color = const Color(0xFF455A64));
    final apex = Offset(cRect.center.dx, cRect.top + cRect.height * 0.45);
    final prism = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(apex.dx - cRect.width * 0.18, cRect.bottom - cRect.height * 0.15)
      ..lineTo(apex.dx + cRect.width * 0.18, cRect.bottom - cRect.height * 0.15)
      ..close();
    canvas.drawPath(prism, Paint()..color = const Color(0x99E1F5FE));
    final mid = Offset(apex.dx, cRect.bottom - cRect.height * 0.3);
    canvas.drawLine(Offset(cRect.left + cRect.width * 0.05, mid.dy - cRect.height * 0.06), mid, beam);
    const rainbow = [Color(0xFFE53935), Color(0xFFFB8C00), Color(0xFFFDD835), Color(0xFF43A047), Color(0xFF1E88E5), Color(0xFF8E24AA)];
    for (var i = 0; i < rainbow.length; i++) {
      canvas.drawLine(mid, Offset(cRect.right - cRect.width * 0.05, mid.dy - cRect.height * 0.1 + i * cRect.height * 0.05), Paint()
        ..color = rainbow[i]
        ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant _LightPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 5단원: 직렬·병렬 회로 판정소 (6판 · 35초 · 직렬/병렬)
// ------------------------------------------------------------------

const kElemSciCircuitTypeSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFFF9A825),
  grades: [
    ElemSciGrade('S', '번개 전기 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '회로 판정관', '💡', 2, 24000),
    ElemSciGrade('B', '반짝 친구', '🙂', 1, 35000),
  ],
  mission: '한 줄로 이은 직렬일까요, 여러 갈래로 이은 병렬일까요?',
  readyTip: '하나가 빠지면 모두 꺼지거나 전지를 한 줄로 이었으면 직렬, 따로 켜지고 끌 수 있으면 병렬이에요.',
  principle: '직렬연결은 전기가 한 길로, 병렬연결은 여러 갈래 길로 나뉘어 흘러요.',
  cheer: '💡 회로를 딱 판정했어요!',
);

const _circuitColors = [Color(0xFFF57F17), Color(0xFF6A1B9A)];

class ElemSciCircuitTypeBoard extends StatelessWidget {
  const ElemSciCircuitTypeBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciCircuitTypeSpec,
      stage: (context, v) => _BinaryStage(
        v: v,
        keyPrefix: 'g6-circuit',
        colors: _circuitColors,
        results: const ['한 줄로!', '여러 갈래로!'],
        painter: (t, amp, shown, answer, y) => _CircuitPainter(t: t, amp: amp, shown: shown, series: answer == 0, y: y),
      ),
      controls: (context, v) => _choiceColumn(v, _circuitColors),
    );
  }
}

/// 실험판 위 전지 하나와 꺼진 전구 두 개. 고르기 전에는 전선이 없고, 맞히면 직렬(한 고리) 또는
/// 병렬(사다리 두 갈래)로 전선이 그려지며 전구가 켜진다.
class _CircuitPainter extends CustomPainter {
  _CircuitPainter({required this.t, required this.amp, required this.shown, required this.series, required this.y});

  final double t;
  final double amp;
  final bool shown;
  final bool series;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFFFFDE7), Color(0xFFFFF8E1)]));
    final board = Rect.fromLTWH(w * 0.08, y - h * 0.16, w * 0.84, h * 0.3);
    canvas.drawRRect(RRect.fromRectAndRadius(board, const Radius.circular(12)), Paint()..color = const Color(0xFFD7CCC8));
    final cell = Rect.fromCenter(center: Offset(board.left + board.width * 0.14, board.center.dy), width: board.width * 0.08, height: board.height * 0.5);
    canvas.drawRRect(RRect.fromRectAndRadius(cell, const Radius.circular(4)), Paint()..color = const Color(0xFF263238));
    canvas.drawRect(Rect.fromLTWH(cell.left, cell.top, cell.width, cell.height * 0.3), Paint()..color = const Color(0xFFFFB300));
    final b1 = Offset(board.left + board.width * 0.55, board.top + board.height * 0.28);
    final b2 = Offset(board.left + board.width * (series ? 0.8 : 0.55), board.top + board.height * (series ? 0.28 : 0.74));
    final on = shown ? amp.clamp(0.0, 1.0) : 0.0;
    if (shown) {
      final wire = Paint()
        ..color = const Color(0xFFE53935).withValues(alpha: on)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      final top = Offset(cell.center.dx, cell.top);
      final bottom = Offset(cell.center.dx, cell.bottom);
      if (series) {
        final path = Path()
          ..moveTo(top.dx, top.dy)
          ..lineTo(top.dx, b1.dy)
          ..lineTo(b2.dx, b2.dy)
          ..lineTo(b2.dx, board.bottom - board.height * 0.12)
          ..lineTo(bottom.dx, board.bottom - board.height * 0.12)
          ..lineTo(bottom.dx, bottom.dy);
        canvas.drawPath(path, wire);
      } else {
        final railL = board.left + board.width * 0.32;
        final railR = board.left + board.width * 0.8;
        final path = Path()
          ..moveTo(top.dx, top.dy)
          ..lineTo(top.dx, board.top + board.height * 0.08)
          ..lineTo(railL, board.top + board.height * 0.08)
          ..lineTo(railL, b2.dy)
          ..lineTo(b2.dx, b2.dy)
          ..moveTo(railL, b1.dy)
          ..lineTo(b1.dx, b1.dy)
          ..lineTo(railR, b1.dy)
          ..lineTo(railR, b2.dy)
          ..lineTo(b2.dx, b2.dy)
          ..moveTo(railR, b2.dy)
          ..lineTo(railR, board.bottom - board.height * 0.04)
          ..lineTo(bottom.dx, board.bottom - board.height * 0.04)
          ..lineTo(bottom.dx, bottom.dy);
        canvas.drawPath(path, wire);
      }
    } else {
      final dot = Paint()..color = const Color(0xFF8D6E63).withValues(alpha: 0.4 + 0.6 * math.sin(t * math.pi * 2).abs());
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(board.center.dx + (i - 1) * 10.0, board.bottom + 12), 3, dot);
      }
    }
    final r = math.min(board.height * 0.16, 16.0);
    for (final b in [b1, b2]) {
      canvas.drawCircle(b, r * (1 + 0.6 * on), Paint()..color = const Color(0xFFFFEE58).withValues(alpha: 0.5 * on));
      canvas.drawCircle(b, r, Paint()..color = Color.lerp(const Color(0xFFECEFF1), const Color(0xFFFFEB3B), on)!);
      canvas.drawCircle(b, r, Paint()
        ..color = const Color(0xFF546E7A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter old) =>
      old.t != t || old.amp != amp || old.shown != shown || old.series != series || old.y != y;
}

// ------------------------------------------------------------------
// 6단원: 불 끄기 작전 (6판 · 35초 · 탈 물질 없애기/산소 막기/온도 낮추기)
// ------------------------------------------------------------------

const kElemSciFireOutSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFFBF360C),
  grades: [
    ElemSciGrade('S', '번개 소방 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '불 끄기 대장', '🚒', 2, 24000),
    ElemSciGrade('B', '안전 지킴이', '🙂', 1, 35000),
  ],
  mission: '탈 물질을 없앨까요, 산소를 막을까요, 온도를 낮출까요?',
  readyTip: '가스를 잠그거나 치우면 탈 물질 없애기, 뚜껑·모래로 덮으면 산소 막기, 물을 뿌리면 온도 낮추기예요.',
  principle: '연소의 세 조건(탈 물질·산소·발화점 이상의 온도) 가운데 하나라도 없애면 불이 꺼져요.',
  cheer: '🧯 불을 안전하게 껐어요!',
);

const _fireColors = [Color(0xFF6D4C41), Color(0xFF546E7A), Color(0xFF0277BD)];

class ElemSciFireOutBoard extends StatelessWidget {
  const ElemSciFireOutBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciFireOutSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g6-fire',
        colors: _fireColors,
        zone: _threeColumns,
        painter: (t) => _FirePainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _fireColors),
    );
  }
}

/// 치운 장작 · 덮개를 씌운 작은 불 · 물방울이 떨어지는 김 세 칸(큰 불길은 그리지 않는다).
class _FirePainter extends CustomPainter {
  _FirePainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFFBE9E7), Color(0xFFFFF3E0)]));
    // 탈 물질 없애기: 옆으로 치운 장작 더미.
    final a = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(14)), Paint()..color = const Color(0xFFEFEBE9));
    final log = Paint()..color = const Color(0xFF8D6E63);
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(a.left + a.width * (0.15 + i * 0.05), a.bottom - a.height * (0.2 + i * 0.1), a.width * 0.6, a.height * 0.08), const Radius.circular(6)),
        log,
      );
    }
    // 산소 막기: 투명한 덮개 아래 작아지는 불씨.
    final b = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(14)), Paint()..color = const Color(0xFFECEFF1));
    final base = Offset(b.center.dx, b.bottom - b.height * 0.18);
    canvas.drawCircle(base, 4 + 2 * math.sin(t * math.pi * 2).abs(), Paint()..color = const Color(0xFFFF8A65));
    final dome = Rect.fromCenter(center: base, width: b.width * 0.5, height: b.height * 0.5);
    canvas.drawArc(dome, math.pi, math.pi, false, Paint()
      ..color = const Color(0xFF78909C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
    canvas.drawLine(Offset(dome.left - 4, base.dy), Offset(dome.right + 4, base.dy), Paint()
      ..color = const Color(0xFF78909C)
      ..strokeWidth = 3);
    // 온도 낮추기: 떨어지는 물방울.
    final cRect = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(cRect, const Radius.circular(14)), _vGradient(cRect, const [Color(0xFFE1F5FE), Color(0xFFB3E5FC)]));
    for (var i = 0; i < 4; i++) {
      final f = (t + i / 4) % 1;
      canvas.drawCircle(
        Offset(cRect.left + cRect.width * (0.25 + i * 0.17), cRect.top + cRect.height * (0.4 + 0.5 * f)),
        4,
        Paint()..color = const Color(0xFF0288D1).withValues(alpha: 1 - f * 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FirePainter old) => old.t != t;
}
