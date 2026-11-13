import 'dart:math';

import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';

/// 한 판: 은행에서 [ComboWritingLevel.roundSize]개를 뽑는다.
/// 처음 보는 문항을 먼저 고르고, 나머지는 섞어서 채운다.
List<ComboWritingItem> sampleComboRound(
  ComboWritingLevel level, {
  Set<String> seenItemIds = const {},
  Random? random,
}) {
  final rng = random ?? Random();
  final fresh = level.items.where((i) => !seenItemIds.contains(i.id)).toList()
    ..shuffle(rng);
  final old = level.items.where((i) => seenItemIds.contains(i.id)).toList()
    ..shuffle(rng);
  final picked = [...fresh, ...old].take(level.roundSize).toList()
    ..shuffle(rng);
  return List.unmodifiable(picked);
}
