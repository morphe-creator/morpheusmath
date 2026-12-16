part of 'scenes.dart';

/// 1-1 · 1-2 · 2-1 · 2-2 나머지 단원용 장면. 인물은 기존 토끼·다람쥐·곰·호롱이·사슴만 쓴다.
/// 태블릿 cover 잘림을 피하려고 중요한 그림은 가운데(대략 x 40~120)에 모은다.
extension _MoreScenes on ScenePainter {
  bool get _funny => variant != ArtVariant.normal && variant != ArtVariant.happy;

  /// 주인공 표정: 엉뚱 오답이면 놀람/갸웃, 정답이면 환호, 그 밖엔 탐정 표정([mood]) 또는 기본값.
  Mood _lead(Mood base) {
    if (_funny) return variant == ArtVariant.confused ? Mood.confused : Mood.shock;
    if (variant == ArtVariant.happy) return Mood.cheer;
    return mood ?? base;
  }

  Mood _side(Mood base) => _funny ? Mood.wow : (variant == ArtVariant.happy ? Mood.happy : base);

  /// 엉뚱 오답일 때 장면 위에 얹는 웃긴 효과 (모든 새 장면 공통).
  void _funnyOverlay(Kit k, Canvas c) {
    switch (variant) {
      case ArtVariant.confused:
        k.label(const Offset(60, 22), '?', 14, const Color(0xFFE5822B));
        k.label(const Offset(80, 14), '?', 10, const Color(0xFF4DABF7));
        k.label(const Offset(100, 24), '?', 12, const Color(0xFFE85D75));
      case ArtVariant.snackRain:
        for (var i = 0; i < 10; i++) {
          _cracker(k, Offset(44 + (i * 23) % 76.0, 12 + (i * 31) % 40.0), i);
        }
      case ArtVariant.toyCar:
        _toyCar(k, const Offset(104, 98));
      case ArtVariant.spiky:
        for (final p in const [Offset(52, 30), Offset(80, 20), Offset(108, 30)]) {
          k.line(p, p + const Offset(4, -5), const Color(0xFFFF6B5B), 1.1);
          k.line(p + const Offset(-4, -2), p + const Offset(-8, -6), const Color(0xFFFF6B5B), 1.1);
        }
      case ArtVariant.melty:
        for (final x in const [50.0, 66.0, 94.0, 110.0]) {
          k.oval(Offset(x, 16), 3, 5, const Color(0xAA9AD8FF), w: 0.4);
        }
      case ArtVariant.crawl:
        // 달팽이가 엉금엉금
        k.oval(const Offset(110, 96), 9, 2.4, const Color(0xFFB7D99A), w: 0.5);
        k.circle(const Offset(110, 89), 6, const Color(0xFFE6A46B), w: 0.6);
        k.arc(Rect.fromCircle(center: const Offset(110, 89), radius: 3.2), 0, math.pi * 1.6, kInk, 0.5);
      case ArtVariant.stroll:
        for (final p in const [Offset(56, 24), Offset(104, 18)]) {
          k.label(p, '♪', 11, const Color(0xFF9775FA));
        }
      case ArtVariant.normal:
      case ArtVariant.happy:
        break;
    }
    if (variant == ArtVariant.happy) {
      k.sparkle(const Offset(58, 30), 2.6, const Color(0xFFFFD45E));
      k.sparkle(const Offset(104, 26), 2.2, Colors.white);
    }
  }

  void _floorRoom(Canvas c, Color wall, Color floor) {
    c.drawRect(const Rect.fromLTWH(0, 0, kSceneW, 74), Paint()..color = wall);
    c.drawRect(const Rect.fromLTWH(0, 74, kSceneW, 26), Paint()..color = floor);
    c.drawLine(const Offset(0, 74), const Offset(kSceneW, 74), Paint()..color = const Color(0x55000000)..strokeWidth = 0.5);
  }

