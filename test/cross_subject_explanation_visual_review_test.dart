import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/social/data/social_concept_sources.g.dart';

import 'career_preview_asset_fixture.dart';

Iterable<ElemFigure> figures(String unit) =>
    ElemConceptMarkdown.parseDocument(elemConceptSources[unit]!)
        .expand((doc) => doc.plan!.steps)
        .expand((step) => step.beats)
        .map((beat) => beat.figure)
        .nonNulls;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('초등 막대그래프의 실물 눈금과 개념을 함께 확인한다', () {
    final bar = figures('g4-bar').whereType<ElemBarGraphFigure>().singleWhere(
      (f) => f.labels.contains('봄'),
    );
    expect(bar.step, 2);
    expect(bar.unit, '명');
    expect(bar.values[bar.labels.indexOf('봄')] ~/ bar.step, 4);
    expect(
      figures('g4-bar')
          .whereType<ElemBarGraphFigure>()
          .firstWhere((f) => f.labels.contains('사과'))
          .step,
      1,
    );
  });

  test('이차함수 교점과 유리함수의 빠진 점을 서로 다른 그래프로 표현한다', () {
    final q = figures('h1-equation').whereType<ElemPlaneFigure>();
    expect(
      q.any((f) => f.caption.contains('x축 위 교점') && f.parabolas.length == 1),
      isTrue,
    );
    expect(
      q.any((f) => f.caption.contains('점 (1, 4)') && f.lines.length == 1),
      isTrue,
    );
    final hole = figures('h1-fn').whereType<ElemPlaneFigure>().singleWhere(
      (f) => f.caption.contains('빈 원 (−2, 2)'),
    );
    expect(hole.dots.single.hollow, isTrue);
    expect((hole.dots.single.x, hole.dots.single.y), (-2.0, 2.0));
    expect(hole.lines, hasLength(1));
  });

  test('개념 그래프 2개는 평가 그림과 구분되고 실제 파일을 읽는다', () async {
    useCareerSourceAssetsIfRequested();
    final assets = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets().toSet();
    const examples = {
      'ME22-06': 'ME22-06_C1_vapor_pressure_concept.webp',
      'RW22-03': 'RW22-03_C1_titration_worked_graph.webp',
    };
    for (final e in examples.entries) {
      final unit = await loadPhysics22Unit(rootBundle, e.key, assets);
      final figures = unit.plan.steps
          .expand((s) => s.beats)
          .map((b) => b.figure);
      final figure = figures.whereType<ElemExternalFigure>().singleWhere(
        (f) => f.args.first.endsWith(e.value),
      );
      final path = figure.args.first;
      expect(unit.images.values, isNot(contains(path)));
      expect(figures.whereType<ElemTableFigure>(), isNotEmpty);
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 768);
      frame.image.dispose();
      codec.dispose();
    }
  });

  test('통합사회2 평화 표는 관찰 기간과 구조 변화의 근거를 구분한다', () {
    final plan = ElemConceptMarkdown.parseDocument(
      socialConceptSources['INT2-12']!,
    ).single.plan!;
    final evidence = plan.steps
        .expand((s) => s.beats)
        .map((b) => b.figure)
        .whereType<ElemTableFigure>()
        .singleWhere((f) => f.caption == '가상 분쟁 이후 관찰');
    expect(evidence.rows.first.first, contains('직접 충돌 0건'));
    final answer = plan.steps
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .nonNulls
        .singleWhere((p) => p.question.contains('소극적 평화의 단서'))
        .answer;
    expect(answer, contains('직접 충돌이 관찰되지 않은 기간에도'));
    final recap = plan.steps.last;
    expect(recap.title, '마지막 정리');
    final recapTable = recap.beats
        .map((b) => b.figure)
        .whereType<ElemTableFigure>()
        .single;
    expect(recapTable.rows, hasLength(3));
  });
  test('사회 해설 보강은 기준과 결론을 구별하고 기존 정답 키를 유지한다', () {
    Map<String, dynamic> item(String number, String itemId) {
      final all =
          jsonDecode(
                File(
                  'assets/social/int2/INT2-${number}_exam_v2.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      return all.values
          .whereType<List<dynamic>>()
          .expand((p) => p)
          .whereType<Map<String, dynamic>>()
          .singleWhere((q) => q['id'] == itemId);
    }

    final finance = item('09', 'INT2-09-R2-06');
    expect(finance['correctIndex'], 2);
    expect(finance['why'], contains('3일째에 팔면 13일째'));
    final access = item('12', 'INT2-12-R2-08');
    expect(access['correctIndex'], 2);
    expect(access['why'], contains('실제 지원이 이루어졌는지'));
    final share = item('07', 'INT2-07-R2-09');
    expect(share['correctIndex'], 0);
    expect(share['why'], contains('분모가 더 빠르게'));
  });
}
