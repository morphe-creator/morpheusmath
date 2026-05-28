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

  Future<void> _init() async {
    try {
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (e) {
      debugPrint('WordTtsService init: $e');
    }
  }

  Future<void> speakEnglish(String text) async {
    if (!_ready || text.trim().isEmpty) return;
    await _tts.stop();
    await _tts.setLanguage('en-US');
    await _tts.speak(text);
  }

  Future<void> speakKorean(String text) async {
    if (!_ready || text.trim().isEmpty) return;
    await _tts.stop();
    await _tts.setLanguage('ko-KR');
    await _tts.speak(text);
  }

  Future<void> dispose() async {
    await _tts.stop();
  }
}

final wordTtsServiceProvider = Provider<WordTtsService>((ref) {
  final service = WordTtsService();
  ref.onDispose(service.dispose);
  return service;
});
