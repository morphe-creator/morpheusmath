import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_retake_store.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_history_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_revised_course.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_exam_placeholder_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_exam_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_result_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_exam_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_result_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/learner_grade_prompt.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 모페스쿨 입학시험 — 과목 선택. 한 과목씩 진단하고, 끝낸 과목만 매일 학습이 열린다.
class EntranceSubjectSelectScreen extends ConsumerStatefulWidget {
  const EntranceSubjectSelectScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(
    builder: (_) => const EntranceSubjectSelectScreen(),
  );

  @override
  ConsumerState<EntranceSubjectSelectScreen> createState() =>
      _EntranceSubjectSelectScreenState();
}

class _EntranceSubjectSelectScreenState
    extends ConsumerState<EntranceSubjectSelectScreen> {
  static const _stampRed = Color(0xFFB23A2E);

  EntranceSubject? _selected;
  LearnerGradeChoice? _grade;

  @override
  void initState() {
    super.initState();
    _grade = ref.read(learnerGradeRepositoryProvider).load();
  }

  EntranceSubject? _effectiveSelection(
    EntranceBand band,
    EntranceExamState st,
  ) {
    final picked = _selected;
    if (picked != null && picked.isAvailableFor(band)) return picked;
    for (final s in EntranceSubject.values) {
      if (s.isAvailableFor(band) && !st.statusOf(s).isCompleted) return s;
    }
    return null;
  }

  Future<void> _pickGrade() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LearnerGradeSettingsScreen(),
      ),
    );
    if (!mounted) return;
    setState(() => _grade = ref.read(learnerGradeRepositoryProvider).load());
  }

  Future<void> _openRetakePicker(EntranceBand band) async {
    final state = ref.read(entranceExamControllerProvider);
    final used = ref.read(entranceExamRetakeControllerProvider);
    final subjects = [
      for (final s in EntranceSubject.values)
        if (s.isAvailableFor(band) && state.statusOf(s).isCompleted) s,
    ];
    if (subjects.isEmpty || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFFBF2),
          title: const Text(
            '진단평가 다시 보기',
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '다시 볼 과목을 골라 주세요. 과목마다 한 번만 다시 볼 수 있어요. 지금 있는 결과는 새 결과로 바뀌어요.',
                  style: TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                for (final s in subjects)
                  ListTile(
                    enabled: !used.contains(s),
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.labelKo),
                    subtitle: Text(used.contains(s) ? '다시 보기 사용함' : '다시 보기 가능'),
                    onTap: used.contains(s)
                        ? null
                        : () {
                            Navigator.of(dialogContext).pop();
                            _confirmAndStartRetake(s, band);
                          },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('닫기'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmAndStartRetake(
    EntranceSubject subject,
    EntranceBand band,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF2),
        title: const Text(
          '다시 볼까요?',
          style: TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          '${subject.labelKo} 진단평가를 다시 볼까요? 지금 있는 결과는 새 결과로 바뀌어요. 이 과목은 한 번만 다시 볼 수 있어요.',
          style: const TextStyle(
            color: SocialStudyChrome.inkSoft,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('다시 보기'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await ref
        .read(entranceExamControllerProvider.notifier)
        .beginRetake(subject);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이 과목은 이미 다시 보기를 썼거나, 지금은 다시 볼 수 없어요.')),
      );
      return;
    }
    final spec = entranceSpecFor(subject, band);
    if (spec == null) return;
    _start(subject, spec);
  }

  void _start(EntranceSubject subject, EntranceSubjectSpec spec) {
    final grade = _grade;
    if (grade == null) return;
    final status = ref.read(entranceExamControllerProvider).statusOf(subject);
    if (subject == EntranceSubject.math) {
      if (status.isCompleted && status.result != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                EntranceMathResultScreen(result: status.result!, grade: grade),
          ),
        );
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EntranceMathExamScreen(grade: grade, spec: spec),
        ),
      );
      return;
    }
    if (subject == EntranceSubject.korean ||
        subject == EntranceSubject.english ||
        subject == EntranceSubject.history ||
        subject == EntranceSubject.science ||
        subject == EntranceSubject.social) {
      if (status.isCompleted && status.result != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EntranceSubjectResultScreen(
              subject: subject,
              result: status.result!,
              grade: grade,
            ),
          ),
        );
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EntranceSubjectExamScreen(
            subject: subject,
            grade: grade,
            spec: spec,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EntranceExamPlaceholderScreen(
          subject: subject,
          spec: spec,
          grade: grade,
        ),
      ),
    );
  }

  Future<void> _pickRevisedCourse(LearnerGradeChoice grade) async {
    final course = await showDialog<EntranceRevisedCourse>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('공부한 과목 고르기'),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text(
                '학교에서 배우거나 이미 공부한 과목만 골라요. 공통 진단·매일 학습 기록에는 반영하지 않아요.',
              ),
              for (final subject in [
                EntranceSubject.social,
                EntranceSubject.science,
              ]) ...[
                const SizedBox(height: 12),
                Text(
                  '고등 ${subject.labelKo} 선택 과목',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                for (final course in entranceRevisedCourses.where(
                  (c) => c.subject == subject,
                ))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(course.label),
                    onTap: () => Navigator.of(dialog).pop(course),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
    if (course == null || !mounted) return;
    final spec = entranceSpecFor(course.subject, EntranceBand.high)!;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EntranceSubjectExamScreen(
          subject: course.subject,
          grade: grade,
          spec: spec,
          revisedCourse: course,
        ),
      ),
    );
  }

  String _subtitle(EntranceSubject subject, EntranceBand band) {
    if (band == EntranceBand.middle && subject == EntranceSubject.science) {
      final first = _grade == LearnerGradeChoice.m1;
      return first ? '중1 과학 · 7단원' : '해당 학년 과학 · 8단원';
    }
    if (_grade == LearnerGradeChoice.m1 && subject == EntranceSubject.social) {
      return '사회① · 10단원';
    }
    if (subject == EntranceSubject.history) {
      final grade = _grade;
      if (grade != null) {
        final scope = entranceHistoryScopeFor(grade);
        if (scope == null) return '이 학년에서는 아직 열리지 않아요';
        return scope.isExact ? scope.bank.titleKo : scope.labelKo;
      }
    }
    return subject.subtitleFor(band);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(entranceExamControllerProvider);
    ref.watch(entranceExamRetakeControllerProvider);
    final band = entranceBandFor(_grade);

    if (band == null) {
      return MathDiagnosticPaperScaffold(
        title: '모페스쿨 입학시험',
        bottom: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('나중에'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: _pickGrade,
                child: const Text('학년 고르기'),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          children: [
            _HorongBubble(
              text: _grade == LearnerGradeChoice.none
                  ? '학년 없음으로 되어 있어서 입학시험은 건너뛰어도 돼. 학생이라면 학년을 골라 줘.'
                  : '먼저 원서에 학년 도장을 찍어 줘. 그 학년에 맞춰 문제를 낼게.',
            ),
          ],
        ),
      );
    }

    final selected = _effectiveSelection(band, state);
    final selectedSpec = selected == null
        ? null
        : entranceSpecFor(selected, band);
    final selectedStatus = selected == null ? null : state.statusOf(selected);
    final startLabel = selected == null
        ? '모두 마쳤어요'
        : selectedStatus!.isCompleted
        ? '${selected.labelKo} 결과 보기'
        : selectedStatus.isInProgress
        ? '${selected.labelKo} 이어 풀기 ▸'
        : '${selected.labelKo} 시작하기 ▸';
    final retakeTargets = [
      for (final s in EntranceSubject.values)
        if (s.isAvailableFor(band) && state.statusOf(s).isCompleted) s,
    ];

    return MathDiagnosticPaperScaffold(
      title: '모페스쿨 입학시험',
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('나중에'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: selected == null || selectedSpec == null
                  ? null
                  : () => _start(selected, selectedSpec),
              child: Text(
                startLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          const _HorongBubble(text: '어느 과목부터 볼래?\n하나 끝내면 그 과목 매일 학습을 열어 줄게.'),
          const SizedBox(height: 14),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '모페스쿨 입학시험',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '— 창가의 부엉이 호롱 출제 · 한 과목씩 진단 —',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      '지원 학년  ',
                      style: TextStyle(color: SocialStudyChrome.inkSoft),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _stampRed, width: 2),
                      ),
                      child: Text(
                        _grade!.labelKo,
                        style: const TextStyle(
                          color: _stampRed,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 520 ? 3 : 2;
                    const gap = 10.0;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final s in EntranceSubject.values)
                          if (s.isVisibleFor(band))
                            SizedBox(
                              width: w,
                              child: _SubjectCard(
                                subject: s,
                                band: band,
                                status: state.statusOf(s),
                                selected: s == selected,
                                subtitle: _subtitle(s, band),
                                onTap: s.isAvailableFor(band)
                                    ? () => setState(() => _selected = s)
                                    : null,
                              ),
                            ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          if (band == EntranceBand.high) ...[
            const SizedBox(height: 12),
            MathDiagnosticPaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '고등 선택 과목 진단',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text('공통 과학·사회와 별개로, 공부한 과목을 하나씩 확인해요.'),
                  OutlinedButton(
                    key: const ValueKey('entrance-pick-revised-course'),
                    onPressed: () => _pickRevisedCourse(_grade!),
                    child: const Text('선택 과목 고르기'),
                  ),
                ],
              ),
            ),
          ],
          if (retakeTargets.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _openRetakePicker(band),
              child: const Text('진단평가 다시 보기'),
            ),
          ],
        ],
      ),
    );
  }
}

