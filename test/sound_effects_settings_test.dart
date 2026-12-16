// 배경음과 효과음을 따로 켜고 끄고, 크기(0~1)를 저장·복원하고, 재생이 그 값을 따른다.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/sound_toggle_volume_tile.dart';
import 'package:morpheusmath/core/widgets/study_template/study_settings_sheet.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_sound_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> prefsWith({
    bool bgm = true,
    bool sfx = true,
    double bgmVolume = 0.35,
    double sfxVolume = 1.0,
  }) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.backgroundMusicEnabled: bgm,
      StorageKeys.backgroundMusicVolume: bgmVolume,
      StorageKeys.soundEffectsEnabled: sfx,
      StorageKeys.soundEffectsVolume: sfxVolume,
      StorageKeys.elemReadAloudEnabled: false,
    });
    return SharedPreferences.getInstance();
  }

  group('SettingsRepository 효과음 크기', () {
    test('키가 없으면 기본값 1.0이고, 저장·클램프가 된다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepository(prefs);
      expect(repo.soundEffectsEnabled, isTrue);
      expect(repo.soundEffectsVolume, kSoundEffectsVolumeDefault);
      expect(repo.soundEffectsVolume, 1.0);

      await repo.setSoundEffectsVolume(0.42);
      expect(repo.soundEffectsVolume, closeTo(0.42, 1e-9));
      expect(prefs.getDouble(StorageKeys.soundEffectsVolume), closeTo(0.42, 1e-9));

      await repo.setSoundEffectsVolume(1.7);
      expect(repo.soundEffectsVolume, 1.0);
      await repo.setSoundEffectsVolume(-0.3);
      expect(repo.soundEffectsVolume, 0.0);

      await repo.setSoundEffectsEnabled(false);
      expect(repo.soundEffectsEnabled, isFalse);
      expect(repo.soundEffectsVolume, 0.0);
    });

    test('Notifier가 값을 저장하고 읽는다', () async {
      final prefs = await prefsWith(sfx: true, sfxVolume: 0.8);
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      expect(container.read(soundEffectsEnabledProvider), isTrue);
      expect(container.read(soundEffectsVolumeProvider), closeTo(0.8, 1e-9));

      await container.read(soundEffectsEnabledProvider.notifier).setEnabled(false);
      await container.read(soundEffectsVolumeProvider.notifier).setVolume(0.25);
      expect(container.read(soundEffectsEnabledProvider), isFalse);
      expect(container.read(soundEffectsVolumeProvider), closeTo(0.25, 1e-9));
      expect(prefs.getBool(StorageKeys.soundEffectsEnabled), isFalse);
      expect(prefs.getDouble(StorageKeys.soundEffectsVolume), closeTo(0.25, 1e-9));

      // 배경음과 서로 독립
      expect(container.read(backgroundMusicEnabledProvider), isTrue);
      expect(container.read(backgroundMusicVolumeProvider), closeTo(0.35, 1e-9));
    });
  });

  group('QuizSoundService 효과음 반영', () {
    test('끄거나 크기가 0이면 재생하지 않는다', () async {
      final sound = QuizSoundService();
      expect(sound.shouldPlaySfx, isTrue);
      expect(sound.sfxEnabled, isTrue);
      expect(sound.sfxVolume, 1.0);

      await sound.setSfxVolume(0.4);
      expect(sound.sfxVolume, closeTo(0.4, 1e-9));
      expect(sound.shouldPlaySfx, isTrue);

      await sound.setSfxVolume(0);
      expect(sound.shouldPlaySfx, isFalse);

      await sound.setSfxVolume(0.6);
      await sound.setSfxEnabled(false);
      expect(sound.sfxEnabled, isFalse);
      expect(sound.shouldPlaySfx, isFalse);

      await sound.setSfxEnabled(true);
      expect(sound.shouldPlaySfx, isTrue);
      // 실제 play/dispose는 just_audio 플러그인이 없는 시험 환경에서
      // MissingPluginException이 빠져 나올 수 있어 호출하지 않는다.
    });

    test('전용 BGM 화면이 중첩되어도 마지막 화면이 나갈 때까지 공용 BGM을 막는다', () async {
      final sound = QuizSoundService();
      await sound.suppressBackground();
      await sound.suppressBackground();
      expect(sound.isBackgroundSuppressed, isTrue);

      await sound.releaseBackgroundSuppression();
      expect(sound.isBackgroundSuppressed, isTrue);
      await sound.releaseBackgroundSuppression();
      expect(sound.isBackgroundSuppressed, isFalse);
    });
  });

  group('공용 타일', () {
    testWidgets('끄면 슬라이더가 비활성이다', (tester) async {
      var enabled = true;
      var volume = 0.5;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SoundToggleVolumeTile(
                  toggleKey: const ValueKey('tile-toggle'),
                  sliderKey: const ValueKey('tile-slider'),
                  toggleLabel: '효과음',
                  volumeLabel: '효과음 크기',
                  enabled: enabled,
                  volume: volume,
                  onEnabledChanged: (v) => setState(() => enabled = v),
                  onVolumeChanged: (v) => setState(() => volume = v),
                  ink: Colors.black,
                  inkSoft: Colors.grey,
                  activeTrack: Colors.blue,
                );
              },
            ),
          ),
        ),
      );

      var slider = tester.widget<Slider>(
        find.descendant(of: find.byKey(const ValueKey('tile-slider')), matching: find.byType(Slider)),
      );
      expect(slider.onChanged, isNotNull);

      await tester.tap(find.byKey(const ValueKey('tile-toggle')));
      await tester.pumpAndSettle();
      expect(enabled, isFalse);
      slider = tester.widget<Slider>(
        find.descendant(of: find.byKey(const ValueKey('tile-slider')), matching: find.byType(Slider)),
      );
      expect(slider.onChanged, isNull);
    });
  });

  group('학습소 사운드 설정 시트', () {
    testWidgets('효과음을 끄고 켜며 크기를 저장하고, 배경음과 따로 움직인다', (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await prefsWith(bgm: true, sfx: true, sfxVolume: 1.0);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: ElemSoundSettingsSheet())),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('elem-sound-sfx')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sound-sfx-volume')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sound-bgm')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('elem-sound-sfx')));
      await tester.tap(find.byKey(const ValueKey('elem-sound-sfx')));
      await tester.pumpAndSettle();
      expect(prefs.getBool(StorageKeys.soundEffectsEnabled), isFalse);
      expect(prefs.getBool(StorageKeys.backgroundMusicEnabled), isTrue);

      final sfxSlider = find.descendant(
        of: find.byKey(const ValueKey('elem-sound-sfx-volume')),
        matching: find.byType(Slider),
      );
      expect(tester.widget<Slider>(sfxSlider).onChanged, isNull);

      await tester.tap(find.byKey(const ValueKey('elem-sound-sfx')));
      await tester.pumpAndSettle();
      expect(prefs.getBool(StorageKeys.soundEffectsEnabled), isTrue);
      expect(tester.widget<Slider>(sfxSlider).onChanged, isNotNull);

      await tester.ensureVisible(sfxSlider);
      await tester.drag(sfxSlider, const Offset(-80, 0));
      await tester.pumpAndSettle();
      expect(prefs.getDouble(StorageKeys.soundEffectsVolume), isNotNull);
      expect(prefs.getDouble(StorageKeys.soundEffectsVolume), lessThan(1.0));
      expect(prefs.getDouble(StorageKeys.backgroundMusicVolume), 0.35);
      expect(tester.takeException(), isNull);
    });
  });

  group('공용 학습 템플릿 음향 칸', () {
    testWidgets('배경음과 효과음을 따로 끄고 크기를 저장한다', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await prefsWith();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: StudySoundSection()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('study-sound-sfx')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-sound-sfx-volume')), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('study-sound-sfx'))),
      );
      expect(container.read(soundEffectsEnabledProvider), isTrue);

      await tester.ensureVisible(find.byKey(const ValueKey('study-sound-sfx')));
      await tester.tap(find.byKey(const ValueKey('study-sound-sfx')));
      await tester.pumpAndSettle();
      expect(container.read(soundEffectsEnabledProvider), isFalse);
      expect(container.read(backgroundMusicEnabledProvider), isTrue);

      await tester.tap(find.byKey(const ValueKey('study-sound-sfx')));
      await tester.pumpAndSettle();

      final sfxVol = find.descendant(
        of: find.byKey(const ValueKey('study-sound-sfx-volume')),
        matching: find.byType(Slider),
      );
      await tester.ensureVisible(sfxVol);
      await tester.drag(sfxVol, const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(container.read(soundEffectsVolumeProvider), lessThan(0.05));
      expect(container.read(backgroundMusicVolumeProvider), closeTo(0.35, 1e-9));
      expect(tester.takeException(), isNull);
    });
  });
}
