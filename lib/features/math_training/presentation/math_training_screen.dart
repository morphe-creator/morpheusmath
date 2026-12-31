import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_tab_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/math_training/presentation/widgets/gamification_header.dart';

enum MathTrainingTab {
  numbersAndExpressions,
  equations,
  functions,
  probability,
  geometry,
  sequences,
  matrices,  // 고등 행렬 탭
  sets,      // 집합·명제 (공수2)
  calculus,  // 고등 미적분 (극한·미분·적분)
}

extension on MathTrainingTab {
  MathSkillTab get skillTab => switch (this) {
    MathTrainingTab.numbersAndExpressions =>
      MathSkillTab.numbersAndExpressions,
    MathTrainingTab.equations => MathSkillTab.equations,
    MathTrainingTab.functions => MathSkillTab.functions,
    MathTrainingTab.probability => MathSkillTab.probability,
    MathTrainingTab.geometry => MathSkillTab.geometry,
    MathTrainingTab.sequences => MathSkillTab.sequences,
    MathTrainingTab.matrices => MathSkillTab.matrices,
    MathTrainingTab.sets => MathSkillTab.sets,
    MathTrainingTab.calculus => MathSkillTab.calculus,
  };

  bool get hasSkillTree => switch (this) {
    MathTrainingTab.numbersAndExpressions => true,
    MathTrainingTab.equations => true,
    MathTrainingTab.functions => true,
    MathTrainingTab.probability => true,
    MathTrainingTab.geometry => true,
    MathTrainingTab.sequences => true,
    MathTrainingTab.matrices => true,
    MathTrainingTab.sets => true,
    MathTrainingTab.calculus => true,
  };

  String label(AppLocalizations l10n) => switch (this) {
    MathTrainingTab.numbersAndExpressions => l10n.tabNumbersAndExpressions,
    MathTrainingTab.equations => l10n.tabEquations,
    MathTrainingTab.functions => l10n.tabFunctions,
    MathTrainingTab.probability => l10n.tabProbability,
    MathTrainingTab.geometry => l10n.tabGeometry,
    MathTrainingTab.sequences => l10n.tabSequences,
    MathTrainingTab.matrices => l10n.tabMatrices,
    MathTrainingTab.sets => l10n.tabSets,
    MathTrainingTab.calculus => l10n.tabCalculus,
  };
}

class MathTrainingScreen extends ConsumerStatefulWidget {
  const MathTrainingScreen({super.key});

  @override
  ConsumerState<MathTrainingScreen> createState() => _MathTrainingScreenState();
}

class _MathTrainingScreenState extends ConsumerState<MathTrainingScreen> {
  MathTrainingTab _selectedTab = MathTrainingTab.numbersAndExpressions;
  CurriculumProgressTab _progressTab = CurriculumProgressTab.middle1Term1;
  var _byProgress = false;

  static const _browseKey = 'math_browse_by_progress';

