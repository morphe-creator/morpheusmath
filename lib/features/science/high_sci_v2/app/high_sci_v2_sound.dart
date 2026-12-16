/// 고등 선택과학 v2 소리: 읽어주기(TTS) 없음. 상단 BGM · 효과음 토글([SoundToggles])을 앱 설정과 잇고,
/// 문제 보기를 고르면 앱 공용 정답음 · 오답음([QuizSoundService])을 낸다(효과음이 꺼져 있으면 서비스가 무시).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

import '../template/shell_tools.dart';

abstract final class HighSciV2Sound {
  /// 홈 화면이 열릴 때: 앱 설정 값을 토글에 반영하고, 누르면 앱 설정에 저장한다.
  static void attach(WidgetRef ref) {
    try {
      SoundPrefs.bgm.value = ref.read(backgroundMusicEnabledProvider);
      SoundPrefs.sfx.value = ref.read(soundEffectsEnabledProvider);
    } catch (_) {
      // 설정 저장소가 없는 시험 화면: 토글은 화면 안 상태만 바뀐다.
    }
    SoundPrefs.onBgm = (on) => unawaited(_safe(() => applyBackgroundMusicEnabled(ref, on)));
    SoundPrefs.onSfx = (on) => unawaited(_safe(() => applySoundEffectsEnabled(ref, on)));
  }

  /// 홈 화면을 닫을 때.
  static void detach() {
    SoundPrefs.onBgm = null;
    SoundPrefs.onSfx = null;
  }

  /// 보기를 골랐을 때 정답음 · 오답음.
  static void answer(WidgetRef ref, bool correct) {
    try {
      if (!SoundPrefs.sfx.value) return;
      final s = ref.read(quizSoundServiceProvider);
      unawaited(_safe(() => correct ? s.playCorrect() : s.playWrong()));
    } catch (_) {}
  }

  static Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {}
  }
}
