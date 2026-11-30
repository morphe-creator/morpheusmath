import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_select_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily_access.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_track_handoff_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_next_diagnostic_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 매일학습에 올리는 오늘의 단계별 훈련 제안.
class StagedReadingDailyScreen extends ConsumerStatefulWidget {
  const StagedReadingDailyScreen({
    super.key,
    required this.fieldId,
    this.track,
  });

  final String fieldId;
  final StagedReadingTrack? track;

  @override
  ConsumerState<StagedReadingDailyScreen> createState() =>
      _StagedReadingDailyScreenState();
}

class _StagedReadingDailyScreenState
    extends ConsumerState<StagedReadingDailyScreen> {
  StagedReadingDailyPick? _pick;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_load());
    });
  }

  bool _showsMiddleHandoff(StagedReadingDailyPick pick) {
    if (pick.kind == StagedReadingDailyKind.needEntrance) return false;
    final stage =
        pick.completedStage ??
        (pick.units.isEmpty ? null : pick.units.first.stage) ??
        pick.diagnosticStage;
    if (stage == null) return false;
    return StagedReadingTrack.ofStage(stage) == StagedReadingTrack.middle &&
        widget.track != StagedReadingTrack.middle;
  }

  StagedReadingTrack? _navTrack(StagedReadingDailyPick pick) {
    if (widget.track != null) return widget.track;
    final stage =
        pick.completedStage ??
        (pick.units.isEmpty ? null : pick.units.first.stage) ??
        pick.diagnosticStage;
    return stage == null ? null : StagedReadingTrack.ofStage(stage);
  }

  Future<void> _load() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final store = ref.read(lessonMasteryStoreProvider);
    final pick = await stagedReadingDailyPickAndPin(
      field: widget.fieldId,
      prefs: prefs,
      store: store,
    );
    if (!mounted) return;
    setState(() {
      _pick = pick;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(lessonMasteryStoreProvider);
    if (!_ready || _pick == null) {
      return const StagedReadingScaffold(
        title: '오늘의 이야기',
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final pick = _pick!;
    final prefs = ref.watch(sharedPreferencesProvider);
    return StagedReadingScaffold(
      title: pick.studentTitle,
      body: ListView(
        key: ValueKey('staged-reading-daily-${widget.fieldId}'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            pick.studentMessage,
            style: const TextStyle(
              color: SocialStudyChrome.inkSoft,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          if (pick.kind == StagedReadingDailyKind.allDone) ...[
            StagedReadingTrackHandoffCard.toHighSchool(
              onTap: () => context.push(
                StagedReadingTrackHandoffCard.highSchoolLineagePath(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_showsMiddleHandoff(pick)) ...[
            StagedReadingTrackHandoffCard.toMiddle(
              onTap: () => context.push(
                StagedReadingRoutes.trainingOf(
                  field: widget.fieldId,
                  track: StagedReadingTrack.middle,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (pick.kind == StagedReadingDailyKind.needEntrance)
            FilledButton(
              key: const ValueKey('staged-reading-daily-entrance'),
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () {
                Navigator.of(context).push(EntranceSubjectSelectScreen.route());
              },
              child: const Text('국어 입학시험 보러 가기'),
            )
          else if (pick.offersDiagnostic)
            StagedReadingNextDiagnosticCard(
              message: pick.studentMessage,
              onTap: () {
                final stage = pick.completedStage ?? 1;
                context.push(
                  StagedReadingRoutes.stageDiagnosticOf(
                    widget.fieldId,
                    stage,
                    track: _navTrack(pick),
                  ),
                );
              },
            )
          else if (pick.kind == StagedReadingDailyKind.allDone)
            const StagedReadingCard(
              child: Text(
                '다음 이야기가 더 열리면 여기에서 안내할게요.',
                style: TextStyle(height: 1.45),
              ),
            )
          else
            for (final unit in pick.units) ...[
              _DailyUnitCard(
                unit: unit,
                revealed: StagedReadingPlacementStore.isRevealed(
                  prefs,
                  unit.id,
                ),
                track: _navTrack(pick),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _DailyUnitCard extends ConsumerWidget {
  const _DailyUnitCard({
    required this.unit,
    required this.revealed,
    this.track,
  });

  final StagedReadingUnit unit;
  final bool revealed;
  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hideTitle =
        StagedReadingAdaptive.usesCuriosityUi(unit.stage) &&
        !unit.isExam &&
        !revealed;
    final title = hideTitle ? '오늘의 궁금한 질문' : unit.displayTitle;
    return StagedReadingCard(
      key: ValueKey('staged-reading-daily-unit-${unit.id}'),
      onTap: () async {
        await stagedReadingOpenOrLock(
          context: context,
          ref: ref,
          unit: unit,
          quiz: false,
          open: () async {
            if (!context.mounted) return;
            context.push(
              StagedReadingRoutes.unitOf(unit.field, unit.id, track: track),
            );
          },
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: hideTitle
                ? SocialStudyChrome.seal
                : SocialStudyChrome.paperDeep,
            foregroundColor: hideTitle ? Colors.white : SocialStudyChrome.ink,
            child: Text(
              hideTitle ? '?' : (unit.isExam ? '평가' : '${unit.number}'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hideTitle
                      ? '열어 보면 질문이 나와요'
                      : '${unit.stageLabelKo} · ${unit.isExam ? '통합 평가' : '이야기'}',
                  style: const TextStyle(color: SocialStudyChrome.inkSoft),
                ),
              ],
            ),
          ),
          Icon(
            hideTitle ? Icons.help_outline : Icons.chevron_right,
            color: SocialStudyChrome.inkSoft,
          ),
        ],
      ),
    );
  }
}
