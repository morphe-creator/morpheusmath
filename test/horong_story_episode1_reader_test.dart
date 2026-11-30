import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_story_episode1_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpReader(WidgetTester tester, {required Size size}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    horongStoryInstantTyping = true;
    addTearDown(() => horongStoryInstantTyping = false);
    SharedPreferences.setMockInitialValues({
      StorageKeys.entranceExam: '{"storyEpisode1Unlocked":true}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: EntranceStoryEpisode1Screen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> settleArtToggle(WidgetTester tester) async {
    await tester.pumpAndSettle();
  }

  testWidgets('태블릿 가로에서 1화 읽기 화면이 열린다', (tester) async {
    await pumpReader(tester, size: const Size(1280, 800));
    expect(find.text(horongStoryKeepWords('1화. 도망쳐서 배워라')), findsWidgets);
    expect(find.text('다음'), findsOneWidget);
    expect(find.text('이전'), findsOneWidget);
    expect(find.textContaining('1 /'), findsWidgets);
  });

  testWidgets('휴대폰 세로에서도 읽기 화면이 열린다', (tester) async {
    await pumpReader(tester, size: const Size(390, 844));
    expect(find.text(horongStoryKeepWords('1화. 도망쳐서 배워라')), findsWidgets);
    expect(find.text('다음'), findsOneWidget);
  });

  testWidgets('삽화 영역을 누르면 글 패널이 숨고 그림 전체가 보인다', (tester) async {
    await pumpReader(tester, size: const Size(1280, 800));
    expect(find.text('다음'), findsOneWidget);
    expect(find.byKey(const Key('horong-art-cover')), findsOneWidget);
    expect(find.byKey(const Key('horong-art-contain')), findsNothing);
    expect(find.byKey(const Key('horong-art-only')), findsNothing);

    await tester.tap(find.byKey(const Key('horong-art-surface')));
    await settleArtToggle(tester);

    expect(find.text('다음'), findsNothing);
    expect(find.byKey(const Key('horong-art-only')), findsOneWidget);
    expect(find.byKey(const Key('horong-art-contain')), findsOneWidget);
    expect(find.byKey(const Key('horong-art-cover')), findsNothing);
  });

  testWidgets('그림만 보기에서 다시 누르면 읽기 화면으로 돌아온다', (tester) async {
    await pumpReader(tester, size: const Size(1280, 800));
    await tester.tap(find.byKey(const Key('horong-art-surface')));
    await settleArtToggle(tester);
    expect(find.byKey(const Key('horong-art-only')), findsOneWidget);

    await tester.tap(find.byKey(const Key('horong-art-only')));
    await settleArtToggle(tester);

    expect(find.byKey(const Key('horong-art-only')), findsNothing);
    expect(find.text('다음'), findsOneWidget);
    expect(find.text('이전'), findsOneWidget);
    expect(find.byKey(const Key('horong-art-cover')), findsOneWidget);
    expect(find.byKey(const Key('horong-art-contain')), findsNothing);
  });

  testWidgets('패널의 다음 버튼을 눌러도 그림만 보기로 바뀌지 않는다', (tester) async {
    await pumpReader(tester, size: const Size(1280, 800));
    expect(find.textContaining('1 /'), findsWidgets);

    await tester.tap(find.text('다음'));
    await settleArtToggle(tester);

    expect(find.byKey(const Key('horong-art-only')), findsNothing);
    expect(find.text('다음'), findsOneWidget);
    expect(find.textContaining('2 /'), findsWidgets);
    expect(find.byKey(const Key('horong-art-cover')), findsOneWidget);
    expect(find.byKey(const Key('horong-art-contain')), findsNothing);
  });

  testWidgets('휴대폰에서도 삽화 영역을 누르면 그림만 보이고 다시 누르면 돌아온다', (
    tester,
  ) async {
    await pumpReader(tester, size: const Size(390, 844));
    expect(find.text('다음'), findsOneWidget);

    await tester.tap(find.byKey(const Key('horong-art-surface')));
    await settleArtToggle(tester);
    expect(find.text('다음'), findsNothing);
    expect(find.byKey(const Key('horong-art-only')), findsOneWidget);
    expect(find.byKey(const Key('horong-art-contain')), findsOneWidget);

    await tester.tap(find.byKey(const Key('horong-art-only')));
    await settleArtToggle(tester);
    expect(find.text('다음'), findsOneWidget);
    expect(find.byKey(const Key('horong-art-only')), findsNothing);
  });
}
