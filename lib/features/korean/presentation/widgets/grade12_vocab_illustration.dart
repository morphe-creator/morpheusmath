import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';

/// 1·2학년 어휘 개념정리 카드에 함께 제시하는 간단한 일러스트 위젯.
///
/// 외부 이미지 에셋 깨짐 없이 단원 주제와 낱말에 어울리는
/// 따뜻한 파스텔 배경 + 직관적인 벡터 그림을 그려 준다.
class Grade12VocabIllustration extends StatelessWidget {
  const Grade12VocabIllustration({
    super.key,
    required this.entry,
    this.size = 156,
  });

  final AnnexGrade12VocabEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final spec = _resolveIllustrationSpec(entry);
    return Container(
      key: ValueKey('grade12-illustration-${entry.id}'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [spec.bgTop, spec.bgBottom],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: spec.accent.withValues(alpha: 0.35), width: 2),
        boxShadow: [
          BoxShadow(
            color: spec.accent.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _Grade12ScenePainter(spec: spec),
            ),
            if (spec.scene == _IllustrationScene.iconBadge)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: size * 0.48,
                    height: size * 0.48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: spec.accent.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      spec.icon,
                      size: size * 0.28,
                      color: spec.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      spec.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: spec.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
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

enum _IllustrationScene {
  sun,
  moonStar,
  rain,
  cloud,
  tree,
  flower,
  mountain,
  sea,
  house,
  school,
  book,
  pencil,
  fruit,
  ball,
  heart,
  clock,
  iconBadge,
}

class _IllustrationSpec {
  const _IllustrationSpec({
    required this.scene,
    required this.bgTop,
    required this.bgBottom,
    required this.accent,
    required this.icon,
    required this.caption,
  });

  final _IllustrationScene scene;
  final Color bgTop;
  final Color bgBottom;
  final Color accent;
  final IconData icon;
  final String caption;
}

_IllustrationSpec _resolveIllustrationSpec(AnnexGrade12VocabEntry entry) {
  final w = entry.word;
  final m = entry.childMeaning;

  // 구체적 대표 낱말은 직관적인 CustomPaint 일러스트로 바로 표현한다.
  if (w == '해' || w.contains('햇') || w == '태양' || w == '낮') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.sun,
      bgTop: Color(0xFFFFF6D6),
      bgBottom: Color(0xFFFFE4A8),
      accent: Color(0xFFD97706),
      icon: Icons.wb_sunny_rounded,
      caption: '반짝이는 해',
    );
  }
  if (w == '달' || w == '별' || w == '밤' || w.contains('달빛') || w.contains('별빛')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.moonStar,
      bgTop: Color(0xFFE4ECFF),
      bgBottom: Color(0xFFC9D8FA),
      accent: Color(0xFF3949AB),
      icon: Icons.nightlight_round,
      caption: '밤하늘',
    );
  }
  if (w == '비' || w.contains('우산') || w.contains('빗물') || w == '눈' && m.contains('하늘')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.rain,
      bgTop: Color(0xFFE1F3FF),
      bgBottom: Color(0xFFC4E4FA),
      accent: Color(0xFF1976D2),
      icon: Icons.umbrella_rounded,
      caption: '날씨',
    );
  }
  if (w == '구름' || w == '하늘' || w == '바람' || w == '안개') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.cloud,
      bgTop: Color(0xFFE0F7FA),
      bgBottom: Color(0xFFBFEBF5),
      accent: Color(0xFF00838F),
      icon: Icons.cloud_rounded,
      caption: '하늘과 구름',
    );
  }
  if (w == '나무' || w.contains('숲') || w.contains('잎') || w.contains('가지')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.tree,
      bgTop: Color(0xFFE8F6E8),
      bgBottom: Color(0xFFCDEAC9),
      accent: Color(0xFF2E7D32),
      icon: Icons.park_rounded,
      caption: '푸른 나무',
    );
  }
  if (w == '꽃' || w.contains('꽃') || w == '봄') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.flower,
      bgTop: Color(0xFFFFEBF2),
      bgBottom: Color(0xFFFFD4E3),
      accent: Color(0xFFD81B60),
      icon: Icons.local_florist_rounded,
      caption: '예쁜 꽃',
    );
  }
  if (w == '산' || w.contains('언덕') || w == '가을') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.mountain,
      bgTop: Color(0xFFEAF4EA),
      bgBottom: Color(0xFFD3E8D4),
      accent: Color(0xFF2E7D32),
      icon: Icons.landscape_rounded,
      caption: '높은 산',
    );
  }
  if (w == '바다' || w == '강' || w == '물' || w == '여름' || w.contains('수영')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.sea,
      bgTop: Color(0xFFE0F2FE),
      bgBottom: Color(0xFFBAE6FD),
      accent: Color(0xFF0277BD),
      icon: Icons.waves_rounded,
      caption: '시원한 물결',
    );
  }
  if (w == '학교' || w == '교실' || w == '운동장' || w == '선생님') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.school,
      bgTop: Color(0xFFFFF3E0),
      bgBottom: Color(0xFFFFE0B2),
      accent: Color(0xFFE65100),
      icon: Icons.school_rounded,
      caption: '즐거운 학교',
    );
  }
  if (w == '집' || w == '방' || w == '문' || w == '창문' || w == '지붕') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.house,
      bgTop: Color(0xFFFFF0E5),
      bgBottom: Color(0xFFFFD8BD),
      accent: Color(0xFFBF360C),
      icon: Icons.home_rounded,
      caption: '따뜻한 집',
    );
  }
  if (w == '책' || w == '읽다' || w.contains('공책') || w.contains('글') || w.contains('공부')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.book,
      bgTop: Color(0xFFEDE7F6),
      bgBottom: Color(0xFFD8CCF0),
      accent: Color(0xFF5E35B1),
      icon: Icons.menu_book_rounded,
      caption: '책과 공부',
    );
  }
  if (w == '연필' || w == '쓰다' || w == '그리다' || w == '그림') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.pencil,
      bgTop: Color(0xFFFFF8E1),
      bgBottom: Color(0xFFFFECB3),
      accent: Color(0xFFF57F17),
      icon: Icons.edit_rounded,
      caption: '쓰고 그리기',
    );
  }
  if (w == '과일' || w == '사과' || w == '딸기' || w == '포도' || w == '배') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.fruit,
      bgTop: Color(0xFFFFEBEE),
      bgBottom: Color(0xFFFFCDD2),
      accent: Color(0xFFC62828),
      icon: Icons.apple_rounded,
      caption: '달콤한 과일',
    );
  }
  if (w == '공' || w == '놀다' || w.contains('놀이') || w.contains('축구')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.ball,
      bgTop: Color(0xFFE8F5E9),
      bgBottom: Color(0xFFC8E6C9),
      accent: Color(0xFF2E7D32),
      icon: Icons.sports_soccer_rounded,
      caption: '신나는 놀이',
    );
  }
  if (w.contains('마음') || w.contains('기쁘') || w.contains('사랑') || w.contains('행복') || w.contains('고맙') || w.contains('친절')) {
    return const _IllustrationSpec(
      scene: _IllustrationScene.heart,
      bgTop: Color(0xFFFCE4EC),
      bgBottom: Color(0xFFF8BBD0),
      accent: Color(0xFFC2185B),
      icon: Icons.favorite_rounded,
      caption: '따뜻한 마음',
    );
  }
  if (w.contains('시간') || w.contains('시계') || w == '아침' || w == '저녁' || w == '오늘' || w == '내일') {
    return const _IllustrationSpec(
      scene: _IllustrationScene.clock,
      bgTop: Color(0xFFE8EAF6),
      bgBottom: Color(0xFFC5CAE9),
      accent: Color(0xFF3949AB),
      icon: Icons.schedule_rounded,
      caption: '시간과 하루',
    );
  }

  // 나머지 모든 어휘는 14개 단원 테마별 색상 + 직관적인 아이콘 배지로 표현한다.
  return switch (entry.levelNumber) {
    0 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFFFF8E1),
      bgBottom: Color(0xFFFFECB3),
      accent: Color(0xFFD97706),
      icon: Icons.auto_stories_rounded,
      caption: '기초 낱말',
    ),
    1 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFFFF3E0),
      bgBottom: Color(0xFFFFE0B2),
      accent: Color(0xFFE65100),
      icon: Icons.school_rounded,
      caption: '학교 가는 하루',
    ),
    2 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFFFF0E5),
      bgBottom: Color(0xFFFFD8BD),
      accent: Color(0xFFBF360C),
      icon: Icons.chair_rounded,
      caption: '우리 집',
    ),
    3 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFFFEBEE),
      bgBottom: Color(0xFFFFCDD2),
      accent: Color(0xFFC62828),
      icon: Icons.restaurant_rounded,
      caption: '맛있는 음식',
    ),
    4 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFE0F7FA),
      bgBottom: Color(0xFFB2EBF2),
      accent: Color(0xFF00796B),
      icon: Icons.eco_rounded,
      caption: '날씨와 자연',
    ),
    5 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFF3E5F5),
      bgBottom: Color(0xFFE1BEE7),
      accent: Color(0xFF7B1FA2),
      icon: Icons.accessibility_new_rounded,
      caption: '우리 몸',
    ),
    6 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFE8F5E9),
      bgBottom: Color(0xFFC8E6C9),
      accent: Color(0xFF2E7D32),
      icon: Icons.toys_rounded,
      caption: '신나는 놀이',
    ),
    7 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFFCE4EC),
      bgBottom: Color(0xFFF8BBD0),
      accent: Color(0xFFC2185B),
      icon: Icons.mood_rounded,
      caption: '마음과 느낌',
    ),
    8 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFE3F2FD),
      bgBottom: Color(0xFFBBDEFB),
      accent: Color(0xFF1565C0),
      icon: Icons.directions_run_rounded,
      caption: '움직임 동사',
    ),
    9 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFF1F8E9),
      bgBottom: Color(0xFFDCEDC8),
      accent: Color(0xFF558B2F),
      icon: Icons.palette_rounded,
      caption: '모양과 꾸밈',
    ),
    10 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFFFF3E0),
      bgBottom: Color(0xFFFFCCBC),
      accent: Color(0xFFD84315),
      icon: Icons.diversity_1_rounded,
      caption: '사람과 사이',
    ),
    11 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFE0F2F1),
      bgBottom: Color(0xFFB2DFDB),
      accent: Color(0xFF00695C),
      icon: Icons.location_city_rounded,
      caption: '마을과 바깥',
    ),
    12 => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFE8EAF6),
      bgBottom: Color(0xFFC5CAE9),
      accent: Color(0xFF283593),
      icon: Icons.calendar_month_rounded,
      caption: '시간과 일',
    ),
    _ => const _IllustrationSpec(
      scene: _IllustrationScene.iconBadge,
      bgTop: Color(0xFFECEFF1),
      bgBottom: Color(0xFFCFD8DC),
      accent: Color(0xFF37474F),
      icon: Icons.lightbulb_rounded,
      caption: '생활 낱말',
    ),
  };
}

