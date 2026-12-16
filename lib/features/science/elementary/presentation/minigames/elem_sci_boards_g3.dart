/// 초3 미니게임 보드: 용수철저울 · 동물 적응 · 식물 고향 · 한살이 순서 · 고체·액체·기체 · 소리 높낮이.
///
/// 여섯 게임 모두 초1·초2와 같은 [ElemSciTimeAttackBoard](좌우 2단 45:55 · 제한시간 ·
/// 연속 라운드 · S/A/B 등급 · 즉시 재도전)를 쓴다. 이 파일에는 게임마다 다른 왼쪽 체험 무대와
/// 오른쪽 보기 단추만 둔다. 무대는 모두 `Stack`·`Positioned`로만 쌓아 세로 폴백처럼 좁은
/// 칸에서도 넘침(overflow)이 생기지 않게 했다.
///
/// 정답을 맞히기 전에는 무대에 정답 단서(늘어난 용수철 · 파형 · 이동한 카드)를 보여 주지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g3_props_patch.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

// ------------------------------------------------------------------
// 공용 조각
// ------------------------------------------------------------------

/// 이모지 또는 `@소품` 하나를 [size] 높이로 그린다.
class _G3Icon extends StatelessWidget {
  const _G3Icon(this.code, {required this.size});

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
                      ElemSciPop(key: ValueKey('g3-tray-$label-$i'), child: _G3Icon(codes[i], size: iconSize)),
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
                _G3Icon(r.emoji, size: size * 0.8),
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
// 1단원: 용수철저울 무게 재기 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciSpringSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF6D4C41),
  grades: [
    ElemSciGrade('S', '번개 저울 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '무게 탐험가', '⚖️', 2, 24000),
    ElemSciGrade('B', '저울 친구', '🙂', 1, 35000),
  ],
  mission: '용수철이 얼마나 늘어날지 빨리 맞혀 볼까요?',
  readyTip: '물건이 가벼운지 무거운지 생각해 골라요. 맞히면 용수철이 쭉 늘어나요!',
  principle: '무거운 물체일수록 용수철이 더 많이 늘어나요.',
  cheer: '⚖️ 딱 맞았어요!',
);

const _springColors = [Color(0xFF00897B), Color(0xFF6D4C41)];

class ElemSciSpringBoard extends StatelessWidget {
  const ElemSciSpringBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciSpringSpec,
      stage: (context, v) => _SpringStage(v: v),
      controls: (context, v) => _choiceColumn(v, _springColors),
    );
  }
}

/// 왼쪽 무대: 실험대 위 받침대에 매단 용수철. 정답을 맞히면 가벼운 물건은 조금,
/// 무거운 물건은 많이 용수철이 늘어나고, 아래 두 칸에 맞힌 물건이 모인다.
class _SpringStage extends StatefulWidget {
  const _SpringStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_SpringStage> createState() => _SpringStageState();
}

class _SpringStageState extends State<_SpringStage> with TickerProviderStateMixin, _StageMotion<_SpringStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _SpringStage oldWidget) {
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
        final item = math.min(h * 0.14, w * 0.2);
        final top = h * 0.1;
        final rest = h * 0.18;
        return AnimatedBuilder(
          animation: reveal,
          builder: (context, _) {
            // 맞히기 전에는 늘 같은 길이(정답 단서 없음).
            final stretch = v.celebrating ? (r.answer == 0 ? 0.05 : 0.22) * h * Curves.easeOutBack.transform(reveal.value) : 0.0;
            final bottom = top + rest + stretch;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _SpringLabPainter(top: top, bottom: bottom, x: w * 0.42))),
                Positioned(
                  key: ValueKey('g3-spring-item-${r.id}-${v.c.index}'),
                  left: w * 0.42 - item * 0.75,
                  top: bottom + 2,
                  width: item * 1.5,
                  height: item * 1.3,
                  child: _ItemCard(v: v, size: item, border: v.celebrating ? _springColors[r.answer] : const Color(0xFFFFCC80)),
                ),
                if (v.celebrating)
                  Positioned(
                    right: 10,
                    top: h * 0.32,
                    child: _Tag(
                      r.answer == 0 ? '조금 쭉' : '많이 쭈욱',
                      key: const ValueKey('g3-spring-result'),
                      ink: _springColors[r.answer],
                      size: 16,
                    ),
                  ),
                Positioned(right: 10, top: 10, child: _Tag('${r.label} 매달기', size: 17)),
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
                            key: ValueKey('g3-spring-tray-$i'),
                            label: '${opts[i].emoji} ${opts[i].label}',
                            color: _springColors[i],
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

class _SpringLabPainter extends CustomPainter {
  _SpringLabPainter({required this.top, required this.bottom, required this.x});

