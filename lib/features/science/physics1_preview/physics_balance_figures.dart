import 'dart:math' as math;
import 'package:flutter/material.dart';

const balanceFigureLabels = <String, String>{
  'sign-plain': '가운데 받침을 둔 간판. 두 끝에 각각 아래 방향의 8 N이 작용한다.',
  'sign-predict': '간판 받침 기준 왼쪽 0.20 m, 오른쪽 0.40 m에 각각 아래 방향 8 N.',
  'door-1': '문을 위에서 본 그림. 경첩은 왼쪽, 손잡이는 오른쪽. 손잡이에 문짝과 수직으로 수평 힘을 가한다.',
  'door-2': '문을 위에서 본 그림. 힘 화살표를 앞뒤로 연장한 파란 점선이 힘의 작용선이다.',
  'door-3': '문을 위에서 본 그림. 경첩에서 두 작용선까지의 직각 거리는 0.10 m와 0.50 m. 두 힘은 10 N.',
  'line-zero': '가운데 기준점을 통과하는 아래 방향 힘의 작용선. 수직 거리는 0.',
  'balance-1': '가운데 받침 기준 왼쪽 0.30 m에 아래로 6 N, 오른쪽 0.20 m에 아래로 9 N.',
  'balance-2': '가운데 받침에서 위로 15 N, 왼쪽 0.30 m에 아래로 6 N, 오른쪽 0.20 m에 아래로 9 N.',
  'repair': '가운데 받침 기준 왼쪽 0.20 m에 아래로 12 N, 오른쪽 미지의 거리에 아래로 8 N.',
  'tip-1': '바닥 위 전시대 옆모습. 오른쪽 밑모서리가 기준점, 무게선은 그 안쪽 0.20 m.',
  'tip-2':
      '오른쪽 모서리 기준. 수평으로 미는 힘은 35 N이며 가하는 높이는 0.30 m 또는 0.40 m. 무게 60 N 작용선은 모서리 안쪽 0.20 m.',
  'foot': '전시대 무게의 작용선 세 위치. 지지 영역 안, 오른쪽 모서리 경계, 모서리 바깥을 비교한다.',
  'foot-exam': '① 작용선이 기준점 왼쪽, ② 작용선이 기준점을 지남, ③ 작용선이 기준점 오른쪽에 있다.',
  'R2-FORCE':
      '가운데 표시점은 기준점이고 받침이 아니다. 각 막대 끝은 기준점에서 0.30 m 떨어져 있다. A 왼쪽 끝 아래로 10 N, 오른쪽 끝 위로 10 N. B는 두 끝 모두 아래로 10 N.',
  'recap': '정리 그림. 기준점에서 작용선까지 수직 거리를 읽은 후, 힘의 합과 돌림힘의 합을 따로 점검한다.',
};

class BalanceFigure extends StatelessWidget {
  const BalanceFigure(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: balanceFigureLabels[id]!,
    child: CustomPaint(
      key: ValueKey('balance-figure-$id'),
      size: const Size(360, 194),
      painter: _BalancePainter(id),
    ),
  );
}

class _BalancePainter extends CustomPainter {
  const _BalancePainter(this.id);
  final String id;
  static const _ink = Color(0xFF283C4A);
  static const _force = Color(0xFF146286);
  static const _pivot = Color(0xFF8A4B16);
  static const _guide = Color(0xFF49686D);

