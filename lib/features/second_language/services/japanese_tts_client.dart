/// 제2외국어관 일본어 TTS 추상 인터페이스 및 [WordTtsService] 어댑터.
///
/// 테스트 환경이나 일본어 음성이 없는 기기에서도 크래시 없이 안내를 띄울 수 있도록
/// 결과(성공 여부)를 bool로 반환한다.
library;

import 'package:morpheusmath/core/services/word_tts_service.dart';

abstract interface class JapaneseTtsClient {
  /// 보통 속도(1.0x) 일본어 재생. 미지원/실패 시 false.
  Future<bool> speakNormal(String text);

  /// 느린 속도(0.65x) 일본어 재생. 미지원/실패 시 false.
  Future<bool> speakSlow(String text);

  /// 재생 중지.
  Future<void> stop();
}

class WordJapaneseTtsClient implements JapaneseTtsClient {
  WordJapaneseTtsClient(this._service);

  final WordTtsService _service;

  @override
  Future<bool> speakNormal(String text) => _service.speakJapanese(text, rate: 0.45);

  @override
  Future<bool> speakSlow(String text) => _service.speakJapaneseSlow(text);

  @override
  Future<void> stop() => _service.stop();
}
