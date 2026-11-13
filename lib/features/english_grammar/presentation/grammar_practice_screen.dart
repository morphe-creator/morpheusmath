import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_glossary_view.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_area_eval_view.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_left_pane.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_word_export.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';

/// 칠판 위 분필 느낌 텍스트 색
const _chalkWhite = Color(0xFFF5F5F0);
const _chalkMuted = Color(0xFFD7D7C8);
const _chalkYellow = Color(0xFFFFF59D);
const _chalkPanel = Color(0xFF1F2E26);

/// 문법 연습 — 좌(지시·한글 뜻·문장) / 우(단어 카드 또는 힌트·해설).
class GrammarPracticeScreen extends ConsumerStatefulWidget {
  const GrammarPracticeScreen({super.key, required this.levelId});

  final String levelId;

  @override
  ConsumerState<GrammarPracticeScreen> createState() =>
      _GrammarPracticeScreenState();
}

class _WordTok {
  const _WordTok({required this.id, required this.text});
  final int id;
  final String text;
}

class _GrammarPracticeScreenState extends ConsumerState<GrammarPracticeScreen>
    with TickerProviderStateMixin {
  late final problems = samplePracticeFor(widget.levelId);
  late final level = grammarBasicUnit1Levels.firstWhere(
    (l) => l.id == widget.levelId,
    orElse: () => grammarBasicUnit1Levels.first,
  );

  /// 해설 탭: 요점 · 풀이
  late final TabController _explainTab;

  var _index = 0;
  int? _selected; // 0-based · 해석
  final List<int> _builtIds = [];
  List<_WordTok> _pool = const [];
  var _answered = false;
  var _correctCount = 0;
  var _showCorrectCircle = false;
  var _starCharged = false;
  var _starChargeStarted = false;
  var _completionStarted = false;
  final List<GrammarItemResult> _itemResults = [];

  GrammarPracticeItem get _current {
    if (problems.isEmpty) {
      throw StateError("No practice items for ${widget.levelId}");
    }
    final i = _index.clamp(0, problems.length - 1);
    return problems[i];
  }

  List<String> get _builtWords => _builtIds
      .map((id) {
        for (final tok in _pool) {
          if (tok.id == id) return tok.text;
        }
        return '';
      })
      .where((t) => t.isNotEmpty)
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _explainTab = TabController(length: 2, vsync: this);
    if (problems.isNotEmpty) {
      _prepareItem();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  Future<void> _chargeStar() async {
    if (!mounted || _starCharged || _starChargeStarted || problems.isEmpty) {
      return;
    }
    final store = ref.read(lessonMasteryStoreProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.practice,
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
      stage: LessonStage.practice,
      category: StarLedgerCategory.enGrammar,
      labelKo: '영어 문법 연습',
    );
    if (ok) ref.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    if (ok) {
      setState(() => _starCharged = true);
    } else {
      _starChargeStarted = false;
    }
  }

  Future<void> _recordPracticeStars() {
    return ref
        .read(lessonMasteryStoreProvider)
        .recordBest(
          track: LessonTrack.enGrammar,
          chapterKey: lessonChapterKey(LessonTrack.enGrammar, widget.levelId),
          stage: LessonStage.practice,
          stars: LessonStarPolicy.starsFromAccuracy(
            correct: _correctCount,
            total: problems.length,
          ),
        );
  }

  @override
  void dispose() {
    _explainTab.dispose();
    super.dispose();
  }

  void _playAnswerSound(bool correct) {
    final effectsEnabled = ref.read(soundEffectsEnabledProvider);
    if (!effectsEnabled) return;
    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      unawaited(sound.playCorrect());
    } else {
      unawaited(sound.playWrong());
    }
  }

  void _prepareItem() {
    if (problems.isEmpty) return;
    _selected = null;
    _builtIds.clear();
    _answered = false;
    _showCorrectCircle = false;
    _explainTab.index = 0;
    if (_current.isBuild) {
      final words = _current.poolWords;
      final safeOrder = _current.shuffledPoolOrder();
      final toks = <_WordTok>[
        for (final i in safeOrder) _WordTok(id: i, text: words[i]),
      ];
      _pool = toks;
    } else {
      _pool = const [];
    }
  }

  void _onOptionSelected(int oneBased) {
    if (_answered) return;
    setState(() => _selected = oneBased - 1);
  }

  void _onTokenTap(_WordTok tok) {
    if (_answered || _builtIds.contains(tok.id)) return;
    setState(() => _builtIds.add(tok.id));
  }

  void _undoLast() {
    if (_answered || _builtIds.isEmpty) return;
    setState(() => _builtIds.removeLast());
  }

  void _resetBuild() {
    if (_answered) return;
    setState(_prepareItem);
  }

  void _submit() {
    if (_answered) return;
    final bool ok;
    if (_current.isBuild) {
      if (_builtIds.isEmpty) return;
      ok = _current.acceptsBuilt(_builtWords);
    } else {
      if (_selected == null) return;
      ok = _selected == _current.correctIndex;
    }
    _playAnswerSound(ok);
    setState(() {
      _answered = true;
      _showCorrectCircle = ok;
      if (ok) _correctCount++;
      _itemResults.add(GrammarItemResult(areaId: _current.areaId, correct: ok));
      _explainTab.index = ok ? 0 : 1;
    });
  }

  Future<void> _next() async {
    if (_completionStarted) return;
    if (_index + 1 >= problems.length) {
      await _showDone();
      return;
    }
    setState(() {
      _index++;
      _prepareItem();
    });
  }

  Future<void> _showDone() async {
    if (_completionStarted) return;
    setState(() => _completionStarted = true);
    // Captured before any await so star state can be refreshed even if we unmount.
    final container = lessonContainerOf(context);

    // 다음 레벨 해금이 읽는 문법 점수를 가장 먼저 기기에 확정한다.
    // 서버 숙제 확인이나 진도 업로드가 늦어도 로컬 완료와 완료 창은 막지 않는다.
    try {
      await ref
          .read(grammarScoreRepositoryProvider)
          .recordSession(
            levelId: widget.levelId,
            correct: _correctCount,
            total: problems.length,
          );
    } catch (error, stackTrace) {
      debugPrint('GrammarPracticeScreen.recordSession: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _completionStarted = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('완료 기록을 저장하지 못했어요. 다시 눌러 주세요.')),
      );
      return;
    }

    try {
      await _recordPracticeStars();
    } catch (error, stackTrace) {
      // 문법 점수는 이미 저장됐다. 보조 별 기록 실패가 단원 완료를 되돌리면 안 된다.
      debugPrint(
        'GrammarPracticeScreen.recordPracticeStars: $error\n$stackTrace',
      );
    }

    // Result dialog must appear only after score + star saves are done and
    // the map / star store providers have been told to re-read them.
    try {
      container?.invalidate(grammarScoreRepositoryProvider);
      container?.invalidate(lessonMasteryStoreProvider);
    } catch (error) {
      debugPrint('GrammarPracticeScreen.invalidate: $error');
    }

    ref.read(cloudSyncServiceProvider).schedulePush();
    final scorePct = problems.isEmpty
        ? 0
        : ((_correctCount * 100) / problems.length).round();
    unawaited(
      ref
          .read(assignmentRepositoryProvider)
          .checkOpenAssignmentsAndNotify(
            stageId: widget.levelId,
            subject: 'grammar',
            score: scorePct,
          ),
    );
    if (!mounted) return;
    final spec = grammarEvalSpecFor(widget.levelId);
    if (spec != null) {
      final scores = scoreGrammarAreas(
        areas: spec.areas,
        results: _itemResults,
      );
      await showGrammarAreaEvalDialog(
        context: context,
        title: '총괄평가 결과',
        scores: scores,
        correctCount: _correctCount,
        totalCount: problems.length,
        onClose: () => context.go(AppRoutes.grammarTraining),
      );
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('연습 완료'),
        content: Text(
          '${problems.length}문항 중 $_correctCount개 맞았습니다.\n'
          '다시 들어오면 다른 문항이 나옵니다.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go(AppRoutes.grammarTraining);
            },
            child: const Text('맵으로'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: _chalkYellow.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _chalkYellow.withValues(alpha: 0.55)),
          ),
          child: Text(
            _current.typeLabel,
            style: TextStyle(
              color: _chalkYellow,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 11),
            ),
          ),
        ),
        SizedBox(width: quizSpacing(context, 8)),
        Expanded(
          child: Text(
            level.titleKo,
            style: AppTypography.chalkLabel(context).copyWith(
              color: _chalkMuted.withValues(alpha: 0.9),
              fontSize: scaledFont(context, 12),
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (glossaryFor(widget.levelId).isNotEmpty) ...[
          TextButton(
            onPressed: () => showGrammarGlossarySheet(
              context,
              entries: glossaryFor(widget.levelId),
            ),
            child: Text(
              '용어',
              style: TextStyle(
                color: _chalkYellow,
                fontWeight: FontWeight.w800,
                fontSize: scaledFont(context, 12),
              ),
            ),
          ),
          SizedBox(width: quizSpacing(context, 2)),
        ],
        GrammarWordSaveButton(
          compact: true,
          onPressed: () => showGrammarUnitWordDialog(
            context,
            ref: ref,
            levelId: widget.levelId,
            kind: GrammarWordKind.practice,
          ),
        ),
        SizedBox(width: quizSpacing(context, 4)),
        Text(
          '${_index + 1} / ${problems.length}',
          style: TextStyle(
            color: _chalkYellow.withValues(alpha: 0.95),
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 13),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionBody(BuildContext context) {
    final p = _current;
    if (p.isBuild) {
      return _buildBuildBody(context, p);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildInstruction(context, p.prompt),
        if (p.hasKoreanGloss) ...[
          SizedBox(height: quizSpacing(context, 8)),
          _buildKoreanGlossBox(context, p),
        ],
        SizedBox(height: quizSpacing(context, 10)),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(quizSpacing(context, 12)),
          decoration: BoxDecoration(
            color: _chalkPanel,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF6B4C2A).withValues(alpha: 0.75),
            ),
          ),
          child: Text(
            p.sentence,
            style: TextStyle(
              color: _chalkWhite,
              fontSize: scaledFont(context, 17),
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ),
        SizedBox(height: quizSpacing(context, 12)),
        QuizChoicePanel(
          optionCount: p.options.length.clamp(1, 6),
          options: p.options,
          enabled: !_answered,
          selected: _selected == null ? null : _selected! + 1,
          answered: _answered,
          isCorrect: _answered && _selected == p.correctIndex,
          correctIndex: p.correctIndex + 1,
          useGridLayout: p.options.length == 4 || p.options.length == 6,
          onSelected: _onOptionSelected,
        ),
      ],
    );
  }

  Widget _buildInstruction(BuildContext context, String prompt) {
    return Text(
      prompt,
      style: AppTypography.chalkLabel(context).copyWith(
        color: _chalkYellow.withValues(alpha: 0.95),
        fontWeight: FontWeight.w700,
        fontSize: scaledFont(context, 13),
        height: 1.35,
      ),
    );
  }

  /// 지시문과 구분된 한글 뜻 칠판 상자. 뜻이 없으면 그리지 않는다.
  Widget _buildKoreanGlossBox(BuildContext context, GrammarPracticeItem p) {
    if (!p.hasKoreanGloss) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(quizSpacing(context, 12)),
      decoration: BoxDecoration(
        color: const Color(0xFF3A3420),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _chalkYellow.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '한글 뜻',
            style: TextStyle(
              color: _chalkYellow.withValues(alpha: 0.9),
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 11),
            ),
          ),
          SizedBox(height: quizSpacing(context, 6)),
          Text(
            p.koreanGloss.trim(),
            style: TextStyle(
              color: _chalkWhite,
              fontSize: scaledFont(context, 17),
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuildBody(BuildContext context, GrammarPracticeItem p) {
    final assembled = [
      for (var i = 0; i < _builtWords.length; i++)
        builtLabel(i, _builtWords[i]),
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildInstruction(context, p.prompt),
        if (p.hasKoreanGloss) ...[
          SizedBox(height: quizSpacing(context, 8)),
          _buildKoreanGlossBox(context, p),
        ],
        SizedBox(height: quizSpacing(context, 8)),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.all(quizSpacing(context, 10)),
          decoration: BoxDecoration(
            color: _chalkPanel,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF6B4C2A).withValues(alpha: 0.75),
            ),
          ),
          child: _builtIds.isEmpty
              ? Text(
                  '오른쪽 연습장에서 단어를 탭하면 여기에 문장이 이어집니다.',
                  style: TextStyle(
                    color: _chalkMuted,
                    fontSize: scaledFont(context, 13),
                  ),
                )
              : Text(
                  assembled,
                  style: TextStyle(
                    color: _chalkWhite,
                    fontSize: scaledFont(context, 17),
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    if (_answered) {
      final isLast = _index + 1 >= problems.length;
      return AnswerConfirmButton(
        onPressed: _next,
        enabled: !_completionStarted,
        label: _completionStarted ? '저장 중…' : (isLast ? '완료' : '다음 문제'),
        compact: true,
      );
    }
    final canSubmit = _current.isBuild
        ? _builtIds.isNotEmpty
        : _selected != null;
    return AnswerConfirmButton(
      onPressed: _submit,
      enabled: canSubmit,
      label: '정답 확인',
      compact: true,
    );
  }

  /// 오른쪽: 미응답 → 단어 카드(작문·완성) 또는 힌트(해석) / 응답 후 → 요점·풀이.
  /// 정답 확인·다음 문제는 이 창의 오른쪽 아래.
  Widget _buildRightPane(BuildContext context) {
    final Widget inner;
    if (_answered) {
      inner = _ExplanationRightPanel(
        tabController: _explainTab,
        isCorrect: _showCorrectCircle,
        summary: _current.summaryText(),
        solution: _current.solutionText(
          builtWords: _current.isBuild ? _builtWords : null,
          selectedIndex: _selected,
        ),
      );
    } else if (_current.isBuild) {
      inner = _buildWordCardPane(context);
    } else {
      inner = _buildInterpretHintPane(context);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: inner),
        SizedBox(height: quizSpacing(context, 8)),
        Align(
          alignment: Alignment.centerRight,
          child: _buildConfirmButton(context),
        ),
      ],
    );
  }

  Widget _buildWordCardPane(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '연습장 · 단어 카드',
              style: TextStyle(
                color: _chalkYellow.withValues(alpha: 0.95),
                fontWeight: FontWeight.w800,
                fontSize: scaledFont(context, 13),
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: '한 단어 취소',
              onPressed: _undoLast,
              icon: Icon(
                Icons.undo,
                size: scaledFont(context, 18),
                color: _chalkYellow,
              ),
            ),
            IconButton(
              tooltip: '다시 섞기',
              onPressed: _resetBuild,
              icon: Icon(
                Icons.refresh,
                size: scaledFont(context, 18),
                color: _chalkMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: quizSpacing(context, 6)),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final tok in _pool) _buildWordCard(context, tok)],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: quizSpacing(context, 6)),
          child: Text(
            '단어를 탭해 왼쪽 문장을 만든 뒤 「정답 확인」을 누르세요.',
            style: TextStyle(
              color: _chalkMuted.withValues(alpha: 0.75),
              fontSize: scaledFont(context, 11),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWordCard(BuildContext context, _WordTok tok) {
    final used = _builtIds.contains(tok.id);
    return GestureDetector(
      onTap: used ? null : () => _onTokenTap(tok),
      child: Opacity(
        opacity: used ? 0.35 : 1,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: quizSpacing(context, 10),
            vertical: quizSpacing(context, 7),
          ),
          decoration: BoxDecoration(
            color: used ? const Color(0xFF2A3D34) : const Color(0xFF3A5A4A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: used
                  ? Colors.white24
                  : const Color(0xFF8BC34A).withValues(alpha: 0.65),
            ),
          ),
          child: Text(
            tok.text,
            style: TextStyle(
              color: used ? Colors.white54 : _chalkWhite,
              fontWeight: FontWeight.w700,
              fontSize: scaledFont(context, 14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInterpretHintPane(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '왜 이 문법인가',
          style: TextStyle(
            color: _chalkYellow.withValues(alpha: 0.95),
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 13),
          ),
        ),
        SizedBox(height: quizSpacing(context, 8)),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(quizSpacing(context, 12)),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _chalkYellow.withValues(alpha: 0.28)),
            ),
            child: Text(
              '왼쪽에서 보기를 고를 때, 먼저 주어와 동사(핵심)를 읽으세요.\n'
              '관사·시제·수식어구가 뜻을 어떻게 바꾸는지 비교한 뒤 「정답 확인」을 누르면 '
              '요점과 풀이에서 이유를 볼 수 있습니다.',
              style: TextStyle(
                color: _chalkWhite.withValues(alpha: 0.92),
                fontSize: scaledFont(context, 13),
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: quizSpacing(context, 6)),
          child: Text(
            '왼쪽에서 보기를 고른 뒤 「정답 확인」을 누르세요.',
            style: TextStyle(
              color: _chalkMuted.withValues(alpha: 0.75),
              fontSize: scaledFont(context, 11),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    final lessonCost = lessonEntryPlan(
      store: ref.watch(lessonMasteryStoreProvider),
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.practice,
    ).cost;
    if (problems.isNotEmpty &&
        !_starCharged &&
        lessonCost > 0 &&
        blueStars < lessonCost) {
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
    if (problems.isNotEmpty && !_starCharged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
    }
    if (problems.isEmpty) {
      return StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    level.titleKo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const WalletStarAppBarAction(),
                GrammarWordSaveButton(
                  compact: true,
                  onPressed: () => showGrammarUnitWordDialog(
                    context,
                    ref: ref,
                    levelId: widget.levelId,
                    kind: GrammarWordKind.practice,
                  ),
                ),
              ],
            ),
          ),
          body: const Center(
            child: Text(
              '연습 문제가 없습니다.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      );
    }

    final isPhone = deviceLayoutOf(context) == DeviceLayout.phone;
    // 좁은 세로 화면: 위·아래로 쌓되, 연산과 같은 좌·우 역할 유지
    final stackVertical =
        isPhone &&
        MediaQuery.sizeOf(context).width < 700 &&
        MediaQuery.orientationOf(context) == Orientation.portrait;

    final left = ChalkboardFrame(
      padding: EdgeInsets.all(quizSpacing(context, 10)),
      child: QuizLeftPane(
        header: _buildProgressHeader(context),
        question: _buildQuestionBody(context),
        showCorrectCircle: _showCorrectCircle,
      ),
    );

    final right = ChalkboardFrame(
      padding: EdgeInsets.all(quizSpacing(context, 10)),
      child: _buildRightPane(context),
    );

    final body = stackVertical
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: left),
              SizedBox(height: quizPaneGap(context)),
              Expanded(flex: 4, child: right),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: left),
              SizedBox(width: quizPaneGap(context)),
              Expanded(child: right),
            ],
          );

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            level.titleKo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: const [WalletStarAppBarAction()],
        ),
        body: SafeArea(
          child: Padding(padding: responsivePadding(context), child: body),
        ),
      ),
    );
  }
}

