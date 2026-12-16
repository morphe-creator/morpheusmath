import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor5/presentation/floor5_hub_screen.dart';
import 'package:morpheusmath/features/informatics/data/informatics_catalog.dart';
import 'package:morpheusmath/features/informatics/data/informatics_progress.dart';
import 'package:morpheusmath/features/informatics/data/informatics_worksheet.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_course.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_concept_lesson.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/math_range_mock_setup.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _aibRoot = 'docs/ai_basics_2022_pilot/units/';
final _aibName = RegExp(r'^AIB22-\d{2}(?:\.practice)?\.txt$');

List<String> _aibFixturePaths() => [
  for (final file in Directory(_aibRoot).listSync().whereType<File>())
    if (_aibName.hasMatch(file.uri.pathSegments.last))
      '$_aibRoot${file.uri.pathSegments.last}',
]..sort();

List<String> _aibFixtureIds() => [
  for (final path in _aibFixturePaths())
    if (!path.endsWith('.practice.txt'))
      path.substring(_aibRoot.length, path.length - '.txt'.length),
];

class _PilotBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        for (final path in [
          InformaticsClassroomScreen.conceptAsset,
          InformaticsClassroomScreen.practiceAsset,
          ..._aibFixturePaths(),
        ])
          path: [
            {'asset': path},
          ],
      })!;
    }
    if (key.startsWith('docs/informatics_pilot/') || key.startsWith(_aibRoot)) {
      return ByteData.sublistView(File(key).readAsBytesSync());
    }
    return rootBundle.load(key);
  }
}

Finder keyed(String key) => find.byKey(ValueKey(key));
const aiUnits = {'h3-ai-intro', 'h3-ai-data', 'h3-ai-pred', 'h3-ai-opt'};

