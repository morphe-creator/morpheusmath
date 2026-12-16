// Staged prototype: not added to application routes.
import 'dart:math';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

enum MathMockBand { low, mid, high }

typedef _Draw = ({String unitId, ElemProblem Function(Random, int) generate});

class MathMockPool {
  MathMockPool._(this._items);

  final Map<MathMockBand, Map<String, ElemProblem>> _items;

  /// Local, sampled availability (not an estimate of all possible variants).
  /// Low = first-cycle types; mid = real Lv2 or ordinary second-cycle
  /// application; high = registered Lv3+ only. No cross-band fallback.
  factory MathMockPool.sample({
    required Iterable<ElemUnit> units,
    required Set<String> unitIds,
    required Random random,
    int drawsPerSource = 24,
  }) {
    if (drawsPerSource < 1) {
      throw ArgumentError.value(drawsPerSource, 'drawsPerSource');
    }
    final sources = {for (final band in MathMockBand.values) band: <_Draw>[]};
    final seenUnits = <String>{};
    for (final unit in units) {
      if (!unitIds.contains(unit.id) || !seenUnits.add(unit.id)) continue;
      final stages = <String>{};
      for (final tree in unit.trees) {
        for (final stage in tree.stages) {
          if (stage.kind == ElemStageKind.applied ||
              stage.kind == ElemStageKind.finalAssessment ||
              !stages.add(stage.id)) {
            continue;
          }
          sources[MathMockBand.low]!.add((
            unitId: unit.id,
            generate: stage.gen,
          ));
        }
      }
      for (final stage in unit.applied.stages) {
        if (stage.kind != ElemStageKind.applied || !stages.add(stage.id)) {
          continue;
        }
        sources[MathMockBand.mid]!.add((unitId: unit.id, generate: stage.gen));
      }
      final ladder = ElemAdvancedRegistry.forUnit(unit.id);
      if (ladder == null) continue;
      for (var level = 2; level <= 6; level++) {
        final step = ladder.step(level);
        if (step == null) continue;
        final band = level == 2 ? MathMockBand.mid : MathMockBand.high;
        sources[band]!.add((
          unitId: unit.id,
          generate: (rng, index) => step.gen(rng, index).problem,
        ));
      }
    }

    final found = {
      for (final band in MathMockBand.values) band: <String, ElemProblem>{},
    };
    for (final band in MathMockBand.values) {
      // Rotate sources across units before trying the next seed/index.
      final byUnit = <String, List<_Draw>>{};
      for (final draw in sources[band]!) {
        byUnit.putIfAbsent(draw.unitId, () => []).add(draw);
      }
      final groups = byUnit.values.toList()..shuffle(random);
      for (final group in groups) {
        group.shuffle(random);
      }
      for (var sample = 0; sample < drawsPerSource; sample++) {
        for (var source = 0; groups.any((g) => source < g.length); source++) {
          for (final group in groups) {
            if (source >= group.length) continue;
            final item = group[source].generate(random, sample % 10);
            if (item.prompt.trim().isEmpty || item.answer.trim().isEmpty) {
              continue;
            }
            found[band]!.putIfAbsent(item.sessionKey, () => item);
          }
        }
      }
    }
    return MathMockPool._(found);
  }

  int available(MathMockBand band) => _items[band]!.length;

  /// A question can occur in several bands. Match requested slots to
  /// fingerprints, reassigning overlaps instead of taking them greedily.
  /// Returns null if there is no exact, globally unique set for these counts.
  List<ElemProblem>? pick(Map<MathMockBand, int> counts) {
    if (counts.values.any((count) => count < 0)) return null;
    final bands = MathMockBand.values.toList()
      ..sort((a, b) => available(a).compareTo(available(b)));
    if (bands.any((band) => (counts[band] ?? 0) > available(band))) return null;
    final slots = [
      for (final band in bands)
        for (var i = 0; i < (counts[band] ?? 0); i++) band,
    ];
    if (slots.isEmpty) return null;
    final owner = <String, int>{};
    bool claim(int index, Set<String> visited) {
      for (final stamp in _items[slots[index]]!.keys) {
        if (!visited.add(stamp)) continue;
        final previous = owner[stamp];
        if (previous == null || claim(previous, visited)) {
          owner[stamp] = index;
          return true;
        }
      }
      return false;
    }

    for (var i = 0; i < slots.length; i++) {
      if (!claim(i, <String>{})) return null;
    }
    return List.unmodifiable([
      for (final band in MathMockBand.values)
        for (final entry in owner.entries)
          if (slots[entry.value] == band) _items[band]![entry.key]!,
    ]);
  }
}

/// Reuses ElemPracticeScreen's typed widgets using an already planned set,
/// not ElemExamStage (which is fixed at 20). Supply a separate synthetic
/// tree/stage ID and opt out of ordinary lesson / crystal rewards at routing.
class MathMockStage extends ElemStage {
  MathMockStage._(
    String id,
    String title,
    List<ElemProblem> items,
    double seconds,
  ) : _items = items,
      super(
        id: id,
        kind: ElemStageKind.applied,
        title: title,
        seconds: seconds,
        typeId: id,
        gen: (_, index) => items[index % items.length],
        questionCount: items.length,
        passCorrect: (items.length * .9).ceil(),
      );

  factory MathMockStage({
    required String id,
    required List<ElemProblem> items,
    String title = '모의시험',
    required double secondsPerQuestion,
  }) {
    if (items.isEmpty ||
        items.map((item) => item.sessionKey).toSet().length != items.length) {
      throw ArgumentError('Expected a non-empty, unique exam set');
    }
    if (!secondsPerQuestion.isFinite || secondsPerQuestion <= 0) {
      throw ArgumentError.value(secondsPerQuestion, 'secondsPerQuestion');
    }
    return MathMockStage._(
      id,
      title,
      List.unmodifiable(items),
      secondsPerQuestion,
    );
  }

  final List<ElemProblem> _items;

  @override
  List<ElemProblem> buildSet(Random random, {int? count}) =>
      List.of(_items)..shuffle(random);
}
