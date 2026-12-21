import 'dart:math';

import 'package:morpheusmath/features/iq_lab/data/generators/iq_generators.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_curated_items.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_supplemental_items.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_generator.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_appear.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';

abstract final class IqGeneratorCatalog {
  static List<IqGenerator> get generators => iqAllGenerators;

  static IqGenerator byTypeId(String id) => iqGeneratorByTypeId(id);

  static List<IqItem> buildSessionItems({
    required int seed,
    int difficulty = 2,
    int itemCount = IqSessionPlan.itemCount,
  }) {
    final _ = (difficulty, itemCount);
    return IqItemBank.buildSessionItems(seed: seed);
  }

  static IqSession startSession(IqSessionArgs args) {
    return IqItemBank.startSession(args);
  }
}

abstract final class IqItemBank {
  static const targetPerBucket = 36;
  static const advancedTargetPerBucket = 40;

  static void resetCache() => _cache = null;

  static Map<String, List<IqItem>>? _cache;

  static String bucketKey(String typeId, int level) => '$typeId-$level';

  static Map<String, List<IqItem>> load() {
    if (_cache != null) return _cache!;
    final map = <String, List<IqItem>>{};
    for (final type in IqItemTypes.all) {
      for (var level = 1; level <= IqSessionPlan.levels; level++) {
        map[bucketKey(type.id, level)] = _fillBucket(type.id, level);
      }
    }
    _cache = map;
    return map;
  }

  static List<IqItem> itemsFor(String typeId, int level) {
    return List<IqItem>.from(load()[bucketKey(typeId, level)] ?? const []);
  }

  static int count(String typeId, int level) => itemsFor(typeId, level).length;

  static Map<String, int> countsTable() {
    final out = <String, int>{};
    for (final type in IqItemTypes.all) {
      for (var level = 1; level <= IqSessionPlan.levels; level++) {
        out[bucketKey(type.id, level)] = count(type.id, level);
      }
    }
    return out;
  }

  static int curatedCount(String typeId, int level) {
    return itemsFor(
      typeId,
      level,
    ).where((e) => e.id.startsWith('curated-')).length;
  }

  static Map<String, Map<String, int>> sourceCounts() {
    final out = <String, Map<String, int>>{};
    for (final type in IqItemTypes.all) {
      var curated = 0;
      var generated = 0;
      for (var level = 1; level <= IqSessionPlan.levels; level++) {
        curated += curatedCount(type.id, level);
        generated += count(type.id, level) - curatedCount(type.id, level);
      }
      out[type.id] = {
        'curated': curated,
        'generated': generated,
        'total': curated + generated,
      };
    }
    return out;
  }

  static List<IqItem> _fillBucket(String typeId, int level) {
    final seen = <String>{};
    final items = <IqItem>[];
    void tryAdd(IqItem item) {
      if (item.typeId != typeId || item.difficulty != level) return;
      if (item.choices.length != 4) return;
      if (item.answerIndex < 0 || item.answerIndex >= item.choices.length) {
        return;
      }
      if (iqHasDuplicateChoices(item)) return;
      if (seen.add(item.puzzleKey)) items.add(item);
    }

    for (final item in IqCuratedItems.forBucket(typeId, level)) {
      tryAdd(item);
    }
    final gen = iqGeneratorByTypeId(typeId);
    var seed = 1;
    var attempts = 0;
    final target = level >= 6 ? advancedTargetPerBucket : targetPerBucket;
    while (items.length < target && attempts < 4000) {
      tryAdd(gen.generate(seed: seed, difficulty: level));
      seed++;
      attempts++;
    }
    // Add these distinct families on top of the existing reservoir.
    for (final item in IqSupplementalItems.forBucket(typeId, level)) {
      tryAdd(item);
    }
    return items;
  }

