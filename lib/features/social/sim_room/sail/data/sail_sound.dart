/// 「대항해 모페 거상」 소리: 배경음(BGM) 1곡 + 효과음(SFX) 7종 슬롯.
///
/// - 파일 이름이 고정이라 같은 이름으로 덮어쓰기만 하면 바로 바뀌어요(코드 수정 없음).
///     BGM: assets/audio/social_sim/sail_bgm.mp3
///     SFX: assets/audio/social_sim/sfx_{tap,depart,coin,haggle_ok,haggle_fail,arrive,alert}.mp3
/// - 플러그인·파일이 없거나(테스트 환경 포함) 재생이 실패하면 조용히 no-op으로 넘어가요.
/// - 설정은 SharedPreferences(`social_sim_sail_v1:snd_*`)에 저장해요. 처음 값은 앱 공용 설정
///   (`StorageKeys.backgroundMusicEnabled/Volume`, `soundEffectsEnabled/Volume`)을 따라가요.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sail_types.dart';

const String kSailAudioDir = 'assets/audio/social_sim';
const String kSailBgmAsset = '$kSailAudioDir/sail_bgm.mp3';

/// 효과음 슬롯.
enum SailSfx {
  /// 주요 버튼·메뉴 클릭
  tap('sfx_tap.mp3'),

  /// 출항 실행
  depart('sfx_depart.mp3'),

  /// 화물 매매·도착 정산
  coin('sfx_coin.mp3'),

  /// 흥정 성공
  haggleOk('sfx_haggle_ok.mp3'),

  /// 흥정 거절
  haggleFail('sfx_haggle_fail.mp3'),

  /// 선박 도착
  arrive('sfx_arrive.mp3'),

  /// 해적·산적·폭풍 등 위험 발생
  alert('sfx_alert.mp3');

  const SailSfx(this.fileName);
  final String fileName;
  String get asset => '$kSailAudioDir/$fileName';
}

/// 실제 재생기 자리. 기본 구현은 audioplayers(`sail_audioplayers_backend.dart`), 없으면 [SailNoopAudioBackend].
abstract class SailAudioBackend {
  /// 에셋 경로는 `assets/...` 전체 경로예요.
  Future<void> playBgm(String asset, double volume);
  Future<void> setBgmVolume(double volume);
  Future<void> pauseBgm();
  Future<void> resumeBgm();
  Future<void> stopBgm();
  Future<void> playSfx(String asset, double volume);
  Future<void> dispose();
}

/// 아무것도 하지 않아요(테스트·플러그인 없는 환경).
class SailNoopAudioBackend implements SailAudioBackend {
  const SailNoopAudioBackend();
  @override
  Future<void> playBgm(String asset, double volume) async {}
  @override
  Future<void> setBgmVolume(double volume) async {}
  @override
  Future<void> pauseBgm() async {}
  @override
  Future<void> resumeBgm() async {}
  @override
  Future<void> stopBgm() async {}
  @override
  Future<void> playSfx(String asset, double volume) async {}
  @override
  Future<void> dispose() async {}
}

class SailSoundSettings {
  const SailSoundSettings({this.bgmOn = true, this.bgmVolume = 0.5, this.sfxOn = true, this.sfxVolume = 0.8});
  final bool bgmOn;
  final double bgmVolume;
  final bool sfxOn;
  final double sfxVolume;

  SailSoundSettings copyWith({bool? bgmOn, double? bgmVolume, bool? sfxOn, double? sfxVolume}) => SailSoundSettings(
        bgmOn: bgmOn ?? this.bgmOn,
        bgmVolume: bgmVolume ?? this.bgmVolume,
        sfxOn: sfxOn ?? this.sfxOn,
        sfxVolume: sfxVolume ?? this.sfxVolume,
      );

  static const String kBgmOn = '${kSailKeyPrefix}snd_bgm_on';
  static const String kBgmVol = '${kSailKeyPrefix}snd_bgm_vol';
  static const String kSfxOn = '${kSailKeyPrefix}snd_sfx_on';
  static const String kSfxVol = '${kSailKeyPrefix}snd_sfx_vol';

  /// 저장값이 없으면 앱 공용 소리 설정을 처음 값으로 써요.
  static SailSoundSettings load(SharedPreferences? prefs) {
    if (prefs == null) return const SailSoundSettings();
    double clamp(double v) => v.clamp(0.0, 1.0);
    final appBgmOn = prefs.getBool(StorageKeys.backgroundMusicEnabled) ?? true;
    final appBgmVol = prefs.getDouble(StorageKeys.backgroundMusicVolume);
    final appSfxOn = prefs.getBool(StorageKeys.soundEffectsEnabled) ?? true;
    final appSfxVol = prefs.getDouble(StorageKeys.soundEffectsVolume);
    return SailSoundSettings(
      bgmOn: prefs.getBool(kBgmOn) ?? appBgmOn,
      bgmVolume: clamp(prefs.getDouble(kBgmVol) ?? appBgmVol ?? 0.5),
      sfxOn: prefs.getBool(kSfxOn) ?? appSfxOn,
      sfxVolume: clamp(prefs.getDouble(kSfxVol) ?? appSfxVol ?? 0.8),
    );
  }
}