  @override
  void paint(Canvas c, Size size) {
    final scale = math.min(size.width / 360, size.height / 194);
    if (scale <= 0) return;
    c.save();
    c.translate(
      (size.width - 360 * scale) / 2,
      (size.height - 194 * scale) / 2,
    );
    c.scale(scale);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 360, 194),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFFFFFAEF),
    );
    void label(String text, double x, double y, [Color color = _ink]) {
      final p = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(c, Offset(x, y));
      p.dispose();
    }

    void line(Offset a, Offset b, Color color, [double width = 2]) =>
        c.drawLine(
          a,
          b,
          Paint()
            ..color = color
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        );
    void dash(Offset a, Offset b, [Color color = _guide]) {
      final delta = b - a;
      final len = delta.distance;
      if (len == 0) return;
      for (double j = 0; j < len; j += 10)
        line(
          a + delta * (j / len),
          a + delta * (math.min(j + 5, len) / len),
          color,
        );
    }

    void arrow(Offset a, Offset b, [Color color = _force]) {
      line(a, b, color, 3);
      final v = (b - a) / (b - a).distance, n = Offset(-v.dy, v.dx);
      line(b, b - v * 9 + n * 4, color, 3);
      line(b, b - v * 9 - n * 4, color, 3);
    }

    void dot(Offset low) => c.drawCircle(low, 5, Paint()..color = _pivot);
    void support(double x, double y) {
      dot(Offset(x, y));
      final tri = Path()
        ..moveTo(x, y + 3)
        ..lineTo(x - 13, y + 21)
        ..lineTo(x + 13, y + 21)
        ..close();
      c.drawPath(tri, Paint()..color = _pivot);
    }

    void bar(double y, {double left = 40, double right = 320}) =>
        line(Offset(left, y), Offset(right, y), _ink, 7);

    if (id.startsWith('door')) {
      bar(100, left: 66, right: 296);
      dot(const Offset(70, 100));
      label('경첩', 50, 121, _pivot);
      c.drawCircle(const Offset(275, 100), 4, Paint()..color = _ink);
      arrow(const Offset(275, 150), const Offset(275, 102));
      label('10 N', 284, 132, _force);
      if (id != 'door-1') {
        dash(const Offset(275, 32), const Offset(275, 156), _force);
        label('힘의 작용선', 186, 22, _force);
      }
      if (id == 'door-3') {
        dash(const Offset(111, 40), const Offset(111, 154), _force);
        arrow(const Offset(111, 142), const Offset(111, 102));
        label('10 N', 113, 119, _force);
        dash(const Offset(70, 58), const Offset(70, 98));
        dash(const Offset(70, 58), const Offset(275, 58));
        dash(const Offset(70, 80), const Offset(111, 80));
        line(const Offset(265, 58), const Offset(265, 68), _guide);
        line(const Offset(265, 68), const Offset(275, 68), _guide);
        label('0.50 m', 159, 36);
        line(const Offset(102, 80), const Offset(102, 89), _guide);
        line(const Offset(102, 89), const Offset(111, 89), _guide);
        label('0.10 m', 38, 59);
      }
      label('문을 위에서 본 모습', 106, 168);
    } else if (id == 'R2-FORCE') {
      for (var i = 0; i < 2; i++) {
        final y = 62.0 + i * 79;
        bar(y, left: 74, right: 303);
        dot(Offset(188, y));
        label(i == 0 ? 'A' : 'B', 27, y - 10);
        arrow(Offset(74, y - 32), Offset(74, y - 5));
        if (i == 0) {
          arrow(Offset(303, y + 34), Offset(303, y + 4));
          label('10 N', 305, y + 10, _force);
        } else {
          arrow(Offset(303, y - 32), Offset(303, y - 5));
          label('10 N', 305, y - 36, _force);
        }
        label('10 N', 19, y - 36, _force);
        label('0.30 m', 104, y + 8);
        label('0.30 m', 217, y + 8);
      }
      label('● 기준점 (받침 아님)', 104, 171, _pivot);
    } else if (id == 'foot' || id == 'foot-exam') {
      for (var i = 0; i < 3; i++) {
        final x = 27.0 + i * 109;
        line(Offset(x, 125), Offset(x + 75, 125), _ink, 6);
        dot(Offset(x + 75, 125));
        final at = x + [46, 75, 91][i];
        dash(Offset(at, 35), Offset(at, 139), _force);
        arrow(Offset(at, 51), Offset(at, 110));
        label(
          id == 'foot-exam' ? ['①', '②', '③'][i] : ['안쪽', '경계', '바깥쪽'][i],
          x + 20,
          148,
        );
      }
      label('무게의 작용선을 오른쪽 모서리와 비교', 55, 16);
    } else if (id.startsWith('tip')) {
      c.drawRect(
        const Rect.fromLTWH(96, 42, 143, 103),
        Paint()..color = const Color(0xFFE6EAE3),
      );
      c.drawRect(
        const Rect.fromLTWH(96, 42, 143, 103),
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      line(const Offset(64, 145), const Offset(277, 145), _ink, 4);
      dot(const Offset(239, 145));
      label('오른쪽 모서리', 233, 153, _pivot);
      dash(const Offset(159, 47), const Offset(159, 145), _force);
      arrow(const Offset(159, 75), const Offset(159, 127));
      label('60 N', 165, 79, _force);
      dash(const Offset(159, 135), const Offset(238, 135));
      label('0.20 m', 168, 114);
      if (id == 'tip-2') {
        arrow(const Offset(20, 96), const Offset(95, 96));
        arrow(const Offset(20, 69), const Offset(95, 69));
        label('높음 0.40 m', 11, 43, _force);
        label('낮음 0.30 m', 11, 105, _force);
        label('두 경우 모두 35 N', 117, 17);
      }
    } else if (id == 'recap') {
      label('① 작용선까지 직각 거리', 24, 17);
      label('② 힘 × 직각 거리 + 회전 방향', 24, 44);
      label('③ 두 가지 합을 따로 확인', 24, 71);
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(17, 104, 156, 61),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFFDCEFE7),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(184, 104, 158, 61),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFFE1ECFA),
      );
      label('알짜힘 = 0 ?', 45, 117);
      label('알짜돌림힘 = 0 ?', 205, 117);
      label('이동 조건', 53, 140);
      label('회전 조건', 230, 140);
      label('처음 정지 + 두 조건 충족 → 정지 유지', 45, 171);
    } else {
      bar(104);
      support(180, 104);
      label('가운데 받침', 145, 138, _pivot);
      if (id == 'line-zero') {
        dash(const Offset(180, 25), const Offset(180, 104), _force);
        arrow(const Offset(180, 40), const Offset(180, 98));
        label('힘의 작용선', 193, 39, _force);
        label('수직 거리 = 0', 195, 67);
      } else {
        final isSign = id.startsWith('sign'), isRepair = id == 'repair';
        final left = isSign || isRepair ? 118.0 : 84.0;
        final right = isSign ? 306.0 : (isRepair ? 276.0 : 243.0);
        arrow(Offset(left, 43), Offset(left, 98));
        arrow(Offset(right, 43), Offset(right, 98));
        label(
          isSign ? '8 N' : (isRepair ? '12 N' : '6 N'),
          left - 17,
          20,
          _force,
        );
        label(isSign || isRepair ? '8 N' : '9 N', right - 17, 20, _force);
        if (id != 'sign-plain') {
          label(isSign || isRepair ? '0.20 m' : '0.30 m', left - 22, 116);
          label(
            isRepair ? '? m' : (isSign ? '0.40 m' : '0.20 m'),
            right - 23,
            116,
          );
        }
        if (id == 'balance-2') {
          arrow(const Offset(180, 103), const Offset(180, 52), _pivot);
          label('15 N', 163, 29, _pivot);
        }
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _BalancePainter other) => id != other.id;
}

class BalanceRecapScreen extends StatelessWidget {
  const BalanceRecapScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('평형과 돌림힘 · 안전 카드')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 360 / 194,
                    child: BalanceFigure('recap'),
                  ),
                  SizedBox(height: 14),
                  ListTile(
                    title: Text('같은 힘이어도 더 멀리 작용하면'),
                    subtitle: Text('기준점에서 힘의 작용선까지의 수직 거리가 더 큰 쪽의 돌림힘이 커요.'),
                  ),
                  ListTile(
                    title: Text('회전이 균형이어도'),
                    subtitle: Text('알짜힘이 0인지 따로 확인해요. 받침의 힘도 빠뜨리지 않아요.'),
                  ),
                  ListTile(
                    title: Text('전시대를 낮게 밀면'),
                    subtitle: Text('같은 힘에서 넘어뜨리는 돌림힘이 작아져요.'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
