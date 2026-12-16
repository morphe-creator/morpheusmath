/// 공용 학습 템플릿 상단의 설정(⚙️) 단추와 설정 창.
///
/// 한 창에서 아래를 모두 조절한다.
/// - 글씨 크기: 저학년은 「본문」 한 칸, 고학년·중고등은 왼쪽·오른쪽을 따로.
///   한계(85%·160%)에 닿으면 단추가 흐려지고 눌리지 않는다.
/// - 음향: 읽어주기 켜기/끄기, 호롱이·해설 목소리 크기,
///   배경음 켜기/끄기·크기, 효과음 켜기/끄기·크기.
///   기존 앱 설정 저장소([elemReadAloudEnabledProvider] 등)를 그대로 쓰므로
///   수학 학습소 「사운드 설정」과 값이 같이 움직인다.
///
/// 설정 저장소가 연결되지 않은 자리(일부 시험)에서는 음향 칸을 숨긴다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/sound_toggle_volume_tile.dart';
import 'package:morpheusmath/core/widgets/study_template/study_colors.dart';
import 'package:morpheusmath/core/widgets/study_template/study_density.dart';
import 'package:morpheusmath/core/widgets/study_template/study_text_scale.dart';

/// 뒤로가기·제목 줄 오른쪽 끝의 설정 단추.
class StudySettingsButton extends StatelessWidget {
  const StudySettingsButton({super.key, this.showTextScale = true, this.showSound = true});

  final bool showTextScale;
  final bool showSound;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '설정 (글씨 크기 · 음향)',
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: StudyColors.inkSoft, width: 1.5)),
        child: InkWell(
          key: const ValueKey('study-settings'),
          customBorder: const CircleBorder(),
          onTap: () => unawaited(
            showStudySettings(context, showTextScale: showTextScale, showSound: showSound),
          ),
          child: const SizedBox(
            width: 46,
            height: 46,
            child: Icon(Icons.settings_rounded, size: 26, color: StudyColors.ink),
          ),
        ),
      ),
    );
  }
}

/// 설정 창(바텀시트)을 연다. [context]는 [StudyScope] 아래여야 글씨 크기 칸이 보인다.
Future<void> showStudySettings(
  BuildContext context, {
  bool showTextScale = true,
  bool showSound = true,
}) {
  final scope = StudyScope.maybeOf(context);
  final sound = showSound && studySoundSettingsAvailable(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: StudyColors.sheet,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    constraints: BoxConstraints(
      maxWidth: 560,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder: (sheetContext) => StudySettingsSheet(
      model: showTextScale ? scope?.model : null,
      layout: scope?.layout ?? StudyTemplateLayout.lowerGrades,
      showSound: sound,
    ),
  );
}

/// 설정 저장소가 연결돼 있어 음향 칸을 그릴 수 있는가.
bool studySoundSettingsAvailable(BuildContext context) {
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    container.read(sharedPreferencesProvider);
    return true;
  } catch (_) {
    return false;
  }
}

/// 설정 창 내용.
class StudySettingsSheet extends StatelessWidget {
  const StudySettingsSheet({
    super.key,
    required this.model,
    required this.layout,
    required this.showSound,
  });

