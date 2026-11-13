import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_star_settlement.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_stage_result.dart';

ScienceStarOutcome _o({
  int cc = 13,
  int pc = 23,
  int cs = 3,
  int ps = 1,
  int ct = 13,
  int pt = 23,
}) =>
    ScienceStarOutcome(
      conceptTotal: ct,
      conceptCorrect: cc,
      practiceTotal: pt,
      practiceCorrect: pc,
      conceptSpent: cs,
      practiceSpent: ps,
    );

Future<void> _pump(
  WidgetTester tester,
  ScienceStarOutcome outcome, {
  Size size = const Size(780, 360),
  VoidCallback? onRetry,
  int? retryCorrect,
  int? retryTotal,
  bool hasNext = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ScienceStageResult(
          title: '연습 1 · 밀도',
          outcome: outcome,
          onRetryWrong: onRetry,
          retryCorrect: retryCorrect,
          retryTotal: retryTotal,
          onNextUnit: () {},
          hasNextUnit: hasNext,
          nextUnitLabel: '다음 개념',
          onBackToList: () {},
        ),
      ),
    ),
  );
  await tester.pump();
}

int _filledStars(WidgetTester tester) => [
      for (var i = 0; i < 3; i++)
        tester.widget<Icon>(find.byKey(ValueKey('science-result-star-$i'))).icon,
    ].where((icon) => icon == Icons.star).length;

void main() {
  testWidgets('3별: 별 3개, 전액 환급 문구, 오답 다시 풀기 없음', (tester) async {
    await _pump(tester, _o(cc: 13, pc: 23), onRetry: () {});
    expect(_filledStars(tester), 3);
    expect(find.text('별 3개'), findsOneWidget);
    expect(find.text('정답 36/36 · 100%'), findsOneWidget);
    expect(find.text('틀린 문제 없음'), findsOneWidget);
    expect(find.textContaining('4개를 모두 돌려받았다'), findsOneWidget);
    expect(find.text('오답 다시 풀기'), findsNothing);
    expect(find.text('다음 개념'), findsOneWidget);
    expect(find.text('목록으로'), findsOneWidget);
  });

  testWidgets('2별: 개념/연습 틀린 개수와 환급 없음, 오답 다시 풀기 버튼', (tester) async {
    var retry = 0;
    await _pump(tester, _o(cc: 10, pc: 21), onRetry: () => retry++);
    expect(_filledStars(tester), 2);
    expect(find.text('별 2개'), findsOneWidget);
    expect(find.text('틀린 5개 (개념 3 · 연습 2)'), findsOneWidget);
    expect(find.textContaining('4개는 돌려받지 못했다'), findsOneWidget);
    expect(find.text('개념 문제'), findsOneWidget);
    expect(find.text('10/13'), findsOneWidget);
    expect(find.text('21/23'), findsOneWidget);
    await tester.tap(find.text('오답 다시 풀기'));
    expect(retry, 1);
  });

  testWidgets('0별: 별이 모두 비어 있다', (tester) async {
    await _pump(tester, _o(cc: 2, pc: 5), onRetry: () {});
    expect(_filledStars(tester), 0);
    expect(find.text('별 0개'), findsOneWidget);
    expect(find.text('틀린 29개 (개념 11 · 연습 18)'), findsOneWidget);
  });

  testWidgets('개념 없이 연습만 한 세션은 개념 줄을 숨긴다', (tester) async {
    await _pump(tester, _o(ct: 0, cc: 0, cs: 0, pc: 22));
    expect(find.text('개념 문제'), findsNothing);
    expect(find.text('틀린 1개 (연습 1)'), findsOneWidget);
    expect(find.textContaining('1개를 모두 돌려받았다'), findsOneWidget);
  });

  testWidgets('오답 다시 풀기를 마친 결과 줄이 보인다', (tester) async {
    await _pump(
      tester,
      _o(cc: 10, pc: 21),
      onRetry: () {},
      retryCorrect: 4,
      retryTotal: 5,
    );
    expect(find.textContaining('오답 다시 풀기 결과 4/5'), findsOneWidget);
    expect(find.textContaining('별과 기록은 그대로다'), findsOneWidget);
  });

  for (final size in const [Size(320, 560), Size(360, 640), Size(780, 360), Size(320, 240)]) {
    testWidgets('${size.width.toInt()}x${size.height.toInt()}에서 오버플로가 없다', (tester) async {
      await _pump(
        tester,
        _o(cc: 10, pc: 21),
        size: size,
        onRetry: () {},
        retryCorrect: 4,
        retryTotal: 5,
      );
      expect(tester.takeException(), isNull);
      await _pump(tester, _o(), size: size);
      expect(tester.takeException(), isNull);
    });
  }
}