Future<void> press(WidgetTester t, Finder target) async {
  expect(target, findsOneWidget);
  await Scrollable.ensureVisible(t.element(target), alignment: 0.5);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

Future<SharedPreferences> _testProgressPreferences() {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AI 기초 도서·성취 기록이 정보 도서와 분리된다', () async {
    final bundle = _PilotBundle();
    final info = await InformaticsCatalog.load(bundle);
    final ai = await InformaticsCatalog.load(
      bundle,
      course: InformaticsCourse.aiBasics,
    );
    expect(info.map((entry) => entry.id), ['INF-01']);
    final fixtureIds = _aibFixtureIds();
    expect(fixtureIds.length, 19);
    expect(fixtureIds, [
      for (var i = 1; i <= fixtureIds.length; i++)
        'AIB22-${i.toString().padLeft(2, '0')}',
    ]);
    expect(ai.map((entry) => entry.id), fixtureIds);
    for (final unit in ai) {
      expect(unit.practice!.questions, hasLength(24));
      expect(informaticsWorksheet(unit).course.label, '인공지능 기초');
    }
    expect(informaticsWorksheet(info.single).course.label, '정보');
    final prefs = await _testProgressPreferences();
    final progress = InformaticsProgress(prefs);
    await progress.finishConcept(ai.first.id);
    await progress.submit(ai.first.id, InformaticsPracticeStage.ox, (
      correct: 9,
      total: 10,
    ));
    expect(progress.conceptDone(info.single.id), isFalse);
    expect(progress.best(info.single.id, InformaticsPracticeStage.ox), isNull);
    expect(progress.conceptDone(ai.first.id), isTrue);
    expect(progress.best(ai.first.id, InformaticsPracticeStage.ox)?.correct, 9);
    expect(
      InformaticsProgress.orbKey(ai.first.id),
      isNot(InformaticsProgress.orbKey(info.single.id)),
    );
  });

  testWidgets('AI 기초 마지막 정리 1~19차시의 요약표가 왼쪽에 표시된다', (t) async {
    await t.binding.setSurfaceSize(const Size(1280, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final units = await t.runAsync(
      () => InformaticsCatalog.load(
        _PilotBundle(),
        course: InformaticsCourse.aiBasics,
      ),
    );
    final initial = units!;
    expect(initial, hasLength(19));
    for (final u in initial) {
      final p = u.concept.lesson.plan!;
      final step = p.steps.last;
      expect(step.title, '마지막 정리');
      final recap = step.beats
          .map((b) => b.figure)
          .whereType<ElemTableFigure>()
          .single;
      expect(recap.rows, hasLength(4));
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: InformaticsConceptLesson(
              key: ValueKey(u.id),
              plan: ElemLessonPlan(
                unitId: p.unitId,
                treeId: p.treeId,
                title: p.title,
                steps: [step],
              ),
              onFinish: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final board = keyed('elem-chalkboard');
      final cell = find.descendant(
        of: board,
        matching: find.text(recap.rows.first.first),
      );
      for (var turn = 0; turn < 6 && cell.evaluate().isEmpty; turn++) {
        final next = keyed('elem-concept-next');
        if (next.evaluate().isEmpty) break;
        await press(t, next);
      }
      expect(cell, findsOneWidget, reason: '${u.id}: 실제 카드에 첫 요약 항목 표시');
      expect(t.getCenter(board).dx, lessThan(640), reason: u.id);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('5층 정보교실에서 고3 인공지능 수학의 기존 지도와 평가를 열고 돌아온다', (t) async {
    await t.binding.setSurfaceSize(const Size(1280, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: InformaticsClassroomScreen.lobbyRoute,
      routes: [
        GoRoute(
          path: InformaticsClassroomScreen.lobbyRoute,
          builder: (_, _) => const Floor5HubScreen(),
        ),
        GoRoute(
          path: InformaticsClassroomScreen.route,
          builder: (_, _) => const InformaticsClassroomScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      DefaultAssetBundle(
        bundle: _PilotBundle(),
        child: ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    await t.pumpAndSettle();
    await press(t, keyed('floor5-informatics-open'));
    expect(keyed('informatics-unit-row-INF-01'), findsOneWidget);
    expect(keyed('floor5-course-informatics'), findsOneWidget);
    expect(keyed('elem-unit-row-h3-ai-intro'), findsNothing);
    await press(t, keyed('floor5-course-ai-basics'));
    expect(keyed('ai-basics-unit-list'), findsOneWidget);
    expect(keyed('informatics-unit-row-AIB22-01'), findsOneWidget);
    expect(keyed('informatics-unit-row-INF-01'), findsNothing);
    await press(t, keyed('informatics-map-AIB22-01-concept'));
    expect(find.byType(InformaticsConceptLesson), findsOneWidget);
    expect(
      t
          .widget<InformaticsConceptLesson>(
            find.byType(InformaticsConceptLesson),
          )
          .plan
          .unitId,
      'AIB22-01',
    );
    await press(t, find.byTooltip('뒤로'));
    await press(t, keyed('informatics-map-AIB22-01-ox'));
    final practice = find.byType(InformaticsPracticeScreen);
    expect(practice, findsOneWidget);
    expect(
      t.widget<InformaticsPracticeScreen>(practice).course,
      InformaticsCourse.aiBasics,
    );
    Navigator.of(t.element(practice)).pop();
    await t.pumpAndSettle();
    expect(keyed('informatics-unit-row-AIB22-01'), findsOneWidget);
    final latestAib = _aibFixtureIds().last;
    await press(t, keyed('informatics-map-$latestAib-concept'));
    final newestLesson = find.byType(InformaticsConceptLesson);
    expect(
      t.widget<InformaticsConceptLesson>(newestLesson).plan.unitId,
      latestAib,
    );
    await press(t, find.byTooltip('뒤로'));

    await press(t, keyed('floor5-course-ai-math'));
    expect(keyed('informatics-unit-list'), findsNothing);
    expect(keyed('informatics-unit-row-AIB22-01'), findsNothing);
    expect(keyed('floor5-course-informatics'), findsOneWidget);
    final map = t.widget<ElemCourseScreen>(find.byType(ElemCourseScreen));
    expect(map.grade, 12);
    expect(map.h3AiOnly, isTrue);
    for (final id in aiUnits) {
      expect(keyed('elem-unit-row-' + id), findsOneWidget);
    }
    expect(keyed('elem-unit-row-h3-comb'), findsNothing);
    expect(keyed('elem-subunit-고3-AI기초-01'), findsOneWidget);
    await press(t, keyed('elem-unit-exam-node-h3-ai-intro'));
    expect(keyed('h3-ai-pick-core'), findsOneWidget);
    expect(keyed('h3-ai-pick-enrichment'), findsOneWidget);
    await press(t, find.text('닫기'));
    await press(t, keyed('math-range-mock-open'));
    final setup = t.widget<MathRangeMockSetup>(find.byType(MathRangeMockSetup));
    expect(setup.groups.map((g) => g.id).toSet(), aiUnits);
    await press(t, find.byTooltip('뒤로'));
    expect(keyed('elem-unit-row-h3-ai-intro'), findsOneWidget);
    await press(t, keyed('floor5-course-informatics'));
    expect(keyed('informatics-unit-row-INF-01'), findsOneWidget);
    expect(keyed('elem-unit-row-h3-ai-intro'), findsNothing);
    await press(t, keyed('floor5-course-ai-math'));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(keyed('informatics-unit-row-INF-01'), findsOneWidget);
    await press(t, find.byTooltip('뒤로'));
    expect(find.byType(Floor5HubScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('고3 수학 본래 입구에서는 다른 단원과 인공지능 수학 범위를 함께 유지한다', (t) async {
    await t.binding.setSurfaceSize(const Size(1200, 760));
    addTearDown(() => t.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: ElemCourseScreen(grade: 12)),
      ),
    );
    await t.pumpAndSettle();
    expect(keyed('elem-unit-row-h3-comb'), findsOneWidget);
    expect(keyed('elem-unit-row-h3-ai-intro'), findsOneWidget);
    await press(t, keyed('math-range-mock-open'));
    final setup = t.widget<MathRangeMockSetup>(find.byType(MathRangeMockSetup));
    expect(setup.groups.map((g) => g.id), containsAll([...aiUnits, 'h3-comb']));
  });
}
