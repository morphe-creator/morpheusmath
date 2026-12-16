/// 시험 범위 생성기 (T-231, 2026-12-05): 여러 대단원 · 소단원을 묶어 한 시험지로, 난이도(쉬움 · 보통 · 어려움 · 섞어서)로 거른다.
///
/// - 범위: 대단원(=학습지 단원) 여러 개 + 단원마다 소단원([WorksheetUnitSpec.topics]) 일부만 고를 수 있다.
///   소단원 표시가 없는 공통 문항(O/X · 개념대화 등)은 그 대단원을 고르면 함께 들어간다.
/// - 난이도: 문항에 [WorksheetProblem.difficulty] 가 있으면 그것, 없으면 [difficultyOf] 로 추정한다
///   (개념 확인 · O/X = 쉬움, 실전 객관식 = 보통, 서술형 · 심화 · Lv3 이상 = 어려움).
/// - 섞어서: (단원 × 난이도) 묶음을 돌아가며 뽑아 고르게 나눈다.
/// 렌더러(Word · PDF)는 그대로 쓴다: 묶은 결과를 표준 단원 하나([WorksheetRange.spec])로 넘긴다.
library;

import '../model/problem_group.dart';
import '../model/worksheet_capacity.dart';
import '../model/worksheet_model.dart';

/// 시험지 난이도 선택 (섞어서 = 전체를 고르게)
enum WorksheetDifficultyMode {
  easy('쉬움'),
  normal('보통'),
  hard('어려움'),
  mixed('섞어서');

  const WorksheetDifficultyMode(this.label);
  final String label;

  WorksheetDifficulty? get only => switch (this) {
        WorksheetDifficultyMode.easy => WorksheetDifficulty.easy,
        WorksheetDifficultyMode.normal => WorksheetDifficulty.normal,
        WorksheetDifficultyMode.hard => WorksheetDifficulty.hard,
        WorksheetDifficultyMode.mixed => null,
      };

  bool accepts(WorksheetDifficulty d) => only == null || only == d;
}

final _hardRe = RegExp(r'심화|고난도|도전|킬러|최상|Lv\s*[3-9]');

/// 태그 없는 문항 · 공급원의 난이도 추정
WorksheetDifficulty guessDifficulty(WorksheetProblemKind kind, String label) {
  if (_hardRe.hasMatch(label)) return WorksheetDifficulty.hard;
  return switch (kind) {
    WorksheetProblemKind.conceptCheck => WorksheetDifficulty.easy,
    WorksheetProblemKind.practice => WorksheetDifficulty.normal,
    WorksheetProblemKind.essay => WorksheetDifficulty.hard,
  };
}

WorksheetDifficulty difficultyOf(WorksheetProblem p, [ProblemSource? s]) => p.difficulty ?? guessDifficulty(p.kind, '${s?.label ?? ''} ${p.sourceLabel}');

/// 고른 시험 범위
class WorksheetRangeSelection {
  WorksheetRangeSelection(this.units, {Map<String, Set<String>>? topics, this.mode = WorksheetDifficultyMode.mixed, Set<String>? noHardUnitIds})
      : topics = topics ?? const {},
        noHardUnitIds = noHardUnitIds ?? const {};

  /// 고른 대단원 (교과 순서)
  final List<WorksheetUnitSpec> units;

  /// 단원 id → 고른 소단원. 키가 없으면 그 단원 전체.
  final Map<String, Set<String>> topics;
  final WorksheetDifficultyMode mode;

  /// 학습 자유이용권이 없어 어려움(심화 · 서술형) 문항을 빼는 단원 id
  final Set<String> noHardUnitIds;

  /// 어려움 문항이 들어갈 수 있는 선택인지 (어려움 · 섞어서)
  bool get wantsHard => mode.accepts(WorksheetDifficulty.hard);

  WorksheetRangeSelection copyWith({Set<String>? noHardUnitIds}) =>
      WorksheetRangeSelection(units, topics: topics, mode: mode, noHardUnitIds: noHardUnitIds ?? this.noHardUnitIds);

  bool topicOn(WorksheetUnitSpec u, String? topic) {
    if (topic == null) return true;
    final s = topics[u.id];
    if (s == null || !u.topics.contains(topic)) return true;
    return s.contains(topic);
  }

  bool isPartial(WorksheetUnitSpec u) => topics.containsKey(u.id);
}

/// 범위 + 난이도로 묶은 결과. [spec] 은 기존 설정 시트 · 렌더러에 그대로 넘긴다.
class WorksheetRange {
  WorksheetRange._(this.selection, this.spec, this._buckets);

