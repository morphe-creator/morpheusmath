import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_scroll_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 사용자 피드백(스크롤 안내·최상단 복귀·틀린 이유 번호 해설·표/자료1 탭) 화면 검증.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: c!,
      ),
      home: Scaffold(body: child),
    );

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.blueStars: 30,
    StorageKeys.soundEffectsEnabled: false,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pumpTopic(WidgetTester tester, SharedPreferences prefs, String levelId, Size size) async {
  _size(tester, size);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: ScienceTopicScreen(levelId: levelId)),
    ),
  );
  await _settle(tester);
}

/// 세로로 더 내려갈 수 있는 스크롤 위치 목록.
List<ScrollPosition> _verticalPositions(WidgetTester tester) => [
      for (final e in find.byType(Scrollable).evaluate())
        if ((e as StatefulElement).state is ScrollableState &&
            (e.state as ScrollableState).position.axis == Axis.vertical)
          (e.state as ScrollableState).position,
    ];

SciencePredictItem _tableItem(String id) => SciencePredictItem(
      id: id,
      question: '표는 두 조각 (가), (나)의 질량과 부피를 나타낸 것이다. 밀도가 더 큰 것은?',
      choices: const [
        '조각(가)가 밀도가 더 크다.',
        '조각(나)가 밀도가 더 크다.',
        '두 조각의 밀도가 같다.',
        '질량이 달라서 밀도를 비교할 수 없다.',
      ],
      correctIndex: 1,
      why: '밀도는 질량÷부피이므로 조각(나)가 더 크다.',
      tables: const [
        ScienceTheoryTable(
          headers: ['구분', '질량(g)', '부피(cm³)'],
          rows: [
            ['조각(가)', '20', '10'],
            ['조각(나)', '45', '15'],
          ],
        ),
      ],
      wrongReasons: const [
        '조각(가)의 밀도는 20÷10=2 g/cm³로 조각(나)의 3 g/cm³보다 작다.',
        null,
        '두 조각의 밀도는 2 g/cm³와 3 g/cm³로 서로 다르다.',
        '질량과 부피를 알면 질량÷부피로 밀도를 구해 비교할 수 있다.',
      ],
    );

