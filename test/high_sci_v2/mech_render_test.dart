// 모든 단원의 모든 화면(확인 퀴즈 보기별 피드백 포함)을 태블릿 1280×800 · 1280×720, 폰 가로 960×540 · 915×412 · 800×360 으로 렌더해 overflow·잘림 0 검사.
// 과목별 16:9 단독 미리보기는 previews/*_16x9.png 와 out_v2/preview_raw/ 에 저장. 3해상도 × 글자 100 %/130 %
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'high_sci_v2_test_helpers.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:morpheusmath/features/science/high_sci_v2/mech_units/catalog.dart';
import 'package:morpheusmath/features/science/high_sci_v2/labs/labs.dart';

Map<String, Widget> screensOf(UnitSpec u) => {
      'tree': UnitTreeMapScreen(unit: u, done: 2),
      for (var i = 0; i < u.concept.length; i++) 'concept$i': ConceptNodeScreen(unit: u, stepIndex: i),
      for (var s = 0; s < u.steps.length; s++) ...{
        for (var d = 0; d < u.steps[s].dialogue.length; d++) 'step${s + 1}_dialogue$d': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.dialogue, dialogueIndex: d),
        // 확인 질문: 보기마다 골랐을 때의 피드백 화면까지 전부 검사
        for (var d = 0; d < u.steps[s].dialogue.length; d++)
          for (final qb in u.steps[s].dialogue[d].blocks.whereType<QuizB>())
            for (var k = 0; k < qb.options.length; k++) 'step${s + 1}_dialogue${d}_pick$k': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.dialogue, dialogueIndex: d, quizPick: k),
        'step${s + 1}_question': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.question),
        'step${s + 1}_solution': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.solution),
      },
      for (var i = 0; i < u.mock.length; i++) ...{
        'mock${i}_question': MockExamNodeScreen(unit: u, index: i),
        'mock${i}_solution': MockExamNodeScreen(unit: u, index: i, solution: true),
        if (u.mock[i].guide != null) 'mock${i}_guide': MockExamNodeScreen(unit: u, index: i, guide: true),
      },
      'tree_mock': UnitTreeMapScreen(unit: u, done: u.steps.length + 1),
      if (u.lab != null) ...{
        'tree_lab': UnitTreeMapScreen(unit: u, done: 2),
        'lab_initial': LabNodeScreen(unit: u),
        if (u.lab!.kind == LabKind.torqueSeesaw) ...{
          'lab_balanced': TorqueLab(unit: u, mission: 0, kg: 4, dist: 2),
          'lab_m2_right': TorqueLab(unit: u, mission: 1, kg: 6, dist: 4),
          'lab_m3_left': TorqueLab(unit: u, mission: 2, kg: 1, dist: 1),
          'lab_m3_balanced': TorqueLab(unit: u, mission: 2, kg: 6, dist: 2),
        },
        if (u.lab!.kind == LabKind.projectileLauncher) ...{
          'lab_hit': ProjectileLab(unit: u, mission: 0, angle: 45, speed: 20, launched: true),
          'lab_m2_one': ProjectileLab(unit: u, mission: 1, angle: 30, speed: 20, launched: true),
          'lab_m2_both': ProjectileLab(unit: u, mission: 1, angle: 60, speed: 20, launched: true, preHits: const {30}),
          'lab_short': ProjectileLab(unit: u, mission: 2, angle: 60, speed: 10, launched: true),
          'lab_long': ProjectileLab(unit: u, mission: 0, angle: 45, speed: 30, launched: true),
        },
      },
      for (var i = 0; i < u.deep.length; i++) 'deep$i': DeepBridgeNodeScreen(unit: u, stepIndex: i),
    };

/// 과목별 대표 미리보기 (배지, 화면 키, 화면 크기) → out_v2/preview_raw/<파일명>.png
const samples = {
  ('역학-01', 'concept1', 1280): 'mech_u01_concept_16x9',
  ('역학-04', 'step2_dialogue0', 1280): 'mech_u04_step_16x9',
  ('역학-05', 'mock0_solution', 1280): 'mech_u05_mock_16x9',
  ('역학-01', 'lab_balanced', 1280): 'mech_u01_lab_torque_16x9',
  ('역학-02', 'lab_m2_both', 1280): 'mech_u02_lab_projectile_16x9',
  ('역학-03', 'step2_question', 1280): 'mech_u03_step_orbit_16x9',
  ('역학-06', 'mock1_solution', 1280): 'mech_u06_mock_16x9',
  // 2026-12-04 보강: 호롱이 길잡이(모의고사형 심화) · 핵심 용어 카드
  ('역학-05', 'mock2_guide', 1280): 'mech_u05_hard_guide_16x9',
  ('역학-04', 'glossary', 1280): 'mech_u04_glossary_16x9',
};

