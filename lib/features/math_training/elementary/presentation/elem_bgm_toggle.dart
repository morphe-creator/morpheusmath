/// 초등·중등 학습소 상단의 배경음 켜기/끄기 단추.
///
/// 설정 창의 [backgroundMusicEnabledProvider]와 같은 값을 쓰고, 켜고 끌 때
/// [QuizSoundService]로 실제 배경음만 맞춘다. 효과음([soundEffectsEnabledProvider])은
/// 건드리지 않는다. 값은 SharedPreferences에 저장되므로 화면을 나가도, 앱을
/// 다시 켜도 유지되고, 설정 창과도 서로 맞게 움직인다.
///
/// 테스트처럼 설정 저장소가 준비되지 않은 자리에서는 단추를 그리지 않는다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 뒤로가기·읽어주기와 같은 줄에 두는 배경음 토글.
class ElemBgmToggleButton extends StatelessWidget {
  const ElemBgmToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_hasSettings(context)) return const SizedBox.shrink();
    return const _ElemBgmToggleButton();
  }

  /// 설정 저장소가 연결된 자리에서만 그린다.
  static bool _hasSettings(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      container.read(sharedPreferencesProvider);
      return true;
    } catch (_) {
      return false;
    }
  }
}

class _ElemBgmToggleButton extends ConsumerWidget {
  const _ElemBgmToggleButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(backgroundMusicEnabledProvider);
    return Tooltip(
      message: enabled ? '배경음 끄기' : '배경음 켜기',
      child: TextButton.icon(
        key: const ValueKey('elem-bgm-toggle'),
        style: TextButton.styleFrom(
          foregroundColor: enabled ? EyChrome.seal : EyChrome.inkSoft,
          backgroundColor: enabled ? EyChrome.choiceSelected : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: enabled ? EyChrome.seal : EyChrome.line),
          ),
        ),
        onPressed: () => unawaited(_toggle(ref)),
        icon: Icon(
          enabled ? Icons.music_note_rounded : Icons.music_off_rounded,
          size: 20,
        ),
        label: Text(
          enabled ? '배경음 켬' : '배경음 끔',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Future<void> _toggle(WidgetRef ref) async {
    final next = !ref.read(backgroundMusicEnabledProvider);
    await ref.read(backgroundMusicEnabledProvider.notifier).setEnabled(next);
    try {
      final sound = ref.read(quizSoundServiceProvider);
      if (next) {
        await sound.startBackground();
      } else {
        await sound.stopBackground();
      }
    } catch (_) {
      // 테스트나 음원 준비 실패와 관계없이, 설정 값은 이미 저장돼 있다.
    }
  }
}
