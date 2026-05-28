import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final quizSoundServiceProvider = Provider<QuizSoundService>((ref) {
  final service = QuizSoundService();
  ref.onDispose(service.dispose);
  return service;
});

class QuizSoundService {
  QuizSoundService() {
    _background = AudioPlayer(playerId: 'quiz_bg');
    _sfx = AudioPlayer(playerId: 'quiz_sfx');
  }

  static const _bgAsset = 'sound/background.mp3';
  static const _correctAsset = 'sound/correct.mp3';
  static const _wrongAsset = 'sound/wrong.wav';

  late final AudioPlayer _background;
  late final AudioPlayer _sfx;
  Future<void>? _initFuture;
  var _backgroundPlaying = false;

  static final _backgroundContext = AudioContext(
    android: AudioContextAndroid(
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  static final _sfxContext = AudioContext(
    android: AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
      options: {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  Future<void> _ensureInitialized() {
    return _initFuture ??= _initPlayers();
  }

  Future<void> _initPlayers() async {
    await AudioPlayer.global.setAudioContext(_backgroundContext);
    await _background.setAudioContext(_backgroundContext);
    await _sfx.setAudioContext(_sfxContext);
    await _background.setPlayerMode(PlayerMode.mediaPlayer);
    await _sfx.setPlayerMode(PlayerMode.lowLatency);
  }

  Future<void> startBackground() async {
    if (_backgroundPlaying) return;
    try {
      await _ensureInitialized();
      await _background.stop();
      await _background.setReleaseMode(ReleaseMode.loop);
      await _background.setVolume(0.35);
      await _background.play(AssetSource(_bgAsset));
      _backgroundPlaying = true;
    } catch (e, st) {
      _backgroundPlaying = false;
      debugPrint('QuizSoundService.startBackground failed: $e\n$st');
    }
  }

  Future<void> stopBackground() async {
    _backgroundPlaying = false;
    try {
      await _background.stop();
    } catch (e, st) {
      debugPrint('QuizSoundService.stopBackground failed: $e\n$st');
    }
  }

  Future<void> playCorrect() async {
    try {
      await _ensureInitialized();
      await _sfx.stop();
      await _sfx.play(AssetSource(_correctAsset));
    } catch (e, st) {
      debugPrint('QuizSoundService.playCorrect failed: $e\n$st');
    }
  }

  Future<void> playWrong() async {
    try {
      await _ensureInitialized();
      await _sfx.stop();
      await _sfx.play(AssetSource(_wrongAsset));
    } catch (e, st) {
      debugPrint('QuizSoundService.playWrong failed: $e\n$st');
    }
  }

  Future<void> dispose() {
    _backgroundPlaying = false;
    _initFuture = null;
    return Future.wait([
      _background.dispose(),
      _sfx.dispose(),
    ]);
  }
}
