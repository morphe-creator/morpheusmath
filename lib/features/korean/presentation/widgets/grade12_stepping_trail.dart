import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade12_chosung_vocab.dart';
import 'package:morpheusmath/features/korean/data/grade_vocab_display_title.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 초등 어휘학습소 1·2학년 어휘 단원 선택: 구불구불 징검다리 길.
///
/// 넓은 화면 4개, 중간 3개, 좁은 화면 2개씩 한 줄에 놓고 짝수 줄은 왼쪽→오른쪽,
/// 홀수 줄은 오른쪽→왼쪽으로 S자처럼 이어 14단계까지 아래로 내려간다.
class Grade12SteppingTrail extends StatelessWidget {
  const Grade12SteppingTrail({
    super.key,
    required this.levels,
    required this.stars,
    required this.onTapLevel,
    required this.sourceLine,
  });

  final List<AnnexGrade12VocabLevel> levels;
  final Map<String, int> stars;
  final ValueChanged<AnnexGrade12VocabLevel> onTapLevel;
  final String sourceLine;

  static const teal = Color(0xFF165363);
  static const gold = Color(0xFFE5A718);
  static const pathColor = Color(0xFFC8BEA7);

  static int columnsForWidth(double width) {
    if (width >= 760) return 4;
    if (width >= 520) return 3;
    return 2;
  }

