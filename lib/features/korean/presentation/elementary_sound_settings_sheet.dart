import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/sound_toggle_volume_tile.dart';

/// 초등 학습소 상단에서 배경음·효과음을 켜고 끄고 크기를 조절한다.
Future<void> showElementarySoundSettings(BuildContext context) {
  return _showSoundSettings(context, choicePreview: false);
}

/// 발음 연습에서 배경음과 보기 미리듣기를 켠다.
Future<void> showPronunciationSettings(BuildContext context) {
  return _showSoundSettings(context, choicePreview: true);
}

Future<void> _showSoundSettings(
  BuildContext context, {
  required bool choicePreview,
}) {
  // 앱 전반의 설정은 명시적으로 하단 시트를 요청한 경우가 아니면
  // 중앙 팝업으로 표시한다. 짧은 화면에서도 내용이 잘리지 않도록
  // 최대 높이와 내부 스크롤을 함께 둔다.
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      backgroundColor: const Color(0xFFF4FBFF),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * .88,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: ElementarySoundSettingsSheet(showChoicePreview: choicePreview),
        ),
      ),
    ),
  );
}

class ElementarySoundSettingsSheet extends ConsumerWidget {
  const ElementarySoundSettingsSheet({
    super.key,
    this.showChoicePreview = false,
  });

  /// 발음 연습에서만 보기 미리듣기를 보여 준다.
  final bool showChoicePreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const ink = Color(0xFF173D67);
    const inkSoft = Color(0xFF52708C);
    const accent = Color(0xFF287BC1);
    final enabled = ref.watch(backgroundMusicEnabledProvider);
    final bgmVol = ref.watch(backgroundMusicVolumeProvider);
    final sfx = ref.watch(soundEffectsEnabledProvider);
    final sfxVol = ref.watch(soundEffectsVolumeProvider);
    final preview = showChoicePreview
        ? ref.watch(hangulChoicePreviewEnabledProvider)
        : true;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            const Text(
              '설정',
              style: TextStyle(
                color: Color(0xFF12345B),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            SoundToggleVolumeTile(
              toggleKey: const ValueKey('elementary-sound-bgm'),
              sliderKey: const ValueKey('elementary-sound-bgm-volume'),
              toggleLabel: '배경음',
              volumeLabel: '배경음 크기',
              enabled: enabled,
              volume: bgmVol,
              onEnabledChanged: (value) => applyBackgroundMusicEnabled(ref, value),
              onVolumeChanged: (value) => applyBackgroundMusicVolume(ref, value),
              ink: ink,
              inkSoft: inkSoft,
              activeTrack: accent,
              activeSlider: accent,
            ),
            SoundToggleVolumeTile(
              toggleKey: const ValueKey('elementary-sound-sfx'),
              sliderKey: const ValueKey('elementary-sound-sfx-volume'),
              toggleLabel: '효과음',
              volumeLabel: '효과음 크기',
              enabled: sfx,
              volume: sfxVol,
              onEnabledChanged: (value) => applySoundEffectsEnabled(ref, value),
              onVolumeChanged: (value) => applySoundEffectsVolume(ref, value),
              ink: ink,
              inkSoft: inkSoft,
              activeTrack: accent,
              activeSlider: accent,
            ),
            if (showChoicePreview)
              SwitchListTile(
                key: const Key('pronounce-preview-switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  '보기 듣기',
                  style: TextStyle(
                    color: Color(0xFF173D67),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  preview ? '첫 터치에 보기 소리를 들려요' : '첫 터치에 보기 소리가 없어요',
                ),
                value: preview,
                activeTrackColor: const Color(0xFF287BC1),
                onChanged: (value) {
                  ref
                      .read(hangulChoicePreviewEnabledProvider.notifier)
                      .setEnabled(value);
                },
              ),
            const SizedBox(height: 4),
            Text(
              '발음 재생 속도',
              style: const TextStyle(
                color: Color(0xFF173D67),
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              children: [
                const Text('느리게'),
                Expanded(
                  child: Slider(
                    min: kHangulSpeechRateMin,
                    max: kHangulSpeechRateMax,
                    divisions: 6,
                    value: ref.watch(hangulSpeechRateProvider),
                    activeColor: const Color(0xFF287BC1),
                    label: _speechRateLabel(
                      ref.watch(hangulSpeechRateProvider),
                    ),
                    onChanged: (value) {
                      ref.read(hangulSpeechRateProvider.notifier).setRate(value);
                    },
                  ),
                ),
                const Text('빠르게'),
              ],
            ),
            Align(
              alignment: Alignment.center,
              child: Text(
                _speechRateLabel(ref.watch(hangulSpeechRateProvider)),
                style: const TextStyle(color: Color(0xFF52708C)),
              ),
            ),
        ],
      ),
    );
  }

  String _speechRateLabel(double rate) {
    if (rate <= 0.33) return '천천히';
    if (rate >= 0.51) return '빠르게';
    return '보통';
  }
}
