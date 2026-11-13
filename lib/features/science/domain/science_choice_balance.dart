import 'dart:math';

import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 보기 길이·정답 위치 검사 도구. 문장을 억지로 늘이거나 줄이기 위한 것이 아니라,
/// 풀을 쓸 때 길이가 한쪽으로 쏠렸는지 보는 용도다.
///
/// 길이는 문자열 길이(공백 포함)이며, 기존 `science_choice_bias_test`와 같은 방식이다.
class ScienceChoiceBalance {
  ScienceChoiceBalance._();

  /// 목표: 정답이 단독 최장 보기인 문항 비율(비교 가능한 문항 기준) 0.3 이내.
  static const double targetLongestRatio = 0.3;

  /// 정답이 가장 긴 오답보다 이 글자 수 이상 긴 문항 비율의 상한.
  static const int bigGapChars = 8;
  static const double targetBigGapRatio = 0.1;

  /// 기존 4지선다 호환용 기준.
  static const double positionLow = 0.22;
  static const double positionHigh = 0.28;

  /// n지선다에서 정답 위치가 고르게 나오는지 보는 허용 범위.
  static double positionLowFor(int choiceCount) => 0.8 / choiceCount;
  static double positionHighFor(int choiceCount) => 1.2 / choiceCount;

  static int _maxLength(Iterable<String> texts) =>
      texts.map((t) => t.length).reduce(max);

  /// 정답이 유일한 최장 보기인가.
  static bool isCorrectUniquelyLongest(SciencePredictItem item) {
    final longest = _maxLength(item.choices);
    final holders = [
      for (var i = 0; i < item.choices.length; i++)
        if (item.choices[i].length == longest) i,
    ];
    return holders.length == 1 && holders.single == item.correctIndex;
  }

  /// 단독 최장 보기가 있는 문항인가(동률이면 비교 불가).
  static bool hasUniqueLongest(SciencePredictItem item) {
    final longest = _maxLength(item.choices);
    return item.choices.where((c) => c.length == longest).length == 1;
  }

  /// 정답 길이 − 가장 긴 오답 길이. 음수면 정답이 더 짧다.
  static int gapToLongestWrong(SciencePredictItem item) {
    final wrongs = [
      for (var i = 0; i < item.choices.length; i++)
        if (i != item.correctIndex) item.choices[i].length,
    ];
    return item.choices[item.correctIndex].length - wrongs.reduce(max);
  }

  static ScienceLengthStats measure(Iterable<SciencePredictItem> items) {
    var total = 0;
    var comparable = 0;
    var correctLongest = 0;
    var bigGap = 0;
    for (final item in items) {
      total++;
      if (hasUniqueLongest(item)) comparable++;
      if (isCorrectUniquelyLongest(item)) {
        correctLongest++;
        if (gapToLongestWrong(item) >= bigGapChars) bigGap++;
      }
    }
    return ScienceLengthStats(
      total: total,
      comparable: comparable,
      correctLongest: correctLongest,
      bigGap: bigGap,
    );
  }

  /// 같은 슬롯에서 시드만 바꿔 [draws]번 출제해 본다.
  static List<SciencePredictItem> simulate(
    ScienceItemSource source, {
    int draws = 4000,
    int seed = 20261003,
  }) {
    return [
      for (var i = 0; i < draws; i++)
        source
            .materialize(ScienceItemSlots.randomFor(seed + i, source.slotId))
            .item,
    ];
  }

  /// n지선다 문항의 위치별 정답 비율.
  static List<double> positionShares(
    Iterable<SciencePredictItem> items,
    int choiceCount,
  ) {
    final counts = List<int>.filled(choiceCount, 0);
    var total = 0;
    for (final item in items) {
      counts[item.correctIndex]++;
      total++;
    }
    return [for (final c in counts) total == 0 ? 0.0 : c / total];
  }

