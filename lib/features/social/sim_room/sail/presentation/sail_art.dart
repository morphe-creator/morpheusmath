/// 코드로 그린 그림: 국기·문장, 품목 아이콘, 항구 배경(그림이 없을 때), 호롱이, 배.
///
/// WebP 그림이 들어오면 [SailPortBackdrop]·[SailHorong]가 자동으로 그 그림을 써요.
/// 그림이 없으면 아래 벡터/그라데이션으로 대신 그려요.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/sail_types.dart';
import 'sail_theme.dart';

const String kSailAssetDir = 'assets/images/social_sim/sail';
String sailPortAsset(String portId) => '$kSailAssetDir/ports/$portId.webp';
String sailGoodAsset(String goodId) => '$kSailAssetDir/goods/$goodId.webp';
String sailShipAsset(String typeId) => '$kSailAssetDir/ships/$typeId.webp';
String sailCrewAsset(String roleId) => '$kSailAssetDir/crew/$roleId.webp';
const String kSailHorongAsset = '$kSailAssetDir/ui/horong.webp';

/// 선원·전문가를 역할별로 구분하는 원형 초상화.
/// 상급 인력은 금빛 테두리를 사용해 일반 승무원보다 위계가 분명하게 보여요.
class SailCrewPortrait extends StatelessWidget {
  const SailCrewPortrait(
    this.roleId, {
    super.key,
    this.size = 42,
    this.elite = false,
    this.semanticLabel,
  });

  final String roleId;
  final double size;
  final bool elite;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final border = elite ? SailColors.gold : SailColors.holo;
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(elite ? 2.5 : 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: border, width: elite ? 2 : 1.4),
          boxShadow: [
            BoxShadow(color: border.withValues(alpha: elite ? 0.5 : 0.28), blurRadius: elite ? 9 : 5),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            sailCrewAsset(roleId),
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.14),
            cacheWidth: (size * 4).round(),
            errorBuilder: (_, _, _) => ColoredBox(
              color: SailColors.glassDeep,
              child: Icon(Icons.person_rounded, color: border, size: size * 0.56),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 국기·문장 ─────────────────────────

class SailFlag extends StatelessWidget {
  const SailFlag(this.portId, {super.key, this.width = 42});
  final String portId;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '깃발',
      child: Container(
        width: width,
        height: width * 0.66,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white70, width: 1),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 4)],
        ),
        child: CustomPaint(painter: _FlagPainter(portId)),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  _FlagPainter(this.id);
  final String id;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    final p = Paint();
    void fill(Color col) => c.drawRect(r, p..color = col);
    final center = s.center(Offset.zero);
    switch (id) {
      case 'lisbon':
        fill(Colors.white);
        final shield = RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: s.width * 0.32, height: s.height * 0.6), Radius.circular(s.width * 0.08));
        c.drawRRect(shield, p..color = const Color(0xFFB0152A));
        c.drawRRect(shield.deflate(s.width * 0.03), p..color = Colors.white);
        for (final o in [Offset.zero, const Offset(-1, 0), const Offset(1, 0), const Offset(0, -1), const Offset(0, 1)]) {
          c.drawCircle(center + o * s.width * 0.07, s.width * 0.03, p..color = const Color(0xFF1B3F9A));
        }
      case 'london':
        fill(Colors.white);
        p.color = const Color(0xFFCE1126);
        c.drawRect(Rect.fromCenter(center: center, width: s.width, height: s.height * 0.2), p);
        c.drawRect(Rect.fromCenter(center: center, width: s.height * 0.2, height: s.height), p);
      case 'venice':
        fill(const Color(0xFFA3171E));
        p.color = const Color(0xFFF4C430);
        c.drawCircle(center, s.height * 0.22, p);
        final wing = Path()
          ..moveTo(center.dx - s.width * 0.05, center.dy)
          ..lineTo(center.dx - s.width * 0.3, center.dy - s.height * 0.28)
          ..lineTo(center.dx - s.width * 0.2, center.dy + s.height * 0.05)
          ..close()
          ..moveTo(center.dx + s.width * 0.05, center.dy)
          ..lineTo(center.dx + s.width * 0.3, center.dy - s.height * 0.28)
          ..lineTo(center.dx + s.width * 0.2, center.dy + s.height * 0.05)
          ..close();
        c.drawPath(wing, p);
      case 'alexandria':
        fill(const Color(0xFFE8B923));
        c.drawCircle(center, s.height * 0.28, p..color = Colors.white);
        c.drawCircle(center + Offset(s.height * 0.1, 0), s.height * 0.24, p..color = const Color(0xFFE8B923));
      case 'calicut':
        fill(const Color(0xFFC0392B));
        c.drawOval(Rect.fromCenter(center: center, width: s.width * 0.28, height: s.height * 0.5), p..color = Colors.white);
        c.drawOval(Rect.fromCenter(center: center, width: s.width * 0.12, height: s.height * 0.26), p..color = const Color(0xFFC0392B));
      case 'malacca':
        fill(const Color(0xFFF1C40F));
        p
          ..color = const Color(0xFF8E1B1B)
          ..strokeWidth = s.height * 0.1
          ..strokeCap = StrokeCap.round;
        c.drawLine(Offset(s.width * 0.25, s.height * 0.75), Offset(s.width * 0.75, s.height * 0.25), p);
      case 'nagasaki':
        fill(Colors.white);
        c.drawCircle(center, s.height * 0.28, p..color = const Color(0xFFBC002D));
      default: // 조선
        fill(Colors.white);
        final rr = Rect.fromCircle(center: center, radius: s.height * 0.28);
        c.drawArc(rr, math.pi, math.pi, true, p..color = const Color(0xFFCD2E3A));
        c.drawArc(rr, 0, math.pi, true, p..color = const Color(0xFF0047A0));
        c.drawCircle(center + Offset(-s.height * 0.14, 0), s.height * 0.14, p..color = const Color(0xFF0047A0));
        c.drawCircle(center + Offset(s.height * 0.14, 0), s.height * 0.14, p..color = const Color(0xFFCD2E3A));
    }
  }

  @override
  bool shouldRepaint(covariant _FlagPainter old) => old.id != id;
}

