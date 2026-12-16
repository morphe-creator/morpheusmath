import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_shapes_measure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';

final _objectLabels = {
  for (final o in ElemEverydayObject.values) o.labelKo,
};

List<ElemEverydayObject> _objectsIn(ElemFigure? f) => switch (f) {
      ElemObjectsFigure(:final items) => items,
      _ => const [],
    };

bool _mentionsObject(String text) => _objectLabels.any(text.contains);

void main() {
  test('일상 물건 이름과 모양이 서로 다르다', () {
    final labels = [for (final o in ElemEverydayObject.values) o.labelKo];
    expect(labels.toSet().length, labels.length);
    expect(ElemEverydayObject.values.length, 27);
    expect(ElemEverydayObject.pencilCase.shape, ElemShape.box);
    expect(ElemEverydayObject.pencilHolder.shape, ElemShape.cylinder);
    expect(ElemEverydayObject.trafficSign.labelKo, '세모 표지판');
    expect(ElemEverydayObject.byLabel('필통'), ElemEverydayObject.pencilCase);
    expect(ElemEverydayObject.byLabel('연필꽂이 통'), ElemEverydayObject.pencilHolder);
    expect(ElemEverydayObject.byLabel('세모 표지판'), ElemEverydayObject.trafficSign);
    expect(ElemEverydayObject.watermelon.shape, ElemShape.sphere);
    expect(ElemEverydayObject.notebook.shape, ElemShape.square);
  });

  test('초1 도형 단계 ID와 유형 ID는 그대로다', () {
    expect(unitSolids.id, 'g1-shape3d');
    expect(unitSolids.trees.map((t) => t.id).toList(), ['초1-모양-01', '초1-모양-02']);
    expect(unitSolids.applied.id, '초1-모양-응용');
    expect(unitSolids.trees[0].stages.single.id, '초1-모양-01/compute');
    expect(unitSolids.trees[0].stages.single.typeId, 'E1-SH3-01-C');
    expect(unitSolids.trees[1].stages.single.id, '초1-모양-02/compute');
    expect(unitSolids.trees[1].stages.single.typeId, 'E1-SH3-02-C');
    expect(unitSolids.applied.stages.map((s) => s.id).toList(), [
      '초1-모양-응용/blank',
      '초1-모양-응용/reverse',
      '초1-모양-응용/mix',
      '초1-모양-응용/twostep',
      '초1-모양-응용/speed',
    ]);
    expect(unitSolids.applied.stages.map((s) => s.typeId).toList(), [
      'E1-SH3X-A1',
      'E1-SH3X-A2',
      'E1-SH3X-A3',
      'E1-SH3X-A4',
      'E1-SH3X-A5',
    ]);
    expect(unitShapeTime.id, 'g1-shapetime');
    expect(unitShapeTime.trees[0].id, '초1-모양시각-01');
    expect(unitShapeTime.trees[0].stages.single.id, '초1-모양시각-01/compute');
    expect(unitShapeTime.trees[0].stages.single.typeId, 'E1-SH2-01-C');
    expect(unitShapeTime.applied.id, '초1-모양시각-응용');
    expect(unitShapeTime.applied.stages.map((s) => s.id).toList(), [
      '초1-모양시각-응용/blank',
      '초1-모양시각-응용/reverse',
      '초1-모양시각-응용/mix',
      '초1-모양시각-응용/twostep',
      '초1-모양시각-응용/speed',
    ]);
    expect(unitShapeTime.applied.stages.map((s) => s.typeId).toList(), [
      'E1-SH2X-A1',
      'E1-SH2X-A2',
      'E1-SH2X-A3',
      'E1-SH2X-A4',
      'E1-SH2X-A5',
    ]);
  });

  test('개념 화면의 물건 질문은 그림과 정답이 맞다', () {
    final find = unitSolids.trees.firstWhere((t) => t.id == '초1-모양-01');
    final check = find.screens.last.check!;
    expect(check.choices[check.answerIndex], '공 모양');
    final melon = find.screens.last.figure as ElemObjectsFigure;
    expect(melon.items, [ElemEverydayObject.watermelon]);
    expect(melon.items.single.shape, ElemShape.sphere);

    final intro = find.screens.first.figure as ElemObjectsFigure;
    expect(intro.items, [
      ElemEverydayObject.dice,
      ElemEverydayObject.drinkCan,
      ElemEverydayObject.soccerBall,
    ]);
    expect(intro.items.map((o) => o.shape).toList(), [
      ElemShape.box,
      ElemShape.cylinder,
      ElemShape.sphere,
    ]);
  });

  test('모양을 묻는 물건 문항은 그림이 있고 정답이 그림과 같다', () {
    final stages = <ElemStage>[
      ...[for (final t in unitSolids.allTrees) ...t.stages],
      unitShapeTime.trees.first.stages.single,
      unitShapeTime.applied.stages.last, // speed 에 평면 모양 문항이 섞여 있다
    ];
    var objectProblems = 0;
    for (final stage in stages) {
      final set = stage.buildSet(Random(20261130), count: 80);
      for (final p in set) {
        if (p.figure is ElemClockFigure) continue;
        final fromFigure = _objectsIn(p.figure);
        final fromChoices = [for (final f in p.choiceFigures ?? const <ElemFigure>[]) ..._objectsIn(f)];
        final used = [...fromFigure, ...fromChoices];
        final mentions = _mentionsObject(p.prompt) || (p.choices?.any(_mentionsObject) ?? false);
        if (!mentions && used.isEmpty) continue;
        expect(used, isNotEmpty, reason: '${stage.id} 글만 있는 물건 문항: ${p.prompt}');
        objectProblems++;
        expect(p.prompt.contains('교통 표지판(세모)'), isFalse);

        if (p.prompt.contains('어떤 모양일까요?') || p.prompt.contains('겉모양은 어떤 모양일까요?')) {
          expect(fromFigure, hasLength(1), reason: p.prompt);
          expect(p.answer, fromFigure.single.shape.labelKo, reason: p.prompt);
          expect(p.prompt.contains(fromFigure.single.labelKo), isTrue, reason: p.prompt);
        }

        if (p.prompt.contains('다음 물건 중에서') && p.prompt.contains('몇 개')) {
          expect(fromFigure.length, inInclusiveRange(4, 6), reason: p.prompt);
          late ElemShape target;
          if (p.prompt.contains('상자 모양')) {
            target = ElemShape.box;
          } else if (p.prompt.contains('둥근기둥 모양')) {
            target = ElemShape.cylinder;
          } else if (p.prompt.contains('공 모양')) {
            target = ElemShape.sphere;
          } else if (p.prompt.contains('삼각형 모양')) {
            target = ElemShape.triangle;
          } else if (p.prompt.contains('사각형 모양')) {
            target = ElemShape.square;
          } else if (p.prompt.contains('원 모양')) {
            target = ElemShape.circle;
          } else {
            fail('모양을 알 수 없는 세기 문항: ${p.prompt}');
          }
          expect(p.answer, '${fromFigure.where((o) => o.shape == target).length}', reason: p.prompt);
        }

        if (p.choiceFigures != null) {
          expect(p.choiceFigures!.length, p.choices!.length);
          for (var i = 0; i < p.choices!.length; i++) {
            final items = _objectsIn(p.choiceFigures![i]);
            expect(items, hasLength(1), reason: p.prompt);
            expect(items.single.labelKo, p.choices![i], reason: p.prompt);
          }
          if (p.prompt == '모양이 다른 하나는?') {
            final shapes = [for (final f in p.choiceFigures!) _objectsIn(f).single.shape];
            final ans = ElemEverydayObject.byLabel(p.answer);
            expect(shapes.where((s) => s == ans.shape).length, 1, reason: '${p.choices} ${p.answer}');
            expect(shapes.toSet().length, 2, reason: p.choices.toString());
          }
          if (p.prompt.contains('물건은?') || p.prompt.endsWith('것은?')) {
            final ans = ElemEverydayObject.byLabel(p.answer);
            if (p.prompt.contains('평평한 면만') || p.prompt.contains('뾰족한 부분이 있는 모양은?')) {
              expect(ans.shape, ElemShape.box, reason: p.prompt);
            }
            if (p.prompt.contains('어느 쪽으로 굴려도')) {
              expect(ans.shape, ElemShape.sphere, reason: p.prompt);
            }
            if (p.prompt.contains('눕히면 굴러가고')) {
              expect(ans.shape, ElemShape.cylinder, reason: p.prompt);
            }
            if (p.prompt.contains('뾰족한 곳이 3군데')) {
              expect(ans.shape, ElemShape.triangle, reason: p.prompt);
            }
            if (p.prompt.contains('뾰족한 곳이 4군데')) {
              expect(ans.shape, ElemShape.square, reason: p.prompt);
            }
            if (p.prompt.contains('뾰족한 곳이 없고 둥근')) {
              expect(ans.shape, ElemShape.circle, reason: p.prompt);
            }
          }
        }
      }
    }
    expect(objectProblems, greaterThan(80));
  });

  testWidgets('물건 아이콘을 그리고 미리보기 PNG를 남긴다', (tester) async {
    final font = File('test/fonts/NanumBarunGothicBold.ttf');
    if (font.existsSync()) {
      final loader = FontLoader('Roboto');
      loader.addFont(Future<ByteData>.value(ByteData.sublistView(font.readAsBytesSync())));
      await loader.load();
    }
    final dir = Directory('_logs/elem1_shape_objects');
    dir.createSync(recursive: true);

    Future<void> shot(String name, Widget child, {Size size = const Size(1100, 900)}) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(size);
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFFFFFDF8),
            body: Center(child: RepaintBoundary(key: key, child: ColoredBox(color: const Color(0xFFFFFDF8), child: child))),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        return bytes!.buffer.asUint8List();
      });
      expect(png, isNotNull);
      File('${dir.path}/$name.png').writeAsBytesSync(png!);
    }

    Widget labeled(ElemFigure figure, {double w = 720, double h = 280}) => SizedBox(
          width: w,
          height: h,
          child: ElemFigureView(figure),
        );

    await shot(
      'all_objects',
      labeled(ElemObjectsFigure(ElemEverydayObject.values.toList()), w: 1040, h: 860),
      size: const Size(1100, 920),
    );
    await shot(
      'box_objects',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.dice,
        ElemEverydayObject.tissueBox,
        ElemEverydayObject.giftBox,
        ElemEverydayObject.pencilCase,
        ElemEverydayObject.fridge,
      ])),
    );
    await shot(
      'cylinder_objects',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.drinkCan,
        ElemEverydayObject.toiletPaper,
        ElemEverydayObject.glueStick,
        ElemEverydayObject.drum,
        ElemEverydayObject.pencilHolder,
      ])),
    );
    await shot(
      'sphere_objects',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.soccerBall,
        ElemEverydayObject.marble,
        ElemEverydayObject.watermelon,
        ElemEverydayObject.basketball,
        ElemEverydayObject.baseball,
      ])),
    );
    await shot(
      'triangle_objects',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.setSquare,
        ElemEverydayObject.sandwich,
        ElemEverydayObject.triangleKimbap,
        ElemEverydayObject.trafficSign,
      ])),
    );
    await shot(
      'square_objects',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.notebook,
        ElemEverydayObject.window,
        ElemEverydayObject.frame,
        ElemEverydayObject.sketchbook,
      ])),
    );
    await shot(
      'circle_objects',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.coin,
        ElemEverydayObject.plate,
        ElemEverydayObject.clock,
        ElemEverydayObject.button,
      ])),
    );
    await shot(
      'pencil_case_and_holder',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.pencilCase,
        ElemEverydayObject.pencilHolder,
      ]), w: 420, h: 260),
      size: const Size(520, 360),
    );
    await shot(
      'count_row_sample',
      labeled(const ElemObjectsFigure([
        ElemEverydayObject.pencilCase,
        ElemEverydayObject.soccerBall,
        ElemEverydayObject.drinkCan,
        ElemEverydayObject.giftBox,
        ElemEverydayObject.watermelon,
      ]), w: 900, h: 260),
    );

    for (final o in ElemEverydayObject.values) {
      await shot(
        'item_${o.name}',
        labeled(ElemObjectsFigure([o]), w: 220, h: 240),
        size: const Size(280, 300),
      );
    }

    expect(dir.listSync().whereType<File>().length, greaterThanOrEqualTo(27 + 8));
  });
}
