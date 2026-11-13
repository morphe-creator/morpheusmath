import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/domain/science_star_settlement.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 개념 문제 결과 저장 키. `{단원id: {"r": {문항id: 0|1}, "t": 마지막 기록 시각(ms)}}`
const String scienceConceptChecksKey = 'science_concept_checks_v1';

/// 별 세션 저장 키. `{단원id: {"phase", "cs", "ps", "t", "out", "paid"}}`
const String scienceStarSessionKey = 'science_star_session_v1';

final scienceStarSessionRepositoryProvider =
    Provider<ScienceStarSessionRepository>(
  (ref) => ScienceStarSessionRepository(ref.watch(sharedPreferencesProvider)),
);

enum ScienceStarPhase { concept, practice, settled }

/// 한 단원의 별 세션: 개념 노드 입장 때 시작하고 연습 결과 정산 때 끝난다.
class ScienceStarSession {
  const ScienceStarSession({
    required this.topicId,
    required this.phase,
    required this.conceptSpent,
    required this.practiceSpent,
    required this.startedAtMs,
    this.outcome,
    this.refundPaid = true,
  });

  final String topicId;
  final ScienceStarPhase phase;

  /// 이번 세션에서 개념 학습으로 미리 쓴 하늘별.
  final int conceptSpent;

  /// 이번 세션에서 연습으로 미리 쓴 하늘별.
  final int practiceSpent;
  final int startedAtMs;

  /// 정산이 끝난 세션의 결과. 정산 전에는 null.
  final ScienceStarOutcome? outcome;

  /// 환급할 별을 실제로 돌려주었는지(정산 직후 앱이 꺼진 경우를 위해 따로 적는다).
  final bool refundPaid;

  bool get isSettled => phase == ScienceStarPhase.settled;

  ScienceStarSession copyWith({
    ScienceStarPhase? phase,
    int? conceptSpent,
    int? practiceSpent,
    ScienceStarOutcome? outcome,
    bool? refundPaid,
  }) =>
      ScienceStarSession(
        topicId: topicId,
        phase: phase ?? this.phase,
        conceptSpent: conceptSpent ?? this.conceptSpent,
        practiceSpent: practiceSpent ?? this.practiceSpent,
        startedAtMs: startedAtMs,
        outcome: outcome ?? this.outcome,
        refundPaid: refundPaid ?? this.refundPaid,
      );

  Map<String, dynamic> toJson() => {
        'phase': phase.name,
        'cs': conceptSpent,
        'ps': practiceSpent,
        't': startedAtMs,
        if (outcome != null) 'out': outcome!.toJson(),
        'paid': refundPaid,
      };

  static ScienceStarSession? fromStored(String topicId, dynamic v) {
    if (v is! Map) return null;
    final phaseName = v['phase']?.toString();
    final phase =
        ScienceStarPhase.values.where((p) => p.name == phaseName).firstOrNull;
    if (phase == null) return null;
    int n(String k) => ((v[k] as num?)?.toInt() ?? 0).clamp(0, 1000);
    return ScienceStarSession(
      topicId: topicId,
      phase: phase,
      conceptSpent: n('cs'),
      practiceSpent: n('ps'),
      startedAtMs: (v['t'] as num?)?.toInt() ?? 0,
      outcome: ScienceStarOutcome.fromJson(v['out']),
      refundPaid: v['paid'] != false,
    );
  }
}

/// 개념 문제 결과·별 세션을 기기에 저장한다. 기존 점수 기록(`science_best_scores`)은 건드리지 않는다.
class ScienceStarSessionRepository {
  ScienceStarSessionRepository(this._prefs);

  final SharedPreferences _prefs;

  Map<String, dynamic> _readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return {for (final e in decoded.entries) e.key.toString(): e.value};
      }
    } catch (_) {}
    return {};
  }

  Future<void> _writeMap(String key, Map<String, dynamic> value) async {
    if (value.isEmpty) {
      await _prefs.remove(key);
      return;
    }
    await _prefs.setString(key, jsonEncode(value));
  }

  // ---- 개념 문제 결과 -------------------------------------------------------

  /// 문항 id → 맞았는지. 기록이 없으면 빈 맵.
  Map<String, bool> conceptResults(String topicId) {
    final entry = _readMap(scienceConceptChecksKey)[topicId];
    if (entry is! Map) return {};
    final r = entry['r'];
    if (r is! Map) return {};
    return {
      for (final e in r.entries)
        if (e.value is num) e.key.toString(): (e.value as num) == 1,
    };
  }

  /// 첫 시도만 남긴다. 이미 기록된 문항은 바꾸지 않는다. 바뀌었으면 true.
  Future<bool> recordConcept(
    String topicId,
    String itemId,
    bool correct, {
    int? nowMs,
  }) async {
    final all = _readMap(scienceConceptChecksKey);
    final entry = all[topicId] is Map
        ? Map<String, dynamic>.from(all[topicId] as Map)
        : <String, dynamic>{};
    final r = entry['r'] is Map
        ? Map<String, dynamic>.from(entry['r'] as Map)
        : <String, dynamic>{};
    if (r.containsKey(itemId)) return false;
    r[itemId] = correct ? 1 : 0;
    entry['r'] = r;
    entry['t'] = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    all[topicId] = entry;
    await _writeMap(scienceConceptChecksKey, all);
    return true;
  }

  Future<void> clearConcept(String topicId) async {
    final all = _readMap(scienceConceptChecksKey);
    if (all.remove(topicId) == null) return;
    await _writeMap(scienceConceptChecksKey, all);
  }

  // ---- 별 세션 --------------------------------------------------------------

  ScienceStarSession? session(String topicId) =>
      ScienceStarSession.fromStored(topicId, _readMap(scienceStarSessionKey)[topicId]);

  Future<void> saveSession(ScienceStarSession session) async {
    final all = _readMap(scienceStarSessionKey);
    all[session.topicId] = session.toJson();
    await _writeMap(scienceStarSessionKey, all);
  }

  Future<void> clearSession(String topicId) async {
    final all = _readMap(scienceStarSessionKey);
    if (all.remove(topicId) == null) return;
    await _writeMap(scienceStarSessionKey, all);
  }
}
