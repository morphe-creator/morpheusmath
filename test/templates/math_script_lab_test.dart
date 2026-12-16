import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/math_script/math_script.dart';

String _read(String n) => File('assets/math_script/$n').readAsStringSync();

Widget _app(Widget child) => MaterialApp(home: child);

void main() {
  testWidgets('실험소: 목록 → 재생 · 다음으로 대사와 칠판이 바뀐다', (tester) async {
    tester.view.physicalSize = const Size(1200, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final src = MemoryScriptSource({
      'assets/math_script/0725_stage1_demo.txt': _read('0725_stage1_demo.txt'),
      'assets/math_script/bad.txt': '제목: 깨진 대본\n호롱: 안녕\n그래프: y = x^\n',
    });
    await tester.pumpWidget(_app(MathScriptLabScreen(source: src, legacyPlayer: true)));
    await tester.pumpAndSettle();

    expect(find.text('0725 사차함수 · 1단계 시범'), findsOneWidget);
    expect(find.textContaining('오류 1'), findsOneWidget); // bad.txt

    await tester.tap(find.byKey(const ValueKey('ms-lab-item-0725_stage1_demo.txt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ms-problem')), findsOneWidget);
    expect(find.byKey(const ValueKey('ms-graph')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('ms-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ms-bubble-0-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('ms-caption')), findsOneWidget);

    // 점이 생기는 3번째 대사까지
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('ms-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('ms-bubble-0-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('ms-graph')), findsOneWidget);

    // 끝까지 넘기면 쪽도 넘어간다
    final total = parseMathScript(_read('0725_stage1_demo.txt')).stepCount;
    for (var i = 0; i < total + 10; i++) {
      final b = tester.widget<FilledButton>(find.byKey(const ValueKey('ms-next')));
      if (b.onPressed == null) break;
      await tester.tap(find.byKey(const ValueKey('ms-next')));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('7/7쪽'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('ms-next'))).onPressed, isNull);
  });

  testWidgets('오류 대본은 배너와 오류 목록(줄 번호)을 보여 준다', (tester) async {
    final src = MemoryScriptSource({
      'bad.txt': '제목: 깨진 대본\n호롱: 안녕\n그래프: y = x^\n점: (9, 9)\n',
    });
    await tester.pumpWidget(_app(MathScriptLabScreen(source: src)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ms-lab-item-bad.txt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ms-error-banner')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ms-issues')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ms-issue-list')), findsOneWidget);
    expect(find.textContaining('3줄 그래프 줄'), findsOneWidget);
  });

  testWidgets('선택지: 오답은 반응만, 정답을 맞혀야 다음으로 가고 칠판이 바뀐다', (tester) async {
    final script = parseMathScript(_read('0725_stage2_sample.txt'));
    await tester.pumpWidget(_app(Scaffold(body: MathScriptPlayer(script: script))));
    await tester.tap(find.byKey(const ValueKey('ms-next'))); // 호롱
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ms-next'))); // 질문
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('ms-next'))).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('ms-choice-0')));
    await tester.pumpAndSettle();
    expect(find.textContaining('단순한 근'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('ms-next'))).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('ms-choice-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('극값이 없어요'), findsOneWidget);
    expect(find.byKey(const ValueKey('ms-choice-2')), findsNothing);
  });

  testWidgets('MathText: 위첨자는 별도 글자로 그려진다', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: MathText('x^2+{1/3}'))));
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.textContaining('^'), findsNothing);
  });
}
