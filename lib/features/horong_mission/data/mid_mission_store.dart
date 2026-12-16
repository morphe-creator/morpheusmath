/// 중등 오늘의 미션함 기록(기기 안 SharedPreferences).
///
/// 키(모두 새 키, 기존 진도·별·스테이지 키와 겹치지 않는다):
/// - [StorageKeys.midMissionDaily] → 오늘 날짜·학습 횟수·오답복습 완료 JSON.
/// - [StorageKeys.midMissionPlacementPrefix]`<과목>` → 시작 위치([MidPlacement.encode]).
/// - [StorageKeys.midMissionWrongs] → 새 학습소 오답(연습 단계별 묶음) JSON.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/horong_mission/domain/mid_daily_mission.dart';

/// 새 학습소 연습 단계에서 쌓인 오답 묶음.
class MidWrongEntry {
  const MidWrongEntry({
    required this.treeId,
    required this.stageId,
    required this.count,
    required this.lastAt,
    this.prompts = const [],
    this.unsure = 0,
  });

  final String treeId;
  final String stageId;

  /// 지금까지 틀린 문항 수(복습으로 통과하면 지운다).
  final int count;
  final DateTime lastAt;

  /// 최근 틀린 문제 글(최대 [maxPrompts]개). 복습 안내에만 쓴다.
  final List<String> prompts;

  /// [count] 가운데 O/X 「잘 모르겠다」로 남긴 문항 수(예전 기록은 0).
  final int unsure;

  static const int maxPrompts = 5;

  Map<String, Object?> toMap() => {
    't': treeId,
    's': stageId,
    'n': count,
    'at': lastAt.millisecondsSinceEpoch,
    'p': prompts,
    if (unsure > 0) 'u': unsure,
  };

  static MidWrongEntry? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final t = raw['t'], s = raw['s'], n = raw['n'], at = raw['at'];
    if (t is! String || s is! String || n is! num) return null;
    return MidWrongEntry(
      treeId: t,
      stageId: s,
      count: n.toInt(),
      lastAt: DateTime.fromMillisecondsSinceEpoch(at is num ? at.toInt() : 0),
      prompts: [
        if (raw['p'] is List)
          for (final p in raw['p'] as List)
            if (p is String) p,
      ],
      unsure: raw['u'] is num ? (raw['u'] as num).toInt() : 0,
    );
  }
}

/// 미션함이 다시 그려야 할 때 값이 바뀐다(연습 종료·진단 뒤 등).
abstract final class MidMissionEvents {
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static void bump() => changes.value++;
}

class MidMissionStore {
  MidMissionStore(this._prefs);

  final SharedPreferences _prefs;

  /// 오답 묶음 최대 개수(오래된 것부터 버린다).
  static const int maxWrongEntries = 80;

  // ---- 오늘 기록 ----

  Map<String, Object?> _daily(DateTime day) {
    final key = horongMissionDateKey(day);
    final raw = _prefs.getString(StorageKeys.midMissionDaily);
    if (raw != null && raw.isNotEmpty) {
      try {
        final m = jsonDecode(raw);
        if (m is Map && m['date'] == key) return Map<String, Object?>.from(m);
      } on FormatException {
        // 깨진 값은 오늘 새로 시작한다.
      }
    }
    return {'date': key, 'study': 0, 'review': false};
  }

  Future<void> _saveDaily(Map<String, Object?> m) =>
      _prefs.setString(StorageKeys.midMissionDaily, jsonEncode(m));

  int studyCountOn(DateTime day) =>
      (_daily(day)['study'] as num?)?.toInt() ?? 0;

  bool reviewDoneOn(DateTime day) => _daily(day)['review'] == true;

  Future<int> addStudy(DateTime day) async {
    final m = _daily(day);
    final n = ((m['study'] as num?)?.toInt() ?? 0) + 1;
    m['study'] = n;
    await _saveDaily(m);
    return n;
  }

