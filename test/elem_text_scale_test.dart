import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';

const _landscape = Size(920, 414);

Future<void> _setSize(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _landscape;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

double _scaler(WidgetTester tester, Finder finder) =>
    MediaQuery.textScalerOf(tester.element(finder)).scale(1.0);

ElemLessonPlan _dialoguePlan() => const ElemLessonPlan(
      unitId: 'u',
      treeId: 't',
      title: '분수',
      steps: [
        ElemConceptStep(
          title: '쌓기',
          type: 'dialogue',
          beats: [
            ElemStepBeat(
              speech: '분수는 {3/4}처럼 보여.',
              boardExpr: '{3/4}',
              boardRule: '분자를 위에 써요.',
            ),
          ],
        ),
      ],
    );

ElemTree _tree({required String id}) {
  return ElemTree(
    id: id,
    title: '연습',
    cycle: ElemCycle.foundation,
    achievementCodes: const ['x'],
    summary: '요약',
    screens: const [],
    stages: [
      ElemStage(
        id: 'stage-font-scale-test',
        kind: ElemStageKind.compute,
        title: '연산',
        seconds: 8,
        typeId: 'type-font-scale-test',
        questionCount: 1,
        passCorrect: 1,
        gen: (random, i) => const ElemProblem(
          prompt: '{3/4}는 얼마일까요?',
          answer: '0.75',
          explanation: '{3/4}는 0.75예요.',
        ),
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('배율 단계는 0.7부터 1.6까지이고 가장 가까운 값으로 맞춘다', () {
    expect(ElemTextScale.steps, [0.7, 0.85, 1.0, 1.2, 1.4, 1.6]);
    expect(ElemTextScale.sanitize(null), 1.0);
    expect(ElemTextScale.sanitize(1.19), 1.2);
    expect(ElemTextScale.increase(1.0), 1.2);
    expect(ElemTextScale.decrease(1.0), 0.85);
    expect(ElemTextScale.decrease(0.85), 0.7);
    expect(ElemTextScale.canDecrease(0.85), isTrue);
    expect(ElemTextScale.canDecrease(0.7), isFalse);
    expect(ElemTextScale.canIncrease(1.6), isFalse);
    expect(ElemTextScale.increase(1.6), 1.6);
    expect(ElemTextScale.leftKey, isNot(contains('elem_course_v1')));
    expect(ElemTextScale.rightKey, isNot(contains('elem_course_v1')));
  });

  testWidgets('뒤로가기 같은 줄에 왼쪽·오른쪽 글자 크기 단추가 있다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(
      _app(
        const ElemPageScaffold(
          title: '제목',
          right: '1 / 1',
          body: SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final back = tester.getRect(find.byTooltip('뒤로'));
    final leftDown = tester.getRect(find.byKey(const ValueKey('elem-scale-left-down')));
    final leftUp = tester.getRect(find.byKey(const ValueKey('elem-scale-left-up')));
    final rightDown = tester.getRect(find.byKey(const ValueKey('elem-scale-right-down')));
    final rightUp = tester.getRect(find.byKey(const ValueKey('elem-scale-right-up')));

    expect((back.center.dy - leftUp.center.dy).abs(), lessThan(8));
    expect(leftDown.left, greaterThan(back.left));
    expect(leftUp.left, greaterThan(leftDown.left));
    expect(rightDown.left, greaterThan(leftUp.right));
    expect(rightUp.left, greaterThan(rightDown.left));
    expect(leftUp.center.dx, lessThan(_landscape.width / 2));
    expect(rightUp.center.dx, greaterThan(_landscape.width / 2));
  });

  testWidgets('왼쪽 단추는 왼쪽 글자와 분수만 키우고, 오른쪽은 그대로다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(
      _app(
        ElemPageScaffold(
          title: '크기',
          body: Row(
            children: [
              Expanded(
                child: ElemTextScalePane.left(
                  child: elemMathText(
                    '왼쪽 {3/4}',
                    key: const ValueKey('scale-left-text'),
                    style: const TextStyle(fontSize: 24, height: 1.2),
                  ),
                ),
              ),
              Expanded(
                child: ElemTextScalePane.right(
                  child: elemMathText(
                    '오른쪽 {3/4}',
                    key: const ValueKey('scale-right-text'),
                    style: const TextStyle(fontSize: 24, height: 1.2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final leftFrac = find.descendant(
      of: find.byKey(const ValueKey('scale-left-text')),
      matching: find.byType(ElemStackedFraction),
    );
    final rightFrac = find.descendant(
      of: find.byKey(const ValueKey('scale-right-text')),
      matching: find.byType(ElemStackedFraction),
    );
    expect(leftFrac, findsOneWidget);
    expect(rightFrac, findsOneWidget);

    final leftBefore = tester.getSize(leftFrac);
    final rightBefore = tester.getSize(rightFrac);
    expect(_scaler(tester, find.byKey(const ValueKey('scale-left-text'))), 1.0);
    expect(_scaler(tester, find.byKey(const ValueKey('scale-right-text'))), 1.0);

    await tester.tap(find.byKey(const ValueKey('elem-scale-left-up')));
    await tester.pumpAndSettle();

    expect(_scaler(tester, find.byKey(const ValueKey('scale-left-text'))), 1.2);
    expect(_scaler(tester, find.byKey(const ValueKey('scale-right-text'))), 1.0);
    expect(tester.getSize(leftFrac).height, greaterThan(leftBefore.height));
    expect(tester.getSize(rightFrac).height, rightBefore.height);
  });

  testWidgets('글자 크기는 저장했다가 다시 열면 그대로다', (tester) async {
    await _setSize(tester);
    Widget page() => _app(
          ElemPageScaffold(
            title: '저장',
            body: ElemTextScalePane.left(
              child: const Text('본문', key: ValueKey('scale-persist-text'), style: TextStyle(fontSize: 20)),
            ),
          ),
        );

    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-scale-left-up')));
    await tester.pumpAndSettle();
    expect(_scaler(tester, find.byKey(const ValueKey('scale-persist-text'))), 1.2);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(ElemTextScale.leftKey), 1.2);

    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(_scaler(tester, find.byKey(const ValueKey('scale-persist-text'))), 1.2);
  });

  testWidgets('개념 대화 화면에도 왼쪽·오른쪽 단추가 있고 왼쪽만 커진다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemStepConceptView(title: '분수', plan: _dialoguePlan())));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('elem-scale-left-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-scale-right-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-board-expr')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-step-speech')), findsOneWidget);

    final boardBefore = _scaler(tester, find.byKey(const ValueKey('elem-board-expr')));
    final talkBefore = _scaler(tester, find.byKey(const ValueKey('elem-step-speech')));
    expect(boardBefore, 1.0);
    expect(talkBefore, 1.0);

    await tester.tap(find.byKey(const ValueKey('elem-scale-left-up')));
    await tester.pumpAndSettle();
    expect(_scaler(tester, find.byKey(const ValueKey('elem-board-expr'))), 1.2);
    expect(_scaler(tester, find.byKey(const ValueKey('elem-step-speech'))), 1.0);
  });

  testWidgets('초등 문제 화면은 양쪽 단추가 있고, 중등 문제 화면은 오른쪽(연습장) 단추를 숨긴다', (tester) async {
    await _setSize(tester);

    await tester.pumpWidget(
      _app(
        ElemPracticeScreen(
          tree: _tree(id: '초1-테스트'),
          stageIndex: 0,
          random: Random(1),
          questionCount: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-scale-left-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-scale-right-up')), findsOneWidget);
    expect(_scaler(tester, find.byKey(const ValueKey('elem-prompt'))), 1.0);
    await tester.tap(find.byKey(const ValueKey('elem-scale-left-up')));
    await tester.pumpAndSettle();
    expect(_scaler(tester, find.byKey(const ValueKey('elem-prompt'))), 1.2);

    await tester.pumpWidget(
      _app(
        ElemPracticeScreen(
          tree: _tree(id: '중1-테스트'),
          stageIndex: 0,
          random: Random(1),
          questionCount: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-scale-left-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-scale-right-up')), findsNothing);
  });

  test('짧은 칠판 식은 30, 긴 요약은 17이다', () {
    expect(ElemText.boardSize('{3/4}'), ElemText.boardExpr);
    expect(ElemText.boardSize('y=2x+1'), ElemText.boardExpr);
    expect(ElemText.boardSize('높이에 따른 기온 변화 → 대류권 · 성층권 · 중간권 · 열권 ┃ 흡수한 에너지 = 방출한 에너지'), ElemText.boardBody);
    expect(ElemText.boardExpr, 30);
    expect(ElemText.boardBody, 17);
    expect(ElemText.bubble, 21);
  });

  testWidgets('긴 칠판 본문은 가로 폰에서도 넘치지 않고 본문 크기로 나온다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 360);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const board = '높이에 따른 기온 변화 → 대류권 · 성층권 · 중간권 · 열권 ┃ 흡수한 에너지 = 방출한 에너지(복사 평형) → 평균 기온 일정 ┃ 온실 기체가 지구 복사를 흡수 · 재방출(온실 효과) → 온실 기체 증가 → 지구 온난화';
    final plan = ElemLessonPlan(
      unitId: 'u',
      treeId: 't',
      title: '날씨와 기후변화',
      steps: [
        ElemConceptStep(
          title: '오늘의 핵심',
          type: 'dialogue',
          beats: [
            ElemStepBeat(
              speech: '오늘의 핵심부터 말할게요. 지구는 대기로 둘러싸여 있고, 흡수한 태양 에너지만큼 우주로 내보내서 평균 기온이 일정해요.',
              boardExpr: board,
              boardRule: '복사 평형: 흡수하는 양과 방출하는 양이 같아 온도가 일정하게 유지되는 상태',
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(_app(ElemStepConceptView(title: '날씨와 기후변화 · 1차시 개념', plan: plan)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final expr = tester.widget<Text>(find.byKey(const ValueKey('elem-board-expr')));
    expect(expr.style!.fontSize, ElemText.boardBody);

    // A- 가 하한(0.7)까지 내려가고, 그 배율에서도 넘치지 않는다.
    await tester.tap(find.byKey(const ValueKey('elem-scale-left-down')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-scale-left-down')));
    await tester.pumpAndSettle();
    expect(_scaler(tester, find.byKey(const ValueKey('elem-board-expr'))), 0.7);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('elem-scale-left-down')), findsOneWidget);
    final down = tester.widget<InkWell>(find.descendant(
      of: find.byKey(const ValueKey('elem-scale-left-down')),
      matching: find.byType(InkWell),
    ));
    expect(down.onTap, isNull);
  });
}