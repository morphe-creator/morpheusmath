import 'package:flutter/material.dart';

/// 별관 개편 시안(종이 노트·청록 도장·금색 별) 공통 팔레트.
class AnnexTheme {
  AnnexTheme._();

  static const paper = Color(0xFFFDF9F0);
  static const paperLine = Color(0xFFECE4D2);
  static const ink = Color(0xFF1E2A38);
  static const teal = Color(0xFF1B5E73);
  static const skyBg = Color(0xFFDDF3FF);
  static const skyBorder = Color(0xFF64B5E5);
  static const creamBg = Color(0xFFFFF7DE);
  static const goldBorder = Color(0xFFE5B349);
  static const goldStar = Color(0xFFF2AA1D);
  static const lockedFill = Color(0xFFD8D4C9);
  static const lockedInk = Color(0xFF8B8880);
  static const pathLine = Color(0xFFC8BFA9);
  static const horongPaneBg = Color(0xFFEEF8FD);
  static const horongPaneBorder = Color(0xFFBBDDF0);
}

/// 종이 노트 줄무늬 배경(선택적으로 왼쪽 바인더 구멍 표시).
class AnnexNotebookBackground extends StatelessWidget {
  const AnnexNotebookBackground({
    super.key,
    required this.child,
    this.showBinderHoles = false,
  });

  final Widget child;
  final bool showBinderHoles;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NotebookPainter(showBinderHoles: showBinderHoles),
      child: child,
    );
  }
}

class _NotebookPainter extends CustomPainter {
  const _NotebookPainter({required this.showBinderHoles});

  final bool showBinderHoles;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = AnnexTheme.paper;
    canvas.drawRect(Offset.zero & size, bg);

    final linePaint = Paint()
      ..color = AnnexTheme.paperLine
      ..strokeWidth = 1.2;
    const step = 36.0;
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    if (showBinderHoles) {
      final holeFill = Paint()..color = const Color(0xFFE2EBF1);
      final holeStroke = Paint()
        ..color = const Color(0xFFB8C7D1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      const holeGap = 62.0;
      for (var y = 34.0; y < size.height - 20; y += holeGap) {
        final center = Offset(22, y);
        canvas.drawCircle(center, 9, holeFill);
        canvas.drawCircle(center, 9, holeStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NotebookPainter oldDelegate) =>
      oldDelegate.showBinderHoles != showBinderHoles;
}

/// 밝은 배경 상단 바의 둥근 네모 아이콘 버튼(시안 1·2·3 공통).
class AnnexBarIconButton extends StatelessWidget {
  const AnnexBarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.label,
  });

  final IconData? icon;
  final String? label;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: enabled ? 0.92 : 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: enabled ? AnnexTheme.teal : AnnexTheme.lockedFill,
                width: 2,
              ),
            ),
            child: label != null
                ? Text(
                    label!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: enabled ? AnnexTheme.ink : AnnexTheme.lockedInk,
                    ),
                  )
                : Icon(
                    icon,
                    size: 20,
                    color: enabled ? AnnexTheme.ink : AnnexTheme.lockedInk,
                  ),
          ),
        ),
      ),
    );
  }
}

/// 별관 시안의 흰 부엉이 「호롱이」 벡터 일러스트(도토 신규 에셋 전 폴백 겸용).
class AnnexHorongiOwl extends StatelessWidget {
  const AnnexHorongiOwl({
    super.key,
    this.size = 96,
    this.happy = false,
  });

  final double size;
  final bool happy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HorongiOwlPainter(happy: happy)),
    );
  }
}

class _HorongiOwlPainter extends CustomPainter {
  const _HorongiOwlPainter({required this.happy});

