// 학습소 상단 「사운드 설정」: 읽어주기·목소리 크기·배경음·효과음을 한 창에서 조절.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> prefsWith({
    bool bgm = true,
    bool readAloud = false,
    double bgmVolume = 0.35,
    double hollong = 1.0,
    double student = 1.0,
  }) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.backgroundMusicEnabled: bgm,
      StorageKeys.backgroundMusicVolume: bgmVolume,
      StorageKeys.elemReadAloudEnabled: readAloud,
      StorageKeys.hollongTtsVolume: hollong,
      StorageKeys.studentTtsVolume: student,
      StorageKeys.soundEffectsEnabled: true,
    });
    return SharedPreferences.getInstance();
  }

  Widget app({required SharedPreferences prefs, String title = '분수의 덧셈'}) {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: ElemPageScaffold(
          title: title,
          right: '1 / 8쪽',
          body: const ColoredBox(color: Colors.white, child: SizedBox.expand()),
        ),
      ),
    );
  }

  testWidgets('설정 저장소가 없으면 사운드 설정 단추를 그리지 않는다', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ElemPageScaffold(
            title: '연습',
            body: SizedBox.expand(),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('elem-sound-settings')), findsNothing);
    expect(find.byKey(const ValueKey('elem-bgm-toggle')), findsNothing);
  });

  testWidgets('상단에 사운드 설정 단추가 있고, 예전 배경음 토글은 없다', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await prefsWith();
    await tester.pumpWidget(app(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('사운드 설정'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-settings')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-bgm-toggle')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('창에서 읽어주기와 배경음을 끄고 켜며, 크기도 저장되고 효과음 설정은 그대로다', (tester) async {
    tester.view.physicalSize = const Size(800, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await prefsWith(bgm: true, readAloud: false);
    await tester.pumpWidget(app(prefs: prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('elem-sound-settings')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('elem-sound-settings-dialog')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-read-aloud')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-hollong-volume')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-student-volume')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-narrator-volume')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-bgm')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-bgm-volume')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-sfx')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-sound-sfx-volume')), findsOneWidget);

    expect(prefs.getBool(StorageKeys.backgroundMusicEnabled), isTrue);
    expect(prefs.getBool(StorageKeys.elemReadAloudEnabled), isFalse);
    expect(prefs.getBool(StorageKeys.soundEffectsEnabled), isTrue);

    await tester.tap(find.byKey(const ValueKey('elem-sound-read-aloud')));
    await tester.pumpAndSettle();
    expect(prefs.getBool(StorageKeys.elemReadAloudEnabled), isTrue);

    await tester.tap(find.byKey(const ValueKey('elem-sound-bgm')));
    await tester.pumpAndSettle();
    expect(prefs.getBool(StorageKeys.backgroundMusicEnabled), isFalse);
    expect(prefs.getBool(StorageKeys.soundEffectsEnabled), isTrue);

    // 꺼진 배경음 슬라이더는 움직이지 않는다.
    final bgmSlider = find.descendant(
      of: find.byKey(const ValueKey('elem-sound-bgm-volume')),
      matching: find.byType(Slider),
    );
    expect(tester.widget<Slider>(bgmSlider).onChanged, isNull);

    await tester.tap(find.byKey(const ValueKey('elem-sound-bgm')));
    await tester.pumpAndSettle();
    expect(prefs.getBool(StorageKeys.backgroundMusicEnabled), isTrue);
    await tester.ensureVisible(bgmSlider);
    await tester.pumpAndSettle();
    await tester.drag(bgmSlider, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(prefs.getDouble(StorageKeys.backgroundMusicVolume), isNotNull);
    expect(prefs.getDouble(StorageKeys.backgroundMusicVolume), isNot(0.35));

    final hollongSlider = find.descendant(
      of: find.byKey(const ValueKey('elem-sound-hollong-volume')),
      matching: find.byType(Slider),
    );
    await tester.ensureVisible(hollongSlider);
    await tester.pumpAndSettle();
    await tester.drag(hollongSlider, const Offset(-80, 0));
    await tester.pumpAndSettle();
    expect(prefs.getDouble(StorageKeys.hollongTtsVolume), lessThan(1.0));

    expect(prefs.getBool(StorageKeys.soundEffectsEnabled), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('이미 저장된 읽어주기 키를 그대로 읽는다', (tester) async {
    final prefs = await prefsWith(readAloud: true);
    await tester.pumpWidget(app(prefs: prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-sound-settings')));
    await tester.pumpAndSettle();
    final tile = tester.widget<SwitchListTile>(find.byKey(const ValueKey('elem-sound-read-aloud')));
    expect(tile.value, isTrue);
    expect(prefs.getBool('elem_course_v1:read_aloud'), isTrue);
  });
}