final dumpAll = Platform.environment['DUMP_ALL'] == '1';

/// 태블릿(1280×800 · 1280×720) + 폰 가로(960×540 · 915×412 20:9 · 800×360)
const kTestSizes = [Size(1280, 800), Size(1280, 720), Size(960, 540), Size(915, 412), Size(800, 360)];
final only = Platform.environment['ONLY'];

void main() {
  setUpAll(() async {
    await loadHighSciV2Fonts();
  });
  for (final u in allUnits) {
    if (only != null && u.badge != only) continue;
    testWidgets('${u.badge} 전 화면 렌더 · overflow 0', (tester) async {
      final fails = <String>[];
      for (final size in kTestSizes) {
        for (final ts in [1.0, 1.3]) {
        for (final e in screensOf(u).entries) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          final key = GlobalKey();
          await tester.pumpWidget(RepaintBoundary(key: key, child: PilotApp(textScale: ts, home: KeyedSubtree(key: UniqueKey(), child: e.value))));
          await tester.runAsync(() async {
            for (final el in find.byType(Image).evaluate()) {
              await precacheImage((el.widget as Image).image, el);
            }
          });
          await tester.pumpAndSettle();
          final ex = tester.takeException();
          if (ex != null) fails.add('${e.key} @ ${size.width.toInt()}x${size.height.toInt()} x$ts: overflow/exception ${ex.toString().split('\n').first}');
          if (ts == 1.0 && find.byKey(const ValueKey('rightScroll')).evaluate().isNotEmpty) {
            final sc = tester.state<ScrollableState>(find.descendant(of: find.byKey(const ValueKey('rightScroll')), matching: find.byType(Scrollable)));
            if (sc.position.maxScrollExtent > 0) fails.add('${e.key} @ ${size.width.toInt()}x${size.height.toInt()}: 우측 잘림 ${sc.position.maxScrollExtent.toStringAsFixed(1)}px');
          }
          // 글자 잘림 검사: 문단이 받은 높이보다 실제 필요한 높이가 크면(표 칸 · 카드 안에서 잘림) 실패
          for (final rp in tester.allRenderObjects.whereType<RenderParagraph>()) {
            if (!rp.hasSize || rp.size.width <= 0) continue;
            final need = rp.getMinIntrinsicHeight(rp.size.width);
            if (need > rp.size.height + 1.5) {
              fails.add('${e.key} @ ${size.width.toInt()}x${size.height.toInt()} x$ts: 글자 잘림 "${rp.text.toPlainText().replaceAll('\n', ' ')}" (${need.toStringAsFixed(0)} > ${rp.size.height.toStringAsFixed(0)})');
            }
          }
          final sKey = e.key == 'concept${u.concept.length - 2}' ? 'glossary' : e.key;
          final sample = size == const Size(1280, 720) ? samples[(u.badge, sKey, size.width.toInt())] : null;
          if (ts == 1.0 && ((sample != null && highSciV2PreviewOut) || dumpAll)) {
            await tester.runAsync(() async {
              final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
              final img = await b.toImage(pixelRatio: 1);
              final bd = await img.toByteData(format: ui.ImageByteFormat.png);
              final bytes = bd!.buffer.asUint8List();
              if (sample != null && highSciV2PreviewOut) {
                Directory('$highSciV2OutDir/preview_raw').createSync(recursive: true);
                Directory('$highSciV2OutDir/previews').createSync(recursive: true);
                File('$highSciV2OutDir/preview_raw/$sample.png').writeAsBytesSync(bytes);
                File('$highSciV2OutDir/previews/$sample.png').writeAsBytesSync(bytes);
              }
              if (dumpAll) {
                final folder = '${size.width.toInt()}x${size.height.toInt()}';
                final dir = '$highSciV2OutDir/units/${u.badge}/$folder';
                Directory(dir).createSync(recursive: true);
                File('$dir/${e.key}.png').writeAsBytesSync(bytes);
              }
            });
          }
        }
        }
      }
      tester.view.resetPhysicalSize();
      expect(fails, isEmpty, reason: fails.join('\n'));
    });
  }
}
