import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_retake_store.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_daily_missions.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';

final entranceExamRepositoryProvider = Provider<EntranceExamRepository>((ref) {
  return EntranceExamRepository(ref.watch(sharedPreferencesProvider));
});

/// 입학시험 과목별 상태를 로컬(SharedPreferences JSON)에 둔다.
/// 교사 요약은 화면에서 schedulePush로 기존 진도 경로에 태운다.
class EntranceExamRepository {
  EntranceExamRepository(this._prefs);

  final SharedPreferences _prefs;

  EntranceExamState load() {
    final raw = _prefs.getString(StorageKeys.entranceExam);
    if (raw == null || raw.isEmpty) return const EntranceExamState();
    try {
      return EntranceExamState.fromJson(jsonDecode(raw));
    } on FormatException {
      return const EntranceExamState();
    }
  }

  Future<void> save(EntranceExamState state) async {
    await _prefs.setString(StorageKeys.entranceExam, jsonEncode(state.toJson()));
  }
}

/// 화면이 구독하는 입학시험 상태. 바꿀 때마다 바로 저장한다.
class EntranceExamController extends Notifier<EntranceExamState> {
  @override
  EntranceExamState build() => ref.watch(entranceExamRepositoryProvider).load();

  Future<void> _set(EntranceExamState next) async {
    state = next;
    await ref.read(entranceExamRepositoryProvider).save(next);
  }

  Future<void> saveProgress(
    EntranceSubject subject, {
    required int nextIndex,
    List<String?> answers = const [],
    int? seed,
    bool isPromotion = false,
    List<Map<String, Object?>> sessionItems = const [],
  }) {
    return _set(
      state.withProgress(
        subject,
        nextIndex: nextIndex,
        answers: answers,
        seed: seed,
        isPromotion: isPromotion,
        sessionItems: sessionItems,
      ),
    );
  }

  Future<void> complete(EntranceSubject subject, EntranceSubjectResult result) {
    final grantFirstRewards =
        !ref.read(entranceExamRetakeControllerProvider).contains(subject);
    return _set(
      state.withCompleted(
        subject,
        result,
        grantFirstRewards: grantFirstRewards,
      ),
    );
  }

  /// 과목마다 한 번만. 성공하면 그 과목 결과만 지워서 시험을 다시 시작할 수 있다.
  Future<bool> beginRetake(EntranceSubject subject) async {
    if (!state.statusOf(subject).isCompleted) return false;
    if (subject.isComingSoon) return false;
    final marked = await ref
        .read(entranceExamRetakeControllerProvider.notifier)
        .markUsed(subject);
    if (!marked) return false;
    await _set(state.resetSubjectForRetake(subject));
    return true;
  }

  Future<void> applyPromotion(EntranceSubject subject, int score) {
    return _set(state.withPromotionResult(subject, score));
  }

  Future<void> markLetterRead(EntranceSubject subject) {
    return _set(state.withLetterRead(subject));
  }

  Future<void> setFirstMissionHint(EntranceSubject subject, String levelId) {
    return _set(state.withFirstMissionHint(subject, levelId));
  }
}

final entranceExamControllerProvider =
    NotifierProvider<EntranceExamController, EntranceExamState>(
  EntranceExamController.new,
);

/// 매일 학습·3+1 미션에 넣을 과목(진단 완료 과목만).
final entranceUnlockedSubjectsProvider = Provider<List<EntranceSubject>>((ref) {
  return ref.watch(entranceExamControllerProvider).unlockedDailySubjects;
});

/// 통지표에서 고른, 또는 채점 때 정한 오늘의 첫 미션 단원.
final entranceFirstMissionLevelIdProvider = Provider<String?>((ref) {
  return ref
      .watch(entranceExamControllerProvider)
      .firstMissionLevelIdOf(EntranceSubject.math);
});

/// 과목별 첫 미션 단원. 진단 전이면 null.
final entranceFirstMissionProvider =
    Provider.family<String?, EntranceSubject>((ref, subject) {
  return ref
      .watch(entranceExamControllerProvider)
      .firstMissionLevelIdOf(subject);
});

/// 학습 허브·미션함에 올릴 입학 매일 학습 판.
final entranceDailyMissionBoardProvider =
    Provider<EntranceDailyMissionBoard>((ref) {
  final state = ref.watch(entranceExamControllerProvider);
  final grade = ref.watch(learnerGradeRepositoryProvider).load();
  return entranceDailyMissionBoard(
    state: state,
    band: entranceBandFor(grade),
  );
});
