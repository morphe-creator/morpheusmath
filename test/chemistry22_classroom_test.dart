import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/chemistry22/chemistry22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Finder k(String value) => find.byKey(ValueKey(value));

Future<void> asyncOpen(
  WidgetTester t,
  Finder target,
  Future<void> Function() action,
) async {
  await t.runAsync(() async {
    await action();
    await t.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 100 && target.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  expect(target, findsOneWidget);
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('화학 전 범위 15차시, 366문항, 53개 개념 확인 및 23장 디코딩', () async {
    final assets = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets().toSet();
    final used = <String>{};
    final trees = <String>{};
    final totals = [0, 0, 0, 0];
    var checks = 0;
    var free = 0;
    var feedbackCount = 0;
    for (var n = 1; n <= 15; n++) {
      final id = chemistry22Id(n);
      final unit = await loadChemistry22Unit(rootBundle, id, assets);
      expect(trees.add(unit.plan.treeId), isTrue, reason: id);
      final beats = unit.plan.steps.expand((s) => s.beats).toList();
      checks += beats.where((b) => b.prompt != null).length;
      free += beats.where((b) => b.prompt?.isOpenChoice ?? false).length;
      final figures = beats
          .map((b) => b.figure)
          .whereType<ElemExternalFigure>()
          .toList();
      expect(figures, isNotEmpty, reason: id);
      used.addAll(figures.map((f) => f.args.first));
      feedbackCount += unit.feedback.length;
      for (final source in unit.bank.sources.values) {
        if (source.image case final art?) used.add(art);
      }
      for (final (index, stage) in PracticeStage.values.indexed) {
        final items = unit.items(stage, round: 3);
        expect(items, isNotEmpty, reason: '$id/${stage.name}');
        if (stage == PracticeStage.ox) {
          totals[index] += unit.bank.statementPool(stage).length;
          expect(items, hasLength(10));
          expect(items.where((x) => x.isTrue), hasLength(5));
          expect(
            items
                .where((x) => !x.isTrue)
                .every((x) => x.correction!.isNotEmpty),
            isTrue,
          );
        } else {
          totals[index] += items.length;
          for (final q in unit.bank.pool(stage)) {
            expect(
              q.sourceId!.startsWith('R'),
              stage == PracticeStage.practicalTwo,
            );
          }
          expect(
            items.every(
              (x) => x.options.length == 5 && x.correctOption != null,
            ),
            isTrue,
          );
        }
      }
    }
    expect(totals, [172, 58, 67, 69]);
    expect(checks, 53);
    expect(free, greaterThan(0));
    expect(feedbackCount, 154);
    expect(used, hasLength(23));
    for (final path in used) {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(400), reason: path);
      frame.image.dispose();
      codec.dispose();
    }
    final ph = await loadChemistry22Unit(rootBundle, 'CHEM22-12', assets);
    final graph = ph.bank.sources['S1']!;
    expect(graph.image, endsWith('_data.webp'));
    expect(graph.body.join(), isNot(contains('(1,3)')));
    expect(ph.alts['S1'], contains('(1,3)'));
  });

  testWidgets('과학 칠판에서 화학 1차시의 개념 대화와 OX가 열림', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.binding.setSurfaceSize(const Size(1280, 750));
    addTearDown(() => t.binding.setSurfaceSize(null));
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await t.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ClassroomHubScreen.science()),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('중고등 과학학습소'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));
    await t.pumpAndSettle();
    final card = k('subject-lab-science-화학');
    await t.ensureVisible(card);
    final directOx = k('chemistry22-map-CHEM22-01-ox');
    await asyncOpen(t, directOx, () => t.tap(card));
    await asyncOpen(t, find.byType(AssessmentScreen), () => t.tap(directOx));
    expect(
      t.widget<AssessmentScreen>(find.byType(AssessmentScreen)).items,
      hasLength(10),
    );
    Navigator.of(t.element(find.byType(AssessmentScreen))).pop();
    await t.pumpAndSettle();
    final first = k('chemistry22-unit-CHEM22-01');
    await asyncOpen(t, k('chemistry22-concept'), () => t.tap(first));
    await t.tap(k('chemistry22-concept'));
    await t.pumpAndSettle();
    expect(find.byType(ElemStepConceptView), findsOneWidget);
    Navigator.of(t.element(find.byType(ElemStepConceptView))).pop();
    await t.pumpAndSettle();
    await t.tap(k('chemistry22-stage-ox'));
    await t.pumpAndSettle();
    expect(
      t.widget<AssessmentScreen>(find.byType(AssessmentScreen)).items,
      hasLength(10),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('분자 구조 차시의 모빌에서 분자를 바꾸고 비공유 전자쌍을 제어한다', (t) async {
    await t.binding.setSurfaceSize(const Size(1100, 820));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final first = k('chemistry22-unit-CHEM22-01');
    await asyncOpen(
      t,
      first,
      () => t.pumpWidget(const MaterialApp(home: Chemistry22Classroom())),
    );
    final list = find.descendant(
      of: k('chemistry22-unit-list'),
      matching: find.byType(Scrollable),
    );
    final sixth = k('chemistry22-unit-CHEM22-06');
    await t.scrollUntilVisible(sixth, 220, scrollable: list);
    await t.ensureVisible(sixth);
    await t.pumpAndSettle();
    await asyncOpen(t, k('chemistry22-molecule-lab'), () => t.tap(sixth));
    await t.tap(k('chemistry22-molecule-lab'));
    await t.pumpAndSettle();
    expect(find.text('호롱이의 분자 모빌'), findsOneWidget);
    await t.tap(find.byType(DropdownButton<int>));
    await t.pumpAndSettle();
    await t.tap(find.text('H₂O').last);
    await t.pumpAndSettle();
    expect(find.textContaining('비공유 전자쌍 2개'), findsOneWidget);
    await t.tap(find.byType(FilterChip));
    await t.pumpAndSettle();
    expect(t.widget<FilterChip>(find.byType(FilterChip)).selected, isFalse);
    await t.ensureVisible(find.byTooltip('오른쪽으로 돌리기'));
    await t.tap(find.byTooltip('오른쪽으로 돌리기'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
