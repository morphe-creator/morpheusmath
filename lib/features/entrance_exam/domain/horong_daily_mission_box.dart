import 'package:morpheusmath/features/entrance_exam/domain/entrance_daily_missions.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 미션함에 넣는 단원 한 줄. 트리에서 모은 ID만 넣고, 없는 ID는 고르지 않는다.
class HorongMissionUnit {
  const HorongMissionUnit({
    required this.levelId,
    required this.titleKo,
    this.subject = EntranceSubject.math,
  });

  final String levelId;
  final String titleKo;
  final EntranceSubject subject;
}

/// 오늘 미션함의 한 칸(봉투).
enum HorongMissionKind {
  arithmetic,
  vocab,
  nonfiction,
  recommended,
  science,
  social,
  english,
}

extension HorongMissionKindKo on HorongMissionKind {
  String get id => name;

  String get labelKo => switch (this) {
    HorongMissionKind.arithmetic => '오늘의 연산',
    HorongMissionKind.vocab => '어휘 훈련',
    HorongMissionKind.nonfiction => '비문학 독해',
    HorongMissionKind.recommended => '성적표 추천',
    HorongMissionKind.science => '오늘의 과학',
    HorongMissionKind.social => '오늘의 사회',
    HorongMissionKind.english => '오늘의 영어',
  };

  String get defaultSubtitleKo => switch (this) {
    HorongMissionKind.arithmetic => '10문제',
    HorongMissionKind.vocab => '학년별 5문제',
    HorongMissionKind.nonfiction => '학년별 5문제',
    HorongMissionKind.recommended => '성적표 약한 단원 5문제',
    HorongMissionKind.science || HorongMissionKind.social || HorongMissionKind.english => '개정 학습소 5문제',
  };

  bool get isKorean =>
      this == HorongMissionKind.vocab || this == HorongMissionKind.nonfiction;
}

/// 로비 문패와 같은 봉투 색. 수학 주황, 국어 청록, 추천 금색.
abstract final class HorongMissionColors {
  static const arithmetic = 0xFFC9752A;
  static const vocab = 0xFF2A8A86;
  static const nonfiction = 0xFF1F6E6B;
  static const recommended = 0xFFD9A520;
}

int horongMissionColorOf(HorongMissionKind kind) => switch (kind) {
  HorongMissionKind.arithmetic => HorongMissionColors.arithmetic,
  HorongMissionKind.vocab => HorongMissionColors.vocab,
  HorongMissionKind.nonfiction => HorongMissionColors.nonfiction,
  HorongMissionKind.recommended => HorongMissionColors.recommended,
  HorongMissionKind.science => 0xFF355D83,
  HorongMissionKind.social => 0xFF64528B,
  HorongMissionKind.english => 0xFF456B9A,
};

/// 기기 날짜(연·월·일)로 돌리는 시드. 같은 날·같은 풀이면 같은 단원이 나온다.
int horongDailyMissionSeed(DateTime day) =>
    day.year * 10000 + day.month * 100 + day.day;

String horongMissionDateKey(DateTime day) {
  final m = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '${day.year}-$m-$d';
}

bool horongSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class HorongDailyMissionSlot {
  const HorongDailyMissionSlot({
    required this.kind,
    required this.levelId,
    required this.titleKo,
    this.subtitleKo = '',
    this.subject,
    this.done = false,
    this.known = true,
  });

  final HorongMissionKind kind;
  final String levelId;
  final String titleKo;
  final String subtitleKo;
  final EntranceSubject? subject;
  final bool done;

  /// 저장된 ID가 트리에서 사라졌으면 false. 열지는 않고 칸은 유지한다.
  final bool known;

  String get id => kind.id;

  String get envelopeTitleKo => kind == HorongMissionKind.recommended
      ? (titleKo.isEmpty ? '★ 성적표 추천' : '★ $titleKo 보강')
      : kind.labelKo;

  String get envelopeSubtitleKo =>
      subtitleKo.isEmpty ? kind.defaultSubtitleKo : subtitleKo;

  HorongDailyMissionSlot copyWith({
    bool? done,
    bool? known,
    String? levelId,
    String? titleKo,
    String? subtitleKo,
  }) {
    return HorongDailyMissionSlot(
      kind: kind,
      levelId: levelId ?? this.levelId,
      titleKo: titleKo ?? this.titleKo,
      subtitleKo: subtitleKo ?? this.subtitleKo,
      subject: subject,
      done: done ?? this.done,
      known: known ?? this.known,
    );
  }

  Map<String, Object?> toMap() => {
    'kind': kind.id,
    'levelId': levelId,
    'titleKo': titleKo,
    'subtitleKo': subtitleKo,
    if (subject != null) 'subjectId': subject!.id,
    'done': done,
  };

  static HorongDailyMissionSlot? fromMap(
    Object? raw, {
    bool Function(String levelId)? isKnown,
  }) {
    if (raw is! Map) return null;
    final kindId = raw['kind'];
    if (kindId is! String) return null;
    final kind = HorongMissionKind.values
        .where((k) => k.id == kindId)
        .cast<HorongMissionKind?>()
        .firstWhere((k) => k != null, orElse: () => null);
    if (kind == null) return null;
    final levelId = raw['levelId'] is String ? raw['levelId'] as String : '';
    final subjectId = raw['subjectId'] is String
        ? raw['subjectId'] as String
        : null;
    final known = levelId.isEmpty ? false : (isKnown?.call(levelId) ?? true);
    return HorongDailyMissionSlot(
      kind: kind,
      levelId: levelId,
      titleKo: raw['titleKo'] is String ? raw['titleKo'] as String : '',
      subtitleKo: raw['subtitleKo'] is String
          ? raw['subtitleKo'] as String
          : '',
      subject: subjectId == null ? null : EntranceSubject.tryParse(subjectId),
      done: raw['done'] == true,
      known: known,
    );
  }
}

