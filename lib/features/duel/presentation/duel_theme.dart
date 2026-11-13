import 'package:flutter/material.dart';

String duelInitial(String name) {
  final t = name.trim();
  if (t.isEmpty) return '?';
  return String.fromCharCode(t.runes.first);
}

/// 칠판형이 아닌 대전 대기·경기 팔레트.
abstract final class DuelTheme {
  static const bg = Color(0xFF12080C);
  static const panel = Color(0xFF1E1016);
  static const gold = Color(0xFFE8C547);
  static const crimson = Color(0xFFC62828);
  static const slotEmpty = Color(0xFF2A1820);
  static const ink = Color(0xFFF5E6C8);

  static BoxDecoration arenaBox({Color? border}) => BoxDecoration(
    color: panel,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: border ?? gold.withValues(alpha: 0.45),
      width: 1.4,
    ),
    boxShadow: [
      BoxShadow(
        color: crimson.withValues(alpha: 0.18),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ],
  );
}
