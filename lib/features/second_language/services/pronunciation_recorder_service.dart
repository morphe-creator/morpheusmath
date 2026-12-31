/// 말하기 연습용 녹음 · 내 목소리 재생 · 선택적 일본어 음성 인식(STT) 서비스.
///
/// 테스트·데스크톱·권한 거부 환경에서도 안전하게 동작하도록 인터페이스를 분리한다.
library;

import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// 녹음/권한 상태 결과.
enum RecordingStartStatus {
  started,
  permissionDenied,
  unsupported,
  error,
}

abstract interface class PronunciationRecorderService {
  /// 마이크 녹음을 시작한다.
  Future<RecordingStartStatus> startRecording(String clipId);

  /// 녹음을 종료하고 저장된 파일 경로를 반환한다.
  Future<String?> stopRecording();

  /// 녹음된 내 목소리 파일을 재생한다.
  Future<bool> playRecording(String filePath);

  /// 재생을 중지한다.
  Future<void> stopPlayback();

  /// 선택적 일본어 음성 인식(STT)을 시작한다. 미지원 기기에서는 false.
  Future<bool> startJapaneseStt({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String message) onError,
  });

  /// STT를 중지한다.
  Future<void> stopJapaneseStt();

  Future<void> dispose();
}

class DevicePronunciationRecorderService
    implements PronunciationRecorderService {
  DevicePronunciationRecorderService({
    AudioRecorder? recorder,
    AudioPlayer? player,
    stt.SpeechToText? speech,
  }) : _recorder = recorder ?? AudioRecorder(),
       _player = player ?? AudioPlayer(),
       _speech = speech ?? stt.SpeechToText();

  final AudioRecorder _recorder;
  final AudioPlayer _player;
  final stt.SpeechToText _speech;
  bool _sttInitialized = false;

  bool get _isMobileOrDesktopRecordingSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  @override
  Future<RecordingStartStatus> startRecording(String clipId) async {
    if (!_isMobileOrDesktopRecordingSupported) {
      return RecordingStartStatus.unsupported;
    }
    try {
      final hasPerm = await _recorder.hasPermission();
      if (!hasPerm) return RecordingStartStatus.permissionDenied;
      final dir = await getTemporaryDirectory();
      final folder = Directory('${dir.path}/second_language_voice');
      await folder.create(recursive: true);
      final safeId = clipId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final path = '${folder.path}/$safeId.m4a';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );
      return RecordingStartStatus.started;
    } catch (e) {
      debugPrint('PronunciationRecorder.startRecording: $e');
      return RecordingStartStatus.error;
    }
  }

  @override
  Future<String?> stopRecording() async {
    try {
      return await _recorder.stop();
    } catch (e) {
      debugPrint('PronunciationRecorder.stopRecording: $e');
      return null;
    }
  }

  @override
  Future<bool> playRecording(String filePath) async {
    try {
      await _player.stop();
      await _player.play(DeviceFileSource(filePath));
      return true;
    } catch (e) {
      debugPrint('PronunciationRecorder.playRecording: $e');
      return false;
    }
  }

  @override
  Future<void> stopPlayback() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  @override
  Future<bool> startJapaneseStt({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String message) onError,
  }) async {
    if (!FamilyAccessPolicy.externalAiAndMediaAllowed) return false;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return false;
    }
    try {
      if (!_sttInitialized) {
        _sttInitialized = await _speech.initialize(
          onError: (e) => onError(e.errorMsg),
        );
      }
      if (!_sttInitialized) return false;
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          localeId: 'ja_JP',
          listenFor: const Duration(seconds: 5),
          pauseFor: const Duration(seconds: 2),
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (res) => onResult(res.recognizedWords, res.finalResult),
      );
      return true;
    } catch (e) {
      debugPrint('PronunciationRecorder.startJapaneseStt: $e');
      return false;
    }
  }

  @override
  Future<void> stopJapaneseStt() async {
    try {
      if (_sttInitialized) await _speech.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (_) {}
    try {
      await _recorder.dispose();
    } catch (_) {}
    try {
      if (_sttInitialized) await _speech.cancel();
    } catch (_) {}
  }
}
