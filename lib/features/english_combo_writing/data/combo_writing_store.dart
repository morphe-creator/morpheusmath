import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final comboWritingStoreProvider = Provider<ComboWritingStore>(
  (ref) => ComboWritingStore(ref.watch(sharedPreferencesProvider)),
);

/// AI 이의 제기에서 인정된 답(인정 답안 후보). 검토 뒤 은행 accepted로 옮긴다.
class ComboAcceptedCandidate {
  const ComboAcceptedCandidate({
    required this.itemId,
    required this.answer,
    required this.reason,
    required this.at,
  });

  final String itemId;
  final String answer;
  final String reason;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'answer': answer,
    'reason': reason,
    'at': at.toIso8601String(),
  };

  static ComboAcceptedCandidate? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final itemId = raw['itemId']?.toString() ?? '';
    final answer = raw['answer']?.toString() ?? '';
    if (itemId.isEmpty || answer.isEmpty) return null;
    return ComboAcceptedCandidate(
      itemId: itemId,
      answer: answer,
      reason: raw['reason']?.toString() ?? '',
      at: DateTime.tryParse(raw['at']?.toString() ?? '') ?? DateTime(2026),
    );
  }
}

/// 실전영작훈련 진도. 단계별 최고 별, 풀어 본 문항(첫 시도 힌트용), 슬롯 약점, 인정 답안 후보.
class ComboWritingStore {
  ComboWritingStore(this._prefs);

  final SharedPreferences _prefs;

  /// 설계 2.7의 저장 키. 계정 묶음(progress_ownership)에 등록한다.
  static const storageKey = 'english_combo_writing_v1';

  /// AI가 인정한 답안 후보.
  static const candidatesKey = 'english_combo_writing_candidates_v1';

  Map<String, dynamic> _read() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> _write(Map<String, dynamic> data) =>
      _prefs.setString(storageKey, jsonEncode(data));

  Map<String, dynamic> _section(Map<String, dynamic> data, String name) {
    final v = data[name];
    return v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
  }

  /// 기록이 없으면 null.
  int? bestStars(String levelId) {
    final v = _section(_read(), 'best')[levelId];
    return v is num ? v.toInt().clamp(0, 3) : null;
  }

  /// 더 높은 별만 남긴다.
  Future<void> recordBest(String levelId, int stars) async {
    final data = _read();
    final best = _section(data, 'best');
    final prev = best[levelId];
    final next = stars.clamp(0, 3);
    if (prev is num && prev.toInt() >= next) return;
    best[levelId] = next;
    data['best'] = best;
    await _write(data);
  }

  Set<String> seenItemIds() {
    final v = _read()['seen'];
    return v is List ? v.map((e) => e.toString()).toSet() : <String>{};
  }

  /// 첫 시도(W4): 한 번도 풀지 않은 문항이면 문법 이름 힌트를 보여 준다.
  bool isFirstTry(String itemId) => !seenItemIds().contains(itemId);

  Future<void> markSeen(Iterable<String> itemIds) async {
    final data = _read();
    final seen = seenItemIds()..addAll(itemIds);
    data['seen'] = seen.toList()..sort();
    await _write(data);
  }

  /// 문법 코드별 슬롯 결과 누적. 진단 축·약점 추천에 쓴다.
  Map<String, ({int correct, int total})> slotStats() {
    final out = <String, ({int correct, int total})>{};
    for (final e in _section(_read(), 'slots').entries) {
      final v = e.value;
      if (v is! Map) continue;
      out[e.key] = (
        correct: (v['c'] as num?)?.toInt() ?? 0,
        total: (v['t'] as num?)?.toInt() ?? 0,
      );
    }
    return out;
  }

  Future<void> addSlotResults(Iterable<(String grammarId, bool ok)> results) async {
    final data = _read();
    final slots = _section(data, 'slots');
    for (final (id, ok) in results) {
      final v = slots[id];
      final c = v is Map ? (v['c'] as num?)?.toInt() ?? 0 : 0;
      final t = v is Map ? (v['t'] as num?)?.toInt() ?? 0 : 0;
      slots[id] = {'c': c + (ok ? 1 : 0), 't': t + 1};
    }
    data['slots'] = slots;
    await _write(data);
  }

  List<ComboAcceptedCandidate> candidates() {
    final raw = _prefs.getString(candidatesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          ?ComboAcceptedCandidate.fromJson(e),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// 이 기기에서 AI가 인정한 답. 같은 답은 다음부터 AI 없이 바로 맞게 채점한다.
  List<String> acceptedAnswersFor(String itemId) => [
    for (final c in candidates())
      if (c.itemId == itemId) c.answer,
  ];

  Future<void> addCandidate(ComboAcceptedCandidate candidate) async {
    final list = candidates().toList();
    final dup = list.any(
      (c) =>
          c.itemId == candidate.itemId &&
          c.answer.toLowerCase() == candidate.answer.toLowerCase(),
    );
    if (dup) return;
    list.add(candidate);
    final trimmed = list.length > 500 ? list.sublist(list.length - 500) : list;
    await _prefs.setString(
      candidatesKey,
      jsonEncode([for (final c in trimmed) c.toJson()]),
    );
  }
}
