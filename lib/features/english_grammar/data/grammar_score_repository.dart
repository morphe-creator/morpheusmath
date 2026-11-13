import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:shared_preferences/shared_preferences.dart';

final grammarScoreRepositoryProvider = Provider<GrammarScoreRepository>(
  (ref) => GrammarScoreRepository(ref.watch(sharedPreferencesProvider)),
);

class GrammarBestRecord {
  const GrammarBestRecord({
    required this.score,
    required this.correct,
    required this.total,
  });

  final int score;
  final int correct;
  final int total;

  /// 0~3 (기억찾기 별 표시용)
  int get stars {
    if (score >= 90) return 3;
    if (score >= 70) return 2;
    if (score >= 1) return 1;
    return 0;
  }

  Map<String, dynamic> toJson() => {
        'score': score,
        'correct': correct,
        'total': total,
      };

  static GrammarBestRecord? fromStored(dynamic value) {
    if (value is Map) {
      final score = (value['score'] as num?)?.toInt();
      if (score == null) return null;
      return GrammarBestRecord(
        score: score,
        correct: (value['correct'] as num?)?.toInt() ?? 0,
        total: (value['total'] as num?)?.toInt() ?? 0,
      );
    }
    return null;
  }
}

class GrammarScoreRepository {
  GrammarScoreRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _theoryDoneKey = 'grammar_theory_done_ids';
  static const _testerUnlockKey = 'grammar_tester_unlock';

  bool get testerUnlockAll => _prefs.getBool(_testerUnlockKey) ?? false;

  Future<void> setTesterUnlockAll(bool value) =>
      _prefs.setBool(_testerUnlockKey, value);

  /// 테스터 플래그 또는 관리자 이메일 → 전체 해금.
  bool get unlockAll => AdminConfig.isAdminFromPrefs(_prefs);

