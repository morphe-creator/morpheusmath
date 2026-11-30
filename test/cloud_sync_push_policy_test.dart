import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_teacher_summary.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 진도 요약 자동 업로드 정책: 5분 디바운스, 변경이 있을 때만 쓰기,
/// 빈 로컬 상태가 서버 요약을 덮어쓰지 않는 가드.
void main() {
  const filled = ProgressSummary(
    mathLevelsCompleted: 3,
    math: SubjectProgress(
      levelsCompleted: 3,
      recentLevels: [RecentLevelEntry(levelId: 'M-EQ-01', score: 90)],
    ),
    recentLevels: [RecentLevelEntry(levelId: 'M-EQ-01', score: 90)],
  );

  group('빈 로컬 가드', () {
    test('빈 요약 판정', () {
      expect(
        CloudSyncService.isProgressSummaryEmpty(const ProgressSummary()),
        isTrue,
      );
      expect(CloudSyncService.isProgressSummaryEmpty(filled), isFalse);
      // 별·XP만 있고 레벨 기록이 없으면 진도는 비어 있다.
      expect(
        CloudSyncService.isProgressSummaryEmpty(
          const ProgressSummary(totalXp: 50, streak: 2),
        ),
        isTrue,
      );
      // 수학이 아닌 과목만 있어도 비어 있지 않다.
      expect(
        CloudSyncService.isProgressSummaryEmpty(
          const ProgressSummary(history: SubjectProgress(levelsCompleted: 1)),
        ),
        isFalse,
      );
      expect(
        CloudSyncService.isProgressSummaryEmpty(
          const ProgressSummary(
            koreanVocab: SubjectProgress(levelsCompleted: 1),
          ),
        ),
        isFalse,
      );
      // 입학시험만 있어도 비어 있지 않다.
      expect(
        CloudSyncService.isProgressSummaryEmpty(
          const ProgressSummary(
            entranceExam: EntranceExamTeacherSummary(
              subjects: [
                EntranceExamTeacherSubject(
                  subjectId: 'math',
                  labelKo: '수학',
                  completed: true,
                  score: 80,
                ),
              ],
            ),
          ),
        ),
        isFalse,
      );
    });

    test('로컬이 비고 서버에 진도가 있으면 올리지 않는다', () {
      final server = filled.toMap();
      expect(
        CloudSyncService.shouldSkipPushForEmptyLocal(
          local: const ProgressSummary(),
          localHasTheory: false,
          serverProgress: server,
        ),
        isTrue,
      );
    });

    test('서버 요약이 없거나 비었으면 처음 올리는 것은 허용한다', () {
      for (final server in <Object?>[
        null,
        <String, dynamic>{},
        const ProgressSummary().toMap(),
      ]) {
        expect(
          CloudSyncService.shouldSkipPushForEmptyLocal(
            local: const ProgressSummary(),
            localHasTheory: false,
            serverProgress: server,
          ),
          isFalse,
        );
      }
    });

    test('로컬에 진도나 이론 완료가 있으면 올린다', () {
      final server = filled.toMap();
      expect(
        CloudSyncService.shouldSkipPushForEmptyLocal(
          local: filled,
          localHasTheory: false,
          serverProgress: server,
        ),
        isFalse,
      );
      expect(
        CloudSyncService.shouldSkipPushForEmptyLocal(
          local: const ProgressSummary(),
          localHasTheory: true,
          serverProgress: server,
        ),
        isFalse,
      );
    });

    test('구버전 서버 요약(recentLevels만)도 진도로 본다', () {
      expect(
        CloudSyncService.shouldSkipPushForEmptyLocal(
          local: const ProgressSummary(),
          localHasTheory: false,
          serverProgress: {
            'recentLevels': [
              {'levelId': 'M-EQ-01', 'score': 80},
            ],
          },
        ),
        isTrue,
      );
    });
  });

  group('5분 디바운스와 묶음 전송', () {
    late SharedPreferences prefs;
    late int pushes;
    CloudSyncService? service;

    CloudSyncService build({Duration? debounce}) {
      final s = CloudSyncService(
        prefs: prefs,
        gamification: GamificationRepository(prefs),
        scores: TrainingScoreRepository(prefs),
        wordScores: WordScoreRepository(prefs),
        grammarScores: GrammarScoreRepository(prefs),
        debounce: debounce,
        cloudAvailableOverride: () => true,
        pushOverride: () async {
          pushes++;
        },
      );
      service = s;
      return s;
    }

    Future<void> setUpPrefs([Map<String, Object> values = const {}]) async {
      SharedPreferences.setMockInitialValues(values);
      prefs = await SharedPreferences.getInstance();
      pushes = 0;
    }

    tearDown(() {
      service?.dispose();
      service = null;
    });

    test('기본 대기 시간은 5분', () {
      expect(CloudSyncService.pushDebounce, const Duration(minutes: 5));
    });

    test('여러 번 변경해도 대기 시간이 지나면 한 번만 쓰고, 타이머를 연장하지 않는다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(milliseconds: 200));
      s.schedulePush();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      s.schedulePush();
      s.schedulePush();
      expect(pushes, 0);
      // 마지막 변경 기준(연장)이면 320ms에 나간다. 첫 변경 기준이면 200ms.
      await Future<void>.delayed(const Duration(milliseconds: 160));
      expect(pushes, 1);
      expect(s.hasPendingSummaryPush, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(pushes, 1);
    });

    test('대기 중에는 쓰지 않는다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(seconds: 5));
      s.schedulePush();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(pushes, 0);
      expect(s.hasPendingSummaryPush, isTrue);
    });

    test('앱 백그라운드 전환: 변경이 있을 때만 한 번 쓴다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(minutes: 5));
      await s.flushPushNow(reason: 'lifecycle-paused');
      expect(pushes, 0);
      s.schedulePush();
      await s.flushPushNow(reason: 'lifecycle-paused');
      expect(pushes, 1);
      await s.flushPushNow(reason: 'lifecycle-detached');
      expect(pushes, 1);
    });

    test('서버와 통신한 김에(피기백) 변경이 있을 때만 한 번 쓴다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(minutes: 5));
      await s.flushSummaryIfDirty(reason: 'star-claim');
      expect(pushes, 0);
      s.schedulePush();
      s.schedulePush();
      await s.flushSummaryIfDirty(reason: 'star-claim');
      expect(pushes, 1);
      await s.flushSummaryIfDirty(reason: 'star-claim');
      expect(pushes, 1);
    });

    test('광고 보상은 변경이 없으면 요약을 쓰지 않고, 있으면 한 번 쓴다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(minutes: 5));
      await s.flushPushNow(reason: 'ad-reward');
      expect(pushes, 0);
      s.schedulePush();
      await s.flushPushNow(reason: 'ad-reward');
      expect(pushes, 1);
    });

    test('앱 복귀·재연결은 변경이 없으면 요약을 쓰지 않는다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(minutes: 5));
      await s.flushPushNow(reason: 'resume');
      await s.flushPushNow(reason: 'reconnect');
      expect(pushes, 0);
    });

    test('로그아웃·수동 저장은 변경 표시가 없어도 쓴다', () async {
      await setUpPrefs();
      final s = build(debounce: const Duration(minutes: 5));
      await s.flushPushNow(reason: 'sign-out');
      expect(pushes, 1);
      await s.flushPushNow(reason: 'manual');
      expect(pushes, 2);
    });

    test('앱이 꺼졌다 켜져도 올리지 못한 변경 표시가 남는다', () async {
      await setUpPrefs();
      build(debounce: const Duration(minutes: 5)).schedulePush();
      expect(prefs.getBool(CloudSyncService.summaryDirtyKey), isTrue);
      service?.dispose();

      final restarted = build(debounce: const Duration(minutes: 5));
      expect(restarted.hasPendingSummaryPush, isTrue);
      await restarted.flushPushNow(reason: 'lifecycle-paused');
      expect(pushes, 1);
      expect(prefs.getBool(CloudSyncService.summaryDirtyKey), isFalse);
    });

    test('오프라인 변경은 지우지 않고 다음 연결 때 전송하도록 남긴다', () async {
      await setUpPrefs();
      final s = CloudSyncService(
        prefs: prefs,
        gamification: GamificationRepository(prefs),
        scores: TrainingScoreRepository(prefs),
        wordScores: WordScoreRepository(prefs),
        grammarScores: GrammarScoreRepository(prefs),
        cloudAvailableOverride: () => false,
      );
      service = s;

      s.markKoreanVocabularyChanged();
      await s.flushPushNow(reason: 'lifecycle-paused');

      expect(s.hasPendingSummaryPush, isTrue);
      expect(s.hasPendingKoreanVocabularyPush, isTrue);
      expect(prefs.getBool(CloudSyncService.summaryDirtyKey), isTrue);
      expect(prefs.getBool(CloudSyncService.koreanVocabDirtyKey), isTrue);
    });
  });
}