  @override
  void initState() {
    super.initState();
    // Start background music for the entire learning session (respect user setting)
    Future.microtask(() {
      if (!mounted || !(ref.read(googleAccountProvider)?.isAdmin ?? false)) return;
      if (ref.read(backgroundMusicEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).startBackground());
      }
      final prefs = ref.read(sharedPreferencesProvider);
      final stored = prefs.getBool(_browseKey) ?? false;
      if (stored && mounted) {
        setState(() => _byProgress = true);
      }
      // 초1~초6 학습자는 진도별 보기에서 자기 학년 탭을 먼저 보여 준다.
      final gradeTab = _progressTabForLearnerGrade(
        ref.read(learnerGradeRepositoryProvider).load(),
      );
      if (gradeTab != null && mounted) {
        setState(() => _progressTab = gradeTab);
      }
    });
  }

  static CurriculumProgressTab? _progressTabForLearnerGrade(
    LearnerGradeChoice? grade,
  ) => switch (grade) {
    LearnerGradeChoice.e1 => CurriculumProgressTab.elementary1,
    LearnerGradeChoice.e2 => CurriculumProgressTab.elementary2,
    LearnerGradeChoice.e3 => CurriculumProgressTab.elementary3,
    LearnerGradeChoice.e4 => CurriculumProgressTab.elementary4,
    LearnerGradeChoice.e5 => CurriculumProgressTab.elementary5,
    LearnerGradeChoice.e6 => CurriculumProgressTab.elementary6,
    _ => null,
  };

  /// 진도별 보기에서 고른 초등 학년에 새 개념정리·연산 과정이 있으면 그 학년.
  int? get _elementaryCourseGrade {
    final g = _progressTab.elementaryGrade;
    if (g == null || ElemCourses.forGrade(g) == null) return null;
    return g;
  }

  /// 진도별 보기에서 중1 탭이면 중1 개념학습 과정(grade 7). 기존 M-* 연산 트리는 그대로 아래에 둔다.
  int? get _middleCourseGrade {
    final isMiddle1 = _progressTab == CurriculumProgressTab.middle1Term1 ||
        _progressTab == CurriculumProgressTab.middle1Term2;
    return isMiddle1 && ElemCourses.forGrade(7) != null ? 7 : null;
  }

  Future<void> _setByProgress(bool value) async {
    if (_byProgress == value) return;
    setState(() => _byProgress = value);
    await ref.read(sharedPreferencesProvider).setBool(_browseKey, value);
  }

  @override
  Widget build(BuildContext context) {
    // Nested historical quiz routes can build this parent. Never expose its old hub
    // to ordinary accounts even when a legacy quiz is still supported.
    if (!(ref.watch(googleAccountProvider)?.isAdmin ?? false)) {
      return Scaffold(
        key: const ValueKey('legacy-math-developer-only'),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.classroomMath),
            child: const Text('수학학습실로 돌아가기'),
          ),
        ),
      );
    }
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomMath);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: const Color(0xFF1B3A22),
            foregroundColor: const Color(0xFFF6EED4),
            leading: StarBurstButton(
              scale: ButtonScale.small,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.classroomMath);
                }
              },
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.arrow_back, size: 18),
            ),
            title: Row(
              children: [
                Flexible(
                  flex: 2,
                  child: Text(
                    l10n.mathTrainingTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: Row(
                    children: [
                      Expanded(
                        child: _MathStarGradeConsumeHint(
                          text: l10n.mathStarGradeNoConsumeHint,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const _SkillTreeFontScaleControls(),
                    ],
                  ),
                ),
              ],
            ),
            actions: const [
              WalletStarAppBarAction(focus: StarKind.blue),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Combined top bar: Gamification stats + category tabs between XP and Stars
                // This saves vertical space (important for landscape on height-constrained devices)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Row(
                    children: [
                      _BrowseModeChip(
                        label: '개념별 보기',
                        selected: !_byProgress,
                        onTap: () => unawaited(_setByProgress(false)),
                      ),
                      const SizedBox(width: 8),
                      _BrowseModeChip(
                        label: '진도별 보기',
                        selected: _byProgress,
                        onTap: () => unawaited(_setByProgress(true)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _byProgress
                              ? '개념정리의 개선작업을 진행중입니다!'
                              : '개념정리의 개선작업을 진행중입니다!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontSize: scaledFont(context, 11),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                GamificationHeader(
                  middle: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_byProgress) ...[
                          for (final tab in CurriculumProgressTab.values)
                            if (CurriculumProgressTree.lanesFor(tab).isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: _TopTab(
                                  label: tab.labelKo,
                                  isSelected: _progressTab == tab,
                                  onTap: () =>
                                      setState(() => _progressTab = tab),
                                ),
                              ),
                        ] else ...[
                          for (final tab in MathTrainingTab.values)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              child: _TopTab(
                                label: tab.label(l10n),
                                isSelected: _selectedTab == tab,
                                onTap: () =>
                                    setState(() => _selectedTab = tab),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (_byProgress && _elementaryCourseGrade != null)
                  _ElementaryCourseBanner(grade: _elementaryCourseGrade!),
                if (_byProgress && _middleCourseGrade != null)
                  _ElementaryCourseBanner(grade: _middleCourseGrade!),
                // Main content area (left buttons + tree)
                Expanded(
                  child: _byProgress
                      ? SkillTreeTabPanel(
                          key: ValueKey('progress_${_progressTab.name}'),
                          tab: MathSkillTab.numbersAndExpressions,
                          l10n: l10n,
                          lockGradeBand: _progressTab.gradeBand,
                          hideGradeSelect: true,
                          lanes: CurriculumProgressTree.lanesFor(_progressTab),
                        )
                      : _TabContentPanel(
                          tab: _selectedTab,
                          l10n: l10n,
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

class _MathStarGradeConsumeHint extends StatelessWidget {
  const _MathStarGradeConsumeHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(Icons.star_rounded, size: 14, color: Colors.amber.shade200),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: scaledFont(context, 10),
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillTreeFontScaleControls extends ConsumerWidget {
  const _SkillTreeFontScaleControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(mathSkillTreeFontScaleProvider);
    final canDecrease = scale > kMathSkillTreeFontScaleMin + 0.001;
    final canIncrease = scale < kMathSkillTreeFontScaleMax - 0.001;
    const iconSize = 15.0;
    const btnConstraints = BoxConstraints(minWidth: 26, minHeight: 26);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '글자 작게',
            onPressed: canDecrease
                ? () => ref
                    .read(mathSkillTreeFontScaleProvider.notifier)
                    .decrease()
                : null,
            icon: Icon(
              Icons.remove,
              size: iconSize,
              color: canDecrease ? Colors.amberAccent : Colors.white24,
            ),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Text(
              '${(scale * 100).round()}%',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: '글자 크게',
            onPressed: canIncrease
                ? () => ref
                    .read(mathSkillTreeFontScaleProvider.notifier)
                    .increase()
                : null,
            icon: Icon(
              Icons.add,
              size: iconSize,
              color: canIncrease ? Colors.amberAccent : Colors.white24,
            ),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

// 위쪽 가로 카테고리 탭
class _BrowseModeChip extends StatelessWidget {
  const _BrowseModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF81C784) : const Color(0xFF1B3A22),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? const Color(0xFFE8F5E9)
                  : Colors.white.withValues(alpha: 0.28),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? const Color(0xFF1B3A22) : const Color(0xFFF6EED4),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? Colors.white24 : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _TabContentPanel extends StatelessWidget {
  const _TabContentPanel({
    required this.tab,
    required this.l10n,
  });

  final MathTrainingTab tab;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (tab.hasSkillTree) {
      return SkillTreeTabPanel(
        tab: tab.skillTab,
        l10n: l10n,
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey(tab),
        margin: const EdgeInsets.fromLTRB(0, 8, 16, 16),
        padding: responsivePadding(context),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: Text(
            '${tab.label(l10n)}\n${l10n.tabComingSoon}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}

/// 초등 학년 탭 위의 「개념정리·연산」 과정 입구(단원 소개 → 개념 → 연산 → 문장제).
class _ElementaryCourseBanner extends StatelessWidget {
  const _ElementaryCourseBanner({required this.grade});

  final int grade;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Row(
        children: [
          FilledButton.icon(
            key: ValueKey(grade >= 7 ? 'mid-course-entry' : 'elem-course-entry'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ElemCourseScreen(grade: grade),
              ),
            ),
            icon: const Icon(Icons.auto_stories),
            label: Text(grade >= 7 ? '${elemGradeLabel(grade)} 개념학습' : '초$grade 개념정리·연산'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              grade >= 7
                  ? '호롱이와 원리부터 → 연습 → 응용·심화 (아래 연산 트리 기록은 그대로)'
                  : '단원 소개 → 개념정리 → 연산 반복 → 문장제 3단계, 대단원마다 응용·심화',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: scaledFont(context, 12),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
