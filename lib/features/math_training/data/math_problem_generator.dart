import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/advanced_function_units.dart';
import 'package:morpheusmath/features/math_training/data/advanced_academy_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/addition_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_text_polish.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/division_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_foundation_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/constant_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/correspondence_practice.dart';
import 'package:morpheusmath/features/math_training/domain/identity_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/composite_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/inverse_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/review_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_practice.dart';
import 'package:morpheusmath/features/math_training/domain/integral_practice.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/one_to_one_practice.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_concept_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_abs_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_question_repository.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/derivative_bank.dart';
import 'package:morpheusmath/features/math_training/data/integral_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_normal_estimation_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart';
import 'package:morpheusmath/features/math_training/data/multiplication_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/subtraction_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/mixed_number_choice.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

// dual_pane used in high complex MC explanations

int levelIdSeed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

/// H-GEO-22 문항에서 A·B 좌표를 추출해 수직선 그래프 탭용 geometryExtras를 붙인다.
MathProblem enrichNumberLineDistanceProblem(MathProblem problem) {
  if (problem.geometryExtras?.kind == GeometryDiagramKind.numberLineDistance) {
    return problem;
  }
  final coords = parseNumberLineDistanceCoords(
    problem.question,
    problem.explanation,
  );
  if (coords == null) return problem;
  final (a, b) = coords;
  return MathProblem(
    question: problem.question,
    answer: problem.answer,
    explanation: problem.explanation,
    hint: problem.hint ?? '수직선에서 두 점 사이 거리 = |좌표 차이|',
    intermediateSteps: problem.intermediateSteps,
    symbols: problem.symbols,
    horizontalLayout: problem.horizontalLayout,
    answerPrefix: problem.answerPrefix,
    functionExtras: problem.functionExtras,
    geometryExtras: GeometryDiagramExtras(
      kind: GeometryDiagramKind.numberLineDistance,
      labels: ['$a', '$b'],
      role: GeometryDiagramRole.scaffold,
    ),
    animalCounter: problem.animalCounter,
    fractionShading: problem.fractionShading,
    isOxQuiz: problem.isOxQuiz,
    blackboardPages: problem.blackboardPages,
    multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
  );
}

/// 문항/해설 텍스트에서 수직선 좌표 (A, B) 파싱.
(int, int)? parseNumberLineDistanceCoords(String question, String explanation) {
  final sources = [question, explanation];
  final patterns = <RegExp>[
    RegExp(
      r'A의\s*좌표(?:는|가)\s*(-?\d+).*?B의\s*좌표(?:는|가)\s*(-?\d+)',
      dotAll: true,
    ),
    RegExp(r'좌표\s*(-?\d+)인\s*점\s*A.*?좌표\s*(-?\d+)인\s*점\s*B', dotAll: true),
    RegExp(r'A\((-?\d+)\)\s*,\s*B\((-?\d+)\)'),
    RegExp(r'점\s*A\((-?\d+)\).*?점\s*B\((-?\d+)\)', dotAll: true),
    RegExp(r'A\((-?\d+)\).*?B\((-?\d+)\)', dotAll: true),
  ];
  for (final text in sources) {
    for (final re in patterns) {
      final m = re.firstMatch(text);
      if (m != null) {
        final a = int.tryParse(m.group(1)!);
        final b = int.tryParse(m.group(2)!);
        if (a != null && b != null) return (a, b);
      }
    }
  }
  return null;
}

class MathProblemGenerator {
  MathProblemGenerator({
    AdditionProblemGenerator? addition,
    SubtractionProblemGenerator? subtraction,
    MultiplicationProblemGenerator? multiplication,
    DivisionProblemGenerator? division,
    MiddleDivisorProblemGenerator? middleDivisor,
    MiddleIntegerGenerator? middleInteger,
    MiddleEquationGenerator? middleEquation,
    MiddleGeometryProblemGenerator? middleGeometry,
    MiddleStatisticsProblemGenerator? middleStatistics,
    MiddleProbabilityProblemGenerator? middleProbability,
    ElementaryGeometryProblemGenerator? elementaryGeometry,
    ElementaryCurriculumGapGenerator? elementaryCurriculumGap,
    ElementaryFoundationProblemGenerator? elementaryFoundation,
    MiddleQuestionRepository? middleQuestions,
    FunctionProblemGenerator? functionProblems,
    HighFunctionProblemGenerator? highFunction,
    ArithmeticSequenceProblemGenerator? sequenceProblems,
    HighProbabilityProblemGenerator? highProbability,
    HighCountingProblemGenerator? highCounting,
    HighGeometryProblemGenerator? highGeometry,
    HighSetPropositionGenerator? highSetProposition,
    HighCalculusProblemGenerator? highCalculus,
    HighPolynomialProblemGenerator? highPolynomial,
    HighDistributionProblemGenerator? highDistribution,
    HighNormalEstimationProblemGenerator? highNormalEstimation,
  }) : _addition = addition ?? AdditionProblemGenerator(),
       _subtraction = subtraction ?? SubtractionProblemGenerator(),
       _multiplication = multiplication ?? MultiplicationProblemGenerator(),
       _division = division ?? DivisionProblemGenerator(),
       _middleDivisor = middleDivisor ?? MiddleDivisorProblemGenerator(),
       _middleInteger = middleInteger ?? MiddleIntegerGenerator(),
       _middleEquation = middleEquation ?? MiddleEquationGenerator(),
       _middleGeometry = middleGeometry ?? MiddleGeometryProblemGenerator(),
       _middleStatistics =
           middleStatistics ?? MiddleStatisticsProblemGenerator(),
       _middleProbability =
           middleProbability ?? MiddleProbabilityProblemGenerator(),
       _elementaryGeometry =
           elementaryGeometry ?? ElementaryGeometryProblemGenerator(),
       _elementaryCurriculumGap =
           elementaryCurriculumGap ?? ElementaryCurriculumGapGenerator(),
       _elementaryFoundation =
           elementaryFoundation ?? ElementaryFoundationProblemGenerator(),
       _middleQuestions = middleQuestions ?? MiddleQuestionRepository(),
       _functionProblems = functionProblems ?? FunctionProblemGenerator(),
       _highFunction = highFunction ?? HighFunctionProblemGenerator(),
       _sequenceProblems =
           sequenceProblems ?? ArithmeticSequenceProblemGenerator(),
       _highProbability = highProbability ?? HighProbabilityProblemGenerator(),
       _highCounting = highCounting ?? HighCountingProblemGenerator(),
       _highGeometry = highGeometry ?? HighGeometryProblemGenerator(),
       _highSetProposition =
           highSetProposition ?? HighSetPropositionGenerator(),
       _highCalculus = highCalculus ?? HighCalculusProblemGenerator(),
       _highPolynomial = highPolynomial ?? HighPolynomialProblemGenerator(),
       _highDistribution =
           highDistribution ?? HighDistributionProblemGenerator(),
       _highNormalEstimation =
           highNormalEstimation ?? HighNormalEstimationProblemGenerator();

  final AdditionProblemGenerator _addition;
  final SubtractionProblemGenerator _subtraction;
  final MultiplicationProblemGenerator _multiplication;
  final DivisionProblemGenerator _division;
  final MiddleDivisorProblemGenerator _middleDivisor;
  final MiddleIntegerGenerator _middleInteger;
  final MiddleEquationGenerator _middleEquation;
  final MiddleGeometryProblemGenerator _middleGeometry;
  final MiddleStatisticsProblemGenerator _middleStatistics;
  final MiddleProbabilityProblemGenerator _middleProbability;
  final ElementaryGeometryProblemGenerator _elementaryGeometry;
  final ElementaryGeometryConceptProblemGenerator _elementaryGeometryConcept =
      ElementaryGeometryConceptProblemGenerator();
  final ElementaryCurriculumGapGenerator _elementaryCurriculumGap;
  final ElementaryFoundationProblemGenerator _elementaryFoundation;
  final MiddleQuestionRepository _middleQuestions;
  final FunctionProblemGenerator _functionProblems;
  final HighFunctionProblemGenerator _highFunction;
  final ArithmeticSequenceProblemGenerator _sequenceProblems;
  final HighProbabilityProblemGenerator _highProbability;
  final HighCountingProblemGenerator _highCounting;
  final HighGeometryProblemGenerator _highGeometry;
  final HighSetPropositionGenerator _highSetProposition;
  final HighCalculusProblemGenerator _highCalculus;
  final HighPolynomialProblemGenerator _highPolynomial;
  final HighDistributionProblemGenerator _highDistribution;
  final HighNormalEstimationProblemGenerator _highNormalEstimation;
  final AdvancedAcademyProblemGenerator _advancedAcademy =
      AdvancedAcademyProblemGenerator();
  final PracticalExamProblemGenerator _practicalExam =
      PracticalExamProblemGenerator();
  final Random _choiceRandom = Random();

  List<MathProblem> generate(String levelId, int count, {String? typeId}) {
    if (levelId == FunctionDefinitionPractice.levelId ||
        levelId == OneToOnePractice.levelId ||
        levelId == CorrespondencePractice.levelId ||
        levelId == ConstantFunctionPractice.levelId ||
        levelId == IdentityFunctionPractice.levelId ||
        levelId == CompositeFunctionPractice.levelId ||
        levelId == InverseFunctionPractice.levelId ||
        levelId == ReviewFunctionPractice.levelId ||
        DerivativePractice.handlesLevel(levelId) ||
        IntegralPractice.handlesLevel(levelId) ||
        AdvancedFunctionUnits.has(levelId)) {
      return _generateRaw(levelId, count, typeId: typeId);
    }
    final generated = _withMixedAnswerChoices(
      levelId,
      _generateRaw(levelId, count, typeId: typeId),
    );
    var shuffled = _shuffleMultipleChoiceAnswers(generated);
    // 전역 MC 셔플이 H-EQ-05 균형 배치를 깨므로, 해당 단원만 다시 고르게 맞춘다.
    // (주기 패턴 금지 · 번호 개수 차 ≤1 · 3연속 금지)
    if (levelId == 'H-EQ-05') {
      shuffled = _balanceHighEqMcAnswers(shuffled, _choiceRandom);
    }
    // 적절한 문항에 표준 해설(적용공식·이 문제 풀이) 적용.
    // 초등 수와 연산(사칙·분수 곱나눗셈·어림·혼합)은 생성기 1~3줄 풀이를 그대로 씀
    final explained =
        _keepsPlainElementaryExplanation(levelId) ||
            _isElementaryGeometryConceptLevel(levelId)
        ? shuffled
        : HighGeometryExplanation.applyWhereAppropriate(shuffled);
    // 초등: 조사(을/를·이/가·은/는·와/과·으로/로)를 앞말 받침에 맞춤
    if (!isElementaryLevelId(levelId)) return explained;
    return explained.map(polishElementaryText).toList();
  }

  /// 초등: 대분수 답(예: 2 1/3)은 키패드로 칠 수 없어 5지선다로 바꾼다.
  /// 대분수가 아닌 답은 그대로 키패드로 입력한다.
  List<MathProblem> _withMixedAnswerChoices(
    String levelId,
    List<MathProblem> problems,
  ) {
    if (!isElementaryLevelId(levelId)) return problems;
    return [
      for (final p in problems) MixedNumberChoice.convert(p, _choiceRandom),
    ];
  }

  static bool _keepsPlainElementaryExplanation(String levelId) {
    if (levelId.startsWith('add_') ||
        levelId.startsWith('sub_') ||
        levelId.startsWith('mul_') ||
        levelId.startsWith('div_') ||
        levelId.startsWith('E-FM-') ||
        levelId.startsWith('E-FD-') ||
        levelId.startsWith('E-ADD-') ||
        levelId.startsWith('E-SUB-') ||
        levelId.startsWith('E-MUL-') ||
        levelId.startsWith('E-DIV-') ||
        levelId.startsWith('E-NUM-') ||
        levelId.startsWith('E-DM-') ||
        levelId.startsWith('E-DD-') ||
        levelId.startsWith('E-RND-') ||
        levelId.startsWith('E-MIX-')) {
      return true;
    }
    return false;
  }

  static bool _isElementaryGeometryConceptLevel(String levelId) {
    final number = int.tryParse(levelId.split('-').last) ?? 0;
    return (levelId.startsWith('E-GEO-') && number >= 11) ||
        levelId.startsWith('E-SYM-') ||
        levelId.startsWith('E-SHP-') ||
        levelId.startsWith('E-CMP-') ||
        levelId == 'E-CIR-11' ||
        levelId == 'E-QUAD-13' ||
        levelId == 'E-QUAD-14' ||
        levelId == 'E-QUAD-15' ||
        (levelId.startsWith('E-SOL-') && number >= 13);
  }

  List<MathProblem> _generateRaw(String levelId, int count, {String? typeId}) {
    if (levelId.startsWith('ADV-')) {
      return _advancedAcademy.generate(levelId, count);
    }
    if (levelId.startsWith('PE-')) {
      return _practicalExam.generate(levelId, count);
    }
    if (levelId.startsWith('add_')) {
      return _addition.generate(levelId, count);
    }
    if (levelId.startsWith('sub_')) {
      return _subtraction.generate(levelId, count);
    }
    if (levelId.startsWith('mul_')) {
      return _multiplication.generate(levelId, count);
    }
    if (levelId.startsWith('div_')) {
      return _division.generate(levelId, count);
    }
    if (_elementaryGeometryConcept.handlesForMiddleGeometry(levelId)) {
      return _elementaryGeometryConcept.generate(levelId, count);
    }
    if (levelId.startsWith('E-QUAD-') ||
        levelId.startsWith('E-TRM-') ||
        levelId.startsWith('E-CIR-') ||
        levelId.startsWith('E-SOL-')) {
      return _elementaryGeometry.generate(levelId, count);
    }
    if (levelId.startsWith('E-GEO-')) {
      return _middleGeometry.generate(levelId, count);
    }
    if (levelId.startsWith('E-RND-') ||
        levelId.startsWith('E-MIX-') ||
        levelId.startsWith('E-TIME-') ||
        levelId.startsWith('E-UNIT-') ||
        levelId.startsWith('E-ANG-') ||
        levelId.startsWith('E-DATA-')) {
      return _elementaryCurriculumGap.generate(levelId, count);
    }
    if (levelId.startsWith('E-')) {
      return _elementaryFoundation.generate(levelId, count);
    }
    if (levelId.startsWith('M-FN-')) {
      return _functionProblems.generate(levelId, count, typeId: typeId);
    }
    if (levelId.startsWith('H-FN-')) {
      // 모르는 H-FN ID를 중등 공용 생성기로 조용히 넘기지 않는다.
      return _highFunction.generate(levelId, count, typeId: typeId);
    }
    if (levelId.startsWith('SEQ-') || levelId.startsWith('SIG-')) {
      return _sequenceProblems.generate(levelId, count);
    }
    if (DerivativePractice.handlesLevel(levelId)) {
      return DerivativeBank.round(
        levelId: levelId,
        count: count,
        typeId: typeId,
        random: _choiceRandom,
      );
    }
    if (IntegralPractice.handlesLevel(levelId)) {
      return IntegralBank.round(
        levelId: levelId,
        count: count,
        typeId: typeId,
        random: _choiceRandom,
      );
    }
    if (levelId.startsWith('H-LIM-') ||
        levelId.startsWith('H-CONT-') ||
        levelId.startsWith('H-DER-') ||
        levelId.startsWith('H-INT-')) {
      return _highCalculus.generate(levelId, count);
    }
    if (levelId.startsWith('M-') || levelId.startsWith('H-')) {
      // H- levels that don't have dedicated early if (like H-FN before) or JSON (H-MAT) go here.
      // _generateMiddle handles H-CPX, H-SET, H-EQ, some H-GEO etc.
      return _generateMiddle(levelId, count, typeId: typeId);
    }
    return [];
  }

  Future<List<MathProblem>> generateAsync(
    String levelId,
    int count, {
    String? typeId,
  }) async {
    if (typeId != null && levelId.startsWith('M-FN-')) {
      return generate(levelId, count, typeId: typeId);
    }
    if (levelId.startsWith('M-FN-')) {
      final n = int.tryParse(levelId.substring(5));
      if (n != null &&
          ((n >= 3 && n <= 11) ||
              n == 35 ||
              n == 39 ||
              n == 40 ||
              n == 41 ||
              n == 42)) {
        return generate(levelId, count, typeId: typeId);
      }
    }
    // 중등 일차방정식은 반복 정적 JSON보다 유형별 생성기를 우선한다.
    // JSON 파일은 이전 문항 보관·fallback 용도로 남겨 둔다.
    if (levelId.startsWith('M-EQ-')) {
      final n = int.tryParse(levelId.substring('M-EQ-'.length));
      if (n != null && n >= 1 && n <= 18) {
        return generate(levelId, count, typeId: typeId);
      }
    }
    // 중등 부등식은 반복 정적 JSON보다 유형별 생성기를 우선한다.
    // JSON 파일은 이전 문항 보관·fallback 용도로 남겨 둔다.
    if (levelId.startsWith('M-INEQ-')) {
      final n = int.tryParse(levelId.substring('M-INEQ-'.length));
      if (n != null && n >= 1 && n <= 19) {
        return generate(levelId, count, typeId: typeId);
      }
    }
    // 중등 이차방정식은 반복 정적 JSON보다 유형별 생성기를 우선한다.
    if (levelId.startsWith('M-QUAD-')) {
      final n = int.tryParse(levelId.substring('M-QUAD-'.length));
      if (n != null && n >= 1 && n <= 26) {
        return generate(levelId, count, typeId: typeId);
      }
    }
    // H-POLY: 고1 수학(상) 재구성 후 parametric 전용 (구 JSON 뱅크 무시)
    if (levelId.startsWith('H-POLY-')) {
      return generate(levelId, count);
    }
    // 중등 확률·경우의 수: 생성기 우선 (고난도 JSON 대체)
    if (levelId.startsWith('M-PR-')) {
      return generate(levelId, count);
    }
    if (levelId.startsWith('M-IRR-')) {
      final n = int.tryParse(levelId.substring(6));
      if (n != null && n >= 1 && n <= 14) {
        return generate(levelId, count);
      }
    }
    // 고등 합·곱의 법칙 H-PR-01~05: 생성기 우선 (비대칭 경로 JSON 대체)
    if (levelId.startsWith('H-PR-')) {
      final n = int.tryParse(levelId.substring('H-PR-'.length));
      if (n != null && n >= 1 && n <= 11) {
        return generate(levelId, count);
      }
    }
    // 고등 조합 Lv5(중복조합): 구 JSON 뱅크는 "조건 있는 조합"이라 제목과 달라
    // 생성기(중복조합 ₙHᵣ)를 우선한다. JSON 파일은 보관용으로 남긴다.
    // H-PE-07·H-PE-08·H-CPX-07은 JSON 뱅크가 의도적으로 비어 있어 아래 일반 경로의
    // fallback(generate)로 생성기가 문항을 공급하지만, 뱅크가 다시 채워져도
    // 생성기가 우선하도록 명시한다.
    if (levelId == 'H-CB-05' ||
        levelId == 'H-PE-07' ||
        levelId == 'H-PE-08' ||
        levelId == 'H-CPX-07') {
      return generate(levelId, count);
    }
    if (levelId.startsWith('H-PD-')) {
      return generate(levelId, count);
    }
    if (levelId.startsWith('H-ND-') || levelId.startsWith('H-EST-')) {
      return generate(levelId, count);
    }
    // 고등 미적분 연속: 생성기 전용
    if (levelId.startsWith('H-CONT-')) {
      return generate(levelId, count);
    }
    // 고등 유리·무리 함수: 생성기 전용
    if (levelId.startsWith('H-FN-')) {
      return generate(levelId, count, typeId: typeId);
    }
    // 고등 도형 생성기 전용
    // 01~05 호도법·호·삼각법칙, 06~21 삼각함수 그래프,
    // 22~27 수직선·좌표, 28~52 좌표·원, 53~66 삼각·일반각,
    // 67~74 덧셈정리·접선
    if (levelId.startsWith('H-GEO-')) {
      final n = int.tryParse(levelId.substring(6));
      if (n != null &&
          ((n >= 1 && n <= 5) ||
              (n >= 6 && n <= 21) ||
              (n >= 22 && n <= 27) ||
              (n >= 28 && n <= 74))) {
        return generate(levelId, count);
      }
    }
    // 공수2 집합·명제
    if (levelId.startsWith('H-SET-') || levelId.startsWith('H-PROP-')) {
      return generate(levelId, count);
    }
    if (levelId.startsWith('M-') || levelId.startsWith('H-')) {
      final pool = await _middleQuestions.loadProblems(levelId);
      if (pool.isNotEmpty) {
        var sampled = _middleQuestions.sampleFromPool(pool, count);
        // H-GEO-22: 수직선 거리 — 오른쪽 그래프 탭용 도형 데이터 부착
        if (levelId == 'H-GEO-22') {
          sampled = sampled.map(enrichNumberLineDistanceProblem).toList();
          // 이해용 수직선: 초반 5문항만 도형 표시
          sampled = HighGeometryProblemGenerator.applyScaffoldDiagramPolicy(
            sampled,
          );
        }
        return HighGeometryExplanation.applyWhereAppropriate(
          _shuffleMultipleChoiceAnswers(sampled),
        );
      }
    }
    return generate(levelId, count, typeId: typeId);
  }

  List<MathProblem> _generateMiddle(
    String levelId,
    int count, {
    String? typeId,
  }) {
    if (levelId.startsWith('M-EQ-') ||
        levelId.startsWith('M-INEQ-') ||
        levelId.startsWith('M-QUAD-')) {
      final generated = _middleEquation.generate(levelId, count);
      if (generated.isNotEmpty) return generated;
    }
    if (levelId.startsWith('M-GEO-') || levelId.startsWith('E-GEO-')) {
      return _middleGeometry.generate(levelId, count);
    }
    if (levelId.startsWith('M-ST-')) {
      return _middleStatistics.generate(levelId, count);
    }
    if (levelId.startsWith('M-PR-')) {
      final gen = _middleProbability.generate(levelId, count);
      if (gen.isNotEmpty) return gen;
    }
    if (_elementaryGeometryConcept.handlesForMiddleGeometry(levelId)) {
      return _elementaryGeometryConcept.generate(levelId, count);
    }
    if (levelId.startsWith('E-QUAD-') ||
        levelId.startsWith('E-TRM-') ||
        levelId.startsWith('E-CIR-') ||
        levelId.startsWith('E-SOL-')) {
      return _elementaryGeometry.generate(levelId, count);
    }
    if (levelId.startsWith('M-INT-')) {
      return _generateMiddleIntegerExpression(levelId, count);
    }
    if (levelId.startsWith('M-ABS-')) {
      return _generateMiddleAbsoluteValue(levelId, count, typeId: typeId);
    }
    if (levelId.startsWith('M-ADD-') ||
        levelId.startsWith('M-SUB-') ||
        levelId.startsWith('M-MUL-') ||
        levelId.startsWith('M-DIV-')) {
      return _middleInteger.generate(levelId, count);
    }
    if (levelId.startsWith('M-IRR-')) {
      return _generateBasicIrrational(levelId, count);
    }
    // 새로 추가된 수와 식 영역 (빠른 트리 완성용 기본 생성)
    if (levelId.startsWith('M-DIVM-') ||
        levelId.startsWith('M-GCD-') ||
        levelId.startsWith('M-LCM-')) {
      return _middleDivisor.generate(levelId, count);
    }
    if (levelId.startsWith('M-SET-')) {
      return _generateMiddleSet(levelId, count);
    }
    if (levelId.startsWith('M-EXP-')) {
      return _generateMiddleExponentLaws(levelId, count);
    }
    if (levelId.startsWith('H-POLY-')) {
      return _highPolynomial.generate(levelId, count);
    }
    // M-MONO / M-POLY: parametric (bank 삭제 후 사용).
    // 기존 bank(M-MONO-*.json, M-POLY-*.json) 는 50개 MC지만 repetitive + 짧은 expl + 유니코드 혼재.
    // 사용자 요청 "m-mono-01보다 현재 위젯 명칭(예: '문자의 곱셈', '단항식의 계수·차수' 등 levels/widget title)으로 직관적 명칭 사용" 반영.
    // middle_number_levels.dart 의 titleKo 기반으로 메서드/주석 명명.
    // while-unique + seed + rich Korean expl + MC (문자 입력 피함) + horizontal.
    // bank 파일들은 이 parametric 활성화를 위해 삭제 예정 (기존 내용 변경 알림: assets/questions/middle/M-MONO-01~08.json 및 POLY 삭제).
    if (levelId.startsWith('M-MONO-') || levelId.startsWith('M-POLY-')) {
      return _middleInteger.generate(levelId, count);
    }
    if (levelId.startsWith('E-PCT-')) {
      return _generateBasicPercent(count);
    }
    if (levelId.startsWith('H-CPX-')) {
      return _generateHighComplex(levelId, count);
    }
    if (levelId.startsWith('H-MAT-')) {
      // JSON DB 는 generateAsync 경로. 동기 generate 는 parametric fallback.
      return _generateHighMatrix(levelId, count);
    }
    // 공수2 집합·명제 (응용 유형 포함 HighSetPropositionGenerator)
    if (levelId.startsWith('H-SET-') || levelId.startsWith('H-PROP-')) {
      return _highSetProposition.generate(levelId, count, typeId: typeId);
    }
    if (levelId.startsWith('E-EQ-')) {
      return _generateElementaryBoxEquation(count);
    }
    if (levelId.startsWith('H-EQ-')) {
      return _generateHighEquation(levelId, count, typeId: typeId);
    }
    if (levelId.startsWith('H-PE-') || levelId.startsWith('H-CB-')) {
      return _highProbability.generate(levelId, count);
    }
    if (levelId.startsWith('H-PD-')) {
      return _highDistribution.generate(levelId, count);
    }
    if (levelId.startsWith('H-ND-') || levelId.startsWith('H-EST-')) {
      return _highNormalEstimation.generate(levelId, count);
    }
    if (levelId.startsWith('H-PR-')) {
      return _generateHighProbability(levelId, count);
    }
    if (levelId.startsWith('H-GEO-')) {
      final n = int.tryParse(levelId.substring(6));
      // 01~05 호도법·호·삼각법칙, 06~21 삼각함수 그래프,
      // 22~27 수직선·좌표, 28~52 좌표·원, 53~66 삼각·일반각,
      // 67~74 덧셈정리·접선 등
      if (n != null &&
          ((n >= 1 && n <= 5) ||
              (n >= 6 && n <= 21) ||
              (n >= 22 && n <= 27) ||
              (n >= 28 && n <= 52) ||
              (n >= 53 && n <= 74))) {
        return _highGeometry.generate(levelId, count);
      }
    }
    return [];
  }

  List<MathProblem> _generateMiddleSet(String levelId, int count) {
    // M-SET-01~05: 의미/표현, 원소/부분집합, 합교차, 벤다이어그램, 명제
    final suffix = levelId.substring('M-SET-'.length);
    final n = int.tryParse(suffix) ?? 1;
    final baseSeed = levelId.hashCode;
    return List.generate(count, (i) {
      final rng = Random(baseSeed + i * 41);
      final aSize = 2 + rng.nextInt(4);
      final bSize = 2 + rng.nextInt(3);
      final inter = rng.nextInt(2); // |A ∩ B|
      switch (n) {
        case 1: // 의미와 표현
          return MathProblem(
            question: '집합 A = {1,2,...,$aSize} 의 원소의 개수 |A| 는?',
            answer: '$aSize',
            explanation: '원소 나열의 개수. 중복 없고 순서 무관. |A| = $aSize',
            horizontalLayout: true,
          );
        case 2: // 원소와 부분집합
          return MathProblem(
            question: 'n=$aSize 인 집합의 부분집합의 총 개수는? (공집합 포함)',
            answer: '${1 << aSize}',
            explanation: '부분집합 수 = 2ⁿ = ${1 << aSize}. (공집합 ∅ 과 전체집합 포함)',
            horizontalLayout: true,
          );
        case 3: // 연산 합·교·차
          final union = aSize + bSize - inter;
          return MathProblem(
            question: '|A|=$aSize, |B|=$bSize, |A∩B|=$inter 일 때 |A∪B| 는?',
            answer: '$union',
            explanation: '포함-배제: |A∪B| = |A| + |B| - |A∩B| = $union',
            horizontalLayout: true,
          );
        case 4: // 벤 다이어그램
          return MathProblem(
            question: 'A와 B의 교집합이 공집합일 때 (|A∩B|=0), |A∪B| = |A| + |B| 인 이유는?',
            answer: '0',
            explanation: '벤 다이어그램에서 겹치는 영역이 없으면 합집합 크기는 단순 합.',
            horizontalLayout: true,
          );
        default: // 5 집합과 명제
          return MathProblem(
            question: '모든 원소가 A에 속한다(x∈A)는 명제의 부정은?',
            answer: 'x∉A',
            explanation: '부정: 존재하는 x가 A에 속하지 않는다. (∃x, x∉A)',
            horizontalLayout: true,
          );
      }
    });
  }

  // 중등 정수로 표현하기 (M-INT-01) — 수와 연산 맨 앞 · 주관식
  List<MathProblem> _generateMiddleIntegerExpression(
    String levelId,
    int count,
  ) {
    final seed = levelId.hashCode;
    // 테마: 해발/해저, 이익/손해, 앞/뒤, 위/아래, 온도 등
    return List.generate(count, (i) {
      final r = Random(seed + i * 101 + 17);
      final style = i % 8;
      switch (style) {
        case 0:
          {
            // 해저 → 음수
            final d = 10 + r.nextInt(90); // 10~99 m
            return MathProblem(
              question:
                  '해수면을 0 m 로 할 때,\n'
                  '해저 ${d} m 인 지점을 정수로 나타내면?',
              answer: '-$d',
              explanation: DualPaneText.encode(
                '정답 −$d\n해저 → 아래 → 음수',
                '해수면을 0으로 두면 해저는 0보다 아래입니다. 아래 방향은 음수이므로 해저 ${d} m 는 −$d 입니다.',
              ),
              horizontalLayout: true,
              hint: '해저는 해수면보다 아래이므로 음수입니다. (− 기호)',
              symbols: const ['-'],
            );
          }
        case 1:
          {
            // 해발 → 양수
            final d = 20 + r.nextInt(180);
            return MathProblem(
              question:
                  '해수면을 0 m 로 할 때,\n'
                  '해발 ${d} m 인 지점을 정수로 나타내면?',
              answer: '$d',
              explanation: DualPaneText.encode(
                '정답 $d\n해발 → 위 → 양수',
                '해수면을 0으로 두면 해발은 0보다 위입니다. 위 방향은 양수이므로 해발 ${d} m 는 +$d (또는 $d) 입니다.',
              ),
              horizontalLayout: true,
              hint: '해발은 해수면보다 위이므로 양수입니다.',
              symbols: const ['-'],
            );
          }
        case 2:
          {
            // 손해 → 음수
            final won = (1 + r.nextInt(20)) * 1000; // 1000~20000
            return MathProblem(
              question:
                  '손익이 없을 때를 0 으로 할 때,\n'
                  '${won}원 손해인 경우를 정수로 나타내면?',
              answer: '-$won',
              explanation: DualPaneText.encode(
                '정답 −$won\n손해 → 음수',
                '손익이 없을 때를 0으로 두면 손해는 0보다 줄어든 쪽입니다. 반대 방향이므로 ${won}원 손해는 −$won 입니다.',
              ),
              horizontalLayout: true,
              hint: '손해는 음수로 나타냅니다.',
              symbols: const ['-'],
            );
          }
        case 3:
          {
            // 이익 → 양수
            final won = (2 + r.nextInt(15)) * 1000;
            return MathProblem(
              question:
                  '손익이 없을 때를 0 으로 할 때,\n'
                  '${won}원 이익인 경우를 정수로 나타내면?',
              answer: '$won',
              explanation: DualPaneText.encode(
                '정답 $won\n이익 → 양수',
                '손익이 없을 때를 0으로 두면 이익은 늘어난 쪽입니다. 같은 방향(양수)이므로 ${won}원 이익은 +$won (또는 $won) 입니다.',
              ),
              horizontalLayout: true,
              hint: '이익은 양수로 나타냅니다.',
              symbols: const ['-'],
            );
          }
        case 4:
          {
            // 뒤로 → 음수
            final step = 2 + r.nextInt(12);
            return MathProblem(
              question:
                  '출발 위치를 0, 앞 방향을 양수로 할 때,\n'
                  '뒤로 $step 걸음 간 위치를 정수로 나타내면?',
              answer: '-$step',
              explanation: DualPaneText.encode(
                '정답 −$step\n뒤 = 앞의 반대 → 음수',
                '출발점을 0, 앞을 양수로 두면 뒤는 반대 방향입니다. 뒤로 $step 걸음은 0에서 왼쪽으로 $step칸이므로 −$step 입니다.',
              ),
              horizontalLayout: true,
              hint: '앞이 양수이면 뒤는 음수입니다.',
              symbols: const ['-'],
            );
          }
        case 5:
          {
            // 앞으로 → 양수
            final step = 3 + r.nextInt(15);
            return MathProblem(
              question:
                  '출발 위치를 0, 앞 방향을 양수로 할 때,\n'
                  '앞으로 $step 걸음 간 위치를 정수로 나타내면?',
              answer: '$step',
              explanation: DualPaneText.encode(
                '정답 $step\n앞 = 양수',
                '출발점을 0, 앞을 양수로 두면 앞으로 $step 걸음은 0에서 오른쪽으로 $step칸이므로 +$step (또는 $step) 입니다.',
              ),
              horizontalLayout: true,
              hint: '앞 방향을 양수로 두었으므로 양수입니다.',
              symbols: const ['-'],
            );
          }
        case 6:
          {
            // 온도: 영하
            final t = 1 + r.nextInt(18);
            return MathProblem(
              question:
                  '0 ℃ 를 기준으로 할 때,\n'
                  '영하 ${t} ℃ 를 정수로 나타내면?',
              answer: '-$t',
              explanation: DualPaneText.encode(
                '정답 −$t\n영하 → 0보다 아래 → 음수',
                '0 ℃를 기준으로 두면 영하는 0보다 아래입니다. 아래 방향은 음수이므로 영하 $t ℃ 는 −$t 입니다.',
              ),
              horizontalLayout: true,
              hint: '영하는 음수로 나타냅니다.',
              symbols: const ['-'],
            );
          }
        default:
          {
            // 엘리베이터 / 지하
            final floor = 1 + r.nextInt(5);
            return MathProblem(
              question:
                  '지상을 0층으로 할 때,\n'
                  '지하 ${floor}층을 정수로 나타내면?',
              answer: '-$floor',
              explanation: DualPaneText.encode(
                '정답 −$floor\n지하 → 아래 → 음수',
                '지상을 0으로 두면 지하는 0보다 아래입니다. 아래 방향은 음수이므로 지하 ${floor}층은 −$floor 입니다.',
              ),
              horizontalLayout: true,
              hint: '지하는 0보다 아래이므로 음수입니다.',
              symbols: const ['-'],
            );
          }
      }
    });
  }