// ───────────────────────── 품목 아이콘 ─────────────────────────

IconData sailGoodIcon(String id) => switch (id) {
      'pepper' => Icons.grain_rounded,
      'clove' => Icons.spa_rounded,
      'silk' => Icons.waves_rounded,
      'porcelain' => Icons.local_drink_rounded,
      'tea' => Icons.emoji_food_beverage_rounded,
      'sugar' => Icons.cookie_rounded,
      'wool' => Icons.checkroom_rounded,
      'silver' => Icons.diamond_rounded,
      'timber' => Icons.forest_rounded,
      _ => Icons.eco_rounded,
    };

Color sailGoodColor(String id) => switch (id) {
      'pepper' => const Color(0xFF8D6E63),
      'clove' => const Color(0xFFD35400),
      'silk' => const Color(0xFFE91E63),
      'porcelain' => const Color(0xFF4FC3F7),
      'tea' => const Color(0xFF66BB6A),
      'sugar' => const Color(0xFFFFF59D),
      'wool' => const Color(0xFFB0BEC5),
      'silver' => const Color(0xFFE0E0E0),
      'timber' => const Color(0xFFA1887F),
      _ => const Color(0xFFFFB74D),
    };

/// 품목 아이콘: WebP가 있으면 그림, 없으면 색 원 + 머티리얼 아이콘으로 대신해요.
class SailGoodBadge extends StatelessWidget {
  const SailGoodBadge(this.goodId, {super.key, this.size = 30});
  final String goodId;
  final double size;

  Widget _fallback() {
    final c = sailGoodColor(goodId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [c.withValues(alpha: 0.55), c.withValues(alpha: 0.15)]),
        border: Border.all(color: c, width: 1.4),
      ),
      child: Icon(sailGoodIcon(goodId), size: size * 0.6, color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = sailGoodColor(goodId);
    return Container(
      key: ValueKey('sail-good-icon-$goodId'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: c.withValues(alpha: 0.9), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: Image.asset(
          sailGoodAsset(goodId),
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: 192,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      ),
    );
  }
}

// ───────────────────────── 호롱이 ─────────────────────────

class SailHorong extends StatelessWidget {
  const SailHorong({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '호롱이',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: SailColors.gold, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x88FFC857), blurRadius: 10)],
        ),
        child: ClipOval(
          child: Image.asset(
            kSailHorongAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => CustomPaint(painter: _OwlPainter()),
          ),
        ),
      ),
    );
  }
}

