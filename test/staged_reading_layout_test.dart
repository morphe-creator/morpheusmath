import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_quiz_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_list_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final openStory = find.text('이야기 열어 보기');
    if (openStory.evaluate().isNotEmpty) {
      await tester.tap(openStory);
      await tester.pump();
    }
  }

  const tracks = <(String, String)>[
    ('초등', 'SR-philosophy-S1-01'),
    ('중등', 'SR-philosophy-S6-01'),
  ];

  for (final track in tracks) {
    testWidgets('${track.$1} 읽기 화면은 넓은 화면에서 읽기 왼쪽·설명 오른쪽이다', (tester) async {
      await pumpScreen(
        tester,
        StagedReadingUnitScreen(fieldId: 'philosophy', unitId: track.$2),
        size: const Size(1280, 800),
      );

      final reading = tester.getRect(
        find.byKey(const ValueKey('staged-reading-unit-reading-pane')),
      );
      final explanation = tester.getRect(
        find.byKey(const ValueKey('staged-reading-unit-explanation-pane')),
      );
      expect(reading.left, lessThan(explanation.left));
      expect(tester.takeException(), isNull);
    });

    testWidgets('${track.$1} 문제 화면은 넓은 화면에서 지문 왼쪽·문항 오른쪽이다', (tester) async {
      await pumpScreen(
        tester,
        StagedReadingQuizScreen(fieldId: 'philosophy', unitId: track.$2),
        size: const Size(1280, 800),
      );

      final passage = tester.getRect(
        find.byKey(const ValueKey('staged-reading-passage-pane')),
      );
      final question = tester.getRect(
        find.byKey(const ValueKey('staged-reading-question-pane')),
      );
      expect(passage.left, lessThan(question.left));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('초등·중등 읽기와 문제 화면은 휴대폰에서 넘치지 않는다', (tester) async {
    for (final track in tracks) {
      for (final screen in <Widget>[
        StagedReadingUnitScreen(fieldId: 'philosophy', unitId: track.$2),
        StagedReadingQuizScreen(fieldId: 'philosophy', unitId: track.$2),
      ]) {
        await pumpScreen(tester, screen, size: const Size(390, 844));
        expect(tester.takeException(), isNull, reason: '${track.$1} $screen');
      }
    }
  });

  testWidgets('초등 단원 화면은 1~5단계 탭과 연결 노드 지도다', (tester) async {
    await pumpScreen(
      tester,
      const StagedReadingUnitListScreen(
        fieldId: 'philosophy',
        stage: 1,
        track: StagedReadingTrack.elementary,
      ),
      size: const Size(1280, 800),
    );

    for (var stage = 1; stage <= 5; stage++) {
      expect(
        find.byKey(ValueKey('staged-reading-stage-chip-$stage')),
        findsOneWidget,
      );
    }
    expect(
      find.byKey(const ValueKey('staged-reading-track-map-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('staged-reading-track-zone-1')),
      findsOneWidget,
    );

    final units = StagedReadingCatalog.regularUnits('philosophy', 1);
    final first = tester.getRect(
      find.byKey(ValueKey('staged-reading-map-node-${units[0].id}')),
    );
    final second = tester.getRect(
      find.byKey(ValueKey('staged-reading-map-node-${units[1].id}')),
    );
    expect(first.left, lessThan(second.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('중등 단원 화면도 6~7단계 탭과 연결 노드 지도다', (tester) async {
    await pumpScreen(
      tester,
      const StagedReadingUnitListScreen(
        fieldId: 'philosophy',
        stage: 6,
        track: StagedReadingTrack.middle,
      ),
      size: const Size(1280, 800),
    );

    expect(
      find.byKey(const ValueKey('staged-reading-track-map-6')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('staged-reading-stage-chip-6')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('staged-reading-stage-chip-7')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('staged-reading-stage-chip-5')),
      findsNothing,
    );
    final units = StagedReadingCatalog.regularUnits('philosophy', 6);
    final first = tester.getRect(
      find.byKey(ValueKey('staged-reading-map-node-${units[0].id}')),
    );
    final second = tester.getRect(
      find.byKey(ValueKey('staged-reading-map-node-${units[1].id}')),
    );
    expect(first.left, lessThan(second.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('초등·중등 연결 지도는 작은 가로 화면에서도 넘치지 않는다', (tester) async {
    for (final item in const [
      (StagedReadingTrack.elementary, 1),
      (StagedReadingTrack.middle, 6),
    ]) {
      await pumpScreen(
        tester,
        StagedReadingUnitListScreen(
          key: ValueKey('track-map-${item.$2}'),
          fieldId: 'philosophy',
          stage: item.$2,
          track: item.$1,
        ),
        size: const Size(844, 390),
      );

      expect(
        find.byKey(ValueKey('staged-reading-track-map-scroll-${item.$2}')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('초등 이야기 내부는 상단 인물의 말과 좌 본문·우 해설 탭으로 나뉜다', (tester) async {
    await pumpScreen(
      tester,
      const StagedReadingUnitScreen(
        fieldId: 'philosophy',
        unitId: 'SR-philosophy-S1-01',
      ),
      size: const Size(1280, 800),
    );

    expect(find.textContaining('공자의 말 :'), findsOneWidget);
    expect(find.textContaining('철학자 공자의 말'), findsNothing);
    expect(find.textContaining('읽기와 해설'), findsNothing);
    expect(find.textContaining('하늘별'), findsNothing);
    expect(find.text('본문'), findsOneWidget);
    expect(find.text('해설'), findsNWidgets(2));
    expect(find.text('단어정리'), findsOneWidget);
    expect(find.text('쉬운 뜻'), findsNothing);
    final philosopher = tester.getRect(
      find.byKey(
        const ValueKey('staged-reading-philosopher-words-SR-philosophy-S1-01'),
      ),
    );
    final story = tester.getRect(
      find.byKey(const ValueKey('staged-reading-story-SR-philosophy-S1-01')),
    );
    final commentary = tester.getRect(
      find.byKey(
        const ValueKey('staged-reading-commentary-SR-philosophy-S1-01'),
      ),
    );
    final infoTabs = tester.getRect(
      find.byKey(const ValueKey('staged-reading-info-tabs')),
    );
    expect(philosopher.bottom, lessThanOrEqualTo(story.top));
    expect(story.left, lessThan(commentary.left));
    expect(infoTabs.top, greaterThan(commentary.top));
    expect((infoTabs.left - commentary.left).abs(), lessThan(2));
    expect(find.textContaining('민수는 누군가 자기 그림을'), findsOneWidget);
    expect(find.text('다음'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('staged-reading-info-tab-glossary')),
    );
    await tester.pumpAndSettle();
    expect(find.text('단어정리'), findsNWidgets(2));
    expect(
      find.byKey(
        const ValueKey('staged-reading-commentary-SR-philosophy-S1-01'),
      ),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('staged-reading-info-tab-commentary')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey('staged-reading-commentary-SR-philosophy-S1-01'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('실제 원문'), findsNothing);
    expect(find.textContaining('친구의 마음을 떠올리며'), findsNothing);
    expect(find.text('이어서 생각하기'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('템플릿에서 빠진 3·4단계 철학자 대사를 원래 목록에서 복원한다', (tester) async {
    await pumpScreen(
      tester,
      const StagedReadingUnitScreen(
        fieldId: 'philosophy',
        unitId: 'SR-philosophy-S3-01',
      ),
      size: const Size(1280, 800),
    );
    expect(find.textContaining('공자의 말 :'), findsOneWidget);
    expect(find.textContaining('다른 사람을 대할 때는 내 마음만이 아니라'), findsOneWidget);

    await pumpScreen(
      tester,
      const StagedReadingUnitScreen(
        fieldId: 'philosophy',
        unitId: 'SR-philosophy-S4-01',
      ),
      size: const Size(1280, 800),
    );
    expect(find.textContaining('공자의 말 :'), findsOneWidget);
    expect(find.textContaining('소크라테스의 말 :'), findsOneWidget);
    expect(find.textContaining('다른 사람에게 말하기 전에'), findsOneWidget);
    expect(find.textContaining('내 생각이 옳다고 느껴져도'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('맹자 단원에는 요청한 철학자의 말이 들어 있다', () {
    final unit = StagedReadingCatalog.byId('SR-philosophy-S1-02')!;
    expect(unit.philosophers.single.nameKo, '맹자');
    expect(unit.philosophers.single.oneLine, '어려움을 겪는 사람을 보면 마음이 쓰일 수 있어요.');
  });

  testWidgets('초등 읽기 다음 페이지는 생각해보기 전체 화면 뒤 문제로 이어진다', (tester) async {
    await pumpScreen(
      tester,
      const StagedReadingUnitScreen(
        fieldId: 'philosophy',
        unitId: 'SR-philosophy-S1-01',
      ),
      size: const Size(1280, 800),
    );

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const ValueKey('staged-reading-reflection-SR-philosophy-S1-01'),
      ),
      findsOneWidget,
    );
    expect(find.text('공자의 생각'), findsOneWidget);
    expect(find.textContaining('2 / 2'), findsNothing);
    expect(find.text('문제 풀기'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('staged-reading-unit-reading-pane')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
