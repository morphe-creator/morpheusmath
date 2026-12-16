/// 소리 설정 UI: 배경음악 켜기/끄기 + 음량, 효과음 켜기/끄기 + 음량.
/// 선술집 패널과 위쪽 HUD의 소리 팝업이 같은 위젯을 써요.
library;

import 'package:flutter/material.dart';

import '../data/sail_sound.dart';
import 'sail_dialogs.dart';
import 'sail_theme.dart';

class SailSoundControls extends StatelessWidget {
  const SailSoundControls({super.key, required this.sound});
  final SailSoundController sound;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sound,
      builder: (context, _) {
        final s = sound.settings;
        Widget row({
          required String title,
          required String keyPrefix,
          required bool on,
          required double volume,
          required ValueChanged<bool> onToggle,
          required ValueChanged<double> onVolume,
          Widget? trailing,
        }) =>
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SwitchListTile(
                key: ValueKey('$keyPrefix-switch'),
                contentPadding: EdgeInsets.zero,
                activeThumbColor: SailColors.holo,
                activeTrackColor: SailColors.holoDim,
                dense: true,
                title: Text(title, style: kSailBody.copyWith(fontWeight: FontWeight.w800)),
                value: on,
                onChanged: onToggle,
              ),
              Row(children: [
                const Icon(Icons.volume_down_rounded, size: 18, color: SailColors.textDim),
                Expanded(
                  child: Slider(
                    key: ValueKey('$keyPrefix-volume'),
                    value: volume,
                    onChanged: on ? onVolume : null,
                    activeColor: SailColors.holo,
                  ),
                ),
                const Icon(Icons.volume_up_rounded, size: 18, color: SailColors.textDim),
                SizedBox(
                  width: 44,
                  child: Text('${(volume * 100).round()}%', textAlign: TextAlign.right, style: kSailBody.copyWith(fontSize: 12.5)),
                ),
              ]),
              ?trailing,
            ]);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          row(
            title: '배경음악',
            keyPrefix: 'sail-bgm',
            on: s.bgmOn,
            volume: s.bgmVolume,
            onToggle: sound.setBgmOn,
            onVolume: sound.setBgmVolume,
          ),
          const Divider(color: SailColors.holoDim, height: 10),
          row(
            title: '효과음',
            keyPrefix: 'sail-sfx',
            on: s.sfxOn,
            volume: s.sfxVolume,
            onToggle: sound.setSfxOn,
            onVolume: sound.setSfxVolume,
            trailing: Align(
              alignment: Alignment.centerLeft,
              child: SailHoloButton(
                key: const ValueKey('sail-sfx-test'),
                dense: true,
                icon: Icons.volume_up_rounded,
                label: '효과음 들어 보기',
                onPressed: s.sfxOn ? () => sound.play(SailSfx.coin) : null,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text('처음 값은 앱의 배경음악·효과음 설정을 따라요. 이 게임 안에서 따로 바꿀 수도 있어요.', style: kSailDim),
        ]);
      },
    );
  }
}

Future<void> showSailSoundDialog(BuildContext context, SailSoundController sound) =>
    showSailDialog<void>(
      context,
      builder: (_) => SailDialogFrame(
        keyName: 'sail-sound-dialog',
        title: '소리 설정',
        icon: Icons.music_note_rounded,
        maxWidth: 440,
        children: [SailSoundControls(sound: sound)],
      ),
    );