/// 그림이 없을 때 쓰는 호롱이(흰 부엉이 + 동그란 안경 + 남색 조끼).
class _OwlPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint();
    c.drawRect(Offset.zero & s, p..color = const Color(0xFFF3E7CF));
    final cx = s.width / 2;
    c.drawOval(Rect.fromCenter(center: Offset(cx, s.height * 0.95), width: s.width * 0.9, height: s.height * 0.6),
        p..color = const Color(0xFF1F3A5F));
    c.drawCircle(Offset(cx, s.height * 0.48), s.width * 0.34, p..color = Colors.white);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.035
      ..color = const Color(0xFF222222);
    for (final dx in [-0.14, 0.14]) {
      final o = Offset(cx + dx * s.width, s.height * 0.45);
      c.drawCircle(o, s.width * 0.11, ring);
      c.drawCircle(o, s.width * 0.05, p..color = const Color(0xFF3B2A1A));
    }
    final beak = Path()
      ..moveTo(cx - s.width * 0.04, s.height * 0.55)
      ..lineTo(cx + s.width * 0.04, s.height * 0.55)
      ..lineTo(cx, s.height * 0.63)
      ..close();
    c.drawPath(beak, p..color = const Color(0xFFE0A030));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ───────────────────────── 배 그림 ─────────────────────────

/// 배 아이콘: WebP가 있으면 그림, 없으면 코드로 그린 배.
class SailShipGlyph extends StatelessWidget {
  const SailShipGlyph({super.key, required this.typeId, this.size = 48});
  final String typeId;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.16),
          child: Image.asset(
            sailShipAsset(typeId),
            key: ValueKey('sail-ship-icon-$typeId'),
            fit: BoxFit.cover,
            cacheWidth: 256,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => Align(
              alignment: Alignment.center,
              child: SizedBox(width: size, height: size * 0.8, child: CustomPaint(painter: _ShipPainter(typeId))),
            ),
          ),
        ),
      );
}

class _ShipPainter extends CustomPainter {
  _ShipPainter(this.typeId);
  final String typeId;

  @override
  void paint(Canvas c, Size s) {
    final masts = switch (typeId) { 'sloop' => 1, 'caravel' => 2, 'carrack' => 3, _ => 4 };
    final p = Paint();
    final hull = Path()
      ..moveTo(s.width * 0.05, s.height * 0.68)
      ..lineTo(s.width * 0.95, s.height * 0.68)
      ..lineTo(s.width * 0.8, s.height * 0.92)
      ..lineTo(s.width * 0.18, s.height * 0.92)
      ..close();
    c.drawPath(hull, p..color = const Color(0xFF6D4C41));
    c.drawLine(Offset(s.width * 0.1, s.height * 0.74), Offset(s.width * 0.9, s.height * 0.74),
        Paint()
          ..color = SailColors.gold
          ..strokeWidth = 1.5);
    for (var i = 0; i < masts; i++) {
      final x = s.width * (0.2 + 0.6 * (masts == 1 ? 0.5 : i / (masts - 1)));
      final h = s.height * (i == masts ~/ 2 ? 0.62 : 0.5);
      c.drawLine(Offset(x, s.height * 0.68), Offset(x, s.height * 0.68 - h),
          Paint()
            ..color = const Color(0xFF4E342E)
            ..strokeWidth = 2);
      final sail = Path()
        ..moveTo(x - s.width * 0.1, s.height * 0.68 - h * 0.9)
        ..quadraticBezierTo(x + s.width * 0.02, s.height * 0.68 - h * 0.55, x - s.width * 0.1, s.height * 0.68 - h * 0.15)
        ..lineTo(x + s.width * 0.09, s.height * 0.68 - h * 0.15)
        ..quadraticBezierTo(x + s.width * 0.18, s.height * 0.68 - h * 0.55, x + s.width * 0.09, s.height * 0.68 - h * 0.9)
        ..close();
      c.drawPath(sail, p..color = const Color(0xFFFFF8E1));
    }
  }

