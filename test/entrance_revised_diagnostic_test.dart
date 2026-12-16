import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_revised_course_result.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_revised_course.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_science_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_social_selection.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_open.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_select_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_course_screen.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_unit_map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SourceBundle extends CachingAssetBundle {
  static const _dirs = [
    'assets/science/biological_inheritance_2022',
    'assets/science/biology_v7',
    'assets/science/cell_metabolism_2022',
    'assets/science/chemistry_2022',
    'assets/science/earth22_general',
    'assets/science/earth_system_science_2022',
    'assets/science/eq22_preview',
    'assets/science/matter_energy_2022',
    'assets/science/physics_2022',
    'assets/science/reaction_world_2022',
    'assets/social/electives_2022',
    'assets/social/sac',
  ];

  static final _assets = {
    for (final dir in _dirs)
      for (final file in Directory(
        dir,
      ).listSync(recursive: true).whereType<File>())
        file.path.replaceAll('\\', '/'): [
          {'asset': file.path.replaceAll('\\', '/')},
        ],
  };
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin')
      return const StandardMessageCodec().encodeMessage(_assets)!;
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

String _fingerprint(EntranceSessionItem item) =>
    '${item.question}|${item.passage}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'elementary core matches the revised grade and uses all six units twice',
    () {
      for (final grade in LearnerGradeChoice.values.where(
        (g) => g.isElementary,
      )) {
        for (final subject in [
          EntranceSubject.science,
          EntranceSubject.social,
        ]) {
          final courseIds = subject == EntranceSubject.science
              ? ElemScienceCourses.byGrade(
                  grade.index + 1,
                )?.units.map((u) => u.id).toSet()
              : ElemSocialCourses.byGrade(
                  grade.index + 1,
                )?.units.map((u) => u.id).toSet();
          final select = subject == EntranceSubject.science
              ? selectEntranceScienceItems
              : selectEntranceSocialItems;
          for (var seed = 0; seed < 10; seed++) {
            final items = select(
              grade: grade,
              questionCount: 12,
              random: Random(seed),
            );
            if (courseIds == null) {
              expect(items, isEmpty);
              continue;
            }
            expect(items, hasLength(12), reason: '$grade $subject');
            for (final id in courseIds) {
              expect(
                items.where((i) => i.unitOpenId == id),
                hasLength(2),
                reason: id,
              );
            }
            expect(items.map(_fingerprint).toSet(), hasLength(12));
            for (final item in items) {
              expect(
                item.correctIndex,
                inInclusiveRange(0, item.choices.length - 1),
              );
              final original = subject == EntranceSubject.science
                  ? ElemScienceCourses.unitById(item.levelId)!.allProblems
                        .where((q) => item.question.endsWith(q.prompt))
                        .map((q) => q.correctText)
                  : ElemSocialCourses.unitById(item.levelId)!.problems
                        .where((q) => item.question.endsWith(q.prompt))
                        .map((q) => q.correctText);
              expect(original, contains(entranceCorrectAnswerText(item)));
            }
          }
        }
      }
    },
  );

  test(
    'grade setting alone never samples the selected high-school courses',
    () {
      for (final grade in [
        LearnerGradeChoice.h1,
        LearnerGradeChoice.h2,
        LearnerGradeChoice.h3,
      ]) {
        final science = selectEntranceScienceItems(
          grade: grade,
          questionCount: 12,
          random: Random(3),
        );
        final social = selectEntranceSocialItems(
          grade: grade,
          questionCount: 12,
          random: Random(3),
        );
        expect(
          science.where((i) => i.levelId.startsWith('SCI1-')),
          hasLength(6),
        );
        expect(
          science.where((i) => i.levelId.startsWith('SCI2-')),
          hasLength(6),
        );
        expect(
          social.where((i) => i.levelId.startsWith('rev-social:INT1-')),
          hasLength(6),
        );
        expect(
          social.where((i) => i.levelId.startsWith('rev-social:INT2-')),
          hasLength(6),
        );
      }
    },
  );

  test(
    'unanswered scores and weak hints are excluded; numeric options compare by index',
    () {
      const item = EntranceSessionItem(
        levelId: 'first',
        titleKo: '표본',
        laneTitle: '과학',
        area: EntranceArea.science,
        kind: EntranceItemKind.mc,
        question: '숫자 고르기',
        choices: ['1', '2'],
        correctIndex: 0,
      );
      const skipped = EntranceSessionItem(
        levelId: 'second',
        titleKo: '빈 문항',
        laneTitle: '과학',
        area: EntranceArea.science,
        kind: EntranceItemKind.mc,
        question: '둘째 문제',
        choices: ['1', '2'],
        correctIndex: 0,
      );
      expect(gradeEntranceItem(item, '1'), isFalse);
      final result = buildEntrancePaperResult(
        items: [item, skipped],
        answers: ['0', null],
        startStep: const EntranceStartStep(grade: LearnerGradeChoice.e3),
      );
      expect(result.itemScores.map((i) => i.levelId), ['first']);
      expect(result.areas.single.total, 1);
      expect(result.score, 100);
      expect(result.weakItemScores, isEmpty);
    },
  );

  test('no sample refills a small bank by repeating questions', () {
    expect(
      evenSampleByKey(
        [1, 2],
        keyOf: (i) => 'one',
        targetCount: 12,
        random: Random(1),
      ),
      hasLength(2),
    );
  });

  for (final course in entranceRevisedCourses) {
    test(
      '${course.label}: live named bank supplies a self-contained 12-item paper',
      () async {
        final pool = await loadEntranceRevisedCoursePool(
          _SourceBundle(),
          course,
          random: Random(4),
        );
        final items = selectEntranceRevisedCourseItems(pool, random: Random(7));
        expect(items, hasLength(12));
        expect(items.map(_fingerprint).toSet(), hasLength(12));
        expect(
          items.map((i) => i.unitOpenId).toSet(),
          hasLength(min(12, pool.map((i) => i.unitOpenId).toSet().length)),
        );
        expect(
          items.every(
            (i) => i.laneTitle == course.label && i.correctIndex != null,
          ),
          isTrue,
        );
        expect(pool.where((i) => i.choices.length > 2), isNotEmpty);
      },
    );
  }

  testWidgets(
    'lobby subject selector launches a named paper without writing common progress or hints',
    (t) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.learnerSchoolGrade: 'h2',
      });
      final prefs = await SharedPreferences.getInstance();
      final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        DefaultAssetBundle(
          bundle: _SourceBundle(),
          child: ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: const MaterialApp(home: EntranceSubjectSelectScreen()),
          ),
        ),
      );
      final picker = find.byKey(const ValueKey('entrance-pick-revised-course'));
      await t.ensureVisible(picker);
      await t.tap(picker);
      await t.pumpAndSettle();
      await t.tap(find.text('세계시민과 지리'));
      await t.runAsync(() async {
        for (var i = 0; i < 90 && find.text('정답 확인').evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await t.pump();
        }
      });
      await t.pumpAndSettle();
      expect(find.text('세계시민과 지리 선택 진단'), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        final option = find.text('1.');
        await t.ensureVisible(option);
        await t.tap(option);
        await t.pump();
        await t.tap(find.text('정답 확인'));
        await t.pump();
        await t.tap(find.text(i == 11 ? '제출' : '다음'));
        await t.pumpAndSettle();
      }
      expect(find.text('세계시민과 지리 진단 결과'), findsOneWidget);
      expect(find.textContaining('응답 12문항'), findsOneWidget);
      expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, before);
    },
  );

  testWidgets('elementary weak unit link opens the actual revised unit', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final science = ElemScienceCourses.grade1.units.first;
    final social = ElemSocialCourses.grade3.units.first;
    await t.binding.setSurfaceSize(const Size(1280, 820));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => tryOpenEntranceUnit(context, science.id),
                    child: const Text('과학 약한 단원'),
                  ),
                  TextButton(
                    onPressed: () => tryOpenEntranceUnit(context, social.id),
                    child: const Text('사회 약한 단원'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('과학 약한 단원'));
    await t.pumpAndSettle();
    expect(
      t
          .widget<ElemScienceCourseScreen>(find.byType(ElemScienceCourseScreen))
          .focusUnitId,
      science.id,
    );
    Navigator.of(t.element(find.byType(ElemScienceCourseScreen))).pop();
    await t.pumpAndSettle();
    await t.tap(find.text('사회 약한 단원'));
    await t.pumpAndSettle();
    expect(
      t
          .widget<ElemSocialUnitMapScreen>(find.byType(ElemSocialUnitMapScreen))
          .unit
          .id,
      social.id,
    );
  });

  test('math diagnostic also excludes an explicit timeout blank', () {
    final result = scoreEntranceMathPaper(
      items: const [
        EntranceMathSessionItem(
          levelId: 'math-a',
          laneTitle: '연산',
          tabName: '초등',
          titleKo: '연산',
          question: '1+1',
          answer: '2',
          explanation: '',
          correct: true,
          userAnswer: '2',
        ),
        EntranceMathSessionItem(
          levelId: 'math-b',
          laneTitle: '도형',
          tabName: '초등',
          titleKo: '도형',
          question: '3+1',
          answer: '4',
          explanation: '',
          correct: false,
          userAnswer: '',
        ),
      ],
      stampedGrade: LearnerGradeChoice.e3,
    );
    expect(result.areas.single.total, 1);
    expect(result.weakItemScores, isEmpty);
    expect(result.firstMissionLevelId, 'math-a');
  });

  for (final (course, id, screen) in [
    (entranceRevisedCourses.first, 'WCG-01', SocialConceptDialogueScreen),
    (
      entranceRevisedCourses.firstWhere((c) => c.label == '지구시스템과학'),
      'ESYS22-01',
      ElemStepConceptView,
    ),
  ]) {
    testWidgets('${course.label} report opens first revised concept exactly', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        DefaultAssetBundle(
          bundle: _SourceBundle(),
          child: ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              home: RevisedCourseDiagnosticResultScreen(
                course: course,
                result: EntranceSubjectResult(
                  score: 0,
                  verdict: EntranceVerdict.below,
                  areas: const [],
                  startStep: const EntranceStartStep(
                    grade: LearnerGradeChoice.h2,
                  ),
                  completedAt: DateTime(2026),
                  itemScores: [
                    EntranceMathItemScore(
                      levelId: id,
                      correct: false,
                      titleKo: '보완 단원',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('보완 단원'));
      await t.runAsync(() async {
        for (var i = 0; i < 85 && find.byType(screen).evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await t.pump();
        }
      });
      await t.pumpAndSettle();
      final opened = t.widget(find.byType(screen));
      expect(
        opened is SocialConceptDialogueScreen
            ? opened.plan.unitId
            : (opened as ElemStepConceptView).plan.unitId,
        id,
      );
    });
  }
}