  Set<String> subjectUnitsDoneOn(DateTime day) =>
      (_daily(day)['subjectUnits'] as List?)?.whereType<String>().toSet() ?? {};

  /// A particular science/social mission may contribute only once each day.
  Future<bool> addSubjectStudy(DateTime day, String unitId) async {
    final m = _daily(day);
    final ids =
        (m['subjectUnits'] as List?)?.whereType<String>().toSet() ?? <String>{};
    if (!ids.add(unitId)) return false;
    m['subjectUnits'] = ids.toList();
    m['study'] = ((m['study'] as num?)?.toInt() ?? 0) + 1;
    await _saveDaily(m);
    MidMissionEvents.bump();
    return true;
  }

  Future<void> markReviewDone(DateTime day) async {
    final m = _daily(day);
    m['review'] = true;
    await _saveDaily(m);
  }

  // ---- 시작 위치 ----

  MidPlacement? placement(MidStudySubject subject) => MidPlacement.decode(
    _prefs.getString('${StorageKeys.midMissionPlacementPrefix}${subject.id}'),
  );

  Future<void> savePlacement(MidStudySubject subject, MidPlacement placement) =>
      _prefs.setString(
        '${StorageKeys.midMissionPlacementPrefix}${subject.id}',
        placement.encode(),
      );

  // ---- 오답 ----

  List<MidWrongEntry> wrongEntries() {
    final raw = _prefs.getString(StorageKeys.midMissionWrongs);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [for (final e in list) ?MidWrongEntry.fromMap(e)];
    } on FormatException {
      return const [];
    }
  }

  /// 많이 틀린 순서(같으면 최근 순).
  List<MidWrongEntry> wrongEntriesRanked() {
    final list = [...wrongEntries()];
    list.sort((a, b) {
      final c = b.count.compareTo(a.count);
      return c != 0 ? c : b.lastAt.compareTo(a.lastAt);
    });
    return list;
  }

  int get wrongTotal => wrongEntries().fold(0, (sum, e) => sum + e.count);

  Future<void> _saveWrongs(List<MidWrongEntry> list) {
    var items = list;
    if (items.length > maxWrongEntries) {
      items = [...items]..sort((a, b) => b.lastAt.compareTo(a.lastAt));
      items = items.sublist(0, maxWrongEntries);
    }
    return _prefs.setString(
      StorageKeys.midMissionWrongs,
      jsonEncode([for (final e in items) e.toMap()]),
    );
  }

  Future<void> clearWrongStage(String stageId) async {
    final list = wrongEntries();
    final next = [
      for (final e in list)
        if (e.stageId != stageId) e,
    ];
    if (next.length != list.length) await _saveWrongs(next);
  }

  // ---- 연습 한 회 끝 ----

  /// 연습 한 회가 끝났을 때 부른다. 오늘 학습 1회를 더하고(복습 회 제외) 오답을 쌓는다.
  /// 한 회를 다 맞혔거나 [review] 회를 통과하면 그 단계 오답을 지운다.
  ///
  /// [loggedLive]: 이 회에서 [recordWrongNow]로 이미 남긴 문항 수(O/X 「잘 모르겠다」).
  /// 그 문항은 [wrongPrompts]에 다시 넣지 않는다(두 번 세지 않기). 1 이상이면
  /// [wrongPrompts]가 비어도 「다 맞혔다」로 보지 않아 방금 남긴 기록을 지우지 않는다.
  Future<void> recordPracticeFinished({
    required String treeId,
    required String stageId,
    required bool passed,
    required List<String> wrongPrompts,
    bool review = false,
    bool countStudy = true,
    int loggedLive = 0,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    // 복습 회는 매일학습 횟수에 넣지 않는다(오답복습 미션으로 따로 센다).
    // [countStudy]가 false(내 학년보다 아래 학년 콘텐츠)면 구슬 보상 미션 횟수에도 넣지 않는다.
    if (!review && countStudy) await addStudy(at);
    if ((wrongPrompts.isEmpty && loggedLive <= 0) || (review && passed)) {
      await clearWrongStage(stageId);
      return;
    }
    if (wrongPrompts.isEmpty) return;
    await _addWrongs(
      treeId: treeId,
      stageId: stageId,
      prompts: wrongPrompts,
      unsure: 0,
      at: at,
    );
  }

  /// 문항 하나를 바로 오답노트에 남긴다(O/X 「잘 모르겠다」 등). 학습 횟수는 더하지 않는다.
  /// 한 회 끝에는 [recordPracticeFinished]의 [loggedLive]로 이 문항을 빼고 넘긴다.
  Future<void> recordWrongNow({
    required String treeId,
    required String stageId,
    required String prompt,
    bool unsure = false,
    DateTime? now,
  }) => _addWrongs(
    treeId: treeId,
    stageId: stageId,
    prompts: [prompt],
    unsure: unsure ? 1 : 0,
    at: now ?? DateTime.now(),
  );

  Future<void> _addWrongs({
    required String treeId,
    required String stageId,
    required List<String> prompts,
    required int unsure,
    required DateTime at,
  }) async {
    final list = [...wrongEntries()];
    final i = list.indexWhere((e) => e.stageId == stageId);
    final old = i >= 0 ? list[i] : null;
    final merged = [...prompts.reversed, ...?old?.prompts];
    final entry = MidWrongEntry(
      treeId: treeId,
      stageId: stageId,
      count: (old?.count ?? 0) + prompts.length,
      lastAt: at,
      prompts: merged.length > MidWrongEntry.maxPrompts
          ? merged.sublist(0, MidWrongEntry.maxPrompts)
          : merged,
      unsure: (old?.unsure ?? 0) + unsure,
    );
    if (i >= 0) {
      list[i] = entry;
    } else {
      list.add(entry);
    }
    await _saveWrongs(list);
  }
}

