/// 중등 오늘의 미션함 본문.
///
/// - 매일 학습하기(하루 3회): 과목 고르기 → 처음이면 「진단평가 보기 / 내 학년 처음부터」 → 이전 진도 다음 소단원.
/// - 오답 복습하기: 오답이 쌓였을 때만 보이고, 많이 틀린 유형부터 다시 푼다.
/// - 미션을 끝내면 호롱의 구슬을 주고, 4층(호롱이 이야기·휴게실)으로 이어지는 호롱 안내를 띄운다.
/// - 진단평가 단추는 미션함 오른쪽 위([MidDiagnosticButton])에 늘 있다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/horong_mission/data/mid_mission_store.dart';
import 'package:morpheusmath/features/horong_mission/domain/mid_daily_mission.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_bank.dart';
import 'package:morpheusmath/features/horong_mission/presentation/daily_subject_mission_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 첫 시작 질문의 답.
enum MidFirstStartChoice { diagnostic, gradeStart, useResult }

/// 오답 복습 출처.
enum MidReviewSource { newLab, mathPool, nonfiction }

/// 오른쪽 위 「진단평가」 단추.
class MidDiagnosticButton extends StatelessWidget {
  const MidDiagnosticButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilledButton.tonalIcon(
        key: const ValueKey('mid-mission-diagnostic'),
        onPressed: onPressed,
        icon: const Icon(Icons.fact_check_outlined, size: 18),
        label: const Text('진단평가'),
      ),
    );
  }
}

/// 진단평가를 보고 돌아온 뒤, 준비된 과목의 시작 위치를 결과에 맞춘다. 바뀐 과목 수를 돌려준다.
Future<int> applyMidDiagnosticResults({
  required SharedPreferences prefs,
  required EntranceExamState entrance,
}) async {
  final store = MidMissionStore(prefs);
  var changed = 0;
  for (final subject in MidStudySubject.values) {
    if (!subject.ready) continue;
    final next = midPlacementAfterDiagnostic(
      entrance: entrance,
      subject: subject,
      current: store.placement(subject),
    );
    if (next == null) continue;
    await store.savePlacement(subject, next);
    changed++;
  }
  if (changed > 0) MidMissionEvents.bump();
  return changed;
}

/// 매일 학습하기에서 다음 학습을 여는 함수(테스트에서 바꿔 끼운다).
typedef MidOpenStudy =
    Future<void> Function(
      BuildContext context,
      MidStudySubject subject,
      MidPlacement placement,
      MidNextStudy? next,
    );

/// 오답 복습을 여는 함수(테스트에서 바꿔 끼운다).
typedef MidOpenReview =
    Future<void> Function(
      BuildContext context,
      MidReviewSource source,
      MidWrongEntry? entry,
    );

class MidDailyMissionPanel extends ConsumerStatefulWidget {
  const MidDailyMissionPanel({
    super.key,
    required this.onOpenDiagnostic,
    this.openStudy,
    this.openReview,
    this.clock,
  });

  /// 진단평가 화면을 열고 돌아올 때까지 기다린다(미션함 화면이 넘겨준다).
  final Future<void> Function() onOpenDiagnostic;
  final MidOpenStudy? openStudy;
  final MidOpenReview? openReview;
  final DateTime Function()? clock;

  @override
  ConsumerState<MidDailyMissionPanel> createState() =>
      _MidDailyMissionPanelState();
}

class _MidDailyMissionPanelState extends ConsumerState<MidDailyMissionPanel> {
  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  MidMissionStore get _store => MidMissionStore(_prefs);

  MidDailyMissionState? _state;
  MidNextStudy? _next;
  int _legacyPool = 0;
  int _nonfiction = 0;
  var _rewarding = false;
  bool _openingSubjectMission = false;

  @override
  void initState() {
    super.initState();
    MidMissionEvents.changes.addListener(_onEvent);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    MidMissionEvents.changes.removeListener(_onEvent);
    super.dispose();
  }

  void _onEvent() {
    if (mounted) unawaited(_reload());
  }

  int _safe(int Function() read) {
    try {
      return read();
    } catch (_) {
      return 0;
    }
  }

