/// 휴게실 블록깨기 효과음.
///
/// - 효과음 파일은 `assets/audio/lounge_block/`(ColorBurst 순수 SFX에서 필요한 것만 복사,
///   캐릭터 음성 없음)과 기존 `assets/sound/blink-93025.mp3`를 쓴다.
/// - 설정의 효과음 on/off·크기([soundEffectsEnabledProvider], [soundEffectsVolumeProvider])를 따른다.
/// - `flutter test`(FLUTTER_TEST)·웹 미지원 환경에서는 아무 소리도 내지 않는다(no-op).
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

/// 블록깨기 전용 배경음(게임 화면에서만 루프).
abstract final class LoungeBlockBgm {
  static const asset = 'assets/audio/lounge_block/bgm.mp3';

  /// 타일게임 배경음은 효과음·플레이를 가리지 않게 설정의 배경음 크기보다 은은하게 튼다.
  /// 설정값의 [volumeScale]배, 최대 [volumeCap](앱 배경음 기본 크기 0.35).
  static const volumeScale = 0.8;
  static const volumeCap = 0.35;

  /// 설정 배경음 크기([setting], 기본 0.35)에 맞춘 실제 재생 크기. 기본 설정이면 0.28.
  static double playbackVolume(double setting) {
    final v = setting * volumeScale;
    return (v < volumeCap ? v : volumeCap).clamp(0.0, 1.0);
  }
}

/// 블록깨기에서 나는 소리 종류.
enum LoungeBlockSound {
  skillRed('skill_red.mp3', 0.9),
  skillBlue('skill_blue.mp3', 0.9),
  skillYellow('skill_yellow.mp3', 0.9),
  skillGreen('skill_green.mp3', 0.85),
  skillPink('skill_pink.mp3', 0.9),
  skillOrange('skill_orange.mp3', 0.75),
  skillBlackHole('skill_black.mp3', 0.9),
  skillWhiteHole('skill_white.mp3', 0.9),
  impactRed('tile_red.mp3', 0.9),
  impactBlue('tile_blue.mp3', 0.9),
  impactYellow('tile_yellow.mp3', 0.9),
  impactGreen('tile_green.mp3', 0.8),
  impactPink('tile_pink.mp3', 0.9),
  impactOrange('tile_orange.mp3', 0.5),
  impactBlackHole('tile_black.mp3', 0.9),
  impactWhiteHole('tile_white.mp3', 0.9),
  combo2('combo2.mp3', 0.8),
  combo3('combo3.mp3', 0.8),
  combo4('combo4.mp3', 0.8),
  combo5('combo5.mp3', 0.8),
  combo6('combo6.mp3', 0.8),
  combo7('combo7.mp3', 0.8),
  combo8('combo8.mp3', 0.8),
  steelCrack('steel_crack.mp3', 0.75),
  steelBreak('steel_break.mp3', 0.8),
  rockBreak('rock_break.mp3', 0.6),
  obstacleLand('obstacle_land.mp3', 0.45),
  steelGlint('blink-93025.mp3', 0.55, folder: 'assets/sound/');

  const LoungeBlockSound(this.file, this.volume, {this.folder = 'assets/audio/lounge_block/'});

  final String file;
  final double volume;
  final String folder;

  String get asset => '$folder$file';

  /// 스킬 발동음.
  static LoungeBlockSound castOf(LoungeSkillKind k) => switch (k) {
        LoungeSkillKind.red => skillRed,
        LoungeSkillKind.blue => skillBlue,
        LoungeSkillKind.yellow => skillYellow,
        LoungeSkillKind.green => skillGreen,
        LoungeSkillKind.pink => skillPink,
        LoungeSkillKind.orange => skillOrange,
        LoungeSkillKind.blackHole => skillBlackHole,
        LoungeSkillKind.whiteHole => skillWhiteHole,
      };

  /// 스킬이 보드에 꽂히는 순간의 파괴음.
  static LoungeBlockSound impactOf(LoungeSkillKind k) => switch (k) {
        LoungeSkillKind.red => impactRed,
        LoungeSkillKind.blue => impactBlue,
        LoungeSkillKind.yellow => impactYellow,
        LoungeSkillKind.green => impactGreen,
        LoungeSkillKind.pink => impactPink,
        LoungeSkillKind.orange => impactOrange,
        LoungeSkillKind.blackHole => impactBlackHole,
        LoungeSkillKind.whiteHole => impactWhiteHole,
      };

  /// 색 블록(1 다홍·2 노랑·3 초록·4 파랑·5 보라)이 깨질 때.
  static LoungeBlockSound breakOfColor(int code) => switch (code) {
        1 => impactRed,
        2 => impactYellow,
        3 => impactGreen,
        4 => impactBlue,
        _ => impactPink,
      };

  /// 연쇄 콤보음(2~8, 그 이상은 8).
  static LoungeBlockSound? comboOf(int combo) {
    if (combo < 2) return null;
    const list = [combo2, combo3, combo4, combo5, combo6, combo7, combo8];
    return list[(combo - 2).clamp(0, list.length - 1)];
  }
}

