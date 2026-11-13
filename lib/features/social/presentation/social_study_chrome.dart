import 'package:flutter/material.dart';

/// 통합사회2 화면 색. 자료와 사회를 읽는 종이·인장 톤이다.
abstract final class SocialStudyChrome {
  static const paper = Color(0xFFF6F1E7);
  static const paperCard = Color(0xFFFFFBF4);
  static const paperDeep = Color(0xFFE7DCC8);
  static const ink = Color(0xFF2A241C);
  static const inkSoft = Color(0xFF6E6254);
  static const line = Color(0xFFD4C4A8);
  static const seal = Color(0xFF1F4E5F);

  static const rights = Color(0xFF1E4D8C);
  static const justice = Color(0xFF8C3A2F);
  static const market = Color(0xFF8A6A2F);
  static const peace = Color(0xFF1F6F62);
  static const future = Color(0xFF2F6B3A);

  static String gradeLetter(int stars) => switch (stars.clamp(0, 3)) {
    3 => 'S',
    2 => 'A',
    1 => 'B',
    _ => 'C',
  };

  static IconData areaIcon(String areaId) => switch (areaId) {
    'INT1-A1' => Icons.hub_outlined,
    'INT1-A2' => Icons.favorite_border,
    'INT1-A3' => Icons.landscape_outlined,
    'INT1-A4' => Icons.diversity_3_outlined,
    'INT1-A5' => Icons.location_city_outlined,
    'INT2-A1' => Icons.account_balance_outlined,
    'INT2-A2' => Icons.groups_outlined,
    'INT2-A3' => Icons.payments_outlined,
    'INT2-A4' => Icons.public_outlined,
    'INT2-A5' => Icons.park_outlined,
    _ => Icons.menu_book_outlined,
  };
}

class SocialLessonChargeNotice extends StatelessWidget {
  const SocialLessonChargeNotice({super.key, required this.cost});

  final int cost;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('social-entry-notice'),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0A106)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          '3단원부터는 하늘별 $cost개가 차감됩니다.',
          style: const TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}

