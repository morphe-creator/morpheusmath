import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_grading_info.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_theme_word_list.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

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
  final void Function(
    WordLaunchMode mode,
    int count,
    WordVocabMode vocabMode,
    WordTestFormat testFormat,
  ) onStart;

  static Future<void> show(
    BuildContext context, {
    required WordTheme theme,
    required String locale,
    required void Function(
      WordLaunchMode mode,
      int count,
      WordVocabMode vocabMode,
      WordTestFormat testFormat,
    ) onStart,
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
  WordVocabMode _vocabMode = WordVocabMode.basic;
  /// 테스트 기본: 객관식 (주관식은 선택)
  WordTestFormat _testFormat = WordTestFormat.multipleChoice;
  bool _speak = false;
  late int _count;
  bool get _speaking => _mode == WordLaunchMode.test &&
      _testFormat == WordTestFormat.subjective && _speak;

  @override
  void initState() {
    super.initState();
    final opts = _countOptions;
    _count = opts.isNotEmpty ? opts.first : _totalWords;
  }

  int get _totalWords => !_speaking && widget.theme.isClozeHandwriting
      ? widget.theme.vocabCountFor(_vocabMode)
      : widget.theme.words.length;

  List<int> get _countOptions {
    final max = _totalWords;
    if (max <= 0) return [];
    if (max <= 20) return [];
    return [10, 20, 30, 40].where((c) => c < max).toList();
  }

  bool get _isAllWordsSelected => _count == _totalWords;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final opts = _countOptions;
    if (!_isAllWordsSelected && !opts.contains(_count)) {
      _count = opts.isNotEmpty ? opts.first : _totalWords;
    }

    final theme = Theme.of(context);
    const borderColor = WordLibraryPalette.moon;
    final isPhone = deviceLayoutOf(context) == DeviceLayout.phone;
    final chipDensity =
        isPhone ? VisualDensity.standard : VisualDensity.compact;
    final screen = MediaQuery.sizeOf(context);
    final maxDialogHeight = screen.height * 0.88;
    final buttonPad = EdgeInsets.symmetric(
      horizontal: isPhone ? 8 : 12,
      vertical: 14,
    );

    // Dialog + Column: mainAxisSize.min + Flexible (Expanded 금지).
    // IntrinsicHeight + LayoutBuilder(StarBurstButton) 금지 → RenderBox not laid out.
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isPhone ? 12 : 24,
        vertical: isPhone ? 12 : 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: isPhone ? 280 : 360,
          maxWidth: 480,
          maxHeight: maxDialogHeight,
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            isPhone ? 16 : 22,
            isPhone ? 16 : 20,
            isPhone ? 16 : 22,
            isPhone ? 14 : 18,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                WordLibraryPalette.midnightDeep,
                WordLibraryPalette.midnight,
                WordLibraryPalette.teal,
              ],
            ),
            border: Border.all(color: borderColor.withValues(alpha: 0.65)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: borderColor.withValues(alpha: 0.18),
                blurRadius: 36,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(theme, l10n, isPhone),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_mode == WordLaunchMode.test && !_speaking) ...[
                        const SizedBox(height: 10),
                        WordGradingInfo(testFormat: _testFormat),
                        const SizedBox(height: 10),
                        Text(
                          '★ 테스트 시작 시 하늘 별 ${StarEconomy.wordTestAttemptCost}개 '
                          '(A·S 시 환급 · 학습 무료 · 만능1→하늘${StarEconomy.redToBlueRate})',
                          style: TextStyle(
                            color: WordLibraryPalette.moon,
                            fontSize: 12,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      // 모든 단어장 테스트: 객관식/주관식 선택 (이전엔 cloze만 표시)
                      if (_mode == WordLaunchMode.test) ...[
                        const SizedBox(height: 14),
                        Text(
                          l10n.wordTestFormatLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<WordTestFormat>(
                          style: _segmentStyle(
                            selectedBg: WordLibraryPalette.goldLight,
                          ),
                          segments: [
                            ButtonSegment(
                              value: WordTestFormat.multipleChoice,
                              label: Text(
                                WordTestFormat.multipleChoice
                                    .labelForLocale(widget.locale),
                              ),
                              icon: const Icon(Icons.checklist, size: 18),
                            ),
                            ButtonSegment(
                              value: WordTestFormat.subjective,
                              label: Text(
                                WordTestFormat.subjective
                                    .labelForLocale(widget.locale),
                              ),
                              icon: const Icon(Icons.draw_outlined, size: 18),
                            ),
                          ],
                          selected: {_testFormat},
                          onSelectionChanged: (s) =>
                              setState(() => _testFormat = s.first),
                        ),
                      ],
                      if (_mode == WordLaunchMode.test && _testFormat == WordTestFormat.subjective)
                        CheckboxListTile(
                          key: const ValueKey('word-theme-speaking'),
                          title: const Text('말하기 시험', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('뜻을 보고 영어로 답해요 · 별 미소모', style: TextStyle(color: Colors.white70)),
                          value: _speak,
                          onChanged: (v) => setState(() {
                            _speak = v ?? false;
                            _count = _countOptions.firstOrNull ?? _totalWords;
                          }),
                        ),
                      if (widget.theme.isClozeHandwriting && !_speaking) ...[
                        const SizedBox(height: 14),
                        Text(
                          l10n.wordVocabModeLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in WordVocabMode.values)
                              ChoiceChip(
                                label: Text(m.labelForLocale(widget.locale)),
                                visualDensity: chipDensity,
                                selected: _vocabMode == m,
                                onSelected: (_) => setState(() {
                                  _vocabMode = m;
                                  final max = _totalWords;
                                  if (_count > max) _count = max;
                                }),
                                labelStyle: TextStyle(
                                  color: _vocabMode == m
                                      ? WordLibraryPalette.midnightDeep
                                      : Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: isPhone ? 13 : 12,
                                ),
                                selectedColor: WordLibraryPalette.goldLight,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.08),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text(
                            l10n.wordCountLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            l10n.wordAllWordsTotal(_totalWords),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: WordLibraryPalette.moonLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in opts)
                            ChoiceChip(
                              label: Text('$c'),
                              visualDensity: chipDensity,
                              selected: _count == c && !_isAllWordsSelected,
                              onSelected: (_) => setState(() => _count = c),
                              labelStyle: TextStyle(
                                color: _count == c && !_isAllWordsSelected
                                    ? WordLibraryPalette.midnightDeep
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              selectedColor: WordLibraryPalette.goldLight,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.08),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                          ChoiceChip(
                            label: Text(l10n.wordAllWordsChip),
                            visualDensity: chipDensity,
                            selected: _isAllWordsSelected,
                            onSelected: (_) =>
                                setState(() => _count = _totalWords),
                            labelStyle: TextStyle(
                              color: _isAllWordsSelected
                                  ? WordLibraryPalette.midnightDeep
                                  : Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                            selectedColor: WordLibraryPalette.moonLight,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _buildActions(l10n, isPhone, buttonPad),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    AppLocalizations l10n,
    bool isPhone,
  ) {
    final modeToggle = SegmentedButton<WordLaunchMode>(
      style: _segmentStyle(selectedBg: WordLibraryPalette.moonLight),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: WordLaunchMode.study,
          label: Text(
            l10n.wordModeStudy,
            style: TextStyle(fontSize: isPhone ? 12 : 13),
          ),
          icon: Icon(Icons.school_outlined, size: isPhone ? 16 : 18),
        ),
        ButtonSegment(
          value: WordLaunchMode.test,
          label: Text(
            l10n.wordModeTest,
            style: TextStyle(fontSize: isPhone ? 12 : 13),
          ),
          icon: Icon(Icons.quiz_outlined, size: isPhone ? 16 : 18),
        ),
      ],
      selected: {_mode},
      onSelectionChanged: (s) => setState(() => _mode = s.first),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2, right: 8),
              child: Icon(
                Icons.auto_awesome,
                color: WordLibraryPalette.goldLight,
                size: 22,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.theme.displayNameForLaunch(widget.locale),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.wordThemeWordCount(
                      widget.theme.isClozeHandwriting
                          ? widget.theme.vocabCountFor(_vocabMode)
                          : widget.theme.words.length,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 가로 모드에서 고정 너비 SegmentedButton이 Row를 깨지 않도록 전체 폭 사용
        SizedBox(width: double.infinity, child: modeToggle),
      ],
    );
  }

  Widget _buildActions(
    AppLocalizations l10n,
    bool isPhone,
    EdgeInsets buttonPad,
  ) {
    // IntrinsicHeight 사용 금지 (LayoutBuilder 자식과 충돌).
    // 동일 높이: 고정 min height + expandWidth.
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            onPressed: widget.theme.words.isEmpty
                ? null
                : () => _showWordList(context),
            icon: Icon(Icons.list_alt_outlined, size: isPhone ? 16 : 18),
            label: Text(
              l10n.wordViewWordList,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isPhone ? 12 : 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: WordLibraryPalette.moonLight,
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.35),
              ),
              minimumSize: const Size(0, 48),
              padding: buttonPad,
            ),
          ),
        ),
        SizedBox(width: isPhone ? 8 : 10),
        Expanded(
          child: StarBurstButton(
            expandWidth: true,
            onPressed: () => Navigator.pop(context),
            padding: buttonPad,
            child: Text(
              l10n.close,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isPhone ? 13 : 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(width: isPhone ? 8 : 10),
        Expanded(
          child: StarBurstButton(
            expandWidth: true,
            onPressed: _totalWords > 0
                ? () {
                    Navigator.pop(context);
                    widget.onStart(
                      _mode,
                      _count,
                      _vocabMode,
                      _mode == WordLaunchMode.test
                          ? (_speaking ? WordTestFormat.speaking : _testFormat)
                          : WordTestFormat.subjective,
                    );
                  }
                : null,
            padding: buttonPad,
            child: Text(
              l10n.start,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isPhone ? 13 : 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showWordList(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        // 고정 높이로 Column+Expanded/Flexible 레이아웃이 항상 유계(bounded)가 되도록 함.
        final dialogHeight = (size.height * 0.75).clamp(280.0, 640.0);
        final dialogWidth = (size.width - 40).clamp(280.0, 480.0);

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: SizedBox(
            width: dialogWidth,
            height: dialogHeight,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    WordLibraryPalette.midnightDeep,
                    WordLibraryPalette.midnight,
                    WordLibraryPalette.teal,
                  ],
                ),
                border: Border.all(
                  color: WordLibraryPalette.moon.withValues(alpha: 0.65),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.theme.nameForLocale(widget.locale),
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.wordThemeWordCount(widget.theme.words.length),
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: WordThemeWordList(
                      words: widget.theme.words,
                      theme: widget.theme,
                      expand: true,
                      showPos: widget.theme.gradeBand == GradeBand.elementary,
                      showPriorityLegend:
                          widget.theme.gradeBand != GradeBand.elementary,
                      showRichDetails: widget.theme.groups.isNotEmpty,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        l10n.close,
                        style: const TextStyle(color: WordLibraryPalette.moonLight),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  ButtonStyle _segmentStyle({required Color selectedBg}) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? WordLibraryPalette.midnightDeep
            : Colors.white,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? selectedBg
            : Colors.white.withValues(alpha: 0.08),
      ),
      side: WidgetStateProperty.all(
        BorderSide(color: Colors.white.withValues(alpha: 0.22)),
      ),
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
