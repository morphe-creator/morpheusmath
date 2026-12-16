// 요약 템플릿 · 선수 개념 복습 묻기(공용 템플릿).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/prereq/prereq_review_ask.dart';
import 'package:morpheusmath/templates/summary/summary_template.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('요약 카드: 핵심 · 용어 · 실수 · 호롱이 한마디를 그린다(좁은 화면도 넘침 없음)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SummaryCard(
          spec: SummarySpec(
            title: '밀도',
            points: [SummaryPoint('정의', '질량 ÷ 부피'), SummaryPoint('특성', '물질마다 달라요')],
            terms: [('ρ', '밀도')],
            mistakes: ['부피만 보고 판단하기'],
            horong: '단위는 g/cm³!',
          ),
        ),
      ),
    ));
    expect(find.byKey(const ValueKey('summary-point-1')), findsOneWidget);
    expect(find.text('· 부피만 보고 판단하기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('선수 개념 묻기: O 는 true, X 는 false, 한 번 누르면 바로 정해진다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final results = <bool?>[];
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => results.add(await showPrereqReviewAsk(context: context, unitId: 'u1', unitTitle: '유리수와 순환소수', count: 4)),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    for (final k in ['prereq-ask-o', 'prereq-ask-x']) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('관련 개념을 복습하고 갈까요?'), findsOneWidget);
      expect(find.text('「유리수와 순환소수」에 필요한 준비 개념 4가지'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey(k)));
      await tester.pumpAndSettle();
    }
    expect(results, [true, false]);
    final store = PrereqAskStore(await SharedPreferences.getInstance());
    expect(store.asked('u1'), isFalse);
    await store.markAsked('u1');
    expect(store.asked('u1'), isTrue);
  });
}