  Future<void> _reload() async {
    if (!mounted) return;
    final prefs = _prefs;
    final store = MidMissionStore(prefs);
    final day = _now;
    final dateKey = horongMissionDateKey(day);
    final progress = ElemProgressStore(prefs);
    final placement =
        store.placement(MidStudySubject.math) ??
        midGradeStartPlacement(ref.read(learnerGradeRepositoryProvider).load());
    _next = findMidNextStudy(placement: placement, passed: progress.passed);
    final legacy = _safe(() {
      final n = MathWrongRepository(prefs).loadAll().length;
      return n >= MathWrongRepository.minToStart ? n : 0;
    });
    final nonfic = _safe(() => NonfictionWrongRepository(prefs).load().length);
    final wallet = ref.read(horongOrbControllerProvider);
    final state = MidDailyMissionState(
      dateKey: dateKey,
      studyCount: store.studyCountOn(day),
      wrongTotal: store.wrongTotal + legacy + nonfic,
      reviewDone: store.reviewDoneOn(day),
      studyRewarded: wallet.hasClaimed(midStudyRewardKey(dateKey)),
      reviewRewarded: wallet.hasClaimed(midReviewRewardKey(dateKey)),
    );
    if (!mounted) return;
    setState(() {
      _state = state;
      _legacyPool = legacy;
      _nonfiction = nonfic;
    });
    await _payRewards(state);
  }

  Future<void> _payRewards(MidDailyMissionState s) async {
    if (_rewarding) return;
    _rewarding = true;
    try {
      final orbs = ref.read(horongOrbControllerProvider.notifier);
      var got = 0;
      if (s.studyRewardPending &&
          await orbs.earn(
            HorongOrbRewards.dailyStudyComplete,
            reason: 'mid_daily_study',
            dedupeKey: midStudyRewardKey(s.dateKey),
          )) {
        got += HorongOrbRewards.dailyStudyComplete;
      }
      if (s.reviewRewardPending &&
          await orbs.earn(
            HorongOrbRewards.wrongReviewComplete,
            reason: 'mid_wrong_review',
            dedupeKey: midReviewRewardKey(s.dateKey),
          )) {
        got += HorongOrbRewards.wrongReviewComplete;
      }
      if (got <= 0 || !mounted) return;
      setState(() {
        _state = MidDailyMissionState(
          dateKey: s.dateKey,
          studyCount: s.studyCount,
          wrongTotal: s.wrongTotal,
          reviewDone: s.reviewDone,
          studyRewarded: s.studyRewarded || s.studyComplete,
          reviewRewarded: s.reviewRewarded || s.reviewDone,
        );
      });
      await showHorongOrbRewardDialog(context, earned: got);
    } finally {
      _rewarding = false;
    }
  }

  // ---- 매일 학습하기 ----

