import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';

/// 타일게임(블록게임·땅따먹기) 구역 안에서 전용 배경음을 틀어 두는 보이지 않는 조각.
///
/// 화면마다 따로 켜고 끄면 화면을 바꿔 끼울 때(대전 → 결과 등) 곡이 끊기거나
/// 앱 기본 배경음이 잠깐 끼어든다. 그래서 [LoungeBlockBgmKeeper]가 떠 있는
/// 구역 수를 세고, 첫 구역이 열릴 때 전용 곡을 시작하고 마지막 구역이 닫힐 때만
/// 앱 기본 배경음으로 되돌린다.
///
/// 붙는 곳: 블록게임 허브·혼자하기 메뉴·대전 로비([LoungeOrbChip] 안),
/// 혼자하기 게임 화면, 대전 화면·대전 로비([PvpSoundToggles] 안),
/// 대전 결과·토너먼트·타일 강화 화면.
class LoungeBlockBgmScope extends ConsumerStatefulWidget {
  const LoungeBlockBgmScope({super.key, this.child});

  final Widget? child;

  @override
  ConsumerState<LoungeBlockBgmScope> createState() => _LoungeBlockBgmScopeState();
}

class _LoungeBlockBgmScopeState extends ConsumerState<LoungeBlockBgmScope> {
  ProviderContainer? _container;
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entered) return;
    _entered = true;
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      _container = container;
      LoungeBlockBgmKeeper.enter(container);
    } catch (e) {
      debugPrint('LoungeBlockBgmScope enter skipped: $e');
    }
  }

  @override
  void dispose() {
    final container = _container;
    if (_entered && container != null) {
      LoungeBlockBgmKeeper.leave(container);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_container != null) {
      ref.listen<bool>(backgroundMusicEnabledProvider, (_, _) {
        LoungeBlockBgmKeeper.syncIfActive(_container!);
      });
      ref.listen<double>(backgroundMusicVolumeProvider, (_, _) {
        LoungeBlockBgmKeeper.syncIfActive(_container!);
      });
    }
    return widget.child ?? const SizedBox.shrink();
  }
}

/// 타일게임 구역 수를 세어 전용 배경음을 켜고 끄는 곳.
abstract final class LoungeBlockBgmKeeper {
  static int _holders = 0;
  static Future<void> _chain = Future<void>.value();

  /// 지금 타일게임 구역 안에 있는지.
  static bool get active => _holders > 0;

  @visibleForTesting
  static int get holders => _holders;

  static void enter(ProviderContainer container) {
    _holders++;
    _enqueue(() => _applyTile(container));
  }

  static void leave(ProviderContainer container) {
    if (_holders > 0) _holders--;
    if (_holders == 0) {
      _enqueue(() => _restoreApp(container));
    }
  }

  /// 설정(켜기/끄기·크기)이 바뀌었을 때 구역 안이면 다시 맞춘다.
  static void syncIfActive(ProviderContainer container) {
    if (_holders > 0) _enqueue(() => _applyTile(container));
  }

  static void _enqueue(Future<void> Function() op) {
    _chain = _chain.then((_) => op()).catchError((Object e) {
      debugPrint('LoungeBlockBgmKeeper skipped: $e');
    });
  }

  /// 테스트 실행 중인지(flutter test는 FLUTTER_TEST 환경 변수를 넣는다).
  /// 테스트에서는 just_audio 플랫폼 구현이 없어 실제 재생기를 건드리지 않는다.
  static bool get _isFlutterTest {
    if (kIsWeb) return false;
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  static Future<void> _applyTile(ProviderContainer c) async {
    if (_holders == 0 || _isFlutterTest) return;
    final sound = c.read(quizSoundServiceProvider);
    final volume = LoungeBlockBgm.playbackVolume(
      c.read(backgroundMusicVolumeProvider),
    );
    await sound.setBackgroundVolume(volume);
    if (c.read(backgroundMusicEnabledProvider)) {
      await sound.startBackground(asset: LoungeBlockBgm.asset);
    } else {
      await sound.stopBackground();
    }
  }

  static Future<void> _restoreApp(ProviderContainer c) async {
    if (_holders > 0 || _isFlutterTest) return;
    final sound = c.read(quizSoundServiceProvider);
    await sound.setBackgroundVolume(c.read(backgroundMusicVolumeProvider));
    if (c.read(backgroundMusicEnabledProvider)) {
      await sound.startBackground();
    } else {
      await sound.stopBackground();
    }
  }

  @visibleForTesting
  static void resetForTest() {
    _holders = 0;
  }
}