  final double top;
  final double bottom;
  final double x;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF1F8E9));
    // 실험대.
    canvas.drawRect(Rect.fromLTWH(0, h * 0.7, w, h * 0.3), Paint()..color = const Color(0xFFBCAAA4));
    // 받침대: 기둥 + 가로대.
    final stand = Paint()
      ..color = const Color(0xFF546E7A)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.12, h * 0.7), Offset(w * 0.12, top - 10), stand);
    canvas.drawLine(Offset(w * 0.12, top - 10), Offset(x + 20, top - 10), stand);
    canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.12, h * 0.7), width: w * 0.16, height: 10), Paint()..color = const Color(0xFF455A64));
    // 눈금자(숫자 없음).
    final ruler = Rect.fromLTWH(x + w * 0.16, top, w * 0.06, h * 0.5);
    canvas.drawRect(ruler, Paint()..color = const Color(0xFFFFF8E1));
    final tick = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 1.5;
    for (var y = ruler.top + 6; y < ruler.bottom; y += 10) {
      canvas.drawLine(Offset(ruler.left, y), Offset(ruler.left + ruler.width * 0.55, y), tick);
    }
    canvas.drawLine(Offset(x, top - 10), Offset(x, top), Paint()
      ..color = const Color(0xFF607D8B)
      ..strokeWidth = 3);
    paintElemSciCoil(canvas, Offset(x, top), bottom, math.max(10, w * 0.05), turns: 10, stroke: 3);
  }

  @override
  bool shouldRepaint(covariant _SpringLabPainter old) => old.top != top || old.bottom != bottom || old.x != x;
}

// ------------------------------------------------------------------
// 구역 무대(2·3·5단원 공용): 위에서 기다리던 카드가 맞히면 알맞은 구역으로 쏙 들어간다.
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
                                  ElemSciPop(key: ValueKey('${widget.keyPrefix}-home-${s.id}'), child: _G3Icon(s.emoji, size: math.min(30, card * 0.5))),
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

// ------------------------------------------------------------------
// 2단원: 동물 적응 탐험대 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciAdaptSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF2E7D32),
  grades: [
    ElemSciGrade('S', '번개 동물 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '적응 탐험가', '🧭', 2, 24000),
    ElemSciGrade('B', '동물 친구', '🙂', 1, 35000),
  ],
  mission: '생김새를 보고 동물의 고향을 찾아 줄까요?',
  readyTip: '물속, 사막, 극지방 중 동물이 살기 알맞은 곳을 골라요. 맞히면 고향으로 쏙!',
  principle: '동물은 사는 곳의 환경에 알맞은 생김새를 가지고 있어요.',
  cheer: '🧭 고향을 찾았어요!',
);

const _adaptColors = [Color(0xFF1E88E5), Color(0xFFEF6C00), Color(0xFF5C6BC0)];

class ElemSciAdaptBoard extends StatelessWidget {
  const ElemSciAdaptBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciAdaptSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g3-adapt',
        colors: _adaptColors,
        zone: _threeColumns,
        painter: (t) => _AdaptPainter(t: t),
        home: const Alignment(0, -0.62),
      ),
      controls: (context, v) => _choiceColumn(v, _adaptColors),
    );
  }
}

