import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/data/early_math_clock.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_clock_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

ClockTime _keyedTime(WidgetTester tester, String prefix) {
  final keyed = tester.widget(
    find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> && key.value.startsWith(prefix);
    }),
  );
  final raw = (keyed.key! as ValueKey<String>).value.substring(prefix.length);
  final parts = raw.split('-');
  return ClockTime(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String _promptText(WidgetTester tester) {
  return tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data ?? '')
      .firstWhere((value) => value.contains('일까') || value.contains('뒤에는'));
}

void _expectShownLevel(WidgetTester tester, int level) {
  final start = _keyedTime(tester, 'early-math-clock-shown-');
  final answer = _keyedTime(tester, 'early-math-clock-answer-');
  final prompt = _promptText(tester);
  expect(find.byKey(const ValueKey('early-math-clock-face')), findsOneWidget);
  switch (level) {
    case 1:
      expect(prompt, '지금 몇 시일까?');
      expect(answer, start);
      expect(start.minute, 0);
    case 2:
      expect(prompt, '지금 몇 시 30분일까?');
      expect(answer, start);
      expect(start.minute, 30);
    case 3:
      expect(prompt, '지금 몇 시 몇 분일까?');
      expect(answer, start);
      expect(start.minute % 5, 0);
    case 4:
    case 5:
    case 6:
      final match = RegExp(r'^(\d+)분 뒤에는 몇 시 몇 분일까\?$').firstMatch(prompt);
      expect(match, isNotNull);
      final minutes = int.parse(match!.group(1)!);
      expect(minutes % 5, 0);
      if (level == 4) expect(minutes, inInclusiveRange(5, 30));
      if (level == 5) expect(minutes, anyOf(10, 15, 20));
      if (level == 6) expect(minutes, inInclusiveRange(5, 55));
      expect(answer, addClockTime(start, minutes: minutes));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('12시 50분에 20분을 더하면 1시 10분이다', () {
    final next = addClockTime(
      const ClockTime(hour: 12, minute: 50),
      minutes: 20,
    );
    expect(next, const ClockTime(hour: 1, minute: 10));
    expect(const ClockTime(hour: 12, minute: 0).minutesFromNoon, 0);
    expect(const ClockTime(hour: 12, minute: 30).minutesFromNoon, 30);
  });

  test('음수 시간도 12시간 안으로 돌아온다', () {
    expect(
      addClockTime(const ClockTime(hour: 1, minute: 0), minutes: -15),
      const ClockTime(hour: 12, minute: 45),
    );
    expect(
      addClockTime(const ClockTime(hour: 1, minute: 0), hours: -2),
      const ClockTime(hour: 11, minute: 0),
    );
    expect(const ClockTime(hour: 3, minute: 0).label, '3시');
    expect(const ClockTime(hour: 3, minute: 10).label, '3시 10분');
  });

  test('시침 숫자 안쪽의 보조선은 5분부터 60분이다', () {
    expect(
      [for (var hour = 1; hour <= 12; hour++) clockGuideMinute(hour)],
      [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60],
    );
  });

  test('보조선 바깥 분 표시는 현재 분침을 0분으로 계산한다', () {
    final hints = clockMinuteHints(30);
    expect(hints, hasLength(12));
    expect(hints.map((hint) => hint.clockMinute), [
      30,
      35,
      40,
      45,
      50,
      55,
      0,
      5,
      10,
      15,
      20,
      25,
    ]);
    expect(hints.map((hint) => hint.elapsed), [
      0,
      5,
      10,
      15,
      20,
      25,
      30,
      35,
      40,
      45,
      50,
      55,
    ]);
  });

  test('시침은 더한 시간만큼 앞으로 움직인다', () {
    const start = ClockTime(hour: 12, minute: 50);
    expect(
      clockHandMinutes(start: start, addHours: 0, addMinutes: 20, t: 0),
      50,
    );
    expect(
      clockHandMinutes(start: start, addHours: 0, addMinutes: 20, t: 0.5),
      60,
    );
    expect(
      clockHandMinutes(start: start, addHours: 0, addMinutes: 20, t: 1),
      70,
    );
  });

  test('레벨이 정한 만큼만 더하고 보기는 네 개다', () {
    var leading = 0;
    var rolls = 0;
    for (final level in EarlyMathClockLevel.values) {
      final random = Random(level.number);
      ClockTime? previous;
      for (var i = 0; i < 16; i++) {
        final problem = rollEarlyMathClock(
          random: random,
          level: level,
          avoidAnswer: previous,
        );
        expect(
          problem.answer,
          addClockTime(
            problem.start,
            hours: problem.addHours,
            minutes: problem.addMinutes,
          ),
        );
        expect(problem.start.hour, inInclusiveRange(1, 12));
        expect(problem.start.minute, inInclusiveRange(0, 59));
        expect(problem.start.minute % 5, 0);
        expect(problem.answer.minute % 5, 0);
        expect(problem.choices, hasLength(4));
        expect(problem.choices.toSet(), hasLength(4));
        expect(problem.choices, contains(problem.answer));
        if (previous != null) expect(problem.answer, isNot(previous));
        if (problem.choices.first == problem.answer) leading++;
        rolls++;
        previous = problem.answer;
        switch (level) {
          case EarlyMathClockLevel.onHour:
            expect(problem.addHours, 0);
            expect(problem.addMinutes, 0);
            expect(problem.start.minute, 0);
            expect(problem.prompt, '지금 몇 시일까?');
          case EarlyMathClockLevel.halfHour:
            expect(problem.addHours, 0);
            expect(problem.addMinutes, 0);
            expect(problem.start.minute, 30);
            expect(problem.prompt, '지금 몇 시 30분일까?');
          case EarlyMathClockLevel.fiveMinute:
            expect(problem.addHours, 0);
            expect(problem.addMinutes, 0);
            expect(problem.prompt, '지금 몇 시 몇 분일까?');
          case EarlyMathClockLevel.fiveMinuteAfter:
            expect(problem.addHours, 0);
            expect(problem.addMinutes, inInclusiveRange(5, 30));
            expect(problem.addMinutes % 5, 0);
          case EarlyMathClockLevel.tens:
            expect(problem.addHours, 0);
            expect(problem.addMinutes, anyOf(10, 15, 20));
          case EarlyMathClockLevel.withinHour:
            expect(problem.addHours, 0);
            expect(problem.addMinutes, inInclusiveRange(5, 55));
            expect(problem.addMinutes % 5, 0);
        }
      }
    }
    expect(leading, greaterThan(0));
    expect(leading, lessThan(rolls));
  });

  testWidgets('레벨 1은 같은 답을 두 번 누르면 시계 뒤에 정답이야가 나온다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => false,
          ),
        ],
        child: const MaterialApp(home: EarlyMathClockScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('레벨 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('지금 몇 시일까?'), findsOneWidget);
    expect(find.byKey(const ValueKey('early-math-clock-face')), findsOneWidget);
    final answer = find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> &&
          key.value.startsWith('early-math-clock-answer-');
    });
    expect(answer, findsOneWidget);

    await tester.tap(answer);
    await tester.pump();
    expect(find.text('한 번 더 정답을 눌러봐.'), findsOneWidget);

    await tester.tap(answer);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    expect(find.text('정답이야!'), findsOneWidget);
    expect(find.text('다음'), findsOneWidget);

    expect(
      find.byKey(const ValueKey('early-math-clock-guides-off')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('early-math-clock-guides')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('early-math-clock-guides-on')),
      findsOneWidget,
    );
    expect(find.byTooltip('보조선'), findsOneWidget);
    expect(find.byKey(const Key('annex-choice-font-down')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('early-math-clock-guides'))).dx,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('annex-choice-font-down'))).dx,
      ),
    );
  });

  testWidgets('시계 문제와 정답을 읽고 다시 듣기 버튼을 제공한다', (tester) async {
    final tts = _RecordingTts();
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => false,
          ),
          wordTtsServiceProvider.overrideWithValue(tts),
        ],
        child: const MaterialApp(home: EarlyMathClockScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('레벨 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    expect(tts.spoken, contains('지금 몇 시일까?'));
    expect(find.text('다시 듣기'), findsOneWidget);
    await tester.tap(find.text('다시 듣기'));
    await tester.pump();
    expect(tts.spoken.where((text) => text == '지금 몇 시일까?').length, 2);

    final answer = find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> &&
          key.value.startsWith('early-math-clock-answer-');
    });
    await tester.tap(answer);
    await tester.pump();
    await tester.tap(answer);
    await tester.pump(const Duration(milliseconds: 900));
    expect(tts.spoken.last, contains('정답은'));
  });

  testWidgets('레벨마다 시계의 지금 시각과 묻는 뒤 시각이 맞다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => false,
          ),
        ],
        child: const MaterialApp(home: EarlyMathClockScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (var level = 1; level <= 6; level++) {
      if (level > 1) {
        await tester.tap(find.byTooltip('레벨 바꾸기'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.tap(find.text('레벨 $level'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('10개'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      _expectShownLevel(tester, level);
    }
  });

  testWidgets('시계 결과에는 맞힌 수와 점수가 있다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EarlyMathResultView(
          title: '시계 읽기',
          correct: 8,
          total: 10,
          showScore: true,
          onAgain: () {},
          onLeave: () {},
        ),
      ),
    );
    expect(find.text('8/10'), findsOneWidget);
    expect(find.text('점수'), findsOneWidget);
    expect(find.text('80점'), findsOneWidget);
    expect(find.text('맞힌 수'), findsOneWidget);
    expect(earlyMathPercent(8, 10), 80);
  });
}

class _RecordingTts extends WordTtsService {
  final spoken = <String>[];

  @override
  Future<void> speakKorean(String text, {double rate = 0.45, double? volume}) async {
    spoken.add(text);
  }
}