  // 중등 절댓값 (M-ABS-01) — 3가지 큰 유형(이해 · 식의 계산 · 수 찾기).
  // typeId: 쉼표로 이은 유형 id(MiddleAbsProblemGenerator.*). 없으면 세 유형 전체.
  List<MathProblem> _generateMiddleAbsoluteValue(
    String levelId,
    int count, {
    String? typeId,
  }) {
    final types = MiddleAbsProblemGenerator.selectedTypeIds(typeId);
    final seedMix = typeId == null ? 0 : typeId.hashCode & 0xffff;
    final r = Random(levelIdSeed(levelId) ^ 0xab501 ^ seedMix);
    final out = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard++ < count * 40) {
      final p = _oneMiddleAbsProblem(out.length, r, types);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _oneMiddleAbsProblem(int index, Random r, List<String> types) {
    final type = types[index % types.length];
    final slot = index ~/ types.length;
    switch (type) {
      case MiddleAbsProblemGenerator.typeExpression:
        final builders = <MathProblem? Function()>[
          () => _absOpCompute(r),
          () => MiddleAbsProblemGenerator.insideFirst(r),
          () => MiddleAbsProblemGenerator.fractionSum(r),
          () => MiddleAbsProblemGenerator.mixedCalc(r),
        ];
        return builders[slot % builders.length]();
      case MiddleAbsProblemGenerator.typeFind:
        final builders = <MathProblem? Function()>[
          () => _absInverseMc(r),
          () => MiddleAbsProblemGenerator.noSolutionChoice(r),
          () => MiddleAbsProblemGenerator.findWithSign(r),
          () => MiddleAbsProblemGenerator.onlyOneChoice(r),
          () => MiddleAbsProblemGenerator.twoPointDistance(r),
          () => MiddleAbsProblemGenerator.zeroOnlyOne(r),
        ];
        return builders[slot % builders.length]();
      default:
        final builders = <MathProblem? Function()>[
          () => _absCompute(r),
          () => _absMeaningMc(r),
          () => _absSameValueMc(r),
          () => _absCompare(r),
          () => _absTrueFalseMc(r),
          () => MiddleAbsProblemGenerator.smallestAbsChoice(r),
          () => MiddleAbsProblemGenerator.distanceValue(r),
          () => MiddleAbsProblemGenerator.countIntegers(r),
          () => MiddleAbsProblemGenerator.decimalValue(r),
        ];
        return builders[slot % builders.length]();
    }
  }

  String _absDisp(int n) => n < 0 ? '−${-n}' : '$n';

  MathProblem _absCompute(Random r) {
    final neg = r.nextBool();
    final n = neg ? -(1 + r.nextInt(12)) : (1 + r.nextInt(15));
    final d = n.abs();
    return MathProblem(
      question: '|${_absDisp(n)}| 의 값은?',
      answer: '$d',
      explanation: DualPaneText.encode(
        '정답 $d\n|${_absDisp(n)}|=$d',
        '${_absDisp(n)}은 수직선에서 0으로부터 $d만큼 떨어져 있어요. '
            '절댓값은 −를 지우는 기호가 아니라 0까지의 거리이므로 답은 $d${MiddleAbsProblemGenerator.ieyo('$d')}.',
      ),
      horizontalLayout: true,
      hint: '절댓값 = 0에서 떨어진 거리',
    );
  }

  MathProblem _absOpCompute(Random r) {
    final a = -(1 + r.nextInt(9));
    final b = 1 + r.nextInt(9);
    final add = r.nextBool();
    final da = -a;
    if (add) {
      final ans = da + b;
      return MathProblem(
        question: '|${_absDisp(a)}|+|${_absDisp(b)}| 의 값은?',
        answer: '$ans',
        explanation: DualPaneText.encode(
          '정답 $ans\n|${_absDisp(a)}|=$da, |${_absDisp(b)}|=$b',
          '먼저 각 절댓값을 거리로 바꿔요. $da+$b=$ans.',
        ),
        horizontalLayout: true,
        hint: '절댓값을 먼저 구한 뒤 바깥 연산을 해요.',
      );
    }
    final ans = da - b;
    return MathProblem(
      question: '|${_absDisp(a)}|−|${_absDisp(b)}| 의 값은?',
      answer: '$ans',
      explanation: DualPaneText.encode(
        '정답 $ans\n|${_absDisp(a)}|=$da, |${_absDisp(b)}|=$b',
        '먼저 각 절댓값을 거리로 바꿔요. $da−$b=$ans.',
      ),
      horizontalLayout: true,
      hint: '절댓값을 먼저 구한 뒤 바깥 연산을 해요.',
    );
  }

  /// |n|=|n| 인 이유로 바른 설명인가? (오답이 참 설명이 되면 안 됨)
  static bool absMeaningIsCorrectReason(String option, int n) {
    final t = option.replaceAll(' ', '');
    if (t.contains('지우') ||
        t.contains('없애') ||
        t.contains('사용할수없') ||
        t.contains('항상양수') ||
        t.contains('보다작은') ||
        t.contains('음수는절댓값') ||
        t.contains('양수이기때문')) {
      return false;
    }
    if (n < 0 && t.contains('오른쪽')) return false;
    if (n > 0 && t.contains('왼쪽')) return false;
    final dist = n.abs().toString();
    final hasDist = t.contains('거리') || t.contains('떨어져') || t.contains('원점');
    return hasDist && t.contains(dist);
  }

  List<String> _absMeaningCorrect(int n) {
    final d = n.abs();
    final s = _absDisp(n);
    if (n < 0) {
      return [
        '$s와 0 사이의 거리가 $d이기 때문이다',
        '$s는 수직선에서 0에서 왼쪽으로 $d칸 떨어져 있기 때문이다',
        '절댓값은 0에서 떨어진 거리이므로 $d이다',
        '방향과 관계없이 0까지의 거리가 $d이기 때문이다',
        '$s는 원점에서 $d만큼 떨어져 있기 때문이다',
      ];
    }
    return [
      '$s와 0 사이의 거리가 $d이기 때문이다',
      '$s는 수직선에서 0에서 오른쪽으로 $d칸 떨어져 있기 때문이다',
      '절댓값은 0에서 떨어진 거리이므로 $d이다',
      '방향과 관계없이 0까지의 거리가 $d이기 때문이다',
      '$s는 원점에서 $d만큼 떨어져 있기 때문이다',
    ];
  }

  List<String> _absMeaningWrong(int n) {
    final d = n.abs();
    final s = _absDisp(n);
    return [
      '음수는 사용할 수 없기 때문이다',
      '절댓값 기호는 −를 지우는 기호이기 때문이다',
      '$s가 $d보다 작은 수이기 때문이다',
      '$s가 $d보다 큰 수이기 때문이다',
      '마이너스를 없애면 양수가 되기 때문이다',
      '절댓값은 항상 양수이기 때문이다',
      n < 0 ? '0에서 오른쪽으로 $d칸이기 때문이다' : '0에서 왼쪽으로 $d칸이기 때문이다',
      '$s가 양수이기 때문이다',
      '음수의 절댓값은 음수이기 때문이다',
    ];
  }

  MathProblem? _absMeaningMc(Random r) {
    final n = -(2 + r.nextInt(9));
    final d = -n;
    final corrects = _absMeaningCorrect(
      n,
    ).where((s) => absMeaningIsCorrectReason(s, n)).toList();
    final wrongs = _absMeaningWrong(
      n,
    ).where((s) => !absMeaningIsCorrectReason(s, n)).toList();
    if (corrects.isEmpty || wrongs.length < 3) return null;
    corrects.shuffle(r);
    wrongs.shuffle(r);
    final correct = corrects.first;
    return _absFourChoice(
      stem: '다음 중 |${_absDisp(n)}|=$d 인 이유를 가장 바르게 설명한 것은?',
      correct: correct,
      distractors: wrongs,
      left: '정답: 0까지의 거리가 $d',
      right:
          '절댓값은 0에서 그 수까지의 거리예요. ${_absDisp(n)}는 0에서 왼쪽으로 $d만큼 떨어져 있으므로 '
          '|${_absDisp(n)}|=$d${MiddleAbsProblemGenerator.ieyo('$d')}. −를 지우는 기호가 아니에요.',
      hint: '방향이 아니라 거리를 봐요.',
    );
  }

  MathProblem? _absSameValueMc(Random r) {
    final k = 2 + r.nextInt(8);
    final correct = '|${_absDisp(-k)}|';
    final pool = <int>{};
    while (pool.length < 3) {
      final v = 1 + r.nextInt(10);
      if (v != k) pool.add(v);
    }
    final distractors = pool.map((v) {
      final signed = r.nextBool() ? -v : v;
      return '|${_absDisp(signed)}|';
    }).toList();
    if (distractors.contains(correct)) return null;
    return _absFourChoice(
      stem: '다음 중 |${_absDisp(k)}| 과 값이 같은 것은?',
      correct: correct,
      distractors: distractors,
      left: '정답 |${_absDisp(-k)}|\n|$k|=$k, |${_absDisp(-k)}|=$k',
      right:
          '둘 다 0에서 $k만큼 떨어져 있으므로 |$k|=|${_absDisp(-k)}|=$k${MiddleAbsProblemGenerator.ieyo('$k')}. '
          '원래 수는 서로 달라요.',
    );
  }

  MathProblem? _absCompare(Random r) {
    var a = -(2 + r.nextInt(9));
    var b = 1 + r.nextInt(9);
    if (a.abs() == b.abs()) b += 1;
    if (r.nextBool()) {
      final t = a;
      a = b;
      b = t;
    }
    final bigger = a.abs() > b.abs() ? a : b;
    final da = a.abs();
    final db = b.abs();
    return MathProblem(
      question: '다음 두 수 중 절댓값이 더 큰 수는?\n${_absDisp(a)}, ${_absDisp(b)}',
      answer: '$bigger',
      explanation: DualPaneText.encode(
        '정답 ${_absDisp(bigger)}\n'
            '|${_absDisp(a)}|=$da, |${_absDisp(b)}|=$db',
        '수의 크기와 절댓값(0에서의 거리)의 크기는 다를 수 있어요. '
            '${_absDisp(bigger)}가 0에서 더 멀리 떨어져 있으므로 절댓값이 더 커요.',
      ),
      horizontalLayout: true,
      symbols: const ['-'],
      hint: '0에서 더 멀리 떨어진 수를 골라요.',
    );
  }

  MathProblem? _absInverseMc(Random r) {
    final k = 2 + r.nextInt(9);
    final correct = '${_absDisp(-k)}과 ${_absDisp(k)}';
    final distractors = [
      '${_absDisp(-k)}만',
      '${_absDisp(k)}만',
      '0과 ${_absDisp(k)}',
      '${_absDisp(-k)}과 0',
      '0만',
    ];
    return _absFourChoice(
      stem: '절댓값이 $k인 수를 모두 고른 것은?',
      correct: correct,
      distractors: distractors,
      left: '정답 ${_absDisp(-k)}과 $k\n|x|=$k → x=±$k',
      right:
          '절댓값이 $k라는 것은 0에서 $k만큼 떨어져 있다는 뜻이에요. '
          '왼쪽 $k칸은 ${_absDisp(-k)}, 오른쪽 $k칸은 $k${MiddleAbsProblemGenerator.ieyo('$k')}.',
    );
  }

  /// 항상 참인 절댓값 성질인가?
  static bool absFactIsAlwaysTrue(String option) {
    final t = option.replaceAll(' ', '');
    if (t.contains('항상양수')) return false;
    if (t.contains('음수의절댓값은음수')) return false;
    if (t.contains('항상같은수')) return false;
    if (t.contains('지우') || t.contains('없애')) return false;
    if (t.contains('음수이다') && t.contains('절댓값')) return false;
    if (t.contains('0이상') || t.contains('≥0')) return true;
    if (t.contains('0에서떨어진거리') || t.contains('0까지의거리')) return true;
    if (t.contains('|a|=|−a|') || t.contains('|a|=|-a|')) return true;
    if (t.contains('|a|=0') && (t.contains('a=0') || t.contains('a＝0'))) {
      return true;
    }
    return false;
  }

  MathProblem? _absTrueFalseMc(Random r) {
    const trues = [
      '절댓값은 항상 0 이상이다',
      '|a| ≥ 0 이다',
      '|a|=0 이면 a=0 이다',
      '|a|=|−a| 이다',
      '절댓값은 0에서 떨어진 거리이다',
    ];
    const falses = [
      '절댓값은 항상 양수이다',
      '음수의 절댓값은 음수이다',
      '절댓값이 같은 두 수는 항상 같은 수이다',
      '절댓값 기호는 −를 지우는 기호이다',
      '음수는 절댓값을 가질 수 없다',
      '|0| 은 음수이다',
    ];
    final ok = trues.where(absFactIsAlwaysTrue).toList();
    final bad = falses.where((s) => !absFactIsAlwaysTrue(s)).toList();
    if (ok.isEmpty || bad.length < 3) return null;
    ok.shuffle(r);
    bad.shuffle(r);
    return _absFourChoice(
      stem: '다음 중 항상 참인 것을 고르시오.',
      correct: ok.first,
      distractors: bad,
      left: '정답: 절댓값은 항상 0 이상',
      right:
          '절댓값은 거리이므로 음수가 될 수 없어요. |0|=0 이므로 항상 양수라고 할 수는 없어요. '
          '|−3|=|3| 이지만 −3≠3 이므로 절댓값이 같다고 원래 수도 같은 것은 아니에요.',
    );
  }

  MathProblem? _absFourChoice({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String left,
    required String right,
    String? hint,
  }) {
    final seen = <String>{correct};
    final wrongs = <String>[];
    for (final d in distractors) {
      final t = d.trim();
      if (t.isEmpty || !seen.add(t)) continue;
      wrongs.add(t);
      if (wrongs.length >= 3) break;
    }
    if (wrongs.length < 3) return null;
    final opts = [correct, ...wrongs.take(3)];
    opts.shuffle(Random(stem.hashCode ^ correct.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final buf = StringBuffer('$stem\n(답: 번호 1~4)\n');
    for (var i = 0; i < 4; i++) {
      buf.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$idx',
      explanation: DualPaneText.encode(left, right),
      hint: hint,
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
    );
  }

  // 중등 지수법칙 (M-EXP-01~12)
  // 표기: 유니코드 위첨자만 사용 (^ 금지). 주관식 숫자 답 기본.
  List<MathProblem> _generateMiddleExponentLaws(String levelId, int count) {
    final n = int.tryParse(levelId.substring('M-EXP-'.length)) ?? 1;
    if (n == 11) return _generateNegativeNumberPowers(count);
    if (n == 12) return _generateNegativeExponents(count);

    final baseSeed = levelId.hashCode;
    return List.generate(count, (i) {
      final r = Random(baseSeed + i * 47 + n * 17);
      return _oneMiddleExponentProblem(n, r);
    });
  }

  /// 유니코드 위첨자 (2 → ²). 다자리 지수도 지원.
  String _expSup(int e) {
    const map = {
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
      '-': '⁻',
    };
    return '$e'.split('').map((d) => map[d] ?? d).join();
  }

  String _pow(String base, int e) {
    if (e == 1) return base;
    return '$base${_expSup(e)}';
  }

  /// 단항식 표기: 3x², −2a³ (계수 1·−1 생략 규칙)
  String _mono(int c, String base, int e) {
    final body = _pow(base, e);
    if (c == 1) return body;
    if (c == -1) return '−$body';
    if (c < 0) return '−${-c}$body';
    return '$c$body';
  }

  /// 곱셈 항에 쓸 때 음수 계수는 괄호로 감싸 뺄셈과 구분
  String _monoFactor(int c, String base, int e) {
    final m = _mono(c, base, e);
    return c < 0 ? '($m)' : m;
  }

  MathProblem _oneMiddleExponentProblem(int n, Random r) {
    String pickBase() => ['a', 'b', 'x', 'y', 'm', 'n'][r.nextInt(6)];
    int eSmall() => 2 + r.nextInt(4); // 2~5
    int eTiny() => 2 + r.nextInt(3); // 2~4
    int coeffPos() => 2 + r.nextInt(5); // 2~6

    switch (n) {
      // ── 01 거듭제곱의 뜻 (이론: 밑·지수, 반복 곱, 값) ──
      case 1:
        {
          final base = pickBase();
          final e = eTiny();
          final mode = r.nextInt(3);
          if (mode == 0) {
            final factors = List.filled(e, base).join(' × ');
            return MathProblem(
              question: '$factors = $base□ 일 때, □에 들어갈 지수는?',
              answer: '$e',
              explanation:
                  '같은 문자를 $e번 곱하면 ${_pow(base, e)} 입니다.\n'
                  '곱한 횟수 = 지수 = $e',
              horizontalLayout: true,
              hint: '곱해진 개수를 세세요. (숫자만 입력)',
            );
          }
          if (mode == 1) {
            return MathProblem(
              question: '${_pow(base, e)} 은(는) $base 를 몇 번 곱한 것인가요?',
              answer: '$e',
              explanation:
                  '${_pow(base, e)} = ${List.filled(e, base).join(' × ')}\n'
                  '→ $e번 곱함',
              horizontalLayout: true,
              hint: '숫자만 입력',
            );
          }
          final b = 2 + r.nextInt(3); // 2~4 → 값 최대 4⁴=256
          final ee = 2 + r.nextInt(3); // 2~4
          var val = 1;
          for (var k = 0; k < ee; k++) {
            val *= b;
          }
          return MathProblem(
            question: '${_pow('$b', ee)} 의 값은?',
            answer: '$val',
            explanation: '${List.filled(ee, '$b').join(' × ')} = $val',
            horizontalLayout: true,
            hint: '계산한 값을 숫자로 입력',
          );
        }

      // ── 02 같은 밑의 곱 ──
      case 2:
        {
          final base = pickBase();
          final mode = r.nextInt(3);
          if (mode == 0) {
            // 이론 예: 세 개 곱 b²×b²×b
            final e1 = eTiny();
            final e2 = eTiny();
            final e3 = 1 + r.nextInt(2); // 1 or 2
            final sum = e1 + e2 + e3;
            final f3 = e3 == 1 ? base : _pow(base, e3);
            return MathProblem(
              question:
                  '${_pow(base, e1)} × ${_pow(base, e2)} × $f3 = $base□ 일 때, □의 지수는?',
              answer: '$sum',
              explanation:
                  '같은 밑의 곱 → 지수를 모두 더합니다.\n'
                  '$e1 + $e2 + $e3 = $sum\n'
                  '→ ${_pow(base, sum)}',
              horizontalLayout: true,
              hint: '지수만 숫자로 입력',
            );
          }
          final e1 = eSmall();
          final e2 = eSmall();
          final sum = e1 + e2;
          return MathProblem(
            question:
                '${_pow(base, e1)} × ${_pow(base, e2)} = $base□ 일 때, □의 지수는?',
            answer: '$sum',
            explanation:
                '같은 밑의 곱 → 지수 더하기\n'
                '$e1 + $e2 = $sum\n'
                '${_pow(base, e1)} × ${_pow(base, e2)} = ${_pow(base, sum)}',
            horizontalLayout: true,
            hint: '지수만 숫자로 입력',
          );
        }

      // ── 03 같은 밑의 나눗셈 ──
      case 3:
        {
          final base = pickBase();
          final e2 = eTiny();
          final e1 = e2 + 1 + r.nextInt(3); // e1 > e2
          final diff = e1 - e2;
          final right = diff == 1 ? base : _pow(base, diff);
          return MathProblem(
            question:
                '${_pow(base, e1)} ÷ ${_pow(base, e2)} = $base□ 일 때, □의 지수는?',
            answer: '$diff',
            explanation:
                '같은 밑의 나눗셈 → 지수 빼기\n'
                '$e1 − $e2 = $diff\n'
                '${_pow(base, e1)} ÷ ${_pow(base, e2)} = $right',
            horizontalLayout: true,
            hint: '지수만 숫자로 입력 (지수가 1이어도 1 입력)',
          );
        }

      // ── 04 거듭제곱의 거듭제곱 ──
      case 4:
        {
          final base = pickBase();
          final e1 = eTiny();
          final e2 = eTiny();
          final prod = e1 * e2;
          return MathProblem(
            question: '(${_pow(base, e1)})${_expSup(e2)} = $base□ 일 때, □의 지수는?',
            answer: '$prod',
            explanation:
                '거듭제곱의 거듭제곱 → 지수 곱하기\n'
                '$e1 × $e2 = $prod\n'
                '(${_pow(base, e1)})${_expSup(e2)} = ${_pow(base, prod)}',
            horizontalLayout: true,
            hint: '지수만 숫자로 입력 (곱·더하기 혼동 주의)',
          );
        }

      // ── 05 곱의 거듭제곱 ──
      case 5:
        {
          final b1 = pickBase();
          var b2 = pickBase();
          while (b2 == b1) {
            b2 = pickBase();
          }
          final e = eTiny();
          final mode = r.nextInt(2);
          if (mode == 0) {
            return MathProblem(
              question:
                  '($b1$b2)${_expSup(e)} = ${_pow(b1, e)}${_pow(b2, e)} 이다.\n'
                  '이 식에서 $b1 의 지수는?',
              answer: '$e',
              explanation:
                  '곱의 거듭제곱: ($b1$b2)${_expSup(e)} = ${_pow(b1, e)}${_pow(b2, e)}\n'
                  '각 인자에 같은 지수 $e',
              horizontalLayout: true,
              hint: '지수만 숫자로 입력',
            );
          }
          return MathProblem(
            question: '${_pow(b1, e)}${_pow(b2, e)} = ($b1$b2)□ 일 때, □의 지수는?',
            answer: '$e',
            explanation:
                '같은 지수의 곱 → 밑을 묶어 ($b1$b2)${_expSup(e)}\n'
                '지수 = $e',
            horizontalLayout: true,
            hint: '지수만 숫자로 입력',
          );
        }

      // ── 06 지수 0 ──
      case 6:
        {
          final mode = r.nextInt(3);
          if (mode == 0) {
            final base = pickBase();
            return MathProblem(
              question: '${_pow(base, 0)} 의 값은? (단, $base ≠ 0)',
              answer: '1',
              explanation: '0이 아닌 수의 0제곱은 1. ${_pow(base, 0)} = 1',
              horizontalLayout: true,
              hint: '숫자 1 입력',
            );
          }
          if (mode == 1) {
            final b = 2 + r.nextInt(8);
            return MathProblem(
              question: '${_pow('$b', 0)} 의 값은?',
              answer: '1',
              explanation: '$b ≠ 0 이므로 ${_pow('$b', 0)} = 1',
              horizontalLayout: true,
            );
          }
          final base = pickBase();
          final e = 2 + r.nextInt(3);
          return MathProblem(
            question:
                '${_pow(base, e)} ÷ ${_pow(base, e)} = $base□ 일 때, □의 지수는?',
            answer: '0',
            explanation:
                '같은 밑 나눗셈: $e − $e = 0\n'
                '${_pow(base, e)} ÷ ${_pow(base, e)} = ${_pow(base, 0)} = 1',
            horizontalLayout: true,
            hint: '지수 0 입력',
          );
        }

      // ── 07 한 문자 혼합 (괄호로 순서 명시) ──
      case 7:
        {
          final base = pickBase();
          final mode = r.nextInt(3);
          if (mode == 0) {
            final e1 = eSmall();
            final e2 = eSmall();
            final e3 = eTiny();
            final ans = (e1 + e2) * e3;
            return MathProblem(
              question:
                  '(${_pow(base, e1)} × ${_pow(base, e2)})${_expSup(e3)} 을 간단히 하면 '
                  '$base□ 이다. □의 지수는?',
              answer: '$ans',
              explanation:
                  '① 괄호 안 곱: ${_pow(base, e1 + e2)}\n'
                  '② 거듭제곱: 지수 ($e1+$e2)×$e3 = $ans',
              horizontalLayout: true,
              hint: '최종 지수만 숫자로 입력',
            );
          }
          if (mode == 1) {
            final e1 = 4 + r.nextInt(3);
            final e2 = 1 + r.nextInt(2);
            final e3 = eTiny();
            final ans = e1 - e2 + e3;
            return MathProblem(
              question:
                  '(${_pow(base, e1)} ÷ ${_pow(base, e2)}) × ${_pow(base, e3)} 을 간단히 하면 '
                  '$base□ 이다. □의 지수는?',
              answer: '$ans',
              explanation:
                  '① 나눗셈: $e1−$e2 = ${e1 - e2}\n'
                  '② 곱: ${e1 - e2}+$e3 = $ans',
              horizontalLayout: true,
              hint: '최종 지수만 숫자로 입력',
            );
          }
          final e1 = eTiny();
          final e2 = eTiny();
          final ans = e1 * e2 + e1;
          return MathProblem(
            question:
                '(${_pow(base, e1)})${_expSup(e2)} × ${_pow(base, e1)} 을 간단히 하면 '
                '$base□ 이다. □의 지수는?',
            answer: '$ans',
            explanation: '($e1×$e2) + $e1 = $ans',
            horizontalLayout: true,
            hint: '최종 지수만 숫자로 입력',
          );
        }

      // ── 08 계수 있는 지수법칙 (계수·지수를 각각 물음 → 숫자 입력 적합) ──
      case 8:
        {
          final base = pickBase();
          final e1 = eSmall();
          final e2 = eSmall();
          final c1 = coeffPos();
          final c2 = coeffPos();
          final resC = c1 * c2;
          final resE = e1 + e2;
          final left =
              '${_monoFactor(c1, base, e1)} × ${_monoFactor(c2, base, e2)}';
          if (r.nextBool()) {
            return MathProblem(
              question: '$left 을 간단히 한 식에서 $base 의 지수는?',
              answer: '$resE',
              explanation:
                  '계수: $c1×$c2 = $resC\n'
                  '지수: $e1+$e2 = $resE\n'
                  '→ ${_mono(resC, base, resE)}',
              horizontalLayout: true,
              hint: '지수만 숫자로 입력 (계수 아님)',
            );
          }
          return MathProblem(
            question: '$left 을 간단히 한 식에서 계수는?',
            answer: '$resC',
            explanation:
                '계수끼리 곱: $c1×$c2 = $resC\n'
                '지수는 $e1+$e2 = $resE\n'
                '→ ${_mono(resC, base, resE)}',
            horizontalLayout: true,
            hint: '계수만 숫자로 입력 (지수 아님)',
          );
        }

      // ── 09 여러 문자 (×로 항 구분, 묻는 문자 명시) ──
      case 9:
        {
          final b1 = pickBase();
          var b2 = pickBase();
          while (b2 == b1) {
            b2 = pickBase();
          }
          final e1 = eSmall();
          final e2 = eSmall();
          final e3 = eTiny();
          if (r.nextBool()) {
            final left = '${_pow(b1, e1)} × ${_pow(b2, e2)} × ${_pow(b1, e3)}';
            return MathProblem(
              question: '$left 을 간단히 한 식에서 $b1 의 지수는?',
              answer: '${e1 + e3}',
              explanation:
                  '같은 문자끼리 지수 합\n'
                  '$b1: $e1+$e3 = ${e1 + e3}\n'
                  '$b2: $e2 (그대로)',
              horizontalLayout: true,
              hint: '$b1 의 지수만 숫자로 입력',
            );
          }
          final left =
              '${_pow(b1, e1)}${_pow(b2, e2)} × ${_pow(b1, 2)}${_pow(b2, e3)}';
          return MathProblem(
            question: '$left 을 간단히 한 식에서 $b2 의 지수는?',
            answer: '${e2 + e3}',
            explanation: '$b2: $e2+$e3 = ${e2 + e3}',
            horizontalLayout: true,
            hint: '$b2 의 지수만 숫자로 입력',
          );
        }

      // ── 10 부호+계수 (같은 밑 곱 → 계수 주관식, 마이너스 키 필요) ──
      case 10:
        {
          final base = pickBase();
          final e1 = eSmall();
          final e2 = eSmall();
          var c1 = coeffPos();
          var c2 = coeffPos();
          // 부호 조합: 최소 하나는 음수이거나 둘 다 음수 (양수만은 08과 중복)
          final signCase = r.nextInt(3);
          if (signCase == 0) {
            c1 = -c1;
          } else if (signCase == 1) {
            c2 = -c2;
          } else {
            c1 = -c1;
            c2 = -c2;
          }
          final resC = c1 * c2;
          final resE = e1 + e2;
          final left =
              '${_monoFactor(c1, base, e1)} × ${_monoFactor(c2, base, e2)}';
          if (r.nextBool()) {
            return MathProblem(
              question: '$left 을 간단히 한 식에서 계수는?',
              answer: '$resC',
              explanation:
                  '계수: ($c1)×($c2) = $resC  (부호 규칙 주의)\n'
                  '지수: $e1+$e2 = $resE\n'
                  '→ ${_mono(resC, base, resE)}',
              horizontalLayout: true,
              hint: '계수(부호 포함)를 숫자로 입력. 음수면 − 사용',
            );
          }
          return MathProblem(
            question: '$left 을 간단히 한 식에서 $base 의 지수는?',
            answer: '$resE',
            explanation:
                '부호·계수는 계수끼리, 지수는 더하기\n'
                '계수 $resC, 지수 $resE → ${_mono(resC, base, resE)}',
            horizontalLayout: true,
            hint: '지수만 숫자로 입력 (양수)',
          );
        }

      default:
        return _oneMiddleExponentProblem(2, r);
    }
  }

  /// M-EXP-12 음수 지수 a⁻ⁿ = 1/aⁿ
  List<MathProblem> _generateNegativeExponents(int count) {
    final out = <MathProblem>[];
    final baseSeed = 'M-EXP-12'.hashCode;
    for (var i = 0; i < count; i++) {
      final r = Random(baseSeed + i * 59);
      final type = r.nextInt(4);
      if (type == 0) {
        final a = 2 + r.nextInt(4); // 2~5
        final n = 1 + r.nextInt(3); // 1~3
        var den = 1;
        for (var k = 0; k < n; k++) {
          den *= a;
        }
        out.add(
          MathProblem(
            question: '${_pow('$a', -n)} 의 값은? (분수면 기약분수)',
            answer: '1/$den',
            explanation:
                'a⁻ⁿ = 1/aⁿ\n'
                '${_pow('$a', -n)} = 1/${_pow('$a', n)} = 1/$den',
            horizontalLayout: true,
            hint: '1/분모 형태로 입력 (예: 1/8)',
          ),
        );
      } else if (type == 1) {
        final e1 = 2 + r.nextInt(3);
        final e2 = 1 + r.nextInt(3);
        // a^e1 * a^(-e2) = a^(e1-e2)
        final res = e1 - e2;
        final base = ['a', 'x', 'm'][r.nextInt(3)];
        out.add(
          MathProblem(
            question:
                '${_pow(base, e1)} × ${_pow(base, -e2)} 을 간단히 하면 '
                '$base 의 지수는? (음수면 − 포함)',
            answer: '$res',
            explanation:
                '같은 밑 곱: 지수 더하기\n'
                '$e1 + (−$e2) = $res\n'
                '→ ${_pow(base, res)}'
                '${res < 0 ? ' = 1/${_pow(base, -res)}' : ''}',
            horizontalLayout: true,
            hint: '지수만 숫자로 (음수 가능)',
          ),
        );
      } else if (type == 2) {
        final a = 2 + r.nextInt(3);
        final n = 1 + r.nextInt(2);
        var p = 1;
        for (var k = 0; k < n; k++) {
          p *= a;
        }
        out.add(
          MathProblem(
            question: '1/${_pow('$a', -n)} 의 값은?',
            answer: '$p',
            explanation:
                '1/a⁻ⁿ = aⁿ\n'
                '1/${_pow('$a', -n)} = ${_pow('$a', n)} = $p',
            horizontalLayout: true,
            hint: '정수로 입력',
          ),
        );
      } else {
        // (2/3)^{-2} = (3/2)^2 = 9/4
        final num = 2 + r.nextInt(3);
        var den = 2 + r.nextInt(3);
        if (den == num) den = num + 1;
        final n = 2;
        final nn = den * den;
        final dd = num * num;
        out.add(
          MathProblem(
            question: '(${num}/${den})${_expSup(-n)} 의 값은? (기약분수)',
            answer: '$nn/$dd',
            explanation:
                '(a/b)⁻ⁿ = (b/a)ⁿ\n'
                '(${num}/${den})⁻$n = (${den}/${num})² = $nn/$dd',
            horizontalLayout: true,
            hint: '분자/분모 형태',
          ),
        );
      }
    }
    return out;
  }

  List<MathProblem> _generateNegativeNumberPowers(int count) {
    final variants = <MathProblem>[];
    // 값이 키패드로 다루기 쉬운 범위 (2~5 위주, 3제곱 포함 시 5³=125)
    const bases = [2, 3, 4, 5];

    for (final base in bases) {
      final square = base * base;
      final cube = base * base * base;
      final s2 = _expSup(2);
      final s3 = _expSup(3);
      variants
        ..add(
          MathProblem(
            question: '(-$base)$s2 의 값은?',
            answer: '$square',
            explanation:
                '괄호 안 음수 전체를 제곱합니다.\n'
                '(-$base)×(-$base) = $square (양수)',
            horizontalLayout: true,
            hint: '계산한 값을 숫자로 입력',
          ),
        )
        ..add(
          MathProblem(
            question: '-$base$s2 의 값은?',
            answer: '-$square',
            explanation:
                '괄호 없음 → 제곱 먼저, 그다음 부호 −\n'
                '-$base$s2 = -($base$s2) = -$square\n'
                '※ (-$base)$s2 = $square 와 다릅니다!',
            horizontalLayout: true,
            hint: '음수면 − 키 후 숫자',
          ),
        )
        ..add(
          MathProblem(
            question: '(-$base)$s3 의 값은?',
            answer: '-$cube',
            explanation:
                '음수를 홀수 번 곱하면 음수\n'
                '(-$base)×(-$base)×(-$base) = -$cube',
            horizontalLayout: true,
            hint: '음수면 − 키 후 숫자',
          ),
        )
        ..add(
          MathProblem(
            question: '-(-$base)$s2 의 값은?',
            answer: '-$square',
            explanation: '(-$base)$s2 = $square, 바깥 − → -$square',
            horizontalLayout: true,
            hint: '음수면 − 키 후 숫자',
          ),
        )
        ..add(
          MathProblem(
            question: '(-$base)$s2 − (-$base$s2) 의 값은?',
            answer: '${square * 2}',
            explanation:
                '(-$base)$s2 = $square\n'
                '-$base$s2 = -$square\n'
                '$square − (−$square) = ${square * 2}',
            horizontalLayout: true,
            hint: '계산한 값을 숫자로 입력',
          ),
        )
        ..add(
          MathProblem(
            question: '(-$base)$s2 + (-$base)$s3 의 값은?',
            answer: '${square - cube}',
            explanation:
                '(-$base)$s2 = $square, (-$base)$s3 = -$cube\n'
                '$square + (−$cube) = ${square - cube}',
            horizontalLayout: true,
            hint: '음수 결과는 − 키 사용',
          ),
        )
        ..add(
          MathProblem(
            question: '-$base$s2 + (-$base)$s2 의 값은?',
            answer: '0',
            explanation:
                '-$base$s2 = -$square, (-$base)$s2 = $square\n'
                '합 = 0',
            horizontalLayout: true,
            hint: '0 입력',
          ),
        );
    }

    return List.generate(count, (i) => variants[i % variants.length]);
  }

  List<MathProblem> _generateBasicPercent(int count) {
    return List.generate(
      count,
      (i) => MathProblem(
        question: '50%는 소수로 얼마인가?',
        answer: '0.5',
        explanation: '백분율을 소수로 변환합니다.',
      ),
    );
  }

  // ============================================================
  // 고등 수와 연산 (H-CPX 복소수) generator - 항상 적용할 검토 사항 (사용자 제공 checklist)
  // 1. 기존 정답입력방식(MC/키패드/잉크)으로 정답 처리 가능한가? → MC 사용 (i 입력 어려움 방지, choice_panel)
  // 2. 문제의 풀이 충분한가? → MC 선택지로 규칙 적용 연습 충분히
  // 3. 해설이 직관적인가?
  // 4. 해설은 공식과 의미, 푸는 방식을 직관적으로 설명하는가? → "언제 쓰나", "왜 이렇게 유도"를 구어체로 설명
  // 5. 초반 문제 5개(problemIndex<5): hint 필드에 친절한 개념/공식/의미/유도 설명 넣음. resolver가 solution hint popup/탭으로 표시 (문제 아래 여백 or 힌트탭)
  //    예: 근의 공식처럼 "인수분해 안될 때 사용, D<0에서 i 등장, 켤레쌍" 설명
  // 6. 필요시 개념 설명 전용 레벨 추가 (이미 H-CPX-01,02 개념 중심 + 04,05 확장 레벨 추가함)
  // 7. H-CPX-01 전용: 개념정리 페이지(정의, i주기, 실수+복소, x+yi 미지수, 곱셈 등)와 직접 연계되는 문제 유형 다수 추가 (2026-06)
  // 8. H-CPX 전체: _generateRaw 의 M-/H- 라우팅 버그 수정으로 이제 generator 가 제대로 호출됨 (이전에는 H- 가 _generateMiddle 로 안 가서 [] 반환)
  // ============================================================
  // - 이전 basic는 4개 고정 문제 반복, level 무시, ^ 사용, variety 0.
  // - 이제 level별 별도 로직, seed/while-unique 50+ variants, MC (i 입력 피함, choice panel), horizontal, rich 한글 "왜" expl.
  // - 제목 기반: '복소수의 정의와 사칙연산' 등 (middle_number_levels titleKo).
  // - ^ -> i² 등 unicode sup (display + 이전 fix).
  // - MC distractors: 부호 오류, i²=-1 착각, 실수부/허수부 혼동 등.
  // - hint/teachingHint: 초반 5문제용 상세 설명 (체크리스트 5번 준수)
  // - 04 거듭제곱: (1+i)^n, (1-i)^n 필수 + 실수부/허수부 질문으로 유형 대폭 증가 (이전 5유형 한계 해결)
  // - 09: 복소수근(p±qi)으로 a,b,c 일부 주어진 상태에서 sum(2p=-b/a), product(p²+q²=c/a) 이용해 나머지 계수 찾기 추가.
  List<MathProblem> _generateHighComplex(String levelId, int count) {
    // ============================================================
    // 복소수 문제 생성 가이드라인 (사용자 요청 반영)
    // - 0i 표현 절대 금지 (모든 곳에서 _formatComplex(re, im) 사용).
    //   복소수 형태 문제에서는 a != 0 && b != 0 을 강제 (가능하면 |a|,|b| >=1).
    //   순수 실수나 순수 허수는 필요시 간단히 "5" 또는 "3i" 로 표현 (하지만 이 챕터들에서는 a+bi with both nonzero 선호).
    // - H-CPX-01~03, +10: 복소수와 유리식 (유리화: 합차공식으로 실수 분모). pool 확대.
    // - H-CPX-02 (켤레와 절댓값) 전용: 오직 켤레·절댓값·관련 성질(합의 켤레, z*conj=|z|^2) 문제만.
    //   덧셈/곱셈 일반, i^n, 이차방정식 근, 거듭제곱 일반 등 **관련 없는 내용 절대 섞지 말 것**.
    // - 정답/오답 형식 일치: 복소수 질문이면 모든 선택지 x±yi 꼴 (0i 금지), 실수 질문이면 숫자.
    // - 오답(wrongs): correct와 중복 제거. 부족하거나 부적절하면 v별로 의미있는 distractor 생성 (부호 오류, re/im swap, 계산 실수 등).
    // - _makeHighComplexMc 의 'err1','err2' 패딩 절대 발생시키지 말 것. (사용자에게 보이면 안 되는 garbage)
    // - 0i 방지: 모든 complex formatting은 _formatComplex(re, im) 사용. im==0이면 순수 실수로, re==0이면 순수 허수(i)로 표현. 생성 시 b!=0 강제.
    // ============================================================

    /// a+bi 표기. 허수부 계수 ±1 은 1 생략 (…+i, …−i, i, −i).
    String _formatComplex(int re, int im) {
      if (im == 0) return '$re';
      if (re == 0) {
        if (im == 1) return 'i';
        if (im == -1) return '-i';
        return '${im}i';
      }
      // 실수부 있을 때: 3+i, 3−i (1i 금지)
      if (im == 1) return '$re+i';
      if (im == -1) return '$re-i';
      final s = im > 0 ? '+' : '';
      return '$re$s${im}i';
    }

    final suffix = levelId.substring('H-CPX-'.length);
    final n = int.tryParse(suffix) ?? 1;
    final baseSeed = levelId.hashCode;
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 400) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97 + problems.length * 13);
      switch (n) {
        case 1:
          {
            // H-CPX-01: 정의 · 실수부·허수부만 (덧셈·곱셈은 LV2 이후)
            // style 0(i²)는 드물게, 대부분 a+bi 변형으로 unique 확보
            final style = problems.isEmpty ? 0 : (1 + rng.nextInt(5)); // 1~5
            String stem, correct, reason;
            List<String> wrongs;
            final a = rng.nextInt(12) - 5; // -5..6
            int b;
            do {
              b = rng.nextInt(13) - 6; // -6..6 ≠0
            } while (b == 0);
            // a=0 이면 순허수 표현
            final z = _formatComplex(a, b);

            if (style == 0) {
              stem = '허수 단위 i 에 대해 i² 의 값은?';
              correct = '-1';
              wrongs = ['1', 'i', '0'];
              reason = '허수 단위 i는 i² = −1이 되도록 정의한다. 따라서 i×i = −1.';
            } else if (style == 1) {
              stem = '복소수 $z 의 실수부는?';
              correct = '$a';
              wrongs = ['$b', '${-a}', '${a + b}'];
              reason = '복소수 a+bi 에서 a 가 실수부, b 가 허수부.\n$z → 실수부 $a.';
            } else if (style == 2) {
              stem = '복소수 $z 의 허수부는?';
              correct = '$b';
              wrongs = ['$a', '${-b}', '${a + b}'];
              reason = 'a+bi 에서 허수부는 b (i 앞의 계수).\n$z → 허수부 $b.';
            } else if (style == 3) {
              final k = [4, 9, 16, 25, 36, 49, 64, 81, 100][rng.nextInt(9)];
              final root = (sqrt(k)).round();
              stem = '방정식 x² = −$k 의 해 중 하나를 i 를 써서 나타내면?';
              correct = root == 1 ? 'i' : '${root}i';
              wrongs = ['$root', '-${root}i', '√$k'];
              reason =
                  'x²=−$k에서 x=±√$k i 이다.\n'
                  '따라서 두 해 중 하나는 ${root}i이다.';
            } else if (style == 4) {
              if (rng.nextBool()) {
                final r = rng.nextInt(15) - 7;
                if (r == 0) {
                  stem = '실수 0 을 a+bi 로 쓸 때 허수부는?';
                  correct = '0';
                  wrongs = ['1', 'i', '-1'];
                  reason = '0 = 0+0i → 허수부 0.';
                } else {
                  stem = '실수 $r 을 a+bi 꼴로 쓸 때 허수부는?';
                  correct = '0';
                  wrongs = ['$r', '1', '${-r}'];
                  reason = '실수 $r = $r+0i → 허수부 0.';
                }
              } else {
                final m = rng.nextInt(10) + 1;
                final sign = rng.nextBool() ? 1 : -1;
                final mm = sign * m;
                stem = '${_formatComplex(0, mm)} 의 실수부는?';
                correct = '0';
                wrongs = ['$mm', '1', '${-mm}'];
                reason = '${_formatComplex(0, mm)} = 0+${mm}i → 실수부 0.';
              }
            } else {
              stem = '복소수 $z 에 대해 올바른 것은?';
              correct = '실수부 $a, 허수부 $b';
              wrongs = [
                '실수부 $b, 허수부 $a',
                '실수부 ${-a}, 허수부 $b',
                '실수부 $a, 허수부 ${-b}',
              ];
              reason = 'a+bi 형태에서 실수부=a=$a, 허수부=b=$b.';
            }

            if (!used.add(stem)) continue;
            final teaching =
                '복소수 z = a+bi\n'
                '· a : 실수부\n'
                '· b : 허수부 (i 앞 계수, 부호 포함)\n'
                '· i² = −1\n'
                '실수 = a+0i, 순허수 = 0+bi (b≠0).';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 2:
          {
            // H-CPX-02: 덧셈·뺄셈만 (실수부끼리, 허수부끼리)
            final style = rng.nextInt(4); // 0:+, 1:−, 2:실수+복소, 3:복소−실수
            int a = rng.nextInt(7) + 1;
            int b;
            do {
              b = rng.nextInt(7) - 3;
            } while (b == 0);
            int c = rng.nextInt(7) + 1;
            int d;
            do {
              d = rng.nextInt(7) - 3;
            } while (d == 0);
            String stem, correct, reason;
            List<String> wrongs;
            if (style == 0) {
              stem =
                  '(${_formatComplex(a, b)}) + (${_formatComplex(c, d)}) = ?';
              final re = a + c;
              final im = b + d;
              correct = _formatComplex(re, im);
              wrongs = [
                _formatComplex(a + d, b + c), // 섞어 더함
                _formatComplex(re, -im),
                _formatComplex(a - c, b - d),
              ];
              reason =
                  '실수부끼리, 허수부끼리만 더한다.\n'
                  '실수: $a+$c=${re}, 허수: $b+$d=${im}\n'
                  '→ ${_formatComplex(re, im)}\n'
                  '※ 실수와 허수는 서로 더할 수 없다.';
            } else if (style == 1) {
              stem =
                  '(${_formatComplex(a, b)}) − (${_formatComplex(c, d)}) = ?';
              final re = a - c;
              final im = b - d;
              correct = _formatComplex(re, im);
              wrongs = [
                _formatComplex(a + c, b + d),
                _formatComplex(a - c, b + d),
                _formatComplex(c - a, d - b),
              ];
              reason =
                  '실수부: $a−$c=${re}, 허수부: $b−$d=${im}\n'
                  '→ ${_formatComplex(re, im)}';
            } else if (style == 2) {
              final r = rng.nextInt(9) + 1;
              stem = '$r + (${_formatComplex(a, b)}) = ?';
              correct = _formatComplex(r + a, b);
              wrongs = [
                _formatComplex(r + b, a),
                _formatComplex(r, b),
                _formatComplex(r + a, -b),
              ];
              reason =
                  '실수 $r = $r+0i\n'
                  '실수부: $r+$a=${r + a}, 허수부: $b (그대로)\n'
                  '→ ${_formatComplex(r + a, b)}';
            } else {
              final r = rng.nextInt(6) + 1;
              stem = '(${_formatComplex(a, b)}) − $r = ?';
              correct = _formatComplex(a - r, b);
              wrongs = [
                _formatComplex(a + r, b),
                _formatComplex(a - r, b - r),
                _formatComplex(a, b - r),
              ];
              reason =
                  '실수부만 $a−$r=${a - r}, 허수부 $b 유지\n'
                  '→ ${_formatComplex(a - r, b)}';
            }
            if (!used.add(stem)) continue;
            final teaching =
                '덧셈·뺄셈 규칙\n'
                '(a+bi) ± (c+di) = (a±c)+(b±d)i\n'
                '실수부끼리, 허수부끼리만 계산.\n'
                '실수와 허수를 한 덩어리로 더하지 않는다.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 3:
          {
            // H-CPX-03 복소수방정식1: 실수·순허수 조건 (한 조건 → 한 미지수 중심)
            final style = rng.nextInt(4);
            String stem, correct, reason;
            List<String> wrongs;

            if (style == 0) {
              // (a+ki)+(m+bi) 가 실수 → b = -k
              final k = rng.nextInt(5) + 1;
              final m = rng.nextInt(6) + 1;
              stem = '(a+${k}i) + ($m+bi) 가 실수가 될 때 b 의 값은?';
              correct = '${-k}';
              wrongs = ['$k', '0', '${-m}'];
              reason =
                  '합 = (a+$m) + ($k+b)i\n'
                  '실수 ⟺ 허수부 0 → $k+b=0 → b=${-k}\n'
                  '(실수부 식은 a를 구하지 않아도 됨)';
            } else if (style == 1) {
              // 합이 순허수 → a = -m
              final k = rng.nextInt(5) + 1;
              final m = rng.nextInt(6) + 1;
              stem = '(a+${k}i) + ($m+bi) 가 순허수(실수부 0)가 될 때 a 의 값은?';
              correct = '${-m}';
              wrongs = ['$m', '0', '${-k}'];
              reason =
                  '합 = (a+$m) + ($k+b)i\n'
                  '순허수 ⟺ 실수부 0 → a+$m=0 → a=${-m}';
            } else if (style == 2) {
              // 차가 실수
              final k = rng.nextInt(5) + 1;
              final m = rng.nextInt(5) + 1;
              stem = '(a+${k}i) − ($m+bi) 가 실수가 될 때 b 의 값은?';
              correct = '$k';
              wrongs = ['${-k}', '0', '$m'];
              reason =
                  '차 = (a−$m) + ($k−b)i\n'
                  '실수 ⟺ $k−b=0 → b=$k';
            } else {
              // 합이 실수 + 실수값 주어짐 → a+b
              final c = rng.nextInt(5) + 1;
              final dKnown = rng.nextInt(5) + 1;
              final sumRe = rng.nextInt(8) + 2;
              final bAns = -dKnown;
              final aAns = sumRe - c;
              stem =
                  '(a+bi) + (${_formatComplex(c, dKnown)}) = $sumRe '
                  '(실수) 일 때 a+b 의 값은?';
              correct = '${aAns + bAns}';
              wrongs = ['${aAns - bAns}', '$aAns', '$bAns'];
              reason =
                  '합 = (a+$c)+(b+$dKnown)i = $sumRe+0i\n'
                  '실수: a+$c=$sumRe → a=$aAns\n'
                  '허수: b+$dKnown=0 → b=$bAns\n'
                  'a+b=${aAns + bAns}';
            }

            if (!used.add(stem)) continue;
            final teaching =
                '복소수방정식1: “합·차가 실수/순허수” 조건\n'
                '· 실수 ⟺ 허수부 = 0\n'
                '· 순허수 ⟺ 실수부 = 0이고 허수부 ≠ 0\n'
                '실수부·허수부를 나누어 식을 세운다.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 11:
          {
            // H-CPX-11 복소수방정식2: 실수부=실수부, 허수부=허수부 연립
            final style = rng.nextInt(5);
            String stem, correct, reason;
            List<String> wrongs;

            if (style == 0) {
              // (a+bi)+(p+qi)=sRe+sIm i → a+b
              final p = rng.nextInt(5) + 1;
              final q = rng.nextInt(5) + 1;
              var a = rng.nextInt(6) - 2;
              var b = rng.nextInt(6) - 2;
              if (b == 0) b = 1;
              final sumRe = a + p;
              final sumIm = b + q;
              final sum = _formatComplex(sumRe, sumIm);
              stem = '(a+bi) + (${_formatComplex(p, q)}) = $sum 일 때 a+b 의 값은?';
              correct = '${a + b}';
              wrongs = ['${a - b}', '${sumRe + sumIm}', '${a + b + 1}'];
              reason =
                  '복소수 같음 ⟺ 실수부 같음 & 허수부 같음\n'
                  '실수: a+$p=$sumRe → a=$a\n'
                  '허수: b+$q=$sumIm → b=$b\n'
                  'a+b=${a + b}';
            } else if (style == 1) {
              // (a+pi)+(q+bi)=s → a
              final p = rng.nextInt(4) + 1;
              final q = rng.nextInt(4) + 1;
              final sRe = rng.nextInt(6) + 3;
              final sIm = rng.nextInt(6) + 1;
              final aAns = sRe - q;
              final bAns = sIm - p;
              stem =
                  '(a+${p}i) + (${q}+bi) = ${_formatComplex(sRe, sIm)} 일 때 '
                  'a 의 값은?';
              correct = '$aAns';
              wrongs = ['$bAns', '$sRe', '${aAns + 1}'];
              reason =
                  '실수부: a+$q=$sRe → a=$aAns\n'
                  '허수부: $p+b=$sIm → b=$bAns\n'
                  '(미지수 2개 → 식 2개: 실수·허수)';
            } else if (style == 2) {
              // 같은 형태 → b
              final p = rng.nextInt(4) + 1;
              final q = rng.nextInt(4) + 1;
              final sRe = rng.nextInt(6) + 3;
              final sIm = rng.nextInt(6) + 1;
              final aAns = sRe - q;
              final bAns = sIm - p;
              stem =
                  '(a+${p}i) + (${q}+bi) = ${_formatComplex(sRe, sIm)} 일 때 '
                  'b 의 값은?';
              correct = '$bAns';
              wrongs = ['$aAns', '$sIm', '${bAns + 1}'];
              reason =
                  '실수부: a+$q=$sRe → a=$aAns\n'
                  '허수부: $p+b=$sIm → b=$bAns';
            } else if (style == 3) {
              // 차: (a+bi)−(p+qi)=s → a,b 후 a−b
              final p = rng.nextInt(4) + 1;
              final q = rng.nextInt(4) + 1;
              var a = rng.nextInt(6) + 1;
              var b = rng.nextInt(5) + 1;
              final sRe = a - p;
              final sIm = b - q;
              final s = _formatComplex(sRe, sIm);
              stem = '(a+bi) − (${_formatComplex(p, q)}) = $s 일 때 a−b 의 값은?';
              correct = '${a - b}';
              wrongs = ['${a + b}', '${sRe - sIm}', '${a - b + 1}'];
              reason =
                  '실수: a−$p=$sRe → a=$a\n'
                  '허수: b−$q=$sIm → b=$b\n'
                  'a−b=${a - b}';
            } else {
              // (a+bi)+(c+di)=p+qi → 둘 다 미지수 형태 다른 배치
              final c0 = rng.nextInt(4) + 1;
              final d0 = rng.nextInt(4) + 1;
              final sRe = rng.nextInt(7) + 2;
              final sIm = rng.nextInt(6) + 1;
              final aAns = sRe - c0;
              final bAns = sIm - d0;
              stem =
                  '(a+bi) + (${_formatComplex(c0, d0)}) = ${_formatComplex(sRe, sIm)}\n'
                  '일 때 a+b 의 값은?';
              correct = '${aAns + bAns}';
              wrongs = ['${aAns - bAns}', '${sRe + sIm}', '$aAns'];
              reason =
                  '① 실수부 방정식: a+$c0=$sRe → a=$aAns\n'
                  '② 허수부 방정식: b+$d0=$sIm → b=$bAns\n'
                  '③ a+b=${aAns + bAns}\n'
                  '한 복소수 등식이 연립 2식으로 갈라짐!';
            }

            if (!used.add(stem)) continue;
            final teaching =
                '복소수방정식2: z₁=z₂ ⟺ 실수부 같음 그리고 허수부 같음\n'
                '미지수 a,b 가 2개여도 실수·허수 두 식으로 연립 가능.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 4:
          {
            // H-CPX-04: 복소수 곱셈 — 객관식
            // (a+bi)(c+di) = (ac−bd)+(ad+bc)i
            int a = rng.nextInt(6) + 1;
            int b;
            do {
              b = rng.nextInt(7) - 3;
            } while (b == 0);
            int c = rng.nextInt(6) + 1;
            int d;
            do {
              d = rng.nextInt(7) - 3;
            } while (d == 0);
            if (rng.nextInt(4) == 0) {
              a = 1;
              b = 1;
              c = 1 + rng.nextInt(4);
              d = rng.nextBool() ? 1 : -1;
            }
            final re = a * c - b * d;
            final im = a * d + b * c;
            final z1 = _formatComplex(a, b);
            final z2 = _formatComplex(c, d);
            final stem = '($z1)($z2) 의 값은?';
            if (!used.add(stem)) continue;
            final correct = _formatComplex(re, im);
            // 오답: i² 부호 실수 / re·im 교환 / 허수 부호 / 실수 부호
            final wrongPool = <String>{
              _formatComplex(a * c + b * d, im), // i²를 +1로 착각
              _formatComplex(im, re), // 실수·허수 교환
              _formatComplex(re, -im), // 허수부 부호 오류
              _formatComplex(-re, im), // 실수부 부호 오류
              _formatComplex(a * c - b * d, a * d - b * c), // 허수 ad−bc
              _formatComplex(a + c, b + d), // 덧셈과 혼동
            }..remove(correct);
            if (wrongPool.length < 3) continue;
            final wrongs = wrongPool.toList()..shuffle(rng);
            final reason =
                '분배법칙: ($z1)($z2)\n'
                '  = $a·$c + $a·(${d}i) + (${b}i)·$c + (${b}i)(${d}i)\n'
                '  = ${a * c} + ${a * d}i + ${b * c}i + ${b * d}i²\n'
                'i² = −1 이므로 ${b * d}i² = ${-b * d}\n'
                '실수부: ${a * c}+(${-b * d}) = $re\n'
                '허수부: ${a * d}+${b * c} = $im\n'
                '→ $correct';
            final teaching =
                'i² = −1\n'
                '(a+bi)(c+di)=(ac−bd)+(ad+bc)i\n'
                '전개 후 i²를 −1로 바꿔 정리하세요.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs.take(3).toList(),
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 13:
          {
            // H-CPX-13 켤레복소수
            final a = rng.nextInt(9) - 4;
            int b;
            do {
              b = rng.nextInt(9) - 4;
            } while (b == 0);
            final style = rng.nextInt(4);
            String stem, correct, reason;
            List<String> wrongs;
            final z = _formatComplex(a, b);
            final conj = _formatComplex(a, -b);
            if (style == 0) {
              stem = '복소수 $z 의 켤레복소수는?';
              correct = conj;
              wrongs = [
                _formatComplex(-a, b),
                _formatComplex(-a, -b),
                _formatComplex(b, a),
              ];
              reason = 'a+bi 의 켤레는 a−bi.\n$z → $conj (허수부 부호만 변경).';
            } else if (style == 1) {
              stem = '($z) + (${conj}) 의 값은?';
              correct = _formatComplex(2 * a, 0);
              wrongs = [
                _formatComplex(0, 2 * b),
                _formatComplex(2 * a, 2 * b),
                '0',
              ];
              reason =
                  'z+z̄ = 2a (실수).\n$z + $conj = ${_formatComplex(2 * a, 0)}.';
            } else if (style == 2) {
              stem = '($z)(${conj}) 의 값은?';
              final prod = a * a + b * b;
              correct = '$prod';
              wrongs = [
                '${-prod}',
                _formatComplex(prod, 0),
                '${a * a - b * b}',
              ];
              reason = 'z·z̄ = a²+b² = $a²+$b² = $prod (실수).';
            } else {
              stem = '다음 중 $z 의 켤레와 같은 것은?';
              correct = conj;
              wrongs = [_formatComplex(-a, -b), _formatComplex(b, -a), z];
              reason = '켤레 = $conj.';
            }
            if (!used.add(stem)) continue;
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint:
                    '켤레: z=a+bi → z̄=a−bi\n'
                    'z+z̄=2a, z−z̄=2bi, z·z̄=a²+b²≥0',
              ),
            );
            break;
          }
        case 14:
          {
            // H-CPX-14 나눗셈
            int a = rng.nextInt(5) + 1;
            int b;
            do {
              b = rng.nextInt(5) - 2;
            } while (b == 0);
            int c = rng.nextInt(4) + 1;
            int d;
            do {
              d = rng.nextInt(5) - 2;
            } while (d == 0);
            // 결과가 간단한 정수가 되도록 종종 특수 케이스
            if (rng.nextBool()) {
              a = 1;
              b = 1;
              c = 1;
              d = -1; // (1+i)/(1−i)=i
            }
            final den = c * c + d * d;
            if (den == 0) continue;
            final reNum = a * c + b * d;
            final imNum = b * c - a * d;
            // 약분 가능하면 기약
            int g = den.gcd(reNum.abs()).gcd(imNum.abs());
            if (g == 0) g = 1;
            final re = reNum ~/ g;
            final im = imNum ~/ g;
            final denR = den ~/ g;
            final z1 = _formatComplex(a, b);
            final z2 = _formatComplex(c, d);
            final stem = '($z1) ÷ ($z2) = ?';
            String correct;
            if (denR == 1) {
              correct = _formatComplex(re, im);
            } else if (im == 0) {
              correct = re == 0 ? '0' : '$re/$denR';
            } else if (re == 0) {
              correct = im == 1
                  ? 'i/$denR'
                  : im == -1
                  ? '-i/$denR'
                  : '${im}i/$denR';
            } else {
              // (re+im i)/denR
              correct = '(${_formatComplex(re, im)})/$denR';
            }
            // 오답 풀
            final wrongs = <String>[
              _formatComplex(a * c - b * d, a * d + b * c), // 곱과 혼동
              _formatComplex(re, -im),
              denR == 1
                  ? _formatComplex(im, re)
                  : '(${_formatComplex(im, re)})/$denR',
            ];
            if (!used.add(stem)) continue;
            final reason =
                '분모 켤레 $z2 의 켤레 ${_formatComplex(c, -d)} 를 곱한다.\n'
                '분자: ($z1)(${_formatComplex(c, -d)}) = ${_formatComplex(reNum, imNum)}\n'
                '분모: $c²+$d²=$den\n'
                '→ $correct';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint:
                    '나눗셈: z/w = z·w̄/(w·w̄)\n'
                    '분모 = |w|² (실수). w≠0.',
              ),
            );
            break;
          }
        case 15:
          {
            // H-CPX-15 절댓값
            final style = rng.nextInt(4);
            String stem, correct, reason;
            List<String> wrongs;
            if (style == 0) {
              final triples = [
                [3, 4, 5],
                [5, 12, 13],
                [8, 15, 17],
                [7, 24, 25],
                [20, 21, 29],
              ];
              final t = triples[rng.nextInt(triples.length)];
              final a = t[0];
              final b = rng.nextBool() ? t[1] : -t[1];
              final r = t[2];
              final z = _formatComplex(a, b);
              stem = '|$z| 의 값은?';
              correct = '$r';
              wrongs = ['${a + b.abs()}', '${a * a + b * b}', '$a'];
              reason = '|a+bi|=√(a²+b²)=√(${a * a}+${b * b})=√${r * r}=$r.';
            } else if (style == 1) {
              final k = rng.nextInt(8) + 1;
              stem = '|${k}i| 의 값은?';
              correct = '$k';
              wrongs = ['0', '$k i', '${-k}'];
              reason = '|0+${k}i|=√(0+$k²)=$k.';
            } else if (style == 2) {
              final a = rng.nextInt(9) + 1;
              stem = '실수 $a 에 대해 |$a| 과 |$a+0i| 는?';
              correct = '같다 (둘 다 $a)';
              wrongs = ['|$a| 이 더 크다', '복소수 절댓값이 더 크다', '비교할 수 없다'];
              reason = '실수 a 의 절댓값과 |a+0i|=√(a²)=|a| 는 같다.';
            } else {
              final a = 3 + rng.nextInt(4);
              final b = 4;
              final z = _formatComplex(a, b);
              final conj = _formatComplex(a, -b);
              stem = '|$z| 과 |$conj| 의 관계는?';
              correct = '같다';
              wrongs = ['|$z| 이 더 크다', '|$conj| 이 더 크다', '합이 0'];
              reason = '|z̄|=|z|. 둘 다 √(a²+b²).';
            }
            if (!used.add(stem)) continue;
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint:
                    '|z|=√(a²+b²), |z|²=z·z̄\n'
                    '|z̄|=|z|, |zw|=|z||w|',
              ),
            );
            break;
          }
        case 12:
          {
            // H-CPX-12: 제곱의 양·음 → 순실수/순허수, 비실수는 양음 없음
            final style = rng.nextInt(6);
            String stem, correct, reason;
            List<String> wrongs;
            final teaching =
                'z²>0(양수) → z는 0 아닌 순실수\n'
                'z²<0(음수) → z는 0 아닌 순허수\n'
                '실수가 아닌 복소수는 양수도 음수도 아님.';

            if (style == 0) {
              // (ki)² 계산 → 음수
              final k = rng.nextInt(5) + 2; // 2~6
              final z = _formatComplex(0, k);
              stem = '($z)² 의 값은?';
              correct = '${-k * k}';
              wrongs = ['${k * k}', '${k}i', '${-k}i'];
              reason =
                  '($z)² = ${k}i · ${k}i = ${k * k} i² = ${k * k}(−1) = ${-k * k}\n'
                  '순허수의 제곱은 (0이 아니면) 음수인 실수.';
            } else if (style == 1) {
              // (−ki)² 도 음수
              final k = rng.nextInt(5) + 2;
              final z = _formatComplex(0, -k);
              stem = '($z)² 의 값은?';
              correct = '${-k * k}';
              wrongs = ['${k * k}', '${k}i', '$k'];
              reason =
                  '($z)² = (−${k}i)² = ${k * k} i² = ${-k * k}\n'
                  '허수부 부호와 관계없이 순허수 제곱은 음수(또는 0).';
            } else if (style == 2) {
              // z² = 양수 → z의 성질
              final p = [4, 9, 16, 25, 36][rng.nextInt(5)];
              stem = '복소수 z 에 대해 z² = $p (양수)일 때, z 에 대한 설명으로 알맞은 것은?';
              correct = 'z는 0이 아닌 순실수이다';
              wrongs = [
                'z는 0이 아닌 순허수이다',
                'z는 실수부가 0이 아닌 복소수이다',
                'z는 양수이다 (허수 포함 가능)',
              ];
              reason =
                  'z=a+bi 이면 z²=(a²−b²)+2abi\n'
                  'z²이 실수이려면 2ab=0 → a=0 또는 b=0\n'
                  'a=0이면 z²=−b²≤0 이므로 양수가 될 수 없음\n'
                  '∴ b=0, a≠0 → 순실수 (실제로 a=±√$p)';
            } else if (style == 3) {
              // z² = 음수 → 순허수
              final neg = [-4, -9, -16, -25, -36][rng.nextInt(5)];
              stem = '복소수 z 에 대해 z² = $neg (음수)일 때, z 에 대한 설명으로 알맞은 것은?';
              correct = 'z는 0이 아닌 순허수이다';
              wrongs = ['z는 0이 아닌 순실수이다', 'z는 음수이다', 'z는 실수부와 허수부가 모두 0이 아니다'];
              reason =
                  'z²이 실수이려면 a=0 또는 b=0\n'
                  'b=0이면 z²=a²≥0 이므로 음수가 될 수 없음\n'
                  '∴ a=0, b≠0 → 순허수 (z=±√${-neg} i)';
            } else if (style == 4) {
              // 비실수 복소수는 양/음 아님
              final a = rng.nextInt(4) + 1;
              final b = rng.nextInt(4) + 1;
              final signB = rng.nextBool() ? 1 : -1;
              final z = _formatComplex(a, signB * b);
              stem = '복소수 $z 는 양수인가, 음수인가?';
              correct = '양수도 음수도 아니다';
              wrongs = [
                '양수이다',
                '음수이다',
                signB > 0 ? '허수부가 양수이므로 양수이다' : '허수부가 음수이므로 음수이다',
              ];
              reason =
                  '$z 는 실수가 아니다 (허수부 ≠ 0).\n'
                  '양수·음수는 실수에 대해서만 정의된다.\n'
                  '허수부의 부호와 관계없이 양수도 음수도 아니다.';
            } else {
              // 순허수 자체도 양/음 아님 (실수가 아님)
              final k = rng.nextInt(5) + 1;
              final sign = rng.nextBool() ? 1 : -1;
              final z = _formatComplex(0, sign * k);
              stem = '순허수 $z 는 양수인가, 음수인가?';
              correct = '양수도 음수도 아니다 (실수가 아님)';
              wrongs = [
                sign > 0 ? '양수이다' : '음수이다',
                '실수 중에서 0이다',
                '제곱이 음수이므로 음수이다',
              ];
              reason =
                  '$z 는 실수가 아닌 순허수이다.\n'
                  '양수·음수라는 말은 실수에 대해서만 사용한다.\n'
                  '(참고: ($z)² = ${-k * k} 은 음수인 실수이지만, $z 자체는 음수가 아님)';
            }

            if (!used.add(stem)) continue;
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 5:
          {
            // 응용1 i^n 추론 (주기성 이용, n≤2000)
            final exp = 5 + rng.nextInt(1995);
            final mod = exp % 4;
            String correct;
            if (mod == 0)
              correct = '1';
            else if (mod == 1)
              correct = 'i';
            else if (mod == 2)
              correct = '-1';
            else
              correct = '-i';
            final stem = 'i${mmSup(exp)} = ?';
            var wrongs = [
              'i',
              '-1',
              '-i',
              '1',
            ].where((w) => w != correct).toList();
            while (wrongs.length < 3) {
              wrongs.add(
                (wrongs.length == 0 ? 'i' : (wrongs.length == 1 ? '-1' : '-i')),
              );
            } // avoid '0' pad for scalar
            final reason = 'i의 거듭제곱은 4주기. $exp mod 4 = $mod 이므로 $correct.';
            final teaching = '큰 n도 n%4로 환원! 주기성(i⁴=1)을 이용한 추론의 핵심.';
            if (!used.add(stem)) continue;
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 6:
          {
            // 응용2 i + i^2 + … + i^n 합 (기하급수 + 주기)
            final n = 4 + rng.nextInt(40); // 4~43
            // compute sum using loop (re,im int)
            int sre = 0, sim = 0;
            int cre = 0, cim = 1; // i¹ = i
            for (int k = 1; k <= n; k++) {
              sre += cre;
              sim += cim;
              final nre = -cim;
              final nim = cre;
              cre = nre;
              cim = nim;
            }
            final correct = _formatComplex(sre, sim);
            final stem = 'i + i² + ⋯ + i${mmSup(n)} = ?';
            final wrongs = [
              _formatComplex(sre + 1, sim),
              _formatComplex(sre, sim + 1),
              _formatComplex(sre - 1, sim),
            ];
            final reason =
                '4개씩 합=0 (i-1-i+1). n=$n (${n ~/ 4} full + r=${n % 4} prefix). prefix 합은 주기 따름.';
            final teaching = '기하급수 합 공식 또는 주기 이용. 4항 주기 합 0을 활용하면 큰 n도 쉽게.';
            if (!used.add(stem)) continue;
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 7:
          {
            // 응용3 k·i^k 합 (가중합, 주기성)
            final n = 4 + rng.nextInt(97); // 4~100 , ~97 variants >>50 for pool
            // compute weighted sum: sum k * i^k
            int sre = 0, sim = 0;
            int cre = 0, cim = 1; // i¹ = i
            for (int k = 1; k <= n; k++) {
              sre += k * cre;
              sim += k * cim;
              final nre = -cim;
              final nim = cre;
              cre = nre;
              cim = nim;
            }
            final correct = _formatComplex(sre, sim);
            // 마지막 항의 지수는 문자 n이 아니라 실제 수(위첨자)로 쓴다 (예: 10·i¹⁰)
            final stem = '1·i + 2·i² + ⋯ + $n·i${_expSup(n)} = ?';
            if (!used.add(stem)) continue;
            final wrongs = [
              _formatComplex(sre + 1, sim),
              _formatComplex(sre, sim + 1),
              _formatComplex(sre - 1, sim),
            ];
            final reason =
                '4주기 가중합. n=$n (${n ~/ 4} full + r=${n % 4} prefix). prefix 합은 주기 따름. 결과 $correct.';
            final teaching = '주기성 + 계수 가중. 4항 주기 합 계산 후 prefix. 고난도 추론.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 8:
          {
            // 복소수와 고차방정식 (H-CPX-08)
            // 삼차 + 사차방정식. 4차방정식 추가.
            // 4차: 첫번째 방법 0이 되는 x 찾기 (유리근). 정수 근 보이지 않는 경우 (x²+p x +q)(x² + r x + s) 계수비교.
            if (rng.nextBool()) {
              // 삼차 (기존 확대)
              final rr = rng.nextInt(11) - 5; // -5 ~ 5
              final mm = rng.nextInt(7) - 3; // -3 ~ 3
              final nn = 1 + rng.nextInt(5); // 1 ~ 5
              final ss = -2 * mm;
              final tt = mm * mm + nn * nn;
              final b2 = ss - rr;
              final b1 = tt - rr * ss;
              final b0 = -rr * tt;
              final variant = rng.nextInt(3);
              String x3 = 'x³';
              String x2term = b2 == 0
                  ? ''
                  : (b2 > 0 ? ' + ${b2}x²' : ' - ${-b2}x²');
              String xterm = b1 == 0
                  ? ''
                  : (b1 > 0 ? ' + ${b1}x' : ' - ${-b1}x');
              String constTerm = b0 == 0
                  ? ''
                  : (b0 > 0 ? ' + ${b0}' : ' - ${-b0}');
              String poly = x3 + x2term + xterm + constTerm;
              String stem, correct, reason;
              if (variant == 0) {
                stem = '$poly = 0 의 한 허수근은? (r=${rr})';
                correct = _formatComplex(mm, nn);
                reason =
                    '3차방정식은 실수근 r=${rr} 하나. 조립제법:\n' +
                    '${rr} | 1  ${b2}  ${b1}  ${b0}\n' +
                    '   |     ${rr}   ...\n' +
                    '→ (x-${rr})(x² + ${ss}x + ${tt})=0\n' +
                    '이차식: ${mm} ± ${nn}i.';
              } else if (variant == 1) {
                stem = '$poly = 0 의 한 허수근은?';
                correct = _formatComplex(mm, nn);
                reason =
                    '계수비교 (x-${rr})(x² + ${ss}x + ${tt}) 로 분리. 이차식에서 허근 ${mm} ± ${nn}i.';
              } else {
                stem = '$poly = 0 의 실수근은?';
                correct = '$rr';
                reason = '3차방정식 실수근은 r=${rr}. (조립제법이나 대입으로 찾음)';
              }
              if (!used.add(stem)) continue;
              final wrongs = variant == 2
                  ? ['${rr + 1}', '${rr - 1}', '${rr + 2}']
                  : [
                      _formatComplex(mm + 1, nn),
                      _formatComplex(mm, nn + 1),
                      _formatComplex(mm - 1, nn),
                    ];
              final teaching = '삼차방정식: 실수근 1개 (조립제법 or 계수비교) → (x-r)(이차) → 허근.';
              problems.add(
                _makeHighComplexMc(
                  stem,
                  correct,
                  wrongs,
                  reason,
                  teachingHint: teaching,
                ),
              );
            } else {
              // 4차방정식: 두 이차식으로 (no rational root visible)
              // (x² + p x + q)(x² + r x + s)
              // choose with complex roots: for first, real part m, imag n>0
              final m = rng.nextInt(5) - 2; // -2~2
              final n = 1 + rng.nextInt(3); //1~3
              final k = rng.nextInt(5) - 2;
              final l = 1 + rng.nextInt(3);
              final p = -2 * m;
              final q = m * m + n * n;
              final rr_ = -2 * k; // r is keyword
              final s = k * k + l * l;
              // expand
              final c3 = p + rr_;
              final c2 = q + s + p * rr_;
              final c1 = p * s + q * rr_;
              final c0 = q * s;
              // stem formatting
              String x4 = 'x⁴';
              String x3t = c3 == 0
                  ? ''
                  : (c3 > 0 ? ' + ${c3}x³' : ' - ${-c3}x³');
              String x2t = c2 == 0
                  ? ''
                  : (c2 > 0 ? ' + ${c2}x²' : ' - ${-c2}x²');
              String x1t = c1 == 0 ? '' : (c1 > 0 ? ' + ${c1}x' : ' - ${-c1}x');
              String ct = c0 == 0 ? '' : (c0 > 0 ? ' + ${c0}' : ' - ${-c0}');
              String poly4 = x4 + x3t + x2t + x1t + ct;
              final variant = rng.nextInt(2);
              String stem, correct, reason;
              if (variant == 0) {
                stem = '$poly4 = 0 의 한 허수근은?';
                correct = _formatComplex(m, n);
                reason =
                    '4차방정식: 유리근 없음. (x² + ${p}x + ${q})(x² + ${rr_}x + ${s})=0 가정, 계수 비교로 p,q,r,s 확인 후 각 이차에서 근 ${m} ± ${n}i.';
              } else {
                stem = '$poly4 = 0 의 한 허수근은? (0이 되는 x 먼저 찾기 시도)';
                correct = _formatComplex(m, n);
                reason =
                    '4차: 먼저 0이 되는 정수 x 테스트 (유리근). 없으면 계수비교 (두 이차식)로 ${m} ± ${n}i 구함.';
              }
              if (!used.add(stem)) continue;
              final wrongs = [
                _formatComplex(m + 1, n),
                _formatComplex(m, n + 1),
                _formatComplex(m - 1, n),
              ];
              final teaching = '4차방정식: 0이 되는 x 찾기(첫 방법) 또는 계수비교로 두 이차 분해 → 허근.';
              problems.add(
                _makeHighComplexMc(
                  stem,
                  correct,
                  wrongs,
                  reason,
                  teachingHint: teaching,
                ),
              );
            }
            break;
          }
        case 9:
          {
            // H-CPX-09: 복소수근을 이용한 이차방정식의 계수 구하기 (새 잎)
            // a,b,c 중 일부 + 복소수근(켤레쌍) 이용 → sum=2p=-b/a , product=p²+q² = c/a 로 나머지 계수 구함
            final p = rng.nextInt(4) + 1; // 실수부 1~4
            final q = rng.nextInt(3) + 1; // 허수부 1~3 (0 피함)
            final aa = rng.nextInt(3) + 1; // a=1,2,3
            final v = rng.nextInt(3);
            String stem, correct, reason;
            List<String> wrongs;
            if (v == 0) {
              // a + 한 근(p+qi) → b 구하기 (sum 이용)
              stem =
                  '${aa}x² + b x + c = 0 (a=${aa}) 의 한 근이 ' +
                  _formatComplex(p, q) +
                  ' 일 때 b의 값은?';
              final sumRoots = 2 * p;
              final bb = -aa * sumRoots;
              correct = '$bb';
              reason =
                  '실수 계수 이차방정식의 근이 켤레쌍일 때, 근의 합 = 2p = -b/a 이므로 b = -a × 2p = $bb.';
              wrongs = [
                '${-sumRoots}', // a를 무시
                '${aa * sumRoots}', // 부호 오류
                '${-aa * p}', // 2p 대신 p
              ];
            } else if (v == 1) {
              // a + 한 근 → c 구하기 (product 이용)
              stem =
                  '${aa}x² + b x + c = 0 (a=${aa}) 의 한 근이 ' +
                  _formatComplex(p, q) +
                  ' 일 때 c의 값은?';
              final prod = p * p + q * q;
              final cc = aa * prod;
              correct = '$cc';
              reason = '근의 곱 = p² + q² = c/a 이므로 c = a × (p² + q²) = $cc.';
              wrongs = [
                '$prod', // a 무시
                '${aa * (p * p - q * q)}', // + 대신 -
                '${aa * p * q}', // 곱셈 실수
              ];
            } else {
              // a + c + 한 근 → b 구하기 (sum 이용, product로 확인)
              final prod = p * p + q * q;
              final cc = aa * prod;
              stem =
                  '${aa}x² + b x + ${cc} = 0 (a=${aa}, c=${cc}) 의 한 근이 ' +
                  _formatComplex(p, q) +
                  ' 일 때 b의 값은?';
              final sumRoots = 2 * p;
              final bb = -aa * sumRoots;
              correct = '$bb';
              reason = 'c/a = p² + q² 로 근 확인 후, 2p = -b/a 로 b = -a × 2p = $bb.';
              wrongs = ['${-sumRoots}', '${aa * sumRoots}', '${-aa * p}'];
            }
            if (!used.add(stem)) continue;
            final teaching =
                '복소수근 α = p + qi (켤레 p - qi)의 합 2p = -b/a, 곱 p²+q² = c/a. 일부 계수(a,c 등)와 근 정보를 주고 나머지 계수(b 또는 c)를 구하는 문제. 항상 켤레쌍임을 이용하세요.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        case 10:
          {
            // H-CPX-10: 복소수와 유리식 (무리화/유리화 분모)
            // rationalize denom with imag using conjugate (합차공식). (a+bi)/(c+di) -> [(a+bi)(c-di)] / (c²+d²)
            // 무리수와 마찬가지로 허수 분모는 통분 불편 → 실수 분모로 변환 필요.
            String stem, correct, reason;
            List<String> wrongs;
            int a, b, c, d, den;
            String stemBase;
            int attemptsInner = 0;
            do {
              a = rng.nextInt(5) + 1;
              b = rng.nextInt(5) + 1;
              c = rng.nextInt(5) + 1;
              d = rng.nextInt(5) + 1;
              // variety: sometimes pure imag num or denom (but keep den>1)
              if (rng.nextInt(4) == 0) {
                a = 0;
                b = rng.nextInt(4) + 1;
              }
              if (rng.nextInt(4) == 0) {
                c = 0;
                d = rng.nextInt(4) + 1;
              }
              if (a == 0 && b == 0) {
                a = 1;
                b = 1;
              }
              if (c == 0 && d == 0) {
                c = 1;
                d = 1;
              }
              den = c * c + d * d;
              stemBase =
                  '(' +
                  _formatComplex(a, b) +
                  ')/(' +
                  _formatComplex(c, d) +
                  ')';
              attemptsInner++;
            } while ((den <= 1 || used.contains(stemBase)) &&
                attemptsInner < 30);
            final numRe = a * c + b * d;
            final numIm = b * c - a * d;
            final numStr = _formatComplex(numRe, numIm);
            // show (num)/den ; rare pure-real-num gives e.g. (8)/32 but correct and uniform
            stem =
                '(' +
                _formatComplex(a, b) +
                ')/(' +
                _formatComplex(c, d) +
                ') = ? (유리화)';
            correct = '($numStr)/$den';
            wrongs = [
              '(${_formatComplex(numRe + 1, numIm)})/$den',
              '(${_formatComplex(numRe, numIm + 1)})/$den',
              '(${_formatComplex(numRe - 1, numIm)})/$den',
            ];
            reason =
                '분모 허수 제거 (합차공식): (' +
                _formatComplex(c, d) +
                ')(' +
                _formatComplex(c, -d) +
                ') = ' +
                den.toString() +
                ' (실수). 결과 ' +
                correct +
                '.';
            if (!used.add(stem)) continue;
            final teaching =
                '복소수와 유리식: 분모에 있는 허수를 합차공식을 이용해 실수인 분모로 바꾸는 무리화(유리화). 무리수와 마찬가지로 허수의 분모는 실수와 같이 있는 구조에서는 통분이 불편하므로 실수인 분모로 변환이 필요합니다.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                wrongs,
                reason,
                teachingHint: teaching,
              ),
            );
            break;
          }
        default:
          {
            // n >8 or unknown
            final stem = 'i² = ?';
            final correct = '-1';
            if (!used.add(stem)) continue;
            final teaching =
                'i² = -1 은 i=√(-1) 정의에서 바로 나오는 기본 성질입니다. 모든 복소수 계산의 출발점.';
            problems.add(
              _makeHighComplexMc(
                stem,
                correct,
                ['1', 'i', '0'],
                'i² = -1 기본.',
                teachingHint: teaching,
              ),
            );
            break;
          }
      }
    }
    return problems;
  }

  MathProblem _makeHighComplexMc(
    String stem,
    String correct,
    List<String> wrongsIn,
    String reason, {
    String? teachingHint,
  }) {
    final ws = <String>[];
    final seen = <String>{correct};
    for (final w in wrongsIn) {
      if (!seen.contains(w)) {
        ws.add(w);
        seen.add(w);
      }
    }
    var pad = 1;
    while (ws.length < 3) {
      String p;
      if (correct.contains('i')) {
        // 복소수형 오답 fallback (err 절대 노출 금지): 간단한 변형
        final sign = pad % 2 == 0 ? '+' : '-';
        p = '${pad}${sign}${pad + 1}i';
      } else {
        p = '${(pad * 10 + 1)}';
      }
      if (!seen.contains(p)) {
        ws.add(p);
        seen.add(p);
      }
      pad++;
      if (pad > 10) break; // safety
    }
    // shuffle options so correct not always 1 (MC 공정성). seed로 deterministic.
    final opts = [correct, ...ws];
    final rng = Random(stem.hashCode ^ correct.hashCode); // 매번 다른 shuffle
    opts.shuffle(rng);
    final ansIdx = opts.indexOf(correct) + 1;
    final q =
        '$stem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
    return MathProblem(
      question: q,
      answer: '$ansIdx',
      explanation: DualPaneText.encode('정답 $correct', reason.trim()),
      hint:
          teachingHint, // 초반 5문제( problemIndex <5 )에 solution hint popup / 탭으로 친절한 개념 설명 제공 (체크리스트 5번)
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
    );
  }

  List<MathProblem> _generateHighMatrix(String levelId, int count) {
    final suffix = levelId.substring('H-MAT-'.length);
    final n = int.tryParse(suffix) ?? 1;
    final baseSeed = levelId.hashCode;
    final raw = List.generate(count * 8, (i) {
      final rng = Random(baseSeed + i * 31);
      final a = _matrix2x2(rng);
      final b = _matrix2x2(rng);
      switch (n) {
        case 1:
          return _matrixDefinitionProblem(rng, a);
        case 2:
          return _matrixAddSubProblem(rng, a, b);
        case 3:
          return _matrixMultiplicationProblem(rng, a, b);
        case 4:
          return _matrixScalarProblem(rng, a, b);
        case 5:
          return _matrixZeroIdentityProblem(rng, a);
        case 6:
          return _matrixPowerProblem(rng);
        case 7:
          return _matrixFormulaProblem(rng);
        case 8:
          return _matrixEquationProblem(rng, a, b);
        case 9:
          return _matrixSystemDetProblem(rng);
        default:
          return _matrixInverseProductProblem(rng);
      }
    });
    return _uniqueByStem(raw, count);
  }

  /// 행렬 주관식 공통 (필기·키패드, 번호 보기 없음). 해설은 dual.
  MathProblem _matrixSubjective(
    String question,
    String answer,
    String explanation, {
    String? hint,
  }) {
    final dualExpl = DualPaneText.tryParse(explanation) != null
        ? explanation
        : DualPaneText.encode('정답 $answer', explanation.trim());
    return MathProblem(
      question: question,
      answer: answer,
      explanation: dualExpl,
      hint: hint,
      symbols: const ['-'],
      horizontalLayout: true,
    );
  }

  /// H-MAT-08: kX+B=C → X 한 칸·합
  MathProblem _matrixEquationProblem(Random rng, List<int> x, List<int> b) {
    final k = 2 + rng.nextInt(3);
    final c = _addMatrix(_scaleMatrix(x, k), b);
    final row = rng.nextInt(2);
    final col = rng.nextInt(2);
    final idx = row * 2 + col;
    final kind = rng.nextInt(3);
    if (kind == 0) {
      return _matrixSubjective(
        '${k}X + B = C 이고\n'
            'B=${_matrixText(b)}\n'
            'C=${_matrixText(c)}\n'
            '일 때 X의 (${row + 1},${col + 1}) 성분은?',
        '${x[idx]}',
        'X=(C−B)/$k → (${c[idx]}−${b[idx]})÷$k=${x[idx]}.',
        hint: 'kX+B=C → X=(C−B)/k (자리마다).',
      );
    }
    if (kind == 1) {
      final s = x[0] + x[1] + x[2] + x[3];
      return _matrixSubjective(
        '${k}X + B = C 이고\n'
            'B=${_matrixText(b)}\n'
            'C=${_matrixText(c)}\n'
            '일 때 X의 네 수 합은?',
        '$s',
        '합(X)=(합C−합B)/$k=$s.',
        hint: '합도 같은 규칙으로 나눌 수 있습니다.',
      );
    }
    return _matrixSubjective(
      '${k}X + B = C 이고\n'
          'B=${_matrixText(b)}\n'
          'C=${_matrixText(c)}\n'
          '일 때 X의 왼쪽 위+오른쪽 아래 합은?',
      '${x[0] + x[3]}',
      'X 왼쪽 위=${x[0]}, 오른쪽 아래=${x[3]}, 합=${x[0] + x[3]}.',
      hint: 'kX+B=C → X=(C−B)/k.',
    );
  }

  /// H-MAT-09: 연립 → 계수행렬의 ad−bc (고등: det 기호 미사용)
  MathProblem _matrixSystemDetProblem(Random rng) {
    final coef = _invertibleMatrix(rng);
    final p = rng.nextInt(11) - 5;
    final q = rng.nextInt(11) - 5;
    String term(int c, String v, {required bool first}) {
      if (c == 0) return '';
      if (c == 1) return first ? v : '+ $v';
      if (c == -1) return first ? '-$v' : '- $v';
      if (c > 0) return first ? '$c$v' : '+ $c$v';
      return first ? '$c$v' : '- ${-c}$v';
    }

    String line(int a, int b, int rhs) {
      final t1 = term(a, 'x', first: true);
      final t2 = term(b, 'y', first: t1.isEmpty);
      var left = [t1, t2].where((t) => t.isNotEmpty).join(' ');
      left = left.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (left.startsWith('+ ')) left = left.substring(2);
      if (left.isEmpty) left = '0';
      return '$left = $rhs';
    }

    final eq1 = line(coef[0], coef[1], p);
    final eq2 = line(coef[2], coef[3], q);
    final d = coef[0] * coef[3] - coef[1] * coef[2];
    final kind = rng.nextInt(2);
    if (kind == 0) {
      return _matrixSubjective(
        '연립방정식\n$eq1\n$eq2\n'
            '의 계수행렬 A에서 ad−bc 의 값은?',
        '$d',
        'A=${_matrixText(coef)}, ad−bc=$d.',
        hint: '계수행렬은 x·y 계수만 모은 2×2. ad−bc를 구하세요.',
      );
    }
    return _matrixSubjective(
      '연립방정식\n$eq1\n$eq2\n'
          '계수행렬 A=${_matrixText(coef)}\n'
          '일 때 ad−bc 의 값은?',
      '$d',
      'ad−bc=${coef[0]}·${coef[3]}−${coef[1]}·${coef[2]}=$d.\n'
          '${d != 0 ? 'ad−bc≠0 → 유일해' : 'ad−bc=0 → 유일해 보장 안 됨'}.',
      hint: 'ad−bc ≠ 0 ⇔ 유일해.',
    );
  }

  /// H-MAT-10: AA⁻¹=I → I의 수·합 (쉬운 위치 표현)
  MathProblem _matrixInverseProductProblem(Random rng) {
    final a = _invertibleMatrix(rng);
    final kind = rng.nextInt(5);
    final leftInv = rng.nextBool();
    final prod = leftInv ? 'A⁻¹A' : 'AA⁻¹';
    final row = rng.nextInt(2) + 1;
    final col = rng.nextInt(2) + 1;
    final iEntry = row == col ? 1 : 0;
    String pos(int r, int c) {
      if (r == 1 && c == 1) return '왼쪽 위';
      if (r == 1 && c == 2) return '오른쪽 위';
      if (r == 2 && c == 1) return '왼쪽 아래';
      return '오른쪽 아래';
    }

    late String stem;
    late String correct;
    late String reason;

    switch (kind) {
      case 0:
        stem =
            'A=${_matrixText(a)} (ad−bc≠0) 일 때\n'
            '($prod)의 네 수를 모두 더한 값은?';
        correct = '2';
        reason = '$prod=I → 합 1+0+0+1=2.';
      case 1:
        stem =
            'A=${_matrixText(a)} (ad−bc≠0) 일 때\n'
            '($prod)의 ${pos(row, col)} 수($row,$col)는?';
        correct = '$iEntry';
        reason = '$prod=I → ${pos(row, col)}=$iEntry.';
      case 2:
        stem =
            'A=${_matrixText(a)} (ad−bc≠0) 일 때\n'
            '($prod)의 왼쪽 위+오른쪽 아래 합은?';
        correct = '2';
        reason = '$prod=I → 1+1=2.';
      case 3:
        stem =
            'A=${_matrixText(a)} (ad−bc≠0) 일 때\n'
            '($prod)의 1행 두 수의 합은?';
        correct = '1';
        reason = 'I 1행 (1,0) 합=1.';
      default:
        stem =
            'A=${_matrixText(a)} (ad−bc≠0) 일 때\n'
            '($prod)의 오른쪽 위+왼쪽 아래 합은?';
        correct = '0';
        reason = 'I에서 그 두 칸 0+0=0.';
    }
    return _matrixSubjective(
      stem,
      correct,
      reason,
      hint: 'A A⁻¹=I. 결과는 단위행렬 I의 수를 읽으세요.',
    );
  }

  List<int> _matrix2x2(Random rng) {
    while (true) {
      final values = List.generate(4, (_) => rng.nextInt(9) - 4);
      if (values.any((v) => v != 0)) return values;
    }
  }

  List<int> _invertibleMatrix(Random rng) {
    while (true) {
      final values = _matrix2x2(rng);
      if (values[0] * values[3] - values[1] * values[2] != 0) return values;
    }
  }

  // 기본적인 행렬 표기법 (고등 수학 교과서 스타일, 일반 수학적 표현)
  // 문자열로는 '( a  b )\n( c  d )' 사용 (데이터/JSON/MC 호환).
  // 렌더 시 MathExpressionDisplay + Matrix2xDisplay 가 2x2 표 + 좌우 괄호로 자동 변환.
  String _matrixText(List<int> m) =>
      '( ${m[0]}  ${m[1]} )\n( ${m[2]}  ${m[3]} )';

  String _matrixTextFromLabels(List<String> labels) =>
      '( ${labels[0]}  ${labels[1]} )\n( ${labels[2]}  ${labels[3]} )';

  List<int> _addMatrix(List<int> left, List<int> right) =>
      List.generate(4, (i) => left[i] + right[i]);

  List<int> _subMatrix(List<int> left, List<int> right) =>
      List.generate(4, (i) => left[i] - right[i]);

  List<int> _scaleMatrix(List<int> matrix, int scalar) =>
      List.generate(4, (i) => matrix[i] * scalar);

  MathProblem _matrixDefinitionProblem(Random rng, List<int> a) {
    final variant = rng.nextInt(3);
    if (variant == 0) {
      final row = 1 + rng.nextInt(2);
      final col = 1 + rng.nextInt(2);
      final idx = (row - 1) * 2 + (col - 1);
      return _matrixSubjective(
        'A=${_matrixText(a)} 일 때 a$row$col의 값은?',
        '${a[idx]}',
        'a$row$col는 $row행 $col열의 성분입니다. 따라서 ${a[idx]}입니다.',
      );
    }
    if (variant == 1) {
      return _matrixSubjective(
        'A=${_matrixText(a)} 는 몇 행 행렬인가?',
        '2',
        '가로줄이 행입니다. A는 두 줄로 되어 있으므로 2행입니다.',
      );
    }
    return _matrixSubjective(
      'A=${_matrixText(a)} 는 몇 열 행렬인가?',
      '2',
      '세로줄이 열입니다. 각 행에 성분이 두 개 있으므로 2열입니다.',
    );
  }

  MathProblem _matrixAddSubProblem(Random rng, List<int> a, List<int> b) {
    final useAdd = rng.nextBool();
    final result = useAdd ? _addMatrix(a, b) : _subMatrix(a, b);
    final row = rng.nextInt(2);
    final col = rng.nextInt(2);
    final idx = row * 2 + col;
    final op = useAdd ? '+' : '-';
    return _matrixSubjective(
      'A=${_matrixText(a)}, B=${_matrixText(b)} 일 때 (A $op B)의 (${row + 1},${col + 1}) 성분은?',
      '${result[idx]}',
      '행렬의 덧셈·뺄셈은 같은 위치끼리 계산합니다. ${a[idx]} $op ${b[idx]} = ${result[idx]}',
    );
  }

  MathProblem _matrixMultiplicationProblem(
    Random rng,
    List<int> a,
    List<int> b,
  ) {
    final row = rng.nextInt(2);
    final col = rng.nextInt(2);
    final value = a[row * 2] * b[col] + a[row * 2 + 1] * b[col + 2];
    return _matrixSubjective(
      'A=${_matrixText(a)}, B=${_matrixText(b)} 일 때 행렬의 곱 (A×B)의 (${row + 1},${col + 1}) 성분은?',
      '$value',
      '${row + 1}행과 ${col + 1}열을 곱해 더합니다. ${a[row * 2]}×${b[col]} + ${a[row * 2 + 1]}×${b[col + 2]} = $value',
    );
  }

  /// H-MAT-04: 실수배 kA, kA±B, 단위행렬 kE를 더하거나 곱한 성분, kA의 성분 합 (주관식).
  /// 2026-12-11: 2022 개정 공통수학1 범위 밖인 ad−bc(행렬식 · 역행렬 판정) 문항을 단위행렬 문항으로 바꿨다.
  MathProblem _matrixScalarProblem(Random rng, List<int> a, List<int> b) {
    final ks = [-4, -3, -2, 2, 3, 4];
    final k = ks[rng.nextInt(ks.length)];
    final kind = rng.nextInt(6);
    final row = rng.nextInt(2);
    final col = rng.nextInt(2);
    final idx = row * 2 + col;

    late String stem;
    late String correct;
    late String reason;

    switch (kind) {
      case 0:
        final ans = k * a[idx];
        stem = 'A=${_matrixText(a)} 일 때 (${k}A)의 (${row + 1},${col + 1}) 성분은?';
        correct = '$ans';
        reason = '실수배: $k×${a[idx]}=$ans.';
      case 1:
        final ans = k * a[idx] + b[idx];
        stem =
            'A=${_matrixText(a)}, B=${_matrixText(b)} 일 때 (${k}A+B)의 (${row + 1},${col + 1}) 성분은?';
        correct = '$ans';
        reason = '$k×${a[idx]}+${b[idx]}=$ans.';
      case 2:
        final ans = k * a[idx] - b[idx];
        stem =
            'A=${_matrixText(a)}, B=${_matrixText(b)} 일 때 (${k}A−B)의 (${row + 1},${col + 1}) 성분은?';
        correct = '$ans';
        reason = '$k×${a[idx]}−${b[idx]}=$ans.';
      case 3:
        final kp = k.abs();
        final onDiag = row == col;
        final ans = a[idx] + (onDiag ? kp : 0);
        stem =
            'A=${_matrixText(a)}, E=${_matrixText(const [1, 0, 0, 1])} 일 때 (A+${kp}E)의 (${row + 1},${col + 1}) 성분은?';
        correct = '$ans';
        reason = onDiag
            ? '${kp}E는 대각선 성분만 $kp. ${a[idx]}+$kp=$ans.'
            : '${kp}E의 대각선 밖 성분은 0. ${a[idx]}+0=$ans.';
      case 4:
        final ans = k * a[idx];
        stem =
            'A=${_matrixText(a)}, E=${_matrixText(const [1, 0, 0, 1])} 일 때 ((${k}E)A)의 (${row + 1},${col + 1}) 성분은?';
        correct = '$ans';
        reason = '(kE)A = k(EA) = kA. $k×${a[idx]}=$ans.';
      default:
        final ans = k * (a[0] + a[1] + a[2] + a[3]);
        stem = 'A=${_matrixText(a)} 일 때 (${k}A)의 모든 성분의 합은?';
        correct = '$ans';
        reason = '합(kA)=k·합(A)=$k·${a[0] + a[1] + a[2] + a[3]}=$ans.';
    }
    return _matrixSubjective(
      stem,
      correct,
      reason,
      hint: kind <= 2
          ? 'kA는 성분마다 k배, kA±B는 자리마다 k·a±b.'
          : kind <= 4
              ? '단위행렬 E: 대각선 1, 나머지 0. kE는 대각선만 k, (kE)A = kA.'
              : '합(kA) = k·합(A).',
    );
  }

  /// H-MAT-05: AO/OA=O, AI/IA=A → 결과의 성분·합 (주관식)
  MathProblem _matrixZeroIdentityProblem(Random rng, List<int> a) {
    final o = [0, 0, 0, 0];
    final iMat = [1, 0, 0, 1];
    final kind = rng.nextInt(6);
    final row = rng.nextInt(2);
    final col = rng.nextInt(2);
    final idx = row * 2 + col;
    final aSum = a[0] + a[1] + a[2] + a[3];
    final useLeft = rng.nextBool();

    late String stem;
    late String correct;
    late String reason;

    if (kind <= 2) {
      final prod = useLeft ? 'OA' : 'AO';
      if (kind == 0) {
        stem =
            'A=${_matrixText(a)}, O=${_matrixText(o)} 일 때 ($prod)의 모든 성분의 합은?';
        correct = '0';
        reason = 'A O = O A = O 이므로 네 성분 합 = 0.';
      } else if (kind == 1) {
        stem =
            'A=${_matrixText(a)}, O=${_matrixText(o)} 일 때 ($prod)의 (${row + 1},${col + 1}) 성분은?';
        correct = '0';
        reason = '($prod)=O 이므로 (${row + 1},${col + 1}) 성분 = 0.';
      } else {
        stem =
            'A=${_matrixText(a)}, O=${_matrixText(o)} 일 때 ($prod)의 왼쪽 위+오른쪽 아래 합은?';
        correct = '0';
        reason = '($prod)=O → 합 0.';
      }
    } else {
      final prod = useLeft ? 'IA' : 'AI';
      if (kind == 3) {
        stem =
            'A=${_matrixText(a)}, I=${_matrixText(iMat)} 일 때 ($prod)의 모든 성분의 합은?';
        correct = '$aSum';
        reason = 'A I = I A = A 이므로 합 = ${a[0]}+${a[1]}+${a[2]}+${a[3]}=$aSum.';
      } else if (kind == 4) {
        stem =
            'A=${_matrixText(a)}, I=${_matrixText(iMat)} 일 때 ($prod)의 (${row + 1},${col + 1}) 성분은?';
        correct = '${a[idx]}';
        reason = '($prod)=A 이므로 성분 = ${a[idx]}.';
      } else {
        final diag = a[0] + a[3];
        stem =
            'A=${_matrixText(a)}, I=${_matrixText(iMat)} 일 때 ($prod)의 왼쪽 위+오른쪽 아래 합은?';
        correct = '$diag';
        reason = '($prod)=A → 합 ${a[0]}+${a[3]}=$diag.';
      }
    }
    return _matrixSubjective(
      stem,
      correct,
      reason,
      hint: kind <= 2 ? '영행렬 O를 곱하면 결과는 O입니다.' : '단위행렬 I를 곱하면 결과는 A와 같습니다.',
    );
  }

  /// H-MAT-06: 거듭제곱 주관식 (필기). 「대각」 대신 위치 표현.
  MathProblem _matrixPowerProblem(Random rng) {
    final bases = [-3, -2, -1, 0, 1, 2, 3];
    final n = 2 + rng.nextInt(3);
    var a = bases[rng.nextInt(bases.length)];
    var d = bases[rng.nextInt(bases.length)];
    while (pow(a, n).abs() > 90 || pow(d, n).abs() > 90) {
      a = bases[rng.nextInt(bases.length)];
      d = bases[rng.nextInt(bases.length)];
    }
    final ap = pow(a, n).toInt();
    final dp = pow(d, n).toInt();
    String pe(int b) => b < 0 ? '($b)${mmSup(n)}' : '$b${mmSup(n)}';
    final kind = rng.nextInt(6);
    final mat = _matrixText([a, 0, 0, d]);

    late String q;
    late String ans;
    late String expl;
    switch (kind) {
      case 0:
        q = 'A=$mat 일 때 A${mmSup(n)} 의 왼쪽 위 수의 값은?';
        ans = '$ap';
        expl =
            '오른쪽 위·왼쪽 아래가 0인 행렬:\n'
            'A${mmSup(n)} 의 왼쪽 위 = ${pe(a)} = $ap';
      case 1:
        q = 'A=$mat 일 때 A${mmSup(n)} 의 오른쪽 아래 수의 값은?';
        ans = '$dp';
        expl = 'A${mmSup(n)} 의 오른쪽 아래 = ${pe(d)} = $dp';
      case 2:
        q =
            'A=$mat 일 때 A${mmSup(n)} 에서\n'
            '왼쪽 위 수와 오른쪽 아래 수를 더한 값은?';
        ans = '${ap + dp}';
        expl = '${pe(a)} + ${pe(d)} = $ap + $dp = ${ap + dp}';
      case 3:
        q = 'A=$mat 일 때 A${mmSup(n)} 의 네 수를 모두 더한 값은?';
        ans = '${ap + dp}';
        expl =
            'A${mmSup(n)} = ( $ap  0 )\n( 0  $dp )\n'
            '합 = $ap+$dp=${ap + dp}';
      case 4:
        q = 'A=$mat 일 때 A${mmSup(n)} 의 오른쪽 위 수의 값은?';
        ans = '0';
        expl = '원래 오른쪽 위가 0이면 거듭제곱 후에도 0.';
      default:
        q = 'A=$mat 일 때 A${mmSup(n)} 의 왼쪽 아래 수의 값은?';
        ans = '0';
        expl = '원래 왼쪽 아래가 0이면 거듭제곱 후에도 0.';
    }
    return _matrixSubjective(
      q,
      ans,
      expl,
      hint: '왼쪽 위·오른쪽 아래만 0이 아니면, 그 두 수를 각각 거듭제곱하세요.',
    );
  }

  /// aij = f(i,j) 규칙으로 2×2 행렬 채우기 (H-MAT-07). 표기는 aij (밑줄 없음).
  MathProblem _matrixFormulaProblem(Random rng) {
    final specs = <({String rule, int Function(int i, int j) eval})>[
      (rule: 'i + j', eval: (i, j) => i + j),
      (rule: 'i + 2j', eval: (i, j) => i + 2 * j),
      (rule: '2i + j', eval: (i, j) => 2 * i + j),
      (rule: '2i - j', eval: (i, j) => 2 * i - j),
      (rule: '3i - j', eval: (i, j) => 3 * i - j),
      (rule: 'i - j + 2', eval: (i, j) => i - j + 2),
      (rule: '2i + 3j - 1', eval: (i, j) => 2 * i + 3 * j - 1),
      (rule: 'i × j', eval: (i, j) => i * j),
      (rule: 'i² + j', eval: (i, j) => i * i + j),
      (rule: '3i + 2j', eval: (i, j) => 3 * i + 2 * j),
      (rule: 'i + 3j', eval: (i, j) => i + 3 * j),
      (rule: '4i - 2j', eval: (i, j) => 4 * i - 2 * j),
      (rule: 'i² - j', eval: (i, j) => i * i - j),
      (rule: '2i - 3j + 4', eval: (i, j) => 2 * i - 3 * j + 4),
      (rule: 'i² + j²', eval: (i, j) => i * i + j * j),
      (rule: '3i - 2j', eval: (i, j) => 3 * i - 2 * j),
      (rule: 'j - i + 3', eval: (i, j) => j - i + 3),
    ];
    final spec = specs[rng.nextInt(specs.length)];
    final values = List.generate(4, (idx) {
      final i = idx ~/ 2 + 1;
      final j = idx % 2 + 1;
      return spec.eval(i, j);
    });
    String aij(int r, int c) => 'a$r$c';
    final variant = rng.nextInt(6);
    if (variant == 0) {
      final row = 1 + rng.nextInt(2);
      final col = 1 + rng.nextInt(2);
      final idx = (row - 1) * 2 + (col - 1);
      final answer = values[idx];
      final iExpr = _matrixFormulaSubstitute(spec.rule, row, col);
      return _matrixSubjective(
        'aij = ${spec.rule} (i,j는 1부터) 일 때, ${aij(row, col)}의 값은?',
        '$answer',
        '${aij(row, col)}에서 i=$row, j=$col을 대입합니다.\n'
            '${aij(row, col)} = $iExpr = $answer',
      );
    }
    if (variant == 1) {
      final askIdx = rng.nextInt(4);
      final row = askIdx ~/ 2 + 1;
      final col = askIdx % 2 + 1;
      final display = values.map((v) => '$v').toList();
      display[askIdx] = '?';
      return _matrixSubjective(
        'aij = ${spec.rule} (i,j=1,2) 일 때\n'
            'A=${_matrixTextFromLabels(display)}\n'
            '의 ${aij(row, col)}는?',
        '${values[askIdx]}',
        '각 칸에 i,j를 대입해 행렬을 채웁니다.\n'
            '${aij(row, col)} = ${_matrixFormulaSubstitute(spec.rule, row, col)} = ${values[askIdx]}',
      );
    }
    if (variant == 2) {
      final sum = values.reduce((a, b) => a + b);
      return _matrixSubjective(
        'aij = ${spec.rule} (i,j=1,2) 일 때, A의 네 수의 합은?',
        '$sum',
        'a11=${values[0]}, a12=${values[1]}, a21=${values[2]}, a22=${values[3]}\n'
            '합 = ${values[0]}+${values[1]}+${values[2]}+${values[3]} = $sum',
      );
    }
    if (variant == 3) {
      final trace = values[0] + values[3];
      return _matrixSubjective(
        'aij = ${spec.rule} (i,j=1,2) 일 때,\n'
            '왼쪽 위 수와 오른쪽 아래 수를 더한 값(a11+a22)은?',
        '$trace',
        'a11 = ${_matrixFormulaSubstitute(spec.rule, 1, 1)} = ${values[0]}, '
            'a22 = ${_matrixFormulaSubstitute(spec.rule, 2, 2)} = ${values[3]}\n'
            '합 = $trace',
      );
    }
    if (variant == 4) {
      final diff = values[1] - values[2];
      return _matrixSubjective(
        'aij = ${spec.rule} (i,j=1,2) 일 때 a12−a21 의 값은?',
        '$diff',
        'a12 = ${_matrixFormulaSubstitute(spec.rule, 1, 2)} = ${values[1]}, '
            'a21 = ${_matrixFormulaSubstitute(spec.rule, 2, 1)} = ${values[2]}\n'
            '차 = $diff',
      );
    }
    final rowSum = values[2] + values[3];
    return _matrixSubjective(
      'aij = ${spec.rule} (i,j=1,2) 일 때 2행 두 수의 합(a21+a22)은?',
      '$rowSum',
      'a21=${values[2]}, a22=${values[3]}, 합=$rowSum',
    );
  }

  String _matrixFormulaSubstitute(String rule, int i, int j) {
    return switch (rule) {
      'i + j' => '$i + $j',
      'i + 2j' => '$i + ${2 * j}',
      '2i + j' => '${2 * i} + $j',
      '2i - j' => '${2 * i} - $j',
      '3i - j' => '${3 * i} - $j',
      'i - j + 2' => '$i - $j + 2',
      '2i + 3j - 1' => '${2 * i} + ${3 * j} - 1',
      'i × j' => '$i × $j',
      'i² + j' => '$i² + $j',
      '3i + 2j' => '${3 * i} + ${2 * j}',
      'i + 3j' => '$i + ${3 * j}',
      '4i - 2j' => '${4 * i} - ${2 * j}',
      'i² - j' => '$i² - $j',
      '2i - 3j + 4' => '${2 * i} - ${3 * j} + 4',
      'i² + j²' => '$i² + $j²',
      '3i - 2j' => '${3 * i} - ${2 * j}',
      'j - i + 3' => '$j - $i + 3',
      _ => rule,
    };
  }

  List<MathProblem> _generateHighProbability(String levelId, int count) {
    // H-PR-01~05: 합·곱 전용 생성기 / 06~11: 확률 기초
    final suffix = levelId.substring('H-PR-'.length);
    final n = int.tryParse(suffix) ?? 1;
    if (n >= 1 && n <= 11) {
      final gen = _highCounting.generate(levelId, count);
      if (gen.isNotEmpty) return gen;
    }
    final seed = levelId.hashCode;
    return List.generate(count, (i) {
      final rng = Random(seed + i * 19);
      final a = 3 + rng.nextInt(5);
      rng.nextInt(4);
      final total = 10 + rng.nextInt(6);
      switch (n) {
        case 6: // 확률의 뜻
          return MathProblem(
            question: '전체 $total 개 중 $a 개가 특정 성질. 그 중 하나를 뽑을 확률은?',
            answer: '$a/$total',
            explanation: '고전적 확률 = 경우의 수 / 전체 경우의 수 = $a / $total',
            horizontalLayout: true,
          );
        case 7: // 여사건
          return MathProblem(
            question: '어떤 사건의 확률이 $a/$total 일 때, 그 사건이 일어나지 않을 확률(여사건)은?',
            answer: '${total - a}/$total',
            explanation: 'P(여사건) = 1 - P(사건) = ${total - a}/$total',
            horizontalLayout: true,
          );
        case 8: // 합사건
          return MathProblem(
            question:
                'A 또는 B 사건. |A∪B| 관련 경우의 수 계산 시 주의점은?\n'
                '(답: 번호 1~4)\n'
                '1. 두 경우의 수를 그냥 더한다\n'
                '2. 교집합(중복)을 뺀다\n'
                '3. 두 경우의 수를 곱한다\n'
                '4. 1에서 뺀다',
            answer: '2',
            explanation: 'P(A∪B) = P(A)+P(B)-P(A∩B). 중복되는 교집합을 빼야 함.',
            horizontalLayout: true,
          );
        case 9: // 조건부
          return MathProblem(
            question:
                '조건부확률 P(B|A) = P(A∩B) / □ 에서 □는?\n'
                '(답: 번호 1~4)\n'
                '1. P(B)\n'
                '2. P(A)\n'
                '3. P(A∪B)\n'
                '4. P(A)×P(B)',
            answer: '2',
            explanation: '정의: P(B|A) = P(A와 B 동시) / P(A). A가 일어났다는 조건.',
            horizontalLayout: true,
          );
        default: // 10,11 독립/종속, 독립시행
          return MathProblem(
            question:
                '두 사건이 독립일 때 P(A∩B) 로 알맞은 것은?\n'
                '(답: 번호 1~4)\n'
                '1. P(A)+P(B)\n'
                '2. P(A)×P(B)\n'
                '3. P(A|B)\n'
                '4. 1−P(A)',
            answer: '2',
            explanation: '독립: 한 사건의 결과가 다른 사건에 영향 주지 않음. 곱으로 계산.',
            horizontalLayout: true,
          );
      }
    });
  }

  MathProblem? _oneIrr01(Random r) {
    final irrN = [2, 3, 5, 6, 7, 10, 11, 13];
    final ratN = [4, 9, 16, 25, 36, 49];
    final a = irrN[r.nextInt(irrN.length)];
    final b = ratN[r.nextInt(ratN.length)];
    final rootB = _intSqrt(b);
    const simplify = <(int, String)>[
      (8, '2√2'),
      (12, '2√3'),
      (18, '3√2'),
      (20, '2√5'),
      (27, '3√3'),
      (32, '4√2'),
      (45, '3√5'),
      (50, '5√2'),
    ];
    final (simpN, simpForm) = simplify[r.nextInt(simplify.length)];
    final items = <({String stem, String correct, List<String> wrongs, String left, String right})>[
      (
        stem: '22/7은 어떤 수인가?',
        correct: '유리수',
        wrongs: ['무리수', '순환하지 않는 무한소수', 'π와 같은 수'],
        left: '【적용공식】\n분수 p/q → 유리수\n\n정답 유리수\n한 줄: 22/7은 분수 그 자체',
        right: '22/7은 두 정수의 비로 나타낸 분수이므로 유리수입니다. π와 가까운 값이지만 π와 같은 수는 아닙니다.',
      ),
      (
        stem: '다음 중 유리수인 것은?',
        correct: '√$b',
        wrongs: ['√2', '√7', '√11'],
        left:
            '【적용공식】\n완전제곱수의 제곱근 → 유리수\n\n정답 √$b=$rootB\n한 줄: √n (n이 완전제곱수)이면 유리수',
        right: '√$b=$rootB이므로 유리수입니다. √2, √7, √11은 근호 안이 완전제곱수가 아니므로 무리수입니다.',
      ),
      (
        stem: '다음 중 무리수의 뜻으로 가장 알맞은 것은?',
        correct: '분수로 나타낼 수 없는 수',
        wrongs: ['음수인 수', '소수로 나타낼 수 있는 수', '√ 기호가 붙은 모든 수'],
        left: '【적용공식】\n무리수 = 분수 p/q로 나타낼 수 없는 수\n\n정답: 분수로 나타낼 수 없는 수',
        right:
            '무리수는 두 정수 p, q를 이용한 p/q 꼴로 나타낼 수 없는 수입니다. √9=3처럼 근호가 있어도 유리수인 경우가 있으므로 √가 붙은 모든 수가 무리수는 아닙니다.',
      ),
      (
        stem: '다음 중 무리수인 것은?',
        correct: '0.101001000100001…',
        wrongs: ['0.25', '0.333…', '0.121212…'],
        left:
            '【적용공식】\n순환하지 않는 무한소수 → 무리수\n\n정답 0.1010010001…\n한 줄: 반복이 없으면 무리수',
        right:
            '0.25는 유한소수, 0.333…와 0.121212…는 순환소수이므로 유리수입니다. 0.1010010001…는 끝없이 이어지면서 일정한 묶음이 반복되지 않으므로 무리수입니다.',
      ),
      (
        stem: '√$simpN는 어떤 수인가?',
        correct: '무리수',
        wrongs: ['자연수', '정수', '유리수'],
        left: '【적용공식】\n간단히 한 뒤 판단\n\n정답 무리수\n√$simpN=$simpForm',
        right: '√$simpN=$simpForm입니다. 남은 근호가 무리수이므로 √$simpN도 무리수입니다.',
      ),
      (
        stem: '다음 중 무리수가 아닌 것은?',
        correct: '√$b',
        wrongs: ['√$a', '−√5', '√10'],
        left: '【적용공식】\n√n (n이 완전제곱수) → 유리수\n−√n 도 무리수일 수 있음\n\n정답 √$b=$rootB',
        right: '√$b=$rootB이므로 유리수입니다. √$a, √5, √10은 무리수이고 −√5도 무리수입니다.',
      ),
      (
        stem: '다음 설명 중 옳은 것은?',
        correct: '3.14는 유리수이다',
        wrongs: ['3.14는 π와 같은 수이다', '22/7은 무리수이다', 'π는 유리수이다'],
        left: '【적용공식】\n근삿값 분수·유한소수 → 유리수\nπ → 무리수\n\n정답: 3.14는 유리수',
        right:
            '3.14=157/50이므로 유리수입니다. π는 무리수이며 3.14와 22/7은 π에 가까운 유리수일 뿐 π와 정확히 같지는 않습니다.',
      ),
      (
        stem: '다음 중 무리수의 개수는?\n3, √2, √9, 0.5, π',
        correct: '2개',
        wrongs: ['1개', '3개', '4개'],
        left: '【적용공식】\n분수로 되면 유리수\n\n정답 2개\n√2, π',
        right: '3은 정수, √9=3, 0.5=1/2이므로 유리수입니다. √2와 π가 무리수이므로 무리수는 2개입니다.',
      ),
      (
        stem: '1+√$a는 어떤 수인가?',
        correct: '무리수',
        wrongs: ['정수', '유리수', '자연수'],
        left: '【적용공식】\n유리수+무리수=무리수\n\n정답 무리수\n1+√$a',
        right: '√$a은 무리수입니다. 유리수 1을 더해도 무리수 부분이 없어지지 않으므로 1+√$a은 무리수입니다.',
      ),
      (
        stem: '다음 중 옳지 않은 것은?',
        correct: '√ 기호가 있는 수는 모두 무리수이다',
        wrongs: ['모든 정수는 유리수이다', '모든 유한소수는 유리수이다', '모든 순환소수는 유리수이다'],
        left: '【적용공식】\n근호의 유무만으로 판단하지 않는다\n\n정답: √가 있다고 모두 무리수는 아님',
        right:
            '√4=2, √25=5처럼 근호가 있어도 계산 결과가 정수가 되는 경우가 있습니다. 따라서 근호의 유무만으로 무리수를 판단할 수 없습니다.',
      ),
      (
        stem: '√$a 는 어떤 수인가?',
        correct: '무리수',
        wrongs: ['유리수', '정수', '유한소수'],
        left: '【적용공식】\n완전제곱이 아니면 √n은 무리수\n\n정답 무리수\n$a 는 완전제곱수가 아니다',
        right: '제곱하여 $a가 되는 정수나 분수는 없습니다. √$a는 순환하지 않는 무한소수이므로 무리수입니다.',
      ),
      (
        stem: '0.333… (3이 반복)은 어떤 수인가?',
        correct: '유리수',
        wrongs: ['무리수', '순환하지 않는 무한소수', '분수로 나타낼 수 없다'],
        left: '【적용공식】\n순환소수 → 유리수\n\n정답 유리수\n0.333…=1/3',
        right: '순환소수는 분수로 바꿀 수 있으므로 유리수입니다. 자리가 끝없이 이어져도 반복되면 유리수입니다.',
      ),
    ];
    final it = items[r.nextInt(items.length)];
    return _absFourChoice(
      stem: it.stem,
      correct: it.correct,
      distractors: it.wrongs,
      left: it.left,
      right: it.right,
      hint: '분수로 쓸 수 있으면 유리수, 없으면 무리수입니다.',
    );
  }

  MathProblem? _oneIrr02(int index, Random r) {
    final squares = [4, 9, 16, 25, 36, 49, 64, 81, 100];
    final k2 = squares[r.nextInt(squares.length)];
    final k = _intSqrt(k2);
    switch (index % 6) {
      case 0:
        return _absFourChoice(
          stem: '‘$k2의 제곱근’과 ‘√$k2의 값’에 대한 설명으로 옳은 것은?',
          correct: '$k2의 제곱근은 $k과 −$k, √$k2=$k이다',
          distractors: [
            '둘 다 $k만 뜻한다',
            '$k2의 제곱근은 $k, √$k2는 $k과 −$k이다',
            '둘 다 $k과 −$k를 뜻한다',
          ],
          left: '【적용공식】\na의 제곱근: ±√a\n√a: 0 이상인 하나\n\n정답: $k과 −$k, √$k2=$k',
          right:
              '$k2의 제곱근은 제곱하여 $k2가 되는 모든 수이므로 $k과 −$k입니다. √$k2는 0 이상인 값 $k 하나입니다.',
          hint: '‘~의 제곱근’은 둘, √는 0 이상인 하나.',
        );
      case 1:
        return _absFourChoice(
          stem: '$k2의 제곱근을 모두 고른 것은?',
          correct: '$k과 −$k',
          distractors: ['$k', '−$k', '√$k과 −√$k'],
          left: '【적용공식】\na의 제곱근은 x²=a인 수를 모두\n\n정답 $k과 −$k',
          right:
              '$k²=$k2, (−$k)²=$k2이므로 $k2의 제곱근은 $k과 −$k입니다. √$k은 $k2의 제곱근이 아닙니다.',
          hint: '제곱해서 $k2가 되는 수를 모두 고릅니다.',
        );
      case 2:
        return MathProblem(
          question: '√$k2의 값은?\n(정수)',
          answer: '$k',
          explanation: DualPaneText.encode(
            '【적용공식】\n√a = a의 제곱근 중 0 이상\n\n정답 $k\n√$k2=$k',
            '√$k2는 $k2의 제곱근 중 0 이상인 값입니다. $k²=$k2이므로 √$k2=$k입니다. −$k는 −√$k2로 따로 씁니다.',
          ),
          horizontalLayout: true,
          hint: '근호는 0 이상인 제곱근만 나타냅니다.',
        );
      case 3:
        if (r.nextBool()) {
          return _absFourChoice(
            stem: '0의 제곱근의 개수는?',
            correct: '1개',
            distractors: ['0개', '2개', '정할 수 없다'],
            left: '【적용공식】\n0의 제곱근은 0 하나\n\n정답 1개',
            right:
                '0²=0이므로 제곱하여 0이 되는 수는 0뿐입니다. √0와 −√0가 모두 0으로 같으므로 제곱근은 하나뿐입니다.',
            hint: '양수는 둘, 0은 하나.',
          );
        }
        return MathProblem(
          question: '√0의 값은?\n(정수)',
          answer: '0',
          explanation: DualPaneText.encode(
            '【적용공식】\n√0=0\n\n정답 0',
            '0²=0이므로 √0=0입니다. −√0도 0이라서 0의 제곱근은 하나뿐입니다.',
          ),
          horizontalLayout: true,
          hint: '√0=0입니다.',
        );
      case 4:
        final n = [2, 3, 5, 7][r.nextInt(4)];
        return _absFourChoice(
          stem: '$n의 제곱근을 모두 나타낸 것은?',
          correct: '√$n과 −√$n',
          distractors: ['√$n', '−√$n', '$n과 −$n'],
          left: '【적용공식】\na>0 이면 제곱근은 √a, −√a\n\n정답 √$n과 −√$n',
          right:
              '제곱하면 $n이 되는 실수는 √$n과 −√$n 두 개입니다. √$n은 무리수이지만 제곱근인 사실은 변하지 않습니다.',
          hint: '완전제곱이 아니어도 제곱근은 양·음 두 개입니다.',
        );
      default:
        return _absFourChoice(
          stem: '다음 중 옳은 것은?',
          correct: '√$k2는 $k2의 양의 제곱근이다',
          distractors: [
            '√$k2는 $k2의 제곱근을 모두 나타낸다',
            '$k2의 제곱근은 $k 하나뿐이다',
            '√$k2의 값은 $k과 −$k이다',
          ],
          left: '【적용공식】\n√a는 양의 제곱근\n\n정답: √$k2=$k',
          right: '√$k2=$k입니다. $k2의 제곱근은 $k과 −$k 둘입니다. 근호 하나의 값은 0 이상인 쪽만입니다.',
          hint: '√와 ‘√a의 값’은 0 이상, ‘a의 제곱근’은 ±.',
        );
    }
  }

  MathProblem? _oneIrr03(int index, Random r) {
    switch (index % 6) {
      case 0:
        return _irr03Keypad(r, const [12, 18, 20, 27, 28, 44, 45, 50, 52]);
      case 1:
        return _irr03Keypad(r, const [32, 48, 75, 80, 98, 99, 63]);
      case 2:
        return _irr03PerfectSquare(r);
      case 3:
        return _irr03McPartial(r, const [72, 32, 96, 108, 200, 48]);
      case 4:
        return _irr03McPartial(r, const [180, 120, 150, 147, 112, 80]);
      default:
        if (r.nextBool()) {
          return _irr03AlreadySimple(r);
        }
        return _irr03Keypad(r, const [12, 18, 50, 75, 98]);
    }
  }

  String _formatSimplifiedSqrt(int coeff, int rest) {
    if (rest == 1) return '$coeff';
    if (coeff == 1) return '√$rest';
    if (coeff == -1) return '-√$rest';
    return '$coeff√$rest';
  }

  ({int coeff, int rest}) _simplifySqrtInt(int n) {
    var coeff = 1;
    var rest = n;
    for (var p = 2; p * p <= rest;) {
      final sq = p * p;
      if (rest % sq == 0) {
        rest ~/= sq;
        coeff *= p;
      } else {
        p++;
      }
    }
    return (coeff: coeff, rest: rest);
  }

  MathProblem? _irr03Keypad(Random r, List<int> pool) {
    final n = pool[r.nextInt(pool.length)];
    final s = _simplifySqrtInt(n);
    if (s.coeff == 1) return null;
    final ans = _formatSimplifiedSqrt(s.coeff, s.rest);
    final sq = s.coeff * s.coeff;
    return MathProblem(
      question: '√$n을 가장 간단한 형태로 나타내세요.\n(예: 2√3)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n√(a²×b)=a√b (a>0)\n\n정답 $ans\n$n=$sq×${s.rest}',
        '$n=$sq×${s.rest}이므로 √$n=√$sq×√${s.rest}=$ans입니다. '
            '근호 안에 더 꺼낼 완전제곱수 인수가 없으면 가장 간단한 형태입니다.',
      ),
      horizontalLayout: true,
      hint: '근호 안을 완전제곱수×나머지로 나눕니다. 예: √18=√(9×2)=3√2.',
    );
  }

  MathProblem? _irr03PerfectSquare(Random r) {
    final squares = [16, 36, 49, 64, 81, 100];
    final n = squares[r.nextInt(squares.length)];
    final k = _intSqrt(n);
    return MathProblem(
      question: '√$n의 값은?\n(정수)',
      answer: '$k',
      explanation: DualPaneText.encode(
        '【적용공식】\n√(k²)=k (k>0)\n\n정답 $k',
        '$n=$k²이므로 근호가 완전히 없어져 √$n=$k입니다.',
      ),
      horizontalLayout: true,
      hint: '근호 안이 완전제곱수이면 근호가 사라집니다.',
    );
  }

  MathProblem? _irr03AlreadySimple(Random r) {
    final n = [2, 3, 5, 7, 11, 13][r.nextInt(6)];
    return MathProblem(
      question: '√$n을 가장 간단한 형태로 나타내세요.\n(√ 포함)',
      answer: '√$n',
      explanation: DualPaneText.encode(
        '【적용공식】\n완전제곱수 인수가 1뿐이면 그대로\n\n정답 √$n',
        '$n에는 1보다 큰 완전제곱수 인수가 없습니다. 더 줄일 수 없으므로 이미 가장 간단한 형태입니다.',
      ),
      horizontalLayout: true,
      hint: '4, 9, 16, … 로 나누어떨어지지 않으면 그대로입니다.',
    );
  }

  MathProblem? _irr03McPartial(Random r, List<int> pool) {
    final n = pool[r.nextInt(pool.length)];
    final s = _simplifySqrtInt(n);
    if (s.coeff == 1) return null;
    final correct = _formatSimplifiedSqrt(s.coeff, s.rest);
    final wrongs = <String>[];
    final seen = <String>{correct};
    for (var k = 2; k * k < n; k++) {
      if (n % (k * k) != 0) continue;
      final rest = n ~/ (k * k);
      final form = _formatSimplifiedSqrt(k, rest);
      if (seen.add(form)) wrongs.add(form);
    }
    void addWrong(int c, int rest) {
      if (rest <= 0) return;
      final form = _formatSimplifiedSqrt(c, rest);
      if (seen.add(form)) wrongs.add(form);
    }

    addWrong(s.coeff + 1, s.rest);
    addWrong(s.coeff, s.rest + 1);
    addWrong(s.coeff - 1 <= 0 ? s.coeff + 2 : s.coeff - 1, s.rest);
    if (wrongs.length < 3) return null;
    return _absFourChoice(
      stem: '√$n을 가장 간단한 형태로 나타낸 것은?',
      correct: correct,
      distractors: wrongs.take(3).toList(),
      left: '【적용공식】\n가장 큰 완전제곱수 인수로 한 번에\n\n정답 $correct',
      right:
          '$n=${s.coeff * s.coeff}×${s.rest}이므로 √$n=$correct입니다. '
          '더 작은 완전제곱수로 꺼낸 형태는 값이 같아도 아직 더 줄일 수 있습니다.',
      hint: '가장 큰 완전제곱수 인수를 찾으면 한 번에 끝납니다.',
    );
  }

  MathProblem? _oneIrr04(int index, Random r) {
    switch (index % 6) {
      case 0:
        return _irr04Like(r);
      case 1:
        return _irr04SimplifyThenAdd(r);
      case 2:
        return _irr04CoeffTwo(r);
      case 3:
        return _irr04ThreeTermsMc(r);
      case 4:
        return _irr04UnlikeMc(r);
      default:
        return r.nextBool() ? _irr04Cancel(r) : _irr04Like(r, subtract: true);
    }
  }

  String _radTerm(int coeff, int n) {
    if (coeff == 1) return '√$n';
    if (coeff == -1) return '−√$n';
    if (coeff < 0) return '−${-coeff}√$n';
    return '$coeff√$n';
  }

  MathProblem? _irr04Like(Random r, {bool subtract = false}) {
    final rad = [2, 3, 5, 6, 7][r.nextInt(5)];
    var a = 2 + r.nextInt(5);
    var b = 1 + r.nextInt(5);
    if (subtract && a == b) a++;
    final sum = subtract ? a - b : a + b;
    final op = subtract ? '−' : '+';
    final ans = _formatSimplifiedSqrt(sum, rad);
    return MathProblem(
      question: '${_radTerm(a, rad)}$op${_radTerm(b, rad)}를 간단히 하세요.\n(예: 7√3)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n같은 √a끼리는 계수만 계산\n\n정답 $ans',
        '근호가 √$rad로 같으므로 계수 $a와 $b만 ${subtract ? '빼' : '더해'} $ans입니다. 2x+5x=7x와 같습니다.',
      ),
      horizontalLayout: true,
      hint: '근호 안이 같으면 문자처럼 계수만 더하거나 뺍니다.',
    );
  }