class HorongDailyMissionBox {
  const HorongDailyMissionBox({
    required this.dateKey,
    this.slots = const [],
    this.orbCount = 0,
    this.orbAwardedOn,
  });

  final String dateKey;
  final List<HorongDailyMissionSlot> slots;
  final int orbCount;

  /// 이날 하루 보상 구슬을 이미 달았으면 그 날짜 키.
  final String? orbAwardedOn;

  bool get needsEntranceExam => slots.isEmpty;

  int get completedCount => slots.where((s) => s.done).length;

  int get totalCount => slots.length;

  bool get allComplete => slots.isNotEmpty && slots.every((s) => s.done);

  bool get orbAwardedToday => orbAwardedOn == dateKey;

  /// 오늘 진행(끝난 칸 / 전체 칸). 구슬 접시 표시용.
  String get todayOrbLabel {
    if (slots.isEmpty) return '구슬 0/0';
    return '구슬 $completedCount/$totalCount';
  }

  HorongDailyMissionSlot? slotOf(HorongMissionKind kind) {
    for (final s in slots) {
      if (s.kind == kind) return s;
    }
    return null;
  }

  HorongDailyMissionBox copyWith({
    String? dateKey,
    List<HorongDailyMissionSlot>? slots,
    int? orbCount,
    String? orbAwardedOn,
    bool clearOrbAwardedOn = false,
  }) {
    return HorongDailyMissionBox(
      dateKey: dateKey ?? this.dateKey,
      slots: slots ?? this.slots,
      orbCount: orbCount ?? this.orbCount,
      orbAwardedOn: clearOrbAwardedOn
          ? orbAwardedOn
          : (orbAwardedOn ?? this.orbAwardedOn),
    );
  }

  /// 칸을 끝낸다. 오늘 열린 칸을 모두 끝내면 기억의 구슬을 하루 1개만 단다.
  HorongDailyMissionBox markDone(String slotId) {
    var changed = false;
    final next = [
      for (final s in slots)
        if (s.id == slotId && !s.done)
          () {
            changed = true;
            return s.copyWith(done: true);
          }()
        else
          s,
    ];
    if (!changed) return this;
    var count = orbCount;
    var awarded = orbAwardedOn;
    final doneBox = copyWith(slots: next);
    if (doneBox.allComplete && awarded != dateKey) {
      count += 1;
      awarded = dateKey;
    }
    return doneBox.copyWith(orbCount: count, orbAwardedOn: awarded);
  }

  Map<String, Object?> toMap() => {
    'date': dateKey,
    'slots': [for (final s in slots) s.toMap()],
    'orbCount': orbCount,
    if (orbAwardedOn != null) 'orbAwardedOn': orbAwardedOn,
  };

  static HorongDailyMissionBox fromMap(
    Object? raw, {
    bool Function(String levelId)? isKnown,
  }) {
    if (raw is! Map) return const HorongDailyMissionBox(dateKey: '');
    final slots = <HorongDailyMissionSlot>[
      if (raw['slots'] is List)
        for (final e in raw['slots'] as List)
          ?HorongDailyMissionSlot.fromMap(e, isKnown: isKnown),
    ];
    return HorongDailyMissionBox(
      dateKey: raw['date'] is String ? raw['date'] as String : '',
      slots: slots,
      orbCount: (raw['orbCount'] as num?)?.toInt() ?? 0,
      orbAwardedOn: raw['orbAwardedOn'] is String
          ? raw['orbAwardedOn'] as String
          : null,
    );
  }
}

class HorongMissionPools {
  const HorongMissionPools({
    this.math = const [],
    this.vocab = const [],
    this.nonfiction = const [],
    this.science = const [],
    this.social = const [],
    this.english = const [],
  });

