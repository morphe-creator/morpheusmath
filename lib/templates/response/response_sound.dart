/// 답변 대응 소리. 앱의 기존 효과음 서비스([QuizSoundService])와 그 설정(효과음 켜기/끄기 · 크기)을 그대로 따른다.
///
/// 소리 에셋은 앱에 이미 있는 것만 쓴다(새 에셋 없음):
///   정답 · 재시도 후 정답 → assets/sound/correct.mp3 (playCorrect)
///   오답                → assets/sound/wrong.wav   (playWrong)
///   몰라요              → assets/sound/blink-93025.mp3 (playStarTap, 짧고 부드러운 소리)
///   읽을 수 없는 입력     → 소리 없음
library;

import 'package:morpheusmath/core/services/quiz_sound_service.dart';

import 'response_engine.dart';

abstract interface class ResponseSound {
  void play(ResponseOutcome outcome);
}

class SilentResponseSound implements ResponseSound {
  const SilentResponseSound();
  @override
  void play(ResponseOutcome outcome) {}
}

class QuizResponseSound implements ResponseSound {
  const QuizResponseSound(this.service);
  final QuizSoundService service;

  @override
  void play(ResponseOutcome outcome) {
    switch (outcome.verdict) {
      case ResponseVerdict.correct:
      case ResponseVerdict.correctAfterRetry:
        service.playCorrect();
      case ResponseVerdict.wrong:
        service.playWrong();
      case ResponseVerdict.dontKnow:
        service.playStarTap();
      case ResponseVerdict.unreadable:
        break;
    }
  }
}
