/// 초등 과학 화면 공용 크롬: 위 막대, 호롱이 말풍선, 큰 단추,
/// 반짝임 효과, 별 도장, 칭찬·힌트 문구.
///
/// 안내 캐릭터는 호롱이만 쓴다(은설·흑설 말풍선은 넣지 않는다).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_sound_settings.dart';

abstract final class ElemSciColors {
  static const paper = Color(0xFFFFFBF2);
  static const ink = Color(0xFF2B2A33);
  static const inkSoft = Color(0xFF5E5A66);
  static const good = Color(0xFF2E7D32);
  static const goodFill = Color(0xFFE3F6E5);
  static const soft = Color(0xFFB4532A);
  static const softFill = Color(0xFFFFEDE3);
  static const sun = Color(0xFFFFB300);
}

double _elemSciContrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// 단추 면색. 흰 글자(4.5:1)도 어두운 글자(4.5:1)도 못 올리는 중간 밝기 면만
/// 흰 글자가 4.5:1이 되도록 조금 어둡게 한다. 나머지는 그대로 둔다.
Color elemSciButtonFill(Color fill) {
  if (_elemSciContrast(Colors.white, fill) >= 4.5 ||
      _elemSciContrast(ElemSciColors.ink, fill) >= 4.5) {
    return fill;
  }
  var c = fill;
  for (var i = 0; i < 14 && _elemSciContrast(Colors.white, c) < 4.5; i++) {
    c = Color.lerp(c, Colors.black, 0.08)!;
  }
  return c;
}

/// [elemSciButtonFill] 면 위의 글자·아이콘색(흰색 우선, 안 되면 짙은 먹색).
/// 앱 기본 테마의 onPrimary(어두운 색)가 남색·보라 면에 올라가 묻히지 않게 항상 명시한다.
Color elemSciOnFill(Color fill) {
  final white = _elemSciContrast(Colors.white, fill);
  if (white >= 4.5) return Colors.white;
  return _elemSciContrast(ElemSciColors.ink, fill) > white
      ? ElemSciColors.ink
      : Colors.white;
}
const kElemSciPraise = [
  '딩동댕! 정말 잘했어요!',
  '와, 꼬마 과학자 같아요!',
  '최고예요! 눈이 반짝반짝!',
  '맞았어요! 아주 멋져요!',
  '척척 박사님이네요!',
];

const kElemSciRetry = [
  '괜찮아요, 다시 한 번 살펴볼까?',
  '아깝다! 한 번 더 생각해 볼까?',
  '천천히 다시 보면 찾을 수 있어요.',
];

String elemSciPraise(int seed) => kElemSciPraise[seed.abs() % kElemSciPraise.length];
String elemSciRetry(int seed) => kElemSciRetry[seed.abs() % kElemSciRetry.length];

/// 위 막대: 뒤로 · 제목 · (다시 듣기) · 사운드 설정.
class ElemSciTopBar extends StatelessWidget {
  const ElemSciTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onReplay,
    this.accent = const Color(0xFFEF6C00),
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onReplay;
  final Color accent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 10, 4),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('elem-sci-back'),
            iconSize: 30,
            color: ElemSciColors.ink,
            tooltip: '뒤로',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: ElemSciColors.ink, fontSize: 20, fontWeight: FontWeight.w900),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: ElemSciColors.inkSoft, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
              ],
            ),
          ),
          ?trailing,
          if (onReplay != null) ...[
            const SizedBox(width: 6),
            FilledButton.icon(
              key: const ValueKey('elem-sci-replay'),
              onPressed: onReplay,
              style: FilledButton.styleFrom(
                backgroundColor: elemSciButtonFill(accent),
                foregroundColor: elemSciOnFill(elemSciButtonFill(accent)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              icon: const Icon(Icons.volume_up_rounded, size: 22),
              label: const Text('다시 듣기', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            ),
          ],
          const SizedBox(width: 6),
          const ElemSoundSettingsButton(),
        ],
      ),
    );
  }
}

/// 호롱이 얼굴·조끼. 수학 학습소와 같이 1층 로비 그림에서 상반신을 잘라 쓴다.
/// (`hollong_eyes_open.webp`는 로비 깜박임용 눈 조각이라 쓰지 않는다.)
class ElemSciHollong extends StatelessWidget {
  const ElemSciHollong({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ElemHollongAvatar(size: size);
  }
}

/// 호롱이 말풍선.
class ElemSciBubble extends StatelessWidget {
  const ElemSciBubble({super.key, required this.child, this.color = Colors.white, this.showHollong = true});

