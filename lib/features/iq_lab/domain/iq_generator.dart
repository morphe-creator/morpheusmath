import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';

/// 시드와 난이도로 한 문항을 만든다. 같은 시드는 같은 문항이다.
abstract class IqGenerator {
  IqItemType get type;

  IqItem generate({required int seed, required int difficulty});
}

/// 난이도는 1..5. 범위를 벗어나면 잘라 둔다.
int clampIqDifficulty(int difficulty) {
  if (difficulty < 1) return 1;
  if (difficulty > 5) return 5;
  return difficulty;
}

/// 단계 안에서 상대 난도를 0..19로 붙인다.
int iqComplexity(int difficulty, int variant) {
  final d = clampIqDifficulty(difficulty);
  final v = variant < 0 ? 0 : (variant > 19 ? 19 : variant);
  return (d - 1) * 20 + v;
}
