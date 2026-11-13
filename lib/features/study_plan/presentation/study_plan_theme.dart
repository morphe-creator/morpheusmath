import 'package:flutter/material.dart';

/// 우주 테마. 은설·흑설 말풍선은 쓰지 않는다.
abstract final class StudyPlanTheme {
  static const bgTop = Color(0xFF07101F);
  static const bgBottom = Color(0xFF12203A);
  static const card = Color(0xCC152238);
  static const accent = Color(0xFF7DD3FC);
  static const gold = Color(0xFFD4A574);
  static const text = Color(0xFFF6EED4);
  static const muted = Color(0xFFB8C4D6);
  static const danger = Color(0xFFF9A8A8);

  static const background = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [bgTop, bgBottom],
    ),
  );

  static BoxDecoration cardBox({Color? border}) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: border ?? gold.withValues(alpha: 0.7), width: 1.2),
  );
}