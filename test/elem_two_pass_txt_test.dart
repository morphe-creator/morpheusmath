import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_pass_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final src = File(
    'docs/elementary_concepts/h1-polynomial.guide.txt',
  ).readAsStringSync();

  test('다항식 풀이 학습 txt 22유형(1~5차시, 4차시 심화 포함)을 오류 없이 읽는다', () {
    final txt = parseElemTwoPassTxt(src);
    expect(txt.issues, isEmpty, reason: txt.issues.join('\n'));
    expect(txt.unitId, 'h1-polynomial');
    expect(txt.guides.map((g) => g.id), [
      'ADD-1',
      'ADD-2',
      'MUL-1',
      'MUL-2',
      'DIV-1',
      'DIV-2',
      'DIV-3',
      'IDT-1',
      'REM-1',
      'REM-2',
      'REM-3',
      'IDT-2',
      'IDT-3',
      'REM-4',
      'REM-5',
      'REM-6',
      'REM-7',
      'FAC-1',
      'FAC-2',
      'FAC-3',
      'FAC-4',
      'FAC-5',
    ]);
    for (final g in txt.guides) {
      expect(g.treeId, startsWith('고1-다항식-0'));
      expect(g.pass.entryPrompt, kElemTwoPassEntryPrompt);
      expect(g.pass.steps.length, greaterThanOrEqualTo(2), reason: g.id);
      expect(g.pass.workedExample, isNotNull);
      expect(g.pass.hasMoreWays, isTrue, reason: g.id);
      for (final s in g.pass.steps) {
        expect(s.answer, inInclusiveRange(0, s.choices.length - 1));
      }
    }
    final mul2 = txt.must('MUL-2');
    expect(mul2.alternatives.single.name, 'a, b 직접 구하기');
    expect(mul2.whyNot, contains('정수가 아니어서'));
    expect(mul2.comparison, contains('변형 공식'));
    expect(txt.must('DIV-1').whyNot, contains('세로 나눗셈'));
    expect(txt.must('DIV-3').whyNot, contains('나머지정리'));
    expect(txt.must('ADD-1').alternatives.single.name, '칸별 뺄셈');
  });

  test('잘못 쓴 줄은 줄 번호와 함께 알려 준다', () {
    const bad = '''@unit x
## 유형 T-1 시험
@tree 고1-다항식-01
무엇을 묻나: a
중요한 값: b
첫 걸음: c
걸음 1: 질문
보기: 가 | 나
정답: 다
맞으면: o
틀리면: x
칠판: k
다른 풀이: 이름만
엉뚱한 줄: z
넘기기: 끝
''';
    final txt = parseElemTwoPassTxt(bad);
    final msgs = txt.issues.map((e) => e.toString()).toList();
    expect(
      msgs.any((m) => m.startsWith('7번째 줄') && m.contains('보기에 없어요')),
      isTrue,
      reason: msgs.join('\n'),
    );
    expect(msgs.any((m) => m.startsWith('13번째 줄')), isTrue);
    expect(msgs.any((m) => m.startsWith('14번째 줄')), isTrue);
    expect(txt.guides, isEmpty);
  });

  test('예전 Dart 호출(선택 구역 없음)은 그대로 동작한다', () {
    final g = ElemTwoPass(
      kind: 'k',
      asked: 'a',
      data: 'd',
      firstMove: 'f',
      steps: [
        ElemTwoPassStep(
          ask: 'q',
          choices: ['1', '2'],
          answer: 0,
          ifRight: 'r',
          ifWrong: 'w',
          board: 'b',
        ),
      ],
    );
    expect(g.alternatives, isEmpty);
    expect(g.comparison, isNull);
    expect(g.whyNot, isNull);
    expect(g.entryPrompt, isNull);
    expect(g.hasMoreWays, isFalse);
  });

  testWidgets('같이 풀기를 마치면 다른 풀이 · 비교 · 안 되는 경우를 보여 준다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final guide = parseElemTwoPassTxt(src).must('DIV-1');
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ElemTwoPassView(
          problem: const ElemProblem(
            prompt: '(x³ + 5x − 2) ÷ (x − 2)의 몫과 나머지는?',
            answer: '1',
            explanation: 'e',
          ),
          guide: guide,
          onDone: () => done = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(kElemTwoPassEntryPrompt), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('elem-twopass-start')));
    await tester.pumpAndSettle();
    for (var s = 0; s < guide.steps.length; s++) {
      final btn = find.byKey(
        ValueKey('elem-twopass-choice-${guide.steps[s].answer}'),
      );
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('elem-twopass-next')));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('다른 풀이도 있어요'), findsOneWidget);
    expect(find.textContaining('두 풀이를 견주면'), findsNothing);
    final recap = find.byKey(const ValueKey('elem-twopass-recap-next'));
    await tester.tap(recap);
    await tester.pumpAndSettle();
    expect(find.textContaining('다른 풀이도 있어요'), findsNothing);
    expect(find.textContaining('두 풀이를 견주면'), findsOneWidget);
    expect(find.textContaining('이런 경우는 조심해요'), findsNothing);
    await tester.tap(recap);
    await tester.pumpAndSettle();
    expect(find.textContaining('이런 경우는 조심해요'), findsOneWidget);
    await tester.tap(recap);
    await tester.pumpAndSettle();
    expect(find.text(guide.handoff), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-twopass-go')));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('다항식 괄호 앞 마이너스: 시범은 한 단계씩, 같이 풀기에서 질문만 표시', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final guide = parseElemTwoPassTxt(src).must('ADD-1');
    Finder k(String v) => find.byKey(ValueKey(v));
    Future<void> tap(String key) async {
      await tester.tap(k(key));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      MaterialApp(
        home: ElemTwoPassView(
          problem: const ElemProblem(
            prompt: '새로운 문제',
            answer: '1',
            explanation: '해설',
          ),
          guide: guide,
          explainFirst: true,
          onDone: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(k('elem-twopass-msg-0'), findsOneWidget);
    expect(k('elem-twopass-msg-1'), findsNothing);
    await tap('elem-twopass-guide-open');
    expect(k('elem-twopass-brief'), findsOneWidget);
    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();
    await tap('elem-twopass-explain');
    expect(k('elem-twopass-line-0'), findsOneWidget);
    expect(k('elem-twopass-line-1'), findsNothing);
    expect(find.textContaining('1단계.'), findsOneWidget);
    expect(find.textContaining('2단계.'), findsNothing);
    await tap('elem-twopass-explain-next');
    expect(k('elem-twopass-line-1'), findsOneWidget);
    expect(find.textContaining('1단계.'), findsNothing);
    expect(find.textContaining('2단계.'), findsOneWidget);
    await tap('elem-twopass-explain-next');
    expect(find.textContaining('정리하면,'), findsOneWidget);
    expect(k('elem-twopass-choice-0'), findsNothing);
    await tap('elem-twopass-start');
    expect(k('elem-twopass-line-0'), findsNothing);
    expect(find.text(guide.steps.first.ask), findsOneWidget);
    expect(find.textContaining('정리하면,'), findsNothing);
    expect(k('elem-twopass-choice-0'), findsOneWidget);
    await tap('elem-twopass-history');
    expect(find.textContaining('정리하면,'), findsWidgets);
    await tap('elem-twopass-history');
    expect(find.textContaining('정리하면,'), findsNothing);
    expect(find.text(guide.steps.first.ask), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
