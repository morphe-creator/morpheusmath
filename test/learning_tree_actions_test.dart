import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const subject = LearningPassSubject(
  id: 'test.live',
  title: '개정 과학',
  tier: LearningPassTier.high,
  unitIds: ['group1', 'group2'],
  supportsWorksheet: true,
);

const course = WorksheetCourse(
  id: 'test.live',
  label: '개정 과학',
  gradeLabel: '고1',
  themeColor: 0xFF184080,
);

WorksheetUnitSpec unit(String id) => WorksheetUnitSpec(
  id: id,
  badge: id,
  title: id,
  course: course,
  summary: const [ConceptParagraph('관찰과 예상은 구분해요.')],
  explanation: const [],
  sources: const [
    FixedProblemSource(
      kind: WorksheetProblemKind.practice,
      label: '자료 해석',
      problems: [
        WorksheetProblem(
          kind: WorksheetProblemKind.practice,
          stem: '관찰 결과를 고르세요.',
          choices: ['관찰', '예상'],
          answerIndex: 0,
          difficulty: WorksheetDifficulty.normal,
        ),
      ],
    ),
  ],
);

String? groupOf(String id) => switch (id) {
  'active02' => 'group2',
  'active01' => 'group1',
  _ => null,
};

void main() {
  test(
    'revised lesson order stays intact and foreign IDs cannot enter the tree',
    () {
      final groups = learningTreeWorksheetGroups(subject, [
        unit('active02'),
        unit('foreign'),
        unit('active01'),
      ], passUnitIdOf: groupOf);
      expect(groups.single.units.map((u) => u.id), ['active02', 'active01']);
      expect(
        () => learningTreeWorksheetGroups(subject, [
          unit('active01'),
          unit('active01'),
        ], passUnitIdOf: groupOf),
        throwsStateError,
      );
    },
  );

  test(
    'full pass opens all genuine units but cannot open a foreign ID',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LearningPassStore(prefs);
      expect(store.access(subject, 'group1'), LearningPassAccess.free);
      await store.grantFull(subject);
      expect(store.access(subject, 'group1'), LearningPassAccess.fullPass);
      expect(store.access(subject, 'group2'), LearningPassAccess.fullPass);
      expect(store.access(subject, 'foreign'), LearningPassAccess.locked);
    },
  );

  testWidgets(
    'same toolbar opens scoped exam, document and exact pass benefit',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await t.binding.setSurfaceSize(const Size(420, 800));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: Scaffold(
              body: LearningTreeActions(
                subject: subject,
                loadUnits: (_) async => [
                  unit('active02'),
                  unit('foreign'),
                  unit('active01'),
                ],
                passUnitIdOf: groupOf,
                accent: const Color(0xFF184080),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('worksheetRange-live-test.live')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('rangeApp')), findsOneWidget);
      expect(find.byKey(const ValueKey('rangeWord')), findsNothing);
      expect(find.byKey(const ValueKey('rangeUnit-active01')), findsOneWidget);
      expect(find.byKey(const ValueKey('rangeUnit-foreign')), findsNothing);
      Navigator.of(
        t.element(find.byKey(const ValueKey('rangeCenteredDialog'))),
      ).pop();
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('worksheetMake-live-test.live')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('rangeWord')), findsOneWidget);
      expect(find.byKey(const ValueKey('rangeApp')), findsNothing);
      Navigator.of(
        t.element(find.byKey(const ValueKey('rangeCenteredDialog'))),
      ).pop();
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('learningPassChip_test.live')));
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('learningPassBenefits')),
        findsOneWidget,
      );
      expect(find.textContaining('학습지를 만들 수 있어요'), findsOneWidget);
    },
  );
}
