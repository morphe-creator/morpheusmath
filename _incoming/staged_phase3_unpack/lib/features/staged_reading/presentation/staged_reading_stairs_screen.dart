import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 분야를 고른 뒤 나오는 1~7단계 계단.
class StagedReadingStairsScreen extends ConsumerWidget {
  const StagedReadingStairsScreen({super.key, required this.fieldId});

  final String fieldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final field = StagedReadingField.byId(fieldId);
    final stages = StagedReadingCatalog.stagesFor(fieldId);
    final grade = ref.watch(learnerGradeRepositoryProvider).load();
    final recommended = StagedReadingGrade.recommendedStages(grade);
    final title = field == null ? '단계별 훈련' : '${field.labelKo} · 단계별 훈련';

    return StagedReadingScaffold(
      title: title,
      body: ListView(
        key: ValueKey('staged-reading-stairs-$fieldId'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const Text(
            '단계를 고르면 단원이 나와요. 권장은 지금 학년에 맞춘 출발점일 뿐이에요.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          if (stages.isEmpty)
            const Text(
              '아직 열린 단계가 없어요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          for (var i = 0; i < stages.length; i++) ...[
            Padding(
              padding: EdgeInsets.only(left: (i * 14).toDouble(), bottom: 10),
              child: _StageStep(
                fieldId: fieldId,
                stage: stages[i],
                recommended: recommended.contains(stages[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StageStep extends StatelessWidget {
  const _StageStep({
    required this.fieldId,
    required this.stage,
    required this.recommended,
  });

  final String fieldId;
  final int stage;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final units = StagedReadingCatalog.regularUnits(fieldId, stage);
    final exams = StagedReadingCatalog.exams(fieldId, stage);
    final audience = StagedReadingGrade.audienceLabel(stage);
    return StagedReadingCard(
      key: ValueKey('staged-reading-stage-$fieldId-$stage'),
      highlighted: recommended,
      onTap: () => context.push(StagedReadingRoutes.stageOf(fieldId, stage)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: recommended
                ? SocialStudyChrome.seal
                : SocialStudyChrome.paperDeep,
            foregroundColor:
                recommended ? Colors.white : SocialStudyChrome.ink,
            child: Text(
              '$stage',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$stage단계',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    if (recommended) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SocialStudyChrome.seal,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          '권장',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  audience.isEmpty
                      ? '단원 ${units.length} · 통합 평가 ${exams.length}'
                      : '$audience · 단원 ${units.length} · 통합 평가 ${exams.length}',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: SocialStudyChrome.inkSoft),
        ],
      ),
    );
  }
}
