import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_philosopher_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 이야기·설명 글을 읽고 문제로 넘어가는 화면.
class StagedReadingUnitScreen extends StatelessWidget {
  const StagedReadingUnitScreen({
    super.key,
    required this.fieldId,
    required this.unitId,
  });

  final String fieldId;
  final String unitId;

  @override
  Widget build(BuildContext context) {
    final unit = StagedReadingCatalog.byId(unitId);
    if (unit == null || unit.field != fieldId) {
      return const StagedReadingScaffold(
        title: '단계별 훈련',
        body: Center(child: Text('단원을 찾지 못했어요.')),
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

    return StagedReadingScaffold(
      title: unit.displayTitle,
      body: ListView(
        key: ValueKey('staged-reading-unit-body-$unitId'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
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
            key: ValueKey('staged-reading-start-quiz-$unitId'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => context.push(
              StagedReadingRoutes.quizOf(fieldId, unitId),
            ),
            child: const Text('문제 풀기'),
          ),
        ],
      ),
    );
  }
}
