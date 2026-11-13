import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

void main() {
  List<SciencePredictItem> allMiddlePractice() {
    final items = <SciencePredictItem>[];
    for (final zone in HistoryForest.zones) {
      if (!zone.id.startsWith('h2-')) continue;
      for (final level in zone.levels) {
        if (!level.id.endsWith('-P')) continue;
        items.addAll(HistoryPractice.forLevelId(level.id));
      }
    }
    return items;
  }

  test('중등 연습 정답 자리는 문항마다 섞이되 다시 열면 같다', () {
    final items = allMiddlePractice();
    expect(items.length, greaterThanOrEqualTo(700));
    final counts = List<int>.filled(4, 0);
    for (final zone in HistoryForest.zones) {
      if (!zone.id.startsWith('h2-')) continue;
      for (final level in zone.levels) {
        if (!level.id.endsWith('-P')) continue;
        final topic = HistoryForest.topicIdOf(level.id);
        final shown = HistoryPractice.forTopic(topic);
        final again = HistoryPractice.forTopic(topic);
        expect(
          shown.map((e) => e.choices.join('|')),
          again.map((e) => e.choices.join('|')),
          reason: topic,
        );
        for (final item in shown) {
          expect(item.correctIndex, inInclusiveRange(0, 3), reason: item.id);
          counts[item.correctIndex] += 1;
        }
      }
    }
    final total = counts.reduce((a, b) => a + b);
    for (var i = 0; i < 4; i++) {
      expect(
        counts[i] / total,
        greaterThan(0.12),
        reason: '자리 ${i + 1}에 ${counts[i]}/$total',
      );
    }
  });

  test('중등 연습에서 긴 설명 정답만 두드러지지 않는다', () {
    final traps = <String>[];
    for (final item in allMiddlePractice()) {
      final lens = [for (final c in item.choices) c.length];
      final correct = lens[item.correctIndex];
      final others = [
        for (var i = 0; i < lens.length; i++)
          if (i != item.correctIndex) lens[i],
      ];
      final maxOther = others.reduce((a, b) => a > b ? a : b);
      final shortOthers = others.where((n) => n <= 14).length;
      final sentence = RegExp(r'(다|이다|했다|였다|된다|하였다)$').hasMatch(
        item.choices[item.correctIndex].trim(),
      );
      if (correct >= maxOther + 8 && (sentence || shortOthers >= 2)) {
        traps.add(
          '${item.id} ${item.choices[item.correctIndex]} / ${item.choices}',
        );
      }
    }
    expect(traps, isEmpty, reason: traps.take(20).join('\n'));
  });
}
