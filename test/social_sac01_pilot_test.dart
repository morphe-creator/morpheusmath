import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';

const path = 'docs/social_pilots/sac01/SAC-01_자료수집방법_가독성개정.txt';
const imagePath = 'assets/social/sac/SAC-01_F99.webp';

SocialTxtResult pilot() => convertSocialConceptTxt(
  File(path).readAsStringSync(),
  assetExists: (path) => File(path).existsSync(),
  assetDirs: const {'assets/social/sac/'},
  knownUnitIds: const {'SAC-01'},
);

void main() {
  test('선택 사회 소단원 실제 파서: 단계, 물음, 자료, 정리 그림', () {
    final result = pilot();
    expect(result.issues.where((i) => i.error), isEmpty, reason: result.issues.join('\n'));
    expect(result.route.unitId, 'SAC-01');
    expect(result.warningCount, 1);
    expect(result.issues.single.message, contains('SAC-01'));
    expect(result.steps, 6); // includes intro
    expect(result.prompts, 4);
    expect(result.figures, 3);
    expect(result.recapItems, 3);
    expect(conceptRecapFromSource(result.converted)!.imagePath, imagePath);
  });

  for (final size in [const Size(1100, 620), const Size(720, 460)]) {
    testWidgets('독립 문제 제출부터 정리 그림까지 ${size.width}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final parsed = pilot();
      expect(parsed.issues.where((i) => i.error), isEmpty, reason: parsed.issues.join('\n'));
      final master = ElemConceptMarkdown.parseDocument(
        splitConceptRecap(parsed.converted).body,
      ).single.plan!;
      final part = ElemLessonPlan(unitId: master.unitId, treeId: master.treeId,
        title: master.title, steps: [master.steps.last]);
      var finished = false;
      await tester.pumpWidget(MaterialApp(home: SocialConceptDialogueScreen(
        title: part.title, plan: part, recap: conceptRecapFromSource(parsed.converted),
        onFinish: () => finished = true,
      )));
      await tester.pumpAndSettle();
      final choice = find.byKey(const ValueKey('elem-step-choice-2'));
      final next = find.byKey(const ValueKey('elem-concept-next'));
      for (var tries = 0; choice.evaluate().isEmpty && tries < 7; tries++) {
        await tester.tap(next.evaluate().isNotEmpty ? next : find.byKey(const ValueKey('elem-concept-finish')));
        await tester.pumpAndSettle();
      }
      expect(choice, findsOneWidget);
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      final recap = find.byKey(const ValueKey('concept-recap-view'));
      for (var tries = 0; recap.evaluate().isEmpty && tries < 7; tries++) {
        await tester.tap(next.evaluate().isNotEmpty ? next : find.byKey(const ValueKey('elem-concept-finish')));
        await tester.pumpAndSettle();
      }
      expect(recap, findsOneWidget);
      for (var i = 0; i < 3; i++) {
        final action = find.byKey(ValueKey('recap-think-$i'));
        await tester.ensureVisible(action);
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('recap-point-$i')), findsOneWidget);
      }
      final open = find.byKey(const ValueKey('recap-open-figure'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byWidgetPredicate((w) =>
        w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == imagePath
      ), findsWidgets);
      expect(tester.takeException(), isNull);
      expect(finished, isFalse);
    });
  }
}
