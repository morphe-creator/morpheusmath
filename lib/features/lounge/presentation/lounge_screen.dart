import 'package:flutter/material.dart';

/// 4층 휴게실. 게임·코인 로직은 아직 넣지 않고 자리만 둔다.
class LoungeScreen extends StatelessWidget {
  const LoungeScreen({super.key});

  static const _paper = Color(0xFFF4F0E6);
  static const _ink = Color(0xFF2F2A21);
  static const _soft = Color(0xFF665D4D);
  static const _bar = Color(0xFF4A2C12);
  static const _barInk = Color(0xFFFFF3C4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _bar,
        foregroundColor: _barInk,
        title: const Text('휴게실'),
      ),
      body: const Padding(
        padding: EdgeInsets.fromLTRB(28, 36, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '준비 중이에요.',
              key: ValueKey('lounge-coming-soon'),
              style: TextStyle(
                color: _ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 12),
            Text(
              '공부로 모은 코인으로 쉬는 자리는 다음에 열어요.',
              style: TextStyle(color: _soft, height: 1.5, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