  final bool happy;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 나뭇가지
    final branchPaint = Paint()
      ..color = const Color(0xFF8D623B)
      ..strokeWidth = h * 0.065
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.12, h * 0.91),
      Offset(w * 0.88, h * 0.91),
      branchPaint,
    );

    // 몸통
    final bodyRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.56),
      width: w * 0.62,
      height: h * 0.66,
    );
    final bodyFill = Paint()..color = const Color(0xFFF9F8F3);
    final bodyStroke = Paint()
      ..color = const Color(0xFFC8C5BA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawOval(bodyRect, bodyFill);
    canvas.drawOval(bodyRect, bodyStroke);

    // 귀 깃털
    final leftEar = Path()
      ..moveTo(w * 0.27, h * 0.30)
      ..lineTo(w * 0.32, h * 0.14)
      ..lineTo(w * 0.42, h * 0.26)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.73, h * 0.30)
      ..lineTo(w * 0.68, h * 0.14)
      ..lineTo(w * 0.58, h * 0.26)
      ..close();
    canvas.drawPath(leftEar, bodyFill);
    canvas.drawPath(leftEar, bodyStroke);
    canvas.drawPath(rightEar, bodyFill);
    canvas.drawPath(rightEar, bodyStroke);

    // 배 깃털
    final bellyRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.68),
      width: w * 0.36,
      height: h * 0.34,
    );
    canvas.drawOval(bellyRect, Paint()..color = const Color(0xFFF1EDE0));

    // 날개
    final wingPaint = Paint()..color = const Color(0xFFF3F1EA);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.21, h * 0.60),
        width: w * 0.16,
        height: h * 0.34,
      ),
      wingPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.79, h * 0.60),
        width: w * 0.16,
        height: h * 0.34,
      ),
      wingPaint,
    );

    // 큰 눈
    final eyeWhite = Paint()..color = Colors.white;
    final eyeRim = Paint()
      ..color = AnnexTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final pupil = Paint()..color = AnnexTheme.ink;
    final shine = Paint()..color = Colors.white;

    for (final cx in [w * 0.39, w * 0.61]) {
      final center = Offset(cx, h * 0.42);
      canvas.drawCircle(center, w * 0.105, eyeWhite);
      canvas.drawCircle(center, w * 0.105, eyeRim);
      if (happy) {
        final arcPaint = Paint()
          ..color = AnnexTheme.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(center: center, width: w * 0.12, height: h * 0.10),
          3.14,
          3.14,
          false,
          arcPaint,
        );
      } else {
        canvas.drawCircle(center, w * 0.056, pupil);
        canvas.drawCircle(
          Offset(cx - w * 0.02, h * 0.40),
          w * 0.02,
          shine,
        );
      }
    }

    // 부리
    final beak = Path()
      ..moveTo(w * 0.46, h * 0.48)
      ..lineTo(w * 0.54, h * 0.48)
      ..lineTo(w * 0.50, h * 0.56)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFF3A712));

    // 발
    final footPaint = Paint()..color = const Color(0xFFF3A712);
    canvas.drawCircle(Offset(w * 0.43, h * 0.88), w * 0.035, footPaint);
    canvas.drawCircle(Offset(w * 0.57, h * 0.88), w * 0.035, footPaint);
  }

  @override
  bool shouldRepaint(covariant _HorongiOwlPainter oldDelegate) =>
      oldDelegate.happy != happy;
}

/// 숫자 길 카드 및 10 만들기에서 쓰는 10칸 판 위젯.
class AnnexTenFrame extends StatelessWidget {
  const AnnexTenFrame({
    super.key,
    required this.filled,
    this.cellSize = 24,
  });

  final int filled;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final clamped = filled.clamp(0, 10);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFC99B42), width: 2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var row = 0; row < 2; row++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var col = 0; col < 5; col++)
                  Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFC99B42),
                        width: 0.9,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: row * 5 + col < clamped
                        ? Container(
                            width: cellSize * 0.64,
                            height: cellSize * 0.64,
                            decoration: const BoxDecoration(
                              color: Color(0xFF53A3DF),
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
