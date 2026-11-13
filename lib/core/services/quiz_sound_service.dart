import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

final quizSoundServiceProvider = Provider<QuizSoundService>((ref) {
  final service = QuizSoundService();
  ref.onDispose(service.dispose);
  return service;
});

/// 배경음·정오답 효과음.
///
/// 배경음은 **앱이 포그라운드일 때만** 재생한다.
/// 홈 버튼, 화면 꺼짐, 다른 앱 전환 등 [AppLifecycleState] 비활성 시 즉시 정지.
class QuizSoundService {
  QuizSoundService() {
    _background = AudioPlayer();
    _sfx = AudioPlayer();
  }

  static const _bgAsset = 'assets/sound/background_morning_sunlight.mp3';
  static const _correctAsset = 'assets/sound/correct.mp3';
  static const _wrongAsset = 'assets/sound/wrong.wav';
  static const _starTapAsset = 'assets/sound/blink-93025.mp3';

  late final AudioPlayer _background;
  late final AudioPlayer _sfx;
  Future<void>? _initFuture;

  /// 사용자가 배경음을 켜 둔 상태 (설정 / startBackground)
  var _bgDesired = false;

  /// 앱이 전면에 있는지 (lifecycle). false면 재생 금지.
  var _appInForeground = true;

  /// 에셋 로드 후 루프 재생 준비됨
  var _bgAssetLoaded = false;

  /// 동기화 중 중복 호출 방지
  Future<void>? _syncFuture;

  bool get isBackgroundDesired => _bgDesired;
  bool get isAppInForeground => _appInForeground;

  Future<void> _ensureInitialized() {
    return _initFuture ??= _initPlayers();
  }

  Future<void> _initPlayers() async {
    debugPrint(
      'QuizSoundService: init platform=${Platform.operatingSystem}, '
      'kIsWeb=$kIsWeb',
    );
  }

  /// 앱 라이프사이클 반영 (MorpheusApp.didChangeAppLifecycleState 에서 호출)
  Future<void> handleAppLifecycle(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        _appInForeground = true;
        await _syncBackgroundPlayback();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _appInForeground = false;
        // 즉시 정지 (화면 꺼짐·홈·앱 종료 전환)
        await _haltBackgroundPlayer();
    }
  }

  /// 설정 ON 또는 허브 진입 시 — 포그라운드일 때만 실제 재생
  Future<void> startBackground() async {
    _bgDesired = true;
    // 에셋 교체 후 핫 리로드만으로는 이전 곡이 남을 수 있어 매번 다시 로드한다.
    _bgAssetLoaded = false;
    await _syncBackgroundPlayback();
  }

  /// 설정 OFF
  Future<void> stopBackground() async {
    _bgDesired = false;
    _bgAssetLoaded = false;
    try {
      await _background.stop();
    } catch (e, st) {
      debugPrint('QuizSoundService.stopBackground failed: $e\n$st');
    }
  }

  /// 라이프사이클 pause 전용 (desired 유지, 플레이어만 멈춤)
  Future<void> pauseBackground() async {
    _appInForeground = false;
    await _haltBackgroundPlayer();
  }

  /// 라이프사이클 resume 전용
  Future<void> resumeBackground() async {
    _appInForeground = true;
    await _syncBackgroundPlayback();
  }

  Future<void> _haltBackgroundPlayer() async {
    try {
      // pause 보다 stop 이 일부 플랫폼(화면 꺼짐)에서 더 확실
      await _background.pause();
      // Windows 등에서 pause 만으로 남는 경우 대비
      if (_background.playing) {
        await _background.stop();
        _bgAssetLoaded = false;
      }
    } catch (e, st) {
      debugPrint('QuizSoundService._haltBackgroundPlayer failed: $e\n$st');
      try {
        await _background.stop();
        _bgAssetLoaded = false;
      } catch (_) {}
    }
  }

  Future<void> _syncBackgroundPlayback() {
    return _syncFuture ??= _syncBackgroundPlaybackImpl().whenComplete(() {
      _syncFuture = null;
    });
  }

  Future<void> _syncBackgroundPlaybackImpl() async {
    if (!_bgDesired || !_appInForeground) {
      await _haltBackgroundPlayer();
      return;
    }
    try {
      await _ensureInitialized();
      if (!_bgAssetLoaded) {
        await _background.setLoopMode(LoopMode.one);
        await _background.setVolume(0.35);
        await _background.setAsset(_bgAsset);
        _bgAssetLoaded = true;
      }
      if (!_background.playing) {
        await _background.play();
      }
      debugPrint('QuizSoundService: BG playing $_bgAsset (foreground)');
    } catch (e, st) {
      debugPrint('QuizSoundService._syncBackgroundPlayback failed: $e\n$st');
      _bgAssetLoaded = false;
    }
  }

  Future<void> playCorrect() async {
    try {
      await _ensureInitialized();
      await _sfx.stop();
      await _sfx.setVolume(1.0);
      await _sfx.setAsset(_correctAsset);
      await _sfx.play();
    } catch (e, st) {
      debugPrint('QuizSoundService.playCorrect failed: $e\n$st');
    }
  }

  Future<void> playWrong() async {
    try {
      await _ensureInitialized();
      await _sfx.stop();
      await _sfx.setVolume(1.0);
      await _sfx.setAsset(_wrongAsset);
      await _sfx.play();
    } catch (e, st) {
      debugPrint('QuizSoundService.playWrong failed: $e\n$st');
    }
  }

  /// 로비·수업실에서 숨은 별을 실제로 획득했을 때 재생하는 짧은 효과음.
  Future<void> playStarTap() async {
    try {
      await _ensureInitialized();
      await _sfx.stop();
      await _sfx.setVolume(1.0);
      await _sfx.setAsset(_starTapAsset);
      await _sfx.play();
    } catch (e, st) {
      // 사운드가 재생되지 않아도 별 수집과 화면 전환은 계속되어야 한다.
      debugPrint('QuizSoundService.playStarTap failed: $e\n$st');
    }
  }

  /// 페이지가 실제로 바뀌었을 때 재생하는 짧은 넘김 효과음.
  ///
  /// 현재 저장소에는 페이지 전용 음원 asset이 없으므로, 각 플랫폼이
  /// 제공하는 짧은 클릭음을 사용한다. 전용 asset이 추가되면 이 메서드만
  /// 교체하면 모든 페이지 전환 화면에 동일하게 적용된다.
  Future<void> playPageTurn() async {
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (e, st) {
      // 일부 플랫폼·테스트 환경에서는 시스템 효과음을 지원하지 않는다.
      // 페이지 이동 자체는 사운드와 독립적으로 계속 진행되어야 한다.
      debugPrint('QuizSoundService.playPageTurn unavailable: $e\n$st');
    }
  }

  Future<void> dispose() async {
    _bgDesired = false;
    _appInForeground = false;
    _bgAssetLoaded = false;
    _initFuture = null;
    try {
      await _background.stop();
    } catch (_) {}
    await _background.dispose();
    await _sfx.dispose();
  }
}