  void _backpack(Kit k, Offset p, Color col) {
    k.rrect(Rect.fromCenter(center: p, width: 9, height: 11), 2.4, col, w: 0.6);
    k.rrect(Rect.fromCenter(center: p + const Offset(0, 2.4), width: 6, height: 4), 1.2, const Color(0x33FFFFFF), ink: false);
  }

  // ───── 학교 정문 ─────
  void _schoolGate(Kit k, Canvas c) {
    _sky(c, const Color(0xFF9ADCF7), const Color(0xFFEAF7FF));
    _sun(k, c, const Offset(140, 16), 7);
    k.cloud(const Offset(24, 18), 1.0);
    _hill(c, 70, 3, const Color(0xFF9ED67F), phase: 0.6);
    // 학교 건물
    k.rrect(const Rect.fromLTWH(46, 30, 68, 44), 2, const Color(0xFFFFF1D6), w: 0.7);
    k.path(Path()..moveTo(42, 32)..lineTo(80, 14)..lineTo(118, 32)..close(), const Color(0xFFE8705E), w: 0.7);
    k.circle(const Offset(80, 25), 4.2, Colors.white, w: 0.5);
    k.line(const Offset(80, 25), const Offset(80, 22.4), kInk, 0.5);
    k.line(const Offset(80, 25), const Offset(82, 25), kInk, 0.5);
    for (final x in const [52.0, 64.0, 90.0, 102.0]) {
      k.rrect(Rect.fromLTWH(x, 38, 7, 7), 1, const Color(0xFFBFE3FF), w: 0.4);
      k.rrect(Rect.fromLTWH(x, 52, 7, 7), 1, const Color(0xFFBFE3FF), w: 0.4);
    }
    k.rrect(const Rect.fromLTWH(74, 54, 12, 20), 1.4, const Color(0xFFB07A48), w: 0.5);
    _hill(c, 82, 2, const Color(0xFF7FC766), phase: 2.4);
    _flowers(k, const [Offset(20, 90), Offset(140, 88), Offset(30, 80)]);
    _backpack(k, const Offset(50, 78), const Color(0xFFFF9F43));
    k.bunny(const Offset(58, 96), 1.45, _lead(Mood.happy));
    k.horong(const Offset(104, 96), 1.55, _side(Mood.cheer), lift: 2, wings: true);
    _funnyOverlay(k, c);
  }

  // ───── 교실 ─────
  void _classroom(Kit k, Canvas c) {
    _floorRoom(c, const Color(0xFFFFF1D9), const Color(0xFFE3B98A));
    // 칠판
    k.rrect(const Rect.fromLTWH(38, 10, 84, 36), 2, const Color(0xFF3F7A5C), w: 0.8);
    k.rrect(const Rect.fromLTWH(36, 45, 88, 3), 1, const Color(0xFFB07A48), w: 0.4);
    k.label(const Offset(80, 22), '가 나 다', 9, const Color(0xFFF6F2E0));
    k.label(const Offset(80, 35), '안녕, 친구야!', 6.4, const Color(0xFFFFE9A8), weight: FontWeight.w700);
    // 창문
    k.rrect(const Rect.fromLTWH(6, 14, 22, 24), 1.4, const Color(0xFFBFE3FF), w: 0.5);
    k.line(const Offset(17, 14), const Offset(17, 38), kInk, 0.4);
    k.deerElder(const Offset(132, 92), 1.5, _side(Mood.smile));
    k.bunny(const Offset(62, 94), 1.3, _lead(Mood.happy));
    k.bear(const Offset(98, 94), 1.3, _side(Mood.happy));
    // 책상
    for (final x in const [62.0, 98.0]) {
      k.rrect(Rect.fromCenter(center: Offset(x, 90), width: 28, height: 6), 1.4, const Color(0xFFD9A066), w: 0.6);
      k.line(Offset(x - 11, 93), Offset(x - 11, 100), kInk, 0.8);
      k.line(Offset(x + 11, 93), Offset(x + 11, 100), kInk, 0.8);
    }
    _funnyOverlay(k, c);
  }