/// 연쇄 파괴 단계마다 낼 소리와 지연(ms). 연출 지연(단계당 180ms)과 맞춘다.
List<(LoungeBlockSound, int)> loungeStepSounds(List<LoungeBlockClearStep> steps, {int startIndex = 0}) {
  final out = <(LoungeBlockSound, int)>[];
  for (var i = 0; i < steps.length; i++) {
    final s = steps[i];
    final ms = (i + startIndex) * 180;
    final color = s.colors.firstWhere(LoungeBlockCell.isColor, orElse: () => 0);
    if (color != 0) out.add((LoungeBlockSound.breakOfColor(color), ms));
    final combo = LoungeBlockSound.comboOf(s.combo);
    if (combo != null) out.add((combo, ms + 60));
    if (s.brokeSteel) {
      out.add((LoungeBlockSound.steelBreak, ms + 40));
    } else if (s.cracked.isNotEmpty) {
      out.add((LoungeBlockSound.steelCrack, ms + 40));
    }
    if (s.colors.contains(LoungeBlockCell.stone)) out.add((LoungeBlockSound.rockBreak, ms + 30));
  }
  return out;
}

/// 효과음 재생기. 테스트에서는 [LoungeBlockSilentSfx]나 기록용 구현으로 바꿔 끼운다.
abstract class LoungeBlockSfx {
  void play(LoungeBlockSound sound, {Duration delay = Duration.zero, double gain = 1.0});
  void dispose() {}
}

/// 아무 소리도 내지 않는다(테스트·미지원 플랫폼).
class LoungeBlockSilentSfx implements LoungeBlockSfx {
  const LoungeBlockSilentSfx();
  @override
  void play(LoungeBlockSound sound, {Duration delay = Duration.zero, double gain = 1.0}) {}
  @override
  void dispose() {}
}

/// just_audio 플레이어 몇 개를 돌려 쓰며 겹쳐 재생한다. 같은 소리는 짧은 간격 안에 한 번만.
class LoungeBlockAudioSfx implements LoungeBlockSfx {
  LoungeBlockAudioSfx({int voices = 5}) : _voices = voices;

  final int _voices;
  final List<AudioPlayer> _players = [];
  final Map<LoungeBlockSound, DateTime> _last = {};
  final List<Timer> _timers = [];
  int _next = 0;
  bool _disposed = false;

  static const _minGap = Duration(milliseconds: 70);

  @override
  void play(LoungeBlockSound sound, {Duration delay = Duration.zero, double gain = 1.0}) {
    if (_disposed) return;
    if (gain <= 0) return;
    if (delay > Duration.zero) {
      late final Timer t;
      t = Timer(delay, () {
        _timers.remove(t);
        _playNow(sound, gain);
      });
      _timers.add(t);
      return;
    }
    _playNow(sound, gain);
  }

  void _playNow(LoungeBlockSound sound, double gain) {
    if (_disposed) return;
    final now = DateTime.now();
    final last = _last[sound];
    if (last != null && now.difference(last) < _minGap) return;
    _last[sound] = now;
    unawaited(_start(sound, gain));
  }

  Future<void> _start(LoungeBlockSound sound, double gain) async {
    try {
      if (_players.length < _voices) _players.add(AudioPlayer());
      final player = _players[_next % _players.length];
      _next++;
      await player.stop();
      await player.setVolume((sound.volume * gain).clamp(0.0, 1.0));
      await player.setAsset(sound.asset);
      await player.play();
    } catch (e) {
      debugPrint('LoungeBlockAudioSfx: ${sound.asset} failed: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    for (final p in _players) {
      unawaited(p.dispose().catchError((Object _) {}));
    }
    _players.clear();
  }
}

/// 테스트 실행 중인지(flutter test는 FLUTTER_TEST 환경 변수를 넣는다).
bool get _isFlutterTest {
  if (kIsWeb) return false;
  try {
    return Platform.environment.containsKey('FLUTTER_TEST');
  } catch (_) {
    return false;
  }
}

/// 블록깨기 효과음 재생기. 테스트에서는 무음.
final loungeBlockSfxProvider = Provider<LoungeBlockSfx>((ref) {
  if (_isFlutterTest) return const LoungeBlockSilentSfx();
  final sfx = LoungeBlockAudioSfx();
  ref.onDispose(sfx.dispose);
  return sfx;
});

/// 설정의 효과음 on/off를 지켜 재생한다. ProviderScope가 없거나 실패해도 게임은 계속된다.
void playLoungeBlockSound(WidgetRef ref, LoungeBlockSound sound, {Duration delay = Duration.zero}) {
  try {
    if (!ref.read(soundEffectsEnabledProvider)) return;
    final gain = ref.read(soundEffectsVolumeProvider);
    if (gain <= 0) return;
    ref.read(loungeBlockSfxProvider).play(sound, delay: delay, gain: gain);
  } catch (e) {
    debugPrint('playLoungeBlockSound skipped: $e');
  }
}
