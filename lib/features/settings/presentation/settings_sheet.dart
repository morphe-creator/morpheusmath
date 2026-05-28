import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

const _languageLabels = {
  'ko': '한국어',
  'en': 'English',
  'ja': '日本語',
  'zh': '中文',
};

Future<void> showSettingsSheet(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    builder: (context) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends ConsumerWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final vibration = ref.watch(vibrationEnabledProvider);
    final locale = ref.watch(localeCodeProvider);
    final inset = responsiveValue(context: context, phone: 16, tablet: 24);
    final maxW = responsiveValue(context: context, phone: 360, tablet: 420);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, maxHeight: 520),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF2F4F3E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF6B4C2A), width: 5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SettingsHeader(
                  title: l10n.settings,
                  onClose: () => Navigator.of(context).pop(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(inset, 4, inset, inset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SettingsSection(
                          icon: Icons.vibration_outlined,
                          title: l10n.vibration,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  vibration ? 'ON' : 'OFF',
                                  style: AppTypography.statValue(context),
                                ),
                              ),
                              Switch.adaptive(
                                value: vibration,
                                activeTrackColor: const Color(0xFF7CB342),
                                onChanged: (value) {
                                  ref
                                      .read(vibrationEnabledProvider.notifier)
                                      .setEnabled(value);
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _SettingsSection(
                          icon: Icons.translate_outlined,
                          title: l10n.languageSelectionTitle,
                          subtitle: l10n.languageSelectionSubtitle,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final code in const ['ko', 'en', 'ja', 'zh'])
                                _LanguageChip(
                                  label: _languageLabels[code] ?? code,
                                  selected: locale == code,
                                  onTap: () async {
                                    await ref
                                        .read(localeCodeProvider.notifier)
                                        .setLocale(code);
                                  },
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
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({
    required this.title,
    required this.onClose,
  });

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: const Icon(
              Icons.settings_outlined,
              color: Colors.amberAccent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTypography.chalkTitle(context),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onClose,
            icon: Icon(
              Icons.close_rounded,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: AppTypography.chalkLabel(context)),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return StarBurstButton(
      onPressed: onTap,
      scale: ButtonScale.small,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 20,
      backgroundColor: selected
          ? const Color(0xFF7CB342).withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.08),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected) ...[
            const Icon(Icons.check_rounded, size: 16, color: Colors.lightGreenAccent),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: AppTypography.buttonLabel(context, scale: ButtonScale.small),
          ),
        ],
      ),
    );
  }
}
