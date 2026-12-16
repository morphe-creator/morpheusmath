// 고등 사회 v2 상단 소리 토글 (2026-12-04, 고등 선택과학 v2 shell_tools 의 SoundToggles 와 같은 모양 · 긴 과목 제목이 줄바꿈되지 않게 조금 작게).
// 신규 중·고등 과목은 읽어주기(TTS) 없이 배경음악(BGM) · 효과음(SFX)만 따로 켜고 끈다.
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';

/// BGM · 효과음 설정. 앱에서는 고등 사회학습소 홈이 앱 설정(배경음 · 효과음)과 연결한다
/// (`app/high_social_v2_sound.dart` — 값을 앱 설정에서 읽어 오고, 누르면 [onBgm] · [onSfx] 로 저장 · 재생 반영).
class SocSoundPrefs {
  static final bgm = ValueNotifier<bool>(true);
  static final sfx = ValueNotifier<bool>(true);

  /// 토글을 눌렀을 때 앱 설정에 반영(없으면 화면 안 상태만 바뀐다)
  static ValueChanged<bool>? onBgm;
  static ValueChanged<bool>? onSfx;
}

class SocSoundToggles extends StatelessWidget {
  const SocSoundToggles({super.key});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        _toggle(const ValueKey('hsv2BgmToggle'), SocSoundPrefs.bgm, Icons.music_note_rounded, Icons.music_off_rounded),
        SizedBox(width: u(4)),
        _toggle(const ValueKey('hsv2SfxToggle'), SocSoundPrefs.sfx, Icons.graphic_eq_rounded, Icons.volume_off_rounded),
      ]);

  Widget _toggle(Key key, ValueNotifier<bool> v, IconData on, IconData off) => ValueListenableBuilder<bool>(
        valueListenable: v,
        builder: (c, isOn, _) => GestureDetector(
          key: key,
          onTap: () {
            v.value = !v.value;
            (identical(v, SocSoundPrefs.bgm) ? SocSoundPrefs.onBgm : SocSoundPrefs.onSfx)?.call(v.value);
          },
          child: Container(
            width: u(32),
            height: u(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOn ? accentOf(c).withValues(alpha: .12) : const Color(0xFFF1EFF0),
              border: Border.all(color: isOn ? accentOf(c) : const Color(0xFFD9CFCF), width: 2),
            ),
            child: Icon(isOn ? on : off, size: u(18), color: isOn ? accentOf(c) : kGrey),
          ),
        ),
      );
}
