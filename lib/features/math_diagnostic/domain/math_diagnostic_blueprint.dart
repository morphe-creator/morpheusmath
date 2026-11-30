import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';

/// 빠른 20 / 표준 30 / 정밀 40. 학년별 기본값만 다를 뿐 설정에서 고를 수 있다.
enum MathDiagnosticLength {
  quick(20),
  standard(30),
  precise(40);

  const MathDiagnosticLength(this.questionCount);

  final int questionCount;

  static MathDiagnosticLength suggestedFor(MathDiagnosticTarget target) {
    return switch (target) {
      MathDiagnosticTarget.m1 => MathDiagnosticLength.quick,
      MathDiagnosticTarget.m2 ||
      MathDiagnosticTarget.m3 =>
        MathDiagnosticLength.standard,
      MathDiagnosticTarget.h1 ||
      MathDiagnosticTarget.h2 ||
      MathDiagnosticTarget.h3 =>
        MathDiagnosticLength.precise,
    };
  }
}

class MathDiagnosticAssignment {
  const MathDiagnosticAssignment({
    required this.candidate,
    required this.speedBlock,
  });

  final MathDiagnosticCandidate candidate;
  final bool speedBlock;

  String get levelId => candidate.levelId;
  MathDiagnosticAxis get axis => candidate.axis;
}

class MathDiagnosticBlueprint {
  const MathDiagnosticBlueprint({
    required this.items,
    required this.requestedCount,
    required this.capped,
    required this.seed,
  });

  final List<MathDiagnosticAssignment> items;
  final int requestedCount;
  final bool capped;
  final int seed;

  int get questionCount => items.length;
}

/// 속도 블록을 맨 앞에 두고, 이해 문항은 축이 3연속 되지 않게 섞는다.
MathDiagnosticBlueprint buildDiagnosticBlueprint({
  required List<MathDiagnosticCandidate> candidates,
  required MathDiagnosticTarget target,
  int? questionCount,
  int? seed,
  Random? random,
  Set<CurriculumProgressTab>? high3Electives,
  bool immediateOnly = false,
  bool orderByGradeProgression = false,
}) {
  // seed만 있으면 Random(seed). random만 넘기면 그 생성기를 그대로 쓴다(시드를 위해 nextInt하지 않음).
  final resolvedSeed = seed ?? 1;
  final rng = random ?? Random(resolvedSeed);
  final requested = questionCount ??
      MathDiagnosticLength.suggestedFor(target).questionCount;
  final immediate = immediatePriorTabsFor(
    target,
    high3Electives: high3Electives,
  ).toSet();

  final unique = <String, MathDiagnosticCandidate>{};
  for (final c in candidates) {
    unique.putIfAbsent(c.levelId, () => c);
  }
  final pool = unique.values.toList();
  if (pool.isEmpty) {
    return MathDiagnosticBlueprint(
      items: const [],
      requestedCount: requested,
      capped: true,
      seed: resolvedSeed,
    );
  }
  if (orderByGradeProgression) {
    return _buildGradeProgressionBlueprint(
      pool: pool,
      requested: requested,
      seed: resolvedSeed,
      rng: rng,
    );
  }

  final speedWant = speedBlockCountFor(requested);
  final understandWant = max(0, requested - speedWant);

  // 이해 문항을 먼저 균등 배분한 뒤, 남은 단원에서 속도 블록을 뽑아
  // 계산형 축이 속도에 먼저 쓰여 이해 배분이 기울어지지 않게 한다. 화면 순서는 속도가 앞.
  final understandPicks = _pickUnderstanding(
    pool: pool,
    want: understandWant,
    alreadyUsed: <String>{},
    immediate: immediate,
    immediateOnly: immediateOnly,
    rng: rng,
  );
  final used = understandPicks.map((c) => c.levelId).toSet();
  var speedPicks = _pickSpeed(
    pool: pool.where((c) => !used.contains(c.levelId)).toList(),
    want: speedWant,
    immediate: immediate,
    immediateOnly: immediateOnly,
    rng: rng,
  );
  // 속도 후보가 이해 배분 뒤에 모자라면, 이미 나온 계산형 단원으로 채운다(같은 단원 2문항).
  if (speedPicks.length < speedWant) {
    final already = speedPicks.map((c) => c.levelId).toSet();
    speedPicks = [
      ...speedPicks,
      ..._pickSpeed(
        pool: pool
            .where((c) => c.speedEligible && !already.contains(c.levelId))
            .toList(),
        want: speedWant - speedPicks.length,
        immediate: immediate,
        immediateOnly: immediateOnly,
        rng: rng,
      ),
    ];
  }

  final speedItems = [
    for (final c in speedPicks)
      MathDiagnosticAssignment(candidate: c, speedBlock: true),
  ];
  final understandItems = [
    for (final c in understandPicks)
      MathDiagnosticAssignment(candidate: c, speedBlock: false),
  ];
  final interleaved = _interleaveAxes(understandItems, rng);
  final items = [...speedItems, ...interleaved];
  return MathDiagnosticBlueprint(
    items: items,
    requestedCount: requested,
    capped: items.length < requested,
    seed: resolvedSeed,
  );
}