/// 바다 · 사막 · 극지방 세 칸 그림.
class _AdaptPainter extends CustomPainter {
  _AdaptPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sky = Rect.fromLTWH(0, 0, w, h * 0.44);
    canvas.drawRect(sky, _vGradient(sky, const [Color(0xFF81D4FA), Color(0xFFE1F5FE)]));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.44, w, h * 0.56), Paint()..color = const Color(0xFFECEFF1));
    // 바다.
    final sea = _threeColumns(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(sea, const Radius.circular(14)), _vGradient(sea, const [Color(0xFF4FC3F7), Color(0xFF01579B)]));
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final p = Path()..moveTo(sea.left + 6, sea.top + 34);
    for (var x = 0.0; x <= sea.width - 12; x += 4) {
      p.lineTo(sea.left + 6 + x, sea.top + 34 + math.sin(x / 14 + t * math.pi * 2) * 3);
    }
    canvas.drawPath(p, wave);
    // 사막.
    final desert = _threeColumns(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(desert, const Radius.circular(14)), _vGradient(desert, const [Color(0xFFFFE082), Color(0xFFFFB74D)]));
    final dune = Paint()..color = const Color(0xFFF9A825);
    canvas.drawPath(
      Path()
        ..moveTo(desert.left, desert.bottom)
        ..quadraticBezierTo(desert.left + desert.width * 0.3, desert.bottom - desert.height * 0.35, desert.left + desert.width * 0.6, desert.bottom - desert.height * 0.12)
        ..quadraticBezierTo(desert.left + desert.width * 0.8, desert.bottom - desert.height * 0.3, desert.right, desert.bottom - desert.height * 0.1)
        ..lineTo(desert.right, desert.bottom)
        ..close(),
      dune,
    );
    canvas.drawCircle(Offset(desert.right - 14, desert.top + 44), 9, Paint()..color = const Color(0xFFFF7043));
    // 극지방.
    final polar = _threeColumns(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(polar, const Radius.circular(14)), _vGradient(polar, const [Color(0xFFE8EAF6), Color(0xFFB3E5FC)]));
    final ice = Paint()..color = Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(polar.left, polar.bottom)
        ..lineTo(polar.left + polar.width * 0.25, polar.bottom - polar.height * 0.3)
        ..lineTo(polar.left + polar.width * 0.45, polar.bottom - polar.height * 0.18)
        ..lineTo(polar.left + polar.width * 0.7, polar.bottom - polar.height * 0.4)
        ..lineTo(polar.right, polar.bottom - polar.height * 0.12)
        ..lineTo(polar.right, polar.bottom)
        ..close(),
      ice,
    );
    final flake = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (var i = 0; i < 6; i++) {
      final fy = polar.top + 36 + ((t + i / 6) % 1) * (polar.height * 0.45);
      canvas.drawCircle(Offset(polar.left + polar.width * (0.15 + i * 0.14), fy), 2.5, flake);
    }
  }

  @override
  bool shouldRepaint(covariant _AdaptPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 3단원: 식물 고향 찾기 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciPlantPlaceSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF558B2F),
  grades: [
    ElemSciGrade('S', '번개 식물 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '초록 정원사', '🪴', 2, 24000),
    ElemSciGrade('B', '식물 친구', '🙂', 1, 35000),
  ],
  mission: '식물이 사는 곳을 찾아 심어 줄까요?',
  readyTip: '들과 산, 물가와 물속, 사막 중 식물의 고향을 골라요. 맞히면 그곳에 쏙 심어져요!',
  principle: '식물은 사는 곳에 알맞게 잎과 줄기가 생겼어요.',
  cheer: '🪴 고향에 심었어요!',
);

const _plantColors = [Color(0xFF2E7D32), Color(0xFF0288D1), Color(0xFFE65100)];

/// 왼쪽 위 들·산(넓게) · 왼쪽 아래 연못 · 오른쪽 사막.
Rect _plantZone(int i, Size s) => switch (i) {
  0 => Rect.fromLTWH(s.width * 0.03, s.height * 0.2, s.width * 0.55, s.height * 0.36),
  1 => Rect.fromLTWH(s.width * 0.03, s.height * 0.6, s.width * 0.55, s.height * 0.37),
  _ => Rect.fromLTWH(s.width * 0.62, s.height * 0.42, s.width * 0.35, s.height * 0.55),
};

class ElemSciPlantPlaceBoard extends StatelessWidget {
  const ElemSciPlantPlaceBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciPlantPlaceSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g3-plantplace',
        colors: _plantColors,
        zone: _plantZone,
        painter: (t) => _PlantPlacePainter(t: t),
        home: const Alignment(0.6, -0.72),
      ),
      controls: (context, v) => _choiceColumn(v, _plantColors),
    );
  }
}