/// 오른쪽 해설 패널 — 요점 / 풀이 탭 (연산 해설 탭 구조와 동일)
class _ExplanationRightPanel extends StatelessWidget {
  const _ExplanationRightPanel({
    required this.tabController,
    required this.isCorrect,
    required this.summary,
    required this.solution,
  });

  final TabController tabController;
  final bool isCorrect;
  final String summary;
  final String solution;

  @override
  Widget build(BuildContext context) {
    final resultColor = isCorrect
        ? const Color(0xFFA5D6A7)
        : const Color(0xFFEF9A9A);
    final resultLabel = isCorrect ? '정답' : '오답';
    final labelStyle = TextStyle(
      fontSize: scaledFont(context, 12),
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: resultColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: resultColor.withValues(alpha: 0.75)),
              ),
              child: Text(
                resultLabel,
                style: TextStyle(
                  color: resultColor,
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, 11),
                ),
              ),
            ),
            SizedBox(width: quizSpacing(context, 8)),
            Expanded(
              child: Material(
                color: Colors.black.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(10),
                child: TabBar(
                  controller: tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: const Color(0xFF26A69A).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF80CBC4)),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: labelStyle,
                  unselectedLabelStyle: labelStyle,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: '요점', height: 34),
                    Tab(text: '풀이', height: 34),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: quizSpacing(context, 6)),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              _ExplainScrollBody(
                text: summary,
                accent: const Color(0xFFFFF59D),
              ),
              _ExplainScrollBody(
                text: solution,
                accent: const Color(0xFFB3E5FC),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExplainScrollBody extends StatelessWidget {
  const _ExplainScrollBody({required this.text, required this.accent});

  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(quizSpacing(context, 12)),
        child: Text(
          text,
          style: TextStyle(
            color: _chalkWhite.withValues(alpha: 0.94),
            fontSize: scaledFont(context, 13),
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
