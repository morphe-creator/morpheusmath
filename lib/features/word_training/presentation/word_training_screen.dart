import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/word_training/data/verb_conjugation_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_theme_progression.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/previous_unit_test_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_priority_stars.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/verb_conjugation_launch_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_practice_test_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_theme_launch_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_wrong_pool_panel.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

class WordTrainingScreen extends ConsumerStatefulWidget {
  const WordTrainingScreen({super.key});

  @override
  ConsumerState<WordTrainingScreen> createState() => _WordTrainingScreenState();
}

class _WordTrainingScreenState extends ConsumerState<WordTrainingScreen> {
  bool _isUserTheme(WordTheme theme) => isUserOwnedWordTheme(theme.id);

  bool _isThemeUnlocked(
    List<WordTheme> themes,
    int index, {
    required bool unlockAll,
    required WordScoreRepository scores,
    required Set<String> directUnlocks,
  }) {
    if (unlockAll) return true;
    final theme = themes[index];
    if (directUnlocks.contains(theme.id)) return true;
    if (_isUserTheme(theme)) return true;
    if (HomeworkPlaySession.allowsStage(theme.id)) return true;
    // 커리큘럼 테마만 순차: 사용자 테마는 체인에서 제외
    return ContentProgression.isUnlockedSkippingInactive(
      index: index,
      length: themes.length,
      unlockAll: false,
      isActive: (i) => !_isUserTheme(themes[i]),
      isCleared: (i) => scores.isThemeCleared(themes[i].id),
    );
  }

