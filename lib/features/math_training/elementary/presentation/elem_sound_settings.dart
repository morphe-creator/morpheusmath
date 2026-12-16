/// 초등·중등 학습소 상단의 「사운드 설정」 단추와 작은 설정 창.
///
/// 한 창에서 읽어주기 켜기/끄기, 호롱이·학생·해설 목소리 크기,
/// 배경음 켜기/끄기·크기, 효과음 켜기/끄기·크기를 조절한다.
/// 배경음은 [backgroundMusicEnabledProvider] / [backgroundMusicVolumeProvider],
/// 효과음은 [soundEffectsEnabledProvider] / [soundEffectsVolumeProvider],
/// 읽어주기는 기존 키 `elem_course_v1:read_aloud`를 그대로 쓴다.
///
/// 설정 저장소가 없는 자리(일부 시험)에서는 단추를 그리지 않는다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/sound_toggle_volume_tile.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 뒤로가기 옆에 두는 사운드 설정 단추.
class ElemSoundSettingsButton extends StatelessWidget {
  const ElemSoundSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_hasSettings(context)) return const SizedBox.shrink();
    return const _ElemSoundSettingsButton();
  }

  static bool _hasSettings(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      container.read(sharedPreferencesProvider);
      return true;
    } catch (_) {
      return false;
    }
  }
}

class _ElemSoundSettingsButton extends ConsumerWidget {
  const _ElemSoundSettingsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Tooltip(
      message: '사운드 설정',
      child: TextButton.icon(
        key: const ValueKey('elem-sound-settings'),
        style: TextButton.styleFrom(
          foregroundColor: EyChrome.ink,
          backgroundColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: EyChrome.line),
          ),
        ),
        onPressed: () => unawaited(showElemSoundSettings(context)),
        icon: const Icon(Icons.tune_rounded, size: 20),
        label: const Text(
          '사운드 설정',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// 사운드 설정 작은 창을 연다.
Future<void> showElemSoundSettings(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      key: const ValueKey('elem-sound-settings-dialog'),
      backgroundColor: EyChrome.paperCard,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: const SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: ElemSoundSettingsSheet(),
        ),
      ),
    ),
  );
}

/// 사운드 설정 내용.
class ElemSoundSettingsSheet extends ConsumerWidget {
  const ElemSoundSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readAloud = ref.watch(elemReadAloudEnabledProvider);
    final hollongVol = ref.watch(hollongTtsVolumeProvider);
    final studentVol = ref.watch(studentTtsVolumeProvider);
    final narratorVol = ref.watch(narratorTtsVolumeProvider);
    final bgm = ref.watch(backgroundMusicEnabledProvider);
    final bgmVol = ref.watch(backgroundMusicVolumeProvider);
    final sfx = ref.watch(soundEffectsEnabledProvider);
    final sfxVol = ref.watch(soundEffectsVolumeProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '사운드 설정',
          style: TextStyle(
            color: EyChrome.ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        SwitchListTile(
          key: const ValueKey('elem-sound-read-aloud'),
          contentPadding: EdgeInsets.zero,
          title: const Text(
            '읽어주기',
            style: TextStyle(color: EyChrome.ink, fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            readAloud ? '켜짐' : '꺼짐',
            style: const TextStyle(color: EyChrome.inkSoft, fontWeight: FontWeight.w700),
          ),
          value: readAloud,
          activeTrackColor: EyChrome.seal,
          onChanged: (value) => unawaited(
            ref.read(elemReadAloudEnabledProvider.notifier).setEnabled(value),
          ),
        ),
        _volumeSlider(
          key: const ValueKey('elem-sound-hollong-volume'),
          label: '호롱이 목소리 크기',
          value: hollongVol,
          onChanged: (v) => unawaited(
            ref.read(hollongTtsVolumeProvider.notifier).setVolume(v),
          ),
        ),
        _volumeSlider(
          key: const ValueKey('elem-sound-student-volume'),
          label: '학생 목소리 크기',
          value: studentVol,
          onChanged: (v) => unawaited(
            ref.read(studentTtsVolumeProvider.notifier).setVolume(v),
          ),
        ),
        _volumeSlider(
          key: const ValueKey('elem-sound-narrator-volume'),
          label: '해설 목소리 크기',
          value: narratorVol,
          onChanged: (v) => unawaited(
            ref.read(narratorTtsVolumeProvider.notifier).setVolume(v),
          ),
        ),
        SoundToggleVolumeTile(
          toggleKey: const ValueKey('elem-sound-bgm'),
          sliderKey: const ValueKey('elem-sound-bgm-volume'),
          toggleLabel: '배경음',
          volumeLabel: '배경음 크기',
          enabled: bgm,
          volume: bgmVol,
          onEnabledChanged: (value) => unawaited(applyBackgroundMusicEnabled(ref, value)),
          onVolumeChanged: (v) => unawaited(applyBackgroundMusicVolume(ref, v)),
          ink: EyChrome.ink,
          inkSoft: EyChrome.inkSoft,
          activeTrack: EyChrome.seal,
          activeSlider: EyChrome.seal,
        ),
        SoundToggleVolumeTile(
          toggleKey: const ValueKey('elem-sound-sfx'),
          sliderKey: const ValueKey('elem-sound-sfx-volume'),
          toggleLabel: '효과음',
          volumeLabel: '효과음 크기',
          enabled: sfx,
          volume: sfxVol,
          onEnabledChanged: (value) => unawaited(applySoundEffectsEnabled(ref, value)),
          onVolumeChanged: (v) => unawaited(applySoundEffectsVolume(ref, v)),
          ink: EyChrome.ink,
          inkSoft: EyChrome.inkSoft,
          activeTrack: EyChrome.seal,
          activeSlider: EyChrome.seal,
        ),
      ],
    );
  }

  Widget _volumeSlider({
    required Key key,
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(color: EyChrome.ink, fontWeight: FontWeight.w800),
        ),
        Row(
          children: [
            const Icon(Icons.volume_mute_rounded, size: 20, color: EyChrome.inkSoft),
            Expanded(
              child: Slider(
                min: kElemSoundVolumeMin,
                max: kElemSoundVolumeMax,
                value: value.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
                activeColor: EyChrome.seal,
                onChanged: onChanged,
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '${(value * 100).round()}%',
                textAlign: TextAlign.end,
                style: const TextStyle(color: EyChrome.inkSoft, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