  /// 풀 작성자용 보고. 후보 길이, 정답 후보별 최장 비율, 위치 분포를 한눈에 본다.
  static ScienceChoicePoolReport analyzePool(
    ScienceChoicePool pool, {
    int draws = 4000,
    int seed = 20261003,
  }) {
    final byCorrect = <String, List<int>>{};
    final items = <SciencePredictItem>[];
    for (var i = 0; i < draws; i++) {
      final m = pool.materialize(
        ScienceItemSlots.randomFor(seed + i, pool.slotId),
      );
      items.add(m.item);
      final correctText = m.item.choices[m.item.correctIndex];
      final id = pool.corrects.firstWhere((c) => c.text == correctText).id;
      final stat = byCorrect.putIfAbsent(id, () => [0, 0]);
      stat[0]++;
      if (isCorrectUniquelyLongest(m.item)) stat[1]++;
    }
    return ScienceChoicePoolReport(
      slotId: pool.slotId,
      draws: draws,
      stats: measure(items),
      positionShares: positionShares(items, pool.choiceCount),
      longestRatioByCorrect: {
        for (final e in byCorrect.entries) e.key: e.value[1] / e.value[0],
      },
      correctLengths: {for (final c in pool.corrects) c.id: c.text.length},
      wrongLengths: {for (final w in pool.wrongs) w.id: w.text.length},
    );
  }
}

class ScienceLengthStats {
  const ScienceLengthStats({
    required this.total,
    required this.comparable,
    required this.correctLongest,
    required this.bigGap,
  });

  final int total;
  final int comparable;
  final int correctLongest;
  final int bigGap;

  /// 단독 최장 보기가 있는 문항 중 정답이 그것인 비율(기존 편향 테스트와 같은 기준).
  double get longestRatio => comparable == 0 ? 0 : correctLongest / comparable;

  /// 전체 문항 중 정답이 단독 최장인 비율.
  double get longestRatioOfAll => total == 0 ? 0 : correctLongest / total;

  /// 전체 문항 중 정답이 가장 긴 오답보다 8자 이상 긴 비율.
  double get bigGapRatioOfAll => total == 0 ? 0 : bigGap / total;
}

class ScienceChoicePoolReport {
  const ScienceChoicePoolReport({
    required this.slotId,
    required this.draws,
    required this.stats,
    required this.positionShares,
    required this.longestRatioByCorrect,
    required this.correctLengths,
    required this.wrongLengths,
  });

  final String slotId;
  final int draws;
  final ScienceLengthStats stats;
  final List<double> positionShares;
  final Map<String, double> longestRatioByCorrect;
  final Map<String, int> correctLengths;
  final Map<String, int> wrongLengths;

  bool get meetsLongestTarget =>
      stats.longestRatio <= ScienceChoiceBalance.targetLongestRatio;

  String toText() {
    String pct(double v) => '${(v * 100).toStringAsFixed(1)}%';
    final b = StringBuffer()
      ..writeln('[$slotId] 출제 $draws회 시뮬레이션')
      ..writeln(
        '  정답이 단독 최장: ${stats.correctLongest}/${stats.comparable}'
        ' = ${pct(stats.longestRatio)} (목표 ${pct(ScienceChoiceBalance.targetLongestRatio)} 이내,'
        ' 전체 대비 ${pct(stats.longestRatioOfAll)})',
      )
      ..writeln(
        '  8자 이상 더 긴 정답: ${pct(stats.bigGapRatioOfAll)}'
        ' (목표 ${pct(ScienceChoiceBalance.targetBigGapRatio)} 이하)',
      )
      ..writeln(
        '  정답 위치 비율: ${[for (final s in positionShares) pct(s)].join(' / ')}',
      )
      ..writeln('  정답 후보 길이: $correctLengths')
      ..writeln('  오답 후보 길이: $wrongLengths')
      ..writeln(
        '  정답 후보별 최장 비율: '
        '${{for (final e in longestRatioByCorrect.entries) e.key: pct(e.value)}}',
      );
    final wrongMax = wrongLengths.values.isEmpty
        ? 0
        : wrongLengths.values.reduce(max);
    for (final e in correctLengths.entries) {
      if (e.value > wrongMax) {
        b.writeln(
          '  주의: 정답 후보 ${e.key}(${e.value}자)가 오답 후보 중 가장 긴 것($wrongMax자)보다 길다.'
          ' 문장을 줄이기보다 오답 후보를 같은 수준으로 구체적으로 쓴다.',
        );
      }
    }
    return b.toString();
  }
}
