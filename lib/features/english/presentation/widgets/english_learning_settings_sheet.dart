import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/sound_toggle_volume_tile.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

Future<void> showEnglishLearningSettingsSheet(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    builder: (context) => const _EnglishLearningSettingsDialog(),
  );
}

class EnglishLearningSettingsButton extends ConsumerWidget {
  const EnglishLearningSettingsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      tooltip: l10n.settings,
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => showEnglishLearningSettingsSheet(context),
    );
  }
}

class _EnglishLearningSettingsDialog extends ConsumerWidget {
  const _EnglishLearningSettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final backgroundMusic = ref.watch(backgroundMusicEnabledProvider);
    final backgroundMusicVolume = ref.watch(backgroundMusicVolumeProvider);
    final soundEffects = ref.watch(soundEffectsEnabledProvider);
    final soundEffectsVolume = ref.watch(soundEffectsVolumeProvider);
    final fontScale = ref.watch(contentFontScaleProvider);
    final preferred = ref.watch(preferredCloudAiProviderProvider);
    final active = resolveActiveCloudProvider(ref);
    final showCloudAiKeys = ref.watch(googleAccountProvider)?.isAdmin == true;
    final inset = responsiveValue(context: context, phone: 16, tablet: 24);
    final maxW = responsiveValue(context: context, phone: 340, tablet: 400);
    final canDecrease = fontScale > kContentFontScaleMin + 0.001;
    final canIncrease = fontScale < kContentFontScaleMax - 0.001;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF2F4F3E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF6B4C2A), width: 4),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 16, offset: Offset(0, 8)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF3D6B52),
                        const Color(0xFF2F4F3E).withValues(alpha: 0.95),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    border: Border(
                      bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(Icons.tune_rounded, color: Colors.amberAccent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(l10n.englishLearningSettingsTitle, style: AppTypography.chalkTitle(context)),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(inset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showCloudAiKeys) ...[
                          _section(
                            context,
                            icon: Icons.key_outlined,
                            title: l10n.settingsCloudAiApiKeyTitle,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.settingsCloudAiApiKeySubtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.65),
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '현재 기본: ${cloudAiProviderLabel(active)}',
                                  style: AppTypography.statValue(context).copyWith(
                                    color: Colors.lightGreenAccent,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...CloudAIProvider.values.map(
                                  (provider) => _providerStatusRow(ref, provider, preferred == provider),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  '기본 AI 제공자',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: CloudAIProvider.values.map((provider) {
                                    final selected = preferred == provider;
                                    return ChoiceChip(
                                      label: Text(
                                        cloudAiProviderLabel(provider),
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      selected: selected,
                                      onSelected: (_) async {
                                        if (!cloudApiKeyIsSet(ref, provider)) {
                                          final ok = await openCloudApiKeyScreen(
                                            context,
                                            initialProvider: provider,
                                          );
                                          if (!context.mounted || !ok) return;
                                        }
                                        if (!cloudApiKeyIsSet(ref, provider)) return;
                                        await ref
                                            .read(preferredCloudAiProviderProvider.notifier)
                                            .setProvider(provider);
                                      },
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                StarBurstButton(
                                  onPressed: () async {
                                    final nav = Navigator.of(context);
                                    nav.pop();
                                    await openCloudApiKeyScreen(
                                      context,
                                      initialProvider: preferred ?? active,
                                    );
                                  },
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.vpn_key_outlined, size: 16),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          l10n.settingsCloudAiManageButton,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: inset * 0.75),
                        ],
                        _section(
                          context,
                          icon: backgroundMusic ? Icons.music_note_outlined : Icons.music_off_outlined,
                          title: l10n.settingsBackgroundMusic,
                          child: DarkSoundToggleVolume(
                            toggleKey: const ValueKey('english-settings-bgm'),
                            sliderKey: const ValueKey('english-settings-bgm-volume'),
                            enabledLabel: l10n.on,
                            disabledLabel: l10n.off,
                            volumeLabel: l10n.settingsBackgroundMusicVolume,
                            enabled: backgroundMusic,
                            volume: backgroundMusicVolume,
                            onEnabledChanged: (value) => applyBackgroundMusicEnabled(ref, value),
                            onVolumeChanged: (value) => applyBackgroundMusicVolume(ref, value),
                            valueStyle: AppTypography.statValue(context),
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _section(
                          context,
                          icon: soundEffects ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                          title: l10n.settingsSoundEffects,
                          child: DarkSoundToggleVolume(
                            toggleKey: const ValueKey('english-settings-sfx'),
                            sliderKey: const ValueKey('english-settings-sfx-volume'),
                            enabledLabel: l10n.on,
                            disabledLabel: l10n.off,
                            volumeLabel: l10n.settingsSoundEffectsVolume,
                            enabled: soundEffects,
                            volume: soundEffectsVolume,
                            onEnabledChanged: (value) => applySoundEffectsEnabled(ref, value),
                            onVolumeChanged: (value) => applySoundEffectsVolume(ref, value),
                            valueStyle: AppTypography.statValue(context),
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _section(
                          context,
                          icon: Icons.format_size_rounded,
                          title: l10n.fontSize,
                          child: Row(
                            children: [
                              IconButton.filledTonal(
                                onPressed: canDecrease
                                    ? () => ref.read(contentFontScaleProvider.notifier).decrease()
                                    : null,
                                icon: const Icon(Icons.remove_rounded),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF3A5A4A),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${(fontScale * 100).round()}%',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.statValue(context),
                                ),
                              ),
                              IconButton.filledTonal(
                                onPressed: canIncrease
                                    ? () => ref.read(contentFontScaleProvider.notifier).increase()
                                    : null,
                                icon: const Icon(Icons.add_rounded),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF3A5A4A),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _providerStatusRow(WidgetRef ref, CloudAIProvider provider, bool isPreferred) {
    final configured = cloudApiKeyIsSet(ref, provider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            configured ? Icons.check_circle_outline : Icons.radio_button_unchecked,
            size: 14,
            color: configured ? Colors.greenAccent : Colors.orangeAccent,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${cloudAiProviderLabel(provider)}: ${cloudAiKeyStatus(ref, provider)}',
              style: TextStyle(
                fontSize: 12,
                color: configured ? Colors.white70 : Colors.orangeAccent.withValues(alpha: 0.9),
              ),
            ),
          ),
          if (isPreferred)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.lightGreenAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.lightGreenAccent.withValues(alpha: 0.4)),
              ),
              child: const Text(
                '기본',
                style: TextStyle(fontSize: 10, color: Colors.lightGreenAccent),
              ),
            ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.amberAccent.withValues(alpha: 0.9)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.chalkTitle(context).copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}