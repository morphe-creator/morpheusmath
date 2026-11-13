import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem_codec.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 오답노트 변경 시 스킬트리 갱신
final mathWrongRefreshProvider =
    NotifierProvider<MathWrongRefreshNotifier, int>(
  MathWrongRefreshNotifier.new,
);

class MathWrongRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

final mathWrongRepositoryProvider = Provider<MathWrongRepository>(
  (ref) => MathWrongRepository(ref.watch(sharedPreferencesProvider)),
);

class MathWrongRecord {
  const MathWrongRecord({
    required this.levelId,
    required this.problem,
    this.correctStreak = 0,
    this.createdAt,
    this.title,
    this.difficulty,
    this.cause,
    this.summary,
    this.detail,
  });

  final String levelId;
  final MathProblem problem;
  final int correctStreak;
  final DateTime? createdAt;
  final String? title;
  final WrongNoteDifficulty? difficulty;
  final WrongNoteCause? cause;
  final String? summary;
  final String? detail;

  bool get isAnalyzed =>
      (title != null && title!.trim().isNotEmpty) ||
      (summary != null && summary!.trim().isNotEmpty);

  DateTime get sortDate => createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  String get key =>
      '$levelId::${problem.question}::${problem.answer}';

  MathWrongRecord copyWith({
    int? correctStreak,
    DateTime? createdAt,
    String? title,
    WrongNoteDifficulty? difficulty,
    WrongNoteCause? cause,
    String? summary,
    String? detail,
    bool clearDifficulty = false,
    bool clearCause = false,
  }) =>
      MathWrongRecord(
        levelId: levelId,
        problem: problem,
        correctStreak: correctStreak ?? this.correctStreak,
        createdAt: createdAt ?? this.createdAt,
        title: title ?? this.title,
        difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
        cause: clearCause ? null : (cause ?? this.cause),
        summary: summary ?? this.summary,
        detail: detail ?? this.detail,
      );

  Map<String, dynamic> toJson() => {
        'levelId': levelId,
        'problem': MathProblemCodec.toJson(problem),
        'correctStreak': correctStreak,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
        if (title != null) 'title': title,
        if (difficulty != null) 'difficulty': difficulty!.labelKo,
        if (cause != null) 'cause': cause!.labelKo,
        if (summary != null) 'summary': summary,
        if (detail != null) 'detail': detail,
      };

  static MathWrongRecord? fromJson(Map<String, dynamic> json) {
    final levelId = json['levelId'] as String?;
    final problemRaw = json['problem'];
    if (levelId == null || problemRaw is! Map<String, dynamic>) {
      return null;
    }
    final problem = MathProblemCodec.fromJson(problemRaw);
    if (problem == null) return null;
    DateTime? created;
    final rawDate = json['createdAt'] as String?;
    if (rawDate != null) created = DateTime.tryParse(rawDate);
    return MathWrongRecord(
      levelId: levelId,
      problem: problem,
      correctStreak: (json['correctStreak'] as num?)?.toInt() ?? 0,
      createdAt: created,
      title: json['title'] as String?,
      difficulty: WrongNoteDifficulty.tryParse(json['difficulty'] as String?),
      cause: WrongNoteCause.tryParse(json['cause'] as String?),
      summary: json['summary'] as String?,
      detail: json['detail'] as String?,
    );
  }
}

class MathWrongRepository {
  MathWrongRepository(this._prefs);

  static const streakToRemove = 3;
  static const minToStart = 10;

  final SharedPreferences _prefs;

  List<MathWrongRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.mathWrongPool);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .map((e) => MathWrongRecord.fromJson(e as Map<String, dynamic>))
          .whereType<MathWrongRecord>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<MathWrongRecord> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.mathWrongPool, encoded);
  }

  /// 일반 퀴즈에서 오답 — 풀에 추가(또는 연속 정답 streak 초기화)
  Future<void> addWrong({
    required String levelId,
    required MathProblem problem,
  }) async {
    final items = loadAll();
    final key = _keyFor(levelId, problem);
    final idx = items.indexWhere((r) => r.key == key);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(
        correctStreak: 0,
        createdAt: items[idx].createdAt ?? DateTime.now(),
      );
    } else {
      items.add(
        MathWrongRecord(
          levelId: levelId,
          problem: problem,
          createdAt: DateTime.now(),
        ),
      );
    }
    await _save(items);
  }

  /// 오답노트 퀴즈에서 정답 — streak+1, 3회면 제거
  Future<bool> recordCorrectInWrongPool({
    required String levelId,
    required MathProblem problem,
  }) async {
    final items = loadAll();
    final key = _keyFor(levelId, problem);
    final idx = items.indexWhere((r) => r.key == key);
    if (idx < 0) return false;

    final next = items[idx].correctStreak + 1;
    if (next >= streakToRemove) {
      items.removeAt(idx);
    } else {
      items[idx] = items[idx].copyWith(correctStreak: next);
    }
    await _save(items);
    return next >= streakToRemove;
  }

  /// 오답노트 퀴즈에서 오답 — streak 초기화
  Future<void> recordWrongInWrongPool({
    required String levelId,
    required MathProblem problem,
  }) async {
    final items = loadAll();
    final key = _keyFor(levelId, problem);
    final idx = items.indexWhere((r) => r.key == key);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(correctStreak: 0);
    await _save(items);
  }

  String _keyFor(String levelId, MathProblem problem) =>
      '$levelId::${problem.question}::${problem.answer}';

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.mathWrongPool);
  }

  MathWrongRecord? findByKey(String key) {
    for (final r in loadAll()) {
      if (r.key == key) return r;
    }
    return null;
  }

  Future<void> deleteByKey(String key) async {
    final items = loadAll();
    items.removeWhere((r) => r.key == key);
    await _save(items);
  }

  Future<void> updateRecord(MathWrongRecord next) async {
    final items = loadAll();
    final idx = items.indexWhere((r) => r.key == next.key);
    if (idx < 0) {
      items.add(next);
    } else {
      items[idx] = next;
    }
    await _save(items);
  }

  List<MathWrongRecord> filtered({
    required WrongNoteListFilter filter,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final items = loadAll();
    items.sort((a, b) => b.sortDate.compareTo(a.sortDate));
    return items
        .where(
          (r) => filter.matches(
            difficulty: r.difficulty,
            cause: r.cause,
            createdAt: r.sortDate,
            now: n,
          ),
        )
        .toList();
  }
}
