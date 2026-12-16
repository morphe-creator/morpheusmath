/// 초등 과학 읽어주기.
///
/// 학습소 공용 설정(읽어주기 켜기/끄기 [elemReadAloudEnabledProvider],
/// 호롱이·해설 목소리 크기)을 그대로 따른다. 화면이 넘어가면 자동으로
/// 읽고, 「다시 듣기」는 설정과 상관없이 바로 읽는다.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';

abstract class ElemSciSpeaker {
  Future<void> speak(String text, {double volume = 1.0});
  Future<void> stop();
}

class _TtsSpeaker implements ElemSciSpeaker {
  _TtsSpeaker(this._tts);

  final WordTtsService _tts;

  @override
  Future<void> speak(String text, {double volume = 1.0}) =>
      _tts.speakKorean(elemSciSpeechText(text), rate: 0.42, volume: volume);

  @override
  Future<void> stop() => _tts.stop();
}

/// 시험에서는 가짜 스피커로 바꿔 끼운다.
final elemSciSpeakerProvider = Provider<ElemSciSpeaker>(
  (ref) => _TtsSpeaker(ref.watch(wordTtsServiceProvider)),
);

final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{2300}-\u{23FF}\u{FE0F}\u{200D}\u{20E3}]',
  unicode: true,
);

/// 이모지·화살표·단위·기호를 빼고 읽기 좋은 문장으로 다듬는다.
String elemSciSpeechText(String text) {
  var s = text
      .replaceAll('→', ',')
      .replaceAll('←', ',')
      .replaceAll(_emoji, '')
      .replaceAll('℃', ' 도')
      .replaceAll('℉', ' 화씨 도')
      .replaceAll('°C', ' 도')
      .replaceAll('°F', ' 화씨 도')
      .replaceAll('㎞', ' 킬로미터')
      .replaceAll('㎏', ' 킬로그램')
      .replaceAll('㎝', ' 센티미터')
      .replaceAll('㎜', ' 밀리미터')
      .replaceAll('㎡', ' 제곱미터')
      .replaceAll('㎥', ' 세제곱미터')
      .replaceAll('×', ' 곱하기 ')
      .replaceAll('÷', ' 나누기 ')
      .replaceAll('±', ' 플러스마이너스 ');
  // ℃/°C를 먼저 바꾼 뒤에 남은 도 기호를 읽는다.
  s = s.replaceAll('°', ' 도');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*km/h\b', caseSensitive: false), (m) => '${m[1]} 킬로미터 매 시');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*m/s\b', caseSensitive: false), (m) => '${m[1]} 미터 매 초');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*km²\b', caseSensitive: false), (m) => '${m[1]} 제곱킬로미터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*cm²\b', caseSensitive: false), (m) => '${m[1]} 제곱센티미터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*m²\b', caseSensitive: false), (m) => '${m[1]} 제곱미터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*km\b', caseSensitive: false), (m) => '${m[1]} 킬로미터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*cm\b', caseSensitive: false), (m) => '${m[1]} 센티미터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*mm\b', caseSensitive: false), (m) => '${m[1]} 밀리미터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*kg\b', caseSensitive: false), (m) => '${m[1]} 킬로그램');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*mg\b', caseSensitive: false), (m) => '${m[1]} 밀리그램');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*mL\b', caseSensitive: false), (m) => '${m[1]} 밀리리터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*ml\b'), (m) => '${m[1]} 밀리리터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*L\b'), (m) => '${m[1]} 리터');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*g\b'), (m) => '${m[1]} 그램');
  s = s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)\s*m\b'), (m) => '${m[1]} 미터');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

enum ElemSciVoice { guide, narrator }

/// 화면 State에 섞어 쓰는 읽어주기 도우미.
mixin ElemSciSpeech<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  ElemSciSpeaker? _speaker;
  var _sayToken = 0;

  bool get readAloudOn {
    try {
      return ref.read(elemReadAloudEnabledProvider);
    } catch (_) {
      return false;
    }
  }

  ElemSciSpeaker? get _sp {
    if (_speaker != null) return _speaker;
    try {
      _speaker = ref.read(elemSciSpeakerProvider);
    } catch (_) {}
    return _speaker;
  }

  /// 읽어주기가 켜져 있으면(또는 [force]) [text]를 읽는다.
  Future<void> say(
    String text, {
    bool force = false,
    ElemSciVoice voice = ElemSciVoice.guide,
  }) async {
    if (!force && !readAloudOn) return;
    final token = ++_sayToken;
    var volume = 1.0;
    try {
      volume = voice == ElemSciVoice.guide
          ? ref.read(hollongTtsVolumeProvider)
          : ref.read(narratorTtsVolumeProvider);
    } catch (_) {}
    if (token != _sayToken) return;
    try {
      await _sp?.speak(text, volume: volume);
    } catch (_) {
      // 음성이 없어도 학습은 이어진다.
    }
  }

  /// 다음 프레임에 자동으로 읽는다(화면 전환 직후).
  void sayAfterFrame(String text, {ElemSciVoice voice = ElemSciVoice.guide}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(say(text, voice: voice));
    });
  }

  void stopSpeech() {
    _sayToken++;
    unawaited(_speaker?.stop());
  }

  /// dispose에서 부른다(ref를 쓰지 않는다).
  void disposeSpeech() {
    _sayToken++;
    unawaited(_speaker?.stop());
  }

  /// 설정 시트에서 읽어주기를 끄면 바로 멈춘다. [build]에서 부른다.
  void bindSpeechSettings() {
    try {
      ref.listen<bool>(elemReadAloudEnabledProvider, (prev, next) {
        if (next == false) stopSpeech();
      });
    } catch (_) {}
  }
}