  // ───── 글자 블록 놀이터 ─────
  void _letterBlocks(Kit k, Canvas c) {
    _meadowBg(k, c);
    k.letterBlock(const Offset(48, 86), 'ㄱ', 1.15, const Color(0xFFFF8E80), rot: -0.08);
    k.letterBlock(const Offset(64, 86), 'ㅏ', 1.15, const Color(0xFF69C3F7), rot: 0.05);
    k.letterBlock(const Offset(56, 72), 'ㄴ', 1.15, const Color(0xFFFFD45E), rot: 0.06);
    k.letterBlock(const Offset(112, 88), 'ㅗ', 1.1, const Color(0xFF8ED06B), rot: -0.1);
    k.letterBlock(const Offset(124, 74), 'ㅁ', 1.0, const Color(0xFFB69CFF), rot: 0.12);
    k.bunny(const Offset(88, 96), 1.45, _lead(Mood.curious));
    k.letterBlock(const Offset(88, 52), '가', 1.2, const Color(0xFFFFB54D));
    _funnyOverlay(k, c);
  }

  // ───── 낱말 탁자 (사과·공·모자·우유) ─────
  void _wordTable(Kit k, Canvas c) {
    _floorRoom(c, const Color(0xFFFFEFD9), const Color(0xFFD9A873));
    k.rrect(const Rect.fromLTWH(8, 12, 24, 30), 1.4, const Color(0xFFBFE3FF), w: 0.5);
    k.rrect(const Rect.fromLTWH(30, 64, 84, 7), 2, const Color(0xFFC48452), w: 0.7);
    k.line(const Offset(36, 71), const Offset(36, 92), kInk, 1);
    k.line(const Offset(108, 71), const Offset(108, 92), kInk, 1);
    // 사과
    k.circle(const Offset(40, 58), 5.4, const Color(0xFFEA5A4A), w: 0.6);
    k.oval(const Offset(42, 51.5), 2, 1.2, const Color(0xFF5FAE5B), rot: -0.5, w: 0.4);
    // 공
    k.circle(const Offset(58, 58), 5.6, const Color(0xFF4DABF7), w: 0.6);
    k.arc(Rect.fromCircle(center: const Offset(58, 58), radius: 5.6), -0.6, 1.2, Colors.white, 1.2);
    // 모자
    k.oval(const Offset(78, 62), 9, 2.2, const Color(0xFFFFD45E), w: 0.6);
    k.path(Path()..moveTo(71, 62)..quadraticBezierTo(71, 50, 78, 50)..quadraticBezierTo(85, 50, 85, 62)..close(), const Color(0xFFFFD45E), w: 0.6);
    k.line(const Offset(71.5, 59), const Offset(84.5, 59), const Color(0xFFE8705E), 1.2);
    // 우유
    k.rrect(const Rect.fromLTWH(94, 50, 9, 14), 1, Colors.white, w: 0.6);
    k.path(Path()..moveTo(94, 50)..lineTo(98.5, 45)..lineTo(103, 50)..close(), const Color(0xFF69C3F7), w: 0.5);
    k.squirrel(const Offset(128, 98), 1.3, _lead(Mood.curious), armsUp: variant == ArtVariant.happy);
    _funnyOverlay(k, c);
  }

