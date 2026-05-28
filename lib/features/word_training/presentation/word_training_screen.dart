import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_theme_launch_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_wrong_pool_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class WordTrainingScreen extends ConsumerStatefulWidget {
  const WordTrainingScreen({super.key});

  @override
  ConsumerState<WordTrainingScreen> createState() => _WordTrainingScreenState();
}

class _WordTrainingScreenState extends ConsumerState<WordTrainingScreen> {
  Future<List<WordTheme>> _themesFuture = wordRepository.loadThemes();
  GradeBand _selectedGrade = GradeBand.elementary;

  void _reloadThemes() {
    wordRepository.clearCache();
    setState(() {
      _themesFuture = wordRepository.loadThemes();
    });
  }

  String _gradeLabel(AppLocalizations l10n, GradeBand grade) => switch (grade) {
        GradeBand.elementary => l10n.elementary,
        GradeBand.middle => l10n.middle,
        GradeBand.high => l10n.high,
      };

  Future<void> _openTheme(WordTheme theme) async {
    if (!mounted) return;
    final locale = Localizations.localeOf(context).languageCode;

    await WordThemeLaunchDialog.show(
      context,
      theme: theme,
      locale: locale,
      onStart: (mode, count) {
        final path = mode == WordLaunchMode.study
            ? '${AppRoutes.wordStudy}?theme=${theme.id}&count=$count'
            : '${AppRoutes.wordQuiz}?theme=${theme.id}&count=$count';
        context.push(path);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    ref.watch(wordWrongRefreshProvider);

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.main);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: StarBurstButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.main);
                }
              },
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.arrow_back, size: 20),
            ),
            title: Text(l10n.wordTrainingTitle),
          ),
          body: SafeArea(
            child: FutureBuilder<List<WordTheme>>(
              future: _themesFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.levelNotFound,
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          StarBurstButton(
                            onPressed: _reloadThemes,
                            child: Text(l10n.confirm),
                          ),
                          const SizedBox(height: 8),
                          StarBurstButton(
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(AppRoutes.main);
                              }
                            },
                            child: Text(l10n.back),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final allThemes = snapshot.data!;
                if (allThemes.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.levelNotFound,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }

                final gradeThemes =
                    allThemes.where((t) => t.gradeBand == _selectedGrade).toList();
                final total = allThemes.fold<int>(0, (s, t) => s + t.words.length);

                final themePanel = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.wordSelectTheme,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      '$total words · ${allThemes.length} themes',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: scaledSpacing(context, 10)),
                    SegmentedButton<GradeBand>(
                      segments: [
                        for (final g in GradeBand.values)
                          ButtonSegment(
                            value: g,
                            label: Text(_gradeLabel(l10n, g)),
                          ),
                      ],
                      selected: {_selectedGrade},
                      onSelectionChanged: (set) {
                        setState(() => _selectedGrade = set.first);
                      },
                    ),
                    SizedBox(height: scaledSpacing(context, 10)),
                    Expanded(
                      child: gradeThemes.isEmpty
                          ? Center(
                              child: Text(
                                l10n.tabComingSoon,
                                style: const TextStyle(
                                  color: Colors.white54,
                                ),
                              ),
                            )
                          : _ThemeSelectionGrid(
                              themes: gradeThemes,
                              locale: locale,
                              onThemeTap: _openTheme,
                            ),
                    ),
                  ],
                );

                return Padding(
                  padding: responsivePadding(context),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 7,
                        child: themePanel,
                      ),
                      SizedBox(width: scaledSpacing(context, 12)),
                      const Expanded(
                        flex: 3,
                        child: WordWrongPoolPanel(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// 학년 탭(초·중·고) 너비에 맞춰 5열 배치, 넘치면 세로 스크롤
class _ThemeSelectionGrid extends StatelessWidget {
  const _ThemeSelectionGrid({
    required this.themes,
    required this.locale,
    required this.onThemeTap,
  });

  static const _spacing = 8.0;
  static const _columns = 5;
  static const _targetAspect = 2.0;
  /// 초등 테마와 동일한 기준 셀 너비
  static const _referenceCellWidth = 58.0;

  final List<WordTheme> themes;
  final String locale;
  final ValueChanged<WordTheme> onThemeTap;

  ({double cellW, double cellH, double gridWidth}) _metrics(
    BuildContext context,
    double maxWidth,
  ) {
    final idealCellW = scaled(context, _referenceCellWidth);
    final maxCellW =
        (maxWidth - _spacing * (_columns - 1)) / _columns;
    final cellW = math.min(idealCellW, maxCellW);
    final cellH = math.max(cellW / _targetAspect, scaled(context, 38));
    final gridWidth = cellW * _columns + _spacing * (_columns - 1);
    return (cellW: cellW, cellH: cellH, gridWidth: gridWidth);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = _metrics(context, constraints.maxWidth);

        return Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: metrics.gridWidth,
            height: constraints.maxHeight,
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const ClampingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                crossAxisSpacing: _spacing,
                mainAxisSpacing: _spacing,
                mainAxisExtent: metrics.cellH,
              ),
              itemCount: themes.length,
              itemBuilder: (context, index) {
                final theme = themes[index];
                return StarBurstButton(
                  onPressed: () => onThemeTap(theme),
                  padding: EdgeInsets.symmetric(
                    horizontal: scaledSpacing(context, 4),
                    vertical: scaledSpacing(context, 4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.topLeft,
                            child: Text(
                              theme.nameForLocale(locale),
                              textAlign: TextAlign.left,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: scaledFont(context, 13),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${theme.words.length}',
                        style: TextStyle(
                          fontSize: scaledFont(context, 11),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
