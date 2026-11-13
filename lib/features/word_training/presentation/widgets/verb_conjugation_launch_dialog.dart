import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_theme_launch_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 3단변화 단어장 — 학습/테스트 시작 다이얼로그
///
/// [AlertDialog]+[StarBurstButton] 조합은 레이아웃 예외로 팝업이 안 보일 수 있어
/// [CosmicDialogShell] + 표준 버튼으로 구성한다.
class VerbConjugationLaunchDialog extends StatefulWidget {
  const VerbConjugationLaunchDialog({
    super.key,
    required this.theme,
    required this.onStart,
  });

  final VerbConjugationTheme theme;
  final void Function(
    WordLaunchMode mode,
    int count,
    WordTestFormat testFormat,
  ) onStart;

  static Future<void> show(
    BuildContext context, {
    required VerbConjugationTheme theme,
    required void Function(
      WordLaunchMode mode,
      int count,
      WordTestFormat testFormat,
    ) onStart,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      useRootNavigator: true,
      builder: (_) => VerbConjugationLaunchDialog(
        theme: theme,
        onStart: onStart,
      ),
    );
  }

  @override
  State<VerbConjugationLaunchDialog> createState() =>
      _VerbConjugationLaunchDialogState();
}

class _VerbConjugationLaunchDialogState
    extends State<VerbConjugationLaunchDialog> {
  WordLaunchMode _mode = WordLaunchMode.study;
  WordTestFormat _testFormat = WordTestFormat.multipleChoice;
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = widget.theme.count;
  }

  List<int> get _countOptions {
    final max = widget.theme.count;
    if (max <= 15) return [];
    return [10, 15, 20].where((c) => c < max).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final opts = _countOptions;
    final isPhone = deviceLayoutOf(context) == DeviceLayout.phone;
    const accent = WordLibraryPalette.violet;

    return CosmicDialogShell(
      title: theme.nameKo,
      accentColor: accent,
      maxWidth: isPhone ? 360 : 440,
      actions: [
        TextButton(
          style: CosmicDialogShell.cancelButtonStyle,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: const Text('취소'),
        ),
        FilledButton(
          style: CosmicDialogShell.primaryButtonStyle(accent),
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
            widget.onStart(_mode, _count, _testFormat);
          },
          child: Text(_mode == WordLaunchMode.study ? '학습 시작' : '테스트 시작'),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            theme.subtitleKo,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${theme.pattern.labelKo} · ${theme.count}동사',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 16),
          const Text(
            '모드',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<WordLaunchMode>(
            style: _segmentStyle(selectedBg: accent),
            segments: const [
              ButtonSegment(
                value: WordLaunchMode.study,
                label: Text('학습'),
                icon: Icon(Icons.menu_book_outlined, size: 16),
              ),
              ButtonSegment(
                value: WordLaunchMode.test,
                label: Text('테스트'),
                icon: Icon(Icons.quiz_outlined, size: 16),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          if (_mode == WordLaunchMode.test) ...[
            const SizedBox(height: 14),
            const Text(
              '형식',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<WordTestFormat>(
              style: _segmentStyle(selectedBg: WordLibraryPalette.moon),
              segments: const [
                ButtonSegment(
                  value: WordTestFormat.multipleChoice,
                  label: Text('객관식'),
                ),
                ButtonSegment(
                  value: WordTestFormat.subjective,
                  label: Text('주관식'),
                ),
              ],
              selected: {_testFormat},
              onSelectionChanged: (s) =>
                  setState(() => _testFormat = s.first),
            ),
            const SizedBox(height: 10),
            Text(
              '★ 테스트 시작 시 하늘 별 ${StarEconomy.wordTestAttemptCost}개 '
              '(A·S 환급 · 학습 무료 · 만능1→하늘${StarEconomy.redToBlueRate})',
              style: const TextStyle(
                color: WordLibraryPalette.moon,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (opts.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              '문항 수',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in [...opts, theme.count])
                  ChoiceChip(
                    label: Text(c == theme.count ? '전체($c)' : '$c'),
                    selected: _count == c,
                    onSelected: (_) => setState(() => _count = c),
                    selectedColor: accent,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: _count == c ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.w800,
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    side: BorderSide(
                      color: _count == c
                          ? accent
                          : Colors.white.withValues(alpha: 0.25),
                      width: _count == c ? 1.6 : 1,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 선택 구간: 보라/하늘 배경 + 흰 글씨 (회색 선택 상태 가시성 문제 해결)
  ButtonStyle _segmentStyle({required Color selectedBg}) {
    return ButtonStyle(
      visualDensity: VisualDensity.compact,
      foregroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return Colors.white;
        return Colors.white70;
      }),
      iconColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return Colors.white;
        return Colors.white70;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return selectedBg;
        return Colors.white.withValues(alpha: 0.08);
      }),
      side: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return BorderSide(color: selectedBg, width: 1.5);
        }
        return BorderSide(color: Colors.white.withValues(alpha: 0.22));
      }),
      overlayColor: WidgetStatePropertyAll(
        selectedBg.withValues(alpha: 0.18),
      ),
    );
  }
}