/// 연습 화면에서 부르는 기록기. 실패해도 연습은 그대로 이어간다.
abstract final class MidMissionRecorder {
  /// 미션함에서 연 복습 회의 단계 ID. 그 단계가 끝나면 복습 완료로 본다.
  static String? activeReviewStageId;

  static Future<void> recordPracticeFinished({
    SharedPreferences? prefs,
    required String treeId,
    required String stageId,
    required bool passed,
    required List<String> wrongPrompts,
    bool rewardEligible = true,
    int loggedLive = 0,
    DateTime? now,
  }) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      final store = MidMissionStore(p);
      final review = activeReviewStageId == stageId;
      await store.recordPracticeFinished(
        treeId: treeId,
        stageId: stageId,
        passed: passed,
        wrongPrompts: wrongPrompts,
        review: review,
        countStudy: rewardEligible,
        loggedLive: loggedLive,
        now: now,
      );
      if (review) {
        // 아래 학년 콘텐츠 복습은 자유지만 오답복습 구슬 미션 완료로는 치지 않는다.
        if (rewardEligible) await store.markReviewDone(now ?? DateTime.now());
        activeReviewStageId = null;
      }
      MidMissionEvents.bump();
    } catch (_) {
      // 기록 실패는 조용히 넘긴다.
    }
  }

  /// 문항 하나를 바로 오답노트에 남긴다(O/X 「잘 모르겠다」). 실패해도 연습은 이어간다.
  static Future<void> recordWrongNow({
    SharedPreferences? prefs,
    required String treeId,
    required String stageId,
    required String prompt,
    bool unsure = false,
    DateTime? now,
  }) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      await MidMissionStore(p).recordWrongNow(
        treeId: treeId,
        stageId: stageId,
        prompt: prompt,
        unsure: unsure,
        now: now,
      );
      MidMissionEvents.bump();
    } catch (_) {
      // 기록 실패는 조용히 넘긴다.
    }
  }
}
