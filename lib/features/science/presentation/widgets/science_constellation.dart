import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 영문법학습소와 같은 별자리 맵용 위젯. 간격·원형 노드 크기는 문법 맵을 따른다.
class ScienceMapHeader extends StatelessWidget {
  const ScienceMapHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.totalStars,
    required this.onBack,
    required this.testerActive,
    required this.onTesterTap,
    this.showTester = false,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final int totalStars;
  final VoidCallback onBack;
  final bool testerActive;
  final VoidCallback onTesterTap;

  /// Admin Google only.
  final bool showTester;

  /// 오른쪽 상단 만능별+소모 별 등.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: Colors.white,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.62),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFD54F),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$totalStars',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showTester) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onTesterTap,
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                foregroundColor: Colors.white,
                backgroundColor: testerActive
                    ? const Color(0xFF5C6BC0)
                    : Colors.white.withValues(alpha: 0.12),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: testerActive
                        ? const Color(0xFF9FA8DA)
                        : Colors.white24,
                  ),
                ),
              ),
              child: const Text(
                '테스터',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class ScienceZoneBanner extends StatelessWidget {
  const ScienceZoneBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accent,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final Color accent;

  /// 배너 오른쪽에 붙는 작은 바로가기 버튼(예: 인포그래픽 모아보기). 둘 다 있어야 보인다.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [accent.withValues(alpha: 0.22), Colors.transparent],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, color: accent, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: actionLabel,
                excludeSemantics: true,
                child: Material(
                  color: accent.withValues(alpha: 0.18),
                  shape: StadiumBorder(
                    side: BorderSide(color: accent.withValues(alpha: 0.6)),
                  ),
                  child: InkWell(
                    key: const ValueKey('science-zone-gallery-button'),
                    onTap: onAction,
                    customBorder: const StadiumBorder(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.collections_outlined,
                            color: accent,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            actionLabel!,
                            maxLines: 1,
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ScienceLevelNode extends StatelessWidget {
  const ScienceLevelNode({
    super.key,
    required this.level,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.onTap,
    required this.scale,
    this.letterGrade,
  });

  final ScienceLevel level;
  final bool unlocked;
  final bool isCurrent;
  final int stars;
  final VoidCallback onTap;
  final double scale;

  /// 연습·심화: S/A/B/C/D. 있으면 별 대신 글자를 보여 준다.
  final String? letterGrade;

  @override
  Widget build(BuildContext context) {
    final accent = !unlocked
        ? const Color(0xFF78909C)
        : switch (level.kind) {
            ScienceNodeKind.theory => const Color(0xFF64B5F6),
            ScienceNodeKind.lab => const Color(0xFF4DB6AC),
            ScienceNodeKind.practice => const Color(0xFFFFB74D),
            ScienceNodeKind.exam => const Color(0xFFFFCA28),
            ScienceNodeKind.advanced => const Color(0xFFE57373),
          };
    final size = 72 * scale;
    final icon = switch (level.kind) {
      ScienceNodeKind.theory => Icons.menu_book_rounded,
      ScienceNodeKind.lab => Icons.science_rounded,
      ScienceNodeKind.practice => Icons.edit_note_rounded,
      ScienceNodeKind.exam => Icons.fact_check_rounded,
      ScienceNodeKind.advanced => Icons.bolt_rounded,
    };

    return SizedBox(
      width: 80 * scale,
      height: 108 * scale,
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: unlocked
                        ? [
                            accent.withValues(alpha: 0.95),
                            accent.withValues(alpha: 0.45),
                            const Color(0xFF0A1028),
                          ]
                        : const [Color(0xFF263238), Color(0xFF111827)],
                    stops: unlocked ? const [0.0, 0.55, 1.0] : const [0.0, 1.0],
                  ),
                  border: Border.all(
                    color: isCurrent
                        ? const Color(0xFFFFD54F)
                        : accent.withValues(alpha: unlocked ? 0.9 : 0.25),
                    width: isCurrent ? 3 : 2,
                  ),
                  boxShadow: [
                    if (isCurrent)
                      BoxShadow(
                        color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: unlocked
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icon,
                            color: Colors.white.withValues(alpha: 0.92),
                            size: 18 * scale,
                          ),
                          SizedBox(height: 2 * scale),
                          Text(
                            level.kindLabelKo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11 * scale,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                        ],
                      )
                    : Icon(
                        Icons.lock_rounded,
                        color: Colors.white.withValues(alpha: 0.42),
                        size: 26 * scale,
                      ),
              ),
            ),
          ),
          SizedBox(height: 4 * scale),
          if (level.isLab)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 9 * scale,
                vertical: 3 * scale,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF4DB6AC).withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: const Color(0xFF80CBC4).withValues(alpha: 0.85),
                ),
              ),
              child: Text(
                '무료',
                style: TextStyle(
                  color: const Color(0xFFB2DFDB),
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            )
          else
            _NodeScoreRow(stars: stars, letterGrade: letterGrade),
        ],
      ),
    );
  }
}

class _NodeScoreRow extends StatelessWidget {
  const _NodeScoreRow({required this.stars, this.letterGrade});

