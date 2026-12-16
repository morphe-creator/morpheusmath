// 태블릿 · 폰 가로 모든 해상도: 좌측 자료 2개 이상은 탭 전환, 1개는 탭 없음, 오버플로 0
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'high_sci_v2_test_helpers.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:morpheusmath/features/science/high_sci_v2/mech_units/catalog.dart';

void main() {
  setUpAll(() async {
    await loadHighSciV2Fonts();
  });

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
    ('역학-01', (u) => StepPracticeNodeScreen(unit: u, stepIndex: 1, phase: StepPhase.question), 2, 'Step 2 문제 · 빗면 그래프 + 표'),
    ('역학-01', (u) => MockExamNodeScreen(unit: u, index: 0), 3, '합답형 · 표 + 막대 + 보기'),
    ('역학-02', (u) => MockExamNodeScreen(unit: u, index: 1), 2, '자료 결합 · 그래프 + 표'),
    ('역학-03', (u) => MockExamNodeScreen(unit: u, index: 0), 2, '합답형 · 표 + 보기'),
    ('역학-04', (u) => StepPracticeNodeScreen(unit: u, stepIndex: 1, phase: StepPhase.question), 2, 'Step 2 문제 · 막대 + 표'),
    ('역학-05', (u) => MockExamNodeScreen(unit: u, index: 0), 3, '합답형 · 그래프 + 표 + 보기'),
    ('역학-06', (u) => MockExamNodeScreen(unit: u, index: 1), 2, '자료 결합 · 막대 + 표'),
  ];

  const sizes = [Size(1280, 800), Size(1280, 720), Size(960, 540), Size(915, 412), Size(800, 360)];

  for (final size in sizes) {
    testWidgets('${size.width.toInt()}×${size.height.toInt()}: 자료 2개 이상은 왼쪽 탭 전환, 오버플로 0', (tester) async {
      for (final c in cases) {
        await pumpAt(tester, size, c.$2(unit(c.$1)));
        expect(find.byKey(const ValueKey('leftMatTabs')), findsOneWidget, reason: '${c.$1} ${c.$4}');
        for (var i = 0; i < c.$3; i++) {
          expect(find.byKey(ValueKey('matTab_$i')), findsOneWidget, reason: '${c.$1} ${c.$4} 탭 $i');
        }
        expect(find.textContaining('자료 1'), findsOneWidget, reason: '${c.$1} ${c.$4} 자료 1 라벨');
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
      await pumpAt(tester, size, StepPracticeNodeScreen(unit: unit('역학-01'), stepIndex: 0, phase: StepPhase.dialogue, dialogueIndex: 0));
      expect(find.byKey(const ValueKey('leftMatTabs')), findsNothing, reason: '역학-01 Step 1 설명은 표 1개');
      expectNoOverflow(tester, '역학-01 Step 1 $size');
      tester.view.resetPhysicalSize();
    });
  }
}
