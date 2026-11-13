import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_theory_screen.dart';

const _problem = GrammarMcProblem(
  id: 'layout-q1',
  prompt: '알맞은 설명을 고르세요.',
  sentence: 'She looks happy.',
  options: ['주어를 설명한다', '목적어를 설명한다', '시간을 나타낸다', '장소를 나타낸다'],
  correctIndex: 0,
  explanation: 'happy는 주어 She를 설명한다.',
);

Widget _app() {
  return const ProviderScope(
    child: MaterialApp(
      home: GrammarMiniQuizScreen(
        pageTitle: '감각동사',
        conceptParagraphs: ['2형식에서는 보어가 주어를 설명한다.'],
        problems: [_problem],
        initialSelected: {},
      ),
    ),
  );
}

void main() {
  testWidgets('넓은 화면은 개념과 문제를 좌우로 분리한다', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pump();

    expect(
      find.byKey(const ValueKey('grammar-mini-wide-layout')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('grammar-mini-narrow-layout')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('grammar-mini-concept-panel')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('grammar-mini-question-panel')),
      findsOneWidget,
    );
  });

  testWidgets('좁은 화면은 개념과 문제를 세로로 분리한다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pump();

    expect(
      find.byKey(const ValueKey('grammar-mini-narrow-layout')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('grammar-mini-wide-layout')),
      findsNothing,
    );
    expect(find.text('알맞은 설명을 고르세요.'), findsOneWidget);
  });
}