  /// 지금 도전할 차례(표시 순번 index). 열려 있고 별이 0개인 첫 단원,
  /// 없으면 별이 3개 미만인 첫 열린 단원, 모두 3개면 마지막 열린 단원.
  static int currentIndex(
    List<AnnexGrade12VocabLevel> levels,
    Map<String, int> stars,
  ) {
    int earned(AnnexGrade12VocabLevel l) =>
        stars[Grade12ChosungVocab.stageIdForLevel(l.number)] ?? 0;
    bool open(AnnexGrade12VocabLevel l) =>
        Grade12ChosungVocab.isLevelOpen(l.number, stars);
    for (var i = 0; i < levels.length; i++) {
      if (open(levels[i]) && earned(levels[i]) == 0) return i;
    }
    for (var i = 0; i < levels.length; i++) {
      if (open(levels[i]) && earned(levels[i]) < 3) return i;
    }
    var last = 0;
    for (var i = 0; i < levels.length; i++) {
      if (open(levels[i])) last = i;
    }
    return last;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = columnsForWidth(width);
        final narrow = cols == 2;
        final diameter = narrow ? 84.0 : 92.0;
        final cellW = width / cols;
        final itemW = math.min(cellW - 6, narrow ? 170.0 : 210.0);
        final rows = (levels.length / cols).ceil();
        final rowH = narrow ? 206.0 : 214.0;
        const topPad = 34.0; // 첫 줄 「여기! ▶」 말풍선 자리
        const bottomPad = 10.0;
        const rhythm = 14.0;
        const bubbleSlot = 32.0;

        // 발판 원 중심.
        final centers = <Offset>[];
        for (var i = 0; i < levels.length; i++) {
          final row = i ~/ cols;
          final inRow = i % cols;
          final col = row.isEven ? inRow : cols - 1 - inRow;
          final x = cellW * (col + 0.5);
          final baseY = topPad + bubbleSlot + diameter / 2 + row * rowH;
          final y = baseY + (i.isEven ? -rhythm : rhythm);
          centers.add(Offset(x, y));
        }
        final trailHeight =
            topPad + bubbleSlot + diameter / 2 + rows * rowH + bottomPad;
        final current = currentIndex(levels, stars);

        return SingleChildScrollView(
          key: const ValueKey('korean-vocab-grade12-stepping-trail'),
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              SizedBox(
                width: width,
                height: trailHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _SteppingPathPainter(
                          centers: centers,
                          columns: cols,
                          cellWidth: cellW,
                        ),
                      ),
                    ),
                    for (var i = 0; i < levels.length; i++)
                      _positionedStone(
                        i: i,
                        center: centers[i],
                        itemW: itemW,
                        diameter: diameter,
                        bubbleSlot: bubbleSlot,
                        current: i == current,
                        narrow: narrow,
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Text(
                  sourceLine,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _positionedStone({
    required int i,
    required Offset center,
    required double itemW,
    required double diameter,
    required double bubbleSlot,
    required bool current,
    required bool narrow,
  }) {
    final level = levels[i];
    final open = Grade12ChosungVocab.isLevelOpen(level.number, stars);
    final earned = stars[Grade12ChosungVocab.stageIdForLevel(level.number)] ?? 0;
    final display = AnnexGrade12Vocab.displayIndexOf(level.number);
    return Positioned(
      left: center.dx - itemW / 2,
      top: center.dy - diameter / 2 - bubbleSlot,
      width: itemW,
      child: _SteppingStone(
        key: ValueKey('korean-vocab-grade12-level-${level.number}'),
        display: display,
        title: annexGrade12VocabDisplayTitle(
          level.title,
        ).replaceFirst(RegExp(r'^1·2 · '), ''),
        open: open,
        stars: earned.clamp(0, 3),
        current: current && open,
        diameter: diameter,
        narrow: narrow,
        onTap: () => onTapLevel(level),
      ),
    );
  }
}

class _SteppingStone extends StatelessWidget {
  const _SteppingStone({
    super.key,
    required this.display,
    required this.title,
    required this.open,
    required this.stars,
    required this.current,
    required this.diameter,
    required this.narrow,
    required this.onTap,
  });

  final int display;
  final String title;
  final bool open;
  final int stars;
  final bool current;
  final double diameter;
  final bool narrow;
  final VoidCallback onTap;

  static const _pastels = <Color>[
    Color(0xFFFFE7D6), // 1 기초 낱말
    Color(0xFFDCEFF6), // 2 학교 가는 하루
    Color(0xFFE3F1DC), // 3 우리 집
    Color(0xFFFBE3E0), // 4 맛있는 음식
    Color(0xFFE1EEFB), // 5 날씨와 자연
    Color(0xFFFFEFD2), // 6 우리 몸
    Color(0xFFEDE6F8), // 7 신나는 놀이
    Color(0xFFFBE1EC), // 8 마음과 느낌
    Color(0xFFDDF2EC), // 9 움직임 동사
    Color(0xFFFFF3CC), // 10 모양과 꾸밈
    Color(0xFFE6ECFA), // 11 사람과 사이
    Color(0xFFE8F0D8), // 12 마을과 바깥
    Color(0xFFF3E7DA), // 13 시간과 일
    Color(0xFFE4E9EC), // 14 딱딱한 생활어
  ];

  @override
  Widget build(BuildContext context) {
    final pastel = _pastels[(display - 1) % _pastels.length];
    final fill = open
        ? pastel
        : Color.lerp(pastel, const Color(0xFFE9E3D6), 0.72)!;
    final border = open
        ? Color.lerp(pastel, Grade12SteppingTrail.teal, 0.35)!
        : const Color(0xFFD3CBBA);

    Widget art = CustomPaint(
      size: Size.square(diameter * 0.62),
      painter: Grade12StoneArtPainter(display),
    );
    if (!open) {
      art = Opacity(
        opacity: 0.55,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.35, 0.5, 0.15, 0, 20, //
            0.35, 0.5, 0.15, 0, 20, //
            0.35, 0.5, 0.15, 0, 20, //
            0, 0, 0, 1, 0,
          ]),
          child: art,
        ),
      );
    }

    final circle = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(
          color: current ? Grade12SteppingTrail.teal : border,
          width: current ? 4 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF5B4A32,
            ).withValues(alpha: open ? 0.16 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
          if (current)
            BoxShadow(
              color: Grade12SteppingTrail.teal.withValues(alpha: 0.28),
              blurRadius: 16,
              spreadRadius: 6,
            ),
        ],
      ),
      child: Center(child: art),
    );

    return Semantics(
      button: true,
      label: '${display}단계 $title${open ? '' : ', 잠김'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 32,
              child: current
                  ? Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: _HereBubble(
                          key: ValueKey(
                            'korean-vocab-grade12-here-$display',
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(
              width: diameter + 8,
              height: diameter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(left: 4, top: 0, child: circle),
                  Positioned(
                    left: -2,
                    top: -4,
                    child: Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: open
                            ? Grade12SteppingTrail.teal
                            : const Color(0xFFB9AF9C),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        '$display',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                  if (!open)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFFBF4),
                          border: Border.all(color: const Color(0xFFD3CBBA)),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 15,
                          color: Color(0xFF6E6254),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: narrow ? 8 : 12,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF4),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: current
                      ? Grade12SteppingTrail.teal.withValues(alpha: 0.55)
                      : const Color(0xFFE3D8C3),
                ),
              ),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: open
                      ? SocialStudyChrome.ink
                      : SocialStudyChrome.inkSoft,
                  fontSize: narrow ? 13 : 14.5,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var s = 0; s < 3; s++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: s < stars
                          ? Grade12SteppingTrail.gold
                          : const Color(0xFFD6D0C4),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HereBubble extends StatelessWidget {
  const _HereBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: Grade12SteppingTrail.teal,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Grade12SteppingTrail.teal.withValues(alpha: 0.25),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '여기!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
            ],
          ),
        ),
        CustomPaint(size: const Size(10, 5), painter: _BubbleTailPainter()),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = Grade12SteppingTrail.teal);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 발판 중심을 잇는 둥근 점선 오솔길.
