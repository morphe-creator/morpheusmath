/// 초등 사회 읽어주기.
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
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';

abstract class ElemSocialSpeaker {
  Future<void> speak(String text, {double volume = 1.0});
  Future<void> stop();
}

class ElemSocialSilentSpeaker implements ElemSocialSpeaker {
  const ElemSocialSilentSpeaker();

  @override
  Future<void> speak(String text, {double volume = 1.0}) async {}

  @override
  Future<void> stop() async {}
}

class _TtsSpeaker implements ElemSocialSpeaker {
  _TtsSpeaker(this._tts);

  final WordTtsService _tts;

  @override
  Future<void> speak(String text, {double volume = 1.0}) =>
      _tts.speakKorean(elemSocSpeechText(text), rate: 0.42, volume: volume);

  @override
  Future<void> stop() => _tts.stop();
}

/// 시험에서는 가짜 스피커로 바꿔 끼운다.
final elemSocialSpeakerProvider = Provider<ElemSocialSpeaker>(
  (ref) => _TtsSpeaker(ref.watch(wordTtsServiceProvider)),
);

/// 이모지·화살표·단위·기호를 읽기 좋은 한국어로 다듬는다(과학과 같은 규칙).
String elemSocSpeechText(String text) => elemSciSpeechText(text);

enum ElemSocVoice { guide, narrator }

/// 화면 State에 섞어 쓰는 읽어주기 도우미.
mixin ElemSocSpeech<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  ElemSocialSpeaker? _speaker;
  var _sayToken = 0;

  bool get readAloudOn {
    try {
      return ref.read(elemReadAloudEnabledProvider);
    } catch (_) {
      return false;
    }
  }

  ElemSocialSpeaker? get _sp {
    if (_speaker != null) return _speaker;
    try {
      _speaker = ref.read(elemSocialSpeakerProvider);
    } catch (_) {}
    return _speaker;
  }

  /// 읽어주기가 켜져 있으면(또는 [force]) [text]를 읽는다.
  Future<void> say(
    String text, {
    bool force = false,
    ElemSocVoice voice = ElemSocVoice.guide,
  }) async {
    if (!force && !readAloudOn) return;
    final token = ++_sayToken;
    var volume = 1.0;
    try {
      volume = voice == ElemSocVoice.guide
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
  void sayAfterFrame(String text, {ElemSocVoice voice = ElemSocVoice.guide}) {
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
