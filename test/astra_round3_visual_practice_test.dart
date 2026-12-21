import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'elementary_upper_kit.dart';

const _output = String.fromEnvironment('ASTRA_FIGURE_OUT');
const _boundary = ValueKey('astra-round3-visual-boundary');
ElemStage _lookup(String unitId, String typeId) {
  for (var grade = 1; grade <= 12; grade++) {
    final units = ElemCourses.forGrade(grade)?.units ?? const <ElemUnit>[];
    for (final u in units) {
      if (u.id != unitId) continue;
      for (final tree in u.allTrees) {
        for (final stage in tree.stages) {
          if (stage.typeId == typeId) return stage;
        }
      }
    }
  }
  throw StateError('$unitId $typeId');
}

Future<void> _open(
  WidgetTester tester,
  ElemProblem sample,
  String unit,
  String name,
) async {
  await tester.binding.setSurfaceSize(const Size(920, 414));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final store = await ElemProgressStore.open();
  final tree = ElemTree(
    id: unit,
    title: unit,
    cycle: ElemCycle.foundation,
    achievementCodes: const [],
    summary: '',
    screens: const [],
    stages: [
      ElemStage(
        id: name,
        kind: ElemStageKind.compute,
        title: name,
        seconds: 90,
        typeId: name,
        gen: (_, _) => sample,
      ),
    ],
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: elemTestApp(
        ElemPracticeScreen(
          tree: tree,
          stageIndex: 0,
          store: store,
          questionCount: 1,
          enableSound: false,
          random: Random(0),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final shown = find.byWidgetPredicate(
    (w) => w is ElemFigureView && identical(w.figure, sample.figure),
  );
  expect(shown, findsOneWidget);
  final rect = tester.getRect(shown);
  expect(rect.width, greaterThan(150));
  expect(rect.height, greaterThan(100));
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.right, lessThanOrEqualTo(920));
  expect(rect.bottom, lessThanOrEqualTo(414));
  expect(tester.takeException(), isNull);
  if (_output.isNotEmpty) {
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(_boundary),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      try {
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        await File('$_output/$name.png').writeAsBytes(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        await File('$_output/$name.txt').writeAsString(
          'unit=$unit\n$sample\n' +
              sample.prompt +
              '\nanswer=' +
              sample.answer +
              '\nexplanation=' +
              sample.explanation,
        );
      } finally {
        image.dispose();
      }
    });
  }
  await tester.pumpWidget(const SizedBox.shrink());
}

void main() {
  test('g6-graph transit changes use the bus source and preserve total', () {
    final stage = _lookup('g6-graph', 'E6-GR-01-W');

    for (var seed = 0; seed < 2400; seed++) {
      final before = Random(seed);
      final percents = [
        (4 + before.nextInt(6)) * 5,
        (3 + before.nextInt(4)) * 5,
        (2 + before.nextInt(3)) * 5,
      ];
      percents.add(100 - percents.reduce((a, b) => a + b));
      final total = (3 + before.nextInt(12)) * 20;
      final oldCount = total * (1 + before.nextInt(2)) ~/ 20;
      if (oldCount > total * percents.first ~/ 100) {
        fail("bus source exceeded at seed $seed");
      }
      final problem = stage.gen(Random(seed), 2);
      final fig = problem.figure! as ElemRatioGraphFigure;
      expect(fig.percents, percents);
      expect(fig.labels[0], '버스');
      expect(fig.labels[2], '도보');
      expect(problem.prompt, contains('버스에서 도보로'));
      final n = RegExp(
        r'\d+',
      ).allMatches(problem.prompt).map((m) => int.parse(m[0]!)).toList();
      expect(n.first, total, reason: 'seed $seed');
      final expectedCount = oldCount;
      expect(
        n[1],
        expectedCount,
        reason: 'seed $seed, original $oldCount / supported $expectedCount',
      );
      expect(
        problem.answer,
        '${percents[2] + expectedCount * 100 ~/ total}',
        reason: 'seed $seed',
      );
    }
  });
  final cases =
      <({String unit, String type, int seed, int index, String name})>[
        (
          unit: 'g6-graph',
          type: 'E6-GR-01-W',
          seed: 145,
          index: 2,
          name: 'g6-ratio-transfer-bar',
        ),
        (
          unit: 'g6-graph',
          type: 'E6-GR-01-W',
          seed: 145,
          index: 5,
          name: 'g6-ratio-transfer-pie',
        ),
        (
          unit: 'm2-similar',
          type: 'M2-SIM-03-C',
          seed: 9,
          index: 7,
          name: 'm2-similar-parallel-fraction',
        ),
        (
          unit: 'h1-set',
          type: 'H1-SET-03-K',
          seed: 7,
          index: 3,
          name: 'h1-shaded-venn2',
        ),
        (
          unit: 'h1-set',
          type: 'H1-SET-03-K',
          seed: 7,
          index: 4,
          name: 'h1-shaded-venn3',
        ),
      ];
  for (final item in cases) {
    testWidgets(item.name, (tester) async {
      final p = _lookup(
        item.unit,
        item.type,
      ).gen(Random(item.seed), item.index);
      final f = p.figure;
      if (f is ElemRatioGraphFigure) {
        expect(f.pie, item.index.isOdd);
        expect(f.percents.reduce((a, b) => a + b), 100);
      } else if (f is ElemGeoFigure) {
        expect(
          f.points.map((p) => p.$1).toSet(),
          containsAll('ABCDEF'.split('')),
        );
        expect(f.sideLabels.map((r) => r.$3), contains('?'));
        expect(p.answer, contains('/'));
      } else if (f is ElemVennFigure) {
        expect(f.sets.length, item.index == 3 ? 2 : 3);
        expect(f.shaded, isNotEmpty);
        expect(f.regionCodes, containsAll(f.shaded));
        expect(p.choices!.where((c) => c == p.answer), hasLength(1));
      } else {
        fail('sample lacks expected figure');
      }
      await _open(tester, p, item.unit, item.name);
    });
  }
}