  final WorksheetRangeSelection selection;
  final WorksheetUnitSpec spec;

  /// (단원 순번, 난이도, 공급원)
  final List<(int, WorksheetDifficulty, ProblemSource)> _buckets;

  static WorksheetRange build(WorksheetRangeSelection sel) {
    final buckets = <(int, WorksheetDifficulty, ProblemSource)>[];
    final summary = <ConceptBlock>[];
    final explanation = <ConceptBlock>[];
    for (var ui = 0; ui < sel.units.length; ui++) {
      final u = sel.units[ui];
      summary.addAll(_conceptIn(sel, u, u.summary));
      explanation.addAll(_conceptIn(sel, u, u.explanation));
      for (final s in u.sources) {
        if (s.capacity <= 0) continue;
        if (s is FixedProblemSource) {
          final byDiff = <WorksheetDifficulty, List<WorksheetProblem>>{};
          for (final p in s.problems) {
            if (!sel.topicOn(u, p.topic ?? s.topic)) continue;
            final d = difficultyOf(p, s);
            if (!sel.mode.accepts(d)) continue;
            if (d == WorksheetDifficulty.hard && sel.noHardUnitIds.contains(u.id)) continue;
            (byDiff[d] ??= []).add(p);
          }
          for (final e in byDiff.entries) {
            buckets.add((ui, e.key, FixedProblemSource(kind: s.kind, label: '${u.badge} · ${s.label}', problems: e.value, topic: s.topic)));
          }
        } else {
          if (!sel.topicOn(u, s.topic)) continue;
          final d = s.difficulty ?? guessDifficulty(s.kind, s.label);
          if (!sel.mode.accepts(d)) continue;
          if (d == WorksheetDifficulty.hard && sel.noHardUnitIds.contains(u.id)) continue;
          buckets.add((ui, d, s));
        }
      }
    }
    final us = sel.units;
    final grades = <String>{for (final u in us) u.course.gradeLabel}.toList();
    final first = us.isEmpty ? null : us.first;
    final title = first == null ? '시험 범위' : (us.length == 1 ? first.title : '${first.title} 외 ${us.length - 1}개 단원');
    final spec = WorksheetUnitSpec(
      id: 'range:${[for (final u in us) u.id].join('+')}:${sel.mode.name}',
      badge: grades.isEmpty ? '시험' : grades.join('·'),
      title: '$title (${sel.mode.label})',
      subtitle: '시험 범위 · ${[for (final u in us) sel.isPartial(u) ? '${u.title}(${[for (final t in u.topics) if (sel.topics[u.id]!.contains(t)) t].join(', ')})' : u.title].join(' · ')} · 난이도 ${sel.mode.label}',
      course: first?.course ?? const WorksheetCourse(id: 'range', label: '시험 범위', gradeLabel: '', themeColor: 0xFF2563EB),
      summary: summary,
      explanation: explanation,
      sources: [for (final b in buckets) b.$3],
      notes: [for (final u in us) ...u.notes],
    );
    return WorksheetRange._(sel, spec, buckets);
  }

  /// 소단원을 일부만 골랐으면, 고르지 않은 소단원 제목 아래 개념 블록은 뺀다.
  static List<ConceptBlock> _conceptIn(WorksheetRangeSelection sel, WorksheetUnitSpec u, List<ConceptBlock> blocks) {
    if (!sel.isPartial(u) || u.topics.isEmpty) return blocks;
    final out = <ConceptBlock>[];
    String? cur;
    for (final b in blocks) {
      if (b is ConceptHeading) {
        String? hit;
        for (final t in u.topics) {
          if (b.text.contains(t)) {
            hit = t;
            break;
          }
        }
        if (hit != null) {
          cur = hit;
        } else if (b.level == 1) {
          cur = null;
        }
      }
      if (sel.topicOn(u, cur)) out.add(b);
    }
    return out;
  }

  WorksheetCapacity get capacity => WorksheetCapacity.of(spec);

  /// 설정 시트 첫 값: 섞어서면 유형(≈난이도)을 고르게, 아니면 기본 비율.
  Map<WorksheetProblemKind, int> initialCounts([int total = 10]) {
    final cap = capacity;
    final t = total.clamp(0, cap.maxTotal);
    if (selection.mode != WorksheetDifficultyMode.mixed) return cap.split(t);
    final out = {for (final k in WorksheetProblemKind.values) k: 0};
    var given = 0, moved = true;
    while (given < t && moved) {
      moved = false;
      for (final k in const [WorksheetProblemKind.conceptCheck, WorksheetProblemKind.practice, WorksheetProblemKind.essay]) {
        if (given < t && out[k]! < cap.maxFor(k)) {
          out[k] = out[k]! + 1;
          given++;
          moved = true;
        }
      }
    }
    return out;
  }