  /// 없으면 글씨 크기 칸을 숨긴다.
  final StudyTextScaleModel? model;
  final StudyTemplateLayout layout;
  final bool showSound;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const ValueKey('study-settings-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(color: StudyColors.line, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.settings_rounded, color: StudyColors.ink, size: 26),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '설정',
                    style: TextStyle(color: StudyColors.ink, fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  key: const ValueKey('study-settings-close'),
                  tooltip: '닫기',
                  color: StudyColors.ink,
                  iconSize: 28,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (model != null) ...[
              const _SectionTitle(icon: Icons.format_size_rounded, label: '글씨 크기'),
              ListenableBuilder(
                listenable: model!,
                builder: (context, _) => _TextScaleSection(model: model!, layout: layout),
              ),
            ],
            if (showSound) ...[
              const SizedBox(height: 10),
              const _SectionTitle(icon: Icons.volume_up_rounded, label: '음향'),
              const StudySoundSection(),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 22, color: StudyColors.accent),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: StudyColors.ink, fontSize: 18, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _TextScaleSection extends StatelessWidget {
  const _TextScaleSection({required this.model, required this.layout});

  final StudyTextScaleModel model;
  final StudyTemplateLayout layout;

  @override
  Widget build(BuildContext context) {
    final sides = layout.textScaleMode == StudyTextScaleMode.single
        ? const [StudyTextSide.body]
        : const [StudyTextSide.left, StudyTextSide.right];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final side in sides) _TextScaleRow(model: model, side: side),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '가장 작게 ${StudyTextScale.percent(StudyTextScale.min)} · 가장 크게 ${StudyTextScale.percent(StudyTextScale.max)}',
                  key: const ValueKey('study-scale-range'),
                  style: const TextStyle(color: StudyColors.inkSoft, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                key: const ValueKey('study-scale-reset'),
                style: TextButton.styleFrom(foregroundColor: StudyColors.accent),
                onPressed: () => unawaited(model.reset()),
                child: const Text('기본 크기로', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TextScaleRow extends StatelessWidget {
  const _TextScaleRow({required this.model, required this.side});

  final StudyTextScaleModel model;
  final StudyTextSide side;

  String get _name => switch (side) {
        StudyTextSide.body => '본문 글씨',
        StudyTextSide.left => '왼쪽 글씨',
        StudyTextSide.right => '오른쪽 글씨',
      };

  @override
  Widget build(BuildContext context) {
    final value = model.scale(side);
    final canDown = model.canDecrease(side);
    final canUp = model.canIncrease(side);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _name,
              style: const TextStyle(color: StudyColors.ink, fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          _ScaleButton(
            key: ValueKey('study-scale-${side.name}-down'),
            tooltip: '$_name 작게',
            glyph: 'A−',
            fontSize: 15,
            onPressed: canDown ? () => unawaited(model.decrease(side)) : null,
          ),
          SizedBox(
            width: 64,
            child: Text(
              StudyTextScale.percent(value),
              key: ValueKey('study-scale-${side.name}-value'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: StudyColors.ink, fontSize: 17, fontWeight: FontWeight.w900),
            ),
          ),
          _ScaleButton(
            key: ValueKey('study-scale-${side.name}-up'),
            tooltip: '$_name 크게',
            glyph: 'A+',
            fontSize: 19,
            onPressed: canUp ? () => unawaited(model.increase(side)) : null,
          ),
        ],
      ),
    );
  }
}

/// 흰 글자 + `#2272B5` 면(4.5:1 이상). 한계에 닿으면 흐린 면·흐린 글자로 바뀌고 눌리지 않는다.
class _ScaleButton extends StatelessWidget {
  const _ScaleButton({
    super.key,
    required this.tooltip,
    required this.glyph,
    required this.fontSize,
    required this.onPressed,
  });

  final String tooltip;
  final String glyph;
  final double fontSize;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fill = enabled ? studyButtonFill(StudyColors.accent) : StudyColors.disabledFill;
    final ink = enabled ? studyOnFill(fill) : StudyColors.disabledInk;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: SizedBox(
            width: 56,
            height: 46,
            child: Center(
              child: Text(
                glyph,
                style: TextStyle(color: ink, fontSize: fontSize, fontWeight: FontWeight.w900, height: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 음향 칸: 읽어주기·목소리 크기·배경음·효과음.
class StudySoundSection extends ConsumerWidget {
  const StudySoundSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readAloud = ref.watch(elemReadAloudEnabledProvider);
    final hollongVol = ref.watch(hollongTtsVolumeProvider);
    final narratorVol = ref.watch(narratorTtsVolumeProvider);
    final bgm = ref.watch(backgroundMusicEnabledProvider);
    final bgmVol = ref.watch(backgroundMusicVolumeProvider);
    final sfx = ref.watch(soundEffectsEnabledProvider);
    final sfxVol = ref.watch(soundEffectsVolumeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _switch(
          key: const ValueKey('study-sound-read-aloud'),
          label: '읽어주기',
          value: readAloud,
          onChanged: (v) => unawaited(ref.read(elemReadAloudEnabledProvider.notifier).setEnabled(v)),
        ),
        _slider(
          key: const ValueKey('study-sound-voice-volume'),
          label: '호롱이 목소리 크기',
          value: hollongVol,
          onChanged: (v) => unawaited(ref.read(hollongTtsVolumeProvider.notifier).setVolume(v)),
        ),
        _slider(
          key: const ValueKey('study-sound-narrator-volume'),
          label: '해설 목소리 크기',
          value: narratorVol,
          onChanged: (v) => unawaited(ref.read(narratorTtsVolumeProvider.notifier).setVolume(v)),
        ),
        SoundToggleVolumeTile(
          toggleKey: const ValueKey('study-sound-bgm'),
          sliderKey: const ValueKey('study-sound-bgm-volume'),
          toggleLabel: '배경음',
          volumeLabel: '배경음 크기',
          enabled: bgm,
          volume: bgmVol,
          onEnabledChanged: (v) => unawaited(applyBackgroundMusicEnabled(ref, v)),
          onVolumeChanged: (v) => unawaited(applyBackgroundMusicVolume(ref, v)),
          ink: StudyColors.ink,
          inkSoft: StudyColors.inkSoft,
          activeTrack: StudyColors.accent,
          inactiveTrack: StudyColors.disabledFill,
        ),
        SoundToggleVolumeTile(
          toggleKey: const ValueKey('study-sound-sfx'),
          sliderKey: const ValueKey('study-sound-sfx-volume'),
          toggleLabel: '효과음',
          volumeLabel: '효과음 크기',
          enabled: sfx,
          volume: sfxVol,
          onEnabledChanged: (v) => unawaited(applySoundEffectsEnabled(ref, v)),
          onVolumeChanged: (v) => unawaited(applySoundEffectsVolume(ref, v)),
          ink: StudyColors.ink,
          inkSoft: StudyColors.inkSoft,
          activeTrack: StudyColors.accent,
          inactiveTrack: StudyColors.disabledFill,
        ),
      ],
    );
  }

  Widget _switch({
    required Key key,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(color: StudyColors.ink, fontSize: 17, fontWeight: FontWeight.w800)),
      subtitle: Text(
        value ? '켜짐' : '꺼짐',
        style: const TextStyle(color: StudyColors.inkSoft, fontWeight: FontWeight.w700),
      ),
      value: value,
      activeThumbColor: Colors.white,
      activeTrackColor: StudyColors.accent,
      inactiveThumbColor: StudyColors.inkSoft,
      inactiveTrackColor: StudyColors.disabledFill,
      onChanged: onChanged,
    );
  }

  Widget _slider({
    required Key key,
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w800)),
        Row(
          children: [
            const Icon(Icons.volume_mute_rounded, size: 22, color: StudyColors.inkSoft),
            Expanded(
              child: Slider(
                min: kElemSoundVolumeMin,
                max: kElemSoundVolumeMax,
                value: value.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
                activeColor: StudyColors.accent,
                inactiveColor: StudyColors.line,
                onChanged: onChanged,
              ),
            ),
            SizedBox(
              width: 48,
              child: Text(
                '${(value * 100).round()}%',
                textAlign: TextAlign.end,
                style: const TextStyle(color: StudyColors.ink, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