class _SteppingPathPainter extends CustomPainter {
  _SteppingPathPainter({
    required this.centers,
    required this.columns,
    required this.cellWidth,
  });

  final List<Offset> centers;
  final int columns;
  final double cellWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.length < 2) return;
    final path = Path()..moveTo(centers.first.dx, centers.first.dy);
    for (var i = 0; i < centers.length - 1; i++) {
      final a = centers[i];
      final b = centers[i + 1];
      final rowA = i ~/ columns;
      final rowB = (i + 1) ~/ columns;
      if (rowA == rowB) {
        final dx = b.dx - a.dx;
        path.cubicTo(a.dx + dx * 0.5, a.dy, b.dx - dx * 0.5, b.dy, b.dx, b.dy);
      } else {
        // 줄이 바뀌는 곳은 바깥쪽으로 둥글게 유턴.
        final onRight = a.dx > size.width / 2;
        final dir = onRight ? 1.0 : -1.0;
        final room = (onRight ? size.width - a.dx : a.dx) - 8;
        final bulge = math.min(cellWidth * 0.42, math.max(40.0, room));
        final dy = b.dy - a.dy;
        path.cubicTo(
          a.dx + dir * bulge,
          a.dy + dy * 0.05,
          b.dx + dir * bulge,
          b.dy - dy * 0.05,
          b.dx,
          b.dy,
        );
      }
    }

    final paint = Paint()
      ..color = Grade12SteppingTrail.pathColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    const dash = 10.0;
    const gap = 15.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + dash, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SteppingPathPainter old) =>
      old.centers != centers || old.columns != columns;
}

/// 단원 1~14 테마별 깔끔한 벡터 그림.
class Grade12StoneArtPainter extends CustomPainter {
  Grade12StoneArtPainter(this.display);

  final int display;

  static const _ink = Color(0xFF3A3228);

  Paint _f(Color c) => Paint()..color = c;
  Paint _s(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    switch (display) {
      case 1:
        _sprout(canvas);
      case 2:
        _school(canvas);
      case 3:
        _house(canvas);
      case 4:
        _apple(canvas);
      case 5:
        _weather(canvas);
      case 6:
        _hand(canvas);
      case 7:
        _ball(canvas);
      case 8:
        _heart(canvas);
      case 9:
        _run(canvas);
      case 10:
        _shapes(canvas);
      case 11:
        _people(canvas);
      case 12:
        _town(canvas);
      case 13:
        _clock(canvas);
      default:
        _book(canvas);
    }
    canvas.restore();
  }

