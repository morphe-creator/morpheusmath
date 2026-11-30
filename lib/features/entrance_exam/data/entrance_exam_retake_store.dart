import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';

/// 입학시험 과목별 「진단평가 다시 보기」 1회 사용 기록.
/// 입학시험 결과와 같이 1차는 로컬 SharedPreferences만 쓴다.
class EntranceExamRetakeStore {
  EntranceExamRetakeStore(this._prefs);

  final SharedPreferences _prefs;

  Set<EntranceSubject> load() {
    final raw = _prefs.getString(StorageKeys.entranceExamRetakeUsedV1);
    if (raw == null || raw.isEmpty) return <EntranceSubject>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <EntranceSubject>{};
      return {
        for (final item in decoded) ?EntranceSubject.tryParse(item),
      };
    } on FormatException {
      return <EntranceSubject>{};
    }
  }

  bool hasUsed(EntranceSubject subject) => load().contains(subject);

  Future<void> markUsed(EntranceSubject subject) async {
    final all = load();
    if (!all.add(subject)) return;
    final saved = [for (final s in all) s.id]..sort();
    await _prefs.setString(
      StorageKeys.entranceExamRetakeUsedV1,
      jsonEncode(saved),
    );
  }
}

class EntranceExamRetakeController extends Notifier<Set<EntranceSubject>> {
  @override
  Set<EntranceSubject> build() {
    return EntranceExamRetakeStore(ref.watch(sharedPreferencesProvider)).load();
  }

  bool hasUsed(EntranceSubject subject) => state.contains(subject);

  Future<bool> markUsed(EntranceSubject subject) async {
    if (state.contains(subject)) return false;
    await EntranceExamRetakeStore(ref.read(sharedPreferencesProvider))
        .markUsed(subject);
    state = {...state, subject};
    return true;
  }
}

final entranceExamRetakeControllerProvider =
    NotifierProvider<EntranceExamRetakeController, Set<EntranceSubject>>(
  EntranceExamRetakeController.new,
);