  /// 유형별 [counts] 만큼 뽑는다. (단원 × 난이도) 묶음을 돌아가며 하나씩 → 단원 · 난이도가 고르게 섞인다.
  List<WorksheetProblem> pick(Map<WorksheetProblemKind, int> counts, {int seed = 0}) => [for (final (p, _) in pickWithUnits(counts, seed: seed)) p];

  /// [pick] 과 같고, 문항마다 나온 대단원을 함께 돌려준다 (앱 모의시험 영역 분석용).
  List<(WorksheetProblem, WorksheetUnitSpec)> pickWithUnits(Map<WorksheetProblemKind, int> counts, {int seed = 0}) {
    final cap = capacity;
    final out = <(WorksheetProblem, WorksheetUnitSpec)>[];
    final seen = <String>{};
    var budget = WorksheetCapacity.hardCap;
    for (final kind in WorksheetProblemKind.values) {
      final want = (counts[kind] ?? 0).clamp(0, cap.maxFor(kind)).clamp(0, budget);
      if (want == 0) continue;
      // 같은 (단원, 난이도) 공급원은 한 묶음으로
      final groups = <String, List<ProblemSource>>{};
      for (final (ui, d, s) in _buckets) {
        if (s.kind == kind) (groups['$ui/${d.index}'] ??= []).add(s);
      }
      final keys = groups.keys.toList()
        ..sort((a, b) {
          // 단원 순 → 난이도 순. 아래에서 묶음을 하나씩 돌아가며 뽑아 단원 · 난이도가 고르게 섞인다.
          final pa = a.split('/'), pb = b.split('/');
          final c = int.parse(pa[0]).compareTo(int.parse(pb[0]));
          return c != 0 ? c : int.parse(pa[1]).compareTo(int.parse(pb[1]));
        });
      final iters = [for (var gi = 0; gi < keys.length; gi++) _GroupIter(groups[keys[gi]]!, seed + gi * 7919)];
      final unitOf = [for (final k in keys) selection.units[int.parse(k.split('/')[0])]];
      var got = 0;
      var progressed = true;
      while (got < want && progressed) {
        progressed = false;
        for (var gi = 0; gi < iters.length; gi++) {
          if (got >= want) break;
          final p = iters[gi].next(seed, seen);
          if (p != null) {
            final bundle = ProblemGroup.collect(p, groups[keys[gi]]!, examSeed: seed);
            if (got + bundle.length > want) {
              for (final x in bundle) {
                seen.add(x.dedupeKey);
              }
              progressed = true;
              continue;
            }
            for (final x in bundle) {
              seen.add(x.dedupeKey);
              out.add((x, unitOf[gi]));
            }
            got += bundle.length;
            progressed = true;
          }
        }
      }
      budget -= got;
    }
    return out;
  }
}

/// 한 묶음 안의 공급원들을 돌아가며 꺼낸다 (생성기는 seed 로 섞고 고정 풀도 seed 로 섞는다).
class _GroupIter {
  _GroupIter(this.srcs, int seed) : order = [for (var i = 0; i < srcs.length; i++) _perm(srcs[i].capacity, seed + i * 104729)], pos = List.filled(srcs.length, 0);
  final List<ProblemSource> srcs;
  final List<List<int>> order;
  final List<int> pos;
  int turn = 0;

  WorksheetProblem? next(int seed, Set<String> seen) {
    for (var tries = 0; tries < srcs.length; tries++) {
      final i = (turn + tries) % srcs.length;
      while (pos[i] < srcs[i].capacity) {
        final p = srcs[i].problemAt(order[i][pos[i]++], seed: seed);
        if (seen.add(p.dedupeKey)) {
          turn = i + 1;
          return p;
        }
      }
    }
    return null;
  }

  static List<int> _perm(int n, int seed) {
    final l = List<int>.generate(n, (i) => i);
    var s = (seed * 1103515245 + 12345) & 0x7fffffff;
    for (var i = n - 1; i > 0; i--) {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      final j = s % (i + 1);
      final t = l[i];
      l[i] = l[j];
      l[j] = t;
    }
    return l;
  }
}