  @override
  bool shouldRepaint(covariant _ShipPainter old) => old.typeId != typeId;
}

// ───────────────────────── 항구 배경 ─────────────────────────

/// 항구 풀스크린 배경: WebP가 있으면 그림, 없으면 계절색 하늘 + 움직이는 바다.
/// [weather]에 따라 비·안개·눈·모래바람 효과를 겹쳐요(엔진 상태 → 연출).
class SailPortBackdrop extends StatefulWidget {
  const SailPortBackdrop({super.key, required this.portId, required this.season, required this.weather});
  final String portId;
  final SailSeason season;
  final SailWeather weather;

  @override
  State<SailPortBackdrop> createState() => _SailPortBackdropState();
}

class _SailPortBackdropState extends State<SailPortBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(seconds: 6))
    ..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Widget _defaultHarbor() => Image.asset(
        sailPortAsset(widget.portId),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => AnimatedBuilder(
          animation: _anim,
          builder: (_, _) => CustomPaint(
            painter: _HarborPainter(widget.portId, widget.season, _anim.value),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        KeyedSubtree(
          key: ValueKey('sail-bg-${widget.portId}'),
          child: widget.portId == 'lisbon'
              ? Image.asset(
                  '$kSailAssetDir/ui/lisbon_harbor.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _defaultHarbor(),
                )
              : _defaultHarbor(),
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _anim,
            builder: (_, _) => CustomPaint(painter: _WeatherFxPainter(widget.weather, _anim.value)),
          ),
        ),
        // HUD 글씨가 잘 보이게 위·아래를 살짝 어둡게.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x00000000), Color(0x00000000), Color(0xAA000000)],
                stops: [0, 0.22, 0.7, 1],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HarborPainter extends CustomPainter {
  _HarborPainter(this.portId, this.season, this.t);
  final String portId;
  final SailSeason season;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final sky = switch (season) {
      SailSeason.spring => [const Color(0xFF7EC8F2), const Color(0xFFFCE8C8)],
      SailSeason.summer => [const Color(0xFF2E9BE6), const Color(0xFFBDE8FF)],
      SailSeason.autumn => [const Color(0xFFE59A5B), const Color(0xFFFDE1B8)],
      SailSeason.winter => [const Color(0xFF6C7A93), const Color(0xFFD8E2EE)],
    };
    final horizon = s.height * 0.58;
    c.drawRect(Rect.fromLTWH(0, 0, s.width, horizon),
        Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky).createShader(Rect.fromLTWH(0, 0, s.width, horizon)));
    // 도시 실루엣(항구마다 다른 탑 모양).
    final rnd = math.Random(portId.codeUnits.fold<int>(0, (a, b) => a * 31 + b) & 0xFFFF);
    final city = Paint()..color = const Color(0xFF3E4A5E).withValues(alpha: 0.85);
    var x = s.width * 0.35;
    while (x < s.width) {
      final w = s.width * (0.03 + rnd.nextDouble() * 0.05);
      final h = s.height * (0.05 + rnd.nextDouble() * 0.12);
      c.drawRect(Rect.fromLTWH(x, horizon - h, w, h), city);
      x += w * 0.9;
    }
    final tower = Path();
    final tx = s.width * 0.3;
    switch (portId) {
      case 'nagasaki' || 'busan':
        for (var i = 0; i < 4; i++) {
          final y = horizon - s.height * (0.06 + i * 0.07);
          tower.addPolygon([
            Offset(tx - s.width * (0.07 - i * 0.012), y),
            Offset(tx, y - s.height * 0.05),
            Offset(tx + s.width * (0.07 - i * 0.012), y),
          ], true);
          tower.addRect(Rect.fromLTWH(tx - s.width * 0.03, y, s.width * 0.06, s.height * 0.07));
        }
      case 'calicut' || 'malacca':
        tower.addPolygon([
          Offset(tx - s.width * 0.06, horizon),
          Offset(tx - s.width * 0.035, horizon - s.height * 0.3),
          Offset(tx + s.width * 0.035, horizon - s.height * 0.3),
          Offset(tx + s.width * 0.06, horizon),
        ], true);
      default:
        tower.addRect(Rect.fromLTWH(tx - s.width * 0.035, horizon - s.height * 0.32, s.width * 0.07, s.height * 0.32));
        tower.addPolygon([
          Offset(tx - s.width * 0.045, horizon - s.height * 0.32),
          Offset(tx, horizon - s.height * 0.42),
          Offset(tx + s.width * 0.045, horizon - s.height * 0.32),
        ], true);
    }
    c.drawPath(tower, Paint()..color = const Color(0xFFEDE3CF));
    // 바다 + 물결
    c.drawRect(Rect.fromLTWH(0, horizon, s.width, s.height - horizon),
        Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1D6FA3), Color(0xFF0B2E4A)]).createShader(Rect.fromLTWH(0, horizon, s.width, s.height - horizon)));
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var row = 0; row < 7; row++) {
      final y = horizon + 12 + row * (s.height - horizon) / 7;
      final path = Path()..moveTo(0, y);
      for (var px = 0.0; px <= s.width; px += 16) {
        path.lineTo(px, y + math.sin(px / 40 + t * math.pi * 2 + row) * (2 + row));
      }
      c.drawPath(path, wave);
    }
    // 갑판 난간(1인칭 느낌)
    final deck = Paint()..color = const Color(0xFF5D4037);
    c.drawRect(Rect.fromLTWH(0, s.height * 0.86, s.width, s.height * 0.14), deck);
    c.drawRect(Rect.fromLTWH(0, s.height * 0.84, s.width, s.height * 0.025), Paint()..color = const Color(0xFF8D6E63));
  }

  @override
  bool shouldRepaint(covariant _HarborPainter old) => old.t != t || old.portId != portId || old.season != season;
}