  void _sprout(Canvas c) {
    c.drawOval(
      const Rect.fromLTWH(18, 80, 64, 10),
      _f(const Color(0xFFC9A77A)),
    );
    c.drawLine(
      const Offset(50, 82),
      const Offset(50, 48),
      _s(const Color(0xFF4E8B4A), 5),
    );
    final leafL = Path()
      ..moveTo(50, 66)
      ..cubicTo(30, 66, 22, 52, 24, 44)
      ..cubicTo(38, 42, 50, 52, 50, 66);
    final leafR = Path()
      ..moveTo(50, 60)
      ..cubicTo(70, 60, 78, 46, 76, 38)
      ..cubicTo(62, 36, 50, 46, 50, 60);
    c.drawPath(leafL, _f(const Color(0xFF7DBB6A)));
    c.drawPath(leafR, _f(const Color(0xFF5FA556)));
    const petal = Color(0xFFF28AA8);
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      c.drawCircle(
        Offset(50 + 11 * math.cos(a), 30 + 11 * math.sin(a)),
        8,
        _f(petal),
      );
    }
    c.drawCircle(const Offset(50, 30), 6, _f(const Color(0xFFFFD35C)));
  }

  void _school(Canvas c) {
    c.drawRect(
      const Rect.fromLTWH(20, 44, 60, 40),
      _f(const Color(0xFFFFF4DC)),
    );
    c.drawRect(const Rect.fromLTWH(20, 44, 60, 40), _s(_ink, 2.5));
    final roof = Path()
      ..moveTo(14, 46)
      ..lineTo(50, 18)
      ..lineTo(86, 46)
      ..close();
    c.drawPath(roof, _f(const Color(0xFFD9634B)));
    c.drawPath(roof, _s(_ink, 2.5));
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(42, 60, 16, 24),
        const Radius.circular(3),
      ),
      _f(const Color(0xFF3E7C8C)),
    );
    for (final x in [26.0, 64.0]) {
      c.drawRect(Rect.fromLTWH(x, 54, 11, 11), _f(const Color(0xFF9FD3E6)));
      c.drawRect(Rect.fromLTWH(x, 54, 11, 11), _s(_ink, 1.8));
    }
    c.drawLine(const Offset(50, 18), const Offset(50, 6), _s(_ink, 2));
    final flag = Path()
      ..moveTo(50, 6)
      ..lineTo(66, 10)
      ..lineTo(50, 14)
      ..close();
    c.drawPath(flag, _f(const Color(0xFFF2B632)));
  }

  void _house(Canvas c) {
    c.drawRect(
      const Rect.fromLTWH(24, 46, 52, 38),
      _f(const Color(0xFFFFF8EA)),
    );
    c.drawRect(const Rect.fromLTWH(24, 46, 52, 38), _s(_ink, 2.5));
    final roof = Path()
      ..moveTo(16, 48)
      ..lineTo(50, 18)
      ..lineTo(84, 48)
      ..close();
    c.drawPath(roof, _f(const Color(0xFFE08A4F)));
    c.drawPath(roof, _s(_ink, 2.5));
    c.drawRect(
      const Rect.fromLTWH(64, 22, 8, 14),
      _f(const Color(0xFFB5653A)),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(31, 58, 16, 26),
        const Radius.circular(3),
      ),
      _f(const Color(0xFFC9543E)),
    );
    c.drawCircle(const Offset(43, 71), 1.8, _f(const Color(0xFFFFE08A)));
    c.drawRect(
      const Rect.fromLTWH(54, 56, 16, 14),
      _f(const Color(0xFFA9D8EA)),
    );
    c.drawRect(const Rect.fromLTWH(54, 56, 16, 14), _s(_ink, 1.8));
    c.drawLine(const Offset(62, 56), const Offset(62, 70), _s(_ink, 1.4));
  }

  void _apple(Canvas c) {
    final body = Path()
      ..moveTo(50, 32)
      ..cubicTo(40, 22, 16, 28, 18, 52)
      ..cubicTo(20, 74, 34, 88, 50, 82)
      ..cubicTo(66, 88, 80, 74, 82, 52)
      ..cubicTo(84, 28, 60, 22, 50, 32)
      ..close();
    c.drawPath(body, _f(const Color(0xFFD9503F)));
    c.drawPath(body, _s(_ink, 2.5));
    c.drawLine(
      const Offset(50, 30),
      const Offset(53, 16),
      _s(const Color(0xFF6B4A2B), 3.5),
    );
    final leaf = Path()
      ..moveTo(53, 22)
      ..cubicTo(60, 10, 74, 12, 76, 14)
      ..cubicTo(72, 26, 60, 28, 53, 22);
    c.drawPath(leaf, _f(const Color(0xFF6CAB55)));
    c.drawArc(
      const Rect.fromLTWH(26, 38, 16, 22),
      math.pi * 0.9,
      math.pi * 0.5,
      false,
      _s(const Color(0xFFF6B3A6), 3.5),
    );
  }

  void _weather(Canvas c) {
    c.drawCircle(const Offset(36, 36), 15, _f(const Color(0xFFF6C23E)));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawLine(
        Offset(36 + 20 * math.cos(a), 36 + 20 * math.sin(a)),
        Offset(36 + 26 * math.cos(a), 36 + 26 * math.sin(a)),
        _s(const Color(0xFFE5A718), 3),
      );
    }
    final cloud = Path()
      ..moveTo(34, 78)
      ..cubicTo(22, 78, 20, 62, 32, 60)
      ..cubicTo(34, 46, 54, 44, 58, 56)
      ..cubicTo(70, 50, 84, 60, 78, 70)
      ..cubicTo(86, 76, 78, 80, 72, 78)
      ..close();
    c.drawPath(cloud, _f(Colors.white));
    c.drawPath(cloud, _s(const Color(0xFF7E93A6), 2.5));
  }

  Path _heartPath(Offset o, double r) {
    return Path()
      ..moveTo(o.dx, o.dy + r * 0.9)
      ..cubicTo(
        o.dx - r * 1.6,
        o.dy - r * 0.2,
        o.dx - r * 0.8,
        o.dy - r * 1.3,
        o.dx,
        o.dy - r * 0.4,
      )
      ..cubicTo(
        o.dx + r * 0.8,
        o.dy - r * 1.3,
        o.dx + r * 1.6,
        o.dy - r * 0.2,
        o.dx,
        o.dy + r * 0.9,
      )
      ..close();
  }

  void _hand(Canvas c) {
    const skin = Color(0xFFF3C9A3);
    final hand = Path()
      ..moveTo(28, 86)
      ..lineTo(28, 52)
      ..cubicTo(28, 45, 37, 45, 37, 52)
      ..lineTo(37, 30)
      ..cubicTo(37, 23, 45, 23, 45, 30)
      ..lineTo(45, 24)
      ..cubicTo(45, 17, 53, 17, 53, 24)
      ..lineTo(53, 30)
      ..cubicTo(53, 23, 61, 23, 61, 30)
      ..lineTo(61, 40)
      ..cubicTo(63, 33, 72, 35, 71, 43)
      ..lineTo(68, 66)
      ..cubicTo(66, 80, 58, 88, 47, 88)
      ..close();
    c.drawPath(hand, _f(skin));
    c.drawPath(hand, _s(const Color(0xFF8A5A3B), 2.5));
    c.drawPath(_heartPath(const Offset(80, 76), 9), _f(const Color(0xFFE86A7E)));
  }

  void _ball(Canvas c) {
    const o = Offset(50, 52);
    c.drawCircle(o, 34, _f(Colors.white));
    final mid = Path();
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final pt = Offset(o.dx + 13 * math.cos(a), o.dy + 13 * math.sin(a));
      if (i == 0) {
        mid.moveTo(pt.dx, pt.dy);
      } else {
        mid.lineTo(pt.dx, pt.dy);
      }
    }
    mid.close();
    c.drawPath(mid, _f(_ink));
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: 34)));
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final inner = Offset(o.dx + 13 * math.cos(a), o.dy + 13 * math.sin(a));
      final outer = Offset(o.dx + 34 * math.cos(a), o.dy + 34 * math.sin(a));
      c.drawLine(inner, outer, _s(_ink, 2.4));
      final ea = a + math.pi / 5;
      final ec = Offset(o.dx + 35 * math.cos(ea), o.dy + 35 * math.sin(ea));
      final patch = Path();
      for (var k = 0; k < 5; k++) {
        final b = ea + math.pi + k * 2 * math.pi / 5;
        final pt = Offset(ec.dx + 10 * math.cos(b), ec.dy + 10 * math.sin(b));
        if (k == 0) {
          patch.moveTo(pt.dx, pt.dy);
        } else {
          patch.lineTo(pt.dx, pt.dy);
        }
      }
      patch.close();
      c.drawPath(patch, _f(_ink));
    }
    c.restore();
    c.drawCircle(o, 34, _s(_ink, 2.5));
  }

  void _heart(Canvas c) {
    final h = _heartPath(const Offset(50, 52), 34);
    c.drawPath(h, _f(const Color(0xFFEE7C93)));
    c.drawPath(h, _s(const Color(0xFF9C3F55), 2.5));
    c.drawArc(
      const Rect.fromLTWH(28, 34, 18, 18),
      math.pi * 0.9,
      math.pi * 0.6,
      false,
      _s(const Color(0xFFFBD0DA), 4),
    );
    c.drawLine(
      const Offset(82, 16),
      const Offset(82, 28),
      _s(const Color(0xFFE5A718), 2.5),
    );
    c.drawLine(
      const Offset(76, 22),
      const Offset(88, 22),
      _s(const Color(0xFFE5A718), 2.5),
    );
  }

  void _run(Canvas c) {
    const col = Color(0xFF2F7F8C);
    c.drawCircle(const Offset(60, 18), 9, _f(col));
    c.drawLine(const Offset(56, 30), const Offset(46, 54), _s(col, 7));
    c.drawLine(const Offset(54, 36), const Offset(72, 42), _s(col, 6));
    c.drawLine(const Offset(72, 42), const Offset(80, 32), _s(col, 6));
    c.drawLine(const Offset(53, 37), const Offset(36, 34), _s(col, 6));
    c.drawLine(const Offset(36, 34), const Offset(28, 44), _s(col, 6));
    c.drawLine(const Offset(46, 54), const Offset(62, 66), _s(col, 7));
    c.drawLine(const Offset(62, 66), const Offset(60, 86), _s(col, 7));
    c.drawLine(const Offset(46, 54), const Offset(32, 68), _s(col, 7));
    c.drawLine(const Offset(32, 68), const Offset(16, 64), _s(col, 7));
    c.drawLine(
      const Offset(10, 30),
      const Offset(22, 30),
      _s(const Color(0xFFE5A718), 3),
    );
    c.drawLine(
      const Offset(6, 42),
      const Offset(18, 42),
      _s(const Color(0xFFE5A718), 3),
    );
  }

  void _shapes(Canvas c) {
    c.drawCircle(const Offset(32, 36), 17, _f(const Color(0xFFE96B5A)));
    c.drawCircle(const Offset(32, 36), 17, _s(_ink, 2.2));
    final sq = RRect.fromRectAndRadius(
      const Rect.fromLTWH(52, 20, 32, 32),
      const Radius.circular(4),
    );
    c.drawRRect(sq, _f(const Color(0xFF5AA9D6)));
    c.drawRRect(sq, _s(_ink, 2.2));
    final tri = Path()
      ..moveTo(42, 56)
      ..lineTo(62, 88)
      ..lineTo(22, 88)
      ..close();
    c.drawPath(tri, _f(const Color(0xFFF2C14E)));
    c.drawPath(tri, _s(_ink, 2.2));
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 12.0 : 5.5;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(80 + r * math.cos(a), 74 + r * math.sin(a));
      if (i == 0) {
        star.moveTo(pt.dx, pt.dy);
      } else {
        star.lineTo(pt.dx, pt.dy);
      }
    }
    star.close();
    c.drawPath(star, _f(const Color(0xFF9B7BD1)));
    c.drawPath(star, _s(_ink, 1.8));
  }

  void _people(Canvas c) {
    void person(double x, Color col, double s) {
      c.drawCircle(Offset(x, 34 + (1 - s) * 10), 11 * s, _f(col));
      final body = Path()
        ..moveTo(x - 18 * s, 84)
        ..cubicTo(x - 18 * s, 52, x + 18 * s, 52, x + 18 * s, 84)
        ..close();
      c.drawPath(body, _f(col));
    }

    person(33, const Color(0xFF4E8FBF), 1);
    person(67, const Color(0xFFE58A5C), 0.9);
    c.drawLine(
      const Offset(45, 66),
      const Offset(57, 66),
      _s(const Color(0xFFF3C9A3), 5),
    );
    c.drawPath(_heartPath(const Offset(50, 14), 7), _f(const Color(0xFFEE7C93)));
  }

  void _town(Canvas c) {
    c.drawRect(
      const Rect.fromLTWH(17, 60, 5, 24),
      _f(const Color(0xFF8A5A3B)),
    );
    c.drawCircle(const Offset(19, 54), 13, _f(const Color(0xFF6CAB55)));
    c.drawRect(
      const Rect.fromLTWH(34, 40, 50, 44),
      _f(const Color(0xFFFFF6E3)),
    );
    c.drawRect(const Rect.fromLTWH(34, 40, 50, 44), _s(_ink, 2.2));
    for (var i = 0; i < 5; i++) {
      final r = Rect.fromLTWH(32 + i * 10.8, 32, 10.8, 14);
      c.drawRect(r, _f(i.isEven ? const Color(0xFFD9634B) : Colors.white));
    }
    c.drawRect(const Rect.fromLTWH(32, 32, 54, 14), _s(_ink, 2));
    c.drawRect(
      const Rect.fromLTWH(40, 54, 18, 14),
      _f(const Color(0xFFA9D8EA)),
    );
    c.drawRect(
      const Rect.fromLTWH(64, 58, 14, 26),
      _f(const Color(0xFF3E7C8C)),
    );
    c.drawLine(
      const Offset(8, 84),
      const Offset(92, 84),
      _s(const Color(0xFFB9AF9C), 3),
    );
  }

  void _clock(Canvas c) {
    c.drawCircle(const Offset(50, 52), 34, _f(const Color(0xFFFFFBF2)));
    c.drawCircle(const Offset(50, 52), 34, _s(const Color(0xFF3E7C8C), 4));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawCircle(
        Offset(50 + 27 * math.cos(a), 52 + 27 * math.sin(a)),
        i % 3 == 0 ? 2.4 : 1.4,
        _f(const Color(0xFF6E6254)),
      );
    }
    c.drawLine(const Offset(50, 52), const Offset(50, 32), _s(_ink, 3.5));
    c.drawLine(const Offset(50, 52), const Offset(66, 60), _s(_ink, 3.5));
    c.drawCircle(const Offset(50, 52), 3.5, _f(const Color(0xFFD9634B)));
  }

  void _book(Canvas c) {
    final left = Path()
      ..moveTo(50, 30)
      ..cubicTo(40, 22, 24, 22, 14, 26)
      ..lineTo(14, 76)
      ..cubicTo(24, 72, 40, 72, 50, 80)
      ..close();
    final right = Path()
      ..moveTo(50, 30)
      ..cubicTo(60, 22, 76, 22, 86, 26)
      ..lineTo(86, 76)
      ..cubicTo(76, 72, 60, 72, 50, 80)
      ..close();
    c.drawPath(left, _f(const Color(0xFFFFFBF2)));
    c.drawPath(right, _f(const Color(0xFFFFFBF2)));
    c.drawPath(left, _s(const Color(0xFF4B5A66), 2.5));
    c.drawPath(right, _s(const Color(0xFF4B5A66), 2.5));
    for (var i = 0; i < 3; i++) {
      final y = 38.0 + i * 11;
      c.drawLine(
        Offset(22, y),
        Offset(42, y - 2),
        _s(const Color(0xFF9AA7B0), 2.2),
      );
      c.drawLine(
        Offset(58, y - 2),
        Offset(78, y),
        _s(const Color(0xFF9AA7B0), 2.2),
      );
    }
    final mark = Path()
      ..moveTo(66, 22)
      ..lineTo(74, 22)
      ..lineTo(74, 40)
      ..lineTo(70, 36)
      ..lineTo(66, 40)
      ..close();
    c.drawPath(mark, _f(const Color(0xFFD9634B)));
  }

  @override
  bool shouldRepaint(covariant Grade12StoneArtPainter old) =>
      old.display != display;
}