List<MathDiagnosticCandidate> _pickSpeed({
  required List<MathDiagnosticCandidate> pool,
  required int want,
  required Set<CurriculumProgressTab> immediate,
  required bool immediateOnly,
  required Random rng,
}) {
  if (want <= 0) return const [];
  var speedPool = pool.where((c) => c.speedEligible).toList();
  if (immediateOnly) {
    speedPool = speedPool.where((c) => immediate.contains(c.tab)).toList();
  }
  final imm = speedPool.where((c) => immediate.contains(c.tab)).toList();
  final earlier = speedPool.where((c) => !immediate.contains(c.tab)).toList();
  final wantImm = immediateOnly ? want : (want * 0.7).round();
  final picked = <MathDiagnosticCandidate>[];
  void takeFrom(List<MathDiagnosticCandidate> source, int n) {
    final shuffled = [...source]..shuffle(rng);
    for (final c in shuffled) {
      if (picked.length >= n) break;
      if (picked.any((e) => e.levelId == c.levelId)) continue;
      picked.add(c);
    }
  }

  takeFrom(imm, min(wantImm, want));
  takeFrom(earlier, want);
  if (picked.length < want) takeFrom(speedPool, want);
  return picked.take(want).toList();
}

List<MathDiagnosticCandidate> _pickUnderstanding({
  required List<MathDiagnosticCandidate> pool,
  required int want,
  required Set<String> alreadyUsed,
  required Set<CurriculumProgressTab> immediate,
  required bool immediateOnly,
  required Random rng,
}) {
  if (want <= 0) return const [];
  var source = pool.toList();
  if (immediateOnly) {
    source = source.where((c) => immediate.contains(c.tab)).toList();
  }
  final byAxis = <MathDiagnosticAxis, List<MathDiagnosticCandidate>>{};
  for (final c in source) {
    byAxis.putIfAbsent(c.axis, () => []).add(c);
  }
  final axes = byAxis.keys.toList()..sort((a, b) => a.index.compareTo(b.index));
  if (axes.isEmpty) return const [];

  final quota = _evenQuota(want, {
    for (final axis in axes) axis: byAxis[axis]!.length,
  });

  final picked = <MathDiagnosticCandidate>[];
  final used = {...alreadyUsed};

  for (final axis in axes) {
    final need = quota[axis] ?? 0;
    if (need <= 0) continue;
    picked.addAll(
      _pickFromAxis(
        candidates: byAxis[axis]!,
        want: need,
        used: used,
        immediate: immediate,
        immediateOnly: immediateOnly,
        rng: rng,
      ),
    );
  }

  // 한 축 후보가 모자라면 남은 수를 다른 축에 재분배.
  var remain = want - picked.length;
  if (remain > 0) {
    final leftovers = source.where((c) => !used.contains(c.levelId)).toList()
      ..shuffle(rng);
    for (final c in leftovers) {
      if (remain <= 0) break;
      picked.add(c);
      used.add(c.levelId);
      remain -= 1;
    }
  }
  // 그래도 모자라면 이미 쓴 단원을 한 번 더(같은 단원 2문항).
  if (picked.length < want) {
    final extras = source.toList()..shuffle(rng);
    for (final c in extras) {
      if (picked.length >= want) break;
      picked.add(c);
    }
  }
  return picked.take(want).toList();
}

Map<MathDiagnosticAxis, int> _evenQuota(
  int want,
  Map<MathDiagnosticAxis, int> capacity,
) {
  final axes = capacity.keys.toList()
    ..sort((a, b) {
      final c = capacity[b]!.compareTo(capacity[a]!);
      if (c != 0) return c;
      return a.index.compareTo(b.index);
    });
  final quota = {for (final a in axes) a: 0};
  var left = want;
  var changed = true;
  while (left > 0 && changed) {
    changed = false;
    final active = [
      for (final a in axes)
        if (quota[a]! < capacity[a]!) a,
    ];
    if (active.isEmpty) break;
    for (final a in active) {
      if (left <= 0) break;
      quota[a] = quota[a]! + 1;
      left -= 1;
      changed = true;
    }
  }
  return quota;
}

