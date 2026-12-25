import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily_access.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_track_handoff_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_next_diagnostic_card.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 분야를 고른 뒤 나오는 1~7단계 계단.
class StagedReadingStairsScreen extends ConsumerWidget {
  const StagedReadingStairsScreen({
    super.key,
    required this.fieldId,
    this.track,
  });

  final String fieldId;
  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final field = StagedReadingField.byId(fieldId);
    final selectedTrack = track;
    final allStages = StagedReadingCatalog.stagesFor(fieldId);
    final stages = [
      for (final stage in allStages)
        if (selectedTrack == null || selectedTrack.containsStage(stage)) stage,
    ];
    final grade = ref.watch(learnerGradeRepositoryProvider).load();
    final recommended = StagedReadingGrade.recommendedStages(grade);
    ref.watch(lessonMasteryStoreProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final store = ref.read(lessonMasteryStoreProvider);
    final placement = StagedReadingPlacementStore.loadPlacement(
      prefs,
      field: fieldId,
    );
    final startStage = placement?.startStage;
    final daily = stagedReadingDailyPickFor(
      field: fieldId,
      prefs: prefs,
      store: store,
    );
    final center = track?.labelKo ?? '독해 훈련소';
    final title = field == null ? center : '${field.labelKo} · $center';
    final intro = placement == null
        ? '단계를 고르면 단원이 나와요. 권장은 지금 학년에 맞춘 출발점일 뿐이에요.'
        : '국어 진단을 보고 정한 출발점이에요. '
              '${placement.studentStartLabel} 시작해요. ${placement.studentPaceHint}';

    final scaffold = StagedReadingScaffold(
      title: title,
      onBack: track == null
          ? null
          : track == StagedReadingTrack.high
          ? () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.nonfictionTraining);
              }
            }
          : () => context.go(AppRoutes.classroomKorean),
      body: ListView(
        key: ValueKey('staged-reading-stairs-$fieldId'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (field != null) Align(alignment: Alignment.centerLeft, child: StudyWrongNoteButton(
            subject: 'staged-reading.$fieldId', title: field.labelKo, accent: SocialStudyChrome.seal,
          )),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('staged-reading-change-field'),
              onPressed: () => context.push(
                track == StagedReadingTrack.high
                    ? StagedReadingRoutes.rootOf(track: StagedReadingTrack.high)
                    : StagedReadingRoutes.root,
              ),
              icon: const Icon(Icons.category_outlined),
              label: const Text('다른 분야 고르기'),
            ),
          ),
          if (field == StagedReadingField.philosophy && daily.offersDiagnostic) ...[
            StagedReadingNextDiagnosticCard(
              message: daily.studentMessage,
              onTap: () => context.push(
                StagedReadingRoutes.stageDiagnosticOf(
                  fieldId,
                  daily.completedStage ?? startStage ?? 1,
                  track:
                      track ??
                      (daily.completedStage == null
                          ? null
                          : StagedReadingTrack.ofStage(daily.completedStage!)),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (field == StagedReadingField.philosophy &&
              daily.kind == StagedReadingDailyKind.allDone) ...[
            StagedReadingTrackHandoffCard.toHighSchool(
              onTap: () => context.push(
                StagedReadingTrackHandoffCard.highSchoolLineagePath(),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (placement != null &&
              StagedReadingTrack.ofStage(placement.startStage) ==
                  StagedReadingTrack.middle &&
              track == StagedReadingTrack.elementary) ...[
            StagedReadingTrackHandoffCard.toMiddle(
              onTap: () => context.push(
                StagedReadingRoutes.trainingOf(
                  field: fieldId,
                  track: StagedReadingTrack.middle,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            intro,
            style: const TextStyle(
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
                isStart: startStage == stages[i],
                track: track,
              ),
            ),
          ],
        ],
      ),
    );
    if (track == null || track == StagedReadingTrack.high) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomKorean);
      },
      child: scaffold,
    );
  }
}

class _StageStep extends StatelessWidget {
  const _StageStep({
    required this.fieldId,
    required this.stage,
    required this.recommended,
    required this.isStart,
    this.track,
  });

  final String fieldId;
  final int stage;
  final bool recommended;
  final bool isStart;
  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context) {
    final units = StagedReadingCatalog.regularUnits(fieldId, stage);
    final exams = StagedReadingCatalog.exams(fieldId, stage);
    final audience = StagedReadingGrade.audienceLabel(stage);
    final emphasized = isStart || recommended;
    return StagedReadingCard(
      key: ValueKey('staged-reading-stage-$fieldId-$stage'),
      highlighted: emphasized,
      onTap: () => context.push(
        StagedReadingRoutes.stageOf(fieldId, stage, track: track),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: emphasized
                ? SocialStudyChrome.seal
                : SocialStudyChrome.paperDeep,
            foregroundColor: emphasized ? Colors.white : SocialStudyChrome.ink,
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
                    if (isStart) ...[
                      const SizedBox(width: 8),
                      const _StageBadge(label: '여기서 시작'),
                    ] else if (recommended) ...[
                      const SizedBox(width: 8),
                      const _StageBadge(label: '권장'),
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

class _StageBadge extends StatelessWidget {
  const _StageBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: SocialStudyChrome.seal,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