void main() {
  tearDown(HomeworkPlaySession.clear);

  group('아래로 슬라이드 안내 위젯', () {
    for (final w in [280.0, 320.0, 360.0]) {
      for (final scale in [1.0, 1.4]) {
        testWidgets('이전/문제 풀기 버튼 사이에서 폭 $w, 글자 $scale배에도 넘치지 않는다', (tester) async {
          _size(tester, Size(w, 500));
          await tester.pumpWidget(_app(
            Row(children: [
              OutlinedButton(onPressed: () {}, child: const Text('이전')),
              const Expanded(child: ScienceMoreBelowHint()),
              FilledButton(onPressed: () {}, child: const Text('문제 풀기')),
            ]),
            textScale: scale,
          ));
          expect(tester.takeException(), isNull);
          expect(find.text(ScienceMoreBelowHint.message), findsOneWidget);
          final prev = tester.getRect(find.text('이전'));
          final next = tester.getRect(find.text('문제 풀기'));
          final hint = tester.getRect(find.byKey(const ValueKey('science-more-below-text')));
          expect(hint.left, greaterThanOrEqualTo(prev.right));
          expect(hint.right, lessThanOrEqualTo(next.left));
        });
      }
    }

    test('문구는 요청한 그대로다', () {
      expect(ScienceMoreBelowHint.message, '내용이 더 있으니 아래로 슬라이드 해보세요.');
    });
  });

  group('ScienceMoreBelowReporter', () {
    Widget host(double height, ValueChanged<bool> onChanged, ScrollController c) => _app(
          ScienceMoreBelowReporter(
            onChanged: onChanged,
            child: SingleChildScrollView(
              controller: c,
              child: SizedBox(height: height, child: const Text('내용')),
            ),
          ),
        );

    testWidgets('더 읽을 내용이 있으면 true, 끝에 닿으면 false', (tester) async {
      _size(tester, const Size(320, 400));
      final c = ScrollController();
      addTearDown(c.dispose);
      final log = <bool>[];
      await tester.pumpWidget(host(1200, log.add, c));
      await tester.pump();
      expect(log.last, isTrue);
      c.jumpTo(c.position.maxScrollExtent);
      await tester.pump();
      await tester.pump();
      expect(log.last, isFalse);
      c.jumpTo(0);
      await tester.pump();
      await tester.pump();
      expect(log.last, isTrue);
    });

    testWidgets('내용이 칸에 다 들어가면 true가 되지 않는다', (tester) async {
      _size(tester, const Size(320, 400));
      final c = ScrollController();
      addTearDown(c.dispose);
      final log = <bool>[];
      await tester.pumpWidget(host(100, log.add, c));
      await tester.pump();
      await tester.pump();
      expect(log.where((b) => b), isEmpty);
    });
  });

  group('개념 쪽 안내 문구(밀도 이론)', () {
    for (final size in [const Size(360, 640), const Size(320, 568), const Size(780, 360)]) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()}: 긴 쪽에서만 보이고 끝에서 사라지며 넘치지 않는다', (tester) async {
        final prefs = await _prefs();
        await _pumpTopic(tester, prefs, 'P-FL-01-T', size);
        var pagesWithHint = 0;
        for (var i = 0; i < 14; i++) {
          expect(tester.takeException(), isNull, reason: '쪽 $i');
          final hint = find.byKey(const ValueKey('science-more-below-hint'));
          if (hint.evaluate().isNotEmpty) {
            pagesWithHint++;
            // 이전·다음(문제 풀기) 버튼 사이에 놓인다.
            final r = tester.getRect(hint);
            final prev = find.text('이전');
            if (prev.evaluate().isNotEmpty) {
              expect(r.left, greaterThanOrEqualTo(tester.getRect(prev.first).right - 0.5));
            }
            final fwd = find.text('다음').evaluate().isNotEmpty ? find.text('다음') : find.text('문제 풀기');
            if (fwd.evaluate().isNotEmpty) {
              expect(r.right, lessThanOrEqualTo(tester.getRect(fwd.first).left + 0.5));
            }
            // 이야기 칸을 끝까지 내리면 사라진다.
            for (final p in _verticalPositions(tester)) {
              if (p.maxScrollExtent > 0) p.jumpTo(p.maxScrollExtent);
            }
            await _settle(tester);
            expect(find.byKey(const ValueKey('science-more-below-hint')), findsNothing, reason: '쪽 $i 끝에서 사라짐');
          }
          final next = find.text('다음');
          if (next.evaluate().isEmpty) break;
          await tester.tap(next.first);
          await _settle(tester);
          // 다음 쪽으로 가면 스크롤이 맨 위로 돌아온다.
          for (final p in _verticalPositions(tester)) {
            expect(p.pixels, 0, reason: '쪽 이동 뒤 최상단');
          }
        }
        expect(pagesWithHint, greaterThan(0), reason: '긴 쪽이 하나는 있어야 한다');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('최상단 복귀', () {
    testWidgets('ScienceTopScroll: resetKey가 바뀌면 맨 위로 간다', (tester) async {
      _size(tester, const Size(320, 400));
      Widget build(int key) => _app(ScienceTopScroll(
            resetKey: key,
            builder: (context, controller) => SingleChildScrollView(
              controller: controller,
              child: const SizedBox(height: 1600, child: Text('긴 내용')),
            ),
          ));
      await tester.pumpWidget(build(1));
      final pos = tester.state<ScrollableState>(find.byType(Scrollable)).position;
      pos.jumpTo(500);
      await tester.pump();
      expect(pos.pixels, 500);
      await tester.pumpWidget(build(1));
      expect(pos.pixels, 500, reason: '같은 키면 유지');
      await tester.pumpWidget(build(2));
      await tester.pump();
      expect(pos.pixels, 0);
    });

    testWidgets('연습/문제 책: 다음 문제로 넘어가면 스크롤이 맨 위다', (tester) async {
      _size(tester, const Size(360, 640));
      SciencePredictItem long(int n) => SciencePredictItem(
            id: 'T-$n',
            question: '${'아주 긴 지문입니다. ' * 60}$n번 문제의 답은?',
            choices: const ['하나', '둘', '셋', '넷'],
            correctIndex: 0,
            why: '정답 설명이다.',
          );
      final items = [long(1), long(2)];
      var index = 0;
      late StateSetter setBook;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (context, setState) {
          setBook = setState;
          return SciencePracticeBook(
          title: '시험',
          items: items,
          itemIndex: index,
          selected: null,
          answered: false,
          onSelect: (_) {},
          onNext: () => setState(() => index++),
          onPrev: () {},
        );
        },
      )));
      await _settle(tester);
      final before = _verticalPositions(tester).where((p) => p.maxScrollExtent > 50).toList();
      expect(before, isNotEmpty);
      before.first.jumpTo(before.first.maxScrollExtent);
      await tester.pump();
      expect(before.first.pixels, greaterThan(0));
      setBook(() => index++);
      await tester.pump();
      await _settle(tester);
      expect(index, 1);
      for (final p in _verticalPositions(tester)) {
        expect(p.pixels, 0);
      }
    });
  });

  group('표 문항·틀린 이유·자료1 탭', () {
    Future<void> pumpBook(WidgetTester tester, {required bool answered}) async {
      _size(tester, const Size(360, 700));
      final item = _tableItem('T-1');
      await tester.pumpWidget(_app(SciencePracticeBook(
        title: '시험',
        items: [item],
        itemIndex: 0,
        selected: answered ? 1 : null,
        answered: answered,
        onSelect: (_) {},
        onNext: () {},
        onPrev: () {},
      )));
      await _settle(tester);
    }

    testWidgets('정답 확인 전: 문제 영역에 표가 있고 지문에는 글자 표가 없다. 자료1 탭은 없다', (tester) async {
      await pumpBook(tester, answered: false);
      expect(find.byKey(const ValueKey('science-question-table')), findsOneWidget);
      expect(find.text('조각(가)'), findsWidgets);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('자료1'), findsNothing);
      expect(find.byKey(const ValueKey('science-wrong-reasons')), findsNothing);
      expect(find.textContaining(' | '), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('정답 확인 후: 틀린 보기마다 번호를 붙인 이유와 자료1 탭이 생긴다', (tester) async {
      await pumpBook(tester, answered: true);
      expect(tester.takeException(), isNull);
      expect(find.text('자료1'), findsOneWidget);
      expect(find.byKey(const ValueKey('science-wrong-reasons')), findsOneWidget);
      for (var n = 1; n <= 3; n++) {
        expect(find.byKey(ValueKey('science-wrong-reason-$n')), findsOneWidget, reason: '$n번 이유');
      }
      expect(find.byKey(const ValueKey('science-wrong-reason-4')), findsNothing, reason: '정답은 이유 목록에 없다');
      final first = tester.widget<Text>(
        find.descendant(of: find.byKey(const ValueKey('science-wrong-reason-1')), matching: find.byType(Text)),
      );
      final plain = first.textSpan!.toPlainText();
      expect(plain.startsWith('1. '), isTrue);
      expect(plain.contains('조각(가)가 밀도가 더 크다.'), isTrue);
      expect(plain.contains('가 틀린 이유'), isTrue);
      await tester.tap(find.text('자료1'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('science-data-card-0')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
