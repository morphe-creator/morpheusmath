import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_sequence.dart';
import 'package:morpheusmath/features/horong_mission/presentation/daily_subject_mission_screen.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_daily_mission_box_screen.dart';
import 'package:morpheusmath/features/horong_mission/data/mid_mission_store.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_bank.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const subjects = [EntranceSubject.science, EntranceSubject.social];
  final day = DateTime(2026, 12, 14);
  test(
    'all published grades have valid standalone five-question revised missions',
    () {
      for (final grade in LearnerGradeChoice.values) {
        for (final subject in subjects) {
          final pool = subjectMissionUnits(grade, subject);
          final available =
              grade != LearnerGradeChoice.none &&
              (subject != EntranceSubject.social || !grade.isEarlyElementary);
          expect(
            pool.isNotEmpty,
            available,
            reason: grade.labelKo + ' ' + subject.labelKo,
          );
          for (final unit in pool) {
            final picked = unit.sample(day);
            expect(picked, hasLength(5));
            expect(picked.map((q) => q.prompt).toSet(), hasLength(5));
            expect(unit.sample(day).map((q) => q.id), picked.map((q) => q.id));
            for (final q in picked) {
              expect(q.correct, inInclusiveRange(0, q.choices.length - 1));
              expect(q.explanation, isNotEmpty);
            }
          }
        }
      }
    },
  );
  test(
    'new mission adds one daily credit for a completed unit and never twice',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = MidMissionStore(await SharedPreferences.getInstance());
      expect(await store.addSubjectStudy(day, 'revised-science-unit'), isTrue);
      expect(await store.addSubjectStudy(day, 'revised-science-unit'), isFalse);
      expect(store.studyCountOn(day), 1);
      expect(
        store.subjectUnitsDoneOn(day.add(const Duration(days: 1))),
        isEmpty,
      );
    },
  );
  test(
    'same-day changes retain completed folders and replace unopenable pending ones',
    () {
      const completed = HorongDailyMissionSlot(
        kind: HorongMissionKind.vocab,
        levelId: 'old',
        titleKo: '기존 완료',
        done: true,
        known: false,
      );
      const removed = HorongDailyMissionSlot(
        kind: HorongMissionKind.science,
        levelId: 'old science',
        titleKo: '기존 미완료',
        known: false,
      );
      const live = HorongDailyMissionSlot(
        kind: HorongMissionKind.science,
        levelId: 'new science',
        titleKo: '새 과학',
      );
      final result = mergeHorongDailyMissionBox(
        generated: const HorongDailyMissionBox(dateKey: 'date', slots: [live]),
        saved: const HorongDailyMissionBox(
          dateKey: 'date',
          slots: [completed, removed],
          orbCount: 3,
        ),
      );
      expect(result.slotOf(HorongMissionKind.vocab), completed);
      expect(result.slotOf(HorongMissionKind.science), live);
      expect(result.orbCount, 3);
    },
  );

  testWidgets(
    'long recommendation title fits the mission list at large font size',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 580));
      addTearDown(() => t.binding.setSurfaceSize(null));
      const title = '기압골과 지상의 저기압은 어떻게 함께 발달할까? 서로 다른 지역의 기압을 비교하고 설명하기';
      const slot = HorongDailyMissionSlot(
        kind: HorongMissionKind.recommended,
        levelId: 'ESYS22-15',
        titleKo: title,
        subject: EntranceSubject.science,
        subtitleKo: '상층 기압골과 지상 저기압의 변화 비교하기 · 자료해석 복습 5문제',
      );
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.65)),
              child: Scaffold(
                body: ListView(
                  children: [
                    Wrap(
                      children: [
                        SizedBox(
                          width: 160,
                          child: HorongMissionEnvelopeCard(
                            slot: slot,
                            onOpen: () {},
                            onDone: () {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final label = find.text(slot.envelopeTitleKo);
      expect(label, findsOneWidget);
      expect(t.widget<Text>(label).maxLines, isNull);
      expect(
        t.getSize(find.byType(HorongMissionEnvelopeCard)).height,
        greaterThan(190),
      );
      expect(t.takeException(), isNull);
    },
  );

  test(
    'selected starting unit advances in canonical order and stops at end',
    () async {
      SharedPreferences.setMockInitialValues({});
      final cursor = SubjectMissionCursor(
        await SharedPreferences.getInstance(),
      );
      const lane = 'm2/science/common';
      const ordered = ['one', 'two', 'three', 'four'];
      expect(cursor.resume(lane, ordered), isNull);
      await cursor.didComplete(lane, ordered, 'three');
      expect(cursor.resume(lane, ordered), 'four');
      await cursor.didComplete(lane, ordered, 'four');
      expect(cursor.isFinished(lane), isTrue);
      expect(cursor.resume(lane, ordered), isNull);
      expect(cursor.isFinished('m3/science/common'), isFalse);
    },
  );

  testWidgets(
    'star quote cancellation does not debit; confirmed locked unit debits only once',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final initial = GamificationRepository(prefs).starsOf(StarKind.blue);
      String? completed;
      await t.binding.setSurfaceSize(const Size(1080, 760));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) => Scaffold(
                body: FilledButton(
                  onPressed: () async {
                    completed = await openSubjectMissionSequence(
                      context,
                      ref,
                      grade: LearnerGradeChoice.m1,
                      subject: EntranceSubject.science,
                      day: day,
                    );
                  },
                  child: const Text('미션 실행'),
                ),
              ),
            ),
          ),
        ),
      );
      const key = ValueKey('mission-start-mid_sci_v2_u02');
      Future<void> pick() async {
        await t.tap(find.text('미션 실행'));
        await t.pumpAndSettle();
        await t.ensureVisible(find.byKey(key));
        await t.tap(find.byKey(key));
        await t.pumpAndSettle();
      }

      await pick();
      expect(
        find.textContaining(
          '하늘별 ' + StarEconomy.practiceLessonCost.toString() + '개',
        ),
        findsOneWidget,
      );
      await t.tap(find.text('취소'));
      await t.pumpAndSettle();
      expect(GamificationRepository(prefs).starsOf(StarKind.blue), initial);
      await pick();
      await t.tap(find.byKey(const ValueKey('subject-mission-star-enter')));
      await t.pumpAndSettle();
      expect(find.byType(AssessmentScreen), findsOneWidget);
      expect(
        GamificationRepository(prefs).starsOf(StarKind.blue),
        initial - StarEconomy.practiceLessonCost,
      );
      Navigator.of(t.element(find.byType(AssessmentScreen))).pop();
      await t.pumpAndSettle();
      expect(completed, isNull);
      expect(
        SubjectMissionCursor(
          prefs,
        ).resume('m1/science/common', ['mid_sci_v2_u02']),
        isNull,
      );
    },
  );

  testWidgets(
    'same curriculum pass shows zero, completion advances exactly one unit',
    (t) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.directContentUnlocksV1: [
          LearningPassIds.full('mid_sci_v2_g1'),
        ],
      });
      final prefs = await SharedPreferences.getInstance();
      final initial = GamificationRepository(prefs).starsOf(StarKind.blue);
      String? completed;
      await t.binding.setSurfaceSize(const Size(1080, 760));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) => Scaffold(
                body: FilledButton(
                  onPressed: () async {
                    completed = await openSubjectMissionSequence(
                      context,
                      ref,
                      grade: LearnerGradeChoice.m1,
                      subject: EntranceSubject.science,
                      day: day,
                    );
                  },
                  child: const Text('미션 실행'),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('미션 실행'));
      await t.pumpAndSettle();
      final selected = find.byKey(
        const ValueKey('mission-start-mid_sci_v2_u02'),
      );
      await t.ensureVisible(selected);
      await t.tap(selected);
      await t.pumpAndSettle();
      expect(find.textContaining('하늘별 0개'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('subject-mission-star-enter')));
      await t.pumpAndSettle();
      expect(find.byType(AssessmentScreen), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        final first = find.byKey(const ValueKey('assessment-choice-0'));
        await t.ensureVisible(first);
        await t.tap(first);
        await t.pump();
        await t.tap(first);
        await t.pumpAndSettle();
        final next = find.byKey(const ValueKey('assessment-next'));
        await t.ensureVisible(next);
        await t.tap(next);
        await t.pumpAndSettle();
      }
      final exit = find.byKey(const ValueKey('assessment-exit'));
      await t.ensureVisible(exit);
      await t.tap(exit);
      await t.pumpAndSettle();
      expect(completed, 'mid_sci_v2_u02');
      expect(GamificationRepository(prefs).starsOf(StarKind.blue), initial);
      expect(
        SubjectMissionCursor(
          prefs,
        ).resume('m1/science/common', ['mid_sci_v2_u02', 'mid_sci_v2_u03']),
        'mid_sci_v2_u03',
      );
      await t.tap(find.text('미션 실행'));
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('subject-mission-star-confirm')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('mission-start-mid_sci_v2_u03')),
        findsNothing,
      );
    },
  );
}