  final Widget child;
  final Color color;
  final bool showHollong;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHollong) ...[
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElemSciHollong(size: 56),
              SizedBox(height: 2),
              Text('호롱이', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF7A4E00), fontSize: 13)),
            ],
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD180), width: 2),
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3))],
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// 큰 둥근 단추.
class ElemSciBigButton extends StatelessWidget {
  const ElemSciBigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = const Color(0xFFEF6C00),
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: elemSciButtonFill(color),
        foregroundColor: elemSciOnFill(elemSciButtonFill(color)),
        disabledBackgroundColor: const Color(0xFFE0DCD4),
        disabledForegroundColor: ElemSciColors.inkSoft,
        minimumSize: const Size(140, 56),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 24), const SizedBox(width: 6)],
          Text(label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

/// 정답 때 한 번 터지는 반짝임. [trigger]가 바뀔 때마다 다시 터진다.
class ElemSciSparkle extends StatefulWidget {
  const ElemSciSparkle({super.key, required this.trigger, this.color = const Color(0xFFFFC107)});

  final int trigger;
  final Color color;

  @override
  State<ElemSciSparkle> createState() => _ElemSciSparkleState();
}

class _ElemSciSparkleState extends State<ElemSciSparkle> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(covariant ElemSciSparkle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.trigger > 0) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _SparklePainter(_c.value, widget.color, widget.trigger),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.v, this.color, this.seed);

  final double v;
  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (v <= 0 || v >= 1) return;
    final center = size.center(Offset.zero);
    final rnd = math.Random(seed);
    final fade = 1 - v;
    for (var i = 0; i < 18; i++) {
      final a = i / 18 * math.pi * 2 + rnd.nextDouble() * 0.3;
      final dist = (0.15 + 0.4 * Curves.easeOut.transform(v)) * size.shortestSide * (0.8 + rnd.nextDouble() * 0.5);
      final p = center + Offset(math.cos(a), math.sin(a)) * dist;
      final r = 5 + rnd.nextDouble() * 6;
      final paint = Paint()..color = (i.isEven ? color : const Color(0xFFFF80AB)).withValues(alpha: fade);
      final star = Path();
      for (var k = 0; k < 8; k++) {
        final rr = k.isEven ? r : r * 0.4;
        final aa = k * math.pi / 4;
        final pt = p + Offset(math.cos(aa), math.sin(aa)) * rr;
        if (k == 0) {
          star.moveTo(pt.dx, pt.dy);
        } else {
          star.lineTo(pt.dx, pt.dy);
        }
      }
      star.close();
      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.v != v || old.seed != seed;
}

/// 별 도장(0~3개). 나타날 때 톡 튀어나온다.
class ElemSciStarStamp extends StatelessWidget {
  const ElemSciStarStamp({super.key, required this.stars, this.size = 54});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: ValueKey('elem-sci-stars-$stars'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 500 + i * 250),
            curve: Curves.elasticOut,
            builder: (context, v, child) => Transform.scale(scale: v, child: child),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: i < stars ? ElemSciColors.sun : const Color(0xFFBDB6A8),
              ),
            ),
          ),
      ],
    );
  }
}

/// 위아래로 살짝 통통 튀는 효과(한 번).
class ElemSciPop extends StatelessWidget {
  const ElemSciPop({super.key, required this.child, this.duration = const Duration(milliseconds: 520)});

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: duration,
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: child,
    );
  }
}

/// 가로(태블릿) 화면은 반드시 왼쪽·오른쪽 2단으로 놓는다(기본 45 : 55).
/// 세로로 긴 좁은 화면에서만 위아래로 쌓는 폴백을 쓴다.
class ElemSciSplit extends StatelessWidget {
  const ElemSciSplit({super.key, required this.left, required this.right, this.leftFlex = 9, this.rightFlex = 11});

  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;

  /// 가로 2단으로 놓을 만큼 넓고 가로로 긴 영역인가.
  static bool isWide(BoxConstraints c) => c.maxWidth >= 560 && c.maxWidth > c.maxHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (isWide(c)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: leftFlex, child: left),
              const SizedBox(width: 16),
              Expanded(flex: rightFlex, child: right),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 4, child: left),
            const SizedBox(height: 10),
            Expanded(flex: 6, child: right),
          ],
        );
      },
    );
  }
}

/// 오른쪽(또는 아래) 내용 칸: 세로로 스크롤되고, 아래에 더 있으면 ▼가 반짝여 알려 준다.
class ElemSciScrollPane extends StatelessWidget {
  const ElemSciScrollPane({super.key, required this.child, this.controller, this.padding = const EdgeInsets.only(bottom: 18)});

  final Widget child;
  final ScrollController? controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ElemScrollHint(
      child: SingleChildScrollView(controller: controller, padding: padding, child: child),
    );
  }
}

/// 장면·문제 번호나 문제 유형을 알려 주는 작은 알약 배지.
class ElemSciBadge extends StatelessWidget {
  const ElemSciBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w900)),
    );
  }
}
