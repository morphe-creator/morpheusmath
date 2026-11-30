import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';

/// 40문항 구성. 5단계 × 단계당 8문항.
abstract final class IqSessionPlan {
  static const levels = 5;
  static const itemsPerLevel = 8;
  static const itemCount = 40;
  static const passThreshold = 4;
  static const minBankPerBucket = 30;

  /// 켤 수 있는 시간 제한(초). 기본 세션에서는 쓰지 않는다.
  static const optionalTimeLimitSeconds = 25 * 60;

  static const levelLabelsKo = <String>[
    '',
    '1단계',
    '2단계',
    '3단계',
    '4단계',
    '5단계',
  ];

  static const levelHintsKo = <String>[
    '',
    '기초',
    '쉬움',
    '보통',
    '어려움',
    '매우 어려움',
  ];

  static String levelTitle(int level) {
    final d = level < 1 ? 1 : (level > 5 ? 5 : level);
    return '${levelLabelsKo[d]} (${levelHintsKo[d]})';
  }

  /// 단계별 유형 목록. 제시 순서가 아니라 구성만 나타낸다.
  static final composition = <List<String>>[
    [
      IqItemTypes.matrix.id,
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
      IqItemTypes.numberRule.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.rotation.id,
      IqItemTypes.numberRule.id,
      IqItemTypes.symmetry.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
      IqItemTypes.symmetry.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
      IqItemTypes.numberRule.id,
      IqItemTypes.symmetry.id,
    ],
  ];

  static Map<String, int> typeTotals() {
    final out = <String, int>{};
    for (final row in composition) {
      for (final id in row) {
        out[id] = (out[id] ?? 0) + 1;
      }
    }
    return out;
  }
}