class _Grade12ScenePainter extends CustomPainter {
  const _Grade12ScenePainter({required this.spec});

  final _IllustrationSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 배경 장식 점/원
    final softCircle = Paint()..color = Colors.white.withValues(alpha: 0.35);
    canvas.drawCircle(Offset(w * 0.18, h * 0.2), w * 0.14, softCircle);
    canvas.drawCircle(Offset(w * 0.85, h * 0.82), w * 0.18, softCircle);

    switch (spec.scene) {
      case _IllustrationScene.sun:
        _paintSun(canvas, w, h);
      case _IllustrationScene.moonStar:
        _paintMoonStar(canvas, w, h);
      case _IllustrationScene.rain:
        _paintRain(canvas, w, h);
      case _IllustrationScene.cloud:
        _paintCloud(canvas, w, h);
      case _IllustrationScene.tree:
        _paintTree(canvas, w, h);
      case _IllustrationScene.flower:
        _paintFlower(canvas, w, h);
      case _IllustrationScene.mountain:
        _paintMountain(canvas, w, h);
      case _IllustrationScene.sea:
        _paintSea(canvas, w, h);
      case _IllustrationScene.house:
        _paintHouse(canvas, w, h);
      case _IllustrationScene.school:
        _paintSchool(canvas, w, h);
      case _IllustrationScene.book:
        _paintBook(canvas, w, h);
      case _IllustrationScene.pencil:
        _paintPencil(canvas, w, h);
      case _IllustrationScene.fruit:
        _paintFruit(canvas, w, h);
      case _IllustrationScene.ball:
        _paintBall(canvas, w, h);
      case _IllustrationScene.heart:
        _paintHeart(canvas, w, h);
      case _IllustrationScene.clock:
        _paintClock(canvas, w, h);
      case _IllustrationScene.iconBadge:
        break;
    }
  }

  void _paintSun(Canvas canvas, double w, double h) {
    final center = Offset(w * 0.5, h * 0.5);
    final rayPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.drawLine(
        Offset(center.dx + math.cos(angle) * w * 0.25, center.dy + math.sin(angle) * w * 0.25),
        Offset(center.dx + math.cos(angle) * w * 0.36, center.dy + math.sin(angle) * w * 0.36),
        rayPaint,
      );
    }
    canvas.drawCircle(center, w * 0.2, Paint()..color = const Color(0xFFFBBF24));
    canvas.drawCircle(center, w * 0.14, Paint()..color = const Color(0xFFFDE68A));
  }

  void _paintMoonStar(Canvas canvas, double w, double h) {
    canvas.drawCircle(
      Offset(w * 0.44, h * 0.52),
      w * 0.22,
      Paint()..color = const Color(0xFFFCD34D),
    );
    canvas.drawCircle(
      Offset(w * 0.53, h * 0.47),
      w * 0.19,
      Paint()..color = const Color(0xFFD5E1FC),
    );
    final starPaint = Paint()..color = const Color(0xFFFFF59D);
    canvas.drawCircle(Offset(w * 0.72, h * 0.28), w * 0.05, starPaint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.46), w * 0.035, starPaint);
    canvas.drawCircle(Offset(w * 0.26, h * 0.26), w * 0.035, starPaint);
  }

  void _paintRain(Canvas canvas, double w, double h) {
    final cloud = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.38, h * 0.38), w * 0.14, cloud);
    canvas.drawCircle(Offset(w * 0.54, h * 0.34), w * 0.16, cloud);
    canvas.drawCircle(Offset(w * 0.66, h * 0.4), w * 0.12, cloud);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.36, w * 0.46, h * 0.15),
        Radius.circular(w * 0.08),
      ),
      cloud,
    );
    final drop = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;
    for (final x in [0.34, 0.5, 0.66]) {
      canvas.drawLine(Offset(w * x, h * 0.58), Offset(w * (x - 0.04), h * 0.74), drop);
    }
  }

  void _paintCloud(Canvas canvas, double w, double h) {
    final cloud = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.36, h * 0.52), w * 0.16, cloud);
    canvas.drawCircle(Offset(w * 0.52, h * 0.44), w * 0.2, cloud);
    canvas.drawCircle(Offset(w * 0.68, h * 0.54), w * 0.14, cloud);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.48, w * 0.54, h * 0.2),
        Radius.circular(w * 0.1),
      ),
      cloud,
    );
  }

  void _paintTree(Canvas canvas, double w, double h) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.52, w * 0.12, h * 0.32),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = const Color(0xFF8D5B4C),
    );
    final leaf = Paint()..color = const Color(0xFF43A047);
    canvas.drawCircle(Offset(w * 0.5, h * 0.36), w * 0.2, leaf);
    canvas.drawCircle(Offset(w * 0.36, h * 0.46), w * 0.15, leaf);
    canvas.drawCircle(Offset(w * 0.64, h * 0.46), w * 0.15, leaf);
  }

  void _paintFlower(Canvas canvas, double w, double h) {
    canvas.drawLine(
      Offset(w * 0.5, h * 0.55),
      Offset(w * 0.5, h * 0.84),
      Paint()
        ..color = const Color(0xFF43A047)
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
    final petal = Paint()..color = const Color(0xFFEC407A);
    final center = Offset(w * 0.5, h * 0.42);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(
        Offset(center.dx + math.cos(a) * w * 0.14, center.dy + math.sin(a) * w * 0.14),
        w * 0.1,
        petal,
      );
    }
    canvas.drawCircle(center, w * 0.1, Paint()..color = const Color(0xFFFFD54F));
  }

  void _paintMountain(Canvas canvas, double w, double h) {
    final back = Path()
      ..moveTo(w * 0.38, h * 0.78)
      ..lineTo(w * 0.68, h * 0.32)
      ..lineTo(w * 0.92, h * 0.78)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0xFF66BB6A));
    final front = Path()
      ..moveTo(w * 0.1, h * 0.78)
      ..lineTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.74, h * 0.78)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF2E7D32));
  }

  void _paintSea(Canvas canvas, double w, double h) {
    final wave1 = Paint()
      ..color = const Color(0xFF0288D1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;
    final wave2 = Paint()
      ..color = const Color(0xFF29B6F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;
    for (final row in [(0.44, wave2), (0.6, wave1), (0.74, wave2)]) {
      final y = h * row.$1;
      final path = Path()
        ..moveTo(w * 0.16, y)
        ..quadraticBezierTo(w * 0.33, y - h * 0.08, w * 0.5, y)
        ..quadraticBezierTo(w * 0.67, y + h * 0.08, w * 0.84, y);
      canvas.drawPath(path, row.$2);
    }
  }

  void _paintHouse(Canvas canvas, double w, double h) {
    final roof = Path()
      ..moveTo(w * 0.2, h * 0.48)
      ..lineTo(w * 0.5, h * 0.22)
      ..lineTo(w * 0.8, h * 0.48)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFD84315));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.46, w * 0.44, h * 0.34),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.6, w * 0.12, h * 0.2),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = const Color(0xFF8D6E63),
    );
  }

  void _paintSchool(Canvas canvas, double w, double h) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.64, h * 0.38),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = const Color(0xFFFFF8E1),
    );
    final roof = Path()
      ..moveTo(w * 0.14, h * 0.44)
      ..lineTo(w * 0.5, h * 0.24)
      ..lineTo(w * 0.86, h * 0.44)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFE65100));
    canvas.drawCircle(Offset(w * 0.5, h * 0.36), w * 0.055, Paint()..color = Colors.white);
    final win = Paint()..color = const Color(0xFF64B5F6);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.25, h * 0.52, w * 0.12, h * 0.12), const Radius.circular(4)), win);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.63, h * 0.52, w * 0.12, h * 0.12), const Radius.circular(4)), win);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.44, h * 0.56, w * 0.12, h * 0.24), const Radius.circular(4)),
      Paint()..color = const Color(0xFF8D6E63),
    );
  }

  void _paintBook(Canvas canvas, double w, double h) {
    final cover = Paint()..color = const Color(0xFF5E35B1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.28, w * 0.64, h * 0.48),
        Radius.circular(w * 0.06),
      ),
      cover,
    );
    final page = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.23, h * 0.33, w * 0.25, h * 0.38), const Radius.circular(4)),
      page,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.52, h * 0.33, w * 0.25, h * 0.38), const Radius.circular(4)),
      page,
    );
  }

  void _paintPencil(Canvas canvas, double w, double h) {
    canvas.save();
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(-math.pi / 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.52, height: h * 0.14),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = const Color(0xFFFFB300),
    );
    final tip = Path()
      ..moveTo(w * 0.26, -h * 0.07)
      ..lineTo(w * 0.38, 0)
      ..lineTo(w * 0.26, h * 0.07)
      ..close();
    canvas.drawPath(tip, Paint()..color = const Color(0xFFFFE0B2));
    canvas.drawCircle(Offset(w * 0.35, 0), w * 0.025, Paint()..color = const Color(0xFF37474F));
    canvas.restore();
  }

  void _paintFruit(Canvas canvas, double w, double h) {
    canvas.drawCircle(Offset(w * 0.5, h * 0.56), w * 0.24, Paint()..color = const Color(0xFFE53935));
    canvas.drawLine(
      Offset(w * 0.5, h * 0.32),
      Offset(w * 0.53, h * 0.2),
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.62, h * 0.27), width: w * 0.16, height: h * 0.09),
      Paint()..color = const Color(0xFF43A047),
    );
  }

  void _paintBall(Canvas canvas, double w, double h) {
    final center = Offset(w * 0.5, h * 0.5);
    canvas.drawCircle(center, w * 0.26, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      w * 0.26,
      Paint()
        ..color = const Color(0xFF2E7D32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.04,
    );
    canvas.drawCircle(center, w * 0.09, Paint()..color = const Color(0xFF2E7D32));
  }

  void _paintHeart(Canvas canvas, double w, double h) {
    final path = Path()
      ..moveTo(w * 0.5, h * 0.76)
      ..cubicTo(w * 0.16, h * 0.54, w * 0.2, h * 0.24, w * 0.42, h * 0.3)
      ..cubicTo(w * 0.48, h * 0.32, w * 0.5, h * 0.38, w * 0.5, h * 0.38)
      ..cubicTo(w * 0.5, h * 0.38, w * 0.52, h * 0.32, w * 0.58, h * 0.3)
      ..cubicTo(w * 0.8, h * 0.24, w * 0.84, h * 0.54, w * 0.5, h * 0.76)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFEC407A));
  }

  void _paintClock(Canvas canvas, double w, double h) {
    final center = Offset(w * 0.5, h * 0.5);
    canvas.drawCircle(center, w * 0.28, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      w * 0.28,
      Paint()
        ..color = const Color(0xFF3949AB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045,
    );
    final hand = Paint()
      ..color = const Color(0xFF283593)
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(w * 0.5, h * 0.32), hand);
    canvas.drawLine(center, Offset(w * 0.64, h * 0.5), hand);
  }

  @override
  bool shouldRepaint(covariant _Grade12ScenePainter oldDelegate) =>
      oldDelegate.spec.scene != spec.scene;
}