  Future<void> _onThemeTapLockedAware(
    WordTheme theme,
    List<WordTheme> themes, {
    required bool unlockAll,
    required WordScoreRepository scores,
    required Set<String> directUnlocks,
  }) async {
    final index = themes.indexWhere((t) => t.id == theme.id);
    if (index < 0) return;
    if (_isThemeUnlocked(
      themes,
      index,
      unlockAll: unlockAll,
      scores: scores,
      directUnlocks: directUnlocks,
    )) {
      _openTheme(theme);
      return;
    }

    final prefs = ref.read(sharedPreferencesProvider);
    final curriculumCount = themes.where((item) => !_isUserTheme(item)).length;
    final cost = ContentProgression.directUnlockCost(
      wholeTreeCost: StarEconomy.curriculumTreePassRedCost,
      activeContentCount: curriculumCount,
    );
    final previous = previousCurriculumWordTheme(themes, index);
    final locale = Localizations.localeOf(context).languageCode;
    final choice = await showPreviousUnitTestDialog(
      context,
      previousTitle: previous?.displayNameForLaunch(locale),
      starCost: cost,
      canSpendStars: true,
    );
    if (!mounted) return;
    if (choice == PreviousUnitTestChoice.enterTest) {
      if (previous != null) _pushThemeTest(previous);
      return;
    }
    if (choice != PreviousUnitTestChoice.unlockWithStars) return;
    if (!await WalletStarGate.ensureEnough(
      context: context,
      ref: ref,
      kind: StarKind.red,
      needed: cost,
    )) {
      return;
    }
    if (!mounted) return;
    final readyWallet = ref.read(gamificationRepositoryProvider);
    final spent = await readyWallet.spendStars(
      StarKind.red,
      cost,
      category: StarLedgerCategory.wordTest,
      labelKo: '단어장 바로 해금',
      contentId: theme.id,
    );
    if (!spent) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('만능별이 부족해요.')));
      }
      return;
    }
    await ContentProgression.addDirectUnlock(prefs, theme.id);
    ref.read(cloudSyncServiceProvider).pushTreePasses().ignore();
    if (mounted) setState(() {});
  }

  /// 바로 앞 단어장의 객관식 테스트를 연다.
  void _pushThemeTest(WordTheme theme) {
    if (!mounted) return;
    final count = defaultWordTestCount(theme);
    if (count <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이 단어장에는 테스트할 단어가 없어요.')));
      return;
    }
    final path =
        '${AppRoutes.wordQuiz}?theme=${theme.id}&count=$count'
        '&vocab=${WordVocabMode.basic.wireName}'
        '&format=${WordTestFormat.multipleChoice.wireName}';
    unawaited(
      context.push(path).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    // Start background music for word training as well (respect user setting)
    Future.microtask(() {
      if (mounted && ref.read(backgroundMusicEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).startBackground());
      }
    });
  }

  Future<List<WordTheme>> _themesFuture = wordRepository.loadThemes();
  Future<List<VerbConjugationTheme>> _conjThemesFuture =
      verbConjugationRepository.loadThemes();
  // elementary(초급) / middle(중급) / high(고급) / my(나의 단어장) / wrong(오답풀기)
  String _selectedWordTab = 'elementary';
  // 중급: themes(테마별) / affix(접두·접미어) / conjugation(3단변화)
  String _middleSub = 'themes';
  String _highSub = 'all'; // 'all' | 'h1' | 'h2' | 'h3' for 고급 하위 탭

  /// 종합테스트: 단어장 다중 선택 모드 (문제제작소 종합시험과 유사)
  var _practiceSelecting = false;
  final Set<String> _practiceSelectedIds = {};

  /// 나의 단어장 탭 — 편집 모드 (카드 탭 시 편집/삭제)
  var _myEditing = false;

  void _reloadThemes() {
    wordRepository.clearCache();
    setState(() {
      _themesFuture = wordRepository.loadThemes();
    });
  }

  /// 현재 탭·서브탭에 보이는 단어장 목록
  List<WordTheme> _filterDisplayThemes(List<WordTheme> allThemes) {
    if (_selectedWordTab == 'wrong') return const [];
    if (_selectedWordTab == 'my') {
      return allThemes
          .where((t) => t.id.startsWith('my_') || t.id.startsWith('user_'))
          .toList();
    }
    if (_selectedWordTab == 'high') {
      final gradeThemes = allThemes
          .where((t) => t.gradeBand == GradeBand.high)
          .toList();
      if (_highSub == 'h1') {
        return gradeThemes.where((t) => t.id.startsWith('H1.')).toList();
      }
      if (_highSub == 'h2') {
        return gradeThemes.where((t) => t.id.startsWith('H2.')).toList();
      }
      if (_highSub == 'h3') {
        return gradeThemes.where((t) => t.id.startsWith('H3.')).toList();
      }
      return gradeThemes;
    }
    if (_selectedWordTab == 'conjugation' ||
        (_selectedWordTab == 'middle' && _middleSub == 'conjugation')) {
      return const [];
    }
    final band = _tabToGradeBand(_selectedWordTab);
    var display = allThemes.where((t) => t.gradeBand == band).toList();
    if (_selectedWordTab == 'elementary') {
      display = List<WordTheme>.from(display)
        ..sort(WordTheme.compareElementary);
    } else if (_selectedWordTab == 'middle') {
      display = display
          .where(
            (theme) => _middleSub == 'affix'
                ? theme.hasAffixIntro
                : !theme.hasAffixIntro,
          )
          .toList();
      display = List<WordTheme>.from(display)..sort(WordTheme.compareMiddle);
    }
    return display;
  }

  /// 단어 훈련소 탭 표시명 (연산훈련소 초·중·고와 별도)
  String _wordTabLabel(String tab) => switch (tab) {
    'elementary' => '초급',
    'middle' => '중급',
    'high' => '고급',
    'my' => '나의 단어장',
    'wrong' => '오답풀기',
    _ => tab,
  };

  static const _wordTabValues = <String>[
    'elementary',
    'middle',
    'high',
    'my',
    'wrong',
  ];

  bool get _isMiddleConjugation =>
      _selectedWordTab == 'middle' && _middleSub == 'conjugation';

  Future<void> _showMiddleSubmenu() async {
    if (!mounted) return;
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('english-word-middle-popup'),
        backgroundColor: WordLibraryPalette.midnight,
        title: const Text(
          '중급 학습 목록',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MiddleSubmenuTile(
              key: const Key('english-word-middle-conjugation'),
              icon: Icons.swap_vert_rounded,
              title: '3단변화',
              subtitle: '원형 · 과거 · 과거분사',
              selected: _middleSub == 'conjugation',
              onTap: () => Navigator.pop(dialogContext, 'conjugation'),
            ),
            _MiddleSubmenuTile(
              key: const Key('english-word-middle-themes'),
              icon: Icons.category_outlined,
              title: '테마별',
              subtitle: '중급 주제와 문법별 단어장',
              selected: _middleSub == 'themes',
              onTap: () => Navigator.pop(dialogContext, 'themes'),
            ),
            _MiddleSubmenuTile(
              key: const Key('english-word-middle-affix'),
              icon: Icons.extension_outlined,
              title: '접두·접미어',
              subtitle: '단어의 앞·뒤 조각으로 익히기',
              selected: _middleSub == 'affix',
              onTap: () => Navigator.pop(dialogContext, 'affix'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      _selectedWordTab = 'middle';
      _middleSub = selected;
      _practiceSelecting = false;
      _practiceSelectedIds.clear();
      _myEditing = false;
      if (selected == 'conjugation') {
        verbConjugationRepository.clearCache();
        _conjThemesFuture = verbConjugationRepository.loadThemes();
      }
    });
  }

  void _onWordTabSelected(String newTab) {
    if (newTab == 'middle') {
      unawaited(_showMiddleSubmenu());
      return;
    }
    if (newTab == 'my') {
      wordRepository.clearCache();
      setState(() {
        _selectedWordTab = newTab;
        if (newTab != 'high') _highSub = 'all';
        _practiceSelecting = false;
        _practiceSelectedIds.clear();
        _myEditing = false;
        _themesFuture = wordRepository.loadThemes();
      });
    } else {
      setState(() {
        _selectedWordTab = newTab;
        if (newTab != 'high') _highSub = 'all';
        _practiceSelecting = false;
        _practiceSelectedIds.clear();
        _myEditing = false;
      });
    }
  }

  Widget _buildWordCategoryRail(BuildContext context) {
    return _WordCategoryRail(
      values: _wordTabValues,
      selected: _selectedWordTab,
      labelFor: _wordTabLabel,
      onTap: _onWordTabSelected,
    );
  }

  GradeBand _tabToGradeBand(String tab) => switch (tab) {
    'elementary' => GradeBand.elementary,
    'middle' => GradeBand.middle,
    'high' => GradeBand.high,
    _ => GradeBand.high,
  };

  Future<void> _openTheme(WordTheme theme) async {
    if (!mounted) return;
    final locale = Localizations.localeOf(context).languageCode;

    await WordThemeLaunchDialog.show(
      context,
      theme: theme,
      locale: locale,
      onStart: (mode, count, vocabMode, testFormat) {
        final vocab = '&vocab=${vocabMode.wireName}';
        final format = mode == WordLaunchMode.test
            ? '&format=${testFormat.wireName}'
            : '';
        final path = mode == WordLaunchMode.study
            ? '${AppRoutes.wordStudy}?theme=${theme.id}&count=$count$vocab'
            : '${AppRoutes.wordQuiz}?theme=${theme.id}&count=$count$vocab$format';
        context.push(path);
      },
    );
  }

  Future<void> _openConjugationTheme(VerbConjugationTheme theme) async {
    if (!mounted) return;
    // 종합테스트 선택 모드: 단어장 토글
    if (_practiceSelecting && _isMiddleConjugation) {
      setState(() {
        if (_practiceSelectedIds.contains(theme.id)) {
          _practiceSelectedIds.remove(theme.id);
        } else {
          _practiceSelectedIds.add(theme.id);
        }
      });
      return;
    }
    await VerbConjugationLaunchDialog.show(
      context,
      theme: theme,
      onStart: (mode, count, testFormat) {
        if (!mounted) return;
        final router = GoRouter.of(context);
        if (mode == WordLaunchMode.study) {
          router.push(
            '${AppRoutes.verbConjStudy}?theme=${theme.id}&count=$count',
          );
        } else {
          router.push(
            '${AppRoutes.verbConjQuiz}?theme=${theme.id}&count=$count'
            '&format=${testFormat.wireName}',
          );
        }
      },
    );
  }

  /// 3단변화 탭 종합테스트: 여러 단어장 선택 → 객관식/주관식
  Future<void> _onConjugationComprehensivePressed() async {
    List<VerbConjugationTheme> themes;
    try {
      themes = await _conjThemesFuture;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('3단변화 목록을 불러오지 못했습니다.')));
      return;
    }
    if (!mounted) return;
    if (themes.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('3단변화 단어장이 없습니다.')));
      return;
    }

    if (_practiceSelecting) {
      // 선택 완료 → 형식·문항 수 선택
      if (_practiceSelectedIds.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('테스트할 3단변화 단어장을 선택하세요.')));
        return;
      }
      final selected = themes
          .where((t) => _practiceSelectedIds.contains(t.id))
          .toList();
      final maxVerbs = selected.fold<int>(0, (s, t) => s + t.entries.length);

      WordTestFormat format = WordTestFormat.multipleChoice;
      var count = maxVerbs.clamp(5, 40);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (context, setLocal) {
              return AlertDialog(
                backgroundColor: WordLibraryPalette.midnight,
                title: const Text(
                  '3단변화 종합테스트',
                  style: TextStyle(color: Colors.white),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${selected.length}개 단어장 · 최대 $maxVerbs동사\n'
                      '객관식: 뜻 제시 → 원형·과거·분사를 순서대로 선택 (혼동형 오답 포함)\n'
                      '주관식: 뜻 보고 원형·과거·분사를 모두 입력',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<WordTestFormat>(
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
                      selected: {format},
                      onSelectionChanged: (s) =>
                          setLocal(() => format = s.first),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '문항 수: $count',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Slider(
                      value: count.toDouble(),
                      min: 5,
                      max: maxVerbs.clamp(5, 40).toDouble(),
                      divisions: (maxVerbs.clamp(5, 40) - 5).clamp(1, 35),
                      label: '$count',
                      onChanged: (v) => setLocal(() => count = v.round()),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('취소'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('시작'),
                  ),
                ],
              );
            },
          );
        },
      );
      if (ok != true || !mounted) return;

      final ids = selected.map((t) => t.id).join(',');
      _cancelPracticeSelect();
      GoRouter.of(context).push(
        '${AppRoutes.verbConjQuiz}?themes=$ids&count=$count'
        '&format=${format.wireName}&comprehensive=1',
      );
      return;
    }

    // 선택 모드 진입
    setState(() {
      _practiceSelecting = true;
      _practiceSelectedIds.clear();
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('종합테스트할 3단변화 단어장을 선택하세요.'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _enterPracticeSelect(List<WordTheme> availableThemes) {
    final usable = availableThemes.where((t) => t.words.isNotEmpty).toList();
    if (usable.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이 탭에 테스트할 단어장이 없습니다.')));
      return;
    }
    setState(() {
      _practiceSelecting = true;
      // 문제제작소 종합시험과 같이 사용자가 직접 선택 (기본 전체 선택 안 함)
      _practiceSelectedIds.clear();
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('테스트할 단어 목록을 선택해주세요.'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _cancelPracticeSelect() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _practiceSelecting = false;
      _practiceSelectedIds.clear();
    });
  }

  void _toggleMyEditing() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _myEditing = !_myEditing;
      if (_myEditing) {
        _practiceSelecting = false;
        _practiceSelectedIds.clear();
      }
    });
    if (_myEditing) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('편집할 단어장을 선택하세요. (단어 삭제·추가 가능)'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _onMyThemeEditTap(WordTheme theme) async {
    if (!mounted) return;
    await _showMyThemeContextMenu(theme);
  }

  Future<void> _onComprehensiveTestPressed() async {
    if (_isMiddleConjugation) {
      await _onConjugationComprehensivePressed();
      return;
    }
    List<WordTheme> themes;
    try {
      themes = await _themesFuture;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('단어 목록을 불러오지 못했습니다.')));
      return;
    }
    if (!mounted) return;
    final display = _filterDisplayThemes(themes);
    if (_practiceSelecting) {
      await _confirmPracticeSelection(display);
    } else {
      _enterPracticeSelect(display);
    }
  }

  void _togglePracticeTheme(WordTheme theme) {
    if (theme.words.isEmpty) return;
    setState(() {
      if (_practiceSelectedIds.contains(theme.id)) {
        _practiceSelectedIds.remove(theme.id);
      } else {
        _practiceSelectedIds.add(theme.id);
      }
    });
  }

  Future<void> _confirmPracticeSelection(
    List<WordTheme> availableThemes,
  ) async {
    if (!mounted) return;
    final locale = Localizations.localeOf(context).languageCode;
    final selected = availableThemes
        .where((t) => _practiceSelectedIds.contains(t.id) && t.words.isNotEmpty)
        .toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('테스트할 단어장을 하나 이상 선택하세요.')));
      return;
    }
    final started = await WordPracticeTestDialog.show(
      context,
      selectedThemes: selected,
      locale: locale,
      onStart:
          ({
            required List<WordTheme> selectedThemes,
            required int count,
            required WordTestFormat testFormat,
          }) {
            if (!mounted) return;
            setState(() {
              _practiceSelecting = false;
              _practiceSelectedIds.clear();
            });
            final ids = selectedThemes.map((t) => t.id).join(',');
            final path =
                '${AppRoutes.wordQuiz}?theme=practice_test&themes=$ids&count=$count&format=${testFormat.wireName}';
            context.push(path);
          },
    );
    // 닫기: 종합테스트 과정 전체 취소 → 초기 상태
    if (!started && mounted && _practiceSelecting) {
      _cancelPracticeSelect();
    }
  }

  Future<void> _showMyThemeContextMenu(WordTheme theme) async {
    if (!mounted) return;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(theme.nameKo),
        content: const Text('이 단어장에 대한 작업을 선택하세요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'edit'),
            child: const Text('편집하기'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'delete_all'),
            child: const Text('전체 삭제', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
        ],
      ),
    );

    if (result == 'edit') {
      final changed = await _showMyThemeEditDialog(theme);
      if (changed == true) {
        _refreshMyThemes();
      }
    } else if (result == 'delete_all') {
      if (!mounted) return;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('전체 삭제 확인'),
          content: Text('"${theme.nameKo}" 단어장 전체를 삭제할까요?\n(되돌릴 수 없습니다)'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('삭제', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      if (confirm == true) {
        // 오답풀이: 해당 단어장 기록 정리 (고아 문항·잘못된 테마 참조 방지)
        final removedWrong = await ref
            .read(wordWrongRepositoryProvider)
            .removeByThemeId(theme.id);
        await wordRepository.deleteUserWordTheme(theme.id);
        ref.read(wordWrongRefreshProvider.notifier).refresh();
        _refreshMyThemes();
        if (mounted) {
          final wrongNote = removedWrong > 0
              ? ' · 오답풀이 $removedWrong개도 정리됨'
              : '';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"${theme.nameKo}" 단어장이 삭제되었습니다$wrongNote')),
          );
        }
      }
    }
  }

  Future<bool?> _showMyThemeEditDialog(WordTheme theme) async {
    if (!mounted) return false;
    List<WordEntry> editableWords = List<WordEntry>.from(theme.words);
    final originalEns = theme.words
        .map((w) => w.en.toLowerCase().trim())
        .toSet();

    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            Future<void> addWord() async {
              final enCtrl = TextEditingController();
              final koCtrl = TextEditingController();
              final added = await showDialog<bool>(
                context: context,
                builder: (dialogCtx) => AlertDialog(
                  title: const Text('단어 추가'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: enCtrl,
                        decoration: const InputDecoration(labelText: '영어 단어'),
                        autofocus: true,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: koCtrl,
                        decoration: const InputDecoration(labelText: '한국어 뜻'),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx, false),
                      child: const Text('취소'),
                    ),
                    TextButton(
                      onPressed: () {
                        if (enCtrl.text.trim().isNotEmpty) {
                          Navigator.pop(dialogCtx, true);
                        }
                      },
                      child: const Text('추가'),
                    ),
                  ],
                ),
              );
              if (added == true && enCtrl.text.trim().isNotEmpty) {
                final newEntry = WordEntry(
                  en: enCtrl.text.trim(),
                  ko: koCtrl.text.trim().isNotEmpty
                      ? koCtrl.text.trim()
                      : enCtrl.text.trim(),
                );
                setDialog(() {
                  editableWords.add(newEntry);
                });
              }
            }

            return AlertDialog(
              title: Text('편집: ${theme.nameKo} (${editableWords.length}단어)'),
              content: SizedBox(
                width: double.maxFinite,
                height: 420, // 3열 그리드에 맞춰 높이 확보 + 기존 스타일 호환
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 3열 그리드 (스크롤 가능) - 앱 전체 스타일(어두운 카드, 흰색/앰버 톤, 얇은 보더, rounded) 맞춤
                    Expanded(
                      child: editableWords.isEmpty
                          ? const Center(
                              child: Text(
                                '단어가 없습니다.\n"단어 추가"를 눌러 새 단어를 입력하세요.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : Builder(
                              builder: (gridCtx) {
                                final isTablet =
                                    deviceLayoutOf(gridCtx) ==
                                    DeviceLayout.tablet;
                                return GridView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 6,
                                        mainAxisSpacing: 6,
                                        // 태블릿: 단어 버튼 세로 여유 (오버플로우 방지)
                                        childAspectRatio: isTablet ? 0.78 : 1.0,
                                      ),
                                  itemCount: editableWords.length,
                                  itemBuilder: (c, i) {
                                    final w = editableWords[i];
                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: isTablet ? 8 : 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.04,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: Colors.white24,
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          WordPriorityStars(
                                            priority: w.priority,
                                            size: 11,
                                          ),
                                          SizedBox(height: isTablet ? 4 : 2),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  w.en,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => setDialog(
                                                  () =>
                                                      editableWords.removeAt(i),
                                                ),
                                                child: const Icon(
                                                  Icons.close,
                                                  size: 13,
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: isTablet ? 2 : 1),
                                          Text(
                                            w.ko,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 10,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 10),
                    // 하단 버튼 - 앱 스타일(StarBurstButton + red Outlined)로 통일
                    Row(
                      children: [
                        Expanded(
                          child: StarBurstButton(
                            onPressed: addWord,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: const Text(
                              '단어 추가',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (dCtx) => AlertDialog(
                                  title: const Text('전체 삭제'),
                                  content: const Text('현재 편집 중인 모든 단어를 삭제할까요?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dCtx, false),
                                      child: const Text('취소'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dCtx, true),
                                      child: const Text(
                                        '삭제',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (ok == true) {
                                setDialog(() => editableWords.clear());
                              }
                            },
                            icon: const Icon(Icons.delete_sweep, size: 16),
                            label: const Text(
                              '전체 삭제',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(color: Colors.redAccent),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('취소'),
                ),
                TextButton(
                  onPressed: () async {
                    final edited = WordTheme(
                      id: theme.id,
                      gradeBand: theme.gradeBand,
                      nameKo: theme.nameKo,
                      nameEn: theme.nameEn,
                      words: editableWords,
                      groups: theme.groups,
                    );
                    // 삭제된 단어 → 오답풀이에서 제거 (남은 단어만 유지)
                    final remaining = editableWords
                        .map((w) => w.en.toLowerCase().trim())
                        .where((e) => e.isNotEmpty)
                        .toSet();
                    final dropped = originalEns.difference(remaining);
                    if (dropped.isNotEmpty ||
                        remaining.length < originalEns.length) {
                      await ref
                          .read(wordWrongRepositoryProvider)
                          .pruneThemeToRemainingWords(
                            themeId: theme.id,
                            remainingEnglishWords: editableWords.map(
                              (w) => w.en,
                            ),
                          );
                      ref.read(wordWrongRefreshProvider.notifier).refresh();
                    }
                    await wordRepository.saveUserWordTheme(edited);
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _refreshMyThemes() {
    wordRepository.clearCache();
    setState(() {
      _themesFuture = wordRepository.loadThemes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    ref.watch(wordWrongRefreshProvider);

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomEnglish);
      },
      child: WordLibraryBackground(
        backdrop: WordLibraryBackdrop.hall,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: WordLibraryPalette.panel(0.55),
            foregroundColor: WordLibraryPalette.parchment,
            surfaceTintColor: Colors.transparent,
            leading: StarBurstButton(
              onPressed: () {
                if (_practiceSelecting) {
                  _cancelPracticeSelect();
                  return;
                }
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.classroomEnglish);
                }
              },
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.arrow_back, size: 20),
            ),
            title: Text(
              _practiceSelecting
                  ? '종합테스트 (${_practiceSelectedIds.length})'
                  : _myEditing
                  ? '단어장 편집'
                  : l10n.wordTrainingTitle,
            ),
            actions: [
              const WalletStarAppBarAction(focus: StarKind.blue),
              if (_practiceSelecting)
                TextButton(
                  onPressed: _cancelPracticeSelect,
                  child: const Text(
                    '닫기',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (_myEditing)
                TextButton(
                  onPressed: () {
                    setState(() => _myEditing = false);
                  },
                  child: const Text(
                    '닫기',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              // 나의 단어장 탭: 종합테스트 옆 편집 버튼
              if (_selectedWordTab == 'my' && !_practiceSelecting)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: StarBurstButton(
                    onPressed: _toggleMyEditing,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    borderRadius: 10,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _myEditing
                              ? Icons.check_circle_outline
                              : Icons.edit_note_outlined,
                          size: 18,
                          color: _myEditing
                              ? WordLibraryPalette.sage
                              : WordLibraryPalette.gold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _myEditing ? '편집완료' : '단어장 편집',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: _myEditing
                                ? WordLibraryPalette.sage
                                : WordLibraryPalette.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_selectedWordTab != 'wrong')
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: StarBurstButton(
                    onPressed: _myEditing
                        ? null
                        : () => unawaited(_onComprehensiveTestPressed()),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    borderRadius: 10,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _practiceSelecting
                              ? Icons.check_circle_outline
                              : Icons.quiz_outlined,
                          size: 18,
                          color: _practiceSelecting
                              ? WordLibraryPalette.sage
                              : WordLibraryPalette.moon,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _practiceSelecting ? '선택완료' : '종합테스트',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: _practiceSelecting
                                ? WordLibraryPalette.sage
                                : WordLibraryPalette.moon,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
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
                                context.go(AppRoutes.classroomEnglish);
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

                // 카테고리 필터: 초급/중급/고급/나의 단어장/오답풀기
                final displayThemes = _filterDisplayThemes(allThemes);
                final isConjTab = _isMiddleConjugation;
                final isWrongTab = _selectedWordTab == 'wrong';

                final tabWordCount = displayThemes.fold<int>(
                  0,
                  (s, t) => s + t.words.length,
                );

                final scoreRepo = ref.read(wordScoreRepositoryProvider);
                final prefs = ref.read(sharedPreferencesProvider);
                final unlockAll = ContentProgression.unlockAll(prefs);
                final directUnlocks = ContentProgression.directUnlockIds(prefs);
                final bestRecords = scoreRepo.recordsForThemes(
                  displayThemes.map((t) => t.id),
                );

                final themePanel = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isWrongTab)
                      const Expanded(child: WordWrongPoolPanel())
                    else ...[
                      _WordTreeGuide(
                        tab: _selectedWordTab,
                        highSub: _highSub,
                        middleSub: _middleSub,
                        themeCount: displayThemes.length,
                        wordCount: tabWordCount,
                      ),
                      SizedBox(height: scaledSpacing(context, 8)),

                      // 고급 선택 시 고1/고2/고3 모의고사 서브 탭
                      if (_selectedWordTab == 'high')
                        WordBookmarkTabs<String>(
                          key: const Key('english-word-high-sub-tabs'),
                          values: const ['all', 'h1', 'h2', 'h3'],
                          selected: _highSub,
                          accent: WordLibraryPalette.violet,
                          labelFor: (v) => switch (v) {
                            'h1' => '고1 모의',
                            'h2' => '고2 모의',
                            'h3' => '고3 모의',
                            _ => '전체',
                          },
                          onSelected: (v) {
                            setState(() {
                              _highSub = v;
                              _practiceSelecting = false;
                              _practiceSelectedIds.clear();
                            });
                          },
                        ),
                      if (_selectedWordTab == 'high')
                        SizedBox(height: scaledSpacing(context, 8)),

                      // 종합테스트 선택 모드 안내 (닫기는 AppBar)
                      if (_practiceSelecting)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: scaledSpacing(context, 6),
                          ),
                          child: WordLibraryNotice(
                            icon: Icons.checklist_rtl,
                            text:
                                '테스트할 단어 목록을 선택해주세요 · '
                                '선택 ${_practiceSelectedIds.length}개',
                            accent: WordLibraryPalette.moon,
                          ),
                        )
                      else if (_myEditing)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: scaledSpacing(context, 6),
                          ),
                          child: const WordLibraryNotice(
                            icon: Icons.edit_note,
                            text: '편집할 단어장을 탭하세요 · 단어 삭제·추가·단어장 전체 삭제',
                            accent: WordLibraryPalette.gold,
                          ),
                        )
                      else if (isConjTab)
                        const Text(
                          '동사 3단변화 · AAA / ABB / ABC / ABA / AAC',
                          style: TextStyle(color: Colors.white70),
                        )
                      else
                        Text(
                          '$tabWordCount words · ${displayThemes.length} themes'
                          ' · 완료 ${displayThemes.where((t) => bestRecords[t.id] != null).length}',
                          style: TextStyle(
                            color: WordLibraryPalette.textOnDarkMuted(),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      SizedBox(height: scaledSpacing(context, 8)),
                      Expanded(
                        child: isConjTab
                            ? FutureBuilder<List<VerbConjugationTheme>>(
                                future: _conjThemesFuture,
                                builder: (context, conjSnap) {
                                  if (conjSnap.hasError) {
                                    return Center(
                                      child: Text(
                                        l10n.levelNotFound,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    );
                                  }
                                  if (!conjSnap.hasData) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }
                                  final conjThemes = conjSnap.data!;
                                  if (conjThemes.isEmpty) {
                                    return Center(
                                      child: Text(
                                        l10n.tabComingSoon,
                                        style: const TextStyle(
                                          color: Colors.white54,
                                        ),
                                      ),
                                    );
                                  }
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      StarBurstButton(
                                        onPressed: () => context.push(
                                          AppRoutes.verbConjIntro,
                                        ),
                                        backgroundColor: WordLibraryPalette.moon
                                            .withValues(alpha: 0.22),
                                        borderColor: WordLibraryPalette.moon
                                            .withValues(alpha: 0.65),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: scaledSpacing(
                                            context,
                                            12,
                                          ),
                                          vertical: scaledSpacing(context, 10),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.menu_book_rounded,
                                              color: WordLibraryPalette.moon,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '3단변화 인트로 · 왜 필요할까?',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: scaledFont(
                                                        context,
                                                        13,
                                                      ),
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '원형·과거·분사를 왜 배우는지, 다섯 구조 한눈에',
                                                    style: TextStyle(
                                                      fontSize: scaledFont(
                                                        context,
                                                        11,
                                                      ),
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.75,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Icon(
                                              Icons.chevron_right,
                                              color: Colors.white54,
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: scaledSpacing(context, 10),
                                      ),
                                      Expanded(
                                        child: _ConjugationThemeGrid(
                                          themes: conjThemes,
                                          columnCount: 3,
                                          selectionMode: _practiceSelecting,
                                          selectedIds: _practiceSelectedIds,
                                          onThemeTap: _openConjugationTheme,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              )
                            : displayThemes.isEmpty
                            ? Center(
                                child: Text(
                                  l10n.tabComingSoon,
                                  style: const TextStyle(color: Colors.white54),
                                ),
                              )
                            : _ThemeSelectionGrid(
                                themes: displayThemes,
                                locale: locale,
                                bestRecords: bestRecords,
                                unlockAll: unlockAll,
                                scoreRepo: scoreRepo,
                                directUnlocks: directUnlocks,
                                spineColor: WordLibraryPalette.spineFor(
                                  _selectedWordTab,
                                ),
                                columnCount: 0,
                                selectionMode: _practiceSelecting,
                                selectedIds: _practiceSelectedIds,
                                onThemeTap: (theme) {
                                  if (_practiceSelecting) {
                                    _togglePracticeTheme(theme);
                                  } else if (_myEditing &&
                                      (theme.id.startsWith('my_') ||
                                          theme.id.startsWith('user_'))) {
                                    unawaited(_onMyThemeEditTap(theme));
                                  } else {
                                    unawaited(
                                      _onThemeTapLockedAware(
                                        theme,
                                        displayThemes,
                                        unlockAll: unlockAll,
                                        scores: scoreRepo,
                                        directUnlocks: directUnlocks,
                                      ),
                                    );
                                  }
                                },
                                onThemeLongPress: (theme) {
                                  if (_practiceSelecting || _myEditing) {
                                    return;
                                  }
                                  if (theme.id.startsWith('my_') ||
                                      theme.id.startsWith('user_')) {
                                    _showMyThemeContextMenu(theme);
                                  }
                                },
                                highlightEditMode: _myEditing,
                              ),
                      ),
                    ],
                  ],
                );

                return Padding(
                  padding: responsivePadding(context),
                  child: Container(
                    padding: EdgeInsets.all(scaledSpacing(context, 10)),
                    decoration: BoxDecoration(
                      color: WordLibraryPalette.panel(0.72),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: WordLibraryPalette.gold.withValues(alpha: 0.45),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: (MediaQuery.sizeOf(context).width * 0.13)
                              .clamp(scaled(context, 96), scaled(context, 160))
                              .toDouble(),
                          child: _buildWordCategoryRail(context),
                        ),
                        SizedBox(width: scaledSpacing(context, 12)),
                        Expanded(child: themePanel),
                      ],
                    ),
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

/// 서가 층 레일. 초급 1층 → 중급 2층 → 고급 3층, 그 아래 개인·복습 서가.
class _WordCategoryRail extends StatelessWidget {
  const _WordCategoryRail({
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onTap,
  });

  final List<String> values;
  final String selected;
  final String Function(String) labelFor;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      thumbVisibility: values.length > 4,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: scaledSpacing(context, 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final value in values) ...[
              _WordCategoryRailItem(
                key: Key('english-word-category-$value'),
                tab: value,
                label: labelFor(value),
                selected: selected == value,
                onTap: () => onTap(value),
              ),
              SizedBox(height: scaledSpacing(context, 6)),
            ],
          ],
        ),
      ),
    );
  }
}

class _WordCategoryRailItem extends StatelessWidget {
  const _WordCategoryRailItem({
    super.key,
    required this.tab,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String tab;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  String? get _floor => switch (tab) {
    'elementary' => '1층 서가',
    'middle' => '2층 서가',
    'high' => '3층 서가',
    'my' => '개인 서가',
    'wrong' => '복습 서가',
    _ => null,
  };

  IconData get _icon => switch (tab) {
    'elementary' => Icons.menu_book_outlined,
    'middle' => Icons.library_books_outlined,
    'high' => Icons.auto_stories_outlined,
    'my' => Icons.bookmark_outline,
    'wrong' => Icons.replay_outlined,
    _ => Icons.book_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final spine = WordLibraryPalette.spineFor(tab);
    final floor = _floor;
    return Material(
      color: selected
          ? WordLibraryPalette.parchment
          : WordLibraryPalette.midnight.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            scaledSpacing(context, 4),
            scaledSpacing(context, 8),
            scaledSpacing(context, 5),
            scaledSpacing(context, 8),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? WordLibraryPalette.gold
                  : WordLibraryPalette.gold.withValues(alpha: 0.22),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              // 책등 띠
              Container(
                width: scaledSpacing(context, 4),
                height: scaled(context, 30),
                margin: EdgeInsets.only(right: scaledSpacing(context, 5)),
                decoration: BoxDecoration(
                  color: selected ? spine : spine.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _icon,
                      size: scaledFont(context, 14),
                      color: selected
                          ? WordLibraryPalette.ink
                          : WordLibraryPalette.goldLight,
                    ),
                    SizedBox(height: scaledSpacing(context, 2)),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? WordLibraryPalette.ink
                            : WordLibraryPalette.textOnDark,
                        fontSize: scaledFont(context, 12),
                        fontWeight: selected
                            ? FontWeight.w900
                            : FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    if (floor != null)
                      Text(
                        floor,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? WordLibraryPalette.inkSoft
                              : WordLibraryPalette.textOnDarkMuted(0.55),
                          fontSize: scaledFont(context, 9),
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiddleSubmenuTile extends StatelessWidget {
  const _MiddleSubmenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: WordLibraryPalette.moon),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white60, fontSize: 12),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: WordLibraryPalette.sage)
          : const Icon(Icons.chevron_right, color: Colors.white54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

/// 단어장 카드 전체를 빠뜨리지 않도록 현재 선택 경로를 항상 보여 주는 안내 줄.
/// 실제 단어장 카드는 아래 그리드에 그대로 남아 있어 기존 데이터·진도를 보존한다.
class _WordTreeGuide extends StatelessWidget {
  const _WordTreeGuide({
    required this.tab,
    required this.highSub,
    required this.middleSub,
    required this.themeCount,
    required this.wordCount,
  });

  final String tab;
  final String highSub;
  final String middleSub;
  final int themeCount;
  final int wordCount;

  String get _root => switch (tab) {
    'elementary' => '초급 어휘',
    'middle' => '중급 어휘',
    'high' => '고급 어휘',
    'my' => '나의 단어장',
    'wrong' => '오답풀기',
    _ => '단어학습소',
  };

  String get _branch {
    if (tab == 'high') {
      return switch (highSub) {
        'h1' => '고1 모의고사',
        'h2' => '고2 모의고사',
        'h3' => '고3 모의고사',
        _ => '고1·고2·고3 전체',
      };
    }
    if (tab == 'middle') {
      return switch (middleSub) {
        'conjugation' => '동사 3단변화',
        'affix' => '접두·접미어 단어장',
        _ => '중급 테마별 단어장',
      };
    }
    if (tab == 'my') return '사용자 단어장 전체';
    if (tab == 'wrong') return '다시 풀어 볼 단어 모음';
    return '학습 순서에 따라 이어지는 단어장';
  }

  @override
  Widget build(BuildContext context) {
    const ink = WordLibraryPalette.goldLight;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: WordLibraryPalette.midnight.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: WordLibraryPalette.gold.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_library_outlined, color: ink, size: 18),
          const SizedBox(width: 7),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _root,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const TextSpan(
                    text: '  ›  ',
                    style: TextStyle(color: Colors.white54),
                  ),
                  TextSpan(
                    text: _branch,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$themeCount개 단어장 · $wordCount단어',
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// 3단변화 단어장(AAA/ABB/ABC) 카드 그리드
class _ConjugationThemeGrid extends StatelessWidget {
  const _ConjugationThemeGrid({
    required this.themes,
    required this.columnCount,
    required this.onThemeTap,
    this.selectionMode = false,
    this.selectedIds = const {},
  });

  final List<VerbConjugationTheme> themes;
  final int columnCount;
  final ValueChanged<VerbConjugationTheme> onThemeTap;
  final bool selectionMode;
  final Set<String> selectedIds;

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final isTablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    // 가로모드: 카드 세로 압축 / 태블릿: 폰트 배율 대응해 높이 여유
    final extent = scaled(
      context,
      isTablet ? (isLandscape ? 100.0 : 128.0) : (isLandscape ? 72.0 : 96.0),
    );

    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const ClampingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        crossAxisSpacing: scaled(context, 8),
        mainAxisSpacing: scaled(context, 8),
        mainAxisExtent: extent,
      ),
      itemCount: themes.length,
      itemBuilder: (context, index) {
        final theme = themes[index];
        final selected = selectionMode && selectedIds.contains(theme.id);
        return StarBurstButton(
          onPressed: () => onThemeTap(theme),
          backgroundColor: selected
              ? WordLibraryPalette.sage.withValues(alpha: 0.28)
              : WordLibraryPalette.violet.withValues(alpha: 0.22),
          borderColor: selected
              ? WordLibraryPalette.sage.withValues(alpha: 0.9)
              : WordLibraryPalette.violet.withValues(alpha: 0.65),
          padding: EdgeInsets.symmetric(
            horizontal: scaledSpacing(context, 12),
            vertical: scaledSpacing(
              context,
              isTablet ? (isLandscape ? 8 : 12) : (isLandscape ? 6 : 10),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (selectionMode) ...[
                    Icon(
                      selected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: scaledFont(context, 16),
                      color: selected
                          ? WordLibraryPalette.sage
                          : Colors.white54,
                    ),
                    SizedBox(width: scaledSpacing(context, 6)),
                  ],
                  Expanded(
                    child: Text(
                      theme.nameKo,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: scaledFont(context, isLandscape ? 13 : 14),
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: isLandscape ? 2 : 4),
              Text(
                theme.subtitleKo,
                maxLines: isLandscape && !isTablet ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: scaledFont(context, isLandscape ? 10 : 11),
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      theme.pattern.labelKo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: scaledFont(context, 11),
                        color: selected
                            ? WordLibraryPalette.sage
                            : WordLibraryPalette.violetLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${theme.count}',
                    style: TextStyle(fontSize: scaledFont(context, 12)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 학년 탭(초급·중급·고급) 너비에 맞춰 N열 배치, 넘치면 세로 스크롤
class _ThemeSelectionGrid extends StatelessWidget {
  const _ThemeSelectionGrid({
    required this.themes,
    required this.locale,
    required this.bestRecords,
    required this.columnCount,
    required this.onThemeTap,
    required this.directUnlocks,
    this.unlockAll = false,
    this.scoreRepo,
    this.onThemeLongPress,
    this.selectionMode = false,
    this.selectedIds = const {},
    this.highlightEditMode = false,
    this.spineColor = WordLibraryPalette.moon,
  });

  static const _spacing = 8.0;

  /// 소주제 병기 시 2~3줄 여유 (가로:세로). 값이 작을수록 카드가 더 큼(세로 김).
  static const _targetAspectPhone = 1.65;

  /// 태블릿은 폰트 배율(2x)로 줄이 커져 오버플로우 나기 쉬움 → 세로를 더 확보
  static const _targetAspectTablet = 1.12;

  final List<WordTheme> themes;
  final String locale;
  final Map<String, WordBestRecord?> bestRecords;
  final bool unlockAll;
  final WordScoreRepository? scoreRepo;
  final int columnCount;
  final ValueChanged<WordTheme> onThemeTap;
  final Set<String> directUnlocks;
  final ValueChanged<WordTheme>? onThemeLongPress;
  final bool selectionMode;
  final Set<String> selectedIds;

  /// 나의 단어장 편집 모드 — 카드 테두리 강조
  final bool highlightEditMode;

  /// 현재 서가 층의 책등 색.
  final Color spineColor;

  /// [columnCount]가 0이면 화면 폭과 글자 크기로 열 수를 정한다(3~5열).
  int _columnsFor(BuildContext context, double maxWidth) {
    if (columnCount > 0) return columnCount;
    final cardMin = scaledFont(context, 12) * 10;
    return (maxWidth / cardMin).floor().clamp(3, 5);
  }

  ({double cellW, double cellH, double gridWidth, int columns}) _metrics(
    BuildContext context,
    double maxWidth,
  ) {
    final isTablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final spacing = scaled(context, _spacing);
    final columns = _columnsFor(context, maxWidth);
    final cellW = (maxWidth - spacing * (columns - 1)) / columns;
    final targetAspect = isTablet ? _targetAspectTablet : _targetAspectPhone;
    // 태블릿: 제목+소주제(최대 2줄)+하단 줄 기준 최소 높이
    final minCellH = scaled(context, isTablet ? 104 : 60);
    final byAspect = cellW / targetAspect;
    final cellH = byAspect > minCellH ? byAspect : minCellH;
    final gridWidth = cellW * columns + spacing * (columns - 1);
    return (cellW: cellW, cellH: cellH, gridWidth: gridWidth, columns: columns);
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
                crossAxisCount: metrics.columns,
                crossAxisSpacing: scaled(context, _spacing),
                mainAxisSpacing: scaled(context, _spacing),
                mainAxisExtent: metrics.cellH,
              ),
              itemCount: themes.length,
              itemBuilder: (context, index) {
                final theme = themes[index];
                final record = bestRecords[theme.id];
                final selected =
                    selectionMode && selectedIds.contains(theme.id);

                final isMy =
                    theme.id.startsWith('my_') || theme.id.startsWith('user_');
                final unlocked =
                    unlockAll ||
                    directUnlocks.contains(theme.id) ||
                    isMy ||
                    scoreRepo == null ||
                    ContentProgression.isUnlockedSkippingInactive(
                      index: index,
                      length: themes.length,
                      unlockAll: false,
                      isActive: (i) {
                        final id = themes[i].id;
                        return !(id.startsWith('my_') ||
                            id.startsWith('user_'));
                      },
                      isCleared: (i) => scoreRepo!.isThemeCleared(themes[i].id),
                    );
                final score = record?.score.clamp(0, 100) ?? 0;
                final cardBg = selected
                    ? WordLibraryPalette.moonLight
                    : (highlightEditMode && isMy)
                    ? WordLibraryPalette.goldLight
                    : unlocked
                    ? WordLibraryPalette.parchment
                    : WordLibraryPalette.parchmentDim;
                final cardBorder = selected
                    ? WordLibraryPalette.moon
                    : (highlightEditMode && isMy)
                    ? WordLibraryPalette.gold
                    : record?.grade != null
                    ? WordLibraryPalette.gold.withValues(alpha: 0.8)
                    : WordLibraryPalette.ink.withValues(alpha: 0.25);
                final spine = unlocked ? spineColor : WordLibraryPalette.locked;
                Widget card = StarBurstButton(
                  onPressed: () => onThemeTap(theme),
                  backgroundColor: cardBg,
                  borderColor: cardBorder,
                  padding: EdgeInsets.zero,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 책등
                      Container(
                        width: scaledSpacing(context, 6),
                        decoration: BoxDecoration(
                          color: spine,
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(8),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            scaledSpacing(context, 6),
                            scaledSpacing(context, 5),
                            scaledSpacing(context, 6),
                            scaledSpacing(context, 5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  // 접속사 1
                                  // 등위 접속사  ← 줄바꿈 소주제 (and/but 등 제외)
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        theme.displayNameForHub(locale),
                                        textAlign: TextAlign.left,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: scaledFont(context, 13),
                                          height: 1.15,
                                          color: WordLibraryPalette.ink,
                                        ),
                                      ),
                                      if (theme.hubSubtitleForLocale(locale) !=
                                          null) ...[
                                        SizedBox(
                                          height: scaledSpacing(context, 2),
                                        ),
                                        Text(
                                          theme.hubSubtitleForLocale(locale)!,
                                          textAlign: TextAlign.left,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: scaledFont(context, 10),
                                            height: 1.15,
                                            color: WordLibraryPalette.inkSoft,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              if (!unlocked)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      size: scaledFont(context, 12),
                                      color: WordLibraryPalette.inkSoft,
                                    ),
                                    SizedBox(width: scaledSpacing(context, 3)),
                                    Expanded(
                                      child: Text(
                                        '앞 단어장 시험을 마치면 열려요',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: scaledFont(context, 9),
                                          fontWeight: FontWeight.w700,
                                          color: WordLibraryPalette.inkSoft,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: score / 100,
                                    minHeight: scaledSpacing(context, 4),
                                    backgroundColor: WordLibraryPalette.ink
                                        .withValues(alpha: 0.1),
                                    valueColor: AlwaysStoppedAnimation(
                                      record == null
                                          ? spineColor
                                          : WordLibraryPalette.gold,
                                    ),
                                  ),
                                ),
                                SizedBox(height: scaledSpacing(context, 3)),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        record == null
                                            ? '${theme.words.length} words'
                                            : '${theme.words.length} words · 최고 $score점',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: scaledFont(context, 10),
                                          fontWeight: FontWeight.w600,
                                          color: WordLibraryPalette.inkSoft,
                                        ),
                                      ),
                                    ),
                                    if (selectionMode)
                                      Icon(
                                        selected
                                            ? Icons.check_circle
                                            : Icons.circle_outlined,
                                        size: scaledFont(context, 16),
                                        color: selected
                                            ? WordLibraryPalette.moon
                                            : WordLibraryPalette.inkSoft,
                                      )
                                    else if (record?.grade != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: WordLibraryPalette.ink,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: WordLibraryPalette.gold,
                                            width: 1.2,
                                          ),
                                        ),
                                        child: Text(
                                          record!.grade!.label,
                                          style: TextStyle(
                                            fontSize: scaledFont(context, 11),
                                            fontWeight: FontWeight.w900,
                                            color: WordLibraryPalette.goldLight,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                if (isMy && onThemeLongPress != null) {
                  card = GestureDetector(
                    onLongPress: () => onThemeLongPress!(theme),
                    child: card,
                  );
                }

                if (!unlocked) {
                  card = Opacity(opacity: 0.72, child: card);
                }
                return card;
              },
            ),
          ),
        );
      },
    );
  }
}
