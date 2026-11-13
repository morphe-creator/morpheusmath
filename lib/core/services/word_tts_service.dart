import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// 단어·뜻 음성 재생 (영어 en-US, 한국어 ko-KR)
class WordTtsService {
  WordTtsService() {
    _tts = FlutterTts();
    _init();
  }

  late final FlutterTts _tts;
  var _ready = false;
  Future<void>? _initFuture;

  Future<void> _init() async {
    if (_initFuture != null) return _initFuture!;
    _initFuture = _initInternal();
    return _initFuture!;
  }

  Future<void> _initInternal() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      // 직독직해 반복 재생이 화면 잠금 뒤에도 이어지도록 오디오 세션을
      // 음성 학습용 재생 모드로 설정한다. Android에서는 TTS 엔진이
      // 시스템 음성 서비스로 재생되고, iOS에서는 playback 카테고리가
      // 잠금 화면 재생을 허용한다.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          const [IosTextToSpeechAudioCategoryOptions.duckOthers],
          IosTextToSpeechAudioMode.spokenAudio,
        );
      }
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (e) {
      debugPrint('WordTtsService init: $e');
    }
  }

  Future<void> speakEnglish(String text) async {
    await _speak(text, language: 'en-US');
  }

  Future<void> speakKorean(String text, {double rate = 0.45}) async {
    await _speak(koreanSpeechText(text), language: 'ko-KR', rate: rate);
  }

  /// 영단어 발음 후 한국어 뜻 재생
  Future<void> speakWordAndMeaning({
    required String en,
    required String ko,
  }) async {
    await speakEnglish(en);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    await speakKorean(ko);
  }

  Future<void> stop() async {
    if (!_ready) return;
    await _tts.stop();
  }

  Future<void> _speak(
    String text, {
    required String language,
    double? rate,
  }) async {
    if (text.trim().isEmpty) return;
    if (!_ready) await _init();
    if (!_ready) return;
    await _tts.stop();
    await _tts.setLanguage(language);
    if (rate != null) await _tts.setSpeechRate(rate);
    await _tts.speak(text);
  }

  Future<void> dispose() async {
    await _tts.stop();
  }
}

/// 음성 엔진이 빼먹기 쉬운 ㅖ를 표준 발음의 ㅔ로 바꾼다.
///
/// 표준 발음법에서 ‘예, 례’가 아닌 ㅖ는 [ㅔ]로도 발음한다.
/// ‘시계를’을 그대로 읽으면 엔진이 ‘계’를 빼 ‘시를’처럼 내는 경우가 있다.
String koreanSpeechText(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    buffer.write(_softenYe(rune) ?? String.fromCharCode(rune));
  }
  return buffer.toString();
}

String? _softenYe(int rune) {
  if (rune < _hangulBase || rune > _hangulBase + 11171) return null;
  final offset = rune - _hangulBase;
  final initial = offset ~/ (21 * 28);
  final medial = (offset ~/ 28) % 21;
  final finalConsonant = offset % 28;
  if (medial != 7) return null;
  if (initial == 11 || initial == 5) return null;
  return String.fromCharCode(
    _hangulBase + (initial * 21 + 5) * 28 + finalConsonant,
  );
}

const _hangulBase = 0xAC00;

final wordTtsServiceProvider = Provider<WordTtsService>((ref) {
  final service = WordTtsService();
  ref.onDispose(service.dispose);
  return service;
});
