import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as speech;

abstract interface class WordSpeechInput {
  Future<bool> prepare(void Function(String error) onError);
  Future<void> start(void Function(String text, bool isFinal) onResult);
  Future<void> stop();
  Future<void> cancel();
}

class DeviceWordSpeechInput implements WordSpeechInput {
  final _speech = speech.SpeechToText();

  static const _androidLocal = MethodChannel('mophe/word_local_speech');
  static void Function(String error)? _onError;

  @override
  Future<bool> prepare(void Function(String error) onError) async {
    if (!FamilyAccessPolicy.externalAiAndMediaAllowed && defaultTargetPlatform != TargetPlatform.android) return false;
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (await _androidLocal.invokeMethod<bool>('available') != true)
          return false;
      case TargetPlatform.iOS:
        break;
      default:
        return false;
    }
    _onError = onError;
    return _speech.initialize(
      onError: (error) => _onError?.call(error.errorMsg),
      finalTimeout: Duration.zero,
      options: [speech.SpeechToText.androidNoBluetooth],
    );
  }

  @override
  Future<void> start(void Function(String text, bool isFinal) onResult) async {
    if (!FamilyAccessPolicy.externalAiAndMediaAllowed && defaultTargetPlatform != TargetPlatform.android) return;
    await _speech.listen(
      listenOptions: speech.SpeechListenOptions(
        localeId: 'en_US',
        listenFor: const Duration(seconds: 7),
        pauseFor: const Duration(seconds: 2),
        onDevice: true,
        listenMode: speech.ListenMode.confirmation,
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (result) =>
          onResult(result.recognizedWords, result.finalResult),
    );
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}