  final List<HorongMissionUnit> math;
  final List<HorongMissionUnit> vocab;
  final List<HorongMissionUnit> nonfiction;

  final List<HorongMissionUnit> science;
  final List<HorongMissionUnit> social;
  final List<HorongMissionUnit> english;

  Set<String> get knownIds => {
    for (final u in science) u.levelId,
    for (final u in social) u.levelId,
    for (final u in english) u.levelId,
    for (final u in math) u.levelId,
    for (final u in vocab) u.levelId,
    for (final u in nonfiction) u.levelId,
  };
}

HorongMissionUnit? horongPickUnit(
  List<HorongMissionUnit> pool, {
  required int seed,
  Set<String> exclude = const {},
}) {
  final options = [
    for (final u in pool)
      if (u.levelId.isNotEmpty && !exclude.contains(u.levelId)) u,
  ];
  if (options.isEmpty) return null;
  final index = seed.abs() % options.length;
  return options[index];
}

HorongMissionUnit? _recommendedUnit({
  required EntranceDailyMissionBoard board,
  required HorongMissionPools pools,
  required Set<String> known,
  required Set<String> exclude,
}) {
  if (board.unlocked.isEmpty) return null;
  final ranked = [...board.unlocked]
    ..sort((a, b) => a.score.compareTo(b.score));
  for (final item in ranked) {
    final id = item.firstMissionLevelId;
    if (id != null &&
        id.isNotEmpty &&
        known.contains(id) &&
        !exclude.contains(id)) {
      return HorongMissionUnit(
        levelId: id,
        titleKo: item.titleKo,
        subject: item.subject,
      );
    }
  }
  // 통지표 ID가 없거나 트리에서 빠졌으면, 그 과목 풀에서 다른 단원을 고른다.
  for (final item in ranked) {
    final pool = switch (item.subject) {
      EntranceSubject.math => pools.math,
      EntranceSubject.korean => [...pools.vocab, ...pools.nonfiction],
      EntranceSubject.science => pools.science,
      EntranceSubject.social => pools.social,
      EntranceSubject.english => pools.english,
      _ => const <HorongMissionUnit>[],
    };
    final picked = horongPickUnit(pool, seed: item.score, exclude: exclude);
    if (picked != null) {
      return HorongMissionUnit(
        levelId: picked.levelId,
        titleKo: picked.titleKo,
        subject: item.subject,
      );
    }
  }
  return null;
}

HorongDailyMissionSlot? _slot(
  HorongMissionKind kind,
  HorongMissionUnit? unit, {
  String? subtitleKo,
}) {
  if (unit == null || unit.levelId.isEmpty) return null;
  return HorongDailyMissionSlot(
    kind: kind,
    levelId: unit.levelId,
    titleKo: unit.titleKo,
    subtitleKo: subtitleKo ?? kind.defaultSubtitleKo,
    subject: unit.subject,
  );
}

