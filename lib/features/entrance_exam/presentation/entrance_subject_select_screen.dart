import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_retake_store.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_history_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_revised_course.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_exam_placeholder_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_exam_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_result_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_exam_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_result_screen.dart';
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
  static const _startBlueCost = 5;
  bool _actionBusy = false;

  LearnerGradeChoice? _grade;

  @override
  void initState() {
    super.initState();
    _grade = ref.read(learnerGradeRepositoryProvider).load();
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
        if (s.isAvailableFor(band) &&
            (state.statusOf(s).isCompleted || state.statusOf(s).isInProgress))
          s,
    ];
    if (_actionBusy || !mounted) return;
    final selected = await showDialog<EntranceSubject>(
      context: context,
      builder: (dialogContext) => _RetakeNotebookDialog(
        title: '시험 다시 보기',
        icon: Icons.assignment_outlined,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subjects.isEmpty
                  ? '아직 진단 중이거나 완료한 과목이 없어요.'
                  : '초기화할 과목을 골라 주세요. 완료한 과목은 한 번만 초기화할 수 있어요.',
            ),
            const SizedBox(height: 8),
            if (subjects.isNotEmpty)
              const _RetakeResultNotice(message: '초기화할 때는 파란별을 쓰지 않아요.'),
            const SizedBox(height: 12),
            for (final subject in subjects)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: used.contains(subject)
                      ? const Color(0xFFF2EDE3)
                      : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFD8D0C1)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    enabled: !used.contains(subject),
                    title: Text(
                      subject.labelKo,
                      style: const TextStyle(
                        color: _RetakeNotebookDialog.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      used.contains(subject)
                          ? '다시 보기 사용함'
                          : state.statusOf(subject).isInProgress
                          ? '진단 중 · 초기화 가능'
                          : '진단 완료 · 초기화 가능',
                      style: const TextStyle(
                        color: _RetakeNotebookDialog.muted,
                      ),
                    ),
                    trailing: Icon(
                      used.contains(subject)
                          ? Icons.lock_outline_rounded
                          : Icons.chevron_right_rounded,
                      color: _RetakeNotebookDialog.accent,
                    ),
                    onTap: used.contains(subject)
                        ? null
                        : () => Navigator.of(dialogContext).pop(subject),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            style: _RetakeNotebookDialog.secondaryButton,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    await _confirmReset(selected);
  }

  Future<void> _confirmReset(EntranceSubject subject) async {
    if (_actionBusy) return;
    final confirmed = await _confirmAction(
      title: '${subject.labelKo} 진단평가를 초기화할까요?',
      icon: Icons.replay_rounded,
      message: '이 과목의 답안 또는 결과만 지워요. 다른 과목은 그대로예요.',
      note: '초기화에는 파란별을 쓰지 않아요.',
      confirmLabel: '초기화',
    );
    if (!confirmed || !mounted || _actionBusy) return;
    setState(() => _actionBusy = true);
    final result = await ref
        .read(entranceExamControllerProvider.notifier)
        .resetDiagnostic(subject);
    if (!mounted) return;
    setState(() => _actionBusy = false);
    _showNotice(switch (result) {
      EntranceRestartResult.started => '${subject.labelKo} 진단평가를 초기화했어요.',
      EntranceRestartResult.unavailable => '이 과목은 지금 초기화할 수 없어요.',
      _ => '초기화하지 못했어요. 다시 시도해 주세요.',
    });
  }

  Future<bool> _confirmAction({
    required String title,
    required IconData icon,
    required String message,
    String? note,
    required String confirmLabel,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => _RetakeNotebookDialog(
            title: title,
            icon: icon,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(message),
                if (note != null) ...[
                  const SizedBox(height: 10),
                  _RetakeResultNotice(message: note),
                ],
              ],
            ),
            actions: [
              TextButton(
                style: _RetakeNotebookDialog.secondaryButton,
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('취소'),
              ),
              FilledButton(
                style: _RetakeNotebookDialog.primaryButton,
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        ) ==
        true;
  }

  Future<void> _openSubject(EntranceSubject subject, EntranceBand band) async {
    final spec = entranceSpecFor(subject, band);
    final grade = _grade;
    if (spec == null || _actionBusy || grade == null) return;
    final status = ref.read(entranceExamControllerProvider).statusOf(subject);
    if (status.isInProgress || status.isCompleted) {
      _start(subject, spec);
      return;
    }
    String? rangeLabel;
    int? mathSeed;
    List<EntranceMathSessionItem> mathItems = const [];
    if (subject == EntranceSubject.math &&
        (entranceNewLabGradeOf(grade) ?? 0) >= 10) {
      final highSubjects = entranceHighMathSubjectsFor(grade);
      final selected = highSubjects.length > 1
          ? await pickEntranceHighMathSubject(context, grade)
          : null;
      if (!mounted || _grade != grade || _actionBusy) return;
      if (highSubjects.length > 1 && selected == null) return;
      final step = entranceMathStartStepFor(grade);
      rangeLabel =
          selected?.label ??
          (grade == LearnerGradeChoice.h2 ? '대수' : '고1 공통수학');
      mathSeed = DateTime.now().millisecondsSinceEpoch;
      mathItems = selectEntranceNewLabItems(
        grade: grade,
        semester: step.semester,
        subject: selected,
        questionCount: spec.questionCount,
        random: Random(mathSeed),
      );
      if (mathItems.length !=
          capEntranceMathQuestionCount(spec.questionCount)) {
        _showNotice('$rangeLabel 범위의 시험지를 만들지 못했어요. 파란별은 쓰지 않았어요.');
        return;
      }
    }
    final confirmed = await _confirmAction(
      title: rangeLabel == null
          ? '${subject.labelKo} 진단평가'
          : '$rangeLabel 진단평가',
      icon: Icons.assignment_outlined,
      message: '파란별 5개를 써서 진단평가를 진행할까요?',
      confirmLabel: '파란별 5개로 시작',
    );
    if (!confirmed || !mounted || _actionBusy || _grade != grade) return;
    setState(() => _actionBusy = true);
    final repo = ref.read(gamificationRepositoryProvider);
    final result = await ref
        .read(entranceExamControllerProvider.notifier)
        .beginPaidDiagnostic(
          subject,
          seed: mathSeed,
          sessionItems: [for (final item in mathItems) item.toJson()],
          spend: () => repo.spendStars(
            StarKind.blue,
            _startBlueCost,
            labelKo: '${subject.labelKo} 진단평가 시작',
            contentId: 'entrance_start_${subject.id}',
          ),
          refund: () => repo.addStars(
            StarKind.blue,
            _startBlueCost,
            category: StarLedgerCategory.refund,
            labelKo: '진단평가 시작 실패 환급',
            contentId: 'entrance_start_${subject.id}',
          ),
        );
    if (!mounted) return;
    ref.invalidate(gamificationRepositoryProvider);
    setState(() => _actionBusy = false);
    if (result == EntranceRestartResult.started) {
      _start(subject, spec);
      return;
    }
    _showNotice(switch (result) {
      EntranceRestartResult.insufficientStars => '진단평가에는 파란별 5개가 필요해요.',
      EntranceRestartResult.unavailable => '이 과목은 지금 시작할 수 없어요.',
      _ => '시작하지 못했어요. 다시 시도해 주세요.',
    });
  }

  void _showNotice(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
        bottom: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _pickGrade,
            child: const Text('학년 고르기'),
          ),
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

    return MathDiagnosticPaperScaffold(
      title: '모페스쿨 입학시험',
      actions: [
        TextButton(
          key: const ValueKey('entrance-retake-entry'),
          onPressed: _actionBusy ? null : () => _openRetakePicker(band),
          child: const Text('시험 다시 보기'),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          const _HorongBubble(text: '어느 과목부터 볼래?\n새 시험을 시작할 때 파란별 5개가 필요해.'),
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
                                subtitle: _subtitle(s, band),
                                onTap: s.isAvailableFor(band) && !_actionBusy
                                    ? () => _openSubject(s, band)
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
    required this.subtitle,
    required this.onTap,
  });

  final EntranceSubject subject;
  final EntranceBand band;
  final EntranceSubjectStatus status;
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
            color: soon ? Colors.transparent : SocialStudyChrome.paperCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SocialStudyChrome.line),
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

/// 노트형 팝업: 진단평가 과목 선택과 재응시 확인에 공통 적용.
class _RetakeNotebookDialog extends StatelessWidget {
  const _RetakeNotebookDialog({
    required this.title,
    required this.icon,
    required this.content,
    required this.actions,
  });

  static const paper = Color(0xFFFFFBF2);
  static const ink = Color(0xFF192D46);
  static const muted = Color(0xFF46576B);
  static const accent = Color(0xFF234F76);

  static final secondaryButton = TextButton.styleFrom(
    foregroundColor: accent,
    minimumSize: const Size(64, 48),
  );
  static final primaryButton = FilledButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.white,
    minimumSize: const Size(64, 48),
  );

  final String title;
  final IconData icon;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const ValueKey('entrance-retake-notebook'),
    constraints: const BoxConstraints(maxWidth: 440),
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    backgroundColor: paper,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xFFD5C7AE)),
    ),
    scrollable: true,
    titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
    contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
    actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    titleTextStyle: const TextStyle(
      color: ink,
      fontSize: 20,
      fontWeight: FontWeight.w900,
    ),
    contentTextStyle: const TextStyle(color: muted, fontSize: 14, height: 1.45),
    title: Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: accent, size: 20),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(title)),
      ],
    ),
    content: content,
    actions: actions,
  );
}

class _RetakeResultNotice extends StatelessWidget {
  const _RetakeResultNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFF3E8D6),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF644222),
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
