import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/permutation_gap_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_chalkboard_shell.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_left_pane.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_question_text.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/slope_rank_question_panel.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_right_chalkboard_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_grid.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_graph_question_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/countdown_overlay.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/inline_question_display.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/intermediate_helper_inputs.dart';
import 'package:morpheusmath/features/math_training/domain/path_finding_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/path_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/multiplication_explanation_animation.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/scratch_pad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/linear_equation_input.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sequence_a1d_input.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sequence_sum_even_input.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/xy_pair_input.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/permutation_gap_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/solution_hint_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/solution_hint_popup.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.levelId,
    required this.problemCount,
    this.retryProblems,
    this.isRetryMode = false,
    this.isWrongPoolMode = false,
  });

  final String levelId;
  final int problemCount;
  final List<MathProblem>? retryProblems;
  final bool isRetryMode;
  final bool isWrongPoolMode;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late List<MathProblem> _problems;
  late List<ProblemAttempt> _attempts;
  List<String> _problemLevelIds = [];

  final _scratchKey = GlobalKey<ScratchPadState>();
  final _generator = MathProblemGenerator();
  final _stopwatch = Stopwatch();
  Timer? _timerTicker;

  var _index = 0;
  var _showCountdown = true;
  var _answered = false;
  var _isCorrect = false;
  var _answer = '';
  final _remainderInput = RemainderAnswerInput();
  final _interceptInput = InterceptAnswerInput();
  final _linearEquationInput = LinearEquationAnswerInput();
  final _sequenceA1dInput = SequenceA1dAnswerInput();
  final _sequenceSumEvenInput = SequenceSumEvenAnswerInput();
  final _xyPairInput = XYPairAnswerInput();
  var _elapsedDisplay = '0.0';
  var _loading = true;
  var _submitting = false;
  GridPoint? _functionUserPoint;
  PlaneRegion? _functionSelectedRegion;
  var _plotPointReviewing = false;
  var _regionReviewing = false;
  var _showSolutionHintPopup = false;
  List<TextEditingController>? _intermediateControllers;

  static const _functionReviewDelay = Duration(milliseconds: 500);

  String get _activeLevelId {
    if (_problemLevelIds.isNotEmpty && _index < _problemLevelIds.length) {
      return _problemLevelIds[_index];
    }
    return widget.levelId;
  }

  SkillLevelDefinition? get _currentLevel => findSkillLevel(_activeLevelId);

  @override
  void initState() {
    super.initState();
    if (digitalInkSupported) {
      unawaited(DigitalInkService.instance.ensureReady());
    }
    _attempts = [];
    if (widget.retryProblems != null) {
      _problems = widget.retryProblems!;
      _problemLevelIds = List.filled(_problems.length, widget.levelId);
      _loading = false;
    } else {
      _problems = [];
      _loadProblems();
    }
    if (widget.isRetryMode || widget.isWrongPoolMode) {
      _showCountdown = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_problems.isNotEmpty) {
          _setupIntermediateControllers(_current);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(quizSoundServiceProvider).startBackground());
    });
  }

  Future<void> _loadProblems() async {
    if (widget.isWrongPoolMode) {
      final records = ref.read(mathWrongRepositoryProvider).loadAll();
      if (!mounted) return;
      setState(() {
        _problems = records.map((r) => r.problem).toList();
        _problemLevelIds = records.map((r) => r.levelId).toList();
        _loading = false;
      });
      if (digitalInkSupported) {
        unawaited(DigitalInkService.instance.ensureReady());
      }
      return;
    }

    final problems = widget.levelId.startsWith('M-') ||
            widget.levelId.startsWith('H-')
        ? await _generator.generateAsync(widget.levelId, widget.problemCount)
        : _generator.generate(widget.levelId, widget.problemCount);
    if (!mounted) return;
    setState(() {
      _problems = problems;
      _problemLevelIds = List.filled(problems.length, widget.levelId);
      _loading = false;
    });
    if (digitalInkSupported) {
      unawaited(DigitalInkService.instance.ensureReady());
    }
  }

  @override
  void dispose() {
    _timerTicker?.cancel();
    _stopwatch.stop();
    unawaited(ref.read(quizSoundServiceProvider).stopBackground());
    _disposeIntermediateControllers();
    super.dispose();
  }

  void _disposeIntermediateControllers() {
    for (final c in _intermediateControllers ?? []) {
      c.dispose();
    }
    _intermediateControllers = null;
  }

  void _setupIntermediateControllers(MathProblem problem) {
    _disposeIntermediateControllers();
    if (!problem.hasIntermediateHelper) return;
    _intermediateControllers = problem.intermediateSteps
        .map((_) => TextEditingController())
        .toList();
  }

  void _onCountdownFinished() {
    if (_problems.isNotEmpty) {
      _setupIntermediateControllers(_current);
    }
    setState(() => _showCountdown = false);
    if (!widget.isRetryMode) {
      _startQuestionTimer();
    }
  }

  void _startQuestionTimer() {
    if (widget.isRetryMode) return;
    _stopwatch
      ..reset()
      ..start();
    _timerTicker?.cancel();
    _timerTicker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _answered) return;
      setState(() {
        _elapsedDisplay = (_stopwatch.elapsedMilliseconds / 1000)
            .toStringAsFixed(1);
      });
    });
  }

  MathProblem get _current => _problems[_index];

  bool _usesRemainderInput(MathProblem problem) =>
      isRemainderAnswerProblem(problem.answer, problem.symbols);

  bool _usesInterceptSequential(MathProblem problem) =>
      usesInterceptSequentialInput(problem);

  bool _usesSingleInterceptSequential(MathProblem problem) =>
      isSingleInterceptSequential(problem);

  bool _usesLinearEquationSequential(MathProblem problem) =>
      isLinearEquationSequential(problem);

  int? _multipleChoiceCount(MathProblem problem) =>
      multipleChoiceOptionCount(problem);

  bool _usesA1dSequential(MathProblem problem) =>
      needsA1dSequentialInput(_activeLevelId, problem.answer);

  bool _usesSumEvenSequential(MathProblem problem) =>
      needsSumEvenSequentialInput(_activeLevelId, problem.answer);

  bool _usesXYPairSequential(MathProblem problem) =>
      usesXYPairSequentialInput(problem, _activeLevelId);

  /// 등차수열3: a1d 순차 입력은 오른쪽 키패드 탭에서 처리
  bool _usesA1dKeypadTab(MathProblem problem) =>
      _activeLevelId == 'SEQ-03' && _usesA1dSequential(problem) && !_answered;

  String get _effectiveAnswer {
    final problem = _current;
    if (_usesRemainderInput(problem)) return _remainderInput.combined;
    if (_usesSingleInterceptSequential(problem)) {
      return singleInterceptCombined(
        _interceptInput,
        askX: problem.functionExtras!.askXIntercept,
      );
    }
    if (_usesLinearEquationSequential(problem)) {
      return _linearEquationInput.combined;
    }
    if (_usesA1dSequential(problem)) return _sequenceA1dInput.combined;
    if (_usesSumEvenSequential(problem)) return _sequenceSumEvenInput.combined;
    if (_usesXYPairSequential(problem)) return _xyPairInput.combined;
    return _answer;
  }

  void _resetAnswerInput() {
    _answer = '';
    _remainderInput.clear();
    _interceptInput.clear();
    _linearEquationInput.clear();
    _sequenceA1dInput.clear();
    _sequenceSumEvenInput.clear();
    _xyPairInput.clear();
  }

  void _onLinearEquationChanged(LinearEquationAnswerInput next) {
    if (_answered || _submitting) return;
    setState(() {
      _linearEquationInput
        ..m = next.m
        ..b = next.b
        ..active = next.active;
      _answer = _linearEquationInput.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onLinearEquationFieldSelected(LinearEquationField field) {
    if (_answered || _submitting) return;
    setState(() => _linearEquationInput.selectField(field));
  }

  LinearEquationExpected? _expectedLinearEquation(MathProblem problem) {
    if (!_usesLinearEquationSequential(problem)) return null;
    return parseLinearEquationExpected(problem.answer);
  }

  Future<void> _onMultipleChoiceSelected(int choice) async {
    if (_answered || _submitting) return;
    setState(() => _answer = '$choice');
    await _submitAnswer(autoAdvanceOnCorrect: true);
  }

  void _onSequenceA1dChanged(SequenceA1dAnswerInput next) {
    if (_answered || _submitting) return;
    setState(() {
      _sequenceA1dInput
        ..a1 = next.a1
        ..d = next.d
        ..active = next.active;
      _answer = next.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onSequenceA1dFieldSelected(SequenceA1dField field) {
    if (_answered || _submitting) return;
    setState(() => _sequenceA1dInput.selectField(field));
  }

  void _onSequenceA1dConfirm() {
    if (_answered || _submitting) return;
    setState(() => _sequenceA1dInput.confirmEntry());
  }

  void _onSequenceSumEvenChanged(SequenceSumEvenAnswerInput next) {
    if (_answered || _submitting) return;
    final expected = _expectedSumEven(_current);
    setState(() {
      _sequenceSumEvenInput
        ..ends = next.ends
        ..pairs = next.pairs
        ..sum = next.sum
        ..active = next.active;
      if (expected != null) {
        _sequenceSumEvenInput.advanceIfCorrect(expected);
      }
      _answer = _sequenceSumEvenInput.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onSequenceSumEvenFieldSelected(SequenceSumEvenField field) {
    if (_answered || _submitting) return;
    final expected = _expectedSumEven(_current);
    if (expected == null) return;
    setState(
      () => _sequenceSumEvenInput.selectField(field, expected: expected),
    );
  }

  SumEvenExpected? _expectedSumEven(MathProblem problem) {
    if (!_usesSumEvenSequential(problem)) return null;
    return parseSumEvenExpected(problem.answer);
  }

  void _onXYPairChanged(XYPairAnswerInput next) {
    if (_answered || _submitting) return;
    setState(() {
      _xyPairInput
        ..x = next.x
        ..y = next.y
        ..active = next.active;
      _xyPairInput.advanceIfXComplete();
      _answer = _xyPairInput.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onXYPairFieldSelected(XYPairField field) {
    if (_answered || _submitting) return;
    setState(() => _xyPairInput.selectField(field));
  }

  XYPairExpected? _expectedXYPair(MathProblem problem) {
    if (!_usesXYPairSequential(problem)) return null;
    return parseXYPairExpected(problem.answer);
  }

  ({String? a1, String? d})? _expectedA1dPair(MathProblem problem) {
    if (!_usesA1dSequential(problem)) return null;
    final a1m = RegExp(r'a1:\s*(-?\d+)').firstMatch(problem.answer);
    final dm = RegExp(r'd:\s*(-?\d+)').firstMatch(problem.answer);
    if (a1m == null || dm == null) return null;
    return (a1: a1m.group(1), d: dm.group(1));
  }

  bool _answersEqual(MathProblem problem, String user) {
    if (isSequenceLevel(_activeLevelId)) {
      return sequenceAnswersEqual(problem.answer, user);
    }
    if (_usesXYPairSequential(problem) ||
        parseXYPairExpected(problem.answer) != null) {
      return xyPairAnswersEqual(problem.answer, user);
    }
    final extras = problem.functionExtras;
    if (extras != null) {
      return functionAnswersEqual(problem.answer, user, extras.kind);
    }
    return numericAnswersEqual(
      problem.answer,
      user,
      answerPrefix: problem.answerPrefix ?? _currentLevel?.answerPrefix,
    );
  }

  void _resetFunctionInteraction() {
    _functionUserPoint = null;
    _functionSelectedRegion = null;
    _plotPointReviewing = false;
    _regionReviewing = false;
  }

  Future<void> _handleWrongPoolSideEffects(
    MathProblem problem,
    bool correct,
  ) async {
    if (widget.isWrongPoolMode) {
      final repo = ref.read(mathWrongRepositoryProvider);
      if (correct) {
        await repo.recordCorrectInWrongPool(
          levelId: _activeLevelId,
          problem: problem,
        );
      } else {
        await repo.recordWrongInWrongPool(
          levelId: _activeLevelId,
          problem: problem,
        );
      }
      ref.read(mathWrongRefreshProvider.notifier).refresh();
      return;
    }
    if (widget.isRetryMode || correct) return;
    await ref.read(mathWrongRepositoryProvider).addWrong(
          levelId: _activeLevelId,
          problem: problem,
        );
    ref.read(mathWrongRefreshProvider.notifier).refresh();
  }

  Future<void> _onFunctionRegionSelected(PlaneRegion region) async {
    if (_answered || _submitting || _plotPointReviewing || _regionReviewing) {
      return;
    }
    await _submitRegionAnswer(region);
  }

  Future<void> _submitRegionAnswer(PlaneRegion region) async {
    if (_currentLevel == null || _submitting) return;

    final problem = _current;
    final extras = problem.functionExtras;
    if (extras?.kind != FunctionQuizKind.planeRegion) return;

    _submitting = true;
    _stopwatch.stop();
    _timerTicker?.cancel();

    final answerCode = region.answerCode;
    final correct =
        functionAnswersEqual(problem.answer, answerCode, extras!.kind);

    setState(() {
      _functionSelectedRegion = region;
      _answer = answerCode;
      _isCorrect = correct;
      _regionReviewing = true;
    });

    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      await ref.read(hapticServiceProvider).correct();
      unawaited(sound.playCorrect());
    } else {
      await ref.read(hapticServiceProvider).wrong();
      unawaited(sound.playWrong());
    }

    await _handleWrongPoolSideEffects(problem, correct);

    await Future<void>.delayed(_functionReviewDelay);
    if (!mounted) return;

    _attempts.add(
      ProblemAttempt(
        problemIndex: _index,
        problem: problem,
        userAnswer: answerCode,
        isCorrect: correct,
        elapsedMs: _stopwatch.elapsedMilliseconds,
      ),
    );

    if (_index + 1 >= _problems.length) {
      setState(() => _regionReviewing = false);
      _finishSession();
    } else {
      setState(() {
        _index++;
        _regionReviewing = false;
        _isCorrect = false;
        _showSolutionHintPopup = false;
        _resetAnswerInput();
        _resetFunctionInteraction();
        _setupIntermediateControllers(_current);
      });
      _startQuestionTimer();
    }
    _submitting = false;
  }

  Future<void> _onFunctionPointPlotted(GridPoint point) async {
    if (_answered || _submitting || _plotPointReviewing) return;
    await _submitPlotPointAnswer(point);
  }

  Future<void> _submitPlotPointAnswer(GridPoint point) async {
    if (_currentLevel == null || _submitting) return;

    final problem = _current;
    final extras = problem.functionExtras;
    if (extras?.kind != FunctionQuizKind.plotPoint) return;

    _submitting = true;
    _stopwatch.stop();
    _timerTicker?.cancel();

    final answerCode = point.answerCode;
    final correct = functionAnswersEqual(problem.answer, answerCode, extras!.kind);

    setState(() {
      _functionUserPoint = point;
      _answer = answerCode;
      _isCorrect = correct;
      _plotPointReviewing = true;
    });

    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      await ref.read(hapticServiceProvider).correct();
      unawaited(sound.playCorrect());
    } else {
      await ref.read(hapticServiceProvider).wrong();
      unawaited(sound.playWrong());
    }

    await _handleWrongPoolSideEffects(problem, correct);

    await Future<void>.delayed(_functionReviewDelay);
    if (!mounted) return;

    _attempts.add(
      ProblemAttempt(
        problemIndex: _index,
        problem: problem,
        userAnswer: answerCode,
        isCorrect: correct,
        elapsedMs: _stopwatch.elapsedMilliseconds,
      ),
    );

    if (_index + 1 >= _problems.length) {
      setState(() => _plotPointReviewing = false);
      _finishSession();
    } else {
      setState(() {
        _index++;
        _plotPointReviewing = false;
        _isCorrect = false;
        _showSolutionHintPopup = false;
        _resetAnswerInput();
        _resetFunctionInteraction();
        _setupIntermediateControllers(_current);
      });
      _startQuestionTimer();
    }
    _submitting = false;
  }

  void _onAnswerChanged(String value) {
    if (_answered || _submitting) return;

    final problem = _current;
    if (problem.functionExtras?.kind == FunctionQuizKind.slopeRank) {
      final choice = parseChoiceAnswer(value);
      if (choice != null && choice >= 1 && choice <= 5) {
        unawaited(_onMultipleChoiceSelected(choice));
        return;
      }
    }

    setState(() => _answer = value);
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onRemainderChanged(RemainderAnswerInput next) {
    if (_answered || _submitting) return;
    setState(() {
      _remainderInput
        ..quotient = next.quotient
        ..remainder = next.remainder
        ..remainderActive = next.remainderActive;
      _answer = _remainderInput.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onInterceptChanged(InterceptAnswerInput next) {
    if (_answered || _submitting) return;
    setState(() {
      _interceptInput
        ..x = next.x
        ..y = next.y
        ..yActive = next.yActive;
      final problem = _current;
      if (_usesSingleInterceptSequential(problem)) {
        _answer = singleInterceptCombined(
          _interceptInput,
          askX: problem.functionExtras!.askXIntercept,
        );
      } else {
        _answer = _interceptInput.combined;
      }
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  Future<void> _tryAutoSubmitCorrect() async {
    if (_answered || _submitting || _currentLevel == null) return;

    final problem = _current;
    if (problem.hasIntermediateHelper) return;
    if (_multipleChoiceCount(problem) != null) return;
    if (_usesA1dSequential(problem) && !_sequenceA1dInput.isComplete) return;
    if (_usesSumEvenSequential(problem) && !_sequenceSumEvenInput.isComplete) {
      return;
    }
    if (_usesXYPairSequential(problem) && !_xyPairInput.isComplete) {
      return;
    }
    if (_usesLinearEquationSequential(problem) &&
        !_linearEquationInput.isComplete) {
      return;
    }
    if (_usesSingleInterceptSequential(problem) &&
        !singleInterceptInputComplete(
          _interceptInput,
          askX: problem.functionExtras!.askXIntercept,
        )) {
      return;
    }

    final trimmed = _effectiveAnswer.trim();
    if (trimmed.isEmpty) return;

    if (!_answersEqual(problem, trimmed)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted || _answered || _submitting) return;

    if (!_answersEqual(problem, _effectiveAnswer.trim())) {
      return;
    }

    await _submitAnswer(autoAdvanceOnCorrect: true);
  }

  Future<void> _submitAnswer({bool autoAdvanceOnCorrect = false}) async {
    if (_answered || _currentLevel == null || _submitting) return;

    _submitting = true;
    try {
      final problem = _current;
      var correct = _answersEqual(problem, _effectiveAnswer.trim());

      if (problem.hasIntermediateHelper) {
        final controllers = _intermediateControllers;
        if (controllers == null ||
            !validateIntermediateAnswers(
              steps: problem.intermediateSteps,
              controllers: controllers,
            )) {
          correct = false;
        }
      }

      _stopwatch.stop();
      _timerTicker?.cancel();

      final attempt = ProblemAttempt(
        problemIndex: _index,
        problem: problem,
        userAnswer: _effectiveAnswer.trim(),
        isCorrect: correct,
        elapsedMs: _stopwatch.elapsedMilliseconds,
      );

      final sound = ref.read(quizSoundServiceProvider);
      if (correct) {
        await ref.read(hapticServiceProvider).correct();
        unawaited(sound.playCorrect());
      } else {
        await ref.read(hapticServiceProvider).wrong();
        unawaited(sound.playWrong());
      }

      await _handleWrongPoolSideEffects(problem, correct);

      if (!mounted) return;

      _attempts.add(attempt);
      _scratchKey.currentState?.clear();

      if (correct && autoAdvanceOnCorrect) {
        if (_index + 1 >= _problems.length) {
          setState(() {});
          _finishSession();
        } else {
          setState(() {
            _index++;
            _answered = false;
            _isCorrect = false;
            _showSolutionHintPopup = false;
            _resetAnswerInput();
            _resetFunctionInteraction();
            _setupIntermediateControllers(_current);
          });
          _startQuestionTimer();
        }
        return;
      }

      setState(() {
        _answered = true;
        _isCorrect = correct;
      });
    } finally {
      _submitting = false;
    }
  }

  void _nextProblem() {
    if (_index + 1 >= _problems.length) {
      _finishSession();
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _isCorrect = false;
      _showSolutionHintPopup = false;
      _resetAnswerInput();
      _resetFunctionInteraction();
      _setupIntermediateControllers(_current);
    });
    _startQuestionTimer();
  }

  void _finishSession() {
    unawaited(ref.read(quizSoundServiceProvider).stopBackground());
    if (widget.isWrongPoolMode) {
      ref.read(mathWrongRefreshProvider.notifier).refresh();
      context.pop();
      return;
    }
    if (_currentLevel == null) {
      context.pop();
      return;
    }
    if (widget.isRetryMode) {
      context.pop();
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final result = GradingCalculator.buildResult(
      level: _currentLevel!,
      attempts: _attempts,
      localeCode: locale,
    );
    unawaited(
      ref.read(trainingScoreRepositoryProvider).recordIfBest(
            result.levelId,
            result.totalScore,
            grade: result.grade,
          ),
    );
    ref.read(skillTreeRefreshProvider.notifier).refresh();
    context.go(AppRoutes.mathResult, extra: result);
  }

  Widget _buildProblemSection({
    required MathProblem problem,
    required SkillLevelDefinition level,
    bool compact = false,
  }) {
    final remainderMode = _usesRemainderInput(problem);
    final parsed =
        remainderMode ? parseRemainderAnswer(problem.answer) : null;
    final pathFinding = parsePathFindingQuestion(problem.question);
    final a1dMode = _usesA1dSequential(problem);
    final sumEvenMode = _usesSumEvenSequential(problem);
    final linearEqMode = _usesLinearEquationSequential(problem);
    final xyPairMode = _usesXYPairSequential(problem);
    final expectedA1d = _expectedA1dPair(problem);
    final expectedSumEven = _expectedSumEven(problem);
    final expectedLinearEq = _expectedLinearEquation(problem);
    final expectedXYPair = _expectedXYPair(problem);
    final mcCount = _multipleChoiceCount(problem);
    final useTrailingAnswer = mcCount == null &&
        !a1dMode &&
        !sumEvenMode &&
        !linearEqMode &&
        !xyPairMode &&
        !remainderMode &&
        pathFinding == null;
    final elementaryNumbersTextScale =
        level.gradeBand == GradeBand.elementary &&
                level.tab == MathSkillTab.numbersAndExpressions
            ? 3.0
            : 1.0;

    final questionDisplay = InlineQuestionDisplay(
      question: problem.question,
      horizontalLayout: problem.horizontalLayout,
      compact: compact,
      textScale: elementaryNumbersTextScale,
      hideAnswerSlot: useTrailingAnswer || mcCount != null,
      rawAnswer: useTrailingAnswer ||
              a1dMode ||
              sumEvenMode ||
              linearEqMode ||
              xyPairMode ||
              mcCount != null
          ? ''
          : _effectiveAnswer.trim(),
      answerPrefix: problem.answerPrefix ?? level.answerPrefix,
      answered: _answered,
      isCorrect: _isCorrect,
      showCorrectMatch: _isCurrentAnswerMatch(level, problem),
      remainderMode: remainderMode,
      quotient: _remainderInput.quotient,
      remainder: _remainderInput.remainder,
      remainderFieldActive: _remainderInput.remainderActive,
      expectedQuotient:
          _answered && !_isCorrect ? parsed?.$1 : null,
      expectedRemainder:
          _answered && !_isCorrect ? parsed?.$2 : null,
    );

    final questionBlock = useTrailingAnswer
        ? Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: scaledSpacing(context, 8),
            runSpacing: scaledSpacing(context, 4),
            children: [
              questionDisplay,
              TrailingAnswerPreview(
                answer: _effectiveAnswer.trim(),
                answered: _answered,
                isCorrect: _isCorrect,
                textScale: elementaryNumbersTextScale,
              ),
            ],
          )
        : questionDisplay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pathFinding != null) PathDiagram(data: pathFinding),
        questionBlock,
        if (a1dMode) ...[
          SizedBox(height: quizSpacing(context, compact ? 8 : 12)),
          SequenceA1dInputPanel(
            input: _sequenceA1dInput,
            enabled: !_answered,
            onFieldSelected: _onSequenceA1dFieldSelected,
            answered: _answered,
            isCorrect: _isCorrect,
            expectedA1: expectedA1d?.a1,
            expectedD: expectedA1d?.d,
          ),
        ],
        if (sumEvenMode && expectedSumEven != null) ...[
          SizedBox(height: quizSpacing(context, compact ? 8 : 12)),
          SequenceSumEvenInputPanel(
            input: _sequenceSumEvenInput,
            expected: expectedSumEven,
            enabled: !_answered,
            onFieldSelected: _onSequenceSumEvenFieldSelected,
            answered: _answered,
            isCorrect: _isCorrect,
          ),
        ],
        if (linearEqMode) ...[
          SizedBox(height: quizSpacing(context, compact ? 8 : 12)),
          LinearEquationInputPanel(
            input: _linearEquationInput,
            enabled: !_answered,
            onFieldSelected: _onLinearEquationFieldSelected,
            answered: _answered,
            isCorrect: _isCorrect,
            expectedM: expectedLinearEq?.m,
            expectedB: expectedLinearEq?.b,
          ),
        ],
        if (xyPairMode) ...[
          SizedBox(height: quizSpacing(context, compact ? 8 : 12)),
          XYPairInputPanel(
            input: _xyPairInput,
            enabled: !_answered,
            onFieldSelected: _onXYPairFieldSelected,
            answered: _answered,
            isCorrect: _isCorrect,
            expectedX: expectedXYPair?.x,
            expectedY: expectedXYPair?.y,
          ),
        ],
        if (mcCount != null) ...[
          SizedBox(height: quizSpacing(context, compact ? 8 : 12)),
          QuizChoicePanel(
            optionCount: mcCount,
            enabled: !_answered && !_submitting,
            selected: int.tryParse(_answer),
            onSelected: _onMultipleChoiceSelected,
          ),
        ],
        if (problem.hasIntermediateHelper &&
            _intermediateControllers != null) ...[
          const SizedBox(height: 8),
          IntermediateHelperInputs(
            steps: problem.intermediateSteps,
            controllers: _intermediateControllers!,
            enabled: !_answered,
          ),
        ],
      ],
    );
  }

  bool _isCurrentAnswerMatch(
    SkillLevelDefinition level,
    MathProblem problem,
  ) {
    if (_answered ||
        problem.hasIntermediateHelper ||
        (_usesA1dSequential(problem)
            ? !_sequenceA1dInput.isComplete
            : _usesSumEvenSequential(problem)
                ? !_sequenceSumEvenInput.isComplete
                : _usesXYPairSequential(problem)
                    ? !_xyPairInput.isComplete
                    : _usesLinearEquationSequential(problem)
                ? !_linearEquationInput.isComplete
                : _usesSingleInterceptSequential(problem)
                    ? !singleInterceptInputComplete(
                        _interceptInput,
                        askX: problem.functionExtras!.askXIntercept,
                      )
                    : _effectiveAnswer.trim().isEmpty)) {
      return false;
    }
    return _answersEqual(problem, _effectiveAnswer.trim());
  }

  bool _showProblemCorrectCircle(
    SkillLevelDefinition level,
    MathProblem problem,
  ) {
    if (_plotPointReviewing || _regionReviewing) return _isCorrect;
    if (_answered) return _isCorrect;
    return _isCurrentAnswerMatch(level, problem);
  }

  bool _functionQuizHasGraph(MathProblem problem) {
    final kind = problem.functionExtras?.kind;
    if (kind == null) return false;
    if (kind == FunctionQuizKind.slopeRank) return false;
    if (kind == FunctionQuizKind.slopeFromGraph) return false;
    if (kind == FunctionQuizKind.slopeProportional) return false;
    if (kind == FunctionQuizKind.lineInterceptSingle) return false;
    if (kind == FunctionQuizKind.linearFromTwoPoints) return false;
    if (kind == FunctionQuizKind.slopeFromIntercepts) return false;
    return kind != FunctionQuizKind.linearIdentify &&
        kind != FunctionQuizKind.interceptFromEquation;
  }

  List<String> _answerExtraSymbols(
    MathProblem problem,
    SkillLevelDefinition level,
  ) {
    final remainderMode = _usesRemainderInput(problem);
    if (problem.isFunctionQuiz) {
      return switch (problem.functionExtras?.kind) {
        FunctionQuizKind.lineInterceptSingle => const [':', '-'],
        FunctionQuizKind.linearFromIntercepts => const [',', ':', '/'],
        FunctionQuizKind.interceptFromEquation => const ['-'],
        _ => const <String>[],
      };
    }
    return [
      ...problem.symbols.where((s) => !remainderMode || s != 'R'),
      ...level.answerSymbols.where((s) => !remainderMode || s != 'R'),
      if (!remainderMode && problem.answer.toUpperCase().contains('R')) 'R',
    ];
  }

  String? _solutionHintText(MathProblem problem) {
    return solutionHintForProblem(
      problem: problem,
      levelId: _activeLevelId,
      problemIndex: _index,
    );
  }

  Widget? _permutationGapDiagram(MathProblem problem) {
    if (!levelUsesPermutationGapDiagram(_activeLevelId)) return null;
    final data = parsePermutationGapDiagram(problem.question);
    if (data == null) return null;
    return PermutationGapDiagram(data: data);
  }

  Widget? _buildChalkboardHeader(MathProblem problem) {
    return null;
  }

  Widget? _buildGraphTabChild(MathProblem problem) {
    if (!_functionQuizHasGraph(problem)) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _buildFunctionGrid(problem)),
      ],
    );
  }

  Widget _buildRightChalkboardPanel(
    BuildContext context,
    AppLocalizations l10n,
    SkillLevelDefinition level,
    MathProblem problem,
  ) {
    final remainderMode = _usesRemainderInput(problem);
    final interceptMode = _usesInterceptSequential(problem);
    final singleIntercept = _usesSingleInterceptSequential(problem);
    final showKeypadInterceptHint = interceptMode &&
        problem.functionExtras?.kind != FunctionQuizKind.interceptFromEquation;
    final linearEqMode = _usesLinearEquationSequential(problem);
    final a1dMode = _usesA1dSequential(problem) && !_answered;
    final sumEvenMode = _usesSumEvenSequential(problem) && !_answered;
    final xyPairMode = _usesXYPairSequential(problem) && !_answered;
    final header = _buildChalkboardHeader(problem);
    final graphChild = _buildGraphTabChild(problem);

    return _wrapPracticeArea(
      context,
      l10n,
      problem,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[
            header,
            SizedBox(height: quizSpacing(context, 6)),
          ],
          Expanded(
            child: QuizRightChalkboardPanel(
              problemIndex: _index,
              scratchPadKey: _scratchKey,
              value: _answer,
              onChanged: _onAnswerChanged,
              extraSymbols: _answerExtraSymbols(problem, level),
              inkSideSymbols: _inkSideSymbols(level, problem),
              graphChild: graphChild,
              initialTabIndex: graphChild != null ? 0 : 1,
              showRemainderHint: remainderMode,
              sequentialRemainder: remainderMode,
              remainderInput: remainderMode ? _remainderInput : null,
              onRemainderChanged: remainderMode ? _onRemainderChanged : null,
              showInterceptHint: showKeypadInterceptHint,
              sequentialIntercept: interceptMode,
              interceptInput: interceptMode ? _interceptInput : null,
              onInterceptChanged: interceptMode ? _onInterceptChanged : null,
              interceptSingleAskX: singleIntercept
                  ? problem.functionExtras!.askXIntercept
                  : null,
              sequentialLinearEquation: linearEqMode,
              linearEquationInput: linearEqMode ? _linearEquationInput : null,
              onLinearEquationChanged:
                  linearEqMode ? _onLinearEquationChanged : null,
              sequentialA1d: a1dMode,
              sequenceA1dInput: a1dMode ? _sequenceA1dInput : null,
              onSequenceA1dChanged: a1dMode ? _onSequenceA1dChanged : null,
              onSequenceA1dConfirm: a1dMode ? _onSequenceA1dConfirm : null,
              sequentialSumEven: sumEvenMode,
              sequenceSumEvenInput: sumEvenMode ? _sequenceSumEvenInput : null,
              onSequenceSumEvenChanged:
                  sumEvenMode ? _onSequenceSumEvenChanged : null,
              expectedSumEven: sumEvenMode ? _expectedSumEven(problem) : null,
              sequentialXYPair: xyPairMode,
              xyPairInput: xyPairMode ? _xyPairInput : null,
              onXYPairChanged: xyPairMode ? _onXYPairChanged : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftQuestion(
    MathProblem problem,
    SkillLevelDefinition level,
  ) {
    if (problem.isFunctionQuiz) {
      final kind = problem.functionExtras?.kind;
      if (kind == FunctionQuizKind.linearFromTwoPoints) {
        return FunctionGraphQuestionPanel(
          question: _buildProblemSection(
            problem: problem,
            level: level,
            compact: true,
          ),
          graph: _buildFunctionGrid(problem),
        );
      }
      if (kind == FunctionQuizKind.linearIdentify) {
        return _buildProblemSection(problem: problem, level: level);
      }
      if (kind == FunctionQuizKind.slopeRank) {
        final extras = problem.functionExtras!;
        return SlopeRankQuestionPanel(
          stem: slopeRankQuestionStem(problem.question),
          graphLines: extras.graphLines,
          enabled: !_answered && !_submitting,
          selected: int.tryParse(_answer),
          rawAnswer: _answer,
          answered: _answered,
          isCorrect: _isCorrect,
          expectedIndex: _answered ? int.tryParse(problem.answer) : null,
          onSelected: _onMultipleChoiceSelected,
        );
      }
      if (kind == FunctionQuizKind.interceptFromEquation) {
        return _buildProblemSection(problem: problem, level: level);
      }
      if (kind == FunctionQuizKind.slopeFromIntercepts) {
        return FunctionGraphQuestionPanel(
          question: _buildProblemSection(
            problem: problem,
            level: level,
            compact: true,
          ),
          graph: _buildFunctionGrid(problem),
        );
      }
      if (kind == FunctionQuizKind.lineInterceptSingle) {
        return FunctionGraphQuestionPanel(
          question: _buildProblemSection(
            problem: problem,
            level: level,
            compact: true,
          ),
          graph: _buildFunctionGrid(problem),
        );
      }
      if (kind == FunctionQuizKind.slopeFromGraph ||
          kind == FunctionQuizKind.slopeProportional) {
        return FunctionGraphQuestionPanel(
          question: _buildProblemSection(
            problem: problem,
            level: level,
            compact: true,
          ),
          graph: _buildFunctionGrid(problem),
        );
      }
      return QuizQuestionText(text: problem.question);
    }

    return _buildProblemSection(problem: problem, level: level);
  }

  Widget _buildQuizBody(
    BuildContext context,
    AppLocalizations l10n,
    SkillLevelDefinition level,
    MathProblem problem,
  ) {
    final reviewingPlot = _plotPointReviewing &&
        problem.functionExtras?.kind == FunctionQuizKind.plotPoint;
    final reviewingRegion = _regionReviewing &&
        problem.functionExtras?.kind == FunctionQuizKind.planeRegion;
    final showExplanation =
        _answered && !reviewingPlot && !reviewingRegion;

    final hintText = _solutionHintText(problem);
    final gapDiagram = _permutationGapDiagram(problem);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: QuizLeftPane(
            header: _buildProgressHeader(l10n),
            question: _buildLeftQuestion(problem, level),
            showCorrectCircle: _showProblemCorrectCircle(level, problem),
            hintButton: hintText != null
                ? SolutionHintButton(
                    onPressed: () =>
                        setState(() => _showSolutionHintPopup = true),
                  )
                : null,
            hintPopup: _showSolutionHintPopup && hintText != null
                ? SolutionHintPopup(
                    text: hintText,
                    diagram: gapDiagram,
                    onDismiss: () =>
                        setState(() => _showSolutionHintPopup = false),
                  )
                : null,
            submitButton: _showsPracticeSubmitArea(problem)
                ? StarBurstButton(
                    scale: ButtonScale.medium,
                    onPressed: () =>
                        _submitAnswer(autoAdvanceOnCorrect: true),
                    child: Text(l10n.submitAnswer),
                  )
                : null,
            footer: _answered
                ? _FeedbackPanel(
                    l10n: l10n,
                    isCorrect: _isCorrect,
                    onNext: _nextProblem,
                    isLast: _index + 1 >= _problems.length,
                  )
                : null,
          ),
        ),
        SizedBox(width: quizPaneGap(context)),
        Expanded(
          child: showExplanation
              ? _ExplanationPanel(
                  levelId: _activeLevelId,
                  explanation: problem.explanation,
                  question: problem.question,
                )
              : _buildRightChalkboardPanel(context, l10n, level, problem),
        ),
      ],
    );
  }

  Widget _buildFunctionGrid(MathProblem problem) {
    final extras = problem.functionExtras!;
    final reviewingPlot = _plotPointReviewing &&
        extras.kind == FunctionQuizKind.plotPoint;
    final reviewingRegion = _regionReviewing &&
        extras.kind == FunctionQuizKind.planeRegion;
    final expectedPoint = reviewingPlot && !_isCorrect
        ? (gridPointFromAnswer(problem.answer) ?? extras.targetPoint)
        : null;
    final expectedRegion = reviewingRegion && !_isCorrect
        ? (planeRegionFromAnswer(problem.answer) ?? extras.region)
        : null;
    final twoPointGraph = extras.kind == FunctionQuizKind.linearFromTwoPoints;
    final hideSlopeLine = twoPointGraph ||
        extras.kind == FunctionQuizKind.slopeFromIntercepts;
    final mode = switch (extras.kind) {
      FunctionQuizKind.planeRegion => CoordinateGridMode.regionSelect,
      FunctionQuizKind.plotPoint => CoordinateGridMode.plotPoint,
      FunctionQuizKind.slopeProportional ||
      FunctionQuizKind.slopeRank ||
      FunctionQuizKind.slopeFromGraph ||
      FunctionQuizKind.slopeFromIntercepts ||
      FunctionQuizKind.linearFromIntercepts ||
      FunctionQuizKind.lineInterceptSingle ||
      FunctionQuizKind.linearFromTwoPoints =>
        CoordinateGridMode.slopeGraph,
      FunctionQuizKind.linearIdentify ||
      FunctionQuizKind.interceptFromEquation =>
        CoordinateGridMode.slopeGraph,
    };
    final hintPoints = [
      if (extras.graphPoint1 != null) extras.graphPoint1!,
      if (extras.graphPoint2 != null) extras.graphPoint2!,
      if (extras.graphPoint1 == null && extras.hintPoint1 != null)
        extras.hintPoint1!,
      if (extras.graphPoint2 == null && extras.hintPoint2 != null)
        extras.hintPoint2!,
    ];

    final gridMax = extras.kind == FunctionQuizKind.plotPoint
        ? kFunctionPlotGridMax
        : kFunctionGridMax;

    return CoordinateGrid(
      mode: mode,
      minCoord: -gridMax,
      maxCoord: gridMax,
      enabled: !_answered && !_plotPointReviewing && !_regionReviewing,
      userPoint: _functionUserPoint,
      correctPoint: expectedPoint,
      hintPoints: hintPoints,
      slopeNumerator: !hideSlopeLine && extras.graphLines.isEmpty
          ? extras.slopeNumerator
          : null,
      slopeDenominator: !hideSlopeLine && extras.graphLines.isEmpty
          ? extras.slopeDenominator
          : null,
      yIntercept:
          !twoPointGraph && extras.graphLines.isEmpty ? extras.yIntercept : null,
      graphLines: extras.graphLines,
      latticePoints: extras.latticePoints,
      showLatticeDots: extras.showLatticeDots,
      showDeltaHints: extras.showDeltaHints,
      showPointCoordinates: extras.showPointCoordinates,
      xIntercept: extras.xIntercept,
      feedbackRegion: _functionSelectedRegion,
      answerRegion: expectedRegion,
      feedbackCorrect: reviewingPlot || reviewingRegion
          ? _isCorrect
          : (_answered ? _isCorrect : null),
      workOverlayText: null,
      workOverlayRegion: extras.workOverlayRegion,
      onRegionSelected: _onFunctionRegionSelected,
      onPointPlotted: _onFunctionPointPlotted,
    );
  }

  bool _showsPracticeSubmitArea(MathProblem problem) {
    if (_answered || !_needsChalkboardSubmit(problem)) return false;
    return true;
  }

  Widget _wrapPracticeArea(
    BuildContext context,
    AppLocalizations l10n,
    MathProblem problem, {
    required Widget child,
  }) {
    return child;
  }

  bool _needsChalkboardSubmit(MathProblem problem) {
    if (_answered) return false;
    if (_multipleChoiceCount(problem) != null) return false;
    final kind = problem.functionExtras?.kind;
    if (kind == FunctionQuizKind.slopeRank) return false;
    if (kind == null) return true;
    return kind == FunctionQuizKind.slopeFromGraph ||
        kind == FunctionQuizKind.slopeProportional ||
        kind == FunctionQuizKind.slopeFromIntercepts ||
        kind == FunctionQuizKind.linearFromIntercepts ||
        kind == FunctionQuizKind.lineInterceptSingle ||
        kind == FunctionQuizKind.linearIdentify ||
        kind == FunctionQuizKind.interceptFromEquation;
  }

  List<String> _inkSideSymbols(
    SkillLevelDefinition level,
    MathProblem problem,
  ) {
    if (level.gradeBand != GradeBand.middle) return const [];
    if (!problem.question.contains('√') && !problem.answer.contains('√')) {
      return const [];
    }
    return const ['√'];
  }

  Widget _buildProgressHeader(AppLocalizations l10n) {
    final correctCount = _attempts.where((a) => a.isCorrect).length;
    final wrongCount = _attempts.length - correctCount;

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuizProgressStat(
                  label: l10n.quizTotal,
                  value: '${_problems.length}',
                  color: Colors.white70,
                ),
                SizedBox(width: scaledSpacing(context, 12)),
                _QuizProgressStat(
                  label: l10n.correctCount,
                  value: '$correctCount',
                  color: Colors.lightGreenAccent,
                ),
                SizedBox(width: scaledSpacing(context, 12)),
                _QuizProgressStat(
                  label: l10n.wrongCount,
                  value: '$wrongCount',
                  color: Colors.redAccent,
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: scaledSpacing(context, 8)),
        Icon(
          Icons.timer_outlined,
          color: Colors.white54,
          size: scaled(context, 16),
        ),
        SizedBox(width: scaledSpacing(context, 4)),
        Text(
          '${_elapsedDisplay}s',
          style: TextStyle(
            color: Colors.white,
            fontSize: scaledFont(context, 13),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.white70)),
      );
    }

    if (widget.isWrongPoolMode && _problems.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            l10n.mathWrongPoolEmpty,
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    if (_currentLevel == null) {
      return Scaffold(
        body: Center(child: Text(l10n.levelNotFound)),
      );
    }

    if (_problems.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            l10n.levelNotFound,
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    if (_index >= _problems.length) {
      return Scaffold(
        body: Center(
          child: Text(
            l10n.levelNotFound,
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    final level = _currentLevel!;
    final problem = _current;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            widget.isWrongPoolMode
                ? l10n.mathWrongPoolTitle
                : level.titleForLocale(
                    Localizations.localeOf(context).languageCode,
                  ),
          ),
          leading: StarBurstButton(
            scale: ButtonScale.small,
            onPressed: () => context.pop(),
            padding: const EdgeInsets.all(8),
            borderRadius: 10,
            child: const Icon(Icons.close, size: 18),
          ),
        ),
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: quizFramePadding(context),
                child: ChalkboardFrame(
                  child: QuizChalkboardShell(
                    child: _buildQuizBody(context, l10n, level, problem),
                  ),
                ),
              ),
            ),
            if (_showCountdown &&
                !widget.isRetryMode &&
                !widget.isWrongPoolMode)
              CountdownOverlay(onFinished: _onCountdownFinished),
          ],
        ),
      ),
    );
  }
}

class _QuizProgressStat extends StatelessWidget {
  const _QuizProgressStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color.withValues(alpha: 0.85),
            fontSize: scaledFont(context, 11),
          ),
        ),
        SizedBox(width: scaledSpacing(context, 4)),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: scaledFont(context, 12),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ExplanationPanel extends StatelessWidget {
  const _ExplanationPanel({
    required this.levelId,
    required this.explanation,
    this.question = '',
  });

  final String levelId;
  final String explanation;
  final String question;

  @override
  Widget build(BuildContext context) {
    if (levelId.startsWith('mul_')) {
      final factors = parseMultiplicationFactors(explanation);
      if (factors != null) {
        return MultiplicationExplanationAnimation(
          factor: factors.$1,
          multiplier: factors.$2,
        );
      }
    }

    final gapData = levelUsesPermutationGapDiagram(levelId)
        ? parsePermutationGapDiagram(question)
        : null;

    if (gapData != null || explanation.contains('\n')) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(scaledSpacing(context, 12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (gapData != null) PermutationGapDiagram(data: gapData),
            Text(
              explanation,
              style: TextStyle(
                color: Colors.white,
                fontSize: scaledFont(context, 13),
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Center(
        child: MathExpressionDisplay(
          expression: explanation,
          style: TextStyle(
            color: Colors.white,
            fontSize: scaledFont(context, 15),
          ),
        ),
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.l10n,
    required this.isCorrect,
    required this.onNext,
    required this.isLast,
  });

  final AppLocalizations l10n;
  final bool isCorrect;
  final VoidCallback onNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            isCorrect ? l10n.correct : l10n.incorrect,
            style: TextStyle(
              color: isCorrect ? Colors.lightGreenAccent : Colors.redAccent,
              fontSize: responsiveScaled(context, phone: 18, tablet: 22),
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        StarBurstButton(
          scale: ButtonScale.medium,
          onPressed: onNext,
          child: Text(isLast ? l10n.viewResults : l10n.nextProblem),
        ),
      ],
    );
  }
}