  // ───── 연못 ─────
  void _pond(Kit k, Canvas c) {
    _sky(c, const Color(0xFFA7D8F2), const Color(0xFFEFF9FF));
    k.cloud(const Offset(30, 20), 1.1);
    _hill(c, 56, 3, const Color(0xFF9ED67F), phase: 1.2);
    _tree(k, 22, 66, 1.0);
    _tree(k, 142, 64, 1.1, apples: true);
    k.oval(const Offset(84, 80), 46, 13, const Color(0xFF7CC4EA), w: 0.7);
    k.oval(const Offset(76, 78), 30, 7, const Color(0x55FFFFFF), ink: false);
    for (final p in const [Offset(60, 84), Offset(100, 78), Offset(84, 88)]) {
      k.oval(p, 6, 2.2, const Color(0xFF5FAE5B), w: 0.4);
    }
    // 물고기 퐁당
    k.oval(const Offset(96, 64), 4.6, 2.4, const Color(0xFFFF9F43), rot: -0.5, w: 0.5);
    k.path(Path()..moveTo(99.5, 61.5)..lineTo(103.5, 58)..lineTo(103, 63)..close(), const Color(0xFFFF9F43), w: 0.4);
    k.bear(const Offset(54, 96), 1.5, _lead(Mood.happy));
    k.bunny(const Offset(118, 98), 1.25, _side(Mood.smile));
    _funnyOverlay(k, c);
  }

  // ───── 달밤 ─────
  void _moonNight(Kit k, Canvas c) {
    _sky(c, const Color(0xFF2B3F66), const Color(0xFF6E7FB0));
    k.circle(const Offset(112, 22), 10, const Color(0xFFFFE9A8), ink: false);
    k.circle(const Offset(117, 19), 9, const Color(0xFF34497A), ink: false);
    for (final p in const [Offset(20, 14), Offset(44, 26), Offset(70, 10), Offset(140, 40), Offset(90, 32), Offset(30, 44)]) {
      k.star(p, 2.2, const Color(0xFFFFE08A));
    }
    _hill(c, 74, 3, const Color(0xFF3F7A5C), phase: 0.4);
    _hill(c, 86, 2, const Color(0xFF2F6A4C), phase: 2);
    k.bunny(const Offset(64, 96), 1.45, _lead(Mood.wow));
    k.horong(const Offset(100, 96), 1.5, _side(Mood.smile), lift: 1);
    _funnyOverlay(k, c);
  }

  // ───── 생일 잔치 ─────
  void _birthday(Kit k, Canvas c) {
    _floorRoom(c, const Color(0xFFFFE8EE), const Color(0xFFE8C08E));
    // 가랜드
    final flagCols = const [Color(0xFFFF8E80), Color(0xFFFFD45E), Color(0xFF69C3F7), Color(0xFF8ED06B)];
    k.arc(const Rect.fromLTWH(10, -6, 140, 22), 0.2, math.pi - 0.4, kInk, 0.4);
    for (var i = 0; i < 8; i++) {
      final x = 24.0 + i * 16;
      final y = 12.0 + math.sin(i / 7 * math.pi) * 3;
      k.path(Path()..moveTo(x - 4, y)..lineTo(x + 4, y)..lineTo(x, y + 7)..close(), flagCols[i % 4], w: 0.4);
    }
    // 풍선
    for (final b in const [(Offset(22, 34), Color(0xFFFF8FB1)), (Offset(138, 32), Color(0xFF9775FA))]) {
      k.oval(b.$1, 6, 7.4, b.$2, w: 0.5);
      k.line(b.$1 + const Offset(0, 7.4), b.$1 + const Offset(1, 24), kInk, 0.4);
    }
    // 탁자 + 케이크
    k.rrect(const Rect.fromLTWH(56, 70, 48, 6), 1.6, const Color(0xFFC48452), w: 0.6);
    k.rrect(const Rect.fromLTWH(66, 56, 28, 14), 2, const Color(0xFFFFF4E6), w: 0.6);
    k.rrect(const Rect.fromLTWH(66, 56, 28, 4), 2, const Color(0xFFFF8FB1), w: 0.4);
    for (final x in const [72.0, 80.0, 88.0]) {
      k.rrect(Rect.fromLTWH(x - 0.8, 49, 1.6, 7), 0.4, const Color(0xFF69C3F7), ink: false);
      k.oval(Offset(x, 47.6), 1.1, 1.8, const Color(0xFFFFB400), ink: false);
    }
    k.squirrel(const Offset(46, 98), 1.4, _lead(Mood.cheer), armsUp: true);
    k.bear(const Offset(116, 98), 1.35, _side(Mood.happy));
    k.rrect(const Rect.fromLTWH(102, 80, 10, 9), 1.4, const Color(0xFF69C3F7), w: 0.5);
    k.line(const Offset(107, 80), const Offset(107, 89), const Color(0xFFFFD45E), 1);
    _funnyOverlay(k, c);
  }