  static List<IqItem> buildSessionItems({required int seed}) {
    final rng = Random(seed);
    final bank = load();
    final used = <String>{};
    final items = <IqItem>[];
    for (var level = 1; level <= IqSessionPlan.diagnosticLevels; level++) {
      final picked = <IqItem>[];
      for (final typeId in IqSessionPlan.composition[level - 1]) {
        final bucket = [
          ...(bank[bucketKey(typeId, level)] ?? const <IqItem>[]),
        ];
        _shuffle(bucket, rng);
        IqItem? chosen;
        for (final item in bucket) {
          if (!used.contains(item.puzzleKey)) {
            used.add(item.puzzleKey);
            chosen = item;
            break;
          }
        }
        if (chosen == null) {
          throw StateError('문항 은행이 모자랍니다: $typeId $level');
        }
        picked.add(chosen);
      }
      picked.sort((a, b) => a.complexity.compareTo(b.complexity));
      final midpoint = picked.length ~/ 2;
      final easy = picked.sublist(0, midpoint);
      final hard = picked.sublist(midpoint);
      _shuffle(easy, rng);
      _shuffle(hard, rng);
      items.addAll([...easy, ...hard]);
    }
    return _balanceAnswers(items, rng);
  }

  static List<IqItem> _buildLevelItems({
    required int seed,
    required int level,
    required List<String> composition,
    required Set<String> used,
  }) {
    final rng = Random(seed);
    final bank = load();
    final picked = <IqItem>[];
    for (final typeId in composition) {
      final bucket = [...(bank[bucketKey(typeId, level)] ?? const <IqItem>[])];
      _shuffle(bucket, rng);
      IqItem? chosen;
      for (final item in bucket) {
        if (!used.contains(item.puzzleKey)) {
          chosen = item;
          break;
        }
      }
      if (chosen == null) {
        throw StateError('상급 문항 은행이 모자랍니다: $typeId $level');
      }
      used.add(chosen.puzzleKey);
      picked.add(chosen);
    }
    return _balanceAnswers(picked, rng);
  }

  /// 방금 푼 문항이 한 단계의 끝이면 다음 적응형 묶음을 붙인다.
  /// 더 붙일 문항이 없으면 false를 반환한다.
  static bool extendAdaptiveSession(IqSession session) {
    if (session.length == IqSessionPlan.diagnosticItemCount) {
      final level = IqSessionPlan.routeLevel(
        correct: session.diagnosticCorrect,
        hardTailCorrect: session.diagnosticHardTailCorrect,
      );
      session.routedLevel = level;
      if (level == 0) return false;
      final used = session.items.map((item) => item.puzzleKey).toSet();
      session.appendItems(
        _buildLevelItems(
          seed: session.id.hashCode ^ (level * 7919),
          level: level,
          composition: IqSessionPlan.advancedComposition,
          used: used,
        ),
      );
      return true;
    }

    final advancedEnd =
        IqSessionPlan.diagnosticItemCount + IqSessionPlan.advancedItemCount;
    if (session.length == advancedEnd &&
        session.routedLevel > 0 &&
        session.routedLevel < IqSessionPlan.levels &&
        session.advancedCorrect >= 12 &&
        !session.challengeAdded) {
      final used = session.items.map((item) => item.puzzleKey).toSet();
      final nextLevel = session.routedLevel + 1;
      session.appendItems(
        _buildLevelItems(
          seed: session.id.hashCode ^ (nextLevel * 104729),
          level: nextLevel,
          composition: IqSessionPlan.challengeComposition,
          used: used,
        ),
      );
      session.challengeAdded = true;
      return true;
    }
    return false;
  }

  static IqSession startSession(IqSessionArgs args) {
    return IqSession(
      id: 'iq-${args.seed}',
      items: buildSessionItems(seed: args.seed),
      startedAt: DateTime.now(),
      timeLimitSeconds: args.timeLimitSeconds,
    );
  }

  static void _shuffle<T>(List<T> list, Random rng) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }

  /// 정답 자리를 보기 ①②가 40~60%(여기서는 정확히 절반)가 되게 나누고, 네 칸이 고르게 되게 한다.
  static List<IqItem> _balanceAnswers(List<IqItem> items, Random rng) {
    final targets = List<int>.generate(items.length, (i) => i % 4);
    _shuffle(targets, rng);
    return [
      for (var i = 0; i < items.length; i++) items[i].withAnswerAt(targets[i]),
    ];
  }
}
