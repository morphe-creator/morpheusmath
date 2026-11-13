import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// 연산 학습소와 동일한 정답/오답 효과음 재생 (설정의 효과음 on/off 반영).
void playQuizAnswerSound(WidgetRef ref, bool correct) {
  if (!ref.read(soundEffectsEnabledProvider)) return;
  final sound = ref.read(quizSoundServiceProvider);
  if (correct) {
    unawaited(sound.playCorrect());
  } else {
    unawaited(sound.playWrong());
  }
}

/// [WidgetRef]가 없는 화면에서 같은 정답음·오답음을 재생한다.
void playQuizAnswerSoundIn(ProviderContainer container, bool correct) {
  if (!container.read(soundEffectsEnabledProvider)) return;
  final sound = container.read(quizSoundServiceProvider);
  if (correct) {
    unawaited(sound.playCorrect());
  } else {
    unawaited(sound.playWrong());
  }
}

/// ProviderScope가 있는 실제 앱 화면에서 정답·오답음을 재생한다.
///
/// 일부 위젯 테스트나 미리보기 화면은 ProviderScope 없이 직접 열릴 수
/// 있으므로, 그런 경우에는 효과음 없이 화면 동작만 계속한다.
void playQuizAnswerSoundFromContext(BuildContext context, bool correct) {
  try {
    playQuizAnswerSoundIn(
      ProviderScope.containerOf(context, listen: false),
      correct,
    );
  } catch (_) {
    // ProviderScope가 없는 독립 위젯에서는 재생할 수 없지만 학습은 계속한다.
  }
}

/// 페이지 전환 효과음을 설정에 맞춰 재생한다.
void playQuizPageTurnSound(WidgetRef ref) {
  if (!ref.read(soundEffectsEnabledProvider)) return;
  unawaited(ref.read(quizSoundServiceProvider).playPageTurn());
}

/// [WidgetRef]가 없는 화면에서 페이지 전환 효과음을 재생한다.
void playQuizPageTurnSoundFromContext(BuildContext context) {
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    if (!container.read(soundEffectsEnabledProvider)) return;
    unawaited(container.read(quizSoundServiceProvider).playPageTurn());
  } catch (_) {
    // ProviderScope가 없는 독립 위젯에서는 효과음 없이 페이지를 넘긴다.
  }
}
