import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/advanced_academy_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_limit_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_normal_estimation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_rational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_trig_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_sequence_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_matrix_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_complex_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/probability_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/domain/synthetic_division_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_drill.dart';
import 'package:morpheusmath/features/math_training/data/correspondence_drill.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_drill.dart';
import 'package:morpheusmath/features/math_training/domain/constant_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/correspondence_practice.dart';
import 'package:morpheusmath/features/math_training/domain/identity_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/composite_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/inverse_function_practice.dart';
import 'package:morpheusmath/features/math_training/advanced/function/advanced_function_units.dart';
import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/domain/review_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_practice.dart';
import 'package:morpheusmath/features/math_training/domain/integral_practice.dart';
import 'package:morpheusmath/features/math_training/domain/one_to_one_practice.dart';
import 'package:morpheusmath/features/math_training/domain/partial_fraction_practice.dart';
import 'package:morpheusmath/features/math_training/domain/rational_arithmetic_practice.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_chat_view.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/popup_figure_button.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_progress.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/partial_fraction_type_sheet.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/rational_arithmetic_type_sheet.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quadratic_problem_type_dialog.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_diagrams.dart';
import 'package:morpheusmath/features/math_training/domain/explanation_display_mode.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/permutation_gap_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';
import 'package:morpheusmath/features/math_training/domain/linear_problem_types.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_chalkboard_shell.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_left_pane.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_question_text.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/slope_rank_question_panel.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_right_chalkboard_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_input_panel.dart'
    show AnswerInputMode;
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_grid.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_graph_question_panel.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_detail_tabs.dart';
import 'package:morpheusmath/features/math_training/data/calculus_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_geometry_lab.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_scroll_more_hint.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_stat_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_inequality_number_line.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_related_level_chips.dart';
import 'package:morpheusmath/features/math_training/domain/proposition_related_levels.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_division_touch_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/right_triangle_touch_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/triangle_touch_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/countdown_overlay.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/inline_question_display.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/inequality_region_choice_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/intermediate_helper_inputs.dart';
import 'package:morpheusmath/features/math_training/domain/counting_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/alternative_routes_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/path_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sum_counting_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/product_counting_table.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/tree_counting_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/probability_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/ordered_selection_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/neighbor_permutation_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/multiplication_explanation_animation.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/scratch_pad.dart';
import 'widgets/answer_confirm_button.dart';
import 'widgets/fraction_shading_widget.dart';
import 'widgets/percent_grid_widget.dart';
import 'widgets/variable_substitution_widget.dart';
import 'widgets/carrying_visualizer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/linear_equation_input.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sequence_a1d_input.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/synthetic_division_input.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sequence_sum_even_input.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/xy_pair_input.dart';
import 'package:morpheusmath/features/math_training/domain/abs_inequality_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/abs_inequality_diagram_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/permutation_gap_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/solution_hint_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/solution_hint_popup.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/features/math_training/data/integral_word_manuscripts.dart';
import 'package:morpheusmath/features/math_training/presentation/integral_word_export.dart';

/// 진단·입학시험에서 한 문항을 풀거나 나갈 때 진행을 알린다.
class DiagnosticQuizProgress {
  const DiagnosticQuizProgress({
    required this.nextIndex,
    required this.attempts,
    required this.finished,
  });

  final int nextIndex;
  final List<ProblemAttempt> attempts;
  final bool finished;
}

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.levelId,
    required this.problemCount,
    this.retryProblems,
    this.isRetryMode = false,
    this.isWrongPoolMode = false,
    this.isDiagnosticMode = false,
    this.diagnosticSpeedCount = 0,
    this.diagnosticLevelIds,
    this.initialIndex = 0,
    this.initialAttempts,
    this.onDiagnosticProgress,
    this.diagnosticTitle,
    this.saveProgressOnLeave = false,
    this.timeLimit,
  });

  final String levelId;
  final int problemCount;
  final List<MathProblem>? retryProblems;
  final bool isRetryMode;
  final bool isWrongPoolMode;
  final bool isDiagnosticMode;
  final int diagnosticSpeedCount;
  final List<String>? diagnosticLevelIds;
  final int initialIndex;
  final List<ProblemAttempt>? initialAttempts;
  final ValueChanged<DiagnosticQuizProgress>? onDiagnosticProgress;
  final String? diagnosticTitle;
  final bool saveProgressOnLeave;
  final Duration? timeLimit;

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
  int _visualShaded = 0; // 분수 색칠 위젯 현재 값 (별도 제출 흐름)
  int _percentShaded = 0; // 백분율 100칸 그리드 현재 값
  // (과거 시작 시 별 배너용 플래그 - 이제 결과 화면에서 메시지 표시로 이동)
  String _substitutionResult = ''; // 변수 대입 위젯 결과 (최종 식 또는 계산값)
  final _remainderInput = RemainderAnswerInput();
  final _interceptInput = InterceptAnswerInput();
  final _linearEquationInput = LinearEquationAnswerInput();
  final _sequenceA1dInput = SequenceA1dAnswerInput();
  final _syntheticInput = SyntheticDivisionAnswerInput();
  final _sequenceSumEvenInput = SequenceSumEvenAnswerInput();
  final _xyPairInput = XYPairAnswerInput();
  AnswerInputMode _preferredInputMode =
      AnswerInputMode.ink; // default start with handwriting (필기입력)
  var _elapsedDisplay = '0.0';
  var _loading = true;
  Timer? _entranceLimitTimer;

  var _submitting = false;
  GridPoint? _functionUserPoint;
  PlaneRegion? _functionSelectedRegion;
  var _plotPointReviewing = false;
  var _regionReviewing = false;
  var _showSolutionHintPopup = false;

  /// a₁·d 미입력 등으로 정답확인 시 중앙 경고
  String? _centerWarningMessage;
  Timer? _centerWarningTimer;

  /// 필기 패드 세션 (a₁→d 칸 전환 시 증가 → 잉크 자동 지우기)
  var _inkSessionKey = 0;
  List<TextEditingController>? _intermediateControllers;

  // 무리수 대소 비교 4단계 이론 선행 표시 (사용자 요청)
  var _showingTheory = false;
  String _theoryLevelId = '';
  String? _problemTypeId;
  int? _roundCount;
  var _drillRound = false;
  final _theoryPageController = PageController();
  int _currentTheoryPage = 0;
  final Map<int, int> _theoryMcPicked = {};
  final Map<int, int> _theoryMcTab = {};
  final Map<int, TheoryMcPage> _theoryMcOverrides = {};

  /// 해설 표시: 모두 / 오답만 / 모두스킵 (앱바에서 순환)
  var _explanationMode = ExplanationDisplayMode.wrongOnly;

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
    _attempts = List<ProblemAttempt>.from(widget.initialAttempts ?? const []);
    if (widget.retryProblems != null) {
      _problems = widget.retryProblems!;
      final ids = widget.diagnosticLevelIds;
      _problemLevelIds = (ids != null && ids.length == _problems.length)
          ? List<String>.from(ids)
          : List.filled(_problems.length, widget.levelId);
      _index = widget.initialIndex.clamp(0, _problems.length);
      if (_index >= _problems.length && _problems.isNotEmpty) {
        _index = _problems.length - 1;
      }
      _loading = false;
      _armEntranceTimeLimit();
    } else {
      _problems = [];
      final lid = widget.levelId;
      final isTheoryLevel = _isTheoryLevelId(lid);
      if (isTheoryLevel) {
        _showingTheory = true;
        _theoryLevelId = lid;
        _currentTheoryPage = 0;
        _theoryMcPicked.clear();
        _theoryMcTab.clear();
        _theoryMcOverrides.clear();
        if (_theoryPageController.hasClients) {
          _theoryPageController.jumpToPage(0);
        }
        _loading = false;
      } else {
        _loadProblems();
      }
    }
    if (widget.isRetryMode ||
        widget.isWrongPoolMode ||
        widget.isDiagnosticMode) {
      _showCountdown = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_problems.isNotEmpty) {
          _setupIntermediateControllers(_current);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(backgroundMusicEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).startBackground());
      }
    });
  }

  Future<void> _loadProblems() async {
    if (widget.isWrongPoolMode) {
      final records = ref.read(mathWrongRepositoryProvider).loadAll();
      if (!mounted) return;
      setState(() {
        _problems = HighGeometryExplanation.applyWhereAppropriate(
          records.map((r) => r.problem).toList(),
        );
        _problemLevelIds = records.map((r) => r.levelId).toList();
        _loading = false;
      });
      if (digitalInkSupported) {
        unawaited(DigitalInkService.instance.ensureReady());
      }
      return;
    }

    final lid = widget.levelId;
    final isTheoryLevel = _isTheoryLevelId(lid);
    if (isTheoryLevel && _showingTheory) {
      setState(() {
        _loading = false;
      });
      return;
    }

    final count = _roundCount ?? widget.problemCount;
    final problems =
        _drillRound && widget.levelId == FunctionDefinitionPractice.levelId
        ? FunctionDefinitionDrill.round(
            count: count,
            typeId: _problemTypeId,
            random: math.Random(),
          )
        : _drillRound && widget.levelId == OneToOnePractice.levelId
        ? OneToOneDrill.round(
            count: count,
            typeId: _problemTypeId,
            random: math.Random(),
          )
        : _drillRound && widget.levelId == CorrespondencePractice.levelId
        ? CorrespondenceDrill.round(
            count: count,
            typeId: _problemTypeId,
            random: math.Random(),
          )
        : widget.levelId.startsWith('M-') || widget.levelId.startsWith('H-')
        ? await _generator.generateAsync(
            widget.levelId,
            count,
            typeId: _problemTypeId,
          )
        : _generator.generate(widget.levelId, count, typeId: _problemTypeId);
    if (!mounted) return;
    if (problems.isEmpty) {
      setState(() {
        _problems = const [];
        _problemLevelIds = const [];
        _loading = false;
        if (isTheoryLevel) _showingTheory = true;
      });
      return;
    }
    final shouldConsume =
        !widget.isWrongPoolMode &&
        !widget.isRetryMode &&
        !widget.isDiagnosticMode;
    setState(() {
      _problems = problems;
      _problemLevelIds = List.filled(problems.length, widget.levelId);
      _loading = false;
    });
    if (shouldConsume) {
      // 별 소모는 레슨 시작 시 1개 차감 (시스템).
      // A/S 등급 시 결과 후 회복. 사용자에게는 "결과 화면"에서 최종 소모 여부 메시지로 안내 (요청).
      ref.read(gamificationRepositoryProvider).loseStar();
      ref.invalidate(gamificationRepositoryProvider);
    }
    if (digitalInkSupported) {
      unawaited(DigitalInkService.instance.ensureReady());
    }
  }

  @override
  void dispose() {
    _entranceLimitTimer?.cancel();
    _timerTicker?.cancel();
    _centerWarningTimer?.cancel();
    _stopwatch.stop();
    _disposeIntermediateControllers();
    _theoryPageController.dispose();
    super.dispose();
  }

  void _showCenterWarning(String message) {
    _centerWarningTimer?.cancel();
    setState(() => _centerWarningMessage = message);
    _centerWarningTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      setState(() => _centerWarningMessage = null);
    });
  }

  void _disposeIntermediateControllers() {
    for (final c in _intermediateControllers ?? []) {
      c.removeListener(_onIntermediateChanged);
      c.dispose();
    }
    _intermediateControllers = null;
  }

  void _setupIntermediateControllers(MathProblem problem) {
    _disposeIntermediateControllers();
    if (!problem.hasIntermediateHelper) return;
    _intermediateControllers = problem.intermediateSteps.map((_) {
      final c = TextEditingController();
      c.addListener(_onIntermediateChanged);
      return c;
    }).toList();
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

  List<String> _multipleChoiceOptions(MathProblem problem, int count) {
    final options = <String>[];
    final optionPattern = RegExp(r'^\s*(\d+)\.\s*(.+)\s*$');
    for (final line in problem.question.split('\n')) {
      final match = optionPattern.firstMatch(line);
      if (match == null) continue;
      final number = int.tryParse(match.group(1)!);
      if (number == null || number < 1 || number > count) continue;
      options.add(match.group(2)!);
    }
    if (options.length == count) return options;
    return List.generate(count, (i) => '${i + 1}');
  }

  String _multipleChoiceStem(MathProblem problem) {
    final lines = <String>[];
    final optionPattern = RegExp(r'^\s*\d+\.\s+');
    final circledExpressionPattern = RegExp(r'^\s*[①②③④⑤⑥⑦⑧]\s+');
    final answerGuidePattern = RegExp(r'\s*\([^)]*(?:답|번호)[^)]*\)');
    for (final line in problem.question.split('\n')) {
      if (optionPattern.hasMatch(line) ||
          (_activeLevelId == 'H-FN-01' &&
              circledExpressionPattern.hasMatch(line))) {
        continue;
      }
      final cleaned = line.replaceAll(answerGuidePattern, '').trimRight();
      if (cleaned.trim().isEmpty && lines.isEmpty) continue;
      lines.add(cleaned);
    }
    return lines.join('\n').trim();
  }

  List<String> _rationalClassificationExamples(MathProblem problem) {
    if (_activeLevelId != 'H-FN-01') return const [];
    final pattern = RegExp(r'^\s*[①②③④⑤⑥⑦⑧]\s+(.+)$');
    final examples = <String>[];
    for (final line in problem.question.split('\n')) {
      final match = pattern.firstMatch(line);
      if (match != null) examples.add(match.group(1)!);
    }
    return examples;
  }

  Widget _buildRationalClassificationGrid(
    List<String> examples, {
    required double textScale,
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 10),
      decoration: BoxDecoration(
        color: const Color(0xFF102D3A).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF64D8CB).withValues(alpha: 0.55),
        ),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: examples.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: compact ? 6 : 8,
          crossAxisSpacing: compact ? 6 : 8,
          childAspectRatio: compact ? 2.45 : 3.4,
        ),
        itemBuilder: (context, index) => Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 7 : 10,
            vertical: compact ? 5 : 7,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white38),
          ),
          child: Row(
            children: [
              Text(
                '${const ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧'][index]}',
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, compact ? 13 : 15),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BoxAwareMathText(
                  text: examples[index],
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:
                        scaledFont(context, compact ? 12 : 14) * textScale,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _usesA1dSequential(MathProblem problem) =>
      needsA1dSequentialInput(_activeLevelId, problem.answer);

  bool _usesSyntheticSequential(MathProblem problem) =>
      needsSyntheticSequentialInput(_activeLevelId, problem.answer);

  bool _usesSumEvenSequential(MathProblem problem) =>
      needsSumEvenSequentialInput(_activeLevelId, problem.answer);

  bool _usesXYPairSequential(MathProblem problem) =>
      usesXYPairSequentialInput(problem, _activeLevelId);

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
    if (_usesSyntheticSequential(problem)) return _syntheticInput.combined;
    if (_usesSumEvenSequential(problem)) return _sequenceSumEvenInput.combined;
    if (_usesXYPairSequential(problem)) return _xyPairInput.combined;
    return _answer;
  }

  void _resetAnswerInput() {
    _answer = '';
    _visualShaded = 0;
    _percentShaded = 0;
    _substitutionResult = '';
    _remainderInput.clear();
    _interceptInput.clear();
    _linearEquationInput.clear();
    _sequenceA1dInput.clear();
    // a₁·d 이중 칸 (등비 SEQ-19·복소수 곱셈은 객관식)
    _sequenceA1dInput.second = SequencePairSecond.d;
    _syntheticInput.clear();
    if (_problems.isNotEmpty) {
      final p = _problems[_index];
      if (_usesSyntheticSequential(p)) {
        _syntheticInput.ensureConfiguredFromExpected(p.answer);
      }
    }
    _sequenceSumEvenInput.clear();
    _xyPairInput.clear();
    _inkSessionKey++;
  }

  void _onSyntheticChanged(SyntheticDivisionAnswerInput next) {
    if (_answered || _submitting) return;
    final prev = _syntheticInput.activeIndex;
    setState(() {
      _syntheticInput.slots = List<String>.from(next.slots);
      _syntheticInput.activeIndex = next.activeIndex;
      if (next.activeIndex != prev) _inkSessionKey++;
      _answer = next.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onSyntheticFieldSelected(int index) {
    if (_answered || _submitting) return;
    final prev = _syntheticInput.activeIndex;
    setState(() {
      _syntheticInput.selectIndex(index);
      _centerWarningMessage = null;
      if (index != prev) _inkSessionKey++;
    });
  }

  void _playAnswerSound(bool correct) {
    final effectsEnabled = ref.read(soundEffectsEnabledProvider);
    if (!effectsEnabled) return;
    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      unawaited(sound.playCorrect());
    } else {
      unawaited(sound.playWrong());
    }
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
    // MC 선택 즉시 제출: 정답이면 autoAdvance로 바로 다음 문제 이동 (confirm 버튼 누를 필요 없음).
    // 오답이면 answered=true로 피드백 표시 (다음 버튼으로 수동 이동).
    unawaited(_submitAnswer(autoAdvanceOnCorrect: true));
  }

  void _onSequenceA1dChanged(SequenceA1dAnswerInput next) {
    if (_answered || _submitting) return;
    final prevActive = _sequenceA1dInput.active;
    setState(() {
      _sequenceA1dInput
        ..a1 = next.a1
        ..d = next.d
        ..active = next.active;
      // 다음 칸으로 자동 이동하면 필기판 세션 갱신(이전 필기 지우기)
      if (next.active != prevActive) _inkSessionKey++;
      _answer = next.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onSequenceA1dFieldSelected(SequenceA1dField field) {
    if (_answered || _submitting) return;
    final prev = _sequenceA1dInput.active;
    setState(() {
      _sequenceA1dInput.selectField(field);
      _centerWarningMessage = null;
      // 다른 칸으로 넘어가면 필기 입력 자동 지우기
      if (field != prev) _inkSessionKey++;
    });
  }

  void _onSequenceA1dConfirm() {
    if (_answered || _submitting) return;
    final prev = _sequenceA1dInput.active;
    setState(() {
      _sequenceA1dInput.confirmEntry();
      if (_sequenceA1dInput.active != prev) _inkSessionKey++;
    });
  }

  void _onSequenceSumEvenChanged(SequenceSumEvenAnswerInput next) {
    if (_answered || _submitting) return;
    setState(() {
      _sequenceSumEvenInput
        ..ends = next.ends
        ..pairs = next.pairs
        ..sum = next.sum
        ..active = next.active;
      _answer = _sequenceSumEvenInput.combined;
    });
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onSequenceSumEvenFieldSelected(SequenceSumEvenField field) {
    if (_answered || _submitting) return;
    setState(() {
      _sequenceSumEvenInput.selectField(field);
      _centerWarningMessage = null;
    });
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

  // 사용자 요청: 필기/키패드 설정 유지 (다음 문제로 갈 때 기존 선택 유지, 기본은 필기)
  bool _isLinearGraphVisualKind(FunctionQuizKind? kind) =>
      kind == FunctionQuizKind.linearFromTwoPoints ||
      kind == FunctionQuizKind.linearFromIntercepts ||
      kind == FunctionQuizKind.slopeFromIntercepts ||
      kind == FunctionQuizKind.lineInterceptSingle ||
      kind == FunctionQuizKind.slopeFromGraph ||
      kind == FunctionQuizKind.slopeProportional ||
      kind == FunctionQuizKind.interceptFromEquation ||
      kind == FunctionQuizKind.twoLineQuadArea ||
      kind == FunctionQuizKind.twoLineTriArea ||
      kind == FunctionQuizKind.lineIntersection ||
      kind == FunctionQuizKind.interceptTriangleArea ||
      kind == FunctionQuizKind.areaToIntercept;

  /// 일차·이차 함수 시각 문항 (오른쪽 그래프 탭 우선 유지)
  bool _isFunctionGraphVisualKind(FunctionQuizKind? kind) =>
      _isLinearGraphVisualKind(kind) ||
      kind == FunctionQuizKind.slopeRank ||
      kind == FunctionQuizKind.quadraticACompare ||
      kind == FunctionQuizKind.quadraticGraphChoice;

  /// 객관식·OX·전용 보기: 필기/키패드 비활성 → 오른쪽은 참고 그래프·도형(있으면)+연습장만
  bool _hidesAnswerInputTabs(MathProblem problem) =>
      hidesAnswerInputTabs(problem);

  int _computeInitialRightTab(
    MathProblem problem,
    bool hasGraph, {
    required bool elementaryOperationMode,
  }) {
    // 객관식·OX: 탭 = [그래프?] + 연습장 (필기·키패드 없음)
    // - 그래프 있음 → 그래프 탭(0) 우선
    // - 그래프 없음 → 연습장만 있으므로 연습장(0) 우선
    if (_hidesAnswerInputTabs(problem)) {
      return 0;
    }
    // 초등은 그림이 없으면 풀이용 필기판, 그림이 있으면 그림을 먼저 연다.
    // 초등 탭 순서는 (그림) · 필기판 · 답 쓰기 · 키패드이다.
    if (elementaryOperationMode) return 0;
    if (problem.blackboardPages.isNotEmpty) {
      // 일반 레이아웃: (그래프) 필기 키패드 연습장 → 연습장 인덱스
      return hasGraph ? 3 : 2;
    }
    // 오른쪽에 그래프/도형이 있으면 그래프 탭을 최우선
    if (hasGraph) return 0;
    final inkTab = 0;
    final keypadTab = 1;
    return _preferredInputMode == AnswerInputMode.ink ? inkTab : keypadTab;
  }

  void _handleRightTabChange(int tabIndex) {
    // map current tab layout to preferred mode (only care about ink/keypad tabs)
    if (_problems.isEmpty) return;
    final problem = _problems[_index];
    // 객관식·OX는 필기/키패드 없음 → 선호 설정 갱신 안 함
    if (_hidesAnswerInputTabs(problem)) return;
    if (problem.blackboardPages.isNotEmpty)
      return; // don't override pref on scratch-forced
    final hasGraph = _buildGraphTabChild(problem) != null;
    final elementaryOperationMode =
        _currentLevel?.gradeBand == GradeBand.elementary;
    final kind = problem.functionExtras?.kind;
    final isFunctionGraphVisual = hasGraph && _isFunctionGraphVisualKind(kind);
    final inkTab = elementaryOperationMode
        ? (hasGraph ? 2 : 1)
        : (hasGraph ? 1 : 0);
    final keypadTab = elementaryOperationMode
        ? (hasGraph ? 3 : 2)
        : (hasGraph ? 2 : 1);
    if (isFunctionGraphVisual && tabIndex == 0) {
      // 그래프 탭 유지 (시각 문제)
    } else if (tabIndex == inkTab) {
      _preferredInputMode = AnswerInputMode.ink;
    } else if (tabIndex == keypadTab) {
      _preferredInputMode = AnswerInputMode.keypad;
    }
  }

  XYPairExpected? _expectedXYPair(MathProblem problem) {
    if (!_usesXYPairSequential(problem)) return null;
    return parseXYPairExpected(problem.answer);
  }

  ({String? a1, String? d})? _expectedA1dPair(MathProblem problem) {
    if (!_usesA1dSequential(problem)) return null;
    // 복소수 곱셈: re:·im:
    final reIm = parseReImPair(problem.answer);
    if (reIm != null) {
      return (a1: '${reIm.re}', d: '${reIm.im}');
    }
    final a1m = RegExp(r'a1:\s*(-?\d+)').firstMatch(problem.answer);
    final dm = RegExp(r'd:\s*(-?\d+)').firstMatch(problem.answer);
    final rm = RegExp(r'r:\s*(-?\d+)').firstMatch(problem.answer);
    if (a1m == null) return null;
    if (rm != null) return (a1: a1m.group(1), d: rm.group(1));
    if (dm == null) return null;
    return (a1: a1m.group(1), d: dm.group(1));
  }

  bool _answersEqual(MathProblem problem, String user) {
    if (isSequenceLevel(_activeLevelId)) {
      return sequenceAnswersEqual(problem.answer, user);
    }
    if (isReImExpectedAnswer(problem.answer) || isReImExpectedAnswer(user)) {
      return reImAnswersEqual(problem.answer, user);
    }
    if (parseSyntheticExpected(problem.answer) != null ||
        parseSyntheticExpected(user) != null) {
      return syntheticAnswersEqual(problem.answer, user);
    }
    if (_usesXYPairSequential(problem) ||
        parseXYPairExpected(problem.answer) != null) {
      return xyPairAnswersEqual(problem.answer, user);
    }
    final extras = problem.functionExtras;
    if (extras != null) {
      return functionAnswersEqual(problem.answer, user, extras.kind);
    }
    if (problem.isOxQuiz) {
      return problem.answer.trim() == user.trim();
    }
    return numericAnswersEqual(
      problem.answer,
      user,
      answerPrefix: problem.answerPrefix ?? _currentLevel?.answerPrefix,
      format: _currentLevel?.gradeBand == GradeBand.elementary
          ? numericAnswerFormatFromQuestion(problem.question)
          : null,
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
    if (widget.isRetryMode || widget.isDiagnosticMode || correct) return;
    await ref
        .read(mathWrongRepositoryProvider)
        .addWrong(levelId: _activeLevelId, problem: problem);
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
    final correct = functionAnswersEqual(
      problem.answer,
      answerCode,
      extras!.kind,
    );

    setState(() {
      _functionSelectedRegion = region;
      _answer = answerCode;
      _isCorrect = correct;
      _regionReviewing = true;
    });

    if (correct) {
      await ref.read(hapticServiceProvider).correct();
    } else {
      await ref.read(hapticServiceProvider).wrong();
    }
    _playAnswerSound(correct);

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
    _notifyDiagnosticProgress(finished: _index + 1 >= _problems.length);

    if (widget.isDiagnosticMode) {
      setState(() {
        _answered = true;
        _regionReviewing = false;
      });
    } else if (correct) {
      if (_index + 1 >= _problems.length) {
        setState(() => _regionReviewing = false);
        await _finishSession();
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
    } else {
      // 오답: 해설을 보여주고 사용자가 "다음 문제" 버튼을 눌러 넘어가야 함
      setState(() {
        _answered = true;
        _isCorrect = false;
        _regionReviewing = false;
      });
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
    final correct = functionAnswersEqual(
      problem.answer,
      answerCode,
      extras!.kind,
    );

    setState(() {
      _functionUserPoint = point;
      _answer = answerCode;
      _isCorrect = correct;
      _plotPointReviewing = true;
    });

    if (correct) {
      await ref.read(hapticServiceProvider).correct();
    } else {
      await ref.read(hapticServiceProvider).wrong();
    }
    _playAnswerSound(correct);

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
    _notifyDiagnosticProgress(finished: _index + 1 >= _problems.length);

    if (widget.isDiagnosticMode) {
      setState(() {
        _answered = true;
        _plotPointReviewing = false;
      });
    } else if (correct) {
      if (_index + 1 >= _problems.length) {
        setState(() => _plotPointReviewing = false);
        await _finishSession();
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
    } else {
      // 오답: 해설을 보여주고 사용자가 "다음 문제" 버튼을 눌러 넘어가야 함
      // (좌표 찍기 유형에서 나타나던 자동 진행 버그 수정)
      setState(() {
        _answered = true;
        _isCorrect = false;
        _plotPointReviewing = false;
      });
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
    if (_multipleChoiceCount(problem) != null)
      return; // MC는 _onMultipleChoiceSelected에서 즉시 submit 처리 (정답 auto-advance)
    if (problem.isOxQuiz)
      return; // OX는 _buildOxButtons에서 즉시 submit (정답 선택 시 confirm이 사라져 이중 제출·정체 방지)
    if (_usesA1dSequential(problem) && !_sequenceA1dInput.isComplete) return;
    if (_usesSyntheticSequential(problem) && !_syntheticInput.isComplete) {
      return;
    }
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

    // Check if the current input is already correct (for helper: steps complete & correct;
    // for others: the effective answer matches expected). If so, auto-submit + advance immediately
    // without requiring the confirm button press.
    bool isCorrectNow() {
      if (problem.hasIntermediateHelper) {
        final cs = _intermediateControllers;
        return cs != null &&
            validateIntermediateAnswers(
              steps: problem.intermediateSteps,
              controllers: cs,
            );
      }
      final trimmed = _effectiveAnswer.trim();
      if (trimmed.isEmpty) return false;
      return _answersEqual(problem, trimmed);
    }

    if (!isCorrectNow()) return;

    // Immediate auto-advance on correct (no extra delay for "바로 다음 문제")
    await _submitAnswer(autoAdvanceOnCorrect: true);
  }

  void _onIntermediateChanged() {
    if (_answered || _submitting || _currentLevel == null) return;
    // Delegate to the unified auto logic: if steps now make it correct, _try will auto-submit+advance immediately.
    unawaited(_tryAutoSubmitCorrect());
  }

  void _onIntermediateChoiceSelected(int stepIndex, String value) {
    if (_answered || _submitting) return;
    final controllers = _intermediateControllers;
    if (controllers == null ||
        stepIndex < 0 ||
        stepIndex >= controllers.length) {
      return;
    }
    // 앞 단계의 답을 바꾸면 뒤 단계는 새 중간값을 기준으로 다시 고르게 한다.
    for (var i = stepIndex + 1; i < controllers.length; i++) {
      controllers[i].clear();
    }
    controllers[stepIndex].text = value;
    setState(() {});
    unawaited(_tryAutoSubmitCorrect());
  }

  void _submitVisualAnswer() {
    if (_answered || _submitting || _currentLevel == null) return;
    final problem = _current;
    final vis = problem.fractionShading;
    if (vis == null) return;

    final userAns = '$_visualShaded/${vis.denominator}';
    setState(() {
      _answer = userAns;
      _submitting = true;
    });

    // 별도 제출 흐름: 자동 진행 없이 명시적 확인만 (사용자 요청)
    _submitAnswer(autoAdvanceOnCorrect: false);
  }

  void _submitPercentAnswer() {
    if (_answered || _submitting || _currentLevel == null) return;

    final userAns = '$_percentShaded';
    setState(() {
      _answer = userAns;
      _submitting = true;
    });
    _submitAnswer(autoAdvanceOnCorrect: false);
  }

  void _submitSubstitutionAnswer() {
    if (_answered || _submitting || _currentLevel == null) return;

    // substitutionResult가 있으면 그것을, 없으면 _answer 사용
    final userAns = _substitutionResult.isNotEmpty
        ? _substitutionResult
        : _answer;
    setState(() {
      _answer = userAns;
      _submitting = true;
    });
    _submitAnswer(autoAdvanceOnCorrect: false);
  }

  Future<void> _submitAnswer({bool autoAdvanceOnCorrect = false}) async {
    if (_answered || _currentLevel == null || _submitting) return;

    final problem = _current;
    // a₁·d 미입력 시 오답 처리하지 않고 안내 (칸 탭으로 선택)
    if (_usesA1dSequential(problem) && !_sequenceA1dInput.isComplete) {
      final msg =
          _sequenceA1dInput.incompleteWarningMessage ?? 'a₁과 d를 모두 입력해 주세요.';
      _showCenterWarning(msg);
      return;
    }
    if (_usesSyntheticSequential(problem) && !_syntheticInput.isComplete) {
      final msg =
          _syntheticInput.incompleteWarningMessage ?? '조립 과정의 칸을 모두 입력해 주세요.';
      _showCenterWarning(msg);
      return;
    }
    // 등차수열의합1 — 세 칸 미입력 시 안내 (오답 처리하지 않음)
    if (_usesSumEvenSequential(problem) && !_sequenceSumEvenInput.isComplete) {
      final msg =
          _sequenceSumEvenInput.incompleteWarningMessage ??
          '처음+마지막, 같은 합의 개수, 수열의 합을 모두 입력해 주세요.';
      _showCenterWarning(msg);
      return;
    }

    _submitting = true;
    try {
      var correct = _answersEqual(problem, _effectiveAnswer.trim());

      if (problem.hasIntermediateHelper) {
        final controllers = _intermediateControllers;
        final stepsOk =
            controllers != null &&
            validateIntermediateAnswers(
              steps: problem.intermediateSteps,
              controllers: controllers,
            );
        if (stepsOk) {
          correct = true;
          // 도우미의 마지막 칸이 실제 최종값이다. 이전 문제의 값이 남아 있어도
          // 기록·정답 표시가 어긋나지 않도록 항상 마지막 중간값과 동기화한다.
          if (problem.intermediateSteps.isNotEmpty) {
            final last = problem.intermediateSteps.last.expectedAnswer;
            _answer = last;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() {});
            });
          }
        } else {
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

      if (correct) {
        await ref.read(hapticServiceProvider).correct();
      } else {
        await ref.read(hapticServiceProvider).wrong();

        // 별 소모는 이제 "레슨 시작 시 1개" 로 변경.
        // 틀려도 별이 줄어들지 않음 (사용자 요청). A/S 등급 시 시작 시 소모분 회복.
      }
      _playAnswerSound(correct);

      await _handleWrongPoolSideEffects(problem, correct);

      if (!mounted) return;

      _attempts.add(attempt);
      _notifyDiagnosticProgress(finished: _index + 1 >= _problems.length);
      _scratchKey.currentState?.clear();

      // For ALL correct answers (MC, input, auto, manual): set answered+isCorrect so the green circle (동그라미) shows,
      // give user time to see the success indicator, then auto-move to next problem.
      // This ensures consistent "correct => show circle mark => next" for every problem.
      setState(() {
        _answered = true;
        _isCorrect = correct;
      });

      if (correct) {
        // 동그라미 확인용 짧은 대기. 「해설·모두」면 자동 넘김 없이 해설 유지.
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;

        final shouldAutoAdvance =
            !widget.isDiagnosticMode &&
            (autoAdvanceOnCorrect &&
                _explanationMode != ExplanationDisplayMode.all);
        if (shouldAutoAdvance) {
          if (_index + 1 >= _problems.length) {
            setState(() {});
            await _finishSession();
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
        }
        // shouldAutoAdvance 가 아니면 다음 문제 버튼으로 진행.
        return;
      }

      // For wrong: stay with answered=true, isCorrect=false for feedback (no circle, shows wrong state).
    } finally {
      _submitting = false;
    }
  }

  void _nextProblem() {
    if (_index + 1 >= _problems.length) {
      unawaited(_finishSession());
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

  bool get _isDiagnosticSpeedItem =>
      widget.isDiagnosticMode && _index < widget.diagnosticSpeedCount;

  void _notifyDiagnosticProgress({required bool finished, int? nextIndex}) {
    final cb = widget.onDiagnosticProgress;
    if (!widget.isDiagnosticMode || cb == null) return;
    cb(
      DiagnosticQuizProgress(
        nextIndex:
            nextIndex ??
            (finished
                ? _problems.length
                : (_index + 1).clamp(0, _problems.length)),
        attempts: List<ProblemAttempt>.from(_attempts),
        finished: finished,
      ),
    );
  }

  void _armEntranceTimeLimit() {
    final limit = widget.timeLimit;
    _entranceLimitTimer?.cancel();
    if (limit == null) return;
    _entranceLimitTimer = Timer(limit, _onEntranceTimeUp);
  }

  void _onEntranceTimeUp() {
    if (!mounted || !widget.isDiagnosticMode) return;
    final answered = {for (final a in _attempts) a.problemIndex};
    for (var i = 0; i < _problems.length; i++) {
      if (answered.contains(i)) continue;
      _attempts.add(
        ProblemAttempt(
          problemIndex: i,
          problem: _problems[i],
          userAnswer: '',
          isCorrect: false,
          elapsedMs: 0,
        ),
      );
    }
    unawaited(_finishSession());
  }

  Future<void> _confirmLeaveDiagnostic() async {
    final save = widget.saveProgressOnLeave;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF4FBFF),
        title: Text(
          save ? '지금은 여기까지 저장할까요?' : '나가면 진단이 저장되지 않아요',
          style: const TextStyle(
            color: Color(0xFF12345B),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          save ? '다시 들어오면 이어서 풀 수 있어요.' : '지금까지 푼 내용은 저장되지 않아요. 별도 돌려주지 않아요.',
          style: const TextStyle(color: Color(0xFF294966), height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('계속 풀기'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(save ? '저장하고 나가기' : '나가기'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      if (save) {
        _notifyDiagnosticProgress(finished: false, nextIndex: _index);
      }
      context.pop();
    }
  }

  void _skipDiagnosticUnknown() {
    if (!widget.isDiagnosticMode || _answered || _submitting) return;
    _stopwatch.stop();
    _timerTicker?.cancel();
    _attempts.add(
      ProblemAttempt(
        problemIndex: _index,
        problem: _current,
        userAnswer: '',
        isCorrect: false,
        elapsedMs: 0,
      ),
    );
    _notifyDiagnosticProgress(finished: _index + 1 >= _problems.length);
    setState(() {
      _answer = '';
      _answered = true;
      _isCorrect = false;
    });
  }

  Future<void> _finishSession() async {
    if (widget.isDiagnosticMode) {
      _notifyDiagnosticProgress(finished: true, nextIndex: _problems.length);
      if (context.canPop()) {
        context.pop(_attempts);
      }
      return;
    }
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
    final perfectAccuracy =
        result.totalCount > 0 && result.correctCount == result.totalCount;
    var recordLevelScore = true;
    if (widget.levelId == 'H-FN-02' || widget.levelId == 'H-FN-48') {
      // 부분 유형 연습은 다음 길이 해금 기록에 반영하지 않는다.
      // 전체 통합 테스트만 A/S일 때 다음 길이로 진행할 수 있다.
      recordLevelScore =
          _problemTypeId == null &&
          (perfectAccuracy ||
              result.grade == MathGrade.s ||
              result.grade == MathGrade.a);
    }
    if (widget.levelId.startsWith('H-PROP-') || widget.levelId == 'H-EQ-05') {
      // 부분 유형 연습은 다음 길이 해금 기록에 반영하지 않는다.
      // 전체 유형으로 A/S일 때만 다음으로 진행할 수 있다.
      recordLevelScore =
          _problemTypeId == null &&
          (perfectAccuracy ||
              result.grade == MathGrade.s ||
              result.grade == MathGrade.a);
    }
    if (_usesFunctionTypeSheet(widget.levelId)) {
      final store = ref.read(functionDefinitionProgressProvider);
      final next = store.merge(widget.levelId, _typeTallies());
      await store.save(widget.levelId, next);
      recordLevelScore = DerivativePractice.handlesLevel(widget.levelId)
          ? DerivativePractice.recordsLevelUnlock(
              typeId: _problemTypeId,
              questionCount: _attempts.length,
              grade: result.grade,
              perfectAccuracy: perfectAccuracy,
            )
          : IntegralPractice.handlesLevel(widget.levelId)
          ? IntegralPractice.recordsLevelUnlock(
              typeId: _problemTypeId,
              questionCount: _attempts.length,
              grade: result.grade,
              perfectAccuracy: perfectAccuracy,
            )
          : FunctionDefinitionPractice.recordsLevelUnlock(
              typeId: _problemTypeId,
              questionCount: _attempts.length,
              grade: result.grade,
              perfectAccuracy: perfectAccuracy,
            );
    }
    if (recordLevelScore) {
      await ref
          .read(trainingScoreRepositoryProvider)
          .recordIfBest(
            result.levelId,
            result.totalScore,
            grade: result.grade,
            avgMsPerQuestion: result.averageMsPerQuestion,
          );
    }
    if (!mounted) return;
    ref.read(skillTreeRefreshProvider.notifier).refresh();

    // Gamification: award XP, gems, update streak (stars handled separately via start-cost + A/S recover)
    final gamification = ref.read(gamificationRepositoryProvider);
    gamification.awardLessonCompletion(
      accuracyScore: result.accuracyScore,
      timeScore: result.timeScore,
      grade: result.grade,
    );

    // 별 소모: 시작 시 1개 차감 + A/S 등급 시 결과 후 gainStar로 회복 (net 0).
    // 사용자에게는 결과 화면에서 "등급에 따른 소모 여부" 메시지로 명확히 안내 (요청 반영).
    if (!widget.isWrongPoolMode && !widget.isRetryMode) {
      if (mathGradeRefundsStar(result.grade)) {
        gamification.gainStar();
        ref.invalidate(gamificationRepositoryProvider);
      }
    }

    // 로그인 상태면 진도·별 요약 클라우드 업로드
    ref.read(cloudSyncServiceProvider).schedulePush();

    unawaited(
      ref
          .read(assignmentRepositoryProvider)
          .checkOpenAssignmentsAndNotify(
            stageId: result.levelId,
            subject: 'math',
            score: result.totalScore,
          ),
    );

    context.go(AppRoutes.mathResult, extra: result);
  }

  /// 사용자 요청: 힌트 버튼 → 공식과 기본 계산 방법 팝업
  Widget _buildProblemSection({
    required MathProblem problem,
    required SkillLevelDefinition level,
    bool compact = false,
    bool visualInTabs = false,
  }) {
    final remainderMode = _usesRemainderInput(problem);
    final parsed = remainderMode ? parseRemainderAnswer(problem.answer) : null;
    final countingOnLeft = countingDiagramPrefersLeft(problem);
    final pathFinding = countingOnLeft
        ? pathFindingForPractice(problem.question)
        : null;
    final a1dMode = _usesA1dSequential(problem);
    final syntheticMode = _usesSyntheticSequential(problem);
    final sumEvenMode = _usesSumEvenSequential(problem);
    final linearEqMode = _usesLinearEquationSequential(problem);
    final xyPairMode = _usesXYPairSequential(problem);
    final expectedA1d = _expectedA1dPair(problem);
    final expectedSynthetic = parseSyntheticExpected(problem.answer);
    final expectedSumEven = _expectedSumEven(problem);
    final expectedLinearEq = _expectedLinearEquation(problem);
    final expectedXYPair = _expectedXYPair(problem);
    final mcCount = _multipleChoiceCount(problem);
    final mcOptions = mcCount == null
        ? null
        : _multipleChoiceOptions(problem, mcCount);
    final rationalClassificationExamples = mcCount == null
        ? const <String>[]
        : _rationalClassificationExamples(problem);
    final isOxQuiz = problem.isOxQuiz;
    final displayQuestion = mcCount == null
        ? visibleQuestionStem(problem)
        : _multipleChoiceStem(problem);
    final useTrailingAnswer =
        mcCount == null &&
        !a1dMode &&
        !syntheticMode &&
        !sumEvenMode &&
        !linearEqMode &&
        !xyPairMode &&
        !remainderMode &&
        pathFinding == null;
    final gradeBandTextScale = _gradeBandTextScale(level.gradeBand);
    final elementaryNumbersTextScale =
        level.gradeBand == GradeBand.elementary &&
            level.tab == MathSkillTab.numbersAndExpressions
        ? _elementaryQuestionTextScale(level, problem)
        : 1.0;
    final functionTextScale =
        problem.functionExtras?.kind == FunctionQuizKind.quadraticIdentify
        ? 1.5
        : 1.0;
    // 칠판 글자 배율은 MediaQuery textScaler 로 일괄 적용 (여기서 이중 곱하지 않음)
    final questionTextScale =
        gradeBandTextScale * elementaryNumbersTextScale * functionTextScale;

    final questionDisplay = InlineQuestionDisplay(
      question: displayQuestion,
      horizontalLayout: problem.horizontalLayout,
      compact: compact,
      textScale: questionTextScale,
      hideAnswerSlot:
          useTrailingAnswer ||
          mcCount != null ||
          sumEvenMode ||
          a1dMode ||
          syntheticMode ||
          isOxQuiz ||
          _activeLevelId == 'M-GEO-15' || // 변 터치 UI
          (problem.geometryExtras?.kind ==
              GeometryDiagramKind.numberLineInternalDivision), // 수직선 내분점 터치
      rawAnswer:
          useTrailingAnswer ||
              a1dMode ||
              syntheticMode ||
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
      expectedQuotient: _answered && !_isCorrect ? parsed?.$1 : null,
      expectedRemainder: _answered && !_isCorrect ? parsed?.$2 : null,
    );

    // 주관식: 정답 칸(사각형 안 ?)을 문제 본문 바로 아래에 고정
    final questionBlock = useTrailingAnswer
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              questionDisplay,
              SizedBox(height: scaledSpacing(context, compact ? 8 : 10)),
              TrailingAnswerPreview(
                answer: _effectiveAnswer.trim(),
                answered: _answered,
                isCorrect: _isCorrect,
                textScale: questionTextScale,
                compact: compact,
              ),
            ],
          )
        : rationalClassificationExamples.isEmpty
        ? questionDisplay
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              questionDisplay,
              SizedBox(height: quizSpacing(context, compact ? 8 : 10)),
              _buildRationalClassificationGrid(
                rationalClassificationExamples,
                textScale: questionTextScale,
                compact: compact,
              ),
            ],
          );
    // 객관식·OX: 수직선·동물 그림 같은 자료는 오른쪽 참고 탭으로 보낸다.
    // 왼쪽에는 발문 바로 아래에 보기가 보이도록 한다.
    final visualOnRight = choiceVisualGoesRight(problem);
    final numberLineHint = visualOnRight
        ? null
        : _numberLineMovementHint(problem);
    final countingDiagram = countingOnLeft ? _countingDiagram(problem) : null;
    final earlyOpNumberLine = visualOnRight
        ? null
        : _buildEarlyOperationNumberLine(problem, level);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        questionBlock,
        if (!visualInTabs && problem.popupFigureRef != null) ...[
          SizedBox(height: scaledSpacing(context, 8)),
          PopupFigureButton(figureRef: problem.popupFigureRef!),
        ],
        // 주관식 경우의 수 도형: 문제 본문 바로 아래.
        // 객관식·OX 도형은 오른쪽 그래프 탭.
        if (countingDiagram != null)
          Padding(
            padding: EdgeInsets.only(top: scaledSpacing(context, 8)),
            child: countingDiagram,
          ),

        // OX 퀴즈: 문제 아래 O/X 버튼. 객관식과 같이 탭 즉시 제출.
        if (isOxQuiz) _buildOxButtons(problem),

        // 어린 학생용: 초기 덧셈/뺄셈 (레벨 1~2, 첫 5문제)은 수직선 스타일로 제시.
        // 캐릭터 이미지 대신, 5 위치 점 + 한 칸씩 이동 표현으로 저연령 직관 학습 지원.
        if (earlyOpNumberLine != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: earlyOpNumberLine,
          )
        else if (!visualOnRight &&
            problem.animalCounter != null &&
            level.gradeBand == GradeBand.elementary)
          // 초등 한자리 덧셈 시각화: A 그룹 + B 그룹(다른 동물) 두 줄 표시
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: _buildAnimalCounter(problem.animalCounter!),
          ),

        ?numberLineHint,
        if (!visualInTabs && _showGeometryDiagramOnLeft(problem, level)) ...[
          SizedBox(height: quizSpacing(context, compact ? 6 : 8)),
          // 고정 높이 패널 — 왼쪽 문제 영역 overflow 방지
          // 평행선 각: 조금 더 낮게 잡아 문장+도형이 한 화면에 들어가도록
          LayoutBuilder(
            builder: (context, constraints) {
              final kind = problem.geometryExtras?.kind;
              final isParallel =
                  kind == GeometryDiagramKind.parallelAngles ||
                  kind == GeometryDiagramKind.parallelTriangleAngles;
              final isCoordDiv = kind == GeometryDiagramKind.coordinateDivision;
              final maxH = isCoordDiv
                  ? (compact ? 280.0 : 340.0)
                  : isParallel
                  ? (compact ? 140.0 : 168.0)
                  : (compact ? 160.0 : 200.0);
              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth,
                  maxHeight: maxH,
                ),
                child: GeometryDiagramPanel(extras: problem.geometryExtras!),
              );
            },
          ),
        ],
        if (_activeLevelId == 'M-GEO-15') ...[
          SizedBox(height: quizSpacing(context, compact ? 10 : 14)),
          RightTriangleTouchPanel(
            enabled: !_answered && !_submitting,
            selectedCode: int.tryParse(_answer),
            correctCode: int.tryParse(problem.answer) ?? 7,
            answered: _answered,
            onSelected: (code) {
              if (_answered || _submitting) return;
              setState(() => _answer = '$code');
              unawaited(_submitAnswer(autoAdvanceOnCorrect: true));
            },
          ),
        ],
        if (_activeLevelId == 'H-GEO-66' &&
            problem.geometryExtras?.kind ==
                GeometryDiagramKind.numberLineInternalDivision) ...[
          SizedBox(height: quizSpacing(context, compact ? 10 : 14)),
          Builder(
            builder: (context) {
              final s = problem.geometryExtras!.markedSides;
              int parse(int i, int fb) =>
                  i < s.length ? (int.tryParse(s[i]) ?? fb) : fb;
              final a = parse(0, 0);
              final b = parse(1, 6);
              final m = parse(2, 1);
              final n = parse(3, 1);
              final p = parse(4, 3);
              final lineMin = parse(5, a < b ? a - 1 : b - 1);
              final lineMax = parse(6, a > b ? a + 1 : b + 1);
              return NumberLineDivisionTouchPanel(
                a: a,
                b: b,
                m: m,
                n: n,
                correctP: p,
                lineMin: lineMin,
                lineMax: lineMax,
                enabled: !_answered && !_submitting,
                selectedP: int.tryParse(_answer),
                answered: _answered,
                onSelected: (coord) {
                  if (_answered || _submitting) return;
                  setState(() => _answer = '$coord');
                  unawaited(_submitAnswer(autoAdvanceOnCorrect: true));
                },
              );
            },
          ),
        ],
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
        if (syntheticMode) ...[
          SizedBox(height: quizSpacing(context, compact ? 8 : 12)),
          SyntheticDivisionInputPanel(
            input: _syntheticInput,
            enabled: !_answered,
            onFieldSelected: _onSyntheticFieldSelected,
            answered: _answered,
            isCorrect: _isCorrect,
            expected: expectedSynthetic,
            // 나머지정리2: m,n 두 칸
            labels:
                expectedSynthetic != null &&
                    expectedSynthetic.length == 2 &&
                    problem.question.contains('mx + n')
                ? const ['m', 'n']
                : null,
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
          if (rationalClassificationExamples.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(
                bottom: quizSpacing(context, compact ? 6 : 8),
              ),
              child: Text(
                '위 식 중 해당하는 식의 개수를 선택하세요.',
                style: TextStyle(
                  color: const Color(0xFFB2DFDB),
                  fontSize: scaledFont(context, compact ? 12 : 13),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          QuizChoicePanel(
            optionCount: mcCount,
            options: mcOptions,
            textScale: gradeBandTextScale * functionTextScale,
            enabled: !_answered && !_submitting,
            selected: int.tryParse(_answer),
            answered: _answered,
            isCorrect: _isCorrect,
            correctIndex: int.tryParse(problem.answer),
            useGridLayout: problem.multipleChoiceGridLayout,
            onSelected: _onMultipleChoiceSelected,
          ),
        ],
        if (problem.hasIntermediateHelper &&
            _intermediateControllers != null) ...[
          const SizedBox(height: 8),
          IntermediateHelperChoiceInputs(
            steps: problem.intermediateSteps,
            controllers: _intermediateControllers!,
            enabled: !_answered,
            onSelected: _onIntermediateChoiceSelected,
          ),
        ],
      ],
    );
  }

  Widget? _numberLineMovementHint(MathProblem problem) {
    if (_activeLevelId != 'E-NUM-04' || _index >= 5) return null;
    final match = RegExp(
      r'수직선에서 (-?\d+)에서 오른쪽으로 (\d+)칸 이동하면',
    ).firstMatch(problem.question);
    if (match == null) return null;
    final start = int.tryParse(match.group(1)!);
    final move = int.tryParse(match.group(2)!);
    if (start == null || move == null) return null;
    return NumberLineMovementHint(
      start: start,
      end: start + move,
      move: move,
      isAddition: true,
    );
  }

  /// 초등 덧셈/뺄셈 · 중등 정수 덧셈/뺄셈 초기 레벨의 첫 5문제에 수직선 시각화.
  /// 두자리−한자리 뺄셈(sub_02/05/06)은 A와 정답이 들어가는 약 15칸 수직선.
  /// 중등 정수(M-ADD/M-SUB 01~04): 음수 포함 수직선(초등과 동일하게 5번까지).
  Widget? _buildEarlyOperationNumberLine(
    MathProblem problem,
    SkillLevelDefinition level,
  ) {
    // M-INT-01: 작은 정수 자리. M-ADD-01: 모든 문항.
    // M-ADD-02: 계산 문항만. M-ADD-04: 괄호 없는 혼합도 항상 수직선.
    final alwaysLine =
        level.id == 'M-INT-01' ||
        level.id == 'M-ADD-01' ||
        level.id == 'M-ADD-04' ||
        (level.id == 'M-ADD-02' && !problem.question.contains('\n1. '));
    if (!alwaysLine && _index >= 5) return null;
    final lid = level.id;

    // ── 중등 정수 덧셈·뺄셈 (M-ADD-01~04, M-SUB-01~04) ──
    if (level.gradeBand == GradeBand.middle) {
      return _buildMiddleIntegerNumberLine(problem, lid);
    }

    if (level.gradeBand != GradeBand.elementary) return null;
    const twoDigitSubLevels = {'sub_02', 'sub_05', 'sub_06'};
    final showNumberLine =
        lid == 'add_01' ||
        lid == 'add_02' ||
        lid == 'sub_01' ||
        twoDigitSubLevels.contains(lid);
    if (!showNumberLine) return null;

    final q = problem.question.trim();
    final match = RegExp(r'^(\d+)\s*([+\-−])\s*(\d+)\s*=').firstMatch(q);
    if (match == null) return null;
    final a = int.tryParse(match.group(1)!);
    final op = match.group(2)!;
    final b = int.tryParse(match.group(3)!);
    if (a == null || b == null) return null;
    final isAddition = op == '+';
    final start = a;
    final delta = isAddition ? b : -b;
    final end = start + delta;
    final steps = b;
    final useFocusedRange =
        !isAddition && a >= 10 && twoDigitSubLevels.contains(lid);

    return NumberLineMovementHint(
      start: start,
      end: end,
      move: steps,
      isAddition: isAddition,
      earlyAdditionStyle: isAddition && a < 10,
      useFocusedRange: useFocusedRange,
    );
  }

  /// 중등 정수 덧셈·뺄셈: 첫 5문항 수직선 (음수 포함, 괄호·유니코드 − 허용).
  Widget? _buildMiddleIntegerNumberLine(MathProblem problem, String lid) {
    final parsed = parseMiddleIntegerNumberLine(
      question: problem.question,
      answer: problem.answer,
      levelId: lid,
    );
    if (parsed == null) return null;
    return NumberLineMovementHint(
      start: parsed.start,
      end: parsed.end,
      move: parsed.move,
      isAddition: parsed.isRight,
      earlyAdditionStyle: false,
      useFocusedRange: false,
    );
  }

  /// 개념 설명(이론) 칠판을 먼저 보여주는 레벨 여부
  bool _isTheoryLevelId(String lid) {
    if (ElementaryGeometryTheoryPages.hasTheory(lid)) return true;
    // 중등 함수 챕터 전체 (좌표·일차·이차) — 좌우 2단 개념정리
    if (MiddleFunctionTheoryPages.hasTheory(lid)) return true;
    // 중등 경우의 수·확률·통계 (좌우 2단 개념정리)
    if (ProbabilityTheoryP1.handles(lid)) return true;
    if (MiddleProbabilityTheoryPages.hasTheory(lid)) return true;
    if (MiddleStatisticsTheoryPages.hasTheory(lid)) return true;
    // 고등 합·곱·확률 H-PR-01~11 · 순열 H-PE · 조합 H-CB
    if (HighCountingProbabilityTheoryPages.hasTheory(lid)) return true;
    if (HighDistributionTheoryPages.hasTheory(lid)) return true;
    if (HighNormalEstimationTheoryPages.hasTheory(lid)) return true;
    if (HighPermutationTheoryPages.hasTheory(lid)) return true;
    if (HighCombinationTheoryPages.hasTheory(lid)) return true;
    // 2022 공수2: 집합·명제·직선(55~60)
    if (HighCommonMath2TheoryPages.hasTheory(lid)) return true;
    // 고등 도형 H-GEO (일반각 포함)
    if (HighGeometryTheoryPages.hasTheory(lid)) return true;
    // 중등 일차·부등식·이차방정식 (좌우 2단 개념정리, M-EQ/M-INEQ/M-QUAD)
    if (MiddleEquationTheoryPages.hasTheory(lid)) return true;
    // 중등 수와 연산 (사칙·지수·약수배수·곱셈공식) 좌우 2단
    if (MiddleNumberTheoryPages.hasTheory(lid)) return true;
    // 고등 다항식 H-POLY-01~31 (dual)
    if (HighPolynomialTheoryPages.hasTheory(lid)) return true;
    if (HighCalculusLimitTheoryPages.hasTheory(lid)) return true;
    if (HighCalculusContinuityTheoryPages.hasTheory(lid)) return true;
    if (HighCalculusDerivativeTheoryPages.hasTheory(lid)) return true;
    if (HighCalculusIntegralTheoryPages.hasTheory(lid)) return true;
    // 고등 함수 일반·유리·무리·지수로그 H-FN-01~51
    if (HighFunctionTheoryPages.hasTheory(lid)) return true;
    if (lid.startsWith('M-IRR-') &&
        const [
          'M-IRR-01',
          'M-IRR-02',
          'M-IRR-03',
          'M-IRR-04',
          'M-IRR-05',
          'M-IRR-06',
          'M-IRR-07',
          'M-IRR-08',
          'M-IRR-09',
          'M-IRR-10',
          'M-IRR-11',
          'M-IRR-12',
          'M-IRR-13',
          'M-IRR-14',
        ].contains(lid)) {
      return true;
    }
    if (HighMatrixTheoryPages.hasTheory(lid)) return true;
    if (HighComplexTheoryPages.hasTheory(lid)) return true;
    if (HighEquationTheoryPages.hasTheory(lid)) return true;
    // 고등 수열 (등차·등비·시그마)
    if (HighSequenceTheoryPages.hasTheory(lid)) return true;
    // 중등 도형: 점·선·면 + 1단계 중심·사각형·원·입체 개념
    if (MiddleGeometryTheoryPages.hasTheory(lid)) return true;
    if (PracticalExamTheoryPages.hasTheory(lid)) return true;
    if (AdvancedAcademyTheoryPages.hasTheory(lid)) return true;
    return false;
  }
  // ── 고등 삼각함수 그래프 개념 (H-GEO-06~21) ───────────────

  /// y=sin 변환 그래프 (H-GEO-06~11) — 그래프→식 대비
  List<String> _trigSinGraphTheoryPages(String levelId) {
    final n = int.tryParse(levelId.substring('H-GEO-'.length)) ?? 6;
    switch (n) {
      case 6:
        return [
          '【1. y=sin x 한눈에】\n\n'
              '  · 정의역: 모든 실수\n'
              '  · 치역: [−1, 1]\n'
              '  · 기본주기: 2π\n'
              '  · 최댓값 1 (x=π/2+2kπ)\n'
              '  · 최솟값 −1 (x=3π/2+2kπ)\n'
              '  · 영점: x=kπ  (원점 통과)',
          '【2. 그래프 모양】\n\n'
              '원점에서 시작해 올라갔다가\n'
              'π 에서 0, 3π/2 에서 −1,\n'
              '2π 에서 다시 0.\n\n'
              '이 모양이 모든 변환의 기준입니다.',
          '【3. 읽을 때 체크】\n\n'
              '① 진폭(높이) = 1?\n'
              '② 한 번 출렁이는 폭 = 2π?\n'
              '③ (0,0) 을 지나는가?\n'
              '셋 다 맞으면 y=sin x',
          '【4. 예제 · 그래프→식】\n\n'
              '그래프: 최대 1, 최소 −1,\n'
              '주기 2π, 원점 통과\n'
              '  → y = sin x\n\n'
              '오답 예: y=2 sin x (너무 높음)\n'
              '        y=sin(2x) (너무 조밀)',
          '【5. 요약】\n\n'
              '✓ 기준 파형 = sin x\n'
              '✓ 이후 a, b, p, q 만 바꿈\n\n'
              '「연산시작」— 그래프 보고 식 고르기!',
        ];
      case 7:
        return [
          '【1. y = a sin x  (진폭)】\n\n'
              'a 를 곱하면 위아래로 |a| 배\n\n'
              '  최댓값 = |a|\n'
              '  최솟값 = −|a|\n'
              '  주기 = 2π (그대로!)\n'
              '  영점 x = kπ (그대로!)',
          '【2. 그림으로 비교】\n\n'
              'y=sin x     : 높이 1\n'
              'y=2 sin x   : 높이 2 (늘림)\n'
              'y=3 sin x   : 높이 3\n'
              'y=(1/2)sin x: 높이 1/2 (줄임)\n\n'
              '좌우로 늘어나거나 줄지 않음.',
          '【3. 그래프→식 요령】\n\n'
              '① 최고점의 y좌표 = |a|\n'
              '② 주기가 2π 인지 확인\n'
              '③ 원점 근처 모양 유지\n'
              '→ y = a sin x',
          '【4. 예제】\n\n'
              '그래프 최댓값 2, 최솟값 −2,\n'
              '주기 2π, 원점 통과\n'
              '  → y = 2 sin x\n\n'
              '≠ y=sin(2x)  (주기가 π로 짧음)\n'
              '≠ y=sin x+2  (전체가 위로 이동)',
          '【5. 요약】\n\n'
              '✓ a = 높이(진폭)\n'
              '✓ 주기는 안 바뀜\n\n'
              '「연산시작」으로 연습!',
        ];
      case 8:
        return [
          '【1. y = sin(ax)  (주기)】\n\n'
              'x 대신 ax 를 넣으면\n'
              '좌우로 압축·팽창\n\n'
              '  기본주기 T = 2π / |a|\n'
              '  진폭 = 1 (그대로)\n'
              '  원점 통과 (그대로)',
          '【2. 그림으로 비교】\n\n'
              'y=sin x    : 0~2π 에 1번\n'
              'y=sin(2x)  : 0~2π 에 2번 (T=π)\n'
              'y=sin(3x)  : 0~2π 에 3번\n'
              'y=sin(x/2) : 0~2π 에 반 주기 (T=4π)',
          '【3. 그래프→식 요령】\n\n'
              '① 진폭이 1인가?\n'
              '② 한 주기 길이가 얼마인가?\n'
              '   a = 2π / T\n'
              '→ y = sin(ax)',
          '【4. 예제】\n\n'
              '높이 1, 한 주기가 π\n'
              '  → T=π → a=2\n'
              '  → y = sin(2x)\n\n'
              '≠ y=2 sin x  (높이가 2)',
          '【5. 요약】\n\n'
              '✓ a 크면 조밀(주기 짧음)\n'
              '✓ 진폭과 헷갈리지 않기\n\n'
              '「연산시작」으로 연습!',
        ];
      case 9:
        return [
          '【1. y = sin(x−p)  (좌우 이동)】\n\n'
              '  p > 0 : 오른쪽으로 p\n'
              '  p < 0 : 왼쪽으로 |p|\n\n'
              '진폭 1, 주기 2π 그대로.\n'
              '모양은 같고 위치만 옆으로.',
          '【2. 기준점 이동】\n\n'
              'y=sin x 는 (0,0) 통과\n'
              'y=sin(x−π/2) 는\n'
              '  x=π/2 에서 y=0 시작\n'
              '  (원점 대신 오른쪽으로 이동)\n\n'
              '※ sin(x+π/2)=cos x 와 연결',
          '【3. 그래프→식 요령】\n\n'
              '① 진폭 1, 주기 2π 확인\n'
              '② “올라가기 시작하는 영점”이\n'
              '   원점에서 얼마나 옮겼는지 = p\n'
              '→ y = sin(x−p)',
          '【4. 예제】\n\n'
              'sin x 와 같은 높이·주기인데\n'
              '그래프가 오른쪽 π/3 만큼 이동\n'
              '  → y = sin(x−π/3)\n\n'
              '왼쪽 이동이면 sin(x+π/3)',
          '【5. 요약】\n\n'
              '✓ x−p → 오른쪽 p\n'
              '✓ 진폭·주기 불변\n\n'
              '「연산시작」으로 연습!',
        ];
      case 10:
        return [
          '【1. y = sin x + q  (상하 이동)】\n\n'
              '전체를 y 방향으로 q 만큼\n\n'
              '  기준선: y = q\n'
              '  최댓값: 1+q\n'
              '  최솟값: −1+q\n'
              '  주기: 2π (그대로)',
          '【2. 그림으로 비교】\n\n'
              'y=sin x     : −1~1, 기준 0\n'
              'y=sin x + 1 :  0~2, 기준 1\n'
              'y=sin x + 2 :  1~3, 기준 2\n'
              'y=sin x − 1 : −2~0, 기준 −1',
          '【3. 그래프→식 요령】\n\n'
              '① 최고·최저의 중간 = q\n'
              '   (또는 파동의 중심선)\n'
              '② 진폭은 여전히 1\n'
              '→ y = sin x + q',
          '【4. 예제】\n\n'
              '최댓값 3, 최솟값 1\n'
              '  → 중간 q=2, 진폭 1\n'
              '  → y = sin x + 2\n\n'
              '≠ y=2 sin x  (최소 −2, 중간 0)',
          '【5. 요약】\n\n'
              '✓ q = 위·아래 평행이동\n'
              '✓ 중심선 y=q 를 먼저 찾기\n\n'
              '「연산시작」으로 연습!',
        ];
      default: // 11 종합
        return [
          '【1. 표준형】\n\n'
              '  y = a sin b(x − p) + q\n\n'
              '  a : 진폭 (높이 |a|)\n'
              '  b : 주기 T = 2π/|b|\n'
              '  p : 오른쪽 p (위상)\n'
              '  q : 위 q (기준선 y=q)',
          '【2. 읽는 순서 (추천)】\n\n'
              '① 중심선 → q\n'
              '② 높이(최대−최소)/2 → |a|\n'
              '③ 한 주기 길이 → b=2π/T\n'
              '④ 기준 파형 대비 좌우 → p\n'
              '⑤ 식 조립',
          '【3. 부분형 복습】\n\n'
              'y=a sin x     → 높이만\n'
              'y=sin(ax)     → 주기만\n'
              'y=sin(x−p)    → 좌우만\n'
              'y=sin x + q   → 상하만\n'
              'y=a sin(ax)   → 높이+주기',
          '【4. 예제 · 그래프→식】\n\n'
              '최대 3, 최소 1, 주기 π,\n'
              '오른쪽 π/4 이동처럼 보이면\n'
              '  q=2, |a|=1? 아니\n'
              '  최대3·최소1 → q=2, a=1\n'
              '잠깐: (3−1)/2=1 → a=1\n'
              '  T=π → b=2\n'
              '  → y = sin 2(x−π/4) + 2',
          '【5. 예제 2】\n\n'
              '최대 2, 최소 −2, 주기 π\n'
              '원점 통과, 좌우 이동 없음\n'
              '  → a=2, b=2, p=0, q=0\n'
              '  → y = 2 sin(2x)',
          '【6. 요약】\n\n'
              '✓ q → a → b → p 순으로 읽기\n'
              '✓ 그래프 보고 식 고르기 연습\n\n'
              '「연산시작」으로 종합 연습!',
        ];
    }
  }

  /// y=cos 변환 그래프 (H-GEO-12~17) — sin과 동일 구조, 기준 파형만 cos
  List<String> _trigCosGraphTheoryPages(String levelId) {
    final n = int.tryParse(levelId.substring('H-GEO-'.length)) ?? 12;
    switch (n) {
      case 12:
        return [
          '【1. y=cos x 한눈에】\n\n'
              '  · 치역: [−1, 1]\n'
              '  · 기본주기: 2π\n'
              '  · 최댓값 1 (x=2kπ)\n'
              '  · 최솟값 −1 (x=π+2kπ)\n'
              '  · cos 0 = 1 → (0,1) 통과\n'
              '  · 원점 (0,0) 은 지나지 않음',
          '【2. sin 과의 관계】\n\n'
              '  cos x = sin(x + π/2)\n\n'
              '같은 물결 모양, 좌우로 π/2 차이.\n'
              '변환 규칙(a,b,p,q)은 sin 과 동일!',
          '【3. 그래프→식 체크】\n\n'
              '① 진폭 1, 주기 2π?\n'
              '② x=0 에서 최댓값(또는 극대)?\n'
              '→ y = cos x\n\n'
              'x=0 에서 0이고 올라가면 sin 쪽.',
          '【4. 예제】\n\n'
              '최대 1, 최소 −1, 주기 2π,\n'
              'y축에서 꼭대기\n'
              '  → y = cos x\n\n'
              '≠ y=sin x  (원점 통과·위상 다름)',
          '【5. 요약】\n\n'
              '✓ 기준 파형 = cos x\n'
              '✓ 이후 a,b,p,q 변환은 sin 과 같음\n\n'
              '「연산시작」— 그래프 보고 식 고르기!',
        ];
      case 13:
        return [
          '【1. y = a cos x  (진폭)】\n\n'
              '  최댓값 = |a|\n'
              '  최솟값 = −|a|\n'
              '  주기 = 2π (그대로)\n'
              '  x=0 근처 극대 형태 유지 (a>0)',
          '【2. 비교】\n\n'
              'y=cos x     : 높이 1\n'
              'y=2 cos x   : 높이 2\n'
              'y=3 cos x   : 높이 3\n'
              '주기·좌우 위치는 그대로.',
          '【3. 그래프→식】\n\n'
              '① 최고점 y = |a|\n'
              '② 주기 2π\n'
              '③ cos 형( x=0 최대 )\n'
              '→ y = a cos x',
          '【4. 예제】\n\n'
              '최대 2, 최소 −2, 주기 2π,\n'
              'y축에서 꼭대기\n'
              '  → y = 2 cos x\n\n'
              '≠ y=cos(2x)  (주기 π)',
          '【5. 요약】\n\n'
              '✓ a = 높이\n'
              '✓ 주기는 안 바뀜\n\n'
              '「연산시작」으로 연습!',
        ];
      case 14:
        return [
          '【1. y = cos(ax)  (주기)】\n\n'
              '  T = 2π / |a|\n'
              '  진폭 = 1\n'
              '  cos 형 위상 유지',
          '【2. 비교】\n\n'
              'y=cos x    : 0~2π 에 1번\n'
              'y=cos(2x)  : 주기 π (2번)\n'
              'y=cos(3x)  : 주기 2π/3\n'
              'y=cos(x/2) : 주기 4π',
          '【3. 그래프→식】\n\n'
              '① 진폭 1\n'
              '② 한 주기 길이 T → a=2π/T\n'
              '→ y = cos(ax)',
          '【4. 예제】\n\n'
              '높이 1, 한 주기 π\n'
              '  → a=2 → y = cos(2x)\n\n'
              '≠ y=2 cos x  (높이 2)',
          '【5. 요약】\n\n'
              '✓ a 크면 조밀\n'
              '✓ 진폭과 혼동 금지\n\n'
              '「연산시작」으로 연습!',
        ];
      case 15:
        return [
          '【1. y = cos(x−p)  (좌우 이동)】\n\n'
              '  p>0 : 오른쪽 p\n'
              '  p<0 : 왼쪽 |p|\n\n'
              '진폭 1, 주기 2π 그대로.',
          '【2. 기준】\n\n'
              'y=cos x 는 x=0 에서 최대\n'
              'y=cos(x−π/3) 는\n'
              '  x=π/3 에서 최대\n'
              '  (최대점이 오른쪽으로 이동)',
          '【3. 그래프→식】\n\n'
              '① 진폭 1, 주기 2π\n'
              '② 최댓값 위치의 x = p\n'
              '→ y = cos(x−p)',
          '【4. 예제】\n\n'
              'cos x 와 같은 높이·주기,\n'
              '최대점이 오른쪽 π/2\n'
              '  → y = cos(x−π/2)\n'
              '  (= sin x 와 같음!)',
          '【5. 요약】\n\n'
              '✓ x−p → 오른쪽 p\n'
              '✓ 최대점 이동으로 p 읽기\n\n'
              '「연산시작」으로 연습!',
        ];
      case 16:
        return [
          '【1. y = cos x + q  (상하 이동)】\n\n'
              '  기준선 y = q\n'
              '  최댓값 1+q\n'
              '  최솟값 −1+q\n'
              '  주기 2π',
          '【2. 비교】\n\n'
              'y=cos x     : −1~1\n'
              'y=cos x + 1 :  0~2\n'
              'y=cos x + 2 :  1~3\n'
              'y=cos x − 1 : −2~0',
          '【3. 그래프→식】\n\n'
              '① (최대+최소)/2 = q\n'
              '② 진폭 1\n'
              '→ y = cos x + q',
          '【4. 예제】\n\n'
              '최대 3, 최소 1 → q=2\n'
              '  → y = cos x + 2\n\n'
              '≠ y=2 cos x  (최소 −2)',
          '【5. 요약】\n\n'
              '✓ 중심선 y=q 먼저\n'
              '✓ 상하만 옮김\n\n'
              '「연산시작」으로 연습!',
        ];
      default: // 17
        return [
          '【1. 표준형】\n\n'
              '  y = a cos b(x − p) + q\n\n'
              '  a 진폭, b 주기(2π/|b|)\n'
              '  p 오른쪽, q 위 (기준선)\n'
              '규칙 = sin 종합과 동일!',
          '【2. 읽는 순서】\n\n'
              '① 중심선 → q\n'
              '② (최대−최소)/2 → |a|\n'
              '③ 주기 → b\n'
              '④ 최대점 위치 → p\n'
              '⑤ cos 인지 확인 후 조립',
          '【3. 부분형】\n\n'
              'a cos x / cos(ax) /\n'
              'cos(x−p) / cos x+q /\n'
              'a cos(ax) 를 조합',
          '【4. 예제】\n\n'
              '최대 3, 최소 −1, 주기 π,\n'
              '최대점이 x=π/4 근처\n'
              '  q=1, a=2, b=2, p=π/4\n'
              '  → y = 2 cos 2(x−π/4) + 1',
          '【5. 예제 2】\n\n'
              '최대 2, 최소 −2, 주기 π,\n'
              'x=0 에서 최대\n'
              '  → y = 2 cos(2x)',
          '【6. 요약】\n\n'
              '✓ sin 변환 규칙을 그대로 적용\n'
              '✓ 기준 파형만 cos\n\n'
              '「연산시작」으로 종합 연습!',
        ];
    }
  }

  /// y=tan … 그래프 (H-GEO-18~21)
  List<String> _trigTanGraphTheoryPages(String levelId) {
    final base = <String>[
      '【1. y=tan x 기본】\n\n'
          '· tan x = sin x / cos x\n'
          '· 기본주기: π  (sin·cos의 절반)\n'
          '· 치역: 모든 실수\n'
          '· 영점: x=kπ\n'
          '· 수직점근선:\n'
          '    x = π/2 + kπ\n'
          '  (cos x=0 인 곳)\n\n'
          '정의되지 않는 각을 먼저 표시',
      '【2. 특수각 tan 값】\n\n'
          '  tan 0 = 0\n'
          '  tan(π/6)=1/√3\n'
          '  tan(π/4)=1\n'
          '  tan(π/3)=√3\n'
          '  tan(π/2) 없음 (점근)\n\n'
          'tan(x+π)=tan x',
    ];
    final n = int.tryParse(levelId.substring('H-GEO-'.length)) ?? 18;
    if (n == 18) {
      base.addAll([
        '【3. 이 레벨 포인트】\n\n'
            '주기 π, 점근선, 특수각 값을\n'
            '그래프에서 읽습니다.\n\n'
            '한 주기 구간 (−π/2, π/2) 을\n'
            '기본 모양으로 기억하세요.',
        '【4. 요약】\n\n'
            '✓ 주기 π · 점근 π/2+kπ\n'
            '✓ 치역 ℝ\n\n'
            '「연산시작」으로 연습!',
      ]);
    } else if (n == 19) {
      base.addAll([
        '【3. y=a tan x — 가파름】\n\n'
            '· |a| 가 클수록 같은 x에서 |y| 큼\n'
            '  (더 가파름)\n'
            '· 주기·점근선 위치는 그대로\n'
            '· a<0 이면 상하 반전',
        '【4. 요약】\n\n'
            '✓ a = y 방향 스케일\n'
            '✓ 점근선은 안 움직임\n\n'
            '「연산시작」으로 연습!',
      ]);
    } else if (n == 20) {
      base.addAll([
        '【3. y=tan(bx) — 주기】\n\n'
            '  기본주기 T = π / |b|\n\n'
            '점근선: b x = π/2 + kπ\n'
            '  → x = (π/2 + kπ)/b\n\n'
            '예) tan(2x) 주기 π/2',
        '【4. 요약】\n\n'
            '✓ 주기 π/|b|\n'
            '✓ 점근선도 b 에 따라 조밀해짐\n\n'
            '「연산시작」으로 연습!',
      ]);
    } else {
      base.addAll([
        '【3. y=a tan b(x−p)+q】\n\n'
            '· a : 가파름(스케일)\n'
            '· b : 주기 π/|b|\n'
            '· p : 좌우 이동 (점근선도 이동)\n'
            '· q : 상하 이동\n\n'
            '점근: b(x−p)=π/2+kπ',
        '【4. 요약】\n\n'
            '✓ sin/cos 와 달리 주기 π 계열\n'
            '✓ 점근선을 먼저 표시\n\n'
            '「연산시작」으로 연습!',
      ]);
    }
    return base;
  }

  // ── 고등 연속 H-CONT-01~10 ────────────────────────────────
  // ── 복소수방정식1·2 개념정리 ──────────────────────────────────
  // ── 시그마 기초 개념정리 (레벨 24~27: SIG-01·02·03·19) ──────────
  // 이론 페이지 (무리수 대소비교, 호도법, 행렬, 복소수, 중등 정비례 등).
  // 개념정리 칠판 슬라이드 여러 장 + '문제 시작/연산시작' 버튼으로 문제 진입.
  List<String> _getTheoryPages(String levelId) {
    if (ElementaryGeometryTheoryPages.hasTheory(levelId)) {
      return ElementaryGeometryTheoryPages.pagesFor(levelId);
    }
    if (PracticalExamTheoryPages.hasTheory(levelId)) {
      return PracticalExamTheoryPages.pagesFor(levelId);
    }
    if (AdvancedAcademyTheoryPages.hasTheory(levelId)) {
      return AdvancedAcademyTheoryPages.pagesFor(levelId);
    }
    if (HighSequenceTheoryPages.hasTheory(levelId)) {
      return HighSequenceTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusLimitTheoryPages.hasTheory(levelId)) {
      return HighCalculusLimitTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusContinuityTheoryPages.hasTheory(levelId)) {
      return HighCalculusContinuityTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusDerivativeTheoryPages.hasTheory(levelId)) {
      return HighCalculusDerivativeTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusIntegralTheoryPages.hasTheory(levelId)) {
      return HighCalculusIntegralTheoryPages.pagesFor(levelId);
    }
    if (HighFunctionTheoryPages.hasTheory(levelId)) {
      return HighFunctionTheoryPages.pagesFor(levelId);
    }
    if (MiddleNumberTheoryPages.hasTheory(levelId)) {
      return MiddleNumberTheoryPages.pagesFor(levelId);
    }
    if (HighPolynomialTheoryPages.hasTheory(levelId)) {
      return HighPolynomialTheoryPages.pagesFor(levelId);
    }
    if (MiddleStatisticsTheoryPages.hasTheory(levelId)) {
      return MiddleStatisticsTheoryPages.pagesFor(levelId);
    }
    if (ProbabilityTheoryP1.handles(levelId)) {
      return ProbabilityTheoryP1.pagesFor(levelId);
    }
    if (levelId.startsWith('M-PR-')) {
      if (MiddleProbabilityTheoryPages.hasTheory(levelId)) {
        return MiddleProbabilityTheoryPages.pagesFor(levelId);
      }
    }
    if (HighCountingProbabilityTheoryPages.hasTheory(levelId)) {
      return HighCountingProbabilityTheoryPages.pagesFor(levelId);
    }
    if (HighDistributionTheoryPages.hasTheory(levelId)) {
      return HighDistributionTheoryPages.pagesFor(levelId);
    }
    if (HighNormalEstimationTheoryPages.hasTheory(levelId)) {
      return HighNormalEstimationTheoryPages.pagesFor(levelId);
    }
    // 고등 순열·조합 (유기 연결 이론 · dual)
    if (HighPermutationTheoryPages.hasTheory(levelId)) {
      final pages = HighPermutationTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighCombinationTheoryPages.hasTheory(levelId)) {
      final pages = HighCombinationTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighGeometryTheoryPages.hasTheory(levelId)) {
      final pages = HighGeometryTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighCommonMath2TheoryPages.hasTheory(levelId)) {
      final pages = HighCommonMath2TheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    // 중등 일차방정식·부등식 (유기 연결 이론)
    if (MiddleEquationTheoryPages.hasTheory(levelId)) {
      final pages = MiddleEquationTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (ProbabilityTheoryP1.handles(levelId)) {
      return ProbabilityTheoryP1.pagesFor(levelId);
    }
    if (MiddleProbabilityTheoryPages.hasTheory(levelId)) {
      return MiddleProbabilityTheoryPages.pagesFor(levelId);
    }
    if (MiddleFunctionTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionTheoryPages.pagesFor(levelId);
    }
    if (MiddleIrrationalTheoryPages.hasTheory(levelId)) {
      return MiddleIrrationalTheoryPages.pagesFor(levelId);
    }
    if (MiddleGeometryTheoryPages.hasTheory(levelId)) {
      final pages = MiddleGeometryTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    } else if (HighEquationTheoryPages.hasTheory(levelId)) {
      return HighEquationTheoryPages.pagesFor(levelId);
    } else if (levelId == 'H-GEO-38') {
      // 파푸스 중선정리 — 설명 왼·도형 오른쪽 (개념 이해)
      return [
        '【1. 중선이란?】\n\n'
            '△ABC에서\n'
            '  · M = 변 BC의 중점  (BM = CM)\n'
            '  · 선분 AM = 중선\n\n'
            '꼭짓점에서 대변의 중점으로\n'
            '그은 선분이 중선입니다.\n\n'
            '오른쪽 그림:\n'
            '  주황 = 중선 AM\n'
            '  초록 = BM\n'
            '  하늘 = CM\n'
            '  (BM = CM)',

        '__DIAGRAM:pappus_median__',

        '【2. 파푸스(아폴로니오스) 중선정리】\n\n'
            '그림의 길이 기호\n'
            '  c = AB ,  b = AC ,  a = BC\n'
            '  m = AM (중선 길이)\n'
            '  BM = CM = a/2\n\n'
            '정리:\n\n'
            '  AB² + AC² = 2(AM² + BM²)\n\n'
            '  즉  c² + b² = 2(m² + (a/2)²)\n\n'
            'BM = a/2 를 대입하면\n\n'
            '  b² + c² = 2m² + a²/2\n\n'
            '중선 길이만 정리하면\n\n'
            '  m² = (2b² + 2c² − a²) / 4\n\n'
            '【읽는 법】\n'
            '  “두 변 제곱의 합”\n'
            '  = “중선 제곱 + 반변 제곱” 의 2배',

        '__DIAGRAM:pappus_formula__',

        '【3. 예제】\n\n'
            '예1) AB=AC=5, BC=6, M=BC 중점\n'
            '  m² = (2·25 + 2·25 − 36)/4\n'
            '     = (50+50−36)/4 = 64/4 = 16\n'
            '  m = 4\n\n'
            '예2) 직각△ a=6,b=8,c=10\n'
            '  빗변 c=10 에 대한 중선\n'
            '  m_c = c/2 = 5\n'
            '  (빗변 중선 = 빗변의 절반)\n\n'
            '예3) 점 P, M=AB 중점\n'
            '  PA²+PB² = 2PM² + (1/2)AB²\n'
            '  P=M 이면 최소 = AB²/2',

        '__DIAGRAM:pappus_example__',

        '【4. 한눈에 정리】\n\n'
            '· 중선: 꼭짓점 → 대변 중점\n'
            '· AB²+AC² = 2(AM²+BM²)\n'
            '· m² = (2b²+2c²−a²)/4\n'
            '· 빗변 중선 = 빗변/2 (직각△)\n'
            '· 세 중선:\n'
            '    m_a²+m_b²+m_c² = (3/4)(a²+b²+c²)\n\n'
            '「연산시작」으로 연습하세요!',
      ];
    } else if (levelId == 'H-GEO-01') {
      // 호도법 — 변환 공식·주요 각·단위원
      return [
        '【1. 호도법이란?】\n\n'
            '호도법: 호의 길이로 각의 크기를 나타내는 방법\n\n'
            '도(°)는 한 바퀴를 360등분,\n'
            '라디안(rad)은 단위원에서\n'
            '호의 길이와 중심각을 같게 둡니다.\n\n'
            '삼각함수·미적분에서는\n'
            '라디안이 계산에 유리합니다.',
        '【2. 핵심 아이디어】\n\n'
            '반지름 r=1 인 원(단위원)\n'
            '  · 둘레 = 2π\n'
            '  · 360° = 2π (rad)\n'
            '  · 180° = π\n\n'
            'r=1 이면\n'
            '  중심각 θ(rad) = 호 길이\n\n'
            '원을 키워도 각의 비율은 같으므로\n'
            '각 단위로 라디안을 쓸 수 있습니다.',
        '【3. 도 ↔ 라디안 변환】\n\n'
            '  θ(rad) = θ(°) × (π/180)\n'
            '  θ(°)   = θ(rad) × (180/π)\n\n'
            '예) 90° = 90×π/180 = π/2\n'
            '예) 2π/3 rad = 2π/3 × 180/π = 120°\n\n'
            '암기 축: 180° = π',
        '【4. 자주 쓰는 각】\n\n'
            '  0° = 0\n'
            '  30° = π/6    45° = π/4\n'
            '  60° = π/3    90° = π/2\n'
            '  120° = 2π/3  135° = 3π/4\n'
            '  150° = 5π/6  180° = π\n'
            '  270° = 3π/2  360° = 2π\n\n'
            '기타: 15°=π/12, 75°=5π/12',
        '【5. 단위원 · 동경】\n\n'
            '시초선 = 양의 x축\n'
            '동경이 반시계로 θ 만큼 회전\n'
            '→ 호의 길이 = θ (r=1)\n\n'
            '문제 풀이 중 단위원 데모로\n'
            '각·호를 직접 확인해 보세요.\n\n'
            '「연산시작」으로 변환 연습!',
      ];
    } else if (levelId == 'H-GEO-02') {
      // 부채꼴 — 호의 길이·넓이 (교과서식 증명·정리, 각은 π 꼴)
      return [
        '【1. 부채꼴이란?】\n\n'
            '원에서 두 반지름과 그 사이의 호로\n'
            '둘러싸인 도형을 부채꼴이라 한다.\n\n'
            '기호 (이 단원 공통)\n'
            '  O : 원의 중심\n'
            '  r : 반지름 OA = OB\n'
            '  θ : 중심각 ∠AOB  (호도법)\n'
            '  l : 호 AB 의 길이\n'
            '  S : 부채꼴 OAB 의 넓이\n\n'
            '※ 각은 보통 π/2, 2π/3 처럼 π 로 쓴다.\n'
            '   (N rad 표기는 거의 쓰지 않는다.)',

        '__DIAGRAM:arc_length__',

        '【2. 호의 길이 — 증명】\n\n'
            '(초등) 중심각이 θ° 일 때\n'
            '  원둘레 2πr 중 (θ°/360) 만큼\n\n'
            '  l = (θ° / 360) × 2πr\n\n'
            '호도법: 180° = π  이므로\n'
            '  θ° = θ × (180/π)\n\n'
            '대입하면\n'
            '  l = (θ·180/π)/360 · 2πr\n'
            '    = (θ / 2π) · 2πr\n'
            '    = r θ\n\n'
            '【정리】\n'
            '  l = rθ\n'
            '  θ = l/r ,  r = l/θ',

        '【3. 부채꼴의 넓이 — 증명】\n\n'
            '(초등) 중심각 θ° 일 때\n'
            '  원넓이 πr² 중 (θ°/360) 만큼\n\n'
            '  S = (θ° / 360) × πr²\n\n'
            '같은 치환 θ° = θ·(180/π) 를 하면\n'
            '  S = (θ / 2π) · πr²\n'
            '    = (1/2) r² θ\n\n'
            '【정리】\n'
            '  S = ½ r² θ\n'
            '  θ = 2S / r²\n'
            '  r² = 2S / θ',

        '__DIAGRAM:sector_area__',

        '【4. 네 요소의 관계】\n\n'
            'r, l, θ, S 중 둘을 알면 나머지를 구할 수 있다.\n\n'
            '  l = rθ\n'
            '  S = ½ r² θ\n'
            '  S = ½ r l     (θ 소거: l=rθ)\n'
            '  l = 2S / r\n\n'
            '【표】\n'
            '  주는 것     구하는 것    식\n'
            '  r, θ   →   l          rθ\n'
            '  r, θ   →   S          ½r²θ\n'
            '  r, l   →   θ, S       l/r , ½rl\n'
            '  r, S   →   θ, l       2S/r² , 2S/r\n'
            '  l, θ   →   r          l/θ\n'
            '  S, θ   →   r          √(2S/θ)',

        '【5. 예제 (π 꼴)】\n\n'
            '예1) r=6, θ=π/3 → 호 길이\n'
            '  l = 6·(π/3) = 2π\n\n'
            '예2) r=6, θ=π/3 → 넓이\n'
            '  S = ½·36·(π/3) = 6π\n\n'
            '예3) r=4, l=2π → 중심각\n'
            '  θ = 2π/4 = π/2\n\n'
            '예4) θ=2π/3, S=6π → 반지름\n'
            '  r² = 2·6π / (2π/3) = 18\n'
            '  r = 3√2  (또는 정수 되도록 출제)\n\n'
            '예5) 중심각 120°, r=9\n'
            '  120° = 2π/3\n'
            '  l = 9·(2π/3) = 6π\n'
            '  S = ½·81·(2π/3) = 27π',

        '【6. 한눈에 정리】\n\n'
            '  l = rθ\n'
            '  S = ½ r² θ = ½ r l\n\n'
            '· 각은 π/n, mπ/n 으로 쓴다\n'
            '· 도(°)가 나오면 먼저 π 로 바꾼다\n'
            '· 약분하여 kπ, mπ/n 꼴로 답한다\n\n'
            '「연산시작」으로 r·l·θ·S 문제를 연습!',
      ];
    } else if (levelId == 'H-GEO-03') {
      // 삼각형 넓이 ½ab sinC — 가독성·π 표기 중심 재구성
      return [
        '【1. 무엇을 배우나】\n\n'
            '두 변의 길이와 그 끼인각을 알 때\n'
            '삼각형의 넓이를 구하는 공식이다.\n\n'
            '  S = ½ a b sin C\n\n'
            '  a, b : 두 변\n'
            '  C   : 그 끼인각 (호도법, π 꼴)\n\n'
            '앞 단원 부채꼴 넓이 ½r²θ 와 달리\n'
            '여기서는 sin 이 들어간다.',

        '__DIAGRAM:tri_sin_area__',

        '【2. 증명 (높이로)】\n\n'
            '△ABC 에서 변 a 를 밑변으로 두고\n'
            '꼭짓점에서 밑변에 수선 h 를 긋는다.\n\n'
            '  S = ½ · (밑변) · (높이) = ½ a h\n\n'
            '끼인각 C 와 인접 변 b 에 대해\n'
            '  sin C = h / b\n'
            '  h = b sin C\n\n'
            '대입하면\n'
            '  S = ½ a (b sin C)\n'
            '    = ½ a b sin C\n\n'
            '【정리】\n'
            '  S = ½ ab sin C',

        '【3. 특수각의 sin (π 로 암기)】\n\n'
            '  θ      π/6   π/4   π/3   π/2   2π/3\n'
            '       (30°) (45°) (60°) (90°) (120°)\n'
            '  sinθ   1/2  √2/2  √3/2   1    √3/2\n\n'
            '문제의 끼인각은 거의 항상 위 값이다.\n'
            '“2 rad” 같은 표기는 쓰지 않는다.',

        '【4. 이등변·부채꼴 속 삼각형】\n\n'
            '두 변의 길이가 모두 r 이고\n'
            '끼인각이 θ 이면\n\n'
            '  S = ½ r · r · sin θ = ½ r² sin θ\n\n'
            '같은 r, θ 의 부채꼴 넓이는 ½ r² θ.\n'
            '0 < θ < π 이면 sinθ < θ 이므로\n\n'
            '  (이등변 삼각형) < (부채꼴)\n\n'
            '현 AB 가 호 AB 보다 짧기 때문이다.',

        '__DIAGRAM:tri_vs_sector__',

        '【5. 예제】\n\n'
            '예1) a=6, b=6, C=π/3\n'
            '  sin(π/3)=√3/2\n'
            '  S = ½·6·6·(√3/2) = 9√3\n\n'
            '예2) a=4, b=5, C=π/2\n'
            '  sin(π/2)=1\n'
            '  S = ½·4·5·1 = 10\n\n'
            '예3) a=8, b=6, C=π/6\n'
            '  sin(π/6)=1/2\n'
            '  S = ½·8·6·(1/2) = 12\n\n'
            '예4) a=3, b=4, C=2π/3\n'
            '  sin(2π/3)=√3/2\n'
            '  S = ½·3·4·(√3/2) = 3√3',

        '【6. 풀이 순서】\n\n'
            '① 두 변 a, b 와 끼인각 C 확인\n'
            '② C 가 도(°)이면 π 로 바꾸거나\n'
            '   sin 특수각 표를 쓴다\n'
            '③ sin C 값을 넣는다\n'
            '④ S = ½ab sinC 계산·약분\n\n'
            '【한눈에】\n'
            '  S = ½ ab sin C\n'
            '  이등변: ½ r² sin θ\n'
            '  각 표기: π/6, π/4, π/3, …\n\n'
            '「연산시작」으로 연습!',
      ];
    } else if (levelId == 'H-GEO-04') {
      // 사인법칙 — 표기 → 넓이 증명 → 공식 → 외접원 → 예시 (초보자 인과 흐름)
      return [
        '【1. 무엇을 배우나?】\n\n'
            '삼각형에서\n'
            '  “각이 크면 맞은편 변도 길다”\n'
            '는 느낌은 맞지만, 숫자로 쓰려면\n'
            '각과 변을 정확히 잇는 식이 필요합니다.\n\n'
            '사인법칙은 바로 그 식입니다.\n\n'
            '  a / sin A = b / sin B = c / sin C\n\n'
            '뜻: 대변 길이 ÷ (그 각의 사인) 값이\n'
            '세 꼭짓점 모두에서 같다.\n\n'
            '→ 한 쌍(각+대변)을 알면\n'
            '  다른 쌍의 길이(또는 각)를 구할 수 있다.',

        '【2. 표기 약속 (대변)】\n\n'
            '꼭짓점 A, B, C\n'
            '각: ∠A, ∠B, ∠C\n'
            '대변: a, b, c  (각의 맞은편 변)\n\n'
            '  a = BC  ←  ∠A 의 맞은편\n'
            '  b = CA  ←  ∠B 의 맞은편\n'
            '  c = AB  ←  ∠C 의 맞은편\n\n'
            '항상 “각 ↔ 맞은편 변”만 짝지으면 됩니다.\n'
            '  ∠A ↔ a ,  ∠B ↔ b ,  ∠C ↔ c',

        '__DIAGRAM:sine_asa__',

        '【3. 증명 ① — 넓이로 연결하기】\n\n'
            '핵심 아이디어:\n'
            '  같은 삼각형 넓이를\n'
            '  서로 다른 두 변·각으로 쓰면\n'
            '  그 두 식이 같아야 한다.\n\n'
            '① 밑변 c, 높이 h 를 쓰면\n'
            '     넓이 S = (1/2) · c · h\n\n'
            '② 한편, 꼭짓점 A 에서 본 높이 h 는\n'
            '     h = b · sin A\n'
            '   (sin A = h/b 이므로)\n\n'
            '③ 따라서\n'
            '     S = (1/2) · b · c · sin A\n\n'
            '같은 방법으로\n'
            '  S = (1/2) · a · c · sin B\n'
            '  S = (1/2) · a · b · sin C\n\n'
            '넓이는 하나이므로 등식!',

        '__DIAGRAM:sine_area__',

        '【4. 증명 ② — 사인법칙 식 얻기】\n\n'
            '(1/2)bc sin A = (1/2)ac sin B\n'
            '양변에 2를 곱하면\n'
            '  bc sin A = ac sin B\n\n'
            '양변을 ac 로 나누면 (a,c ≠ 0)\n'
            '  (b/a) sin A = sin B\n'
            '정리하면\n'
            '  a / sin A = b / sin B\n\n'
            '같은 식으로 c, ∠C 까지 이으면\n\n'
            '  a / sin A = b / sin B = c / sin C\n\n'
            '【인과 정리】\n'
            '  넓이 등식\n'
            '    → (1/2)bc sin A = (1/2)ac sin B\n'
            '    → a : b = sin A : sin B\n'
            '    → a/sin A = b/sin B\n\n'
            '“각의 사인 비 = 대변 길이 비”',

        '【5. 왜 두 각+한 변이면 풀리나?】\n\n'
            '① 내각의 합 180°\n'
            '   두 각을 알면 나머지 각도 결정\n'
            '② 사인법칙\n'
            '   a/sin A = b/sin B\n'
            '   → 한 변과 그 대각을 알면\n'
            '     다른 대변을 구할 수 있음\n\n'
            '예: ∠A, ∠B, 변 a 를 알면\n'
            '  · C = 180°−A−B  (각 완성)\n'
            '  · b = a · sin B / sin A\n'
            '  · c = a · sin C / sin A\n\n'
            '합동(ASA/AAS)으로 “모양이 유일”하고,\n'
            '사인법칙이 그 유일한 길이를 계산합니다.',

        '【6. 외접원 형태 a = 2R sin A】\n\n'
            '세 꼭짓점을 지나는 원 = 외접원\n'
            '반지름을 R 이라 하면 (한 삼각형에서 상수)\n\n'
            '  a / sin A = 2R\n'
            '  (즉 a = 2R · sin A)\n\n'
            '같은 이유로\n'
            '  b = 2R · sin B ,  c = 2R · sin C\n\n'
            'R 이 공통이므로\n'
            '  a/sin A = b/sin B = c/sin C = 2R\n\n'
            '【스케치 증명】 현과 중심각\n'
            '  외접원에서 현 BC = a 에 대한\n'
            '  중심각이 2A (원주각의 2배)이면\n'
            '  a = 2 R sin A.\n'
            '  (또는 지름을 빗변으로 둔 직각삼각형)\n\n'
            '외접원 넓이 = πR²',

        '__DIAGRAM:sine_circum__',

        '【7. 예제】\n\n'
            '예 1) a=10, ∠A=30°, ∠B=45° 일 때 b?\n\n'
            '  ① C = 180°−30°−45° = 105°\n'
            '  ② a/sin A = b/sin B\n'
            '     10 / sin 30° = b / sin 45°\n'
            '     10 / (1/2) = b / (√2/2)\n'
            '     20 = b · √2\n'
            '     b = 20/√2 = 10√2\n\n'
            '예 2) a=6, ∠A=30° 일 때 외접원 반지름 R?\n'
            '  a/sin A = 2R\n'
            '  6 / (1/2) = 2R → 12 = 2R → R=6\n'
            '  넓이 πR² = 36π',

        '【8. 한눈에 정리】\n\n'
            '① 표기: a↔A, b↔B, c↔C\n'
            '② 넓이 S = (1/2)bc sin A = …\n'
            '③ 사인법칙\n'
            '     a/sin A = b/sin B = c/sin C (= 2R)\n'
            '④ 풀이 순서\n'
            '     각 두 개 → 나머지 각\n'
            '     → a/sin A = b/sin B 로 변\n'
            '⑤ 외접원: a = 2R sin A\n\n'
            '「연산시작」으로 연습해 봅시다.',
      ];
    } else if (levelId == 'H-GEO-05') {
      // 코사인법칙 — 피타고라스 일반화 + 수선/좌표 증명 + 도형
      return [
        '【1. 무엇을 배우나?】\n\n'
            '직각삼각형에서는\n'
            '  (빗변)² = (두 변)² 의 합\n'
            '  → 피타고라스 정리\n\n'
            '예각·둔각 삼각형에도\n'
            '“변 세 개 + 한 각”을 잇는 식이 필요합니다.\n\n'
            '코사인법칙:\n\n'
            '  c² = a² + b² − 2ab cos C\n\n'
            '(같은 꼴로 a², b² 식도 있음)\n\n'
            '해석:\n'
            '  a² + b² 에 “끼인각 C 의 cos 보정”을\n'
            '  빼 준 것이 대변 c 의 제곱.',

        '__DIAGRAM:cosine_formula__',

        '【2. 피타고라스와의 연결】\n\n'
            '∠C = 90° 이면 cos 90° = 0 이므로\n'
            '  c² = a² + b² − 0 = a² + b²\n'
            '  → 피타고라스 정리로 돌아온다.\n\n'
            '【각이 예각·둔각일 때 부호】\n'
            '  · 예각: cos C > 0\n'
            '    −2ab cos C < 0 → c² < a²+b²\n'
            '  · 둔각: cos C < 0\n'
            '    −2ab cos C > 0 → c² > a²+b²\n\n'
            '각의 크기(예각/둔각)가\n'
            '대변 길이의 길고 짧음에 그대로 반영됩니다.',

        '__DIAGRAM:cosine_pythag__',

        '【3. 증명 ① — 수선을 내려 피타고라스】\n\n'
            '△ABC 에서 꼭짓점 C 에서\n'
            '변 AB 가 아닌, 한 변에 수선을 내리는 방법.\n'
            '(여기선 C 를 기준으로 두 변 CA, CB 를 본다)\n\n'
            '그림: 꼭짓점 C 에서 대변 c(=AB) 쪽으로\n'
            '수선 CH = h 를 내린다.\n'
            '(H 는 AB 위의 발)\n\n'
            '① AH = b cos A 꼴의 분할이 생기지만,\n'
            '   가장 읽기 쉬운 배치는 다음 좌표 증명.',

        '__DIAGRAM:cosine_altitude__',

        '【4. 증명 ② — 좌표로 깔끔하게】\n\n'
            '도형을 좌표평면에 놓는다.\n\n'
            '  · 점 C 를 원점 (0, 0)\n'
            '  · 점 A 를 x축 위 (b, 0)\n'
            '    (변 CA = b)\n'
            '  · 점 B 를\n'
            '      (a cos C , a sin C)\n'
            '    (변 CB = a, ∠C 가 끼인각)\n\n'
            '대변 c = 선분 AB 의 길이이므로\n'
            '거리 공식:\n\n'
            '  c² = (b − a cos C)² + (0 − a sin C)²\n'
            '     = b² − 2ab cos C + a² cos² C\n'
            '       + a² sin² C\n'
            '     = b² − 2ab cos C\n'
            '       + a² (cos² C + sin² C)\n'
            '     = a² + b² − 2ab cos C\n\n'
            '(항등식 cos²+sin² = 1 사용)\n\n'
            '【인과】\n'
            '  좌표 배치\n'
            '    → AB 거리 제곱 전개\n'
            '    → cos²+sin²=1 로 정리\n'
            '    → c² = a² + b² − 2ab cos C',

        '【5. 세 가지 쓰기 형태】\n\n'
            '대변이 어느 각의 맞은편이냐에 따라:\n\n'
            '  a² = b² + c² − 2bc cos A\n'
            '  b² = a² + c² − 2ac cos B\n'
            '  c² = a² + b² − 2ab cos C\n\n'
            '각을 구할 때는 역으로 정리:\n\n'
            '  cos C = (a² + b² − c²) / (2ab)\n\n'
            '【언제 쓰나】\n'
            '  · SAS: 두 변 + 끼인각 → 대변 길이\n'
            '  · SSS: 세 변 → 한 각 (cos 역이용)\n\n'
            '비교:\n'
            '  사인법칙 → 각·대변 “비율”\n'
            '  코사인법칙 → 변² 과 cos “직접 연결”',

        '【6. 예제】\n\n'
            '예 1) a=3, b=4, ∠C=90°\n'
            '  c² = 9+16 − 2·3·4·0 = 25\n'
            '  c = 5  (피타고라스)\n\n'
            '예 2) a=3, b=4, ∠C=60°, cos60°=1/2\n'
            '  c² = 9+16 − 2·3·4·(1/2)\n'
            '     = 25 − 12 = 13\n'
            '  c = √13\n\n'
            '예 3) a=5, b=5, c=6 일 때 cos C\n'
            '  cos C = (25+25−36)/(2·5·5)\n'
            '        = 14/50 = 7/25',

        '【7. 한눈에 정리】\n\n'
            '① c² = a² + b² − 2ab cos C\n'
            '② ∠C=90° → 피타고라스\n'
            '③ 증명: C를 원점, 거리 공식 전개\n'
            '④ SAS → 대변 / SSS → 각\n'
            '⑤ cos C = (a²+b²−c²)/(2ab)\n\n'
            '「연산시작」으로 연습합시다.',
      ];
    } else if (levelId == 'H-GEO-53') {
      return [
        '【1. 상호관계 핵심】\n\n'
            '모든 각 θ (정의되는 곳)에서\n\n'
            '  sin²θ + cos²θ = 1\n\n'
            '  tan θ = sin θ / cos θ\n'
            '  (cos θ ≠ 0)\n\n'
            '이로부터\n'
            '  1 + tan²θ = 1/cos²θ\n'
            '  1 + cot²θ = 1/sin²θ',
        '【2. 특수각 표 (0°~90°)】\n\n'
            'θ     0    30°   45°   60°   90°\n'
            '     0   π/6   π/4   π/3   π/2\n'
            'sin  0   1/2  √2/2  √3/2   1\n'
            'cos  1  √3/2  √2/2   1/2   0\n'
            'tan  0  1/√3   1    √3   없음\n\n'
            '암기: sin 은 0→1, cos 은 1→0',
        '【3. 사분면 부호】\n\n'
            '  제1: sin+, cos+, tan+\n'
            '  제2: sin+, cos−, tan−\n'
            '  제3: sin−, cos−, tan+\n'
            '  제4: sin−, cos+, tan−\n\n'
            '예) 150°=5π/6 (2사분면)\n'
            '  sin=1/2, cos=−√3/2',
        '【4. 관계로 값 구하기】\n\n'
            'sin θ = 3/5 (예각) 이면\n'
            '  cos²θ = 1 − (3/5)² = 16/25\n'
            '  cos θ = 4/5\n'
            '  tan θ = (3/5)/(4/5) = 3/4\n\n'
            '예각이 아니면 사분면 부호 반영',
        '【5. 자주 쓰는 변형】\n\n'
            '  cos θ = sin(π/2 − θ)\n'
            '  sin θ = cos(π/2 − θ)\n'
            '  sin(π − θ) = sin θ\n'
            '  cos(π − θ) = −cos θ\n'
            '  tan(π − θ) = −tan θ',
        '【6. 요약】\n\n'
            '✓ sin²+cos²=1 이 기본\n'
            '✓ 특수각 표 + 사분면 부호\n'
            '✓ tan = sin/cos\n\n'
            '「연산시작」으로 연습합시다.',
      ];
    } else if (levelId == 'H-GEO-54') {
      return [
        '【1. 삼각함수 방정식이란】\n\n'
            'sin, cos, tan 이 들어간 등식을\n'
            '만족하는 각 x 를 찾는 것.\n\n'
            '해가 주기적으로 무한히 많으므로\n'
            '보통 구간을 제한합니다.\n'
            '  예: 0 ≤ x < 2π',
        '【2. sin x = k 형】\n\n'
            '|k|≤1 일 때만 실수해.\n\n'
            '기준각 α (0≤α≤π/2, sin α=|k|)\n'
            '  k>0: x = α,  π−α  (+2nπ)\n'
            '  k<0: x = π+α, 2π−α (+2nπ)\n'
            '  k=0: x = nπ\n'
            '  k=±1: x = π/2 + 2nπ 등\n\n'
            '예) sin x = 1/2\n'
            '  → x = π/6, 5π/6  (0≤x<2π)',
        '【3. cos x = k 형】\n\n'
            '  k>0: x = ±α + 2nπ\n'
            '  k<0: x = ±(π−α) + 2nπ\n'
            '  (α = arccos|k|)\n\n'
            '예) cos x = 1/2\n'
            '  → x = π/3, 5π/3  (0≤x<2π)\n\n'
            '예) cos x = 0\n'
            '  → x = π/2, 3π/2',
        '【4. tan x = k 형】\n\n'
            '주기가 π 이므로\n'
            '  x = α + nπ\n'
            '(α = arctan k, −π/2<α<π/2)\n\n'
            '예) tan x = 1\n'
            '  → x = π/4 + nπ\n'
            '  0≤x<2π: π/4, 5π/4\n\n'
            '점근선( cos=0 )에서는 해 없음',
        '【5. 변형 후 풀기】\n\n'
            '① 2 sin x − 1 = 0\n'
            '   → sin x = 1/2\n'
            '② sin x = cos x\n'
            '   → tan x = 1 (cos≠0)\n'
            '③ sin²x = 1\n'
            '   → sin x = ±1\n\n'
            '구간 안의 모든 해를 빠짐없이',
        '【6. 요약】\n\n'
            '✓ |sin|,|cos|≤1 조건 확인\n'
            '✓ 기준각 → 사분면·주기 확장\n'
            '✓ tan 은 주기 π\n'
            '✓ 지정 구간의 해만 답으로\n\n'
            '「연산시작」으로 연습합시다.',
      ];
    } else if (levelId == 'H-GEO-06' ||
        levelId == 'H-GEO-07' ||
        levelId == 'H-GEO-08' ||
        levelId == 'H-GEO-09' ||
        levelId == 'H-GEO-10' ||
        levelId == 'H-GEO-11') {
      return _trigSinGraphTheoryPages(levelId);
    } else if (levelId == 'H-GEO-12' ||
        levelId == 'H-GEO-13' ||
        levelId == 'H-GEO-14' ||
        levelId == 'H-GEO-15' ||
        levelId == 'H-GEO-16' ||
        levelId == 'H-GEO-17') {
      return _trigCosGraphTheoryPages(levelId);
    } else if (levelId == 'H-GEO-18' ||
        levelId == 'H-GEO-19' ||
        levelId == 'H-GEO-20' ||
        levelId == 'H-GEO-21') {
      return _trigTanGraphTheoryPages(levelId);
    } else if (levelId == 'H-GEO-22') {
      return [
        '【수직선 위 두 점 사이의 거리】\n\n수직선에서 점 A, B의 좌표가 각각 a, b일 때\n\nAB = |b − a|\n\n의미: 좌표가 큰 쪽에서 작은 쪽을 빼고 절댓값을 취합니다.',
        '【계산 순서】\n\n1. 두 좌표의 차 b − a 계산\n2. 절댓값 |b − a| 구하기\n\n예: A(−3), B(5) → 5−(−3)=8 → AB=8\n예: A(7), B(2) → 2−7=−5 → |−5|=5',
        '【주의】\n\n• 좌표 순서와 관계없이 거리는 같음: |a−b| = |b−a|\n• 같은 좌표면 거리 0\n\n검증: 수직선에 눈금으로 두 점 사이 간격 확인.',
      ];
    } else if (levelId == 'H-GEO-23') {
      return [
        '【두 점 사이의 거리 공식】\n\n좌표평면에서 A(x₁, y₁), B(x₂, y₂)일 때\n\nd = √{(x₂−x₁)² + (y₂−y₁)²}\n\n의미: x·y 방향 차이를 직각삼각형의 두 변으로 보고 빗변 길이를 구합니다.',
        '【계산 순서】\n\n1. Δx = x₂−x₁, Δy = y₂−y₁\n2. d² = Δx² + Δy²\n3. d = √d² (완전제곱이면 정수)\n\n예: A(1,2), B(4,6) → Δx=3, Δy=4 → d=√(9+16)=5',
        '【자주 나오는 형태】\n\n• 가로·세로 차이가 3-4-5, 5-12-13 등 피타고라스 수 → 정수 거리\n• 그 외 √n 형태\n\n검증: 거리는 항상 0 이상, A=B이면 0.',
      ];
    } else if (levelId == 'H-GEO-24') {
      return [
        '【미지 좌표가 있는 거리 → 이차방정식】\n\n'
            '좌표에 문자(예: a)가 있고 거리 d가 주어지면\n\n'
            '  (x₂−x₁)² + (y₂−y₁)² = d²\n\n'
            '전개하면 a에 대한 이차방정식\n'
            '  A a² + B a + C = 0\n'
            '이 됩니다.\n\n'
            '이차방정식이므로 실근이 최대 2개.\n'
            '둘 다 정수이면 “어느 한 값”만 답으로 쓰기 모호합니다.',
        '【정수 해가 2개일 때 — 합·곱】\n\n'
            '이 레벨에서는 정수 해가 2개이면\n'
            '  · 두 정수의 합  또는\n'
            '  · 두 정수의 곱\n'
            '을 묻습니다. (단일정답 보장)\n\n'
            '【근과 계수의 관계】 A a² + B a + C = 0 (A≠0)\n'
            '  두 근의 합 = −B/A\n'
            '  두 근의 곱 = C/A\n\n'
            '중간에 인수분해가 안 되어도\n'
            '합·곱은 계수만으로 바로 계산할 수 있습니다.',
        '【예제 1 — 합】\n\n'
            '두 점 (2a, 2), (4, a), 거리 √5\n\n'
            'Δx = 4−2a, Δy = a−2\n'
            '(4−2a)²+(a−2)² = 5\n'
            '4(2−a)²+(a−2)² = 5\n'
            '5(a−2)² = 5 → (a−2)² = 1\n'
            '또는 전개: 5a²−20a+15=0 → a²−4a+3=0\n'
            '(a−1)(a−3)=0 → a=1 또는 3\n\n'
            '합 = 1+3 = 4\n'
            'Vieta: 합 = −(−4)/1 = 4 (인수분해 없이도 동일)',
        '【예제 2 — 곱 · 인수분해 없이】\n\n'
            '두 점 (−c+5, 1), (2, 2c), 거리 5\n\n'
            'Δx = 2−(−c+5) = c−3\n'
            'Δy = 2c−1\n'
            '(c−3)²+(2c−1)² = 25\n'
            'c²−6c+9 + 4c²−4c+1 = 25\n'
            '5c²−10c−15 = 0\n'
            'c²−2c−3 = 0\n\n'
            '곱 = −3 (상수/이차 = −3/1)\n'
            '실제로 근 c=3, c=−1 → 곱=−3\n\n'
            '【예제 3 — 정수 1개】\n'
            '이차를 풀었을 때 정수 근이 하나뿐이면\n'
            '그 값을 답으로 씁니다.\n'
            '(다른 근이 무리수이면 정수 조건으로 제외)\n\n'
            '검증: 구한 값을 좌표에 대입 → 거리 일치 확인.',
      ];
    } else if (levelId == 'H-GEO-25') {
      return [
        '【축 위의 점과 등거리】\n\n'
            '두 점 A, B가 x축(또는 y축) 위의 점 P와 같은 거리에 있을 때,\n'
            'PA = PB ⟺ P는 선분 AB의 수직이등분선 위에 있음.',
        '【x축 위 점 P(p, 0)】\n\n'
            '(p−x₁)² + y₁² = (p−x₂)² + y₂²\n\n'
            '전개·정리:\n'
            '  p = (x₂² − x₁² + y₂² − y₁²) / {2(x₂ − x₁)}\n\n'
            '【y축 위 점 P(0, q)】\n\n'
            'x₁² + (q−y₁)² = x₂² + (q−y₂)²\n\n'
            '  q = (x₂² − x₁² + y₂² − y₁²) / {2(y₂ − y₁)}\n\n'
            '※ y² 항 부호: +y₂² − y₁² (헷갈리기 쉬움)',
        '【예제】\n\n'
            'A(0, 3), B(4, 1), P는 x축 위\n'
            'p = (16−0 + 1−9) / {2(4−0)} = (16−8)/8 = 1\n'
            'P(1, 0)\n\n'
            '검증: PA²=(1−0)²+9=10, PB²=(1−4)²+1=10 ✓\n\n'
            '의미: 수직이등분선 ∩ 축.\n'
            'y좌표가 같으면 p는 중점의 x.',
      ];
    } else if (levelId == 'H-GEO-26') {
      return [
        '【AP + BP 최솟값 — 대칭이동】\n\n점 P가 직선(보통 x축) 위를 움직일 때 AP+BP의 최솟값.\n\n핵심: 한 점을 직선에 대해 대칭이동하면\n"꺾인 경로"가 "직선 거리"로 바뀝니다.',
        '【x축 위 P일 때】\n\nA(x₁,y₁) → A′(x₁,−y₁) (x축 대칭)\n\n최솟값 = A′B = √{(x₂−x₁)² + (y₂+y₁)²}\n\n등호 성립: A′, B, P가 일직선 위 (반사 법칙과 동일).',
        '【예】\nA(1,2), B(7,4), P는 x축 위\nA′(1,−2) → A′B = √(6²+6²) = 6√2\n\n검증: P가 A′B와 x축 교점일 때 AP+BP = A′B.',
      ];
    } else if (levelId == 'H-GEO-27') {
      return [
        '【AP² + BP² 최솟값 — 이차함수】\n\nP가 x축 위 (t,0)일 때\nf(t) = (t−x₁)²+y₁² + (t−x₂)²+y₂²\n\n= 2t² − 2(x₁+x₂)t + (x₁²+y₁²+x₂²+y₂²)',
        '【최솟값 구하기】\n\n이차함수 f(t)의 꼭짓점 t = (x₁+x₂)/2\n\n최솟값 = (x₁−x₂)²/2 + y₁² + y₂²\n\n예: A(a,4), B(2,−a) → t=(a+2)/2, 최솟값 = (a−2)²/2 + 16 + a²',
        '【y축 위 P(0,t)】\n\nf(t) = x₁²+(t−y₁)² + x₂²+(t−y₂)²\n꼭짓점 t = (y₁+y₂)/2\n\n의미: "거리 제곱의 합"은 미분 없이 꼭짓점 공식으로 처리.\n검증: 꼭짓점 t를 대입해 f(t) 계산.',
      ];
    } else if (levelId == 'H-GEO-66') {
      return [
        '【1. 무엇을 보나 · 수직선 내분】\n\n'
            '수직선 위 서로 다른 두 점 A, B.\n'
            '그 사이(선분 위)에 점 P를 두어\n'
            '  AP : PB = m : n\n'
            '이 되게 하는 것이 내분점입니다.\n\n'
            '이미지: A───P──────B\n'
            'm 칸 : n 칸 느낌 (전체 m+n 등분).',
        '【2. 왜 그 위치인가】\n\n'
            'P는 A에서 B 쪽으로\n'
            '전체 거리의 m/(m+n) 만큼 이동한 곳.\n\n'
            '한 줄 식 (1차원):\n'
            '  P = (n·A + m·B) / (m+n)\n\n'
            '맞은편 비를 곱한다:\n'
            '  A에 n, B에 m → 합 m+n 으로 나눔.\n'
            'm=n=1 이면 정가운데(중점).',
        '【3. 예제】\n\n'
            'A(2), B(8), m:n=1:2\n'
            '  P = (2·2 + 1·8)/3 = 12/3 = 4\n\n'
            '검산: AP=2, PB=4 → 1:2 ✓\n'
            'P는 A에 더 가깝다 (m < n).',
        '【4. 점검 · 문제 시작】\n\n'
            '□ P가 A와 B 사이인가?\n'
            '□ 비 m:n 방향(AP:PB)이 맞나?\n'
            '□ 수직선에서 눈금을 세어 검산\n\n'
            '「문제 시작」에서 수직선을 터치해\n'
            'P 위치를 고르세요.',
      ];
    } else if (levelId == 'H-GEO-28' || levelId == 'H-GEO-29') {
      return [
        '【연결 · 수직선 → 좌표평면】\n\n'
            '기본1에서 본 1차원 내분을\n'
            'x좌표·y좌표에 각각 적용하면\n'
            '평면 위 내분점이 됩니다.\n\n'
            '예) 도로 표지, 중선 비 2:1,\n'
            '    중점(1:1 내분)도 같은 공식.',
        '【내분점 공식 · 기본2】\n\n'
            'A(x₁,y₁), B(x₂,y₂) 를 m:n 으로 내분하는 P\n'
            '(AP:PB = m:n)\n\n'
            '  P = ( (n·x₁ + m·x₂)/(m+n) ,\n'
            '        (n·y₁ + m·y₂)/(m+n) )\n\n'
            '기억 팁\n'
            '  · 분모 = 비의 합 m+n\n'
            '  · A 쪽에는 맞은편 비 n\n'
            '  · B 쪽에는 맞은편 비 m\n'
            '  · m:n = 1:2 이면 P는 A에 더 가깝다',
        '__DIAGRAM:internal_division_example__',
        '【기본 계산 순서】\n\n'
            '1. AP:PB = m:n 인지 문장에서 확인\n'
            '2. 공식에 (x₁,y₁), (x₂,y₂), m, n 대입\n'
            '3. 분모 m+n 으로 나누기\n\n'
            '예: A(2,4), B(8,10), m:n=1:2\n'
            '  P_x = (2·2 + 1·8)/3 = 12/3 = 4\n'
            '  P_y = (2·4 + 1·10)/3 = 18/3 = 6\n'
            '  → P(4, 6)\n\n'
            '검산: AP 쪽 짧고 PB 쪽 긴지 그림으로 확인.',
        // 개념 중간: 실험소 — 좌표·비를 바꿔 그래프 변화 관찰
        '__DIAGRAM:coord_lab_division__',
        '【중점과의 관계】\n\n'
            'm=n=1 이면\n'
            '  P = ((x₁+x₂)/2, (y₁+y₂)/2)\n'
            '→ 중점 공식과 똑같습니다.\n\n'
            '실험소에서 m=1, n=1 로 두면\n'
            'P가 선분 정중앙에 오는지 확인해 보세요.',
        if (levelId == 'H-GEO-29') ...[
          '【응용 — 방정식】\n\n'
              '좌표에 미지수 k 가 있고 P의 한 좌표가 주어지면\n'
              '공식 = 주어진 값 으로 일차방정식을 세웁니다.\n\n'
              '예: A(2, k), B(8, 10), 1:2 내분, P의 y=8\n'
              '  (2·k + 1·10)/3 = 8\n'
              '  2k + 10 = 24 → k = 7\n\n'
              '그래프에서 A·P·B 가 한 선분 위인지,\n'
              'P가 A와 B 사이인지 확인하세요.',
          '__DIAGRAM:internal_division_app_example__',
          '【계산 주의 · 같은 수로 검산】\n\n'
              '예: A(2,4), B(8,10), 1:2 내분.\n'
              '① 올바른 식: A에 2, B에 1. P=((4+8)/3, (8+10)/3)=(4,6).\n'
              '② 틀린 식: A에 1, B에 2. Pₓ=(2+16)/3=6 → 2:1로 뒤집힘.\n'
              '③ 분모를 빼면 좌표가 안 맞음. P는 선분 안이어야 함.\n\n'
              '다음: 외분은 분모 m−n, 점은 연장선 위.',
        ] else
          '【확인 · 실험】\n\n'
              '그림의 곡선 숫자 m, n 이 AP:PB 를 나타냅니다.\n'
              '실험소에서 m,n 을 키우거나 줄이면\n'
              'P가 A 쪽·B 쪽으로 어떻게 움직이는지 관찰하세요.\n\n'
              '다음 단계: 미지수가 있는 내분 방정식(Lv 응용).',
      ];
    } else if (levelId == 'H-GEO-30' || levelId == 'H-GEO-31') {
      return [
        '【연결 · 내분의 응용 = 외분】\n\n'
            '내분은 선분 “안”의 점.\n'
            '외분은 같은 비를 쓰되 선분을 연장한\n'
            '“바깥”의 점입니다.\n\n'
            '2022 교육과정에서 외분 성취기준은 빠졌지만\n'
            '내분 공식을 이해한 뒤 자연스럽게 확장합니다.',
        '【외분점 공식】\n\n'
            'A, B 를 m:n 으로 외분하는 P (AP:PB = m:n)\n\n'
            '  P = ( (−n·x₁ + m·x₂)/(m−n) ,\n'
            '        (−n·y₁ + m·y₂)/(m−n) )   (m≠n)\n\n'
            '내분과 비교\n'
            '  · 분모: m+n  →  m−n\n'
            '  · A 앞 부호: +n  →  −n\n'
            '  · 위치: 선분 안  →  연장선 밖',
        '【위치 감각】\n\n'
            '예: A(0,0), B(6,0), 3:1 외분\n'
            '  P_x = (−1·0 + 3·6)/(3−1) = 9\n'
            '  → P(9,0)  (B보다 오른쪽 바깥)\n\n'
            '점 순서 예\n'
            '  A — B — P   또는   P — A — B\n'
            'P는 결코 A와 B 사이에 오지 않습니다.',
        '__DIAGRAM:external_division_example__',
        '__DIAGRAM:coord_lab_division__',
        if (levelId == 'H-GEO-31') ...[
          '【응용 — 방정식】\n\n'
              '미지수가 있는 점과 P 조건으로 방정식을 세웁니다.\n\n'
              '예: A(2,k), B(8,4), 3:1 외분, P의 y=2\n'
              '  (−1·k + 3·4)/(3−1) = 2\n'
              '  (−k + 12)/2 = 2 → k = 8\n\n'
              '그래프: A–B 연장선 위의 P 위치를 확인하세요.',
          '__DIAGRAM:external_division_app_example__',
          '【내분 ↔ 외분 한 장 요약】\n\n'
              '          내분          외분\n'
              '위치    선분 안       연장선 밖\n'
              '분모    m+n           m−n\n'
              'A계수   +n            −n\n'
              '특수    1:1=중점      m=n 불가\n\n'
              '실험소에서 내분/외분 스위치를 바꿔 비교하세요.',
        ] else
          '【확인 · 실험】\n\n'
              '실험소에서 내분↔외분을 전환해 보세요.\n'
              '같은 m:n 이라도 P가 안↔밖으로 바뀝니다.\n\n'
              '다음: 외분 방정식 응용.',
      ];
    } else if (levelId == 'H-GEO-32' || levelId == 'H-GEO-33') {
      return [
        '【중점】\n\n두 점 A(x₁,y₁), B(x₂,y₂)의 중점 M은\n\nM = ((x₁+x₂)/2, (y₁+y₂)/2)\n\n의미: 선분 AB의 정중앙 점입니다. (1:1 내분과 같음)',
        '【기본 계산】\n\nx, y 좌표를 각각 더한 뒤 2로 나눕니다.\n\n예: A(2,4), B(8,10) → M(5, 7)',
        // 1:1 내분 = 중점 → 같은 실험소로 비 1:1 체험
        '__DIAGRAM:coord_lab_division__',
        '【응용】\n\n중점 좌표가 주어지면 (x₁+x₂)/2, (y₁+y₂)/2 로 연립해 미지수를 구합니다.\n직선 위 두 점이면 y=ax+b 관계를 함께 씁니다.\n\n검증: 구한 두 점의 중점이 주어진 M과 일치하는지 확인.\n'
            '실험소에서 m=n=1 로 두면 중점과 같습니다.',
      ];
    } else if (levelId == 'H-GEO-34' || levelId == 'H-GEO-35') {
      return [
        '【무게중심 (좌표)】\n\n△ABC의 꼭짓점 A(x₁,y₁), B(x₂,y₂), C(x₃,y₃)일 때\n\nG = ((x₁+x₂+x₃)/3, (y₁+y₂+y₃)/3)\n\n의미: 세 중선의 교점 = 세 꼭짓점 좌표의 산술평균.\n답은 좌표 전체 (x, y) 를 고르는 객관식입니다.',
        '【기본 계산】\n\nx, y 각각 세 꼭짓점을 더하고 3으로 나눕니다. (정확히 나누어떨어지는 경우만 출제)\n\n예: A(0,0), B(6,0), C(0,9)\nG_x = (0+6+0)/3 = 2\nG_y = (0+0+9)/3 = 3\n→ G(2, 3)\n\n그래프: 격자 눈금 1칸 = 좌표 1. A·B·C 위치와 축 숫자가 일치합니다.',
        '【풀이 팁】\n\n1. 공식으로 (x,y) 계산\n2. 그래프 탭에서 꼭짓점이 눈금에 맞는지 확인\n3. 보기의 좌표쌍 중 계산 결과와 같은 것을 고름\n\n검증: 3G = A+B+C 벡터 합과 같은지 확인.',
      ];
    } else if (levelId == 'H-GEO-36') {
      return [
        '【수직인 두 직선 · 기울기】\n\n기울기가 m₁, m₂인 두 직선이 수직 ⟺ m₁·m₂ = −1\n\n(하나가 수직선 x=상수이면 다른 하나는 수평선 y=상수)\n\n예: m₁=2 → m₂=−1/2,  m₁=−1 → m₂=1,  m₁=1/3 → m₂=−3',
        '【풀이 순서】\n\n1. 주어진 직선 ℓ: y = m x + b 에서 m₁ 확인\n2. m₂ = −1/m₁\n\n분수 기울기: m₁=a/b 이면 m₂ = −b/a\n\n그래프: 초록 ℓ과 주황 점선(수직 예시)이 m₁·m₂=−1 관계를 보여 줍니다.\n이 레벨은 기울기만 주관식으로 답합니다.',
        '【검증】\n\nm₁·m₂ = −1 인지 곱해 확인.\n예: (1/2)×(−2)=−1 ✓',
      ];
    } else if (levelId == 'H-GEO-37') {
      return [
        '【수직인 직선의 방정식】\n\nℓ: y = m₁x + b₁ 과 수직이고 점 P(x₀, y₀)를 지나는 직선:\n\n1. m₂ = −1/m₁\n2. y − y₀ = m₂(x − x₀)\n3. y = m₂x + b  로 정리 (b = y₀ − m₂ x₀)\n\n답은 y=… 형태를 고르는 4지 객관식입니다.',
        '【예제】\n\nℓ: y = (1/2)x + 1 , P(4, 3)\n\nm₂ = −2\n3 = −2·4 + b → b = 11\n→ y = −2x + 11\n\n검증: 기울기 곱 (1/2)×(−2)=−1, 점 대입 3=−8+11 ✓',
        '【그래프 보는 법】\n\n• 초록 실선 = 주어진 ℓ\n• 노란 점 = P\n• 주황 점선 = 수직 기울기 예시 (정답 직선과 절편이 다를 수 있음)\n\n절편 b는 계산으로 구하세요.',
      ];
    } else if (levelId == 'H-GEO-39') {
      return [
        // 1페이지: 넓은 예시 그래프 (d가 길게 보이도록)
        '__DIAGRAM:point_line_distance_intro__',
        '【공식 정리】\n\n직선 ax+by+c=0, 점 P(x₀,y₀)일 때\n\n'
            '    d = |ax₀ + by₀ + c| / √(a² + b²)\n\n'
            '• 분자 |ax₀+by₀+c| : 점이 직선에서 얼마나 벗어났는지\n'
            '• 분모 √(a²+b²) : 법선 방향으로 나누어 “실제 길이”\n'
            '• 결과 = 수선 PH의 길이 (d ≥ 0)\n\n'
            '앞 그림 예: ℓ: y+2=0, P(1,4)\n'
            '  d = |4+2|/1 = 6  (PH가 세로로 길게 보임)',
        '【y=ax+b 형】\n\nax − y + b = 0 으로 바꾼 뒤 위 공식 적용.\n\n'
            'd = |ax₀ − y₀ + b| / √(a²+1)\n\n'
            '예: y=x+2, P(0,0) → d = |0−0+2| / √2 = √2\n'
            '(거리가 작을 때는 그림에서 PH가 짧아 보일 수 있음)',
        '【역산 유형】\n\n거리 d가 주어지면 |ax₀+by₀+c| = d·√(a²+b²) 로 미지수 방정식.\n\n'
            '수평선 y=k → d=|y₀−k|\n'
            '수직선 x=k → d=|x₀−k|\n\n모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-40') {
      // 표준형 읽기: 중심·반지름
      return [
        '__DIAGRAM:circle_standard_intro__',
        '【원의 표준형】\n\n'
            '(x − a)² + (y − b)² = r²\n\n'
            '• 중심 C(a, b)\n'
            '• 반지름 r  (r > 0, 우변은 r²)\n\n'
            '부호 규칙 (가장 중요!)\n'
            '  (x − 2)² → a = 2\n'
            '  (x + 3)² = (x − (−3))² → a = −3\n'
            '  (y + 1)² → b = −1\n'
            '  y² = (y − 0)² → b = 0',
        '【읽는 순서】\n\n'
            '1. x 괄호에서 a 읽기 (부호 뒤집기)\n'
            '2. y 괄호에서 b 읽기\n'
            '3. 우변 = r² → r = √(우변)\n\n'
            '예: (x+1)²+(y-4)²=9\n'
            '  중심 (−1, 4), r = 3\n\n'
            '예: x²+(y-2)²=25\n'
            '  중심 (0, 2), r = 5\n\n'
            '모든 문항 4지선다.',
        // 실험소: 중심·반지름 조절
        '__DIAGRAM:coord_lab_circle__',
        '【자주 하는 실수】\n\n'
            '• (x+1)² 을 중심 x=1 로 읽음 → 틀림 (x=−1)\n'
            '• r²=9 인데 반지름을 9 로 씀 → r=3\n'
            '• r²=8 이면 r=√8=2√2 (완전제곱 인수 밖으로)\n\n'
            '실험소에서 h,k,r 을 바꿔 보며\n'
            '원의 위치·크기가 어떻게 변하는지 확인하세요.\n\n'
            '다음 레벨(H-GEO-41)에서는 반대로\n'
            '중심·r 이 주어지면 방정식을 씁니다.',
      ];
    } else if (levelId == 'H-GEO-41') {
      // 중심·r → 방정식 (+ 원점·축 통과)
      return [
        '__DIAGRAM:circle_reverse_intro__',
        '【중심·반지름 → 방정식】\n\n'
            '중심 C(a, b), 반지름 r 이면\n\n'
            '  (x − a)² + (y − b)² = r²\n\n'
            '작성 순서\n'
            '1. x 쪽: (x − a)  — a가 음수면 (x + |a|)\n'
            '2. y 쪽: (y − b)  — b가 음수면 (y + |b|)\n'
            '3. 우변: r²  (r 이 아니라 r의 제곱!)\n\n'
            '그림: 좌표평면 눈금과 중심 C(a,b)가 일치합니다.',
        '__DIAGRAM:coord_lab_circle__',
        '【원점·축을 지날 때】\n\n'
            '• 원점 O(0,0) 통과\n'
            '  r² = a² + b²\n'
            '  → (x−a)²+(y−b)² = a²+b²\n\n'
            '• x축과 만남 (교점 존재)\n'
            '  r ≥ |b|   (접하면 r = |b|)\n\n'
            '• y축과 만남\n'
            '  r ≥ |a|   (접하면 r = |a|)\n\n'
            '예: 중심 (3,4), 원점 통과\n'
            '  r²=9+16=25 → (x−3)²+(y−4)²=25\n\n'
            '실험소: r 을 키우면 축과 만나는지 관찰.',
        '【예제】\n\n'
            '중심 (1, −2), r=5\n'
            '→ (x−1)²+(y+2)²=25\n\n'
            '중심 (4,0), x축 점 (1,0) 통과\n'
            '→ r=|4−1|=3 → (x−4)²+y²=9\n\n'
            '중심 (2,−1), x축과 만나는 최소 원\n'
            '→ r=|−1|=1 → (x−2)²+(y+1)²=1\n\n'
            '모든 문항 4지선다. 그래프의 C 좌표를 확인하세요.',
      ];
    } else if (levelId == 'H-GEO-42') {
      // 전개형 → 표준형 (+ 원점·축)
      return [
        '__DIAGRAM:circle_expanded_intro__',
        '【전개형 → 표준형】\n\n'
            'x² + y² + Dx + Ey + F = 0\n\n'
            '완전제곱식으로 묶으면\n'
            '  (x + D/2)² + (y + E/2)² = (D/2)² + (E/2)² − F\n\n'
            '• 중심: (−D/2, −E/2)\n'
            '• r² = (D/2)² + (E/2)² − F\n'
            '• r² > 0 일 때만 원\n\n'
            '좌표평면에서 중심이 눈금과 일치하는지 확인.',
        '__DIAGRAM:coord_lab_circle__',
        '【원점·축과의 관계】\n\n'
            '• 원점 통과 ⇔ (0,0) 대입 성립 ⇔ F = 0\n'
            '  예: x²+y²−6x−8y=0 → 원점 통과\n'
            '      중심 (3,4), r=5\n\n'
            '• x축과 만남: r ≥ |b|  (b = 중심 y)\n'
            '• y축과 만남: r ≥ |a|  (a = 중심 x)\n\n'
            '접할 때(한 점)가 r의 최솟값.',
        '【완전제곱 풀이】\n\n'
            '예: x²+y²−4x+6y−3=0\n\n'
            'x²−4x → (x−2)²−4\n'
            'y²+6y → (y+3)²−9\n\n'
            '(x−2)²+(y+3)² = 16\n'
            '중심 (2, −3), r=4\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-43') {
      // k 조건·r·넓이
      return [
        '__DIAGRAM:circle_condition_intro__',
        '【k 가 있을 때 — 원이 되는 조건】\n\n'
            '예: x²+y²−6x+4y+k=0\n'
            '→ (x−3)²+(y+2)² = 13−k\n\n'
            '원이 되려면 r² > 0\n'
            '  13−k > 0 → k < 13\n\n'
            '• k = 13 → 점 (한 점)\n'
            '• k > 13 → 실수 해 없음 (원 아님)\n'
            '• 원일 때 k의 최대 정수 = 12',
        '__DIAGRAM:coord_lab_circle__',
        '【k 가 정해지면 r·넓이】\n\n'
            'k 값을 대입해 r² 계산 → r = √(r²)\n'
            '넓이 = π r²  (r² 그대로 쓰면 편함)\n\n'
            '예: k=4 → r²=9 → r=3, 넓이 9π\n'
            '예: k=2, r²=15 → r=√15, 넓이 15π\n\n'
            '주의: 넓이는 πr² 이므로 r² 값을 바로 계수로.\n'
            '실험소에서 r 을 키우면 원이 어떻게 커지는지 확인하세요.',
        '【r 의 최대·최소 (범위 주어짐)】\n\n'
            'r² 이 k 의 이차식이면\n'
            '주어진 k 구간에서 r²(또는 r) 의 최댓값.\n\n'
            '예: r² = k²−6k+8 , 0≤k≤3\n'
            '  k=0 → 8, k=3 → 5 → 최대 r=√8=2√2\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-44') {
      // 원과 직선의 관계1: d vs r / 판별식
      return [
        '【연결 · 원 + 직선】\n\n'
            '앞에서 원의 식과 점–직선 거리를 배웠습니다.\n'
            '이제 둘이 어떻게 만나는지(0·1·2점)를 판별합니다.\n\n'
            '핵심 아이디어: 중심에서 직선까지 거리 d 와\n'
            '반지름 r 을 비교하면 끝입니다.',
        '__DIAGRAM:circle_line_relation_intro__',
        '【원과 직선의 위치 관계】\n\n'
            '원 (x−α)²+(y−β)² = r² ,  직선 ℓ: ax+by+c = 0\n\n'
            '판별 방법 두 가지 (결과는 항상 같음)\n'
            '  ① 점과 직선 사이의 거리 (기하)\n'
            '  ② 연립 후 이차방정식의 판별식 (대수)',
        '【방법 ① 중심–직선 거리】\n\n'
            '중심 C(α,β) 에서 ℓ 까지 거리\n\n'
            '  d = |aα + bβ + c| / √(a²+b²)\n\n'
            '• d < r  → 서로 다른 두 점에서 만남 (할선)\n'
            '• d = r  → 한 점에서 만남 (접선)\n'
            '• d > r  → 만나지 않음\n\n'
            '그림: 주황 선 = ℓ, 노란 선 = 수선 CH, d = CH.\n'
            '원이 직선을 “가로지르는지 / 스치는지 / 안 닿는지”를\n'
            'd 와 r 의 대소로 읽습니다.',
        '【방법 ② 판별식】\n\n'
            '1. 직선에서 y(또는 x)를 풀어 원에 대입\n'
            '2. x(또는 y)에 대한 이차방정식 정리\n'
            '3. 판별식 D = B²−4AC\n\n'
            '• D > 0  → 서로 다른 두 실근 → 두 점\n'
            '• D = 0  → 중근 → 한 점(접함)\n'
            '• D < 0  → 실근 없음 → 만나지 않음\n\n'
            '①의 d≷r 과 ②의 D 부호는 대응됩니다.',
        '【예제 (거리)】\n\n'
            '원 x²+y²=25 ,  ℓ: 3x+4y−25=0\n\n'
            'd = |−25|/5 = 5 , r=5\n'
            'd = r → 접한다.\n\n'
            '【예제 (판별식)】\n\n'
            '원 x²+y²=4 , y=x+k 가 접할 때\n'
            '대입 2x²+2kx+k²−4=0, D=0 → k²=8\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-45') {
      return [
        '__DIAGRAM:circle_line_intersect_intro__',
        '【원과 직선의 교점 — 연립방정식】\n\n'
            '원과 직선이 만나는 점 = 두 방정식의 공통해\n\n'
            '풀이 순서\n'
            '1. 직선에서 y(또는 x)를 한 문자로 정리\n'
            '2. 원의 방정식에 대입\n'
            '3. 이차방정식 풀기 (인수분해·근의 공식)\n'
            '4. 구한 값을 직선에 넣어 다른 좌표 결정\n\n'
            '해가 2개 → 두 점, 1개 → 접점, 0개 → 만나지 않음',
        '【예제】\n\n'
            '원 x²+y²=25 , 직선 y=0\n'
            '→ x²=25 → x=±5\n'
            '교점 (5,0), (−5,0)\n\n'
            '원 (x−1)²+y²=4 , 직선 x=3\n'
            '→ (3−1)²+y²=4 → y=0\n'
            '접점 (3,0) 한 점\n\n'
            '원 x²+y²=5 , x+y−1=0\n'
            '→ y=1−x 대입 → (x−2)(x+1)=0\n'
            '교점 (2,−1), (−1,2)\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-46') {
      return [
        '__DIAGRAM:two_circles_relation_intro__',
        '【두 원의 위치 관계】\n\n'
            '원1: 중심 C₁, 반지름 r₁\n'
            '원2: 중심 C₂, 반지름 r₂\n'
            'd = |C₁C₂|  (두 중심 사이 거리)\n\n'
            'd 와 r₁, r₂ 를 비교합니다.\n'
            '(반드시 r₁ ≥ r₂ 로 두지 않아도 |r₁−r₂| 사용)',
        '【비교 기준】\n\n'
            '• d > r₁+r₂  → 만나지 않음 (외부)\n'
            '• d = r₁+r₂  → 외접 (한 점)\n'
            '• |r₁−r₂| < d < r₁+r₂  → 서로 다른 두 점\n'
            '• d = |r₁−r₂|  → 내접 (한 점)  (d>0)\n'
            '• d < |r₁−r₂|  → 만나지 않음 (내부)\n'
            '• d = 0  → 동심원 (r 다르면 만나지 않음)\n\n'
            '그림: 초록·파랑 원, 노란 선 = d',
        '【표준형 → 전개형】\n\n'
            '앞 문제(1~9): (x−a)²+(y−b)²=r² 표준형\n'
            '뒷 문제(10~): x²+y²+Dx+Ey+F=0 전개형\n'
            '  → 완전제곱으로 중심·r 구한 뒤 동일 비교\n\n'
            '중심 (−D/2, −E/2),\n'
            'r² = (D/2)²+(E/2)²−F\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-47') {
      return [
        '__DIAGRAM:two_circles_intersect_intro__',
        '【두 원의 교점 — 연립】\n\n'
            '두 원의 방정식\n'
            '  ①  x²+y²+D₁x+E₁y+F₁=0\n'
            '  ②  x²+y²+D₂x+E₂y+F₂=0\n\n'
            '풀이\n'
            '1. ①−② (또는 표준형끼리 전개 후 빼기)\n'
            '   → 공통현의 방정식 (일차식)\n'
            '2. 공통현을 한 원에 대입\n'
            '3. 이차방정식 풀 → 교점 좌표',
        '【예제】\n\n'
            'x²+y²=25  …①\n'
            '(x−6)²+y²=25  …②\n\n'
            '①−②: x²−(x−6)²=0\n'
            '→ 6(2x−6)=0 → x=3\n'
            '①에 대입: 9+y²=25 → y=±4\n'
            '교점 (3,4), (3,−4)\n\n'
            '팁: 전개형이면 ①−②가 곧바로 일차식.\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-48') {
      return [
        '__DIAGRAM:two_circles_chord_intro__',
        '【교점을 지나는 직선 = 공통현】\n\n'
            '두 원이 서로 다른 두 점에서 만나면\n'
            '그 두 교점을 잇는 직선이 있다.\n'
            '이 직선을 공통현 이라고 한다.\n\n'
            '구하는 방법 두 가지 (결과는 같음)\n'
            '  A. 교점 좌표를 구한 뒤 두 점으로 직선 작성\n'
            '  B. 가감법으로 x²·y² 소거 → 곧바로 직선',
        '【방법 B — 가감법 (핵심)】\n\n'
            '원 ①: x²+y²+D₁x+E₁y+F₁=0\n'
            '원 ②: x²+y²+D₂x+E₂y+F₂=0\n\n'
            '① − ② 를 하면\n'
            '  (D₁−D₂)x + (E₁−E₂)y + (F₁−F₂) = 0\n\n'
            '• x², y² 항이 빠진다\n'
            '• 남는 것은 일차식 = 직선의 방정식\n'
            '• 이 직선이 두 교점을 모두 지난다 (공통현)\n\n'
            '표준형끼리면 전개한 뒤 빼도 동일.',
        '【방법 A — 교점 이용】\n\n'
            '1. 공통현을 구하거나 대입으로 교점 2개 계산\n'
            '2. 두 점 (x₁,y₁), (x₂,y₂) 을 지나는 직선 공식\n\n'
            '가감법이 보통 더 빠르다.\n'
            '(교점의 좌표를 몰라도 직선 방정식만 필요하면 B)',
        '【예제】\n\n'
            '① x²+y²=25\n'
            '② (x−6)²+y²=25\n\n'
            '② 전개 후 ①−②:\n'
            '25 = 12x−11 → x=3\n'
            '→ 공통현 x=3\n\n'
            '실제로 교점 (3,4),(3,−4) 모두 x=3 위.\n\n'
            '기울기가 있는 예:\n'
            'x²+y²=5 와 (x−2)²+(y−2)²=5\n'
            '→ x+y−2=0\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-49') {
      // 원의 접선의 방정식1: 기울기 m 형태
      return [
        '__DIAGRAM:circle_tangent_slope_intro__',
        '【원의 접선 — 기울기 m】\n\n'
            '원 x²+y² = r² 에 접하고\n'
            '기울기가 m 인 직선을 구한다.\n\n'
            '직선 형태: y = mx + c\n'
            '목표: 접할 때 c 의 값\n\n'
            '핵심 아이디어\n'
            '  접한다 ⇔ 중심에서 직선까지 거리 d = r',
        '【유도 — 거리 공식】\n\n'
            'y = mx + c  →  mx − y + c = 0\n\n'
            '중심 C(0,0) 에서 거리\n'
            '  d = |c| / √(m²+1)\n\n'
            '접 조건 d = r:\n'
            '  |c| / √(1+m²) = r\n'
            '  |c| = r√(1+m²)\n'
            '  c = ± r√(1+m²)\n\n'
            '따라서 접선의 방정식\n'
            '  y = mx ± r√(1+m²)',
        '【공식 정리】\n\n'
            '① 원점 중심 x²+y²=r² , 기울기 m\n'
            '   y = mx ± r√(1+m²)\n\n'
            '② 접 조건 (y=mx+c, 원점 중심)\n'
            '   c² = r²(1+m²)\n\n'
            '③ 비원점 중심 (α,β), 반지름 r  ← 중요\n'
            '   y−β = m(x−α) ± r√(1+m²)\n\n'
            '• 원점 공식을 그대로 쓰면 안 된다\n'
            '• m 이 정해지면 평행 접선 2개\n'
            '• m=0 → 수평 접선 y = β ± r',
        '【예제 — 원점 / 비원점】\n\n'
            '【원점】 x²+y²=2 , m=1\n'
            '  y = x ± 2\n\n'
            '【원점】 x²+y²=4 , y=x+k 접\n'
            '  k² = 8\n\n'
            '【비원점】 (x−2)²+(y−1)²=9 , m=1\n'
            '  y−1 = (x−2) ± 3√2\n'
            '  → y = x−1 ± 3√2\n'
            '  (y=x±3√2 가 아님!)\n\n'
            '【비원점】 (x−2)²+(y+1)²=5 , m=2\n'
            '  y+1 = 2(x−2) ± 5\n'
            '  → y=2x 또는 y=2x−10\n\n'
            '모든 문항 4지선다 객관식.',
      ];
    } else if (levelId == 'H-GEO-50') {
      return [
        '【평행이동이란?】\n\n'
            '도형(또는 그래프)의 모양·크기는 그대로 두고\n'
            '위치만 일정한 방향으로 옮기는 것입니다.\n\n'
            '비유: 책상 위의 컵을 깨뜨리지 않고\n'
            '옆으로 밀기 → 모양 동일, 자리만 바뀜.\n\n'
            '좌표에서는 이동량 (a, b) 를 씁니다.\n'
            '  · a : x축 방향 (오른쪽 +, 왼쪽 −)\n'
            '  · b : y축 방향 (위 +, 아래 −)',
        '【규칙 정리】\n\n'
            '① 점\n'
            '  (x, y)  →  (x+a, y+b)\n\n'
            '② 그래프 y = f(x)\n'
            '  x축 +p, y축 +q  →  y = f(x−p) + q\n'
            '  · 오른쪽 p  →  식 안 x 를 (x−p)\n'
            '  · 왼쪽 p    →  y = f(x+p)\n'
            '  · 위 q / 아래 q → ±q\n\n'
            '③ 원 (x−α)²+(y−β)² = r²\n'
            '  중심만 (α+a, β+b) 로 이동, r 불변',
        '【풀이 방식】\n\n'
            '1. “무엇이 얼마나” 이동하는지 (a,b) 확인\n'
            '2. 점 → 좌표에 a,b 더하기\n'
            '3. 식 → y=f(x−p)+q 형태 만들기\n'
            '4. 원 → 중심 이동, 반지름 그대로\n'
            '5. 검증: 한 점을 대입해 이동 후 위치 확인',
        '【예제 1 — 점】\n\n'
            '점 (2, −1) 을 (3, −2) 만큼 이동\n'
            '→ (2+3, −1−2) = (5, −3)\n\n'
            '【예제 2 — 그래프】\n\n'
            'y=x² 을 오른쪽 2, 위 3\n'
            '→ y=(x−2)²+3\n\n'
            '【예제 3 — 원】\n\n'
            'x²+y²=4 을 (1, −2) 만큼\n'
            '→ 중심 (1,−2), r=2\n'
            '→ (x−1)²+(y+2)²=4\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-51') {
      return [
        '【대칭이동이란?】\n\n'
            '거울에 비친 것처럼 “접어 포개지는” 이동입니다.\n'
            '평행이동과 달리 방향·부호가 바뀝니다.\n\n'
            '자주 쓰는 네 가지\n'
            '  · x축 대칭\n'
            '  · y축 대칭\n'
            '  · 원점 대칭\n'
            '  · 직선 y=x 대칭',
        '【점의 대칭 — 한눈에】\n\n'
            '점 (x, y) 일 때\n\n'
            '  x축 대칭  →  (x, −y)   ← y만 부호 변경\n'
            '  y축 대칭  →  (−x, y)   ← x만 부호 변경\n'
            '  원점 대칭 →  (−x, −y)  ← 둘 다 변경\n'
            '  y=x 대칭  →  (y, x)    ← 좌표 교환\n\n'
            '팁: x축 대칭 두 번 = 제자리\n'
            '    y축 대칭 후 x축 대칭 = 원점 대칭',
        '【그래프·원의 대칭】\n\n'
            'y = f(x) 일 때\n'
            '  x축 대칭 → y = −f(x)\n'
            '  y축 대칭 → y = f(−x)\n'
            '  원점 대칭 → y = −f(−x)\n'
            '  y=x 대칭 → x = f(y) (역함수 그래프)\n\n'
            '원: 중심을 같은 규칙으로 옮기고 r 유지\n'
            '예: 중심 (2,1) 의 x축 대칭 → (2,−1)',
        '【풀이 방식】\n\n'
            '1. 대칭의 종류(축/원점/y=x) 확인\n'
            '2. 점이면 위 표 그대로 적용\n'
            '3. 식이면 f 에 − 또는 변수 부호 반영\n'
            '4. 원이면 중심만 대칭, r 그대로\n'
            '5. 검증: 원래 점 하나 대칭 후 식 만족 여부',
        '【예제】\n\n'
            '예1) (3,−2) 의 x축 대칭 → (3,2)\n\n'
            '예2) y=x²+1 의 x축 대칭\n'
            '  → y=−(x²+1)\n\n'
            '예3) (x−2)²+(y−1)²=4 의 x축 대칭\n'
            '  → (x−2)²+(y+1)²=4\n\n'
            '예4) y=√x 의 y축 대칭\n'
            '  → y=√(−x)\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId == 'H-GEO-52') {
      return [
        '【주기함수란?】\n\n'
            '같은 모양이 일정한 “간격”마다 반복되는 함수입니다.\n\n'
            '정의: 0이 아닌 상수 p 가 있어서\n'
            '  모든 x 에 대해  f(x+p) = f(x)\n'
            '이면 f 는 주기함수, p 는 주기.\n\n'
            '기본주기(최소 양의 주기):\n'
            '  양의 주기 중 가장 작은 값\n'
            '  (보통 문제에서 묻는 “주기”)',
        '【대표 함수의 기본주기】\n\n'
            '  sin x, cos x     →  2π\n'
            '  tan x, cot x     →  π\n'
            '  상수함수 y=c     →  임의의 p≠0 이 주기\n'
            '                      (기본주기는 보통 없음)\n\n'
            '확대·축소가 있으면\n'
            '  y = sin(bx), cos(bx)  →  2π/|b|\n'
            '  y = tan(bx)           →  π/|b|\n\n'
            '좌우·상하 이동(위상·수직)은 주기를 바꾸지 않음.',
        '【풀이 방식】\n\n'
            '1. 정의 f(x+p)=f(x) 로 “주기인지” 판별\n'
            '2. 기본형 sin/cos/tan 주기 암기\n'
            '3. 계수 b 가 있으면 2π/|b| 또는 π/|b|\n'
            '4. 합 f+g : 각 주기의 “최소공배수” 격으로 잡기\n'
            '5. 검증: f(x+p) 를 전개해 f(x) 와 같은지 확인\n\n'
            '주의: y=x, y=x² 등은 일반적으로 비주기',
        '【예제】\n\n'
            '예1) y=sin(2x)\n'
            '  기본주기 = 2π/2 = π\n\n'
            '예2) y=tan(3x)\n'
            '  기본주기 = π/3\n\n'
            '예3) y=cos(x/2)\n'
            '  기본주기 = 2π/(1/2) = 4π\n\n'
            '예4) y=sin x + cos x\n'
            '  = √2 sin(x+π/4) → 기본주기 2π\n\n'
            '예5) y=sin²x\n'
            '  = (1−cos 2x)/2 → 기본주기 π\n\n'
            '모든 문항 4지선다.',
      ];
    } else if (levelId.startsWith('H-GEO-')) {
      // 거리·내분·원 등: 위에서 처리되지 않은 H-GEO 공통 폴백
      return [
        '【고등 도형 · 개념 노트】\n\n'
            '이 레벨의 핵심 공식과 예제를\n'
            '문제 해설에서 함께 확인하세요.\n\n'
            '「연산시작」으로 연습합니다.',
      ];
    } else if (HighMatrixTheoryPages.hasTheory(levelId)) {
      return HighMatrixTheoryPages.pagesFor(levelId);
    } else if (HighComplexTheoryPages.hasTheory(levelId)) {
      return HighComplexTheoryPages.pagesFor(levelId);
    } else if (HighSequenceTheoryPages.hasTheory(levelId)) {
      return HighSequenceTheoryPages.pagesFor(levelId);
    }
    return ['이론 내용 준비 중'];
  }

  Future<void> _startTheoryProblems({
    String? typeId,
    int? roundCount,
    bool drill = false,
  }) async {
    setState(() {
      _showingTheory = false;
      _problemTypeId = typeId;
      _drillRound = drill;
      _roundCount = roundCount;
    });
    await _loadProblems();
  }

  bool _usesFunctionTypeSheet(String levelId) =>
      levelId == FunctionDefinitionPractice.levelId ||
      levelId == OneToOnePractice.levelId ||
      levelId == CorrespondencePractice.levelId ||
      levelId == ConstantFunctionPractice.levelId ||
      levelId == IdentityFunctionPractice.levelId ||
      levelId == CompositeFunctionPractice.levelId ||
      levelId == InverseFunctionPractice.levelId ||
      levelId == ReviewFunctionPractice.levelId ||
      DerivativePractice.handlesLevel(levelId) ||
      IntegralPractice.handlesLevel(levelId) ||
      AdvancedFunctionUnits.has(levelId);

  bool _usesQuadraticTypeDialog(String levelId) =>
      quadraticProblemTypesFor(levelId).length > 1;

  Future<void> _openQuadraticTypePicker() async {
    final selected = await showQuadraticProblemTypeDialog(
      context,
      levelId: _theoryLevelId,
    );
    if (!mounted || selected == null || selected.typeIds.isEmpty) return;
    final allIds = quadraticProblemTypesFor(
      _theoryLevelId,
    ).map((type) => type.id).toSet();
    final selectedIds = selected.typeIds.toSet();
    final allSelected =
        selectedIds.length == allIds.length && selectedIds.containsAll(allIds);
    await _startTheoryProblems(
      // 전체 유형은 typeId를 비워 기존 전체 생성 흐름을 사용한다.
      typeId: allSelected ? null : selected.typeIds.join(','),
    );
  }

  Map<String, ({int correct, int total})> _typeTallies() {
    final map = <String, ({int correct, int total})>{};
    final bool Function(String?) counts;
    if (DerivativePractice.handlesLevel(widget.levelId)) {
      counts = (typeId) =>
          DerivativePractice.countsForGate(widget.levelId, typeId);
    } else if (IntegralPractice.handlesLevel(widget.levelId)) {
      counts = (typeId) =>
          IntegralPractice.countsForGate(widget.levelId, typeId);
    } else {
      counts = switch (widget.levelId) {
        OneToOnePractice.levelId => OneToOnePractice.countsForGate,
        CorrespondencePractice.levelId => CorrespondencePractice.countsForGate,
        ConstantFunctionPractice.levelId =>
          ConstantFunctionPractice.countsForGate,
        IdentityFunctionPractice.levelId =>
          IdentityFunctionPractice.countsForGate,
        CompositeFunctionPractice.levelId =>
          CompositeFunctionPractice.countsForGate,
        InverseFunctionPractice.levelId =>
          InverseFunctionPractice.countsForGate,
        ReviewFunctionPractice.levelId => ReviewFunctionPractice.countsForGate,
        _ =>
          AdvancedFunctionUnits.byLevel(widget.levelId)?.countsForGate ??
              FunctionDefinitionPractice.countsForGate,
      };
    }
    for (final attempt in _attempts) {
      final id = attempt.problem.practiceTypeId;
      if (id == null || !counts(id)) continue;
      final previous = map[id];
      map[id] = (
        correct: (previous?.correct ?? 0) + (attempt.isCorrect ? 1 : 0),
        total: (previous?.total ?? 0) + 1,
      );
    }
    return map;
  }

  bool _blockTheoryAdvance() {
    // 개념문제는 학습 확인용입니다. 오답·미응답이어도 다음 개념으로
    // 이동할 수 있어야 하며, 필요한 경우 해설을 다시 확인할 수 있습니다.
    return false;
  }

  TheoryMcPage? _theoryMcForPage(List<String> pages, int index) {
    if (index < 0 || index >= pages.length) return null;
    return _theoryMcOverrides[index] ?? TheoryMcPage.tryParse(pages[index]);
  }

  TheoryMcPage? _currentTheoryMc() {
    final pages = _getTheoryPages(_theoryLevelId);
    return _theoryMcForPage(pages, _currentTheoryPage);
  }

  bool _currentTheoryConceptWrong() {
    final mc = _currentTheoryMc();
    final picked = _theoryMcPicked[_currentTheoryPage];
    return const {'H-FN-01', 'H-FN-02', 'H-FN-03'}.contains(_theoryLevelId) &&
        mc != null &&
        mc.badge.startsWith('개념문제') &&
        picked != null &&
        picked != mc.correctIndex;
  }

  void _retryCurrentTheoryConcept() {
    final current = _currentTheoryMc();
    if (current == null || !_currentTheoryConceptWrong()) return;
    final replacement = HighRationalTheoryPages.retryProblem(
      _theoryLevelId,
      _currentTheoryPage,
      previousStem: current.stem,
    );
    if (replacement == null) return;
    setState(() {
      _theoryMcOverrides[_currentTheoryPage] = replacement;
      _theoryMcPicked.remove(_currentTheoryPage);
      _theoryMcTab[_currentTheoryPage] = 0;
    });
  }

  Future<void> _openFunctionDefinitionPicker() async {
    final scores = ref
        .read(functionDefinitionProgressProvider)
        .read(_theoryLevelId);
    if (!mounted) return;
    final selected = await showModalBottomSheet<FunctionTypeSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A3A4A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        if (DerivativePractice.handlesLevel(_theoryLevelId)) {
          final types = DerivativePractice.typesFor(_theoryLevelId);
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: types,
            drillSourceIds: const [],
            groupLabel: '${types.length}개 유형',
            perTypeCount: DerivativePractice.perTypeCount,
            passCorrect: DerivativePractice.passCorrect,
            drillNote: '',
            fixedSessionCount: null,
            sessionMin: DerivativePractice.sessionMin,
            sessionMax: DerivativePractice.sessionMax,
            initialSessionCount: DerivativePractice.sessionCount,
            unlockHint: DerivativePractice.unlockHintFor(
              isAdvanced: _currentLevel?.isAdvanced ?? false,
            ),
          );
        }
        if (IntegralPractice.handlesLevel(_theoryLevelId)) {
          final types = IntegralPractice.typesFor(_theoryLevelId);
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: types,
            drillSourceIds: const [],
            groupLabel: '${types.length}개 유형',
            perTypeCount: IntegralPractice.perTypeCount,
            passCorrect: IntegralPractice.passCorrect,
            drillNote: '',
            fixedSessionCount: null,
            sessionMin: IntegralPractice.sessionMin,
            sessionMax: IntegralPractice.sessionMax,
            initialSessionCount: IntegralPractice.sessionCount,
            unlockHint: IntegralPractice.unlockHintFor(
              isAdvanced: _currentLevel?.isAdvanced ?? false,
            ),
          );
        }
        if (_theoryLevelId == OneToOnePractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: OneToOnePractice.types,
            drillSourceIds: OneToOnePractice.drillSourceIds,
            groupLabel: '여덟 유형',
            drillNote: ' 숫자 연습은 기존 여섯 유형의 수를 바꾼 문제이고 통과 기록에는 들어가지 않아.',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        if (_theoryLevelId == CorrespondencePractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: CorrespondencePractice.types,
            drillSourceIds: CorrespondencePractice.drillSourceIds,
            groupLabel: '여덟 유형',
            drillNote: ' 숫자 연습은 기존 여섯 유형의 수를 바꾼 문제이고 통과 기록에는 들어가지 않아.',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        if (_theoryLevelId == ConstantFunctionPractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: ConstantFunctionPractice.types,
            drillSourceIds: ConstantFunctionPractice.drillSourceIds,
            groupLabel: '여섯 유형',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        if (_theoryLevelId == IdentityFunctionPractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: IdentityFunctionPractice.types,
            drillSourceIds: IdentityFunctionPractice.drillSourceIds,
            groupLabel: '다섯 유형',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        if (_theoryLevelId == CompositeFunctionPractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: CompositeFunctionPractice.types,
            drillSourceIds: CompositeFunctionPractice.drillSourceIds,
            groupLabel: '일곱 유형',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        if (_theoryLevelId == InverseFunctionPractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: InverseFunctionPractice.types,
            drillSourceIds: InverseFunctionPractice.drillSourceIds,
            groupLabel: '여섯 유형',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        if (_theoryLevelId == ReviewFunctionPractice.levelId) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: ReviewFunctionPractice.types,
            drillSourceIds: ReviewFunctionPractice.drillSourceIds,
            groupLabel: '여섯 유형',
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        final advancedUnit = AdvancedFunctionUnits.byLevel(_theoryLevelId);
        if (advancedUnit != null) {
          return FunctionDefinitionTypeSheet(
            scores: scores,
            types: advancedUnit.types,
            drillSourceIds: AdvUnit.drillSourceIds,
            groupLabel: advancedUnit.groupLabel,
            fixedSessionCount: null,
            unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
          );
        }
        return FunctionDefinitionTypeSheet(
          scores: scores,
          unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.',
        );
      },
    );
    if (!mounted || selected == null || selected.typeIds.isEmpty) return;
    final drill = selected.typeIds.every((id) => id.startsWith('drill:'));
    final ids = [
      for (final id in selected.typeIds)
        drill ? id.substring('drill:'.length) : id,
    ];
    final perType = switch (_theoryLevelId) {
      _ when DerivativePractice.handlesLevel(_theoryLevelId) =>
        DerivativePractice.perTypeCount,
      _ when IntegralPractice.handlesLevel(_theoryLevelId) =>
        IntegralPractice.perTypeCount,
      OneToOnePractice.levelId => OneToOnePractice.perTypeCount,
      CorrespondencePractice.levelId => CorrespondencePractice.perTypeCount,
      ConstantFunctionPractice.levelId => ConstantFunctionPractice.perTypeCount,
      IdentityFunctionPractice.levelId => IdentityFunctionPractice.perTypeCount,
      CompositeFunctionPractice.levelId =>
        CompositeFunctionPractice.perTypeCount,
      InverseFunctionPractice.levelId => InverseFunctionPractice.perTypeCount,
      ReviewFunctionPractice.levelId => ReviewFunctionPractice.perTypeCount,
      _ =>
        AdvancedFunctionUnits.has(_theoryLevelId)
            ? AdvUnit.perTypeCount
            : FunctionDefinitionPractice.perTypeCount,
    };
    final catalogIds = switch (_theoryLevelId) {
      _ when DerivativePractice.handlesLevel(_theoryLevelId) =>
        DerivativePractice.typesFor(
          _theoryLevelId,
        ).map((type) => type.id).toSet(),
      _ when IntegralPractice.handlesLevel(_theoryLevelId) =>
        IntegralPractice.typesFor(
          _theoryLevelId,
        ).map((type) => type.id).toSet(),
      OneToOnePractice.levelId =>
        OneToOnePractice.types.map((type) => type.id).toSet(),
      CorrespondencePractice.levelId =>
        CorrespondencePractice.types.map((type) => type.id).toSet(),
      ConstantFunctionPractice.levelId =>
        ConstantFunctionPractice.types.map((type) => type.id).toSet(),
      IdentityFunctionPractice.levelId =>
        IdentityFunctionPractice.types.map((type) => type.id).toSet(),
      CompositeFunctionPractice.levelId =>
        CompositeFunctionPractice.types.map((type) => type.id).toSet(),
      InverseFunctionPractice.levelId =>
        InverseFunctionPractice.types.map((type) => type.id).toSet(),
      ReviewFunctionPractice.levelId =>
        ReviewFunctionPractice.types.map((type) => type.id).toSet(),
      _ =>
        AdvancedFunctionUnits.byLevel(
              _theoryLevelId,
            )?.types.map((type) => type.id).toSet() ??
            FunctionDefinitionPractice.types.map((type) => type.id).toSet(),
    };
    final allSelected =
        !drill &&
        ids.toSet().containsAll(catalogIds) &&
        ids.length == catalogIds.length;
    await _startTheoryProblems(
      typeId: allSelected ? null : ids.join(','),
      roundCount: drill ? ids.length * perType : selected.count,
      drill: drill,
    );
  }

  Future<void> _openTypeFocusPicker() async {
    if (_theoryLevelId == 'H-FN-02') {
      await _openRationalArithmeticPicker();
      return;
    }
    if (_theoryLevelId == 'H-FN-48') {
      await _openPartialFractionPicker();
      return;
    }
    if (_usesQuadraticTypeDialog(_theoryLevelId)) {
      await _openQuadraticTypePicker();
      return;
    }
    if (_usesFunctionTypeSheet(_theoryLevelId)) {
      await _openFunctionDefinitionPicker();
      return;
    }
    final types = linearProblemTypesFor(_theoryLevelId);
    if (types.isEmpty) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A3A4A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const Text(
                '유형 집중학습',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '고른 유형의 문제만 나옵니다.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              for (final t in types)
                ListTile(
                  dense: true,
                  title: Text(
                    t.labelKo,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  trailing: const Icon(Icons.play_arrow, color: Colors.white70),
                  onTap: () => Navigator.pop(ctx, t.id),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted || selected == null) return;
    await _startTheoryProblems(typeId: selected);
  }

  Future<void> _openPartialFractionPicker() async {
    final selected = await showPartialFractionTypeSheet(context);
    if (!mounted || selected == null || selected.isEmpty) return;
    final allIds = PartialFractionPractice.types.map((type) => type.id).toSet();
    final selectedIds = selected.toSet();
    if (selectedIds.length == allIds.length &&
        selectedIds.containsAll(allIds)) {
      await _startTheoryProblems();
      return;
    }
    await _startTheoryProblems(
      typeId: selected.join(','),
      roundCount: selected.length * PartialFractionPractice.perTypeCount,
    );
  }

  Future<void> _openRationalArithmeticPicker() async {
    final selected = await showRationalArithmeticTypeSheet(context);
    if (!mounted || selected == null || selected.isEmpty) return;
    final allIds = RationalArithmeticPractice.types
        .map((type) => type.id)
        .toSet();
    final selectedIds = selected.toSet();
    if (selectedIds.length == allIds.length &&
        selectedIds.containsAll(allIds)) {
      await _startTheoryProblems();
      return;
    }
    await _startTheoryProblems(
      typeId: selected.join(','),
      roundCount: selected.length * RationalArithmeticPractice.perTypeCount,
    );
  }

  /// H-DER-17 예제 — 왼쪽 그래프 · 오른쪽 풀이
  Widget _buildDer17TheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final isEx1 = marker.contains('ex1');
    // piece6: 6×(yL,yR) + 7 fc
    // ex1: 구멍−2, 매끄−1, 점프0, 모서리1, 매끄2
    final extras = isEx1
        ? const GeometryDiagramExtras(
            kind: GeometryDiagramKind.rationalLimitGraph,
            labels: ['piece6', '예제1'],
            markedSides: [
              'piece6',
              '1', '1', // [-3,-2]
              '1', '2', // [-2,-1]
              '2', '3', // [-1,0]  기울기 1 → x=−1 미분O
              '0', '0', // [0,1]   x=0 점프
              '0', '1', // [1,2]   x=1 모서리(기울기 0≠1)
              '1', '2', // [2,3]   x=2 기울기 1=1 미분O
              '1', 'none', '2', '0', '0', '1', '2',
            ],
          )
        : const GeometryDiagramExtras(
            kind: GeometryDiagramKind.rationalLimitGraph,
            labels: ['piece6', '예제2'],
            markedSides: [
              'piece6',
              '2',
              '2',
              '2',
              '0',
              '0',
              '0',
              '1',
              '1',
              '1',
              '1',
              '1',
              '-1',
              '2',
              '2',
              '0',
              'none',
              '1',
              '1',
              '-1',
            ],
          );

    final title = isEx1 ? '【예제1】 개수 세기' : '【예제2】 합 구하기';
    final body = isEx1
        ? '정수 x = −2,−1,0,1,2\n\n'
              'x=−2: 좌=우=1, ●없음\n'
              '  → 극한O, 구멍 → 불연속\n'
              'x=−1: 좌=우=2=f, 기울기 1=1\n'
              '  → 연속·미분가능\n'
              'x=0: 좌3≠우0\n'
              '  → 점프 → 극한X, 불연속\n'
              'x=1: 좌=우=0=f, 기울기 0≠1\n'
              '  → 연속·미분불가(모서리)\n'
              'x=2: 좌=우=1=f, 기울기 1=1\n'
              '  → 연속·미분가능\n\n'
              '극한 존재: 4\n'
              '연속: 3\n'
              '불연속: 2\n'
              '미분가능: 2\n\n'
              '합 예) 연속+미분 = 3+2=5'
        : 'ex1과 같이 5점을 표로 정리\n\n'
              '① ○로 좌·우극한\n'
              '② ●로 f(a) 비교 → 연속?\n'
              '③ 연속이면 좌·우 기울기\n'
              '④ 개수 집계 후 합\n\n'
              '포함 관계\n'
              '  미분 ⊂ 연속 ⊂ 극한 존재\n'
              '불연속 = 5 − 연속\n\n'
              '이 예(대략):\n'
              '  구멍·점프 섞인 그래프\n'
              '  → 합 문제는 두 개수 덧셈';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 6,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
        SizedBox(width: scaledSpacing(context, 8)),
        Container(width: 1, color: Colors.white24),
        SizedBox(width: scaledSpacing(context, 8)),
        Expanded(
          flex: 5,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 1.02,
                    color: const Color(0xFF80DEEA),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 0.88,
                    color: const Color(0xFFFFE082),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// H-MAT 덧셈·곱셈 이론 시각 페이지
  Widget _buildMatrixTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final isAdd = marker.contains('mat_add');
    final title = isAdd ? '【덧셈: 같은 자리끼리】' : '【곱셈: 행 × 열】';
    final body = isAdd
        ? 'A+B 의 (i,j) 칸\n'
              '= aᵢⱼ + bᵢⱼ\n\n'
              '네 칸을 각각\n'
              '독립적으로 더함\n\n'
              '크기가 같을 때만\n'
              '덧셈·뺄셈 가능\n\n'
              'A−B 도 같은 자리\n'
              '기호만 빼기'
        : 'AB 의 (i,j) 칸\n'
              '= A의 i행\n'
              '  · B의 j열 내적\n\n'
              '왼쪽 → 행 선택\n'
              '오른쪽 → 열 선택\n'
              '곱하고 더하기\n\n'
              'A 열 수 = B 행 수\n'
              '일 때만 정의됨';

    // 시각: 두 행렬을 Matrix2xDisplay 로 나란히
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.95,
      color: const Color(0xFFFFE082),
    );
    final labelStyle = textStyle.copyWith(
      fontSize: contentSize * 0.85,
      color: const Color(0xFF80DEEA),
    );

    final visual = isAdd
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('A + B', style: labelStyle),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Matrix2xDisplay(
                    topLeft: 'a',
                    topRight: 'b',
                    bottomLeft: 'c',
                    bottomRight: 'd',
                    style: leftStyle,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '+',
                      style: labelStyle.copyWith(fontSize: contentSize * 1.2),
                    ),
                  ),
                  Matrix2xDisplay(
                    topLeft: 'e',
                    topRight: 'f',
                    bottomLeft: 'g',
                    bottomRight: 'h',
                    style: leftStyle,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('↓ 같은 자리', style: labelStyle),
              const SizedBox(height: 6),
              Matrix2xDisplay(
                topLeft: 'a+e',
                topRight: 'b+f',
                bottomLeft: 'c+g',
                bottomRight: 'd+h',
                style: leftStyle.copyWith(color: const Color(0xFFA5D6A7)),
              ),
            ],
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('AB · (1,1) 예', style: labelStyle),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Matrix2xDisplay(
                    topLeft: 'a',
                    topRight: 'b',
                    bottomLeft: 'c',
                    bottomRight: 'd',
                    style: leftStyle,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '×',
                      style: labelStyle.copyWith(fontSize: contentSize * 1.1),
                    ),
                  ),
                  Matrix2xDisplay(
                    topLeft: 'e',
                    topRight: 'f',
                    bottomLeft: 'g',
                    bottomRight: 'h',
                    style: leftStyle,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('1행 (a,b) · 1열 (e,g)', style: labelStyle),
              Text(
                '= a·e + b·g',
                style: leftStyle.copyWith(
                  color: const Color(0xFFA5D6A7),
                  fontSize: contentSize * 1.05,
                ),
              ),
            ],
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 1.02,
                    color: const Color(0xFF80DEEA),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 0.9,
                    color: const Color(0xFFFFE082),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Center(child: SingleChildScrollView(child: visual)),
        ),
      ],
    );
  }

  /// H-GEO-38 파푸스 중선정리 — 설명 왼쪽 · 도형 오른쪽
  Widget _buildPappusTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late GeometryDiagramExtras extras;
    late String title;
    late String body;
    if (marker.contains('formula')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'BM = CM = a/2'],
        markedSides: ['c', 'b', 'a/2', 'm'],
      );
      title = '【공식과 대응】';
      body =
          'c = AB , b = AC\n'
          'a = BC , m = AM\n'
          'BM = a/2\n\n'
          'c² + b²\n'
          '  = 2(m² + (a/2)²)\n\n'
          '→ m²\n'
          '  = (2b²+2c²−a²)/4\n\n'
          '주황 선 = 중선 m\n'
          '초록 반변 = a/2';
    } else if (marker.contains('example')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'right', '빗변 중선 = 빗변/2'],
        markedSides: ['c', 'b', 'a/2', 'm=c/2'],
      );
      title = '【예 · 직각삼각형】';
      body =
          '빗변을 대변으로 두면\n'
          '그 중선 길이는\n'
          '  m = (빗변)/2\n\n'
          '예: 빗변 10\n'
          '  → 중선 5\n\n'
          '일반식에 대입해도\n'
          '같은 결과가 나옵니다.\n\n'
          '(C 근처 직각 표시)';
    } else {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'M = BC의 중점'],
        markedSides: ['AB', 'AC', 'BM', 'AM'],
      );
      title = '【△ABC · 중선 AM】';
      body =
          'M: BC의 중점\n'
          '  → BM = CM\n\n'
          'AM: 중선\n'
          '(주황 굵은 선)\n\n'
          '중선정리의 무대는\n'
          '항상 이 한 중선과\n'
          '양옆 두 변입니다.';
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 1.02,
                    color: const Color(0xFF80DEEA),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 0.9,
                    color: const Color(0xFFFFE082),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
      ],
    );
  }

  /// H-GEO-61~65 일반각 — 단위원·동경 이론 도형
  Widget _buildGeneralAngleTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late GeometryDiagramExtras extras;
    late String title;
    late String body;
    if (marker.contains('nth_same')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['coterminal', 'θ ≡ 3θ 예 (180°)', '180'],
        markedSides: ['540', ''],
      );
      title = '【θ 와 nθ · 동경 일치】';
      body =
          '노란 동경 = θ\n'
          '초록 = nθ\n'
          '(겹치면 동경 같음)\n\n'
          '식\n'
          '  nθ = θ + 360k\n'
          '  θ = 360k/(n−1)\n\n'
          '예 n=3, θ=180°\n'
          '  3θ=540°≡180°';
    } else if (marker.contains('nth_line')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['dual', '같은 직선 (반대 포함)', '90'],
        markedSides: ['270', ''],
      );
      title = '【같은 직선 위】';
      body =
          '두 동경이 원점 지나는\n'
          '한 직선 위\n'
          '(같은 방향 또는 반대)\n\n'
          '식\n'
          '  nθ = θ + 180m\n'
          '  θ = 180m/(n−1)\n\n'
          '예 θ=90°, 3θ=270°\n'
          '  → 일직선(반대)';
    } else if (marker.contains('nth_xsym')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['dual', 'x축 대칭', '120'],
        markedSides: ['240', ''],
      );
      title = '【x축 대칭】';
      body =
          'nθ 의 동경 =\n'
          'θ 를 x축 대칭한 방향\n\n'
          '식\n'
          '  nθ = −θ + 360k\n'
          '  θ = 360k/(n+1)\n\n'
          '예 n=2, θ=120°\n'
          '  2θ=240°\n'
          '  −120+360=240° ✓';
    } else if (marker.contains('nth_compare')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['quadrant', '조건 비교 단위원', '60'],
        markedSides: ['120', '1'],
      );
      title = '【조건 한눈에】';
      body =
          '동경 같음\n'
          '  (n−1)θ=360k\n\n'
          '같은 직선\n'
          '  (n−1)θ=180m\n\n'
          'x축 대칭\n'
          '  (n+1)θ=360k\n\n'
          'y축 대칭\n'
          '  (n+1)θ=180(2k+1)\n\n'
          '범위에서 k 고르기!';
    } else if (marker.contains('coterminal')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['coterminal', '동경이 같은 각', '60'],
        markedSides: ['420', ''],
      );
      title = '【동격 · 같은 동경】';
      body =
          '시초선 = 양의 x축\n'
          '동경이 같으면\n'
          '  θ = 360°·n + α\n\n'
          '예) 60° 와 420°\n'
          '  420 = 360 + 60\n'
          '  → 같은 동경\n\n'
          '노란 동경 = 대표각 α\n'
          '초록 = 다른 표현';
    } else if (marker.contains('half_q2')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['quadrant', 'α∈제2 → α/2 후보', '120'],
        markedSides: ['', '2'],
      );
      title = '【α 제2 · α/2 경우】';
      body =
          'α = 360k + β\n'
          '  90° < β < 180°\n\n'
          'α/2 = 180k + β/2\n'
          '  45° < β/2 < 90°\n\n'
          'k 짝 → 제1사분면\n'
          'k 홀 → 제3사분면\n\n'
          '한 답만이 아님!';
    } else if (marker.contains('find_other')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['find', '동격 · 음각', '300'],
        markedSides: ['-60', ''],
      );
      title = '【다른 각 찾기】';
      body =
          '동경 300° 일 때\n'
          '  양의 동격: 300, 660, …\n'
          '  음의 동격: −60, −420, …\n\n'
          '절댓값 최소 음각\n'
          '  = 300 − 360 = −60°\n\n'
          '차 = 360n → 동격';
    } else {
      // ga_quadrant 기본
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.generalAngle,
        labels: ['quadrant', '사분면 구간', '120'],
        markedSides: ['', '2'],
      );
      title = '【사분면 · 단위원】';
      body =
          'α 를 0°~360° 로 줄인 뒤\n\n'
          '  1: 0°~90°\n'
          '  2: 90°~180°\n'
          '  3: 180°~270°\n'
          '  4: 270°~360°\n\n'
          '축(0,90,180,270)은\n'
          '사분면이 아님\n\n'
          '예: −150° → 210° → 제3';
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: contentSize * 1.05,
                  ),
                ),
                SizedBox(height: contentSize * 0.35),
                Text(body, style: textStyle),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
      ],
    );
  }

  /// H-GEO-02 호의 길이 · H-GEO-04/05 사인·코사인법칙 이론 도형 페이지
  Widget _buildArcSineTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late GeometryDiagramExtras extras;
    late String title;
    late String body;
    if (marker.contains('arc_length')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryCircle,
        labels: ['sector'],
        markedSides: ['r', '', 'l = rθ'],
      );
      title = '【부채꼴 · 호의 길이】';
      body =
          '부채꼴 OAB\n'
          '  · OA = OB = r\n'
          '  · ∠AOB = θ (π 꼴)\n'
          '  · 호 AB = l\n\n'
          '【정리】 l = rθ\n\n'
          '초록 = 호 AB\n'
          '노란 = 반지름\n'
          '주황 = 중심각 θ\n\n'
          '예: r=6, θ=π/3\n'
          '  → l = 2π';
    } else if (marker.contains('sector_area')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryCircle,
        labels: ['sector'],
        markedSides: ['r', 'S=½r²θ', ''],
      );
      title = '【부채꼴 · 넓이】';
      body =
          '원넓이 πr² 의\n'
          '  (θ / 2π) 배\n\n'
          '【정리】\n'
          '  S = ½ r² θ\n\n'
          '  = ½ r l\n'
          '  (l = rθ 이용)\n\n'
          '예: r=6, θ=π/3\n'
          '  S = 6π';
    } else if (marker.contains('tri_sin_area')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTriangleArea,
        labels: ['½ab sinC'],
        markedSides: ['a', 'b', 'h'],
        showHeightLine: true,
      );
      title = '【삼각형 넓이】';
      body =
          '밑변 a, 높이 h\n'
          '  S = ½ a h\n\n'
          'sin C = h/b\n'
          '  h = b sin C\n\n'
          '【정리】\n'
          '  S = ½ a b sin C\n\n'
          'C 는 π/6, π/3 …';
    } else if (marker.contains('tri_vs_sector')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryCircle,
        labels: ['sector'],
        markedSides: ['r', '△ < 부채꼴', ''],
      );
      title = '【삼각형 vs 부채꼴】';
      body =
          '같은 r, θ 에서\n\n'
          '  부채꼴: ½ r² θ\n'
          '  이등변△: ½ r² sinθ\n\n'
          '0<θ<π 이면\n'
          '  sinθ < θ\n'
          '  → △ < 부채꼴\n\n'
          '현이 호보다 짧다';
    } else if (marker.contains('sine_asa')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.triangleCongruence,
        labels: ['대변'],
        markedSides: ['c', 'a', 'b'],
        markedAngles: ['A', 'B', 'C'],
      );
      title = '【△ABC · 각·대변】';
      body =
          '표기 약속\n'
          '  ∠A ↔ a (=BC)\n'
          '  ∠B ↔ b (=CA)\n'
          '  ∠C ↔ c (=AB)\n\n'
          '각의 맞은편 변\n'
          '= 그 각의 대변\n\n'
          '사인법칙은\n'
          '이 짝을 비율로 잇는다';
    } else if (marker.contains('sine_area')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTriangleArea,
        labels: ['넓이'],
        markedSides: ['c', 'b', 'h'],
        showHeightLine: true,
      );
      title = '【넓이 증명 도형】';
      body =
          '밑변 c, 높이 h\n'
          '  S = ½ · c · h\n\n'
          'sin A = h / b\n'
          '  → h = b sin A\n\n'
          '  S = ½ b c sin A\n\n'
          '같은 넓이로\n'
          '  S = ½ a c sin B\n'
          '  → a/sin A = b/sin B';
    } else if (marker.contains('sine_circum')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circumcenterProof,
        labels: ['외접원 R', 'a/sinA=2R'],
      );
      title = '【외접원 · a=2R sin A】';
      body =
          '세 꼭짓점 A,B,C\n'
          '→ 외접원, 반지름 R\n\n'
          'a / sin A = 2R\n'
          'b / sin B = 2R\n'
          'c / sin C = 2R\n\n'
          'R 공통 →\n'
          '  a:b:c = sin A:sin B:sin C\n\n'
          '원 넓이 = πR²';
    } else if (marker.contains('cosine_pythag')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryRightTriangle,
        labels: ['직각'],
        markedSides: ['a', 'b', 'c'],
      );
      title = '【직각 → 피타고라스】';
      body =
          '∠C = 90° 이면\n'
          '  cos C = 0\n\n'
          '코사인법칙\n'
          '  c² = a²+b² − 2ab·0\n'
          '     = a² + b²\n\n'
          '피타고라스 정리\n'
          '그대로 복원!\n\n'
          '코사인법칙\n'
          '= 피타고라스의 일반화';
    } else if (marker.contains('cosine_altitude')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTriangleArea,
        labels: ['수선'],
        markedSides: ['c', 'a', 'h'],
        showHeightLine: true,
      );
      title = '【수선 · 피타고라스 분할】';
      body =
          '높이 h 를 내리면\n'
          '두 직각삼각형으로 분할\n\n'
          '각 조각에\n'
          '피타고라스를 적용하고\n'
          '합치면 cos 항이 남음\n\n'
          '(좌표 증명이 더 간결:\n'
          ' 다음 페이지 식 참고)';
    } else {
      // cosine_formula (default for cosine markers)
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.triangleCongruence,
        labels: ['SAS'],
        markedSides: ['c', 'a', 'b'],
        markedAngles: ['', '', 'C'],
      );
      title = '【코사인법칙 도형】';
      body =
          '끼인각 C 와\n'
          '두 변 a, b 가 있으면\n'
          '대변 c 를 구할 수 있다\n\n'
          '  c² = a² + b²\n'
          '      − 2ab cos C\n\n'
          '피타고라스에\n'
          'cos 보정항을 더한 꼴';
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 1.02,
                    color: const Color(0xFF80DEEA),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: textStyle.copyWith(
                    fontSize: contentSize * 0.9,
                    color: const Color(0xFFFFE082),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
      ],
    );
  }

  /// 집합 벤다이어그램 이론 페이지 (H-SET).
  Widget _buildVennTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late String mode;
    late String title;
    late String body;
    if (marker.contains('venn_intersection')) {
      mode = 'intersection';
      title = '【교집합 A∩B】';
      body =
          '두 원에 모두 속한 부분만 칠합니다.\n\n'
          '“그리고” = 겹친 칸\n\n'
          '예) A={1,2,3}, B={2,3,4}\n'
          '  A∩B = {2,3}';
    } else if (marker.contains('venn_difference')) {
      mode = 'difference';
      title = '【차집합 A−B】';
      body =
          'A에는 있고 B에는 없는 부분.\n\n'
          'A만 칠한 초승달 영역\n'
          '= A ∩ Bᶜ\n\n'
          '예) A={1,2,3}, B={2,3,4}\n'
          '  A−B = {1}';
    } else if (marker.contains('venn_complement')) {
      mode = 'complement';
      title = '【여집합 Aᶜ】';
      body =
          '전체집합 U 안에서\n'
          'A에 속하지 않는 것.\n\n'
          'n(Aᶜ) = n(U) − n(A)\n\n'
          '사각형 = U, 원 = A\n'
          '바깥이 Aᶜ';
    } else if (marker.contains('venn_subset')) {
      mode = 'subset';
      title = '【부분집합 A ⊂ B】';
      body =
          'A의 모든 원소가 B 안.\n\n'
          '그림: 작은 원 A가\n'
          '큰 원 B 안에 들어감.\n\n'
          'A = B 이면 같은 원,\n'
          'A ≠ B 이면 진부분집합.';
    } else if (marker.contains('venn_disjoint')) {
      mode = 'disjoint';
      title = '【서로소 A∩B=∅】';
      body =
          '공통 원소 없음.\n'
          '두 원이 겹치지 않음.\n\n'
          '이때\n'
          'n(A∪B) = n(A)+n(B)\n'
          '(뺄 교집합이 0)';
    } else if (marker.contains('venn_demorgan_u')) {
      mode = 'demorgan_union';
      title = '【드모르간 법칙 (A∪B)ᶜ】';
      body =
          '(A∪B)ᶜ = Aᶜ ∩ Bᶜ\n\n'
          '합집합의 바깥\n'
          '= A 밖이면서 B 밖\n\n'
          '칠한 영역이 여집합.';
    } else if (marker.contains('venn_demorgan_i')) {
      mode = 'demorgan_inter';
      title = '【드모르간 법칙 (A∩B)ᶜ】';
      body =
          '(A∩B)ᶜ = Aᶜ ∪ Bᶜ\n\n'
          '교집합의 바깥\n'
          '= A 밖 또는 B 밖\n\n'
          '겹친 가운데만 비움.';
    } else {
      mode = 'union';
      title = '【합집합 A∪B】';
      body =
          'A 또는 B (적어도 한쪽).\n\n'
          'A에만 + 둘 다 + B에만\n'
          '세 조각을 모두 칠함.\n\n'
          'n(A)는 원 전체입니다.\n'
          'A에만은 가운데를 뺀 초승달.\n\n'
          'n(A∪B)\n'
          '= n(A)+n(B)−n(A∩B)';
    }
    final extras = GeometryDiagramExtras(
      kind: GeometryDiagramKind.vennDiagram,
      labels: [mode, title.replaceAll('【', '').replaceAll('】', '')],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(body, style: textStyle.copyWith(height: 1.45)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
      ],
    );
  }

  /// 원의 방정식 이론 다이어그램 (H-GEO-40~42).
  Widget _buildCircleTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late GeometryDiagramExtras extras;
    late String title;
    late String body;
    if (marker.contains('circle_tangent_slope')) {
      // x²+y²=2, 접선 y=x+2 → x−y+2=0, d=2/√2=√2=r
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', 'y=x±2 · m=1'],
        markedSides: ['0', '0', '1.414', '1', '-1', '2'],
      );
      title = '【기울기 m 접선】';
      body =
          '원 x²+y²=2\n'
          'm=1 인 접선\n\n'
          'y = x ± √2·√2\n'
          '  = x ± 2\n\n'
          '그림: y=x+2 (한 쪽)\n'
          'd = |2|/√2 = √2 = r\n'
          '→ 접함\n\n'
          '일반:\n'
          'y=mx±r√(1+m²)';
    } else if (marker.contains('two_circles_chord')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['chord', '공통현 x=3'],
        markedSides: ['0', '0', '5', '6', '0', '5', '1', '0', '-3'],
      );
      title = '【공통현】';
      body =
          '① x²+y²=25\n'
          '② (x−6)²+y²=25\n\n'
          '①−② → x=3\n'
          '(x²·y² 소거!)\n\n'
          '주황 선 = 공통현\n'
          '교점 (3,±4) 를 지남\n\n'
          '가감법 = 교점 이용\n'
          '결과가 같다';
    } else if (marker.contains('two_circles_intersect')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['two', '교점 (3,±4)'],
        markedSides: ['0', '0', '5', '6', '0', '5'],
      );
      title = '【두 원의 교점】';
      body =
          'x²+y²=25\n'
          '(x−6)²+y²=25\n\n'
          '①−② → x=3\n'
          '9+y²=25 → y=±4\n'
          '교점 (3,4), (3,−4)\n\n'
          '공통현 x=3';
    } else if (marker.contains('two_circles_relation')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['ext', 'd = r₁+r₂ 외접'],
        markedSides: ['0', '0', '3', '5', '0', '2'],
      );
      title = '【두 원의 위치】';
      body =
          'C₁(0,0) r₁=3\n'
          'C₂(5,0) r₂=2\n'
          'd=5 = 3+2\n'
          '→ 외접\n\n'
          'd 와 r₁±r₂ 비교\n'
          '• 외접 d=r₁+r₂\n'
          '• 내접 d=|r₁−r₂|\n'
          '• 두 점 사이\n'
          '• 외부/내부 분리';
    } else if (marker.contains('circle_line_intersect')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['two', '교점 구하기'],
        markedSides: ['0', '0', '5', '0', '1', '0'],
      );
      title = '【원∩직선 교점】';
      body =
          '원 x²+y²=25\n'
          '직선 y=0\n\n'
          '대입 x²=25\n'
          '→ (5,0), (−5,0)\n\n'
          '연립으로 교점 좌표를\n'
          '직접 구합니다.';
    } else if (marker.contains('circle_line_relation')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', 'd = r → 접함'],
        markedSides: ['0', '0', '5', '3', '4', '-25'],
      );
      title = '【원과 직선】';
      body =
          '원 x²+y²=25\n'
          'ℓ: 3x+4y−25=0\n\n'
          'd = |−25|/5 = 5 = r\n'
          '→ 한 점에서 접함\n\n'
          '• 초록 = 원\n'
          '• 주황 = 직선 ℓ\n'
          '• 노란 CH = 거리 d\n\n'
          'd < r 두 점\n'
          'd = r 접함\n'
          'd > r 만나지 않음';
    } else if (marker.contains('standard')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', '(x−2)²+(y+1)²=9'],
        markedSides: ['2', '-1', '3'],
      );
      title = '【원의 표준형】';
      body =
          '중심 C(2, −1), r=3\n\n'
          '(x−a)²+(y−b)²=r²\n'
          '→ a=2, b=−1, r=3\n\n'
          '• 좌표평면 눈금 = 실제 좌표\n'
          '• 노란 점 C = (2,−1)\n'
          '• 초록 원 · 흰 선 = r\n\n'
          '부호: (y+1)² → b=−1';
    } else if (marker.contains('reverse')) {
      // 원점 통과 예시: C(3,4), r=5
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['origin', 'C(3,4) · 원점 통과'],
        markedSides: ['3', '4', '5'],
      );
      title = '【중심·r · 원점 통과】';
      body =
          'C(3, 4), 원점 통과\n'
          '→ r² = 3²+4² = 25\n\n'
          '(x−3)²+(y−4)²=25\n\n'
          '좌표평면에서\n'
          'C는 (3,4) 눈금에 위치\n'
          '주황 O = 원점 통과점\n\n'
          'x축 만남: r≥|b|\n'
          'y축 만남: r≥|a|';
    } else if (marker.contains('expanded')) {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['origin', 'x²+y²−6x−8y=0'],
        markedSides: ['3', '4', '5'],
      );
      title = '【전개형 · 원점 통과】';
      body =
          'x²+y²−6x−8y=0\n'
          '(상수항 F=0 → 원점)\n\n'
          '(x−3)²+(y−4)²=25\n'
          '중심 (3, 4), r=5\n\n'
          '그림의 C·O·축을\n'
          '눈금과 맞춰 확인';
    } else {
      extras = const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['condition', 'k 조건 · r²=13−k'],
        markedSides: ['3', '-2', '3'],
      );
      title = '【k 조건 · 반지름】';
      body =
          'x²+y²−6x+4y+k=0\n'
          '→ (x−3)²+(y+2)²=13−k\n\n'
          '원 조건: r²>0\n'
          '  → k < 13\n\n'
          'k=4 → r=3\n'
          '넓이 = πr² = 9π';
    }
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.92,
      height: 1.32,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: leftStyle.copyWith(
                    color: const Color(0xFF80DEEA),
                    fontSize: contentSize * 1.05,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: leftStyle.copyWith(
                    color: const Color(0xFFFFE082),
                    fontSize: contentSize * 0.9,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
      ],
    );
  }

  /// 이론 칠판 — 도형 + 설명 2열 레이아웃 (오버플로 방지)
  Widget _buildGeoTheoryDiagramRow({
    required GeometryDiagramExtras extras,
    required String title,
    required String body,
    required double contentSize,
    required TextStyle textStyle,
    bool graphOnLeft = false,
  }) {
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.92,
      height: 1.32,
    );
    final caption = Expanded(
      flex: 4,
      child: TheoryScrollMoreHint(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: leftStyle.copyWith(
                  color: const Color(0xFF80DEEA),
                  fontSize: contentSize * 1.05,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: leftStyle.copyWith(
                  color: const Color(0xFFFFE082),
                  fontSize: contentSize * 0.9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final graph = Expanded(
      flex: 6,
      child: ClipRect(
        child: GeometryDiagramPanel(extras: extras, expand: true),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (graphOnLeft) graph,
        if (!graphOnLeft) caption,
        const SizedBox(width: 6),
        if (graphOnLeft) caption,
        if (!graphOnLeft) graph,
      ],
    );
  }

  /// 중등 점·선·면 이론 다이어그램 마커 → 설명 + GeometryDiagramPanel
  Widget _buildMiddleGeoTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late final GeometryDiagramExtras extras;
    late final String title;
    late final String body;

    switch (marker) {
      // ── M-GEO-01 점·선·면 ──
      case '__DIAGRAM:mgeo_elements__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.pointLinePlane,
          labels: ['elements'],
        );
        title = '【점 · 선 · 평면】';
        body =
            '점 A  → 위치만\n'
            '직선 l → 길이, 폭 없음\n'
            '평면 P → 가로·세로, 두께 없음\n\n'
            '• 점 A: 알파벳 대문자\n'
            '• 직선 l: 알파벳 소문자\n'
            '• 평면 P: 알파벳 대문자\n\n'
            '그림의 점 크기와 선 굵기,\n'
            '평면의 테두리는 표현일 뿐이야.\n'
            '수학적 대상의 실제 끝이나\n'
            '두께를 뜻하지 않아.';

      // ── M-GEO-02 선분·반직선·직선 ──
      case '__DIAGRAM:mgeo_segment__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.lineSegment,
          labels: ['segment'],
        );
        title = '【선분의 기호】';
        body =
            '점 A와 점 B를\n'
            '양 끝점으로 하는 선.\n\n'
            '• A·B 사이만 이어짐\n'
            '• 양쪽 모두 끝점\n'
            '  (채워진 점)\n'
            '• 길이 = 두 점 거리\n\n'
            '기호: SEG{AB}\n\n'
            'SEG{AB} = SEG{BA}';
      case '__DIAGRAM:mgeo_ray__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.lineSegment,
          labels: ['ray'],
        );
        title = '【반직선의 기호】';
        body =
            '점 A에서 시작하여\n'
            '점 B를 지나\n'
            '한 방향으로 끝없이 뻗음.\n\n'
            '• 시작점 A (채워진 점)\n'
            '• B는 경로 위의 점\n'
            '• 화살표 쪽 = 무한\n\n'
            '기호: RAY{AB}\n\n'
            '※ RAY{AB} ≠ RAY{BA}\n'
            '   (시작점이 반대)';
      case '__DIAGRAM:mgeo_line__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.lineSegment,
          labels: ['line'],
        );
        title = '【직선의 기호】';
        body =
            '점 A와 점 B를 지나\n'
            '양쪽으로 끝없이 뻗은 선.\n\n'
            '• 끝점이 없음\n'
            '• 양쪽 화살표 = 무한\n'
            '• A, B는 직선 위의 점\n\n'
            '기호: LINE{AB}\n'
            '     또는 직선 l\n\n'
            'LINE{AB} = LINE{BA}';

      // ── M-GEO-03 거리 ──
      case '__DIAGRAM:mgeo_dist_equal__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: ['twoSegments'],
          markedAngles: ['2x+3', 'x+7'],
        );
        title = '【AB = CD】';
        body =
            '서로 다른 두 선분의\n'
            '길이가 같을 때.\n\n'
            '예: AB = 2x+3\n'
            '    CD = x+7\n\n'
            'AB = CD 이므로\n'
            '2x+3 = x+7\n'
            'x = 4\n\n'
            '검증: AB=11, CD=11 ✓';
      case '__DIAGRAM:mgeo_dist_collinear__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: ['collinear'],
          markedAngles: ['5', '2x+1', '3x'],
        );
        title = '【일직선 위 세 점】';
        body =
            'A–B–C 순서일 때\n\n'
            '    AB + BC = AC\n\n'
            '예: AB=5, BC=2x+1,\n'
            '    AC=3x\n\n'
            '5+(2x+1)=3x\n'
            '6+2x=3x\n'
            'x=6\n\n'
            '검증: BC=13, AC=18\n'
            '5+13=18 ✓';
      case '__DIAGRAM:mgeo_dist_midpoint__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: ['midpoint'],
          markedAngles: ['AM', 'MB', 'AB'],
        );
        title = '【중점 M】';
        body =
            'M이 선분 AB의 중점이면\n\n'
            '    AM = MB\n'
            '    AM = MB = AB ÷ 2\n\n'
            '같은 눈금은 두 선분의\n'
            '길이가 같음을 뜻해.\n\n'
            '그림이 가운데처럼 보인다는\n'
            '이유만으로 중점이라고\n'
            '판단하지 않아.';
      case '__DIAGRAM:mgeo_dist_ratio__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: ['ratioInternal', '2', '3'],
          markedAngles: ['2칸', '3칸', '5칸'],
        );
        title = '【주어진 비로 나누기】';
        body =
            'AM : MB = 2 : 3이면\n'
            '전체는 2+3=5칸이야.\n\n'
            'AB=20이면\n'
            '한 칸 = 20 ÷ 5 = 4\n'
            'AM = 2 × 4 = 8\n'
            'MB = 3 × 4 = 12\n\n'
            '검산: AM+MB=AB\n'
            '8+12=20 ✓\n\n'
            '좌표 내분점 공식은\n'
            '이 단원에서 쓰지 않아.';
      // ── M-GEO-04 각의 뜻과 종류 ──
      case '__DIAGRAM:mgeo_angle_parts__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.basicAngle,
          labels: ['acute', '55', 'A', 'B', 'C'],
          markedAngles: ['∠ABC'],
        );
        title = '【각과 두 변】';
        body =
            '각은 세 글자로 써.\n'
            '∠ABC = ∠CBA\n\n'
            '가운데 글자가 꼭짓점이고,\n'
            '두 변은 그 점에서 시작하는\n'
            '반직선 BA와 반직선 BC야.\n\n'
            '글자 하나만 쓰지 않아.\n'
            '꼭지각은 이등변삼각형에서\n'
            '두 밑각이 아닌 각을 말해.';
      case '__DIAGRAM:mgeo_angle_types__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.basicAngle,
          labels: ['right', '90', 'A', 'B', 'C'],
          markedAngles: ['90°'],
        );
        title = '【90°와 180°를 기준으로】';
        body =
            '0°보다 크고 90°보다 작으면 예각,\n'
            '90°이면 직각이야.\n\n'
            '90°보다 크고 180°보다 작으면 둔각,\n'
            '180°이면 평각이야.\n\n'
            '작은 네모 표시는 직각 90°를 뜻해.';

      // ── M-GEO-05 맞꼭지·평각 ──
      case '__DIAGRAM:mgeo_vertical__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.verticalAngles,
          labels: ['l', 'm', 'P'],
          markedAngles: ['2x+10°', '3x−5°'],
          markedSides: ['deg=55'],
        );
        title = '【맞꼭지각】';
        body =
            '두 직선이 P에서 만날 때\n'
            '서로 마주 보는 두 각.\n\n'
            '성질: 크기가 같다\n\n'
            '노란 호 = 맞꼭지 쌍\n'
            '(반대쪽에도 같은 크기)\n\n'
            '예: 2x+10 = 3x−5\n'
            '→ x = 15\n\n'
            '각의 크기 = 40°';
      case '__DIAGRAM:mgeo_linear_pair__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linearPairAngles,
          labels: ['l', 'm', 'P'],
          markedAngles: ['2x+20°', 'x+40°'],
          markedSides: ['deg=70'],
        );
        title = '【평각 (인접각)】';
        body =
            '한 직선 위에 놓인\n'
            '이웃한 두 각.\n\n'
            '성질: 합 = 180°\n'
            '(평각을 이룸)\n\n'
            '노란 각 + 초록 각\n'
            '= 180°\n\n'
            '예: (2x+20)+(x+40)=180\n'
            '3x+60=180\n'
            'x=40\n\n'
            '각: 100° + 80° = 180°';

      case '__DIAGRAM:mgeo_angle_positions__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.anglePositions,
          labels: ['corresponding'],
        );
        title = '【동위각·엇각은 위치 이름】';
        body =
            '횡단선이 두 직선을 가로지를 때\n'
            '두 교점의 같은 자리에 있으면 동위각,\n'
            '두 직선 사이에서 엇갈리면 엇각이야.\n\n'
            '이 그림은 두 직선이 평행하다고\n'
            '가정하지 않아.\n'
            '따라서 이 단계에서는 두 각의\n'
            '크기가 같다고 단정하지 않아.';

      // ── M-GEO-06~10 점·직선·평면 ──
      case '__DIAGRAM:mgeo_parallel_distance__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.perpendicularFoot,
          labels: ['parallelDistance', 'P', 'H', 'l', 'm'],
        );
        title = '【평행한 두 직선 사이의 거리】';
        body =
            'l ∥ m일 때 l 위의 점 P에서\n'
            'm에 내린 수선의 발을 H라 하면\n'
            'PH가 두 직선 사이의 거리야.\n\n'
            'PH는 l과 m에 수직이고,\n'
            '어느 위치에서 재어도 길이가 같아.';
      case '__DIAGRAM:mgeo_point_on_line__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.lineThroughPoint,
          labels: ['pointOnLine', 'A', 'B', 'l'],
        );
        title = '【직선 위의 점과 밖의 점】';
        body =
            '점 A는 직선 l 위에 있으므로\n'
            '“직선 l이 점 A를 지난다”고 해.\n\n'
            '점 B는 직선 l 위에 있지 않아.\n'
            '점과 직선에는 평행·꼬인 위치라는\n'
            '표현을 사용하지 않아.';
      case '__DIAGRAM:mgeo_plane_lines_intersect__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeLinesIntersect,
          labels: ['α', 'l', 'm', 'P'],
        );
        title = '【평면에서 두 직선의 교점】';
        body =
            '평면 α 위의 서로 다른 두 직선\n'
            'l과 m이 한 점 P에서 만나.\n\n'
            '이 공통점 P를 교점이라고 해.\n'
            '같은 평면에서 만나지 않는\n'
            '서로 다른 두 직선은 평행이야.';
      case '__DIAGRAM:mgeo_skew_prism__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['pair:AB,CG'],
        );
        title = '【직육면체에서 꼬인 위치】';
        body =
            '노란 모서리 AB를 기준으로\n'
            '만나는 모서리와 평행한 모서리를\n'
            '먼저 제외해.\n\n'
            '초록 모서리 CG는 AB와\n'
            '공통점이 없고 평행하지 않으며\n'
            '한 평면에 함께 놓이지 않으므로\n'
            '꼬인 위치야.';
      // ── M-GEO-09 직선과 평면 ──
      case '__DIAGRAM:mgeo_line_plane_included__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linePlaneIntersection,
          labels: ['included'],
        );
        title = '【직선이 평면에 포함】';
        body =
            '노란 직선 l 전체가\n평면 α 위에 놓여 있어.\n\n직선의 일부만 닿는 것이 아니라\n모든 점이 평면 위에 있으므로\n공통점은 무수히 많아.';
      case '__DIAGRAM:mgeo_line_plane_intersect__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linePlaneIntersection,
          labels: ['intersect'],
        );
        title = '【한 점에서 만남】';
        body =
            '직선 l이 평면 α를 관통하여\n점 P에서 한 번 만나.\n\nA, B, C, D는 평면의 테두리,\nQ, R은 직선 위의 다른 점이야.\n공통점 P만 교점이야.';
      case '__DIAGRAM:mgeo_line_plane_parallel__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linePlaneIntersection,
          labels: ['parallel'],
        );
        title = '【직선과 평면의 평행】';
        body = '직선 l과 평면 α가\n공통점을 하나도 갖지 않아.\n\n직선이 평면 위에 포함된 경우와\n구분해야 해.';
      case '__DIAGRAM:mgeo_line_plane_perpendicular__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linePlaneIntersection,
          labels: ['perpendicular'],
        );
        title = '【직선과 평면의 수직】';
        body =
            '직선 l이 평면 α와 H에서 만나고\nH를 지나는 평면 위 모든 직선과\n90°를 이뤄.\n\nH는 수선의 발이야.';

      // ── M-GEO-10 두 평면 ──
      case '__DIAGRAM:mgeo_planes_intersect__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
          labels: ['intersect'],
        );
        title = '【두 평면의 교선】';
        body =
            '서로 다른 평면 α, β가 만나면\n공통 부분은 노란 직선 l이야.\n\n이 직선을 교선이라고 해.\n두 평면이 한 점에서만\n만나는 경우는 없어.';
      case '__DIAGRAM:mgeo_planes_parallel__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
          labels: ['parallel'],
        );
        title = '【평행한 두 평면】';
        body = '평면 α와 β가 떨어져 있어\n공통점이 하나도 없어.\n\n직육면체의 마주 보는 두 면이\n대표적인 예야.';
      case '__DIAGRAM:mgeo_planes_perpendicular__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
          labels: ['perpendicular'],
        );
        title = '【수직인 두 평면】';
        body =
            '두 평면이 교선 l을 따라 만나며\n이루는 각이 90°야.\n\n직육면체의 바닥면과 옆면처럼\n이웃한 두 면이 대표 예야.';
      case '__DIAGRAM:mgeo_planes_distance__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
          labels: ['distance'],
        );
        title = '【평행한 두 평면 사이 거리】';
        body =
            '두 평면 사이의 거리는\n두 평면에 수직인 노란 선분 d야.\n\n비스듬한 선분이 아니라\n가장 짧은 공통 수선을 사용해.';

      // ── M-GEO-11 평행선의 성질과 판정 ──
      case '__DIAGRAM:mgeo_parallel_corresponding__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.parallelAngles,
          labels: ['corresponding'],
          markedAngles: ['α', 'α'],
        );
        title = '【동위각】';
        body =
            'l ∥ m일 때\n두 교점의 같은 자리에 있는\n동위각의 크기는 같아.\n\nF 모양은 보조이고\n실제 자리를 먼저 확인해.';
      case '__DIAGRAM:mgeo_parallel_alternate__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.parallelAngles,
          labels: ['alternate'],
          markedAngles: ['α', 'α'],
        );
        title = '【엇각】';
        body = 'l ∥ m일 때\n두 평행선 사이에서 엇갈린\n엇각의 크기는 같아.\n\n횡단선의 양쪽인지 확인해.';
      case '__DIAGRAM:mgeo_parallel_consecutive__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.parallelAngles,
          labels: ['consecutive'],
          markedAngles: ['110°', '70°'],
        );
        title = '【동측내각】';
        body =
            '두 평행선 사이에서\n횡단선의 같은 쪽에 있는 각이야.\n\n110° + 70° = 180°\n두 각은 같은 것이 아니라\n합이 180°야.';
      case '__DIAGRAM:mgeo_parallel_judgment__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.anglePositions,
          labels: ['corresponding'],
          markedAngles: ['65°', '65°'],
        );
        title = '【각으로 평행 판정】';
        body =
            '동위각 한 쌍이 모두 65°야.\n\n동위각이 같으므로\n두 직선은 평행이야.\n\n성질: 평행 → 각\n판정: 각 → 평행';

      // ── M-GEO-12 기본 작도 ──
      case '__DIAGRAM:mgeo_construction_tools__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.basicConstruction,
          labels: ['tools'],
        );
        title = '【작도 도구】';
        body =
            '눈금 없는 자는 두 점을 잇고\n직선을 그어.\n\n컴퍼스는 원호를 그리고\n같은 길이를 옮겨.\n\n각도기와 눈금자는 사용하지 않아.';
      case '__DIAGRAM:mgeo_construction_segment__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.basicConstruction,
          labels: ['segmentCopy'],
        );
        title = '【같은 길이의 선분 복사】';
        body =
            '① 컴퍼스를 AB만큼 벌려.\n② 폭을 유지해 P로 옮겨.\n③ P 중심 원호와 반직선의\n   교점을 Q라고 해.\n\n따라서 PQ = AB야.';
      case '__DIAGRAM:mgeo_construction_angle__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.basicConstruction,
          labels: ['angleCopy'],
        );
        title = '【같은 크기의 각 복사】';
        body =
            '같은 반지름의 원호를 그리고\n원호의 두 교점 사이 거리도\n그대로 옮겨.\n\n같은 반지름과 같은 현이\n같은 크기의 각을 만들어.';
      case '__DIAGRAM:mgeo_construction_parallel__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.basicConstruction,
          labels: ['parallelCopy'],
        );
        title = '【평행선 작도】';
        body =
            '점 P를 지나는 횡단선을 긋고\n직선 l에서 생긴 각을 P로 옮겨\n같은 동위각을 만들어.\n\n동위각이 같으므로 m ∥ l이야.';

      // ── M-GEO-13 이등분 작도 ──
      case '__DIAGRAM:mgeo_perpendicular_bisector__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.bisectorConstruction,
          labels: ['perpendicularBisector'],
        );
        title = '【수직이등분선 작도】';
        body =
            'A, B를 중심으로 같은 반지름의\n원호를 그어 교점 P, Q를 만들어.\n\nP와 Q를 이은 직선은\nAB의 중점 M을 지나고\nAB와 90°로 만나.';
      case '__DIAGRAM:mgeo_angle_bisector__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.bisectorConstruction,
          labels: ['angleBisector'],
        );
        title = '【각의 이등분선 작도】';
        body =
            '① B 중심 원호로 A, C 생성\n② A, C 중심의 같은 원호로 P 생성\n③ B와 P 연결\n\n∠ABP = ∠PBC야.';
      case '__DIAGRAM:mgeo_plp_intersect__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linePlaneIntersection,
        );
        title = '【직선 ∩ 평면 = 교점】';
        body =
            '직선 l이 평면 α를\n'
            '관통할 때\n'
            '만나는 점이 교점 P.\n\n'
            '• 한 점에서 만남\n'
            '• 평면 안에 포함\n'
            '  (무한히 많음)\n'
            '• 평행 (교점 없음)\n'
            '  중 하나\n\n'
            '문제: 파란 점의 이름?';
      case '__DIAGRAM:mgeo_plp_planes__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
        );
        title = '【두 평면의 교선】';
        body =
            '두 평면 α, β가 만나면\n'
            '공통 부분은 직선.\n\n'
            '이 직선을 교선이라 함.\n\n'
            '• 한 직선에서 만남\n'
            '  → 교선\n'
            '• 만나지 않음\n'
            '  → 평행한 두 평면\n\n'
            '교점(점) ≠ 교선(직선)';
      case '__DIAGRAM:mgeo_plp_through__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.lineThroughPoint,
        );
        title = '【점 P를 지나는 직선】';
        body =
            '직선 l 밖의 점 P를\n'
            '지나는 직선 m.\n\n'
            'm과 l의 관계:\n'
            '• 한 점에서 만남\n'
            '• 평행\n'
            '• 꼬인 위치 (공간)\n\n'
            '※ P가 l 위가 아니면\n'
            '   m이 l과 일치할 수\n'
            '   없어.';
      case '__DIAGRAM:mgeo_plp_foot__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.perpendicularFoot,
        );
        title = '【수선의 발】';
        body =
            '점 A에서 직선 l에\n'
            '수직으로 내린 선분의\n'
            '발을 수선의 발.\n\n'
            '• AH ⊥ l (H가 발)\n'
            '• AH = 점과 직선\n'
            '  사이의 최단 거리\n\n'
            '교점과 혼동 주의:\n'
            '수선의 발은\n'
            '「수직」 조건이 있음.';
      case '__DIAGRAM:mgeo_plp_prism__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['AE', 'EFGH'],
        );
        title = '【직육면체로 보기】';
        body =
            '모서리·면의 관계:\n\n'
            '• 모서리 AE ∩ 면 EFGH\n'
            '  = 점 E (교점)\n'
            '• 면 ABCD ∥ 면 EFGH\n'
            '  (평행한 두 평면)\n'
            '• 맞은편 모서리\n'
            '  → 평행 또는 꼬인 위치\n\n'
            '입체 도형으로\n'
            '공간 관계를 확인!';
      case '__DIAGRAM:mgeo_plp_tetra__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.tetrahedron,
          labels: ['AB', 'CD'],
        );
        title = '【사면체 · 꼬인 위치】';
        body =
            '사면체 ABCD에서\n'
            '모서리 AB와 CD는\n\n'
            '• 만나지 않음\n'
            '• 평행도 아님\n'
            '→ 꼬인 위치\n\n'
            '같은 평면에 있지 않은\n'
            '두 직선이 대표 예.\n\n'
            '직육면체에서도\n'
            '마주 보지 않는\n'
            '모서리가 꼬인 위치.';

      // ── 1단계: 외심·내심·사각형·원·입체 ──
      case '__DIAGRAM:mgeo_circumcenter__':
      case '__DIAGRAM:mgeo_circumcenter_def__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.circumcenterProof,
          labels: ['acute', 'legend'],
        );
        title = '【외심 O】';
        body =
            '세 변의 수직이등분선이\n'
            '한 점 O에서 만남.\n\n'
            '• OA = OB = OC\n'
            '• 외접원의 중심\n\n'
            '작도는 2개면 충분.';
      case '__DIAGRAM:mgeo_circumcenter_pos__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.circumcenterProof,
          labels: ['acute', 'legend'],
        );
        title = '【외심의 위치】';
        body =
            '예각: 내부\n'
            '직각: 빗변 중점\n'
            '둔각: 외부\n\n'
            '내심은 항상 내부.';
      case '__DIAGRAM:mgeo_circumcenter_radius__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.circumcenterProof,
          labels: ['radius', 'legend'],
        );
        title = '【외심 거리】';
        body =
            'OA = OB = OC = R\n\n'
            '하나만 알면 나머지 같음.\n'
            '거리가 다르면 외심 아님.';
      case '__DIAGRAM:mgeo_circumcenter_right__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.circumcenterProof,
          labels: ['right', 'legend'],
        );
        title = '【직각삼각형 외심】';
        body =
            'O = 빗변의 중점\n'
            'R = 빗변 ÷ 2\n\n'
            '심화 · 지름을 보면 각은 90°.';
      case '__DIAGRAM:mgeo_inscribed_central__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['inscribed'],
          centerAngle: 80,
          inscribedAngle: 40,
        );
        title = '【외심과 원주각】';
        body =
            '같은 호를 볼 때\n'
            '원주각 = 중심각 ÷ 2.\n\n'
            '지름 → 원주각 90°.\n'
            '같은 호 원주각은 같음.';
      case '__DIAGRAM:mgeo_incenter__':
      case '__DIAGRAM:mgeo_incenter_def__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['bisectors', 'legend'],
        );
        title = '【내심 I】';
        body =
            '세 각의 이등분선이\n'
            '한 점 I에서 만남.\n\n'
            '• 내접원의 중심\n'
            '• 세 변에 접함\n'
            '• 항상 내부';
      case '__DIAGRAM:mgeo_incenter_dist__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['distance', 'legend'],
        );
        title = '【내심 거리】';
        body =
            '변까지 수선의 길이 = r\n'
            '세 거리가 모두 같음.\n\n'
            '수선의 발 = 접점.\n'
            '꼭짓점 등거리는 외심.';
      case '__DIAGRAM:mgeo_incenter_angle__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['angle', 'legend'],
          markedAngles: ['50°', '60°', '', ''],
        );
        title = '【내심 각】';
        body =
            '∠AIB = 90° + ∠C/2\n\n'
            '가운데 글자의\n'
            '맞은편 각을 반으로\n'
            '나누어 90°에 더함.';
      case '__DIAGRAM:mgeo_polygon__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['polygon', '6'],
        );
        title = '【정다각형】';
        body =
            'n각형 내각의 합\n'
            '  (n−2)×180°\n\n'
            '정n각형 한 외각\n'
            '  360° ÷ n\n\n'
            '한 외각 + 이웃 내각\n'
            '  = 180° (평각)\n\n'
            '평행선·평각 성질이\n'
            '사각형에도 이어짐.';
      case '__DIAGRAM:mgeo_chord__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['chord'],
        );
        title = '【현과 중심】';
        body =
            '중심 O에서 현 AB에\n'
            '내린 수선의 발 M.\n\n'
            '• OM ⊥ AB\n'
            '• AM = MB\n\n'
            '→ 현을 이등분\n\n'
            '외심·외접원에서\n'
            '익힌 원이 여기서\n'
            '본격적으로 쓰여.';
      case '__DIAGRAM:mgeo_sector_perimeter__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryCircle,
          labels: ['sector'],
          markedSides: ['r', '', '호의 길이'],
        );
        title = '【부채꼴의 둘레】';
        body =
            '부채꼴의 둘레는\n'
            '두 반지름과 호의 길이의 합이야.\n\n'
            '2r + 2πr × (중심각/360°)';
      case '__DIAGRAM:mgeo_sector_area__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryCircle,
          labels: ['sector'],
          markedSides: ['r', '', '넓이'],
        );
        title = '【부채꼴의 넓이】';
        body =
            '부채꼴의 넓이는\n'
            '원의 넓이에 중심각의 비를 곱해.\n\n'
            'πr² × (중심각/360°)';
      case '__DIAGRAM:mgeo_prism__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleSolid,
          labels: ['prism'],
          markedSides: ['a', 'b', 'c'],
        );
        title = '【직육면체 · 기둥】';
        body =
            '그림: a=가로, b=세로, c=높이.\n\n'
            '• 직육면체의 겉넓이\n'
            '  = 2(ab + bc + ca)\n'
            '  ab 윗·아랫면, bc 옆면,\n'
            '  ca 앞·뒷면 (각 쌍 ×2)\n\n'
            '• 기둥의 부피\n'
            '  = 밑넓이 × 높이\n\n'
            '치수·문자 의미를\n'
            '도형에 맞춰 확인해.';

      // ── 평행·합동·이등변·중심·기타 ──
      case '__DIAGRAM:mgeo_parallel__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.parallelAngles,
        );
        title = '【평행선과 각】';
        body =
            '평행선 l ∥ m + 횡단선.\n\n'
            '• 동위각 같음 (F)\n'
            '• 엇각 같음 (Z)\n'
            '• 동측내각 합 180°\n\n'
            '같은 표시의 각을\n'
            '따라가며 이름을 붙여.';
      case '__DIAGRAM:mgeo_parallel_tri__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.parallelTriangleAngles,
          labels: ['ratio'],
        );
        title = '【평행 + 삼각형】';
        body =
            'DE∥BC인 삼각형을 보고\n'
            '△ADE와 △ABC의 닮음을 확인해.\n\n'
            'AD:AB = AE:AC = DE:BC';
      case '__DIAGRAM:mgeo_triangle_opposite__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['opposite'],
        );
        title = '【대변과 대각】';
        body =
            '∠A와 맞닿지 않은 변은 BC.\n\n• ∠A의 대변 = BC\n• 변 BC의 대각 = ∠A\n\n서로 맞은편인 한 쌍이야.';
      case '__DIAGRAM:mgeo_triangle_sss__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['sss'],
          markedSides: ['4', '5', '8'],
        );
        title = '【SSS 작도】';
        body = '8cm를 먼저 그리고\n양 끝에서 4cm, 5cm\n원호를 그려.\n\n원호의 교점이\n세 번째 꼭짓점이야.';
      case '__DIAGRAM:mgeo_triangle_sas__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['sas'],
          markedSides: ['5', '7'],
          markedAngles: ['60°'],
        );
        title = '【SAS 작도】';
        body = '5cm와 7cm 사이의\n끼인각 60°를 먼저 확인.\n\n각의 두 반직선에\n두 길이를 옮겨.';
      case '__DIAGRAM:mgeo_triangle_asa__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['asa'],
          markedSides: ['7'],
          markedAngles: ['50°', '60°'],
        );
        title = '【ASA 작도】';
        body = '7cm 선분의 양 끝에서\n50°, 60°를 작도.\n\n두 반직선의 교점이\n세 번째 꼭짓점이야.';
      case '__DIAGRAM:mgeo_congruent_sss__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['SSS'],
          markedSides: ['·1', '·2', '·3', '·1', '·2', '·3'],
        );
        title = '【SSS · 세 변】';
        body = '같은 틱의 개수를 맞추면\n대응변 세 쌍이 각각 같아.\n\n각 표시는 필요 없어.';
      case '__DIAGRAM:mgeo_congruent_sas__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['SAS'],
          markedSides: ['·1', '', '·2', '·1', '', '·2'],
          markedAngles: ['60°', '', '', '60°', '', ''],
        );
        title = '【SAS · 끼인각】';
        body = '두 변의 틱과\n그 사이 각의 호를 확인해.\n\n각의 위치가 핵심이야.';
      case '__DIAGRAM:mgeo_congruent_asa__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['ASA'],
          markedSides: ['·1', '', '', '·1', '', ''],
          markedAngles: ['50°', '60°', '', '50°', '60°', ''],
        );
        title = '【ASA · 양 끝각】';
        body = '한 변의 틱과\n그 양 끝각의 호를 확인해.\n\n변이 두 각 사이에 있어.';
      case '__DIAGRAM:mgeo_congruent_sss_incomplete__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['SSS'],
          markedSides: ['·1', '·2', '', '·1', '·2', ''],
        );
        title = '【SSS 완성】';
        body = '대응변 두 쌍이 보여.\n\nSSS까지 남은 것은\n표시 없는 대응변 한 쌍이야.';
      case '__DIAGRAM:mgeo_congruent_sas_incomplete__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['SAS'],
          markedSides: ['·1', '', '·2', '·1', '', '·2'],
        );
        title = '【SAS 완성】';
        body = '대응변 두 쌍이 보여.\n\n두 변이 만나는 꼭짓점의\n끼인각을 채워.';
      case '__DIAGRAM:mgeo_congruent_asa_incomplete__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['ASA'],
          markedSides: ['·1', '', '', '·1', '', ''],
          markedAngles: ['50°', '', '', '50°', '', ''],
        );
        title = '【ASA 완성】';
        body = '한 변과 한 끝각이 보여.\n\n같은 변의 다른 끝각을\n채우면 ASA야.';
      case '__DIAGRAM:mgeo_not_congruent_aaa__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['AAA'],
          markedSides: ['3', '4', '5', '6', '8', '10'],
          markedAngles: ['37°', '53°', '90°', '37°', '53°', '90°'],
        );
        title = '【각만 같으면】';
        body = '각은 같지만 변 길이는\n2배로 다를 수 있어.\n\n모양은 같아도 크기가 달라\n합동을 보장하지 못해.';
      case '__DIAGRAM:mgeo_not_congruent_ssa__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['SSA'],
          markedSides: ['7', '', '10', '7', '', '10'],
          markedAngles: ['', '30°', '', '', '30°', ''],
        );
        title = '【SSA · 끼인각 아님】';
        body = '두 변은 같지만 표시된 각이\n그 두 변 사이에 있지 않아.\n\n일반 합동조건으로\n사용할 수 없어.';
      case '__DIAGRAM:mgeo_right_rhs__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rightTriangleCongruence,
          labels: ['RHS'],
          markedSides: ['6', '10', '', '6', '10', ''],
          markedAngles: ['90°', '', '', '90°', '', ''],
        );
        title = '【RHS】';
        body = '두 직각삼각형에서\n빗변 10cm와 직각변 6cm가\n각각 같아.\n\n→ RHS 합동';
      case '__DIAGRAM:mgeo_right_rha__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rightTriangleCongruence,
          labels: ['RHA'],
          markedSides: ['', '12', '', '', '12', ''],
          markedAngles: ['90°', '', '40°', '90°', '', '40°'],
        );
        title = '【RHA】';
        body = '두 직각삼각형에서\n빗변 12cm와 예각 40°가\n각각 같아.\n\n→ RHA 합동';
      case '__DIAGRAM:mgeo_congruent__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['SAS'],
        );
        title = '【삼각형 합동】';
        body =
            '틱(변)·호(각) 표시를 세어 봐.\n\n'
            '• SSS · SAS · ASA\n'
            '• SAS = 끼인각!\n'
            '• 대응 꼭짓점 순서\n\n'
            '표시가 조건을 말해 줘.';
      case '__DIAGRAM:mgeo_right_cong__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rightTriangleCongruence,
          labels: ['RHS'],
        );
        title = '【직각 합동 · 빗변과 한 변】';
        body =
            '직각 + 빗변 + 다른 한 변.\n\n'
            '• 빗변 = 가장 긴 변\n'
            '  (직각 맞은편)\n'
            '• 직각 표시를 먼저 찾기\n\n'
            '일반 합동과 구분해.';
      case '__DIAGRAM:mgeo_right_parts__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rightTriangleCongruence,
          labels: ['partsB'],
        );
        title = '【빗변·밑변·높이】';
        body =
            '∠B=90°로 찾아.\n\n'
            '• 빗변 AC: 직각 맞은편\n'
            '• 밑변 AB: 밑으로 정한 변\n'
            '• 높이 BC: AB와 수직\n\n'
            '위치가 아니라 직각·수직.';
      case '__DIAGRAM:mgeo_isosceles_side_angle__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC'],
          markedSides: ['·1', '', '·1'],
          markedAngles: ['', '·1', '·1'],
        );
        title = '【같은 변 → 같은 각】';
        body = 'AB=AC이면\n각 변의 맞은편 각이 같아.\n\nAC 맞은편 = ∠B\nAB 맞은편 = ∠C\n→ ∠B=∠C';
      case '__DIAGRAM:mgeo_isosceles_angle_side__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AC_BC'],
          markedAngles: ['·1', '·1', ''],
        );
        title = '【같은 각 → 같은 변】';
        body = '∠A=∠B이면\n각의 맞은편 변이 같아.\n\n∠A 맞은편 = BC\n∠B 맞은편 = CA\n→ BC=CA';
      case '__DIAGRAM:mgeo_isosceles_calc__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC'],
          markedSides: ['·1', '', '·1'],
          markedAngles: ['40°', '70°', '70°'],
        );
        title = '【꼭지각·밑각 계산】';
        body = '두 밑각은 같은 α,\n꼭지각은 β.\n\n2α+β=180°\n\nβ=40°이면\nα=(180−40)÷2=70°';
      case '__DIAGRAM:mgeo_isosceles_judge__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC'],
          markedSides: ['5', '6', '5'],
          markedAngles: ['', '·1', '·1'],
        );
        title = '【이등변 판단】';
        body =
            '두 변이 같거나\n두 각이 같으면 이등변.\n\n'
            '5·5·6 → 이등변\n'
            '40°·60°·80° → 아님\n\n'
            '정삼각형도 이등변에 포함.\n'
            '정보 부족 ≠ 이등변 아님.';
      case '__DIAGRAM:mgeo_isosceles__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
        );
        title = '【이등변 삼각형】';
        body =
            '두 변 같음 ↔ 밑각 같음.\n\n'
            '• 같은 변 맞은편 = 같은 각\n'
            '• 2×밑각 + 꼭지각 = 180°\n\n'
            '틱 표시로 등변을 확인!';
      case '__DIAGRAM:mgeo_inscribed__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['inscribed'],
        );
        title = '【중심각 · 원주각】';
        body =
            '같은 호를 볼 때\n'
            '원주각 = ½ × 중심각.\n\n'
            '• 같은 호 → 원주각 같음\n'
            '• 지름 위 원주각 = 90°\n\n'
            '호를 먼저 표시해.';
      case '__DIAGRAM:mgeo_centroid__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMedian,
          labels: ['A', 'legend'],
          markedSides: ['8', '4'],
        );
        title = '【무게중심 G】';
        body =
            '세 중선의 교점.\n\n'
            '꼭짓점→G : G→중점\n'
            '  = 2 : 1\n\n'
            '전체를 3등분.';
      case '__DIAGRAM:mgeo_midseg__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: ['midseg', 'legend'],
          markedSides: ['5', '10'],
        );
        title = '【중점연결】';
        body =
            '두 변의 중점을 이으면\n'
            '셋째 변과 평행,\n'
            '길이는 1/2.\n\n'
            '중선(2:1)과 구분.';
      case '__DIAGRAM:mgeo_tri_area__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryTriangleArea,
          labels: ['area', 'legend'],
          markedSides: ['8', '5'],
          showHeightLine: true,
        );
        title = '【삼각형 넓이】';
        body =
            '(밑 × 높이) ÷ 2.\n\n'
            '• 높이는 밑변에 수직\n'
            '• 밑을 바꾸면 높이도 변경\n'
            '• 직각: 직각 낀 변 곱÷2';
      case '__DIAGRAM:mgeo_pyth_root__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['pyth', 'legend'],
          markedSides: ['2', '3', ''],
        );
        title = '【피타고라스2】';
        body =
            '직각변 2, 3.\n'
            '2²+3²=13.\n\n'
            '13은 자연수의 제곱이\n'
            '아니므로 빗변은 √13.\n\n'
            '√20은 2√5로 간단히.';
      case '__DIAGRAM:mgeo_pyth__':
      case '__DIAGRAM:mgeo_pyth_len__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['pyth', 'legend'],
          markedSides: ['3', '4', '5'],
        );
        title = '【피타고라스】';
        body =
            'a² + b² = c²\n'
            '(c = 빗변)\n\n'
            '3-4-5, 5-12-13\n'
            '빗변을 먼저 표시.';
      case '__DIAGRAM:mgeo_pyth_conv__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['scalene', 'legend'],
          markedSides: ['3', '5', '4'],
        );
        title = '【피타고라스 역】';
        body =
            '가장 긴 변을 c로 두고\n'
            'a²+b²와 c²를 비교.\n\n'
            '같으면 c의 대각이 직각.';
      case '__DIAGRAM:mgeo_special_rt__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['special30', 'legend'],
          markedAngles: ['60°', '30°'],
        );
        title = '【특수 직각삼각형】';
        body =
            '45-45-90 → 1:1:√2\n'
            '30-60-90 → 1:√3:2\n\n'
            '짧은 변은 30° 대변.\n'
            '빗변은 짧은 변의 2배.';
      case '__DIAGRAM:mgeo_trig__':
      case '__DIAGRAM:mgeo_trig_id__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['trig', 'legend'],
          markedAngles: ['A', ''],
        );
        title = '【삼각비】';
        body =
            '예각 A 기준:\n'
            'sin = 대변/빗변\n'
            'cos = 인접변/빗변\n'
            'tan = 대변/인접변\n\n'
            '각을 바꾸면 대변·인접변이 바뀜.';
      case '__DIAGRAM:mgeo_similar_conditions__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: [
            'similarPair',
            'ratio=2:3',
            'shape=6,6.19,82',
            'caption=6 : 9 = 8 : 12,  ∠A = ∠D  →  SAS 닮음',
          ],
          markedSides: ['6', '', '8', '9', '', '12'],
          markedAngles: ['50°', '', '', '50°', '', ''],
        );
        title = '【SSS · SAS · AA】';
        body =
            '그림은 두 변의 비와 끼인각이 같은 SAS 닮음이야.\n\n'
            'SSS: 세 변의 비\n'
            'SAS: 두 변의 비와 끼인각\n'
            'AA: 두 각\n\n'
            'SAS의 각은 두 변 사이야.';
      case '__DIAGRAM:mgeo_similar_ratio__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: [
            'similarPair',
            'ratio=2:3',
            'caption=BC : EF = 8 : 12 = 2 : 3',
          ],
          markedSides: ['', '8', '', '', '12', ''],
        );
        title = '【닮음비 2:3】';
        body =
            '△ABC와 △DEF의 대응변을 비교해.\n\n'
            'BC = 8, EF = 12\n'
            'BC:EF = 2:3\n\n'
            '길이·높이·둘레는 같은 비야.';
      case '__DIAGRAM:mgeo_shadow__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: ['shadow'],
          markedSides: ['1.5m', '2m', '?', '12m'],
        );
        title = '【그림자와 닮음】';
        body =
            '사람과 나무의 직각삼각형을 비교해.\n\n'
            '키:그림자 = 나무 높이:나무 그림자\n'
            '햇빛은 평행해서 AA 닮음이야.';
      case '__DIAGRAM:mgeo_area_ratio__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: ['1:2', '1:4'],
        );
        title = '【넓이의 비】';
        body =
            '길이를 2배로 키우면\n'
            '가로와 세로가 각각 2배야.\n\n'
            '넓이는 2×2=4배가 돼.';
      case '__DIAGRAM:mgeo_volume_ratio__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleSolid,
          labels: ['coneRatio', 'caption=닮음비 1 : 2  →  부피비 1 : 8'],
          markedSides: ['h', '2h'],
        );
        title = '【부피의 비】';
        body =
            '원뿔 그릇과 물을 닮은 입체로 봐.\n\n'
            '높이비가 1:2면\n'
            '부피비는 1³:2³=1:8이야.';
      case '__DIAGRAM:mgeo_three_parallel__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.parallelAngles,
          labels: ['threeParallel'],
          markedSides: ['4', '6', 'x', '9'],
        );
        title = '【세 평행선】';
        body =
            'l∥m∥n이 두 직선을 자르면\n'
            '잘린 선분의 비가 서로 같아.\n\n'
            '4:6 = x:9처럼 비례식을 세워.';
      case '__DIAGRAM:mgeo_trapezoid_ef__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['trapezoidEF', 'ratio=1:2'],
          markedSides: ['6', '?', '12'],
        );
        title = '【사다리꼴의 중간 선분】';
        body =
            '평행한 두 밑변 사이의 선분은\n'
            '위치에 따라 가중평균이 돼.\n\n'
            '중점이면 두 밑변의 평균이야.';
      case '__DIAGRAM:mgeo_midsegment__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: ['midseg', 'pts=M,N'],
          markedSides: ['?', '14'],
        );
        title = '【중점연결정리】';
        body =
            '두 변의 중점을 이은 선분은\n'
            '셋째 변과 평행하고 길이는 절반이야.\n\n'
            'MN = BC÷2';
      case '__DIAGRAM:mgeo_centroid_six__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidSixAreas,
          labels: ['6조각', '1:1:1:1:1:1'],
        );
        title = '【무게중심과 6조각】';
        body =
            '세 중선을 모두 그으면 삼각형이 6조각으로 나뉘어.\n\n'
            '여섯 조각의 넓이는 서로 같아.';
      case '__DIAGRAM:mgeo_centroid_parallel__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMedian,
          labels: ['A', 'parallel', '2:3', 'EF'],
          markedSides: ['12', '18'],
        );
        title = '【무게중심을 지나는 평행선】';
        body =
            'G를 지나 BC와 평행한 선분은\n'
            '작은 삼각형과 큰 삼각형을 닮게 해.\n\n'
            '닮음비는 2:3이야.';
      case '__DIAGRAM:mgeo_similar__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleCongruence,
          labels: [
            'similarPair',
            'ratio=1:2',
            'shape=4.9,4,60',
            'caption=∠A = ∠D,  ∠B = ∠E  →  AA 닮음',
          ],
          markedAngles: ['50°', '60°', '', '50°', '60°', ''],
        );
        title = '【닮음】';
        body =
            'AA · SAS(비) · SSS(비).\n\n'
            '• 대응 순서 맞추기\n'
            '• 변의 비 = 닮음비\n'
            '• 넓이 비 = (닮음비)²\n\n'
            '합동과 달리 크기만 달라도 OK.';
      case '__DIAGRAM:mgeo_para__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['parallelogram'],
        );
        title = '【평행사변형】';
        body =
            '대변 평행·같음\n'
            '대각 같음\n'
            '동측내각 보각\n'
            '대각선 중점 교차\n\n'
            '성질 vs 판별 조건을 구분.';
      case '__DIAGRAM:mgeo_diag_area__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['diagonals'],
        );
        title = '【대각선과 넓이】';
        body =
            '평행사변형 ABCD\n\n'
            '· 한 대각선 AC\n'
            '  → △ABC = △ADC = ½S\n\n'
            '· 두 대각선 교점 M\n'
            '  → 네 삼각형 넓이 모두 ¼S\n\n'
            '일반 사각형은\n'
            '등분이 보장되지 않음.';
      case '__DIAGRAM:mgeo_point_p__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['parallelogram'],
        );
        title = '【내부의 점 P】';
        body =
            '평행사변형 ABCD + 점 P\n\n'
            'S(△PAB)+S(△PCD)\n'
            '  = S(△PAD)+S(△PBC)\n'
            '  = ½ × S(ABCD)\n\n'
            'AB∥CD → 높이의 합 = h.\n'
            '네 조각 합 = 전체.';
      case '__DIAGRAM:mgeo_special_q__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['rectangle'],
        );
        title = '【특수 사각형】';
        body =
            '직사 · 마름모 · 정사 · 사다리꼴.\n\n'
            '정사 ⊂ 직사 ∩ 마름모\n'
            '마름모 대각선 ⊥\n'
            '직사 대각선 길이 같음\n'
            '사다리꼴: 한 쌍 대변 ∥';
      case '__DIAGRAM:mgeo_part_circumference__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['partCircumference'],
        );
        title = '【원주】';
        body =
            '굽은 테두리 전체.\n\n'
            '길이는 2πr.\n'
            '이름은 그 선 자체.\n\n'
            '한 조각은 호.';
      case '__DIAGRAM:mgeo_part_chord__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['partChord'],
        );
        title = '【현】';
        body =
            '원 위의 두 점 A, B를\n'
            '곧게 이은 선분.\n\n'
            '끝은 원 위,\n'
            '가운데는 원 안.\n\n'
            '중심을 지나면 지름.';
      case '__DIAGRAM:mgeo_part_arc__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['partArc'],
        );
        title = '【호】';
        body =
            '두 점 A, B 사이의\n'
            '굽은 테두리.\n\n'
            '그림은 짧은 호.\n'
            '테두리 전체는 원주.';
      case '__DIAGRAM:mgeo_part_secant__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['partSecant'],
        );
        title = '【할선】';
        body =
            '원과 두 점에서 만나\n'
            '밖으로 이어진 직선.\n\n'
            '안의 선분은 현.\n'
            '한 점만 만나면 접선.';
      case '__DIAGRAM:mgeo_part_segment__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['partSegment'],
        );
        title = '【활꼴】';
        body =
            '현과 호가 가둔 영역.\n\n'
            '부채꼴은 중심을 포함.\n'
            '활꼴은 현 바깥쪽 면.';
      case '__DIAGRAM:mgeo_part_inscribed__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['partInscribed'],
        );
        title = '【원주각】';
        body =
            '꼭짓점 C가 원 위.\n\n'
            '중심의 각은 중심각.\n'
            '원주는 선, 원주각은 각.';
      case '__DIAGRAM:mgeo_revolution__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleSolid,
          labels: ['cylinder'],
        );
        title = '【회전체】';
        body =
            '직사각형을 한 변을 축으로 돌리면 원기둥이 돼.\n\n'
            '축에 수직으로 자르면 원이 나와.\n'
            '축을 포함해서 자르면 직사각형이 나와.';
      case '__DIAGRAM:mgeo_cone__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleSolid,
          labels: ['cone'],
        );
        title = '【원뿔】';
        body =
            '옆면은 전개하면 부채꼴이야.\n'
            '부채꼴의 호는 밑면의 원주와 같아.\n\n'
            '원뿔대는 이 원뿔을 밑면과 평행하게 자른 모양이야.';
      case '__DIAGRAM:mgeo_sphere__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleSolid,
          labels: ['sphere'],
        );
        title = '【구】';
        body =
            '겉넓이는 4πr²야.\n'
            '부피는 (4/3)πr³이야.\n\n'
            '구를 감싸는 원기둥의 높이는 지름 2r이야.';
      default:
        return Center(
          child: Text(
            '다이어그램 준비 중',
            style: textStyle.copyWith(color: Colors.white54),
          ),
        );
    }

    return _buildGeoTheoryDiagramRow(
      extras: extras,
      title: title,
      body: body,
      contentSize: contentSize,
      textStyle: textStyle,
    );
  }

  /// 중등 함수 이론 그래프 마커 → 설명 + CoordinateGrid
  Widget _buildMiddleFnTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late final String title;
    late final String body;
    Widget graph;

    switch (marker) {
      case '__DIAGRAM:mfn_axes__':
        title = '【좌표평면 · 축】';
        body =
            'x축(가로)·y축(세로)\n'
            '원점 (0,0).\n\n'
            '오른쪽·위 = +\n'
            '왼쪽·아래 = −\n\n'
            '점 = (x, y)\n'
            '가로 먼저, 세로 나중!';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -5,
          maxCoord: 5,
          enabled: false,
          latticePoints: const [GridPoint(0, 0)],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_quadrants__':
        title = '【사분면】';
        body =
            '① (2,3)  오른위\n'
            '② (−3,2) 왼위\n'
            '③ (−2,−3) 왼아래\n'
            '④ (3,−2) 오른아래\n\n'
            '축 위 점 = 사분면 아님';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -5,
          maxCoord: 5,
          enabled: false,
          latticePoints: const [
            GridPoint(2, 3),
            GridPoint(-3, 2),
            GridPoint(-2, -3),
            GridPoint(3, -2),
          ],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_plot__':
        title = '【점 찍기】';
        body =
            '예) (3, −2)\n'
            '① 원점 시작\n'
            '② 오른쪽 3\n'
            '③ 아래 2\n\n'
            '(3,2) ≠ (2,3)\n'
            '순서 바꾸면 다른 점!';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -5,
          maxCoord: 5,
          enabled: false,
          latticePoints: const [GridPoint(3, -2), GridPoint(2, 3)],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_slope__':
        title = '【변화량 · 기울기】';
        body =
            'A(1,2) → B(4,5)\n'
            'Δx(x의 변화량)=3\n'
            'Δy(y의 변화량)=3\n'
            'm = (Δy)/(Δx) = 3/3 = 1\n\n'
            '직선은 y=x+1 (우상향)';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -2,
          maxCoord: 7,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 0,
              slopeNumerator: 1,
              slopeDenominator: 1,
              yIntercept: 1,
            ),
          ],
          hintPoints: const [GridPoint(1, 2), GridPoint(4, 5)],
          showPointCoordinates: true,
          showDeltaHints: true,
        );
      case '__DIAGRAM:mfn_proportional__':
        title = '【정비례 y=ax】';
        body =
            '원점을 지나는 직선.\n\n'
            '파랑: y=x  (a=1)\n'
            '초록: y=2x (a=2, 더 가파름)\n\n'
            'a = 기울기 m';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -5,
          maxCoord: 5,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: 1,
              slopeDenominator: 1,
              yIntercept: 0,
            ),
            GraphLineDescriptor(
              index: 2,
              slopeNumerator: 2,
              slopeDenominator: 1,
              yIntercept: 0,
            ),
          ],
        );
      case '__DIAGRAM:mfn_linear__':
        title = '【일차 y=mx+b】';
        body =
            '파랑: y=x+2 (원점 안 지남)\n'
            '  m=1, b=2 (y절편)\n\n'
            '초록: y=x−1 도 m=1\n'
            '→ 평행 (같은 기울기)';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -5,
          maxCoord: 5,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: 1,
              slopeDenominator: 1,
              yIntercept: 2,
            ),
            GraphLineDescriptor(
              index: 2,
              slopeNumerator: 1,
              slopeDenominator: 1,
              yIntercept: -1,
            ),
          ],
        );
      case '__DIAGRAM:mfn_intercepts__':
        title = '【x·y 절편】';
        body =
            'y=−½x+2\n\n'
            'y절편: x=0 → (0,2)\n'
            'x절편: y=0 → (4,0)\n\n'
            '두 절편으로 직선 확정!';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -2,
          maxCoord: 6,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 0,
              slopeNumerator: -1,
              slopeDenominator: 2,
              yIntercept: 2,
            ),
          ],
          xIntercept: 4,
          yIntercept: 2,
          latticePoints: const [GridPoint(0, 2), GridPoint(4, 0)],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_meet__':
        title = '【두 직선의 교점】';
        body =
            '파랑 y=2x+1\n'
            '초록 y=−x+7\n\n'
            '2x+1=−x+7\n'
            'x=2, y=5\n'
            '교점 (2, 5)';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -2,
          maxCoord: 8,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: 2,
              slopeDenominator: 1,
              yIntercept: 1,
            ),
            GraphLineDescriptor(
              index: 2,
              slopeNumerator: -1,
              slopeDenominator: 1,
              yIntercept: 7,
            ),
          ],
          latticePoints: const [GridPoint(2, 5)],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_tri_int__':
        title = '【절편 삼각형】';
        body =
            'O 원점\n'
            'A x절편 (4, 0)\n'
            'B y절편 (0, 2)\n\n'
            '넓이 = ½×4×2=4';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -1,
          maxCoord: 6,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 0,
              slopeNumerator: -1,
              slopeDenominator: 2,
              yIntercept: 2,
            ),
          ],
          xIntercept: 4,
          yIntercept: 2,
          latticePoints: const [
            GridPoint(0, 0),
            GridPoint(4, 0),
            GridPoint(0, 2),
          ],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_two_tri__':
        title = '【두 직선과 y축 삼각형】';
        body =
            '파랑 y=x+1\n'
            '초록 y=−x+5\n\n'
            '교점 (2, 3)\n'
            'y절편 1과 5\n'
            '넓이 = ½×4×2=4';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -1,
          maxCoord: 6,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: 1,
              slopeDenominator: 1,
              yIntercept: 1,
            ),
            GraphLineDescriptor(
              index: 2,
              slopeNumerator: -1,
              slopeDenominator: 1,
              yIntercept: 5,
            ),
          ],
          latticePoints: const [
            GridPoint(0, 1),
            GridPoint(0, 5),
            GridPoint(2, 3),
          ],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_oapb__':
        title = '【사각형 O-A-P-B】';
        body =
            'O 원점, A x절편\n'
            'P 교점, B y절편\n\n'
            '대각선 OP\n'
            '넓이 = △OAP + △OPB';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -1,
          maxCoord: 8,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: -2,
              slopeDenominator: 1,
              yIntercept: 8,
            ),
            GraphLineDescriptor(
              index: 2,
              slopeNumerator: 1,
              slopeDenominator: 1,
              yIntercept: 2,
            ),
          ],
          latticePoints: const [
            GridPoint(0, 0),
            GridPoint(4, 0),
            GridPoint(2, 4),
            GridPoint(0, 2),
          ],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_parabola_a__':
        title = '【y=ax² 폭 비교】';
        body =
            '둘 다 꼭짓점 (0,0).\n\n'
            '파랑: y=x²\n'
            '초록: y=2x² (더 좁음)\n\n'
            '|a| 큼 → 좁고 가파름\n'
            'a>0 → ∪ 아래로 볼록';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -4,
          maxCoord: 4,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: 1,
              aDenominator: 1,
              showVertex: true,
            ),
            ParabolaDescriptor(
              index: 1,
              aNumerator: 2,
              aDenominator: 1,
              showVertex: true,
            ),
          ],
        );
      case '__DIAGRAM:mfn_parabola_vertex__':
        title = '【꼭짓점형】';
        body =
            'y=−(x−1)²+3\n\n'
            '꼭짓점 (1, 3)\n'
            '축 x=1\n'
            'a<0 → ∩ 위로 볼록\n'
            '최댓값 = 3';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -3,
          maxCoord: 5,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: -1,
              aDenominator: 1,
              b: 2,
              c: 2,
              showVertex: true,
            ),
          ],
        );
      case '__DIAGRAM:mfn_parabola_shift__':
        title = '【위·아래 이동】';
        body =
            'y=x²  (원점)\n'
            'y=x²−2 (아래로 2)\n\n'
            '꼭짓점 (0, c)\n'
            '축 = y축 유지';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -4,
          maxCoord: 4,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: 1,
              aDenominator: 1,
              showVertex: true,
            ),
            ParabolaDescriptor(
              index: 1,
              aNumerator: 1,
              aDenominator: 1,
              c: -2,
              showVertex: true,
            ),
          ],
        );
      case '__DIAGRAM:mfn_inverse__':
        title = '【반비례 y=a/x】';
        body =
            'xy = 6 → y=6/x\n'
            '제1: (2,3)(3,2)\n'
            '제3: (−2,−3)(−3,−2)\n\n'
            '· 곱이 일정 (쌍곡선)\n'
            '· 원점·축을 안 지남\n'
            '· a>0 → 1·3사분면';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -7,
          maxCoord: 7,
          enabled: false,
          hyperbolaProducts: const [6],
          latticePoints: const [
            GridPoint(2, 3),
            GridPoint(3, 2),
            GridPoint(-2, -3),
            GridPoint(-3, -2),
          ],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_slope_rank__':
        title = '【기울기 비교】';
        body =
            '세 직선 (모두 원점 통과)\n\n'
            '파랑 m=2 (가파른 우상향)\n'
            '초록 m=½ (완만 우상향)\n'
            '주황 m=−1 (우하향)\n\n'
            'm 큰 순: 파랑>초록>주황\n'
            '|m| 큰 순: 파랑>주황>초록';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -5,
          maxCoord: 5,
          enabled: false,
          graphLines: const [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: 2,
              slopeDenominator: 1,
              yIntercept: 0,
            ),
            GraphLineDescriptor(
              index: 2,
              slopeNumerator: 1,
              slopeDenominator: 2,
              yIntercept: 0,
            ),
            GraphLineDescriptor(
              index: 3,
              slopeNumerator: -1,
              slopeDenominator: 1,
              yIntercept: 0,
            ),
          ],
        );
      case '__DIAGRAM:mfn_parabola_shift_x__':
        title = '【좌우 이동】';
        body =
            'y=(x−2)²\n'
            '꼭짓점 (2, 0)\n'
            '축 x=2\n\n'
            'y=x² 을 오른쪽 2\n'
            '※ y=(x+2)² 는\n'
            '  왼쪽 (p=−2)!';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -2,
          maxCoord: 6,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: 1,
              aDenominator: 1,
              b: -4,
              c: 4,
              showVertex: true,
            ),
          ],
        );
      case '__DIAGRAM:mfn_roots__':
        title = '【x절편 = 방정식 해】';
        body =
            'y=(x−1)(x−4)\n'
            '= x²−5x+4\n\n'
            'x절편 1, 4\n'
            '(x축과 두 번 만남)\n\n'
            'y=0 의 해가 곧 절편!';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -1,
          maxCoord: 6,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: 1,
              aDenominator: 1,
              b: -5,
              c: 4,
              showVertex: true,
            ),
          ],
          latticePoints: const [GridPoint(1, 0), GridPoint(4, 0)],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      case '__DIAGRAM:mfn_discriminant__':
        title = '【판별식 D와 교점】';
        body =
            '파랑 D>0: y=x²−4\n'
            '  → 두 교점 (±2,0)\n'
            '초록 D=0: y=(x−1)²\n'
            '  → 접함 (1,0)\n'
            '주황 D<0: y=x²+2\n'
            '  → 안 만남\n\n'
            'D = b²−4ac';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -4,
          maxCoord: 4,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: 1,
              aDenominator: 1,
              c: -4,
              showVertex: true,
            ),
            ParabolaDescriptor(
              index: 1,
              aNumerator: 1,
              aDenominator: 1,
              b: -2,
              c: 1,
              showVertex: true,
            ),
            ParabolaDescriptor(
              index: 2,
              aNumerator: 1,
              aDenominator: 1,
              c: 2,
              showVertex: true,
            ),
          ],
        );
      case '__DIAGRAM:mfn_maxmin__':
        title = '【최대 · 최소】';
        body =
            'y=−(x−1)²+4\n'
            '꼭짓점 (1, 4)\n'
            'a<0 → 최댓값 4\n'
            '최솟값 없음\n\n'
            '∪ 이면 최솟값=q\n'
            '∩ 이면 최댓값=q';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -3,
          maxCoord: 5,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: -1,
              aDenominator: 1,
              b: 2,
              c: 3,
              showVertex: true,
            ),
          ],
        );
      case '__DIAGRAM:mfn_from_graph__':
        title = '【그래프 → 식】';
        body =
            '읽는 순서\n'
            '① ∩ 위로 볼록 (a<0)\n'
            '② 꼭짓점 (1,3)\n'
            '③ 틀 y=a(x−1)²+3\n'
            '④ 한 점으로 a\n\n'
            '예: 점 (3,−1) 대입 가능';
        graph = CoordinateGrid(
          mode: CoordinateGridMode.slopeGraph,
          minCoord: -3,
          maxCoord: 5,
          enabled: false,
          parabolas: const [
            ParabolaDescriptor(
              index: 0,
              aNumerator: -1,
              aDenominator: 1,
              b: 2,
              c: 2,
              showVertex: true,
            ),
          ],
          latticePoints: const [GridPoint(1, 3), GridPoint(3, -1)],
          showLatticeDots: true,
          showPointCoordinates: true,
        );
      default:
        return Center(
          child: Text(
            '그래프 준비 중',
            style: textStyle.copyWith(color: Colors.white54),
          ),
        );
    }

    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.92,
      height: 1.32,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: TheoryScrollMoreHint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: leftStyle.copyWith(
                    color: const Color(0xFF80DEEA),
                    fontSize: contentSize * 1.05,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: leftStyle.copyWith(
                    color: const Color(0xFFFFE082),
                    fontSize: contentSize * 0.9,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            clipBehavior: Clip.hardEdge,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = math
                    .min(constraints.maxWidth, constraints.maxHeight)
                    .clamp(100.0, 320.0);
                return Center(
                  child: SizedBox(width: side, height: side, child: graph),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// 고등 함수 이론 그래프 (유리·무리 표준형 등)
  Widget _buildHighFnTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    late final GeometryDiagramExtras extras;
    late final String title;
    late final String body;

    switch (marker) {
      case '__DIAGRAM:hfn_const__':
        return _hfnCoordRow(
          title: '【상수함수 y=c】',
          body:
              '가로 직선 y=2\n'
              '치역 {2}\n'
              '일대일 아님',
          contentSize: contentSize,
          textStyle: textStyle,
          graph: const CoordinateGrid(
            mode: CoordinateGridMode.slopeGraph,
            minCoord: -4,
            maxCoord: 4,
            enabled: false,
            graphLines: [
              GraphLineDescriptor(
                index: 0,
                slopeNumerator: 0,
                slopeDenominator: 1,
                yIntercept: 2,
              ),
            ],
            yIntercept: 2,
          ),
        );
      case '__DIAGRAM:hfn_identity__':
        return _hfnCoordRow(
          title: '【항등 y=x】',
          body:
              '기울기 1\n'
              '원점 통과\n'
              '역함수=자신',
          contentSize: contentSize,
          textStyle: textStyle,
          graph: const CoordinateGrid(
            mode: CoordinateGridMode.slopeGraph,
            minCoord: -4,
            maxCoord: 4,
            enabled: false,
            graphLines: [
              GraphLineDescriptor(
                index: 0,
                slopeNumerator: 1,
                slopeDenominator: 1,
                yIntercept: 0,
              ),
            ],
          ),
        );
      case '__DIAGRAM:hfn_hole__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(x²-1)/(x-1)', 'continuous', '1', 'x+1'],
          markedSides: ['removable', '1', '2'],
        );
        title = '구멍 (1, 2)';
        body =
            '(x²−1)/(x−1)은 약분하면 x+1이 됩니다. '
            'x=1은 원래 분모가 0이라 빼야 합니다. '
            '직선 y=x+1 위의 (1, 2)만 비어 있으니, 이 점을 구멍이라고 합니다.';
      case '__DIAGRAM:hfn_rat_base__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2/x', 'teach'],
          markedSides: ['aqp', '2', '0', '0'],
        );
        title = 'y=2/x';
        body =
            'x=0이면 분모가 0이라 그 값은 정하지 않습니다. '
            'x가 커지면 y는 0에 다가가지만 닿지 않습니다. '
            '가지는 제1사분면과 제3사분면에 있고, 원점은 지나지 않습니다.';
      case '__DIAGRAM:hfn_rat_a__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['', 'teach'],
          markedSides: ['aqpcompare', '1', '2', '4', 'guide=1'],
        );
        title = 'y=1/x, y=2/x, y=4/x';
        body =
            'x=1에서 세 곡선의 y는 1, 2, 4야. '
            '|a|가 클수록 곡선이 원점에서 더 멀리 벌어지지만, 점근선은 모두 x=0, y=0 그대로야.';
      case '__DIAGRAM:hfn_rat_p__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['1/(x-2)', 'teach'],
          markedSides: ['aqp', '1', '2', '0'],
        );
        title = 'y=1/(x−2)';
        body =
            'y=1/x를 오른쪽으로 2만큼 옮긴 식입니다. '
            '수직점근선도 같이 옮겨 x=2가 됩니다. '
            '수평점근선은 y=0 그대로입니다.';
      case '__DIAGRAM:hfn_rat_q__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['1/x+1', 'teach'],
          markedSides: ['aqp', '1', '0', '1'],
        );
        title = 'y=1/x+1';
        body =
            'y=1/x를 위로 1만큼 올린 식입니다. '
            '수평점근선이 y=1로 올라가고, 수직점근선은 x=0 그대로입니다. '
            'y=1/(x+1)은 분모 안으로 넣은 식이라 수직점근선이 x=−1로 옮겨집니다.';
      case '__DIAGRAM:hfn_rat_std__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2/(x-1)+3', 'teach'],
          markedSides: ['aqp', '2', '1', '3'],
        );
        title = 'y=2/(x−1)+3';
        body =
            '수직점근선은 x=1, 수평점근선은 y=3입니다. '
            '두 점근선이 만나는 (1, 3)은 대칭의 중심이고, 그래프 위의 점은 아닙니다. '
            '정의역은 x≠1, 치역은 y≠3입니다.';
      case '__DIAGRAM:hfn_rat_quad__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['1/(x-2)+3', 'teach'],
          markedSides: ['aqp', '1', '2', '3'],
        );
        title = 'y=1/(x−2)+3';
        body =
            '점근선의 교점 (2, 3)을 기준으로 보면 오른쪽 위와 왼쪽 아래입니다. '
            '좌표평면의 사분면은 축으로 봅니다. '
            '(1, 2)는 제1사분면이고, (−1, 8/3)은 제2사분면입니다.';
      case '__DIAGRAM:hfn_rat_convert__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2+7/(x-3)', 'teach'],
          markedSides: ['aqp', '7', '3', '2'],
        );
        title = 'y=2+7/(x−3)';
        body =
            '(2x+1)/(x−3)을 나누면 2+7/(x−3)이 됩니다. '
            '수직점근선은 x=3, 수평점근선은 y=2입니다. '
            '중심 (3, 2)는 그래프 위에 없습니다.';
      case '__DIAGRAM:hfn_rat_read__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['-2/(x+1)+3', 'teach'],
          markedSides: ['aqp', '-2', '-1', '3'],
        );
        title = 'y=−2/(x+1)+3';
        body =
            'a가 음수이므로 중심 (−1, 3)을 기준으로 왼쪽 위, 오른쪽 아래에 가지가 있습니다. '
            '수직점근선은 x=−1, 수평점근선은 y=3입니다. '
            '중심의 오른쪽 가지는 수평점근선보다 아래입니다.';
      case '__DIAGRAM:hfn_rat_from__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['3/(x-2)-1', 'teach'],
          markedSides: ['aqp', '3', '2', '-1'],
        );
        title = 'y=3/(x−2)−1';
        body =
            '점근선이 x=2, y=−1이고 점 (3, 2)를 지나면 a는 3입니다. '
            'x=3을 다시 넣으면 y=2가 되어 점이 맞습니다.';
      case '__DIAGRAM:hfn_rat_intercept__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2/(x-1)+1', 'teach'],
          markedSides: ['aqp', '2', '1', '1'],
        );
        title = 'y=2/(x−1)+1';
        body =
            'y=0으로 두면 x절편은 (−1, 0)입니다. '
            'x=0으로 두면 y절편은 (0, −1)입니다. '
            '수평점근선이 y=0이면 x절편이 없고, 수직점근선이 x=0이면 y절편이 없습니다.';
      case '__DIAGRAM:hfn_rat_overlap__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['3/(x-1)+4', 'teach'],
          markedSides: ['aqp', '3', '1', '4'],
        );
        title = 'y=3/(x−1)+4';
        body =
            'y=3/(x+2)−1을 오른쪽 3, 위 5로 옮기면 a, p, q가 이 그래프와 같아 완전히 겹칩니다. '
            'a만 다르면 점근선이 같아도 전체가 겹치지 않습니다.';
      case '__DIAGRAM:hfn_rad_base__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√x', 'teach'],
          markedSides: ['sqrt', '1', '0', '0'],
        );
        title = '【y=√x】';
        body =
            '시작 (0,0)\n'
            '정의역 x≥0\n'
            '치역 y≥0';
      case '__DIAGRAM:hfn_rad_a__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2√x', 'teach'],
          markedSides: ['sqrt', '2', '0', '0'],
        );
        title = '【y=2√x】';
        body =
            'a=2 신축\n'
            '시작 원점 유지';
      case '__DIAGRAM:hfn_rad_p__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x-2)', 'teach'],
          markedSides: ['sqrt', '1', '2', '0'],
        );
        title = '【좌우 이동】';
        body =
            '시작 (2,0)\n'
            '정의역 x≥2';
      case '__DIAGRAM:hfn_rad_q__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√x+1', 'teach'],
          markedSides: ['sqrt', '1', '0', '1'],
        );
        title = '【상하 이동】';
        body =
            '시작 (0,1)\n'
            '치역 y≥1';
      case '__DIAGRAM:hfn_rad_std__':
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x-1)+2', 'teach'],
          markedSides: ['sqrt', '1', '1', '2'],
        );
        title = '【표준형】';
        body =
            'y=√(x−1)+2\n'
            '시작 (1,2)\n'
            '정의역 x≥1';
      case '__DIAGRAM:hfn_exp__':
        return _hfnCoordRow(
          title: '【y=2ˣ 개형】',
          body:
              '증가·(0,1)\n'
              '점근선 y=0\n'
              '치역 y>0\n\n'
              '점: (−1,0.5)\n'
              '(0,1)(1,2)(2,4)',
          contentSize: contentSize,
          textStyle: textStyle,
          graph: const CoordinateGrid(
            mode: CoordinateGridMode.slopeGraph,
            minCoord: -2,
            maxCoord: 5,
            enabled: false,
            latticePoints: [
              GridPoint(-1, 0),
              GridPoint(0, 1),
              GridPoint(1, 2),
              GridPoint(2, 4),
            ],
            showLatticeDots: true,
            showPointCoordinates: true,
          ),
        );
      case '__DIAGRAM:hfn_log__':
        return _hfnCoordRow(
          title: '【y=log₂x 개형】',
          body:
              '증가·(1,0)\n'
              '점근선 x=0\n'
              '정의역 x>0\n\n'
              '점: (1,0)(2,1)\n'
              '(4,2)(½,−1)',
          contentSize: contentSize,
          textStyle: textStyle,
          graph: const CoordinateGrid(
            mode: CoordinateGridMode.slopeGraph,
            minCoord: -1,
            maxCoord: 5,
            enabled: false,
            latticePoints: [GridPoint(1, 0), GridPoint(2, 1), GridPoint(4, 2)],
            showLatticeDots: true,
            showPointCoordinates: true,
          ),
        );
      default:
        return Center(
          child: Text(
            '그래프 준비 중',
            style: textStyle.copyWith(color: Colors.white54),
          ),
        );
    }

    final graphOnLeft =
        marker == '__DIAGRAM:hfn_hole__' ||
        marker.startsWith('__DIAGRAM:hfn_rat_');
    return _buildGeoTheoryDiagramRow(
      extras: extras,
      title: title,
      body: body,
      contentSize: contentSize,
      textStyle: textStyle,
      graphOnLeft: graphOnLeft,
    );
  }

  Widget _hfnCoordRow({
    required String title,
    required String body,
    required double contentSize,
    required TextStyle textStyle,
    required Widget graph,
  }) {
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.92,
      height: 1.32,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: leftStyle.copyWith(
                    color: const Color(0xFF80DEEA),
                    fontSize: contentSize * 1.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: leftStyle.copyWith(color: const Color(0xFFFFE082)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            clipBehavior: Clip.hardEdge,
            child: graph,
          ),
        ),
      ],
    );
  }

  /// 고등 방정식·부등식 이론 도식
  Widget _buildHighEqTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    switch (marker) {
      case '__DIAGRAM:heq_method_pick__':
        return _buildGeoTheoryDiagramRow(
          extras: const GeometryDiagramExtras(
            kind: GeometryDiagramKind.perpendicularLines,
            labels: ['system'],
          ),
          title: '【방법 고르기】',
          body:
              '① 한 식 일차 → 대입\n'
              '② 인수 쉬운 식 →\n'
              '   일차 관계 후 대입\n'
              '③ 이차 부분 동일 →\n'
              '   두 식 차 후 대입\n\n'
              '계산 전에 구조를 보세요!',
          contentSize: contentSize,
          textStyle: textStyle,
        );
      case '__DIAGRAM:heq_synthetic__':
        return _buildHeqSyntheticDiagram(
          contentSize: contentSize,
          textStyle: textStyle,
        );
      case '__DIAGRAM:heq_region__':
        return _buildHeqRegionDiagram(
          contentSize: contentSize,
          textStyle: textStyle,
        );
      case '__DIAGRAM:heq_abs_two__':
        return _buildHeqAbsTwoDiagram(
          contentSize: contentSize,
          textStyle: textStyle,
        );
      case '__DIAGRAM:heq_sign_chart__':
        return _buildHeqSignChartDiagram(
          contentSize: contentSize,
          textStyle: textStyle,
        );
      default:
        return Center(
          child: Text(
            '도식 준비 중',
            style: textStyle.copyWith(color: Colors.white54),
          ),
        );
    }
  }

  Widget _buildHeqSyntheticDiagram({
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.9,
      height: 1.3,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '【조립제법 표】',
                  style: leftStyle.copyWith(
                    color: const Color(0xFF80DEEA),
                    fontSize: contentSize * 1.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'r=1 로 나누기:\n'
                  '1 | 1  −6  11  −6\n'
                  '  |     1  −5   6\n'
                  '  ---------------\n'
                  '    1  −5   6  | 0\n\n'
                  '몫 x²−5x+6\n'
                  '나머지 0 → (x−1) 인수',
                  style: leftStyle.copyWith(color: const Color(0xFFFFE082)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            child: Center(
              child: Text(
                '1  |  1   −6   11   −6\n'
                '   |      1   −5    6\n'
                '   -------------------\n'
                '      1   −5    6  | 0\n\n'
                '→ (x−1)(x−2)(x−3)=0',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFFFFF59D),
                  fontSize: contentSize * 1.05,
                  fontWeight: FontWeight.bold,
                  height: 1.45,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeqRegionDiagram({
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.9,
      height: 1.3,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Text(
              '【영역 그래프】\n\n'
              '예) x≥0, y≥0,\n'
              'x+y≤3\n\n'
              '1사분면 삼각형\n'
              '경계 포함(실선)\n'
              '시험점 (1,1) ✓',
              style: leftStyle.copyWith(color: const Color(0xFFFFE082)),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            clipBehavior: Clip.hardEdge,
            child: CoordinateGrid(
              mode: CoordinateGridMode.slopeGraph,
              minCoord: -1,
              maxCoord: 5,
              enabled: false,
              graphLines: const [
                GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: -1,
                  slopeDenominator: 1,
                  yIntercept: 3,
                ),
              ],
              latticePoints: const [
                GridPoint(0, 0),
                GridPoint(1, 1),
                GridPoint(0, 3),
                GridPoint(3, 0),
              ],
              showLatticeDots: true,
              showPointCoordinates: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeqAbsTwoDiagram({
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.9,
      height: 1.3,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Text(
              '【s(x)=|x−1|+|x−4|】\n\n'
              '평평 높이 d=3\n'
              'y=5 와 교점\n'
              'x=0, x=5\n\n'
              '<5 → 0<x<5',
              style: leftStyle.copyWith(color: const Color(0xFFFFE082)),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            clipBehavior: Clip.hardEdge,
            // V자 합: 왼쪽 팔·오른쪽 팔을 직선으로 근사 표시
            child: CoordinateGrid(
              mode: CoordinateGridMode.slopeGraph,
              minCoord: -1,
              maxCoord: 7,
              enabled: false,
              graphLines: const [
                GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: -2,
                  slopeDenominator: 1,
                  yIntercept: 5,
                ),
                GraphLineDescriptor(
                  index: 1,
                  slopeNumerator: 2,
                  slopeDenominator: 1,
                  yIntercept: -5,
                ),
                GraphLineDescriptor(
                  index: 2,
                  slopeNumerator: 0,
                  slopeDenominator: 1,
                  yIntercept: 5,
                ),
              ],
              latticePoints: const [
                GridPoint(0, 5),
                GridPoint(5, 5),
                GridPoint(1, 3),
                GridPoint(4, 3),
              ],
              showLatticeDots: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeqSignChartDiagram({
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final leftStyle = textStyle.copyWith(
      fontSize: contentSize * 0.9,
      height: 1.3,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Text(
              '【부호표】\n'
              '(x−2)/(x−5)\n\n'
              '영점 2, 극 5\n'
              '구간 3개\n'
              '5는 제외!',
              style: leftStyle.copyWith(color: const Color(0xFFFFE082)),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            child: Center(
              child: Text(
                '     ·····2·····5·····\n'
                '부호  +  |  −  |  +\n'
                '           ↑극 제외\n\n'
                '>0 → x<2 또는 x>5\n'
                '<0 → 2<x<5',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFFFFF59D),
                  fontSize: contentSize,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 중등 통계 이론 다이어그램
  Widget _buildMiddleStatTheoryDiagramPage(String marker) {
    switch (marker) {
      case '__DIAGRAM:mstat_tally__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.tally,
          title: '【도수 세기】',
          body:
              '같은 값이 몇 번?\n'
              '표시(│)를 하며 세면\n'
              '빠뜨림이 줄어듭니다.\n\n'
              '값 → 도수 감각이\n'
              '표·그래프의 출발!',
        );
      case '__DIAGRAM:mstat_table__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.freqTable,
          title: '【도수분포표】',
          body:
              '계급(구간) + 도수.\n\n'
              '경계 주의!\n'
              '20 이상 30 미만의\n'
              '20은 이 계급,\n'
              '30은 다음 계급.',
        );
      case '__DIAGRAM:mstat_hist__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.histogram,
          title: '【히스토그램】',
          body:
              '가로 = 계급\n'
              '세로 = 도수\n'
              '막대 높이 = 개수\n\n'
              '연속 자료는\n'
              '막대를 붙여 그립니다.',
        );
      case '__DIAGRAM:mstat_relative__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.relative,
          title: '【상대도수】',
          body:
              '상대도수\n'
              '= 도수 ÷ 총도수\n\n'
              '합은 항상 1\n'
              '(또는 100%).\n\n'
              '크기가 다른 집단도\n'
              '비교할 수 있어요.',
        );
      case '__DIAGRAM:mstat_mean__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.mean,
          title: '【평균】',
          body:
              '합 ÷ 개수.\n\n'
              '예) (2+3+5+6)/4=4\n\n'
              '극단값에 민감 →\n'
              '중앙값과 비교하면\n'
              '분포 느낌이 옵니다.',
        );
      case '__DIAGRAM:mstat_median_mode__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.medianMode,
          title: '【중앙값·최빈값】',
          body:
              '정렬 후 가운데\n'
              '= 중앙값.\n\n'
              '가장 자주 나온 값\n'
              '= 최빈값\n'
              '(여러 개일 수 있음).',
        );
      case '__DIAGRAM:mstat_spread__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.spread,
          title: '【분산·표준편차】',
          body:
              '평균이 같아도\n'
              '퍼짐이 다를 수 있음.\n\n'
              '표준편차 큼\n'
              '→ 더 흩어짐.\n\n'
              '√(분산) = 표준편차',
        );
      case '__DIAGRAM:mstat_scatter__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.scatter,
          title: '【산점도·상관】',
          body:
              '점 구름의 방향:\n'
              '· 우상향 → 양의 상관\n'
              '· 우하향 → 음의 상관\n'
              '· 뭉침 없음 → 약함\n\n'
              '상관 ≠ 인과!',
        );
      case '__DIAGRAM:mstat_stem__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.stemLeaf,
          title: '【줄기와 잎 그림】',
          body:
              '십의 자리 = 줄기\n'
              '일의 자리 = 잎\n\n'
              '3 | 2 5 7\n'
              '→ 32, 35, 37\n\n'
              '잎은 작은 수부터\n'
              '적습니다.',
        );
      case '__DIAGRAM:mstat_polygon__':
        return const TheoryStatDiagram(
          kind: TheoryStatKind.frequencyPolygon,
          title: '【도수분포다각형】',
          body:
              '막대 윗변의 중점을\n'
              '차례로 잇습니다.\n\n'
              '양 끝은 도수 0인 점.\n'
              '가로 = 계급의 중간값\n'
              '세로 = 도수.',
        );
      default:
        return const Center(
          child: Text('통계 그림 준비 중', style: TextStyle(color: Colors.white54)),
        );
    }
  }

  /// 중등 M-ADD-01 이론 수직선 (출발점 → 둘째 수만큼 이동)
  Widget _buildMiddleAdd01TheoryDiagramPage(String marker) {
    late final String title;
    late final String body;
    late final int start;
    late final int end;
    late final int move;
    late final bool isRight;
    switch (marker) {
      case '__DIAGRAM:mint01_pos__':
        title = '【0에서 오른쪽 +3】';
        body =
            '해발 3 m, 앞으로 3칸, 영상 3 ℃는 모두 +3.\n'
            '0에서 오른쪽으로 3칸인 자리입니다.';
        start = 0;
        end = 3;
        move = 3;
        isRight = true;
      case '__DIAGRAM:mint01_neg__':
        title = '【0에서 왼쪽 −4】';
        body =
            '해저 4 m, 뒤로 4칸, 영하 4 ℃는 모두 −4.\n'
            '0에서 왼쪽으로 4칸인 자리입니다.';
        start = 0;
        end = -4;
        move = 4;
        isRight = false;
      case '__DIAGRAM:madd01_move__':
        title = '【2+(−7)】';
        body =
            '출발 2에서 왼쪽(음수)으로 7칸 → 도착 −5.\n'
            '첫 수 = 위치, 둘째 수 = 방향·거리.';
        start = 2;
        end = -5;
        move = 7;
        isRight = false;
      case '__DIAGRAM:madd01_same__':
        title = '【(−8)+(−2) · 같은 부호】';
        body =
            '출발 −8에서 또 왼쪽으로 2칸 → −10.\n'
            '같은 방향이면 거리를 더하고 부호는 그대로.';
        start = -8;
        end = -10;
        move = 2;
        isRight = false;
      case '__DIAGRAM:madd01_opp__':
        title = '【(−3)+5 · 다른 부호】';
        body =
            '출발 −3에서 오른쪽으로 5칸 → 2.\n'
            '반대 방향은 상쇄되고, 더 먼 쪽의 방향이 남습니다.';
        start = -3;
        end = 2;
        move = 5;
        isRight = true;
      case '__DIAGRAM:madd02_step1__':
        title = '【(−2)+5+(−3) · 첫 이동】';
        body =
            '출발 −2에서 오른쪽 5칸 → 3.\n'
            '여러 항은 두 항 덧셈을 이어서 합니다.';
        start = -2;
        end = 3;
        move = 5;
        isRight = true;
      case '__DIAGRAM:madd02_step2__':
        title = '【이어서 3+(−3)】';
        body =
            '3에서 왼쪽 3칸 → 0.\n'
            '최종 위치는 0입니다.';
        start = 3;
        end = 0;
        move = 3;
        isRight = false;
      case '__DIAGRAM:madd03_same__':
        title = '【(−8)+(−5) · 같은 부호】';
        body = '둘 다 왼쪽이므로 거리를 더합니다. −8에서 왼쪽 5칸 → −13.';
        start = -8;
        end = -13;
        move = 5;
        isRight = false;
      case '__DIAGRAM:madd03_opp__':
        title = '【(−12)+7 · 다른 부호】';
        body = '왼쪽 12와 오른쪽 7. 차 5, 더 큰 절댓값이 음수 → −5.';
        start = -12;
        end = -5;
        move = 7;
        isRight = true;
      case '__DIAGRAM:madd04_step1__':
        title = '【−5−3+4 · 첫 이동】';
        body =
            '−5에서 왼쪽 3칸 → −8.\n'
            '빼기는 왼쪽으로 이동하는 것과 같습니다.';
        start = -5;
        end = -8;
        move = 3;
        isRight = false;
      case '__DIAGRAM:madd04_step2__':
        title = '【이어서 −8+4】';
        body =
            '−8에서 오른쪽 4칸 → −4.\n'
            '−5−3+4 = (−5)+(−3)+4 = −4.';
        start = -8;
        end = -4;
        move = 4;
        isRight = true;
      default:
        return const Center(
          child: Text('수직선 준비 중', style: TextStyle(color: Colors.white54)),
        );
    }
    return TheoryScrollMoreHint(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 16),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          NumberLineMovementHint(
            start: start,
            end: end,
            move: move,
            isAddition: isRight,
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          Text(
            body,
            style: TextStyle(
              color: Colors.white70,
              height: 1.45,
              fontSize: scaledFont(context, 14),
            ),
          ),
        ],
      ),
    );
  }

  /// 중등 부등식 이론 수직선
  Widget _buildMiddleIneqTheoryDiagramPage(String marker) {
    switch (marker) {
      case '__DIAGRAM:mineq_gt__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.openRight,
          a: 2,
          minV: -2,
          maxV: 6,
          title: '【x > a】',
          formula: 'x > 2',
          body:
              '경계 2: 열린 ○\n'
              '(2는 해가 아님)\n'
              '오른쪽(큰 수) 칠함.\n\n'
              '≥ 이면 ● (포함).',
        );
      case '__DIAGRAM:mineq_le__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.closedLeft,
          a: -1,
          minV: -5,
          maxV: 4,
          title: '【x ≤ a】',
          formula: 'x ≤ −1',
          body:
              '경계 −1: 닫힌 ●\n'
              '(−1 포함)\n'
              '왼쪽(작은 수) 칠함.\n\n'
              '< 이면 ○ (미포함).',
        );
      case '__DIAGRAM:mineq_flip__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.openRight,
          a: -3,
          minV: -6,
          maxV: 3,
          title: '【음수 나눗셈】',
          formula: '−2x < 6  →  x > −3',
          body:
              '음수로 나누면\n'
              '부등호가 뒤집힘!\n\n'
              '2 < 3 이지만\n'
              '−2 > −3\n'
              '과 같은 이유.',
        );
      case '__DIAGRAM:mineq_interval__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.openInterval,
          a: -1,
          b: 3,
          minV: -4,
          maxV: 5,
          title: '【구간 부등식】',
          formula: '−1 < x < 3',
          body:
              '양쪽 모두 열린 ○.\n'
              '사이만 칠합니다.\n\n'
              '|x−1|<2 도\n'
              '같은 모양의 안쪽 구간.',
        );
      case '__DIAGRAM:mineq_closed_int__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.leftClosedRightOpen,
          a: -1,
          b: 3,
          minV: -4,
          maxV: 5,
          title: '【연립부등식】',
          formula: '−1 ≤ x < 3',
          body:
              '왼쪽 ● 포함,\n'
              '오른쪽 ○ 미포함.\n\n'
              '두 부등식의 교집합\n'
              '을 한 수직선에!',
        );
      case '__DIAGRAM:mineq_abs_out__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.outsideOpen,
          a: 2,
          minV: -5,
          maxV: 5,
          title: '【절댓값 > 】',
          formula: '|x| > 2',
          body:
              '바깥 두 반직선.\n'
              'x < −2  또는  x > 2\n\n'
              '끝점 미포함(○).\n'
              '≥ 이면 ●.',
        );
      case '__DIAGRAM:mineq_abs_in__':
        return const TheoryInequalityNumberLine(
          style: IneqLineStyle.closedInterval,
          a: -2,
          b: 2,
          minV: -5,
          maxV: 5,
          title: '【절댓값 ≤ 】',
          formula: '|x| ≤ 2',
          body:
              '안쪽 구간.\n'
              '−2 ≤ x ≤ 2\n\n'
              '끝점 포함(●).\n'
              '< 이면 ○.',
        );
      default:
        return const Center(
          child: Text('수직선 준비 중', style: TextStyle(color: Colors.white54)),
        );
    }
  }

  /// 이론 칠판의 특수 다이어그램 페이지 (`__DIAGRAM:…__`).
  Widget _buildTheoryDiagramPage(
    String marker, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    marker = marker.trim().split('\n').first.trim();
    if (marker == '__DIAGRAM:hpoly_box_edges__' ||
        marker == '__DIAGRAM:hpoly_box_cubes__') {
      final cubes = marker.contains('cubes');
      return GeometryDiagramPanel(
        extras: GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          markedSides: const ['a', 'b', 'c'],
          labels: [cubes ? 'boxVolume' : 'spaceDiagonal'],
        ),
        expand: true,
      );
    }
    final calcExtras = CalculusTheoryDiagrams.extrasFor(marker);
    if (calcExtras != null && marker.contains('calc_')) {
      return GeometryDiagramPanel(extras: calcExtras, expand: true);
    }
    // 집합 벤다이어그램 (공수2 H-SET)
    if (marker.startsWith('__DIAGRAM:venn_')) {
      return _buildVennTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    if (marker.startsWith('__DIAGRAM:pr_') ||
        marker.startsWith('__DIAGRAM:pe_') ||
        marker.startsWith('__DIAGRAM:cb_')) {
      final w = ProbabilityTheoryDiagrams.widgetFor(marker);
      if (w != null) {
        // 나무그림 이론 페이지는 아래 가지가 화면 밖으로 나간다.
        if (marker == '__DIAGRAM:pr_tree__') {
          return TheoryScrollMoreHint(child: w);
        }
        return w;
      }
    }
    // 중등 도형 개념 도형 (M-GEO)
    if (marker.startsWith('__DIAGRAM:mgeo_')) {
      return _buildMiddleGeoTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    // 중등 함수 개념 그래프 (M-FN)
    if (marker.startsWith('__DIAGRAM:mfn_')) {
      return _buildMiddleFnTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    // 중등 통계 개념 시각 (M-ST)
    if (marker.startsWith('__DIAGRAM:mstat_')) {
      return _buildMiddleStatTheoryDiagramPage(marker);
    }
    // 중등 부등식 수직선 (M-INEQ) · 고등 부등식 공유
    if (marker.startsWith('__DIAGRAM:mineq_')) {
      return _buildMiddleIneqTheoryDiagramPage(marker);
    }
    // 중등 정수 표현·덧셈 수직선 (M-INT-01, M-ADD-01~03)
    if (marker.startsWith('__DIAGRAM:madd0') ||
        marker.startsWith('__DIAGRAM:mint0')) {
      return _buildMiddleAdd01TheoryDiagramPage(marker);
    }
    // 고등 방정식·부등식 이론 도식 (H-EQ)
    if (marker.startsWith('__DIAGRAM:heq_')) {
      return _buildHighEqTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    if (marker == '__DIAGRAM:hfn_circle__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.circle,
      );
    }
    if (marker == '__DIAGRAM:hfn_model_grid__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.modelGrid,
      );
    }
    if (marker == '__DIAGRAM:hfn_model_choices__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.modelChoices,
      );
    }
    if (marker == '__DIAGRAM:hfn_vertical_test__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.verticalTest,
      );
    }
    if (marker == '__DIAGRAM:hfn_function_graphs__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.functionGraphs,
      );
    }
    if (marker == '__DIAGRAM:hfn_nonfunction_graphs__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.nonFunctionGraphs,
      );
    }
    if (marker == '__DIAGRAM:hfn_graph_choices__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.graphChoices,
        compact: true,
      );
    }
    if (marker == '__DIAGRAM:hfn_model_basic__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.modelBasic,
      );
    }
    if (marker == '__DIAGRAM:hfn_model_rows__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.modelRows,
      );
    }
    if (marker == '__DIAGRAM:hfn_model_range__') {
      return const FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.modelRange,
      );
    }
    if (marker.startsWith('__DIAGRAM:hfn_link_') && marker.endsWith('__')) {
      final id = marker.substring(
        '__DIAGRAM:hfn_link_'.length,
        marker.length - 2,
      );
      return FunctionDefinitionDiagram(
        kind: FunctionDefinitionDiagramKind.linkBoard,
        linkId: id,
      );
    }
    // 고등 함수 이론 그래프 (H-FN)
    if (marker.startsWith('__DIAGRAM:hfn_')) {
      return _buildHighFnTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    final trigExtras = HighTrigTheory.extrasFor(marker);
    if (trigExtras != null) {
      return GeometryDiagramPanel(extras: trigExtras, expand: true);
    }
    // H-GEO-22~28·32·66 거리·중점·내분 개념 도형 (DualPane 오른쪽 도형 탭)
    if (marker.contains('hgeo22_') ||
        marker.contains('hgeo23_') ||
        marker.contains('hgeo24_') ||
        marker.contains('hgeo25_') ||
        marker.contains('hgeo26_') ||
        marker.contains('hgeo27_') ||
        marker.contains('hgeo28_') ||
        marker.contains('hgeo29_') ||
        marker.contains('hgeo30_') ||
        marker.contains('hgeo31_') ||
        marker.contains('hgeo32_') ||
        marker.contains('hgeo34_') ||
        marker.contains('hgeo66_')) {
      final extras = HighAnalyticGeometryTheory.extrasFor(marker);
      if (extras != null) {
        return GeometryDiagramPanel(extras: extras, expand: true);
      }
    }
    // 좌표기하 실험소 (내분·외분 / 원) — 개념 설명 전용
    if (marker == '__DIAGRAM:coord_lab_division__' ||
        marker == '__DIAGRAM:coord_lab_circle__' ||
        marker == '__DIAGRAM:coord_lab__') {
      final mode = marker.contains('circle')
          ? CoordLabMode.circle
          : CoordLabMode.division;
      // 외분 레벨이면 외분으로 시작
      final startExternal =
          _theoryLevelId == 'H-GEO-30' || _theoryLevelId == 'H-GEO-31';
      return CoordinateGeometryLab(
        initialMode: mode,
        initialExternal: startExternal,
        // 내분·외분·원 서로 전환해 비교 가능
        showModeSwitch: true,
      );
    }
    // H-GEO-61~65 일반각 이론 도형
    if (marker.startsWith('__DIAGRAM:ga_')) {
      return _buildGeneralAngleTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    // H-GEO-02·03 부채꼴·삼각형 · H-GEO-04/05 사인·코사인법칙 이론 도형
    if (marker == '__DIAGRAM:arc_length__' ||
        marker == '__DIAGRAM:sector_area__' ||
        marker == '__DIAGRAM:tri_sin_area__' ||
        marker == '__DIAGRAM:tri_vs_sector__' ||
        marker == '__DIAGRAM:sine_asa__' ||
        marker == '__DIAGRAM:sine_area__' ||
        marker == '__DIAGRAM:sine_circum__' ||
        marker == '__DIAGRAM:cosine_formula__' ||
        marker == '__DIAGRAM:cosine_pythag__' ||
        marker == '__DIAGRAM:cosine_altitude__') {
      return _buildArcSineTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    // H-GEO-38 파푸스 중선정리 이론 도형
    if (marker == '__DIAGRAM:pappus_median__' ||
        marker == '__DIAGRAM:pappus_formula__' ||
        marker == '__DIAGRAM:pappus_example__') {
      return _buildPappusTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    // H-MAT 덧셈·곱셈 이론 도형
    if (marker == '__DIAGRAM:mat_add__' || marker == '__DIAGRAM:mat_mul__') {
      return _buildMatrixTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    // H-DER-17 그래프 예제 — 왼쪽 그래프 · 오른쪽 풀이
    if (marker == '__DIAGRAM:der17_ex1__' ||
        marker == '__DIAGRAM:der17_ex2__') {
      return _buildDer17TheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    if (marker.startsWith('__DIAGRAM:lim12_')) {
      late GeometryDiagramExtras extras;
      late String title;
      late String body;
      if (marker.contains('zero')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2/x²)·x → 0', 'zero', '+', '분모 차수↑', 'lim=0'],
          markedSides: ['zeroinf', 'zero', 'plus', '0'],
        );
        title = '【분모 차수 큼】 lim = 0';
        body =
            'f=2/x² →0\n'
            'g=x →∞\n'
            '0·∞ 부정형\n\n'
            'f·g = 2x/x² = 2/x\n'
            '→ lim = 0\n\n'
            '0으로 가는 속도가\n'
            '더 빠름';
      } else if (marker.contains('inf')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(1/x)·x² → ∞', 'inf', '+', '분자 차수↑', 'lim=∞'],
          markedSides: ['zeroinf', 'inf', 'plus', '∞'],
        );
        title = '【분자 차수 큼】 lim = ∞';
        body =
            'f=1/x →0\n'
            'g=x² →∞\n\n'
            'f·g = x²/x = x\n'
            '→ lim = ∞\n\n'
            '∞로 가는 속도가\n'
            '더 빠름';
      } else {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2/x)·(3x+1) → 6', 'finite', '+', '같은 차수', 'lim=6'],
          markedSides: ['zeroinf', 'finite', 'plus', '6'],
        );
        title = '【같은 차수】 lim = 6';
        body =
            'f=2/x →0\n'
            'g=3x+1 →∞\n'
            '0·∞\n\n'
            'f·g=(6x+2)/x\n'
            '→ 6+2/x → 6\n\n'
            '구조 정리 후 상수';
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:lim10_zz_')) {
      late GeometryDiagramExtras extras;
      late String title;
      late String body;
      if (marker.contains('steps')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(x²-4)/(x-2)', 'removable', '2', 'x+2', 'lim=4'],
          markedSides: ['removable', '2', '4'],
        );
        title = '【단계】 (x²−4)/(x−2) → 4';
        body =
            '① x→2: 0/0\n'
            '② x²−4=(x−2)(x+2)\n'
            '③ 약분 → x+2\n'
            '④ 대입 → 4\n\n'
            '구멍 x=2, 높이 4\n'
            '분수는 가로선으로 표시';
      } else {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(x²-1)/(x-1)', 'removable', '1', 'x+1', 'lim=2'],
          markedSides: ['removable', '1', '2'],
        );
        title = '【구멍】 lim_{x→1} (x²−1)/(x−1)=2';
        body =
            '0/0 부정형\n'
            '약분 후 x+1\n'
            'lim = 2\n\n'
            '열린 원 = 함숫값 없음\n'
            '극한은 존재 (높이 2)';
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:lim11_')) {
      late GeometryDiagramExtras extras;
      late String title;
      late String body;
      if (marker.contains('mhalf')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x²+2x)+x', 'mhalf', '-', 'x→−∞', 'lim=-1'],
          markedSides: ['infinf', 'mhalf', 'minus', '-1'],
        );
        title = '【x→−∞】 √(x²+2x)+x → −1';
        body =
            '∞+(−∞) 꼴\n'
            '켤레 √(식)−x 곱\n'
            '유리화 후\n'
            'lim = −a/2 = −1\n\n'
            'x→∞ 일 때와\n'
            '형태·부호가 다름\n'
            '→ 경우 나눠 계산';
      } else if (marker.contains('half')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x²+2x)-x', 'half', '+', '유리화', 'lim=1'],
          markedSides: ['infinf', 'half', 'plus', '1'],
        );
        title = '【√(x²+2x)−x】 lim = 1';
        body =
            '∞−∞ 부정형\n'
            '켤레 √(식)+x 곱\n'
            '→ (2x)/(√(식)+x)\n'
            '→ 2/(1+1) = 1\n\n'
            '공식 a/2 (a=2)\n'
            '수평 점근 y=1';
      } else {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x+1)-√x', 'zero', '+', '유리화 → 0', 'lim=0'],
          markedSides: ['infinf', 'zero', 'plus', '0'],
        );
        title = '【√(x+1)−√x】 lim = 0';
        body =
            '겉보기 ∞−∞\n'
            '유리화:\n'
            '1/(√(x+1)+√x)\n'
            '분모→∞ → 전체→0\n\n'
            '바로 0이라 하면 안 되고\n'
            '변형 후 확정!';
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:lim9_')) {
      late GeometryDiagramExtras extras;
      late String title;
      late String body;
      if (marker.contains('zero')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f/g → 0', 'zero', '+', 'f=x+1', 'g=x²+1'],
          markedSides: ['polyratio', '1', '2', '1', '1', 'plus', '0'],
        );
        title = '【f의 차수 < g의 차수】 lim = 0';
        body =
            'f=x+1 (1차)\n'
            'g=x²+1 (2차)\n\n'
            '분모가 더 빨리 커짐\n'
            'x=10:  11/101 ≈ 0.11\n'
            'x=100: 101/10001 ≈ 0.01\n'
            '→ 0으로 모임\n\n'
            '차수가 더 큰 쪽(분모)이 승부';
      } else if (marker.contains('inf')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f/g → ∞', 'inf', '+', 'f=x²', 'g=x+1'],
          markedSides: ['polyratio', '2', '1', '1', '1', 'plus', '∞'],
        );
        title = '【f의 차수 > g의 차수】 lim = ∞';
        body =
            'f=x² (2차)\n'
            'g=x+1 (1차)\n\n'
            '분자가 더 빨리 커짐\n'
            'x=10:  100/11 ≈ 9\n'
            'x=100: 10000/101 ≈ 99\n'
            '→ ∞ 로 발산\n\n'
            '차수가 더 큰 쪽(분자)이 승부';
      } else {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f/g → 2', 'same', '+', 'f=2x²+3x', 'g=x²+1'],
          markedSides: ['polyratio', '2', '2', '2', '1', 'plus', '2'],
        );
        title = '【같은 차수】 lim = 2/1 = 2';
        body =
            'f=2x²+3x\n'
            'g=x²+1\n\n'
            'x² 로 나누면\n'
            '(2+3/x)/(1+1/x²)\n'
            '→ 2/1 = 2\n\n'
            '수평점근선 y=2\n'
            '최고차 계수만 남음';
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:lim8_')) {
      late GeometryDiagramExtras extras;
      late String title;
      late String body;
      if (marker.contains('ratio')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=(|x|)/(x)', 'continuous', '0'],
          markedSides: ['absratio', '0'],
        );
        title = '【(|x|)/(x)】 좌−1 · 우1 · 양측 없음';
        body =
            'x>0 → (|x|)/(x) = 1\n'
            'x<0 → (|x|)/(x) = −1\n\n'
            'lim_{x→0+} (|x|)/(x)=1\n'
            'lim_{x→0-} (|x|)/(x)=−1\n'
            'lim_{x→0} f(x) 는 없다\n\n'
            'x=0 에서 구멍';
      } else if (marker.contains('fabs')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=|x-1|', 'continuous', '1', 'f(t)=2t+3'],
          markedSides: ['absv', '1'],
        );
        title = '【f(|x−1|)】 lim = f(0+)=f(0)=3';
        body =
            'f(t)=2t+3\n'
            'g(x)=|x−1|\n\n'
            '① lim |x−1| = 0+ → 0\n'
            '   0+ = 0보다 약간 큼\n'
            '   (순수 0 아님)\n'
            '② f(0+)=f(0)=3\n'
            '→ lim f(|x−1|)=3\n\n'
            '합성: 안쪽 0+ 먼저';
      } else if (marker.contains('absg')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=|2x-2|', 'continuous', '2', 'at 2 → |2|=2'],
          markedSides: ['absfold', '2', '-2'],
        );
        title = '【|g(x)|】 lim |2x−2| (x→2)=2';
        body =
            'g(x)=2x−2\n'
            'lim g = 2\n'
            'lim |g| = |2| = 2\n\n'
            '공식:\n'
            'lim |g| = |lim g|\n'
            '(g 연속일 때)';
      } else {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=|x-1|', 'continuous', '1'],
          markedSides: ['absv', '1'],
        );
        title = '【|x−1|】 꼭짓점 극한 = 0+→0';
        body =
            'V자 그래프\n'
            '꺾임 x=1\n\n'
            'x≠1 이면 |x−1|=0+\n'
            '(0보다 약간 큼)\n'
            '순수 0 ≠ 극한의 0\n'
            'lim = 0+ → 0\n'
            '좌·우 모두 0+→0\n\n'
            'x→3 이면 |3−1|=2';
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:lim7_')) {
      late GeometryDiagramExtras extras;
      late String title;
      late String body;
      if (marker.contains('rational')) {
        // g=2/(x-1)+3 , f(t)=t+1 , x→∞ → f(3)=4
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=2/(x-1)+3', 'infinity', '+', 'f(t)=t+1'],
          markedSides: ['aqp', '2', '1', '3'],
        );
        title = '【유리 g】 lim_{x→∞} f(g(x))=4';
        body =
            'f(t)=t+1 , g=2/(x−1)+3\n\n'
            '① lim g = 3 (HA y=3)\n'
            '② f(3)=3+1=4\n'
            '→ lim f(g)=4\n\n'
            '점근선 옆 x→1 이면\n'
            'g→±∞ → f(g)도 ±∞';
      } else if (marker.contains('quad')) {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=(x-1)²+2', 'continuous', '1', 'f(t)=2t'],
          markedSides: ['quad', '1', '1', '2'],
        );
        title = '【이차 g】 꼭짓점으로 lim f(g)=4';
        body =
            'f(t)=2t , g=(x−1)²+2\n'
            '꼭짓점 (1, 2)\n\n'
            '① x→1 → lim g = 2\n'
            '② f(2)=4\n'
            '→ lim f(g)=4\n\n'
            '꼭짓점 y = lim g !';
      } else {
        extras = const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=2√(x-1)+3', 'asymptote', '+', 'f(t)=t-1'],
          markedSides: ['sqrt', '2', '1', '3'],
        );
        title = '【무리 g】 lim_{x→1+} f(g(x))=2';
        body =
            'f(t)=t−1 , g=2√(x−1)+3\n\n'
            '① x→1+ → lim g = 3\n'
            '② f(3)=2\n'
            '→ lim f(g)=2\n\n'
            '양측 x→1 은 좌 없음\n'
            '→ 합성 극한 없다';
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:comp_')) {
      // 예제 세트
      // ok: g x→1 → 2, f at 2 continuous → 3
      // hole: f hole at 2, lim f=3
      // jump: f jump at 2 left 3 right 1
      // gf: lim g(f) f→1→2, g at 2 → 0
      final kind = marker;
      final isHole = kind.contains('hole');
      final isJump = kind.contains('jump');
      final isGf = kind.contains('gf');

      late List<String> sides;
      late String order;
      late String title;
      late String body;

      if (isGf) {
        // f: x→1 lim=2 (m=1,b=1 → x+1, at 1 =2 both)
        // g: x→2 lim=0 (m=-1: -x+2 left, m=1: x-2 right → both 0 at 2)
        sides = const [
          'comp2',
          '1', '1', '1', '1', '1', '2', // f: y=x+1 both, c=1, f=2
          '-1', '2', '1', '-2', '2', '0', // g at c=2 lim 0
        ];
        order = 'g(f)';
        title = '【g∘f】 lim_{x→1} g(f(x))=0';
        body =
            '① f 그래프: x→1 높이 2\n'
            '   lim f = 2\n'
            '② g 그래프: x→2 높이 0\n'
            '   lim g = 0\n'
            '③ lim g(f(x)) = 0\n\n'
            '안쪽 f → 바깥 g 순서';
      } else if (isJump) {
        // g: x→1 → 2
        // f: at 2 left 3 right 1
        sides = const [
          'comp2',
          '1', '1', '1', '-1', '2', '3', // f: left x+1→3, right x-1→1 at 2
          '1', '1', '1', '1', '1', '2', // g: y=x+1, c=1, lim=2
        ];
        order = 'f(g)';
        title = '【점프】 lim_{x→1} f(g(x))=없다';
        body =
            '① lim g = 2\n'
            '② f 에서 x=2: 좌=3, 우=1\n'
            '   점프 → 바깥 극한 없음\n'
            '③ g가 2로 양쪽 접근\n'
            '→ 합성 극한 없다\n\n'
            '좌≠우 이면 합성 주의!';
      } else if (isHole) {
        // g→2, f hole at 2 lim=3
        sides = const [
          'comp2',
          '1', '1', '1', '1', '2', 'none', // f: y=x+1, c=2, lim=3, hole
          '1', '1', '1', '1', '1', '2', // g lim 2
        ];
        order = 'f(g)';
        title = '【구멍】 lim_{x→1} f(g(x))=3';
        body =
            '① lim g = 2\n'
            '② f 에 x=2 구멍\n'
            '   그러나 좌=우=3\n'
            '③ 합성 극한 = 3\n\n'
            '함숫값 없어도\n'
            '극한은 있을 수 있음';
      } else {
        // continuous ok: g→2, f(2)=3
        sides = const [
          'comp2',
          '1', '1', '1', '1', '2', '3', // f y=x+1 at 2 =3
          '1', '1', '1', '1', '1', '2', // g y=x+1 at 1 =2
        ];
        order = 'f(g)';
        title = '【연속】 lim_{x→1} f(g(x))=3';
        body =
            '① g 그래프: x→1 → 높이 2\n'
            '② f 그래프: x=2 에서 연속\n'
            '   f(2)=3\n'
            '③ lim f(g) = f(2) = 3\n\n'
            '공식: f( lim g )';
      }

      final extras = GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: [order, '1', 'comp'],
        markedSides: sides,
      );

      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.9,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:piece_')) {
      // 예제: f = { x+1 (x<1) / 0 (x=1) / 2x-1 (x>1) }
      // m1=1,b1=1, m2=2,b2=-1, c=1, fc=0
      final kind = marker;
      final isLeft = kind.contains('left');
      final isRight = kind.contains('right');
      final isHole = kind.contains('hole');
      // jump / left / right / hole
      final mode = (isLeft || isRight) ? 'asymptote' : 'continuous';
      final side = isLeft
          ? '-'
          : isRight
          ? '+'
          : null;
      // hole: 연속 조각 내부 대신 경계 강조 (fc와 lim 다름)
      final extras = GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: [
          'x+1 (x<1) / 0 (x=1) / 2x-1 (x>1)',
          mode,
          if (side != null) side,
        ],
        markedSides: isHole
            ? const ['piece2', '1', '1', '1', '1', '1', 'none'] // 좌=우=2, 구멍
            : const ['piece2', '1', '1', '2', '-1', '1', '0'], // 점프
      );
      final title = isLeft
          ? '【좌극한】 lim_{x→1-} f(x)=2'
          : isRight
          ? '【우극한】 lim_{x→1+} f(x)=1'
          : isHole
          ? '【구멍】 좌=우여도 f(c) 없을 수 있음'
          : '【점프】 좌≠우 → 양측 극한 없음';
      final body = isLeft
          ? '왼쪽 식 f(x)=x+1 (x<1)\n'
                'x→1- 이면 x+1 → 2\n\n'
                '파란 가지 끝 높이 = 좌극한 2\n'
                '※ f(1)=0 과 다름!'
          : isRight
          ? '오른쪽 식 f(x)=2x−1 (x>1)\n'
                'x→1+ 이면 2x−1 → 1\n\n'
                '초록 가지 끝 높이 = 우극한 1\n'
                '※ 좌극한 2 와 다름'
          : isHole
          ? 'f(x)=x+1 (x≠1),  x=1 은 미정의\n'
                '좌극한 = 우극한 = 2\n'
                '→ lim_{x→1} f(x) = 2\n'
                '하지만 f(1) 없음 (구멍)\n\n'
                '열린 원 = 극한만 있고 함숫값 없음'
          : '좌극한 L=2 , 우극한 R=1\n'
                '2 ≠ 1 → lim_{x→1} f(x) 는 없다 (점프)\n'
                'f(1)=0 (노란 점)은 또 다른 값\n\n'
                '열린 원 = 조각 끝\n'
                '채운 원 = 함숫값 f(c)';
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.92,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:radical_')) {
      // f = 2√(x−1)+3 , 시작 (1,3)
      final kind = marker;
      final mode = kind.contains('left')
          ? 'asymptote'
          : kind.contains('right')
          ? 'asymptote'
          : 'continuous';
      final side = kind.contains('left')
          ? '-'
          : kind.contains('right')
          ? '+'
          : null;
      final extras = GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: [
          '2√(x-1)+3',
          mode,
          if (side != null) side,
          if (kind.contains('start') || kind.contains('twosided')) '1',
        ],
        markedSides: const ['sqrt', '2', '1', '3'],
      );
      final title = kind.contains('start')
          ? '【시작점】 함숫값 f(1)=3'
          : kind.contains('right')
          ? '【우극한】 lim_{x→1+} f(x)=3'
          : kind.contains('left')
          ? '【좌극한】 lim_{x→1-} f(x) 는 없다'
          : '【양측 극한】 lim_{x→1} f(x) 는 없다';
      final body = kind.contains('start')
          ? 'f(x)=2√(x−1)+3\n\n'
                '정의역 x≥1\n'
                '시작점 x=1 → √0=0\n'
                'f(1)=2·0+3=3\n\n'
                '노란 점 = (1,3) 에서 그래프 시작'
          : kind.contains('right')
          ? 'x→1+ 만 정의역 안\n'
                '√(x−1)→0+ → f→3\n'
                '우극한 = 3 = f(1)\n\n'
                '주황: 오른쪽에서 시작점으로 모임'
          : kind.contains('left')
          ? 'x→1- 는 x<1\n'
                '근호 안 음수 → 실수 정의 안 됨\n'
                '좌극한 = 없다\n\n'
                '분홍 점선 왼쪽 = 정의역 밖 (×)'
          : '양측 극한 조건:\n'
                '좌·우 극한 모두 존재하고 같아야 함\n\n'
                '우 = 3 , 좌 = 없음\n'
                '→ lim_{x→1} f(x) 는 없다\n\n'
                '※ f(1)=3 이어도 양측 극한은 별개';
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.92,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker.startsWith('__DIAGRAM:rational_limit_') ||
        marker.startsWith('__DIAGRAM:onesided_')) {
      // 표준 예제: f = 2/(x-1)+3  → VA x=1, HA y=3
      final isAsy =
          marker.contains('asymptote') ||
          marker.contains('onesided_right') ||
          marker.contains('onesided_left');
      final isCont = marker.contains('continuous');
      final fromRight =
          marker.contains('right') ||
          (marker.contains('asymptote') && !marker.contains('left'));
      final toPlusInf = !marker.contains('inf_minus');

      String mode;
      String? side;
      double? x0;
      if (isCont) {
        mode = 'continuous';
        x0 = 3;
      } else if (isAsy) {
        mode = 'asymptote';
        side = fromRight ? '+' : '-';
      } else {
        mode = 'infinity';
        side = toPlusInf ? '+' : '-';
      }

      final extras = GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: [
          '2/(x-1)+3',
          mode,
          if (side != null) side,
          if (x0 != null) '3',
        ],
        markedSides: const ['aqp', '2', '1', '3'],
      );

      final title = isCont
          ? '【예제】 x→3 — 연속인 점'
          : isAsy
          ? (fromRight ? '【예제】 x→1+ — 우극한' : '【예제】 x→1- — 좌극한')
          : (toPlusInf ? '【예제】 x→∞ — 수평점근선 위쪽에서' : '【예제】 x→−∞ — 수평점근선 아래쪽에서');

      final body = isCont
          ? 'f(x) = 2/(x−1) + 3\n\n'
                'x=3 은 점근선이 아님 → 연속\n'
                'f(3) = 2/2 + 3 = 4\n'
                'lim_{x→3} f(x) = f(3) = 4\n\n'
                '노란 점 앞·뒤에서 높이가 4로 모임\n'
                '→ 이 경우 극한 = 함숫값'
          : isAsy
          ? (fromRight
                ? 'f(x) = 2/(x−1) + 3\n\n'
                      'x→1+ : (x−1)→+0 , 2>0\n'
                      '→ 2/(작은 양수) → ∞\n'
                      'lim_{x→1+} f(x) = ∞\n\n'
                      '함숫값 f(1)은 없음\n'
                      '우극한만 ∞ 로 말할 수 있음'
                : 'f(x) = 2/(x−1) + 3\n\n'
                      'x→1- : (x−1)→−0\n'
                      '→ 2/(작은 음수) → −∞\n'
                      'lim_{x→1-} f(x) = −∞\n\n'
                      '왼쪽과 오른쪽이 다름\n'
                      '→ 양측 극한은 없음, 한쪽 극한은 각각 존재')
          : (toPlusInf
                ? 'f(x) = 2/(x−1) + 3\n\n'
                      'x→∞ 이면 2/(x−1)→0+ (아주 작은 양수)\n'
                      '→ f(x) = 3 + (조금 양수)\n'
                      '→ lim = 3 이지만, 그래프는 y=3 보다\n'
                      '  아주 조금 위에서 달라붙음\n\n'
                      '※ 극한값 3 ≠ “정확히 점근선 위에 앉음”'
                : 'f(x) = 2/(x−1) + 3\n\n'
                      'x→−∞ 이면 2/(x−1)→0- (아주 작은 음수)\n'
                      '→ f(x) = 3 + (조금 음수)\n'
                      '→ lim = 3 이지만, 그래프는 y=3 보다\n'
                      '  아주 조금 아래에서 달라붙음\n\n'
                      '※ ±∞ 모두 극한값은 3 (수평점근선)');

      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 1.02,
                      color: const Color(0xFF80DEEA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.92,
                      color: const Color(0xFFFFE082),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker == '__DIAGRAM:circle_standard_intro__' ||
        marker == '__DIAGRAM:circle_reverse_intro__' ||
        marker == '__DIAGRAM:circle_expanded_intro__' ||
        marker == '__DIAGRAM:circle_condition_intro__' ||
        marker == '__DIAGRAM:circle_line_relation_intro__' ||
        marker == '__DIAGRAM:circle_line_intersect_intro__' ||
        marker == '__DIAGRAM:two_circles_relation_intro__' ||
        marker == '__DIAGRAM:two_circles_intersect_intro__' ||
        marker == '__DIAGRAM:two_circles_chord_intro__' ||
        marker == '__DIAGRAM:circle_tangent_slope_intro__') {
      return _buildCircleTheoryDiagramPage(
        marker,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    if (marker == '__DIAGRAM:point_line_distance_intro__') {
      // 거리를 크게 잡은 예: ℓ: y = −2  (0·x + y + 2 = 0), P(1, 4)
      // → H(1, −2), d = 6  (세로 수선이 길게 보여 d 가 뚜렷함)
      const extras = GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLineDistance,
        labels: ['general', 'ℓ: y=−2   ·   P(1,4)   ·   d=6'],
        markedSides: ['0', '1', '2', '1', '4'],
      );
      final leftStyle = textStyle.copyWith(
        fontSize: contentSize * 0.92,
        height: 1.32,
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 4,
            child: TheoryScrollMoreHint(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '【점과 직선 사이의 거리】',
                    style: leftStyle.copyWith(
                      color: const Color(0xFF80DEEA),
                      fontSize: contentSize * 1.05,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'd = |ax₀+by₀+c| / √(a²+b²)',
                    style: leftStyle.copyWith(
                      color: const Color(0xFFFFD54F),
                      fontSize: contentSize * 1.02,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '【넓은 예시】\n'
                    'ℓ: y = −2  →  y+2=0\n'
                    'P(1, 4)\n\n'
                    'd = |4+2| / √(0+1) = 6\n'
                    'H(1, −2)\n\n'
                    '• 노란 점 P\n'
                    '• 초록 선 ℓ\n'
                    '• 주황 굵은 선 = 수선 PH\n'
                    '• 주황 라벨 d = PH 길이\n\n'
                    'd 는 점에서 직선까지\n'
                    '가장 짧은 거리입니다.',
                    style: leftStyle.copyWith(
                      color: const Color(0xFFFFE082),
                      fontSize: contentSize * 0.9,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 6,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
        ],
      );
    }
    if (marker == '__DIAGRAM:internal_division_example__' ||
        marker == '__DIAGRAM:internal_division_app_example__' ||
        marker == '__DIAGRAM:external_division_example__' ||
        marker == '__DIAGRAM:external_division_app_example__') {
      final isExternal = marker.contains('external');
      final isApp = marker.contains('app');
      // 내분: A(2,4) B(8,10) 1:2 → P(4,6)
      // 외분: A(0,0) B(6,0) 3:1 → P(9,0)
      // 외분 응용: A(2,8) B(8,4) 3:1 → P(11,2)
      final extras = isExternal
          ? (isApp
                ? const GeometryDiagramExtras(
                    kind: GeometryDiagramKind.coordinateDivision,
                    labels: ['external', 'P', ''],
                    markedSides: ['2', '8', '8', '4', '3', '1', '11', '2'],
                  )
                : const GeometryDiagramExtras(
                    kind: GeometryDiagramKind.coordinateDivision,
                    labels: ['external', 'P', ''],
                    markedSides: ['0', '0', '6', '0', '3', '1', '9', '0'],
                  ))
          : (isApp
                ? const GeometryDiagramExtras(
                    kind: GeometryDiagramKind.coordinateDivision,
                    labels: ['internal', 'P', ''],
                    // A(2,k=7) B(8,10) 1:2 → P(4,8)
                    markedSides: ['2', '7', '8', '10', '1', '2', '4', '8'],
                  )
                : const GeometryDiagramExtras(
                    kind: GeometryDiagramKind.coordinateDivision,
                    labels: ['internal', 'P', ''],
                    markedSides: ['2', '4', '8', '10', '1', '2', '4', '6'],
                  ));
      final title = isExternal
          ? (isApp
                ? '【외분 응용】 A(2,8)·B(8,4) · 3:1 → P(11,2)'
                : '【외분 기본】 A(0,0)·B(6,0) · 3:1 → P(9,0)')
          : (isApp
                ? '【내분 응용】 A(2,7)·B(8,10) · 1:2 → P(4,8)'
                : '【내분 기본】 A(2,4)·B(8,10) · 1:2 → P(4,6)');
      final footer = isExternal
          ? 'A —곡선 m— ··· B —곡선 n— P (P는 선분 밖)\n'
                '분모 m−n , AP:PB = m:n 은 곡선 숫자로 확인'
          : 'A —곡선 m— P —곡선 n— B (P는 A·B 사이)\n'
                'AP:PB = m:n  ·  곡선 길이 느낌으로 비 비교';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: textStyle.copyWith(
              fontSize: contentSize * 0.95,
              color: const Color(0xFFFFD54F),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            flex: 7,
            child: GeometryDiagramPanel(extras: extras, expand: true),
          ),
          const SizedBox(height: 4),
          Text(
            footer,
            style: textStyle.copyWith(
              fontSize: contentSize * 0.88,
              color: const Color(0xFF80DEEA),
              height: 1.35,
            ),
          ),
        ],
      );
    }
    return Center(
      child: Text(
        '다이어그램 준비 중',
        style: textStyle.copyWith(color: Colors.white54),
      ),
    );
  }

  /// 개념 설명 창 제목 — 레벨 표시명만 (H-GEO-22 등 유형번호·무관한 삼각함수 라벨 제거)
  String _theoryHeaderTitle(String levelId) {
    final level = findSkillLevel(levelId);
    final titleKo = level?.titleForLocale('ko') ?? level?.titleKo;
    if (PracticalExamTheoryPages.hasTheory(levelId)) {
      return PracticalExamTheoryPages.headerTitle(levelId);
    }
    if (AdvancedAcademyTheoryPages.hasTheory(levelId)) {
      return AdvancedAcademyTheoryPages.headerTitle(levelId);
    }
    if (MiddleNumberTheoryPages.hasTheory(levelId)) {
      return MiddleNumberTheoryPages.headerTitle(levelId);
    }
    if (MiddleGeometryTheoryPages.hasTheory(levelId)) {
      return MiddleGeometryTheoryPages.headerTitle(levelId);
    }
    if (levelId == 'H-LIM-01') {
      return '극한1 — 유리함수의 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-02') {
      return '극한2 — (ax+b)/(cx+d) 의 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-03') {
      return '극한3 — 무리함수의 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-04') {
      return '극한4 — 연속함수의 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-05') {
      return '극한5 — 구간함수의 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-06') {
      return '극한6 — 합성함수의 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-07') {
      return '극한7 — 합성(유리·이차·무리 g) (개념 정리)';
    }
    if (levelId == 'H-LIM-08') {
      return '극한8 — 절댓값과 극한 (개념 정리)';
    }
    if (levelId == 'H-LIM-09') {
      return '극한9 — 다항함수의 극한1 (개념 정리)';
    }
    if (levelId == 'H-LIM-10') {
      return '극한10 — 0/0 · 다항 약분 (개념 정리)';
    }
    if (levelId == 'H-LIM-11') {
      return '극한11 — ∞−∞ · 무리함수 유리화 (개념 정리)';
    }
    if (levelId == 'H-LIM-12') {
      return '극한12 — 0·∞ 부정형 (개념 정리)';
    }
    if (levelId == 'H-LIM-13') {
      return '극한13 — 샌드위치 정리 (개념 정리)';
    }
    if (levelId == 'H-LIM-14') {
      return '극한14 — 극한의 사칙연산 (개념 정리)';
    }
    if (levelId == 'H-LIM-15') {
      return '극한15 — sin x/x 와 삼각 극한 (개념 정리)';
    }
    if (levelId.startsWith('H-CONT-')) {
      final n = int.tryParse(levelId.substring('H-CONT-'.length)) ?? 0;
      const titles = {
        1: '연속1 — 연속의 뜻 (개념 정리)',
        2: '연속2 — 연속 여부 판정 (개념 정리)',
        3: '연속3 — 구간함수의 연속 (개념 정리)',
        4: '연속4 — 불연속의 종류 (개념 정리)',
        5: '연속5 — 연속 확장 (개념 정리)',
        6: '연속6 — 사이값 정리 (개념 정리)',
        7: '연속7 — 사이값 정리 활용 (개념 정리)',
        8: '연속8 — 최대·최소 정리 (개념 정리)',
        9: '연속9 — 연속의 사칙·합성 (개념 정리)',
        10: '연속10 — 극한·연속 종합 응용 (개념 정리)',
      };
      return titles[n] ?? '연속 — 개념 정리';
    }
    if (levelId.startsWith('H-DER-')) {
      return HighCalculusDerivativeTheoryPages.titleFor(levelId) ??
          '미분 — 개념 정리';
    }
    if (levelId.startsWith('H-INT-')) {
      return HighCalculusIntegralTheoryPages.titleFor(levelId) ?? '적분 — 개념 정리';
    }
    if (HighFunctionTheoryPages.hasTheory(levelId)) {
      return HighFunctionTheoryPages.headerTitle(levelId);
    }
    if (HighSequenceTheoryPages.hasTheory(levelId)) {
      return HighSequenceTheoryPages.headerTitle(levelId);
    }
    if (MiddleGeometryTheoryPages.hasTheory(levelId) &&
        levelId.startsWith('M-GEO-')) {
      final t = MiddleGeometryTheoryPages.headerTitle(levelId);
      if (t != '개념 정리') return t;
    }
    if (MiddleEquationTheoryPages.hasTheory(levelId)) {
      final t = MiddleEquationTheoryPages.headerTitle(levelId);
      if (t.isNotEmpty) return t;
    }
    if (MiddleFunctionTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionTheoryPages.headerTitle(levelId);
    }
    if (MiddleIrrationalTheoryPages.hasTheory(levelId)) {
      return MiddleIrrationalTheoryPages.headerTitle(levelId);
    }
    if (HighCountingProbabilityTheoryPages.hasTheory(levelId)) {
      return HighCountingProbabilityTheoryPages.headerTitle(levelId);
    }
    if (HighDistributionTheoryPages.hasTheory(levelId)) {
      return HighDistributionTheoryPages.headerTitle(levelId);
    }
    if (HighNormalEstimationTheoryPages.hasTheory(levelId)) {
      return HighNormalEstimationTheoryPages.headerTitle(levelId);
    }
    if (HighPermutationTheoryPages.hasTheory(levelId)) {
      final t = HighPermutationTheoryPages.headerTitle(levelId);
      if (t != '순열 — 개념 정리') return t;
    }
    if (HighCombinationTheoryPages.hasTheory(levelId)) {
      final t = HighCombinationTheoryPages.headerTitle(levelId);
      if (t != '조합 — 개념 정리') return t;
    }
    if (HighGeometryTheoryPages.hasTheory(levelId)) {
      return HighGeometryTheoryPages.headerTitle(levelId);
    }
    if (HighCommonMath2TheoryPages.hasTheory(levelId)) {
      final t = HighCommonMath2TheoryPages.headerTitle(levelId);
      if (t != '공통수학2 — 개념 정리') return t;
    }
    if (HighPolynomialTheoryPages.hasTheory(levelId)) {
      return HighPolynomialTheoryPages.headerTitle(levelId);
    }
    if (levelId == 'M-DIVM-06') {
      return '약수의 개수 — 소인수분해 개념 정리';
    }
    if (levelId == 'M-DIVM-07') {
      return '배수의 개수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-01' || levelId == 'M-DIVM-10') {
      return '자연수의 구분 — 1 · 소수 · 합성수';
    }
    if (levelId == 'M-DIVM-02') {
      return '소인수분해 — 개념 정리';
    }
    if (levelId == 'M-DIVM-03') {
      return '약수의 뜻 — 개념 정리';
    }
    if (levelId == 'M-DIVM-04') {
      return '배수의 뜻 — 개념 정리';
    }
    if (levelId == 'M-DIVM-11') {
      return '공약수의 뜻 — 개념 정리';
    }
    if (levelId == 'M-DIVM-12') {
      return '최대공약수의 뜻 — 개념 정리';
    }
    if (levelId == 'M-DIVM-13') {
      return '공약수 나열·개수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-14') {
      return '두 수의 최대공약수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-15') {
      return '소인수분해로 최대공약수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-16') {
      return '세 수의 최대공약수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-17') {
      return '최대공약수로 약분 — 개념 정리';
    }
    if (levelId == 'M-DIVM-18') {
      return '최대공약수 응용 — 개념 정리';
    }
    if (levelId == 'M-DIVM-19') {
      return '최대공약수 연산 종합 — 개념 정리';
    }
    if (levelId == 'M-DIVM-20') {
      return '공배수의 뜻 — 개념 정리';
    }
    if (levelId == 'M-DIVM-21') {
      return '최소공배수의 뜻 — 개념 정리';
    }
    if (levelId == 'M-DIVM-22') {
      return '공배수 나열·개수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-23') {
      return '두 수의 최소공배수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-24') {
      return '소인수분해로 최소공배수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-25') {
      return '세 수의 최소공배수 — 개념 정리';
    }
    if (levelId == 'M-DIVM-26') {
      return '최대공약수·최소공배수 관계 — 개념 정리';
    }
    if (levelId == 'M-DIVM-27') {
      return '통분 (공통분모) — 개념 정리';
    }
    if (levelId == 'M-DIVM-28') {
      return '최소공배수 응용 — 개념 정리';
    }
    if (levelId == 'M-DIVM-29') {
      return '최소공배수 연산 종합 — 개념 정리';
    }
    if (levelId.startsWith('M-PR-')) {
      final n = int.tryParse(levelId.substring('M-PR-'.length)) ?? 0;
      const titles = {
        1: '표로 세는 경우의 수 — 개념 정리',
        2: '나무그림으로 세기 — 개념 정리',
        3: '합의 법칙 — 개념 정리',
        4: '곱의 법칙 — 개념 정리',
        5: '순서 있게 뽑기 — 개념 정리',
        6: '순서 없이 뽑기 — 개념 정리',
        7: '확률의 뜻 — 개념 정리',
        8: '주사위·동전 확률 — 개념 정리',
        9: '카드·구슬 확률 — 개념 정리',
        10: '여사건 확률 — 개념 정리',
        11: '확률의 합 — 개념 정리',
        12: '실생활 확률 판단 — 개념 정리',
        13: '합·곱 혼합 경우의 수 — 개념 정리',
        14: '복합 실험·두 주사위 — 개념 정리',
        15: '경우의 수와 확률 종합 — 개념 정리',
      };
      return titles[n] ?? '경우의 수·확률 — 개념 정리';
    }
    if (levelId.startsWith('H-PR-')) {
      final n = int.tryParse(levelId.substring('H-PR-'.length)) ?? 0;
      if (n == 3) return '합·곱의 법칙 3 — 약수의 개수 (지수+1) 개념 정리';
      if (n == 4) return '합·곱의 법칙 4 — 전개 항의 개수·동류항 개념 정리';
      if (n >= 1 && n <= 5) {
        return '합·곱의 법칙 Lv$n — 개념 정리';
      }
    }
    if (MiddleStatisticsTheoryPages.hasTheory(levelId)) {
      return MiddleStatisticsTheoryPages.headerTitle(levelId);
    }
    if (ProbabilityTheoryP1.handles(levelId)) {
      return ProbabilityTheoryP1.titleFor(levelId)!;
    }
    if (MiddleProbabilityTheoryPages.hasTheory(levelId)) {
      return MiddleProbabilityTheoryPages.headerTitle(levelId);
    }
    if (MiddleFunctionTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionTheoryPages.headerTitle(levelId);
    }
    if (HighGeometryTheoryPages.hasTheory(levelId)) {
      return HighGeometryTheoryPages.headerTitle(levelId);
    }
    if (HighMatrixTheoryPages.hasTheory(levelId)) {
      return HighMatrixTheoryPages.headerTitle(levelId);
    }
    if (HighComplexTheoryPages.hasTheory(levelId)) {
      return HighComplexTheoryPages.headerTitle(levelId);
    }
    if (HighCalculusLimitTheoryPages.hasTheory(levelId)) {
      return HighCalculusLimitTheoryPages.headerTitle(levelId);
    }
    if (HighCalculusContinuityTheoryPages.hasTheory(levelId)) {
      return HighCalculusContinuityTheoryPages.headerTitle(levelId);
    }
    if (HighCalculusDerivativeTheoryPages.hasTheory(levelId)) {
      return HighCalculusDerivativeTheoryPages.headerTitle(levelId);
    }
    if (HighCalculusIntegralTheoryPages.hasTheory(levelId)) {
      return HighCalculusIntegralTheoryPages.headerTitle(levelId);
    }
    if (HighEquationTheoryPages.hasTheory(levelId)) {
      return HighEquationTheoryPages.headerTitle(levelId);
    }
    if (levelId.startsWith('H-CPX-')) {
      return titleKo != null && titleKo.isNotEmpty
          ? '복소수 · $titleKo'
          : '고등 복소수 개념 정리';
    }
    if (levelId.startsWith('SIG-')) {
      return titleKo != null && titleKo.isNotEmpty
          ? '시그마 · $titleKo'
          : '고등 수열 · 시그마 개념 정리';
    }
    return titleKo != null && titleKo.isNotEmpty ? titleKo : '무리수 대소 비교 이론';
  }

  /// 예시 문제·풀이 줄은 눈에 띄는 색 (흰색 본문과 구분)
  Color _theoryLineColor(String line, {required bool inExampleBlock}) {
    final t = line.trim();
    if (t.isEmpty) return Colors.white70;
    // 소제목 【…】
    if (t.startsWith('【') && t.contains('】')) {
      if (t.contains('예시') || t.contains('예제') || t.contains('풀이')) {
        return const Color(0xFFFFD54F); // amber
      }
      return const Color(0xFF80DEEA); // cyan
    }
    // 예시·풀이 본문
    if (inExampleBlock ||
        t.startsWith('예:') ||
        t.startsWith('예 :') ||
        t.startsWith('예제') ||
        t.startsWith('풀이') ||
        RegExp(r'(^|\s)예\s*[:：]').hasMatch(t)) {
      return const Color(0xFFFFE082); // soft amber
    }
    // 계산 화살표가 있는 풀이 과정 줄
    if (t.contains('→') &&
        (t.contains('=') ||
            t.contains('AB') ||
            t.contains('√') ||
            t.contains('d'))) {
      return const Color(0xFFFFAB91); // soft orange
    }
    return Colors.white;
  }

  Widget _buildTheoryMcPage(
    int pageIndex,
    TheoryMcPage mc, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    if (mc.splitView) {
      return _buildSplitTheoryMcPage(
        pageIndex,
        mc,
        contentSize: contentSize,
        textStyle: textStyle,
      );
    }
    final picked = _theoryMcPicked[pageIndex];
    final dual = DualPaneText.tryParse(mc.explanation);
    final extras = mc.diagram == null
        ? null
        : CalculusTheoryDiagrams.extrasFor(mc.diagram!);
    final judged = picked != null;
    final correctPick = judged && picked == mc.correctIndex;
    final concept = mc.badge.startsWith('개념문제');
    final locked = concept ? correctPick : judged;
    Widget options = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < mc.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: picked == null
                  ? Colors.white12
                  : i == mc.correctIndex
                  ? const Color(0xFF2E7D32)
                  : (picked == i ? const Color(0xFFC62828) : Colors.white10),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: locked
                    ? null
                    : () {
                        final ok = i == mc.correctIndex;
                        setState(() => _theoryMcPicked[pageIndex] = i);
                        _playAnswerSound(ok);
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: BoxAwareMathText(
                          text: '${i + 1}. ${mc.options[i]}',
                          style: textStyle.copyWith(
                            fontSize: contentSize * 0.92,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (judged && i == mc.correctIndex)
                        Icon(
                          Icons.circle_outlined,
                          color: const Color(0xFFA5D6A7),
                          size: contentSize * 1.35,
                        )
                      else if (judged && picked == i)
                        Icon(
                          Icons.close,
                          color: const Color(0xFFFFCDD2),
                          size: contentSize * 1.35,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (judged) ...[
          const SizedBox(height: 8),
          Text(
            correctPick ? '정답입니다.' : '오답입니다. 초록 동그라미가 정답입니다.',
            style: textStyle.copyWith(
              fontSize: contentSize * 0.95,
              color: correctPick
                  ? const Color(0xFFA5D6A7)
                  : const Color(0xFFFFCC80),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
    final stemCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mc.badge,
          style: textStyle.copyWith(
            fontSize: contentSize * 0.85,
            color: const Color(0xFFFFF59D),
          ),
        ),
        const SizedBox(height: 8),
        BoxAwareMathText(
          text: mc.stem,
          style: textStyle.copyWith(fontSize: contentSize, color: Colors.white),
        ),
        const SizedBox(height: 12),
        options,
        if (picked != null && dual != null) ...[
          const SizedBox(height: 10),
          BoxAwareMathText(
            text: dual.left,
            style: textStyle.copyWith(
              fontSize: contentSize * 0.9,
              color: const Color(0xFFFFF59D),
            ),
          ),
          const SizedBox(height: 6),
          BoxAwareMathText(
            text: dual.right,
            style: textStyle.copyWith(
              fontSize: contentSize * 0.88,
              color: const Color(0xFFE0F2F1),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
    if (extras == null) {
      return TheoryScrollMoreHint(child: SingleChildScrollView(child: stemCol));
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: TheoryScrollMoreHint(
            child: SingleChildScrollView(child: stemCol),
          ),
        ),
        const SizedBox(width: 8),
        Container(width: 1, color: Colors.white24),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
      ],
    );
  }

  Widget _buildSplitTheoryMcPage(
    int pageIndex,
    TheoryMcPage mc, {
    required double contentSize,
    required TextStyle textStyle,
  }) {
    final picked = _theoryMcPicked[pageIndex];
    final selectedTab = _theoryMcTab[pageIndex] ?? 0;
    final judged = picked != null;
    final correctPick = judged && picked == mc.correctIndex;
    final dual = DualPaneText.tryParse(mc.explanation);
    final singleColumnOptions =
        _theoryLevelId == 'H-FN-23' &&
        mc.options.any((option) => option.length >= 6);
    // 긴 문장형 보기까지 3열에 넣으면 카드 높이가 부족해 글자가 잘릴 수
    // 있다. 짧은 보기는 기존 3열을 유지하고, 긴 보기는 2열로 넓혀서
    // 수식·문장 모두 카드 안에서 줄바꿈되도록 한다.
    final hasLongOptions = mc.options.any(
      (option) => option.length >= 18 || option.contains('\n'),
    );
    final optionColumns = singleColumnOptions
        ? 1
        : hasLongOptions
        ? 2
        : 3;
    final optionAspectRatio = singleColumnOptions
        ? 6.0
        : hasLongOptions
        ? 2.4
        : 2.15;

    final options = SingleChildScrollView(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          // 문장형·긴 수식은 2열, 짧은 수식은 3열로 표시한다.
          crossAxisCount: optionColumns,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: optionAspectRatio,
        ),
        itemCount: mc.options.length,
        itemBuilder: (context, i) {
          // H-FN-02 7페이지의 4·5번 보기는 식이 길어 한 줄로 읽혀야 한다.
          // 1·2·3번은 기존 크기를 유지한다.
          final compactOption =
              _theoryLevelId == 'H-FN-02' && pageIndex == 6 && i >= 3;
          return Material(
            color: picked == null
                ? Colors.white12
                : i == mc.correctIndex
                ? const Color(0xFF2E7D32)
                : picked == i
                ? const Color(0xFFC62828)
                : Colors.white10,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: correctPick
                  ? null
                  : () {
                      final ok = i == mc.correctIndex;
                      setState(() {
                        _theoryMcPicked[pageIndex] = i;
                        // 오답이면 즉시 해설 탭으로 이동해 풀이를 보여 준다.
                        _theoryMcTab[pageIndex] = ok ? 0 : 1;
                      });
                      _playAnswerSound(ok);
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: BoxAwareMathText(
                        text: '${i + 1}. ${mc.options[i]}',
                        style: textStyle.copyWith(
                          fontSize: contentSize * (compactOption ? 0.68 : 0.88),
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (judged && i == mc.correctIndex)
                      Icon(
                        Icons.circle_outlined,
                        color: const Color(0xFFA5D6A7),
                        size: contentSize * 1.15,
                      )
                    else if (judged && picked == i)
                      Icon(
                        Icons.close,
                        color: const Color(0xFFFFCDD2),
                        size: contentSize * 1.15,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    final explanation = SingleChildScrollView(
      child: picked == null
          ? Text(
              '왼쪽의 문제를 풀어주세요.',
              style: textStyle.copyWith(
                fontSize: contentSize,
                color: Colors.white70,
                fontWeight: FontWeight.w700,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  correctPick ? '정답입니다.' : '오답입니다.',
                  style: textStyle.copyWith(
                    fontSize: contentSize,
                    color: correctPick
                        ? const Color(0xFFA5D6A7)
                        : const Color(0xFFFFCC80),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                if (dual != null)
                  BoxAwareMathText(
                    text: dual.right,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.92,
                      color: const Color(0xFFE0F2F1),
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  BoxAwareMathText(
                    text: mc.explanation,
                    style: textStyle.copyWith(
                      fontSize: contentSize * 0.92,
                      color: const Color(0xFFE0F2F1),
                    ),
                  ),
                const SizedBox(height: 12),
                BoxAwareMathText(
                  text: '정답: ${mc.options[mc.correctIndex]}',
                  style: textStyle.copyWith(
                    fontSize: contentSize * 0.96,
                    color: const Color(0xFFFFF59D),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
    );

    Widget tab(String label, int index) {
      final active = selectedTab == index;
      return Expanded(
        child: TextButton(
          onPressed: index == 1 && !correctPick
              ? null
              : () => setState(() => _theoryMcTab[pageIndex] = index),
          style: TextButton.styleFrom(
            foregroundColor: active ? Colors.white : Colors.white60,
            backgroundColor: active ? Colors.white24 : Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 8),
          ),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      );
    }

    final stemBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mc.badge,
          style: textStyle.copyWith(
            fontSize: contentSize * 0.85,
            color: const Color(0xFFFFF59D),
          ),
        ),
        const SizedBox(height: 10),
        BoxAwareMathText(
          text: mc.stem,
          style: textStyle.copyWith(fontSize: contentSize, color: Colors.white),
        ),
        if (picked != null && dual != null) ...[
          const SizedBox(height: 12),
          BoxAwareMathText(
            text: dual.left,
            style: textStyle.copyWith(
              fontSize: contentSize * 0.9,
              color: const Color(0xFFFFF59D),
            ),
          ),
        ],
      ],
    );
    // 왼쪽 그림이 있으면 칸을 채우고, 문제는 그 아래에 붙인다.
    // 높이 330으로 고정하면 네 칸 모형이 잘리고 문제와 떨어져 보인다.
    final Widget left = mc.leftDiagram == null
        ? SingleChildScrollView(child: stemBlock)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildTheoryDiagramPage(
                  mc.leftDiagram!,
                  contentSize: contentSize,
                  textStyle: textStyle,
                ),
              ),
              const SizedBox(height: 8),
              stemBlock,
            ],
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 5, child: left),
        const SizedBox(width: 10),
        Container(width: 1, color: Colors.white24),
        const SizedBox(width: 10),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [tab('보기', 0), tab('해설', 1)]),
              const SizedBox(height: 8),
              Expanded(child: selectedTab == 0 ? options : explanation),
            ],
          ),
        ),
      ],
    );
  }

  bool _theoryLineStartsExampleBlock(String line) {
    final t = line.trim();
    if (t.startsWith('【') &&
        (t.contains('예시') || t.contains('예제') || t.contains('풀이'))) {
      return true;
    }
    if (t.startsWith('예:') ||
        t.startsWith('예 :') ||
        RegExp(r'(^|\s)예\s*[:：]').hasMatch(t)) {
      return true;
    }
    return false;
  }

  Widget _buildTheoryContent() {
    final pages = _getTheoryPages(_theoryLevelId);
    final compact = MediaQuery.sizeOf(context).width < 400;
    // 테블릿에서 현재(폰) 글자 크기의 2배가 되도록 기존 fontDeviceScale/fontScale 적용
    final baseSize = scaledFont(context, compact ? 16.0 : 18.0);
    final subHeaderSize = scaledFont(context, compact ? 14.0 : 15.0);
    final contentSize = scaledFont(context, compact ? 15.5 : 17.0);
    final pageNumSize = scaledFont(context, compact ? 13.0 : 14.0);
    final iconSize = scaled(context, compact ? 16.0 : 18.0);
    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: baseSize,
      fontWeight: FontWeight.bold,
      height: 1.35,
    );
    final headerTitle = _theoryHeaderTitle(_theoryLevelId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 한 줄: 메뉴 · 제목 · (쪽) · 문제 시작 — 개념 창을 넓히기 위해 하단 버튼을 올림
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: scaledSpacing(context, 8),
            vertical: scaledSpacing(context, 2),
          ),
          child: Row(
            children: [
              Tooltip(
                message: '메뉴(트리)로 돌아가기',
                child: StarBurstButton(
                  scale: ButtonScale.small,
                  onPressed: () => context.pop(),
                  padding: const EdgeInsets.all(8),
                  borderRadius: 10,
                  child: Icon(
                    Icons.menu_open_rounded,
                    size: iconSize + 2,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: scaledSpacing(context, 6)),
              Icon(Icons.school, color: Colors.white70, size: iconSize),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  headerTitle,
                  style: textStyle.copyWith(
                    fontSize: subHeaderSize,
                    color: Colors.white70,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: scaledSpacing(context, 6)),
              Text(
                '(${_currentTheoryPage + 1}/${pages.length})',
                style: TextStyle(color: Colors.white70, fontSize: pageNumSize),
              ),
              SizedBox(width: scaledSpacing(context, 6)),
              if (IntegralWordManuscripts.has(_theoryLevelId))
                IntegralWordSaveButton(levelId: _theoryLevelId),
              if (linearProblemTypesFor(_theoryLevelId).isNotEmpty ||
                  _usesQuadraticTypeDialog(_theoryLevelId) ||
                  _usesFunctionTypeSheet(_theoryLevelId) ||
                  _theoryLevelId == 'H-FN-02' ||
                  _theoryLevelId == 'H-FN-48') ...[
                OutlinedButton(
                  onPressed: _openTypeFocusPicker,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(
                      horizontal: scaledSpacing(context, 8),
                      vertical: scaledSpacing(context, 6),
                    ),
                  ),
                  child: Text(
                    '유형',
                    style: TextStyle(fontSize: scaledFont(context, 12)),
                  ),
                ),
                SizedBox(width: scaledSpacing(context, 4)),
              ],
              OutlinedButton.icon(
                onPressed: _currentTheoryPage > 0
                    ? () => _theoryPageController.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      )
                    : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('이전'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _currentTheoryPage > 0
                      ? Colors.white
                      : Colors.white24,
                  side: BorderSide(
                    color: _currentTheoryPage > 0
                        ? Colors.white54
                        : Colors.white12,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(
                    horizontal: scaledSpacing(context, 6),
                    vertical: scaledSpacing(context, 5),
                  ),
                  textStyle: TextStyle(fontSize: scaledFont(context, 12)),
                ),
              ),
              OutlinedButton.icon(
                onPressed:
                    _currentTheoryPage < pages.length - 1 &&
                        !_blockTheoryAdvance()
                    ? () => _theoryPageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      )
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('다음'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _currentTheoryPage < pages.length - 1
                      ? Colors.white
                      : Colors.white24,
                  side: BorderSide(
                    color: _currentTheoryPage < pages.length - 1
                        ? Colors.white54
                        : Colors.white12,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(
                    horizontal: scaledSpacing(context, 6),
                    vertical: scaledSpacing(context, 5),
                  ),
                  textStyle: TextStyle(fontSize: scaledFont(context, 12)),
                ),
              ),
              SizedBox(width: scaledSpacing(context, 8)),
              ElevatedButton.icon(
                onPressed: _currentTheoryConceptWrong()
                    ? _retryCurrentTheoryConcept
                    : () {
                        if (_usesQuadraticTypeDialog(_theoryLevelId)) {
                          unawaited(_openQuadraticTypePicker());
                        } else if (_usesFunctionTypeSheet(_theoryLevelId)) {
                          unawaited(_openFunctionDefinitionPicker());
                        } else if (_theoryLevelId == 'H-FN-02') {
                          unawaited(_openRationalArithmeticPicker());
                        } else if (_theoryLevelId == 'H-FN-48') {
                          unawaited(_openPartialFractionPicker());
                        } else {
                          unawaited(_startTheoryProblems());
                        }
                      },
                icon: Icon(
                  _currentTheoryConceptWrong()
                      ? Icons.refresh_rounded
                      : Icons.play_arrow,
                  size: 18,
                ),
                label: Text(
                  _currentTheoryConceptWrong()
                      ? '다시 풀기'
                      : (_theoryLevelId.startsWith('H-GEO-') ||
                            _theoryLevelId.startsWith('H-MAT-') ||
                            _theoryLevelId.startsWith('H-CPX-') ||
                            _theoryLevelId.startsWith('SIG-'))
                      ? '연산시작'
                      : '문제 시작',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(
                    horizontal: scaledSpacing(context, 12),
                    vertical: scaledSpacing(context, 8),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (PropositionRelatedLevels.showsChips(_theoryLevelId))
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: scaledSpacing(context, 8),
            ),
            child: TheoryRelatedLevelChips(
              propLevelId: _theoryLevelId,
              compact: true,
            ),
          ),
        SizedBox(height: scaledSpacing(context, 4)),

        // 판서 내용 박스: 기존 문제/정답판 들어가는 박스의 디자인 재사용 (노트 줄 없음, user 명시)
        // 칠판 배경은 외부 ChalkboardFrame + QuizChalkboardShell
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 4)),
            padding: EdgeInsets.all(scaledSpacing(context, 12)),
            decoration: BoxDecoration(
              color: const Color(0xFF2F4F3E).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24, width: 1),
            ),
            child: PageView.builder(
              controller: _theoryPageController,
              itemCount: pages.length,
              onPageChanged: (p) {
                if (p > _currentTheoryPage && _blockTheoryAdvance()) {
                  final back = _currentTheoryPage;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted || !_theoryPageController.hasClients) return;
                    _theoryPageController.jumpToPage(back);
                  });
                  return;
                }
                setState(() => _currentTheoryPage = p);
              },
              itemBuilder: (context, index) {
                final content = pages[index];
                if (TheoryMcPage.looksLike(content)) {
                  final mc = _theoryMcForPage(pages, index);
                  if (mc != null) {
                    return _buildTheoryMcPage(
                      index,
                      mc,
                      contentSize: contentSize,
                      textStyle: textStyle,
                    );
                  }
                }
                // 좌우 대화형 개념 쪽 (학생=왼쪽, 선생님=오른쪽)
                if (TheoryChatPage.looksLike(content)) {
                  final chat = TheoryChatPage.tryParse(content);
                  if (chat != null) {
                    return TheoryChatView(
                      page: chat,
                      figureBuilder: (ref) => _buildTheoryDiagramPage(
                        ref,
                        contentSize: contentSize,
                        textStyle: textStyle,
                      ),
                    );
                  }
                }
                // 특수 다이어그램 페이지 (내분점 예시 좌표평면 등)
                if (content.trim().startsWith('__DIAGRAM:')) {
                  return _buildTheoryDiagramPage(
                    content.trim(),
                    contentSize: contentSize,
                    textStyle: textStyle,
                  );
                }
                // 이차함수 등: <<<LEFT>>> / <<<RIGHT>>> 2단 (페이지 넘기면 좌우 함께 전환)
                final dual = DualPaneText.tryParse(content);
                if (dual != null) {
                  final split = TheoryDiagramMarker.extract(dual.right);
                  final extras = split.marker == null
                      ? null
                      : CalculusTheoryDiagrams.extrasFor(split.marker!);
                  final graph = extras == null
                      ? (split.marker == null
                            ? null
                            : _buildTheoryDiagramPage(
                                split.marker!,
                                contentSize: contentSize,
                                textStyle: textStyle,
                              ))
                      : GeometryDiagramPanel(extras: extras, expand: true);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _DualPaneColumn(
                          title: '요점 · 수식',
                          body: dual.left,
                          titleColor: const Color(0xFFFFF59D),
                          bodyColor: const Color(0xFFFFF9C4),
                        ),
                      ),
                      SizedBox(width: scaledSpacing(context, 8)),
                      Container(width: 1, color: Colors.white24),
                      SizedBox(width: scaledSpacing(context, 8)),
                      Expanded(
                        flex: 7,
                        child: TheoryDetailPane(
                          prose: split.prose,
                          graph: graph,
                          example: dual.example,
                          titleColor: const Color(0xFFB3E5FC),
                          bodyColor: Colors.white,
                        ),
                      ),
                    ],
                  );
                }
                final lines = content.split('\n');
                final children = <Widget>[];
                int i = 0;
                var inExampleBlock = false;
                while (i < lines.length) {
                  final line = lines[i];
                  final trimmed = line.trim();
                  // 새 소제목이면 예시 블록 여부 갱신
                  if (trimmed.startsWith('【') && trimmed.contains('】')) {
                    inExampleBlock = _theoryLineStartsExampleBlock(trimmed);
                  } else if (_theoryLineStartsExampleBlock(trimmed)) {
                    inExampleBlock = true;
                  }
                  final lineColor = _theoryLineColor(
                    line,
                    inExampleBlock: inExampleBlock,
                  );
                  // 2x2 행렬 감지: ( num  num ) 또는 (num,num) 형태의 두 줄 연속
                  // 2×2 행렬 두 줄: 들여쓰기·앞뒤 접미("일 때") 허용
                  final matrixRow = RegExp(
                    r'^\s*\(\s*([^,)]+?)\s+(?:|,\s*)([^)]+?)\s*\)\s*$',
                  );
                  final matrixRowLoose = RegExp(
                    r'\(\s*([^,)\s]+)\s+([^)]+?)\s*\)',
                  );
                  if (i + 1 < lines.length) {
                    final m1 =
                        matrixRow.firstMatch(line) ??
                        matrixRowLoose.firstMatch(line);
                    final m2 =
                        matrixRow.firstMatch(lines[i + 1]) ??
                        matrixRowLoose.firstMatch(lines[i + 1]);
                    final looksLikeMatrixPair =
                        m1 != null &&
                        m2 != null &&
                        (line.contains('(') && lines[i + 1].contains('(')) &&
                        RegExp(r'\)\s*$').hasMatch(line.trim()) &&
                        RegExp(r'^\s*\(').hasMatch(lines[i + 1].trim());
                    if (looksLikeMatrixPair) {
                      // 접두 "A = " 등
                      final prefixEnd = line.indexOf('(');
                      if (prefixEnd > 0) {
                        final prefix = line.substring(0, prefixEnd).trimRight();
                        if (prefix.isNotEmpty) {
                          children.add(
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                prefix,
                                style: textStyle.copyWith(
                                  fontSize: contentSize,
                                  color: lineColor,
                                ),
                              ),
                            ),
                          );
                        }
                      }
                      children.add(
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Matrix2xDisplay(
                            topLeft: m1.group(1)!.trim(),
                            topRight: m1.group(2)!.trim(),
                            bottomLeft: m2.group(1)!.trim(),
                            bottomRight: m2.group(2)!.trim(),
                            style: textStyle.copyWith(
                              fontSize: contentSize,
                              color: lineColor,
                            ),
                          ),
                        ),
                      );
                      i += 2;
                      continue;
                    }
                  }
                  final lineStyle = textStyle.copyWith(
                    fontSize: contentSize,
                    color: lineColor,
                    fontWeight: inExampleBlock
                        ? FontWeight.w700
                        : FontWeight.bold,
                  );
                  // 개념정리 모든 줄: 근호·지수·여사건 위첨자를 교과서형으로
                  children.add(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: BoxAwareMathText(text: line, style: lineStyle),
                    ),
                  );
                  i++;
                }
                // 아래에 더 내용이 있으면 오른쪽 아래 화살표 반짝임
                return TheoryScrollMoreHint(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// 경우의 수·확률 연습 도형.
  ///
  /// 합의 법칙 고르기는 겹치지 않는 두 갈래, 곱의 법칙 고르기는
  /// 이어진 경로 또는 상의·하의 표. 두 갈래 길은 길마다 한 줄.
  Widget? _countingDiagram(MathProblem problem) {
    final question = problem.question;
    final sum = parseSumCountingDiagram(question);
    if (sum != null) return SumCountingDiagram(data: sum);

    final productPath = productRuleChoicePath(question);
    if (productPath != null) return PathDiagram(data: productPath);

    final clothes = productRuleClothesCounts(question);
    if (clothes != null) {
      return ProductCountingTable(
        data: ProductCountingTableData(
          rowTitle: '상의',
          columnTitle: '하의',
          rows: [
            for (var i = 0; i < clothes.tops; i++) String.fromCharCode(65 + i),
          ],
          columns: [for (var i = 1; i <= clothes.bottoms; i++) '$i'],
        ),
      );
    }

    final routes = parseAlternativeRoutes(question);
    if (routes != null) return AlternativeRoutesDiagram(data: routes);

    final path = pathFindingForPractice(question);
    if (path != null) return PathDiagram(data: path);

    return _productCountingTable(problem) ??
        _treeCountingDiagram(problem) ??
        _orderedSelectionDiagram(problem) ??
        _neighborPermutationDiagram(problem);
  }

  Widget? _productCountingTable(MathProblem problem) {
    if (_activeLevelId != 'M-PR-01') return null;
    final data = _parseProductCountingTable(problem.question, problem.answer);
    if (data == null) return null;
    return ProductCountingTable(data: data);
  }

  Widget? _treeCountingDiagram(MathProblem problem) {
    if (_activeLevelId != 'M-PR-02') return null;
    final data = _parseTreeCountingDiagram(problem.question, problem.answer);
    if (data == null) return null;
    return TreeCountingDiagram(data: data);
  }

  Widget? _orderedSelectionDiagram(MathProblem problem) {
    if (_activeLevelId != 'M-PR-05' || _index >= 5) return null;
    final data = _parseOrderedSelectionDiagram(problem.question);
    if (data == null) return null;
    return OrderedSelectionDiagram(data: data);
  }

  Widget? _neighborPermutationDiagram(MathProblem problem) {
    // 중등 M-PR-03/04는 합·곱의 법칙 (이웃 순열 아님). 고등 이웃 순열 다이어그램 미사용.
    if (_activeLevelId.startsWith('M-PR-')) return null;
    final data = _parseNeighborPermutationDiagram(problem.question);
    if (data == null) return null;
    return NeighborPermutationDiagram(data: data);
  }

  /// 어린 학생용: 한자리 덧셈 A + B 시각화
  /// A 그룹(위줄) + B 그룹(아래줄, 서로 다른 동물)로 두 줄에 표현.
  /// 문제 아래쪽에 배치하여 "합쳐지는" 직관을 돕는다.
  Widget _buildAnimalCounter(AnimalCounterVisual visual) {
    final emojiA = visual.animal == 'dog' ? '🐶' : '🐱';
    final countA = visual.count.clamp(1, 9);

    final rowA = Text(
      List.filled(countA, emojiA).join(' '),
      style: TextStyle(fontSize: scaledFont(context, 36), height: 1.05),
    );

    // 두 번째 그룹(B)이 있으면 아래에 다른 동물로 추가 행 표시
    if (visual.secondCount != null && visual.secondCount! > 0) {
      final emojiB =
          (visual.secondAnimal ?? (visual.animal == 'dog' ? 'cat' : 'dog')) ==
              'dog'
          ? '🐶'
          : '🐱';
      final countB = visual.secondCount!.clamp(1, 9);

      final rowB = Text(
        List.filled(countB, emojiB).join(' '),
        style: TextStyle(fontSize: scaledFont(context, 34), height: 1.05),
      );

      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              rowA, // A 동물들 (위)
              const SizedBox(height: 2),
              rowB, // B 동물들 (아래, 다른 종)
            ],
          ),
        ),
      );
    }

    // 레거시 단일 그룹 (B 정보가 없을 때)
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: rowA,
      ),
    );
  }

  NeighborPermutationDiagramData? _parseNeighborPermutationDiagram(
    String question,
  ) {
    if (!question.contains('A') || !question.contains('B')) return null;
    final countMatch = RegExp(r'(\d+)명').firstMatch(question);
    if (countMatch == null) return null;
    final total = int.tryParse(countMatch.group(1)!);
    if (total == null || total < 3 || total > 8) return null;
    if (question.contains('이웃하는 경우 또는 이웃하지 않는 경우')) {
      return NeighborPermutationDiagramData(
        mode: NeighborPermutationMode.splitCases,
        totalPeople: total,
      );
    }
    if (question.contains('이웃하지')) {
      return NeighborPermutationDiagramData(
        mode: NeighborPermutationMode.nonAdjacentGap,
        totalPeople: total,
      );
    }
    if (question.contains('이웃') || question.contains('붙어')) {
      return NeighborPermutationDiagramData(
        mode: NeighborPermutationMode.adjacentBlock,
        totalPeople: total,
      );
    }
    return null;
  }

  OrderedSelectionDiagramData? _parseOrderedSelectionDiagram(String question) {
    final peopleRoles = RegExp(
      r'(\d+)명 중 (.+?) 1명,\s*(.+?) 1명',
    ).firstMatch(question);
    if (peopleRoles != null) {
      final count = int.tryParse(peopleRoles.group(1)!);
      if (count != null) {
        return OrderedSelectionDiagramData(
          title: '사람 $count명에서 직책을 순서 있게 정해요',
          candidates: _indexedLabels('사람', count),
          slots: [peopleRoles.group(2)!, peopleRoles.group(3)!],
          visual: OrderedSelectionVisual.people,
        );
      }
    }

    final rank = RegExp(r'(\d+)명 중 (1등)과 (2등)').firstMatch(question);
    if (rank != null) {
      final count = int.tryParse(rank.group(1)!);
      if (count != null) {
        return OrderedSelectionDiagramData(
          title: '1등을 뽑은 뒤 남은 사람 중 2등을 정해요',
          candidates: _indexedLabels('사람', count),
          slots: const ['1등', '2등'],
          visual: OrderedSelectionVisual.people,
        );
      }
    }

    final presentation = RegExp(
      r'(\d+)명 중 발표 순서 (1번),\s*(2번)',
    ).firstMatch(question);
    if (presentation != null) {
      final count = int.tryParse(presentation.group(1)!);
      if (count != null) {
        return OrderedSelectionDiagramData(
          title: '발표 순서 1번을 정하면 2번 후보는 하나 줄어요',
          candidates: _indexedLabels('사람', count),
          slots: const ['1번', '2번'],
          visual: OrderedSelectionVisual.people,
        );
      }
    }

    final colorPick = RegExp(r'서로 다른 색 (\d+)가지 중 2가지').firstMatch(question);
    if (colorPick != null) {
      final count = int.tryParse(colorPick.group(1)!);
      if (count != null) {
        return OrderedSelectionDiagramData(
          title: '첫 번째 색을 고르면 두 번째 색은 남은 색에서 골라요',
          candidates: _indexedLabels('색', count),
          slots: const ['첫 번째 색', '두 번째 색'],
          visual: OrderedSelectionVisual.colors,
        );
      }
    }

    final cards = RegExp(r'카드 ([A-Z](?:,[A-Z])+) 중 2장').firstMatch(question);
    if (cards != null) {
      final labels = cards.group(1)!.split(',');
      return OrderedSelectionDiagramData(
        title: '카드를 차례로 뽑으면 AB와 BA는 달라요',
        candidates: labels,
        slots: const ['첫째 카드', '둘째 카드'],
        visual: OrderedSelectionVisual.cards,
      );
    }

    final digits = RegExp(
      r'숫자 ([0-9](?:,[0-9])+) 중 서로 다른 두 숫자',
    ).firstMatch(question);
    if (digits != null) {
      final labels = digits.group(1)!.split(',');
      return OrderedSelectionDiagramData(
        title: '십의 자리를 먼저 정하고 남은 숫자로 일의 자리를 정해요',
        candidates: labels,
        slots: const ['십의 자리', '일의 자리'],
        visual: OrderedSelectionVisual.numbers,
      );
    }

    final genericPeople = RegExp(r'(\d+)명 중 2명을 순서 있게').firstMatch(question);
    if (genericPeople != null) {
      final count = int.tryParse(genericPeople.group(1)!);
      if (count != null) {
        return OrderedSelectionDiagramData(
          title: '첫 번째로 뽑힌 사람과 두 번째로 뽑힌 사람을 구분해요',
          candidates: _indexedLabels('사람', count),
          slots: const ['첫 번째', '두 번째'],
          visual: OrderedSelectionVisual.people,
        );
      }
    }

    return null;
  }

  List<String> _indexedLabels(String label, int count) {
    return [for (var i = 1; i <= count; i++) '$label$i'];
  }

  TreeCountingDiagramData? _parseTreeCountingDiagram(
    String question,
    String answer,
  ) {
    final expected = int.tryParse(answer.trim());
    if (expected == null) return null;

    final groups = <List<String>>[];
    for (final match in RegExp(
      r'([가-힣A-Za-z0-9★●]+(?:/[가-힣A-Za-z0-9★●]+)+)',
    ).allMatches(question)) {
      final labels = match
          .group(1)!
          .split('/')
          .map((label) => label.trim())
          .where((label) => label.isNotEmpty)
          .toList();
      if (labels.length >= 2) groups.add(labels);
    }

    if (groups.isEmpty && question.contains('동전을 두 번')) {
      groups.addAll(const [
        ['앞', '뒤'],
        ['앞', '뒤'],
      ]);
    }
    if (groups.isEmpty && question.contains('신호등')) {
      groups.addAll(const [
        ['빨강', '초록'],
        ['빨강', '초록'],
      ]);
    }
    if (groups.isEmpty && question.contains('홀/짝')) {
      groups.addAll(const [
        ['홀', '짝'],
        ['큰', '작은'],
      ]);
    }

    if (groups.length < 2 || groups.length > 3) return null;
    final total = groups.fold(1, (value, group) => value * group.length);
    if (total != expected || total > 12) return null;
    return TreeCountingDiagramData(levels: groups);
  }

  ProductCountingTableData? _parseProductCountingTable(
    String question,
    String answer,
  ) {
    final expected = int.tryParse(answer.trim());
    if (expected == null) return null;

    final explicit = RegExp(
      r'문자\s+(.+?)\s+중 하나와\s+(.+?)\s+중 하나',
    ).firstMatch(question);
    if (explicit != null) {
      final rows = _splitChoiceLabels(explicit.group(1)!);
      final columns = _splitChoiceLabels(explicit.group(2)!);
      if (rows.length * columns.length == expected) {
        return ProductCountingTableData(
          rowTitle: '문자',
          columnTitle: _choiceGroupTitle(explicit.group(2)!),
          rows: rows,
          columns: columns,
        );
      }
    }

    final countMatch = RegExp(
      r'([가-힣A-Za-z0-9· ]+?)\s*(\d+)(?:가지|종류|종|벌|개|켤레|자루|곳|색|명|개반|반)과\s*'
      r'([가-힣A-Za-z0-9· ]+?)\s*(\d+)(?:가지|종류|종|벌|개|켤레|자루|곳|색|명|개반|반)',
    ).firstMatch(question);
    if (countMatch != null) {
      final rowCount = int.tryParse(countMatch.group(2)!);
      final columnCount = int.tryParse(countMatch.group(4)!);
      if (rowCount == null || columnCount == null) return null;
      if (rowCount * columnCount != expected) return null;
      if (rowCount > 8 || columnCount > 8) return null;
      final rowTitle = _cleanCountingTitle(countMatch.group(1)!);
      final columnTitle = _cleanCountingTitle(countMatch.group(3)!);
      return ProductCountingTableData(
        rowTitle: rowTitle,
        columnTitle: columnTitle,
        rows: _numberedLabels(rowTitle, rowCount),
        columns: _numberedLabels(columnTitle, columnCount),
      );
    }

    final diceCoin = RegExp(r'주사위 눈 1~6과 동전 앞/뒤').firstMatch(question);
    if (diceCoin != null && expected == 12) {
      return const ProductCountingTableData(
        rowTitle: '주사위',
        columnTitle: '동전',
        rows: ['1', '2', '3', '4', '5', '6'],
        columns: ['앞', '뒤'],
      );
    }

    return null;
  }

  List<String> _splitChoiceLabels(String raw) {
    final cleaned = raw
        .replaceAll('숫자', '')
        .replaceAll('문자', '')
        .replaceAll('글자', '')
        .replaceAll(' ', '');
    if (cleaned.contains(',')) {
      return cleaned
          .split(',')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList();
    }
    if (cleaned.contains('/')) {
      return cleaned
          .split('/')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList();
    }
    return cleaned.split('');
  }

  String _choiceGroupTitle(String raw) {
    if (raw.contains('숫자')) return '숫자';
    if (raw.contains('글자')) return '글자';
    if (raw.contains('색')) return '색';
    return '선택';
  }

  String _cleanCountingTitle(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+'));
    final title = parts.isEmpty ? raw.trim() : parts.last;
    return title
        .replaceAll('하나', '')
        .replaceAll('한', '')
        .replaceAll('을', '')
        .replaceAll('를', '')
        .replaceAll('의', '')
        .trim();
  }

  List<String> _numberedLabels(String title, int count) {
    final shortTitle = title.isEmpty ? '선택' : title;
    return [for (var i = 1; i <= count; i++) '$shortTitle$i'];
  }

  double _gradeBandTextScale(GradeBand gradeBand) => switch (gradeBand) {
    GradeBand.elementary => 1.2,
    GradeBand.middle || GradeBand.high => 1.0,
  };

  double _elementaryQuestionTextScale(
    SkillLevelDefinition level,
    MathProblem problem,
  ) {
    var s = 1.0;
    if (_isWordSentenceType(level, problem)) {
      s *= 0.7; // 문장형(단순 연산 아님) 문제는 폰트 70%로 축소 (긴 문장 가독성)
    }
    return s;
  }

  bool _isWordSentenceType(SkillLevelDefinition level, MathProblem problem) {
    final id = level.id;
    // 초등 연산 탭의 명시적 문장제/문장→식 레벨들 (E-EX 전반, E-ADD-24, E-EQ 문장제13~17)
    if (id.startsWith('E-EX-')) return true;
    if (id == 'E-ADD-24') return true;
    if (id.startsWith('E-EQ-')) {
      final n = int.tryParse(id.substring(5));
      if (n != null && n >= 13) return true;
    }
    // 텍스트 휴리스틱: 서사형 문장 문제 (비율/백분율 단어 문제, 기타 긴 문장제 등)
    // 단순 계산(12+34= , 네모+3=7) 은 짧고 기호 중심이므로 제외
    final q = problem.question;
    if (q.length > 28) {
      if (q.contains('샀') ||
          q.contains('더 ') ||
          q.contains('가지고') ||
          q.contains('남았') ||
          q.contains('되었다') ||
          q.contains('일까') ||
          q.contains('모았') ||
          q.contains('썼') ||
          q.contains('주었') ||
          q.contains('나누어') ||
          q.contains('팀이') ||
          q.contains('명씩') ||
          q.contains('권을') ||
          q.contains('포장') ||
          q.contains('형은') ||
          q.contains('동생') ||
          q.contains('전체') || // 많은 문장제/비율/퍼센트 단어 문제가 "전체 ..." 로 시작
          q.contains('때') && q.contains('식으로')) {
        return true;
      }
    }
    return false;
  }

  bool _isCurrentAnswerMatch(SkillLevelDefinition level, MathProblem problem) {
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

  bool _functionGraphPrefersLeft(MathProblem problem) =>
      functionGraphPrefersLeft(problem);

  bool _functionQuizHasGraph(MathProblem problem) =>
      functionGraphShowsOnRightTab(problem);

  /// 주관식 함수 문제: 질문 + 그 아래 그래프
  Widget _buildFunctionSubjectiveWithGraphBelow(
    MathProblem problem,
    SkillLevelDefinition level,
  ) {
    return FunctionGraphQuestionPanel(
      question: _buildProblemSection(
        problem: problem,
        level: level,
        compact: true,
      ),
      graph: _buildFunctionGrid(problem),
      graphHeight: scaled(context, 240).clamp(180.0, 320.0).toDouble(),
    );
  }

  // 크기 비교 터치 버튼 (사용자 요청: 큰/작은 수 터치 시 부등호 표시 + 정답 판정)
  Widget _buildComparisonButton(
    String number,
    MathProblem problem,
    bool isCorrectChoice,
  ) {
    final isAnswered = _answered;
    final showAsCorrect = isAnswered && isCorrectChoice;
    final showAsWrong = isAnswered && !isCorrectChoice;
    final background = showAsCorrect
        ? const Color(0xFF2E7D32)
        : showAsWrong
        ? const Color(0xFFC62828)
        : const Color(0xFF145A72);
    final border = showAsCorrect
        ? const Color(0xFFB9F6CA)
        : showAsWrong
        ? const Color(0xFFFFCDD2)
        : const Color(0xFF80DEEA);

    return GestureDetector(
      onTap: () {
        if (isAnswered || _submitting) return;
        setState(() {
          _answer = number;
        });
        // 일반 입력 문항과 동일한 제출 경로를 사용해야 정답 기록과
        // 정답 후 자동으로 다음 문제로 넘어가는 흐름이 유지됩니다.
        unawaited(_submitAnswer(autoAdvanceOnCorrect: true));
      },
      child: Container(
        width: 110,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border, width: 2.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          number,
          style: TextStyle(
            fontSize: scaledFont(context, 26),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// OX 전용 버튼 (문제 아래). 제출값은 항상 'O' / 'X'.
  /// 객관식과 같이 탭 즉시 제출 (정답 auto-advance, 오답 피드백).
  Widget _buildOxButtons(MathProblem problem) {
    final selected = _answer;
    final answered = _answered;

    Widget buildButton(String label, String value) {
      final isSelected = selected == value;
      final showCorrect = answered && value == problem.answer;
      final showWrong = answered && isSelected && value != problem.answer;

      Color bg = Colors.white.withValues(alpha: 0.1);
      Color border = Colors.white30;
      Color textCol = Colors.white;

      if (showCorrect) {
        bg = Colors.lightGreenAccent.withValues(alpha: 0.3);
        border = Colors.lightGreenAccent;
        textCol = Colors.white;
      } else if (showWrong) {
        bg = Colors.redAccent.withValues(alpha: 0.25);
        border = Colors.redAccent;
        textCol = Colors.white;
      } else if (isSelected && !answered) {
        bg = Colors.amber.withValues(alpha: 0.2);
        border = Colors.amber;
      }

      return Expanded(
        child: GestureDetector(
          onTap: answered || _submitting
              ? null
              : () {
                  setState(() {
                    _answer = value;
                  });
                  unawaited(_submitAnswer(autoAdvanceOnCorrect: true));
                },
          child: Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: border, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: scaledFont(context, 28),
                fontWeight: FontWeight.bold,
                color: textCol,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          buildButton('O', 'O'),
          const SizedBox(width: 12),
          buildButton('X', 'X'),
        ],
      ),
    );
  }

  List<String> _answerExtraSymbols(
    MathProblem problem,
    SkillLevelDefinition level,
  ) {
    final remainderMode = _usesRemainderInput(problem);
    if (problem.isFunctionQuiz) {
      return switch (problem.functionExtras?.kind) {
        // 기울기(분수): 부호 + 분모 슬래시
        FunctionQuizKind.slopeFromGraph ||
        FunctionQuizKind.slopeProportional ||
        FunctionQuizKind.slopeFromIntercepts => const ['/', '-'],
        FunctionQuizKind.lineInterceptSingle => const ['-'],
        FunctionQuizKind.interceptFromEquation => const ['-'],
        FunctionQuizKind.linearFromIntercepts => const [',', ':', '/'],
        _ => const <String>[],
      };
    }

    // 초등 부등식은 문항 스타일에 따라 질문 문구가 달라져도 항상
    // 부등호 키를 제공한다. 특히 계산 결과 숫자만 보여 주는 유형은
    // 질문에 '부등호'라는 단어가 없을 수 있으므로 레벨을 함께 확인한다.
    if (level.id.startsWith('E-INEQ-')) {
      return const ['<', '>'];
    }

    // 레거시 크기 비교 (부등호/터치) 전용: 부등호 키
    if (problem.question.contains('부등호') ||
        problem.question.contains('터치하세요')) {
      return ['<', '>'];
    }

    final base = <String>[
      ...problem.symbols.where((s) => !remainderMode || s != 'R'),
      ...level.answerSymbols.where((s) => !remainderMode || s != 'R'),
      if (!remainderMode && problem.answer.toUpperCase().contains('R')) 'R',
    ];
    if (level.gradeBand == GradeBand.middle &&
        (level.id.startsWith('M-IRR-') ||
            problem.question.contains('√') ||
            problem.answer.contains('√'))) {
      if (!base.contains('√')) base.add('√');
      if (!base.contains('↵')) base.add('↵');
    }
    // π 기호 키패드 (서술형 답에 π가 있을 때). H-GEO-01은 객관식이라 보통 미사용.
    if (problem.answer.contains('π') ||
        problem.question.contains('라디안') ||
        problem.question.contains('호도법')) {
      if (!base.contains('π')) base.add('π');
    }
    // 집합 나열법·등호가 정답에 있으면 키패드에 넣는다.
    for (final s in const ['{', '}', '=']) {
      if (problem.answer.contains(s) && !base.contains(s)) base.add(s);
    }
    return base;
  }

  Set<String>? _visibleKeypadKeys(
    MathProblem problem,
    SkillLevelDefinition level,
  ) {
    if (problem.isOxQuiz || _multipleChoiceCount(problem) != null) {
      return const {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9'};
    }

    // 중등 일차함수 기울기·절편: 문제 문구의 x,y 때문에 문자 키가 뜨지 않도록 고정
    final fk = problem.functionExtras?.kind;
    if (fk == FunctionQuizKind.slopeFromGraph ||
        fk == FunctionQuizKind.slopeProportional ||
        fk == FunctionQuizKind.slopeFromIntercepts) {
      // 정수·기약분수 m (예: 2, -1/2, 3/2)
      return const {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '-', '/'};
    }
    if (fk == FunctionQuizKind.interceptFromEquation ||
        fk == FunctionQuizKind.lineInterceptSingle) {
      // 절편 값 숫자만 (x:/y: 접두는 순차 입력 UI가 붙임)
      return const {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '-'};
    }
    if (fk == FunctionQuizKind.areaToIntercept) {
      // 절댓값(양의 정수). 문제 문구의 x,y가 문자 키를 열지 않게 고정
      return const {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9'};
    }
    if (fk == FunctionQuizKind.twoLineTriArea) {
      return const {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9'};
    }

    final keys = <String>{'0', '1', '2', '3', '4', '5', '6', '7', '8', '9'};
    final answer = problem.answer;
    final question = problem.question;
    final combined = '$answer\n$question';

    if (answer.contains('-') || answer.contains('−')) keys.add('-');
    if (answer.contains('.')) keys.add('.');
    if (answer.contains('/')) keys.add('/');
    if (answer.contains('{')) keys.add('{');
    if (answer.contains('}')) keys.add('}');
    if (answer.contains('=')) keys.add('=');
    // 약수 나열 등 쉼표 구분 나열 답안
    if (answer.contains(',') ||
        question.contains('쉼표') ||
        question.contains('나열')) {
      keys.add(',');
    }
    if (combined.contains('√')) keys.add('√');
    if (answer.contains('^')) keys.add('^');

    for (final variable in const ['a', 'b', 'x', 'y', 'i']) {
      if (RegExp('(^|[^A-Za-z])$variable([^A-Za-z]|\$)').hasMatch(combined)) {
        keys.add(variable);
      }
    }

    if (level.gradeBand != GradeBand.elementary &&
        (level.answerSymbols.any(
              (s) => const ['a', 'b', 'x', 'y', 'i'].contains(s),
            ) ||
            problem.symbols.any(
              (s) => const ['a', 'b', 'x', 'y', 'i'].contains(s),
            ))) {
      keys.addAll(
        [
          ...level.answerSymbols,
          ...problem.symbols,
        ].where((s) => const ['a', 'b', 'x', 'y', 'i'].contains(s)),
      );
    }

    return keys;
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

  bool _showGeometryDiagramOnLeft(
    MathProblem problem,
    SkillLevelDefinition level,
  ) => geometryDiagramPrefersLeft(
    problem,
    levelId: _activeLevelId,
    elementaryGeometry:
        level.gradeBand == GradeBand.elementary &&
        level.tab == MathSkillTab.geometry,
  );

  // Keep answer-by-tap activities on their original interactive canvas.
  Widget? _leftReferenceVisual(MathProblem problem, SkillLevelDefinition level) {
    if (level.gradeBand == GradeBand.elementary ||
        _activeLevelId == 'M-GEO-15' ||
        isVisualInequalityRegionProblem(problem.practiceTypeId)) return null;
    if (problem.popupFigureRef case final figure?) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Image.asset(PopupFigureButton.assetPathOf(figure), fit: BoxFit.contain),
      );
    }
    if (problem.geometryExtras case final extras?) {
      if (extras.kind == GeometryDiagramKind.numberLineInternalDivision) {
        return null;
      }
      return GeometryDiagramPanel(extras: extras, expand: true);
    }
    final kind = problem.functionExtras?.kind;
    if (kind == null ||
        kind == FunctionQuizKind.plotPoint ||
        kind == FunctionQuizKind.planeRegion) return null;
    if (_functionGraphPrefersLeft(problem)) return _buildFunctionGrid(problem);
    return _functionQuizHasGraph(problem) ? _buildGraphTabChild(problem) : null;
  }

  Widget? _buildGraphTabChild(MathProblem problem) {
    if (problem.popupFigureRef != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: SingleChildScrollView(
          child: Image.asset(
            PopupFigureButton.assetPathOf(problem.popupFigureRef!),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      );
    }
    if (_activeLevelId == 'M-GEO-15') return null;
    if (problem.geometryExtras?.kind ==
        GeometryDiagramKind.numberLineInternalDivision) {
      return null;
    }
    final level = _currentLevel;
    // 주관식 등 왼쪽에 이미 그리는 경우 오른쪽 그래프 탭에는 중복 표시하지 않음
    if (problem.geometryExtras != null &&
        level != null &&
        _showGeometryDiagramOnLeft(problem, level)) {
      return null;
    }
    if (problem.geometryExtras != null) {
      final extras = problem.geometryExtras!;
      // H-GEO-22 등: 수직선 거리 — 그래프 탭에 수직선 + 문제 설명
      if (extras.kind == GeometryDiagramKind.numberLineDistance) {
        return _buildNumberLineDistanceGraphTab(problem, extras);
      }
      // 좌표 내분·외분: 그래프 탭에서도 크게
      return GeometryDiagramPanel(extras: extras, expand: true);
    }
    if (!countingDiagramPrefersLeft(problem)) {
      final counting = _countingDiagram(problem);
      if (counting != null) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: SingleChildScrollView(child: counting),
        );
      }
    }
    final choiceVisual = _choiceReferenceVisual(problem);
    if (choiceVisual != null) return choiceVisual;
    if (!_functionQuizHasGraph(problem)) return null;
    // 주관식 함수 그래프는 문제 아래에 이미 표시 → 여기서는 null
    // ( _functionQuizHasGraph 가 prefersLeft 시 false )
    // 기울기 순위(객관식): 그래프 탭에 직선만 표시 (탭·찍기 비활성)
    if (problem.functionExtras?.kind == FunctionQuizKind.slopeRank) {
      final extras = problem.functionExtras!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: CoordinateGrid(
              mode: CoordinateGridMode.slopeGraph,
              minCoord: -kFunctionGridMax,
              maxCoord: kFunctionGridMax,
              enabled: false,
              graphLines: extras.graphLines,
              feedbackCorrect: _answered ? _isCorrect : null,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Expanded(child: _buildFunctionGrid(problem))],
    );
  }

  /// 객관식·OX 문항의 수직선·동물 그림 자료. 왼쪽 대신 오른쪽 참고 탭에 둔다.
  Widget? _choiceReferenceVisual(MathProblem problem) {
    if (!choiceVisualGoesRight(problem)) return null;
    final level = _currentLevel;
    if (level == null) return null;
    final visual =
        _buildEarlyOperationNumberLine(problem, level) ??
        _numberLineMovementHint(problem) ??
        (problem.animalCounter != null &&
                level.gradeBand == GradeBand.elementary
            ? _buildAnimalCounter(problem.animalCounter!)
            : null);
    if (visual == null) return null;
    return Padding(
      key: const ValueKey('quiz-choice-reference-visual'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Center(child: SingleChildScrollView(child: visual)),
    );
  }

  /// 수직선 위 두 점 거리 — 오른쪽 그래프 탭 (수직선 도형 + 원리 설명)
  Widget _buildNumberLineDistanceGraphTab(
    MathProblem problem,
    GeometryDiagramExtras extras,
  ) {
    final a = extras.labels.isNotEmpty ? extras.labels[0] : '?';
    final bRaw = extras.labels.length > 1 ? extras.labels[1] : '';
    final bNum = int.tryParse(bRaw);
    final b = bNum != null ? bRaw : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: GeometryDiagramPanel(extras: extras, expand: true),
        ),
        Expanded(
          flex: 2,
          child: Container(
            margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF4FC3F7).withValues(alpha: 0.35),
              ),
            ),
            child: SingleChildScrollView(
              child: DefaultTextStyle(
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: scaledFont(context, 11.5),
                  height: 1.35,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '수직선 위 두 점 사이의 거리',
                      style: TextStyle(
                        color: const Color(0xFF4FC3F7),
                        fontWeight: FontWeight.w800,
                        fontSize: scaledFont(context, 12.5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bNum != null
                          ? '• 점 A의 좌표: $a    ·    점 B의 좌표: $b'
                          : '• 점 A의 좌표: $a',
                    ),
                    const Text('• AB = |B − A|  (좌표 차이의 절댓값)'),
                    const SizedBox(height: 6),
                    Text(
                      '의미: 수직선에서는 두 점 사이의 거리가 '
                      '좌표 차이의 절댓값입니다. 순서를 바꿔도 '
                      '|a−b| = |b−a| 로 같습니다.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: scaledFont(context, 10.5),
                      ),
                    ),
                    if (problem.hint != null &&
                        problem.hint!.isNotEmpty &&
                        parseHorongHint(problem.hint) == null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '힌트: ${problem.hint}',
                        style: TextStyle(
                          color: Colors.amber.withValues(alpha: 0.9),
                          fontSize: scaledFont(context, 10.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightChalkboardPanel(
    BuildContext context,
    AppLocalizations l10n,
    SkillLevelDefinition level,
    MathProblem problem,
    Widget? bottomActions,
    Widget? inkBottomActions,
    {bool visualInTabs = false}
  ) {
    final remainderMode = _usesRemainderInput(problem);
    final interceptMode = _usesInterceptSequential(problem);
    final singleIntercept = _usesSingleInterceptSequential(problem);
    final linearEqMode = _usesLinearEquationSequential(problem);
    final a1dMode = _usesA1dSequential(problem) && !_answered;
    final syntheticMode = _usesSyntheticSequential(problem) && !_answered;
    final sumEvenMode = _usesSumEvenSequential(problem) && !_answered;
    final xyPairMode = _usesXYPairSequential(problem) && !_answered;
    final header = _buildChalkboardHeader(problem);
    final graphChild = visualInTabs ? null : _buildGraphTabChild(problem);
    final diagramOnRight =
        problem.popupFigureRef != null ||
        problem.geometryExtras != null ||
        (!countingDiagramPrefersLeft(problem) &&
            _countingDiagram(problem) != null) ||
        _choiceReferenceVisual(problem) != null;
    // 수열 탭: a₁·d 등 전용 입력 UI 사용 — abxy 문자 키 불필요
    final showVariableKeys =
        level.gradeBand != GradeBand.elementary &&
        level.tab != MathSkillTab.sequences;
    // 사용자 요청: 중등(수와 연산)에서 문자 입력 버튼(abxy)의 위치를 키패드 상단으로.
    // 기존 non-elem은 하단 유지. variableKeysAtTop 으로 전달.
    final variableKeysAtTop = level.gradeBand == GradeBand.middle;
    final elementaryOperationMode = level.gradeBand == GradeBand.elementary;

    // OX + blackboard 문제(무리수 구분)에서는 오른쪽 칠판에 설명이 보이므로 scratch 탭(인덱스 3) 선호
    // 사용자 요청: 기본 시작은 필기입력(ink), 다음 문제로 갈 때 기존 선택(ink/keypad) 유지
    final initialTabForRight = _computeInitialRightTab(
      problem,
      graphChild != null,
      elementaryOperationMode: elementaryOperationMode,
    );

    Widget elementaryVisualWithScratch(Widget visual) {
      return QuizRightChalkboardPanel(
        key: ValueKey('elementary-visual-right-$_index'),
        problemIndex: _index,
        inkSessionKey: _inkSessionKey,
        scratchPadKey: _scratchKey,
        value: _answer,
        onChanged: _onAnswerChanged,
        enabled: !_answered && !_submitting,
        graphChild: visual,
        initialTabIndex: 0,
        hideAnswerInputTabs: true,
        graphIsDiagram: true,
        elementaryOperationMode: true,
        levelId: _activeLevelId,
      );
    }

    if (_activeLevelId == 'E-GEO-02') {
      final correctCode = int.tryParse(problem.answer) ?? 1;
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
              child: elementaryVisualWithScratch(
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: TriangleTouchPanel(
                      enabled: !_answered && !_submitting,
                      selectedCode: int.tryParse(_answer),
                      correctCode: correctCode,
                      answered: _answered,
                      onSelected: (code) {
                        if (_answered || _submitting) return;
                        setState(() => _answer = '$code');
                        unawaited(_submitAnswer(autoAdvanceOnCorrect: true));
                      },
                    ),
                  ),
                ),
              ),
            ),
            // 다음 문제: AppBar로 이동
          ],
        ),
      );
    }

    // 분수 색칠 시각 문제: 별도 제출 흐름 (파란 정답확인 버튼만, 자동제출 없음)
    if (problem.hasFractionShading) {
      final vis = problem.fractionShading!;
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
              child: elementaryVisualWithScratch(
                Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: FractionShadingWidget(
                              numerator: vis.numerator,
                              denominator: vis.denominator,
                              style: vis.visualStyle,
                              enabled: !_answered,
                              onShadedChanged: (count) {
                                if (!_answered && !_submitting) {
                                  setState(() => _visualShaded = count);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!_answered)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Center(
                          child: AnswerConfirmButton(
                            onPressed: _submitVisualAnswer,
                            enabled: true,
                            label: '정답 확인',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // 다음 문제: AppBar로 이동
          ],
        ),
      );
    }

    // 백분율 100칸 그리드 (E-PCT 계열 시각 문제)
    if (_activeLevelId.startsWith('E-PCT-') &&
        problem.question.contains('100칸')) {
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
              child: elementaryVisualWithScratch(
                Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: PercentGridWidget(
                              targetPercent: int.tryParse(problem.answer) ?? 50,
                              enabled: !_answered,
                              onShadedChanged: (count) {
                                if (!_answered && !_submitting) {
                                  setState(() => _percentShaded = count);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!_answered)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Center(
                          child: AnswerConfirmButton(
                            onPressed: _submitPercentAnswer,
                            enabled: true,
                            label: '정답 확인',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // 다음 문제: AppBar로 이동
          ],
        ),
      );
    }

    // === 식 만들기 + 변수 대입 시각화 (E-EX) ===
    // 주의: 표준 핸드폰에서 슬라이딩 최소화 + 정답 입력 방해 금지
    // 개념 도입용 핵심 레벨만 제한적으로 시각 위젯 사용
    final needsHeavyVisual =
        _activeLevelId == 'E-EX-02' || _activeLevelId == 'E-EX-07';

    if (needsHeavyVisual) {
      // E-EX-02: 변수 대입 화살표 (가장 중요 개념)
      // E-EX-07: 연산 우선순위 시각 지원 (추후 위젯 확장 예정)
      if (_activeLevelId == 'E-EX-02') {
        return _wrapPracticeArea(
          context,
          l10n,
          problem,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) ...[
                header,
                SizedBox(height: quizSpacing(context, 4)),
              ],
              // 슬라이딩 최소화를 위해 가능한 한 Intrinsic + 제한된 높이 사용
              Flexible(
                fit: FlexFit.loose,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: VariableSubstitutionWidget(
                    expressionTemplate: '지불금액 = 공책가격 × 개수 + 연필가격 × 개수',
                    variableValues: const {
                      '공책가격': '1000',
                      '연필가격': '500',
                      '개수': '3',
                    },
                    variableLabels: const {
                      '공책가격': '공책가격',
                      '연필가격': '연필가격',
                      '개수': '개수',
                    },
                    enabled: !_answered,
                    isGuidedMode: true,
                    showCalculationStep: true,
                    onSubstitutionComplete: (result) {
                      setState(() => _substitutionResult = result);
                    },
                  ),
                ),
              ),
              if (!_answered)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  child: Center(
                    child: AnswerConfirmButton(
                      onPressed: _submitSubstitutionAnswer,
                      enabled: true,
                      label: '정답 확인',
                    ),
                  ),
                ),
              // 다음 문제: AppBar로 이동
            ],
          ),
        );
      }

      // E-EX-07 등 다른 시각 레벨은 나중에 컴팩트 위젯으로 확장 예정
    }

    // 크기 비교 특수 UI (사용자 요청: 큰/작은 수 터치 → 부등호 자동 표시)
    if (problem.question.contains('터치하세요') && problem.question.contains('□')) {
      final parts = problem.question.split('□');
      if (parts.length >= 2) {
        final left = parts[0].trim().split('\n').last.trim();
        final right = parts[1].trim().split('\n').first.trim();
        final isAskingLarger = problem.question.contains('큰 수');

        return _wrapPracticeArea(
          context,
          l10n,
          problem,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isAskingLarger ? '다음 중 큰 수를 터치하세요' : '다음 중 작은 수를 터치하세요',
                style: TextStyle(
                  fontSize: scaledFont(context, 18),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildComparisonButton(
                    left,
                    problem,
                    isAskingLarger
                        ? left == problem.answer
                        : left != problem.answer,
                  ),
                  const SizedBox(width: 16),
                  BoxAwareMathText(
                    text: '□',
                    style: TextStyle(
                      fontSize: scaledFont(context, 24),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  _buildComparisonButton(
                    right,
                    problem,
                    isAskingLarger
                        ? right == problem.answer
                        : right != problem.answer,
                  ),
                ],
              ),
            ],
          ),
        );
      }
    }

    // 대부분의 E-EX 레벨은 일반 numeric / choice로 깔끔하게 처리 (슬라이딩 최소화)

    // === 절차적 시각 (받아올림/내림) - 매우 제한적으로만 사용 ===
    // 표준 폰에서 슬라이딩 최소화 + 정답 입력 방해 금지
    if ((_activeLevelId.startsWith('E-ADD-2') ||
            _activeLevelId.startsWith('E-SUB-2')) &&
        (problem.question.contains('받아') || problem.question.contains('전략'))) {
      return _wrapPracticeArea(
        context,
        l10n,
        problem,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) ...[
              header,
              SizedBox(height: quizSpacing(context, 4)),
            ],
            // 컴팩트하게 상단에만 배치
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: CarryingVisualizer(
                a: 1234, // 실제 generator에서 동적으로 넘기도록 개선 필요 (임시)
                b: 567,
                isAddition: _activeLevelId.startsWith('E-ADD'),
                enabled: !_answered,
                compact: true,
              ),
            ),
            Expanded(
              child: QuizRightChalkboardPanel(
                key: ValueKey(
                  'right-$_index-mc${_hidesAnswerInputTabs(problem)}-g${graphChild != null}',
                ),
                problemIndex: _index,
                inkSessionKey: _inkSessionKey,
                scratchPadKey: _scratchKey,
                value: _answer,
                onChanged: _onAnswerChanged,
                extraSymbols: _answerExtraSymbols(problem, level),
                showVariableKeys: showVariableKeys,
                visibleKeypadKeys: _visibleKeypadKeys(problem, level),
                variableKeysAtTop: variableKeysAtTop,
                inkSideSymbols: _inkSideSymbols(level, problem),
                blackboardPages: problem.blackboardPages,
                graphChild: graphChild,
                initialTabIndex: initialTabForRight,
                hideAnswerInputTabs: _hidesAnswerInputTabs(problem),
                graphIsDiagram: diagramOnRight,
                elementaryOperationMode: elementaryOperationMode,
                levelId: _activeLevelId,
                onTabChanged: _handleRightTabChange,
                showRemainderHint: remainderMode,
                sequentialRemainder: remainderMode,
                remainderInput: remainderMode ? _remainderInput : null,
                onRemainderChanged: remainderMode ? _onRemainderChanged : null,
                showInterceptHint: false,
                sequentialIntercept: interceptMode,
                interceptInput: interceptMode ? _interceptInput : null,
                onInterceptChanged: interceptMode ? _onInterceptChanged : null,
                interceptSingleAskX: singleIntercept
                    ? problem.functionExtras!.askXIntercept
                    : null,
                sequentialLinearEquation: linearEqMode,
                linearEquationInput: linearEqMode ? _linearEquationInput : null,
                onLinearEquationChanged: linearEqMode
                    ? _onLinearEquationChanged
                    : null,
                sequentialXYPair: xyPairMode,
                xyPairInput: xyPairMode ? _xyPairInput : null,
                onXYPairChanged: xyPairMode ? _onXYPairChanged : null,
                bottomActions: bottomActions,
                inkBottomActions: inkBottomActions,
              ),
            ),
          ],
        ),
      );
    }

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
              key: ValueKey(
                'right-$_index-mc${_hidesAnswerInputTabs(problem)}-g${graphChild != null}',
              ),
              problemIndex: _index,
              inkSessionKey: _inkSessionKey,
              scratchPadKey: _scratchKey,
              value: _answer,
              onChanged: _onAnswerChanged,
              extraSymbols: _answerExtraSymbols(problem, level),
              showVariableKeys: showVariableKeys,
              visibleKeypadKeys: _visibleKeypadKeys(problem, level),
              variableKeysAtTop: variableKeysAtTop,
              inkSideSymbols: _inkSideSymbols(level, problem),
              blackboardPages: problem.blackboardPages,
              graphChild: graphChild,
              initialTabIndex: initialTabForRight,
              hideAnswerInputTabs: _hidesAnswerInputTabs(problem),
              graphIsDiagram: diagramOnRight,
              elementaryOperationMode: elementaryOperationMode,
              levelId: _activeLevelId,
              onTabChanged: _handleRightTabChange,
              showRemainderHint: remainderMode,
              sequentialRemainder: remainderMode,
              remainderInput: remainderMode ? _remainderInput : null,
              onRemainderChanged: remainderMode ? _onRemainderChanged : null,
              showInterceptHint: false,
              sequentialIntercept: interceptMode,
              interceptInput: interceptMode ? _interceptInput : null,
              onInterceptChanged: interceptMode ? _onInterceptChanged : null,
              interceptSingleAskX: singleIntercept
                  ? problem.functionExtras!.askXIntercept
                  : null,
              sequentialLinearEquation: linearEqMode,
              linearEquationInput: linearEqMode ? _linearEquationInput : null,
              onLinearEquationChanged: linearEqMode
                  ? _onLinearEquationChanged
                  : null,
              sequentialA1d: a1dMode,
              sequenceA1dInput: a1dMode ? _sequenceA1dInput : null,
              onSequenceA1dChanged: a1dMode ? _onSequenceA1dChanged : null,
              onSequenceA1dConfirm: a1dMode ? _onSequenceA1dConfirm : null,
              sequentialSynthetic: syntheticMode,
              syntheticInput: syntheticMode ? _syntheticInput : null,
              onSyntheticChanged: syntheticMode ? _onSyntheticChanged : null,
              sequentialSumEven: sumEvenMode,
              sequenceSumEvenInput: sumEvenMode ? _sequenceSumEvenInput : null,
              onSequenceSumEvenChanged: sumEvenMode
                  ? _onSequenceSumEvenChanged
                  : null,
              expectedSumEven: sumEvenMode ? _expectedSumEven(problem) : null,
              sequentialXYPair: xyPairMode,
              xyPairInput: xyPairMode ? _xyPairInput : null,
              onXYPairChanged: xyPairMode ? _onXYPairChanged : null,
              bottomActions: bottomActions,
              inkBottomActions: inkBottomActions,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftQuestion(MathProblem problem, SkillLevelDefinition level, {bool visualInTabs = false}) {
    if (visualInTabs &&
        problem.functionExtras?.kind != FunctionQuizKind.slopeRank) {
      return _buildProblemSection(
        problem: problem, level: level, compact: true, visualInTabs: true,
      );
    }
    if (isVisualInequalityRegionProblem(problem.practiceTypeId)) {
      return InequalityRegionChoicePanel(
        question: problem.question,
        enabled: !_answered && !_submitting,
        selected: int.tryParse(_answer),
        answered: _answered,
        correctIndex: int.tryParse(problem.answer) ?? 4,
        onSelected: _onMultipleChoiceSelected,
      );
    }
    if (problem.isFunctionQuiz) {
      // 주관식 + 그래프: 문제 아래 (키패드가 오른쪽을 씀)
      if (_functionGraphPrefersLeft(problem)) {
        return _buildFunctionSubjectiveWithGraphBelow(problem, level);
      }
      final kind = problem.functionExtras?.kind;
      if (kind == FunctionQuizKind.linearFromTwoPoints) {
        // 객관식: 그래프는 오른쪽 정답란 그래프 탭, 왼쪽은 문제+보기
        return _buildProblemSection(
          problem: problem,
          level: level,
          compact: true,
        );
      }
      if (kind == FunctionQuizKind.linearIdentify) {
        return _buildProblemSection(problem: problem, level: level);
      }
      if (kind == FunctionQuizKind.quadraticIdentify ||
          kind == FunctionQuizKind.quadraticAFromPoint) {
        // 식 구분 / 점→a: 왼쪽은 문제+보기, 점은 오른쪽 그래프 탭
        return _buildProblemSection(
          problem: problem,
          level: level,
          compact: true,
        );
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
          showEquations: widget.isDiagnosticMode,
          onSelected: _onMultipleChoiceSelected,
        );
      }
      // 이차 a비교·그래프 선택: 객관식 → 그래프는 오른쪽 탭 (일차 두 점·기울기 순위와 동일)
      // 주관식으로 쓰이면 문제 아래
      if (kind == FunctionQuizKind.quadraticACompare ||
          kind == FunctionQuizKind.quadraticGraphChoice) {
        if (_functionGraphPrefersLeft(problem)) {
          return FunctionGraphQuestionPanel(
            question: _buildProblemSection(
              problem: problem,
              level: level,
              compact: true,
            ),
            graph: _buildFunctionGrid(problem),
          );
        }
        return _buildProblemSection(
          problem: problem,
          level: level,
          compact: true,
        );
      }
      if (kind == FunctionQuizKind.interceptFromEquation) {
        return _buildProblemSection(problem: problem, level: level);
      }
      // 주관식 기울기·절편 그래프: 문제 아래 (객관식은 오른쪽 탭)
      if (kind == FunctionQuizKind.slopeFromIntercepts ||
          kind == FunctionQuizKind.lineInterceptSingle ||
          kind == FunctionQuizKind.slopeFromGraph ||
          kind == FunctionQuizKind.slopeProportional ||
          kind == FunctionQuizKind.linearFromIntercepts ||
          kind == FunctionQuizKind.twoLineQuadArea ||
          kind == FunctionQuizKind.twoLineTriArea ||
          kind == FunctionQuizKind.interceptTriangleArea ||
          kind == FunctionQuizKind.areaToIntercept) {
        if (_functionGraphPrefersLeft(problem)) {
          return _buildFunctionSubjectiveWithGraphBelow(problem, level);
        }
        return _buildProblemSection(
          problem: problem,
          level: level,
          compact: true,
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
    final reviewingPlot =
        _plotPointReviewing &&
        problem.functionExtras?.kind == FunctionQuizKind.plotPoint;
    final reviewingRegion =
        _regionReviewing &&
        problem.functionExtras?.kind == FunctionQuizKind.planeRegion;
    // 해설스킬 모드 + 점찍기/영역 정답 리뷰 예외
    final showExplanation = _shouldShowExplanation(
      reviewingPlot: reviewingPlot,
      reviewingRegion: reviewingRegion,
    );

    final hintText = _solutionHintText(problem);

    // 별 소모 메시지는 이제 문제 완료 후 결과 화면에서 표시 (사용자 요청).
    // 시작 시 시각적 차감(헤더 star count)은 유지되지만, 설명 배너는 결과 후로 이동.
    final gapDiagram = _permutationGapDiagram(problem);
    final bottomActions = _buildRightBottomActions(
      l10n,
      problem,
      hintText: hintText,
    );
    final inkBottomActions = _buildRightBottomActions(
      l10n,
      problem,
      hintText: hintText,
      forInkBar: true,
    );

    // 고등 태블릿은 함수·도형 그래프와 풀이 탭의 내용이 길어 오른쪽 공간을
    // 조금 더 확보한다. 휴대폰·중등은 기존 1:1 비율을 유지해 문제 폭을
    // 지나치게 줄이지 않는다.
    final highSchoolTabletLayout =
        level.gradeBand == GradeBand.high &&
        deviceLayoutOf(context) == DeviceLayout.tablet;
    final leftPaneFlex = highSchoolTabletLayout ? 2 : 1;
    final rightPaneFlex = highSchoolTabletLayout ? 3 : 1;

    final leftReference = _leftReferenceVisual(problem, level);
    final geometryKind = problem.geometryExtras?.kind;
    final referenceLabel = problem.isFunctionQuiz ||
            geometryKind?.name.endsWith('Graph') == true ||
            geometryKind == GeometryDiagramKind.calcCurve
        ? '그래프'
        : (geometryKind == null ? '자료' : '도형');
    final mainContent = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: leftPaneFlex,
          child: QuizLeftPane(
            header: _buildProgressHeader(l10n),
            question: _buildLeftQuestion(problem, level, visualInTabs: leftReference != null),
            reference: leftReference,
            referenceLabel: referenceLabel,
            questionSession: (_activeLevelId, _index, problem.question),
            showCorrectCircle: _showProblemCorrectCircle(level, problem),
            hintButton: null,
            hintPopup: _showSolutionHintPopup && hintText != null
                ? SolutionHintPopup(
                    key: ValueKey('math-solution-$_index'),
                    text: hintText,
                    diagram: gapDiagram,
                    onDismiss: () =>
                        setState(() => _showSolutionHintPopup = false),
                  )
                : null,
            submitButton: null,
            footer: null,
          ),
        ),
        SizedBox(width: quizPaneGap(context)),
        Expanded(
          flex: rightPaneFlex,
          child: showExplanation
              ? Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: bottomActions == null
                              ? 0
                              : scaledSpacing(context, 68),
                        ),
                        child: _buildDiagnosticExplanation(problem),
                      ),
                    ),
                    if (bottomActions != null)
                      Positioned(right: 0, bottom: 0, child: bottomActions),
                  ],
                )
              : _buildRightChalkboardPanel(
                  context,
                  l10n,
                  level,
                  problem,
                  bottomActions,
                  inkBottomActions,
                  visualInTabs: leftReference != null,
                ),
        ),
      ],
    );

    // 연산 풀이 칠판 글자 배율 (50%~150%) — 헤더 타이머 옆 버튼으로 조절
    final quizFontScale = ref.watch(mathQuizFontScaleProvider);
    final mq = MediaQuery.of(context);
    final baseScaler = mq.textScaler;
    return MediaQuery(
      data: mq.copyWith(
        textScaler: TextScaler.linear(baseScaler.scale(1.0) * quizFontScale),
      ),
      child: mainContent,
    );
  }

  /// 해설 패널 표시 여부 (해설스킬 모드 반영).
  bool _shouldShowExplanation({
    required bool reviewingPlot,
    required bool reviewingRegion,
  }) {
    if (!_answered) return false;
    if (widget.isDiagnosticMode) return true;
    if (_explanationMode == ExplanationDisplayMode.skipAll) return false;
    // 점·영역 정답 리뷰 중에는 해설 대신 그리드 피드백 우선
    if ((reviewingPlot || reviewingRegion) && _isCorrect) return false;
    if (_explanationMode == ExplanationDisplayMode.wrongOnly && _isCorrect) {
      return false;
    }
    return true;
  }

  String _diagnosticCorrectAnswerText(MathProblem problem) {
    final count = _multipleChoiceCount(problem);
    final index = int.tryParse(problem.answer.trim());
    if (count != null && index != null && index >= 1 && index <= count) {
      final options = _multipleChoiceOptions(problem, count);
      if (index <= options.length) {
        return '${QuizChoicePanel.circledIndex(index)} ${options[index - 1]}';
      }
    }
    return problem.answer;
  }

  Widget _buildDiagnosticExplanation(MathProblem problem) {
    final explanation = _buildExplanationContent(problem);
    if (!widget.isDiagnosticMode || !_answered) return explanation;
    final correct = _isCorrect;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('diagnostic-answer-feedback'),
          margin: EdgeInsets.fromLTRB(
            scaledSpacing(context, 8),
            scaledSpacing(context, 6),
            scaledSpacing(context, 8),
            scaledSpacing(context, 6),
          ),
          padding: EdgeInsets.all(scaledSpacing(context, 12)),
          decoration: BoxDecoration(
            color: correct ? const Color(0xFF1D5438) : const Color(0xFF653631),
            border: Border.all(
              color: correct
                  ? const Color(0xFF82D59B)
                  : const Color(0xFFFF9B91),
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
                      ? const Color(0xFFBDF3CA)
                      : const Color(0xFFFFC4BE),
                  fontWeight: FontWeight.w900,
                  fontSize: scaledFont(context, 16),
                ),
              ),
              if (!correct) ...[
                SizedBox(height: scaledSpacing(context, 6)),
                BoxAwareMathText(
                  text: '정답: ${_diagnosticCorrectAnswerText(problem)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: scaledFont(context, 15),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(child: explanation),
      ],
    );
  }

  Widget _buildExplanationContent(MathProblem problem) {
    final extras = problem.functionExtras;
    // 해설에도 이차 포물선 참고 그래프 (퀴즈 중 오른 탭과 동일 데이터)
    final showFunctionGraph = extras != null && extras.parabolas.isNotEmpty;
    final preferDual = _preferDualPaneExplanation;
    final panel = _ExplanationPanel(
      levelId: _activeLevelId,
      explanation: problem.explanation,
      question: problem.question,
      preferDualPane: preferDual,
    );
    Widget wrapHelp(Widget child) {
      if (!PropositionRelatedLevels.showsChips(_activeLevelId)) return child;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              scaledSpacing(context, 8),
              scaledSpacing(context, 4),
              scaledSpacing(context, 8),
              0,
            ),
            child: TheoryRelatedLevelChips(
              propLevelId: _activeLevelId,
              compact: true,
            ),
          ),
          Expanded(child: child),
        ],
      );
    }

    if (problem.popupFigureRef != null) {
      return wrapHelp(
        _ExplanationTabs(
          key: ValueKey('explain-popup-${problem.question}'),
          graphLabel: '도형',
          graph: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Image.asset(
              PopupFigureButton.assetPathOf(problem.popupFigureRef!),
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          keyPoints: _ExplanationPanel(
            levelId: _activeLevelId,
            explanation: problem.explanation,
            question: problem.question,
            preferDualPane: preferDual,
            forcePane: _ExplanationForcePane.keyPoints,
          ),
          detail: _ExplanationPanel(
            levelId: _activeLevelId,
            explanation: problem.explanation,
            question: problem.question,
            preferDualPane: preferDual,
            forcePane: _ExplanationForcePane.detail,
          ),
        ),
      );
    }

    if (!showFunctionGraph) return wrapHelp(panel);

    // 그래프가 있는 해설: [그래프 | 요점 | 풀이] 탭 (정답입력 탭과 같은 전환 방식)
    return wrapHelp(
      _ExplanationTabs(
        key: ValueKey('explain-graph-${problem.question}'),
        graph: _buildFunctionGrid(problem),
        keyPoints: _ExplanationPanel(
          levelId: _activeLevelId,
          explanation: problem.explanation,
          question: problem.question,
          preferDualPane: preferDual,
          forcePane: _ExplanationForcePane.keyPoints,
        ),
        detail: _ExplanationPanel(
          levelId: _activeLevelId,
          explanation: problem.explanation,
          question: problem.question,
          preferDualPane: preferDual,
          forcePane: _ExplanationForcePane.detail,
        ),
      ),
    );
  }

  bool get _preferDualPaneExplanation =>
      _activeLevelId.startsWith('M-FN-') ||
      _activeLevelId.startsWith('M-EQ-') ||
      _activeLevelId.startsWith('M-INEQ-') ||
      _activeLevelId.startsWith('M-QUAD-') ||
      _activeLevelId.startsWith('M-PR-') ||
      _activeLevelId.startsWith('M-ST-') ||
      _activeLevelId.startsWith('M-INT-') ||
      _activeLevelId.startsWith('M-ABS-') ||
      _activeLevelId.startsWith('M-ADD-') ||
      _activeLevelId.startsWith('M-SUB-') ||
      _activeLevelId.startsWith('M-MUL-') ||
      _activeLevelId.startsWith('M-DIV-') ||
      _activeLevelId.startsWith('M-EXP-') ||
      _activeLevelId.startsWith('M-DIVM-') ||
      _activeLevelId.startsWith('M-GEO-') ||
      _activeLevelId.startsWith('M-IRR-') ||
      _activeLevelId.startsWith('H-EQ-') ||
      _activeLevelId.startsWith('H-PROP-') ||
      _activeLevelId.startsWith('H-SET-') ||
      _activeLevelId.startsWith('H-FN-') ||
      _activeLevelId.startsWith('H-GEO-') || // 고등 도형: 요약(공식·순서)/상세
      _activeLevelId.startsWith('SEQ-') ||
      _activeLevelId.startsWith('SIG-') ||
      _activeLevelId.startsWith('H-MAT-') ||
      _activeLevelId.startsWith('H-CPX-') ||
      _activeLevelId.startsWith('H-LIM-') ||
      _activeLevelId.startsWith('H-CONT-') ||
      _activeLevelId.startsWith('H-DER-') ||
      _activeLevelId.startsWith('H-INT-') ||
      _activeLevelId.startsWith('H-PR-') ||
      _activeLevelId.startsWith('H-PE-') ||
      _activeLevelId.startsWith('H-CB-') ||
      (_activeLevelId.startsWith('M-POLY-') &&
          (int.tryParse(_activeLevelId.split('-').last) ?? 0) >= 12);

  Widget _buildFunctionGrid(MathProblem problem) {
    final extras = problem.functionExtras!;
    final reviewingPlot =
        _plotPointReviewing && extras.kind == FunctionQuizKind.plotPoint;
    final reviewingRegion =
        _regionReviewing && extras.kind == FunctionQuizKind.planeRegion;
    // 오답 시에도 정답 좌표/영역을 시각적으로 보여주기 (자동 진행 제거 후에도 피드백 유지)
    final isPlotWrong =
        (reviewingPlot ||
        (extras.kind == FunctionQuizKind.plotPoint &&
            _answered &&
            !_isCorrect));
    final isRegionWrong =
        (reviewingRegion ||
        (extras.kind == FunctionQuizKind.planeRegion &&
            _answered &&
            !_isCorrect));
    final expectedPoint = isPlotWrong
        ? (gridPointFromAnswer(problem.answer) ?? extras.targetPoint)
        : null;
    final expectedRegion = isRegionWrong
        ? (planeRegionFromAnswer(problem.answer) ?? extras.region)
        : null;
    final twoPointGraph = extras.kind == FunctionQuizKind.linearFromTwoPoints;
    final hideSlopeLine = twoPointGraph;
    final mode = switch (extras.kind) {
      FunctionQuizKind.planeRegion => CoordinateGridMode.regionSelect,
      FunctionQuizKind.plotPoint => CoordinateGridMode.plotPoint,
      FunctionQuizKind.slopeProportional ||
      FunctionQuizKind.slopeRank ||
      FunctionQuizKind.slopeFromGraph ||
      FunctionQuizKind.slopeFromIntercepts ||
      FunctionQuizKind.linearFromIntercepts ||
      FunctionQuizKind.lineInterceptSingle ||
      FunctionQuizKind.linearFromTwoPoints ||
      FunctionQuizKind.twoLineQuadArea ||
      FunctionQuizKind.twoLineTriArea ||
      FunctionQuizKind.lineIntersection ||
      FunctionQuizKind.interceptTriangleArea ||
      FunctionQuizKind.areaToIntercept ||
      FunctionQuizKind.quadraticACompare ||
      FunctionQuizKind.quadraticGraphChoice => CoordinateGridMode.slopeGraph,
      FunctionQuizKind.linearIdentify ||
      FunctionQuizKind.interceptFromEquation ||
      FunctionQuizKind.quadraticIdentify ||
      FunctionQuizKind.quadraticAFromPoint => CoordinateGridMode.slopeGraph,
    };
    final hintPoints = [
      if (extras.graphPoint1 != null) extras.graphPoint1!,
      if (extras.graphPoint2 != null) extras.graphPoint2!,
      if (extras.graphPoint1 == null && extras.hintPoint1 != null)
        extras.hintPoint1!,
      if (extras.graphPoint2 == null && extras.hintPoint2 != null)
        extras.hintPoint2!,
    ];

    final baseMax = extras.kind == FunctionQuizKind.plotPoint
        ? kFunctionPlotGridMax
        : kFunctionGridMax;
    // 포물선 꼭짓점·절편이 기본 격자 밖이면 자동 확장 (예: x²+5x-6)
    final gridMax = extras.parabolas.isEmpty
        ? baseMax
        : functionGridExtentFor(
            parabolas: extras.parabolas,
            points: [
              ...hintPoints,
              ...extras.latticePoints,
              if (extras.targetPoint != null) extras.targetPoint!,
            ],
            fallback: baseMax,
          );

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
      yIntercept: !twoPointGraph && extras.graphLines.isEmpty
          ? extras.yIntercept
          : null,
      graphLines: extras.graphLines,
      parabolas: extras.parabolas,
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
    // If the current input is already correct (live), no need to show confirm button:
    // auto logic (on change / step listener / tryAuto) will process and advance immediately.
    if (problem.hasIntermediateHelper) {
      final cs = _intermediateControllers;
      if (cs != null &&
          validateIntermediateAnswers(
            steps: problem.intermediateSteps,
            controllers: cs,
          )) {
        return false;
      }
    } else if (_answersEqual(problem, _effectiveAnswer.trim())) {
      return false;
    }
    return true;
  }

  Widget? _buildRightBottomActions(
    AppLocalizations l10n,
    MathProblem problem, {
    required String? hintText,
    bool forInkBar = false,
  }) {
    final children = <Widget>[
      if (hintText != null && !_answered)
        SolutionHintButton(
          horong: parseHorongHint(hintText) != null,
          onPressed: () {
            // 사용자 요청: 힌트 버튼은 연습장 정답확인 옆에.
            // IRR 개념/초반 문제의 teaching hint (problem.hint) 를 우선 표시.
            // _showSolutionHintPopup 를 true 로 하면 문제 영역에 SolutionHintPopup 이 hintText 로 렌더됨.
            // (일반 formula helper 는 sequence 용, IRR 에서는 sigma 오해 피함)
            setState(() => _showSolutionHintPopup = true);
          },
        ),
      if (_showsPracticeSubmitArea(problem))
        AnswerConfirmButton(
          onPressed: () => _submitAnswer(autoAdvanceOnCorrect: true),
          enabled: true,
          compact: forInkBar,
          label: l10n.checkAnswer,
        ),
      // 다음 문제는 AppBar(헤더)로 이동. 해설 패널 하단 공간 확보.
    ];
    if (children.isEmpty) return null;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: scaledSpacing(context, 6)),
          children[i],
        ],
      ],
    );
    if (forInkBar) return row;
    return Padding(
      padding: EdgeInsets.all(scaledSpacing(context, 8)),
      child: row,
    );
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
    if (_activeLevelId == 'M-GEO-15') return false;
    if (problem.geometryExtras?.kind ==
        GeometryDiagramKind.numberLineInternalDivision) {
      return false;
    }
    // MC·OX는 선택 즉시 제출 (정답 auto-advance, 오답 피드백). confirm 불필요.
    // OX에서 정답을 고르면 _showsPracticeSubmitArea가 confirm을 숨기므로, 탭 제출이 아니면 다음으로 못 넘어간다.
    if (_multipleChoiceCount(problem) != null) return false;
    if (problem.isOxQuiz) return false;
    final kind = problem.functionExtras?.kind;
    if (kind == FunctionQuizKind.slopeRank) return false;
    if (kind == null) return true;
    return kind == FunctionQuizKind.slopeFromGraph ||
        kind == FunctionQuizKind.slopeProportional ||
        kind == FunctionQuizKind.slopeFromIntercepts ||
        kind == FunctionQuizKind.linearFromIntercepts ||
        kind == FunctionQuizKind.twoLineQuadArea ||
        kind == FunctionQuizKind.twoLineTriArea ||
        kind == FunctionQuizKind.interceptTriangleArea ||
        kind == FunctionQuizKind.areaToIntercept ||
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
    return const ['↵', '√'];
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
        SizedBox(width: scaledSpacing(context, 6)),
        // 시간 표시 왼쪽: 글자 크기 50%~150% (버튼 자체는 배율 고정)
        MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: const _MathQuizFontScaleControls(),
        ),
        SizedBox(width: scaledSpacing(context, 8)),
        if (!widget.isDiagnosticMode || _isDiagnosticSpeedItem) ...[
          Icon(
            Icons.timer_outlined,
            color: Colors.white54,
            size: scaled(context, 16),
          ),
          SizedBox(width: scaledSpacing(context, 4)),
          if (widget.isDiagnosticMode && _isDiagnosticSpeedItem)
            SizedBox(
              width: 72,
              child: LinearProgressIndicator(
                value: () {
                  final limitMs = (_currentLevel?.cGradeThreshold ?? 15) * 1000;
                  if (limitMs <= 0) return 0.0;
                  final left = 1 - (_stopwatch.elapsedMilliseconds / limitMs);
                  return left.clamp(0.0, 1.0);
                }(),
                minHeight: 8,
                backgroundColor: Colors.white24,
                color: const Color(0xFFFBBF24),
              ),
            )
          else
            Text(
              '${_elapsedDisplay}s',
              style: TextStyle(
                color: Colors.white,
                fontSize: scaledFont(context, 13),
              ),
            ),
        ],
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

    if (_showingTheory) {
      return Scaffold(
        backgroundColor: Colors.black87,
        body: SafeArea(
          child: Padding(
            padding: quizFramePadding(context),
            child: ChalkboardFrame(
              child: QuizChalkboardShell(child: _buildTheoryContent()),
            ),
          ),
        ),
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

    // 하늘 별: 잔액이 부족하면 레슨 진입 차단
    final stars = ref.watch(gamificationRepositoryProvider).blueStars;
    if (stars < StarEconomy.lessonAttemptCost &&
        !widget.isWrongPoolMode &&
        !widget.isRetryMode &&
        !widget.isDiagnosticMode) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlueStarDepletedPanel(),
        ),
      );
    }

    if (_currentLevel == null) {
      return Scaffold(body: Center(child: Text(l10n.levelNotFound)));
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

    return PopScope(
      canPop: !widget.isDiagnosticMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.isDiagnosticMode) {
          unawaited(_confirmLeaveDiagnostic());
        }
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(
              widget.isDiagnosticMode
                  ? '${widget.diagnosticTitle ?? (_isDiagnosticSpeedItem ? '계산 속도' : '이해')}  ${_index + 1}/${_problems.length}'
                  : widget.isWrongPoolMode
                  ? l10n.mathWrongPoolTitle
                  : level.titleForLocale(
                      Localizations.localeOf(context).languageCode,
                    ),
            ),
            leading: StarBurstButton(
              scale: ButtonScale.small,
              onPressed: widget.isDiagnosticMode
                  ? _confirmLeaveDiagnostic
                  : () => context.pop(),
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.close, size: 18),
            ),
            actions: [
              if (widget.isDiagnosticMode &&
                  !_isDiagnosticSpeedItem &&
                  !_answered)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: TextButton(
                    onPressed: _skipDiagnosticUnknown,
                    child: const Text(
                      '모르겠어요',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (!widget.isDiagnosticMode)
                // 별 개수: 헤더에 다음문제 버튼이 들어가므로 살짝 축소
                Transform.scale(
                  scale: 0.9,
                  alignment: Alignment.centerRight,
                  child: const WalletStarAppBarAction(focus: StarKind.blue),
                ),
              // 채점 후에만: 다음 문제(초록) — '해설·오답만' 버튼 왼쪽
              if (_answered)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: StarBurstButton(
                    scale: ButtonScale.small,
                    onPressed: _nextProblem,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    borderRadius: 10,
                    backgroundColor: const Color(0xFF2E7D32),
                    borderColor: const Color(0xFF81C784),
                    child: Text(
                      (_index + 1 >= _problems.length)
                          ? l10n.viewResults
                          : l10n.nextProblem,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: scaledFont(context, 12),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (!widget.isDiagnosticMode)
                Tooltip(
                  message: _explanationMode.tooltip,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: StarBurstButton(
                      scale: ButtonScale.small,
                      onPressed: () {
                        setState(() {
                          _explanationMode = _explanationMode.next;
                        });
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_explanationMode.tooltip),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      borderRadius: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      borderColor: Colors.white54,
                      child: Text(
                        _explanationMode.buttonLabel,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: scaledFont(context, 12),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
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
                  !widget.isWrongPoolMode &&
                  !widget.isDiagnosticMode)
                CountdownOverlay(onFinished: _onCountdownFinished),
              if (_centerWarningMessage != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 32),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.amberAccent.withValues(alpha: 0.85),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Text(
                            _centerWarningMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.amber.shade100,
                              fontSize: scaledFont(context, 16),
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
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

/// 연산 풀이 칠판 — 글자 크기 50%~150% (±10% 단계)
class _MathQuizFontScaleControls extends ConsumerWidget {
  const _MathQuizFontScaleControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(mathQuizFontScaleProvider);
    final canDecrease = scale > kMathQuizFontScaleMin + 0.001;
    final canIncrease = scale < kMathQuizFontScaleMax - 0.001;
    const iconSize = 15.0;
    const btnConstraints = BoxConstraints(minWidth: 26, minHeight: 26);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '글자 작게 (50%)',
            onPressed: canDecrease
                ? () => ref.read(mathQuizFontScaleProvider.notifier).decrease()
                : null,
            icon: Icon(
              Icons.remove,
              size: iconSize,
              color: canDecrease ? Colors.amberAccent : Colors.white24,
            ),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Text(
              '${(scale * 100).round()}%',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: '글자 크게 (150%)',
            onPressed: canIncrease
                ? () => ref.read(mathQuizFontScaleProvider.notifier).increase()
                : null,
            icon: Icon(
              Icons.add,
              size: iconSize,
              color: canIncrease ? Colors.amberAccent : Colors.white24,
            ),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// 그래프 해설 탭에서 요점/풀이만 따로 보여줄 때
enum _ExplanationForcePane { none, keyPoints, detail }

/// 해설 요점 · 풀이 탭 전환 (정답입력의 필기/키패드/연습장과 같은 탭바).
/// [graph]가 있으면 그래프 탭을 앞에 붙인다.
class _ExplanationTabs extends StatefulWidget {
  const _ExplanationTabs({
    super.key,
    this.graph,
    this.graphLabel = '그래프',
    this.header,
    required this.keyPoints,
    required this.detail,
  });

  final Widget? graph;
  final String graphLabel;
  final Widget? header;
  final Widget keyPoints;
  final Widget detail;

  @override
  State<_ExplanationTabs> createState() => _ExplanationTabsState();
}

class _ExplanationTabsState extends State<_ExplanationTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  late final bool _hasGraph;

  @override
  void initState() {
    super.initState();
    _hasGraph = widget.graph != null;
    _tab = TabController(length: _hasGraph ? 3 : 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <Tab>[
      if (_hasGraph)
        practiceModeTab(
          context,
          icon: Icons.show_chart_outlined,
          label: widget.graphLabel,
        ),
      practiceModeTab(context, icon: Icons.lightbulb_outline, label: '요점'),
      practiceModeTab(context, icon: Icons.menu_book_outlined, label: '풀이'),
    ];
    final views = <Widget>[
      if (_hasGraph)
        Padding(
          padding: EdgeInsets.all(scaledSpacing(context, 4)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.2),
              child: widget.graph,
            ),
          ),
        ),
      widget.keyPoints,
      widget.detail,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.header != null) widget.header!,
        practiceModeTabBar(
          context: context,
          controller: _tab,
          isScrollable: _hasGraph,
          tabs: tabs,
        ),
        SizedBox(height: quizSpacing(context, 4)),
        Expanded(
          child: AnimatedBuilder(
            animation: _tab,
            builder: (context, _) => IndexedStack(
              index: _tab.index.clamp(0, views.length - 1),
              sizing: StackFit.expand,
              children: views,
            ),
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
    this.preferDualPane = false,
    this.forcePane = _ExplanationForcePane.none,
  });

  final String levelId;
  final String explanation;
  final String question;

  /// 이차함수 등: 요점/풀이 탭으로 나눠 표시
  final bool preferDualPane;

  /// 그래프 탭 모드에서 요점/풀이만 단독 표시
  final _ExplanationForcePane forcePane;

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
    final absIneqDiagram = levelUsesAbsInequalityDiagram(levelId)
        ? parseAbsInequalityDiagram(question)
        : null;

    final dual =
        DualPaneText.tryParse(explanation) ??
        (preferDualPane || forcePane != _ExplanationForcePane.none
            ? DualPaneText.coerce(explanation)
            : null);

    final pad = EdgeInsets.all(scaledSpacing(context, 10));

    // 탭 전용: 요점 / 풀이 단독
    if (forcePane == _ExplanationForcePane.keyPoints && dual != null) {
      return Padding(
        padding: pad,
        child: _DualPaneColumn(
          title: '요점',
          body: dual.left,
          titleColor: const Color(0xFFFFF59D),
          bodyColor: const Color(0xFFFFF9C4),
          showTitle: false,
        ),
      );
    }
    if (forcePane == _ExplanationForcePane.detail && dual != null) {
      // 풀이 탭 단독 표시: 요약에만 있던 공식을 앞에 붙여 안내
      return Padding(
        padding: pad,
        child: _DualPaneColumn(
          title: '풀이',
          body: _detailBodyWithFormula(dual),
          titleColor: const Color(0xFFB3E5FC),
          bodyColor: Colors.white,
          showTitle: false,
        ),
      );
    }
    if (forcePane == _ExplanationForcePane.detail) {
      return _scrollableExplanationBody(context, pad, explanation);
    }
    if (forcePane == _ExplanationForcePane.keyPoints) {
      // dual 없을 때 첫 1~2문장을 요점으로
      final lines = explanation
          .split(RegExp(r'[\n。.]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .take(2)
          .join('\n');
      return Padding(
        padding: pad,
        child: _DualPaneColumn(
          title: '요점',
          body: lines.isEmpty ? explanation : lines,
          titleColor: const Color(0xFFFFF59D),
          bodyColor: const Color(0xFFFFF9C4),
          showTitle: false,
        ),
      );
    }

    if (dual != null &&
        (preferDualPane || DualPaneText.tryParse(explanation) != null)) {
      final hasDiagrams = absIneqDiagram != null || gapData != null;
      return _ExplanationTabs(
        key: ValueKey('explain-dual-$explanation'),
        header: hasDiagrams
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (absIneqDiagram != null)
                    AbsInequalityDiagramPanel(data: absIneqDiagram),
                  if (gapData != null) PermutationGapDiagram(data: gapData),
                ],
              )
            : null,
        keyPoints: Padding(
          padding: pad,
          child: _DualPaneColumn(
            title: '요점',
            body: dual.left,
            titleColor: const Color(0xFFFFF59D),
            bodyColor: const Color(0xFFFFF9C4),
            showTitle: false,
          ),
        ),
        detail: Padding(
          padding: pad,
          child: _DualPaneColumn(
            title: '풀이',
            body: dual.right,
            titleColor: const Color(0xFFB3E5FC),
            bodyColor: Colors.white,
            showTitle: false,
          ),
        ),
      );
    }

    if (gapData != null ||
        absIneqDiagram != null ||
        explanation.contains('\n')) {
      return TheoryScrollMoreHint(
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (absIneqDiagram != null)
              AbsInequalityDiagramPanel(data: absIneqDiagram),
            if (gapData != null) PermutationGapDiagram(data: gapData),
            _buildExplanationText(context, explanation),
          ],
        ),
      );
    }

    return TheoryScrollMoreHint(
      padding: pad,
      child: Center(child: _buildExplanationText(context, explanation)),
    );
  }

  Widget _scrollableExplanationBody(
    BuildContext context,
    EdgeInsets pad,
    String text,
  ) {
    return TheoryScrollMoreHint(
      padding: pad,
      child: _buildExplanationText(context, text),
    );
  }

  Widget _buildExplanationText(BuildContext context, String text) {
    final explanationStyle = TextStyle(
      color: Colors.white,
      fontSize: scaledFont(context, 16.5),
      height: 1.5,
      fontWeight: FontWeight.w600,
    );
    return BoxAwareMathText(text: text, style: explanationStyle);
  }

  /// 상세 탭 단독: [적용공식]이 없으면 요약에서 가져와 붙임.
  static String _detailBodyWithFormula(DualPaneText dual) {
    final right = dual.right.trim().isNotEmpty
        ? dual.right.trim()
        : dual.left.trim();
    if (right.contains('[적용공식]') ||
        right.contains('【적용공식】') ||
        right.contains('【공식】')) {
      return right;
    }
    final formula = _extractFormulaFromSummary(dual.left);
    if (formula == null || formula.isEmpty) return right;
    if (right.startsWith('【상세 해설】')) {
      final i = right.indexOf('\n');
      if (i > 0) {
        return '${right.substring(0, i)}\n[적용공식]\n$formula\n${right.substring(i)}';
      }
    }
    return '【상세 해설】 단계적으로 해결하기\n'
        '[적용공식]\n$formula\n\n$right';
  }

  static String? _extractFormulaFromSummary(String summary) {
    final t = summary.trim();
    if (t.isEmpty) return null;
    for (final marker in ['[적용공식]', '【적용공식】', '【공식】']) {
      final i = t.indexOf(marker);
      if (i < 0) continue;
      var rest = t.substring(i + marker.length).trimLeft();
      final next = RegExp(r'\n(?:【[^】]+】|\[[^\]]+\])').firstMatch(rest);
      if (next != null) rest = rest.substring(0, next.start).trim();
      if (rest.isNotEmpty) return rest;
    }
    final lines = t
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(6)
        .toList();
    final out = <String>[];
    for (final line in lines) {
      if ((line.startsWith('【') || line.startsWith('[')) && out.isNotEmpty) {
        break;
      }
      if (line.startsWith('【') || line.startsWith('[')) continue;
      if (line.contains('=') ||
          line.contains('→') ||
          line.contains('D') ||
          line.contains('sin') ||
          line.contains('²') ||
          line.contains('√')) {
        out.add(line);
      } else if (out.isNotEmpty) {
        break;
      }
      if (out.length >= 4) break;
    }
    return out.isEmpty ? null : out.join('\n');
  }
}

/// 해설·개념정리 공통: 스크롤 가능한 제목+본문 한 칸
class _DualPaneColumn extends StatelessWidget {
  const _DualPaneColumn({
    required this.title,
    required this.body,
    required this.titleColor,
    required this.bodyColor,
    this.showTitle = true,
  });

  final String title;
  final String body;
  final Color titleColor;
  final Color bodyColor;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final titleStyle = TextStyle(
      color: titleColor,
      fontSize: scaledFont(context, 16),
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
    );
    final bodyStyle = TextStyle(
      color: bodyColor,
      fontSize: scaledFont(context, 16.5),
      height: 1.5,
      fontWeight: FontWeight.w600,
    );
    final pane = TheoryScrollMoreHint(
      padding: EdgeInsets.all(scaledSpacing(context, 8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle) ...[
            Text(title, style: titleStyle),
            SizedBox(height: scaledSpacing(context, 6)),
          ],
          ...body.split('\n').map((line) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: BoxAwareMathText(
                text: line.isEmpty ? ' ' : line,
                style: bodyStyle,
              ),
            );
          }),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final fill =
            constraints.hasBoundedHeight &&
            constraints.maxHeight < double.infinity;
        return Container(
          width: fill ? constraints.maxWidth : null,
          height: fill ? constraints.maxHeight : null,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: pane,
        );
      },
    );
  }
}
