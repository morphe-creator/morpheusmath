import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GoRouter router({String initialLocation = '/social-training/integrated-2'}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/social-training/integrated-2',
          builder: (_, _) => const SocialIntegratedTrainingScreen(),
          routes: [
            GoRoute(
              path: 'notes',
              builder: (_, state) => SocialIntegratedNotesScreen(
                unitId: state.uri.queryParameters['unit'] ?? '',
              ),
            ),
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
  }

  testWidgets('1단원 개념문제를 열고 빈 단원과 12단원을 확인한다', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router()));
    await tester.pump();

    expect(find.text('사회학습소'), findsOneWidget);
    expect(find.text('통합사회2 · 인권, 정의, 경제, 평화, 미래'), findsOneWidget);
    expect(find.text('인권 보장과 헌법'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-01')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('개념문제  9문항'), findsNothing);
    expect(find.text('개념 정리'), findsOneWidget);
    expect(find.text('연습문제'), findsOneWidget);
    expect(find.text('(98)'), findsOneWidget);
    expect(find.text('실전문제'), findsOneWidget);
    expect(find.text('(23)'), findsOneWidget);
    final notes = tester.getTopLeft(find.widgetWithText(FilledButton, '개념 정리'));
    final practice = tester.getTopLeft(
      find.widgetWithText(FilledButton, '연습문제'),
    );
    final exam = tester.getTopLeft(find.widgetWithText(FilledButton, '실전문제'));
    expect(notes.dy, closeTo(practice.dy, 1));
    expect(practice.dy, closeTo(exam.dy, 1));
    expect(notes.dx, lessThan(practice.dx));
    expect(practice.dx, lessThan(exam.dx));

    await tester.tap(find.text('개념 정리'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await goToNotesEnd(tester);
    await tester.tap(find.text('개념문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1단원 · 개념문제'), findsOneWidget);
    expect(find.textContaining('사회적으로 큰 성과를 낸 사람'), findsOneWidget);
    expect(find.text('확인'), findsOneWidget);

    final go = GoRouter.of(tester.element(find.text('1단원 · 개념문제')));
    go.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    go.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-02')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('개념문제  준비 중'), findsNothing);
    expect(find.text('개념 정리'), findsOneWidget);
    expect(find.text('연습문제'), findsOneWidget);
    expect(find.text('(100)'), findsOneWidget);
    expect(find.text('실전문제'), findsOneWidget);
    expect(find.text('(24)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('인권 보장의 역사적 전개'), findsWidgets);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-03')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-03')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('헌법과 기본권'), findsWidgets);
    // 단원 제목과 어긋난 교육과정 줄은 지웠다.
    expect(find.text('인권 문제의 양상과 해결 방안'), findsNothing);
    expect(find.text('(78)'), findsOneWidget);
    expect(find.text('(64)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-04')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-04')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('기본권의 종류'), findsWidgets);
    // 단원 제목과 어긋난 교육과정 줄은 지웠다.
    expect(find.text('정의의 의미와 분배적·교정적 정의'), findsNothing);
    expect(find.text('(112)'), findsOneWidget);
    expect(find.text('(26)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-05')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-05')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('기본권 제한과 충돌'), findsWidgets);
    // 단원 제목과 어긋난 교육과정 줄은 지웠다.
    expect(find.text('다양한 정의관의 특징과 적용'), findsNothing);
    expect(find.text('(100)'), findsOneWidget);
    expect(find.text('(24)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-06')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-06')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('인권 침해와 권리 구제'), findsWidgets);
    // 단원 제목과 어긋난 교육과정 줄은 지웠다.
    expect(find.text('사회 정의 실현을 위한 노력'), findsNothing);
    expect(find.text('(110)'), findsOneWidget);
    expect(find.text('(29)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-07')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-07')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('사회 정의와 불평등'), findsWidgets);
    // 단원 제목과 어긋난 교육과정 줄은 지웠다.
    expect(find.text('자본주의의 전개와 시장경제'), findsNothing);
    expect(find.text('(110)'), findsOneWidget);
    expect(find.text('(29)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-08')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-08')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('합리적 선택과 경제 주체'), findsWidgets);
    expect(find.text('합리적 선택과 경제 주체의 역할'), findsOneWidget);
    expect(find.text('(128)'), findsOneWidget);
    expect(find.text('(35)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-09')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-09')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('금융 생활과 자산 관리'), findsWidgets);
    expect(find.text('자산 관리와 금융 생활 설계'), findsOneWidget);
    expect(find.text('(111)'), findsOneWidget);
    expect(find.text('(29)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-10')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-10')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('국제 분업과 무역'), findsWidgets);
    expect(find.text('(111)'), findsOneWidget);
    expect(find.text('(32)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-11')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-11')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('세계화와 지역 변화'), findsWidgets);
    expect(find.text('세계화의 다양한 양상과 문제'), findsOneWidget);
    expect(find.text('(103)'), findsOneWidget);
    expect(find.text('(27)'), findsOneWidget);
    expect(find.text('준비 중'), findsNothing);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-12')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('개념문제  10문항'), findsNothing);
    expect(find.text('개념 정리'), findsOneWidget);
    expect(find.text('(103)'), findsOneWidget);
    expect(find.text('(28)'), findsOneWidget);
    expect(find.text('평화 실현을 위한 국제 사회 행위 주체의 역할'), findsOneWidget);

    await tester.tap(find.text('개념 정리'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await goToNotesEnd(tester);
    await tester.tap(find.text('개념문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('13단원 · 개념문제'), findsOneWidget);
    expect(find.textContaining('국제 분쟁은 영토·자원'), findsOneWidget);
    expect(find.text('확인'), findsOneWidget);
  });

  testWidgets('개념 정리와 문제 화면에서 한눈에 보기와 용어 정리를 연다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    void expectCompact(String label) {
      final button = find.widgetWithText(TextButton, label);
      expect(button, findsOneWidget);
      final size = tester.getSize(button);
      expect(size.height, lessThan(36));
      expect(size.width, lessThan(96));
    }

    Future<void> openAndClose({
      required String label,
      required Finder inDialog,
    }) async {
      await tester.tap(find.widgetWithText(TextButton, label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.descendant(of: find.byType(Dialog), matching: inDialog),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('닫기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router(
          initialLocation: '/social-training/integrated-2/notes?unit=INT2-01',
        ),
      ),
    );
    await tester.pump();
    expectCompact('한눈에 보기');
    expectCompact('용어 정리');
    await openAndClose(
      label: '한눈에 보기',
      inDialog: find.textContaining('보편성은 모든 인간이 인권의 주체'),
    );
    await openAndClose(label: '용어 정리', inDialog: find.text('천부성'));

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router(
          initialLocation:
              '/social-training/integrated-2/quiz?unit=INT2-01&layer=practice',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('1단원 · 연습문제'), findsOneWidget);
    expectCompact('한눈에 보기');
    expectCompact('용어 정리');
    await openAndClose(
      label: '한눈에 보기',
      inDialog: find.textContaining('실질적 권리 보장'),
    );
    await openAndClose(
      label: '용어 정리',
      inDialog: find.textContaining('인간이라는 이유로 가지는 권리'),
    );
  });

  test('연습 문항은 20부터 10개씩 고르고 10개로 나눈다', () {
    expect(socialPracticeSessionSizes(80), [20, 30, 40, 50, 60, 70, 80]);
    expect(socialPracticeSessionSizes(72), [20, 30, 40, 50, 60, 70]);
    expect(socialPracticeSessionSizes(19), isEmpty);

    final bank = socialIntegrated2ById('INT2-01')!.practiceQuestions;
    final queue = socialPracticeQueue(bank, 20, Random(7));
    expect(queue, hasLength(20));
    expect(queue.map((question) => question.id).toSet(), hasLength(20));
    expect(socialPracticeRound(queue, 0), hasLength(10));
    expect(socialPracticeRound(queue, 10), hasLength(10));
    expect(
      socialPracticeRound(queue, 0).map((question) => question.id).toList(),
      isNot(
        socialPracticeRound(queue, 10).map((question) => question.id).toList(),
      ),
    );
  });

  testWidgets('개념 정리 맨 아래에서 학습완료를 누르면 개념문제로 간다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router(
          initialLocation: '/social-training/integrated-2/notes?unit=INT2-01',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('용어'), findsNothing);
    expect(find.text('천부성'), findsNothing);
    await goToNotesEnd(tester);
    await tester.pump();
    expect(find.text('개념문제').hitTestable(), findsOneWidget);

    await tester.tap(find.text('개념문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('1단원 · 개념문제'), findsOneWidget);
    expect(find.textContaining('사회적으로 큰 성과를 낸 사람'), findsOneWidget);
    expect(find.text('자료 읽기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('실전 해설란은 정답을 고르라는 안내를 보여 준다', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router(
          initialLocation:
              '/social-training/integrated-2/quiz?unit=INT2-01&layer=exam',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('1단원 · 실전문제'), findsOneWidget);
    expect(find.text('이전'), findsNothing);
    expect(find.text('해설란'), findsOneWidget);
    expect(find.text('정답을 골라주세요.'), findsOneWidget);
    expect(find.text('자료 읽기'), findsNothing);
    expect(find.text('보기를 고르면, 자료가 어떤 개념과 닿는지 적어 둡니다.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('연습문제는 고른 수에서 무작위 10문항만 보여 준다', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router(
          initialLocation:
              '/social-training/integrated-2/quiz?unit=INT2-01&layer=practice',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('1단원 · 연습문제'), findsOneWidget);
    expect(find.text('20문항'), findsOneWidget);
    expect(find.text('80문항'), findsOneWidget);
    expect(find.text('10문항'), findsNothing);
    expect(find.text('90문항'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-practice-count-20')));
    await tester.pump();

    expect(find.text('1/10 · 1-10/20'), findsOneWidget);
    expect(find.text('확인'), findsOneWidget);
    expect(find.text('이전'), findsNothing);
    expect(find.text('다음 10문항'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('좁은 화면에서도 문제 칸은 왼쪽, 안내 칸은 오른쪽이다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router(
          initialLocation:
              '/social-training/integrated-2/quiz?unit=INT2-01&layer=exam',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('이전'), findsNothing);
    final question = tester.getRect(
      find.byKey(const ValueKey('social-question-card')),
    );
    final reading = tester.getRect(
      find.byKey(const ValueKey('social-reading-card')),
    );
    expect(reading.left, greaterThan(question.right - 1));
    expect((question.top - reading.top).abs(), lessThan(8));
    expect((question.height - reading.height).abs(), lessThan(8));
    expect(tester.takeException(), isNull);
  });

  test('통합사회1은 다섯 영역, 12단원이다', () {
    final units = socialIntegrated1Units;
    expect(socialIntegrated1Areas, hasLength(5));
    expect(units, hasLength(12));
    expect(units.first.id, 'INT1-01');
    expect(units.first.title, '통합적 관점');
    expect(units.first.conceptQuestions, hasLength(11));
    expect(units.first.practiceQuestions, hasLength(82));
    expect(units.first.examQuestions, hasLength(18));
    expect(units.first.glossary, hasLength(5));
    expect(units.first.hasNotes, isTrue);
    expect(units[1].id, 'INT1-02');
    expect(units[1].title, '행복의 의미와 기준');
    expect(units[1].conceptQuestions, hasLength(10));
    expect(units[1].practiceQuestions, hasLength(82));
    expect(units[1].examQuestions, hasLength(18));
    expect(units[1].glossary, hasLength(5));
    expect(units[1].hasNotes, isTrue);
    expect(units[2].id, 'INT1-03');
    expect(units[2].title, '행복의 조건');
    expect(units[2].conceptQuestions, hasLength(12));
    expect(units[2].practiceQuestions, hasLength(82));
    expect(units[2].examQuestions, hasLength(18));
    expect(units[2].glossary, hasLength(5));
    expect(units[2].hasNotes, isTrue);
    expect(units[3].id, 'INT1-04');
    expect(units[3].title, '자연환경과 인간 생활');
    expect(units[3].conceptQuestions, hasLength(10));
    expect(units[3].practiceQuestions, hasLength(82));
    expect(units[3].examQuestions, hasLength(18));
    expect(units[3].glossary, hasLength(7));
    expect(units[3].hasNotes, isTrue);
    expect(units[4].id, 'INT1-05');
    expect(units[4].title, '자연관');
    expect(units[4].conceptQuestions, hasLength(10));
    expect(units[4].practiceQuestions, hasLength(82));
    expect(units[4].examQuestions, hasLength(18));
    expect(units[4].glossary, hasLength(7));
    expect(units[4].hasNotes, isTrue);
    expect(units[5].id, 'INT1-06');
    expect(units[5].title, '환경 문제와 생태 시민');
    expect(units[5].conceptQuestions, hasLength(20));
    expect(units[5].practiceQuestions, hasLength(82));
    expect(units[5].examQuestions, hasLength(18));
    expect(units[5].glossary, hasLength(9));
    expect(units[5].hasNotes, isTrue);
    expect(units[6].id, 'INT1-07');
    expect(units[6].title, '문화권과 문화 변동');
    expect(units[6].conceptQuestions, hasLength(12));
    expect(units[6].practiceQuestions, hasLength(82));
    expect(units[6].examQuestions, hasLength(18));
    expect(units[6].glossary, hasLength(9));
    expect(units[6].hasNotes, isTrue);
    expect(units[7].id, 'INT1-08');
    expect(units[7].title, '문화 상대주의와 보편 윤리');
    expect(units[7].conceptQuestions, hasLength(12));
    expect(units[7].practiceQuestions, hasLength(82));
    expect(units[7].examQuestions, hasLength(18));
    expect(units[7].glossary, hasLength(6));
    expect(units[7].hasNotes, isTrue);
    expect(units[8].id, 'INT1-09');
    expect(units[8].title, '다문화 사회');
    expect(units[8].conceptQuestions, hasLength(10));
    expect(units[8].practiceQuestions, hasLength(82));
    expect(units[8].examQuestions, hasLength(18));
    expect(units[8].glossary, hasLength(9));
    expect(units[8].hasNotes, isTrue);
    expect(units[9].id, 'INT1-10');
    expect(units[9].title, '산업화와 도시화');
    expect(units[9].conceptQuestions, hasLength(10));
    expect(units[9].practiceQuestions, hasLength(82));
    expect(units[9].examQuestions, hasLength(18));
    expect(units[9].glossary, hasLength(9));
    expect(units[9].hasNotes, isTrue);
    expect(units[10].id, 'INT1-11');
    expect(units[10].title, '교통과 생활 양식');
    expect(units[10].conceptQuestions, hasLength(10));
    expect(units[10].practiceQuestions, hasLength(82));
    expect(units[10].examQuestions, hasLength(18));
    expect(units[10].glossary, hasLength(9));
    expect(units[10].hasNotes, isTrue);
    expect(units[11].id, 'INT1-12');
    expect(units[11].title, '지역 공간의 변화');
    expect(units[11].conceptQuestions, hasLength(13));
    expect(units[11].practiceQuestions, hasLength(82));
    expect(units[11].examQuestions, hasLength(18));
    expect(units[11].glossary, hasLength(9));
    expect(units[11].hasNotes, isTrue);
    expect(units.last.id, 'INT1-12');
    expect(units.every((unit) => unit.hasQuestions), isTrue);
  });

  testWidgets('왼쪽 위에서 통합사회1의 12단원으로 바꾼다', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router()));
    await tester.pump();

    expect(find.text('통합사회2 · 인권, 정의, 경제, 평화, 미래'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-book-int1')), findsOneWidget);
    expect(find.byKey(const ValueKey('social-book-int2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-01')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1단원 · 인권 보장과 헌법'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    expect(find.text('Word 파일받기'), findsOneWidget);
    final int2Area = tester.getRect(
      find.byKey(const ValueKey('social-unit-area-INT2-01')),
    );
    final int2Pdf = tester.getRect(
      find.byKey(const ValueKey('social-pdf-INT2-01')),
    );
    expect(int2Pdf.left, greaterThan(int2Area.left));
    expect((int2Pdf.center.dy - int2Area.center.dy).abs(), lessThan(14));
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('인권의 의미와 특징 원고 PDF'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-pdf-file-개념 정리')), findsOneWidget);
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Word 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('인권의 의미와 특징 Word'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-word-file-연습문제')), findsOneWidget);
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();

    expect(find.text('통합사회1 · 인간, 행복, 자연, 문화, 공간'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-unit-INT2-01')), findsNothing);
    expect(find.byKey(const ValueKey('social-unit-INT1-01')), findsOneWidget);
    expect(find.text('통합적 관점'), findsWidgets);
    expect(find.byKey(const ValueKey('social-tree-buy')), findsOneWidget);
    expect(find.text('학습 자유이용권'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-01')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);

    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-02')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    expect(find.text('Word 파일받기'), findsOneWidget);
    final titleBox = tester.getRect(
      find.byKey(const ValueKey('social-unit-title-INT1-02')),
    );
    final areaBox = tester.getRect(
      find.byKey(const ValueKey('social-unit-area-INT1-02')),
    );
    final pdfBox = tester.getRect(
      find.byKey(const ValueKey('social-pdf-INT1-02')),
    );
    final wordBox = tester.getRect(
      find.byKey(const ValueKey('social-word-INT1-02')),
    );
    expect(wordBox.left, greaterThan(areaBox.left));
    expect(pdfBox.left, greaterThan(wordBox.left));
    expect((pdfBox.center.dy - areaBox.center.dy).abs(), lessThan(14));
    expect(pdfBox.top, lessThan(titleBox.top));
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('행복의 의미와 기준 원고 PDF'), findsOneWidget);
    final concept = tester.getCenter(
      find.byKey(const ValueKey('social-pdf-file-개념 정리')),
    );
    final practice = tester.getCenter(
      find.byKey(const ValueKey('social-pdf-file-연습문제')),
    );
    final exam = tester.getCenter(
      find.byKey(const ValueKey('social-pdf-file-실전문제')),
    );
    expect((concept.dy - practice.dy).abs(), lessThan(2));
    expect((practice.dy - exam.dy).abs(), lessThan(2));
    expect(concept.dx, lessThan(practice.dx));
    expect(practice.dx, lessThan(exam.dx));
    expect(
      tester
          .getSize(find.byKey(const ValueKey('social-pdf-file-개념 정리')))
          .height,
      lessThan(52),
    );
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-03')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('행복의 조건 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-04')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-04')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('자연환경과 인간 생활 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-05')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-05')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('자연관 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-06')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-06')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('환경 문제와 생태 시민 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-07')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-07')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('문화권과 문화 변동 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-08')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-08')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('문화 상대주의와 보편 윤리 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-09')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-09')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('다문화 사회 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-10')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-10')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('산업화와 도시화 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-11')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-11')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('교통과 생활 양식 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-12')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('지역 공간의 변화'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('준비 중'), findsNothing);
    expect(find.text('(82)'), findsOneWidget);
    expect(find.text('(18)'), findsOneWidget);
    expect(find.text('PDF 파일받기'), findsOneWidget);
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('지역 공간의 변화 원고 PDF'), findsOneWidget);
    expect(
      find.text('받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.'),
      findsOneWidget,
    );
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('social-book-int2')));
    await tester.pump();
    expect(find.text('통합사회2 · 인권, 정의, 경제, 평화, 미래'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-tree-buy')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// 개념 정리는 주제별 쪽으로 넘기므로, 마지막 쪽(개념문제 버튼)까지 '다음'을 누른다.
Future<void> goToNotesEnd(WidgetTester tester) async {
  final concept = find.byKey(const ValueKey('social-notes-concept'));
  for (var i = 0; i < 60 && concept.evaluate().isEmpty; i++) {
    await tester.tap(find.byKey(const ValueKey('social-notes-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(concept, findsOneWidget);
}
