import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// 설정 저장소의 배경음·효과음 값을 [QuizSoundService]에 맞춰 둔다.
Future<void> syncQuizSoundService(WidgetRef ref) async {
  try {
    final sound = ref.read(quizSoundServiceProvider);
    await sound.setBackgroundVolume(ref.read(backgroundMusicVolumeProvider));
    await sound.setSfxEnabled(ref.read(soundEffectsEnabledProvider));
    await sound.setSfxVolume(ref.read(soundEffectsVolumeProvider));
  } catch (_) {
    // 설정 값은 이미 저장돼 있다.
  }
}

/// 배경음 켜기/끄기를 저장하고 바로 재생·정지한다.
Future<void> applyBackgroundMusicEnabled(WidgetRef ref, bool enabled) async {
  await ref.read(backgroundMusicEnabledProvider.notifier).setEnabled(enabled);
  try {
    final sound = ref.read(quizSoundServiceProvider);
    await sound.setBackgroundVolume(ref.read(backgroundMusicVolumeProvider));
    if (enabled) {
      await sound.startBackground();
    } else {
      await sound.stopBackground();
    }
  } catch (_) {
    // 설정 값은 이미 저장돼 있다.
  }
}

/// 배경음 크기를 저장하고 재생 중이면 바로 적용한다.
Future<void> applyBackgroundMusicVolume(WidgetRef ref, double volume) async {
  await ref.read(backgroundMusicVolumeProvider.notifier).setVolume(volume);
  try {
    await ref.read(quizSoundServiceProvider).setBackgroundVolume(volume);
  } catch (_) {}
}

/// 효과음 켜기/끄기를 저장하고 재생 서비스에 반영한다.
Future<void> applySoundEffectsEnabled(WidgetRef ref, bool enabled) async {
  await ref.read(soundEffectsEnabledProvider.notifier).setEnabled(enabled);
  try {
    await ref.read(quizSoundServiceProvider).setSfxEnabled(enabled);
  } catch (_) {}
}

/// 효과음 크기를 저장하고 재생 서비스에 반영한다.
Future<void> applySoundEffectsVolume(WidgetRef ref, double volume) async {
  await ref.read(soundEffectsVolumeProvider.notifier).setVolume(volume);
  try {
    await ref.read(quizSoundServiceProvider).setSfxVolume(volume);
  } catch (_) {}
}
