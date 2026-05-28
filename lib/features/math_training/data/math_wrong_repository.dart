import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem_codec.dart';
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
  });

  final String levelId;
  final MathProblem problem;
  final int correctStreak;

  String get key =>
      '$levelId::${problem.question}::${problem.answer}';

  MathWrongRecord copyWith({int? correctStreak}) => MathWrongRecord(
        levelId: levelId,
        problem: problem,
        correctStreak: correctStreak ?? this.correctStreak,
      );

  Map<String, dynamic> toJson() => {
        'levelId': levelId,
        'problem': MathProblemCodec.toJson(problem),
        'correctStreak': correctStreak,
      };

  static MathWrongRecord? fromJson(Map<String, dynamic> json) {
    final levelId = json['levelId'] as String?;
    final problemRaw = json['problem'];
    if (levelId == null || problemRaw is! Map<String, dynamic>) {
      return null;
    }
    final problem = MathProblemCodec.fromJson(problemRaw);
    if (problem == null) return null;
    return MathWrongRecord(
      levelId: levelId,
      problem: problem,
      correctStreak: (json['correctStreak'] as num?)?.toInt() ?? 0,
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
      items[idx] = items[idx].copyWith(correctStreak: 0);
    } else {
      items.add(MathWrongRecord(levelId: levelId, problem: problem));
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
}