/// 진단이 끝난 과목만으로 3+1 봉투를 만든다. 진단 전 과목 칸은 아예 넣지 않는다.
HorongDailyMissionBox generateHorongDailyMissionBox({
  required EntranceExamState state,
  required DateTime day,
  HorongMissionPools pools = const HorongMissionPools(),
  Set<String>? knownIds,
  int orbCount = 0,
  String? orbAwardedOn,
  EntranceBand? band,
}) {
  final dateKey = horongMissionDateKey(day);
  final seed = horongDailyMissionSeed(day);
  final board = entranceDailyMissionBoard(state: state, band: band);
  final known = {...pools.knownIds, ...?knownIds};
  final diagnosed = state.unlockedDailySubjects.toSet();
  final slots = <HorongDailyMissionSlot>[];
  final exclude = <String>{};
  final reserved = <String>{
    for (final item in board.unlocked)
      if (item.firstMissionLevelId != null &&
          item.firstMissionLevelId!.isNotEmpty &&
          known.contains(item.firstMissionLevelId!))
        item.firstMissionLevelId!,
  };

  if (diagnosed.contains(EntranceSubject.math)) {
    final unit = horongPickUnit(
      pools.math,
      seed: seed,
      exclude: {...exclude, ...reserved},
    );
    final slot = _slot(HorongMissionKind.arithmetic, unit);
    if (slot != null) {
      slots.add(slot);
      exclude.add(slot.levelId);
    }
  }
  if (diagnosed.contains(EntranceSubject.korean)) {
    final vocab = horongPickUnit(
      pools.vocab,
      seed: seed + 11,
      exclude: {...exclude, ...reserved},
    );
    final vocabSlot = _slot(
      HorongMissionKind.vocab,
      vocab == null
          ? null
          : HorongMissionUnit(
              levelId: vocab.levelId,
              titleKo: vocab.titleKo,
              subject: EntranceSubject.korean,
            ),
    );
    if (vocabSlot != null) {
      slots.add(vocabSlot);
      exclude.add(vocabSlot.levelId);
    }
    final nonfic = horongPickUnit(
      pools.nonfiction,
      seed: seed + 23,
      exclude: {...exclude, ...reserved},
    );
    final nonficSlot = _slot(
      HorongMissionKind.nonfiction,
      nonfic == null
          ? null
          : HorongMissionUnit(
              levelId: nonfic.levelId,
              titleKo: nonfic.titleKo,
              subject: EntranceSubject.korean,
            ),
    );
    if (nonficSlot != null) {
      slots.add(nonficSlot);
      exclude.add(nonficSlot.levelId);
    }
  }

  // New short daily practice follows the current school grade. Only the
  // recommended envelope depends on diagnostic results.
  for (final (kind, pool, offset) in [
    (HorongMissionKind.science, pools.science, 31),
    (HorongMissionKind.social, pools.social, 43),
    (HorongMissionKind.english, pools.english, 53),
  ]) {
    final picked =
        horongPickUnit(
          pool,
          seed: seed + offset,
          exclude: {...exclude, ...reserved},
        ) ??
        horongPickUnit(pool, seed: seed + offset, exclude: exclude);
    final slot = _slot(
      kind,
      picked,
      subtitleKo: picked == null ? null : '개정 학습소 · 시작 단원 선택 · 5문제',
    );
    if (slot != null) {
      slots.add(slot);
      exclude.add(slot.levelId);
    }
  }
  if (diagnosed.isNotEmpty) {
    final rec = _recommendedUnit(
      board: board,
      pools: pools,
      known: known,
      exclude: exclude,
    );
    final recSlot = _slot(HorongMissionKind.recommended, rec);
    if (recSlot != null) slots.add(recSlot);
  }

  return HorongDailyMissionBox(
    dateKey: dateKey,
    slots: slots,
    orbCount: orbCount,
    orbAwardedOn: orbAwardedOn,
  );
}

/// 같은 날이면 이미 고른 봉투·완료를 유지하고, 새로 열린 과목 칸만 덧붙인다.
HorongDailyMissionBox mergeHorongDailyMissionBox({
  required HorongDailyMissionBox generated,
  HorongDailyMissionBox? saved,
}) {
  if (saved == null) return generated;
  if (saved.dateKey != generated.dateKey) {
    return generated.copyWith(
      orbCount: saved.orbCount,
      orbAwardedOn: saved.orbAwardedOn,
    );
  }
  final byKind = {for (final s in saved.slots) s.kind: s};
  final slots = <HorongDailyMissionSlot>[
    // Keep completed envelopes and valid same-day selections. Replace only
    // an uncompleted stale ID that can't open in today's catalog.
    for (final s in generated.slots)
      if (byKind[s.kind] case final old? when old.done || old.known)
        byKind[s.kind]!.copyWith(
          known: byKind[s.kind]!.known,
          titleKo: byKind[s.kind]!.titleKo.isNotEmpty
              ? byKind[s.kind]!.titleKo
              : s.titleKo,
        )
      else
        s,
    for (final s in saved.slots)
      if (s.done && generated.slotOf(s.kind) == null) s,
  ];
  return HorongDailyMissionBox(
    dateKey: generated.dateKey,
    slots: slots,
    orbCount: saved.orbCount,
    orbAwardedOn: saved.orbAwardedOn,
  );
}

/// [playedAt]이 오늘이면 해당 단원 칸을 끝낸다. 없는 ID는 넘어간다.
HorongDailyMissionBox reconcileHorongDailyMissions({
  required HorongDailyMissionBox box,
  required DateTime day,
  DateTime? Function(String levelId)? playedAtOf,
}) {
  if (playedAtOf == null || box.slots.isEmpty) return box;
  var next = box;
  for (final slot in box.slots) {
    if (slot.done || !slot.known || slot.levelId.isEmpty) continue;
    final at = playedAtOf(slot.levelId);
    if (at == null || !horongSameDay(at, day)) continue;
    next = next.markDone(slot.id);
  }
  return next;
}

/// 시작 단계에 맞는 수학 단원만 모은다. 트리에 없는 ID는 [collectEntranceMathUnits]가 건너뛴다.
List<HorongMissionUnit> horongMathUnitsFor({
  required EntranceExamState state,
  LearnerGradeChoice? grade,
  List<HorongMissionUnit> Function(EntranceStartStep step)? collect,
}) {
  if (!state.unlockedDailySubjects.contains(EntranceSubject.math)) {
    return const [];
  }
  final result = state.statusOf(EntranceSubject.math).result;
  final step =
      result?.startStep ??
      EntranceStartStep(grade: grade ?? LearnerGradeChoice.none);
  if (collect != null) return collect(step);
  return const [];
}
