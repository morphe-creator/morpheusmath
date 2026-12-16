import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('다음을 누르면 현재 단계 카드만 바뀌고 직전 대사는 한 줄로 남는다', (tester) async {
    await pumpAt(tester, const ChapterFlow(), const Size(844, 390));
    expect(find.byKey(const ValueKey('s1-narration')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-choice-깡충깡충')), findsNothing);
    expectKeyVisible(tester, 's1-narration');
    expectKeyVisible(tester, 's1-advance');

    await tapAdvance(tester, 's1-advance');
    expect(find.byKey(const ValueKey('s1-narration')), findsNothing);
    expect(find.byKey(const ValueKey('s1-previous-line')), findsOneWidget);
    expect(find.textContaining('토끼는 어떻게 뛰어갈까요?'), findsOneWidget);

    await tapAdvance(tester, 's1-advance');
    expect(find.byKey(const ValueKey('s1-choice-엉금엉금')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-choice-깡충깡충')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-choice-어슬렁어슬렁')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-advance')), findsNothing);
    expectKeyVisible(tester, 's1-sentence');
    for (final w in ['엉금엉금', '깡충깡충', '어슬렁어슬렁']) {
      expectKeyVisible(tester, 's1-choice-' + w);
    }

    await tapKey(tester, 's1-choice-엉금엉금');
    expect(find.byKey(const ValueKey('s1-reaction')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-choice-깡충깡충')), findsNothing);
    expectKeyVisible(tester, 's1-reaction');
    expectKeyVisible(tester, 's1-retry');
  });

  testWidgets('태블릿은 메신저처럼 대화가 쌓이고 선택지는 하단에 고정된다', (tester) async {
    await pumpAt(tester, const ChapterFlow(), const Size(1280, 800));
    expect(find.byKey(const ValueKey('s1-narration')), findsOneWidget);
    expectKeyVisible(tester, 's1-advance');

    await tapAdvance(tester, 's1-advance');
    expect(find.byKey(const ValueKey('s1-narration')), findsOneWidget);
    expect(find.textContaining('토끼는 어떻게 뛰어갈까요?'), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-log')), findsOneWidget);

    await tapAdvance(tester, 's1-advance');
    expect(find.byKey(const ValueKey('s1-narration')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-sentence')), findsOneWidget);
    expectKeyVisible(tester, 's1-sentence');
    for (final w in ['엉금엉금', '깡충깡충', '어슬렁어슬렁']) {
      expectKeyVisible(tester, 's1-choice-' + w);
    }

    await tapKey(tester, 's1-choice-엉금엉금');
    expect(find.byKey(const ValueKey('s1-narration')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-sentence')), findsOneWidget);
    expect(find.byKey(const ValueKey('s1-reaction')), findsOneWidget);
    expectKeyVisible(tester, 's1-reaction');
    expectKeyVisible(tester, 's1-retry');

    await tester.drag(find.byKey(const ValueKey('dialogue-log')), const Offset(0, 280));
    await settle(tester);
    expect(find.byKey(const ValueKey('s1-narration')), findsOneWidget);
    expectKeyVisible(tester, 's1-retry');
  });
}