class _PlantPlacePainter extends CustomPainter {
  _PlantPlacePainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFB3E5FC), Color(0xFFF1F8E9)]));
    // 들과 산.
    final field = _plantZone(0, size);
    canvas.drawRRect(RRect.fromRectAndRadius(field, const Radius.circular(14)), Paint()..color = const Color(0xFFC5E1A5));
    canvas.drawPath(
      Path()
        ..moveTo(field.left, field.bottom)
        ..lineTo(field.left + field.width * 0.3, field.top + field.height * 0.35)
        ..lineTo(field.left + field.width * 0.55, field.bottom - field.height * 0.25)
        ..lineTo(field.left + field.width * 0.78, field.top + field.height * 0.45)
        ..lineTo(field.right, field.bottom)
        ..close(),
      Paint()..color = const Color(0xFF7CB342),
    );
    // 연못.
    final pond = _plantZone(1, size);
    canvas.drawRRect(RRect.fromRectAndRadius(pond, const Radius.circular(14)), Paint()..color = const Color(0xFFA1887F));
    final water = Rect.fromLTRB(pond.left + 8, pond.top + 30, pond.right - 8, pond.bottom - 8);
    canvas.drawOval(water, _vGradient(water, const [Color(0xFF4FC3F7), Color(0xFF0277BD)]));
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.6 * (1 - t))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawOval(Rect.fromCenter(center: water.center, width: water.width * (0.2 + 0.5 * t), height: water.height * (0.2 + 0.5 * t)), ripple);
    // 사막.
    final desert = _plantZone(2, size);
    canvas.drawRRect(RRect.fromRectAndRadius(desert, const Radius.circular(14)), _vGradient(desert, const [Color(0xFFFFECB3), Color(0xFFFFCA28)]));
    canvas.drawCircle(Offset(desert.right - 16, desert.top + 46), 10, Paint()..color = const Color(0xFFFF8F00));
    canvas.drawPath(
      Path()
        ..moveTo(desert.left, desert.bottom)
        ..quadraticBezierTo(desert.center.dx, desert.bottom - desert.height * 0.3, desert.right, desert.bottom - desert.height * 0.08)
        ..lineTo(desert.right, desert.bottom)
        ..close(),
      Paint()..color = const Color(0xFFF9A825),
    );
    // 구름.
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final cx = w * (0.1 + 0.1 * math.sin(t * math.pi * 2));
    for (final (dx, r) in const [(0.0, 12.0), (14.0, 16.0), (30.0, 12.0)]) {
      canvas.drawCircle(Offset(cx + dx, h * 0.09), r, cloud);
    }
  }

  @override
  bool shouldRepaint(covariant _PlantPlacePainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 4단원: 한살이 다음 모습 찾기 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const kElemSciLifeOrderSpec = ElemSciTimeSpec(
  limitMs: 30000,
  flashMs: 700,
  color: Color(0xFF8E24AA),
  grades: [
    ElemSciGrade('S', '번개 한살이 박사', '⚡', 3, 12000),
    ElemSciGrade('A', '쑥쑥 관찰가', '🔍', 2, 20000),
    ElemSciGrade('B', '한살이 친구', '🙂', 1, 30000),
  ],
  mission: '지금 모습 다음에 올 모습을 찾아 줄까요?',
  readyTip: '알, 애벌레, 번데기처럼 자라는 순서를 떠올려 골라요. 맞히면 물음표가 바뀌어요!',
  principle: '생물은 정해진 순서대로 자라며 한살이를 거쳐요.',
  cheer: '🌱 쑥쑥 자랐어요!',
);

const _lifeColors = [Color(0xFF8E24AA), Color(0xFF5E35B1), Color(0xFFD81B60)];

class ElemSciLifeOrderBoard extends StatelessWidget {
  const ElemSciLifeOrderBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciLifeOrderSpec,
      stage: (context, v) => _LifeOrderStage(v: v),
      controls: (context, v) => Column(
        children: [
          for (var i = 0; i < v.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _G3Choice(v: v, index: i, color: _lifeColors[i % _lifeColors.length]),
          ],
        ],
      ),
    );
  }
}

