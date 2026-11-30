import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_result_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_promotion_offer_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 수학 입학 진단·승급 시험. 문항은 커리큘럼 트리에서 그때그때 고른다.
class EntranceMathExamScreen extends ConsumerStatefulWidget {
  const EntranceMathExamScreen({
    super.key,
    required this.grade,
    required this.spec,
    this.isPromotion = false,
    this.promotionStep,
  });

  final LearnerGradeChoice grade;
  final EntranceSubjectSpec spec;
  final bool isPromotion;
  final EntranceStartStep? promotionStep;

  @override
  ConsumerState<EntranceMathExamScreen> createState() =>
      _EntranceMathExamScreenState();
}

class _EntranceMathExamScreenState
    extends ConsumerState<EntranceMathExamScreen> {
  final _generator = MathProblemGenerator();
  var _loading = true;
  String? _error;
  var _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_prepareAndStart());
    });
  }

  Future<List<MathProblem>> _generate(String id, int count) async {
    if (id.startsWith('M-') || id.startsWith('H-')) {
      return _generator.generateAsync(id, count);
    }
    return _generator.generate(id, count);
  }

  Future<void> _prepareAndStart() async {
    if (widget.isPromotion) {
      await _startFresh();
      return;
    }
    final state = ref.read(entranceExamControllerProvider);
    final progress = state.statusOf(EntranceSubject.math).progress;
    if (progress != null &&
        progress.sessionItems.isNotEmpty &&
        !progress.isPromotion) {
      final restored = [
        for (final raw in progress.sessionItems)
          ?EntranceMathSessionItem.fromJson(raw),
      ];
      final items = [
        for (final item in restored)
          if (!item.levelId.startsWith('H-MAT-') &&
              !item.titleKo.contains('역함수') &&
              !item.question.contains('역함수') &&
              !item.explanation.contains('역함수') &&
              !item.question.contains('고차식은 곱셈공식의 역만으로') &&
              !(item.question.contains('부등식 y≥x') &&
                  item.question.contains('영역으로 알맞은 것은')) &&
              !(item.question.contains('분수를 색칠로 나타내') &&
                  item.fractionShading == null))
            item,
      ];
      // 이전 버전에서 저장된 제외 범위·구형 문항이 섞여 있으면 새 시험지로 교체한다.
      if (items.isNotEmpty && items.length == restored.length) {
        await _runQuiz(
          items: items,
          seed: progress.seed ?? 0,
          initialIndex: progress.nextIndex.clamp(0, items.length),
        );
        return;
      }
    }
    await _startFresh();
  }

  Future<void> _startFresh() async {
    final isPromo = widget.isPromotion;
    final step = isPromo
        ? (widget.promotionStep ??
              entranceMathStartStepFor(widget.grade).nextForPromotion() ??
              entranceMathStartStepFor(widget.grade))
        : entranceMathStartStepFor(widget.grade);
    final count = isPromo
        ? EntrancePromotion.questionCount
        : widget.spec.questionCount;
    final seed = DateTime.now().millisecondsSinceEpoch;
    final rng = Random(seed);
    final units = selectEntranceMathUnits(
      grade: step.grade,
      semester: step.semester,
      questionCount: count,
      random: rng,
      applied: isPromo && step.applied,
    );
    if (units.isEmpty) {
      setState(() {
        _loading = false;
        _error = '이 범위에는 아직 출제할 단원이 없어요.';
      });
      return;
    }
    final items = await materializeEntranceMathItems(
      units: units,
      generate: _generate,
      random: rng,
      targetCount: capEntranceMathQuestionCount(count),
    );
    if (!mounted) return;
    if (items.isEmpty) {
      setState(() {
        _loading = false;
        _error = '문항을 만들지 못했어요. 잠시 뒤 다시 시도해 줘.';
      });
      return;
    }
    if (!isPromo) {
      await ref
          .read(entranceExamControllerProvider.notifier)
          .saveProgress(
            EntranceSubject.math,
            nextIndex: 0,
            answers: List<String?>.filled(items.length, null),
            seed: seed,
            sessionItems: [for (final i in items) i.toJson()],
          );
    }
    await _runQuiz(items: items, seed: seed, initialIndex: 0);
  }

  Future<void> _runQuiz({
    required List<EntranceMathSessionItem> items,
    required int seed,
    required int initialIndex,
  }) async {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _started = true;
    });
    final startAt = initialIndex.clamp(0, items.length);
    if (startAt >= items.length) {
      await _finish(items);
      return;
    }
    final title = widget.isPromotion ? '수학 승급 테스트' : '수학 입학 진단';
    final attempts = await Navigator.of(context).push<List<ProblemAttempt>>(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          levelId: items[startAt].levelId,
          problemCount: items.length,
          retryProblems: [for (final i in items) i.toProblem()],
          isDiagnosticMode: true,
          diagnosticLevelIds: [for (final i in items) i.levelId],
          initialIndex: startAt,
          diagnosticTitle: title,
          saveProgressOnLeave: !widget.isPromotion,
          timeLimit: widget.isPromotion
              ? const Duration(minutes: EntrancePromotion.minutes)
              : null,
          onDiagnosticProgress: (progress) {
            unawaited(_onProgress(items, seed, progress));
          },
        ),
      ),
    );
    if (!mounted) return;
    if (attempts == null) {
      Navigator.of(context).maybePop();
      return;
    }
    final merged = _mergeAttempts(items, attempts);
    await _finish(merged);
  }

  Future<void> _onProgress(
    List<EntranceMathSessionItem> items,
    int seed,
    DiagnosticQuizProgress progress,
  ) async {
    if (widget.isPromotion) return;
    final merged = _mergeAttempts(items, progress.attempts);
    await ref
        .read(entranceExamControllerProvider.notifier)
        .saveProgress(
          EntranceSubject.math,
          nextIndex: progress.finished
              ? merged.length
              : progress.nextIndex.clamp(0, merged.length),
          answers: [for (final i in merged) i.userAnswer],
          seed: seed,
          sessionItems: [for (final i in merged) i.toJson()],
        );
  }

  List<EntranceMathSessionItem> _mergeAttempts(
    List<EntranceMathSessionItem> items,
    List<ProblemAttempt> attempts,
  ) {
    final byIndex = <int, ProblemAttempt>{
      for (final a in attempts) a.problemIndex: a,
    };
    return [
      for (var i = 0; i < items.length; i++)
        if (byIndex[i] != null)
          items[i].withAttempt(
            userAnswer: byIndex[i]!.userAnswer,
            correct: byIndex[i]!.isCorrect,
          )
        else
          items[i],
    ];
  }

  Future<void> _finish(List<EntranceMathSessionItem> items) async {
    if (widget.isPromotion) {
      final score = entranceMathPromotionScore(items);
      await ref
          .read(entranceExamControllerProvider.notifier)
          .applyPromotion(EntranceSubject.math, score);
      if (!mounted) return;
      final result = ref
          .read(entranceExamControllerProvider)
          .statusOf(EntranceSubject.math)
          .result;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EntranceMathResultScreen(
            result:
                result ??
                scoreEntranceMathPaper(
                  items: items,
                  stampedGrade: widget.grade,
                ),
            grade: widget.grade,
            promotionScore: score,
          ),
        ),
      );
      return;
    }

    final result = scoreEntranceMathPaper(
      items: items,
      stampedGrade: widget.grade,
    );
    await ref
        .read(entranceExamControllerProvider.notifier)
        .complete(EntranceSubject.math, result);
    if (!mounted) return;
    if (result.offersPromotion && result.startStep.nextForPromotion() != null) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EntrancePromotionOfferScreen(
            result: result,
            grade: widget.grade,
            spec: widget.spec,
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            EntranceMathResultScreen(result: result, grade: widget.grade),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_started && _error == null) {
      return const Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return MathDiagnosticPaperScaffold(
      title: widget.isPromotion ? '수학 승급 테스트' : '수학 입학 진단',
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
                      Text(
                        _loading ? '문제를 준비하고 있어요…' : '시험을 열고 있어요…',
                        style: const TextStyle(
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
}
