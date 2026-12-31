import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_remainder_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_remainder.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'elementary_upper_kit.dart';

void main() {
  test('approved 4 type reviews have six steps and keep legacy progress keys', () {
    final tree = unitH1Remainder.trees.single;
    const titles = [
      '기본 · 나머지 조건에서 계수 찾기',
      '기본 · 두 값에서 나머지 식 복원',
      '응용 · 높은 차수에서 반복 구조 찾기',
      '응용 상단 · 원래 식과 몫의 조건 연결',
    ];
    const levels = [
      ElemAdvancedLevel.applied, ElemAdvancedLevel.deep,
      ElemAdvancedLevel.top, ElemAdvancedLevel.challenge,
    ];
    const answers = [
      'x − 2 = 0이 되는 2를 넣는다',
      '2가 x² − 1의 근인지가 아니라, 1과 −1에서 R과 P가 같은지',
      'x³ − 1이 x² + x + 1로 나누어떨어지는지 확인한다',
      'P(2) = 16',
    ];
    for (var i = 0; i < 4; i++) {
      final step = h1RemainderLadder.steps[i];
      expect(step.level, levels[i]);
      expect(step.title, titles[i]);
      expect(step.displayDifficulty, titles[i].split(' · ').first);
      expect(step.directTypeReview, isTrue);
      expect(step.typeTitles, hasLength(1));
      final pages = step.guideScreens;
      expect(pages, hasLength(6));
      expect(pages.where((p) => p.check != null), hasLength(1));
      final check = pages[4].check!;
      expect(check.choices[check.answerIndex], answers[i]);
      expect(check.choices.toSet(), hasLength(3));
      expect(check.reveal, isNotEmpty);
      final practice = ElemAdvanced.treeFor(tree, step);
      expect(practice.id, '고1-나머지정리-01/adv${i + 2}');
      expect(practice.stages.single.id, practice.id);
      expect(practice.stages.single.typeId, practice.id);
      // No general type assessment or new type progress id is opened.
      expect(ElemAdvancedStudyCatalog.plans('h1-remainder', step), isNull);
    }
    final l4 = h1RemainderLadder.step(4)!.guideSource;
    expect(l4, contains('P(2) = 2436'));
    expect(l4, contains('R(2) = 7'));
    expect(l4, isNot(contains('R(2)=4인지')));
    final l5 = h1RemainderLadder.step(5)!.guideSource;
    expect(l5, contains('다른 풀이 — 원식의 계수를 모두 두는 방법'));
    expect(l5, contains('두 풀이 비교'));
    expect(l5, contains('P(3) = 41'));
  });

  testWidgets('고1 나머지정리: 실제 지도에서 유형정리 후 기존 레벨 문제풀이', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(
      grade: 10, store: store, enableSound: false,
    )));
    await tester.pumpAndSettle();
    final node = find.byKey(const ValueKey('elem-adv-node-h1-remainder-5'));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    await tester.tap(node);
    await tester.pumpAndSettle();
    expect(find.text('① 유형정리'), findsOneWidget);
    expect(find.text('② 문제풀이'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-adv-type-study-5')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('elem-adv-concept-5')));
    await tester.pumpAndSettle();
    final guide = tester.widget<ElemConceptScreen>(find.byType(ElemConceptScreen));
    expect(guide.screens, hasLength(6));
    expect(guide.wrapChoices, isTrue);
    expect(guide.finishLabel, '문제풀이 시작');
    expect(guide.title, contains('응용 상단 유형정리'));
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
      await tester.pumpAndSettle();
    }
    final option = find.byKey(const ValueKey('elem-check-0'));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-check-reveal')), findsOneWidget);
    expect(store.bestGrade('고1-나머지정리-01/adv5'), isNull);
    await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-concept-finish')));
    await tester.pumpAndSettle();
    final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(practice.tree.id, '고1-나머지정리-01/adv5');
    expect(practice.skipTypeGuidance, isTrue);
    expect(store.bestGrade('고1-나머지정리-01/adv5'), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('고1 나머지정리: 바로 문제풀이도 기존 adv2 사용', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(
      grade: 10, store: store, enableSound: false,
    )));
    await tester.pumpAndSettle();
    final node = find.byKey(const ValueKey('elem-adv-node-h1-remainder-2'));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    await tester.tap(node);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-adv-practice-2')));
    await tester.pumpAndSettle();
    final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(practice.tree.id, '고1-나머지정리-01/adv2');
    expect(practice.skipTypeGuidance, isTrue);
    expect(find.byType(ElemConceptScreen), findsNothing);
    expect(store.bestGrade('고1-나머지정리-01/adv2'), isNull);
    expect(tester.takeException(), isNull);
  });
}