/// 보기 단추(이모지 대신 `@소품`도 그린다). 흔들림·통통·정답 표시는 [ElemSciTaChoice]와 같다.
class _G3Choice extends StatelessWidget {
  const _G3Choice({required this.v, required this.index, required this.color});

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
                  _G3Icon(o.emoji, size: 32),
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

/// 왼쪽 무대: 풀밭 위 「지금 모습 → ?」 두 카드. 맞히면 ? 카드가 다음 모습으로 바뀌고
/// 화살표가 채워진다. 맞힌 짝은 아래 줄에 「지금→다음」으로 모인다.
class _LifeOrderStage extends StatefulWidget {
  const _LifeOrderStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_LifeOrderStage> createState() => _LifeOrderStageState();
}

class _LifeOrderStageState extends State<_LifeOrderStage> with TickerProviderStateMixin, _StageMotion<_LifeOrderStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _LifeOrderStage oldWidget) {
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
                _G3Icon(code, size: size * 0.75),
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
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final fill = v.celebrating ? reveal.value : 0.0;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _LifeMeadowPainter(t: loop.value, arrow: fill, y: h * 0.38, from: w * 0.4, to: w * 0.6))),
                Positioned(
                  left: w * 0.04,
                  top: h * 0.38 - size * 0.62,
                  width: w * 0.36,
                  height: size * 1.24,
                  child: ElemSciShake(
                    trigger: v.c.tapCount,
                    active: v.c.lastOk == false,
                    child: _card(r.emoji, r.label, size, const Color(0xFFFFCC80), key: ValueKey('g3-life-now-${r.id}-${v.c.index}')),
                  ),
                ),
                Positioned(
                  right: w * 0.04,
                  top: h * 0.38 - size * 0.62,
                  width: w * 0.36,
                  height: size * 1.24,
                  child: v.celebrating
                      ? ElemSciPop(
                          key: ValueKey('g3-life-next-${r.id}-${v.c.index}'),
                          child: _card(next.emoji, next.label, size, _lifeColors[0]),
                        )
                      : _card('', '다음 모습', size, const Color(0xFFE0E0E0), key: const ValueKey('g3-life-question'), question: true),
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
                      border: Border.all(color: _lifeColors[0], width: 3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        children: [
                          const Positioned(
                            left: 8,
                            top: 4,
                            child: Text('🌱 찾은 순서', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF8E24AA))),
                          ),
                          Positioned.fill(
                            top: 28,
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              children: [
                                for (final s in solved)
                                  ElemSciPop(
                                    key: ValueKey('g3-life-pair-${s.id}'),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _G3Icon(s.emoji, size: 24),
                                        const Text('→', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.inkSoft)),
                                        _G3Icon(v.c.game.optionsFor(s)[s.answer].emoji, size: 24),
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

class _LifeMeadowPainter extends CustomPainter {
  _LifeMeadowPainter({required this.t, required this.arrow, required this.y, required this.from, required this.to});

  final double t;
  final double arrow;
  final double y;
  final double from;
  final double to;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFF3E5F5), Color(0xFFE8F5E9)]));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.6, w, h * 0.4), Paint()..color = const Color(0xFFA5D6A7));
    final blade = Paint()
      ..color = const Color(0xFF66BB6A)
      ..strokeWidth = 3;
    for (var x = 6.0; x < w; x += 14) {
      final sway = math.sin(t * math.pi * 2 + x / 20) * 3;
      canvas.drawLine(Offset(x, h * 0.6), Offset(x + sway, h * 0.6 - 12), blade);
    }
    // 화살표 바탕(회색) + 맞히면 채워지는 보라 화살표.
    final base = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(from + 6, y), Offset(to - 6, y), base);
    if (arrow > 0) {
      final end = from + 6 + (to - from - 12) * arrow;
      final paint = Paint()
        ..color = const Color(0xFF8E24AA)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(from + 6, y), Offset(end, y), paint);
      canvas.drawPath(
        Path()
          ..moveTo(end + 10, y)
          ..lineTo(end - 6, y - 12)
          ..lineTo(end - 6, y + 12)
          ..close(),
        Paint()..color = const Color(0xFF8E24AA),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LifeMeadowPainter old) => old.t != t || old.arrow != arrow || old.y != y;
}

// ------------------------------------------------------------------
// 5단원: 고체·액체·기체 분류 상자 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciMatterSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF1565C0),
  grades: [
    ElemSciGrade('S', '번개 물질 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '분류 탐험가', '📦', 2, 24000),
    ElemSciGrade('B', '물질 친구', '🙂', 1, 35000),
  ],
  mission: '물질을 고체·액체·기체 상자에 나눠 담아 볼까요?',
  readyTip: '모양이 그대로면 고체, 그릇 모양을 따르면 액체, 퍼져서 채우면 기체예요!',
  principle: '고체는 모양이 일정하고, 액체는 그릇 모양을 따르고, 기체는 그릇을 가득 채워요.',
  cheer: '📦 상자에 쏙!',
);

