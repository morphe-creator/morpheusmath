import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

class IntermediateStep {
  const IntermediateStep({
    required this.stepIndex,
    required this.label,
    required this.expectedAnswer,
  });

  final int stepIndex;
  final String label;
  final String expectedAnswer;
}

class MathProblem {
  const MathProblem({
    required this.question,
    required this.answer,
    required this.explanation,
    this.hint,
    this.intermediateSteps = const [],
    this.symbols = const [],
    this.horizontalLayout = false,
    this.answerPrefix,
    this.functionExtras,
    this.geometryExtras,
    this.animalCounter,
    this.fractionShading,
    this.isOxQuiz = false,
    this.blackboardPages = const [],
    this.multipleChoiceGridLayout = false,
    this.practiceTypeId,
    this.popupFigureRef,
  });

  final String question;
  final String answer;
  final String explanation;
  final String? hint;
  final List<IntermediateStep> intermediateSteps;
  final List<String> symbols;
  final bool horizontalLayout;
  final String? answerPrefix;
  final FunctionProblemExtras? functionExtras;
  final GeometryDiagramExtras? geometryExtras;
  final AnimalCounterVisual? animalCounter;
  final FractionShadingVisual? fractionShading;

  /// OX 퀴즈 전용 (무리수 구분 등). true이면 UI에서 표준 입력 대신 문제 아래 전용 O/X 버튼 사용.
  final bool isOxQuiz;

  /// 칠판 스타일 다중 페이지 설명 (무리수 구분 규칙 등).
  /// UI에서 blackboardPages가 비어있지 않으면 오른쪽 칠판 영역에 슬라이딩 페이지뷰 + 이전/다음 버튼으로 표시.
  /// 각 String은 한 페이지의 내용 (줄바꿈으로 여러 줄).
  final List<String> blackboardPages;

  /// 객관식 그리드 배치 (4지→2×2, 5·6지→3×2). UI는 원문자+정답 인라인.
  final bool multipleChoiceGridLayout;

  /// 유형 연습에서 이 문항이 속한 유형. 레벨 점수와 따로 집계한다.
  final String? practiceTypeId;

  /// 문제 본문 대신 [도형 보기] 버튼으로 여는 그림 에셋 경로.
  final String? popupFigureRef;

  bool get hasIntermediateHelper => intermediateSteps.isNotEmpty;
  bool get isFunctionQuiz => functionExtras != null;
  bool get isGeometryDiagramQuiz => geometryExtras != null;
  bool get hasAnimalCounter => animalCounter != null;
  bool get hasFractionShading => fractionShading != null;
  bool get hasBlackboardExplanation => blackboardPages.isNotEmpty;

  /// 문제용 도형/그래프만 제거 (개념 칠판·해설 텍스트는 유지)
  MathProblem withoutGeometryDiagram() {
    if (geometryExtras == null && functionExtras == null) return this;
    return MathProblem(
      question: question,
      answer: answer,
      explanation: explanation,
      hint: hint,
      intermediateSteps: intermediateSteps,
      symbols: symbols,
      horizontalLayout: horizontalLayout,
      answerPrefix: answerPrefix,
      functionExtras: null,
      geometryExtras: null,
      animalCounter: animalCounter,
      fractionShading: fractionShading,
      isOxQuiz: isOxQuiz,
      blackboardPages: blackboardPages,
      multipleChoiceGridLayout: multipleChoiceGridLayout,
      practiceTypeId: practiceTypeId,
      popupFigureRef: popupFigureRef,
    );
  }
}

/// 어린 학생들을 위한 시각적 카운터 (한자리 덧셈 등에서 사용)
/// A + B 형태에서 A 그룹과 B 그룹을 서로 다른 동물로 두 줄에 걸쳐 시각화.
/// 예: 3 + 2 → 위: 🐱 🐱 🐱   아래: 🐶 🐶
class AnimalCounterVisual {
  const AnimalCounterVisual({
    required this.count,
    this.animal = 'cat',
    this.secondCount,
    this.secondAnimal,
  });

  final int count; // 첫 번째 수 (A)의 개수
  final String animal; // 첫 번째 그룹 동물 ('cat' 또는 'dog')
  final int? secondCount; // 두 번째 수 (B)의 개수 (덧셈 시각화용)
  final String? secondAnimal; // 두 번째 그룹 동물 (A와 다른 동물 추천)
}

/// 분수 개념 시각화 (색칠 위젯 전용)
/// numerator / denominator 를 사용자가 하나씩 탭하여 정확히 채우는 상호작용.
/// style: bar(기본 막대), pizza(원), rectangle(직사각형 막대)
class FractionShadingVisual {
  const FractionShadingVisual({
    required this.numerator,
    required this.denominator,
    this.style = 'bar',
  });

  final int numerator;
  final int denominator;
  final String style; // 'bar' | 'pizza' | 'rectangle'

  FractionVisualStyle get visualStyle {
    switch (style) {
      case 'pizza':
        return FractionVisualStyle.pizza;
      case 'rectangle':
        return FractionVisualStyle.rectangle;
      default:
        return FractionVisualStyle.bar;
    }
  }
}

/// FractionShadingWidget와 동일한 enum (domain은 widget import 피함)
enum FractionVisualStyle { bar, pizza, rectangle }

class ProblemAttempt {
  const ProblemAttempt({
    required this.problemIndex,
    required this.problem,
    required this.userAnswer,
    required this.isCorrect,
    required this.elapsedMs,
  });

  final int problemIndex;
  final MathProblem problem;
  final String userAnswer;
  final bool isCorrect;
  final int elapsedMs;

  String get question => problem.question;
  String get expectedAnswer => problem.answer;
  String get explanation => problem.explanation;
}

class QuizSessionResult {
  const QuizSessionResult({
    required this.levelId,
    required this.levelTitle,
    required this.totalCount,
    required this.correctCount,
    required this.attempts,
    required this.grade,
    required this.timeScore,
    required this.accuracyScore,
    required this.totalScore,
    required this.totalElapsedMs,
    required this.averageMsPerQuestion,
  });

  final String levelId;
  final String levelTitle;
  final int totalCount;
  final int correctCount;
  final List<ProblemAttempt> attempts;
  final MathGrade grade;
  final int timeScore;
  final int accuracyScore;
  final int totalScore;
  final int totalElapsedMs;
  final double averageMsPerQuestion;

  int get wrongCount => totalCount - correctCount;

  List<int> get wrongProblemNumbers => [
    for (final a in attempts)
      if (!a.isCorrect) a.problemIndex + 1,
  ];
}