class _WeatherFxPainter extends CustomPainter {
  _WeatherFxPainter(this.w, this.t);
  final SailWeather w;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final rnd = math.Random(7);
    switch (w) {
      case SailWeather.storm || SailWeather.heavyRain:
        c.drawRect(Offset.zero & s, Paint()..color = const Color(0x55203040));
        final p = Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..strokeWidth = 1.3;
        for (var i = 0; i < 90; i++) {
          final x = rnd.nextDouble() * s.width;
          final y = (rnd.nextDouble() + t * 3) % 1.0 * s.height;
          c.drawLine(Offset(x, y), Offset(x - 6, y + 18), p);
        }
        if (w == SailWeather.storm && (t * 6) % 1.0 < 0.05) {
          c.drawRect(Offset.zero & s, Paint()..color = Colors.white.withValues(alpha: 0.25));
        }
      case SailWeather.fog:
        c.drawRect(Offset.zero & s, Paint()..color = Colors.white.withValues(alpha: 0.28));
      case SailWeather.snowstorm:
        final p = Paint()..color = Colors.white.withValues(alpha: 0.8);
        for (var i = 0; i < 80; i++) {
          final x = (rnd.nextDouble() * s.width + math.sin(t * 6.28 + i) * 10);
          final y = (rnd.nextDouble() + t) % 1.0 * s.height;
          c.drawCircle(Offset(x, y), 1.5 + rnd.nextDouble() * 2, p);
        }
      case SailWeather.sandstorm:
        c.drawRect(Offset.zero & s, Paint()..color = const Color(0x55D2A05A));
      case SailWeather.tailwind:
        final p = Paint()
          ..color = Colors.white.withValues(alpha: 0.25)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        for (var i = 0; i < 6; i++) {
          final y = s.height * (0.15 + i * 0.08);
          final x = (t + i * 0.17) % 1.0 * s.width;
          c.drawLine(Offset(x, y), Offset(x + 60, y), p);
        }
      case SailWeather.clear || SailWeather.headwind:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherFxPainter old) => old.t != t || old.w != w;
}
