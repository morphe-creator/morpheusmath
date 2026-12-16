// 고등 사회 v2 67단원(사회 5과목 37 + 역사 선택 2과목 12 + 한국사 · 지리 3과목 18)의 모든 화면을 폰 가로 · 태블릿에서 렌더해 overflow · 잘림 0 검사.
// 박스 검수(5해상도)를 PC 시험 시간에 맞춰 3해상도 × 글자 100 %/130 %로 줄였다. 미리보기 그림은 저장하지 않는다.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/catalog.dart' as hg;
import 'package:morpheusmath/features/social/high_v2/history_units/catalog.dart' as hist;
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart' as soc;

import 'high_social_v2_test_helpers.dart';

Map<String, Widget> screensOf(UnitSpec u) => {
      'tree': UnitTreeMapScreen(unit: u, done: 2),
      for (var i = 0; i < u.concept.length; i++) 'concept$i': ConceptNodeScreen(unit: u, stepIndex: i),
      for (var s = 0; s < u.steps.length; s++) ...{
        for (var d = 0; d < u.steps[s].dialogue.length; d++) 'step${s + 1}_dialogue$d': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.dialogue, dialogueIndex: d),
        'step${s + 1}_question': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.question),
        'step${s + 1}_solution': StepPracticeNodeScreen(unit: u, stepIndex: s, phase: StepPhase.solution),
      },
      for (var i = 0; i < u.mock.length; i++) ...{
        'mock${i}_question': MockExamNodeScreen(unit: u, index: i),
        'mock${i}_solution': MockExamNodeScreen(unit: u, index: i, solution: true),
      },
      if (u.game != null) ...{
        'game_intro': GameNodeScreen(unit: u, demo: 0),
        'game_play': GameNodeScreen(unit: u, demo: 1),
        'game_feedback': GameNodeScreen(unit: u, demo: 2),
        'game_done': GameNodeScreen(unit: u, demo: 3),
      },
      'tree_mock': UnitTreeMapScreen(unit: u, done: u.steps.length + 1 + (u.game != null ? 1 : 0)),
      for (var i = 0; i < u.deep.length; i++) 'deep$i': DeepBridgeNodeScreen(unit: u, stepIndex: i),
    };

/// 태블릿(1280×720) + 폰 가로(915×412 · 800×360). 비율은 고정하지 않는다.
const kSizes = [Size(1280, 720), Size(915, 412), Size(800, 360)];

void main() {
  setUpAll(loadHighSocV2Fonts);
  for (final u in [...soc.allUnits, ...hist.allUnits, ...hg.allUnits]) {
    testWidgets('${u.badge} 전 화면 렌더 · overflow 0', (tester) async {
      final fails = <String>[];
      for (final size in kSizes) {
        for (final ts in [1.0, 1.3]) {
          for (final e in screensOf(u).entries) {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            await tester.pumpWidget(PilotApp(textScale: ts, home: KeyedSubtree(key: UniqueKey(), child: e.value)));
            await tester.pumpAndSettle();
            expect(gTablet, size.shortestSide >= 600, reason: '태블릿 분기 기준(짧은 변 600)');
            final ex = tester.takeException();
            if (ex != null) fails.add('${e.key} @ ${size.width.toInt()} x$ts: overflow/exception ${ex.toString().split('\n').first}');
            if (ts == 1.0 && find.byKey(const ValueKey('rightScroll')).evaluate().isNotEmpty) {
              final sc = tester.state<ScrollableState>(find.descendant(of: find.byKey(const ValueKey('rightScroll')), matching: find.byType(Scrollable)));
              if (sc.position.maxScrollExtent > 0) fails.add('${e.key} @ ${size.width.toInt()}: 우측 잘림 ${sc.position.maxScrollExtent.toStringAsFixed(1)}px');
            }
            // 글자 잘림 검사: 문단이 받은 높이보다 실제 필요한 높이가 크면(표 칸 · 카드 안에서 잘림) 실패
            for (final rp in tester.allRenderObjects.whereType<RenderParagraph>()) {
              if (!rp.hasSize || rp.size.width <= 0) continue;
              final need = rp.getMinIntrinsicHeight(rp.size.width);
              if (need > rp.size.height + 1.5) {
                fails.add('${e.key} @ ${size.width.toInt()} x$ts: 글자 잘림 "${rp.text.toPlainText().replaceAll('\n', ' ')}" (${need.toStringAsFixed(0)} > ${rp.size.height.toStringAsFixed(0)})');
              }
            }
          }
        }
      }
      tester.view.resetPhysicalSize();
      expect(fails, isEmpty, reason: fails.join('\n'));
    });
  }
}
