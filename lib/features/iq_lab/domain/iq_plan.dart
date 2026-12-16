import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';

/// 30문항 공통 진단 뒤 상급 문항을 적응형으로 붙이는 구성.
abstract final class IqSessionPlan {
  static const levels = 8;
  static const diagnosticLevels = 5;
  static const diagnosticItemsPerLevel = 6;
  static const diagnosticItemCount = 30;
  static const advancedItemCount = 16;
  static const challengeItemCount = 8;
  static const itemCount = diagnosticItemCount;
  static const itemsPerLevel = diagnosticItemsPerLevel;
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
    '6단계',
    '7단계',
    '8단계',
  ];

  static const levelHintsKo = <String>[
    '',
    '기초',
    '쉬움',
    '보통',
    '어려움',
    '매우 어려움',
    '상급',
    '최상급',
    '도전',
  ];

  static String levelTitle(int level) {
    final d = level < 1 ? 1 : (level > levels ? levels : level);
    return '${levelLabelsKo[d]} (${levelHintsKo[d]})';
  }

  /// 공통 진단 1~5단계의 유형 목록. 단계마다 6문항이다.
  static final composition = <List<String>>[
    [
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.numberRule.id,
      IqItemTypes.symmetry.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.oddOne.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.rotation.id,
      IqItemTypes.folding.id,
      IqItemTypes.symmetry.id,
    ],
    [
      IqItemTypes.matrix.id,
      IqItemTypes.series.id,
      IqItemTypes.analogy.id,
      IqItemTypes.rotation.id,
      IqItemTypes.numberRule.id,
      IqItemTypes.symmetry.id,
    ],
  ];

  /// 상급 단계는 편향을 줄이기 위해 여덟 유형을 같은 수로 출제한다.
  static final advancedComposition = <String>[
    for (var repeat = 0; repeat < 2; repeat++)
      for (final type in IqItemTypes.all) type.id,
  ];

  static final challengeComposition = <String>[
    for (final type in IqItemTypes.all) type.id,
  ];

  /// 첫 30문항 성적과 후반 12문항 성적으로 최초 상급 단계를 정한다.
  static int routeLevel({required int correct, required int hardTailCorrect}) {
    if (correct >= 27 && hardTailCorrect >= 8) return 8;
    if (correct >= 23 && hardTailCorrect >= 6) return 7;
    if (correct >= 18) return 6;
    return 0;
  }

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
