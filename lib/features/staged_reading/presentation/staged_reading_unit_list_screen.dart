import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily_access.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_track_handoff_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_next_diagnostic_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_pass.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 한 단계의 단원과 통합 평가 목록.
class StagedReadingUnitListScreen extends ConsumerWidget {
  const StagedReadingUnitListScreen({
    super.key,
    required this.fieldId,
    required this.stage,
    this.track,
  });

  final String fieldId;
  final int stage;
  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(lessonMasteryStoreProvider);
    final store = ref.read(lessonMasteryStoreProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final units = StagedReadingCatalog.regularUnits(fieldId, stage);
    final exams = StagedReadingCatalog.exams(fieldId, stage);
    final field = StagedReadingField.byId(fieldId);
    final fieldLabel = field?.labelKo ?? (track?.labelKo ?? '독해 훈련소');
    final placement = StagedReadingPlacementStore.loadPlacement(
      prefs,
      field: fieldId,
    );
    final pendingId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
    final startId = placement?.startUnit()?.id;
    final revealed = StagedReadingPlacementStore.revealedUnitIds(prefs);
    final curiosity = StagedReadingAdaptive.usesCuriosityUi(stage);
    final hint = _stageHint(placement, stage);
    final daily = stagedReadingDailyPickFor(
      field: fieldId,
      prefs: prefs,
      store: store,
    );

    if (track != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.classroomKorean);
        },
        child: StagedReadingScaffold(
          title: '$fieldLabel $stage단계',
          onBack: () => context.go(AppRoutes.classroomKorean),
          body: _TrackReadingMap(
            fieldId: fieldId,
            stage: stage,
            track: track!,
            units: units,
            exams: exams,
            store: store,
            placement: placement,
            pendingId: pendingId,
            startId: startId,
            revealed: revealed,
            curiosity: curiosity,
            hint: hint,
            daily: daily,
          ),
        ),
      );
    }

    return StagedReadingScaffold(
      title: '$fieldLabel $stage단계',
      body: ListView(
        key: ValueKey('staged-reading-unit-list-$fieldId-$stage'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (fieldId == 'philosophy' && daily.offersDiagnostic) ...[
            StagedReadingNextDiagnosticCard(
              message: daily.studentMessage,
              onTap: () => context.push(
                StagedReadingRoutes.stageDiagnosticOf(
                  fieldId,
                  daily.completedStage ?? stage,
                  track: track,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (fieldId == 'philosophy' &&
              daily.kind == StagedReadingDailyKind.allDone) ...[
            StagedReadingTrackHandoffCard.toHighSchool(
              onTap: () => context.push(
                StagedReadingTrackHandoffCard.highSchoolLineagePath(),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (track == StagedReadingTrack.elementary &&
              StagedReadingTrack.ofStage(stage) ==
                  StagedReadingTrack.middle) ...[
            StagedReadingTrackHandoffCard.toMiddle(
              onTap: () => context.push(
                StagedReadingRoutes.stageOf(
                  fieldId,
                  stage,
                  track: StagedReadingTrack.middle,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (hint != null) ...[
            Text(
              hint,
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (units.isEmpty && exams.isEmpty)
            const Text(
              '아직 열린 단원이 없어요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          for (final unit in units) ...[
            _UnitCard(
              unit: unit,
              store: store,
              startId: startId,
              track: track,
              hideTitle:
                  curiosity &&
                  !unit.isExam &&
                  !revealed.contains(unit.id) &&
                  !_isStartUnit(placement, unit),
              badgeLabel: _badgeFor(unit, pendingId, placement),
              pendingId: pendingId,
            ),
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
              _UnitCard(
                unit: exam,
                store: store,
                startId: startId,
                track: track,
                hideTitle: false,
                badgeLabel: _badgeFor(exam, pendingId, placement),
                pendingId: pendingId,
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  static String? _stageHint(StagedReadingPlacement? placement, int stage) {
    if (placement == null || placement.startStage != stage) return null;
    return placement.studentPaceHint;
  }

  static bool _isStartUnit(
    StagedReadingPlacement? placement,
    StagedReadingUnit unit,
  ) {
    if (placement == null) return false;
    if (unit.field != placement.field || unit.stage != placement.startStage) {
      return false;
    }
    if (unit.isExam) return false;
    return unit.number == placement.startUnitNumber;
  }

  static String? _badgeFor(
    StagedReadingUnit unit,
    String? pendingId,
    StagedReadingPlacement? placement,
  ) {
    if (pendingId != null && pendingId == unit.id) return '이어서 보기';
    if (_isStartUnit(placement, unit)) return '여기서 시작';
    return null;
  }
}

/// 초등 학습자는 긴 목록 대신, 단계와 단원의 관계가 한눈에 보이는
/// 연결형 지도를 사용한다. 문법 학습소의 영역 탭과 과학 학습소의
/// 성좌형 경로를 초등 독해 흐름에 맞게 단순화한 배치다.
class _TrackReadingMap extends StatelessWidget {
  const _TrackReadingMap({
    required this.fieldId,
    required this.stage,
    required this.track,
    required this.units,
    required this.exams,
    required this.store,
    required this.placement,
    required this.pendingId,
    required this.startId,
    required this.revealed,
    required this.curiosity,
    required this.hint,
    required this.daily,
  });

  final String fieldId;
  final int stage;
  final StagedReadingTrack track;
  final List<StagedReadingUnit> units;
  final List<StagedReadingUnit> exams;
  final LessonMasteryStore store;
  final StagedReadingPlacement? placement;
  final String? pendingId;
  final String? startId;
  final Set<String> revealed;
  final bool curiosity;
  final String? hint;
  final StagedReadingDailyPick daily;

  @override
  Widget build(BuildContext context) {
    final items = <StagedReadingUnit>[...units, ...exams];
    final stages = StagedReadingCatalog.stagesFor(fieldId)
        .where(track.containsStage)
        .toList();

    return Column(
      key: ValueKey('staged-reading-track-layout-$fieldId-$stage'),
      children: [
        if (daily.offersDiagnostic ||
            daily.kind == StagedReadingDailyKind.allDone ||
            hint != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 144),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fieldId == 'philosophy' && daily.offersDiagnostic) ...[
                    StagedReadingNextDiagnosticCard(
                      message: daily.studentMessage,
                      onTap: () => context.push(
                        StagedReadingRoutes.stageDiagnosticOf(
                          fieldId,
                          daily.completedStage ?? stage,
                          track: track,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (fieldId == 'philosophy' &&
              daily.kind == StagedReadingDailyKind.allDone) ...[
                    StagedReadingTrackHandoffCard.toHighSchool(
                      onTap: () => context.push(
                        StagedReadingTrackHandoffCard.highSchoolLineagePath(),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (hint != null)
                    Text(
                      hint!,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        height: 1.4,
                      ),
                    ),
                ],
              ),
            ),
          ),
        SizedBox(
          height: 50,
          child: ListView.separated(
            key: ValueKey('staged-reading-track-stage-tabs-${track.id}'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            scrollDirection: Axis.horizontal,
            itemCount: stages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final itemStage = stages[index];
              final selected = itemStage == stage;
              return Material(
                color: selected
                    ? SocialStudyChrome.seal
                    : SocialStudyChrome.paperCard,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected
                        ? SocialStudyChrome.seal
                        : SocialStudyChrome.line,
                  ),
                ),
                child: InkWell(
                  key: ValueKey('staged-reading-stage-chip-$itemStage'),
                  borderRadius: BorderRadius.circular(99),
                  onTap: selected
                      ? null
                      : () => context.go(
                          StagedReadingRoutes.stageOf(
                            fieldId,
                            itemStage,
                            track: track,
                          ),
                        ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      child: Text(
                        '$itemStage단계',
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : SocialStudyChrome.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = responsiveValue(
                context: context,
                phone: 0.88,
                tablet: 1.0,
              );
              final mapHeight = math.max(constraints.maxHeight, 330.0);
              final startX = 88.0 * scale;
              final spacing = 148.0 * scale;
              final mapWidth = math.max(
                constraints.maxWidth,
                startX + math.max(items.length - 1, 0) * spacing + 100,
              );
              final points = List<Offset>.generate(items.length, (index) {
                final wave = math.sin(index * 0.82) * 42 * scale;
                return Offset(
                  startX + index * spacing,
                  mapHeight * 0.56 + wave,
                );
              });

              return PannableMapViewport(
                horizontalKey: ValueKey(
                  'staged-reading-track-map-scroll-$stage',
                ),
                child: SizedBox(
                  key: ValueKey('staged-reading-track-map-$stage'),
                  width: mapWidth,
                  height: mapHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _ElementaryReadingPathPainter(points),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        top: 12,
                        child: _ElementaryZoneBanner(
                          key: ValueKey('staged-reading-track-zone-$stage'),
                          stage: stage,
                          unitCount: units.length,
                          fieldLabel: StagedReadingField.byId(fieldId)?.labelKo ?? fieldId,
                        ),
                      ),
                      if (items.isEmpty)
                        const Positioned(
                          left: 24,
                          top: 112,
                          child: Text(
                            '아직 열린 단원이 없어요.',
                            style: TextStyle(color: SocialStudyChrome.inkSoft),
                          ),
                        ),
                      for (var index = 0; index < items.length; index++)
                        Positioned(
                          left: points[index].dx - 67 * scale,
                          top: points[index].dy - 58 * scale,
                          child: _ElementaryReadingNode(
                            unit: items[index],
                            store: store,
                            startId: startId,
                            track: track,
                            hideTitle:
                                curiosity &&
                                !items[index].isExam &&
                                !revealed.contains(items[index].id) &&
                                !StagedReadingUnitListScreen._isStartUnit(
                                  placement,
                                  items[index],
                                ),
                            badgeLabel: StagedReadingUnitListScreen._badgeFor(
                              items[index],
                              pendingId,
                              placement,
                            ),
                            pendingId: pendingId,
                            scale: scale,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ElementaryZoneBanner extends StatelessWidget {
  const _ElementaryZoneBanner({
    super.key,
    required this.stage,
    required this.unitCount,
    required this.fieldLabel,
  });

  final int stage;
  final int unitCount;
  final String fieldLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        border: Border.all(color: SocialStudyChrome.line),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_stories_outlined,
              color: SocialStudyChrome.seal,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$fieldLabel · $stage단계',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${StagedReadingGrade.audienceLabel(stage)} · 이야기 $unitCount편',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ElementaryReadingNode extends ConsumerWidget {
  const _ElementaryReadingNode({
    required this.unit,
    required this.store,
    required this.hideTitle,
    required this.badgeLabel,
    required this.pendingId,
    required this.startId,
    required this.track,
    required this.scale,
  });

  final StagedReadingUnit unit;
  final LessonMasteryStore store;
  final bool hideTitle;
  final String? badgeLabel;
  final String? pendingId;
  final String? startId;
  final StagedReadingTrack track;
  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = StagedReadingProgress.unitUnlocked(
      store,
      unit,
      adaptiveCueUnitId: pendingId,
      placementStartUnitId: startId,
    );
    final quizStars =
        StagedReadingProgress.stars(
          store,
          unit,
          StagedReadingProgress.quizStage(unit),
        ) ??
        0;
    final badge = unit.isExam
        ? (unit.number == 101 ? 'A' : 'B')
        : unit.number.toString();
    final title = hideTitle ? '다음 이야기' : unit.displayTitle;

    return SizedBox(
      key: ValueKey('staged-reading-map-node-${unit.id}'),
      width: 134 * scale,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 18,
                child: unlocked
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          3,
                          (index) => Icon(
                            index < quizStars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 16,
                            color: index < quizStars
                                ? const Color(0xFFE8A322)
                                : SocialStudyChrome.inkSoft,
                          ),
                        ),
                      )
                    : null,
              ),
              Container(
                width: 58 * scale,
                height: 58 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: !unlocked
                      ? SocialStudyChrome.line
                      : hideTitle
                      ? SocialStudyChrome.seal
                      : unit.isExam
                      ? const Color(0xFFFFE3A3)
                      : SocialStudyChrome.paperCard,
                  border: Border.all(
                    color: unlocked
                        ? SocialStudyChrome.seal
                        : SocialStudyChrome.inkSoft,
                    width: badgeLabel != null ? 4 : 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: !unlocked
                    ? const Icon(
                        Icons.lock_outline,
                        color: SocialStudyChrome.inkSoft,
                      )
                    : Text(
                        hideTitle ? '?' : badge,
                        style: TextStyle(
                          color: hideTitle
                              ? Colors.white
                              : SocialStudyChrome.ink,
                          fontSize: 18 * scale,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
              const SizedBox(height: 6),
              if (badgeLabel != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 3),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: SocialStudyChrome.seal,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    badgeLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ElementaryReadingPathPainter extends CustomPainter {
  const _ElementaryReadingPathPainter(this.points);

  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final shadow = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final line = Paint()
      ..color = SocialStudyChrome.seal.withValues(alpha: 0.55)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final next = points[index];
      final middleX = (previous.dx + next.dx) / 2;
      path.cubicTo(middleX, previous.dy, middleX, next.dy, next.dx, next.dy);
    }
    canvas.drawPath(path, shadow);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _ElementaryReadingPathPainter oldDelegate) =>
      oldDelegate.points != points;
}

class _UnitCard extends ConsumerWidget {
  const _UnitCard({
    required this.unit,
    required this.store,
    required this.hideTitle,
    required this.badgeLabel,
    required this.pendingId,
    required this.startId,
    this.track,
  });

  final StagedReadingUnit unit;
  final LessonMasteryStore store;
  final bool hideTitle;
  final String? badgeLabel;
  final String? pendingId;
  final String? startId;
  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = StagedReadingProgress.unitUnlocked(
      store,
      unit,
      adaptiveCueUnitId: pendingId,
      placementStartUnitId: startId,
    );
    final quizStars =
        StagedReadingProgress.stars(
          store,
          unit,
          StagedReadingProgress.quizStage(unit),
        ) ??
        0;
    final badge = unit.isExam
        ? (unit.number == 101 ? 'A' : 'B')
        : unit.number.toString().padLeft(2, '0');
    final title = hideTitle ? '다음 이야기' : unit.displayTitle;
    final subtitle = !unlocked
        ? '아직 잠겨 있어요'
        : hideTitle
        ? '열어 보면 궁금한 질문이 나와요'
        : (quizStars > 0
              ? '문제 ${unit.questions.length}'
                    '${unit.writings.isEmpty ? '' : ' · 생각 쓰기 ${unit.writings.length}'}'
                    ' · 별 $quizStars'
              : '문제 ${unit.questions.length}'
                    '${unit.writings.isEmpty ? '' : ' · 생각 쓰기 ${unit.writings.length}'}');
    return StagedReadingCard(
      key: ValueKey('staged-reading-unit-${unit.id}'),
      highlighted: badgeLabel != null,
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
            backgroundColor: hideTitle && unlocked
                ? SocialStudyChrome.seal
                : unlocked
                ? SocialStudyChrome.paperDeep
                : SocialStudyChrome.line,
            foregroundColor: hideTitle && unlocked
                ? Colors.white
                : SocialStudyChrome.ink,
            child: hideTitle
                ? const Text(
                    '?',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                  )
                : Text(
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          height: 1.35,
                        ),
                      ),
                    ),
                    if (badgeLabel != null) ...[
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
                        child: Text(
                          badgeLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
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
            hideTitle && unlocked
                ? Icons.help_outline
                : unlocked
                ? Icons.chevron_right
                : Icons.lock_outline,
            color: SocialStudyChrome.inkSoft,
          ),
        ],
      ),
    );
  }
}
