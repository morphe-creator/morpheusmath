import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_development_adapter.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

Finder key(String value) => find.byKey(ValueKey(value));

Future<void> _open(
  WidgetTester tester,
  Finder expectTo,
  Future<void> Function() open,
) async {
  await tester.runAsync(() async {
    await open();
    for (var i = 0; i < 100 && expectTo.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await tester.pump();
    }
  });
  expect(expectTo, findsOneWidget);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('V2 패키지 그림 64개와 실제 16차시의 출제 범위가 일치한다', () async {
    final index = await Earth22DevelopmentIndex.load(rootBundle);
    final delta =
        jsonDecode(
              await rootBundle.loadString(
                '${earth22AssetRoot}duel/earth22_duel_additive_delta.json',
              ),
            )
            as Earth22Json;
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final keys = manifest.listAssets().toSet();
    expect(
      keys.where((k) => k.startsWith(earth22AssetRoot) && k.endsWith('.webp')),
      hasLength(64),
    );
    final units = RevisedScience3F.unitsFor('지구과학').toList();
    expect(units, [for (final id in index.lessonOrder) 'earth22-general:$id']);
    var candidateCount = 0, variants = 0;
    for (final id in index.lessonOrder) {
      final unit = index.units[id]!;
      final route = 'earth22-general:$id';
      final data = earth22DuelCandidates(index, delta, unitIds: {id});
      final fromBank = RevisedScience3F.itemsFor(route);
      candidateCount += fromBank.length;
      expect(fromBank.map((q) => q.id), data.map((q) => q.id));
      expect(
        fromBank.map((q) => q.correctIndex),
        data.map((q) => q.correctIndex),
      );
      final draw = DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: [route],
        count: 10,
        seed: 79,
      );
      expect(draw, hasLength(10), reason: id);
      expect(draw.map((q) => q.id).toSet(), hasLength(10));
      for (final raw in (unit['sourceCards'] as Earth22Json).values) {
        for (final mediaKey in ['image', 'assessmentImage']) {
          final art = raw[mediaKey];
          if (art == null) continue;
          expect(keys, contains(earth22ImagePath(art)));
          if (mediaKey == 'assessmentImage') variants++;
        }
      }
    }
    expect(candidateCount, 185);
    expect(variants, 4);
  });

  testWidgets('과학학습소 실제 지구과학 입구에서 개념과 독립 자료해석을 연다', (t) async {
    await t.binding.setSurfaceSize(const Size(1280, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
        ),
      ),
    );
    await t.pumpAndSettle();
    final card = key('subject-lab-science-지구과학');
    await Scrollable.ensureVisible(t.element(card), alignment: .45);
    await t.pumpAndSettle();
    expect(card.hitTestable(), findsOneWidget);
    await _open(t, key('earth22-general-map'), () => t.tap(card));
    final lesson = key('earth22-unit-EARTH22-01');
    await t.ensureVisible(lesson);
    await t.tap(lesson);
    await t.pumpAndSettle();
    final concept = find.byType(ElemStepConceptView);
    expect(concept, findsOneWidget);
    Navigator.of(t.element(concept)).pop();
    await t.pumpAndSettle();
    final data = key('earth22-map-EARTH22-01-dataPractice');
    await t.ensureVisible(data);
    await t.tap(data);
    await t.pumpAndSettle();
    expect(find.byType(AssessmentScreen), findsOneWidget);
    final quiz = t.widget<AssessmentScreen>(find.byType(AssessmentScreen));
    expect(quiz.heading, '자료해석');
    expect(quiz.items, isNotEmpty);
    expect(quiz.items.first.correctOption, isNotNull);
    expect(find.text('힌트 보기'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