class _HorongBubble extends StatelessWidget {
  const _HorongBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: SocialStudyChrome.paperCard,
            shape: BoxShape.circle,
            border: Border.all(color: SocialStudyChrome.line),
          ),
          child: const Text('🦉', style: TextStyle(fontSize: 28)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: MathDiagnosticPaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              text,
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.band,
    required this.status,
    required this.selected,
    required this.subtitle,
    required this.onTap,
  });

  final EntranceSubject subject;
  final EntranceBand band;
  final EntranceSubjectStatus status;
  final bool selected;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final soon = subject.isComingSoonFor(band);
    final spec = entranceSpecFor(subject, band);
    final title = subject.isOptional
        ? '${subject.labelKo} (선택)'
        : subject.labelKo;
    final chip = soon
        ? '초3부터'
        : switch (status.kind) {
            EntranceStatusKind.notStarted => '진단 전',
            EntranceStatusKind.inProgress => '이어 풀기',
            EntranceStatusKind.completed => '완료',
          };
    final footer = soon
        ? ''
        : status.isCompleted
        ? '${status.result!.score}점 · ${status.result!.verdict.labelKo}'
        : status.isInProgress && spec != null
        ? '${status.progress!.nextIndex + 1}/${spec.questionCount}번부터'
        : spec?.summaryKo ?? '';
    final ink = soon ? SocialStudyChrome.line : SocialStudyChrome.ink;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 96,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFE8EEF8)
                : soon
                ? Colors.transparent
                : SocialStudyChrome.paperCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? KoreanChildDialog.titleColor
                  : SocialStudyChrome.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: soon
                            ? SocialStudyChrome.line
                            : const Color(0xFFB0703A),
                      ),
                    ),
                    child: Text(
                      chip,
                      style: TextStyle(
                        fontSize: 11,
                        color: soon
                            ? SocialStudyChrome.line
                            : const Color(0xFF8A4F1E),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: soon
                      ? SocialStudyChrome.line
                      : SocialStudyChrome.inkSoft,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                footer,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