  final int stars;
  final String? letterGrade;

  static Color _gradeColor(String grade) {
    return switch (grade) {
      'S' => const Color(0xFFFFD54F),
      'A' => const Color(0xFF81C784),
      'B' => const Color(0xFF64B5F6),
      'C' => const Color(0xFFFFB74D),
      _ => const Color(0xFF90A4AE),
    };
  }

  @override
  Widget build(BuildContext context) {
    final grade = letterGrade;
    if (grade != null && grade.isNotEmpty) {
      final color = _gradeColor(grade);
      return Text(
        grade,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w900,
          height: 1.0,
          shadows: [
            Shadow(color: color.withValues(alpha: 0.45), blurRadius: 6),
          ],
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < stars ? Icons.star_rounded : Icons.star_border_rounded,
            color: i < stars
                ? const Color(0xFFFFD54F)
                : Colors.white.withValues(alpha: 0.28),
            size: 12,
          ),
      ],
    );
  }
}

class SciencePathPainter extends CustomPainter {
  SciencePathPainter({
    required this.nodeCount,
    required this.xForIndex,
    required this.yForIndex,
    required this.unlockedProgress,
  });

  final int nodeCount;
  final double Function(int index) xForIndex;
  final double Function(int index) yForIndex;
  final double unlockedProgress;

  Offset _point(int i) => Offset(xForIndex(i), yForIndex(i));

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCount <= 0) return;
    final fullPath = Path();
    for (var i = 0; i < nodeCount; i++) {
      final point = _point(i);
      if (i == 0) {
        fullPath.moveTo(point.dx, point.dy);
      } else {
        final previous = _point(i - 1);
        final control = Offset(
          (previous.dx + point.dx) / 2,
          (previous.dy + point.dy) / 2,
        );
        fullPath.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
      }
    }
    canvas.drawPath(
      fullPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF42A5F5).withValues(alpha: 0.14),
    );
    canvas.drawPath(
      fullPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF64B5F6), Color(0xFF4DB6AC), Color(0xFFFFD54F)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(covariant SciencePathPainter oldDelegate) {
    return oldDelegate.unlockedProgress != unlockedProgress ||
        oldDelegate.nodeCount != nodeCount;
  }
}

class CosmicMapBackdropPainter extends CustomPainter {
  CosmicMapBackdropPainter({
    required this.progress,
    this.accent = const Color(0xFF5C6BC0),
  });

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(math.sin(progress * math.pi * 2) * 0.15, -0.35),
          radius: 1.35,
          colors: [
            Color.lerp(accent, const Color(0xFF0A1028), 0.45)!,
            const Color(0xFF0A1028),
            const Color(0xFF040610),
          ],
        ).createShader(rect),
    );
    final nebulaPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.18),
      90 + math.sin(progress * math.pi * 2) * 12,
      nebulaPaint..color = accent.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.32),
      70,
      nebulaPaint..color = accent.withValues(alpha: 0.12),
    );
    final random = math.Random(37);
    for (var i = 0; i < 160; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final twinkle =
          0.4 +
          math.sin(progress * math.pi * 2 + random.nextDouble() * 8) * 0.6;
      canvas.drawCircle(
        Offset(x, y),
        0.5 + random.nextDouble() * 1.8,
        Paint()..color = Colors.white.withValues(alpha: 0.08 + twinkle * 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CosmicMapBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accent != accent;
  }
}

/// 맵을 중1 / 이어서로 가르는 바탕과 세로선.
class ScienceGradeBandPainter extends CustomPainter {
  ScienceGradeBandPainter({required this.cutX, required this.accent});

  final double cutX;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final left = Rect.fromLTWH(0, 0, cutX.clamp(0, size.width), size.height);
    final right = Rect.fromLTWH(
      left.width,
      0,
      size.width - left.width,
      size.height,
    );
    canvas.drawRect(
      left,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            accent.withValues(alpha: 0.20),
            accent.withValues(alpha: 0.06),
          ],
        ).createShader(left),
    );
    canvas.drawRect(
      right,
      Paint()..color = const Color(0xFF050814).withValues(alpha: 0.42),
    );
    final x = cutX.clamp(18.0, size.width - 18);
    final line = Paint()
      ..color = const Color(0xFFFFF59D).withValues(alpha: 0.85)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const dash = 14.0;
    const gap = 10.0;
    var y = 8.0;
    while (y < size.height - 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + dash, size.height - 8)),
        line,
      );
      y += dash + gap;
    }
    canvas.drawCircle(
      Offset(x, 22),
      5,
      Paint()..color = const Color(0xFFFFF59D),
    );
  }

  @override
  bool shouldRepaint(covariant ScienceGradeBandPainter oldDelegate) {
    return oldDelegate.cutX != cutX || oldDelegate.accent != accent;
  }
}

class ScienceGradeCutLabel extends StatelessWidget {
  const ScienceGradeCutLabel({super.key, required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1408).withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFFF59D)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Text(
              '중1 여기까지',
              style: TextStyle(
                color: Color.lerp(accent, const Color(0xFFFFF59D), 0.65),
                fontSize: 11,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '이어서',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
