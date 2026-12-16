import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/learning_entry_confirm_dialog.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_philosopher_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_narrated_comic.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';

/// 이야기·설명 글을 읽고 문제로 넘어가는 화면.
class StagedReadingUnitScreen extends ConsumerStatefulWidget {
  const StagedReadingUnitScreen({
    super.key,
    required this.fieldId,
    required this.unitId,
  });

  final String fieldId;
  final String unitId;

  @override
  ConsumerState<StagedReadingUnitScreen> createState() =>
      _StagedReadingUnitScreenState();
}

class _StagedReadingUnitScreenState
    extends ConsumerState<StagedReadingUnitScreen> {
  var _ready = false;
  var _blocked = false;
  var _entryCost = 0;
  var _showQuestionFirst = false;
  var _showReflection = false;
  static const _goalHiddenKey = 'staged_reading_hide_goal_v1';
  var _readingGoalHidden = false;
  var _showNarration = false;
  var _elementaryInfoTab = 0;

  StagedReadingUnit? get _unit {
    final unit = StagedReadingCatalog.byId(widget.unitId);
    if (unit == null || unit.field != widget.fieldId) return null;
    return unit;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_prepare());
    });
  }

  Future<void> _prepare() async {
    final unit = _unit;
    if (unit == null) {
      setState(() => _ready = true);
      return;
    }
    final store = ref.read(lessonMasteryStoreProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    _readingGoalHidden = prefs.getBool(_goalHiddenKey) ?? false;
    final cueId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
    final startId = StagedReadingPlacementStore.loadPlacement(
      prefs,
      field: unit.field,
    )?.startUnit()?.id;
    if (!StagedReadingProgress.unitUnlocked(
      store,
      unit,
      adaptiveCueUnitId: cueId,
      placementStartUnitId: startId,
    )) {
      final opened = await stagedReadingOpenOrLock(
        context: context,
        ref: ref,
        unit: unit,
        quiz: false,
        open: () async {},
      );
      if (!opened && mounted) {
        context.pop();
        return;
      }
    }
    await StagedReadingPlacementStore.markRevealed(prefs, unit.id);
    if (mounted &&
        !unit.isExam &&
        StagedReadingAdaptive.usesCuriosityUi(unit.stage)) {
      _showQuestionFirst = true;
    }
    await _charge(unit);
  }

  Future<void> _charge(StagedReadingUnit unit) async {
    final store = ref.read(lessonMasteryStoreProvider);
    final wallet = ref.read(gamificationRepositoryProvider);
    final plan = StagedReadingProgress.entryPlan(
      store,
      unit,
      LessonStage.concept,
    );
    if (plan.cost <= 0) {
      setState(() {
        _ready = true;
        _blocked = false;
      });
      return;
    }
    final confirmed = await LearningEntryConfirmDialog.show(
      context,
      title: unit.displayTitle,
      blueCost: plan.cost,
    );
    if (!confirmed) {
      if (mounted) await Navigator.of(context).maybePop();
      return;
    }
    if (!mounted) return;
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
      stage: LessonStage.concept,
      category: StagedReadingProgress.ledgerCategory,
      labelKo: StagedReadingProgress.ledgerLabelKo,
      costOverride: plan.cost,
    );
    if (!mounted) return;
    ref.invalidate(gamificationRepositoryProvider);
    setState(() {
      _ready = true;
      _blocked = !ok;
      if (ok) _entryCost = plan.cost;
    });
  }

  Future<void> _startQuiz(StagedReadingUnit unit) async {
    final store = ref.read(lessonMasteryStoreProvider);
    await StagedReadingProgress.recordReadingComplete(store, unit);
    ref.invalidate(lessonMasteryStoreProvider);
    if (!mounted) return;
    await stagedReadingOpenOrLock(
      context: context,
      ref: ref,
      unit: unit,
      quiz: true,
      open: () async {
        if (!mounted) return;
        context.push(
          StagedReadingRoutes.quizOf(
            widget.fieldId,
            widget.unitId,
            track: StagedReadingRoutes.trackOfContext(context),
          ),
        );
      },
    );
  }

  Widget _glossaryCard(StagedReadingUnit unit) {
    return StagedReadingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '단어정리',
            style: TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in unit.glossary.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${entry.key}  ·  ${entry.value}',
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _readingChildren(
    StagedReadingUnit unit,
    Map<String, List<String>> examPassages,
  ) {
    if (_usesElementaryReadingFlow(unit)) {
      return [
        if (unit.philosophers.isNotEmpty) ...[
          StagedReadingCard(
            key: ValueKey('staged-reading-philosopher-words-${unit.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final philosopher in unit.philosophers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${philosopher.nameKo} : ',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          TextSpan(text: philosopher.oneLine),
                        ],
                      ),
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (unit.storyParagraphs.isNotEmpty) ...[
          StagedReadingCard(
            key: ValueKey('staged-reading-story-${unit.id}'),
            child: StagedReadingParagraphs(
              title: '본문',
              paragraphs: unit.storyParagraphs,
              source: 'story',
            ),
          ),
          const SizedBox(height: 12),
        ],
      ];
    }

    return [
      if (unit.introPlacement == StagedReadingIntroPlacement.frontHint &&
          (unit.frontHint.isNotEmpty || unit.philosophers.isNotEmpty)) ...[
        StagedReadingPhilosopherBlock(
          heading: '읽기 전에',
          philosophers: unit.philosophers,
          passages: unit.frontHint,
        ),
        const SizedBox(height: 12),
      ],
      if (unit.isExam)
        for (final entry in examPassages.entries) ...[
          StagedReadingCard(
            child: StagedReadingParagraphs(
              title: entry.key,
              paragraphs: entry.value,
            ),
          ),
          const SizedBox(height: 12),
        ]
      else if (unit.storyParagraphs.isNotEmpty) ...[
        StagedReadingCard(
          child: StagedReadingParagraphs(
            title: '이야기 읽기',
            paragraphs: unit.storyParagraphs,
          ),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  List<Widget> _explanationChildren(StagedReadingUnit unit) {
    if (_usesElementaryReadingFlow(unit)) {
      return [
        if (unit.explainParagraphs.isNotEmpty) ...[
          StagedReadingCard(
            key: ValueKey('staged-reading-commentary-${unit.id}'),
            child: StagedReadingParagraphs(
              title: '해설',
              paragraphs: unit.explainParagraphs,
              source: 'explain',
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (unit.glossary.isNotEmpty) ...[
          _glossaryCard(unit),
          const SizedBox(height: 12),
        ],
        FilledButton(
          key: ValueKey('staged-reading-open-reflection-${unit.id}'),
          style: FilledButton.styleFrom(
            backgroundColor: SocialStudyChrome.seal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => setState(() => _showReflection = true),
          child: const Text('생각해보기'),
        ),
      ];
    }

    return [
      if (!unit.isExam &&
          unit.introPlacement == StagedReadingIntroPlacement.afterStory &&
          (unit.afterStoryPhilosophers.isNotEmpty ||
              unit.philosophers.isNotEmpty)) ...[
        StagedReadingPhilosopherBlock(
          philosophers: unit.philosophers,
          passages: unit.afterStoryPhilosophers,
        ),
        const SizedBox(height: 12),
      ],
      if (!unit.isExam && unit.explainParagraphs.isNotEmpty) ...[
        StagedReadingCard(
          child: StagedReadingParagraphs(
            title: '설명 글',
            paragraphs: unit.explainParagraphs,
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (!unit.isExam && unit.glossary.isNotEmpty) ...[
        _glossaryCard(unit),
        const SizedBox(height: 12),
      ],
      if (unit.connect.isNotEmpty) ...[
        StagedReadingCard(
          child: StagedReadingParagraphs(
            title: '이어서 생각하기',
            paragraphs: unit.connect,
          ),
        ),
        const SizedBox(height: 12),
      ],
      FilledButton(
        key: ValueKey('staged-reading-start-quiz-${unit.id}'),
        style: FilledButton.styleFrom(
          backgroundColor: SocialStudyChrome.seal,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: () => _startQuiz(unit),
        child: const Text('문제 풀기'),
      ),
    ];
  }

  bool _usesElementaryReadingFlow(StagedReadingUnit unit) =>
      !unit.isExam && unit.stage <= 5;

  List<String> _reflectionParagraphs(StagedReadingUnit unit) {
    final paragraphs = unit.connect.toList();
    if (paragraphs.isNotEmpty &&
        paragraphs.first.length <= 30 &&
        paragraphs.first.contains('생각')) {
      paragraphs.removeAt(0);
    }
    if (paragraphs.isNotEmpty) return paragraphs;
    return unit.philosophers
        .map((philosopher) => philosopher.oneLine.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  Widget _reflectionBody(StagedReadingUnit unit) {
    final names = unit.philosophers
        .map((philosopher) => philosopher.nameKo.trim())
        .where((name) => name.isNotEmpty)
        .join(' · ');
    final heading = unit.field == StagedReadingField.philosophy.id
        ? (names.isEmpty ? '철학자의 생각' : '$names의 생각')
        : '우리 주변에서 더 찾아보기';
    final paragraphs = _reflectionParagraphs(unit);

    return Padding(
      key: ValueKey('staged-reading-reflection-${unit.id}'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StagedReadingCard(
              highlighted: true,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: SocialStudyChrome.seal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            heading,
                            style: const TextStyle(
                              color: SocialStudyChrome.seal,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    StagedReadingParagraphs(paragraphs: paragraphs),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: ValueKey('staged-reading-start-quiz-${unit.id}'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => _startQuiz(unit),
            child: const Text('문제 풀기'),
          ),
        ],
      ),
    );
  }

  List<({String name, String line})> _elementaryPhilosopherQuotes(
    StagedReadingUnit unit,
  ) {
    const knownNames = {
      '공자',
      '맹자',
      '순자',
      '장자',
      '노자',
      '왕양명',
      '소크라테스',
      '플라톤',
      '아리스토텔레스',
      '에피쿠로스',
      '에픽테토스',
      '칸트',
      '밀',
      '듀이',
      '베이컨',
      '불교',
    };
    final allowedNames = {
      ...knownNames,
      for (final philosopher in unit.philosophers) philosopher.nameKo.trim(),
    };
    final quotes = <String, String>{};
    final sourceLines = [
      ...unit.frontHint,
      ...unit.afterStoryPhilosophers,
      ...unit.afterQuestionPhilosophers,
    ];
    final namedLine = RegExp(r'^([^:：|｜]{1,20})\s*[:：|｜]\s*(.+)$');
    for (final source in sourceLines) {
      final text = source.trim();
      if (text.isEmpty || text.startsWith('※')) continue;
      final match = namedLine.firstMatch(text);
      if (match == null) continue;
      final name = match
          .group(1)!
          .trim()
          .replaceFirst(RegExp(r'의\s*(생각|가르침)$'), '');
      final line = match.group(2)!.trim();
      if (!allowedNames.contains(name) || line.isEmpty) continue;
      quotes.putIfAbsent(name, () => line);
    }
    for (final philosopher in unit.philosophers) {
      final name = philosopher.nameKo.trim();
      final line = philosopher.oneLine.trim();
      if (name.isEmpty || line.isEmpty) continue;
      quotes.putIfAbsent(name, () => line);
    }
    return [
      for (final entry in quotes.entries) (name: entry.key, line: entry.value),
    ];
  }

  Widget _elementaryPhilosopherWords(StagedReadingUnit unit) {
    final quotes = _elementaryPhilosopherQuotes(unit);
    return StagedReadingCard(
      key: ValueKey('staged-reading-philosopher-words-${unit.id}'),
      highlighted: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final quote in quotes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${quote.name}의 말 : ',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    TextSpan(text: quote.line),
                  ],
                ),
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontSize: 16,
                  height: 1.35,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _elementaryStoryCard(StagedReadingUnit unit) {
    return StagedReadingCard(
      key: ValueKey('staged-reading-story-${unit.id}'),
      child: StagedReadingParagraphs(
        title: '본문',
        paragraphs: unit.storyParagraphs,
        source: 'story',
      ),
    );
  }

  Widget _elementaryInfoTabs() {
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<int>(
        key: const ValueKey('staged-reading-info-tabs'),
        segments: const [
          ButtonSegment<int>(
            value: 0,
            label: Text(
              '해설',
              key: ValueKey('staged-reading-info-tab-commentary'),
            ),
            icon: Icon(Icons.menu_book_outlined, size: 18),
          ),
          ButtonSegment<int>(
            value: 1,
            label: Text(
              '단어정리',
              key: ValueKey('staged-reading-info-tab-glossary'),
            ),
            icon: Icon(Icons.text_fields_rounded, size: 18),
          ),
          ButtonSegment<int>(
            value: 2,
            label: Text('다음'),
            icon: Icon(Icons.psychology_alt_outlined, size: 18),
          ),
        ],
        selected: {_elementaryInfoTab},
        showSelectedIcon: false,
        onSelectionChanged: (selection) {
          final selected = selection.first;
          if (selected == 2) {
            setState(() => _showReflection = true);
          } else {
            setState(() => _elementaryInfoTab = selected);
          }
        },
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : SocialStudyChrome.seal,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? SocialStudyChrome.seal
                : Colors.white,
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: SocialStudyChrome.seal),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }

  Widget _elementarySelectedInfo(StagedReadingUnit unit) {
    if (_elementaryInfoTab == 1) {
      if (unit.glossary.isEmpty) {
        return const StagedReadingCard(
          child: Text(
            '이번 글에서 따로 정리할 단어가 없어요.',
            style: TextStyle(color: SocialStudyChrome.ink, height: 1.5),
          ),
        );
      }
      return _glossaryCard(unit);
    }
    return StagedReadingCard(
      key: ValueKey('staged-reading-commentary-${unit.id}'),
      child: StagedReadingParagraphs(
        title: '해설',
        paragraphs: unit.explainParagraphs,
        source: 'explain',
      ),
    );
  }

  Widget _elementaryReadingBody({
    required StagedReadingUnit unit,
    required String notice,
  }) {
    return LayoutBuilder(
      key: ValueKey('staged-reading-unit-body-${unit.id}'),
      builder: (context, box) {
        final narrow = box.maxWidth < 720;
        final philosopherQuotes = _elementaryPhilosopherQuotes(unit);
        final hasSpeech = usesPhilosophyPassageSpeech(unit);
        final hasGoal =
            unit.field != StagedReadingField.philosophy.id &&
            unit.frontHint.isNotEmpty;
        final goalToggle = hasGoal
            ? OutlinedButton.icon(
                key: const ValueKey('staged-reading-goal-toggle'),
                icon: Icon(
                  _readingGoalHidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                label: Text(_readingGoalHidden ? '목표 보이기' : '목표 숨기기'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SocialStudyChrome.ink,
                  side: const BorderSide(color: SocialStudyChrome.line),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () {
                  final hide = !_readingGoalHidden;
                  setState(() => _readingGoalHidden = hide);
                  unawaited(
                    ref
                        .read(sharedPreferencesProvider)
                        .setBool(_goalHiddenKey, hide),
                  );
                },
              )
            : null;
        final heading = <Widget>[
          if (hasSpeech) ...[
            PhilosophyPassageSpeechBar(
              onOpenNarration: stagedReadingComicAsset(unit) == null
                  ? null
                  : () => setState(() => _showNarration = true),
              trailing: goalToggle,
            ),
            const SizedBox(height: 8),
          ] else if (goalToggle != null) ...[
            Align(alignment: Alignment.centerLeft, child: goalToggle),
            const SizedBox(height: 8),
          ],
          if (notice.isNotEmpty) ...[
            Text(
              notice,
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (hasGoal && !_readingGoalHidden)
            StagedReadingCard(
              key: const ValueKey('staged-reading-reading-goal'),
              child: StagedReadingParagraphs(
                title: '오늘의 읽기 목표',
                paragraphs: unit.frontHint,
              ),
            ),
          if (philosopherQuotes.isNotEmpty) ...[
            if (notice.isNotEmpty) const SizedBox(height: 6),
            _elementaryPhilosopherWords(unit),
          ],
          const SizedBox(height: 6),
        ];

        if (narrow) {
          return ListView(
            key: ValueKey('staged-reading-unit-narrow-${unit.id}'),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
            children: [
              ...heading,
              _elementaryStoryCard(unit),
              const SizedBox(height: 12),
              _elementarySelectedInfo(unit),
              const SizedBox(height: 12),
              _elementaryInfoTabs(),
            ],
          );
        }

        return Padding(
          key: ValueKey('staged-reading-unit-wide-${unit.id}'),
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...heading,
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: ListView(
                        key: const ValueKey('staged-reading-unit-reading-pane'),
                        children: [_elementaryStoryCard(unit)],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ListView(
                              key: const ValueKey(
                                'staged-reading-unit-explanation-pane',
                              ),
                              children: [_elementarySelectedInfo(unit)],
                            ),
                          ),
                          const SizedBox(height: 10),
                          _elementaryInfoTabs(),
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

  Widget _elementaryNarrationScreen(StagedReadingUnit unit) {
    return ColoredBox(
      key: ValueKey('staged-reading-narration-fullscreen-${unit.id}'),
      color: Colors.black,
      child: StagedReadingNarratedComic(
        unit: unit,
        fullScreen: true,
        sideControls: PhilosophyPassageFullscreenControls(
          onClose: () => setState(() => _showNarration = false),
        ),
      ),
    );
  }

  Widget _readingBody({
    required StagedReadingUnit unit,
    required Map<String, List<String>> examPassages,
    required String notice,
  }) {
    if (_usesElementaryReadingFlow(unit)) {
      return _elementaryReadingBody(unit: unit, notice: notice);
    }
    final reading = _readingChildren(unit, examPassages);
    final explanation = _explanationChildren(unit);
    return LayoutBuilder(
      key: ValueKey('staged-reading-unit-body-${unit.id}'),
      builder: (context, box) {
        final narrow = box.maxWidth < 720;
        if (narrow) {
          return ListView(
            key: ValueKey('staged-reading-unit-narrow-${unit.id}'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (notice.isNotEmpty) ...[
                Text(
                  notice,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ...reading,
              ...explanation,
            ],
          );
        }
        return Padding(
          key: ValueKey('staged-reading-unit-wide-${unit.id}'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice.isNotEmpty) ...[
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
                      child: ListView(
                        key: const ValueKey('staged-reading-unit-reading-pane'),
                        children: reading,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: ListView(
                        key: const ValueKey(
                          'staged-reading-unit-explanation-pane',
                        ),
                        children: explanation,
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
    ref.watch(lessonMasteryStoreProvider);
    final unit = _unit;
    if (unit == null) {
      return const StagedReadingScaffold(
        title: '독해 훈련소',
        body: Center(child: Text('단원을 찾지 못했어요.')),
      );
    }
    if (!_ready) {
      return StagedReadingScaffold(
        title: unit.displayTitle,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_blocked) {
      return StagedReadingScaffold(
        title: unit.displayTitle,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              '하늘별이 모자라 이 단원을 열 수 없어요. 별이 조금 모이면 다시 시도해 주세요.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_showQuestionFirst &&
        !unit.isExam &&
        StagedReadingAdaptive.usesCuriosityUi(unit.stage)) {
      return StagedReadingScaffold(
        title: '오늘의 궁금한 질문',
        body: ListView(
          key: ValueKey('staged-reading-question-first-${unit.id}'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            StagedReadingCard(
              highlighted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: SocialStudyChrome.seal,
                      ),
                      SizedBox(width: 8),
                      Text(
                        '오늘의 궁금한 질문',
                        style: TextStyle(
                          color: SocialStudyChrome.seal,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    StagedReadingAdaptivePlanner.curiosityQuestion(unit),
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '이야기를 읽으면 이 질문의 실마리를 찾을 수 있어요.',
                    style: TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: ValueKey('staged-reading-open-story-${unit.id}'),
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => setState(() => _showQuestionFirst = false),
              child: const Text('이야기 열어 보기'),
            ),
          ],
        ),
      );
    }

    final examPassages = <String, List<String>>{};
    if (unit.isExam) {
      for (final question in unit.questions) {
        if (!question.hasAttachedPassage) continue;
        final key = question.passageTitle.trim().isEmpty
            ? '지문 ${examPassages.length + 1}'
            : question.passageTitle.trim();
        examPassages.putIfAbsent(key, () => question.passageParagraphs);
      }
    }
    final notice = _usesElementaryReadingFlow(unit)
        ? ''
        : stagedReadingEntryNotice(_entryCost);

    if (_showReflection && _usesElementaryReadingFlow(unit)) {
      return StagedReadingScaffold(
        title: '생각해보기',
        onBack: () => setState(() => _showReflection = false),
        body: _reflectionBody(unit),
      );
    }

    final scaffold = StagedReadingScaffold(
      title: unit.displayTitle,
      body: _readingBody(
        unit: unit,
        examPassages: examPassages,
        notice: notice,
      ),
    );
    if (!usesPhilosophyPassageSpeech(unit)) return scaffold;
    return PhilosophyPassageSpeechHost(
      unit: unit,
      autoStart: false,
      storyOnly: false,
      onSpeakingExplain: () {
        if (_elementaryInfoTab != 0) {
          setState(() => _elementaryInfoTab = 0);
        }
      },
      child: _showNarration ? _elementaryNarrationScreen(unit) : scaffold,
    );
  }
}