/// 소리 컨트롤러: 설정 저장 + BGM 시작/정지 + SFX 재생. 모든 재생 호출은 실패해도 앱에 영향이 없어요.
class SailSoundController extends ChangeNotifier {
  SailSoundController({SailAudioBackend? backend, SharedPreferences? prefs, this.onGameBgmStart, this.onGameBgmStop})
      : backend = backend ?? const SailNoopAudioBackend(),
        _prefs = prefs,
        settings = SailSoundSettings.load(prefs);

  final SailAudioBackend backend;

  /// (선택) 게임 BGM이 시작/멈출 때 불러 줘요. 앱 전체 배경음(QuizSoundService 등)을 잠시 멈췄다 켜는 데 쓰세요.
  /// 예: `onGameBgmStart: () => ref.read(quizSoundServiceProvider).pauseBackground()`,
  ///     `onGameBgmStop: () => ref.read(quizSoundServiceProvider).resumeBackground()`. 실패해도 게임엔 영향 없어요.
  final FutureOr<void> Function()? onGameBgmStart;
  final FutureOr<void> Function()? onGameBgmStop;
  final SharedPreferences? _prefs;
  SailSoundSettings settings;

  /// 게임 화면에 들어와 있는지(BGM을 틀어도 되는 상태).
  bool entered = false;
  bool _foreground = true;
  bool _bgmPlaying = false;

  /// 테스트·디버그용 기록(최근 재생한 효과음).
  final List<SailSfx> played = [];

  /// BGM이 실제로 재생 중인지(백엔드 호출 기준).
  bool get bgmPlaying => _bgmPlaying;

  Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      // 플러그인·파일 없음 등: 소리만 포기하고 게임은 계속해요.
      if (kDebugMode) debugPrint('SailSound: $e');
    }
  }

  // ── 진입/종료/생명주기 ──

  Future<void> enter() async {
    entered = true;
    await _syncBgm();
  }

  Future<void> exit() async {
    entered = false;
    await _syncBgm();
  }

  /// 앱이 백그라운드로 가면 BGM을 멈추고, 돌아오면 이어서 틀어요.
  Future<void> setForeground(bool fg) async {
    _foreground = fg;
    await _syncBgm();
  }

  Future<void> _syncBgm() async {
    final want = entered && _foreground && settings.bgmOn;
    if (want && !_bgmPlaying) {
      _bgmPlaying = true;
      await _safe(() async => await onGameBgmStart?.call());
      await _safe(() => backend.playBgm(kSailBgmAsset, settings.bgmVolume));
    } else if (!want && _bgmPlaying) {
      _bgmPlaying = false;
      await _safe(() => entered ? backend.pauseBgm() : backend.stopBgm());
      await _safe(() async => await onGameBgmStop?.call());
    }
    notifyListeners();
  }

  // ── 설정 ──

  Future<void> setBgmOn(bool on) async {
    settings = settings.copyWith(bgmOn: on);
    await _prefs?.setBool(SailSoundSettings.kBgmOn, on);
    await _syncBgm();
  }

  Future<void> setBgmVolume(double v) async {
    settings = settings.copyWith(bgmVolume: v.clamp(0.0, 1.0));
    await _prefs?.setDouble(SailSoundSettings.kBgmVol, settings.bgmVolume);
    if (_bgmPlaying) await _safe(() => backend.setBgmVolume(settings.bgmVolume));
    notifyListeners();
  }

  Future<void> setSfxOn(bool on) async {
    settings = settings.copyWith(sfxOn: on);
    await _prefs?.setBool(SailSoundSettings.kSfxOn, on);
    notifyListeners();
  }

  Future<void> setSfxVolume(double v) async {
    settings = settings.copyWith(sfxVolume: v.clamp(0.0, 1.0));
    await _prefs?.setDouble(SailSoundSettings.kSfxVol, settings.sfxVolume);
    notifyListeners();
  }

  // ── 효과음 ──

  /// 효과음을 재생해요(꺼져 있으면 아무 일도 없어요). 기다릴 필요 없어요.
  void play(SailSfx sfx) {
    if (!settings.sfxOn || settings.sfxVolume <= 0) return;
    played.add(sfx);
    if (played.length > 40) played.removeAt(0);
    _safe(() => backend.playSfx(sfx.asset, settings.sfxVolume));
  }

  @override
  void dispose() {
    entered = false;
    _bgmPlaying = false;
    _safe(() async {
      await backend.stopBgm();
      await backend.dispose();
    });
    super.dispose();
  }
}
