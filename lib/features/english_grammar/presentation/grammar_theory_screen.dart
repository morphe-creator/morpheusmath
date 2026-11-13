import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_area_eval_view.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_glossary_view.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_word_export.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';

class GrammarTheoryScreen extends ConsumerStatefulWidget {
  const GrammarTheoryScreen({super.key, required this.levelId});

  final String levelId;

  @override
  ConsumerState<GrammarTheoryScreen> createState() =>
      _GrammarTheoryScreenState();
}

class _GrammarTheoryScreenState extends ConsumerState<GrammarTheoryScreen> {
  late final level = grammarBasicUnit1Levels.firstWhere(
    (l) => l.id == widget.levelId,
    orElse: () => grammarBasicUnit1Levels.first,
  );
  late final pages = _pagesWithIntro(level);
  var _page = 0;

  /// 용어정리 탭. 개념 페이지와 별도로 언제든 연다.
  var _showGlossary = false;
  var _starCharged = false;
  var _starChargeStarted = false;

  /// 섹션 미니연습 선택 (problemId → option index)
  final Map<String, int> _miniSelected = {};
  final ScrollController _paneScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeConceptStar());
  }

  Future<void> _chargeConceptStar() async {
    if (!mounted || _starCharged || _starChargeStarted) return;
    final store = ref.read(lessonMasteryStoreProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.concept,
    );
    if (plan.cost <= 0) {
      setState(() => _starCharged = true);
      return;
    }
    if (ref.read(gamificationRepositoryProvider).blueStars < plan.cost) {
      return;
    }
    _starChargeStarted = true;
    final ok = await chargeLessonEntry(
      store: store,
      wallet: ref.read(gamificationRepositoryProvider),
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.concept,
      category: StarLedgerCategory.enGrammar,
      labelKo: '영어 문법 개념',
    );
    if (ok) ref.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    if (ok) {
      setState(() => _starCharged = true);
    } else {
      _starChargeStarted = false;
    }
  }

  @override
  void dispose() {
    _paneScroll.dispose();
    super.dispose();
  }

  void _jumpPaneToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_paneScroll.hasClients) _paneScroll.jumpTo(0);
    });
  }

  /// goalKo를 첫 페이지 「0. 인트로」로 두고, 칠판 상단 목표 문구는 빼 둔다.
  static List<GrammarTheoryPage> _pagesWithIntro(GrammarLevel level) {
    final body = balanceGrammarTheoryPagesForDisplay(theoryPagesFor(level.id));
    final goal = level.goalKo.trim();
    if (goal.isEmpty) return body;
    return [
      GrammarTheoryPage(title: '0. 인트로', paragraphs: _introParagraphs(goal)),
      ...body,
    ];
  }

  static List<String> _introParagraphs(String goal) {
    final parts = goal
        .split(RegExp(r'(?<=[.。])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length <= 1) return [goal];
    return parts;
  }

  void _goPage(int next) {
    if (pages.isEmpty) return;
    setState(() {
      _page = next.clamp(0, pages.length - 1);
      _showGlossary = false;
      if (!grammarLevelHasAreaEval(widget.levelId)) {
        _miniSelected.clear();
      }
    });
    _jumpPaneToTop();
  }

  List<GrammarItemResult> _theoryEvalResults() {
    final out = <GrammarItemResult>[];
    for (final page in pages) {
      for (final q in page.miniChecks) {
        if (q.areaId.isEmpty) continue;
        final selected = _miniSelected[q.id];
        if (selected == null) continue;
        out.add(
          GrammarItemResult(
            areaId: q.areaId,
            correct: selected == q.correctIndex,
          ),
        );
      }
    }
    return out;
  }

  int get _safePage => pages.isEmpty ? 0 : _page.clamp(0, pages.length - 1);

  bool get _pageHasMini =>
      pages.isNotEmpty && pages[_safePage].miniChecks.isNotEmpty;

  bool _miniAllAnswered() {
    if (pages.isEmpty) return true;
    final checks = pages[_safePage].miniChecks;
    if (checks.isEmpty) return true;
    return checks.every((q) => _miniSelected[q.id] == q.correctIndex);
  }

  @override
  Widget build(BuildContext context) {
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    final lessonCost = lessonEntryPlan(
      store: ref.watch(lessonMasteryStoreProvider),
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.concept,
    ).cost;
    if (!_starCharged && lessonCost > 0 && blueStars < lessonCost) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlueStarDepletedPanel(
            homeRoute: AppRoutes.classroomEnglish,
            leaveRoute: AppRoutes.grammarTraining,
            kind: StarKind.blue,
            message:
                '개념 정리와 연습문제는 하늘 별이 필요합니다.\n'
                '만능별로 교환하거나 상점에서 충전하세요.',
          ),
        ),
      );
    }
    if (!_starCharged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeConceptStar());
    }
    if (pages.isEmpty) {
      return StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(level.titleKo),
            actions: [
              const WalletStarAppBarAction(),
              GrammarWordSaveButton(
                compact: true,
                onPressed: () => showGrammarUnitWordDialog(
                  context,
                  ref: ref,
                  levelId: widget.levelId,
                  kind: GrammarWordKind.concept,
                ),
              ),
            ],
          ),
          body: const Center(
            child: Text(
              '이론 페이지가 없습니다.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      );
    }

    final pageIndex = _safePage;
    final page = pages[pageIndex];
    final last = pageIndex >= pages.length - 1;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(level.titleKo),
          actions: [
            const WalletStarAppBarAction(),
            GrammarWordSaveButton(
              compact: true,
              onPressed: () => showGrammarUnitWordDialog(
                context,
                ref: ref,
                levelId: widget.levelId,
                kind: GrammarWordKind.concept,
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  '${_page + 1}/${pages.length}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: responsivePadding(context).copyWith(bottom: 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ChalkboardFrame(
                    padding: EdgeInsets.all(scaledSpacing(context, 14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_showGlossary)
                          Text(
                            '언제든 열어 볼 수 있는 말',
                            style: AppTypography.chalkLabel(context).copyWith(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: scaledFont(context, 12),
                              height: 1.35,
                            ),
                          ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        Row(
                          children: [
                            _GlossaryTabChip(
                              label: '개념',
                              selected: !_showGlossary,
                              onTap: () =>
                                  setState(() => _showGlossary = false),
                            ),
                            if (glossaryFor(widget.levelId).isNotEmpty) ...[
                              SizedBox(width: scaledSpacing(context, 8)),
                              _GlossaryTabChip(
                                label: '용어정리',
                                selected: _showGlossary,
                                onTap: () =>
                                    setState(() => _showGlossary = true),
                              ),
                            ],
                            const Spacer(),
                            SizedBox(width: scaledSpacing(context, 8)),
                            _TheoryTurnPair(
                              canGoPrev: _page > 0,
                              nextLabel: _pageHasMini && !_miniAllAnswered()
                                  ? '개념확인'
                                  : (last ? '완료' : '뒷장'),
                              onPrev: _onPrevPressed,
                              onNext: () => _onNextPressed(context, last),
                            ),
                          ],
                        ),
                        SizedBox(height: scaledSpacing(context, 10)),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 1,
                                child: SingleChildScrollView(
                                  controller: _paneScroll,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (_showGlossary) ...[
                                        _TheoryTitleBar(title: '용어정리'),
                                        SizedBox(
                                          height: scaledSpacing(context, 14),
                                        ),
                                        GrammarGlossaryView(
                                          entries: glossaryFor(widget.levelId),
                                        ),
                                      ] else ...[
                                        _TheoryTitleBar(title: page.title),
                                        SizedBox(
                                          height: scaledSpacing(context, 14),
                                        ),
                                        if (page.title ==
                                            grammarEvalDiagnosisTitle) ...[
                                          ...List.generate(
                                            page.paragraphs.length,
                                            (i) {
                                              final para = page.paragraphs[i];
                                              return Padding(
                                                padding: EdgeInsets.only(
                                                  bottom: scaledSpacing(
                                                    context,
                                                    12,
                                                  ),
                                                ),
                                                child: Text(
                                                  para,
                                                  style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.95,
                                                        ),
                                                    fontSize: scaledFont(
                                                      context,
                                                      15,
                                                    ),
                                                    height: 1.55,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                          SizedBox(
                                            height: scaledSpacing(context, 8),
                                          ),
                                          Builder(
                                            builder: (context) {
                                              final spec = grammarEvalSpecFor(
                                                widget.levelId,
                                              );
                                              if (spec == null) {
                                                return const SizedBox.shrink();
                                              }
                                              final results =
                                                  _theoryEvalResults();
                                              final scores = scoreGrammarAreas(
                                                areas: spec.areas,
                                                results: results,
                                              );
                                              return GrammarAreaEvalView(
                                                scores: scores,
                                                correctCount: results
                                                    .where((r) => r.correct)
                                                    .length,
                                                totalCount: results.length,
                                                chalk: true,
                                              );
                                            },
                                          ),
                                        ] else
                                          ...List.generate(page.paragraphs.length, (
                                            i,
                                          ) {
                                            final para = page.paragraphs[i];
                                            final why = page.whyForParagraph(i);
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                bottom: scaledSpacing(
                                                  context,
                                                  12,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  _GrammarChalkParagraph(
                                                    text: para,
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.95,
                                                          ),
                                                      fontSize: scaledFont(
                                                        context,
                                                        15,
                                                      ),
                                                      height: 1.55,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    highlightStyle: TextStyle(
                                                      color: const Color(
                                                        0xFFFFF59D,
                                                      ),
                                                      fontSize: scaledFont(
                                                        context,
                                                        15,
                                                      ),
                                                      height: 1.55,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      decoration: TextDecoration
                                                          .underline,
                                                      decorationColor:
                                                          const Color(
                                                            0xFFFFF59D,
                                                          ),
                                                    ),
                                                  ),
                                                  if (why != null) ...[
                                                    SizedBox(
                                                      height: scaledSpacing(
                                                        context,
                                                        6,
                                                      ),
                                                    ),
                                                    Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: ActionChip(
                                                        avatar: Icon(
                                                          Icons.help_outline,
                                                          size: scaledFont(
                                                            context,
                                                            16,
                                                          ),
                                                          color: const Color(
                                                            0xFF80DEEA,
                                                          ),
                                                        ),
                                                        label: Text(
                                                          'Why?',
                                                          style: TextStyle(
                                                            color: const Color(
                                                              0xFFE0F7FA,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize:
                                                                scaledFont(
                                                                  context,
                                                                  12,
                                                                ),
                                                          ),
                                                        ),
                                                        backgroundColor:
                                                            const Color(
                                                              0xFF00838F,
                                                            ).withValues(
                                                              alpha: 0.45,
                                                            ),
                                                        side: BorderSide(
                                                          color:
                                                              const Color(
                                                                0xFF80DEEA,
                                                              ).withValues(
                                                                alpha: 0.7,
                                                              ),
                                                        ),
                                                        onPressed: () {
                                                          showDialog<void>(
                                                            context: context,
                                                            builder: (ctx) => AlertDialog(
                                                              backgroundColor:
                                                                  const Color(
                                                                    0xFF1A2A3A,
                                                                  ),
                                                              title: Text(
                                                                why.title,
                                                                style: const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                ),
                                                              ),
                                                              content: SingleChildScrollView(
                                                                child: Text(
                                                                  why.body,
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .white
                                                                        .withValues(
                                                                          alpha:
                                                                              0.92,
                                                                        ),
                                                                    height: 1.5,
                                                                    fontSize:
                                                                        15,
                                                                  ),
                                                                ),
                                                              ),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () =>
                                                                      Navigator.of(
                                                                        ctx,
                                                                      ).pop(),
                                                                  child: const Text(
                                                                    '닫기',
                                                                    style: TextStyle(
                                                                      color: Color(
                                                                        0xFF80DEEA,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                  for (final table
                                                      in page.tablesAfter(i))
                                                    _TheoryTableCard(
                                                      table: table,
                                                    ),
                                                  for (final block
                                                      in page.stepsAfter(i))
                                                    _TheoryStepsRow(
                                                      block: block,
                                                    ),
                                                ],
                                              ),
                                            );
                                          }),
                                        for (final table in page.trailingTables)
                                          _TheoryTableCard(table: table),
                                        for (final block in page.trailingSteps)
                                          _TheoryStepsRow(block: block),
                                      ],
                                    ],
                                  ),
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

  void _onPrevPressed() {
    if (_page > 0) _goPage(_page - 1);
  }

  Future<void> _onNextPressed(BuildContext context, bool last) async {
    if (_pageHasMini && !_miniAllAnswered()) {
      final page = pages[_safePage];
      final selected = await Navigator.of(context).push<Map<String, int>>(
        MaterialPageRoute<Map<String, int>>(
          builder: (_) => GrammarMiniQuizScreen(
            pageTitle: page.title,
            conceptParagraphs: page.paragraphs,
            problems: page.miniChecks,
            initialSelected: _miniSelected,
          ),
        ),
      );
      if (!mounted || selected == null) return;
      setState(() {
        for (final entry in selected.entries) {
          _miniSelected[entry.key] = entry.value;
        }
      });
      return;
    }
    if (!_miniAllAnswered()) {
      final ox = pages[_safePage].miniChecks.every((q) => q.isOxQuiz);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ox ? '개념확인 OX를 먼저 골라 주세요.' : '개념확인을 먼저 골라 주세요.'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (!last) {
      _goPage(_page + 1);
      return;
    }
    final container = lessonContainerOf(context);
    await ref
        .read(grammarScoreRepositoryProvider)
        .markTheoryComplete(widget.levelId);
    await ref
        .read(lessonMasteryStoreProvider)
        .recordBest(
          track: LessonTrack.enGrammar,
          chapterKey: lessonChapterKey(LessonTrack.enGrammar, widget.levelId),
          stage: LessonStage.concept,
          stars: 3,
        );
    // Theory-complete (3 stars) is saved: make the map and star store re-read it now.
    try {
      container?.invalidate(grammarScoreRepositoryProvider);
      container?.invalidate(lessonMasteryStoreProvider);
    } catch (error) {
      debugPrint('GrammarTheoryScreen.invalidate: $error');
    }
    ref.read(cloudSyncServiceProvider).schedulePush();
    await ref
        .read(assignmentRepositoryProvider)
        .checkOpenAssignmentsAndNotify(
          stageId: widget.levelId,
          subject: 'grammar',
          score: 100,
        );
    if (!context.mounted) return;
    final levels = grammarBasicUnit1Levels;
    final idx = levels.indexWhere((l) => l.id == widget.levelId);
    if (idx >= 0) {
      final cur = levels[idx];
      GrammarLevel? nextPractice;
      final practiceId = '${cur.familyId}-P';
      for (final cand in levels) {
        if (cand.id == practiceId && cand.isPractice) {
          nextPractice = cand;
          break;
        }
      }
      if (nextPractice == null) {
        for (var i = idx + 1; i < levels.length; i++) {
          final cand = levels[i];
          if (cand.branchFromUnitIndex != null) continue;
          if (cand.isPractice && cand.unitIndex > cur.unitIndex) {
            nextPractice = cand;
            break;
          }
        }
      }
      if (nextPractice != null) {
        context.pushReplacement(
          '${AppRoutes.grammarTraining}/practice?levelId=${nextPractice.id}',
        );
        return;
      }
    }
    context.pop();
  }
}

/// 개념 본문과 분리된 개념확인 화면.
///
/// 넓은 화면은 왼쪽에 방금 읽은 개념 요약, 오른쪽에 문제를 두고
/// 좁은 화면은 같은 두 영역을 위아래로 배치한다.
class GrammarMiniQuizScreen extends ConsumerStatefulWidget {
  const GrammarMiniQuizScreen({
    super.key,
    required this.pageTitle,
    required this.conceptParagraphs,
    required this.problems,
    required this.initialSelected,
  });

  final String pageTitle;
  final List<String> conceptParagraphs;
  final List<GrammarMcProblem> problems;
  final Map<String, int> initialSelected;

  @override
  ConsumerState<GrammarMiniQuizScreen> createState() =>
      _GrammarMiniQuizScreenState();
}

class _GrammarMiniQuizScreenState extends ConsumerState<GrammarMiniQuizScreen> {
  late final Map<String, int> _selected = Map.of(widget.initialSelected);
  String? _circleOnId;

  GrammarMcProblem? get _current {
    if (_circleOnId != null) {
      for (final problem in widget.problems) {
        if (problem.id == _circleOnId) return problem;
      }
    }
    for (final problem in widget.problems) {
      if (_selected[problem.id] != problem.correctIndex) return problem;
    }
    return null;
  }

  int get _done => widget.problems
      .where((problem) => _selected[problem.id] == problem.correctIndex)
      .length;

  void _select(GrammarMcProblem problem, int index) {
    if (_circleOnId != null || _selected[problem.id] == problem.correctIndex) {
      return;
    }
    setState(() => _selected[problem.id] = index);
    final correct = index == problem.correctIndex;
    playQuizAnswerSound(ref, correct);
    if (!correct) return;
    setState(() => _circleOnId = problem.id);
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _circleOnId = null);
    });
  }

  void _close() => Navigator.of(context).pop(Map<String, int>.of(_selected));

  Widget _conceptPanel() {
    return Container(
      key: const ValueKey('grammar-mini-concept-panel'),
      padding: EdgeInsets.all(scaledSpacing(context, 14)),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '방금 읽은 개념',
            style: TextStyle(
              color: const Color(0xFF80DEEA),
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 14),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          for (final paragraph in widget.conceptParagraphs.take(4))
            Padding(
              padding: EdgeInsets.only(bottom: scaledSpacing(context, 8)),
              child: Text(
                paragraph.replaceAll('<<', '').replaceAll('>>', ''),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: scaledFont(context, 13),
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _quizPanel() {
    final current = _current;
    final oxAll = widget.problems.every((problem) => problem.isOxQuiz);
    return Container(
      key: const ValueKey('grammar-mini-question-panel'),
      padding: EdgeInsets.all(scaledSpacing(context, 14)),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF80CBC4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                oxAll ? '개념확인 · OX' : '개념확인',
                style: TextStyle(
                  color: const Color(0xFF80DEEA),
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, 15),
                ),
              ),
              const Spacer(),
              Text(
                '$_done / ${widget.problems.length}',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: scaledFont(context, 12),
                ),
              ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          if (current == null) ...[
            Text(
              '개념확인을 마쳤어.',
              style: TextStyle(
                color: const Color(0xFFA5D6A7),
                fontWeight: FontWeight.w800,
                fontSize: scaledFont(context, 15),
              ),
            ),
            SizedBox(height: scaledSpacing(context, 12)),
            Align(
              alignment: Alignment.centerRight,
              child: StarBurstButton(
                scale: ButtonScale.small,
                onPressed: _close,
                child: const Text('개념으로 돌아가기'),
              ),
            ),
          ] else
            Stack(
              children: [
                _MiniCheckCard(
                  problem: current,
                  selected: _selected[current.id],
                  onSelect: (index) => _select(current, index),
                ),
                if (_circleOnId == current.id)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: CustomPaint(
                          size: Size.square(scaledSpacing(context, 128)),
                          painter: _CorrectCirclePainter(),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sideBySide = useSideBySideLearningLayout(
      context,
      MediaQuery.sizeOf(context).width,
    );
    final gap = scaledSpacing(context, 12);
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            onPressed: _close,
            tooltip: '개념으로 돌아가기',
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text('${widget.pageTitle} · 개념확인'),
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: ChalkboardFrame(
              padding: EdgeInsets.all(gap),
              child: sideBySide
                  ? Row(
                      key: const ValueKey('grammar-mini-wide-layout'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(child: _conceptPanel()),
                        ),
                        SizedBox(width: gap),
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(child: _quizPanel()),
                        ),
                      ],
                    )
                  : ListView(
                      key: const ValueKey('grammar-mini-narrow-layout'),
                      children: [
                        _conceptPanel(),
                        SizedBox(height: gap),
                        _quizPanel(),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlossaryTabChip extends StatelessWidget {
  const _GlossaryTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: scaledSpacing(context, 12),
          vertical: scaledSpacing(context, 6),
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF00838F).withValues(alpha: 0.55)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? const Color(0xFF80DEEA) : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: selected ? 0.98 : 0.75),
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 13),
          ),
        ),
      ),
    );
  }
}

class _MiniCheckCard extends StatelessWidget {
  const _MiniCheckCard({
    required this.problem,
    required this.selected,
    required this.onSelect,
  });

  final GrammarMcProblem problem;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final answered = selected != null;
    final correct = answered && selected == problem.correctIndex;

    return Padding(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 12)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(scaledSpacing(context, 10)),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: answered
                ? (correct ? const Color(0xFF81C784) : const Color(0xFFE57373))
                : Colors.white24,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              problem.prompt,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w700,
                fontSize: scaledFont(context, 13),
              ),
            ),
            SizedBox(height: scaledSpacing(context, 4)),
            Text(
              problem.sentence,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: scaledFont(context, 14),
                height: 1.4,
              ),
            ),
            SizedBox(height: scaledSpacing(context, 8)),
            if (problem.isOxQuiz)
              Row(
                children: List.generate(2, (i) {
                  final isO = i == 0;
                  final isSel = selected == i;
                  final accent = isO
                      ? const Color(0xFF81C784)
                      : const Color(0xFFE57373);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == 0 ? scaledSpacing(context, 6) : 0,
                        left: i == 1 ? scaledSpacing(context, 6) : 0,
                      ),
                      child: InkWell(
                        onTap: () => onSelect(i),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(
                            vertical: scaledSpacing(context, 10),
                          ),
                          decoration: BoxDecoration(
                            color: isSel
                                ? accent.withValues(alpha: 0.38)
                                : Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSel ? accent : Colors.white24,
                              width: isSel ? 1.6 : 1,
                            ),
                          ),
                          child: Text(
                            isO ? 'O' : 'X',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.96),
                              fontWeight: FontWeight.w800,
                              fontSize: scaledFont(context, 18),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              )
            else
              ...List.generate(problem.options.length, (i) {
                final mark = i < GrammarMcProblem.optionLabels.length
                    ? GrammarMcProblem.optionLabels[i]
                    : '${i + 1}';
                final isSel = selected == i;
                return Padding(
                  padding: EdgeInsets.only(bottom: scaledSpacing(context, 4)),
                  child: InkWell(
                    onTap: () => onSelect(i),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: scaledSpacing(context, 8),
                        vertical: scaledSpacing(context, 6),
                      ),
                      decoration: BoxDecoration(
                        color: isSel
                            ? const Color(0xFF00838F).withValues(alpha: 0.35)
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$mark  ${problem.options[i]}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: scaledFont(context, 13),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            if (answered && !correct) ...[
              SizedBox(height: scaledSpacing(context, 6)),
              Text(
                '다시 보면: ${problem.explanation}',
                style: TextStyle(
                  color: const Color(0xFFFFCC80),
                  fontSize: scaledFont(context, 12),
                  height: 1.35,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CorrectCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xE681C784)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    final inset = size.shortestSide * 0.08;
    canvas.drawOval(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - inset * 2,
        size.height - inset * 2,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TheoryTableCard extends StatelessWidget {
  const _TheoryTableCard({required this.table});

  final GrammarTheoryTable table;

  @override
  Widget build(BuildContext context) {
    final gap = scaledSpacing(context, 6);
    return Padding(
      padding: EdgeInsets.only(top: gap, bottom: scaledSpacing(context, 12)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF0E3A3A).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF80CBC4).withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (table.caption.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(gap + 2, gap, gap + 2, 4),
                child: Text(
                  table.caption,
                  style: TextStyle(
                    color: const Color(0xFFB2DFDB),
                    fontWeight: FontWeight.w700,
                    fontSize: scaledFont(context, 12),
                  ),
                ),
              ),
            if (table.headers.isNotEmpty)
              Container(
                color: const Color(0xFF004D40).withValues(alpha: 0.65),
                padding: EdgeInsets.symmetric(
                  horizontal: gap + 2,
                  vertical: gap,
                ),
                child: Row(
                  children: [
                    for (final header in table.headers)
                      Expanded(
                        child: Text(
                          header,
                          style: TextStyle(
                            color: const Color(0xFFFFF59D),
                            fontWeight: FontWeight.w800,
                            fontSize: scaledFont(context, 12),
                            height: 1.3,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            for (var r = 0; r < table.rows.length; r++)
              Container(
                color: r.isOdd
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.transparent,
                padding: EdgeInsets.symmetric(
                  horizontal: gap + 2,
                  vertical: gap,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final cell in table.rows[r])
                      Expanded(
                        child: Text(
                          cell,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.94),
                            fontSize: scaledFont(context, 12.5),
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TheoryStepsRow extends StatelessWidget {
  const _TheoryStepsRow({required this.block});

  final GrammarTheorySteps block;

  @override
  Widget build(BuildContext context) {
    final gap = scaledSpacing(context, 6);
    return Padding(
      padding: EdgeInsets.only(top: gap, bottom: scaledSpacing(context, 12)),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < block.steps.length; i++) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: gap + 4, vertical: gap),
              decoration: BoxDecoration(
                color: const Color(0xFF00695C).withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF80CBC4).withValues(alpha: 0.7),
                ),
              ),
              child: Text(
                '${i + 1}  ${block.steps[i]}',
                style: TextStyle(
                  color: const Color(0xFFE0F2F1),
                  fontWeight: FontWeight.w700,
                  fontSize: scaledFont(context, 12),
                ),
              ),
            ),
            if (i < block.steps.length - 1)
              Padding(
                padding: EdgeInsets.only(top: gap),
                child: Icon(
                  Icons.arrow_forward,
                  size: scaledFont(context, 16),
                  color: const Color(0xFFFFF59D).withValues(alpha: 0.85),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// 이론 본문. `<<단어>>` 는 분사 등 강조(색+밑줄).
class _GrammarChalkParagraph extends StatelessWidget {
  const _GrammarChalkParagraph({
    required this.text,
    required this.style,
    required this.highlightStyle,
  });

  final String text;
  final TextStyle style;
  final TextStyle highlightStyle;

  @override
  Widget build(BuildContext context) {
    if (!text.contains('<<')) {
      return Text(text, style: style);
    }
    final re = RegExp(r'<<([^>]+)>>');
    final spans = <InlineSpan>[];
    var last = 0;
    for (final match in re.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      spans.add(TextSpan(text: match.group(1), style: highlightStyle));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

class _TheoryTitleBar extends StatelessWidget {
  const _TheoryTitleBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: scaledFont(context, 17),
        height: 1.3,
      ),
    );
  }
}

/// 칠판 안 타이틀 행 오른쪽에 앞장·뒷장을 붙여 둔다.
class _TheoryTurnPair extends StatelessWidget {
  const _TheoryTurnPair({
    required this.canGoPrev,
    required this.nextLabel,
    required this.onPrev,
    required this.onNext,
  });

  final bool canGoPrev;
  final String nextLabel;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final gap = scaledSpacing(context, 4);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canGoPrev) ...[
          StarBurstButton(
            scale: ButtonScale.small,
            onPressed: onPrev,
            child: const Text('앞장'),
          ),
          SizedBox(width: gap),
        ],
        StarBurstButton(
          scale: ButtonScale.small,
          backgroundColor: const Color(0xFF26A69A).withValues(alpha: 0.45),
          borderColor: const Color(0xFF80CBC4),
          onPressed: onNext,
          child: Text(nextLabel),
        ),
      ],
    );
  }
}