  MathProblem? _irr04SimplifyThenAdd(Random r) {
    final rest = [2, 3, 5, 7][r.nextInt(4)];
    final k = 2 + r.nextInt(3);
    final n = k * k * rest;
    final ans = _formatSimplifiedSqrt(k + 1, rest);
    return MathProblem(
      question: '√$n+√$rest를 간단히 하세요.\n(예: 3√2)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n먼저 간단히, 같은 근호끼리\n\n정답 $ans\n√$n=${k}√$rest',
        '√$n=${k}√$rest이므로 ${k}√$rest+√$rest=$ans입니다.',
      ),
      horizontalLayout: true,
      hint: '각 제곱근을 간단히 한 뒤 같은 근호가 생기는지 봅니다.',
    );
  }

  MathProblem? _irr04CoeffTwo(Random r) {
    final rest = [2, 3, 5, 7, 10][r.nextInt(5)];
    final k1 = 2 + r.nextInt(2);
    var k2 = 2 + r.nextInt(2);
    if (k2 == k1) k2 = k1 + 1;
    final c1 = 1 + r.nextInt(2);
    final c2 = 1 + r.nextInt(2);
    final n1 = k1 * k1 * rest;
    final n2 = k2 * k2 * rest;
    final t1 = c1 * k1;
    final t2 = c2 * k2;
    final ans = _formatSimplifiedSqrt(t1 + t2, rest);
    return MathProblem(
      question: '${_radTerm(c1, n1)}+${_radTerm(c2, n2)}를 간단히 하세요.\n(예: 7√10)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n간단화 → 바깥 계수 → 같은 근호\n\n정답 $ans',
        '${_radTerm(c1, n1)}=${t1}√$rest, ${_radTerm(c2, n2)}=${t2}√$rest이므로 $ans입니다.',
      ),
      horizontalLayout: true,
      hint: '계수가 있으면 근호를 먼저 간단히 한 뒤 밖의 계수와 곱합니다.',
    );
  }

  MathProblem? _irr04ThreeTermsMc(Random r) {
    const rows = <(int, int, int, int, int, int)>[
      (50, 1, 8, 2, 18, 1),
      (32, 1, 8, 1, 2, 1),
      (12, 1, 48, 1, 27, 1),
      (18, 1, 8, 2, 50, 1),
      (75, 1, 12, 1, 27, 1),
    ];
    final row = rows[r.nextInt(rows.length)];
    final a = _simplifySqrtInt(row.$1);
    final b = _simplifySqrtInt(row.$3);
    final c = _simplifySqrtInt(row.$5);
    if (a.rest != b.rest || b.rest != c.rest) return null;
    final ca = row.$2 * a.coeff;
    final cb = row.$4 * b.coeff;
    final cc = row.$6 * c.coeff;
    final sum = ca + cb - cc;
    if (sum <= 0) return null;
    final correct = _formatSimplifiedSqrt(sum, a.rest);
    final q =
        '${_radTerm(row.$2, row.$1)}+${_radTerm(row.$4, row.$3)}−${_radTerm(row.$6, row.$5)}의 값은?';
    return _absFourChoice(
      stem: q,
      correct: correct,
      distractors: [
        _formatSimplifiedSqrt(sum + 1, a.rest),
        _formatSimplifiedSqrt(sum - 1 <= 0 ? sum + 2 : sum - 1, a.rest),
        _formatSimplifiedSqrt(sum + 2, a.rest),
      ],
      left: '【적용공식】\n각 항을 간단히 한 뒤 계수\n\n정답 $correct',
      right:
          '${_radTerm(row.$2, row.$1)}=${ca}√${a.rest}, '
          '${_radTerm(row.$4, row.$3)}=${cb}√${a.rest}, '
          '${_radTerm(row.$6, row.$5)}=${cc}√${a.rest}. '
          '$ca+$cb−$cc=$sum이므로 $correct입니다.',
      hint: '세 항을 모두 같은 근호로 만든 뒤 계수를 계산합니다.',
    );
  }

  MathProblem? _irr04UnlikeMc(Random r) {
    final pairs = const [(2, 3), (2, 5), (3, 5), (2, 7)];
    final pair = pairs[r.nextInt(pairs.length)];
    final keep = '√${pair.$1}+√${pair.$2}';
    return _absFourChoice(
      stem: '다음 중 가장 간단한 형태가 그대로 $keep인 것은?',
      correct: keep,
      distractors: [
        '√${pair.$1 * 4}+√${pair.$1}',
        '√${pair.$2 * 4}+√${pair.$2 * 9}',
        '√${pair.$1 * 9}−√${pair.$1 * 4}',
      ],
      left: '【적용공식】\n√a+√b ≠ √(a+b)\n같은 근호가 아니면 합치지 않음\n\n정답 $keep',
      right:
          '√${pair.$1}와 √${pair.$2}는 간단히 해도 근호가 다릅니다. '
          '다른 보기는 간단히 하면 한 항이 됩니다.',
      hint: '끝까지 근호가 다르면 그대로 두는 것이 가장 간단합니다.',
    );
  }

  MathProblem? _irr04Cancel(Random r) {
    final rad = [2, 3, 5, 7][r.nextInt(4)];
    final a = 2 + r.nextInt(4);
    return MathProblem(
      question: '${_radTerm(a, rad)}−${_radTerm(a, rad)}를 간단히 하세요.\n(정수)',
      answer: '0',
      explanation: DualPaneText.encode(
        '【적용공식】\n같은 근호의 계수가 0이면 무리수 부분이 사라짐\n\n정답 0',
        '계수가 $a−$a=0이므로 0입니다. 무리수끼리 더한다고 항상 무리수는 아닙니다.',
      ),
      horizontalLayout: true,
      hint: '같은 항을 빼면 0이 될 수 있습니다.',
    );
  }

  MathProblem? _oneIrr05(int index, Random r) {
    switch (index % 6) {
      case 0:
        return _irr05IntTimes(r, simplifyInside: false);
      case 1:
        return _irr05IntTimes(r, simplifyInside: true);
      case 2:
        return _irr05SqrtTimesSqrt(r, wantInteger: true);
      case 3:
        return _irr05CoeffMc(r, further: false);
      case 4:
        return _irr05CoeffMc(r, further: true);
      default:
        return r.nextBool()
            ? _irr05SameSqrt(r)
            : _irr05CoeffMc(r, further: true, negative: true);
    }
  }

  ({int coeff, int rest}) _sqrtProduct(int c1, int n1, int c2, int n2) {
    final s = _simplifySqrtInt(n1 * n2);
    return (coeff: c1 * c2 * s.coeff, rest: s.rest);
  }

  MathProblem? _irr05IntTimes(Random r, {required bool simplifyInside}) {
    final c = 2 + r.nextInt(5);
    if (simplifyInside) {
      final k = 2 + r.nextInt(4);
      final n = k * k;
      final ans = '${c * k}';
      return MathProblem(
        question: '$c×√$n의 값을 구하세요.\n(정수)',
        answer: ans,
        explanation: DualPaneText.encode(
          '【적용공식】\n√(k²)=k, 정수×근호\n\n정답 $ans',
          '√$n=$k이므로 $c×√$n=$c×$k=$ans입니다. 근호가 완전히 계산되면 근호를 남기지 않습니다.',
        ),
        horizontalLayout: true,
        hint: '근호 안이 완전제곱수이면 먼저 계산합니다.',
      );
    }
    final rest = [2, 3, 5, 6, 7, 10][r.nextInt(6)];
    final s = _simplifySqrtInt(rest);
    if (s.coeff != 1) return null;
    final ans = _formatSimplifiedSqrt(c, rest);
    return MathProblem(
      question: '$c×√$rest을 간단히 하세요.\n(예: 4√6)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n정수×√a = 그 정수√a\n\n정답 $ans',
        '√$rest은 더 간단히 할 수 없으므로 곱셈 기호만 생략하여 $ans입니다.',
      ),
      horizontalLayout: true,
      hint: '근호를 더 줄일 수 없으면 계수만 앞에 씁니다.',
    );
  }

  MathProblem? _irr05SqrtTimesSqrt(Random r, {required bool wantInteger}) {
    if (wantInteger) {
      final k = 2 + r.nextInt(5);
      final n = k * k;
      // √a×√(n/gcd) with a*b=n
      final factors = <int>[];
      for (var a = 2; a < n; a++) {
        if (n % a == 0) factors.add(a);
      }
      if (factors.isEmpty) return null;
      final a = factors[r.nextInt(factors.length)];
      final b = n ~/ a;
      if (a == b && r.nextBool()) {
        return _irr05SameSqrt(r);
      }
      return MathProblem(
        question: '√$a×√$b를 간단히 하세요.\n(정수)',
        answer: '$k',
        explanation: DualPaneText.encode(
          '【적용공식】\n√a×√b=√(ab)\n\n정답 $k\n√$a×√$b=√$n',
          '√$a×√$b=√($a×$b)=√$n=$k입니다. 같은 근호를 곱하면 근호가 사라질 수 있습니다.',
        ),
        horizontalLayout: true,
        hint: '근호끼리 곱한 뒤 완전제곱인지 봅니다.',
      );
    }
    return null;
  }

  MathProblem? _irr05SameSqrt(Random r) {
    final a = [2, 3, 5, 6, 7][r.nextInt(5)];
    final c1 = 1 + r.nextInt(3);
    final c2 = 1 + r.nextInt(3);
    final prod = _sqrtProduct(c1, a, c2, a);
    final ans = _formatSimplifiedSqrt(prod.coeff, prod.rest);
    return MathProblem(
      question: '(${_radTerm(c1, a)})(${_radTerm(c2, a)})를 간단히 하세요.\n(예: 12)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n√a×√a=a\n\n정답 $ans',
        '계수 $c1×$c2=${c1 * c2}, 근호 √$a×√$a=$a이므로 $ans입니다.',
      ),
      horizontalLayout: true,
      hint: '같은 근호를 곱하면 √a×√a=a입니다.',
    );
  }

  MathProblem? _irr05CoeffMc(
    Random r, {
    required bool further,
    bool negative = false,
  }) {
    final n1 = [2, 3, 5, 6, 7][r.nextInt(5)];
    var n2 = [2, 3, 5, 6, 7, 10, 15][r.nextInt(7)];
    if (!further && n2 == n1) n2 = n1 == 2 ? 5 : 2;
    if (further) {
      // 곱 안에 완전제곱이 남도록 n2를 n1의 배수로
      n2 = n1 * [2, 3, 6][r.nextInt(3)];
    }
    var c1 = 2 + r.nextInt(3);
    var c2 = 2 + r.nextInt(3);
    if (negative) c1 = -c1;
    final prod = _sqrtProduct(c1, n1, c2, n2);
    final correct = _formatSimplifiedSqrt(prod.coeff, prod.rest);
    final rawInside = _formatSimplifiedSqrt(c1 * c2, n1 * n2);
    final wrongs = <String>{
      if (rawInside != correct) rawInside,
      _formatSimplifiedSqrt(c1.abs() * c2, prod.rest),
      _formatSimplifiedSqrt(
        prod.coeff.abs() == prod.coeff
            ? prod.coeff + 2
            : prod.coeff - 2 * prod.coeff.sign,
        prod.rest,
      ),
      _formatSimplifiedSqrt(c1 * c2, prod.rest),
      _formatSimplifiedSqrt(prod.coeff, prod.rest == 1 ? 2 : prod.rest + 1),
    }..remove(correct);
    if (wrongs.length < 3) return null;
    final t1 = c1 < 0 ? '(${_radTerm(c1, n1)})' : '(${_radTerm(c1, n1)})';
    return _absFourChoice(
      stem: '$t1(${_radTerm(c2, n2)})을 가장 간단히 한 것은?',
      correct: correct,
      distractors: wrongs.take(3).toList(),
      left: '【적용공식】\n계수끼리 × 근호끼리, 그다음 간단화\n\n정답 $correct',
      right:
          '계수 ${c1}×$c2=${c1 * c2}, 근호 √$n1×√$n2=√${n1 * n2}. '
          '간단히 하면 $correct입니다.',
      hint: '곱한 뒤 근호 안에 완전제곱수 인수가 남았는지 확인합니다.',
    );
  }

  MathProblem? _oneIrr06(int index, Random r) {
    switch (index % 6) {
      case 0:
        return _irr06Conjugate(r, asMc: false);
      case 1:
        return _irr06Conjugate(r, asMc: true);
      case 2:
        return _irr06ExpandMc(r, opposite: true);
      case 3:
        return _irr06ExpandMc(r, opposite: false);
      case 4:
        return _irr06SimplifyThenMul(r);
      default:
        return r.nextBool()
            ? _irr06Conjugate(r, asMc: true)
            : _irr06ExpandMc(r, opposite: true);
    }
  }

  String _binomMix(int a, int p, int r) {
    final t = _radTerm(p, r);
    return p >= 0 ? '($a+$t)' : '($a$t)';
  }

  String _formatMix(int rat, int irr, int rad) {
    if (irr == 0) return '$rat';
    final irrS = _formatSimplifiedSqrt(irr, rad);
    if (rat == 0) return irrS;
    if (irr > 0) return '$rat+$irrS';
    return '$rat$irrS';
  }

  ({int rat, int irr}) _expandMix(int a, int p, int b, int q, int r) {
    return (rat: a * b + p * q * r, irr: a * q + b * p);
  }

  MathProblem? _irr06Conjugate(Random r, {required bool asMc}) {
    final a = 3 + r.nextInt(5);
    final b = [2, 3, 5, 6, 7][r.nextInt(5)];
    if (a * a - b <= 0) return null;
    final ans = '${a * a - b}';
    final q = '${_binomMix(a, 1, b)}${_binomMix(a, -1, b)}의 값은?';
    if (!asMc) {
      return MathProblem(
        question: '$q\n(정수)',
        answer: ans,
        explanation: DualPaneText.encode(
          '【적용공식】\n(a+√b)(a−√b)=a²−b\n\n정답 $ans',
          '${_binomMix(a, 1, b)}${_binomMix(a, -1, b)}는 켤레식입니다. $a²−$b=$ans입니다. 가운데 근호항이 사라집니다.',
        ),
        horizontalLayout: true,
        hint: '부호만 반대이고 나머지 항이 같으면 제곱의 차입니다.',
      );
    }
    final n = int.parse(ans);
    return _absFourChoice(
      stem: q,
      correct: ans,
      distractors: ['${a * a}', '${n + a}', '$n+√$b'],
      left: '【적용공식】\n(a+√b)(a−√b)=a²−b\n\n정답 $ans',
      right: '$a²−(√$b)²=$a²−$b=$ans입니다. 근호항의 계수가 0이므로 유리수입니다.',
      hint: '켤레식은 a²−b로 바로 계산합니다.',
    );
  }

  MathProblem? _irr06ExpandMc(Random r, {required bool opposite}) {
    final a = 2 + r.nextInt(4);
    var b = 2 + r.nextInt(4);
    if (opposite && a == b) b = a + 1 + r.nextInt(2);
    if (!opposite && a == b) b = a + 1;
    final rad = [2, 3, 5, 7][r.nextInt(4)];
    final qCoeff = opposite ? -1 : 1;
    final e = _expandMix(a, 1, b, qCoeff, rad);
    final correct = _formatMix(e.rat, e.irr, rad);
    final q = '${_binomMix(a, 1, rad)}${_binomMix(b, qCoeff, rad)}의 값은?';
    final wrongs = <String>{
      _formatMix(e.rat + 1, e.irr, rad),
      _formatMix(e.rat, e.irr == 0 ? 1 : e.irr + (e.irr >= 0 ? 1 : -1), rad),
      '${e.rat}',
      _formatMix(a * b, e.irr, rad),
    }..remove(correct);
    if (wrongs.length < 3) return null;
    return _absFourChoice(
      stem: q,
      correct: correct,
      distractors: wrongs.take(3).toList(),
      left: opposite && a != b
          ? '【적용공식】\n부호만 반대여도 계수가 다르면 켤레가 아님\n전개 후 정리\n\n정답 $correct'
          : '【적용공식】\n분배법칙 → 유리수항·근호항\n\n정답 $correct',
      right: opposite && a != b
          ? '앞의 유리수가 $a와 $b로 다르므로 켤레가 아닙니다. 전개하면 $correct입니다. 근호항이 남으면 무리수입니다.'
          : '전개: $a×$b + $a×${_radTerm(qCoeff, rad)} + √$rad×$b + √$rad×${_radTerm(qCoeff, rad)}를 모으면 $correct입니다.',
      hint: '각 항을 빠짐없이 곱한 뒤 같은 종류끼리 모읍니다.',
    );
  }

  MathProblem? _irr06SimplifyThenMul(Random r) {
    final rest = [2, 3, 5][r.nextInt(3)];
    final k = 2 + r.nextInt(2);
    final n = k * k * rest;
    final ans = '${(k + 1) * rest}';
    return MathProblem(
      question: '(√$n+√$rest)×√$rest를 간단히 하세요.\n(정수)',
      answer: ans,
      explanation: DualPaneText.encode(
        '【적용공식】\n먼저 간단화, 그다음 √a×√a=a\n\n정답 $ans',
        '√$n=${k}√$rest이므로 (${k}√$rest+√$rest)×√$rest=${k + 1}√$rest×√$rest=${k + 1}×$rest=$ans입니다.',
      ),
      horizontalLayout: true,
      hint: '√8=2√2처럼 먼저 간단히 하면 같은 근호를 찾기 쉽습니다.',
    );
  }

  MathProblem? _oneIrr07(int index, Random r) {
    switch (index % 6) {
      case 0:
        return _irr07OneSqrt(r, coeff: 1);
      case 1:
        return _irr07OneSqrt(r, coeff: 2 + r.nextInt(3));
      case 2:
        return _irr07ConjugateFrac(r, plusDenom: true);
      case 3:
        return _irr07ConjugateFrac(r, plusDenom: false);
      case 4:
        return _irr07WhichConjugate(r);
      default:
        return _irr07SimplifyFirst(r);
    }
  }

  String _fracDisp(String num, int den) {
    if (den == 1) return num;
    return '($num)/$den';
  }

  MathProblem? _irr07OneSqrt(Random r, {required int coeff}) {
    final a = [2, 3, 5, 6, 7][r.nextInt(5)];
    final g = coeff.gcd(a);
    final numC = coeff ~/ g;
    final den = a ~/ g;
    final num = _formatSimplifiedSqrt(numC, a);
    final correct = _fracDisp(num, den);
    final q = coeff == 1 ? '1/√$a의 분모를 유리화한 것은?' : '$coeff/√$a의 분모를 유리화한 것은?';
    return _absFourChoice(
      stem: q,
      correct: correct,
      distractors: [
        _formatSimplifiedSqrt(coeff, a),
        _fracDisp(_formatSimplifiedSqrt(1, a), a),
        _fracDisp(_formatSimplifiedSqrt(numC, a), den == 1 ? a : den + 1),
        '$a/√$a',
      ],
      left: '【적용공식】\n1/√a = √a/a\n\n정답 $correct',
      right:
          '분자와 분모에 √$a를 곱하면 ${_formatSimplifiedSqrt(coeff, a)}/$a입니다. '
          '${g > 1 ? '약분하면 $correct입니다.' : '분모가 유리수 $a입니다.'}',
      hint: '분모가 √a 하나이면 같은 √a를 곱합니다.',
    );
  }

  MathProblem? _irr07ConjugateFrac(Random r, {required bool plusDenom}) {
    final a = 2 + r.nextInt(4);
    final b = [2, 3, 5, 6, 7][r.nextInt(5)];
    if (a * a - b <= 0) return null;
    final den = a * a - b;
    final sign = plusDenom ? 1 : -1;
    final conjP = plusDenom ? -1 : 1;
    final num = _formatMix(a, conjP, b);
    final ans = _fracDisp(num, den);
    return _absFourChoice(
      stem: '1/${_binomMix(a, sign, b)}의 분모를 유리화한 결과는?',
      correct: ans,
      distractors: [
        _fracDisp(_formatMix(a, sign, b), den),
        _fracDisp(num, a * a + b),
        num,
        _fracDisp(num, a),
      ],
      left: '【적용공식】\n분모 a+√b → 켤레 a−√b\n(a+√b)(a−√b)=a²−b\n\n정답 $ans',
      right:
          '분자와 분모에 ${_binomMix(a, conjP, b)}를 곱하면 분모는 $a²−$b=$den입니다. '
          '따라서 $ans입니다. 분모에 근호가 남아 있으면 아직 끝나지 않습니다.',
      hint: '두 항이면 부호만 반대인 켤레식을 곱합니다.',
    );
  }

  MathProblem? _irr07WhichConjugate(Random r) {
    final a = 3 + r.nextInt(4);
    final b = [2, 3, 5, 6, 7][r.nextInt(5)];
    if (a * a - b <= 0) return null;
    final plus = r.nextBool();
    final denom = _binomMix(a, plus ? 1 : -1, b);
    final correct = _binomMix(
      a,
      plus ? -1 : 1,
      b,
    ).replaceAll('(', '').replaceAll(')', '');
    final same = _binomMix(
      a,
      plus ? 1 : -1,
      b,
    ).replaceAll('(', '').replaceAll(')', '');
    return _absFourChoice(
      stem: '1/$denom의 분모를 유리화할 때 분자와 분모에 곱해야 하는 식은?',
      correct: correct,
      distractors: [same, '√$b', '−√$b'],
      left: '【적용공식】\na+√b의 켤레는 a−√b\n\n정답 $correct',
      right: '분모 $denom의 켤레는 부호를 바꾼 $correct입니다. 같은 식을 곱하면 근호가 남습니다.',
      hint: '두 항의 가운데 부호만 바꿉니다.',
    );
  }

  MathProblem? _irr07SimplifyFirst(Random r) {
    final rest = [2, 3, 5][r.nextInt(3)];
    final k = 2 + r.nextInt(2);
    final n = k * k * rest;
    final c = k; // c/√n = k / (k√rest) = 1/√rest = √rest/rest
    final correct = _fracDisp(_formatSimplifiedSqrt(1, rest), rest);
    return _absFourChoice(
      stem: '$c/√$n을 가장 간단히 나타낸 것은?',
      correct: correct,
      distractors: [
        _formatSimplifiedSqrt(1, rest),
        _formatSimplifiedSqrt(c, rest),
        '1/$k',
        _fracDisp(_formatSimplifiedSqrt(c, rest), n),
      ],
      left: '【적용공식】\n먼저 간단화, 그다음 1/√a=√a/a\n\n정답 $correct',
      right:
          '√$n=${k}√$rest이므로 $c/√$n=$c/${k}√$rest=1/√$rest입니다. '
          '유리화하면 $correct입니다.',
      hint: '√8=2√2처럼 먼저 간단히 하면 유리화가 짧아집니다.',
    );
  }

  int _intSqrt(int n) {
    var x = 1;
    while (x * x < n) {
      x++;
    }
    return x;
  }

  /// √(c+a), √(c−a), √(a−c) 가 자연수가 되는 자연수 a.
  List<int> _irrPlusAValues(int c) {
    final out = <int>[];
    for (var k = 1; k <= 25; k++) {
      final a = k * k - c;
      if (a >= 1) out.add(a);
      if (out.length >= 10) break;
    }
    return out;
  }

  /// k=1이 가장 큰 a.
  List<int> _irrMinusAValues(int c) {
    final out = <int>[];
    for (var k = 1; k * k <= c - 1; k++) {
      final a = c - k * k;
      if (a >= 1) out.add(a);
    }
    return out;
  }

  List<int> _irrAMinusCValues(int c, {int maxA = 80}) {
    final out = <int>[];
    for (var k = 1; ; k++) {
      final a = k * k + c;
      if (a > maxA) break;
      out.add(a);
    }
    return out;
  }

  MathProblem? _oneIrr12(int index, Random r) {
    switch (index % 7) {
      case 0:
      case 1:
        {
          final c = [3, 5, 7, 8, 10, 12, 15, 18, 20, 24][r.nextInt(10)];
          final vals = _irrPlusAValues(c);
          if (vals.length < 3) return null;
          final nth = 1 + r.nextInt(3); // 1,2,3번째 작은
          final useX = r.nextBool();
          final inside = useX ? 'x+$c' : 'a+$c';
          final unk = useX ? 'x' : 'a';
          if (nth == 1) {
            return MathProblem(
              question: '√($inside) 이 자연수가 되게 하는 가장 작은 자연수 $unk 는?',
              answer: '${vals.first}',
              explanation: DualPaneText.encode(
                '정답 ${vals.first}\n$unk = k² − $c',
                '√($inside)=k(자연수)이면 $inside=k². $unk=k²−$c 이고 $unk≥1 이므로 k²≥${c + 1}. '
                    '가능한 $unk : ${vals.take(4).join(', ')}, … 가장 작은 값은 ${vals.first}입니다. '
                    '검산: √(${c}+${vals.first})=√${c + vals.first}.',
              ),
              horizontalLayout: true,
              hint: '근호 안 = 1,4,9,… 이 되게 $unk 를 찾습니다.',
            );
          }
          return MathProblem(
            question: '√($inside) 이 자연수가 되게 하는 자연수 $unk 중 ${nth}번째로 작은 값은?',
            answer: '${vals[nth - 1]}',
            explanation: DualPaneText.encode(
              '정답 ${vals[nth - 1]}\n작은 것부터 $nth 번째',
              '$unk=k²−$c 를 k가 커지는 순으로 나열하면 ${vals.take(5).join(', ')}, … '
                  '${nth}번째로 작은 값은 ${vals[nth - 1]}입니다.',
            ),
            horizontalLayout: true,
            hint: 'k=1,2,3,… 으로 a=k²−c 를 오름차순 나열합니다.',
          );
        }
      case 2:
      case 3:
      case 4:
        {
          final c = [20, 24, 26, 30, 35, 40, 45, 50][r.nextInt(8)];
          final vals = _irrMinusAValues(c); // 큰 a부터
          if (vals.length < 3) return null;
          final kind = r.nextInt(3);
          if (kind == 0) {
            return MathProblem(
              question: '√($c−a) 이 자연수가 되게 하는 가장 큰 자연수 a는?',
              answer: '${vals.first}',
              explanation: DualPaneText.encode(
                '정답 ${vals.first}\na = $c − k²',
                '√($c−a)=k이면 $c−a=k², a=$c−k². k가 작을수록 a가 큽니다. '
                    'k=1부터 가능한 a: ${vals.take(5).join(', ')}, … 가장 큰 값은 ${vals.first}입니다. '
                    '검산: √($c−${vals.first})=√${c - vals.first}=1.',
              ),
              horizontalLayout: true,
              hint: '근호 안이 1일 때 a가 가장 큽니다.',
            );
          }
          if (kind == 1) {
            final nth = 2 + r.nextInt(2); // 2 or 3
            if (vals.length < nth) return null;
            return MathProblem(
              question: '√($c−a) 이 자연수가 되게 하는 자연수 a 중 ${nth}번째로 큰 값은?',
              answer: '${vals[nth - 1]}',
              explanation: DualPaneText.encode(
                '정답 ${vals[nth - 1]}\n큰 것부터 $nth 번째',
                'a=$c−k² 를 k=1,2,3,… 순으로 나열하면 큰 값부터 ${vals.take(5).join(', ')}, … '
                    '${nth}번째로 큰 값은 ${vals[nth - 1]}입니다.',
              ),
              horizontalLayout: true,
              hint: 'k=1이 가장 큰 a, k=2가 두 번째로 큰 a입니다.',
            );
          }
          return MathProblem(
            question: '√($c−a) 이 자연수가 되게 하는 가장 작은 자연수 a는?',
            answer: '${vals.last}',
            explanation: DualPaneText.encode(
              '정답 ${vals.last}\n가장 큰 k²',
              'a=$c−k² ≥1 이므로 k²≤${c - 1}. 가능한 a(큰 것부터): ${vals.join(', ')}. '
                  '가장 작은 값은 ${vals.last}입니다.',
            ),
            horizontalLayout: true,
            hint: '근호 안이 가장 큰 완전제곱일 때 a가 가장 작습니다.',
          );
        }
      default:
        {
          final c = [3, 5, 6, 7, 8, 10, 12][r.nextInt(7)];
          final cap = [30, 40, 50][r.nextInt(3)];
          final vals = _irrAMinusCValues(c, maxA: cap);
          if (vals.length < 3) return null;
          final kind = r.nextInt(3);
          if (kind == 0) {
            return MathProblem(
              question: '√(a−$c) 이 자연수가 되게 하는 가장 작은 자연수 a는?',
              answer: '${vals.first}',
              explanation: DualPaneText.encode(
                '정답 ${vals.first}\na = k² + $c',
                '√(a−$c)=k이면 a−$c=k², a=k²+$c. k=1일 때 a=${1 + c}가 가장 작습니다. '
                    '검산: √(${vals.first}−$c)=√${vals.first - c}.',
              ),
              horizontalLayout: true,
              hint: 'a−c=1일 때가 가장 작은 a입니다.',
            );
          }
          if (kind == 1) {
            return MathProblem(
              question: '√(a−$c) 이 자연수가 되고 a ≤ $cap 일 때, 가장 큰 자연수 a는?',
              answer: '${vals.last}',
              explanation: DualPaneText.encode(
                '정답 ${vals.last}\na ≤ $cap',
                'a=k²+$c ≤ $cap 인 완전제곱을 나열하면 ${vals.join(', ')}. '
                    '가장 큰 값은 ${vals.last}입니다.',
              ),
              horizontalLayout: true,
              hint: 'a=k²+c 를 상한 이하에서 가장 큰 k로 찾습니다.',
            );
          }
          final nth = 2;
          return MathProblem(
            question: '√(a−$c) 이 자연수가 되고 a ≤ $cap 일 때, 2번째로 큰 자연수 a는?',
            answer: '${vals[vals.length - nth]}',
            explanation: DualPaneText.encode(
              '정답 ${vals[vals.length - nth]}\n큰 것부터 2번째',
              'a ≤ $cap 인 값: ${vals.join(', ')}. 큰 것부터 보면 ${vals.reversed.join(', ')}. '
                  '2번째로 큰 값은 ${vals[vals.length - nth]}입니다.',
            ),
            horizontalLayout: true,
            hint: '상한 안에서 가능한 a를 큰 것부터 셉니다.',
          );
        }
    }
  }

  List<int> _xsSqrtAOverX(int a) {
    final out = <int>[];
    for (var k = 1; k * k <= a; k++) {
      if (a % (k * k) == 0) out.add(a ~/ (k * k));
    }
    out.sort();
    return out;
  }

  List<int> _xsSqrtAX(int a, {int maxX = 72}) {
    final seen = <int>{};
    for (var k = 1; k * k <= a * maxX; k++) {
      if (k * k % a != 0) continue;
      final x = (k * k) ~/ a;
      if (x >= 1 && x <= maxX) seen.add(x);
    }
    final out = seen.toList()..sort();
    return out;
  }

  MathProblem? _oneIrr13(int index, Random r) {
    switch (index % 6) {
      case 0:
      case 1:
      case 2:
        {
          final a = [16, 36, 48, 64, 72, 80, 100, 144][r.nextInt(8)];
          final xs = _xsSqrtAOverX(a);
          if (xs.length < 3) return null;
          final kind = r.nextInt(4);
          if (kind == 0) {
            return MathProblem(
              question: '√($a/x) 이 자연수가 되게 하는 자연수 x의 개수는?',
              answer: '${xs.length}',
              explanation: DualPaneText.encode(
                '정답 ${xs.length}\nx = $a / k²',
                '√($a/x)=k이면 $a/x=k², x=$a/k². k²이 $a 의 약수여야 합니다. '
                    '가능한 x(작은 것부터): ${xs.join(', ')}. 모두 ${xs.length}개입니다.',
              ),
              horizontalLayout: true,
              hint: 'A/x 가 1,4,9,… 이고 x가 자연수가 되게 나열합니다.',
            );
          }
          if (kind == 1) {
            return MathProblem(
              question: '√($a/x) 이 자연수가 되게 하는 가장 큰 자연수 x는?',
              answer: '${xs.last}',
              explanation: DualPaneText.encode(
                '정답 ${xs.last}\nk=1일 때 x=$a',
                'x=$a/k² 이므로 k=1일 때 x가 가장 큽니다. 가능한 x: ${xs.join(', ')}. 가장 큰 값은 ${xs.last}입니다. '
                    '검산: √($a/${xs.last})=√1=1.',
              ),
              horizontalLayout: true,
              hint: '근호 안이 1일 때 x가 가장 큽니다.',
            );
          }
          if (kind == 2) {
            return MathProblem(
              question: '√($a/x) 이 자연수가 되게 하는 가장 작은 자연수 x는?',
              answer: '${xs.first}',
              explanation: DualPaneText.encode(
                '정답 ${xs.first}\n가장 큰 k²',
                '가능한 x(작은 것부터): ${xs.join(', ')}. 가장 작은 값은 ${xs.first}입니다. '
                    '검산: √($a/${xs.first})=√${a ~/ xs.first}.',
              ),
              horizontalLayout: true,
              hint: '근호 안이 가장 큰 완전제곱일 때 x가 가장 작습니다.',
            );
          }
          final nth = 2;
          return MathProblem(
            question: '√($a/x) 이 자연수가 되게 하는 자연수 x 중 2번째로 큰 값은?',
            answer: '${xs[xs.length - nth]}',
            explanation: DualPaneText.encode(
              '정답 ${xs[xs.length - nth]}\n큰 것부터 2번째',
              '가능한 x: ${xs.join(', ')}. 큰 것부터 ${xs.reversed.join(', ')}. '
                  '2번째로 큰 값은 ${xs[xs.length - nth]}입니다.',
            ),
            horizontalLayout: true,
            hint: '가능한 x를 큰 것부터 셉니다.',
          );
        }
      default:
        {
          final a = [8, 12, 18, 20, 24, 27, 32, 45][r.nextInt(8)];
          const cap = 72;
          final xs = _xsSqrtAX(a, maxX: cap);
          if (xs.length < 3) return null;
          final kind = r.nextInt(4);
          if (kind == 0) {
            return MathProblem(
              question: '√(${a}x) 이 자연수가 되게 하는 가장 작은 자연수 x는?',
              answer: '${xs.first}',
              explanation: DualPaneText.encode(
                '정답 ${xs.first}\nx = k² / $a',
                '√(${a}x)=k이면 ${a}x=k², x=k²/$a. x가 자연수가 되는 가장 작은 값은 ${xs.first}입니다. '
                    '검산: √($a×${xs.first})=√${a * xs.first}.',
              ),
              horizontalLayout: true,
              hint: '${a}x 가 완전제곱이 되는 가장 작은 x를 찾습니다.',
            );
          }
          if (kind == 1) {
            return MathProblem(
              question: '√(${a}x) 이 자연수가 되고 x ≤ $cap 일 때, 자연수 x의 개수는?',
              answer: '${xs.length}',
              explanation: DualPaneText.encode(
                '정답 ${xs.length}\nx ≤ $cap',
                'x=k²/$a 이고 1≤x≤$cap. 가능한 x: ${xs.join(', ')}. 모두 ${xs.length}개입니다.',
              ),
              horizontalLayout: true,
              hint: '상한 안에서 k²이 $a 의 배수가 되는 x를 셉니다.',
            );
          }
          if (kind == 2) {
            return MathProblem(
              question: '√(${a}x) 이 자연수가 되고 x ≤ $cap 일 때, 가장 큰 자연수 x는?',
              answer: '${xs.last}',
              explanation: DualPaneText.encode(
                '정답 ${xs.last}\nx ≤ $cap 중 최대',
                '가능한 x: ${xs.join(', ')}. 가장 큰 값은 ${xs.last}입니다.',
              ),
              horizontalLayout: true,
              hint: '상한 이하에서 k²/$a 가 가장 큰 값을 고릅니다.',
            );
          }
          return MathProblem(
            question: '√(${a}x) 이 자연수가 되고 x ≤ $cap 일 때, 2번째로 작은 자연수 x는?',
            answer: '${xs[1]}',
            explanation: DualPaneText.encode(
              '정답 ${xs[1]}\n작은 것부터 2번째',
              '가능한 x(작은 것부터): ${xs.join(', ')}. 2번째로 작은 값은 ${xs[1]}입니다.',
            ),
            horizontalLayout: true,
            hint: '가능한 x를 오름차순으로 나열합니다.',
          );
        }
    }
  }

  MathProblem? _oneIrr14(int index, Random r) {
    final c = [2, 3, 4, 5, 6, 7, 8][r.nextInt(7)];
    final n = 2 + r.nextInt(8);
    switch (index % 8) {
      case 0:
        return MathProblem(
          question: '√(($n)²) 의 값은? (단, 제곱근 기호는 0 이상)',
          answer: '$n',
          explanation: DualPaneText.encode(
            '정답 $n\n√(($n)²)=|$n|=$n',
            '$n 은 양수이므로 |$n|=$n 입니다. √(($n)²)=√${n * n}=$n.',
          ),
          horizontalLayout: true,
          hint: '√(수²)=|수| 입니다.',
        );
      case 1:
        return MathProblem(
          question: '√((−$n)²) 의 값은?',
          answer: '$n',
          explanation: DualPaneText.encode(
            '정답 $n\n√((−$n)²)=|$n|=$n',
            '(−$n)²=${n * n} 이므로 √((−$n)²)=√${n * n}=$n 입니다. −$n 이 아닙니다. √ 는 0 이상만 가리킵니다.',
          ),
          horizontalLayout: true,
          hint: '음수를 제곱한 뒤 근호를 씌우면 절댓값이 됩니다.',
        );
      case 2:
        return _absFourChoice(
          stem: '√(n²) 과 항상 같은 것은?',
          correct: '|n|',
          distractors: ['n', '−n', 'n²'],
          left: '정답 |n|\n√(n²)=|n|',
          right:
              '근호는 양의 제곱근만 나타냅니다. n이 음수여도 √(n²)은 양수이므로 n이 아니라 |n|입니다. '
              '예: n=−3, √9=3=|-3|.',
          hint: '√(n²)=|n|',
        );
      case 3:
        return _absFourChoice(
          stem: 'a < $c 일 때 √((a−$c)²) 과 같은 것은?',
          correct: '$c−a',
          distractors: ['a−$c', 'a+$c', '|a|−$c'],
          left: '정답 $c−a\na<$c 이면 |a−$c|=$c−a',
          right:
              '√((a−$c)²)=|a−$c|. a<$c 이면 a−$c<0 이므로 |a−$c|=$c−a 입니다. '
              'a−$c 를 그대로 두면 음수가 되어 근호의 값과 다릅니다.',
          hint: '기준보다 작으면 빼는 순서를 뒤집습니다.',
        );
      case 4:
        return _absFourChoice(
          stem: 'a > $c 일 때 √(($c−a)²) 과 같은 것은?',
          correct: 'a−$c',
          distractors: ['$c−a', 'a+$c', '−a−$c'],
          left: '정답 a−$c\na>$c 이면 |$c−a|=a−$c',
          right: '√(($c−a)²)=|$c−a|=|a−$c|. a>$c 이면 a−$c>0 이므로 결과는 a−$c 입니다.',
          hint: '√((c−a)²)=|c−a|=|a−c|',
        );
      case 5:
        {
          // 0 ≤ a < c : √(a²)+√((a−c)²) = a + (c−a) = c
          return _absFourChoice(
            stem: '0 ≤ a < $c 일 때  √(a²)+√((a−$c)²)  을 간단히 한 것은?',
            correct: '$c',
            distractors: ['2a−$c', '$c−2a', '2a+$c'],
            left: '정답 $c\n|a|+|a−$c|=a+($c−a)',
            right:
                '0≤a<$c 이면 a≥0 이므로 √(a²)=a. a−$c<0 이므로 √((a−$c)²)=$c−a. '
                '더하면 a+($c−a)=$c 입니다. 구간의 한 값으로 검산하면 됩니다.',
            hint: '먼저 절댓값으로 바꾼 뒤, 구간에서 부호를 벗깁니다.',
          );
        }
      case 6:
        {
          // a < 0 < c: |a|+|a-c| = -a + (c-a) = c-2a
          return _absFourChoice(
            stem: 'a < 0 일 때  √(a²)+√((a−$c)²)  을 간단히 한 것은?',
            correct: '$c−2a',
            distractors: ['$c', '2a−$c', '2a+$c'],
            left: '정답 $c−2a\n−a + ($c−a)',
            right:
                'a<0 이면 √(a²)=−a. a<$c 이므로 √((a−$c)²)=$c−a. '
                '합은 −a+$c−a=$c−2a 입니다.',
            hint: 'a가 0보다 작으면 √(a²)=−a 입니다.',
          );
        }
      default:
        {
          // a > c: |a|+|a-c| = a + (a-c) = 2a-c
          return _absFourChoice(
            stem: 'a > $c 일 때  √(a²)+√((a−$c)²)  을 간단히 한 것은?',
            correct: '2a−$c',
            distractors: ['$c', '$c−2a', '2a+$c'],
            left: '정답 2a−$c\na+(a−$c)',
            right:
                'a>$c>0 이면 √(a²)=a, √((a−$c)²)=a−$c. '
                '더하면 a+(a−$c)=2a−$c 입니다.',
            hint: '둘 다 기준보다 크면 절댓값을 그대로 벗깁니다.',
          );
        }
    }
  }

  MathProblem? _irrLargerMc({
    required String stem,
    required String larger,
    required String smaller,
    required String why,
    String? hint,
  }) {
    return _absFourChoice(
      stem: stem,
      correct: larger,
      distractors: [smaller, '같다', '비교할 수 없다'],
      left: '【적용공식】\n양수끼리 제곱 비교 또는 같은 근호는 안을 비교\n\n정답 $larger',
      right: why,
      hint: hint ?? '제곱하거나 완전제곱 사이에 놓고 비교합니다.',
    );
  }

  MathProblem? _oneIrr08(int index, Random r) {
    switch (index % 7) {
      case 0:
        {
          var a = 2 + r.nextInt(12);
          var b = a + 1 + r.nextInt(8);
          if (r.nextBool()) {
            final t = a;
            a = b;
            b = t;
          }
          final larger = a > b ? '√$a' : '√$b';
          final smaller = a > b ? '√$b' : '√$a';
          return _irrLargerMc(
            stem: '√$a와 √$b 중 큰 수는?',
            larger: larger,
            smaller: smaller,
            why:
                '둘 다 양수이므로 근호 안을 비교합니다. $a와 $b 중 큰 쪽이 ${a > b ? a : b}이므로 $larger가 더 큽니다.',
            hint: '같은 근호는 안이 클수록 큽니다.',
          );
        }
      case 1:
        {
          final k = 2 + r.nextInt(8);
          final delta = 1 + r.nextInt(6);
          final biggerRoot = r.nextBool();
          final m = biggerRoot ? k * k + delta : k * k - delta;
          if (m <= 1) return null;
          final rootLarger = k * k < m;
          return _irrLargerMc(
            stem: '$k와 √$m 중 큰 수는?',
            larger: rootLarger ? '√$m' : '$k',
            smaller: rootLarger ? '$k' : '√$m',
            why:
                '$k²=${k * k}과 $m을 비교합니다. ${k * k}${rootLarger ? '<' : '>'}$m이므로 '
                '${rootLarger ? '$k<√$m' : '$k>√$m'}입니다. 소수 근삿값까지 구할 필요는 없습니다.',
            hint: '정수 쪽을 제곱해 근호 안과 비교합니다.',
          );
        }
      case 2:
        {
          final n = 2 + r.nextInt(8);
          final gap = (n + 1) * (n + 1) - n * n - 1;
          if (gap < 1) return null;
          final m = n * n + 1 + r.nextInt(gap);
          return _absFourChoice(
            stem: '√$m을 두 연속한 정수 사이에 나타낸 것은?',
            correct: '$n<√$m<${n + 1}',
            distractors: ['${n - 1}<√$m<$n', '${n + 1}<√$m<${n + 2}', '√$m=$n'],
            left: '【적용공식】\nn²<m<(n+1)² ⇒ n<√m<n+1\n\n정답 $n<√$m<${n + 1}',
            right: '${n * n}<$m<${(n + 1) * (n + 1)}이므로 $n<√$m<${n + 1}입니다.',
            hint: '근호 안을 가까운 두 완전제곱 사이에 끼웁니다.',
          );
        }
      case 3:
        return _irrApproxRange(r, twoDigits: false);
      case 4:
        return _irrApproxRange(r, twoDigits: true);
      case 5:
        {
          const rows = [
            (5, '2.2', '4.84'),
            (2, '1.4', '1.96'),
            (10, '3.1', '9.61'),
          ];
          final row = rows[r.nextInt(rows.length)];
          return _irrLargerMc(
            stem: '√${row.$1}와 ${row.$2} 중 큰 수는?',
            larger: '√${row.$1}',
            smaller: row.$2,
            why: '${row.$2}²=${row.$3}<${row.$1}이므로 ${row.$2}<√${row.$1}입니다.',
            hint: '소수와 근호도 소수를 제곱해 비교합니다.',
          );
        }
      default:
        return _absFourChoice(
          stem: '다음 중 항상 옳은 것은?',
          correct: '0<a<b이면 √a<√b이다',
          distractors: ['√a+√b=√(a+b)이다', '√a>a이다', '정수가 무리수보다 항상 크다'],
          left: '【적용공식】\n양수에서 근호 안이 클수록 크다\n√a+√b≠√(a+b)\n\n정답: 근호 안 비교',
          right: '양수끼리는 a<b이면 √a<√b입니다. √4+√9=5이고 √13≠5이므로 근호 안을 더하면 안 됩니다.',
          hint: '제곱 비교는 0 이상인 수끼리 사용합니다.',
        );
    }
  }

  MathProblem? _irrApproxRange(Random r, {required bool twoDigits}) {
    if (twoDigits) {
      return _absFourChoice(
        stem: '√2의 범위로 옳은 것은?',
        correct: '1.41<√2<1.42',
        distractors: ['1.40<√2<1.41', '1.42<√2<1.43', '1.43<√2<1.44'],
        left: '【적용공식】\na²<m<b²이면 a<√m<b\n\n정답 1.41<√2<1.42',
        right:
            '1.41²=1.9881<2<2.0164=1.42²이므로 1.41<√2<1.42입니다. 제곱으로 범위를 증명합니다.',
        hint: '소수 둘째 자리는 0.01 간격의 두 수를 제곱합니다.',
      );
    }
    const rows = [
      (2, '1.4', '1.5', '1.96', '2.25'),
      (7, '2.6', '2.7', '6.76', '7.29'),
      (5, '2.2', '2.3', '4.84', '5.29'),
      (10, '3.1', '3.2', '9.61', '10.24'),
    ];
    final row = rows[r.nextInt(rows.length)];
    return _absFourChoice(
      stem: '√${row.$1}의 범위로 옳은 것은?',
      correct: '${row.$2}<√${row.$1}<${row.$3}',
      distractors: [
        '${row.$2}<√${row.$1}<${row.$2}',
        '${(double.parse(row.$2) - 0.1).toStringAsFixed(1)}<√${row.$1}<${row.$2}',
        '${row.$3}<√${row.$1}<${(double.parse(row.$3) + 0.1).toStringAsFixed(1)}',
      ],
      left: '【적용공식】\na²<m<b²이면 a<√m<b\n\n정답 ${row.$2}<√${row.$1}<${row.$3}',
      right:
          '${row.$2}²=${row.$4}<${row.$1}<${row.$5}=${row.$3}²이므로 '
          '${row.$2}<√${row.$1}<${row.$3}입니다.',
      hint: '소수 한 자리는 0.1 간격의 두 수를 제곱합니다.',
    );
  }

  MathProblem? _oneIrr09(int index, Random r) {
    switch (index % 7) {
      case 0:
        {
          final b = [2, 3, 5, 7][r.nextInt(4)];
          var a = 2 + r.nextInt(6);
          var c = 2 + r.nextInt(6);
          if (a == c) c++;
          final larger = a > c ? '$a√$b' : '$c√$b';
          final smaller = a > c ? '$c√$b' : '$a√$b';
          return _irrLargerMc(
            stem: '$a√$b와 $c√$b 중 큰 수는?',
            larger: larger,
            smaller: smaller,
            why: '근호가 같은 양수이므로 계수 $a와 $c만 비교합니다.',
            hint: '같은 근호면 계수만 비교합니다.',
          );
        }
      case 1:
        {
          final a = 2 + r.nextInt(4);
          final b = [2, 3, 5][r.nextInt(3)];
          final c = a + 1 + r.nextInt(3);
          final d = [2, 3, 5, 6, 7].firstWhere((x) => x != b, orElse: () => 7);
          final lsq = a * a * b;
          final rsq = c * c * d;
          if (lsq == rsq) return null;
          final leftBigger = lsq > rsq;
          return _irrLargerMc(
            stem: '$a√$b와 $c√$d 중 큰 수는?',
            larger: leftBigger ? '$a√$b' : '$c√$d',
            smaller: leftBigger ? '$c√$d' : '$a√$b',
            why:
                '근호가 다르므로 계수만 보면 안 됩니다. ($a√$b)²=$lsq, ($c√$d)²=$rsq. '
                '$lsq${leftBigger ? '>' : '<'}$rsq이므로 ${leftBigger ? '$a√$b' : '$c√$d'}가 더 큽니다.',
            hint: '양수끼리 통째로 제곱해 비교합니다.',
          );
        }
      case 2:
        {
          final a = 2 + r.nextInt(5);
          final b = [2, 3, 5, 6, 7][r.nextInt(5)];
          final k = 3 + r.nextInt(8);
          final leftSq = a * a * b;
          final rightSq = k * k;
          if (leftSq == rightSq) return null;
          final rootLarger = leftSq > rightSq;
          return _irrLargerMc(
            stem: '$a√$b와 $k 중 큰 수는?',
            larger: rootLarger ? '$a√$b' : '$k',
            smaller: rootLarger ? '$k' : '$a√$b',
            why:
                '둘 다 양수이므로 제곱합니다. ($a√$b)²=$leftSq, $k²=$rightSq. '
                '$leftSq${rootLarger ? '>' : '<'}$rightSq이므로 ${rootLarger ? '$a√$b>$k' : '$a√$b<$k'}입니다.',
            hint: '(a√b)²=a²·b와 정수²를 비교합니다.',
          );
        }
      case 3:
        return _irrLargerMc(
          stem: '3√8과 5√3 중 큰 수는?',
          larger: '5√3',
          smaller: '3√8',
          why: '3√8=6√2입니다. 제곱하면 72와 75이므로 5√3이 더 큽니다.',
          hint: '가능하면 근호를 간단히 한 뒤 제곱합니다.',
        );
      case 4:
        return _absFourChoice(
          stem: '2√8과 4√2의 관계는?',
          correct: '같다',
          distractors: ['2√8이 크다', '4√2가 크다', '비교할 수 없다'],
          left: '【적용공식】\n먼저 간단화\n\n정답 같다',
          right: '2√8=2×2√2=4√2이므로 같은 수입니다.',
          hint: '먼저 간단히 하면 같은 식인지 바로 보입니다.',
        );
      case 5:
        return _irrLargerMc(
          stem: '−3√2와 2√5 중 큰 수는?',
          larger: '2√5',
          smaller: '−3√2',
          why: '−3√2는 음수이고 2√5는 양수이므로 제곱할 필요 없이 2√5가 더 큽니다.',
          hint: '제곱하기 전에 부호를 먼저 봅니다.',
        );
      default:
        return _absFourChoice(
          stem: '5√2와 7을 비교하는 바른 방법은?',
          correct: '(5√2)²=50, 7²=49이므로 5√2>7',
          distractors: [
            '계수 5와 7만 비교하면 7이 더 크다',
            '√2≈1이므로 5√2=5<7',
            '근호가 있으면 항상 정수가 더 크다',
          ],
          left: '【적용공식】\n양수끼리 통째로 제곱\n\n정답: (5√2)²=50>49',
          right: '5√2와 7은 모두 양수입니다. 제곱하면 50과 49이므로 5√2가 더 큽니다. 계수만 보면 안 됩니다.',
          hint: '계수가 있으면 a²×b와 정수²를 비교합니다.',
        );
    }
  }

  MathProblem? _oneIrr10(int index, Random r) {
    switch (index % 7) {
      case 0:
        {
          final k = 2 + r.nextInt(6);
          final n = 1 + r.nextInt(4);
          final span = 2 * n;
          if (span < 1) return null;
          final m = n * n + 1 + r.nextInt(span);
          return _absFourChoice(
            stem: '$k+√$m이 놓이는 범위로 옳은 것은?',
            correct: '${k + n}과 ${k + n + 1} 사이',
            distractors: [
              '${k + n - 1}과 ${k + n} 사이',
              '${k + n + 1}과 ${k + n + 2} 사이',
              '${k + n + 2}과 ${k + n + 3} 사이',
            ],
            left:
                '【적용공식】\n근호의 범위를 구한 뒤 정수를 더한다\n\n정답 ${k + n}과 ${k + n + 1} 사이',
            right:
                '$n²=${n * n}<$m<${(n + 1) * (n + 1)}이므로 $n<√$m<${n + 1}. '
                '양변에 $k를 더하면 ${k + n}<$k+√$m<${k + n + 1}입니다.',
            hint: '무리수 부분의 범위를 먼저 찾고 정수를 더합니다.',
          );
        }
      case 1:
        return _absFourChoice(
          stem: '14+2√7이 놓이는 범위는?',
          correct: '19와 20 사이',
          distractors: ['18과 19 사이', '20과 21 사이', '21과 22 사이'],
          left: '【적용공식】\na√b=√(a²b)\n\n정답 19와 20 사이',
          right: '2√7=√28이고 25<28<36이므로 5<2√7<6입니다. 따라서 19<14+2√7<20입니다.',
          hint: '양수 a√b는 a²b의 완전제곱 위치로 범위를 찾습니다.',
        );
      case 2:
        return _irrLargerMc(
          stem: '14+2√7과 16+√5 중 큰 수는?',
          larger: '14+2√7',
          smaller: '16+√5',
          why: '14+2√7은 19보다 크고, 16+√5는 19보다 작습니다. 범위가 겹치지 않으므로 14+2√7이 더 큽니다.',
          hint: '범위가 분리되면 근삿값을 더 구하지 않습니다.',
        );
      case 3:
        {
          final k = 2 + r.nextInt(4);
          final p = k + 2 + r.nextInt(3);
          return _irrLargerMc(
            stem: '$k+√2와 $p 중 큰 수는?',
            larger: '$p',
            smaller: '$k+√2',
            why:
                '공통 정수 $k를 빼면 √2와 ${p - k}의 비교입니다. 2<${(p - k) * (p - k)}이므로 √2<${p - k}, '
                '따라서 $k+√2<$p입니다.',
            hint: '공통 정수를 없애고 남은 무리수와 정수를 비교합니다.',
          );
        }
      case 4:
        return _irrLargerMc(
          stem: '3+√2와 4.4 중 큰 수는?',
          larger: '3+√2',
          smaller: '4.4',
          why: '1.4²=1.96<2이므로 √2>1.4입니다. 따라서 3+√2>4.4입니다.',
          hint: '정수 범위가 부족하면 소수를 제곱해 범위를 좁힙니다.',
        );
      case 5:
        return _irrLargerMc(
          stem: '5+√15와 9 중 큰 수는?',
          larger: '9',
          smaller: '5+√15',
          why: '3<√15<4이므로 8<5+√15<9입니다. 따라서 5+√15<9입니다.',
          hint: '완전제곱 사이에 끼운 뒤 정수를 더합니다.',
        );
      default:
        return _absFourChoice(
          stem: '두 식의 범위를 구했더니 모두 8과 10 사이였다. 이 정보만으로 대소를 확정할 수 있는가?',
          correct: '이 범위만으로는 부족하다',
          distractors: ['항상 첫째 식이 크다', '항상 둘째 식이 크다', '항상 같다'],
          left: '【적용공식】\n범위가 겹치면 그 정보만으로는 부족\n\n정답: 부족하다',
          right: '범위가 겹치면 더 좁히거나 두 식의 차이를 비교해야 합니다. 다음 단계는 A−B의 부호입니다.',
          hint: '겹친다고 바로 비교할 수 없다고만 하지 말고, 다음 방법을 고릅니다.',
        );
    }
  }

  MathProblem? _oneIrr11(int index, Random r) {
    switch (index % 8) {
      case 0:
        return _irrLargerMc(
          stem: 'A=3√2+2√5, B=5√2+√5일 때 큰 수는?',
          larger: 'B',
          smaller: 'A',
          why: 'A−B=√5−2√2입니다. 제곱하면 5와 8이므로 √5<2√2, 따라서 A−B<0이고 B가 더 큽니다.',
          hint: '범위가 겹치면 A−B를 정리해 부호를 봅니다.',
        );
      case 1:
        return _irrLargerMc(
          stem: 'A=4√3+√2, B=2√3+3√2일 때 큰 수는?',
          larger: 'A',
          smaller: 'B',
          why: 'A−B=2√3−2√2=2(√3−√2)>0이므로 A가 더 큽니다.',
          hint: '같은 근호끼리 빼서 남는 식의 부호를 봅니다.',
        );
      case 2:
        return _irrLargerMc(
          stem: 'A=2√7+3√2, B=4√7+√2일 때 큰 수는?',
          larger: 'B',
          smaller: 'A',
          why: 'A−B=2√2−2√7=2(√2−√7)<0이므로 B가 더 큽니다.',
          hint: '동류항을 묶은 뒤 남은 근호의 대소를 봅니다.',
        );
      case 3:
        return _absFourChoice(
          stem: '√2의 범위를 소수 둘째 자리까지 바르게 나타낸 것은?',
          correct: '1.41<√2<1.42',
          distractors: ['1.40<√2<1.41', '1.42<√2<1.43', '1.43<√2<1.44'],
          left: '【적용공식】\n0.01 간격의 두 수를 제곱\n\n정답 1.41<√2<1.42',
          right: '1.41²=1.9881<2<2.0164=1.42²입니다.',
          hint: '자릿수를 늘리는 것은 제곱 비교의 간격을 줄이는 과정입니다.',
        );
      case 4:
        return _absFourChoice(
          stem: '3+√2의 범위로 옳은 것은?',
          correct: '4.4와 4.5 사이',
          distractors: ['4.3과 4.4 사이', '4.5와 4.6 사이', '5와 6 사이'],
          left: '【적용공식】\n1.4<√2<1.5이면 양변에 3을 더한다\n\n정답 4.4와 4.5 사이',
          right: '1.4<√2<1.5이므로 4.4<3+√2<4.5입니다.',
          hint: '근삿값 범위를 정수+무리수 식에 그대로 옮깁니다.',
        );
      case 5:
        return _absFourChoice(
          stem: '√5와 2√2를 비교하는 가장 간단한 방법은?',
          correct: '둘 다 제곱해 5와 8 비교',
          distractors: ['소수 셋째 자리까지 근삿값 계산', '근호를 없애기 위해 더하기', '비교할 수 없다'],
          left: '【적용공식】\n양수끼리는 제곱이 빠르고 정확\n\n정답: 제곱해 5와 8',
          right:
              '두 수가 모두 양수이므로 제곱하면 5<8이 되어 √5<2√2를 알 수 있습니다. 불필요한 근삿값은 쓰지 않습니다.',
          hint: '정확한 제곱 비교가 가능하면 근삿값보다 제곱이 먼저입니다.',
        );
      case 6:
        return _absFourChoice(
          stem: 'A=√8+√2, B=3√2일 때 관계는?',
          correct: 'A=B',
          distractors: ['A>B', 'A<B', '비교할 수 없다'],
          left: '【적용공식】\n먼저 간단화\n\n정답 A=B',
          right: '√8=2√2이므로 A=3√2=B입니다. 차이를 만들기 전에 간단히 하면 같음을 바로 알 수 있습니다.',
          hint: '근호를 간단히 한 뒤 차이를 봅니다.',
        );
      default:
        return _absFourChoice(
          stem: '두 식의 정수 범위가 겹치고 동류항 정리가 가능하다. 가장 먼저 할 일은?',
          correct: 'A−B를 만들고 동류항을 정리',
          distractors: ['무조건 소수 넷째 자리까지 계산', '아무 값이나 대입', '비교를 포기'],
          left: '【적용공식】\n범위가 겹치면 차이를 정리\n\n정답: A−B',
          right: '범위가 겹치면 차이를 정리해 부호를 보는 것이 정확하고 빠른 다음 단계입니다.',
          hint: '근삿값은 필요할 때만 보조로 씁니다.',
        );
    }
  }

  List<MathProblem> _generateBasicIrrational(String levelId, int count) {
    final suffix = levelId.substring('M-IRR-'.length);
    final n = int.tryParse(suffix) ?? 1;

    // M-IRR-01~10 전면 개편 (사용자 요청 전체 반영, 확실 검토)
    // - 01 개념: 4지 MC, "파이는 어느 수에 해당하는가?" 등 적합 문장, 50+ while unique variants (다양 템플릿+예: π,e,√비제곱,0.101001..., √9=3 반례 등)
    // - 02 정의: 보기가 완결된 문장, "7의 제곱근은 7루트" 같은 터무니없는 지문 완전 제거. "√7 은 7의 제곱근이며..." 형태.
    // - 04 덧셈, 05 곱셈: blackboardPages 완전 제거, 원래 정답입력란(또는 MC) + 키패드/필기 선택 가능 + 힌트/정답확인 여전히 표시.
    // - 07 유리화: 객관식 MC 구성, 분수 (3-√2)/7 형태 ( / 사용하되 MathExpressionDisplay로 수평선 렌더), 해설=계산 과정 (켤레 곱 → 분모 1 or 숫자, 단계별).
    // - 08 대소: JSON DB 우선 (정수+무리수 비교 포함). 코드 fallback도 int+irr.
    // - 09/10 응용: JSON DB (√(a+8) 자연수 min a 또는 n번째 큰 a, √(20-a) 정수/자연수 a). 답 무한/없음 절대 금지. 중학교 경향 (개수, 최대, 범위).
    // - blackboard: 01/02/08 에만 (개념→정의→대소 앞). 시그마/무관 내용 제거. 오른쪽 칠판 슬라이딩.
    // - 첫5: hint = 친절 teaching (공식+의미+푸는방법). resolver가 <5 에 표시.
    // - 6체크: 입력호환(MC or √지원 입력), 풀이충분, 직관해설, 공식+의미+전략, 초반힌트, 개념레벨(01/02).
    // - rich expl: "왜" + 의미 + 방법 + 전략. horizontal. MC는 1.2.3.4 + shuffle.
    final baseSeed = levelId.hashCode;
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 60) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97 + problems.length * 13);
      switch (n) {
        case 1:
          {
            final p = _oneIrr01(rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 2:
          {
            final p = _oneIrr02(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 3:
          {
            final p = _oneIrr03(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 4:
          {
            final p = _oneIrr04(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 5:
          {
            final p = _oneIrr05(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 6:
          {
            final p = _oneIrr06(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 7:
          {
            final p = _oneIrr07(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 8:
          {
            final p = _oneIrr08(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 9:
          {
            final p = _oneIrr09(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 10:
          {
            final p = _oneIrr10(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 11:
          {
            final p = _oneIrr11(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 12:
          {
            final p = _oneIrr12(problems.length, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 13:
          {
            final p = _oneIrr13(problems.length, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        case 14:
          {
            final p = _oneIrr14(attempts, rng);
            if (p == null || !used.add(p.question)) continue;
            problems.add(p);
            break;
          }
        default:
          {
            final q = '√4 + √9 = ?';
            final ans = '5';
            final expl = '√4=2, √9=3, 합 5 (유리수).';
            if (!used.add(q)) continue;
            problems.add(
              MathProblem(
                question: q,
                answer: ans,
                explanation: expl,
                horizontalLayout: true,
              ),
            );
          }
      }
    }
    return problems;
  }

  String _questionStem(String q) {
    final i = q.indexOf('\n1.');
    if (i >= 0) return q.substring(0, i);
    final j = q.indexOf('\n(답:');
    if (j >= 0) return q.substring(0, j);
    return q;
  }

  List<MathProblem> _uniqueByStem(List<MathProblem> raw, int count) {
    final seen = <String>{};
    final out = <MathProblem>[];
    for (final p in raw) {
      if (seen.add(_questionStem(p.question))) out.add(p);
      if (out.length >= count) break;
    }
    return out;
  }

  List<MathProblem> _generateHighEquation(
    String levelId,
    int count, {
    String? typeId,
  }) {
    // H-EQ-01~04,16~17: 고등 방정식 (이차 연립 + 고차 인수분해 with 조립제법 + 다항식 나눗셈 + 인수정리)
    //   02: 고차방정식 인수분해 (조립제법)
    //   16: 조립제법 다항식 나눗셈 (몫/나머지, (x-r) 인수)
    //   17: 고차방정식 인수분해와 근 (조립제법 + 유리근정리)
    // H-EQ-05~15: 부등식 (이차, abs, 분수, 연립, 활용)
    // rich expl with 【기본 원리】+왜+과정+의미+검증, MC 4지 + shuffler, horizontal.
    final suffix = levelId.substring('H-EQ-'.length);
    final n = int.tryParse(suffix) ?? 1;
    final baseSeed = levelId.hashCode;
    if (n >= 5 && n <= 15) {
      return _polishHighEquationProblems(
        _generateHighInequality(levelId, count, typeId: typeId),
        levelId,
      );
    }
    final raw = List.generate(count * 8, (i) {
      final rng = Random(baseSeed + i * 23);
      switch (n) {
        case 1: // 이차 이상 연립방정식 (고1) - 대입법 / 인수분해 이용 / 두 식의 차(가감) 후 대입
          // 정확히 사용자 요청 구조:
          // - 대입법 기본
          // - 한 식 인수분해 (또는 =0 구조) 로 일차 관계 → 대입
          // - 두 이차식(a vs b) → 차(빼기) 로 일차 → 대입
          // 문제 + explanation 모두 "왜 이 방법인가", "다른 방법은 왜 어려운가" 를 강조
          // 사용자 요청: 세 가지 주요 구조와 "언제 어떤 방법을" 직감할 수 있게 구성
          // subType 0: 기본 대입법 (선형+이차 또는 간단 대입)
          // subType 1: 한 식 인수분해로 일차 관계 만들기 (이차식=0 형태나 인수 가능한 구조 → 대입)
          // subType 2: 두 이차식(a = b 구조) → 두 식의 차로 일차 얻은 후 대입 (가감법 변형)
          final subType = rng.nextInt(3);
          if (subType == 0) {
            // 1. 대입법을 이용한 연립방정식 (기본)
            final s = 5 + rng.nextInt(4);
            final r1 = rng.nextInt(3);
            final r2 = r1 + 2 + rng.nextInt(2);
            final b = r1 + r2;
            final m = b * s - r1 * r2;
            return MathProblem(
              question: 'x + y = $s\nx² + ${b}y = $m\n이 연립방정식의 해 중 x의 값이 큰 것은?',
              answer: '$r2',
              explanation:
                  '【기본 원리】 대입법\ny = $s - x 를 두 번째 식에 그대로 대입.\n\n【언제 쓰는가】\n한 식이 일차(또는 쉽게 풀 수 있는)이고, 다른 식이 이차 이상일 때 가장 자연스럽다.\n가감법으로 x² 항을 소거하려면 배수를 맞추기 번거롭고, 결과가 복잡한 이차가 된다.\n\n과정:\ny = $s - x 대입\nx² + ${b}($s - x) = $m\n... 정리 → (x - $r1)(x - $r2) = 0\nx = $r1 또는 $r2 (큰 값 $r2)\n\n【직감 포인트】\n"한 변수가 쉽게 풀리면 대입이 최고!"\n\n검증: x=$r2, y=$s-$r2 를 두 원식에 모두 대입 확인.',
              horizontalLayout: true,
            );
          } else if (subType == 1) {
            // 2. 인수분해를 이용한 연립방정식 (이차식=0 또는 인수 가능한 구조)
            // (x-y)² = 상수 형태 → 인수분해로 일차 관계(x-y = k) 얻음
            final d = 1 + rng.nextInt(3);
            // (x−dy)²=d²에는 x−dy=±d 두 가지가 생겨.
            // 양의 가지로 만든 두 해가 실제로 x의 최댓값이 되도록
            // 음의 가지의 이차식은 실근이 없게 y를 음수 구간에서 고른다.
            // 그렇지 않으면 문제의 정답(큰 x)이 숨은 다른 가지에서 바뀔 수 있어.
            final ry1 = -5 + rng.nextInt(3);
            final ry2 = ry1 + 1 + rng.nextInt(2);
            // 두 점이 x²+ky=m도 함께 만족하도록 k를 정한다.
            final rx1 = d * ry1 + d;
            final rx2 = d * ry2 + d;
            final kk = -(d * d) * (ry1 + ry2 + 2);
            final mm = rx1 * rx1 + kk * ry1;
            final d2 = d * d;
            final four = 2 * d;
            return MathProblem(
              question:
                  'x² - ${four}xy + ${d2}y² = $d2\nx² + ${kk}y = $mm\n이 연립방정식의 해 중 x의 값이 큰 것은?',
              answer: '$rx2',
              explanation:
                  '【기본 원리】 인수분해 + 대입\n첫째 식: (x - ${d == 1 ? '' : '$d'}y)² = $d2 → x - ${d == 1 ? '' : '$d'}y = $d (양)\n→ x = ${d == 1 ? '' : '$d'}y + $d (일차 관계)\n\n【언제 쓰는가】\n두 식 모두 이차지만, **한 식이 완전제곱이나 인수분해가 쉬운 형태**일 때.\n기본 대입만 하면 여전히 이차+이차가 되어 복잡하다.\n\n과정:\nx = ${d == 1 ? '' : '$d'}y + $d 를 대입해.\n(${d == 1 ? '' : '$d'}y+$d)² + ${kk}y = $mm\n... → (y - $ry1)(y - $ry2)=0\nx = ${d == 1 ? '' : '$d'}y + $d , 큰 x = $rx2\n\n【직감 포인트】\n한 식이 인수분해로 쪼개지면 일차 관계를 얻어 대입해.\n\n검증: 구한 (x,y)를 원래 두 식에 대입해.',
              horizontalLayout: true,
            );
          } else {
            // 3. 두 식의 차(가감)를 이용한 연립 (이차식=a와 이차식=b 구조)
            // 두 식의 x² + a y² 부분이 같아서 빼면 일차만 남음
            final x1 = rng.nextInt(3);
            final x2 = x1 + 1 + rng.nextInt(2);
            final ss = x2 + 2 + rng.nextInt(4);
            final y1 = ss - x1;
            final y2 = ss - x2;
            final aa = 2;
            final val1 = x1 * x1 + aa * y1 * y1;
            final val2 = x2 * x2 + aa * y2 * y2;
            final diffv = val2 - val1;
            final qq = 3 + rng.nextInt(5);
            final dx = x2 - x1;
            final pp = qq - (diffv ~/ dx);
            final cc = val1 + pp * x1 + qq * y1;
            final delta = ss;
            return MathProblem(
              question:
                  'x² + ${aa}y² + ${pp}x + ${qq}y = $cc\nx² + ${aa}y² + ${pp + 1}x + ${qq + 1}y = ${cc + delta}\n이 연립방정식의 해 중 x의 값이 큰 것은?',
              answer: '$x2',
              explanation:
                  '【기본 원리】 두 식의 차(가감법) → 대입\n두 식에서 **이차 부분(x² + ${aa}y²)이 동일**하므로 둘째 식 - 첫째 식을 하면 이차항이 완전히 사라지고 일차 관계만 남는다.\n\n【언제 쓰는가】\n두 식이 모두 완전한 이차식 형태 (x² + ... = a, x² + ... = b)이고, **인수분해가 어렵거나 명확한 관계가 안 보일 때**.\n기본 대입: y를 풀어서 넣으면 고차가 되고 매우 복잡.\n인수분해: 구조상 쉽게 안 됨.\n→ 그래서 "두 식을 빼서" 선형 관계를 강제로 만든다.\n\n과정:\n둘째 - 첫째\n(1)x + (1)y = $delta\ny = $delta - x\n첫째 식에 대입 → 이차방정식 풀이\n큰 x = $x2\n\n【직감 포인트】\n"두 이차식이 거의 비슷한데 상수항만 다르다? → 바로 빼서 차를 구하자!"\n이게 제일 세련된 방법이다.\n\n검증: ($x2, $y2) 를 두 원식에 대입 확인.',
              horizontalLayout: true,
            );
          }
        case 2: // 고차 방정식 인수분해 (조립제법 · 인수정리) - 고1 핵심
          // parametric: 유리근 + 조립제법으로 cubic 인수분해. MC 인수 or 근.
          final r = (rng.nextBool() ? 1 : -1) * (1 + rng.nextInt(3));
          final s = rng.nextInt(5) - 2;
          final t = rng.nextInt(5) - 2;
          final c2 = s - r;
          final c1 = t - r * s;
          final c0 = -r * t;
          final coeffs = [1, c2, c1, c0];
          final polyStr = _polyStr(coeffs);
          final factor = _linearFactor(r);
          final stem = '$polyStr = 0 을 조립제법으로 인수분해. 인수 (x - k) 는?';
          final correct = factor;
          var opts = [
            correct,
            _linearFactor(r + 1),
            _linearFactor(-r),
            _linearFactor(r - 1),
          ];
          opts.shuffle(rng);
          final ansIdx = opts.indexOf(correct) + 1;
          final quotStr = _polyStr([1, s, t]);
          final reason =
              '【조립제법 (합성제법)】\n$r | 1   $c2   $c1   $c0 \n   |     ${r}   ${r + c2}  ...\n-----------------\n     1   $s   $t   | 0\n→ ($factor)($quotStr) = 0\n고1: 유리근 정리로 후보 테스트 후 조립제법으로 빠르게 인수분해.';
          return MathProblem(
            question:
                stem +
                '\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
            answer: '$ansIdx',
            explanation: '정답: $correct\n$reason',
            horizontalLayout: true,
          );
        case 3: // 부등식의 영역과 그래프 (2변수 반평면·교집합)
          {
            final a = 2 + rng.nextInt(8);
            final kind = rng.nextInt(4);
            late String stem;
            late String correct;
            late List<String> distractors;
            late String left;
            late String right;
            late List<GraphLineDescriptor> lines;
            late List<GridPoint> pts;
            if (kind == 0) {
              stem = '부등식 x≥0, y≥0, x+y≤$a 이 나타내는 영역으로 알맞은 것은?';
              correct = '제1사분면 쪽 삼각형(경계 포함)';
              distractors = ['제3사분면 전체', '직선 x+y=$a 위의 점만', '원점 제외한 전 평면'];
              left = '경계\nx=0, y=0\nx+y=$a\n\n교집합\n= 삼각형';
              right =
                  '세 반평면의 교집합이야.\n'
                  '· x≥0: y축 오른쪽\n'
                  '· y≥0: x축 위\n'
                  '· x+y≤$a: 직선 아래쪽(원점 쪽)\n\n'
                  '꼭짓점 (0,0),($a,0),(0,$a).\n'
                  '≥·≤ 이므로 경계 포함.\n\n'
                  '검산: (1,1) 대입 → 만족하면 내부.';
              lines = [
                GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: -1,
                  slopeDenominator: 1,
                  yIntercept: a,
                ),
              ];
              pts = [const GridPoint(0, 0), GridPoint(a, 0), GridPoint(0, a)];
            } else if (kind == 1) {
              stem = '부등식 x≥0, y≥0, x+y≥$a 이 나타내는 영역으로 알맞은 것은?';
              correct = '제1사분면에서 직선 x+y=$a 의 원점 반대쪽(경계 포함)';
              distractors = [
                '제1사분면 쪽 삼각형(경계 포함)',
                '제3사분면 전체',
                '직선 x+y=$a 위의 점만',
              ];
              left = 'x≥0, y≥0\nx+y≥$a';
              right =
                  '제1사분면 중 직선 위쪽(원점에서 먼 쪽).\n'
                  '꼭짓점은 ($a,0),(0,$a) 에서 바깥으로 열린 영역.\n'
                  '경계 포함.';
              lines = [
                GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: -1,
                  slopeDenominator: 1,
                  yIntercept: a,
                ),
              ];
              pts = [GridPoint(a, 0), GridPoint(0, a)];
            } else if (kind == 2) {
              stem = '부등식 x+y ≤ $a 이 나타내는 영역으로 알맞은 것은?';
              correct = '직선 x+y=$a 의 원점 쪽 반평면(경계 포함)';
              distractors = ['직선 x+y=$a 의 원점 반대쪽 반평면', '제1사분면만', '직선 위의 점만'];
              left = '경계 x+y=$a\n원점 쪽';
              right =
                  '원점 (0,0)을 대입하면 0≤$a 로 참.\n'
                  '원점이 들어가는 반평면이야. 경계 포함.';
              lines = [
                GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: -1,
                  slopeDenominator: 1,
                  yIntercept: a,
                ),
              ];
              pts = [GridPoint(a, 0), GridPoint(0, a), const GridPoint(0, 0)];
            } else {
              stem = '부등식 y≥x, 0≤x≤$a 이 나타내는 영역을 고르세요.';
              correct = '직선 y=x 위쪽, 0≤x≤$a 인 띠(경계 포함)';
              distractors = ['직선 y=x 아래쪽 전체', '제4사분면만', 'x=$a 수직선만'];
              left = 'y=x 위\n0≤x≤$a';
              right =
                  'y=x 보다 위(또는 위)이고 x는 0부터 $a.\n'
                  '검산: ($a,$a) 는 경계, (1,0) 은 y≥x 실패.';
              lines = [
                const GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: 1,
                  slopeDenominator: 1,
                  yIntercept: 0,
                ),
              ];
              pts = [const GridPoint(0, 0), GridPoint(a, a), GridPoint(a, 0)];
            }
            final visualStrip = kind == 3;
            final opts = visualStrip
                ? [...distractors, correct]
                : ([correct, ...distractors]..shuffle(rng));
            final idx = opts.indexOf(correct) + 1;
            return MathProblem(
              question:
                  '$stem\n'
                  '1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
              answer: '$idx',
              explanation: DualPaneText.encode(left, right),
              horizontalLayout: true,
              multipleChoiceGridLayout: true,
              practiceTypeId: visualStrip
                  ? 'plane-inequality-region-visual'
                  : null,
              functionExtras: FunctionProblemExtras(
                kind: FunctionQuizKind.slopeFromGraph,
                graphLines: lines,
                latticePoints: pts,
                showLatticeDots: true,
                showPointCoordinates: true,
              ),
            );
          }
        case 16: // 조립제법을 이용한 다항식의 나눗셈 (H-EQ-16 새 잎)
          // focus: (x-r) 로 나눈 몫과 나머지. 고1 조립제법 직접.
          final r = 1 + rng.nextInt(4);
          final deg = 2 + rng.nextInt(2); // quad or cubic dividend
          List<int> c = List.generate(deg + 1, (_) => rng.nextInt(6) - 2);
          c[0] = c[0].abs() + 1; // leading >0
          // remainder thm: f(r) == remainder when divided by (x-r)
          int fAtR = 0;
          for (final cc in c) fAtR = fAtR * r + cc;
          final poly = _polyStr(c);
          final stem = '$poly 를 (x - $r)으로 나눌 때, 나머지는? (조립제법)';
          final correct = '$fAtR';
          var opts = [correct, '${fAtR + 1}', '${fAtR - 1}', '${(fAtR + 2)}'];
          opts.shuffle(rng);
          final ansIdx = opts.indexOf(correct) + 1;
          final reason =
              '【조립제법 / 나머지정리】\n나머지 = f($r) = $fAtR .\n조립제법으로 마지막 bottom right 값이 나머지.\n몫은 위 행의 숫자들로 구성된 다항식.';
          return MathProblem(
            question:
                stem +
                '\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
            answer: '$ansIdx',
            explanation: '정답: $correct\n$reason',
            horizontalLayout: true,
          );
        case 17: // 고차방정식 인수분해와 근 구하기 (조립제법) H-EQ-17
          // cubic with rational root, use synthetic to get quad factor, ask root or factor
          final r = 1 + rng.nextInt(3);
          final s = rng.nextInt(4) - 1;
          final t = rng.nextInt(4) - 2;
          final c2 = s - r;
          final c1 = t - r * s;
          final c0 = -r * t;
          final coeffs = [1, c2, c1, c0];
          final poly = _polyStr(coeffs);
          final factor = _linearFactor(r);
          final stem = '$poly = 0 을 조립제법으로 인수분해. 한 인수 (x - k) 는?';
          final correct = factor;
          var opts = [
            correct,
            _linearFactor(r + 1),
            _linearFactor(-r),
            _linearFactor(r - 1),
          ];
          opts.shuffle(rng);
          final ansIdx = opts.indexOf(correct) + 1;
          final quotStr = _polyStr([1, s, t]);
          final reason =
              '조립제법:\n$r | 1  $c2  $c1  $c0\n   |     ${r}  ${r * (1) + c2} ...\n→ ($factor)($quotStr) = 0\n근: $r 또는 $quotStr =0 의 근들.';
          return MathProblem(
            question:
                stem +
                '\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
            answer: '$ansIdx',
            explanation: '정답: $correct\n$reason',
            horizontalLayout: true,
          );
        case 18: // 판별식과 근의 종류·매개변수
          {
            // 계수 범위를 넓혀 같은 조건식이 반복되지 않게 해.
            final a = 2 + rng.nextInt(14);
            final boundary = a * a;
            return _highEquationChoice(
              stem:
                  '판별식 D를 이용해 x² + ${2 * a}x + k = 0이 서로 다른 두 실근을 갖도록 하는 조건은?',
              correct: 'k < $boundary',
              distractors: ['k = $boundary', 'k > $boundary', 'k ≤ $boundary'],
              explanation:
                  'D=(${2 * a})²−4k=4($boundary−k)야.\n'
                  '서로 다른 두 실근이면 D>0이므로 k<${boundary}야.',
              rng: rng,
            );
          }
        case 19: // 근과 계수의 관계
          {
            final alpha = 1 + rng.nextInt(4);
            final beta = alpha + 2 + rng.nextInt(3);
            final sum = alpha + beta;
            final product = alpha * beta;
            return _highEquationChoice(
              stem: 'x²−${sum}x+$product=0의 두 근을 α, β라 할 때 α+β는?',
              correct: '$sum',
              distractors: ['$product', '−$sum', '${beta - alpha}'],
              explanation: 'x²−${sum}x+$product=0에서 α+β=−(−$sum)= ${sum}이야.',
              rng: rng,
            );
          }
        case 20: // 이차방정식과 이차함수의 연결
          {
            final first = 2 + rng.nextInt(7);
            final second = first + 1 + rng.nextInt(3);
            final sum = first + second;
            final product = first * second;
            return _highEquationChoice(
              stem: 'y=x²−${sum}x+${product}의 그래프가 x축과 만나는 점은?',
              correct: '($first,0), ($second,0)',
              distractors: ['(0,$product)', '($first,$second)', '($sum,0)'],
              explanation:
                  'x축에서는 y=0이야.\n'
                  'x²−${sum}x+$product=(x−$first)(x−$second)=0이므로\n'
                  'x절편은 ($first,0), ($second,0)이야.',
              rng: rng,
            );
          }
        case 21: // 이차함수와 직선의 위치 관계
          {
            final p = 1 + rng.nextInt(20);
            final lineConstant = p * p;
            return _highEquationChoice(
              stem: 'y=x²과 직선 y=${2 * p}x−${lineConstant}의 위치 관계는?',
              correct: '한 점에서 만난다(접한다)',
              distractors: ['서로 만나지 않는다', '두 점에서 만난다', '직선이 포물선과 일치한다'],
              explanation:
                  '연립하면 x²−${2 * p}x+$lineConstant=0=(x−$p)²이야.\n'
                  'D=0이므로 한 점에서 접해.',
              rng: rng,
            );
          }
        case 22: // 이차함수의 최대·최소
          {
            final vertexX = 1 + rng.nextInt(4);
            final maximum = 5 + rng.nextInt(5);
            return _highEquationChoice(
              stem: '꼭짓점을 이용해 y=−(x−$vertexX)²+${maximum}의 최댓값은?',
              correct: '$maximum',
              distractors: ['$vertexX', '−$maximum', '${maximum + 2}'],
              explanation:
                  '아래로 열린 포물선이고 꼭짓점이 ($vertexX,$maximum)이야.\n'
                  '따라서 최댓값은 ${maximum}이야.',
              rng: rng,
            );
          }
        case 23: // 연립이차부등식
          {
            final offset = rng.nextInt(20);
            final left = 1 + offset;
            final right = 6 + offset;
            final innerLeft = 3 + offset;
            final innerRight = 5 + offset;
            return _highEquationChoice(
              stem:
                  '(x−$left)(x−$right)≤0이고 (x−$innerLeft)(x−$innerRight)≥0인 해는?',
              correct: '$left≤x≤$innerLeft 또는 $innerRight≤x≤$right',
              distractors: [
                '$left≤x≤$right',
                '$innerLeft≤x≤$innerRight',
                'x≤$left 또는 x≥$right',
              ],
              explanation:
                  '첫 부등식의 해는 ${left}≤x≤${right}야.\n'
                  '둘째는 x≤${innerLeft} 또는 x≥${innerRight}야.\n'
                  '공통 부분을 남기면 ${left}≤x≤${innerLeft} 또는 '
                  '${innerRight}≤x≤${right}야.',
              rng: rng,
            );
          }
        default: // 4 행렬을 이용한 연립 (2×2 해)
          {
            // x+y=s, x-y=d → x=(s+d)/2, y=(s-d)/2 (정수 해)
            final x = 1 + rng.nextInt(5);
            final y = rng.nextInt(4) + (rng.nextBool() ? 0 : 1);
            final s = x + y;
            final d = x - y;
            final opts = <String>['$x', '${x + 1}', '${x - 1}', '$y'];
            final unique = opts.toSet().toList();
            while (unique.length < 4) {
              unique.add('${x + unique.length + 1}');
            }
            unique.shuffle(rng);
            final idx = unique.indexOf('$x') + 1;
            return MathProblem(
              question:
                  '연립방정식\n'
                  'x + y = $s\n'
                  'x − y = $d\n'
                  '를 행렬 AX=B 로 풀 때 x의 값은?\n'
                  '1. ${unique[0]}\n2. ${unique[1]}\n3. ${unique[2]}\n4. ${unique[3]}',
              answer: '$idx',
              explanation: DualPaneText.encode(
                'A =\n'
                    '( 1  1 )\n'
                    '( 1  −1 )\n'
                    'X =\n'
                    '( x )\n'
                    '( y )\n'
                    'B =\n'
                    '( $s )\n'
                    '( $d )\n\n'
                    'X = A⁻¹B',
                '가감법: 두 식을 더하면 2x=${s + d} → x=$x\n'
                    '빼면 2y=${s - d} → y=$y\n\n'
                    '행렬: det A = −1−1 = −2 ≠ 0\n'
                    '역행렬 존재 → 유일해.\n'
                    '검산: $x+$y=$s, $x−$y=$d.',
              ),
              horizontalLayout: true,
              multipleChoiceGridLayout: true,
            );
          }
      }
    });
    return _polishHighEquationProblems(_uniqueByStem(raw, count), levelId);
  }

  /// 고등 방정식·부등식 생성문장의 말투와 임시 플레이스홀더를 마지막에 정리해.
  /// 다른 고등 단원 생성기에는 적용하지 않아 기존 콘텐츠의 말투를 건드리지 않아.
  List<MathProblem> _polishHighEquationProblems(
    List<MathProblem> problems,
    String levelId,
  ) {
    if (!levelId.startsWith('H-EQ-')) return problems;
    return problems.map(_polishHighEquationProblem).toList();
  }

  /// 객관식 정답 번호가 3연속·한쪽으로 몰리지 않게 보기 자리만 바꾼다.
  /// H-EQ-05 전용: 객관식 정답 번호를 고르게 맞추되 주기 패턴·3연속을 피한다.
  List<MathProblem> _balanceHighEqMcAnswers(
    List<MathProblem> pool,
    Random rng,
  ) {
    final out = [...pool];
    final mcIdx = <int>[];
    final parsed = <int, List<String>>{};
    final current = <int>[];
    for (var i = 0; i < pool.length; i++) {
      final p = pool[i];
      if (p.isOxQuiz) continue;
      final a = int.tryParse(p.answer);
      if (a == null || a < 1 || a > 4) continue;
      final cut = p.question.indexOf('\n1.');
      if (cut < 0) continue;
      final rest = p.question.substring(cut + 1);
      final rawLines = rest.split('\n');
      if (rawLines.length < 4) continue;
      final opts = <String>[];
      var ok = true;
      for (var j = 0; j < 4; j++) {
        final line = rawLines[j].trimRight();
        final prefix = '${j + 1}.';
        if (!line.startsWith(prefix)) {
          ok = false;
          break;
        }
        var body = line.substring(prefix.length);
        if (body.startsWith(' ')) body = body.substring(1);
        opts.add(body);
      }
      if (!ok || opts.length != 4) continue;
      mcIdx.add(i);
      parsed[i] = opts;
      current.add(a);
    }
    if (mcIdx.length < 4) return out;

    final targets = _buildNonPeriodicAnswerSlots(mcIdx.length, rng);
    for (var n = 0; n < mcIdx.length; n++) {
      final i = mcIdx[n];
      final p = pool[i];
      final cur = current[n] - 1;
      final target = targets[n] - 1;
      if (cur == target) continue;
      final opts = [...parsed[i]!];
      final tmp = opts[cur];
      opts[cur] = opts[target];
      opts[target] = tmp;
      final cut = p.question.indexOf('\n1.');
      final q = StringBuffer(p.question.substring(0, cut));
      for (var j = 0; j < 4; j++) {
        q.write('\n${j + 1}. ${opts[j]}');
      }
      out[i] = MathProblem(
        question: q.toString(),
        answer: '${target + 1}',
        explanation: p.explanation,
        hint: p.hint,
        intermediateSteps: p.intermediateSteps,
        symbols: p.symbols,
        horizontalLayout: p.horizontalLayout,
        answerPrefix: p.answerPrefix,
        functionExtras: p.functionExtras,
        geometryExtras: p.geometryExtras,
        animalCounter: p.animalCounter,
        fractionShading: p.fractionShading,
        isOxQuiz: p.isOxQuiz,
        blackboardPages: p.blackboardPages,
        multipleChoiceGridLayout: p.multipleChoiceGridLayout,
        practiceTypeId: p.practiceTypeId,
      );
    }
    return out;
  }

  /// 번호 개수 차 ≤1, 3연속 금지, 2연속은 최대 2곳, 주기4 패턴 금지.
  List<int> _buildNonPeriodicAnswerSlots(int n, Random rng) {
    final base = n ~/ 4;
    final rem = n % 4;
    final bag = <int>[];
    for (var k = 1; k <= 4; k++) {
      final c = base + (k <= rem ? 1 : 0);
      for (var i = 0; i < c; i++) {
        bag.add(k);
      }
    }
    for (var attempt = 0; attempt < 400; attempt++) {
      final slots = [...bag]..shuffle(rng);
      if (_answerSlotsOk(slots)) return slots;
    }
    // 최후: 탐욕 배치
    return _greedyAnswerSlots(n, rng);
  }

  bool _answerSlotsOk(List<int> slots) {
    if (slots.isEmpty) return true;
    // 개수 차 ≤1
    final counts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
    for (final a in slots) {
      counts[a] = counts[a]! + 1;
    }
    final vals = counts.values.toList();
    vals.sort();
    if (vals.last - vals.first > 1) return false;

    // 3연속 금지, 2연속 구간 ≤2
    var pairRuns = 0;
    for (var i = 0; i < slots.length;) {
      var j = i + 1;
      while (j < slots.length && slots[j] == slots[i]) {
        j++;
      }
      final run = j - i;
      if (run >= 3) return false;
      if (run == 2) pairRuns++;
      i = j;
    }
    if (pairRuns > 2) return false;

    // 주기 4 패턴 금지 (1,2,3,4 반복 및 임의 시작 회전)
    if (slots.length >= 8) {
      var periodic = true;
      for (var i = 4; i < slots.length; i++) {
        if (slots[i] != slots[i % 4]) {
          periodic = false;
          break;
        }
      }
      if (periodic) return false;
    }
    return true;
  }

  List<int> _greedyAnswerSlots(int n, Random rng) {
    final need = <int, int>{};
    final base = n ~/ 4;
    final rem = n % 4;
    for (var k = 1; k <= 4; k++) {
      need[k] = base + (k <= rem ? 1 : 0);
    }
    final out = <int>[];
    var pairRuns = 0;
    for (var i = 0; i < n; i++) {
      final candidates = <int>[1, 2, 3, 4]..shuffle(rng);
      candidates.sort((a, b) {
        final ca = need[a]!;
        final cb = need[b]!;
        if (ca != cb) return cb.compareTo(ca); // 남은 개수 많은 쪽
        return 0;
      });
      int? pick;
      for (final k in candidates) {
        if (need[k]! <= 0) continue;
        // 3연속 금지
        if (i >= 2 && out[i - 1] == k && out[i - 2] == k) continue;
        // 2연속이면 pairRuns 한도
        final makingPair = i >= 1 && out[i - 1] == k;
        if (makingPair && pairRuns >= 2) continue;
        pick = k;
        break;
      }
      pick ??= candidates.firstWhere((k) => need[k]! > 0, orElse: () => 1);
      if (i >= 1 && out[i - 1] == pick) pairRuns++;
      need[pick] = need[pick]! - 1;
      out.add(pick);
    }
    return out;
  }

  MathProblem _polishHighEquationProblem(MathProblem problem) {
    final explanation = problem.explanation
        .replaceAll('입니다.', '이야.')
        .replaceAll('합니다.', '해.')
        .replaceAll('됩니다.', '돼.')
        .replaceAll('나옵니다.', '나와.')
        .replaceAll('쉽습니다.', '쉬워.')
        .replaceAll('있습니다.', '있어.')
        .replaceAll('않습니다.', '않아.')
        .replaceAll('풀이합니다.', '풀어.')
        .replaceAll('s ? ', 's와 ')
        .replaceAll('교집합 for 그리고', '그리고면 교집합')
        .replaceAll('isAnd ? 겹침 : 합.', '그리고면 겹치고, 또는면 합쳐.')
        .replaceAll('and=between, or=outside.', '그리고는 공통 부분, 또는는 합친 부분이야.')
        .replaceAll('복잡하다.', '복잡해.')
        .replaceAll('강제로 만든다.', '강제로 만들어.')
        .replaceAll('방법이다.', '방법이야.');
    if (explanation == problem.explanation) return problem;
    return MathProblem(
      question: problem.question,
      answer: problem.answer,
      explanation: explanation,
      hint: problem.hint,
      intermediateSteps: problem.intermediateSteps,
      symbols: problem.symbols,
      horizontalLayout: problem.horizontalLayout,
      answerPrefix: problem.answerPrefix,
      functionExtras: problem.functionExtras,
      geometryExtras: problem.geometryExtras,
      animalCounter: problem.animalCounter,
      fractionShading: problem.fractionShading,
      isOxQuiz: problem.isOxQuiz,
      blackboardPages: problem.blackboardPages,
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
      practiceTypeId: problem.practiceTypeId,
    );
  }

  // 간단 다항식 문자열 포맷 (고차부터, 계수 1/-1 생략, + - 정리)
  MathProblem _highEquationChoice({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String explanation,
    required Random rng,
  }) {
    final options = <String>[correct, ...distractors];
    if (options.toSet().length != 4) {
      throw StateError('고등 방정식 객관식 보기가 중복됐어: $stem');
    }
    options.shuffle(rng);
    final answer = options.indexOf(correct) + 1;
    return MathProblem(
      question:
          '$stem\n${options.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}',
      answer: '$answer',
      explanation: '정답: $correct\n$explanation',
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
    );
  }

  String _linearFactor(int root) {
    if (root == 0) return 'x';
    return root > 0 ? 'x − $root' : 'x + ${-root}';
  }

  String _polyStr(List<int> c) {
    if (c.isEmpty) return '0';
    final buf = StringBuffer();
    final d = c.length - 1;
    bool first = true;
    for (int i = 0; i < c.length; i++) {
      final coef = c[i];
      if (coef == 0 && d - i != 0) continue; // omit 0xᵏ except const if needed
      final power = d - i;
      if (!first) {
        buf.write(coef >= 0 ? ' + ' : ' - ');
      } else if (coef < 0) {
        buf.write('-');
      }
      final absC = coef.abs();
      if (power == 0) {
        buf.write(absC == 0 && first ? '0' : absC);
      } else if (power == 1) {
        if (absC == 1)
          buf.write('x');
        else
          buf.write('${absC}x');
      } else if (power == 2) {
        if (absC == 1)
          buf.write('x²');
        else
          buf.write('${absC}x²');
      } else if (power == 3) {
        if (absC == 1)
          buf.write('x³');
        else
          buf.write('${absC}x³');
      } else {
        if (absC == 1)
          buf.write('x${mmSup(power)}');
        else
          buf.write('${absC}x${mmSup(power)}');
      }
      first = false;
    }
    var s = buf.toString().replaceAll(' + -', ' - ').replaceAll(' - -', ' + ');
    if (s.isEmpty) s = '0';
    return s;
  }

  // 고1 부등식 세분화 generator (H-EQ-05~15)
  // 05: 이차부등식
  // 06: abs(1) 단일
  // 07: abs(2) 두 개 (기본 |x-p|+|x-q| ? k , 그래프+교점)
  // 08: abs(2) 두 개 심화 (JSON, 음수/계수 일반)
  // 09: abs(3) 두 개 + 일차
  // 10: abs(4) 세 개
  // 11~13: frac (1)(2)(3)
  // 14: 연립, 15: 활용
  // rich expl + graph/교점 for abs, MC shuffle.
  // H-EQ-08: JSON for advanced two-abs varieties.
  List<MathProblem> _generateHighInequality(
    String levelId,
    int count, {
    String? typeId,
  }) {
    final suffix = levelId.substring('H-EQ-'.length);
    final n = int.tryParse(suffix) ?? 5;
    final baseSeed = levelId.hashCode;
    final problems = <MathProblem>[];
    for (int i = 0; i < count * 8; i++) {
      final rng = Random(baseSeed + i * 31);
      String question, answer, explanation;

      // 공통 포맷터: (x-3) 또는 (x+2) 형태로 보기 좋게 (계수1 생략 규칙 기억)
      String fmtTerm(int c) =>
          (c == 0) ? 'x' : (c > 0 ? 'x - $c' : 'x + ${-c}');

      // 절댓값 포맷 (h 음수 시 |x - (-1)| 방지, Lv6 이전 수정 재사용 + 7~9에서 사용)
      String formatAbsExpr(int h) {
        if (h == 0) return '|x|';
        if (h > 0) return '|x - $h|';
        return '|x - ($h)|'; // 예: |x - (-1)|
      }

      // 일차함수 포맷 (mx+c, 계수±1 생략, 상수항 0 생략)
      String fmtLinear(int m, int c) {
        if (m == 0) return '$c';
        final mx = (m == 1) ? 'x' : (m == -1 ? '-x' : '${m}x');
        if (c == 0) return mx;
        final sgn = c > 0 ? ' + ' : ' - ';
        return '$mx$sgn${c.abs()}';
      }

      // MC 옵션 sanitze (embedded 1.2.3.4. 스타일)
      // 객관식 보기의 경우 절대로 같은 보기가 생기지 않도록 만들때, 메모리에 주의사항으로 기억해두자.
      // correct는 반드시 포함, 모든 4개 distinct 보장. 부족하면 fallback.
      // 오류 가능성 (동일 정답 선지 중복) 높으면 JSON bank 고려 (현재는 parametric + 이 sanitize로 방어).
      List<String> _sanitizeMcOptions(List<String> candidates, String correct) {
        final seen = <String>{correct};
        final res = <String>[correct];
        for (final o in candidates) {
          if (o != correct && !seen.contains(o)) {
            seen.add(o);
            res.add(o);
            if (res.length == 4) break;
          }
        }
        final fallbacks = ['x < 0', 'x > 0', 'x = 0', 'x ≠ 0', '0 < x < 1'];
        for (final f in fallbacks) {
          if (res.length >= 4) break;
          if (!seen.contains(f)) {
            seen.add(f);
            res.add(f);
          }
        }
        return res.take(4).toList();
      }

      if (n == 5) {
        // 이차 부등식 — 유형 다양화
        // 0: a>0 사이/바깥 (<>)
        // 1: a>0 등호 포함 (≤≥)
        // 2: a<0 (부호 반전)
        // 3: 중근 (완전제곱)
        // 4: D<0 (실근 없음)
        // 5: 해가 주어졌을 때 부등식 고르기
        // typeId(쉼표 구분)로 고른 유형만 출제. 없으면 0~5 전체.
        const eq05TypeIds = <String>[
          'between_out',
          'with_equals',
          'leading_neg',
          'double_root',
          'no_real_root',
          'from_solution',
        ];
        var selectedKinds = <int>[];
        if (typeId != null && typeId.trim().isNotEmpty) {
          final wanted = {
            for (final part in typeId.split(','))
              if (part.trim().isNotEmpty) part.trim(),
          };
          for (var k = 0; k < eq05TypeIds.length; k++) {
            if (wanted.contains(eq05TypeIds[k])) selectedKinds.add(k);
          }
        }
        if (selectedKinds.isEmpty) {
          selectedKinds = [0, 1, 2, 3, 4, 5];
        }
        final kind = selectedKinds[i % selectedKinds.length];
        final practiceType = eq05TypeIds[kind];
        late String question;
        late String answer;
        late String explanation;
        FunctionProblemExtras? extras;

        String fmtQuad(int a, int b, int c) {
          final sb = StringBuffer();
          if (a == 1) {
            sb.write('x²');
          } else if (a == -1) {
            sb.write('-x²');
          } else {
            sb.write('${a}x²');
          }
          if (b != 0) {
            if (b > 0) {
              sb.write(b == 1 ? ' + x' : ' + ${b}x');
            } else {
              sb.write(b == -1 ? ' - x' : ' - ${-b}x');
            }
          }
          if (c != 0) {
            sb.write(c > 0 ? ' + $c' : ' - ${-c}');
          }
          return sb.toString();
        }

        List<String> sanitize(List<String> opts, String correct) =>
            _sanitizeMcOptions(opts, correct);

        if (kind == 0 || kind == 1) {
          final root1 = 1 + rng.nextInt(4);
          final root2 = root1 + 1 + rng.nextInt(3);
          final sum = root1 + root2;
          final prod = root1 * root2;
          final withEq = kind == 1;
          final wantOutside = rng.nextBool();
          final sign = withEq
              ? (wantOutside ? '≥' : '≤')
              : (wantOutside ? '>' : '<');
          final outside = withEq
              ? 'x ≤ $root1 또는 x ≥ $root2'
              : 'x < $root1 또는 x > $root2';
          final inside = withEq ? '$root1 ≤ x ≤ $root2' : '$root1 < x < $root2';
          final correctOpt = wantOutside ? outside : inside;
          var opts = <String>[
            outside,
            inside,
            withEq ? 'x ≤ $root1' : 'x < $root1',
            withEq ? 'x ≥ $root2' : 'x > $root2',
          ];
          opts = sanitize(opts, correctOpt);
          final slot = i % 4;
          final correctAt = opts.indexOf(correctOpt);
          if (correctAt >= 0 && correctAt != slot) {
            final tmp = opts[slot];
            opts[slot] = opts[correctAt];
            opts[correctAt] = tmp;
          }
          final idx = slot + 1;
          final expr = fmtQuad(1, -sum, prod);
          question =
              '$expr $sign 0 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
          answer = '$idx';
          explanation = DualPaneText.encode(
            '근 $root1, $root2\n'
                '(x−$root1)(x−$root2) $sign 0\n'
                'a>0 (∪)',
            '부호표: 바깥 +, 사이 −.\n'
                '부등호 $sign → 해: $correctOpt\n'
                '${withEq ? '등호 포함 → 끝점 ●\n' : ''}'
                '검산: 대표점 대입.',
          );
          extras = FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticGraphChoice,
            parabolas: [
              ParabolaDescriptor(
                index: 0,
                aNumerator: 1,
                aDenominator: 1,
                b: -sum,
                c: prod,
                showVertex: true,
              ),
            ],
            latticePoints: [GridPoint(root1, 0), GridPoint(root2, 0)],
            showLatticeDots: true,
            showPointCoordinates: true,
          );
        } else if (kind == 2) {
          // a<0: 부호 반대
          final root1 = 1 + rng.nextInt(3);
          final root2 = root1 + 2 + rng.nextInt(2);
          final sum = root1 + root2;
          final prod = root1 * root2;
          // -(x² - sum x + prod) = -x² + sum x - prod
          final wantOutside = rng.nextBool(); // for a<0, outside is negative
          // (−x²+…)>0 → 사이(양으로 뒤집힘), <0 → 바깥
          final sign = wantOutside ? '<' : '>';
          final outside = 'x < $root1 또는 x > $root2';
          final inside = '$root1 < x < $root2';
          // a<0: >0 is inside, <0 is outside
          final correctOpt = sign == '>' ? inside : outside;
          var opts = <String>[outside, inside, 'x < $root1', 'x > $root2'];
          opts = sanitize(opts, correctOpt);
          final slot = i % 4;
          final correctAt = opts.indexOf(correctOpt);
          if (correctAt >= 0 && correctAt != slot) {
            final tmp = opts[slot];
            opts[slot] = opts[correctAt];
            opts[correctAt] = tmp;
          }
          final idx = slot + 1;
          final expr = fmtQuad(-1, sum, -prod);
          question =
              '$expr $sign 0 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
          answer = '$idx';
          explanation = DualPaneText.encode(
            'a<0 (∩)\n근 $root1, $root2',
            '최고차항이 음수라 위·아래가 반대야.\n'
                '바깥 −, 사이 +.\n'
                '$sign 0 → 해: $correctOpt',
          );
          extras = FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticGraphChoice,
            parabolas: [
              ParabolaDescriptor(
                index: 0,
                aNumerator: -1,
                aDenominator: 1,
                b: sum,
                c: -prod,
                showVertex: true,
              ),
            ],
            latticePoints: [GridPoint(root1, 0), GridPoint(root2, 0)],
            showLatticeDots: true,
            showPointCoordinates: true,
          );
        } else if (kind == 3) {
          // 중근
          final r = 1 + rng.nextInt(5);
          final mode = rng.nextInt(
            4,
          ); // 0 ≥ all, 1 > except, 2 ≤ {r}, 3 < empty
          late String sign;
          late String correctOpt;
          late String why;
          switch (mode) {
            case 0:
              sign = '≥';
              correctOpt = '모든 실수';
              why = '완전제곱은 항상 0 이상. 등호는 x=$r.';
              break;
            case 1:
              sign = '>';
              correctOpt = 'x ≠ $r (모든 실수 중 $r만 제외)';
              why = '완전제곱 > 0 은 중근만 빠짐.';
              break;
            case 2:
              sign = '≤';
              correctOpt = 'x = $r';
              why = '완전제곱 ≤ 0 은 0일 때만 → x=$r.';
              break;
            default:
              sign = '<';
              correctOpt = '해 없음';
              why = '완전제곱은 음수가 될 수 없어.';
          }
          var opts = <String>[
            correctOpt,
            '모든 실수',
            'x = $r',
            '해 없음',
            'x ≠ $r (모든 실수 중 $r만 제외)',
            'x < $r',
          ];
          opts = sanitize(opts, correctOpt);
          final slot = i % 4;
          final correctAt = opts.indexOf(correctOpt);
          if (correctAt >= 0 && correctAt != slot) {
            final tmp = opts[slot];
            opts[slot] = opts[correctAt];
            opts[correctAt] = tmp;
          }
          final idx = slot + 1;
          final expr = '(x − $r)²';
          question =
              '$expr $sign 0 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
          answer = '$idx';
          explanation = DualPaneText.encode(
            '중근 x=$r\nD=0',
            why + '\n해: $correctOpt',
          );
        } else if (kind == 4) {
          // D<0: x² + 1 > 0 등
          final k = 1 + rng.nextInt(4); // x² + k
          final mode = rng.nextInt(4);
          late String sign;
          late String correctOpt;
          late String why;
          // x²+k always >0 for k>0
          switch (mode) {
            case 0:
              sign = '>';
              correctOpt = '모든 실수';
              why = 'D<0 이고 a>0 이라 그래프가 항상 x축 위.';
              break;
            case 1:
              sign = '≥';
              correctOpt = '모든 실수';
              why = '항상 양수이므로 ≥0 도 모든 실수.';
              break;
            case 2:
              sign = '<';
              correctOpt = '해 없음';
              why = '항상 양수라서 <0 은 불가능.';
              break;
            default:
              sign = '≤';
              correctOpt = '해 없음';
              why = '항상 양수라서 ≤0 은 불가능.';
          }
          var opts = <String>[correctOpt, '모든 실수', '해 없음', 'x = 0', 'x > 0'];
          opts = sanitize(opts, correctOpt);
          final slot = i % 4;
          final correctAt = opts.indexOf(correctOpt);
          if (correctAt >= 0 && correctAt != slot) {
            final tmp = opts[slot];
            opts[slot] = opts[correctAt];
            opts[correctAt] = tmp;
          }
          final idx = slot + 1;
          question =
              'x² + $k $sign 0 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
          answer = '$idx';
          explanation = DualPaneText.encode(
            'D=−${4 * k} < 0\na>0',
            why + '\n해: $correctOpt',
          );
        } else {
          // 역구성: 해가 주어짐 → 부등식 고르기
          final root1 = 1 + rng.nextInt(3);
          final root2 = root1 + 2 + rng.nextInt(2);
          final sum = root1 + root2;
          final prod = root1 * root2;
          final wantInside = rng.nextBool();
          final sol = wantInside
              ? '$root1 < x < $root2'
              : 'x < $root1 또는 x > $root2';
          final correctExpr = wantInside
              ? 'x² − ${sum}x + $prod < 0'
              : 'x² − ${sum}x + $prod > 0';
          final wrong1 = wantInside
              ? 'x² − ${sum}x + $prod > 0'
              : 'x² − ${sum}x + $prod < 0';
          final wrong2 = 'x² − ${sum}x + $prod ≤ 0';
          final wrong3 = '−x² + ${sum}x − $prod > 0';
          var opts = <String>[correctExpr, wrong1, wrong2, wrong3];
          opts = sanitize(opts, correctExpr);
          final slot = i % 4;
          final correctAt = opts.indexOf(correctExpr);
          if (correctAt >= 0 && correctAt != slot) {
            final tmp = opts[slot];
            opts[slot] = opts[correctAt];
            opts[correctAt] = tmp;
          }
          final idx = slot + 1;
          question =
              '해가 $sol 인 이차부등식은?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
          answer = '$idx';
          explanation = DualPaneText.encode(
            '해 → 부호표 역추적\n근 $root1, $root2',
            'a>0 이면 사이는 −, 바깥은 +.\n'
                '해 $sol 에 맞추면 $correctExpr.\n'
                '최고차항 부호가 바뀌면 해가 뒤집혀.',
          );
          extras = FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticGraphChoice,
            parabolas: [
              ParabolaDescriptor(
                index: 0,
                aNumerator: 1,
                aDenominator: 1,
                b: -sum,
                c: prod,
                showVertex: true,
              ),
            ],
            latticePoints: [GridPoint(root1, 0), GridPoint(root2, 0)],
            showLatticeDots: true,
            showPointCoordinates: true,
          );
        }

        problems.add(
          MathProblem(
            question: question,
            answer: answer,
            explanation: explanation,
            horizontalLayout: true,
            multipleChoiceGridLayout: true,
            functionExtras: extras,
            practiceTypeId: practiceType,
          ),
        );
        continue;
      } else if (n == 6) {
        // 절댓값 부등식 (1) 단일 (h 이동 + inside/out, format fix)
        int h;
        do {
          h = rng.nextInt(5) - 2; // 중심 이동, 0 피함 (x-0 방지)
        } while (h == 0);
        final a = 2 + rng.nextInt(3);
        final isLess = rng.nextBool(); // |x-h| < a (내부) or > a (외부)
        final sign = isLess ? '<' : '>';
        final between = h == 0 ? '-$a < x < $a' : '${h - a} < x < ${h + a}';
        final outside = h == 0
            ? 'x < -$a 또는 x > $a'
            : 'x < ${h - a} 또는 x > ${h + a}';
        final wrong1 = h == 0
            ? '-${a + 1} < x < ${a + 1}'
            : '${h - (a + 1)} < x < ${h + (a + 1)}';
        final wrong2 = h == 0
            ? 'x < -${a + 2} 또는 x > ${a + 2}'
            : 'x < ${h - (a + 2)} 또는 x > ${h + (a + 2)}';
        var opts = <String>[between, outside, wrong1, wrong2];
        final correctOpt = isLess ? between : outside;
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;

        final absExpr = formatAbsExpr(h);
        final expr = '$absExpr $sign $a';
        question =
            '$expr 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        final niceAbs = formatAbsExpr(h);
        explanation = DualPaneText.encode(
          '$niceAbs $sign $a\n'
              '중심 h=$h\n'
              '반경 a=$a',
          '절댓값 = 거리.\n'
              '|x−h|<a ⇔ h−a < x < h+a\n'
              '|x−h|>a ⇔ 바깥 두 반직선\n\n'
              '해: $correctOpt\n'
              '검산: x=h 에서 0, x=h±a 경계.',
        );
      } else if (n == 7) {
        // 절댓값 부등식 (2) 두 개 - 그래프 + 교점 (Lv7, 사용자 요청)
        // |x-p| + |x-q| ? k   (p<q, k>d => 2교점, 평평구간 활용)
        // 0 피함: x-0 같은 구조 방지
        int p;
        do {
          p = rng.nextInt(5) - 2;
        } while (p == 0);
        int q;
        do {
          q = p + 2 + rng.nextInt(4);
        } while (q == 0 || (p + q) == 0); // 0 피함 (x-0, 0-2x 등 방지)
        final d = q - p;
        final e = 1 + rng.nextInt(3);
        final k = d + 2 * e; // xL = p-e, xR = q+e 보장
        final xL = p - e;
        final xR = q + e;
        final isLess = rng.nextBool();
        final sign = isLess ? '<' : '>';
        final inside = '$xL < x < $xR';
        final outside = 'x < $xL 또는 x > $xR';
        var opts = <String>[
          inside,
          outside,
          '$xL < x < ${xR + 1}',
          'x < ${xL - 1} 또는 x > $xR',
        ];
        final correctOpt = isLess ? inside : outside;
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        final abs1 = formatAbsExpr(p);
        final abs2 = formatAbsExpr(q);
        question =
            '$abs1 + $abs2 $sign $k 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        explanation = DualPaneText.encode(
          's=$abs1+$abs2\n'
              'p=$p < q=$q\n'
              'd=$d, k=$k\n'
              '교점 $xL, $xR',
          '그래프 3조각: 기울기 −2 / 0 / +2.\n'
              'y=$k 와 교점 → 해 구간.\n\n'
              '왼쪽: ${p + q}−2x=$k → x=$xL\n'
              '오른쪽: 2x−${p + q}=$k → x=$xR\n'
              '평평 s=$d ${isLess ? "<" : ">"} $k → ${isLess ? "포함" : "제외"}\n\n'
              '해: $correctOpt\n'
              '검산: 구간 대표점에서 s $sign $k.',
        );
      } else if (n == 8) {
        // 절댓값 부등식 (두 개 심화) 가중 합 a|x-p|+|x-q|
        int p = 1, q = 4, aW = 2, kk = 9, xxL = -1, xxR = 5;
        var good = false;
        for (var att = 0; att < 14; att++) {
          aW = 2 + rng.nextInt(3); // 2,3,4
          do {
            p = rng.nextInt(7) - 2;
          } while (p == 0);
          do {
            q = p + 2 + rng.nextInt(5);
          } while (q == 0);
          final e = 1 + rng.nextInt(3);
          xxL = p - e;
          kk = aW * e + (q - p + e);
          final num = kk + aW * p + q;
          if (num % (aW + 1) != 0) continue;
          xxR = num ~/ (aW + 1);
          if (xxR <= q) continue;
          if (kk <= (q - p)) continue;
          good = true;
          break;
        }
        if (!good) {
          p = 1;
          q = 4;
          aW = 2;
          kk = 9;
          xxL = -1;
          xxR = 5;
        }
        final isLess = rng.nextBool();
        final sign = isLess ? '≤' : '≥';
        final inside = '$xxL ≤ x ≤ $xxR';
        final outside = 'x ≤ $xxL 또는 x ≥ $xxR';
        final correctOpt = isLess ? inside : outside;
        var opts = <String>[
          inside,
          outside,
          '$xxL < x < ${xxR + 1}',
          'x < ${xxL - 1} 또는 x > $xxR',
        ];
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        final abs1 = formatAbsExpr(p);
        final abs2 = formatAbsExpr(q);
        question =
            '$aW$abs1 + $abs2 $sign $kk 의 해는?\n'
            '1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        explanation = DualPaneText.encode(
          '$aW$abs1+$abs2 $sign $kk\n'
              '가중 기울기\n'
              '교점 $xxL, $xxR',
          '기본 두 절댓값과 같지만 한쪽 팔이 더 가파릅니다.\n'
              'x≤$p : 기울기 −${aW + 1}\n'
              '$p≤x≤$q : 기울기 ${aW - 1}\n'
              'x≥$q : 기울기 ${aW + 1}\n\n'
              '왼쪽 팔에서 y=$kk → x=$xxL\n'
              '오른쪽 팔에서 y=$kk → x=$xxR\n'
              '해: $correctOpt\n'
              '검산: x=$p 에서 s=${q - p} ${isLess ? "≤" : "?"} $kk.',
        );
      } else if (n == 9) {
        // 절댓값 부등식 (3) 두 개 + 일차함수 - 그래프 교점 (Lv9, was 8)
        // 계산 기반: 3조각 그래프 vs 직선, 유효 교점 필터 + 구간 테스트로 정확한 correctOpt 생성 (shift 방식의 수학 오류 수정)
        int p = 1, q = 4, m = 1, t = 0;
        String sgn = '<';
        List<double> crosses = [3.0, 5.0];
        String correctOpt = '3 < x < 5';
        int attempts = 0;
        bool foundGood = false;
        while (attempts < 10 && !foundGood) {
          attempts++;
          do {
            p = rng.nextInt(5) - 1;
          } while (p == 0); // 0 피함
          do {
            q = p + 3 + rng.nextInt(3);
          } while (q == 0);
          m = rng.nextInt(3) - 1;
          if (m == 0) m = 1; // const는 Lv7에서 다룸
          t = rng.nextInt(7) - 2;
          sgn = rng.nextBool() ? '<' : '>';
          // 3 pieces crosses
          final cands = <double>[];
          // left: (p+q -2x) = m x + t  => x = (p+q-t)/(m+2)
          final denL = m + 2;
          if (denL != 0) {
            final xL = (p + q - t) / denL;
            if (xL <= p + 0.01 && (xL - xL.round()).abs() < 0.02)
              cands.add(xL.roundToDouble());
          }
          // mid:  (q-p) = m x + t   => x = (q-p - t)/m
          if (m != 0) {
            final xM = (q - p - t) / m.toDouble();
            if (xM >= p - 0.01 &&
                xM <= q + 0.01 &&
                (xM - xM.round()).abs() < 0.02)
              cands.add(xM.roundToDouble());
          }
          // right: (2x -p-q) = m x + t => x = (p + q + t)/(2 - m)
          final denR = 2 - m;
          if (denR != 0) {
            final xR = (p + q + t) / denR;
            if (xR >= q - 0.01 && (xR - xR.round()).abs() < 0.02)
              cands.add(xR.roundToDouble());
          }
          // unique sort
          cands.sort();
          crosses = [];
          for (final c in cands) {
            if (crosses.isEmpty || (c - crosses.last).abs() > 0.1)
              crosses.add(c);
          }
          if (crosses.isEmpty) continue;
          // test intervals defined by crosses
          final tests = <double>[];
          tests.add(crosses.first - 2.5);
          for (int j = 0; j < crosses.length; j++) {
            if (j > 0) tests.add((crosses[j - 1] + crosses[j]) / 2);
            tests.add(crosses[j] + 0.7);
          }
          tests.add(crosses.last + 2.5);
          // also ensure some tests inside pieces
          tests.add(p - 1.0);
          tests.add((p + q) / 2);
          tests.add(q + 1.0);
          bool sat(double x) {
            final sx = (x <= p)
                ? (p + q - 2 * x)
                : (x <= q ? (q - p).toDouble() : (2 * x - p - q));
            final lx = m * x + t;
            return sgn == '<' ? sx < lx - 1e-9 : sx > lx + 1e-9;
          }

          // collect satisfying "rays or betweens"
          final goodIntervals = <String>[];
          // simple: check far left, far right, and betweens
          if (sat(crosses.first - 2)) {
            goodIntervals.add('x < ${crosses.first.round()}');
          }
          for (int j = 0; j < crosses.length - 1; j++) {
            final mid = ((crosses[j] + crosses[j + 1]) / 2).round();
            if (sat(mid.toDouble())) {
              goodIntervals.add(
                '${crosses[j].round()} < x < ${crosses[j + 1].round()}',
              );
            }
          }
          if (sat(crosses.last + 2)) {
            goodIntervals.add('x > ${crosses.last.round()}');
          }
          if (goodIntervals.isEmpty) {
            // check if whole or none by mid test
            if (sat((p + q) / 2)) {
              correctOpt = '모든 x (또는 해 매우 넓음)';
            } else {
              correctOpt = '해 없음';
            }
          } else {
            // merge consecutive if possible (for now join with 또는, common for these)
            correctOpt = goodIntervals.join(' 또는 ');
          }
        }
        if (correctOpt.isEmpty || crosses.isEmpty) {
          // safe fallback
          p = 1;
          q = 4;
          m = 1;
          t = 0;
          sgn = '<';
          correctOpt = '3 < x < 5';
          crosses = [3.0, 5.0];
        }
        var opts = <String>[correctOpt];
        // pedagogic distractors
        opts.add('${p} < x < ${q}'); // only flat
        final lo = crosses.first.round(), hi = crosses.last.round();
        opts.add('x < ${lo - 1} 또는 x > ${hi + 1}');
        opts.add('${lo} < x < ${hi + 2}');
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        final abs1 = formatAbsExpr(p);
        final abs2 = formatAbsExpr(q);
        final linR = fmtLinear(m, t);
        question =
            '$abs1 + $abs2 $sgn $linR 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        final cList = crosses.map((c) => c.round()).join(', ');
        explanation =
            '【기본 원리】 두 절댓값 + 일차함수 부등식은 그래프를 그리고 두 함수의 교점을 찾아 풀어. (케이스 3개로 나누어 각각 일차방정식을 푸는 것과 같은 결과지만, 그래프가 더 직관적이야.)\n\n'
            '그래프: s(x) = $abs1 + $abs2  (중심 $p < $q)\n'
            '  x ≤ $p : 기울기 -2 , s = ${p + q} - 2x\n'
            '  $p < x < $q : 기울기 0 (평평, s = ${q - p})\n'
            '  x ≥ $q : 기울기 +2 , s = 2x - ${p + q}\n'
            'y = $linR (기울기 $m)\n\n'
            '왜 그래프+교점? s(x)와 직선의 교점을 구간별로 풀면 (최대 3개 일차방정식), 유효한 교점만 남겨 구간을 나누고 각 소구간에서 s와 직선의 대소를 비교하면 해가 바로 나와. 케이스 부등식보다 시각적으로 이해하기 쉬워.\n\n'
            '과정 (이 문제):\n'
            '1. 중심 $p,$q , rhs = $linR\n'
            '2. 왼쪽/가운데/오른쪽 각 조각에서 s(x) = $linR 를 풀어 후보 교점 계산 → 유효한 것만: $cList\n'
            '3. 교점들로 실수축을 나눔. 각 소구간 대표점에서 s와 $linR의 대소를 테스트하여 만족 구간을 모아.\n'
            '4. union 하여 해 작성.\n\n'
            '해: $correctOpt\n\n'
            '의미: 두 중심까지 거리 합과 일차함수 값의 대소 관계를 만족하는 x 범위.\n\n'
            '검증: 해 구간 안의 점 1~2개와 밖의 점 1~2개 대입하여 s(x)와 $linR 비교가 $sgn 와 일치하는지 확인.';
      } else if (n == 10) {
        // 절댓값 부등식 (4) 세 개 - 그래프 + 교점 (Lv10, was 9)
        // 3 centers a<b<c , s = |x-a|+|x-b|+|x-c| ? k , k>min , left/right 팔에서 1교점씩
        int aa = 0, bb = 0, cc = 0, kk = 0, xxL = 0, xxR = 0;
        bool good = false;
        for (int att = 0; att < 7; att++) {
          do {
            aa = rng.nextInt(4) - 2;
          } while (aa == 0); // 0 피함 (x-0 구조 방지)
          do {
            bb = aa + 2 + rng.nextInt(3);
          } while (bb == 0);
          do {
            cc = bb + 2 + rng.nextInt(3);
          } while (cc == 0);
          final e = 1 + rng.nextInt(2);
          xxL = aa - e;
          final S = aa + bb + cc;
          kk = S - 3 * xxL;
          if (kk <= (cc - aa)) continue;
          final num = S + kk;
          if (num % 3 == 0) {
            xxR = num ~/ 3;
            if (xxR > cc) {
              good = true;
              break;
            }
          }
        }
        if (!good) {
          aa = -1;
          bb = 1;
          cc = 3;
          xxL = -2;
          xxR = 6;
          kk = 12; // known good fallback
        }
        final isLess = rng.nextBool();
        final sign = isLess ? '<' : '>';
        final inside = '$xxL < x < $xxR';
        final outside = 'x < $xxL 또는 x > $xxR';
        final correctOpt = isLess ? inside : outside;
        var opts = <String>[
          inside,
          outside,
          '$xxL < x < ${xxR + 2}',
          'x < ${xxL - 2} 또는 x > ${xxR - 1}',
        ];
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        final absA = formatAbsExpr(aa);
        final absB = formatAbsExpr(bb);
        final absC = formatAbsExpr(cc);
        question =
            '$absA + $absB + $absC $sign $kk 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        final minS = cc - aa;
        explanation =
            '【기본 원리】 세 개의 절댓값 합 부등식은 그래프를 그리고 수평선과의 교점을 이용해 풀이합니다. (케이스 4개 대신 2개 교점으로 결정)\n\n그래프: 중심 a=$aa < b=$bb < c=$cc (최소값 d=$minS, b 근처에서 달성. 기울기 변화: -3 → -1 → +1 → +3)\n  x < $aa : 기울기 -3 , s = ${aa + bb + cc} - 3x\n  $aa < x < $bb : 기울기 -1\n  $bb < x < $cc : 기울기 +1\n  x > $cc : 기울기 +3 , s = 3x - ${aa + bb + cc}\n\ny = $kk 수평선과 왼쪽 가장 가파른 팔, 오른쪽 가장 가파른 팔에서 교점 1개씩 (가운데 완만 구간은 k > d 이므로 내부 포함).\n\n왜 그래프? 4조각으로 나누어 부호표/케이스 하는 것보다, 교점 2개만 구하면 바로 <는 그 사이, >는 바깥 두 ray 로 결정됩니다. 시각적이고 실수 적습니다.\n\n과정:\n1. 중심 3개 정렬, min=$minS, k=$kk > min\n2. 왼쪽 팔(x<$aa): ${aa + bb + cc} - 3x = $kk  ⇒ x = $xxL (a보다 왼쪽에 위치 ✓)\n3. 오른쪽 팔(x>$cc): 3x - ${aa + bb + cc} = $kk  ⇒ x = $xxR (c보다 오른쪽 ✓)\n4. 가운데 두 구간(-1, +1) 에서는 s(x) ≤ d < k (또는 >k) 이므로 ${isLess ? "전체 포함" : "제외"}.\n5. $sign : 두 교점 사이 또는 양 바깥.\n\n해: $correctOpt\n\n의미: 세 점으로부터 거리 합이 k ${isLess ? "미만" : "초과"} 인 x 구간.\n\n검증: x=$xxL +1 (안) 과 x=$xxR +1 (밖) 대입해 s 값이 $sign $kk 인지, x=$xxL-1 반대 확인.';
      } else if (n == 11) {
        // 분수 부등식 (1) 기본 - 선형/선형, 2임계점 부호표 (was 10)
        int r1 = rng.nextInt(9) - 4; // num=0 (분자 근)
        int r2 = r1 + 2 + rng.nextInt(4); // denom=0 (pole)
        final a = r1 < r2 ? r1 : r2;
        final b = r1 < r2 ? r2 : r1;
        final isGreater = rng.nextBool();
        final sign = isGreater ? '>' : '<';
        final outside = 'x < $a 또는 x > $b';
        final inside = '$a < x < $b';
        var opts = <String>[outside, inside, 'x < $a', 'x > $b'];
        final correctOpt = isGreater ? outside : inside;
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        final numE = fmtTerm(r1);
        final denE = fmtTerm(r2);
        question =
            '($numE)/($denE) $sign 0 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        final pole = r2;
        explanation =
            '【기본 원리】 분수 부등식 ($numE)/($denE) $sign 0 은 임계점(분자 0: ${r1}, 분모 0: ${r2}) 에서 부호 변화.\n\n왜? 분모=0 근처에서 ±∞로 발산하며 부호가 갈린다. 분자=0 지점에서 0을 통과하며 부호 바뀜. (x-r)/(x-r) leading +/+ 이므로 바깥쪽 +, 사이 -).\n\n과정: 임계점 ${a}, ${b} 정렬 표시 (분모 0인 ${pole} 은 해에서 제외). 3개 구간에서 테스트점(예: 0 또는 중간값) 대입해 부호 확인. $sign 0 인 구간 선택.\n\n의미: 분수 값이 0보다 크거나 작은 x의 범위.\n\n검증: ${a} 근처 좌/우 값이나 0 대입하여 부호가 $sign 과 일치하는지 확인.';
      } else if (n == 12) {
        // 분수 부등식 (2) 이항 - frac ≷ k , 이항 후 선형 부호표 (was 11)
        final pole = rng.nextInt(7) - 2;
        int newZero = pole + rng.nextInt(5) - 1;
        if (newZero == pole) newZero += 2;
        int k = rng.nextInt(6) - 1; // -1~4
        if (k == 1) k = 3; // leading=0 회피
        final isGreater = rng.nextBool();
        final ineqSign = isGreater ? '>' : '<';
        // z 계산: frac - k  이항 후 num zero 가 newZero 가 되도록
        final z = (1 - k) * newZero + k * pole;
        final leadingNew = 1 - k;
        final unitGreater = (leadingNew > 0) ? isGreater : !isGreater;
        final aa = newZero < pole ? newZero : pole;
        final bb = newZero < pole ? pole : newZero;
        final outside = 'x < $aa 또는 x > $bb';
        final inside = '$aa < x < $bb';
        final correctOpt = unitGreater ? outside : inside;
        var opts = <String>[outside, inside, 'x < $aa', 'x > $bb'];
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        final numE = fmtTerm(z);
        final denE = fmtTerm(pole);
        question =
            '($numE)/($denE) $ineqSign $k 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        explanation =
            '【기본 원리】 분수 $ineqSign $k 은 ($numE)/($denE) - $k $ineqSign 0 로 이항한 뒤 부호표.\n\n왜 이항? 상수 k를 좌변으로 옮겨 0과 비교. leadingNew=${leadingNew} (1-k) 때문에 단위 frac 부호 방향이 뒤집힐 수 있음.\n\n과정: 임계점(이항 후 분자 근 ${newZero}, 분모 ${pole}). leading 고려 unitGreater 결정. 구간 테스트로 union.\n\n의미: 원래 분수와 k 값의 대소 관계를 만족하는 x 범위 (pole 제외).\n\n검증: ${newZero} 근처와 pole 제외 구간 중점 대입해 $ineqSign $k 성립 확인.';
      } else if (n == 13) {
        // 분수 부등식 (3) 이차 인수 - 3임계점, 4구간, union 해 (was 12)
        // 3개 distinct 임계점
        final cs = <int>[];
        while (cs.length < 3) {
          final v = rng.nextInt(9) - 3;
          if (!cs.contains(v)) cs.add(v);
        }
        cs.sort();
        final s1 = cs[0], s2 = cs[1], s3 = cs[2];
        final poleIdx = rng.nextInt(3);
        final pole = cs[poleIdx];
        final roots = cs.where((v) => v != pole).toList()..sort();
        final rr1 = roots[0], rr2 = roots[1];
        final isGreater = rng.nextBool();
        final sign = isGreater ? '>' : '<';
        // 4개 구간 테스트로 실제 만족 region 찾기 (eval sign)
        final regDesc = [
          'x < $s1',
          '$s1 < x < $s2',
          '$s2 < x < $s3',
          'x > $s3',
        ];
        final testPts = <double>[
          s1 - 1.5,
          (s1 + s2) / 2,
          (s2 + s3) / 2,
          s3 + 1.5,
        ];
        final good = <int>[];
        for (int j = 0; j < 4; j++) {
          final t = testPts[j];
          if ((t - pole).abs() < 0.01) continue;
          final val = (t - rr1) * (t - rr2) / (t - pole);
          final isPos = val > 0;
          if ((isPos && isGreater) || (!isPos && !isGreater)) good.add(j);
        }
        String buildUnion(List<int> idxs) {
          if (idxs.isEmpty) return '해 없음';
          return idxs.map((j) => regDesc[j]).join(' 또는 ');
        }

        final correctOpt = buildUnion(good);
        // wrongs: opposite + lumped + partial (학생 흔한 실수 유형)
        final oppIdxs = [0, 1, 2, 3].where((j) => !good.contains(j)).toList();
        final opposite = buildUnion(oppIdxs);
        final lumped = '$s1 < x < $s3';
        final partial1 = 'x < $s1 또는 x > $s2';
        final partial2 = '$s2 < x < $s3 또는 x < $s1';
        var opts = <String>[correctOpt, opposite, lumped, partial1, partial2];
        opts = opts.toSet().toList();
        while (opts.length < 4) {
          opts.add(opts.length == 1 ? 'x > $s1' : 'x < $s2 또는 x > $s3');
          opts = opts.toSet().toList();
        }
        opts = opts.take(4).toList();
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final found = opts.indexOf(correctOpt);
        final idx = (found >= 0 ? found : 0) + 1;
        final numE = '(${fmtTerm(rr1)})(${fmtTerm(rr2)})';
        final denE = '(${fmtTerm(pole)})';
        question =
            '$numE/$denE $sign 0 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        explanation =
            '【기본 원리】 분수 부등식 $numE/$denE $sign 0 은 인수분해 후 임계점 3개(${s1} ${s2} ${s3}, pole=${pole}) 부호표.\n\n왜 3점? 분자 이차(2근) + 분모 일차(1근). 각 점에서 부호 1회 flip. leading + 전체.\n\n과정: 3점 정렬 → 4구간 테스트점 eval → $sign 0 만족 구간 union (pole 제외).\n\n의미: 3차 유리 부등식의 부호 구간.\n\n검증: 선택 구간 중점 대입 실제 val $sign 0 확인, pole 근처 ±∞ 확인.';
      } else if (n == 14) {
        // 연립 부등식 (was 13)
        final a = rng.nextInt(6) - 2;
        final b = a + 3 + rng.nextInt(4);
        final isAnd = rng.nextBool();
        final conj = isAnd ? '그리고' : '또는';
        final between = '$a < x < $b';
        final outside = 'x < $a 또는 x > $b';
        final wrong1 = 'x < $b';
        final wrong2 = 'x > $a';
        var opts = <String>[between, outside, wrong1, wrong2];
        final correctOpt = isAnd ? between : outside;
        opts = _sanitizeMcOptions(opts, correctOpt);
        opts.shuffle(rng);
        final idx = opts.indexOf(correctOpt) + 1;
        question =
            'x > $a $conj x < $b 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        explanation =
            '【기본 원리】 연립 부등식은 조건을 모두 만족하는 공통 부분(그리고)이나, 하나라도 만족하는 합친 부분(또는)을 찾아.\n\n왜? 조건을 동시에 만족해야 하는지, 하나만 만족해도 되는지에 따라 해가 달라져. 수직선에서 겹치는 부분이나 합친 부분을 확인하면 돼.\n\n과정: 두 구간을 표시하고, 그리고면 겹치는 부분을, 또는면 합친 부분을 골라.\n\n의미: 그리고는 두 조건의 공통 부분, 또는는 두 조건 중 하나라도 맞는 부분이야.\n\n검증: 중점이나 바깥의 값을 대입해 확인해.';
      } else if (n == 15) {
        // 부등식의 활용 (was 14)
        final k = 2 + rng.nextInt(8); // 2..9
        final kk = k * k;
        final twoK = 2 * k;
        final sub = rng.nextInt(5);
        String qText, cor;
        if (sub == 0) {
          qText = 'x + $kk/x ≥ $twoK (x>0) 의 등호가 성립하는 x는?';
          cor = '$k';
        } else if (sub == 1) {
          qText = 'x + $kk/x 의 최솟값 (x>0)은?';
          cor = '$twoK';
        } else if (sub == 2) {
          qText = 'x + $kk/x = $twoK (x>0) 의 양수 해는?';
          cor = '$k';
        } else if (sub == 3) {
          qText = 'x=$k 일 때 x + $kk/x 의 값은?';
          cor = '$twoK';
        } else {
          qText = 'x + $kk/x ≥ $twoK (x>0) 에서 등호가 성립하지 않는 x는?';
          cor = '${k + 1}';
        }
        var opts = <String>[cor, '$k', '$kk', '$twoK'];
        opts = _sanitizeMcOptions(opts, cor);
        opts.shuffle(rng);
        final idx = opts.indexOf(cor) + 1;
        question =
            '$qText\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
        answer = '$idx';
        explanation = DualPaneText.encode(
          'x + $kk/x ≥ $twoK\n'
              '등호 x=$k\n'
              '최솟값 $twoK',
          '산술·기하 평균: x>0 이면\n'
              'x + $kk/x ≥ 2√(x·$kk/x) = $twoK.\n'
              '등호는 x = $kk/x, 곧 x²=$kk, x=$k (양수).\n\n'
              '검산: x=$k 대입 → $k + $kk/$k = $k+$k=$twoK.',
        );
      } else {
        // fallback (should not reach for defined levels)
        question = 'x > 0 의 해는?\n1. x>0\n2. x<0\n3. x=0\n4. 해 없음';
        answer = '1';
        explanation = 'x>0 조건을 만족하는 해는 x>0 이다.';
      }
      problems.add(
        MathProblem(
          question: question,
          answer: answer,
          explanation: explanation,
          horizontalLayout: true,
        ),
      );
    }
    return _uniqueByStem(problems, count);
  }

  // 초등 네모(□) 방정식 입문 (x 대신 네모 사용)
  List<MathProblem> _generateElementaryBoxEquation(int count) {
    final rng = Random(levelIdSeed('E-EQ-box'));
    final problems = <MathProblem>[];
    while (problems.length < count) {
      final a = rng.nextInt(5) + 2;
      final b = rng.nextInt(8) + 3;
      final box = b - a; // positive for simplicity
      if (box <= 0) continue;
      problems.add(
        MathProblem(
          question: '□ + $a = $b\n□는?',
          answer: '$box',
          explanation: '□ = $b - $a = $box',
        ),
      );
    }
    return problems;
  }

  // 고등 도형 삼각함수 그래프 연산 (H-GEO-06~21: sin/cos/tan, after +4 shift for new 02~05 arc/area/laws)
  // 사용자 요청 1,2 개선: richer expl (【기본 원리】+왜+과정+의미+검증), tan 14~17→18~21 확장 (a tan, tan b, full), MC asymptote 단순화.
  // cos: sin과 동일 규칙 (주기 2π, [-1,1] 범위) but 위상 π/2 차이. 특수각 cos0=1, cos30=√3/2, cos60=1/2, cos90=0 등.
  // tan: 주기 π, 점근선(odd π/2), 범위 (-∞,∞), a= y스케일(기울기), q=수직이동. 특수 tan0=0, tan45=1, tan30=√3/3, tan60=√3.
  // 기존 sin 방식(랜덤 타입, MC 1. correct +3 wrongs, sanitize unique, _shuffle) + coeff1 omit + rich expl 재사용.
  //
  // 객관식 보기의 경우 절대로 같은 보기가 생기지 않도록 만들때, 메모리에 주의사항으로 기억해두자.
  // (sin x 최대값 등에서 '1'이 두 번 나오는 사례 방지. 항상 Set/seen으로 distinct 4 choices 보장)

  // 사용자 요청 1: richer expl helper for parametric fallback (tool과 유사)

  // 계수 1 생략 규칙 (메모리에 영구 기억)
  // sin/cos/tan (및 다항식, 지수, 로그, 일반 문자 계수) 에서 계수가 1이면 생략.
  // 예: "1 sin x" → "sin x", "sin(1x)" → "sin x", "2 sin(1x)" → "2 sin x",
  //     "y = 1 cos(2x) + 0" → "y = cos(2x)", "a=1" 인 경우 "1 tan x" 생략.
  // 모든 문제 생성기, expl, JSON 생성기에서 적용할 것.

  // 객관식 보기의 경우 절대로 같은 보기가 생기지 않도록 만들때, 메모리에 주의사항으로 기억해두자.
  // MC 4지선다에서 correct + 3 wrongs 가 항상 모두 다른 문자열이 되도록 fallback 제공.

  // cos 용 합 (sin과 유사한 숫자 결과 많음. 0+1=1, 1/2+√3/2 등)

  List<MathProblem> _shuffleMultipleChoiceAnswers(List<MathProblem> problems) {
    return [
      for (final problem in problems) _shuffleMultipleChoiceAnswer(problem),
    ];
  }

  MathProblem _shuffleMultipleChoiceAnswer(MathProblem problem) {
    if (problem.practiceTypeId != null) return problem;
    // DualPane 해설에 보기 번호가 박혀 있으면 다시 섞지 않는다.
    if (problem.functionExtras?.kind == FunctionQuizKind.linearIdentify) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.linearFromTwoPoints) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.slopeFromIntercepts &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.linearFromIntercepts &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.twoLineQuadArea &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.twoLineTriArea &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.lineIntersection &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind ==
            FunctionQuizKind.interceptTriangleArea &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.areaToIntercept &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    if (problem.functionExtras?.kind == FunctionQuizKind.lineInterceptSingle &&
        problem.question.contains('\n1.')) {
      return problem;
    }
    final currentAnswer = int.tryParse(problem.answer.trim());
    if (currentAnswer == null || currentAnswer < 1) return problem;

    final optionPattern = RegExp(r'^\s*(\d+)\.\s*(.+?)\s*$');
    final stemLines = <String>[];
    final options = <({int number, String text})>[];
    for (final line in problem.question.split('\n')) {
      final match = optionPattern.firstMatch(line);
      if (match == null) {
        if (options.isNotEmpty && line.trim().isNotEmpty) return problem;
        if (options.isEmpty) stemLines.add(line);
        continue;
      }
      options.add((
        number: int.parse(match.group(1)!),
        text: match.group(2)!.trim(),
      ));
    }
    if (options.length < 3 || currentAnswer > options.length) return problem;
    for (var i = 0; i < options.length; i++) {
      if (options[i].number != i + 1) return problem;
    }

    // 보기 텍스트 중복이 있으면 셔플해도 채점 혼선 → 원문 유지
    final texts = options.map((o) => o.text).toList();
    if (texts.toSet().length != texts.length) return problem;

    final correctText = options[currentAnswer - 1].text;
    final shuffled = List.of(options);
    for (var attempt = 0; attempt < 3; attempt++) {
      shuffled.shuffle(_choiceRandom);
      if (!_sameOptionOrder(options, shuffled)) break;
    }
    // 원 번호가 아니라 **정답 텍스트**로 새 번호 확정 (중복 번호 추적 오류 방지)
    final newAnswer =
        shuffled.indexWhere((option) => option.text == correctText) + 1;
    if (newAnswer < 1) return problem;

    final question = StringBuffer();
    question.write(stemLines.join('\n').trimRight());
    for (var i = 0; i < shuffled.length; i++) {
      if (question.isNotEmpty) question.writeln();
      question.write('${i + 1}. ${shuffled[i].text}');
    }

    return MathProblem(
      question: question.toString(),
      answer: '$newAnswer',
      explanation: problem.explanation,
      hint: problem.hint,
      intermediateSteps: problem.intermediateSteps,
      symbols: problem.symbols,
      horizontalLayout: problem.horizontalLayout,
      answerPrefix: problem.answerPrefix,
      functionExtras: problem.functionExtras,
      geometryExtras: problem.geometryExtras,
      isOxQuiz: problem.isOxQuiz,
      blackboardPages: problem.blackboardPages,
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
    );
  }

  bool _sameOptionOrder(
    List<({int number, String text})> left,
    List<({int number, String text})> right,
  ) {
    for (var i = 0; i < left.length; i++) {
      if (left[i].number != right[i].number) return false;
    }
    return true;
  }
}