const _matterColors = [Color(0xFF6D4C41), Color(0xFF1E88E5), Color(0xFF78909C)];

class ElemSciMatterBoard extends StatelessWidget {
  const ElemSciMatterBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciMatterSpec,
      stage: (context, v) => _ZoneStage(
        v: v,
        keyPrefix: 'g3-matter',
        colors: _matterColors,
        zone: _matterBox,
        painter: (t) => _MatterShelfPainter(t: t),
        home: const Alignment(0, -0.6),
      ),
      controls: (context, v) => _choiceColumn(v, _matterColors),
    );
  }
}

/// 바닥에 놓인 상자 세 개.
Rect _matterBox(int i, Size s) => Rect.fromLTWH(s.width * (0.03 + i * 0.325), s.height * 0.52, s.width * 0.29, s.height * 0.44);

class _MatterShelfPainter extends CustomPainter {
  _MatterShelfPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFF8E1));
    // 선반 + 바닥.
    canvas.drawRect(Rect.fromLTWH(0, h * 0.46, w, 8), Paint()..color = const Color(0xFFBCAAA4));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.94, w, h * 0.06), Paint()..color = const Color(0xFFD7CCC8));
    const fills = [Color(0xFFD7CCC8), Color(0xFFBBDEFB), Color(0xFFECEFF1)];
    for (var i = 0; i < 3; i++) {
      final r = _matterBox(i, size);
      final box = RRect.fromRectAndRadius(r, const Radius.circular(12));
      canvas.drawRRect(box, Paint()..color = fills[i]);
      canvas.drawRRect(
        box,
        Paint()
          ..color = _matterColors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      // 상자 무늬: 고체 = 벽돌 줄, 액체 = 물결, 기체 = 떠다니는 점.
      final mark = Paint()
        ..color = _matterColors[i].withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      switch (i) {
        case 0:
          for (var y = r.top + 40; y < r.bottom - 6; y += 16) {
            canvas.drawLine(Offset(r.left + 6, y), Offset(r.right - 6, y), mark);
          }
        case 1:
          final p = Path()..moveTo(r.left + 6, r.bottom - r.height * 0.3);
          for (var x = 0.0; x <= r.width - 12; x += 4) {
            p.lineTo(r.left + 6 + x, r.bottom - r.height * 0.3 + math.sin(x / 10 + t * math.pi * 2) * 3);
          }
          canvas.drawPath(p, mark);
        default:
          final dot = Paint()..color = _matterColors[i].withValues(alpha: 0.35);
          for (var k = 0; k < 7; k++) {
            final a = t * math.pi * 2 + k;
            canvas.drawCircle(Offset(r.center.dx + math.cos(a) * r.width * 0.3, r.center.dy + 10 + math.sin(a * 1.3) * r.height * 0.2), 3, dot);
          }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MatterShelfPainter old) => old.t != t;
}

// ------------------------------------------------------------------
// 6단원: 높은 소리 낮은 소리 탐정 (6판 · 35초)
// ------------------------------------------------------------------

const kElemSciPitchSpec = ElemSciTimeSpec(
  limitMs: 35000,
  flashMs: 700,
  color: Color(0xFF5E35B1),
  grades: [
    ElemSciGrade('S', '번개 소리 박사', '⚡', 3, 14000),
    ElemSciGrade('A', '소리 탐정', '🔍', 2, 24000),
    ElemSciGrade('B', '소리 친구', '🙂', 1, 35000),
  ],
  mission: '높은 소리인지 낮은 소리인지 맞혀 볼까요?',
  readyTip: '짧고 팽팽하고 작은 것은 높은 소리, 길고 느슨하고 큰 것은 낮은 소리를 떠올려요!',
  principle: '짧고 팽팽할수록 높은 소리, 길고 느슨할수록 낮은 소리가 나요.',
  cheer: '🎵 소리를 찾았어요!',
);

const _pitchColors = [Color(0xFFD81B60), Color(0xFF3949AB)];

class ElemSciPitchBoard extends StatelessWidget {
  const ElemSciPitchBoard({super.key, required this.c});

  final ElemSciGameController c;

  @override
  Widget build(BuildContext context) {
    return ElemSciTimeAttackBoard(
      c: c,
      spec: kElemSciPitchSpec,
      stage: (context, v) => _PitchStage(v: v),
      controls: (context, v) => _choiceColumn(v, _pitchColors),
    );
  }
}

/// 왼쪽 무대: 음악실 · 위에 소리 나는 물체 카드, 가운데 소리 화면. 맞히기 전 화면은
/// 납작한 선이고, 맞히면 높은 소리는 촘촘한 물결, 낮은 소리는 느린 물결이 흐른다.
class _PitchStage extends StatefulWidget {
  const _PitchStage({required this.v});

  final ElemSciTimeAttackView v;

  @override
  State<_PitchStage> createState() => _PitchStageState();
}

class _PitchStageState extends State<_PitchStage> with TickerProviderStateMixin, _StageMotion<_PitchStage> {
  @override
  ElemSciTimeAttackView get motionView => widget.v;

  @override
  void didUpdateWidget(covariant _PitchStage oldWidget) {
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
        final screen = Rect.fromLTWH(w * 0.06, h * 0.4, w * 0.88, h * 0.26);
        return AnimatedBuilder(
          animation: Listenable.merge([loop, reveal]),
          builder: (context, _) {
            final amp = v.celebrating ? reveal.value : 0.0;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PitchPainter(t: loop.value, amp: amp, high: r.answer == 0, screen: screen),
                  ),
                ),
                Positioned(
                  key: ValueKey('g3-pitch-item-${r.id}-${v.c.index}'),
                  left: w * 0.5 - item * 0.9,
                  top: h * 0.04,
                  width: item * 1.8,
                  height: item * 1.4,
                  child: _ItemCard(v: v, size: item, border: v.celebrating ? _pitchColors[r.answer] : const Color(0xFFFFCC80)),
                ),
                if (v.celebrating)
                  Positioned(
                    right: 10,
                    top: h * 0.4 - 34,
                    child: _Tag(
                      r.answer == 0 ? '촘촘 떨림' : '느릿 떨림',
                      key: const ValueKey('g3-pitch-result'),
                      ink: _pitchColors[r.answer],
                      size: 15,
                    ),
                  ),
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
                            key: ValueKey('g3-pitch-tray-$i'),
                            label: '${opts[i].emoji} ${opts[i].label}',
                            color: _pitchColors[i],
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

class _PitchPainter extends CustomPainter {
  _PitchPainter({required this.t, required this.amp, required this.high, required this.screen});

  final double t;
  final double amp;
  final bool high;
  final Rect screen;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, _vGradient(all, const [Color(0xFFEDE7F6), Color(0xFFFFF8E1)]));
    // 음표 무늬 대신 오선(줄 다섯).
    final staff = Paint()
      ..color = const Color(0xFFD1C4E9)
      ..strokeWidth = 1.5;
    for (var i = 0; i < 5; i++) {
      final y = size.height * 0.76 - i * 6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), staff);
    }
    // 소리 화면.
    final rr = RRect.fromRectAndRadius(screen, const Radius.circular(16));
    canvas.drawRRect(rr, Paint()..color = const Color(0xFF263238));
    final grid = Paint()
      ..color = const Color(0xFF37474F)
      ..strokeWidth = 1;
    for (var x = screen.left + 16; x < screen.right; x += 16) {
      canvas.drawLine(Offset(x, screen.top + 4), Offset(x, screen.bottom - 4), grid);
    }
    final mid = screen.center.dy;
    final wave = Paint()
      ..color = const Color(0xFF69F0AE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final cycles = high ? 9.0 : 2.5;
    final a = screen.height * 0.36 * amp;
    final p = Path()..moveTo(screen.left + 6, mid);
    for (var x = 0.0; x <= screen.width - 12; x += 2) {
      final phase = x / (screen.width - 12) * cycles * math.pi * 2 - t * math.pi * 4;
      p.lineTo(screen.left + 6 + x, mid + math.sin(phase) * a);
    }
    canvas.drawPath(p, wave);
  }

  @override
  bool shouldRepaint(covariant _PitchPainter old) => old.t != t || old.amp != amp || old.high != high || old.screen != screen;
}