  // ───── 우체통과 편지 ─────
  void _mailbox(Kit k, Canvas c) {
    _sky(c, const Color(0xFFB4E3F8), const Color(0xFFF2FBFF));
    k.cloud(const Offset(130, 18), 1.0);
    _hill(c, 66, 3, const Color(0xFFB4E08D), phase: 1.3);
    _tree(k, 18, 72, 1.0);
    _hill(c, 80, 2, const Color(0xFF8ED06B), phase: 3);
    // 우체통
    k.rrect(const Rect.fromLTWH(74, 42, 16, 30), 3, const Color(0xFFE8574A), w: 0.7);
    k.rrect(const Rect.fromLTWH(77, 50, 10, 2), 0.8, const Color(0xFF6A2A24), ink: false);
    k.rrect(const Rect.fromLTWH(78, 72, 8, 14), 0.8, const Color(0xFF9A6A43), w: 0.5);
    // 편지 봉투
    k.rrect(const Rect.fromLTWH(58, 34, 13, 9), 1, Colors.white, w: 0.6);
    k.path(Path()..moveTo(58, 34)..lineTo(64.5, 39)..lineTo(71, 34), Colors.white, w: 0.5);
    k.path(Path()..moveTo(64.5, 39.2)..cubicTo(64.5, 37.8, 62.6, 37.8, 62.6, 39.4)..cubicTo(62.6, 40.6, 64.5, 41.8, 64.5, 41.8)..cubicTo(64.5, 41.8, 66.4, 40.6, 66.4, 39.4)..cubicTo(66.4, 37.8, 64.5, 37.8, 64.5, 39.2), const Color(0xFFFF8FA3), w: 0.3);
    k.horong(const Offset(48, 96), 1.4, _side(Mood.happy), lift: 1, wings: true);
    k.bear(const Offset(114, 96), 1.45, _lead(Mood.smile));
    _funnyOverlay(k, c);
  }

  // ───── 발표 무대 ─────
  void _stage(Kit k, Canvas c) {
    _floorRoom(c, const Color(0xFF6E4A7A), const Color(0xFFC48452));
    c.drawCircle(const Offset(80, 30), 38, Paint()..color = const Color(0x33FFF3C4));
    // 커튼
    for (final side in const [-1.0, 1.0]) {
      final x0 = side < 0 ? 0.0 : kSceneW;
      final p = Path()
        ..moveTo(x0, 0)
        ..lineTo(80 + side * 46, 0)
        ..quadraticBezierTo(80 + side * 54, 40, 80 + side * 60, 74)
        ..lineTo(x0, 74)
        ..close();
      k.path(p, const Color(0xFFD9485A), w: 0.6);
    }
    k.rrect(const Rect.fromLTWH(0, 0, kSceneW, 7), 0, const Color(0xFFB8364A), w: 0.4);
    k.rrect(const Rect.fromLTWH(46, 70, 68, 6), 1.4, const Color(0xFFE3B98A), w: 0.5);
    k.bear(const Offset(80, 74), 1.4, _lead(Mood.happy));
    // 관객 (뒷모습)
    k.bunny(const Offset(52, 104), 1.0, _side(Mood.smile));
    k.squirrel(const Offset(108, 104), 1.0, _side(Mood.smile));
    _funnyOverlay(k, c);
  }