  Map<String, GrammarBestRecord> _readAll() {
    final raw = _prefs.getString(StorageKeys.grammarBestScores);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, GrammarBestRecord>{};
      for (final entry in decoded.entries) {
        final record = GrammarBestRecord.fromStored(entry.value);
        if (record != null) {
          out[entry.key.toString()] = record;
        }
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeAll(Map<String, GrammarBestRecord> scores) async {
    final encoded = scores.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(StorageKeys.grammarBestScores, jsonEncode(encoded));
  }

  Map<String, GrammarBestRecord> getAllBestRecords() => _readAll();

  /// 클라우드에서 복원한 기록을 로컬 최고 기록과 병합한다.
  Future<void> mergeStoredRecords(Map<String, dynamic> stored) async {
    final all = _readAll();
    var changed = false;
    for (final entry in stored.entries) {
      final remote = GrammarBestRecord.fromStored(entry.value);
      final local = all[entry.key];
      if (remote == null || (local != null && local.score >= remote.score)) {
        continue;
      }
      all[entry.key] = remote;
      changed = true;
    }
    if (changed) await _writeAll(all);
  }

  Set<String> exportTheoryCompletedIds() => theoryCompletedIds();

  Future<void> mergeTheoryCompletedIds(Iterable<String> ids) async {
    final merged = theoryCompletedIds()..addAll(ids);
    await _prefs.setStringList(_theoryDoneKey, merged.toList()..sort());
  }

  Set<String> theoryCompletedIds() {
    final list = _prefs.getStringList(_theoryDoneKey) ?? const [];
    return list.toSet();
  }

  Future<void> markTheoryComplete(String levelId) async {
    final set = theoryCompletedIds()..add(levelId);
    await _prefs.setStringList(_theoryDoneKey, set.toList());
  }

  bool isTheoryComplete(String levelId) => theoryCompletedIds().contains(levelId);

  bool isPracticeComplete(String levelId) {
    final r = _readAll()[levelId];
    return r != null && r.total > 0;
  }

  /// 노드 클리어 여부 (이론: 읽기 완료 / 연습: 1회 이상 풀이).
  bool isNodeCleared(String levelId) {
    for (final l in grammarBasicUnit1Levels) {
      if (l.id != levelId) continue;
      if (l.isTheory) return isTheoryComplete(levelId);
      return isPracticeComplete(levelId);
    }
    return false;
  }

  /// Main-spine indices into [grammarBasicUnit1Levels] (branch nodes excluded).
  List<int> _mainSpineIndices() {
    final levels = grammarBasicUnit1Levels;
    final out = <int>[];
    for (var i = 0; i < levels.length; i++) {
      if (levels[i].branchFromUnitIndex == null) out.add(i);
    }
    return out;
  }

  /// Anchor unit cleared for branch unlock: prefer practice, else theory.
  bool _isBranchAnchorCleared(int unitIndex) {
    final levels = grammarBasicUnit1Levels;
    var practiceId = '';
    var theoryId = '';
    for (final l in levels) {
      if (l.branchFromUnitIndex != null) continue;
      if (l.unitIndex != unitIndex) continue;
      if (l.isPractice) practiceId = l.id;
      if (l.isTheory) theoryId = l.id;
    }
    if (practiceId.isNotEmpty) return isNodeCleared(practiceId);
    if (theoryId.isNotEmpty) return isNodeCleared(theoryId);
    return false;
  }

  /// 0-based full-list index of the current main-spine frontier (for scroll).
  /// Advances only along main nodes; branch nodes do not block the spine.
  int frontierIndex() {
    final levels = grammarBasicUnit1Levels;
    if (unlockAll) return levels.isEmpty ? 0 : levels.length - 1;
    final mains = _mainSpineIndices();
    if (mains.isEmpty) return 0;
    var frontierPos = 0;
    for (var m = 0; m < mains.length; m++) {
      frontierPos = m;
      if (!isNodeCleared(levels[mains[m]].id)) break;
      if (m + 1 < mains.length) frontierPos = m + 1;
    }
    return mains[frontierPos];
  }

  bool isLevelUnlocked(int index) {
    if (unlockAll) return true;
    final levels = grammarBasicUnit1Levels;
    if (index < 0 || index >= levels.length) return false;
    if (index == 0) return true;

    final level = levels[index];
    final branchFrom = level.branchFromUnitIndex;

    if (branchFrom != null) {
      // Side branch: unlock when anchor unit is cleared, then sequential
      // within the same branch group.
      if (!_isBranchAnchorCleared(branchFrom)) return false;
      final siblings = <int>[];
      for (var i = 0; i < levels.length; i++) {
        if (levels[i].branchFromUnitIndex == branchFrom) siblings.add(i);
      }
      final bi = siblings.indexOf(index);
      if (bi <= 0) return true;
      return isNodeCleared(levels[siblings[bi - 1]].id);
    }

    // Main spine: previous main node only (ignore branch neighbors in flat list).
    final mains = _mainSpineIndices();
    final mi = mains.indexOf(index);
    if (mi <= 0) return true;
    return isNodeCleared(levels[mains[mi - 1]].id);
  }

  int starsForLevel(String levelId) {
    for (final l in grammarBasicUnit1Levels) {
      if (l.id != levelId) continue;
      if (l.isTheory) {
        return isTheoryComplete(levelId) ? 3 : 0;
      }
      return _readAll()[levelId]?.stars ?? 0;
    }
    return 0;
  }

  int totalStars() {
    var sum = 0;
    for (final l in grammarBasicUnit1Levels) {
      sum += starsForLevel(l.id);
    }
    return sum;
  }

  String? lastLevelId() {
    final id = _prefs.getString(StorageKeys.grammarLastLevelId);
    if (id == null || id.isEmpty) return null;
    return id;
  }

  Future<void> setLastLevelId(String levelId) =>
      _prefs.setString(StorageKeys.grammarLastLevelId, levelId);

  Future<void> recordSession({
    required String levelId,
    required int correct,
    required int total,
  }) async {
    if (total <= 0) return;
    final score = ((correct / total) * 100).round();
    final all = _readAll();
    final prev = all[levelId];
    if (prev != null && prev.score >= score) return;
    all[levelId] = GrammarBestRecord(
      score: score,
      correct: correct,
      total: total,
    );
    await _writeAll(all);
  }
}