List<MathDiagnosticCandidate> _pickFromAxis({
  required List<MathDiagnosticCandidate> candidates,
  required int want,
  required Set<String> used,
  required Set<CurriculumProgressTab> immediate,
  required bool immediateOnly,
  required Random rng,
}) {
  var pool = candidates.where((c) => !used.contains(c.levelId)).toList();
  if (immediateOnly) {
    pool = pool.where((c) => immediate.contains(c.tab)).toList();
  }
  final imm = pool.where((c) => immediate.contains(c.tab)).toList();
  final earlier = pool.where((c) => !immediate.contains(c.tab)).toList();
  // D1-C: 직전 학년 50%, 그 이전 50%. immediateOnly면 전부 직전.
  final wantImm = immediateOnly ? want : (want / 2).ceil();

  final picked = <MathDiagnosticCandidate>[];
  picked.addAll(
    _roundRobinLanes(
      candidates: imm,
      want: min(wantImm, want),
      rng: rng,
    ),
  );
  final remain = want - picked.length;
  if (remain > 0) {
    picked.addAll(_roundRobinLanes(candidates: earlier, want: remain, rng: rng));
  }
  if (picked.length < want) {
    final rest = pool.where((c) => !picked.contains(c)).toList()..shuffle(rng);
    picked.addAll(rest.take(want - picked.length));
  }
  for (final c in picked) {
    used.add(c.levelId);
  }
  return picked.take(want).toList();
}

/// 행을 섞은 뒤 한 바퀴씩 돌며 1단원씩. 난이도 목표는 기초:표준:응용 = 1:2:1.
List<MathDiagnosticCandidate> _roundRobinLanes({
  required List<MathDiagnosticCandidate> candidates,
  required int want,
  required Random rng,
}) {
  if (candidates.isEmpty || want <= 0) return const [];
  final byLane = <String, List<MathDiagnosticCandidate>>{};
  for (final c in candidates) {
    byLane.putIfAbsent('${c.tab.name}::${c.laneTitle}', () => []).add(c);
  }
  for (final list in byLane.values) {
    list.shuffle(rng);
    list.sort((a, b) => a.difficulty.compareTo(b.difficulty));
  }
  final laneKeys = byLane.keys.toList()..shuffle(rng);
  final targetMix = _difficultyTargets(want);
  final got = <int, int>{1: 0, 2: 0, 3: 0};
  final picked = <MathDiagnosticCandidate>[];
  var guard = 0;
  while (picked.length < want && guard < want * 8) {
    guard += 1;
    var added = false;
    for (final key in laneKeys) {
      if (picked.length >= want) break;
      final lane = byLane[key]!;
      if (lane.isEmpty) continue;
      final prefer = _preferredDifficulty(got, targetMix);
      var idx = lane.indexWhere((c) => c.difficulty == prefer);
      if (idx < 0) idx = 0;
      final chosen = lane.removeAt(idx);
      picked.add(chosen);
      got[chosen.difficulty] = (got[chosen.difficulty] ?? 0) + 1;
      added = true;
    }
    if (!added) break;
  }
  return picked;
}

Map<int, int> _difficultyTargets(int want) {
  // 1:2:1 에 가깝게.
  final base = want ~/ 4;
  var r = want - base * 4;
  final t = {1: base, 2: base * 2, 3: base};
  // 나머지는 표준(2)부터.
  final order = [2, 1, 3];
  var i = 0;
  while (r > 0) {
    t[order[i % 3]] = t[order[i % 3]]! + 1;
    r -= 1;
    i += 1;
  }
  return t;
}

int _preferredDifficulty(Map<int, int> got, Map<int, int> target) {
  var best = 2;
  var bestNeed = -999;
  for (final d in [1, 2, 3]) {
    final need = (target[d] ?? 0) - (got[d] ?? 0);
    if (need > bestNeed) {
      bestNeed = need;
      best = d;
    }
  }
  return best;
}