  // ───── 놀이터 ─────
  void _playground(Kit k, Canvas c) {
    _meadowBg(k, c);
    // 그네
    k.line(const Offset(46, 40), const Offset(40, 90), const Color(0xFFE8705E), 1.4);
    k.line(const Offset(46, 40), const Offset(52, 90), const Color(0xFFE8705E), 1.4);
    k.line(const Offset(46, 40), const Offset(78, 40), const Color(0xFFE8705E), 1.6);
    k.line(const Offset(78, 40), const Offset(72, 90), const Color(0xFFE8705E), 1.4);
    k.line(const Offset(78, 40), const Offset(84, 90), const Color(0xFFE8705E), 1.4);
    k.line(const Offset(56, 40), const Offset(56, 76), kInk, 0.5);
    k.line(const Offset(68, 40), const Offset(68, 76), kInk, 0.5);
    k.rrect(const Rect.fromLTWH(54, 75, 16, 2.4), 0.8, const Color(0xFF9A6A43), w: 0.4);
    k.bunny(const Offset(62, 76), 1.05, _side(Mood.happy));
    // 미끄럼틀
    k.line(const Offset(98, 92), const Offset(98, 54), const Color(0xFF69C3F7), 1.4);
    k.line(const Offset(106, 92), const Offset(106, 54), const Color(0xFF69C3F7), 1.4);
    for (var y = 60.0; y < 92; y += 7) {
      k.line(Offset(98, y), Offset(106, y), const Color(0xFF69C3F7), 0.9);
    }
    k.path(Path()..moveTo(104, 54)..lineTo(110, 54)..quadraticBezierTo(124, 80, 134, 92)..lineTo(126, 92)..quadraticBezierTo(116, 78, 104, 58)..close(), const Color(0xFFFFD45E), w: 0.6);
    k.squirrel(const Offset(118, 98), 1.3, _lead(Mood.happy));
    _funnyOverlay(k, c);
  }

  // ───── 눈 오는 날 ─────
  void _snowDay(Kit k, Canvas c) {
    _sky(c, const Color(0xFFC9DAEE), const Color(0xFFF2F6FB));
    _hill(c, 64, 3, const Color(0xFFF7FAFF), phase: 0.6);
    _hill(c, 80, 2, Colors.white, phase: 2.4);
    for (var i = 0; i < 30; i++) {
      k.circle(Offset((i * 37) % 160.0, 6 + (i * 23) % 70.0), 0.9, Colors.white, ink: false);
    }
    // 눈사람
    k.circle(const Offset(60, 82), 12, Colors.white, w: 0.7);
    k.circle(const Offset(60, 64), 8, Colors.white, w: 0.7);
    k.circle(const Offset(57.2, 62.5), 0.9, kInk, ink: false);
    k.circle(const Offset(62.8, 62.5), 0.9, kInk, ink: false);
    k.path(Path()..moveTo(60, 65)..lineTo(65.5, 66)..lineTo(60, 67)..close(), const Color(0xFFFF9F43), w: 0.3);
    k.rrect(const Rect.fromLTWH(53, 54, 14, 3.4), 1, const Color(0xFFE8574A), w: 0.4);
    k.bear(const Offset(100, 96), 1.6, _lead(Mood.cheer));
    _funnyOverlay(k, c);
  }

