import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_diagnostic_history.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_english_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_history_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_revised_course.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_revised_course_result.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_science_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_social_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_promotion_offer_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_result_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

LearnerGradeChoice? entrancePromotionGradeFor(
  EntranceSubject subject,
  LearnerGradeChoice grade,
) {
  return switch (subject) {
    EntranceSubject.korean => entranceKoreanPromotionGrade(grade),
    EntranceSubject.english => entranceEnglishPromotionGrade(grade),
    EntranceSubject.history => entranceHistoryPromotionGrade(grade),
    _ => null,
  };
}

EntranceStartStep entranceResolvedStartStepFor({
  required EntranceSubject subject,
  required LearnerGradeChoice stampedGrade,
  required EntranceVerdict verdict,
}) {
  return switch (subject) {
    EntranceSubject.korean => entranceKoreanResolvedStartStep(
      stampedGrade: stampedGrade,
      verdict: verdict,
    ),
    EntranceSubject.english => entranceEnglishResolvedStartStep(
      stampedGrade: stampedGrade,
      verdict: verdict,
    ),
    EntranceSubject.history => entranceHistoryResolvedStartStep(
      stampedGrade: stampedGrade,
      verdict: verdict,
    ),
    _ => EntranceStartStep(grade: stampedGrade),
  };
}

/// 국어·영어·역사·과학(중등) 입학 진단·승급. 문항은 기존 은행·트리에서 그때그때 고른다.
class EntranceSubjectExamScreen extends ConsumerStatefulWidget {
  const EntranceSubjectExamScreen({
    super.key,
    required this.subject,
    required this.grade,
    required this.spec,
    this.isPromotion = false,
    this.promotionStep,
    this.revisedCourse,
  }) : assert(revisedCourse == null || !isPromotion);

  final EntranceSubject subject;
  final LearnerGradeChoice grade;
  final EntranceSubjectSpec spec;
  final bool isPromotion;
  final EntranceStartStep? promotionStep;
  final EntranceRevisedCourse? revisedCourse;

  @override
  ConsumerState<EntranceSubjectExamScreen> createState() =>
      _EntranceSubjectExamScreenState();
}

