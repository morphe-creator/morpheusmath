import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// Correct-answer cue only. The shared SFX setting and volume are respected.
/// Stop an active listening/voice player before the cue when needed.
Future<void> playJapaneseCorrectSound(
  BuildContext context, {
  Future<void> Function()? beforePlay,
}) async {
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    if (!container.read(soundEffectsEnabledProvider)) return;
    final sound = container.read(quizSoundServiceProvider);
    if (!sound.shouldPlaySfx) return;
    if (beforePlay != null) await beforePlay();
    if (!context.mounted || !container.read(soundEffectsEnabledProvider)) return;
    await sound.playCorrect();
  } catch (_) {
    // Audio availability must never prevent answer feedback or progression.
  }
}