  // ───── 씨앗 텃밭 ─────
  void _seedGarden(Kit k, Canvas c) {
    _meadowBg(k, c);
    k.rrect(const Rect.fromLTWH(60, 80, 50, 10), 3, const Color(0xFF9A6A43), w: 0.6);
    for (final x in const [66.0, 76.0, 86.0, 96.0, 104.0]) {
      k.line(Offset(x, 80), Offset(x, 74), const Color(0xFF3F8F44), 0.8);
      k.oval(Offset(x - 2, 73), 2.2, 1.2, const Color(0xFF8ED06B), rot: -0.4, w: 0.3);
      k.oval(Offset(x + 2, 73), 2.2, 1.2, const Color(0xFF8ED06B), rot: 0.4, w: 0.3);
    }
    // 해바라기
    k.line(const Offset(122, 90), const Offset(122, 50), const Color(0xFF3F8F44), 1.2);
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      k.oval(Offset(122 + math.cos(a) * 6, 46 + math.sin(a) * 6), 3, 1.6, const Color(0xFFFFD45E), rot: a, w: 0.3);
    }
    k.circle(const Offset(122, 46), 4, const Color(0xFF9A6A43), w: 0.4);
    k.squirrel(const Offset(44, 98), 1.3, _lead(Mood.happy));
    // 물뿌리개
    k.rrect(const Rect.fromLTWH(48, 60, 12, 9), 2, const Color(0xFF69C3F7), w: 0.5);
    k.line(const Offset(60, 62), const Offset(66, 58), const Color(0xFF69C3F7), 1.4);
    for (final p in const [Offset(68, 62), Offset(70, 66), Offset(67, 70)]) {
      k.circle(p, 0.8, const Color(0xFF9AD8FF), ink: false);
    }
    _funnyOverlay(k, c);
  }

  // ───── 책 읽는 구석 ─────
  void _bookCorner(Kit k, Canvas c) {
    _floorRoom(c, const Color(0xFFFFF1D9), const Color(0xFFD9A873));
    k.rrect(const Rect.fromLTWH(10, 14, 30, 60), 1.6, const Color(0xFFC48452), w: 0.6);
    const spines = [Color(0xFFFF8E80), Color(0xFF69C3F7), Color(0xFFFFD45E), Color(0xFF8ED06B), Color(0xFFB69CFF)];
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 5; i++) {
        k.rrect(Rect.fromLTWH(13 + i * 5.0, 18 + row * 19.0, 4, 14), 0.6, spines[(i + row) % 5], w: 0.3);
      }
    }
    k.oval(const Offset(92, 92), 48, 6, const Color(0xFFFFC2A8), w: 0.4);
    k.horong(const Offset(80, 92), 1.55, _side(Mood.happy), lift: 1);
    // 펼친 책
    k.path(Path()..moveTo(68, 66)..lineTo(80, 68)..lineTo(92, 66)..lineTo(92, 78)..lineTo(80, 80)..lineTo(68, 78)..close(), Colors.white, w: 0.6);
    k.line(const Offset(80, 68), const Offset(80, 80), kInk, 0.4);
    k.bunny(const Offset(52, 98), 1.3, _lead(Mood.curious));
    k.squirrel(const Offset(116, 98), 1.25, _side(Mood.curious), flip: true);
    _funnyOverlay(k, c);
  }

  // ───── 무너진 블록 탑 ─────
  void _towerFall(Kit k, Canvas c) {
    _floorRoom(c, const Color(0xFFEAF4FF), const Color(0xFFD9B48A));
    k.rrect(const Rect.fromLTWH(120, 14, 26, 26), 1.4, const Color(0xFFBFE3FF), w: 0.5);
    final solved = mood == Mood.smile || mood == Mood.happy || mood == Mood.cheer;
    if (solved) {
      // 함께 다시 쌓은 탑
      for (var i = 0; i < 4; i++) {
        k.letterBlock(Offset(80, 90 - i * 11.0), const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'][i], 0.9, const [Color(0xFFFF8E80), Color(0xFF69C3F7), Color(0xFFFFD45E), Color(0xFF8ED06B)][i]);
      }
    } else {
      for (final b in const [(Offset(70, 92), -0.3), (Offset(84, 94), 0.4), (Offset(94, 90), 0.9), (Offset(78, 82), 0.2)]) {
        k.letterBlock(b.$1, '', 0.85, const Color(0xFFFFB54D), rot: b.$2);
      }
    }
    k.bunny(const Offset(50, 98), 1.4, _lead(Mood.sad));
    k.bear(const Offset(114, 98), 1.4, solved ? Mood.smile : _side(Mood.confused));
    _funnyOverlay(k, c);
  }
}
