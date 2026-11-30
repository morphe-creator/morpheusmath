import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_philosopher_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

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
    if (!StagedReadingProgress.unitUnlocked(store, unit)) {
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
        context.push(StagedReadingRoutes.quizOf(widget.fieldId, widget.unitId));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(lessonMasteryStoreProvider);
    final unit = _unit;
    if (unit == null) {
      return const StagedReadingScaffold(
        title: '단계별 훈련',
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
    final notice = stagedReadingEntryNotice(_entryCost);

    return StagedReadingScaffold(
      title: unit.displayTitle,
      body: ListView(
        key: ValueKey('staged-reading-unit-body-${unit.id}'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (notice.isNotEmpty)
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
          if (unit.introPlacement == StagedReadingIntroPlacement.frontHint &&
              (unit.frontHint.isNotEmpty || unit.philosophers.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: StagedReadingPhilosopherBlock(
                heading: '읽기 전에',
                philosophers: unit.philosophers,
                passages: unit.frontHint,
              ),
            ),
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
          else ...[
            if (unit.storyParagraphs.isNotEmpty) ...[
              StagedReadingCard(
                child: StagedReadingParagraphs(
                  title: '이야기 읽기',
                  paragraphs: unit.storyParagraphs,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (unit.introPlacement ==
                    StagedReadingIntroPlacement.afterStory &&
                (unit.afterStoryPhilosophers.isNotEmpty ||
                    unit.philosophers.isNotEmpty)) ...[
              StagedReadingPhilosopherBlock(
                philosophers: unit.philosophers,
                passages: unit.afterStoryPhilosophers,
              ),
              const SizedBox(height: 12),
            ],
            if (unit.explainParagraphs.isNotEmpty) ...[
              StagedReadingCard(
                child: StagedReadingParagraphs(
                  title: '설명 글',
                  paragraphs: unit.explainParagraphs,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (unit.glossary.isNotEmpty) ...[
              StagedReadingCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '쉬운 뜻',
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
              ),
              const SizedBox(height: 12),
            ],
          ],
          if (unit.connect.isNotEmpty) ...[
            StagedReadingParagraphs(
              title: '이어서 생각하기',
              paragraphs: unit.connect,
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
        ],
      ),
    );
  }
}
