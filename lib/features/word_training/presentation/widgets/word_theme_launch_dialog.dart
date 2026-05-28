import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

enum WordLaunchMode { study, test }

/// 테마 선택 후 학습/테스트·문항 수를 고르는 컴팩트 다이얼로그
class WordThemeLaunchDialog extends StatefulWidget {
  const WordThemeLaunchDialog({
    super.key,
    required this.theme,
    required this.locale,
    required this.onStart,
  });

  final WordTheme theme;
  final String locale;
  final void Function(WordLaunchMode mode, int count) onStart;

  static Future<void> show(
    BuildContext context, {
    required WordTheme theme,
    required String locale,
    required void Function(WordLaunchMode mode, int count) onStart,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => WordThemeLaunchDialog(
        theme: theme,
        locale: locale,
        onStart: onStart,
      ),
    );
  }

  @override
  State<WordThemeLaunchDialog> createState() => _WordThemeLaunchDialogState();
}

class _WordThemeLaunchDialogState extends State<WordThemeLaunchDialog> {
  WordLaunchMode _mode = WordLaunchMode.study;
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = _countOptions.first;
  }

  List<int> get _countOptions {
    final max = widget.theme.words.length;
    final opts = [10, 20, 30, 40].where((c) => c <= max).toList();
    if (opts.isEmpty) return [max];
    return opts;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final opts = _countOptions;
    if (!opts.contains(_count)) _count = opts.first;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.theme.nameForLocale(widget.locale),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                l10n.wordThemeWordCount(widget.theme.words.length),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.black54,
                    ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<WordLaunchMode>(
                segments: [
                  ButtonSegment(
                    value: WordLaunchMode.study,
                    label: Text(l10n.wordModeStudy),
                    icon: const Icon(Icons.school_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: WordLaunchMode.test,
                    label: Text(l10n.wordModeTest),
                    icon: const Icon(Icons.quiz_outlined, size: 18),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 6),
              Text(
                _mode == WordLaunchMode.study
                    ? l10n.wordModeStudyHint
                    : l10n.wordModeTestHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.black54,
                      height: 1.25,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.wordCountLabel,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in opts)
                    ChoiceChip(
                      label: Text('$c'),
                      visualDensity: VisualDensity.compact,
                      selected: _count == c,
                      onSelected: (_) => setState(() => _count = c),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: StarBurstButton(
                      onPressed: () => Navigator.pop(context),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: StarBurstButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onStart(_mode, _count);
                      },
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(l10n.start),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
