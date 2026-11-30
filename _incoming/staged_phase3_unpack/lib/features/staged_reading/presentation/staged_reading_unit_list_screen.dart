import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 한 단계의 단원과 통합 평가 목록.
class StagedReadingUnitListScreen extends ConsumerWidget {
  const StagedReadingUnitListScreen({
    super.key,
    required this.fieldId,
    required this.stage,
  });

  final String fieldId;
  final int stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(lessonMasteryStoreProvider);
    final store = ref.read(lessonMasteryStoreProvider);
    final units = StagedReadingCatalog.regularUnits(fieldId, stage);
    final exams = StagedReadingCatalog.exams(fieldId, stage);
    final field = StagedReadingField.byId(fieldId);
    final fieldLabel = field?.labelKo ?? '단계별 훈련';

    return StagedReadingScaffold(
      title: '$fieldLabel $stage단계',
      body: ListView(
        key: ValueKey('staged-reading-unit-list-$fieldId-$stage'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (units.isEmpty && exams.isEmpty)
            const Text(
              '아직 열린 단원이 없어요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          for (final unit in units) ...[
            _UnitCard(unit: unit, store: store),
            const SizedBox(height: 10),
          ],
          if (exams.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Text(
                '통합 평가',
                style: TextStyle(
                  color: SocialStudyChrome.seal,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            for (final exam in exams) ...[
              _UnitCard(unit: exam, store: store),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _UnitCard extends ConsumerWidget {
  const _UnitCard({required this.unit, required this.store});

  final StagedReadingUnit unit;
  final LessonMasteryStore store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = StagedReadingProgress.unitUnlocked(store, unit);
    final quizStars = StagedReadingProgress.stars(
          store,
          unit,
          StagedReadingProgress.quizStage(unit),
        ) ??
        0;
    final badge = unit.isExam
        ? (unit.number == 101 ? 'A' : 'B')
        : unit.number.toString().padLeft(2, '0');
    final subtitle = unlocked
        ? (quizStars > 0
            ? '문제 ${unit.questions.length}'
                '${unit.writings.isEmpty ? '' : ' · 생각 쓰기 ${unit.writings.length}'}'
                ' · 별 $quizStars'
            : '문제 ${unit.questions.length}'
                '${unit.writings.isEmpty ? '' : ' · 생각 쓰기 ${unit.writings.length}'}')
        : '아직 잠겨 있어요';
    return StagedReadingCard(
      key: ValueKey('staged-reading-unit-${unit.id}'),
      onTap: () async {
        await stagedReadingOpenOrLock(
          context: context,
          ref: ref,
          unit: unit,
          quiz: false,
          open: () async {
            if (!context.mounted) return;
            context.push(
              StagedReadingRoutes.unitOf(unit.field, unit.id),
            );
          },
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: unlocked
                ? SocialStudyChrome.paperDeep
                : SocialStudyChrome.line,
            foregroundColor: SocialStudyChrome.ink,
            child: Text(
              unlocked ? badge : '',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unit.displayTitle,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: SocialStudyChrome.inkSoft),
                ),
              ],
            ),
          ),
          Icon(
            unlocked ? Icons.chevron_right : Icons.lock_outline,
            color: SocialStudyChrome.inkSoft,
          ),
        ],
      ),
    );
  }
}