class _EntranceSubjectExamScreenState
    extends ConsumerState<EntranceSubjectExamScreen> {
  var _loading = true;
  String? _error;
  var _index = 0;
  List<EntranceSessionItem> _items = const [];
  List<String?> _answers = const [];
  List<String> _composeSelected = const [];
  int? _pickedChoice;
  bool? _feedbackCorrect;
  var _allowPop = false;
  var _leaveDialogOpen = false;
  Timer? _timer;
  DateTime? _deadline;
  int _seed = 0;
  bool _finishing = false;

  String get _title {
    final course = widget.revisedCourse;
    if (course != null) return '${course.label} 선택 진단';
    final name = widget.subject.labelKo;
    return widget.isPromotion ? '$name 승급 테스트' : '$name 입학 진단';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_prepare());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _prepare() async {
    if (widget.isPromotion || widget.revisedCourse != null) {
      await _startFresh();
      return;
    }
    final progress = ref
        .read(entranceExamControllerProvider)
        .statusOf(widget.subject)
        .progress;
    if (progress != null &&
        progress.sessionItems.isNotEmpty &&
        !progress.isPromotion) {
      final items = [
        for (final raw in progress.sessionItems)
          ?EntranceSessionItem.fromJson(raw),
      ];
      if (items.isNotEmpty) {
        final answers = [
          for (var i = 0; i < items.length; i++)
            i < progress.answers.length ? progress.answers[i] : null,
        ];
        setState(() {
          _items = items;
          _answers = answers;
          _index = progress.nextIndex.clamp(0, items.length);
          _seed = progress.seed ?? 0;
          _loading = false;
        });
        if (_index >= items.length) {
          await _finish();
          return;
        }
        _syncCurrentSelection();
        return;
      }
    }
    await _startFresh();
  }

  Future<void> _startFresh() async {
    final isPromo = widget.isPromotion;
    final targetGrade = isPromo
        ? (widget.promotionStep?.grade ??
              entrancePromotionGradeFor(widget.subject, widget.grade) ??
              widget.grade)
        : widget.grade;
    final count = isPromo
        ? EntrancePromotion.questionCount
        : widget.spec.questionCount;
    final band = entranceBandFor(targetGrade) ?? entranceBandFor(widget.grade);
    final areaCounts = band == null
        ? widget.spec.areaCounts
        : (entranceSpecFor(widget.subject, band)?.areaCounts ??
              widget.spec.areaCounts);
    final seed = DateTime.now().millisecondsSinceEpoch;
    final rng = Random(seed);
    List<EntranceSessionItem> items;
    try {
      items = await _select(
        grade: targetGrade,
        questionCount: count,
        areaCounts: areaCounts,
        random: rng,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '문항을 준비하지 못했어요. 잠시 뒤 다시 시도해 줘.';
      });
      return;
    }
    if (!mounted) return;
    if (items.isEmpty) {
      setState(() {
        _loading = false;
        _error = '이 범위에는 아직 출제할 문항이 없어요.';
      });
      return;
    }
    setState(() {
      _items = items;
      _answers = List<String?>.filled(items.length, null);
      _index = 0;
      _seed = seed;
      _loading = false;
      _error = null;
    });
    if (widget.subject == EntranceSubject.korean) {
      await StagedReadingDiagnosticHistory.record(
        ref.read(sharedPreferencesProvider),
        [
          for (final item in items)
            if (item.area == EntranceArea.koreanNonfiction) item.levelId,
        ],
      );
    }
    if (!mounted) return;
    _syncCurrentSelection();
    if (!isPromo) {
      await _persist();
    } else {
      _startPromotionTimer();
    }
  }

  Future<List<EntranceSessionItem>> _select({
    required LearnerGradeChoice grade,
    required int questionCount,
    required Map<EntranceArea, int> areaCounts,
    required Random random,
  }) {
    final course = widget.revisedCourse;
    if (course != null) {
      return loadEntranceRevisedCoursePool(
        DefaultAssetBundle.of(context),
        course,
        random: random,
      ).then(
        (pool) => selectEntranceRevisedCourseItems(
          pool,
          random: random,
          count: questionCount,
        ),
      );
    }
    final excludeStaged = widget.isPromotion
        ? const <String>{}
        : StagedReadingDiagnosticHistory.load(
            ref.read(sharedPreferencesProvider),
          );
    return switch (widget.subject) {
      EntranceSubject.korean => selectEntranceKoreanItems(
        grade: grade,
        questionCount: questionCount,
        areaCounts: areaCounts,
        random: random,
        excludeStagedQuestionIds: excludeStaged,
      ),
      EntranceSubject.english => selectEntranceEnglishItems(
        grade: grade,
        questionCount: questionCount,
        areaCounts: areaCounts,
        random: random,
      ),
      EntranceSubject.history => Future.value(
        selectEntranceHistoryItems(
          grade: grade,
          questionCount: questionCount,
          random: random,
        ),
      ),
      EntranceSubject.science => Future.value(
        selectEntranceScienceItems(
          grade: grade,
          questionCount: questionCount,
          random: random,
        ),
      ),
      EntranceSubject.social => Future.value(
        selectEntranceSocialItems(
          grade: grade,
          questionCount: questionCount,
          random: random,
        ),
      ),
      _ => Future.value(const []),
    };
  }

  void _startPromotionTimer() {
    _timer?.cancel();
    _deadline = DateTime.now().add(
      const Duration(minutes: EntrancePromotion.minutes),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final left = _deadline?.difference(DateTime.now()) ?? Duration.zero;
      if (left <= Duration.zero) {
        _timer?.cancel();
        unawaited(_finish());
        return;
      }
      setState(() {});
    });
  }

  void _syncCurrentSelection() {
    _feedbackCorrect = null;
    if (_index < 0 || _index >= _items.length) {
      _pickedChoice = null;
      _composeSelected = const [];
      return;
    }
    final item = _items[_index];
    final raw = _answers[_index];
    if (item.kind == EntranceItemKind.compose) {
      _composeSelected = raw == null || raw.isEmpty
          ? <String>[]
          : raw.split('\u001f');
      _pickedChoice = null;
    } else {
      _composeSelected = const [];
      if (raw == null) {
        _pickedChoice = null;
      } else {
        final asInt = int.tryParse(raw);
        if (asInt != null && asInt >= 0 && asInt < item.choices.length) {
          _pickedChoice = asInt;
        } else {
          final i = item.choices.indexOf(raw);
          _pickedChoice = i >= 0 ? i : null;
        }
      }
    }
  }

  Future<void> _persist() async {
    if (widget.isPromotion || widget.revisedCourse != null) return;
    await ref
        .read(entranceExamControllerProvider.notifier)
        .saveProgress(
          widget.subject,
          nextIndex: _index.clamp(0, _items.length),
          answers: _answers,
          seed: _seed,
          sessionItems: [for (final i in _items) i.toJson()],
        );
  }

  Future<void> _requestLeave() async {
    if (_allowPop || _leaveDialogOpen) return;
    _leaveDialogOpen = true;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('entrance-leave-dialog'),
        backgroundColor: const Color(0xFFFFFBF2),
        title: Text(
          widget.isPromotion ? '테스트를 나갈까요?' : '잠시 나갈까요?',
          style: const TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          widget.revisedCourse != null
              ? '선택 과목 진단은 중간 저장되지 않아요. 공통 진단 기록은 그대로예요.'
              : widget.isPromotion
              ? '승급 테스트는 중간 저장되지 않아요. 지금 나가면 처음부터 다시 시작해요.'
              : '지금까지 푼 내용은 저장돼요. 다시 들어오면 이어서 풀 수 있어요.',
          style: const TextStyle(
            color: SocialStudyChrome.inkSoft,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('계속 풀기'),
          ),
          FilledButton(
            key: const ValueKey('entrance-confirm-leave'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              widget.isPromotion || widget.revisedCourse != null
                  ? '나가기'
                  : '저장하고 나가기',
            ),
          ),
        ],
      ),
    );
    _leaveDialogOpen = false;
    if (shouldLeave != true || !mounted) return;

    _commitCurrent();
    await _persist();
    if (!mounted) return;
    _timer?.cancel();
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _commitCurrent() {
    if (_index < 0 || _index >= _items.length) return;
    final item = _items[_index];
    if (item.kind == EntranceItemKind.compose) {
      _answers[_index] = _composeSelected.join('\u001f');
    } else if (_pickedChoice != null) {
      _answers[_index] = '$_pickedChoice';
    }
  }

  Future<void> _next() async {
    _commitCurrent();
    if (_feedbackCorrect == null) {
      final answer = _index < _answers.length ? _answers[_index] : null;
      setState(() {
        _feedbackCorrect = gradeEntranceItem(_items[_index], answer);
      });
      await _persist();
      return;
    }
    if (_index >= _items.length - 1) {
      await _finish();
      return;
    }
    setState(() {
      _index += 1;
      _syncCurrentSelection();
    });
    await _persist();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    _timer?.cancel();
    _commitCurrent();
    final course = widget.revisedCourse;
    if (course != null) {
      final result = buildEntrancePaperResult(
        items: _items,
        answers: _answers,
        startStep: EntranceStartStep(grade: widget.grade),
      );
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => RevisedCourseDiagnosticResultScreen(
            course: course,
            result: result,
          ),
        ),
      );
      return;
    }
    if (widget.isPromotion) {
      final scored = buildEntrancePaperResult(
        items: _items,
        answers: _answers,
        startStep:
            widget.promotionStep ??
            EntranceStartStep(
              grade:
                  entrancePromotionGradeFor(widget.subject, widget.grade) ??
                  widget.grade,
            ),
      );
      // A timeout leaves unattempted items out of feedback; it cannot award a promotion.
      final completedAll = scored.itemScores.length == _items.length;
      if (completedAll) {
        await ref
            .read(entranceExamControllerProvider.notifier)
            .applyPromotion(widget.subject, scored.score);
      }
      if (!mounted) return;
      final stored = ref
          .read(entranceExamControllerProvider)
          .statusOf(widget.subject)
          .result;
      if (!completedAll) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('미응답 문항은 오답에 넣지 않았고, 승급은 적용하지 않았어요.')),
        );
      }
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EntranceSubjectResultScreen(
            subject: widget.subject,
            result: stored ?? scored,
            grade: widget.grade,
            promotionScore: completedAll ? scored.score : null,
          ),
        ),
      );
      return;
    }

    final raw = buildEntrancePaperResult(
      items: _items,
      answers: _answers,
      startStep: EntranceStartStep(grade: widget.grade),
    );
    final start = entranceResolvedStartStepFor(
      subject: widget.subject,
      stampedGrade: widget.grade,
      verdict: raw.verdict,
    );
    final result = EntranceSubjectResult(
      score: raw.score,
      verdict: raw.verdict,
      areas: raw.areas,
      startStep: start,
      completedAt: raw.completedAt,
      itemScores: raw.itemScores,
      firstMissionLevelId: raw.firstMissionLevelId,
    );
    await ref
        .read(entranceExamControllerProvider.notifier)
        .complete(widget.subject, result);
    if (widget.subject == EntranceSubject.korean) {
      await _saveStagedReadingPlacement(result);
    }
    if (!mounted) return;
    final canPromote =
        result.offersPromotion &&
        entrancePromotionGradeFor(widget.subject, widget.grade) != null;
    if (canPromote) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EntrancePromotionOfferScreen(
            result: result,
            grade: widget.grade,
            spec: widget.spec,
            subject: widget.subject,
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EntranceSubjectResultScreen(
          subject: widget.subject,
          result: result,
          grade: widget.grade,
        ),
      ),
    );
  }

  Future<void> _saveStagedReadingPlacement(EntranceSubjectResult result) async {
    final placement = StagedReadingAdaptivePlanner.placementFromKoreanResult(
      grade: widget.grade,
      result: result,
    );
    if (placement == null) return;
    final prefs = ref.read(sharedPreferencesProvider);
    await StagedReadingPlacementStore.savePlacement(prefs, placement);
  }

  String? _historyNote() {
    if (widget.revisedCourse != null) return '선택한 과목의 학습 표본 · 공통 진단과 별도';
    if (entranceBandFor(widget.grade) == EntranceBand.high) {
      if (widget.subject == EntranceSubject.science) return '통합과학 1·2 공통 기초 진단';
      if (widget.subject == EntranceSubject.social) return '통합사회 1·2 공통 기초 진단';
    }
    if (widget.subject != EntranceSubject.history) return null;
    return entranceHistoryScopeFor(
      widget.promotionStep?.grade ?? widget.grade,
    )?.noteKo;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _error != null || _items.isEmpty) {
      return MathDiagnosticPaperScaffold(
        title: _title,
        bottom: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('돌아가기'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    setState(() {
                      _loading = true;
                      _error = null;
                    });
                    unawaited(_startFresh());
                  },
                  child: const Text('다시 시도'),
                ),
              ),
            ],
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          children: [
            MathDiagnosticPaperCard(
              child: _error != null
                  ? Text(
                      _error!,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        height: 1.45,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '문제를 준비하고 있어요…',
                          style: TextStyle(
                            color: SocialStudyChrome.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.isPromotion
                              ? '다음 단계 ${EntrancePromotion.questionCount}문항 · ${EntrancePromotion.minutes}분'
                              : widget.spec.summaryKo,
                          style: const TextStyle(
                            color: SocialStudyChrome.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Center(child: CircularProgressIndicator()),
                      ],
                    ),
            ),
          ],
        ),
      );
    }

    final item = _items[_index.clamp(0, _items.length - 1)];
    final remaining = _deadline?.difference(DateTime.now());
    final hasAnswer = item.kind == EntranceItemKind.compose
        ? _composeSelected.isNotEmpty
        : _pickedChoice != null;
    final canNext = _feedbackCorrect != null || hasAnswer;
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestLeave());
      },
      child: MathDiagnosticPaperScaffold(
        title: _title,
        bottom: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => unawaited(_requestLeave()),
                child: const Text('나가기'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: canNext ? () => unawaited(_next()) : null,
                child: Text(
                  _feedbackCorrect == null
                      ? '정답 확인'
                      : (_index >= _items.length - 1 ? '제출' : '다음'),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          children: [
            MathDiagnosticPaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${_index + 1} / ${_items.length}',
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.area.labelKo,
                        style: const TextStyle(
                          color: SocialStudyChrome.inkSoft,
                        ),
                      ),
                      const Spacer(),
                      if (widget.isPromotion && remaining != null)
                        Text(
                          remaining.isNegative
                              ? '0:00'
                              : '${remaining.inMinutes}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: SocialStudyChrome.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  if (widget.subject == EntranceSubject.english) ...[
                    const SizedBox(height: 6),
                    const Text(
                      '독해 · 준비 중',
                      style: TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (_historyNote() != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _historyNote()!,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            MathDiagnosticPaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.passage != null && item.passage!.isNotEmpty) ...[
                    Text(
                      item.passage!,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        height: 1.55,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(),
                    const SizedBox(height: 10),
                  ],
                  if (item.kind == EntranceItemKind.compose &&
                      item.promptLabel != null) ...[
                    Text(
                      item.promptLabel!,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (item.kind == EntranceItemKind.compose &&
                      (item.koreanGloss ?? item.question)
                          .trim()
                          .isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x14B0703A),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.koreanGloss ?? item.question,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else if (item.question.trim().isNotEmpty) ...[
                    Text(
                      item.question,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (item.kind == EntranceItemKind.compose)
                    _composeBody(item)
                  else
                    _mcBody(item),
                  if (_feedbackCorrect != null) ...[
                    const SizedBox(height: 14),
                    _answerFeedback(item),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mcBody(EntranceSessionItem item) {
    return Column(
      children: [
        for (var i = 0; i < item.choices.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          Material(
            color: _feedbackCorrect != null && i == item.correctIndex
                ? const Color(0x2634A853)
                : _feedbackCorrect == false && _pickedChoice == i
                ? const Color(0x26D94B45)
                : _pickedChoice == i
                ? const Color(0x24B0703A)
                : const Color(0x10B0703A),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _feedbackCorrect == null
                  ? () => setState(() => _pickedChoice = i)
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${i + 1}.',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.choices[i],
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _composeBody(EntranceSessionItem item) {
    final used = List<String>.of(_composeSelected);
    final remaining = <String>[];
    final usedCounts = <String, int>{};
    for (final w in used) {
      usedCounts[w] = (usedCounts[w] ?? 0) + 1;
    }
    final remainCounts = <String, int>{};
    for (final w in item.poolWords) {
      remainCounts[w] = (remainCounts[w] ?? 0) + 1;
    }
    for (final e in usedCounts.entries) {
      remainCounts[e.key] = (remainCounts[e.key] ?? 0) - e.value;
    }
    for (final w in item.poolWords) {
      final n = remainCounts[w] ?? 0;
      if (n > 0) {
        remaining.add(w);
        remainCounts[w] = n - 1;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: SocialStudyChrome.line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: used.isEmpty
              ? const Text(
                  '카드를 눌러 문장을 만드세요.',
                  style: TextStyle(color: SocialStudyChrome.inkSoft),
                )
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < used.length; i++)
                      ActionChip(
                        label: Text(used[i]),
                        onPressed: _feedbackCorrect != null
                            ? null
                            : () {
                                setState(() {
                                  _composeSelected = [
                                    ...used.sublist(0, i),
                                    ...used.sublist(i + 1),
                                  ];
                                });
                              },
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final word in remaining)
              ActionChip(
                label: Text(word),
                onPressed: _feedbackCorrect != null
                    ? null
                    : () {
                        setState(() => _composeSelected = [...used, word]);
                      },
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: used.isEmpty || _feedbackCorrect != null
                    ? null
                    : () => setState(() => _composeSelected = const []),
                child: const Text('지우기'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _answerFeedback(EntranceSessionItem item) {
    final correct = _feedbackCorrect == true;
    final answer = entranceCorrectAnswerText(item);
    return Container(
      key: const ValueKey('entrance-answer-feedback'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: correct ? const Color(0x1834A853) : const Color(0x18D94B45),
        border: Border.all(
          color: correct ? const Color(0xFF5A9E69) : const Color(0xFFC95C55),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            correct ? '정답입니다.' : '오답입니다.',
            style: TextStyle(
              color: correct
                  ? const Color(0xFF236738)
                  : const Color(0xFF9B302B),
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          if (!correct && answer.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '정답: $answer',
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          if (item.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '해설: ${item.explanation.trim()}',
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