  Future<void> _onStudy() async {
    final subject = await _pickSubject();
    if (subject == null || !mounted) return;
    if (!subject.ready) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${subject.labelKo} 새 중등 과정은 곧 열려요. 지금은 수학부터 같이 해 보자!'),
        ),
      );
      return;
    }
    if (subject != MidStudySubject.math && widget.openStudy == null) {
      await _runSubjectMission(subject);
      return;
    }
    final placement = await _ensurePlacement(subject);
    if (placement == null || !mounted) return;
    final next = findMidNextStudy(
      placement: placement,
      passed: ElemProgressStore(_prefs).passed,
    );
    final open = widget.openStudy ?? _defaultOpenStudy;
    await open(context, subject, placement, next);
    if (mounted) await _reload();
  }

  Future<void> _runSubjectMission(MidStudySubject subject) async {
    if (_openingSubjectMission) return;
    _openingSubjectMission = true;
    try {
      final day = _now;
      final grade = ref.read(learnerGradeRepositoryProvider).load();
      final weak = ref
          .read(entranceExamControllerProvider)
          .firstMissionLevelIdOf(subject.entranceSubject);
      final completed = await openSubjectMissionSequence(
        context,
        ref,
        grade: grade,
        subject: subject.entranceSubject,
        day: day,
        suggestedId: weak,
        completedToday: _store.subjectUnitsDoneOn(day),
      );
      if (!mounted || completed == null) return;
      if (horongSameDay(day, _now))
        await _store.addSubjectStudy(day, completed);
      if (mounted) await _reload();
    } finally {
      _openingSubjectMission = false;
    }
  }

  Future<MidStudySubject?> _pickSubject() {
    return showDialog<MidStudySubject>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('mid-subject-picker'),
        title: const Text('어떤 과목을 공부할까?'),
        scrollable: true,
        content: SizedBox(
          width: 420,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in MidStudySubject.values)
                SizedBox(
                  width: 200,
                  child: OutlinedButton(
                    key: ValueKey('mid-subject-${s.id}'),
                    onPressed: s.ready ? () => Navigator.of(ctx).pop(s) : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      alignment: Alignment.centerLeft,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.labelKo,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.ready ? _subjectLine(s) : '준비 중',
                          style: const TextStyle(
                            fontSize: 12,
                            color: SocialStudyChrome.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  String _subjectLine(MidStudySubject s) {
    if (s != MidStudySubject.math) {
      final grade = ref.read(learnerGradeRepositoryProvider).load();
      final all = subjectMissionUnits(grade, s.entranceSubject);
      final done = _store.subjectUnitsDoneOn(_now);
      return all.every((u) => done.contains(u.id))
          ? '오늘 풀 수 있는 미션을 마쳤어요'
          : '시작 단원 선택 · 5문제';
    }
    if (_store.placement(s) == null) return '처음 시작해요';
    final next = _next;
    return next == null ? '과정을 모두 마쳤어요' : '이어서: ${next.labelKo}';
  }

  /// 시작 위치가 없으면 정한다. 학생이 돌아가기를 누르면 null.
  Future<MidPlacement?> _ensurePlacement(MidStudySubject subject) async {
    final store = _store;
    final saved = store.placement(subject);
    if (saved != null) return saved;
    final grade = ref.read(learnerGradeRepositoryProvider).load();
    final progress = ElemProgressStore(_prefs);
    if (subject == MidStudySubject.math &&
        hasMidCourseProgress(passed: progress.passed)) {
      final p = MidPlacement(
        grade: midCourseGradeOf(grade),
        source: MidPlacementSource.existingProgress,
        savedAt: _now,
      );
      await store.savePlacement(subject, p);
      return p;
    }
    final entrance = ref.read(entranceExamControllerProvider);
    final fromResult = midPlacementAfterDiagnostic(
      entrance: entrance,
      subject: subject,
    );
    final choice = await showMidFirstStartDialog(
      context,
      subject: subject,
      gradeLabel: midGradeStartPlacement(grade).labelKo,
      resultLabel: fromResult?.labelKo,
    );
    if (choice == null || !mounted) return null;
    switch (choice) {
      case MidFirstStartChoice.gradeStart:
        final p = midGradeStartPlacement(grade, now: _now);
        await store.savePlacement(subject, p);
        return p;
      case MidFirstStartChoice.useResult:
        if (fromResult == null) return null;
        await store.savePlacement(subject, fromResult);
        return fromResult;
      case MidFirstStartChoice.diagnostic:
        await widget.onOpenDiagnostic();
        if (!mounted) return null;
        final after = midPlacementAfterDiagnostic(
          entrance: ref.read(entranceExamControllerProvider),
          subject: subject,
        );
        if (after == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('진단평가는 미션함 오른쪽 위에서 언제든 다시 볼 수 있어.')),
          );
          return null;
        }
        await store.savePlacement(subject, after);
        return after;
    }
  }

  Future<void> _defaultOpenStudy(
    BuildContext context,
    MidStudySubject subject,
    MidPlacement placement,
    MidNextStudy? next,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ElemCourseScreen(
          grade: next?.grade ?? placement.grade,
          initialUnitId: next?.unit.id,
        ),
      ),
    );
  }

  // ---- 오답 복습하기 ----

  Future<void> _onReview() async {
    final entries = _store.wrongEntriesRanked();
    final picked = await showDialog<(MidReviewSource, MidWrongEntry?)>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('mid-review-picker'),
        title: const Text('어떤 오답부터 복습할까?'),
        content: SizedBox(
          width: 440,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final e in entries.take(5))
                if (_labelOf(e) case final label?)
                  ListTile(
                    key: ValueKey('mid-review-entry-${e.stageId}'),
                    leading: const Icon(
                      Icons.replay_circle_filled_rounded,
                      color: Color(0xFF1F6E6B),
                    ),
                    title: Text(label),
                    subtitle: Text('틀린 문제 ${e.count}개 · 같은 유형으로 다시 풀기'),
                    onTap: () =>
                        Navigator.of(ctx).pop((MidReviewSource.newLab, e)),
                  ),
              if (_legacyPool > 0)
                ListTile(
                  key: const ValueKey('mid-review-math-pool'),
                  leading: const Icon(
                    Icons.calculate_outlined,
                    color: Color(0xFFC9752A),
                  ),
                  title: const Text('연산 오답노트'),
                  subtitle: Text('쌓인 오답 $_legacyPool개'),
                  onTap: () =>
                      Navigator.of(ctx).pop((MidReviewSource.mathPool, null)),
                ),
              if (_nonfiction > 0)
                ListTile(
                  key: const ValueKey('mid-review-nonfiction'),
                  leading: const Icon(
                    Icons.menu_book_outlined,
                    color: Color(0xFF2A8A86),
                  ),
                  title: const Text('비문학 오답노트'),
                  subtitle: Text('쌓인 오답 $_nonfiction개'),
                  onTap: () =>
                      Navigator.of(ctx).pop((MidReviewSource.nonfiction, null)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    final open = widget.openReview ?? _defaultOpenReview;
    await open(context, picked.$1, picked.$2);
    if (mounted) await _reload();
  }

  String? _labelOf(MidWrongEntry e) {
    final at = ElemHomework.locate(e.treeId);
    if (at == null) return null;
    final stage = at.tree.stages.where((s) => s.id == e.stageId).firstOrNull;
    final g = elemGradeLabel(at.grade);
    return '$g · ${at.tree.title}${stage == null ? '' : ' · ${stage.kind.labelKo}'}';
  }

  Future<void> _defaultOpenReview(
    BuildContext context,
    MidReviewSource source,
    MidWrongEntry? entry,
  ) async {
    final store = _store;
    switch (source) {
      case MidReviewSource.newLab:
        final at = entry == null ? null : ElemHomework.locate(entry.treeId);
        final index =
            at?.tree.stages.indexWhere((s) => s.id == entry!.stageId) ?? -1;
        if (at == null || index < 0) {
          if (entry != null) await store.clearWrongStage(entry.stageId);
          return;
        }
        MidMissionRecorder.activeReviewStageId = entry!.stageId;
        try {
          await Navigator.of(context).push(
            MaterialPageRoute<Object?>(
              builder: (_) =>
                  ElemPracticeScreen(tree: at.tree, stageIndex: index),
            ),
          );
        } finally {
          MidMissionRecorder.activeReviewStageId = null;
        }
      case MidReviewSource.mathPool:
        await GoRouter.of(
          context,
        ).push('${AppRoutes.mathQuiz}?mode=wrong&count=10');
        await store.markReviewDone(_now);
      case MidReviewSource.nonfiction:
        await GoRouter.of(context).push(AppRoutes.nonfictionWrongNote);
        await store.markReviewDone(_now);
    }
  }

  // ---- 화면 ----

  String _horongLine(MidDailyMissionState s) {
    if (s.studyCount == 0) {
      return '오늘도 와 줬구나! 「매일 학습하기」를 누르면 지난번에 멈춘 곳 다음부터 이어서 할 수 있어.';
    }
    if (!s.studyComplete) {
      final left = s.studyGoal - s.studyShown;
      return '좋아, 오늘 ${s.studyShown}번 했어. $left번만 더 하면 호롱의 구슬을 줄게.';
    }
    if (s.showWrongReview && !s.reviewDone) {
      return '매일 학습 완료! 쌓인 오답을 한 번만 복습하면 구슬을 하나 더 줄게.';
    }
    return '오늘 미션 끝! 모은 구슬로 4층에서 내 이야기 다음 장면을 열어 볼래?';
  }

  @override
  Widget build(BuildContext context) {
    final s = _state;
    final wallet = ref.watch(horongOrbControllerProvider);
    if (s == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      key: const ValueKey('mid-daily-mission-panel'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ElemHollongAvatar(size: 60),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF6EA),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: SocialStudyChrome.line),
                ),
                child: Text(
                  _horongLine(s),
                  key: const ValueKey('mid-mission-horong-line'),
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const ElemStudentAvatar(size: 52),
          ],
        ),
        const SizedBox(height: 12),
        HorongOrbBalanceBar(balance: wallet.balance),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 260,
              child: _MissionCard(
                key: const ValueKey('mid-mission-study'),
                color: const Color(0xFFC9752A),
                icon: Icons.auto_stories_rounded,
                title: '매일 학습하기',
                subtitle: '수학 이어서 · 과학·사회 5문제 복습',
                progress: s.studyShown,
                goal: s.studyGoal,
                done: s.studyComplete,
                reward:
                    s.studyRewarded ||
                        (s.studyComplete && !s.studyRewardPending)
                    ? '✓ 구슬 ${HorongOrbRewards.dailyStudyComplete}개 받음'
                    : '완료하면 구슬 ${HorongOrbRewards.dailyStudyComplete}개',
                onTap: _onStudy,
              ),
            ),
            if (s.showWrongReview)
              SizedBox(
                width: 260,
                child: _MissionCard(
                  key: const ValueKey('mid-mission-review'),
                  color: const Color(0xFF1F6E6B),
                  icon: Icons.replay_rounded,
                  title: '오답 복습하기',
                  subtitle: s.wrongTotal > 0
                      ? '쌓인 오답 ${s.wrongTotal}문제'
                      : '오늘 복습을 끝냈어요',
                  progress: s.reviewDone ? 1 : 0,
                  goal: 1,
                  done: s.reviewDone,
                  reward: s.reviewRewarded
                      ? '✓ 구슬 ${HorongOrbRewards.wrongReviewComplete}개 받음'
                      : '완료하면 구슬 ${HorongOrbRewards.wrongReviewComplete}개',
                  onTap: _onReview,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          '진단평가는 부담 없이 오른쪽 위에서 언제든 볼 수 있어요. 결과에 맞춰 다음 학습 위치가 바뀌어요.',
          style: TextStyle(
            color: SocialStudyChrome.inkSoft,
            height: 1.45,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.goal,
    required this.done,
    required this.reward,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final int progress;
  final int goal;
  final bool done;
  final String reward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: done ? 0.7 : 1),
      borderRadius: BorderRadius.circular(14),
      elevation: done ? 0 : 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Text(
                    '$progress/$goal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < goal; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: i < progress ? Colors.white : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                reward,
                style: const TextStyle(
                  color: Color(0xFFFFF1C9),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 호롱의 구슬 개수 막대.
class HorongOrbBalanceBar extends StatelessWidget {
  const HorongOrbBalanceBar({super.key, required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xDD1B2033),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x88E7B65A)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.4),
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFBFE6FF),
                    Color(0xFF6AA8E8),
                    Color(0xFF3A5FA8),
                  ],
                  stops: [0, 0.3, 0.6, 1],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '호롱의 구슬 $balance개',
              key: const ValueKey('horong-orb-balance'),
              style: const TextStyle(
                color: Color(0xFFF6EED4),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                '4층 호롱이 이야기 · 휴게실에서 쓸 수 있어요',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0xCCF6EED4), fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 처음 시작하는 과목: 진단평가 보기 / 내 학년 처음부터 / (진단 결과가 있으면) 결과대로.
Future<MidFirstStartChoice?> showMidFirstStartDialog(
  BuildContext context, {
  required MidStudySubject subject,
  required String gradeLabel,
  String? resultLabel,
}) {
  return showDialog<MidFirstStartChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('mid-first-start-dialog'),
      content: SizedBox(
        width: 460,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ElemHollongAvatar(size: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${subject.labelKo}는 처음이구나! 진단평가로 지금 내 위치를 찾아도 좋고, '
                '부담되면 내 학년 처음부터 차근차근 시작해도 괜찮아. '
                '진단평가는 나중에 미션함 오른쪽 위에서 언제든 볼 수 있어.',
                style: const TextStyle(
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('돌아가기'),
            ),
            if (resultLabel != null)
              OutlinedButton(
                key: const ValueKey('mid-first-result'),
                onPressed: () =>
                    Navigator.of(ctx).pop(MidFirstStartChoice.useResult),
                child: Text('진단 결과대로 ($resultLabel)'),
              ),
            OutlinedButton(
              key: const ValueKey('mid-first-diagnostic'),
              onPressed: () =>
                  Navigator.of(ctx).pop(MidFirstStartChoice.diagnostic),
              child: const Text('진단평가 보기'),
            ),
            FilledButton(
              key: const ValueKey('mid-first-grade'),
              onPressed: () =>
                  Navigator.of(ctx).pop(MidFirstStartChoice.gradeStart),
              child: Text('내 학년 처음부터 ($gradeLabel)'),
            ),
          ],
        ),
      ],
    ),
  );
}

/// 구슬을 받았을 때 호롱 안내. 「4층으로 가기」를 누르면 4층으로 간다.
Future<void> showHorongOrbRewardDialog(
  BuildContext context, {
  required int earned,
}) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('horong-orb-reward-dialog'),
      content: SizedBox(
        width: 440,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ElemHollongAvatar(size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '호롱의 구슬 $earned개를 받았어! 4층에 가면 내 이야기의 다음 장면을 열 수 있고, '
                '휴게실에서 한 판 쉬어 갈 수도 있어. 같이 가 볼래?',
                style: const TextStyle(
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('horong-orb-reward-stay'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('조금 더 공부할래'),
        ),
        FilledButton(
          key: const ValueKey('horong-orb-reward-floor4'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('4층으로 가기'),
        ),
      ],
    ),
  );
  if (go != true || !context.mounted) return;
  final router = GoRouter.maybeOf(context);
  if (router == null) return;
  unawaited(router.push(AppRoutes.lobbyFloor4));
}
