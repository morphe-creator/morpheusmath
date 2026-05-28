import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class LanguageSelectionScreen extends ConsumerStatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  ConsumerState<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState
    extends ConsumerState<LanguageSelectionScreen> {
  String _selected = 'en';

  static const _options = [
    ('ko', '🇰🇷'),
    ('en', '🇺🇸'),
    ('ja', '🇯🇵'),
    ('zh', '🇨🇳'),
  ];

  String _labelFor(String code, AppLocalizations l10n) => switch (code) {
    'ko' => l10n.languageKorean,
    'en' => l10n.languageEnglish,
    'ja' => l10n.languageJapanese,
    'zh' => l10n.languageChinese,
    _ => code,
  };

  Future<void> _confirm() async {
    await ref.read(localeCodeProvider.notifier).setLocale(_selected);
    if (!mounted) return;
    context.go(AppRoutes.intro);
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(localeCodeProvider);
    if (saved != null) {
      _selected = saved;
    }

    final l10n = AppLocalizations.of(context)!;
    final padding = responsivePadding(context);

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: padding,
            child: Column(
              children: [
                const Spacer(flex: 2),
                Text(
                  l10n.languageSelectionTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.languageSelectionSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final (code, flag) in _options)
                      _LanguageChip(
                        label: '$flag ${_labelFor(code, l10n)}',
                        selected: _selected == code,
                        onTap: () => setState(() => _selected = code),
                      ),
                  ],
                ),
                const Spacer(flex: 2),
                StarBurstButton(
                  onPressed: _confirm,
                  padding: EdgeInsets.symmetric(
                    horizontal: responsiveValue(
                      context: context,
                      phone: 48,
                      tablet: 64,
                    ),
                    vertical: 14,
                  ),
                  child: Text(l10n.confirm),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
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
      backgroundColor: selected
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.08),
      borderColor: selected
          ? Theme.of(context).colorScheme.primary
          : Colors.white24,
      child: Text(label),
    );
  }
}
