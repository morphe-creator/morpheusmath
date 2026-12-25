import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_cloud_progress.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_diagnostic_history.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_philosopher_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/correct_answer_circle_overlay.dart';

/// 한 문항씩 푸는 사지선다. 다 풀면 결과 화면으로 바뀐다.
class StagedReadingQuizScreen extends ConsumerStatefulWidget {
  const StagedReadingQuizScreen({
    super.key,
    required this.fieldId,
    required this.unitId,
  });

  final String fieldId;
  final String unitId;

  @override
  ConsumerState<StagedReadingQuizScreen> createState() =>
      _StagedReadingQuizScreenState();
}

class _PreparedItem {
  _PreparedItem({
    required this.question,
    required this.choices,
    required this.answerIndex,
  });

  final StagedReadingQuestion question;
  final List<String> choices;
  final int answerIndex;
}

class _StagedReadingQuizScreenState
    extends ConsumerState<StagedReadingQuizScreen> {
  StagedReadingUnit? _unit;
  final List<_PreparedItem> _items = [];
  final List<int?> _picked = [];
  var _index = 0;
  var _showResult = false;
  var _ready = false;
  var _blocked = false;
  var _entryCost = 0;
  var _allUsed = false;
  var _resultStars = 0;
  var _nextTeaser = '';
  final _random = Random();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_prepare());
    });
  }

  Future<void> _prepare() async {
    final unit = StagedReadingCatalog.byId(widget.unitId);
    _unit = unit != null && unit.field == widget.fieldId ? unit : null;
    final current = _unit;
    if (current == null) {
      setState(() => _ready = true);
      return;
    }
    final opened = await stagedReadingOpenOrLock(
      context: context,
      ref: ref,
      unit: current,
      quiz: true,
      open: () async {},
    );
    if (!opened) {
      if (mounted) context.pop();
      return;
    }
    _boot(current);
    if (_allUsed) {
      setState(() => _ready = true);
      return;
    }
    await _charge(current);
  }

  void _boot(StagedReadingUnit unit) {
    final used = StagedReadingDiagnosticHistory.load(
      ref.read(sharedPreferencesProvider),
    );
    final questions = [
      for (final question in unit.questions)
        if (!used.contains(question.id)) question,
    ];
    _items
      ..clear()
      ..addAll([for (final question in questions) _prepareItem(question)]);
    _picked
      ..clear()
      ..addAll(List<int?>.filled(_items.length, null));
    _index = 0;
    _showResult = false;
    _allUsed = unit.questions.isNotEmpty && _items.isEmpty;
  }

  _PreparedItem _prepareItem(StagedReadingQuestion question) {
    final order = List<int>.generate(question.choices.length, (i) => i)
      ..shuffle(_random);
    return _PreparedItem(
      question: question,
      choices: [for (final i in order) question.choices[i]],
      answerIndex: order.indexOf(question.answerIndex),
    );
  }

  Future<void> _charge(StagedReadingUnit unit) async {
    final store = ref.read(lessonMasteryStoreProvider);
    final wallet = ref.read(gamificationRepositoryProvider);
    final stage = StagedReadingProgress.quizStage(unit);
    final plan = StagedReadingProgress.entryPlan(store, unit, stage);
    if (plan.cost <= 0) {
      setState(() {
        _ready = true;
        _blocked = false;
      });
      return;
    }
    if (wallet.blueStars < plan.cost) {
      setState(() {
        _ready = true;
        _blocked = true;
      });
      return;
    }
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: StagedReadingProgress.track,
      levelId: unit.id,
      stage: stage,
      category: StagedReadingProgress.ledgerCategory,
      labelKo: StagedReadingProgress.ledgerLabelKo,
    );
    if (!mounted) return;
    ref.invalidate(gamificationRepositoryProvider);
    setState(() {
      _ready = true;
      _blocked = !ok;
      if (ok) _entryCost = plan.cost;
    });
  }

  int get _correctCount {
    var n = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_picked[i] != null && _picked[i] == _items[i].answerIndex) n++;
    }
    return n;
  }

  int get _wrongCount => _items.length - _correctCount;

  void _select(int choice) {
    if (_showResult || _picked[_index] != null) return;
    final correct = choice == _items[_index].answerIndex;
    setState(() => _picked[_index] = choice);
    playQuizAnswerSound(ref, correct);
    if (!correct && _unit != null) {
      unawaited(_saveWrong(_unit!, _items[_index].question));
    }
  }

  Future<void> _saveWrong(StagedReadingUnit unit, StagedReadingQuestion question) async {
    try {
      final passage = unit.passageFor(question);
      final store = await StudyWrongNoteStore.open();
      await store.wrong('staged-reading.${unit.field}', {
        'id': '${unit.id}|${question.id}',
        'unit': unit.title,
        'prompt': question.prompt,
        'options': question.choices,
        'answer': question.answerIndex,
        'explanation': question.learnerExplanation,
        'sources': [
          {'text': [
            if (question.passageTitle.isNotEmpty) question.passageTitle,
            if (passage.isNotEmpty) ...passage else ...unit.storyParagraphs,
            if (passage.isEmpty) ...unit.explainParagraphs,
          ].join('\n\n')},
        ],
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  Future<void> _next() async {
    if (_picked[_index] == null) return;
    if (_index < _items.length - 1) {
      setState(() => _index++);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    final unit = _unit;
    if (unit == null) return;
    final stars = unit.isExam
        ? LessonStarPolicy.starsFromWrongs(_wrongCount)
        : LessonStarPolicy.starsFromAccuracy(
            correct: _correctCount,
            total: _items.length,
          );
    final store = ref.read(lessonMasteryStoreProvider);
    await store.recordBest(
      track: StagedReadingProgress.track,
      chapterKey: StagedReadingProgress.chapterKeyFor(unit),
      stage: StagedReadingProgress.quizStage(unit),
      stars: stars,
    );
    NonfictionCloudProgress.notifyChanged();
    final prefs = ref.read(sharedPreferencesProvider);
    await StagedReadingPlacementStore.recordStars(
      prefs,
      field: unit.field,
      unitId: unit.id,
      stars: stars,
    );
    final recent = StagedReadingPlacementStore.recentStars(
      prefs,
      field: unit.field,
    );
    final cue = StagedReadingAdaptivePlanner.cueAfterQuiz(
      current: unit,
      stars: stars,
      recentStarsIncludingCurrent: recent,
    );
    final pendingId = cue.kind == StagedReadingCueKind.reviewSame
        ? null
        : cue.unit.id;
    await StagedReadingPlacementStore.savePendingCue(prefs, pendingId);
    final hideTitle =
        StagedReadingAdaptive.usesCuriosityUi(cue.unit.stage) &&
        !StagedReadingPlacementStore.isRevealed(prefs, cue.unit.id) &&
        !cue.unit.isExam;
    final teaser = StagedReadingAdaptivePlanner.nextStoryTeaser(
      cue.kind == StagedReadingCueKind.reviewSame && cue.unit.id == unit.id
          ? StagedReadingAdaptivePlanner.sequentialNext(unit)
          : cue.unit,
      hideTitle: hideTitle,
    );
    if (!mounted) return;
    ref.invalidate(lessonMasteryStoreProvider);
    setState(() {
      _resultStars = stars;
      _nextTeaser = teaser;
      _showResult = true;
    });
  }

  void _goWritingOrList() {
    final unit = _unit;
    if (unit == null) return;
    if (unit.writings.isNotEmpty) {
      context.push(
        StagedReadingRoutes.writingOf(
          widget.fieldId,
          widget.unitId,
          track: StagedReadingRoutes.trackOfContext(context),
        ),
      );
      return;
    }
    final prefs = ref.read(sharedPreferencesProvider);
    final pendingId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
    final next = pendingId == null
        ? null
        : StagedReadingCatalog.byId(pendingId);
    if (next != null && next.field == unit.field && next.id != unit.id) {
      context.go(
        StagedReadingRoutes.unitOf(
          next.field,
          next.id,
          track: StagedReadingRoutes.trackOfContext(context),
        ),
      );
      return;
    }
    context.go(
      StagedReadingRoutes.stageOf(
        widget.fieldId,
        unit.stage,
        track: StagedReadingRoutes.trackOfContext(context),
      ),
    );
  }

  Widget _passagePanel(
    _PreparedItem item,
    List<String> passage, {
    required bool scrollable,
  }) {
    final content = StagedReadingParagraphs(
      title: item.question.passageTitle.trim().isEmpty
          ? '읽기 지문'
          : item.question.passageTitle,
      paragraphs: passage,
    );
    return StagedReadingCard(
      key: const ValueKey('staged-reading-passage-pane'),
      child: scrollable ? SingleChildScrollView(child: content) : content,
    );
  }

  Widget _questionPanel(
    _PreparedItem item,
    int? picked, {
    required bool scrollable,
  }) {
    final correct = picked != null && picked == item.answerIndex;
    final markSize = MediaQuery.sizeOf(context).shortestSide < 600
        ? 58.0
        : 72.0;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(right: picked == null ? 0 : markSize + 8),
          child: Text(
            item.question.prompt,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < item.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChoiceChip(
              key: ValueKey('staged-reading-choice-$_index-$i'),
              selected: picked == i,
              label: SizedBox(
                width: double.infinity,
                child: Text(
                  '${i < 5 ? const ['①', '②', '③', '④', '⑤'][i] : '${i + 1}.'}  ${item.choices[i]}',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    height: 1.4,
                  ),
                ),
              ),
              selectedColor: SocialStudyChrome.paperDeep,
              backgroundColor: SocialStudyChrome.paper,
              side: const BorderSide(color: SocialStudyChrome.line),
              onSelected: picked == null ? (_) => _select(i) : null,
            ),
          ),
      ],
    );
    final markedContent = Stack(
      clipBehavior: Clip.none,
      children: [
        content,
        if (picked != null)
          Positioned(
            key: ValueKey('staged-reading-answer-mark-$_index'),
            right: 2,
            top: 0,
            width: markSize,
            height: markSize,
            child: IgnorePointer(
              child: correct
                  ? CorrectAnswerCircleOverlay(
                      key: ValueKey('staged-reading-correct-circle-$_index'),
                      visible: true,
                    )
                  : _WrongAnswerStar(
                      key: ValueKey('staged-reading-wrong-star-$_index'),
                    ),
            ),
          ),
      ],
    );
    return StagedReadingCard(
      key: const ValueKey('staged-reading-question-pane'),
      child: scrollable
          ? SingleChildScrollView(child: markedContent)
          : markedContent,
    );
  }

  Widget _nextButton(int? picked) {
    return FilledButton(
      key: ValueKey('staged-reading-quiz-next-$_index'),
      style: FilledButton.styleFrom(
        backgroundColor: SocialStudyChrome.seal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
      ),
      onPressed: picked == null ? null : () => unawaited(_next()),
      child: Text(_index < _items.length - 1 ? '다음' : '결과 보기'),
    );
  }

  Widget _quizBody({
    required StagedReadingUnit unit,
    required _PreparedItem item,
    required List<String> passage,
    required int? picked,
    required String notice,
  }) {
    final reading = passage.isNotEmpty
        ? passage
        : [...unit.storyParagraphs, ...unit.explainParagraphs];
    return LayoutBuilder(
      key: ValueKey('staged-reading-quiz-${unit.id}-$_index'),
      builder: (context, box) {
        final narrow = box.maxWidth < 720;
        if (narrow) {
          return ListView(
            key: ValueKey('staged-reading-quiz-narrow-${unit.id}-$_index'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (_index == 0 && notice.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    notice,
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              _passagePanel(item, reading, scrollable: false),
              const SizedBox(height: 12),
              _questionPanel(item, picked, scrollable: false),
              const SizedBox(height: 16),
              _nextButton(picked),
            ],
          );
        }
        return Padding(
          key: ValueKey('staged-reading-quiz-wide-${unit.id}-$_index'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_index == 0 && notice.isNotEmpty) ...[
                Text(
                  notice,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _passagePanel(item, reading, scrollable: true),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _questionPanel(
                              item,
                              picked,
                              scrollable: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _nextButton(picked),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    if (!_ready) {
      return const StagedReadingScaffold(
        title: '문제',
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (unit == null) {
      return const StagedReadingScaffold(
        title: '문제',
        body: Center(child: Text('문제를 찾지 못했어요.')),
      );
    }
    if (_blocked) {
      return StagedReadingScaffold(
        title: unit.displayTitle,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              '하늘별이 모자라 문제를 열 수 없어요. 별이 조금 모이면 다시 시도해 주세요.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    if (_allUsed) {
      return StagedReadingScaffold(
        title: unit.displayTitle,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [
            const Text(
              '이 평가의 문항은 입학시험에서 이미 나왔어요. 다른 단원이나 평가로 이어 가면 돼요.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _goWritingOrList,
              child: Text(unit.writings.isEmpty ? '목록으로' : '생각 쓰러 가기'),
            ),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return const StagedReadingScaffold(
        title: '문제',
        body: Center(child: Text('문제를 찾지 못했어요.')),
      );
    }
    if (_showResult) {
      return _ResultView(
        unit: unit,
        items: _items,
        picked: _picked,
        correctCount: _correctCount,
        stars: _resultStars,
        nextTeaser: _nextTeaser,
        onContinue: _goWritingOrList,
        onRetry: () {
          setState(() {
            _index = 0;
            _showResult = false;
            for (var i = 0; i < _picked.length; i++) {
              _picked[i] = null;
            }
          });
        },
      );
    }

    final item = _items[_index];
    final passage = unit.passageFor(item.question);
    final picked = _picked[_index];
    final notice = !unit.isExam && unit.stage <= 5
        ? ''
        : stagedReadingEntryNotice(_entryCost);
    return StagedReadingScaffold(
      title: '${unit.displayTitle}  ·  ${_index + 1}/${_items.length}',
      body: _quizBody(
        unit: unit,
        item: item,
        passage: passage,
        picked: picked,
        notice: notice,
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.unit,
    required this.items,
    required this.picked,
    required this.correctCount,
    required this.stars,
    required this.nextTeaser,
    required this.onContinue,
    required this.onRetry,
  });

  final StagedReadingUnit unit;
  final List<_PreparedItem> items;
  final List<int?> picked;
  final int correctCount;
  final int stars;
  final String nextTeaser;
  final VoidCallback onContinue;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final showPhilosophers =
        unit.introPlacement == StagedReadingIntroPlacement.afterQuestions &&
        (unit.philosophers.isNotEmpty ||
            unit.afterQuestionPhilosophers.isNotEmpty);
    return StagedReadingScaffold(
      title: '${unit.displayTitle} 결과',
      body: ListView(
        key: ValueKey('staged-reading-result-${unit.id}'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          StagedReadingCard(
            highlighted: true,
            child: Text(
              '${items.length}문제 가운데 $correctCount문제를 맞혔어요. 별 $stars개를 받았어요.',
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w900,
                fontSize: 18,
                height: 1.4,
              ),
            ),
          ),
          if (nextTeaser.isNotEmpty) ...[
            const SizedBox(height: 10),
            StagedReadingCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_stories_outlined,
                    color: SocialStudyChrome.seal,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '다음 이야기 예고  $nextTeaser',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w800,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++) ...[
            _ResultItem(index: i, item: items[i], picked: picked[i]),
            const SizedBox(height: 10),
          ],
          if (showPhilosophers) ...[
            const SizedBox(height: 8),
            StagedReadingPhilosopherBlock(
              philosophers: unit.philosophers,
              passages: unit.afterQuestionPhilosophers,
            ),
            const SizedBox(height: 8),
          ],
          if (unit.connect.isNotEmpty &&
              unit.introPlacement ==
                  StagedReadingIntroPlacement.afterQuestions) ...[
            StagedReadingParagraphs(
              title: '이어서 생각하기',
              paragraphs: unit.connect,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            key: ValueKey('staged-reading-result-actions-${unit.id}'),
            children: [
              Expanded(
                child: OutlinedButton(
                  key: ValueKey('staged-reading-result-retry-${unit.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SocialStudyChrome.seal,
                    side: const BorderSide(color: SocialStudyChrome.seal),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: onRetry,
                  child: const Text('다시 풀기'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: ValueKey('staged-reading-result-continue-${unit.id}'),
                  style: FilledButton.styleFrom(
                    backgroundColor: SocialStudyChrome.seal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: onContinue,
                  child: Text(
                    unit.writings.isNotEmpty
                        ? '생각 쓰러 가기'
                        : (nextTeaser.isNotEmpty ? '다음으로' : '목록으로'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WrongAnswerStar extends StatelessWidget {
  const _WrongAnswerStar({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 520),
      curve: Curves.elasticOut,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: (1 - value) * -0.45,
          child: Transform.scale(scale: value, child: child),
        );
      },
      child: const Icon(
        Icons.star_rounded,
        color: Color(0xFFFF7043),
        shadows: [
          Shadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
    );
  }
}

class _ResultItem extends StatelessWidget {
  const _ResultItem({
    required this.index,
    required this.item,
    required this.picked,
  });

  final int index;
  final _PreparedItem item;
  final int? picked;

  @override
  Widget build(BuildContext context) {
    final correct = picked != null && picked == item.answerIndex;
    final marks = const ['①', '②', '③', '④', '⑤'];
    return StagedReadingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${index + 1}. ${correct ? '맞았어요' : '다시 살펴봐요'}',
            style: TextStyle(
              color: correct
                  ? SocialStudyChrome.peace
                  : SocialStudyChrome.justice,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.question.prompt,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '정답  ${marks[item.answerIndex]}  ${item.choices[item.answerIndex]}',
            style: const TextStyle(color: SocialStudyChrome.ink, height: 1.4),
          ),
          if (picked != null && picked != item.answerIndex)
            Text(
              '내가 고른 답  ${marks[picked!]}  ${item.choices[picked!]}',
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                height: 1.4,
              ),
            ),
          if (item.question.learnerExplanation.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.question.learnerExplanation,
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
