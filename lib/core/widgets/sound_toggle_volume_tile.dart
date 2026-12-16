import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// 사운드 한 항목: 켜기/끄기 스위치와 크기 슬라이더.
///
/// 끄면 슬라이더가 흐려지고 움직이지 않는다. 색은 화면마다 넘겨 받는다.
class SoundToggleVolumeTile extends StatelessWidget {
  const SoundToggleVolumeTile({
    super.key,
    required this.toggleKey,
    required this.sliderKey,
    required this.toggleLabel,
    required this.volumeLabel,
    required this.enabled,
    required this.volume,
    required this.onEnabledChanged,
    required this.onVolumeChanged,
    required this.ink,
    required this.inkSoft,
    required this.activeTrack,
    this.activeSlider,
    this.inactiveTrack,
    this.inactiveThumb,
    this.activeThumbColor = Colors.white,
  });

  final Key toggleKey;
  final Key sliderKey;
  final String toggleLabel;
  final String volumeLabel;
  final bool enabled;
  final double volume;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<double> onVolumeChanged;
  final Color ink;
  final Color inkSoft;
  final Color activeTrack;
  final Color? activeSlider;
  final Color? inactiveTrack;
  final Color? inactiveThumb;
  final Color activeThumbColor;

  @override
  Widget build(BuildContext context) {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    final sliderColor = activeSlider ?? activeTrack;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: toggleKey,
          contentPadding: EdgeInsets.zero,
          title: Text(
            toggleLabel,
            style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            enabled ? '켜짐' : '꺼짐',
            style: TextStyle(color: inkSoft, fontWeight: FontWeight.w700),
          ),
          value: enabled,
          activeThumbColor: activeThumbColor,
          activeTrackColor: activeTrack,
          inactiveThumbColor: inactiveThumb ?? inkSoft,
          inactiveTrackColor: inactiveTrack,
          onChanged: onEnabledChanged,
        ),
        Opacity(
          opacity: enabled ? 1 : 0.42,
          child: Column(
            key: sliderKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                volumeLabel,
                style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Row(
                children: [
                  Icon(Icons.volume_mute_rounded, size: 22, color: inkSoft),
                  Expanded(
                    child: Slider(
                      min: kElemSoundVolumeMin,
                      max: kElemSoundVolumeMax,
                      value: clamped,
                      activeColor: sliderColor,
                      onChanged: enabled ? onVolumeChanged : null,
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '${(clamped * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 어두운 설정 창용 켜기/끄기 + 크기 슬라이더(한 줄 스위치와 아래 슬라이더).
class DarkSoundToggleVolume extends StatelessWidget {
  const DarkSoundToggleVolume({
    super.key,
    required this.toggleKey,
    required this.sliderKey,
    required this.enabledLabel,
    required this.disabledLabel,
    required this.volumeLabel,
    required this.enabled,
    required this.volume,
    required this.onEnabledChanged,
    required this.onVolumeChanged,
    required this.valueStyle,
  });

  final Key toggleKey;
  final Key sliderKey;
  final String enabledLabel;
  final String disabledLabel;
  final String volumeLabel;
  final bool enabled;
  final double volume;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<double> onVolumeChanged;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    const accent = Color(0xFF7CB342);
    const soft = Color(0xFFD7E3C4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                enabled ? enabledLabel : disabledLabel,
                style: valueStyle,
              ),
            ),
            Switch.adaptive(
              key: toggleKey,
              value: enabled,
              activeTrackColor: accent,
              onChanged: onEnabledChanged,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Opacity(
          opacity: enabled ? 1 : 0.42,
          child: Row(
            key: sliderKey,
            children: [
              const Icon(Icons.volume_mute_rounded, size: 18, color: soft),
              Expanded(
                child: Slider(
                  min: kElemSoundVolumeMin,
                  max: kElemSoundVolumeMax,
                  value: clamped,
                  activeColor: accent,
                  onChanged: enabled ? onVolumeChanged : null,
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  '${(clamped * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: valueStyle.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            volumeLabel,
            style: valueStyle.copyWith(fontSize: 12, color: soft),
          ),
        ),
      ],
    );
  }
}
