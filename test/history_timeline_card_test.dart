import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/history/data/history_timeline.dart';
import 'package:morpheusmath/features/history/data/history_timeline_explanations.dart';
import 'package:morpheusmath/features/history/presentation/history_event_card.dart';
import 'package:morpheusmath/features/history/presentation/history_timeline_screen.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('모든 연표 항목에 고유한 원인·전개·의미 해설이 있다', () {
    final events = HistoryTimeline.eras.expand((era) => era.events).toList();
    expect(events.map((e) => e.titleKo).toSet().length, events.length);
    final missing = events
        .where(
          (event) =>
              !HistoryTimelineExplanations.entries.containsKey(event.titleKo),
        )
        .map((event) => event.titleKo)
        .toList();
    expect(missing, isEmpty, reason: missing.join(', '));
    for (final event in events) {
      final explanation = HistoryTimelineExplanations.forEvent(event);
      for (final text in [
        explanation.cause,
        explanation.flow,
        explanation.meaning,
      ]) {
        expect(text.length, greaterThan(15), reason: event.titleKo);
      }
    }
  });

  testWidgets('연표를 터치하면 카드가 뒤집히고 해설과 닫기가 동작한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: HistoryTimelineScreen()),
      ),
    );
    await tester.tap(find.text('구석기 시대가 시작되다'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      tester.widget<HistoryEventCard>(find.byType(HistoryEventCard)).cover,
      isTrue,
    );
    final transforms = tester.widgetList<Transform>(find.byType(Transform));
    expect(transforms.any((t) => t.transform.entry(0, 2).abs() > 0.01), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('01  배경과 원인'), findsOneWidget);
    expect(find.text('02  전개와 결과'), findsOneWidget);
    expect(find.text('03  역사적 의미'), findsOneWidget);
    await tester.tap(find.byTooltip('역사 카드 닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryEventCard), findsNothing);
    expect(find.text('한국사 연표'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(320, 568), const Size(568, 320)]) {
    testWidgets('작은 화면 $size 에서 큰 글씨와 스크롤·바깥 터치 닫기', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final era = HistoryTimeline.eras.last;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.8),
                disableAnimations: true,
              ),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => showHistoryEventCard(
                      context,
                      era: era,
                      event: era.events.first,
                    ),
                    child: const Text('열기'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<HistoryEventCard>(find.byType(HistoryEventCard)).cover,
        isFalse,
      );
      expect(find.byTooltip('역사 카드 닫기').hitTestable(), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('03  역사적 의미'),
        100,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('history-card-scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('03  역사적 의미').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(3, 3));
      await tester.pumpAndSettle();
      expect(find.byType(HistoryEventCard), findsNothing);
    });
  }

  testWidgets('시스템 뒤로가기로 팝업만 닫는다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: HistoryTimelineScreen()),
      ),
    );
    await tester.tap(find.text('철기 문화가 퍼지다'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HistoryEventCard), findsNothing);
    expect(find.text('한국사 연표'), findsOneWidget);
  });
}
