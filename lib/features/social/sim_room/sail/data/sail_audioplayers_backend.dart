/// audioplayers 기반 재생기(프로젝트 pubspec에 이미 `audioplayers`가 있어요).
///
/// - BGM은 플레이어 1개로 반복 재생, 효과음은 종류마다 플레이어 1개를 만들어 겹치지 않게 처리해요.
/// - 오디오 포커스는 `mixWithOthers`라 효과음이 나와도 BGM이 끊기지 않아요.
/// - 에셋이 없거나 플러그인이 없으면 예외가 나는데, [SailSoundController]가 잡아서 무시해요.
library;

import 'package:audioplayers/audioplayers.dart';

import 'sail_sound.dart';

class SailAudioPlayersBackend implements SailAudioBackend {
  AudioPlayer? _bgm;
  final Map<String, AudioPlayer> _sfx = {};

  static final AudioContext _ctx = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();

  /// `assets/audio/..` → AssetSource 는 `assets/` 를 자동으로 붙이므로 앞부분을 떼요.
  static String _src(String asset) => asset.startsWith('assets/') ? asset.substring(7) : asset;

  Future<AudioPlayer> _bgmPlayer() async {
    var p = _bgm;
    if (p == null) {
      p = AudioPlayer();
      _bgm = p;
      await p.setAudioContext(_ctx);
      await p.setReleaseMode(ReleaseMode.loop);
    }
    return p;
  }

  @override
  Future<void> playBgm(String asset, double volume) async {
    final p = await _bgmPlayer();
    final state = p.state;
    if (state == PlayerState.paused) {
      await p.setVolume(volume);
      await p.resume();
      return;
    }
    await p.play(AssetSource(_src(asset)), volume: volume);
  }

  @override
  Future<void> setBgmVolume(double volume) async => _bgm?.setVolume(volume);

  @override
  Future<void> pauseBgm() async => _bgm?.pause();

  @override
  Future<void> resumeBgm() async => _bgm?.resume();

  @override
  Future<void> stopBgm() async => _bgm?.stop();

  @override
  Future<void> playSfx(String asset, double volume) async {
    var p = _sfx[asset];
    if (p == null) {
      p = AudioPlayer();
      _sfx[asset] = p;
      await p.setAudioContext(_ctx);
      await p.setReleaseMode(ReleaseMode.stop);
    }
    await p.stop();
    await p.play(AssetSource(_src(asset)), volume: volume);
  }

  @override
  Future<void> dispose() async {
    await _bgm?.dispose();
    for (final p in _sfx.values) {
      await p.dispose();
    }
    _bgm = null;
    _sfx.clear();
  }
}
