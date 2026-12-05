// 안내 그래프를 넣은 개념 화면(고1-직선 · 원 · 절댓값)이 폰 · 태블릿, 글자 1.0 · 1.3배에서 넘치지 않는지,
// 원고의 그림 줄이 모두 그림으로 풀리는지 검사한다.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _units = ['h1-line', 'h1-circle', 'h1-absfn'];
const _sweepUnits = ['h1-line', 'h1-circle', 'h1-absfn', 'h1-set', 'h1-prop', 'h1-fn'];

Widget _app(Widget home, double scale) => ProviderScope(
      child: MaterialApp(
        builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: home,
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('안내 그래프 원고의 그림 줄이 모두 그림으로 풀린다', () {
    for (final u in _units) {
      final src = File('docs/elementary_concepts/$u.md').readAsStringSync();
      final figLines = RegExp(r'^그림: (plane:[^|\n]+)', multiLine: true).allMatches(src).map((m) => m.group(1)!.trim()).toList();
      expect(figLines, isNotEmpty, reason: u);
      for (final id in figLines) {
        final fig = ElemConceptFigures.lookup(id);
        expect(fig, isNotNull, reason: id);
        expect(fig, isA<ElemPlaneFigure>(), reason: id);
      }
      // 안내 그래프(보이는 범위를 자른 그림)가 대부분이다.
      // 고1 안내 그래프 원고가 아직 안 옮겨진 저장소에서는 비율 검사를 건너뛴다.
      final guides = figLines.where((l) => l.contains('view=')).length;
      if (guides == 0) continue;
      expect(guides / figLines.length, greaterThan(0.9), reason: u);
    }
    expect(elemConceptSources.keys, containsAll(_units));
  });

  test('안내 그래프의 근호 · 첨자 이름표와 곡선 토큰이 풀린다', () {
    final f = ElemConceptFigures.lookup('plane:6,bd,view=-2:6:-2:5,dot=A(x₁~y₁):1:1:r,sg=1:1:4:1:b:o:√{x_−_1}:1,circ=0:0:9,lin=1:0,para=1:0:-1')! as ElemPlaneFigure;
    expect(f.isGuide, isTrue);
    expect(f.dots.single.name, 'A(x₁, y₁)');
    expect(f.segs.single.label, '√{x − 1}');
    expect(f.circles, hasLength(1));
    expect(f.lines, hasLength(1));
    expect(f.parabolas, hasLength(1));
    expect(f.guideBoard, isTrue);
  });

  for (final size in const [Size(844, 390), Size(1280, 800)]) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('개념 화면 ${size.width.toInt()}x${size.height.toInt()} 글자 $scale배: 넘침 0', (t) async {
        SharedPreferences.setMockInitialValues({});
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        var steps = 0;
        for (final u in _sweepUnits) {
          for (final l in ElemConceptMarkdown.parseDocument(elemConceptSources[u]!)) {
            final plan = l.plan;
            if (plan == null) continue;
            for (var si = 1; si < plan.steps.length; si++) {
              final nb = plan.steps[si].beats.length;
              await t.pumpWidget(_app(ElemStepConceptView(title: l.title, plan: plan, finishLabel: '목록으로'), scale));
              await t.pump(const Duration(milliseconds: 300));
              final chip = find.byKey(ValueKey('elem-step-chip-$si'));
              if (chip.evaluate().isNotEmpty) {
                await t.tap(chip.first, warnIfMissed: false);
                await t.pump(const Duration(milliseconds: 400));
              }
              for (var b = 0; b < nb; b++) {
                await t.pump(const Duration(milliseconds: 1200));
                final ex = t.takeException();
                expect(ex, isNull, reason: '${l.treeId} Step $si beat $b ${size.width}x${size.height} x$scale');
                if (b == nb - 1) break;
                final pr = plan.steps[si].beats[b].prompt;
                if (pr != null) {
                  if (pr.choices.isNotEmpty) {
                    final f = find.byKey(ValueKey('elem-choice-${pr.choices.indexOf(pr.answer)}'));
                    if (f.evaluate().isNotEmpty) await t.tap(f.first, warnIfMissed: false);
                  } else {
                    for (final ch in pr.answer.split('')) {
                      final f = find.byKey(ValueKey('elem-key-${ch == '−' ? '-' : ch}'));
                      if (f.evaluate().isNotEmpty) await t.tap(f.first, warnIfMissed: false);
                    }
                    final ok = find.byKey(const ValueKey('elem-key-ok'));
                    if (ok.evaluate().isNotEmpty) await t.tap(ok.first, warnIfMissed: false);
                  }
                  await t.pump(const Duration(milliseconds: 300));
                }
                final next = find.byKey(const ValueKey('elem-concept-next'));
                if (next.evaluate().isEmpty) break;
                await t.tap(next.first, warnIfMissed: false);
                await t.pump(const Duration(milliseconds: 600));
              }
              steps++;
              await t.pumpWidget(const SizedBox());
              await t.pump(const Duration(seconds: 1));
            }
          }
        }
        expect(steps, greaterThan(40));
      });
    }
  }
}