List<MathDiagnosticAssignment> _interleaveAxes(
  List<MathDiagnosticAssignment> items,
  Random rng,
) {
  if (items.length <= 2) return items;
  final byAxis = <MathDiagnosticAxis, List<MathDiagnosticAssignment>>{};
  for (final item in items) {
    byAxis.putIfAbsent(item.axis, () => []).add(item);
  }
  for (final list in byAxis.values) {
    list.shuffle(rng);
  }
  final keys = byAxis.keys.toList()..shuffle(rng);
  final out = <MathDiagnosticAssignment>[];
  var guard = 0;
  while (out.length < items.length && guard < items.length * 6) {
    guard += 1;
    var added = false;
    for (final key in keys) {
      final list = byAxis[key]!;
      if (list.isEmpty) continue;
      if (out.length >= 2 &&
          out[out.length - 1].axis == key &&
          out[out.length - 2].axis == key) {
        continue;
      }
      out.add(list.removeAt(0));
      added = true;
    }
    if (!added) {
      for (final key in keys) {
        if (byAxis[key]!.isNotEmpty) {
          out.add(byAxis[key]!.removeAt(0));
          added = true;
          break;
        }
      }
    }
    if (!added) break;
  }
  return out;
}

MathDiagnosticBlueprint _buildGradeProgressionBlueprint({
  required List<MathDiagnosticCandidate> pool,
  required int requested,
  required int seed,
  required Random rng,
}) {
  final byTab = <CurriculumProgressTab, List<MathDiagnosticCandidate>>{};
  for (final candidate in pool) {
    byTab.putIfAbsent(candidate.tab, () => []).add(candidate);
  }
  final tabs = byTab.keys.toList()..sort((a, b) => a.index.compareTo(b.index));
  if (tabs.isEmpty) {
    return MathDiagnosticBlueprint(
      items: const [],
      requestedCount: requested,
      capped: true,
      seed: seed,
    );
  }

  final capacity = {for (final tab in tabs) tab: byTab[tab]!.length};
  final quota = _evenQuotaForTabs(requested, capacity);
  final picked = <MathDiagnosticCandidate>[];
  final used = <String>{};
  for (final tab in tabs) {
    final want = quota[tab] ?? 0;
    if (want <= 0) continue;
    final chosen = _roundRobinLanes(
      candidates: byTab[tab]!,
      want: want,
      rng: rng,
    );
    for (final c in chosen) {
      if (!used.add(c.levelId)) continue;
      picked.add(c);
    }
  }
  if (picked.length < requested) {
    final leftovers = pool.where((c) => !used.contains(c.levelId)).toList()
      ..sort(_compareCandidateGrade);
    for (final c in leftovers) {
      if (picked.length >= requested) break;
      picked.add(c);
      used.add(c.levelId);
    }
  }

  picked.sort(_compareCandidateGrade);
  final items = <MathDiagnosticAssignment>[];
  var speedLeft = speedBlockCountFor(requested);
  for (final c in picked.take(requested)) {
    final asSpeed = speedLeft > 0 && c.speedEligible;
    if (asSpeed) speedLeft -= 1;
    items.add(MathDiagnosticAssignment(candidate: c, speedBlock: asSpeed));
  }

  // 속도 문항은 앞쪽 학년 묶음 맨 앞에만 두고, 학년 순서는 유지한다.
  final grouped = <CurriculumProgressTab, List<MathDiagnosticAssignment>>{};
  for (final item in items) {
    grouped.putIfAbsent(item.candidate.tab, () => []).add(item);
  }
  final ordered = <MathDiagnosticAssignment>[];
  for (final tab in tabs) {
    final group = grouped[tab];
    if (group == null || group.isEmpty) continue;
    final speed = group.where((e) => e.speedBlock).toList();
    final rest = group.where((e) => !e.speedBlock).toList();
    ordered.addAll([...speed, ...rest]);
  }

  return MathDiagnosticBlueprint(
    items: ordered,
    requestedCount: requested,
    capped: ordered.length < requested,
    seed: seed,
  );
}

int _compareCandidateGrade(MathDiagnosticCandidate a, MathDiagnosticCandidate b) {
  final tab = a.tab.index.compareTo(b.tab.index);
  if (tab != 0) return tab;
  final lane = a.laneTitle.compareTo(b.laneTitle);
  if (lane != 0) return lane;
  final diff = a.difficulty.compareTo(b.difficulty);
  if (diff != 0) return diff;
  return a.levelId.compareTo(b.levelId);
}

Map<CurriculumProgressTab, int> _evenQuotaForTabs(
  int want,
  Map<CurriculumProgressTab, int> capacity,
) {
  final tabs = capacity.keys.toList()..sort((a, b) => a.index.compareTo(b.index));
  final quota = {for (final tab in tabs) tab: 0};
  var left = want;
  var changed = true;
  while (left > 0 && changed) {
    changed = false;
    final active = [
      for (final tab in tabs)
        if (quota[tab]! < capacity[tab]!) tab,
    ];
    if (active.isEmpty) break;
    for (final tab in active) {
      if (left <= 0) break;
      quota[tab] = quota[tab]! + 1;
      left -= 1;
      changed = true;
    }
  }
  return quota;
}