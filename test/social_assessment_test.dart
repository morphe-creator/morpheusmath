import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/social_assessment.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('보기 순서가 바뀌어도 정답 문장과 해설은 같은 문항에 남는다', () {
    final midterm = socialAssessmentUnits(
      SocialAssessmentKind.midterm,
      SocialBook.int1,
    );
    final finalUnits = socialAssessmentUnits(
      SocialAssessmentKind.finalExam,
      SocialBook.int1,
    );
    final integrated = socialAssessmentUnits(
      SocialAssessmentKind.integrated,
      SocialBook.int1,
    );
    expect(midterm.map((unit) => unit.number).toList(), [1, 2, 3, 4, 5, 6]);
    expect(
      finalUnits.map((unit) => unit.number).toList(),
      [7, 8, 9, 10, 11, 12],
    );
    expect(integrated, hasLength(12));
    final int2Mid = socialAssessmentUnits(
      SocialAssessmentKind.midterm,
      SocialBook.int2,
    );
    final int2Final = socialAssessmentUnits(
      SocialAssessmentKind.finalExam,
      SocialBook.int2,
    );
    expect(
      int2Mid.map((unit) => unit.number).toList(),
      [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
    );
    expect(
      int2Final.map((unit) => unit.number).toList(),
      [12, 13, 14, 15, 16, 17],
    );
    expect(
      socialAssessmentUnits(
        SocialAssessmentKind.integrated,
        SocialBook.int2,
      ),
      hasLength(17),
    );
    expect(
      socialAssessmentPool(int2Final, SocialProblemLayer.exam).length,
      greaterThanOrEqualTo(30),
    );
    expect(
      socialAssessmentPool([
        int2Final.first,
      ], SocialProblemLayer.exam).length,
      greaterThanOrEqualTo(20),
    );
    expect(
      socialAssessmentPool(midterm, SocialProblemLayer.exam),
      hasLength(108),
    );
    expect(
      socialAssessmentPool([
        midterm.first,
      ], SocialProblemLayer.exam).length,
      lessThan(20),
    );

    final question = socialAssessmentPool(
      midterm,
      SocialProblemLayer.exam,
    ).firstWhere((item) => item.choices.length > 2);
    final answer = question.choices[question.answerIndex];
    final explanation = question.explanation;
    final displays = <int>{};
    final orders = <String>{};
    for (var seed = 0; seed < 24; seed++) {
      final order = socialChoiceOrder(question, Random(seed));
      expect(order.toSet(), {
        for (var index = 0; index < question.choices.length; index++) index,
      });
      expect(question.choices[question.answerIndex], answer);
      expect(question.explanation, explanation);
      final display = order.indexOf(question.answerIndex);
      expect(question.choices[order[display]], answer);
      displays.add(display);
      orders.add(order.join(','));
    }
    expect(displays.length, greaterThan(1));
    expect(orders.length, greaterThan(1));

    final ox = socialAssessmentPool(midterm, SocialProblemLayer.practice)
        .firstWhere(
          (item) =>
              item.choices.length == 2 &&
              item.choices[0] == 'O' &&
              item.choices[1] == 'X',
        );
    expect(socialChoiceOrder(ox, Random(4)), [0, 1]);

    const numberedExplanation = SocialQuestion(
      id: 'numbered-explanation',
      group: '보기 고정',
      prompt: '해설에서 원문 선지 번호를 가리키는 문항',
      choices: ['가', '나', '다', '라', '마'],
      answerIndex: 3,
      explanation: '정답은 ④이고, ①과 ②는 조건에 맞지 않는다.',
    );
    for (var seed = 0; seed < 12; seed++) {
      expect(
        socialChoiceOrder(numberedExplanation, Random(seed)),
        [0, 1, 2, 3, 4],
      );
    }

    final roller = Random(2);
    int? previous;
    for (var turn = 0; turn < 20; turn++) {
      final order = socialChoiceOrder(
        question,
        roller,
        avoidCorrectDisplay: previous,
      );
      final display = order.indexOf(question.answerIndex);
      if (previous != null) expect(display, isNot(previous));
      previous = display;
    }

    final drawn = socialAssessmentDraw(
      socialAssessmentPool(midterm, SocialProblemLayer.practice),
      25,
      Random(3),
    );
    expect(drawn, hasLength(25));
    expect(drawn.map((item) => item.id).toSet(), hasLength(25));
  });

  testWidgets('통합사회1은 6과 7 사이, 통합사회2는 9와 10 사이에 평가가 놓인다', (
    tester,
  ) async {
    await _pump(tester, yellow: 20, red: 0);
    final int2Mid = tester.getCenter(
      find.byKey(const ValueKey('social-assess-midterm')),
    );
    final unit9 = tester.getCenter(
      find.byKey(const ValueKey('social-unit-INT2-09')),
    );
    final unit10 = tester.getCenter(
      find.byKey(const ValueKey('social-unit-INT2-10')),
    );
    final unit16 = tester.getCenter(
      find.byKey(const ValueKey('social-unit-INT2-16')),
    );
    final int2Final = tester.getCenter(
      find.byKey(const ValueKey('social-assess-final')),
    );
    final int2Integrated = tester.getCenter(
      find.byKey(const ValueKey('social-assess-integrated')),
    );
    expect(int2Mid.dx, greaterThan(unit9.dx));
    expect(int2Mid.dx, lessThan(unit10.dx));
    expect(int2Final.dx, greaterThan(unit16.dx));
    expect(int2Integrated.dx, greaterThan(int2Final.dx));

    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();

    final mid = tester.getCenter(
      find.byKey(const ValueKey('social-assess-midterm')),
    );
    final unit6 = tester.getCenter(
      find.byKey(const ValueKey('social-unit-INT1-06')),
    );
    final unit7 = tester.getCenter(
      find.byKey(const ValueKey('social-unit-INT1-07')),
    );
    final unit12 = tester.getCenter(
      find.byKey(const ValueKey('social-unit-INT1-12')),
    );
    final finalExam = tester.getCenter(
      find.byKey(const ValueKey('social-assess-final')),
    );
    final integrated = tester.getCenter(
      find.byKey(const ValueKey('social-assess-integrated')),
    );
    expect(mid.dx, greaterThan(unit6.dx));
    expect(mid.dx, lessThan(unit7.dx));
    expect(finalExam.dx, greaterThan(unit12.dx));
    expect(integrated.dx, greaterThan(finalExam.dx));
  });

  testWidgets('통합사회2 중간평가는 1–10단원, 기말평가는 12–17단원에서 노란별 3개를 쓴다', (
    tester,
  ) async {
    final container = await _pump(tester, yellow: 20, red: 40, int2Pass: true);
    await _openAssessment(tester, 'social-assess-midterm');
    expect(find.text('1단원부터 10단원까지'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT2-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT2-09')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT2-10')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();
    expect(find.text('중간평가 · 연습문제'), findsOneWidget);
    expect(find.text('1/20'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 31);

    await tester.tap(find.byTooltip('단원 맵'));
    await tester.pumpAndSettle();
    await _openAssessment(tester, 'social-assess-final');
    expect(find.text('12단원부터 17단원까지'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT2-11')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT2-16')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT2-10')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();
    expect(find.text('기말평가 · 연습문제'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 22);

    await tester.tap(find.byTooltip('단원 맵'));
    await tester.pumpAndSettle();
    await _openAssessment(tester, 'social-assess-integrated');
    expect(find.text('1단원부터 17단원까지'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-assess-from')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();
    expect(find.text('통합평가 · 연습문제'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 22);
  });

  testWidgets('중간평가는 이용권이 있어도 시작할 때마다 노란별 3개를 쓴다', (tester) async {
    final container = await _pump(tester, yellow: 20, red: 40, int1Pass: true);
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    await _openAssessment(tester, 'social-assess-midterm');
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT1-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT1-07')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();
    expect(find.text('중간평가 · 연습문제'), findsOneWidget);
    expect(find.text('1/20'), findsOneWidget);
    expect(find.text('하늘별 9개를 사용했습니다.'), findsOneWidget);
    expect(find.text('연습문제로'), findsNothing);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 31);

    await tester.tap(find.byTooltip('단원 맵'));
    await tester.pumpAndSettle();
    expect(find.text('하늘별 31'), findsOneWidget);

    await _openAssessment(tester, 'social-assess-midterm');
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 22);
  });

  testWidgets('기말 실전문제는 해설이 정답 문장에 붙고 노란별 3개를 쓴다', (tester) async {
    final container = await _pump(tester, yellow: 20, red: 0);
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    await _openAssessment(tester, 'social-assess-final');
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT1-07')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT1-06')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('social-assess-layer-exam')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();

    expect(find.text('기말평가 · 실전문제'), findsOneWidget);
    expect(find.text('해설란'), findsOneWidget);
    expect(find.text('정답을 골라주세요.'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 31);

    final pool = socialAssessmentPool(
      socialAssessmentUnits(SocialAssessmentKind.finalExam, SocialBook.int1),
      SocialProblemLayer.exam,
    );
    final stem =
        tester
            .widget<Text>(
              find
                  .descendant(
                    of: find.byKey(const ValueKey('social-question-card')),
                    matching: find.byType(Text),
                  )
                  .first,
            )
            .data ??
        '';
    final question = pool.firstWhere((item) => stem.contains(item.prompt));
    final answer = question.choices[question.answerIndex];
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('social-question-card')),
        matching: find.text(answer),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(find.text('자료와 개념이 맞습니다.'), findsOneWidget);
    expect(find.text(question.explanation), findsOneWidget);
    expect(question.choices[question.answerIndex], answer);
  });

  testWidgets('통합평가는 고른 범위에서 노란별을 빼지 않는다', (tester) async {
    final container = await _pump(tester, yellow: 20, red: 0);
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    await _openAssessment(tester, 'social-assess-integrated');
    expect(find.byKey(const ValueKey('social-assess-from')), findsOneWidget);
    expect(find.byKey(const ValueKey('social-assess-to')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('social-assess-unit-INT1-01')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('social-assess-count-30')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pumpAndSettle();
    expect(find.text('통합평가 · 연습문제'), findsOneWidget);
    expect(find.text('1/30'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-assess-spent')), findsNothing);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 40);
  });

  testWidgets('노란별이 부족하면 중간평가를 시작하지 않는다', (tester) async {
    final container = await _pump(tester, yellow: 20, red: 300, blue: 2, int1Pass: true);
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    await _openAssessment(tester, 'social-assess-midterm');
    await tester.tap(find.byKey(const ValueKey('social-assess-start')));
    await tester.pump();
    expect(find.textContaining('하늘별 9개가 필요해요'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-assess-start')), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 2);
  });

  testWidgets('문제 수보다 문항을 크게 고르면 시작하지 않고 별도 빼지 않는다', (tester) async {
    final container = await _pump(tester, yellow: 20, red: 0);
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    await _openAssessment(tester, 'social-assess-midterm');
    for (final id in ['INT1-02', 'INT1-03', 'INT1-04', 'INT1-05', 'INT1-06']) {
      await tester.tap(find.byKey(ValueKey('social-assess-unit-$id')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('social-assess-layer-exam')));
    await tester.pump();
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('social-assess-count-20')))
          .onSelected,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('social-assess-start')))
          .onPressed,
      isNull,
    );
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
  });

  testWidgets('주소로 들어온 평가도 별이 부족하거나 문제가 모자라면 시작하지 않는다', (tester) async {
    final short = await _pump(
      tester,
      yellow: 20,
      red: 0,
      initial:
          '/social-training/integrated-2/quiz?assessment=midterm&layer=exam&units=INT1-01&count=20',
    );
    await tester.pumpAndSettle();
    expect(find.text('문제를 고르지 못했습니다.'), findsOneWidget);
    expect(short.read(gamificationRepositoryProvider).yellowStars, 20);
  });

  testWidgets('주소로 들어온 평가도 노란별이 부족하면 시작하지 않는다', (tester) async {
    final blocked = await _pump(
      tester,
      yellow: 20,
      red: 0,
      blue: 2,
      initial:
          '/social-training/integrated-2/quiz?assessment=final&layer=practice&units=INT1-07,INT1-08,INT1-09,INT1-10,INT1-11,INT1-12&count=20',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('하늘 별 9개가 필요해요'), findsOneWidget);
    expect(blocked.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(blocked.read(gamificationRepositoryProvider).blueStars, 2);
  });
}

Future<void> _openAssessment(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(
    find.byKey(ValueKey(key)),
    500,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required int yellow,
  required int red,
  int blue = 40,
  bool int1Pass = false,
  bool int2Pass = false,
  String initial = '/social-training/integrated-2',
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.yellowStars: yellow,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.soundEffectsEnabled: false,
    if (int1Pass) StorageKeys.socialInt1TreeOwned: true,
    if (int2Pass) StorageKeys.socialInt2TreeOwned: true,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/social-training/integrated-2',
        builder: (_, _) => const SocialIntegratedTrainingScreen(),
        routes: [
          GoRoute(
            path: 'quiz',
            builder: (_, state) => SocialIntegratedQuizScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
              layerName: state.uri.queryParameters['layer'] ?? '',
              assessmentId: state.uri.queryParameters['assessment'],
              assessmentUnits: state.uri.queryParameters['units'] ?? '',
              assessmentCount:
                  int.tryParse(state.uri.queryParameters['count'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  final quiz = find.byType(SocialIntegratedQuizScreen);
  final anchor = quiz.evaluate().isNotEmpty
      ? quiz
      : find.byType(SocialIntegratedTrainingScreen);
  return ProviderScope.containerOf(tester.element(anchor));
}
