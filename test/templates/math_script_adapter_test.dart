import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/templates/math_script/math_script.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _read(String n) => File('assets/math_script/$n').readAsStringSync();

Widget _app(Widget child) => ProviderScope(child: MaterialApp(home: child));

void main() {
  group('어댑터: 대본 → 학습소 개념 틀 계획', () {
    test('2단계 서식 예: 쪽 1개, 보기 질문이 ElemStepPrompt 로 바뀐다', () {
      final s = parseMathScript(_read('0725_stage2_sample.txt'));
      expect(s.ok, isTrue);
      final a = adaptMathScript(s);
      addTearDown(a.dispose);
      expect(a.plan.steps.length, 1); // 문제 줄이 없으니 문제 페이지 없음
      final st = a.plan.steps.single;
      expect(st.type, mathScriptPageType);
      expect(st.beats.length, s.pages.single.steps.length);
      final q = st.beats.firstWhere((b) => b.prompt != null).prompt!;
      expect(q.choices, ['양수에서 음수로 바뀐다', '바뀌지 않는다', '알 수 없다']);
      expect(q.answer, '바뀌지 않는다');
      expect(q.reactions['알 수 없다'], contains('그래프를 한 번 더'));
      expect(q.accepts('바뀌지 않는다'), isTrue);
      expect(q.accepts('알 수 없다'), isFalse);
    });

    test('1단계 시범: 문제 페이지 + 쪽 + 정리, 보기 없는 질문은 학생 말풍선', () {
      final s = parseMathScript(_read('0725_stage1_demo.txt'));
      expect(s.ok, isTrue);
      final a = adaptMathScript(s);
      addTearDown(a.dispose);
      final steps = a.plan.steps;
      expect(steps.first.title, '문제');
      expect(steps.last.title, '정리');
      expect(steps.length, s.pages.length + 2);
      // 대사 수 = 장면 수
      var beats = 0;
      for (var i = 1; i <= s.pages.length; i++) {
        beats += steps[i].beats.length;
      }
      expect(beats, s.stepCount);
      final asks = [for (final st in steps) ...st.beats.where((b) => b.student)];
      expect(asks, isNotEmpty);
      expect(asks.every((b) => b.prompt == null), isTrue);
    });

    test('왼쪽 칠판: 장면마다 그 대사의 칠판, 풀린 뒤에는 afterLeft', () {
      final s = parseMathScript(_read('0725_stage2_sample.txt'));
      final page = s.pages.single;
      final qi = page.steps.indexWhere((e) => e.hasChoices);
      final before = mathScriptLeftState(s, 0, qi);
      final after = mathScriptLeftState(s, 0, qi, resolved: true);
      expect(before.points, isEmpty);
      expect(after.points.length, 1); // 정답 뒤 「점: (0, 0)」
      expect(identical(mathScriptLeftState(s, 0, 0), page.steps[0].left), isTrue);
      expect(mathScriptLeftState(s, null, 0).isBlank, isTrue);
    });

    test('빈 대본도 계획이 비지 않는다', () {
      final a = adaptMathScript(parseMathScript(''));
      addTearDown(a.dispose);
      expect(a.plan.steps, isNotEmpty);
    });
  });

  group('실험소: 학습소 개념 틀로 열기', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('2단계: 왼쪽 그래프 · 오답은 반응만 · 정답 뒤 칠판에 점이 생긴다', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final src = MemoryScriptSource({'s2.txt': _read('0725_stage2_sample.txt')});
      await tester.pumpWidget(_app(MathScriptLabScreen(source: src)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ms-lab-item-s2.txt')));
      await tester.pumpAndSettle();

      expect(find.byType(ElemStepConceptView), findsOneWidget);
      expect(find.byKey(const ValueKey('ms-issues')), findsOneWidget);
      expect(find.byKey(const ValueKey('ms-error-banner')), findsNothing);
      expect(find.byType(LeftGraphPanel), findsOneWidget);
      LeftState left() => tester.widget<LeftGraphPanel>(find.byType(LeftGraphPanel)).state;
      expect(left().curves.length, 1); // 「호롱」 대사 아래 왼쪽 줄은 그 대사의 칠판

      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      expect(left().curves.length, 1);
      expect(left().points, isEmpty);
      expect(find.textContaining('양수에서 음수로'), findsOneWidget);

      // 오답: 반응만 나오고 칠판은 그대로
      await tester.tap(find.textContaining('알 수 없다'));
      await tester.pumpAndSettle();
      expect(find.textContaining('그래프를 한 번 더 보세요'), findsOneWidget);
      expect(left().points, isEmpty);

      // 정답: 반응 + afterLeft 의 점
      await tester.tap(find.textContaining('바뀌지 않는다'));
      await tester.pumpAndSettle();
      expect(find.textContaining('극값이 없어요'), findsOneWidget);
      expect(left().points.length, 1);
    });

    testWidgets('1단계: 끝까지 넘기면 정리 페이지까지 간다', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final src = MemoryScriptSource({'s1.txt': _read('0725_stage1_demo.txt')});
      await tester.pumpWidget(_app(MathScriptLabScreen(source: src)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ms-lab-item-s1.txt')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ms-problem-board')), findsOneWidget); // 문제 페이지
      final total = parseMathScript(_read('0725_stage1_demo.txt')).stepCount + 6;
      for (var i = 0; i < total; i++) {
        final next = find.text('다음');
        if (next.evaluate().isEmpty) break;
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.text('끝내기'), findsOneWidget);
      expect(find.byKey(const ValueKey('ms-left-final')), findsOneWidget); // 정리 페이지의 칠판
    });
  });
}
