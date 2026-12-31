import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:morpheusmath/core/tts/english_reading_voice.dart';
import 'package:morpheusmath/core/tts/speaker_voice_presets.dart';

/// 단어·뜻 음성 재생 (영어 en-US, 한국어 ko-KR)
class WordTtsService {
  WordTtsService() {
    _tts = FlutterTts();
    _init();
  }

  late final FlutterTts _tts;
  var _ready = false;
  Future<void>? _initFuture;
  List<Map<String, String>>? _voices;
  bool _readingVoiceSelected = false;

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

  // Restricted mode never falls back to a voice with ambiguous/network metadata.
  Future<bool> _setProvenLocalVoice(String language) async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    final locale = normalizeReadingLocale(language).split('-').first;
    for (final voice in await listVoices()) {
      final net = (voice['network_required'] ?? '').toLowerCase();
      final features = (voice['features'] ?? '').toLowerCase();
      if ((net != 'false' && net != '0') || features.contains('notinstalled') ||
          normalizeReadingLocale(voice['locale'] ?? '').split('-').first != locale) continue;
      try {
        final result = await _tts.setVoice(voice);
        if (result == true || result == 1) return true;
      } catch (_) {}
    }
    return false;
  }
  Future<void> speakEnglish(String text) async {
    await _speak(text, language: 'en-US', rate: 0.45);
  }

  /// Reading lesson playback uses an explicit rate and cancellation guard.
  Future<void> speakEnglishAtRateWhile(
    String text,
    double rate,
    bool Function() shouldSpeak,
  ) => _speak(text, language: 'en-US', rate: rate, shouldSpeak: shouldSpeak);

  /// Reading dialogue only: use the actual speaker and locale when available,
  /// with an explicitly distinct pitch fallback for opaque/missing voices.
  Future<void> speakReadingRoleAtRateWhile(
    String text, double rate, bool Function() shouldSpeak,
    EnglishReadingRole role, bool korean,
  ) => _speak(korean ? koreanSpeechText(text) : text,
      language: korean ? 'ko-KR' : 'en-US', rate: rate,
      shouldSpeak: shouldSpeak, readingRole: role);

  Future<Map<String,String>?> _readingVoice(String language, EnglishReadingRole role) async {
    final available = await listVoices();
    if(language=='ko-KR'){
      final preset=switch(role){
        EnglishReadingRole.elia || EnglishReadingRole.girl || EnglishReadingRole.adultFemale => SpeakerVoicePresets.studentFemale,
        EnglishReadingRole.boy || EnglishReadingRole.adultMale => SpeakerVoicePresets.studentMale,
        EnglishReadingRole.guide => SpeakerVoicePresets.hollong,
        EnglishReadingRole.narrator => SpeakerVoicePresets.narrator,
      };
      final match=SpeakerVoicePresets.matchVoice(voices:available,preferredName:preset.name,locale:language);
      if(match!=null && normalizeReadingLocale(match['locale']??'')==normalizeReadingLocale(language))return match;
    }
    return selectReadingNativeVoice(available,language:language,role:role);
  }

  /// 일본어(ja-JP) TTS 사용 가능 여부를 확인한다. 미지원 환경에서는 false를 반환한다.
  Future<bool> isJapaneseAvailable() async {
    if (!_ready) await _init();
    if (!_ready) return false;
    if (!FamilyAccessPolicy.externalAiAndMediaAllowed) return _setProvenLocalVoice('ja-JP');
    try {
      final jaJp = await _tts.isLanguageAvailable('ja-JP');
      if (jaJp == true || jaJp == 1) return true;
      final ja = await _tts.isLanguageAvailable('ja');
      return ja == true || ja == 1;
    } catch (e) {
      debugPrint('WordTtsService.isJapaneseAvailable: ');
      return false;
    }
  }

  /// 일본어 발음을 재생한다. 보통 속도(rate=0.45), 느리게(rate=0.29).
  /// 기기 TTS가 일본어를 지원하지 않거나 오류 시 false를 반환한다.
  Future<bool> speakJapanese(
    String text, {
    double rate = 0.45,
    double? volume,
  }) async {
    if (text.trim().isEmpty) return false;
    if (!_ready) await _init();
    if (!_ready) return false;
    try {
      await _tts.stop();
      var lang = 'ja-JP';
      try {
        final ok = await _tts.isLanguageAvailable('ja-JP');
        if (ok != true && ok != 1) {
          final okJa = await _tts.isLanguageAvailable('ja');
          if (okJa == true || okJa == 1) {
            lang = 'ja';
          } else {
            return false;
          }
        }
      } catch (_) {
        // 일부 플랫폼은 isLanguageAvailable 조회가 실패해도 setLanguage가 동작할 수 있다.
      }
      if (!FamilyAccessPolicy.externalAiAndMediaAllowed) {
        if (!await _setProvenLocalVoice(lang)) return false;
      } else { await _tts.setLanguage(lang); }
      await _tts.setPitch(1.0);
      await _tts.setVolume((volume ?? 1.0).clamp(0.0, 1.0));
      await _tts.setSpeechRate(rate);
      await _tts.speak(text);
      return true;
    } catch (e) {
      debugPrint('WordTtsService.speakJapanese: ');
      return false;
    }
  }

  /// 일본어 느리게(약 0.65x) 재생.
  Future<bool> speakJapaneseSlow(String text, {double? volume}) =>
      speakJapanese(text, rate: 0.29, volume: volume);
  Future<void> speakKorean(
    String text, {
    double rate = 0.45,
    double? volume,
  }) async {
    await _speak(
      koreanSpeechText(text),
      language: 'ko-KR',
      rate: rate,
      volume: volume,
    );
  }

  /// Stop a pending course read before it reaches the platform voice.
  Future<void> speakKoreanWhile(String text, bool Function() shouldSpeak) =>
      _speak(
        koreanSpeechText(text),
        language: 'ko-KR',
        rate: 0.45,
        shouldSpeak: shouldSpeak,
      );

  /// 화면을 떠나면 대기 중인 한국어 음성을 취소한다.
  Future<void> speakKoreanAtRateWhile(
    String text,
    bool Function() shouldSpeak, {
    required double rate,
  }) => _speak(
    koreanSpeechText(text),
    language: 'ko-KR',
    rate: rate,
    shouldSpeak: shouldSpeak,
  );

  /// 기기 TTS 목소리 목록. 실패하면 빈 목록(앱은 기본 ko-KR로 읽으면 된다).
  Future<List<Map<String, String>>> listVoices() async {
    if (!_ready) await _init();
    if (!_ready) return const [];
    if (_voices != null) return _voices!;
    try {
      _voices = _parseTtsVoices(await _tts.getVoices);
      return _voices!;
    } catch (e) {
      debugPrint('WordTtsService.listVoices: $e');
      return const [];
    }
  }

  /// 지정한 목소리·속도·음높이로 한국어를 읽는다.
  /// [voice]가 없거나 setVoice가 실패하면 language만 맞추고 속도·음높이는 유지한다.
  Future<void> speakKoreanWithVoice(
    String text, {
    Map<String, String>? voice,
    String language = 'ko-KR',
    required double rate,
    required double pitch,
    double volume = 1.0,
  }) async {
    if (text.trim().isEmpty) return;
    if (!_ready) await _init();
    if (!_ready) return;
    try {
      await _tts.stop();
      var applied = false;
      if (!FamilyAccessPolicy.externalAiAndMediaAllowed) {
        applied = await _setProvenLocalVoice(language);
        if (!applied) return;
      } else if (voice != null && (voice['name'] ?? '').isNotEmpty) {
        try {
          await _tts.setVoice(voice);
          applied = true;
        } catch (e) {
          debugPrint('WordTtsService.setVoice: $e');
        }
      }
      if (!applied) {
        await _tts.setLanguage(language);
      }
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch);
      await _tts.setVolume(volume.clamp(0.0, 1.0));
      await _tts.speak(koreanSpeechText(text));
    } catch (e) {
      debugPrint('WordTtsService.speakKoreanWithVoice: $e');
    }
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
    double? volume,
    bool Function()? shouldSpeak,
    EnglishReadingRole? readingRole,
  }) async {
    if (text.trim().isEmpty) return;
    if (!_ready) await _init();
    if (!_ready || shouldSpeak?.call() == false) return;
    await _tts.stop();
    if (shouldSpeak?.call() == false) return;
    if (_readingVoiceSelected || readingRole != null) {
      try { await _tts.clearVoice(); } catch (_) {}
      _readingVoiceSelected = false;
    }
    if (shouldSpeak?.call() == false) return;
    bool matched = false;
    if (!FamilyAccessPolicy.externalAiAndMediaAllowed) {
      if (!await _setProvenLocalVoice(language)) return;
      // Local voice is proven offline, not necessarily the requested speaker role.
      matched = false;
      _readingVoiceSelected = true;
    } else { await _tts.setLanguage(language); }
    if (shouldSpeak?.call() == false) return;
    if (FamilyAccessPolicy.externalAiAndMediaAllowed && readingRole != null) {
      final voice = await _readingVoice(language,readingRole);
      if (shouldSpeak?.call() == false) return;
      if(voice!=null){
        try {
          final result=await _tts.setVoice(voice);
          matched=result==1||result==true;
          _readingVoiceSelected=matched;
        } catch (_) {}
      }
    }
    if (shouldSpeak?.call() == false) return;
    await _tts.setPitch(readingRole == null ? 1.0 : readingVoicePitch(readingRole,nativeMatched:matched));
    if (shouldSpeak?.call() == false) return;
    await _tts.setVolume((volume ?? 1.0).clamp(0.0, 1.0));
    if (shouldSpeak?.call() == false) return;
    if (rate != null) await _tts.setSpeechRate(rate);
    if (shouldSpeak?.call() != false) await _tts.speak(text);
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

List<Map<String, String>> _parseTtsVoices(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, String>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    String? read(String key) {
      final value = item[key];
      if (value == null) return null;
      final text = '$value'.trim();
      return text.isEmpty ? null : text;
    }

    final name = read('name');
    if (name == null) continue;
    final map = <String, String>{'name': name};
    final locale = read('locale');
    if (locale != null) map['locale'] = locale;
    final id = read('identifier');
    if (id != null) map['identifier'] = id;
    for(final key in ['gender','quality','network_required','features']){
      final value=read(key);if(value!=null)map[key]=value;
    }
    out.add(map);
  }
  return out;
}

final wordTtsServiceProvider = Provider<WordTtsService>((ref) {
  final service = WordTtsService();
  ref.onDispose(service.dispose);
  return service;
});
