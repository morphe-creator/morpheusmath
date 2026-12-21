/// JLPT 청해 내장 음원(MP3) 재생 인터페이스 및 audioplayers 어댑터.
///
/// 내장 음원이 없거나 재생에 실패한 기기·테스트 환경에서는 false를 반환하여
/// [JapaneseTtsClient] 폴백으로 자연스럽게 이어진다.
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

abstract interface class JapaneseListeningAudioPlayer {
  /// 현재 음원 재생 중 여부 스트림.
  Stream<bool> get playingStream;

  /// assets 경로의 MP3를 지정 속도(1.0x / 0.8x 등)로 재생. 실패 시 false.
  Future<bool> playAsset(String assetPath, {double rate = 1.0});

  /// 재생 중지.
  Future<void> stop();

  /// 리소스 정리.
  Future<void> dispose();
}

class AudioplayersListeningAudioPlayer implements JapaneseListeningAudioPlayer {
  AudioplayersListeningAudioPlayer({AudioPlayer? player})
    : _player = player ?? AudioPlayer() {
    _sub = _player.onPlayerStateChanged.listen((state) {
      if (!_controller.isClosed) {
        _controller.add(state == PlayerState.playing);
      }
    });
  }

  final AudioPlayer _player;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<PlayerState>? _sub;

  @override
  Stream<bool> get playingStream => _controller.stream;

  @override
  Future<bool> playAsset(String assetPath, {double rate = 1.0}) async {
    final normalized = assetPath.startsWith('assets/')
        ? assetPath.substring('assets/'.length)
        : assetPath;
    if (normalized.trim().isEmpty) return false;
    try {
      await _player.stop();
      await _player.setPlaybackRate(rate.clamp(0.5, 1.5));
      await _player.play(AssetSource(normalized));
      if (!_controller.isClosed) _controller.add(true);
      return true;
    } catch (_) {
      if (!_controller.isClosed) _controller.add(false);
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Ignore stop failures in environments without audio plugins.
    }
    if (!_controller.isClosed) _controller.add(false);
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
    try {
      await _player.dispose();
    } catch (_) {
      // Ignore dispose failures in tests.
    }
  }
}
