// 16:9 모든 해상도: 좌측 자료 2개 이상은 탭 전환, 1개는 탭 없음, 오버플로 0
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'high_social_v2_test_helpers.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart';


void main() {
  setUpAll(loadHighSocV2Fonts);

  Future<void> pumpAt(WidgetTester tester, Size size, Widget home) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(PilotApp(home: KeyedSubtree(key: UniqueKey(), child: home)));
    await tester.pumpAndSettle();
  }

  void expectNoOverflow(WidgetTester tester, String ctx) {
    final ex = tester.takeException();
    expect(ex, isNull, reason: '$ctx overflow/exception ${ex?.toString().split('\n').first}');
  }

  UnitSpec unit(String b) => allUnits.firstWhere((u) => u.badge == b);

  // (배지, 화면, 탭 수, 설명)
  final cases = <(String, Widget Function(UnitSpec), int, String)>[
    for (final b in ['통사1-01', '생윤1-01', '사문1-01', '정법1-01', '경제1-01']) ...[
      (b, (u) => StepPracticeNodeScreen(unit: u, stepIndex: 0, phase: StepPhase.dialogue, dialogueIndex: 0), 2, 'Step 1 설명 · 자료 2개'),
      (b, (u) => StepPracticeNodeScreen(unit: u, stepIndex: 1, phase: StepPhase.question), 2, 'Step 2 문제 · 자료 2개'),
      (b, (u) => MockExamNodeScreen(unit: u, index: 0), 3, '합답형 · 자료 2개 + 보기'),
      (b, (u) => MockExamNodeScreen(unit: u, index: 1), 2, '자료 결합 · 자료 2개'),
    ],
  ];

  /// 폰 가로(915×412 · 800×360 · 960×540) + 태블릿(1280×800 · 1280×720). 16:9 로 고정하지 않는다.
  const sizes = [Size(915, 412), Size(800, 360), Size(960, 540), Size(1280, 800), Size(1280, 720)];

  for (final size in sizes) {
    testWidgets('${size.width.toInt()}×${size.height.toInt()}: 자료 2개 이상은 왼쪽 탭 전환, 오버플로 0', (tester) async {
      for (final c in cases) {
        await pumpAt(tester, size, c.$2(unit(c.$1)));
        expect(find.byKey(const ValueKey('leftMatTabs')), findsOneWidget, reason: '${c.$1} ${c.$4}');
        for (var i = 0; i < c.$3; i++) {
          expect(find.byKey(ValueKey('matTab_$i')), findsOneWidget, reason: '${c.$1} ${c.$4} 탭 $i');
        }
        expect(find.descendant(of: find.byKey(const ValueKey('matTab_0')), matching: find.textContaining('자료 1')), findsOneWidget, reason: '${c.$1} ${c.$4} 자료 1 라벨');
        for (var i = 1; i < c.$3; i++) {
          await tester.tap(find.byKey(ValueKey('matTab_$i')));
          await tester.pumpAndSettle();
          expectNoOverflow(tester, '${c.$1} ${c.$4} 탭 $i $size');
        }
      }
      tester.view.resetPhysicalSize();
    });
  }

  for (final size in sizes) {
    testWidgets('${size.width.toInt()}×${size.height.toInt()}: 자료 1개는 탭 없이 단일 자료만', (tester) async {
      await pumpAt(tester, size, ConceptNodeScreen(unit: unit('통사1-01'), stepIndex: 0));
      expect(find.byKey(const ValueKey('leftMatTabs')), findsNothing, reason: '개념 첫 화면은 장면 1개');
      expectNoOverflow(tester, '통사 개념 $size');
      tester.view.resetPhysicalSize();
    });
  }

  // 반응형: 비율 고정 없이 화면에 맞춰 움직이고, 짧은 변 600 이상이면 태블릿 분기
  const shapes = [
    (Size(915, 412), false), // 폰 가로 20:9
    (Size(800, 360), false), // 폰 가로 16:7.2
    (Size(960, 540), false), // 폰 가로 16:9
    (Size(1280, 800), true), // 태블릿 16:10
    (Size(1280, 720), true), // 태블릿 16:9
    (Size(1024, 768), true), // 태블릿 4:3
  ];
  for (final (size, tablet) in shapes) {
    testWidgets('${size.width.toInt()}×${size.height.toInt()}: ${tablet ? '태블릿' : '폰 가로'} 분기 · 좌 자료 영역 비율 · 오버플로 0', (tester) async {
      for (final id in ['통사1-01', '경제1-01']) {
        await pumpAt(tester, size, StepPracticeNodeScreen(unit: unit(id), stepIndex: 0, phase: StepPhase.dialogue, dialogueIndex: 1));
        expect(gTablet, tablet, reason: '$size 태블릿 분기');
        expectNoOverflow(tester, '$id $size');
        final left = tester.getRect(find.byKey(const ValueKey('leftMatTabs')));
        final ratio = left.width / size.width;
        expect(ratio, inInclusiveRange(0.46, 0.58), reason: '$id $size 좌측 자료 영역 비율 ${ratio.toStringAsFixed(3)}');
        expect(left.left, greaterThanOrEqualTo(0), reason: '좌측 여백');
        if (tablet) expect(left.left, greaterThan(size.width * 0.012), reason: '태블릿은 여백을 넓게');
      }
      tester.view.resetPhysicalSize();
    });
  }
}
