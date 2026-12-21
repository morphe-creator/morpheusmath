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

  static const defaultBackgroundAsset = 'assets/sound/background_morning_sunlight.mp3';
  static const _correctAsset = 'assets/sound/correct.mp3';
  static const _wrongAsset = 'assets/sound/wrong.wav';
  static const _starTapAsset = 'assets/sound/blink-93025.mp3';

  late final AudioPlayer _background;
  late final AudioPlayer _sfx;
  Future<void>? _initFuture;

  /// 현재 배경음 곡. [startBackground]의 asset으로 바뀌고, 생략 시 기본 곡으로 돌아간다.
  String _bgAsset = defaultBackgroundAsset;

  /// 사용자가 배경음을 켜 둔 상태 (설정 / startBackground)
  var _bgDesired = false;

  /// 앱이 전면에 있는지 (lifecycle). false면 재생 금지.
  var _appInForeground = true;

  /// 전용 BGM을 쓰는 화면이 공용 BGM을 잠시 막고 있는 횟수.
  /// 중첩 화면에서도 마지막 화면이 나갈 때만 다시 재생되도록 카운트한다.
  var _backgroundSuppressionCount = 0;

  /// 에셋 로드 후 루프 재생 준비됨
  var _bgAssetLoaded = false;

  /// 배경음 크기(0~1). 기본값은 예전 고정값 0.35.
  var _bgVolume = 0.35;

  /// 효과음 켜기/끄기. 기본은 켜짐(기존 동작).
  var _sfxEnabled = true;

  /// 효과음 크기(0~1). 기본은 예전 고정값 1.0.
  var _sfxVolume = 1.0;

  /// 동기화 중 중복 호출 방지
  Future<void>? _syncFuture;

  bool get isBackgroundDesired => _bgDesired;
  bool get isAppInForeground => _appInForeground;
  bool get isBackgroundSuppressed => _backgroundSuppressionCount > 0;

  bool get sfxEnabled => _sfxEnabled;
  double get sfxVolume => _sfxVolume;

  /// 효과음이 실제로 재생될 수 있는지(켜짐이고 크기가 0보다 큼).
  bool get shouldPlaySfx => _sfxEnabled && _sfxVolume > 0;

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

  /// 설정 ON 또는 화면 진입 시 — 포그라운드일 때만 실제 재생.
  /// [asset]을 주면 그 곡을 루프하고, 생략하면 기본 배경음으로 돌아간다.
  Future<void> startBackground({String? asset}) async {
    _bgDesired = true;
    _bgAsset = asset ?? defaultBackgroundAsset;
    // 에셋 교체 후 핫 리로드만으로는 이전 곡이 남을 수 있어 매번 다시 로드한다.
    _bgAssetLoaded = false;
    await _syncBackgroundPlayback();
  }

  /// 배경음 크기만 바꾼다. 재생 중이면 바로 적용한다. 효과음은 건드리지 않는다.
  Future<void> setBackgroundVolume(double volume) async {
    _bgVolume = volume.clamp(0.0, 1.0);
    try {
      await _background.setVolume(_bgVolume);
    } catch (e, st) {
      debugPrint('QuizSoundService.setBackgroundVolume failed: $e\n$st');
    }
  }

  /// 효과음 켜기/끄기만 바꾼다. 배경음은 건드리지 않는다.
  Future<void> setSfxEnabled(bool enabled) async {
    _sfxEnabled = enabled;
  }

  /// 효과음 크기만 바꾼다. 배경음은 건드리지 않는다.
  Future<void> setSfxVolume(double volume) async {
    _sfxVolume = volume.clamp(0.0, 1.0);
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

  /// 게임처럼 자체 BGM을 쓰는 구역에 들어갈 때 공용 BGM만 잠시 멈춘다.
  /// 사용자의 배경음 설정([_bgDesired])은 바꾸지 않는다.
  Future<void> suppressBackground() async {
    _backgroundSuppressionCount += 1;
    await _haltBackgroundPlayer();
  }

  /// 전용 BGM 구역에서 나올 때 공용 BGM을 원래 설정대로 복원한다.
  Future<void> releaseBackgroundSuppression() async {
    if (_backgroundSuppressionCount > 0) {
      _backgroundSuppressionCount -= 1;
    }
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
    if (!_bgDesired || !_appInForeground || isBackgroundSuppressed) {
      await _haltBackgroundPlayer();
      return;
    }
    try {
      await _ensureInitialized();
      if (!_bgAssetLoaded) {
        await _background.setLoopMode(LoopMode.one);
        await _background.setVolume(_bgVolume);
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

  /// Dialogue arrivals use their own quieter cue, not the correct-answer chime.
  Future<void> playDialogueCue(String actor) async {
    final asset = switch (actor) {
      'horongi' => 'assets/sound/horongi_dialogue.wav',
      'elia' => 'assets/sound/elia_dialogue.wav',
      'student' => 'assets/sound/student_dialogue.wav',
      _ => null,
    };
    if (asset != null) await _playSfxAsset(asset);
  }

  Future<void> playCorrect() => _playSfxAsset(_correctAsset);

  Future<void> playWrong() => _playSfxAsset(_wrongAsset);

  /// 로비·수업실에서 숨은 별을 실제로 획득했을 때 재생하는 짧은 효과음.
  Future<void> playStarTap() => _playSfxAsset(_starTapAsset);

  Future<void> _playSfxAsset(String asset) async {
    if (!shouldPlaySfx) return;
    try {
      await _ensureInitialized();
      await _sfx.stop();
      await _sfx.setVolume(_sfxVolume);
      await _sfx.setAsset(asset);
      await _sfx.play();
    } catch (e, st) {
      debugPrint('QuizSoundService._playSfxAsset($asset) failed: $e\n$st');
    }
  }

  /// 페이지가 실제로 바뀌었을 때 재생하는 짧은 넘김 효과음.
  ///
  /// 현재 저장소에는 페이지 전용 음원 asset이 없으므로, 각 플랫폼이
  /// 제공하는 짧은 클릭음을 사용한다. 전용 asset이 추가되면 이 메서드만
  /// 교체하면 모든 페이지 전환 화면에 동일하게 적용된다.
  /// 효과음이 꺼져 있거나 크기가 0이면 재생하지 않는다.
  Future<void> playPageTurn() async {
    if (!shouldPlaySfx) return;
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
