import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_concept_problem_generator.dart';

class MiddleGeometryProblemGenerator {
  MiddleGeometryProblemGenerator({Random? random})
    : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final resolvedLevelId = resolveMiddleGeometryLevelId(levelId);
    if (resolvedLevelId != levelId) {
      return generate(resolvedLevelId, count);
    }
    final conceptGenerator = ElementaryGeometryConceptProblemGenerator();
    if (conceptGenerator.handlesForMiddleGeometry(levelId)) {
      return conceptGenerator.generate(levelId, count);
    }
    if (levelId.startsWith('E-GEO-')) {
      final problems = _generateElementaryTriangle(levelId, count);
      return [
        for (final problem in problems) _withDefaultGeometry(levelId, problem),
      ];
    }
    final geometryNumber = levelId.startsWith('M-GEO-')
        ? int.tryParse(levelId.substring('M-GEO-'.length))
        : null;
    // 기본도형 01~14는 아래 switch. 합동은 58~61로 뒤로 이동.
    final isCongruenceBack =
        geometryNumber != null && geometryNumber >= 58 && geometryNumber <= 61;
    final isTriangleDetailed =
        geometryNumber != null &&
        ((geometryNumber >= 15 &&
                geometryNumber <= 40 &&
                geometryNumber != 33) ||
            geometryNumber == 67);
    if (isTriangleDetailed || isCongruenceBack) {
      final problems = _generateTriangleDetailed(levelId, count);
      return [
        for (final problem in problems) _withDefaultGeometry(levelId, problem),
      ];
    }
    if (geometryNumber != null &&
        ((geometryNumber >= 41 && geometryNumber <= 57) ||
            (geometryNumber >= 62 && geometryNumber <= 81))) {
      final problems = _generateExtendedMiddleGeometry(levelId, count);
      return [
        for (final problem in problems) _withDefaultGeometry(levelId, problem),
      ];
    }

    final problems = switch (levelId) {
      'M-GEO-01' => _generateBasicElements(count),
      'M-GEO-02' => _generateLineTypes(count),
      'M-GEO-03' => _generateDistance(count),
      'M-GEO-04' => _generateAngleTypes(count),
      'M-GEO-05' => _generateAnglePositions(count),
      'M-GEO-06' => _generatePerpendicularDistance(count),
      'M-GEO-07' => _generatePlaneLinePosition(count),
      'M-GEO-08' => _generateSkewLines(count),
      'M-GEO-09' => _generateLinePlane(count),
      'M-GEO-10' => _generateTwoPlanes(count),
      'M-GEO-11' => _generateParallelAngles(count, triangleMode: false),
      'M-GEO-12' => _generateBasicConstruction(count),
      'M-GEO-13' => _generateBisectorConstruction(count),
      'M-GEO-14' => _generateTriangleConstruction(count),
      'M-GEO-15' => _generatePythagorean(count, false),
      'M-GEO-16' => _generatePythagorean(count, true),
      'M-GEO-17' => _generateTrig(count, false),
      'M-GEO-18' => _generateTrig(count, true),
      _ => const [],
    };
    return [
      for (final problem in problems) _withDefaultGeometry(levelId, problem),
    ];
  }

  MathProblem _withDefaultGeometry(String levelId, MathProblem problem) {
    if (problem.geometryExtras != null) return problem;
    final kind = switch (levelId) {
      'M-GEO-01' => GeometryDiagramKind.pointLinePlane,
      'M-GEO-02' => GeometryDiagramKind.lineSegment,
      'M-GEO-03' => GeometryDiagramKind.segmentDistance,
      'M-GEO-04' => null,
      'M-GEO-05' => GeometryDiagramKind.verticalAngles,
      'M-GEO-06' => GeometryDiagramKind.perpendicularFoot,
      'M-GEO-07' => _inferPointLinePlaneDiagram(problem.question),
      'M-GEO-08' => _inferPointLinePlaneDiagram(problem.question),
      'M-GEO-09' => _inferPointLinePlaneDiagram(problem.question),
      'M-GEO-10' => _inferPointLinePlaneDiagram(problem.question),
      'M-GEO-11' => GeometryDiagramKind.parallelAngles,
      _ => null,
    };
    if (kind == null) return problem;
    final labels =
        (levelId == 'M-GEO-07' ||
            levelId == 'M-GEO-08' ||
            levelId == 'M-GEO-09' ||
            levelId == 'M-GEO-10')
        ? _inferPointLinePlaneLabels(problem.question)
        : const <String>[];
    return _withGeometry(problem, kind, labels: labels);
  }

  GeometryDiagramKind _inferPointLinePlaneDiagram(String question) {
    if (question.contains('직육면체')) {
      return GeometryDiagramKind.rectangularPrism;
    }
    if (question.contains('사면체')) return GeometryDiagramKind.tetrahedron;
    if (question.contains('삼각기둥')) return GeometryDiagramKind.triangularPrism;
    if (question.contains('교선')) return GeometryDiagramKind.planeIntersection;
    if (question.contains('수선의 발')) {
      return GeometryDiagramKind.perpendicularFoot;
    }
    if (question.contains('만나지 않을 때') && question.contains('평행')) {
      return GeometryDiagramKind.parallelAngles;
    }
    if (question.contains('한 점 P에서 만날 때') ||
        (question.contains('두 직선') && question.contains('교점'))) {
      return GeometryDiagramKind.planeLinesIntersect;
    }
    if (question.contains('그림처럼') && question.contains('평면')) {
      return GeometryDiagramKind.linePlaneIntersection;
    }
    if (question.contains('위에 있지 않은 점 P')) {
      return GeometryDiagramKind.lineThroughPoint;
    }
    if (question.contains('위치 관계')) {
      return GeometryDiagramKind.spatialLineRelations;
    }
    if (question.contains('직선') && question.contains('평면')) {
      return GeometryDiagramKind.linePlaneIntersection;
    }
    return GeometryDiagramKind.pointLinePlane;
  }

  List<String> _inferPointLinePlaneLabels(String question) {
    if (question.contains('직육면체') &&
        question.contains('AE') &&
        question.contains('EFGH')) {
      return const ['AE', 'EFGH'];
    }
    if (question.contains('삼각기둥') &&
        question.contains('면 ABC') &&
        question.contains('모서리 DE')) {
      return const ['ABC', 'DE'];
    }
    return const [];
  }

  MathProblem _withGeometry(
    MathProblem problem,
    GeometryDiagramKind kind, {
    List<String> labels = const [],
  }) {
    return MathProblem(
      question: problem.question,
      answer: problem.answer,
      explanation: problem.explanation,
      hint: problem.hint,
      intermediateSteps: problem.intermediateSteps,
      symbols: problem.symbols,
      horizontalLayout: problem.horizontalLayout,
      answerPrefix: problem.answerPrefix,
      functionExtras: problem.functionExtras,
      geometryExtras: GeometryDiagramExtras(kind: kind, labels: labels),
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
    );
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

  List<MathProblem> _generateElementaryTriangle(String levelId, int count) {
    if (levelId == 'E-GEO-01') {
      return _generateElementaryTriangleElements(count);
    }
    if (levelId == 'E-GEO-02') {
      return _generateElementaryTriangleTouchParts(count);
    }
    if (levelId == 'E-GEO-03') {
      return _generateElementaryTriangleInteriorSum(count);
    }
    if (levelId == 'E-GEO-04') {
      // 외각의 크기: 이웃 내각·외각(평각) 중심
      return _generateElementaryTriangleExteriorAngles(count);
    }
    if (levelId == 'E-GEO-05') {
      // 외각과 두 내각: 한 내각 + 다른 꼭짓점 외각 → 남은 내각/다른 외각
      return _generateElementaryExteriorWithTwoInteriors(count);
    }
    if (levelId == 'E-GEO-06') {
      return _generateElementaryTrianglePossibleSide(count);
    }
    if (levelId == 'E-GEO-09') {
      return _generateElementaryTrianglePossibleSide(
        count,
        forcePossible: true,
      );
    }
    if (levelId == 'E-GEO-10') {
      return _generateElementaryTrianglePossibleSide(
        count,
        forcePossible: false,
      );
    }
    if (levelId == 'E-GEO-07') {
      return _generateElementaryTriangleSideRange(count);
    }
    if (levelId == 'E-GEO-08') {
      return _generateElementaryTriangleIntegerSideCount(count);
    }

    final pool = switch (levelId) {
      _ => [
        MathProblem(
          question: '두 변이 5cm, 8cm인 삼각형에서 가능한 자연수 길이의 개수는?',
          answer: '9',
          explanation: '나머지 변 x는 8−5<x<8+5, 즉 3<x<13이야. 자연수는 4부터 12까지 9개야.',
        ),
      ],
    };
    return _cyclePool(count, levelId, pool);
  }

  /// 삼각형의 요소: 1~9번은 변/각/꼭짓점 단독, 10번부터 혼합(합·차 등)
  List<MathProblem> _generateElementaryTriangleElements(int count) {
    // 초등 도형에서는 억지로 변·각을 계산하지 않고 도형의 이름과
    // 변·꼭짓점·곡선 여부를 확인하게 한다.
    return [
      for (var i = 0; i < count; i++)
        _elementaryShapeConcept(i),
    ];
    /*
    final r = Random(_seed('E-GEO-01'));
    // 단독 질문 (답 3) — 초반용
    final singles = <MathProblem Function()>[
      () => MathProblem(
        question: '삼각형에서 꼭짓점의 개수는?',
        answer: '3',
        explanation: '삼각형은 꼭짓점 3개를 가져.',
      ),
      () => MathProblem(
        question: '삼각형에서 변의 개수는?',
        answer: '3',
        explanation: '삼각형은 세 선분으로 둘러싸인 도형이므로 변은 3개야.',
      ),
      () => MathProblem(
        question: '삼각형에서 각의 개수는?',
        answer: '3',
        explanation: '삼각형은 세 꼭짓점마다 각이 하나씩 있어 각은 3개야.',
      ),
      () => MathProblem(
        question: '세 변으로 둘러싸인 다각형의 변의 개수는?',
        answer: '3',
        explanation: '세 변 다각형은 삼각형이야.',
      ),
      () => MathProblem(
        question: '삼각형의 세 꼭짓점을 모두 이은 선분의 개수(변)는?',
        answer: '3',
        explanation: '꼭짓점을 두 개씩 잇는 변은 3개야.',
      ),
      () => MathProblem(
        question: '정삼각형의 꼭짓점은 몇 개야?',
        answer: '3',
        explanation: '정삼각형도 삼각형이므로 꼭짓점은 3개야.',
      ),
      () => MathProblem(
        question: '직각삼각형의 변의 개수는?',
        answer: '3',
        explanation: '직각삼각형도 변은 3개야.',
      ),
      () => MathProblem(
        question: '이등변삼각형의 각의 개수는?',
        answer: '3',
        explanation: '모든 삼각형은 각이 3개야.',
      ),
      () => MathProblem(
        question: '△ 기호가 나타내는 도형의 변의 수는?',
        answer: '3',
        explanation: '△는 삼각형을 뜻하며 변은 3개야.',
      ),
      () => MathProblem(
        question: '한 다각형이 변이 3개이면 꼭짓점은 몇 개야?',
        answer: '3',
        explanation: '변의 수와 꼭짓점의 수는 같아.',
      ),
      () => MathProblem(
        question: '삼각형 ABC에서 꼭짓점의 이름은 몇 개야? (A,B,C)',
        answer: '3',
        explanation: '꼭짓점 A, B, C → 3개',
      ),
      () => MathProblem(
        question: '가장 단순한 다각형의 변의 개수는?',
        answer: '3',
        explanation: '변 3개인 다각형이 가장 단순해.',
      ),
    ];
    // 혼합 질문 (10번 이후) — 답이 3만 되지 않도록
    final mixed = <MathProblem Function()>[
      () => MathProblem(
        question: '삼각형의 변의 개수와 각의 개수를 더한 값은?',
        answer: '6',
        explanation: '변 3개 + 각 3개 = 6',
      ),
      () => MathProblem(
        question: '삼각형의 꼭짓점의 개수와 변의 개수를 더한 값은?',
        answer: '6',
        explanation: '꼭짓점 3개 + 변 3개 = 6',
      ),
      () => MathProblem(
        question: '삼각형의 꼭짓점의 개수와 각의 개수를 더한 값은?',
        answer: '6',
        explanation: '꼭짓점 3개 + 각 3개 = 6',
      ),
      () => MathProblem(
        question: '삼각형의 변·각·꼭짓점 개수를 모두 더한 값은?',
        answer: '9',
        explanation: '3 + 3 + 3 = 9',
      ),
      () => MathProblem(
        question: '삼각형에서 (변의 개수) × (각의 개수)는?',
        answer: '9',
        explanation: '3 × 3 = 9',
      ),
      () => MathProblem(
        question: '삼각형의 변의 개수와 꼭짓점의 개수를 곱한 값은?',
        answer: '9',
        explanation: '3 × 3 = 9',
      ),
      () => MathProblem(
        question: '삼각형에서 변의 개수는 각의 개수와 비교하면 몇 배야?',
        answer: '1',
        explanation: '변 3개, 각 3개 → 같으므로 1배야.',
      ),
      () => MathProblem(
        question: '삼각형의 변의 개수에서 각의 개수를 빼면?',
        answer: '0',
        explanation: '3 − 3 = 0 (변과 각의 개수가 같음)',
      ),
      () => MathProblem(
        question: '삼각형의 꼭짓점·변·각 중 개수가 가장 많은 것의 개수는?',
        answer: '3',
        explanation: '세 요소 모두 3개로 같아.',
      ),
      () => MathProblem(
        question: '정삼각형의 변의 개수와 각의 개수를 더한 값은?',
        answer: '6',
        explanation: '정삼각형도 변 3, 각 3 → 합 6',
      ),
      () => MathProblem(
        question: '이등변삼각형의 꼭짓점 개수와 변의 개수를 더한 값은?',
        answer: '6',
        explanation: '이등변삼각형도 삼각형이므로 3+3=6',
      ),
      () => MathProblem(
        question: '직각삼각형의 변·각·꼭짓점 개수의 합은?',
        answer: '9',
        explanation: '각각 3개이므로 합은 9',
      ),
      () => MathProblem(
        question: '삼각형 ABC에서 변의 이름(AB, BC, CA)의 개수와 각의 개수를 더한 값은?',
        answer: '6',
        explanation: '변 3개 + 각 3개 = 6',
      ),
      () => MathProblem(
        question: '△ 한 개에 있는 변의 수와 꼭짓점의 수를 곱하면?',
        answer: '9',
        explanation: '3 × 3 = 9',
      ),
      () => MathProblem(
        question: '삼각형의 각의 개수는 변의 개수보다 몇 개 더 많아?',
        answer: '0',
        explanation: '둘 다 3개이므로 0개 더 많아(같음).',
      ),
      () => MathProblem(
        question: '다각형에서 변이 3개일 때, 변의 개수와 꼭짓점의 개수의 합은?',
        answer: '6',
        explanation: '삼각형 → 변 3, 꼭짓점 3, 합 6',
      ),
      () => MathProblem(
        question: '삼각형에서 꼭짓점 개수+변 개수+각 개수 중 두 개만 더해도 되는 합의 예로 알맞은 수는? (변+각)',
        answer: '6',
        explanation: '변 3 + 각 3 = 6',
      ),
      () => MathProblem(
        question: '한 삼각형의 변의 개수를 두 배 하면?',
        answer: '6',
        explanation: '3 × 2 = 6',
      ),
      () => MathProblem(
        question: '삼각형 2개에 있는 꼭짓점을 모두 세면? (겹치지 않는 두 삼각형)',
        answer: '6',
        explanation: '3 × 2 = 6',
      ),
      () => MathProblem(
        question: '삼각형 한 개의 변 개수와 삼각형 두 개의 각 개수를 더한 값은?',
        answer: '9',
        explanation: '변 3 + (각 3×2) = 3+6 = 9',
      ),
    ];

    // 단독 풀을 섞어 1~9번이 같은 질문만 반복되지 않게 함
    final singleOrder = List<int>.generate(singles.length, (i) => i)
      ..shuffle(r);
    final mixedOrder = List<int>.generate(mixed.length, (i) => i)..shuffle(r);

    return [
      for (var i = 0; i < count; i++)
        if (i < 9)
          // 1~9번: 변 / 각 / 꼭짓점 단독
          singles[singleOrder[i % singleOrder.length]]()
        else
          // 10번 이후: 변+각, 합·곱 등 혼합
          mixed[mixedOrder[(i - 9) % mixedOrder.length]](),
    ];
    */
  }

  MathProblem _elementaryShapeConcept(int index) {
    final r = Random(_seed('E-GEO-01') + index * 101);
    final items = [
      ('삼각형의 변의 개수는?', '3', '삼각형은 곧은 선분 3개로 둘러싸여 있어.'),
      ('사각형의 꼭짓점 개수는?', '4', '사각형에는 꼭짓점이 4개 있어.'),
      ('오각형의 변의 개수는?', '5', '오각형은 변 5개인 다각형이야.'),
      ('꼭짓점이 없는 도형은?', '원', '원은 굽은 선으로 둘러싸여 꼭짓점이 없어.'),
      ('변이 3개인 다각형의 이름은?', '삼각형', '변이 3개인 다각형을 삼각형이라고 해.'),
      ('원에 있는 선은 곧은 선일까?', '아니다', '원의 둘레는 굽은 선이야.'),
      ('변 6개인 다각형의 이름은?', '육각형', '변 6개인 다각형을 육각형이라고 해.'),
      ('삼각형 2개와 사각형 1개의 변을 모두 세면?', '10', '3+3+4=10개야.'),
      ('원과 삼각형 중 꼭짓점이 있는 도형은?', '삼각형', '삼각형에는 3개의 꼭짓점이 있고 원에는 없어.'),
      ('열린 선으로 둘러싸인 도형도 다각형일까?', '아니다', '다각형은 선분들이 닫힌 모양으로 이어져야 해.'),
      ('다각형의 변과 꼭짓점 개수는 보통 어떤 관계일까?', '같다', '변과 꼭짓점은 하나씩 이어져서 개수가 같아.'),
      ('가장 적은 변을 가진 다각형은?', '삼각형', '다각형은 선분 3개부터 만들 수 있어.'),
    ];
    final item = items[index % items.length];
    final options = switch (item.$2) {
      '3' => ['3', '4', '5', '원'],
      '4' => ['3', '4', '5', '원'],
      '5' => ['3', '4', '5', '6'],
      '원' => ['원', '삼각형', '사각형', '오각형'],
      '삼각형' => ['삼각형', '사각형', '원', '육각형'],
      '아니다' => ['맞다', '아니다', '모르겠다', '항상 그렇다'],
      '육각형' => ['오각형', '육각형', '칠각형', '원'],
      '10' => ['8', '9', '10', '12'],
      '사각형' => ['원', '삼각형', '사각형', '육각형'],
      '같다' => ['같다', '다르다', '변만 많다', '꼭짓점만 많다'],
      _ => ['삼각형', '사각형', '오각형', '원'],
    };
    options.shuffle(r);
    return MathProblem(
      question: '${item.$1}\n(답: 번호만 1~${options.length})\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '${options.indexOf(item.$2) + 1}',
      explanation: '정답: ${item.$2}\n${item.$3}',
      multipleChoiceGridLayout: true,
    );
  }

  /// M-GEO-15: ∠B=90°, 빗변 AC(7)·밑변 AB(8)·높이 BC(9) 터치
  MathProblem _hypotenuseTouchProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        return MathProblem(
          question: _pick(const [
            '직각 ∠B의 맞은편에 있는 빗변을 터치해.',
            '아래 직각삼각형에서 빗변을 터치해.',
            '∠B=90°일 때 가장 긴 변(빗변)을 터치해.',
            '직각의 대변에 해당하는 빗변을 터치해.',
          ]),
          answer: '7',
          explanation: '직각은 ∠B이므로 빗변은 직각 맞은편 AC야. 화면의 위·아래가 아니라 직각 표시로 찾아.',
        );
      case 1:
        return MathProblem(
          question: _pick(const [
            '이 그림에서 밑변으로 정한 AB를 터치해.',
            '직각 ∠B를 끼고 있는 변 중 밑변 AB를 터치해.',
            '아래 직각삼각형에서 밑변을 터치해.',
            '밑변으로 선택한 변 AB를 터치해.',
          ]),
          answer: '8',
          explanation: '이 레벨에서는 AB를 밑변으로 둬. AB는 직각 꼭짓점 B에 맞닿은 변이야.',
        );
      case 2:
        return MathProblem(
          question: _pick(const [
            '밑변 AB와 수직인 높이 변을 터치해.',
            '아래 직각삼각형에서 높이를 터치해.',
            '밑변과 수직인 변(높이)을 터치해.',
            '직각 ∠B를 끼고 있는 변 중 높이에 해당하는 변을 터치해.',
          ]),
          answer: '9',
          explanation: '밑변이 AB이면 높이는 AB와 수직인 BC야. 위치가 아니라 수직 관계로 찾아.',
        );
      default:
        return MathProblem(
          question: _pick(const [
            '직각을 끼고 있는 두 변 중 밑변으로 정한 변을 터치해.',
            '직각 꼭짓점 B에 맞닿은 변 중 밑변 AB를 터치해.',
            '빗변이 아닌 직각변 중 밑으로 정한 변을 터치해.',
            '직각 ∠B의 한 변이며 밑변으로 쓰는 변을 터치해.',
          ]),
          answer: '8',
          explanation: '직각을 끼고 있는 두 변은 AB와 BC야. 이 레벨에서 밑변으로 정한 변은 AB야.',
        );
    }
  }

  List<MathProblem> _generateElementaryTriangleTouchParts(int count) {
    final prompts = [
      ('오른쪽 삼각형에서 꼭짓점 A를 터치해.', '1', 'A는 삼각형의 꼭짓점이야.'),
      ('오른쪽 삼각형에서 꼭짓점 B를 터치해.', '2', 'B는 삼각형의 꼭짓점이야.'),
      ('오른쪽 삼각형에서 꼭짓점 C를 터치해.', '3', 'C는 삼각형의 꼭짓점이야.'),
      ('오른쪽 삼각형에서 변 AB를 터치해.', '4', 'AB는 A와 B를 잇는 변이야.'),
      ('오른쪽 삼각형에서 변 BC를 터치해.', '5', 'BC는 B와 C를 잇는 변이야.'),
      ('오른쪽 삼각형에서 변 CA를 터치해.', '6', 'CA는 C와 A를 잇는 변이야.'),
    ];
    return [
      for (var i = 0; i < count; i++)
        MathProblem(
          question: prompts[i % prompts.length].$1,
          answer: prompts[i % prompts.length].$2,
          explanation: prompts[i % prompts.length].$3,
        ),
    ];
  }

  List<MathProblem> _generateElementaryTriangleInteriorSum(int count) {
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final a = 35 + ((i * 7) % 50);
      final b = 45 + ((i * 11) % 45);
      final c = 180 - a - b;
      final aa = c > 20 ? a : 50;
      final bb = c > 20 ? b : 60;
      final cc = 180 - aa - bb;
      out.add(
        MathProblem(
          question: '삼각형의 두 내각이 $aa°, $bb°야. 나머지 한 내각은?',
          answer: '$cc',
          explanation: '삼각형의 내각의 합은 180°야. 180°−$aa°−$bb°=$cc°야.',
          geometryExtras: GeometryDiagramExtras(
            kind: GeometryDiagramKind.triangleCongruence,
            markedAngles: ['$aa°', '$bb°', '?'],
          ),
        ),
      );
    }
    return out;
  }

  /// E-GEO-04 외각의 크기 — 이웃 내각·외각(평각) 중심
  /// markedAngles: [이웃 내각@B, 외각@B, 먼 내각@A, 먼 내각@C]
  List<MathProblem> _generateElementaryTriangleExteriorAngles(int count) {
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final type = i % 3;
      var inner = 40 + ((i * 11) % 70);
      if (inner >= 100) inner = 95;
      if (inner == 90) inner = 85;
      final exterior = 180 - inner;

      if (type == 0) {
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 꼭짓점 B의 이웃한 내각과 외각이 있어.\n'
                '내각 + 외각 = ㅁ (°) 일 때 ㅁ의 값은?',
            answer: '180',
            explanation:
                '한 직선 위에서 이웃한 내각과 외각은 평각이므로\n'
                '내각 + 외각 = 180°\n'
                '∴ ㅁ = 180',
            angles: const ['내각', '외각', '', ''],
          ),
        );
      } else if (type == 1) {
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 꼭짓점 B의 이웃한 내각이 $inner°일 때,\n'
                '같은 꼭짓점의 외각 ㅁ의 크기는? (단위: °)',
            answer: '$exterior',
            explanation:
                '이웃한 내각과 외각의 합은 180°야.\n'
                'ㅁ = 180 − $inner = $exterior',
            angles: ['$inner°', 'ㅁ', '', ''],
          ),
        );
      } else {
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 꼭짓점 B의 외각이 $exterior°일 때,\n'
                '이웃한 내각 ㅁ의 크기는? (단위: °)',
            answer: '$inner',
            explanation:
                '이웃한 내각 + 외각 = 180°\n'
                'ㅁ = 180 − $exterior = $inner',
            angles: ['ㅁ', '$exterior°', '', ''],
          ),
        );
      }
    }
    return out;
  }

  /// E-GEO-05 외각과 두 내각
  /// 한 내각(예: ∠A) + 다른 꼭짓점(B)의 외각 → 남은 내각 또는 다른 외각
  /// 관계: B의 외각 = ∠A + ∠C,  ∠B = 180 − (B의 외각)
  List<MathProblem> _generateElementaryExteriorWithTwoInteriors(int count) {
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      // 유효한 삼각형: A+C = extB, B = 180−extB
      var a = 25 + ((i * 8) % 55); // ∠A
      var extB = 70 + ((i * 11) % 70); // B에서의 외각
      if (extB <= a + 18) extB = a + 20 + (i % 20);
      if (extB >= 155) extB = 150;
      var c = extB - a; // ∠C
      if (c < 20) {
        c = 20;
        a = extB - c;
      }
      var b = 180 - extB; // ∠B
      if (a < 18 || b < 18 || c < 18) {
        a = 40 + (i % 15);
        c = 45 + (i % 20);
        extB = a + c;
        b = 180 - extB;
      }
      // C에서의 외각 = A+B
      final extC = a + b;

      final type = i % 4;
      if (type == 0) {
        // ∠A + B의 외각 → 남은 내각 ∠C
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 ∠A = $a° 이고,\n'
                '꼭짓점 B에서의 외각이 $extB°야.\n'
                '남은 내각 ∠C = ㅁ 의 크기는? (단위: °)',
            answer: '$c',
            explanation:
                'B의 외각 = 이웃하지 않은 두 내각 ∠A + ∠C\n'
                'ㅁ = ∠C = $extB − $a = $c\n'
                '(확인: ∠B = 180 − $extB = $b, '
                '∠A+∠B+∠C = $a+$b+$c = 180)',
            angles: ['', '$extB°', '$a°', 'ㅁ'],
          ),
        );
      } else if (type == 1) {
        // ∠A + B의 외각 → 이웃 내각 ∠B
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 ∠A = $a° 이고,\n'
                '꼭짓점 B에서의 외각이 $extB°야.\n'
                '이웃한 내각 ∠B = ㅁ 의 크기는? (단위: °)',
            answer: '$b',
            explanation:
                '이웃한 내각 + 외각 = 180°\n'
                'ㅁ = ∠B = 180 − $extB = $b\n'
                '(참고: ∠C = $extB − $a = $c)',
            angles: ['ㅁ', '$extB°', '$a°', ''],
          ),
        );
      } else if (type == 2) {
        // ∠A + B의 외각 → C에서의 외각
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 ∠A = $a° 이고,\n'
                '꼭짓점 B에서의 외각이 $extB°야.\n'
                '꼭짓점 C에서의 외각 ㅁ의 크기는? (단위: °)',
            answer: '$extC',
            explanation:
                '먼저 ∠C = B의 외각 − ∠A = $extB − $a = $c\n'
                '∠B = 180 − $extB = $b\n'
                'C의 외각 = ∠A + ∠B = $a + $b = $extC\n'
                '(또는 C의 외각 = 180 − ∠C = 180 − $c = $extC)',
            // 그림: 주어진 각만 표시, 구하는 외각은 문제의 ㅁ
            angles: ['', '$extB°', '$a°', '$c°'],
          ),
        );
      } else {
        // ∠C + B의 외각 → 남은 내각 ∠A (대칭)
        out.add(
          _exteriorAngleProblem(
            question:
                '그림에서 ∠C = $c° 이고,\n'
                '꼭짓점 B에서의 외각이 $extB°야.\n'
                '남은 내각 ∠A = ㅁ 의 크기는? (단위: °)',
            answer: '$a',
            explanation:
                'B의 외각 = ∠A + ∠C\n'
                'ㅁ = ∠A = $extB − $c = $a',
            angles: ['', '$extB°', 'ㅁ', '$c°'],
          ),
        );
      }
    }
    return out;
  }

  MathProblem _exteriorAngleProblem({
    required String question,
    required String answer,
    required String explanation,
    required List<String> angles,
  }) {
    return MathProblem(
      question: question,
      answer: answer,
      explanation: explanation,
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTriangleExterior,
        markedAngles: angles,
      ),
    );
  }

  List<MathProblem> _generateElementaryTrianglePossibleSide(
    int count, {
    bool? forcePossible,
  }) {
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final a = 4 + (i * 3) % 8;
      var b = 6 + (i * 5) % 9;
      if (a == b) b++;
      final low = (a - b).abs();
      final high = a + b;
      final askPossible = forcePossible ?? i.isEven;
      final askLargest = i % 3 != 0;
      final candidate = askPossible ? (askLargest ? high - 1 : low + 1) : high;
      final question = askPossible
          ? (askLargest
                ? '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 한 변으로 될 수 있는 가장 큰 자연수 길이는?'
                : '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 한 변으로 될 수 있는 가장 작은 자연수 길이는?')
          : '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 한 변이 몇 cm이면 두 변의 합과 같아져 삼각형이 될 수 없어?';
      final verdict = candidate > low && candidate < high;
      out.add(
        MathProblem(
          question: question,
          answer: '$candidate',
          explanation: verdict
              ? '삼각형이 되려면 ${low}cm보다 크고 ${high}cm보다 작아야 해.\n${_eun(candidate)} 이 범위 안에 있으므로 삼각형이 될 수 있어.'
              : '1. 가장 긴 변: □ = ${candidate}cm\n2. 나머지 두 변의 합: $a + $b = ${a + b}cm\n3. 삼각형이 되려면 가장 긴 변 < 나머지 두 변의 합이어야 해.\n${candidate} < ${_iga(a + b)} 아니므로 삼각형이 될 수 없어.',
          geometryExtras: GeometryDiagramExtras(
            kind: GeometryDiagramKind.elementaryTrianglePerimeter,
            markedSides: ['${a}cm', '${b}cm', '□'],
          ),
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateElementaryTriangleSideRange(int count) {
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final a = 4 + (i * 2) % 9;
      var b = 7 + (i * 4) % 8;
      if (a == b) b++;
      final low = (a - b).abs();
      final high = a + b;
      final askMin = i.isEven;
      out.add(
        MathProblem(
          question: askMin
              ? '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 변 x가 자연수일 때 가능한 가장 작은 값은?'
              : '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 변 x가 자연수일 때 가능한 가장 큰 값은?',
          answer: askMin ? '${low + 1}' : '${high - 1}',
          explanation: '나머지 변 x는 두 변의 차보다 크고 합보다 작아야 해.\n$low < x < $high',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateElementaryTriangleIntegerSideCount(int count) {
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final a = 4 + (i * 5) % 20;
      var b = 6 + (i * 7) % 20;
      if (a == b) b++;
      final low = (a - b).abs();
      final high = a + b;
      final countAnswer = high - low - 1;
      out.add(
        MathProblem(
          question: '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 변 x가 자연수일 때 가능한 x의 개수는?',
          answer: '$countAnswer',
          explanation:
              '$low < x < $high 이므로 가능한 자연수는 ${low + 1}부터 ${high - 1}까지 $countAnswer개야.',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateTriangleDetailed(String levelId, int count) {
    final pool = switch (levelId) {
      'M-GEO-58' => [
        _congruenceDiagramMc(
          question: '두 삼각형에서 세 변의 길이가 각각 같아. 알맞은 합동조건은?',
          answer: 1,
          options: const ['SSS', 'SAS', 'ASA', 'RHA'],
          explanation: '세 변이 각각 같으면 SSS 합동이야.',
          pattern: 'SSS',
          sides: const ['5', '6', '7', '5', '6', '7'],
        ),
        _congruenceDiagramMc(
          question: '두 변과 그 사이의 끼인각이 각각 같아. 알맞은 합동조건은?',
          answer: 2,
          options: const ['SSS', 'SAS', 'ASA', 'RHS'],
          explanation: '두 변과 끼인각이 같으면 SAS 합동이야.',
          pattern: 'SAS',
          sides: const ['6', '', '8', '6', '', '8'],
          angles: const ['50°', '', '', '50°', '', ''],
        ),
        _congruenceDiagramMc(
          question: '한 변과 그 양 끝각이 각각 같아. 알맞은 합동조건은?',
          answer: 3,
          options: const ['SSS', 'SAS', 'ASA', 'SSA'],
          explanation: '한 변과 그 양 끝각이 같으면 ASA 합동이야.',
          pattern: 'ASA',
          sides: const ['7', '', '', '7', '', ''],
          angles: const ['60°', '50°', '', '60°', '50°', ''],
        ),
      ],
      'M-GEO-08' => [
        _congruenceDiagramMc(
          question: '같은 표시가 된 변이 두 쌍이고, 끼인각이 같아. 합동조건은?',
          answer: 2,
          options: const ['SSS', 'SAS', 'ASA', 'AA'],
          explanation: '두 변과 그 사이의 각이 같으므로 SAS를 사용해.',
          pattern: 'SAS',
          sides: const ['·1', '', '·2', '·1', '', '·2'],
          angles: const ['45°', '', '', '45°', '', ''],
        ),
        _congruenceDiagramMc(
          question: '세 쌍의 대응변 길이가 모두 같게 표시돼 있어. 결론은?',
          answer: 1,
          options: const ['SSS 합동', 'SAS 합동', 'ASA 합동', '닮음만 가능'],
          explanation: '대응변 세 쌍이 모두 같으므로 SSS 합동이야.',
          pattern: 'SSS',
          sides: const ['·1', '·2', '·3', '·1', '·2', '·3'],
        ),
      ],
      'M-GEO-09' => [
        _congruenceDiagramMc(
          question: '같은 표시가 된 각이 두 쌍이고, 그 사이의 변이 같아. 합동조건은?',
          answer: 3,
          options: const ['SSS', 'SAS', 'ASA', 'RHS'],
          explanation: '한 변과 그 양 끝각이 같으므로 ASA 합동이야.',
          pattern: 'ASA',
          sides: const ['8', '', '', '8', '', ''],
          angles: const ['55°', '65°', '', '55°', '65°', ''],
        ),
        _congruenceDiagramMc(
          question: '각 두 쌍만 같다고 표시되어 있어. 합동이라고 할 수 있어?',
          answer: 2,
          options: const ['항상 합동', '닮음일 수 있지만 합동은 아님', 'SSS 합동', 'RHA 합동'],
          explanation: '각만 같으면 크기가 정해지지 않아 합동이 아니라 닮음만 판단할 수 있어.',
          pattern: 'AA',
          angles: const ['50°', '60°', '', '50°', '60°', ''],
        ),
      ],
      'M-GEO-59' => [
        _congruenceDiagramMc(
          question: '대응하는 두 변씩이 같아. SSS로 완성하려면 추가로 필요한 조건은?',
          answer: 1,
          options: const ['남은 대응변 한 쌍이 같다', '아무 각 하나가 같다', '넓이가 같다', '둘레가 같다'],
          explanation: 'SSS에는 대응변 세 쌍이 필요하므로 표시되지 않은 나머지 대응변 한 쌍을 채워.',
          pattern: 'SSS',
          sides: const ['·1', '·2', '', '·1', '·2', ''],
        ),
        _congruenceDiagramMc(
          question: '두 변이 각각 같지만 끼인각이 표시되지 않았어. SAS로 보이려면 추가로 필요한 조건은?',
          answer: 1,
          options: const ['그 두 변 사이의 각이 같다', '아무 각 하나가 같다', '둘레가 같다', '넓이가 같다'],
          explanation: 'SAS에서는 반드시 두 변 사이의 끼인각이 필요해.',
          pattern: 'SAS',
          sides: const ['6', '', '8', '6', '', '8'],
        ),
        _congruenceDiagramMc(
          question: '한 변과 한 각이 같아. ASA로 보이려면 추가로 필요한 조건은?',
          answer: 2,
          options: const ['아무 변 하나', '그 변의 다른 끝각', '넓이', '외심'],
          explanation: 'ASA는 한 변과 그 양 끝각이 필요해.',
          pattern: 'ASA',
          sides: const ['7', '', '', '7', '', ''],
          angles: const ['60°', '', '', '60°', '', ''],
        ),
        _congruenceDiagramMc(
          question: '한 변의 양 끝각이 각각 같아. ASA로 완성하려면 추가로 필요한 조건은?',
          answer: 3,
          options: const ['아무 변 한 쌍', '두 삼각형의 넓이', '두 각 사이의 대응변', '두 삼각형의 둘레'],
          explanation: 'ASA에는 두 대응각 사이에 놓인 대응변 한 쌍이 필요해.',
          pattern: 'ASA',
          angles: const ['50°', '60°', '', '50°', '60°', ''],
        ),
      ],
      'M-GEO-60' => _notCongruentPool(),
      'M-GEO-61' => _rightTriangleCongruencePool(),
      'M-GEO-15' => [for (var i = 0; i < count; i++) _hypotenuseTouchProblem()],
      'M-GEO-14' => const <MathProblem>[],
      'M-GEO-16' => const <MathProblem>[],
      'M-GEO-17' => const <MathProblem>[],
      // 2단계: 이등변~닮음 — 유형 생성기(숫자·조건 변형, 단순 복붙 반복 금지)
      'M-GEO-18' => [
        for (var i = 0; i < count; i++) _isoscelesEqualSidesProblem(),
      ],
      'M-GEO-19' => [
        for (var i = 0; i < count; i++) _isoscelesEqualAnglesProblem(),
      ],
      'M-GEO-20' => [
        for (var i = 0; i < count; i++) _isoscelesAngleCalcProblem(),
      ],
      'M-GEO-21' => [for (var i = 0; i < count; i++) _isoscelesJudgeProblem()],
      'M-GEO-22' => _buildUnique(count, levelId, _circumcenterDefProblem),
      'M-GEO-23' => _buildUnique(count, levelId, _circumcenterPositionProblem),
      'M-GEO-24' => _buildUnique(count, levelId, _circumcenterRadiusProblem),
      'M-GEO-25' => _buildUnique(
        count,
        levelId,
        _circumcenterRightTriangleProblem,
      ),
      'M-GEO-26' => _buildUnique(count, levelId, _centralInscribedAngleProblem),
      'M-GEO-27' => [for (var i = 0; i < count; i++) _incenterDefProblem()],
      'M-GEO-28' => [
        for (var i = 0; i < count; i++) _incenterDistanceProblem(),
      ],
      'M-GEO-29' => [
        for (var i = 0; i < count; i++) _incenterAngleCalcProblem(),
      ],
      'M-GEO-30' => [for (var i = 0; i < count; i++) _centroidProblem()],
      'M-GEO-31' => [for (var i = 0; i < count; i++) _midsegmentProblem()],
      'M-GEO-32' => [for (var i = 0; i < count; i++) _triangleAreaProblem()],
      'M-GEO-34' => [
        for (var i = 0; i < count; i++) _pythagoreanLengthProblem(),
      ],
      'M-GEO-35' => [
        for (var i = 0; i < count; i++) _pythagoreanConverseProblem(),
      ],
      'M-GEO-67' => [for (var i = 0; i < count; i++) _pythagoreanRootProblem()],
      'M-GEO-36' => [
        for (var i = 0; i < count; i++) _specialRightTriangleProblem(),
      ],
      'M-GEO-37' => [
        for (var i = 0; i < count; i++) _trigRatioIdentifyProblem(),
      ],
      'M-GEO-38' => _buildUnique(count, levelId, _trigLengthProblem),
      'M-GEO-39' => _buildUnique(count, levelId, _similarityConditionProblem),
      'M-GEO-40' => _buildUnique(count, levelId, _similarityLengthProblem),
      'M-GEO-11' => const <MathProblem>[],
      _ => _congruencePool(),
    };
    // 생성기 경로는 이미 count개, 고정 풀만 순환
    if (pool.length >= count &&
        (levelId.startsWith('M-GEO-1') ||
            levelId.startsWith('M-GEO-2') ||
            levelId.startsWith('M-GEO-3') ||
            levelId.startsWith('M-GEO-4'))) {
      // 18~40 생성기는 정확히 count (또는 부족 시 중복 최소화)
      final n = int.tryParse(levelId.substring(6)) ?? 0;
      if (n == 15 || (n >= 18 && n <= 40 && n != 33)) {
        return pool;
      }
    }
    return _cyclePool(count, levelId, pool);
  }

  /// 유형 생성기로 [count]개 문항 (문항 stem 중복 최소화)
  List<MathProblem> _buildUnique(
    int count,
    String levelId,
    MathProblem Function() make,
  ) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;
    var sameTypeRetries = 0;
    while (out.length < count && attempts < count * 100) {
      attempts++;
      final cursorBefore = _typeCursor;
      final p = make();
      final key = p.question.split('\n').first;
      if (seen.add(key)) {
        out.add(p);
        sameTypeRetries = 0;
      } else if (sameTypeRetries < 20) {
        // 중복이면 같은 유형을 새 숫자로 다시 뽑아 유형 순서가 밀리지 않게 한다.
        _typeCursor = cursorBefore;
        sameTypeRetries++;
      } else {
        sameTypeRetries = 0;
      }
    }
    // 부족하면 허용 중복으로 채움
    while (out.length < count) {
      out.add(make());
    }
    return out;
  }

  /// M-GEO-60 합동이 아닌 경우 — 4개 핵심 유형, 8개 반복 문항
  List<MathProblem> _notCongruentPool() => [
    _congruenceDiagramMc(
      question: '다음 중 삼각형의 합동조건이 아닌 것은?',
      answer: 4,
      options: const ['SSS', 'SAS', 'ASA', 'AAA'],
      explanation: 'AAA(세 각)는 모양만 같고 크기가 달라질 수 있어 합동조건이 아니야.',
      pattern: 'AAA',
      angles: const ['60°', '50°', '70°', '60°', '50°', '70°'],
    ),
    _congruenceDiagramMc(
      question: '두 변의 길이와 끼인각이 아닌 한 각만 같을 때, 항상 합동이라고 할 수 있어?',
      answer: 2,
      options: const ['항상 합동', '항상은 아니다', 'SSS로 합동', 'ASA로 합동'],
      explanation: 'SSA(두 변+끼인각 아닌 각)는 삼각형이 두 가지로 그려질 수 있어 합동조건이 아니야.',
      pattern: 'SSA',
      sides: const ['7', '', '10', '7', '', '10'],
      angles: const ['', '30°', '', '', '30°', ''],
    ),
    _congruenceDiagramMc(
      question: '각 두 쌍만 같을 때(세 번째 각은 표시 없음), 두 삼각형은 합동이야?',
      answer: 2,
      options: const ['항상 합동', '합동이라고 단정할 수 없다', 'SSS 합동', 'RHS 합동'],
      explanation: 'AA(각 두 쌍)는 크기가 정해지지 않아 닮음은 판단할 수 있지만 합동이라고 단정할 수 없어.',
      pattern: 'AA',
      angles: const ['50°', '60°', '', '50°', '60°', ''],
    ),
    _congruenceDiagramMc(
      question: '두 변의 길이는 같지만 끼인각의 크기가 달라. 합동이야?',
      answer: 2,
      options: const ['항상 합동', '합동이 아니다', 'SSS 합동', 'ASA 합동'],
      explanation: 'SAS는 두 변과 그 사이 끼인각이 모두 같아야 해. 끼인각이 다르면 합동이 아니야.',
      pattern: 'SAS',
      sides: const ['6', '', '8', '6', '', '8'],
      angles: const ['50°', '', '', '70°', '', ''],
    ),
    _congruenceDiagramMc(
      question: '대응하는 두 변만 같고 각 정보가 없어. 합동이라고 할 수 있어?',
      answer: 2,
      options: const ['항상 합동', '합동이라고 단정할 수 없다', 'ASA 합동', 'RHA 합동'],
      explanation: '변 두 개만으로는 삼각형의 크기·모양이 정해지지 않아 합동이라고 단정할 수 없어.',
      pattern: 'SAS',
      sides: const ['5', '', '7', '5', '', '7'],
    ),
    _congruenceDiagramMc(
      question: '세 각의 크기 비율만 같고(닮음), 변의 길이는 달라. 합동이야?',
      answer: 2,
      options: const ['항상 합동', '닮음이지 합동은 아님', 'SSS 합동', 'SAS 합동'],
      explanation: '각만 같으면 닮음이지만, 변의 길이가 다르면 크기가 달라 합동이 아니야.',
      pattern: 'AA',
      sides: const ['3', '4', '5', '6', '8', '10'],
      angles: const ['37°', '53°', '', '37°', '53°', ''],
    ),
    _congruenceDiagramMc(
      question: '다음 중 합동조건으로 쓸 수 없는 것은?',
      answer: 3,
      options: const ['세 변의 길이', '두 변과 끼인각', '두 변과 끼인각이 아닌 각', '한 변과 양 끝각'],
      explanation: '「두 변과 끼인각이 아닌 각」(SSA)은 일반 삼각형의 합동조건이 아니야.',
      pattern: 'SSA',
      sides: const ['8', '', '11', '8', '', '11'],
      angles: const ['', '40°', '', '', '40°', ''],
    ),
    _congruenceDiagramMc(
      question: '한 변의 길이만 같고, 양 끝각 중 하나만 같아. ASA 합동이라 할 수 있어?',
      answer: 2,
      options: const ['항상 ASA 합동', '합동이라고 단정할 수 없다', 'SSS 합동', 'AAA 합동'],
      explanation: 'ASA는 한 변과 그 양 끝각이 모두 같아야 해. 한 각만 같으면 합동이라고 단정할 수 없어.',
      pattern: 'ASA',
      sides: const ['9', '', '', '9', '', ''],
      angles: const ['55°', '', '', '55°', '48°', ''],
    ),
  ];

  /// M-GEO-61 직각삼각형의 합동 — 4개 핵심 유형, 10개 반복 문항
  List<MathProblem> _rightTriangleCongruencePool() => [
    _congruenceDiagramMc(
      question: '빗변과 한 직각변의 길이가 각각 같아. 합동조건은?',
      answer: 1,
      options: const ['RHS', 'RHA', 'SAS', 'AAA'],
      explanation: '직각(R) + 빗변(H) + 한 변(S)이 같으면 RHS 합동이야.',
      pattern: 'RHS',
      sides: const ['6', '10', '', '6', '10', ''],
      angles: const ['90°', '', '', '90°', '', ''],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '빗변과 한 예각의 크기가 각각 같아. 합동조건은?',
      answer: 2,
      options: const ['RHS', 'RHA', 'SAS', 'ASA'],
      explanation: '직각삼각형에서 빗변(H)과 한 예각(A)이 같으면 RHA 합동이야.',
      pattern: 'RHA',
      sides: const ['', '10', '', '', '10', ''],
      angles: const ['90°', '', '35°', '90°', '', '35°'],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '빗변과 한 직각변이 각각 같아. 두 삼각형은 합동이야?',
      answer: 2,
      options: const ['RHA로 합동', 'RHS로 합동', '합동 아님', 'SSS로만 가능'],
      explanation: '빗변과 한 직각변이 같으면 나머지 변도 정해져 RHS로 합동이야.',
      pattern: 'RHS',
      sides: const ['5', '13', '', '5', '13', ''],
      angles: const ['90°', '', '', '90°', '', ''],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '빗변과 한 예각이 각각 같아. 두 삼각형은 합동이야?',
      answer: 1,
      options: const ['RHA로 합동', 'RHS로 합동', '합동 아님', '닮음만 가능'],
      explanation: '빗변과 한 예각이 같으면 나머지 예각도 같아져 RHA로 합동이야.',
      pattern: 'RHA',
      sides: const ['', '12', '', '', '12', ''],
      angles: const ['90°', '', '40°', '90°', '', '40°'],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: 'RHS 합동을 보이기 위해 반드시 필요한 조건은?',
      answer: 1,
      options: const ['빗변과 한 직각변', '두 예각', '넓이와 둘레', '한 예각과 변 아무거나'],
      explanation: 'RHS = Right angle(직각) + Hypotenuse(빗변) + Side(한 직각변).',
      pattern: 'RHS',
      sides: const ['8', '10', '', '8', '10', ''],
      angles: const ['90°', '', '', '90°', '', ''],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: 'RHA 합동을 보이기 위해 반드시 필요한 조건은?',
      answer: 2,
      options: const ['두 직각변', '빗변과 한 예각', '한 직각변과 한 예각', '세 변'],
      explanation: 'RHA = Right angle + Hypotenuse + Acute angle(한 예각).',
      pattern: 'RHA',
      sides: const ['', '15', '', '', '15', ''],
      angles: const ['90°', '', '50°', '90°', '', '50°'],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '빗변은 같지만 직각변의 길이가 달라. RHS 합동이야?',
      answer: 2,
      options: const ['RHS로 합동', 'RHA로 합동', '합동이 아니다', 'ASA로 합동'],
      explanation: 'RHS는 빗변과 대응하는 한 직각변이 모두 같아야 해.',
      pattern: 'RHS',
      sides: const ['6', '10', '', '8', '10', ''],
      angles: const ['90°', '', '', '90°', '', ''],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '빗변의 길이는 같지만 한 예각이 30°, 45°로 달라. 두 직각삼각형은 합동일까?',
      answer: 3,
      options: const ['RHA로 합동', 'RHS로 합동', '합동이 아니다', 'SSS로 합동'],
      explanation:
          'RHA 합동은 빗변과 한 예각이 둘 다 같아야 해. 예각이 30°와 45°로 다르니까 합동이 아니야.',
      pattern: 'RHA',
      sides: const ['', '10', '', '', '10', ''],
      angles: const ['90°', '', '30°', '90°', '', '45°'],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '직각과 한 예각만 각각 같아(변 정보 없음). 합동이라고 할 수 있어?',
      answer: 2,
      options: const ['항상 합동', '합동이라고 단정할 수 없다', 'RHS 합동', 'RHA 합동'],
      explanation: '각만 같으면 모양은 같지만 크기가 달라질 수 있어 합동이라고 단정할 수 없어.',
      pattern: 'AA',
      sides: const ['', '', '', '', '', ''],
      angles: const ['90°', '', '35°', '90°', '', '35°'],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
    _congruenceDiagramMc(
      question: '직각삼각형의 합동조건이 아닌 것은?',
      answer: 4,
      options: const ['RHS', 'RHA', 'SAS', 'AA(예각 두 쌍)'],
      explanation: 'AA(각만)는 직각삼각형에서도 합동조건이 아니라 닮음만 판단해.',
      pattern: 'AA',
      angles: const ['90°', '', '40°', '90°', '', '40°'],
      kind: GeometryDiagramKind.rightTriangleCongruence,
    ),
  ];

  List<MathProblem> _generateExtendedMiddleGeometry(String levelId, int count) {
    switch (levelId) {
      case 'M-GEO-49':
        return _buildBalancedCircleInscribed(count);
      case 'M-GEO-74':
        return _buildUnique(count, levelId, _similarityRatioProblem);
      case 'M-GEO-75':
        return _buildUnique(count, levelId, _parallelSegmentRatioProblem);
      case 'M-GEO-76':
        return _buildUnique(count, levelId, _centroidAreaProblem);
    }
    final out = <MathProblem>[];
    final seen = <String>{};
    if (levelId == 'M-GEO-45' && count > 0) {
      for (final p in _diagonalComparison().take(count)) {
        out.add(p);
        seen.add(p.question);
      }
    }
    var sectorIndex = 0;
    var attempts = 0;
    while (out.length < count && attempts < count * 80) {
      attempts++;
      final problem = switch (levelId) {
        'M-GEO-41' => _polygonAngleProblem(),
        'M-GEO-42' => _parallelogramPropertyProblem(),
        'M-GEO-43' => _parallelogramConditionProblem(),
        'M-GEO-44' => _specialQuadrilateralProblem(),
        'M-GEO-45' => _quadrilateralDiagonalProblem(),
        'M-GEO-46' => _quadrilateralAreaProblem(),
        'M-GEO-47' => _circleChordProblem(),
        'M-GEO-48' => _circleTangentRadiusProblem(),
        'M-GEO-50' => _cyclicQuadrilateralProblem(),
        'M-GEO-51' => _tangentLengthProblem(),
        'M-GEO-52' => _prismSurfaceProblem(),
        'M-GEO-53' => _prismVolumeProblem(),
        'M-GEO-54' => _pyramidVolumeProblem(),
        'M-GEO-55' => _cylinderConeProblem(),
        'M-GEO-56' => _sphereProblem(),
        'M-GEO-57' => _netOfSolidProblem(),
        'M-GEO-62' => _regularPolyhedronProblem(),
        'M-GEO-63' => _solidOfRevolutionProblem(),
        // 원·부채꼴은 유형이 고르게 섞여야 16문항 세트에서도
        // 같은 발문만 우연히 몰리지 않아. 수치와 보기 순서는 계속 랜덤으로 뽑고,
        // 유형만 순환시켜 최소한의 유형 다양성을 보장해.
        'M-GEO-64' => _sectorProblem(modeOverride: sectorIndex++ % 10),
        'M-GEO-65' => _polygonDiagonalProblem(),
        'M-GEO-66' => _circlePartNameProblem(),
        'M-GEO-68' => _polyhedronStructureProblem(),
        'M-GEO-69' => _sectorPropertyProblem(),
        'M-GEO-70' => _shadedCircleProblem(),
        'M-GEO-71' => _coneNetFrustumProblem(),
        'M-GEO-72' => _sphereCylinderProblem(),
        'M-GEO-73' => _regularPolygonAngleProblem(),
        'M-GEO-77' => _specialTrigValueProblem(),
        'M-GEO-78' => _trigApplicationProblem(),
        'M-GEO-79' => _chordLengthProblem(),
        'M-GEO-80' => _quadConditionAreaProblem(),
        'M-GEO-81' => _circumIncenterTogetherProblem(),
        _ => _polygonAngleProblem(),
      };
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  /// M-GEO-66. 그림의 노란 부분을 보고 이름을 고른다. 보기 1번이 정답.
  MathProblem _circlePartNameProblem() {
    const bank =
        <
          ({
            String mode,
            String name,
            List<String> distractors,
            String stem,
            String explanation,
          })
        >[
          (
            mode: 'partChord',
            name: '현',
            distractors: ['할선', '호', '지름'],
            stem: '그림에서 노란색으로 표시된 곧은 선분의 이름은?',
            explanation:
                '노란색 곧은 선분은 원 위의 두 점을 이은 현이야. 원 밖까지 이어진 직선은 할선이고, 굽은 조각은 호야. 중심을 지나는 현은 지름이야.',
          ),
          (
            mode: 'partChord',
            name: '현',
            distractors: ['할선', '호', '지름'],
            stem: '원 위의 두 점을 곧게 이은 노란 부분의 이름은?',
            explanation:
                '노란색 곧은 선분은 원 위의 두 점을 이은 현이야. 원 밖까지 이어진 직선은 할선이고, 굽은 조각은 호야. 중심을 지나는 현은 지름이야.',
          ),
          (
            mode: 'partChord',
            name: '현',
            distractors: ['할선', '호', '지름'],
            stem: '양 끝이 원 위에 있는 노란 선분의 이름은?',
            explanation:
                '노란색 곧은 선분은 원 위의 두 점을 이은 현이야. 원 밖까지 이어진 직선은 할선이고, 굽은 조각은 호야. 중심을 지나는 현은 지름이야.',
          ),
          (
            mode: 'partChord',
            name: '현',
            distractors: ['할선', '호', '지름'],
            stem: '원 안을 가로지르는 노란 선분의 이름은?',
            explanation:
                '노란색 곧은 선분은 원 위의 두 점을 이은 현이야. 원 밖까지 이어진 직선은 할선이고, 굽은 조각은 호야. 중심을 지나는 현은 지름이야.',
          ),
          (
            mode: 'partArc',
            name: '호',
            distractors: ['현', '원주', '활꼴'],
            stem: '그림에서 노란색으로 칠한 굽은 조각의 이름은?',
            explanation:
                '노란색 굽은 조각은 원 위 두 점 사이의 호야. 테두리 전체는 원주이고, 곧은 선분은 현이며, 현과 호 사이의 면은 활꼴이야.',
          ),
          (
            mode: 'partArc',
            name: '호',
            distractors: ['현', '원주', '활꼴'],
            stem: '원 위의 두 점 사이, 테두리를 따라간 노란 부분의 이름은?',
            explanation:
                '노란색 굽은 조각은 원 위 두 점 사이의 호야. 테두리 전체는 원주이고, 곧은 선분은 현이며, 현과 호 사이의 면은 활꼴이야.',
          ),
          (
            mode: 'partArc',
            name: '호',
            distractors: ['현', '원주', '활꼴'],
            stem: '테두리의 일부만 노랗게 표시된 부분의 이름은?',
            explanation:
                '노란색 굽은 조각은 원 위 두 점 사이의 호야. 테두리 전체는 원주이고, 곧은 선분은 현이며, 현과 호 사이의 면은 활꼴이야.',
          ),
          (
            mode: 'partArc',
            name: '호',
            distractors: ['현', '원주', '활꼴'],
            stem: '두 점 사이의 굽은 길을 노랗게 표시했어. 이 부분의 이름은?',
            explanation:
                '노란색 굽은 조각은 원 위 두 점 사이의 호야. 테두리 전체는 원주이고, 곧은 선분은 현이며, 현과 호 사이의 면은 활꼴이야.',
          ),
          (
            mode: 'partSecant',
            name: '할선',
            distractors: ['현', '접선', '지름'],
            stem: '원을 두 점에서 만나며 밖으로 이어진 노란 직선의 이름은?',
            explanation:
                '노란색 직선은 원과 두 점에서 만나 밖으로 이어진 할선이야. 원 안에 남은 선분은 현이고, 한 점에서만 만나는 직선은 접선이야.',
          ),
          (
            mode: 'partSecant',
            name: '할선',
            distractors: ['현', '접선', '지름'],
            stem: '원 밖 양쪽까지 곧게 뻗은 노란 선의 이름은?',
            explanation:
                '노란색 직선은 원과 두 점에서 만나 밖으로 이어진 할선이야. 원 안에 남은 선분은 현이고, 한 점에서만 만나는 직선은 접선이야.',
          ),
          (
            mode: 'partSecant',
            name: '할선',
            distractors: ['현', '접선', '지름'],
            stem: '원을 뚫고 지나가 두 번 만나는 노란 직선의 이름은?',
            explanation:
                '노란색 직선은 원과 두 점에서 만나 밖으로 이어진 할선이야. 원 안에 남은 선분은 현이고, 한 점에서만 만나는 직선은 접선이야.',
          ),
          (
            mode: 'partSecant',
            name: '할선',
            distractors: ['현', '접선', '지름'],
            stem: '원 안의 선분에서 양쪽으로 더 그어진 노란 직선의 이름은?',
            explanation:
                '노란색 직선은 원과 두 점에서 만나 밖으로 이어진 할선이야. 원 안에 남은 선분은 현이고, 한 점에서만 만나는 직선은 접선이야.',
          ),
          (
            mode: 'partSegment',
            name: '활꼴',
            distractors: ['부채꼴', '호', '현'],
            stem: '곧은 선분과 굽은 조각 사이가 노랗게 칠해진 영역의 이름은?',
            explanation:
                '노란색으로 칠해진 면은 현과 호로 둘러싸인 활꼴이야. 중심을 포함하는 조각은 부채꼴이고, 선만 보면 현 또는 호야.',
          ),
          (
            mode: 'partSegment',
            name: '활꼴',
            distractors: ['부채꼴', '호', '현'],
            stem: '그림에서 색이 채워진 조각 영역의 이름은?',
            explanation:
                '노란색으로 칠해진 면은 현과 호로 둘러싸인 활꼴이야. 중심을 포함하는 조각은 부채꼴이고, 선만 보면 현 또는 호야.',
          ),
          (
            mode: 'partSegment',
            name: '활꼴',
            distractors: ['부채꼴', '호', '현'],
            stem: '테두리 조각과 곧은 선분이 함께 가둔 노란 면의 이름은?',
            explanation:
                '노란색으로 칠해진 면은 현과 호로 둘러싸인 활꼴이야. 중심을 포함하는 조각은 부채꼴이고, 선만 보면 현 또는 호야.',
          ),
          (
            mode: 'partSegment',
            name: '활꼴',
            distractors: ['부채꼴', '호', '현'],
            stem: '중심을 포함하지 않고 한쪽이 칠해진 영역의 이름은?',
            explanation:
                '노란색으로 칠해진 면은 현과 호로 둘러싸인 활꼴이야. 중심을 포함하는 조각은 부채꼴이고, 선만 보면 현 또는 호야.',
          ),
          (
            mode: 'partCircumference',
            name: '원주',
            distractors: ['원주각', '호', '반지름'],
            stem: '그림에서 노랗게 칠한 굽은 테두리 전체의 이름은?',
            explanation:
                '노란색 굽은 선 전체는 원주야. 그중 한 조각은 호이고, 꼭짓점이 원 위에 있는 각은 원주각이야. 원의 중심에서 테두리까지의 선분은 반지름이야.',
          ),
          (
            mode: 'partCircumference',
            name: '원주',
            distractors: ['원주각', '호', '반지름'],
            stem: '한 바퀴를 도는 노란 선의 이름은?',
            explanation:
                '노란색 굽은 선 전체는 원주야. 그중 한 조각은 호이고, 꼭짓점이 원 위에 있는 각은 원주각이야. 원의 중심에서 테두리까지의 선분은 반지름이야.',
          ),
          (
            mode: 'partCircumference',
            name: '원주',
            distractors: ['원주각', '호', '반지름'],
            stem: '원의 가장자리 곡선 전체의 이름은?',
            explanation:
                '노란색 굽은 선 전체는 원주야. 그중 한 조각은 호이고, 꼭짓점이 원 위에 있는 각은 원주각이야. 원의 중심에서 테두리까지의 선분은 반지름이야.',
          ),
          (
            mode: 'partCircumference',
            name: '원주',
            distractors: ['원주각', '호', '반지름'],
            stem: '컴퍼스가 그린 둥근 선 전체의 이름은?',
            explanation:
                '노란색 굽은 선 전체는 원주야. 그중 한 조각은 호이고, 꼭짓점이 원 위에 있는 각은 원주각이야. 원의 중심에서 테두리까지의 선분은 반지름이야.',
          ),
          (
            mode: 'partInscribed',
            name: '원주각',
            distractors: ['중심각', '원주', '호'],
            stem: '꼭짓점이 원 위에 있는 노란 각의 이름은?',
            explanation:
                '노란색 각은 꼭짓점이 원 위에 있는 원주각이야. 꼭짓점이 중심에 있으면 중심각이야. 굽은 테두리 전체는 원주이고, 테두리의 조각은 호야.',
          ),
          (
            mode: 'partInscribed',
            name: '원주각',
            distractors: ['중심각', '원주', '호'],
            stem: '원 위의 점에서 두 선분이 만나 생긴 각의 이름은?',
            explanation:
                '노란색 각은 꼭짓점이 원 위에 있는 원주각이야. 꼭짓점이 중심에 있으면 중심각이야. 굽은 테두리 전체는 원주이고, 테두리의 조각은 호야.',
          ),
          (
            mode: 'partInscribed',
            name: '원주각',
            distractors: ['중심각', '원주', '호'],
            stem: '그림에서 노란 곡선으로 표시된 각의 이름은?',
            explanation:
                '노란색 각은 꼭짓점이 원 위에 있는 원주각이야. 꼭짓점이 중심에 있으면 중심각이야. 굽은 테두리 전체는 원주이고, 테두리의 조각은 호야.',
          ),
          (
            mode: 'partInscribed',
            name: '원주각',
            distractors: ['중심각', '원주', '호'],
            stem: '중심이 아닌, 원 위의 점이 꼭짓점인 각의 이름은?',
            explanation:
                '노란색 각은 꼭짓점이 원 위에 있는 원주각이야. 꼭짓점이 중심에 있으면 중심각이야. 굽은 테두리 전체는 원주이고, 테두리의 조각은 호야.',
          ),
        ];
    final item = bank[_takeType(bank.length)];
    final options = _textOptions(item.name, item.distractors);
    return _diagramMc(
      question: item.stem,
      answer: 1,
      explanation: item.explanation,
      options: options,
      kind: GeometryDiagramKind.middleCircleProperty,
      labels: [item.mode],
    );
  }

  // ══════════════════════════════════════════════════════════
  // 3단계: 사각형·원·입체 — 시험 빈출 유형만 (억지 확장 금지)
  // ══════════════════════════════════════════════════════════

  /// M-GEO-41 다각형 내각·외각 (빈출 3유형)
  MathProblem _polygonAngleProblem() {
    final ns = [3, 4, 5, 6, 8, 9, 10, 12, 15, 18, 20, 24, 30, 36];
    final n = ns[_random.nextInt(ns.length)];
    final innerSum = (n - 2) * 180;
    final oneExt = 360 ~/ n; // 정n각형만 정수
    final t = _random.nextInt(9);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '$n각형의 내각의 합은?',
          answer: 1,
          options: _numberOptions(innerSum, unit: '°'),
          explanation: '(n−2)×180° = ($n−2)×180=$innerSum°.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['polygon', '$n'],
        );
      case 1:
        return _diagramMc(
          question: '정$n각형의 한 외각의 크기는?',
          answer: 1,
          options: _numberOptions(oneExt, unit: '°'),
          explanation: '정다각형 한 외각 = 360°÷n = 360÷$n=$oneExt°.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['polygon', '$n'],
        );
      default:
        if (t == 3) {
          return _diagramMc(
            question: '내각의 합이 $innerSum°인 다각형은 몇 각형일까?',
            answer: 1,
            options: _numberOptions(n, unit: '각형'),
            explanation: '내각합=(n−2)×180°이므로 n−2=$innerSum÷180=${n - 2}, n=${_iya(n)}.',
            kind: GeometryDiagramKind.middleQuadrilateral,
            labels: ['polygon', '$n'],
          );
        }
        if (t == 4) {
          return _diagramMc(
            question: '다각형의 외각을 한 바퀴씩 모두 더한 값으로 옳은 것은?',
            answer: 1,
            options: _textOptions('항상 360°', [
              '변의 개수에 따라 달라져',
              '항상 180°',
              '내각의 합과 같아',
            ]),
            explanation: '각 꼭짓점에서 같은 방향으로 한 바퀴 돌면 외각의 합은 항상 360°야.',
            kind: GeometryDiagramKind.middleQuadrilateral,
            labels: ['polygon', '$n'],
          );
        }
        if (t == 5) {
          final a = 35 + _random.nextInt(35);
          final b = 45 + _random.nextInt(35);
          final exterior = a + b;
          return _diagramMc(
            question: '삼각형의 두 내각이 $a°와 $b°일 때, 나머지 꼭짓점의 외각은?',
            answer: 1,
            options: _numberOptions(exterior, unit: '°'),
            explanation: '삼각형의 외각은 이웃하지 않는 두 내각의 합이야. $a+$b=$exterior°야.',
            kind: GeometryDiagramKind.middleQuadrilateral,
            labels: ['triangleExterior'],
          );
        }
        if (t == 6) {
          final inner = 180 - oneExt;
          return _diagramMc(
            question: '한 내각이 $inner°인 정다각형은 몇 각형일까?',
            answer: 1,
            options: _numberOptions(n, unit: '각형'),
            explanation: '한 외각은 180−$inner=$oneExt°야. 360÷$oneExt=$n이므로 정$n각형이야.',
            kind: GeometryDiagramKind.middleQuadrilateral,
            labels: ['polygon', '$n'],
          );
        }
        if (t == 7) {
          const outer = 180 ~/ 4;
          final ratioN = 360 ~/ outer;
          return _diagramMc(
            question: '정다각형의 한 내각과 한 외각의 비가 3:1일 때 몇 각형일까?',
            answer: 1,
            options: _numberOptions(ratioN, unit: '각형'),
            explanation: '내각+외각=180°야. 3:1에서 외각은 45°, 360÷45=${_iya(ratioN)}.',
            kind: GeometryDiagramKind.middleQuadrilateral,
            labels: ['polygon', '$ratioN'],
          );
        }
        final a = 100 + _random.nextInt(8);
        final b = 105 + _random.nextInt(8);
        final c = 110 + _random.nextInt(8);
        final d = 115 + _random.nextInt(8);
        final missing = 540 - a - b - c - d;
        return _diagramMc(
          question: '오각형의 네 내각이 $a°, $b°, $c°, $d°일 때 나머지 한 내각은?',
          answer: 1,
          options: _numberOptions(missing, unit: '°'),
          explanation:
              '오각형 내각합은 540°야. 네 각의 합은 ${a + b + c + d}°이므로 $missing°가 남아.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['polygon', 'pentagon'],
        );
    }
  }

  /// M-GEO-42 평행사변형 성질 (빈출: 대변·대각·동측내각)
  MathProblem _parallelogramPropertyProblem() {
    final a = 4 + _random.nextInt(12);
    final b = 4 + _random.nextInt(12);
    final angle = 50 + _random.nextInt(70); // 50~119
    final t = _random.nextInt(4);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '평행사변형 ABCD에서 AB=$a, BC=${_iya(b)}. CD의 길이는?',
          answer: 1,
          options: _numberOptions(a),
          explanation: '대변의 길이가 같으므로 CD=AB=$a.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
          markedSides: ['$a', '$b'],
        );
      case 1:
        return _diagramMc(
          question: '평행사변형 ABCD에서 ∠A=${angle}°야. ∠C의 크기는?',
          answer: 1,
          options: _numberOptions(angle, unit: '°'),
          explanation: '대각(마주 보는 각)의 크기가 같으므로 ∠C=∠A=${angle}°.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
        );
      case 2:
        final adj = 180 - angle;
        return _diagramMc(
          question: '평행사변형 ABCD에서 ∠A=${angle}°야. ∠B의 크기는?',
          answer: 1,
          options: _numberOptions(adj, unit: '°'),
          explanation: '동측 내각(이웃한 각)의 합은 180° → ∠B=180−$angle=$adj°.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
        );
      default:
        return _diagramMc(
          question: '평행사변형에서 항상 성립하는 것은?',
          answer: 1,
          options: _textOptions('대각선이 서로를 이등분한다', [
            '대각선이 항상 같다',
            '대각선이 항상 수직이다',
            '네 각이 모두 직각이다',
            '네 변이 모두 같다',
          ]),
          explanation:
              '평행사변형의 기본 성질: 대변 평행·등, 대각 등, 동측내각 보각, 대각선 이등분. '
              '대각선 같음·수직은 특수 사각형 조건.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
        );
    }
  }

  /// M-GEO-43 평행사변형 조건 (충분·불충분)
  MathProblem _parallelogramConditionProblem() {
    final t = _random.nextInt(3);
    switch (t) {
      case 0:
        final correctOptions = [
          '두 쌍의 대변이 각각 평행하다',
          '두 쌍의 대변의 길이가 각각 같다',
          '대각선이 서로를 이등분한다',
          '한 쌍의 대변이 평행하고 그 길이가 같다',
        ];
        final answerText =
            correctOptions[_random.nextInt(correctOptions.length)];
        return _diagramMc(
          question: '다음 중 평행사변형이 되는 조건으로 알맞은 것은?',
          answer: 1,
          options: _textOptions(answerText, [
            '한 각의 크기만 주어진다',
            '두 대각선의 길이만 같다',
            '네 변 중 한 변만 길이가 같다',
            '이웃한 두 각이 같다',
          ]),
          explanation: '$answerText → 평행사변형의 대표 충분조건이야.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['condition'],
        );
      case 1:
        return _diagramMc(
          question: '다음 중 평행사변형이라고 단정할 수 없는 것은?',
          answer: 1,
          options: _textOptions('두 대각선의 길이만 같다', [
            '두 쌍의 대변이 각각 평행하다',
            '대각선이 서로를 이등분한다',
            '두 쌍의 대변의 길이가 각각 같다',
            '한 쌍의 대변이 평행하고 길이가 같다',
          ]),
          explanation:
              '대각선 길이만 같음 → 직사각형 후보일 수 있으나 평행사변형 충분조건은 아님. '
              '(직사각형은 평행사변형+직각)',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['condition'],
        );
      default:
        return _diagramMc(
          question: '사각형 ABCD에서 AC, BD가 중점 M에서 만난다. AM=MC, BM=MD이면?',
          answer: 1,
          options: _textOptions('ABCD는 평행사변형이다', [
            '반드시 직사각형이다',
            '반드시 마름모이다',
            '반드시 정사각형이다',
            '판단할 수 없다',
          ]),
          explanation: '대각선이 서로를 이등분하면 평행사변형이야.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['diagonals'],
        );
    }
  }

  /// M-GEO-44 특수 사각형 (정의·포함 관계)
  MathProblem _specialQuadrilateralProblem() {
    final t = _takeType(5);
    switch (t) {
      case 0:
        final cases = [
          ('네 각이 모두 직각인 평행사변형', '직사각형', 'rectangle'),
          ('네 변의 길이가 모두 같은 평행사변형', '마름모', 'rhombus'),
          ('네 각이 직각이고 네 변이 같은 사각형', '정사각형', 'square'),
          ('한 쌍의 대변만 평행한 사각형', '사다리꼴', 'trapezoid'),
        ];
        final item = cases[_random.nextInt(cases.length)];
        return _diagramMc(
          question: '${item.$1}은 뭐야?',
          answer: 1,
          options: _textOptions(item.$2, [
            '평행사변형',
            '직사각형',
            '마름모',
            '정사각형',
            '사다리꼴',
          ]),
          explanation: '${item.$1} → ${item.$2}.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: [item.$3],
        );
      case 1:
        return _diagramMc(
          question: '정사각형에 대한 설명으로 옳은 것은?',
          answer: 1,
          options: _textOptions('직사각형이면서 마름모이다', [
            '사다리꼴이지만 평행사변형은 아니다',
            '대각선이 이등분되지 않는다',
            '각이 모두 다를 수 있다',
            '변의 길이가 두 종류이다',
          ]),
          explanation: '정사각형 ⊂ 직사각형 ∩ 마름모 ⊂ 평행사변형.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['square'],
        );
      case 2:
        return _diagramMc(
          question: '마름모이지만 정사각형이 아닐 수 있는 근거는?',
          answer: 1,
          options: _textOptions('네 변은 같지만 각이 직각이 아닐 수 있다', [
            '대각선이 이등분되지 않는다',
            '대변이 평행하지 않다',
            '넓이를 구할 수 없다',
            '대각선이 항상 같다',
          ]),
          explanation: '마름모: 네 변 등. 정사각형이 되려면 추가로 직각(또는 대각선 같음) 필요.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rhombus'],
        );
      case 3:
        return _diagramMc(
          question: '직사각형의 대각선에 대해 옳은 것은?',
          answer: 1,
          options: _textOptions('두 대각선의 길이가 같다', [
            '두 대각선이 항상 수직이다',
            '대각선이 이등분되지 않는다',
            '대각선이 한 점에서 만나지 않는다',
            '대각선 비가 2:1이다',
          ]),
          explanation: '직사각형: 대각선 이등분 + 길이 같음. 수직은 마름모 쪽.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rectangle'],
        );
      default:
        return _diagramMc(
          question: '사다리꼴의 정의로 가장 알맞은 것은?',
          answer: 1,
          options: _textOptions('한 쌍의 대변만 평행한 사각형', [
            '두 쌍의 대변이 모두 평행',
            '네 변이 모두 같다',
            '네 각이 모두 직각',
            '대각선이 수직',
          ]),
          explanation: '사다리꼴: 정확히 한 쌍(또는 적어도 한 쌍 — 교육과정 정의에 맞춤) 평행.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['trapezoid'],
        );
    }
  }

  List<MathProblem> _diagonalComparison() {
    final h = 11 + _random.nextInt(9);
    final n = 2 * h;
    final d = 2 + _random.nextInt(3);
    final common = '볼록사각형 ABCD의 대각선 AC와 BD는 O에서 수직으로 만난다. AC=BD=${n}cm, AO=OC=${h}cm이다.';
    MathProblem item(String level, String stem, List<String> choices,
        String prompt, String contrast, String step, String solution) {
      final entries = choices.indexed.toList()..shuffle(_random);
      return MathProblem(
        question: [
          '[대각선 조건 비교 · $level] $common',
          stem,
          for (final (i, option) in entries.indexed) '${i+1}. ${option.$2}',
        ].join('\n'),
        answer: '${1 + entries.indexWhere((e) => e.$1 == 0)}',
        explanation: solution,
        hint: encodeHorongHint([prompt, contrast, step, solution]),
        geometryExtras: GeometryDiagramExtras(
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: ['diagonalComparison', if (level == '심화') 'offset'],
          markedSides: [
            '$h',
            if (level != '기본') '${level == '심화' ? h+d : h}',
            if (level != '기본') '${level == '심화' ? h-d : h}',
          ],
        ),
      );
    }
    return [
      item('기본', 'ABCD가 평행사변형일 때 BO의 길이는?',
          [for (final j in [0,-2,-1,1,2]) '${h+j}cm'],
          'ABCD가 이미 평행사변형이라면 O는 BD의 어느 위치일까?',
          '대각선의 길이가 같아서가 아니라, 평행사변형이기 때문에 서로를 이등분해.',
          'O는 BD의 중점이므로 BD 전체 길이를 2로 나눠 봐.',
          '평행사변형의 대각선은 서로를 이등분하므로 BO=$n÷2=${h}cm야.'),
      item('응용', '사각형의 종류 대신 BO=OD=${h}cm가 주어졌다. ABCD의 가장 구체적인 이름은?',
          ['정사각형','정사각형이 아닌 직사각형','정사각형이 아닌 마름모','직사각형도 마름모도 아닌 평행사변형','평행사변형이 아닌 사각형'],
          '이번엔 도형의 이름을 알려 주지 않았어. O가 어떤 선분의 중점인지 하나씩 살펴볼까?',
          '앞에서는 이름을 보고 성질을 썼어. 이번에는 중점 조건으로 평행사변형인지 먼저 거꾸로 판단해야 해.',
          'AO=OC, BO=OD라서 평행사변형이야. 두 대각선은 길이가 같고 수직이라는 점을 함께 써 봐.',
          '서로를 이등분하므로 평행사변형이야. 대각선 길이가 같아 직사각형이고, 서로 수직이라 마름모이기도 해. 따라서 정사각형이야.'),
      item('심화', '실측 결과 BO=${h+d}cm, OD=${h-d}cm였다. 그 밖의 조건이 같을 때 옳은 판단은?',
          ['O가 BD의 중점이 아니므로 평행사변형이 아니다.','두 대각선의 길이가 같으므로 직사각형이다.','두 대각선이 수직이므로 마름모다.','O가 AC의 중점이므로 평행사변형이다.','두 대각선의 길이와 직각 조건만으로 정사각형이다.'],
          '전체 길이와 직각은 그대로야. 앞에서 정사각형이라고 판단하기 전에 어떤 조건을 확인했지?',
          '앞에서는 O가 두 대각선 모두의 중점이었어. 여기서는 AC만 반으로 나뉘고 BD는 그렇지 않아.',
          'BO와 OD를 비교해 봐. 두 수의 합이 그대로라고 해서 두 수가 같다는 뜻은 아니야.',
          'BO=${h+d}cm와 OD=${h-d}cm는 달라. 대각선이 서로를 이등분하지 않으므로 평행사변형이 아니고, 정사각형도 아니야.'),
    ];
  }

  /// M-GEO-45 대각선 · 대각선이 만드는 삼각형 넓이
  MathProblem _quadrilateralDiagonalProblem() {
    final half = 3 + _random.nextInt(10);
    final full = half * 2;
    final t = _random.nextInt(6);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '평행사변형의 한 대각선이 중점에서 잘려 한쪽이 $half일 때, 그 대각선 전체 길이는?',
          answer: 1,
          options: _numberOptions(full),
          explanation: '대각선이 서로를 이등분 → 전체=$half×2=$full.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['diagonals'],
          markedSides: ['$half'],
        );
      case 1:
        return _diagramMc(
          question: '대각선이 서로를 이등분하고 길이가 같은 사각형은?',
          answer: 1,
          options: _textOptions('직사각형', [
            '일반 평행사변형',
            '일반 사다리꼴',
            '마름모(직각 아님)',
            '임의의 사각형',
          ]),
          explanation: '이등분 → 평행사변형, 대각선 같음 → 직사각형.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rectangle'],
        );
      case 2:
        return _diagramMc(
          question: '대각선이 서로를 수직이등분하는 사각형은?',
          answer: 1,
          options: _textOptions('마름모', [
            '일반 직사각형',
            '일반 사다리꼴',
            '일반 평행사변형',
            '이등변삼각형',
          ]),
          explanation: '대각선 수직이등분 → 마름모. (정사각형도 마름모)',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rhombus'],
        );
      case 3:
        return _diagramMc(
          question: '정사각형의 대각선에 대해 옳은 것은?',
          answer: 1,
          options: _textOptions('이등분·길이 같음·서로 수직', [
            '이등분만 되고 수직이 아니다',
            '길이만 같고 이등분되지 않는다',
            '한 점에서 만나지 않는다',
            '한 대각선만 존재',
          ]),
          explanation: '정사각형 = 직사각형 + 마름모 성질을 모두 가짐.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['square'],
        );
      case 4:
        final s = 20 + 4 * _random.nextInt(10); // even
        final halfS = s ~/ 2;
        return _diagramMc(
          question: '넓이가 $s인 평행사변형 ABCD에서 대각선 AC로 나눈 △ABC의 넓이는?',
          answer: 1,
          options: _numberOptions(halfS),
          explanation: '평행사변형의 한 대각선은 넓이가 같은 두 삼각형으로 나눔 → $s÷2=$halfS.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['diagonals'],
        );
      default:
        final s = 24 + 4 * _random.nextInt(12);
        final quarter = s ~/ 4;
        return _diagramMc(
          question: '넓이가 $s인 평행사변형에서 두 대각선의 교점으로 생긴 작은 삼각형 하나의 넓이는?',
          answer: 1,
          options: _numberOptions(quarter),
          explanation:
              '평행사변형에서 두 대각선은 중점에서 만나고, 네 삼각형 넓이가 모두 같음 → $s÷4=$quarter.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['diagonals'],
        );
    }
  }

  /// M-GEO-46 넓이 공식 · 내부점 P · 사다리꼴
  MathProblem _quadrilateralAreaProblem() {
    final t = _random.nextInt(6);
    switch (t) {
      case 0:
        final base = 5 + _random.nextInt(12);
        final height = 3 + _random.nextInt(10);
        return _diagramMc(
          question: '평행사변형의 밑변이 $base, 높이가 $height일 때 넓이는?',
          answer: 1,
          options: _numberOptions(base * height),
          explanation: '넓이 = 밑변×높이 = $base×$height=${base * height}.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
          markedSides: ['$base', '', '$height'],
          showHeightLine: true,
        );
      case 1:
        final w = 4 + _random.nextInt(10);
        final h = 3 + _random.nextInt(8);
        return _diagramMc(
          question: '가로 $w, 세로 $h인 직사각형의 넓이는?',
          answer: 1,
          options: _numberOptions(w * h),
          explanation: '직사각형 넓이 = 가로×세로 = $w×$h=${w * h}.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rectangle'],
          markedSides: ['$w', '$h'],
        );
      case 2:
        final a = 4 + _random.nextInt(8);
        final b = a + 2 + _random.nextInt(8);
        var h = 3 + _random.nextInt(7);
        if ((a + b) * h % 2 != 0) h = h.isEven ? h : h + 1;
        final area = (a + b) * h ~/ 2;
        return _diagramMc(
          question: '윗변 $a, 아랫변 $b, 높이 $h인 사다리꼴의 넓이는?',
          answer: 1,
          options: _numberOptions(area),
          explanation: '사다리꼴 넓이 = (윗+아랫)×높이÷2 = ($a+$b)×$h÷2=$area.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['trapezoid'],
          markedSides: ['$a', '$b', '$h'],
          showHeightLine: true,
        );
      case 3:
        final d1 = 4 + 2 * _random.nextInt(6);
        final d2 = 4 + 2 * _random.nextInt(6);
        final area = d1 * d2 ~/ 2;
        return _diagramMc(
          question: '대각선이 $d1, $d2인 마름모의 넓이는?',
          answer: 1,
          options: _numberOptions(area),
          explanation: '마름모 넓이 = (대각선 곱)÷2 = $d1×$d2÷2=$area.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rhombus'],
        );
      case 4:
        final s = 40 + 4 * _random.nextInt(15); // even
        final half = s ~/ 2;
        final pab = 6 + _random.nextInt(half - 8);
        final pcd = half - pab;
        return _diagramMc(
          question: '넓이가 $s인 평행사변형 ABCD 안의 점 P에 대해 S(△PAB)=$pab일 때 S(△PCD)는?',
          answer: 1,
          options: _numberOptions(pcd),
          explanation:
              'AB∥CD → S(△PAB)+S(△PCD)=½S = $half. '
              '따라서 S(△PCD)=$half−$pab=$pcd.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
        );
      default:
        final s = 36 + 4 * _random.nextInt(12);
        final half = s ~/ 2;
        return _diagramMc(
          question:
              '넓이가 $s인 평행사변형 ABCD 안의 임의의 점 P에 대해 '
              'S(△PAB)+S(△PCD)의 값은?',
          answer: 1,
          options: _numberOptions(half),
          explanation: '맞은편 대변을 밑변으로 하는 두 삼각형 넓이 합 = 전체의 1/2 → $half.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['parallelogram'],
        );
    }
  }

  /// M-GEO-47 현과 중심
  MathProblem _circleChordProblem() {
    final t = _random.nextInt(3);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '원의 중심에서 현 AB에 내린 수선은 현을 어떻게 나눠?',
          answer: 1,
          options: _textOptions('서로 같게 이등분한다', [
            '항상 2:1로 나눈다',
            '긴 쪽을 더 길게 한다',
            '현과 평행하다',
            '접선이 된다',
          ]),
          explanation: '중심에서 현에 내린 수선은 그 현을 이등분해.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['chord'],
        );
      case 1:
        final half = 3 + _random.nextInt(8);
        return _diagramMc(
          question: '중심 O에서 현 AB에 내린 수선의 발이 M이고 AM=$half일 때 AB의 길이는?',
          answer: 1,
          options: _numberOptions(half * 2),
          explanation: 'OM⊥AB이면 AM=MB → AB=2×$half=${half * 2}.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['chord'],
        );
      default:
        return _diagramMc(
          question: '원에 대해 옳은 것은?',
          answer: 1,
          options: _textOptions('중심에서 같은 거리의 현의 길이는 같다', [
            '모든 현의 길이가 같다',
            '현은 항상 지름이다',
            '수선의 발은 항상 원 밖이다',
            '현과 반지름은 항상 평행',
          ]),
          explanation: '중심에서 등거리 현은 길이가 같고, 그 역도 성립해.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['chord'],
        );
    }
  }

  /// M-GEO-48 접선⊥반지름
  MathProblem _circleTangentRadiusProblem() {
    final t = _random.nextInt(3);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '원의 접선과 접점에 그은 반지름이 이루는 각은?',
          answer: 1,
          options: _numberOptions(90, unit: '°'),
          explanation: '접선 ⊥ 접점에서의 반지름 → 90°.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['tangent'],
        );
      case 1:
        return _diagramMc(
          question: '접선이 원과 만나는 점의 개수는?',
          answer: 1,
          options: _textOptions('1개 (접점)', [
            '2개',
            '0개',
            '무한히 많다',
            '중심에 따라 다르다',
          ]),
          explanation: '접선은 원과 한 점(접점)에서만 만나.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['tangent'],
        );
      default:
        return _diagramMc(
          question: '반지름 OT가 접선 t와 접점 T에서 만날 때, 항상 성립하는 것은?',
          answer: 1,
          options: _textOptions('OT ⊥ t', [
            'OT ∥ t',
            'OT = 현의 길이',
            't가 중심을 지난다',
            'OT가 현을 이등분한다',
          ]),
          explanation: '접점에서의 반지름은 접선에 수직이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['tangent'],
        );
    }
  }

  /// M-GEO-49 원주각 활용 (삼각형 외심 라인 심화 — 원에 두고 계산 응용)
  /// 다섯 유형을 순서대로 돌려 한 유형이 20%를 넘지 않게 하고,
  /// 같은 문항(첫 줄 기준)이 나오면 같은 유형을 다른 변형·숫자로 다시 뽑는다.
  List<MathProblem> _buildBalancedCircleInscribed(int count) {
    final start = _random.nextInt(5);
    // 유형 2·3의 기호표와 문장 틀을 시드마다 다른 위치부터 쓴다.
    final variationBase = _random.nextInt(48);
    final used = List<int>.filled(5, 0);
    final seen = <String>{};
    final out = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final t = (i + start) % 5;
      MathProblem? picked;
      for (var tries = 0; tries < 30; tries++) {
        final p = _circleInscribedAngleProblem(
          typeOverride: t,
          variation: variationBase + used[t],
        );
        used[t]++;
        if (seen.add(p.question.split('\n').first)) {
          picked = p;
          break;
        }
        picked ??= p;
      }
      out.add(picked!);
    }
    return out;
  }

  MathProblem _circleInscribedAngleProblem({int? typeOverride, int variation = 0}) {
    final inscribed = 18 + _random.nextInt(40);
    final center = inscribed * 2;
    // 다섯 유형을 순환해 한 유형이 한 세트에 몰리지 않게 한다.
    final t = typeOverride ?? _takeType(5);
    switch (t) {
      case 0:
        // 오답: 원주각 그대로, 보각, 반대쪽 큰 호의 중심각. 세 값은 늘 서로 달라.
        return _diagramMcShuffled(
          question: '같은 호를 보는 원주각이 ${inscribed}°일 때 중심각은?',
          answer: 1,
          options: _fourTexts('$center°', [
            '$inscribed°',
            '${180 - inscribed}°',
            '${360 - center}°',
          ]),
          explanation:
              '중심각은 같은 호를 보는 원주각의 두 배야. $inscribed°의 두 배는 $center°야. '
              '$inscribed°는 원주각을 그대로 쓴 값, ${180 - inscribed}°는 보각, '
              '${360 - center}°는 반대쪽 큰 호의 중심각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
          centerAngle: center,
          inscribedAngle: inscribed,
        );
      case 1:
        return _diagramMcShuffled(
          question: '같은 호를 보는 중심각이 ${center}°일 때 원주각은?',
          answer: 1,
          options: _fourTexts(
            '$inscribed°',
            _pickWrongs('$inscribed°', [
              '$center°',
              '${center * 2}°',
              '${180 - inscribed}°',
              '${360 - center}°',
            ]),
          ),
          explanation:
              '원주각은 같은 호를 보는 중심각의 절반이야. $center°의 절반은 $inscribed°야. '
              '중심각을 그대로 쓰거나 두 배로 하면 틀리고, ${180 - inscribed}°는 반대쪽 호를 보는 원주각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
          centerAngle: center,
          inscribedAngle: inscribed,
        );
      case 2:
        final labels = const [
          ('AB', 'C'),
          ('DE', 'F'),
          ('PQ', 'R'),
          ('XY', 'Z'),
          ('UV', 'W'),
          ('JK', 'L'),
          ('MN', 'K'),
          ('GH', 'I'),
          ('RS', 'T'),
          ('VW', 'X'),
          ('BC', 'A'),
          ('EF', 'D'),
          ('KL', 'M'),
          ('NQ', 'P'),
          ('ST', 'U'),
          ('WX', 'Y'),
        ];
        final (diameter, opposite) = labels[variation % labels.length];
        final wording = variation % 3;
        final question = switch (wording) {
          0 => '지름 ${_labelEul(diameter)} 한 변으로 하는 삼각형 ${_labelIga(diameter + opposite)} 원에 내접할 때 ∠${_labelEun(opposite)}?',
          1 => '원에 내접한 삼각형 ${diameter[0]}${diameter[1]}$opposite에서 변 ${_labelIga(diameter)} 지름일 때 ∠${_labelEun(opposite)}?',
          _ => '원에서 지름 ${_labelEul(diameter)} 이용해 만든 내접삼각형의 맞은편 각 ∠${_labelEun(opposite)}?',
        };
        return _diagramMcShuffled(
          question: question,
          answer: 1,
          options: _fourTexts('90°', [
            '180°',
            '45°',
            '점 $opposite의 위치에 따라 달라',
          ]),
          explanation:
              '지름에 대한 원주각은 90°야. 180°는 지름이 만드는 중심각을 그대로 쓴 값이고, '
              '45°는 한 번 더 절반으로 나눈 값이야. 점 ${_labelIga(opposite)} 원 위 어디에 있어도 90°야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: ['inscribed', 'pts=${diameter[0]},${diameter[1]},$opposite'],
          centerAngle: 180,
          inscribedAngle: 90,
        );
      case 3:
        final arcs = const [
          ('AB', 'P, Q'),
          ('CD', 'E, F'),
          ('PQ', 'R, S'),
          ('XY', 'Z, W'),
          ('LM', 'N, P'),
          ('JK', 'L, M'),
          ('GH', 'I, J'),
          ('RS', 'T, U'),
          ('VW', 'X, Y'),
          ('BC', 'A, D'),
          ('EF', 'G, H'),
          ('KL', 'M, N'),
          ('NK', 'P, Q'),
          ('ST', 'U, V'),
          ('WX', 'Y, Z'),
          ('AC', 'B, D'),
        ];
        final (arc, points) = arcs[variation % arcs.length];
        final wording = variation % 3;
        final question = switch (wording) {
          0 => '같은 호 ${_labelEul(arc)} 보는 두 원주각($points)의 크기는?',
          1 => '호 ${_labelEul(arc)} 바라보는 원주각 $points의 크기 관계는?',
          _ => '같은 호 ${_labelEul(arc)} 보는 두 원주각($points)은 서로 어떤 관계일까?',
        };
        return _diagramMc(
          question: question,
          answer: 1,
          options: _textOptions('서로 같다', [
            '중심각과 같다',
            '항상 합이 180°',
            '점의 위치에 따라 달라진다',
            '중심각의 두 배다',
          ]),
          explanation:
              '같은 호를 보는 원주각은 점의 위치와 상관없이 서로 같아. '
              '원주각은 중심각의 절반이고, 합이 180°인 것은 원에 내접하는 사각형의 마주 보는 두 각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: [
            'inscribed',
            'pts=${arc[0]},${arc[1]},${points.replaceAll(' ', '')}',
          ],
        );
      default:
        final half = 20 + _random.nextInt(30);
        final central = half * 2;
        return _diagramMcShuffled(
          question:
              '한 원에서 호 AB에 대한 중심각이 $central°야. '
              '원 위의 다른 점 P에서 호 AB를 볼 때 원주각 ∠APB의 크기는?',
          answer: 1,
          options: _fourTexts(
            '$half°',
            _pickWrongs('$half°', [
              '$central°',
              '${central * 2}°',
              '${180 - half}°',
              '${360 - central}°',
            ]),
          ),
          explanation:
              '한 원에서 원주각은 같은 호를 보는 중심각의 절반이야. '
              '$central°의 절반은 $half°야. 중심각을 그대로 쓰거나 두 배로 하면 틀리고, '
              '${180 - half}°는 P가 반대쪽 호에 있을 때의 원주각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed', 'pts=A,B,P'],
          centerAngle: central,
          inscribedAngle: half,
        );
    }
  }

  /// M-GEO-50 내접사각형
  MathProblem _cyclicQuadrilateralProblem() {
    final angle = 55 + _random.nextInt(70); // 55~124
    final opposite = 180 - angle;
    final t = _random.nextInt(3);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '원에 내접하는 사각형에서 한 각이 ${angle}°야. 마주 보는 각은?',
          answer: 1,
          options: _numberOptions(opposite, unit: '°'),
          explanation: '내접사각형: 대각의 합 180° → 180−$angle=$opposite°.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['cyclic'],
          markedAngles: ['$angle°'],
        );
      case 1:
        return _diagramMc(
          question: '원에 내접하는 사각형의 성질로 옳은 것은?',
          answer: 1,
          options: _textOptions('마주 보는 두 각의 합이 180°', [
            '네 각이 모두 같다',
            '대각선이 항상 수직',
            '네 변이 모두 같다',
            '반드시 평행사변형',
          ]),
          explanation: '내접사각형 ⇔ 대각의 합 180°.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['cyclic'],
        );
      default:
        var a = 116;
        for (var guard = 0; guard < 40; guard++) {
          var next = 60 + _random.nextInt(71);
          if (next.isOdd) next++;
          if (next > 130) next = 130;
          final halfCut = 90 - next ~/ 2;
          final choices = [180 - next, next, 360 - next, halfCut];
          if (choices.every((v) => v > 0) && choices.toSet().length == 4) {
            a = next;
            break;
          }
        }
        final oppositeAngle = 180 - a;
        return _diagramMc(
          question: '원에 내접하는 사각형 ABCD에서 ∠A=$a°일 때 ∠C의 크기는?',
          answer: 1,
          options: _textOptions('$oppositeAngle°', [
            '$a°',
            '${360 - a}°',
            '${90 - a ~/ 2}°',
          ]),
          explanation:
              '내접사각형은 마주 보는 두 각의 합이 180°야. '
              '그래서 ∠C = 180° − $a° = $oppositeAngle°야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['cyclic'],
          markedAngles: ['$a°'],
        );
    }
  }

  /// M-GEO-51 접선 길이
  MathProblem _tangentLengthProblem() {
    final length = 4 + _random.nextInt(14);
    final t = _random.nextInt(3);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '한 점 P에서 원에 그은 두 접선의 길이 중 하나가 ${_iya(length)}. 다른 접선의 길이는?',
          answer: 1,
          options: _numberOptions(length),
          explanation: '한 점에서 그은 두 접선의 길이는 같아.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['twoTangents'],
          markedSides: ['$length'],
        );
      case 1:
        return _diagramMc(
          question: '점 P에서 원에 접선 PA, PB를 그을 때 항상 성립하는 것은?',
          answer: 1,
          options: _textOptions('PA = PB', [
            'PA ⊥ PB',
            '∠APB = 90°',
            'O가 AB 위',
            'PA = 반지름',
          ]),
          explanation: 'PA=PB, 또한 OA⊥PA, OB⊥PB (접선⊥반지름).',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['twoTangents'],
        );
      default:
        final p = 30 + _random.nextInt(91);
        final aob = 180 - p;
        return _diagramMc(
          question: 'PA, PB가 접선이고 ∠APB=$p°일 때 ∠AOB는?',
          answer: 1,
          options: _numberOptions(aob, unit: '°'),
          explanation:
              '접선과 반지름은 수직이라 ∠OAP와 ∠OBP는 90°야. '
              '사각형 OAPB의 네 각을 더하면 360°이니까 '
              '∠AOB = 180° − $p° = $aob°야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['twoTangents'],
        );
    }
  }

  /// M-GEO-52 기둥 겉넓이 — 삼각기둥 / 사각기둥 / 원기둥 분리
  MathProblem _prismSurfaceProblem() {
    final kind = _random.nextInt(3);
    switch (kind) {
      case 0:
        return _triangularPrismSurfaceProblem();
      case 1:
        return _rectangularPrismSurfaceProblem();
      default:
        return _cylinderSurfaceProblem();
    }
  }

  /// 【삼각기둥 겉넓이】 밑면 삼각형 + 옆면(둘레×높이)
  MathProblem _triangularPrismSurfaceProblem() {
    // 밑면 3-4-5 직각삼각형 → 밑넓이 6, 둘레 12
    const a = 3, b = 4, c = 5;
    const baseArea = 6;
    const peri = 12;
    final h = 2 + _random.nextInt(8);
    final sub = _random.nextInt(3);
    if (sub == 0) {
      final s = 2 * baseArea + peri * h;
      return _diagramMc(
        question:
            '【삼각기둥 겉넓이】\n'
            '밑면이 세 변의 길이가 $a, $b, $c인 직각삼각형이고\n'
            '높이가 $h인 삼각기둥의 겉넓이는?\n'
            '(참고도형: 밑면 세 변·높이 표시)',
        answer: 1,
        options: _numberOptions(s),
        explanation:
            '밑넓이 = ($a×$b)÷2 = $baseArea (두 면 → 2×$baseArea).\n'
            '옆넓이 = 밑면 둘레×높이 = ($a+$b+$c)×$h = $peri×$h.\n'
            '겉넓이 = 2×$baseArea + $peri×$h = $s.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['triPrism'],
        markedSides: ['$a', '$b', '$c', '$h'],
      );
    }
    if (sub == 1) {
      final lateral = peri * h;
      return _diagramMc(
        question:
            '【삼각기둥 겉넓이】\n'
            '밑면 세 변이 $a, $b, $c이고 높이가 $h인 삼각기둥의\n'
            '옆넓이(윗면·아랫면 제외)는?\n'
            '(참고도형: 밑면 세 변·높이 표시)',
        answer: 1,
        options: _numberOptions(lateral),
        explanation:
            '옆넓이 = 밑면 둘레×높이\n'
            '= ($a+$b+$c)×$h = $peri×$h = $lateral.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['triPrism'],
        markedSides: ['$a', '$b', '$c', '$h'],
      );
    }
    // 공식 선택
    return _diagramMc(
      question:
          '【삼각기둥 겉넓이】\n'
          '밑넓이 S, 밑면 둘레 p, 높이 h인 삼각기둥의\n'
          '겉넓이 공식으로 옳은 것은?',
      answer: 1,
      options: _textOptions('2S + ph', ['S + ph', '2S + p', 'S×h', '2ph']),
      explanation:
          '윗면·아랫면 2S, 옆면은 전개하면 직사각형 넓이 ph.\n'
          '삼각기둥의 겉넓이 = 2S + ph.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['triPrism'],
      markedSides: const ['a', 'b', 'c', 'h'],
    );
  }

  /// 【사각기둥 겉넓이】 직육면체·정사각기둥
  MathProblem _rectangularPrismSurfaceProblem() {
    final sub = _random.nextInt(3);
    if (sub == 0) {
      final l = 3 + _random.nextInt(8);
      final w = 2 + _random.nextInt(7);
      final h = 2 + _random.nextInt(7);
      final area = 2 * (l * w + w * h + h * l);
      return _diagramMc(
        question:
            '【사각기둥 겉넓이】\n'
            '가로 $l, 세로 $w, 높이 $h인 직육면체(사각기둥)의 겉넓이는?\n'
            '(참고도형: 가로·세로·높이 표시)',
        answer: 1,
        options: _numberOptions(area),
        explanation:
            '가로 a=$l, 세로 b=$w, 높이 c=$h.\n'
            '사각기둥(직육면체)의 겉넓이 = 2(ab+bc+ca)\n'
            '= 2($l×$w + $w×$h + $h×$l)\n'
            '= 2(${l * w}+${w * h}+${h * l}) = $area.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['prism'],
        markedSides: ['$l', '$w', '$h'],
      );
    }
    if (sub == 1) {
      // 정사각기둥: 밑면 한 변 a, 높이 h
      final a = 2 + _random.nextInt(7);
      final h = 2 + _random.nextInt(8);
      final area = 2 * a * a + 4 * a * h;
      return _diagramMc(
        question:
            '【사각기둥 겉넓이】\n'
            '밑면이 한 변 $a인 정사각형이고 높이가 $h인\n'
            '정사각기둥의 겉넓이는?\n'
            '(참고도형: 가로=세로=$a, 높이 $h)',
        answer: 1,
        options: _numberOptions(area),
        explanation:
            '밑면 한 변 a=$a, 높이 h=$h.\n'
            '겉넓이 = 2a² + 4ah = 2×$a² + 4×$a×$h = $area.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['prism'],
        markedSides: ['$a', '$a', '$h'],
      );
    }
    final l = 3 + _random.nextInt(6);
    final w = 2 + _random.nextInt(6);
    final h = 2 + _random.nextInt(6);
    final lateral = 2 * (l + w) * h;
    return _diagramMc(
      question:
          '【사각기둥 겉넓이】\n'
          '가로 $l, 세로 $w, 높이 $h인 직육면체의\n'
          '옆넓이(윗면·아랫면 제외)는?\n'
          '(참고도형: 가로·세로·높이 표시)',
      answer: 1,
      options: _numberOptions(lateral),
      explanation: '옆넓이 = 2(가로+세로)×높이 = 2($l+$w)×$h = $lateral.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['prism'],
      markedSides: ['$l', '$w', '$h'],
    );
  }

  /// 【원기둥 겉넓이】 2πr(r+h) 또는 옆넓이 2πrh
  MathProblem _cylinderSurfaceProblem() {
    final r = 2 + _random.nextInt(6);
    final h = 2 + _random.nextInt(8);
    final sub = _random.nextInt(3);
    if (sub == 0) {
      final coeff = 2 * r * (r + h); // 겉넓이 = coeff × π
      return _diagramMc(
        question:
            '【원기둥 겉넓이】\n'
            '밑면 반지름이 $r, 높이가 $h인 원기둥의\n'
            '겉넓이(전체)는 몇 π야?\n'
            '(참고도형: r, h 표시)',
        answer: 1,
        options: _numberOptions(coeff),
        explanation:
            'r=$r, h=$h.\n'
            '원기둥의 겉넓이 = 2πr² + 2πrh = 2πr(r+h)\n'
            '→ 계수 2r(r+h)=2×$r×(${r + h})=$coeff.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['cylinder'],
        markedSides: ['$r', '$h'],
      );
    }
    if (sub == 1) {
      final lat = 2 * r * h;
      return _diagramMc(
        question:
            '【원기둥 겉넓이】\n'
            '반지름 $r, 높이 $h인 원기둥의 옆넓이는 몇 π야?\n'
            '(참고도형: r, h 표시)',
        answer: 1,
        options: _numberOptions(lat),
        explanation:
            '옆넓이 = 2πrh → 계수 2rh=2×$r×$h=$lat.\n'
            '(윗면·아랫면 πr²은 포함하지 않음)',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['cylinder'],
        markedSides: ['$r', '$h'],
      );
    }
    return _diagramMc(
      question:
          '【원기둥 겉넓이】\n'
          '반지름 r, 높이 h인 원기둥의 겉넓이(전체) 공식은?',
      answer: 1,
      options: _textOptions('2πr(r+h)', ['πr²h', '2πrh', 'πr(r+h)', '4πr²']),
      explanation: '윗·아랫면 2πr² + 옆면 2πrh = 2πr(r+h).',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['cylinder'],
      markedSides: const ['r', 'h'],
    );
  }

  /// M-GEO-53 기둥 부피 — 삼각/사각/원기둥
  MathProblem _prismVolumeProblem() {
    final kind = _random.nextInt(3);
    switch (kind) {
      case 0:
        // 삼각기둥: 3-4-5 밑면
        final h = 2 + _random.nextInt(8);
        const base = 6;
        return _diagramMc(
          question:
              '【삼각기둥 부피】\n'
              '밑면이 세 변 3, 4, 5인 직각삼각형이고\n'
              '높이가 $h인 삼각기둥의 부피는?\n'
              '(참고도형: 밑면 변·높이 표시)',
          answer: 1,
          options: _numberOptions(base * h),
          explanation:
              '밑넓이 = (3×4)÷2 = $base.\n'
              '기둥의 부피 = 밑넓이×높이 = $base×$h=${base * h}.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['triPrism'],
          markedSides: ['3', '4', '5', '$h'],
        );
      case 1:
        final l = 3 + _random.nextInt(6);
        final w = 2 + _random.nextInt(6);
        final h = 2 + _random.nextInt(6);
        return _diagramMc(
          question:
              '【사각기둥 부피】\n'
              '가로 $l, 세로 $w, 높이 $h인 직육면체(사각기둥)의 부피는?\n'
              '(참고도형: 가로·세로·높이 표시)',
          answer: 1,
          options: _numberOptions(l * w * h),
          explanation:
              '사각기둥의 부피 = 가로×세로×높이\n'
              '= $l×$w×$h=${l * w * h}.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['prism'],
          markedSides: ['$l', '$w', '$h'],
        );
      default:
        final r = 2 + _random.nextInt(5);
        final h = 2 + _random.nextInt(7);
        final coeff = r * r * h;
        return _diagramMc(
          question:
              '【원기둥 부피】\n'
              '반지름 $r, 높이 $h인 원기둥의 부피는 몇 π야?\n'
              '(참고도형: r, h 표시)',
          answer: 1,
          options: _numberOptions(coeff),
          explanation: '원기둥의 부피 = πr²h → 계수 r²h=$r²×$h=$coeff.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['cylinder'],
          markedSides: ['$r', '$h'],
        );
    }
  }

  /// M-GEO-54 뿔 — 삼각뿔 / 사각뿔 / 원뿔 (부피·겉넓이 다양)
  MathProblem _pyramidVolumeProblem() {
    final kind = _random.nextInt(3);
    switch (kind) {
      case 0:
        return _triangularPyramidProblem();
      case 1:
        return _squarePyramidProblem();
      default:
        return _conePyramidProblem();
    }
  }

  MathProblem _triangularPyramidProblem() {
    final sub = _random.nextInt(3);
    if (sub == 0) {
      final baseArea = 6 + _random.nextInt(12);
      final h = 3 * (2 + _random.nextInt(4));
      final volume = baseArea * h ~/ 3;
      return _diagramMc(
        question:
            '【삼각뿔 부피】\n'
            '밑넓이가 $baseArea, 높이가 $h인 삼각뿔의 부피는?\n'
            '(참고도형: 높이 표시)',
        answer: 1,
        options: _numberOptions(volume),
        explanation:
            '삼각뿔의 부피 = 밑넓이×높이÷3\n'
            '= $baseArea×$h÷3 = $volume.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['triPyramid'],
        markedSides: ['$h', '밑넓이 $baseArea'],
      );
    }
    if (sub == 1) {
      // 겉넓이: 밑 + 옆면 합
      final baseArea = 8 + _random.nextInt(10);
      final lat = 12 + _random.nextInt(20);
      final s = baseArea + lat;
      return _diagramMc(
        question:
            '【삼각뿔 겉넓이】\n'
            '밑넓이가 $baseArea이고 세 옆면의 넓이 합이 $lat인\n'
            '삼각뿔의 겉넓이는?',
        answer: 1,
        options: _numberOptions(s),
        explanation:
            '뿔의 겉넓이 = 밑넓이 + 옆넓이\n'
            '= $baseArea + $lat = $s.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['triPyramid'],
        markedSides: ['h', '밑 $baseArea', '옆 $lat'],
      );
    }
    return _diagramMc(
      question:
          '【삼각뿔 부피】\n'
          '밑면이 세 변 3, 4, 5인 직각삼각형이고\n'
          '높이가 9인 삼각뿔의 부피는?',
      answer: 1,
      options: _numberOptions(18),
      explanation:
          '밑넓이 = (3×4)÷2 = 6.\n'
          '부피 = 6×9÷3 = 18.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['triPyramid'],
      markedSides: const ['9', '밑 3-4-5'],
    );
  }

  MathProblem _squarePyramidProblem() {
    final sub = _random.nextInt(3);
    if (sub == 0) {
      final a = 2 + _random.nextInt(6);
      final h = 3 * (1 + _random.nextInt(4));
      final volume = a * a * h ~/ 3;
      return _diagramMc(
        question:
            '【사각뿔 부피】\n'
            '밑면이 한 변 $a인 정사각형이고 높이가 $h인\n'
            '사각뿔의 부피는?\n'
            '(참고도형: 높이·밑면 표시)',
        answer: 1,
        options: _numberOptions(volume),
        explanation:
            '밑넓이 = $a×$a = ${a * a}.\n'
            '사각뿔의 부피 = 밑넓이×높이÷3\n'
            '= ${a * a}×$h÷3 = $volume.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['sqPyramid'],
        markedSides: ['$h', '밑변 $a'],
      );
    }
    if (sub == 1) {
      final a = 3 + _random.nextInt(5);
      // 옆면: 이등변 삼각형 4개, 각 넓이 간단히 m 사용
      final face = 4 + _random.nextInt(8);
      final s = a * a + 4 * face;
      return _diagramMc(
        question:
            '【사각뿔 겉넓이】\n'
            '밑면이 한 변 $a인 정사각형이고\n'
            '옆면(이등변삼각형) 한 장의 넓이가 $face일 때\n'
            '사각뿔의 겉넓이는?',
        answer: 1,
        options: _numberOptions(s),
        explanation:
            '밑넓이 = $a² = ${a * a}.\n'
            '옆넓이 = 4×$face = ${4 * face}.\n'
            '겉넓이 = ${a * a} + ${4 * face} = $s.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['sqPyramid'],
        markedSides: ['h', '밑변 $a', '옆면 $face'],
      );
    }
    return _diagramMc(
      question:
          '【사각뿔 부피】\n'
          '밑넓이 12, 높이 9인 사각뿔의 부피는?',
      answer: 1,
      options: _numberOptions(36),
      explanation: '12×9÷3 = 36.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['sqPyramid'],
      markedSides: const ['9', '밑넓이 12'],
    );
  }

  MathProblem _conePyramidProblem() {
    final sub = _random.nextInt(3);
    // 3-4-5 계열: r,h,ℓ
    final triples = [
      [3, 4, 5],
      [6, 8, 10],
      [5, 12, 13],
    ];
    final t = triples[_random.nextInt(triples.length)];
    final r = t[0];
    final h = t[1];
    final ell = t[2];
    if (sub == 0) {
      final coefficient = r * r * h ~/ 3;
      return _diagramMc(
        question:
            '【원뿔 부피】\n'
            '밑면 반지름 $r, 높이 $h인 원뿔의 부피는 몇 π일까?\n'
            '(참고도형: r, h 표시)',
        answer: 1,
        options: _numberOptions(coefficient),
        explanation: '원뿔의 부피는 (1⁄3)πr²h야. (1⁄3)×π×${r * r}×$h=${coefficient}π라서 답은 ${_iya(coefficient)}.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['cone'],
        markedSides: ['$r', '$h'],
      );
    }
    if (sub == 1) {
      // 겉넓이 πr(r+ℓ)
      final coeff = r * (r + ell);
      return _diagramMc(
        question:
            '【원뿔 겉넓이】\n'
            '밑면 반지름 $r, 모선(옆면 빗변)의 길이 $ell인 원뿔의\n'
            '겉넓이(전체)는 몇 π야?\n'
            '(참고도형: r, ℓ 표시)',
        answer: 1,
        options: _numberOptions(coeff),
        explanation:
            'r=$r, 모선 ℓ=$ell.\n'
            '원뿔의 겉넓이 = πr² + πrℓ = πr(r+ℓ)\n'
            '→ 계수 r(r+ℓ)=$r×(${r + ell})=$coeff.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['cone'],
        markedSides: ['$r', '$h', '$ell'],
      );
    }
    return _diagramMc(
      question:
          '【원뿔 부피】\n'
          '원뿔과 원기둥이 밑면·높이가 같을 때\n'
          '부피 비(원기둥 : 원뿔)는?',
      answer: 1,
      options: _textOptions('3 : 1', ['1 : 1', '2 : 1', '1 : 3', '4 : 1']),
      explanation: '원뿔 부피 = 같은 원기둥의 1/3 → 비 3:1.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['cone'],
      markedSides: ['$r', '$h'],
    );
  }

  /// M-GEO-55 원기둥·원뿔 (π 계수 심화 · 소제목)
  MathProblem _cylinderConeProblem() {
    final t = _random.nextInt(5);
    switch (t) {
      case 0:
        final a = 4 + _random.nextInt(4);
        final b = 4 + _random.nextInt(3);
        final c = 3 + _random.nextInt(3);
        final x = 1 + _random.nextInt(2);
        final y = 1 + _random.nextInt(2);
        final z = 1;
        final whole = a * b * c;
        final removed = x * y * z;
        final volume = whole - removed;
        return _diagramMc(
          question:
              '【잘라 낸 입체】\n'
              '가로 $a, 세로 $b, 높이 $c인 직육면체에서\n'
              '부피 $removed인 작은 직육면체를 잘라 냈어. 남은 부피는?',
          answer: 1,
          options: _numberOptions(volume),
          explanation: '전체 부피는 $a×$b×$c=${_iya(whole)}. 빠진 부분을 빼면 $whole−$removed=${_iya(volume)}.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['cutSolid'],
          markedSides: ['$a', '$b', '$c'],
        );
      case 1:
        final outer = 3 + _random.nextInt(3);
        final inner = 1 + _random.nextInt(2);
        final h = 2 + _random.nextInt(3);
        final coeff = (outer * outer - inner * inner) * h;
        return _diagramMc(
          question:
              '【구멍 뚫린 원기둥】\n'
              '바깥 반지름 $outer, 안쪽 반지름 $inner, 높이 $h인\n'
              '구멍 뚫린 원기둥의 부피는 몇 π일까?',
          answer: 1,
          options: _numberOptions(coeff),
          explanation: '바깥 원기둥에서 안쪽 원기둥을 빼면 π(${outer * outer}−${inner * inner})×$h=${coeff}π야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['hollowCylinder'],
          markedSides: ['$outer', '$inner', '$h'],
        );
      case 2:
        final r = 3;
        final cylinderH = 4;
        final coneH = 3;
        final coeff = r * r * cylinderH + r * r * coneH ~/ 3;
        return _diagramMc(
          question:
              '【원기둥 위 원뿔】\n'
              '반지름 $r, 원기둥 높이 $cylinderH, 원뿔 높이 $coneH인\n'
              '합체 입체의 부피는 몇 π일까?',
          answer: 1,
          options: _numberOptions(coeff),
          explanation: '원기둥 계수는 ${r * r}×$cylinderH이고 원뿔 계수는 ${r * r}×$coneH÷3이야. 합은 ${coeff}π야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['cylinderCone'],
          markedSides: ['$r', '$cylinderH', '$coneH'],
        );
      case 3:
        return _diagramMc(
          question: '같은 밑면과 높이를 가진 원기둥 하나를 채우려면 같은 원뿔이 몇 개 필요할까?',
          answer: 1,
          options: _textOptions('3개', ['2개', '1개', '4개']),
          explanation: '원뿔 부피는 같은 원기둥의 1/3이야. 그래서 세 번 부으면 원기둥 하나가 돼.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['waterTransfer'],
        );
      default:
        final width = 2 + _random.nextInt(3);
        final height = 3 + _random.nextInt(3);
        // 가로 변을 회전축으로 돌리면 세로가 반지름, 가로가 원기둥 높이야.
        final coeff = height * height * width;
        return _diagramMc(
          question: '가로 $width, 세로 $height인 직사각형을 가로 변을 회전축으로 한 바퀴 돌린 입체의 부피는 몇 π일까?',
          answer: 1,
          options: _numberOptions(coeff),
          explanation: '직사각형이 회전하면 반지름 $height, 높이 $width인 원기둥이 돼. 부피는 π×${height}²×$width=${coeff}π야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['rectangleRotation'],
          markedSides: ['$width', '$height'],
        );
    }
  }

  /// M-GEO-56 구
  MathProblem _sphereProblem() {
    const radiusPool = [2, 3, 4, 5, 6, 9];
    final r = radiusPool[_random.nextInt(radiusPool.length)];
    final t = _random.nextInt(3);
    switch (t) {
      case 0:
        final surface = 4 * r * r;
        return _diagramMc(
          question: '반지름 $r인 구의 겉넓이는 몇 π야?',
          answer: 1,
          options: _numberOptions(surface),
          explanation: '구의 겉넓이는 4πr²이야. 계수 4×${r * r}=$surface라서 답은 ${surface}π야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['sphere'],
          markedSides: ['$r'],
        );
      case 1:
        final cube = r * r * r;
        final volume = _fractionPi(4 * cube, 3);
        return _diagramMc(
          question: '반지름 $r인 구의 부피는 몇 π일까?',
          answer: 1,
          options: _textOptions(volume, [
            _fractionPi(cube, 3),
            '${4 * cube}π',
            _fractionPi(2 * cube, 3),
            _fractionPi(3 * cube, 4),
          ]),
          explanation:
              '구의 부피는 (4⁄3)πr³이야. r=$r을 넣으면 (4⁄3)π×$cube=$volume야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['sphere'],
          markedSides: ['$r'],
        );
      default:
        return _diagramMc(
          question: '구의 겉넓이·부피 공식으로 옳은 짝은? (반지름 r)',
          answer: 1,
          options: _textOptions('S=4πr², V=(4⁄3)πr³', [
            'S=2πr, V=πr²',
            'S=πr², V=(1⁄3)πr²h',
            'S=4πr, V=4πr³',
            'S=πr³, V=4πr²',
          ]),
          explanation: '겉넓이는 4πr², 부피는 (4⁄3)πr³이야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['sphere'],
        );
    }
  }

  /// 수의 한국어 읽기 받침. 0·1·3·6·7·8과 10의 배수·100의 배수는 받침이 있다.
  bool _numberHasBatchim(int n) {
    final value = n.abs();
    if (value % 10 == 0) return true;
    const batchim = {1, 3, 6, 7, 8};
    return batchim.contains(value % 10);
  }

  String _batchimEun(int n) => _numberHasBatchim(n) ? '은' : '는';

  String _batchimIya(int n) => _numberHasBatchim(n) ? '이야' : '야';

  int _greatestCommonDivisor(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final remainder = x % y;
      x = y;
      y = remainder;
    }
    return x;
  }

  /// 저작 데이터에는 ASCII 빗금 대신 분수 빗금(U+2044)을 사용한다.
  /// 화면에서는 공통 수식 표시기가 이를 세로형 분수로 바꿔 보여 준다.
  String _fractionPi(int numerator, int denominator) {
    final divisor = _greatestCommonDivisor(numerator, denominator);
    final reducedNumerator = numerator ~/ divisor;
    final reducedDenominator = denominator ~/ divisor;
    if (reducedDenominator == 1) return '$reducedNumeratorπ';
    return '$reducedNumerator⁄$reducedDenominatorπ';
  }

  /// 고정 번호 보기를 5개로 맞춘다. 끝에만 덧대어 기존 정답 번호를 유지한다.
  List<String> _ensureFiveOptions(List<String> options, int answer) {
    final opts = [...options];
    if (opts.length < 5) {
      final correct = (answer >= 1 && answer <= opts.length) ? opts[answer - 1] : opts.first;
      for (final extra in _textOptionPad(correct, opts)) {
        if (opts.length >= 5) break;
        opts.add(extra);
      }
    }
    return opts;
  }

  /// 보기 글이 모자랄 때: 숫자가 있으면 전형적 계산 실수(±1, 2배, 부호), 아니면 분명한 오답 한 줄.
  List<String> _textOptionPad(String correct, List<String> already) {
    final out = <String>[];
    void add(String s) {
      if (s.isEmpty || s == correct || already.contains(s) || out.contains(s)) return;
      out.add(s);
    }

    final src = correct.trim();
    final first = RegExp(r'(-|−)?\d+').firstMatch(src);
    if (first != null) {
      final n = int.parse(first[0]!.replaceAll('−', '-'));
      for (final v in [n + 1, n - 1, 2 * n, n == 0 ? 1 : -n, n + 2]) {
        if (v == n) continue;
        final signed = v < 0 ? '−${v.abs()}' : '$v';
        add(src.substring(0, first.start) + signed + src.substring(first.end));
      }
    }
    const fillers = [
      '이것으로는 알 수 없다',
      '항상 그렇다',
      '항상 그렇지 않다',
      '값을 구할 수 없다',
    ];
    for (final f in fillers) {
      add(f);
    }
    return out;
  }

  List<String> _numberOptions(int correct, {String unit = ''}) {
    final values = <int>{correct};
    var delta = 1;
    while (values.length < 5) {
      values.add(max(1, correct + delta));
      if (correct - delta >= 1) {
        values.add(correct - delta);
      } else {
        values.add(correct + delta + 5);
      }
      delta += 1 + _random.nextInt(4);
    }
    final options = values.take(5).map((v) => '$v$unit').toList()
      ..shuffle(_random);
    final correctText = '$correct$unit';
    final idx = options.indexOf(correctText);
    if (idx != 0) {
      final temp = options[0];
      options[0] = correctText;
      options[idx] = temp;
    }
    return options;
  }

  List<String> _textOptions(String correct, List<String> pool) {
    final values = <String>[correct];
    final candidates = <String>{...pool}
      ..remove(correct);
    final shuffledCandidates = candidates.toList()..shuffle(_random);
    values.addAll(shuffledCandidates.take(4));
    if (values.length < 5) {
      for (final extra in _textOptionPad(correct, values)) {
        if (values.length >= 5) break;
        values.add(extra);
      }
    }
    values.shuffle(_random);
    final idx = values.indexOf(correct);
    if (idx != 0) {
      final temp = values[0];
      values[0] = correct;
      values[idx] = temp;
    }
    return values;
  }

  // ══════════════════════════════════════════════════════════
  // 2단계: 유형 생성기 (이등변 → 닮음)
  // 같은 문장 숫자만 바꾸기 금지 — 유형 축을 섞고 조건을 바꾼다.
  // ══════════════════════════════════════════════════════════

  int _typeCursor = 0;

  int _takeType(int n) => n <= 0 ? 0 : _typeCursor++ % n;

  /// 숫자 풀에서 고를 줄 번호. 유형 순서는 _takeType이 맡고, 숫자는 seed random으로 고른다.
  int _poolRow() => _random.nextInt(1 << 16);

  /// 숫자 뒤 반말 어미. 받침이 있으면 '이야', 없으면 '야'.
  /// 끝자리 2·4·5·9(이·사·오·구)만 받침이 없다. 소수와 두 자리 수도 끝자리로 본다.
  String _iya(Object n) {
    final t = '$n';
    final last = t.isEmpty ? '' : t[t.length - 1];
    return '$t${'2459'.contains(last) ? '야' : '이야'}';
  }

  bool _spokenBatchim(Object n) {
    final t = '$n';
    final last = t.isEmpty ? '' : t[t.length - 1];
    return !'2459'.contains(last);
  }

  /// 숫자와 은/는. 36은, 4는.
  String _eun(Object n) => '$n${_spokenBatchim(n) ? '은' : '는'}';

  /// 숫자와 이/가. 36이, 4가.
  String _iga(Object n) => '$n${_spokenBatchim(n) ? '이' : '가'}';

  /// 숫자와 을/를. 36을, 4를.
  String _eul(Object n) => '$n${_spokenBatchim(n) ? '을' : '를'}';

  /// 숫자와 과/와. 6과, 4와.
  String _gwa(Object n) => '$n${_spokenBatchim(n) ? '과' : '와'}';

  /// 영문 도형 이름 뒤 조사. L·M·N·R만 받침이 있는 소리로 읽어.
  bool _labelBatchim(String s) =>
      s.isNotEmpty && 'LMNRlmnr'.contains(s[s.length - 1]);

  String _labelEun(String s) => '$s${_labelBatchim(s) ? '은' : '는'}';
  String _labelIga(String s) => '$s${_labelBatchim(s) ? '이' : '가'}';
  String _labelEul(String s) => '$s${_labelBatchim(s) ? '을' : '를'}';
  String _labelGwa(String s) => '$s${_labelBatchim(s) ? '과' : '와'}';

  /// 숫자와 으로/로. 끝자리 1·7·8(ㄹ 받침)과 받침 없는 수는 '로'.
  String _ro(Object n) {
    final t = '$n';
    final last = t.isEmpty ? '' : t[t.length - 1];
    return '$t${'1782459'.contains(last) ? '로' : '으로'}';
  }

  /// 음수 부호를 수학 기호 '−'로 쓴 정수.
  String _signedNum(int n) => n < 0 ? '−${n.abs()}' : '$n';

  String _colonRatio(int p, int q) {
    final g = p.gcd(q);
    return '${p ~/ g}:${q ~/ g}';
  }

  List<String> _pickWrongs(String correct, List<String> candidates) {
    final out = <String>[];
    for (final candidate in candidates) {
      if (candidate.isEmpty || candidate == correct || out.contains(candidate)) {
        continue;
      }
      out.add(candidate);
      if (out.length == 3) break;
    }
    return out;
  }

  MathProblem _simItem({
    required String question,
    required String correct,
    required List<String> wrongs,
    required String explanation,
    required GeometryDiagramKind kind,
    List<String> labels = const [],
    List<String> markedSides = const [],
    bool showHeightLine = false,
  }) {
    final chosen = _pickWrongs(correct, wrongs);
    assert(
      chosen.length >= 3,
      '오답 보기가 부족해: $question / $correct / $wrongs',
    );
    return _diagramMcShuffled(
      question: question,
      answer: 1,
      explanation: explanation,
      options: _fourTexts(correct, chosen),
      kind: kind,
      labels: labels,
      markedSides: markedSides,
      showHeightLine: showHeightLine,
    );
  }

  T _pick<T>(List<T> items) => items[_random.nextInt(items.length)];

  List<String> _isoDegreeOptions(int correct, List<int> hints) {
    final values = <int>{correct};
    for (final hint in hints) {
      if (hint != correct && hint > 0 && hint < 180) values.add(hint);
    }
    var step = 10;
    while (values.length < 5) {
      if (correct + step < 180) values.add(correct + step);
      if (values.length >= 5) break;
      if (correct - step > 0) values.add(correct - step);
      step += 10;
    }
    final options = values.take(5).map((v) => '$v°').toList();
    final idx = options.indexOf('$correct°');
    if (idx > 0) {
      final temp = options[0];
      options[0] = options[idx];
      options[idx] = temp;
    }
    return options;
  }

  /// M-GEO-18 같은 변 → 같은 각 — 4개 핵심 유형
  MathProblem _isoscelesEqualSidesProblem() {
    final type = _takeType(4);
    var base = 32 + 2 * _random.nextInt(18);
    if (base == 60) base = 50;
    final vertex = 180 - 2 * base;
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick([
            'AB=AC인 이등변삼각형 ABC에서 ∠B=$base°야. ∠C의 크기는?',
            'AB=AC이고 밑각 ∠B=$base°야. 다른 밑각 ∠C는?',
            '△ABC에서 AB=AC, ∠ABC=$base°야. ∠ACB는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(base, [
            vertex,
            180 - base,
            90,
            180 - vertex,
          ]),
          explanation: '같은 변 AB, AC의 맞은편 각은 각각 ∠C, ∠B이므로 ∠B=∠C=$base°야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't0'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['', '$base°', '?'],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick([
            'AB=AC인 이등변삼각형에서 꼭지각 ∠A=$vertex°야. 밑각 ∠B는?',
            'AB=AC, ∠BAC=$vertex°야. 한 밑각의 크기는?',
            '이등변삼각형 ABC에서 AB=AC이고 꼭지각이 $vertex°야. ∠C는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(base, [
            vertex,
            180 - vertex,
            vertex ~/ 2,
            90,
          ]),
          explanation: '두 밑각이 같으므로 (180−$vertex)÷2=$base°야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't1'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['$vertex°', '?', '?'],
        );
      case 2:
        final exterior = 180 - base;
        return _diagramMcShuffled(
          question: _pick([
            'AB=AC, ∠B=$base°이고 BC를 C 너머의 D까지 연장했어. 외각 ∠ACD는?',
            'AB=AC인 이등변삼각형에서 밑각이 $base°야. 밑각 ∠C의 이웃 외각은?',
            '△ABC에서 AB=AC, ∠ACB=$base°야. 변 BC를 연장한 외각 ∠ACD의 크기는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(exterior, [
            base,
            vertex,
            90,
            vertex + base,
          ]),
          explanation:
              '∠C=$base°이고 ∠ACD는 ∠C와 이웃한 외각이므로 180−$base=$exterior°야. 외각은 꼭지각+다른 밑각=$vertex+$base와도 같아.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC_external', '$exterior°', 't2'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['', '$base°', '$base°'],
        );
      default:
        final difference = (vertex - base).abs();
        final larger = vertex > base;
        return _diagramMcShuffled(
          question: _pick([
            'AB=AC인 이등변삼각형에서 꼭지각이 밑각보다 $difference° ${larger ? '더 커' : '더 작아'}. 꼭지각은?',
            'AB=AC이고 꼭지각과 밑각의 차가 $difference°이며 꼭지각이 더 ${larger ? '더 커' : '더 작아'}. 꼭지각의 크기는?',
            '이등변삼각형 ABC에서 AB=AC, 꼭지각=밑각${larger ? '+' : '−'}$difference°야. ∠A는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(vertex, [
            base,
            difference,
            180 - difference,
            90,
          ]),
          explanation:
              '밑각을 x°로 두면 꼭지각은 ${larger ? 'x+$difference' : 'x−$difference'}°이고 2x+꼭지각=180°이므로 꼭지각은 $vertex°야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't3'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['?', 'x°', 'x°'],
        );
    }
  }

  /// M-GEO-19 같은 각 → 같은 변 — 4개 핵심 유형
  MathProblem _isoscelesEqualAnglesProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        final angle = 40 + 5 * _random.nextInt(9);
        final withNumber = _random.nextBool();
        return _diagramMcShuffled(
          question: withNumber
              ? _pick([
                  '△ABC에서 ∠B=∠C=$angle°야. 길이가 같은 변은?',
                  '∠ABC=∠ACB=$angle°일 때 같은 길이의 변은?',
                ])
              : '△ABC에서 ∠B=∠C야. 항상 길이가 같은 변은?',
          answer: 1,
          options: _textOptions('AB=AC', [
            'AB=BC',
            'AC=BC',
            '세 변이 모두 같다',
            '결정할 수 없다',
          ]),
          explanation: '∠B의 대변은 AC, ∠C의 대변은 AB이므로 AB=AC야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't0'],
          markedAngles: withNumber
              ? ['', '$angle°', '$angle°']
              : const ['', '·1', '·1'],
        );
      case 1:
        final angle = 35 + 5 * _random.nextInt(8);
        final withNumber = _random.nextBool();
        return _diagramMcShuffled(
          question: withNumber
              ? _pick([
                  '△ABC에서 ∠A=∠B=$angle°야. 같은 길이의 변은?',
                  '∠BAC=∠ABC=$angle°일 때 대변이 같은 짝은?',
                ])
              : '△ABC에서 ∠A=∠B야. 길이가 같은 변의 짝은?',
          answer: 1,
          options: _textOptions('BC=AC', [
            'AB=BC',
            'AB=AC',
            '세 변이 모두 같다',
            '결정할 수 없다',
          ]),
          explanation: '∠A의 대변은 BC, ∠B의 대변은 AC이므로 BC=AC야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AC_BC', 't1'],
          markedAngles: withNumber
              ? ['$angle°', '$angle°', '']
              : const ['·1', '·1', ''],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '삼각형에서 두 내각의 크기가 같을 때 바로 알 수 있는 것은?',
            '같은 두 각이 있는 삼각형에 대해 옳은 것은?',
            '두 내각만 같아도 반드시 성립하는 것은?',
            '∠B=∠C일 때 바로 말할 수 있는 성질은?',
          ]),
          answer: 1,
          options: _textOptions('그 두 각의 대변 길이가 같다', [
            '반드시 정삼각형이다',
            '반드시 직각삼각형이다',
            '넓이가 정해진다',
            '세 변이 모두 다르다',
          ]),
          explanation:
              '같은 두 각의 대변이 같으므로 그 삼각형은 이등변삼각형이야. 세 변이 모두 같다고 단정할 수는 없어.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't2'],
          markedAngles: const ['', '·1', '·1'],
        );
      default:
        final triples = <(int, int, int)>[
          (70, 70, 40),
          (80, 80, 20),
          (65, 65, 50),
          (75, 75, 30),
          (50, 50, 80),
          (40, 40, 100),
          (55, 55, 70),
        ];
        final (angA, angB, angC) = _pick(triples);
        final twoLongest = angA == angB && angA > angC;
        final correct = twoLongest ? 'BC와 AC' : 'AB';
        return _diagramMcShuffled(
          question: '△ABC에서 ∠A=$angA°, ∠B=$angB°, ∠C=$angC°야. 가장 긴 변은?',
          answer: 1,
          options: _textOptions(correct, const [
            'AB',
            'BC와 AC',
            'BC만',
            'AC만',
            '세 변이 모두 같다',
          ]),
          explanation: twoLongest
              ? '가장 큰 각은 ∠A와 ∠B이므로 각각의 대변 BC와 AC가 같고 공동으로 가장 길어. AB는 가장 작은 ∠C의 대변이야.'
              : '가장 큰 각은 ∠C이므로 그 대변 AB가 가장 길어. ∠A=∠B이므로 BC=AC는 더 짧아.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AC_BC', 't3'],
          markedAngles: ['$angA°', '$angB°', '$angC°'],
        );
    }
  }

  /// M-GEO-20 꼭지각·밑각 계산 — 4개 핵심 유형
  MathProblem _isoscelesAngleCalcProblem() {
    final type = _takeType(4);
    final base = 20 + 2 * _random.nextInt(25);
    final vertex = 180 - 2 * base;
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick([
            '이등변삼각형의 꼭지각이 $vertex°일 때 한 밑각은?',
            'AB=AC이고 꼭지각 ∠A=$vertex°야. 밑각 ∠B는?',
            '꼭지각이 $vertex°인 이등변삼각형에서 밑각의 크기는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(base, [
            vertex,
            180 - vertex,
            vertex ~/ 2,
            90,
          ]),
          explanation:
              '(180−$vertex)÷2=$base°야. 검산: $base+$base+$vertex=180.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't0'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['$vertex°', '?', '?'],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick([
            '이등변삼각형의 한 밑각이 $base°일 때 꼭지각은?',
            'AB=AC이고 밑각 ∠B=$base°야. 꼭지각 ∠A는?',
            '밑각이 $base°인 이등변삼각형에서 꼭지각의 크기는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(vertex, [base, 180 - base, 2 * base, 90]),
          explanation: '180−2×$base=$vertex°야. 검산: $base+$base+$vertex=180.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't1'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['?', '$base°', '$base°'],
        );
      case 2:
        final ratio = 1 + _random.nextInt(4);
        final ratioBase = 180 ~/ (ratio + 2);
        final ratioVertex = ratio * ratioBase;
        return _diagramMcShuffled(
          question: _pick([
            '이등변삼각형에서 꼭지각이 밑각의 $ratio배야. 한 밑각의 크기는?',
            'AB=AC이고 꼭지각이 밑각의 $ratio배일 때 밑각은?',
            '꼭지각이 밑각의 $ratio배인 이등변삼각형에서 밑각 x의 값은?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(ratioBase, [
            ratioVertex,
            180 - ratioVertex,
            90,
            ratioBase * 2,
          ]),
          explanation:
              '밑각을 x°라 하면 2x+${ratio}x=180°이므로 x=$ratioBase°야. 꼭지각은 $ratioVertex°야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't2'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['${ratio}x°', 'x°', 'x°'],
        );
      default:
        final half = vertex ~/ 2;
        return _diagramMcShuffled(
          question: _pick([
            'AB=AC이고 ∠A=$vertex°야. ∠A의 이등분선 AD를 그었을 때 ∠BAD는?',
            '이등변삼각형 ABC에서 AB=AC, 꼭지각 $vertex°의 이등분선이 AD야. ∠CAD는?',
            '꼭지각 $vertex°인 이등변삼각형에서 꼭지각을 이등분한 한 각은?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(half, [vertex, base, 90, vertex - half]),
          explanation: 'AD가 ∠A를 이등분하므로 ∠BAD=$vertex÷2=$half°야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC_bisector', 't3'],
          markedSides: const ['·1', '', '·1'],
          markedAngles: ['$vertex°', '', ''],
        );
    }
  }

  /// M-GEO-21 이등변 판단 — 4개 핵심 유형
  MathProblem _isoscelesJudgeProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        final askInsufficient = _random.nextBool();
        final insufficient = _pick(const [
          '한 외각이 100°이다',
          '한 각이 70°이다',
          '넓이가 주어졌다',
          '한 외각이 120°이다',
        ]);
        final sufficient = _pick(const [
          '두 내각의 크기가 같다',
          '두 변의 길이가 같다',
          '∠B=∠C이다',
          '두 밑각이 같다',
        ]);
        return _diagramMcShuffled(
          question: askInsufficient
              ? _pick(const [
                  '다음 중 이등변삼각형이라고 단정할 수 없는 조건은?',
                  '정보만으로는 이등변이라고 말할 수 없는 것은?',
                ])
              : _pick(const [
                  '다음 중 반드시 이등변삼각형이 되는 조건은?',
                  '이등변삼각형이라고 단정할 수 있는 조건은?',
                ]),
          answer: 1,
          options: askInsufficient
              ? _textOptions(insufficient, const [
                  '두 내각이 같다',
                  '두 변의 길이가 같다',
                  '∠B=∠C이다',
                  '두 밑각이 같다',
                ])
              : _textOptions(sufficient, const [
                  '한 각이 60°이다',
                  '넓이가 주어졌다',
                  '한 외각이 120°이다',
                  '가장 긴 변이 하나 있다',
                ]),
          explanation: askInsufficient
              ? '각·외각·넓이 하나만으로는 나머지 두 각 또는 두 변의 관계를 알 수 없어 이등변이라고 단정할 수 없어. 이등변이 아니라고 말할 수도 없어.'
              : '두 변 또는 두 각이 같으면 그 대변·대각도 같으므로 반드시 이등변삼각형이야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['unknown', 't0'],
        );
      case 1:
        final scalene = _pick(const [
          (40, 60, 80),
          (30, 70, 80),
          (45, 55, 80),
          (20, 60, 100),
          (35, 65, 80),
        ]);
        final describe = '세 각이 ${scalene.$1}°, ${scalene.$2}°, ${scalene.$3}°';
        final askWhich = _random.nextBool();
        return _diagramMcShuffled(
          question: askWhich
              ? _pick(['다음 중 이등변삼각형이 아닌 것은?', '아래 조건 중 부등변삼각형인 것은?'])
              : '$describe인 삼각형에 대해 옳은 것은?',
          answer: 1,
          options: askWhich
              ? _textOptions(describe, const [
                  '두 각이 모두 50°',
                  '세 각이 모두 60°',
                  '두 변이 같다',
                  '∠B=∠C이다',
                ])
              : _textOptions('이등변이 아니다', const [
                  '이등변이다',
                  '정삼각형이다',
                  '단정할 수 없다',
                  '세 변이 같다',
                ]),
          explanation:
              '${scalene.$1}°·${scalene.$2}°·${scalene.$3}°는 세 각이 모두 달라 대응하는 세 변도 모두 달라. 정보 부족이 아니라 이등변이 아니야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['scalene', 't1'],
          markedAngles: ['${scalene.$1}°', '${scalene.$2}°', '${scalene.$3}°'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '정삼각형과 이등변삼각형의 관계로 옳은 것은?',
            '정삼각형은 이등변삼각형인가?',
            '다음 중 정삼각형과 이등변의 포함 관계로 옳은 것은?',
          ]),
          answer: 1,
          options: _textOptions('정삼각형은 이등변삼각형이기도 하다', const [
            '둘은 공통점이 없다',
            '이등변은 항상 정삼각형이다',
            '정삼각형에는 같은 변이 없다',
            '정삼각형에는 같은 각이 두 개뿐이다',
          ]),
          explanation:
              '정삼각형은 세 변이 같으므로 그중 어느 두 변을 골라도 같은 두 변을 가진 이등변삼각형이야. 거꾸로 이등변이 항상 정삼각형은 아니야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['equilateral', 't2'],
          markedSides: const ['·1', '·1', '·1'],
          markedAngles: const ['60°', '60°', '60°'],
        );
      default:
        final equal = 4 + _random.nextInt(6);
        final baseSide = equal + 1 + _random.nextInt(4);
        return _diagramMcShuffled(
          question: '△ABC에서 AB=$equal, AC=$equal, BC=${_iya(baseSide)}. 옳은 것은?',
          answer: 1,
          options: _textOptions('이등변이며 ∠B=∠C', const [
            '정삼각형이다',
            '∠A=∠B',
            '직각삼각형이다',
            '이등변이 아니다',
          ]),
          explanation:
              'AB=AC=$equal이므로 이등변삼각형이고, 같은 변의 맞은편 각인 ∠B와 ∠C가 같아. BC는 밑변이야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['AB_AC', 't3'],
          markedSides: ['$equal', '$baseSide', '$equal'],
          markedAngles: const ['', '·1', '·1'],
        );
    }
  }

  /// M-GEO-22 외심 정의·작도
  MathProblem _circumcenterDefProblem() {
    final t = _takeType(8);
    switch (t) {
      case 5:
        final n = _pick(const [5, 6, 7, 8, 9, 11, 12, 13, 14, 15]);
        return _diagramMcShuffled(
          question: '점 P가 선분 AB의 수직이등분선 위에 있고 PA = $n일 때 PB의 길이는?',
          answer: 1,
          options: _fourTexts('$n', ['${2 * n}', '${n + 2}', '${n - 2}']),
          explanation:
              '수직이등분선 위의 점은 선분의 양 끝에서 거리가 같아. 그래서 PB = PA = ${_iya(n)}.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 6:
        final pair = _pick(const [(6, 10), (7, 12), (8, 11), (5, 9), (9, 14), (10, 13), (6, 8), (7, 10)]);
        final ab = pair.$1;
        final bc = pair.$2;
        return _diagramMcShuffled(
          question:
              '△ABC에서 변 AC의 수직이등분선이 변 BC와 만나는 점을 D라 하자. '
              'AB = $ab, BC = $bc일 때 △ABD의 둘레는?',
          answer: 1,
          options: _fourTexts('${ab + bc}', ['$bc', '${ab + 2 * bc}', '${2 * ab + bc}']),
          explanation:
              'D는 AC의 수직이등분선 위에 있으니까 DA = DC야. '
              '둘레는 AB + BD + DA = AB + BD + DC = AB + BC = $ab + $bc = ${_iya(ab + bc)}.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 7:
        return _diagramMcShuffled(
          question:
              '외심 O에서 변 BC에 내린 수선의 발을 M이라 하자. '
              'OB = OC, OM은 공통, ∠OMB = ∠OMC = 90°라서 △OBM ≡ △OCM이야. 이때 쓴 합동 조건은?',
          answer: 1,
          options: _textOptions('RHS', ['RHA', 'SSS', 'ASA']),
          explanation:
              '빗변 OB = OC와 다른 한 변 OM이 같은 직각삼각형이니까 RHS 합동이야. '
              '그래서 BM = CM이고, OM은 BC의 수직이등분선이 돼.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 0:
        return _diagramMc(
          question: '외심은 어떤 세 직선의 교점이야?',
          answer: 1,
          options: _textOptions('세 변의 수직이등분선', [
            '세 각의 이등분선',
            '세 중선',
            '세 높이',
            '한 중선과 두 높이',
          ]),
          explanation: '외심 = 세 변의 수직이등분선의 교점 (외접원의 중심).',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 1:
        return _diagramMc(
          question: '외심 O를 중심으로 하는 원이 지나는 점은?',
          answer: 1,
          options: _textOptions('세 꼭짓점 A, B, C', [
            '세 변의 중점만',
            '내접하는 접점',
            '높이의 발만',
            '한 꼭짓점만',
          ]),
          explanation: '외접원은 세 꼭짓점을 지나. OA=OB=OC=R.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 2:
        return _diagramMc(
          question: '외심을 구할 때 실제로 필요한 최소 수직이등분선 개수는?',
          answer: 1,
          options: _textOptions('2개 (교점이 외심, 셋째는 검증)', [
            '반드시 3개 모두',
            '1개면 충분',
            '4개',
            '중선 2개',
          ]),
          explanation: '두 수직이등분선의 교점이 곧 외심이고, 셋째는 자동으로 지나.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 4:
        return _diagramMcShuffled(
          question:
              '외심 O가 AB의 수직이등분선 위에 있고 M이 AB의 중점이야. '
              'AM = BM, ∠OMA = ∠OMB = 90°, OM은 공통이니까 '
              '△OAM ≡ △OBM이고 OA = OB야. 이때 쓴 합동 조건은?',
          answer: 1,
          options: _textOptions('SAS', ['RHS', 'ASA', 'SSS']),
          explanation:
              '두 변 AM = BM, OM 공통과 그 끼인각 90°가 같으니까 SAS 합동이야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      default:
        return _diagramMc(
          question: '내심과 외심을 비교할 때, 외심만의 특징은?',
          answer: 1,
          options: _textOptions('꼭짓점까지의 거리가 같다', [
            '변까지의 거리가 같다',
            '각의 이등분선으로 만든다',
            '항상 삼각형 내부에만 있다',
            '중선의 교점이다',
          ]),
          explanation:
              '외심: 꼭짓점 거리 동일(R). 내심: 변까지 거리 동일(r). 위치는 예각/직각/둔각에 따라 다름.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
    }
  }

  /// M-GEO-23 외심 위치
  MathProblem _circumcenterPositionProblem() {
    final t = _takeType(6);
    switch (t) {
      case 4:
        final kind = _random.nextInt(3);
        final angles = _pick(switch (kind) {
          0 => const [(50, 60, 70), (55, 60, 65), (45, 65, 70), (40, 60, 80), (50, 55, 75), (48, 62, 70)],
          1 => const [(90, 30, 60), (90, 35, 55), (90, 40, 50), (90, 25, 65), (90, 20, 70), (90, 45, 45)],
          _ => const [(100, 30, 50), (110, 40, 30), (120, 25, 35), (95, 45, 40), (130, 20, 30), (105, 35, 40)],
        });
        final list = [angles.$1, angles.$2, angles.$3]..shuffle(_random);
        final big = angles.$1;
        final name = ['예각삼각형', '직각삼각형', '둔각삼각형'][kind];
        final where = ['삼각형의 내부', '빗변의 중점', '삼각형의 외부'][kind];
        return _diagramMcShuffled(
          question: '세 내각이 ${list[0]}°, ${list[1]}°, ${list[2]}°인 삼각형의 외심은 어디에 있어?',
          answer: 1,
          options: _textOptions(where, [
            for (final w in ['삼각형의 내부', '빗변의 중점', '삼각형의 외부', '한 꼭짓점'])
              if (w != where) w,
          ]),
          explanation: '가장 큰 각이 $big°라서 $name이야. 그래서 외심은 $where에 있어.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 5:
        final pair = _pick(const [(30, 40), (25, 35), (20, 50), (35, 45), (30, 50), (40, 45), (60, 70), (50, 60), (55, 65), (45, 50)]);
        final c = 180 - pair.$1 - pair.$2;
        final where = c > 90 ? '삼각형의 외부' : '삼각형의 내부';
        return _diagramMcShuffled(
          question: '△ABC에서 ∠A = ${pair.$1}°, ∠B = ${pair.$2}°일 때 외심 O의 위치는?',
          answer: 1,
          options: _textOptions(where, [
            for (final w in ['삼각형의 내부', '삼각형의 외부', '변 AB의 중점', '꼭짓점 C'])
              if (w != where) w,
          ]),
          explanation:
              '∠C = 180° − ${pair.$1}° − ${pair.$2}° = $c°야. '
              '${c > 90 ? '둔각이 있으니까 외심은 삼각형 밖' : '세 각이 모두 예각이니까 외심은 삼각형 안'}에 있어.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 0:
        return _diagramMc(
          question: '둔각삼각형의 외심은 어디에 있어?',
          answer: 1,
          options: _textOptions('삼각형의 외부', [
            '항상 내부',
            '한 변의 중점',
            '꼭짓점',
            '항상 빗변 위',
          ]),
          explanation: '둔각삼각형의 외심은 삼각형 밖에 있어.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 1:
        return _diagramMc(
          question: '예각삼각형의 외심 위치로 옳은 것은?',
          answer: 1,
          options: _textOptions('삼각형의 내부', [
            '반드시 외부',
            '빗변의 중점',
            '한 꼭짓점',
            '변 위',
          ]),
          explanation: '세 각이 모두 예각이면 외심은 내부에 있어.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 2:
        return _diagramMc(
          question: '직각삼각형의 외심 위치는?',
          answer: 1,
          options: _textOptions('빗변의 중점', [
            '직각 꼭짓점',
            '항상 외부',
            '내심과 같다',
            '무게중심',
          ]),
          explanation: '직각삼각형: 외심 = 빗변의 중점, 외접원 지름 = 빗변.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
      default:
        return _diagramMc(
          question: '삼각형의 한 각이 둔각이면 외심·내심의 위치 관계로 알맞은 것은?',
          answer: 1,
          options: _textOptions('외심은 외부, 내심은 항상 내부', [
            '둘 다 외부',
            '둘 다 내부',
            '외심은 내부, 내심은 외부',
            '위치가 항상 같다',
          ]),
          explanation: '내심은 각의 이등분선 교점이라 항상 내부. 외심만 둔각 시 외부.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
    }
  }

  /// M-GEO-24 외심 거리. 한 유형이 10문항의 30%를 넘지 않게 9유형을 순환한다.
  MathProblem _circumcenterRadiusProblem() {
    const typeCount = 9;
    final t = _takeType(typeCount);
    final row = _poolRow();
    switch (t) {
      case 0:
        const angles = [40, 48, 50, 54, 58, 64, 70];
        final a = angles[row % angles.length];
        final boc = 2 * a;
        return _diagramMcShuffled(
          question: '점 O가 △ABC의 외심이고 ∠A = $a°일 때 ∠BOC의 크기는?',
          answer: 1,
          options: _fourTexts('$boc°', ['$a°', '${180 - a}°', '${a + 6}°']),
          explanation:
              'OA = OB = OC라서 △OAB, △OAC는 이등변삼각형이야. '
              '∠OAB = x, ∠OAC = y라 하면 ∠OBA = x, ∠OCA = y이고, '
              'AO의 연장선 위 점 D를 잡으면 외각이라 ∠BOD = 2x, ∠COD = 2y야. '
              '그래서 ∠BOC = 2(x + y) = 2∠A = $boc°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 1:
        const angles = [40, 48, 50, 54, 58, 64, 70];
        final a = angles[row % angles.length];
        final obc = 90 - a;
        return _diagramMcShuffled(
          question: '△ABC의 외심이 O이고 ∠A=$a°일 때 ∠OBC의 크기는?',
          answer: 1,
          options: _fourTexts('$obc°', ['$a°', '${2 * a}°', '${180 - 2 * a}°']),
          explanation:
              'OA=OB=OC라 △OBC는 이등변삼각형이야. '
              '△OAB, △OAC도 이등변이라 외각으로 보면 ∠BOC = 2∠A이고, '
              '∠OBC = (180° − 2∠A)÷2 = 90° − ∠A = $obc°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 2:
        const centrals = [100, 110, 130, 140, 150, 160];
        final central = centrals[row % centrals.length];
        final half = central ~/ 2;
        return _diagramMcShuffled(
          question: '외심 O에 대해 ∠BOC = $central°일 때 ∠A의 크기는? (∠A는 예각)',
          answer: 1,
          options: _fourTexts(
            '$half°',
            ['$central°', '${180 - central}°', '${180 - half}°'],
          ),
          explanation: '∠BOC = 2∠A이니까 ∠A = $central° ÷ 2 = $half°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 3:
        const pairs = [(25, 40), (20, 30), (15, 35), (28, 22), (24, 32), (16, 40)];
        final pair = pairs[row % pairs.length];
        final p = pair.$1;
        final q = pair.$2;
        final answer = 90 - p - q;
        return _diagramMcShuffled(
          question: '외심 O에서 ∠OBA = $p°, ∠OCB = $q°일 때 ∠OAC의 크기는?',
          answer: 1,
          options: _fourTexts('$answer°', ['${p + q}°', '${90 + p}°', '$q°']),
          explanation:
              'OA = OB = OC라서 이등변삼각형이 세 개 생겨. '
              '밑각을 하나씩 고르면 합이 90°야. '
              '∠OAC = 90° − $p° − $q° = $answer°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 4:
        final item = _circumcenterBaseSplit(row);
        return _diagramMcShuffled(
          question:
              '외심 O에서 ∠OAB = ${item.$1}°, ∠OAC = ${item.$2}°일 때 ∠OBC의 크기는?',
          answer: 1,
          options: _fourTexts(
            '${item.$3}°',
            ['${item.$1 + item.$2}°', '${item.$3 * 2}°', '${(item.$1 + item.$2) * 2}°'],
          ),
          explanation:
              '∠OBA = ∠OAB = ${item.$1}°, ∠OCA = ∠OAC = ${item.$2}°야. '
              '세 밑각의 합이 90°니까 ∠OBC = 90° − ${item.$1}° − ${item.$2}° = ${item.$3}°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 5:
        const obtuse = [100, 105, 110, 125, 130, 140, 150];
        final a = obtuse[row % obtuse.length];
        final small = 2 * (180 - a);
        return _diagramMcShuffled(
          question:
              '∠A = $a°인 둔각삼각형 ABC의 외심을 O라 할 때 ∠BOC의 크기는? (180°보다 작은 각)',
          answer: 1,
          options: _fourTexts('$small°', ['${2 * a}°', '$a°', '${180 - a}°']),
          explanation:
              '둔각이면 외심 O는 변 BC 너머 삼각형 밖에 있어. '
              '△OAB, △OAC는 이등변이라 ∠OAB = ∠OBA = x, ∠OAC = ∠OCA = y이고 x + y = ∠A야. '
              '∠AOB = 180° − 2x, ∠AOC = 180° − 2y이니까 '
              '∠BOC = 360° − 2(x + y) = 360° − 2×$a° = $small°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 6:
        return _diagramMc(
          question: '외심 O에 대해 항상 같은 길이인 것은?',
          answer: 1,
          options: _textOptions('OA, OB, OC', [
            '세 변의 길이',
            '세 각',
            '세 중선',
            'O에서 변까지의 거리',
          ]),
          explanation: 'OA=OB=OC=R (외접원 반지름).',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      case 7:
        return _diagramMc(
          question: '외접원의 반지름이 R일 때 OA의 길이는? (O는 외심)',
          answer: 1,
          options: _textOptions('R', ['2R', 'R/2', '변의 길이에 따라 다름', '항상 1']),
          explanation: '정의상 OA=R이야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      default:
        return _diagramMc(
          question: '외심에서 꼭짓점까지 거리가 같지 않다면 그 점은?',
          answer: 1,
          options: _textOptions('외심이 아니다', [
            '여전히 외심이다',
            '내심이다',
            '무게중심이다',
            '수심이다',
          ]),
          explanation: '외심의 정의는 세 꼭짓점에서 등거리인 점이야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
    }
  }

  (int, int, int) _circumcenterBaseSplit(int row) {
    const pairs = [(30, 20), (25, 15), (35, 20), (32, 22), (24, 18), (28, 16), (22, 16)];
    final pair = pairs[row % pairs.length];
    return (pair.$1, pair.$2, 90 - pair.$1 - pair.$2);
  }

  /// M-GEO-25 직각삼각형 외심 응용
  /// 직각변만 주고 빗변을 구하는 계산은 피타고라스(M-GEO-34)에 둔다.
  /// 외접원 넓이는 여기서 빗변을 주는 형태(빗변 → R → 넓이)만 다루고,
  /// 직각변을 주는 넓이 계산은 M-GEO-34에 둔다.
  MathProblem _circumcenterRightTriangleProblem() {
    const typeCount = 6;
    final t = _takeType(typeCount);
    final row = _poolRow();
    const evens = [8, 10, 12, 14, 16, 18, 20, 22];
    switch (t) {
      case 0:
        final c = evens[row % evens.length];
        final r = c ~/ 2;
        return _diagramMcShuffled(
          question: '빗변의 길이가 $c인 직각삼각형의 외접원 반지름은?',
          answer: 1,
          options: _numberOptions(r),
          explanation: '직각삼각형에서 빗변이 외접원의 지름이니까 R = 빗변 ÷ 2 = $c ÷ 2 = ${_iya(r)}.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
      case 1:
        const angles = [20, 25, 35, 40, 50, 55];
        final b = angles[row % angles.length];
        final amc = 2 * b;
        return _diagramMcShuffled(
          question:
              '∠C = 90°인 직각삼각형 ABC에서 M이 빗변 AB의 중점이고 ∠B = $b°일 때 ∠AMC의 크기는?',
          answer: 1,
          options: _fourTexts('$amc°', ['$b°', '${90 - b}°', '${180 - amc}°']),
          explanation:
              'M은 외심이라 MB = MC야. △MBC는 이등변이라 ∠MCB = $b°이고, '
              '∠AMC는 그 삼각형의 외각이니까 $b° + $b° = $amc°야.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
      case 2:
        final c = evens[row % evens.length];
        final r = c ~/ 2;
        return _diagramMcShuffled(
          question: '빗변 AB=$c인 직각삼각형 ABC(∠C=90°)에서 외심을 M이라 할 때 CM의 길이는?',
          answer: 1,
          options: _numberOptions(r),
          explanation: 'M은 AB 중점이고 MA=MB=MC=R=$r이므로 CM=${_iya(r)}.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
      case 3:
        return _diagramMc(
          question: '직각삼각형의 외심은 어디에 있어?',
          answer: 1,
          options: _textOptions('빗변의 중점', [
            '직각 꼭짓점',
            '내부의 임의의 점',
            '항상 외부',
            '내심과 같다',
          ]),
          explanation: '빗변의 중점이 외심이고, 빗변이 외접원 지름이야.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
      case 5:
        // A6 외접원 넓이: 빗변 → R → 넓이. π는 그대로 남긴다.
        final c = evens[row % evens.length];
        final r = c ~/ 2;
        return _diagramMcShuffled(
          question: '빗변의 길이가 $c인 직각삼각형의 외접원의 넓이는?',
          answer: 1,
          options: _fourTexts('${r * r}π', ['${c * c}π', '$cπ', '${r * r}']),
          explanation:
              '빗변이 외접원의 지름이니까 R = $c ÷ 2 = ${_iya(r)}. 넓이는 πR² = π × $r² = ${r * r}π야. '
              '${c * c}π는 지름을 반지름으로 쓴 값, $cπ는 원의 둘레, ${_eun(r * r)} π를 빠뜨린 값이야.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
      default:
        // 문항 줄의 '탈레스'가 대전 제외 표식이다. 학습 생성은 유지한다.
        return _diagramMc(
          question: '직각삼각형에서 빗변을 지름으로 하는 원에 대한 탈레스의 정리로 옳은 것은?',
          answer: 1,
          options: _textOptions('빗변을 제외한 꼭짓점의 각은 90°', [
            '세 각이 모두 60°',
            '내심이 빗변 중점',
            '넓이가 빗변²',
            '두 예각의 합이 90°가 아니다',
          ]),
          explanation: '지름에 대한 원주각은 90°야. 이 설명을 탈레스의 정리라고 불러.',
          kind: GeometryDiagramKind.circumcenterProof,
          labels: const ['right'],
        );
    }
  }

  /// M-GEO-26 외심과 원주각. 각의 이름과 관계만 소개하고, 도수 계산은 M-GEO-49에 둔다.
  MathProblem _centralInscribedAngleProblem() {
    final t = _takeType(12);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '외접원의 중심에서 호 AB를 보는 각을 무엇이라고 해?',
          answer: 1,
          options: _textOptions('중심각', ['원주각', '내심의 각', '엇각']),
          explanation: '외심에서 같은 호를 보는 각이 중심각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 1:
        return _diagramMc(
          question: '원 위의 점 P에서 호 AB를 보는 각 ∠APB를 무엇이라고 해?',
          answer: 1,
          options: _textOptions('원주각', ['중심각', '맞꼭지각', '동위각']),
          explanation: '원 위의 점에서 같은 호를 보는 각이 원주각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 2:
        return _diagramMc(
          question: '중심각과 원주각은 어떤 원 위에서 비교해?',
          answer: 1,
          options: _textOptions('같은 원', [
            '반지름만 같으면 다른 원도 된다',
            '아무 원이나 된다',
            '내접원이면 된다',
          ]),
          explanation: '중심각과 원주각은 같은 원의 같은 호에서만 비교해.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 3:
        return _diagramMc(
          question: '같은 호를 보는 두 원주각의 크기는?',
          answer: 1,
          options: _textOptions('서로 같다', [
            '항상 합이 90°',
            '항상 합이 180°',
            '중심각과 같다',
          ]),
          explanation: '한 원에서 같은 호를 보는 원주각은 크기가 같아.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 4:
        return _diagramMc(
          question: '한 원에서 호 AB를 보는 원주각이 두 개일 때 그 관계는?',
          answer: 1,
          options: _textOptions('크기가 같다', ['합이 90°', '합이 180°', '서로 수직']),
          explanation: '같은 호를 보면 원 위의 점이 달라도 원주각은 같아.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 5:
        return _diagramMc(
          question: '다른 원에 있는 점이 길이가 같은 현을 본다고 원주각이 같다고 할 수 있을까?',
          answer: 1,
          options: _textOptions('같은 원이 아니면 알 수 없다', [
            '항상 같다',
            '항상 절반이다',
            '항상 90°이다',
          ]),
          explanation: '현의 길이만 같다고 다른 원의 원주각까지 같다고 할 수는 없어.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 6:
        return _diagramMc(
          question: '한 원에서 같은 호를 볼 때 중심각과 원주각의 관계로 옳은 것은?',
          answer: 1,
          options: _textOptions('원주각은 중심각의 절반', [
            '두 각은 항상 같다',
            '원주각은 중심각의 두 배',
            '합이 항상 180°',
          ]),
          explanation: '같은 원에서 원주각은 같은 호를 보는 중심각의 절반이야. 도수 계산은 원의 원주각에서 이어가.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 7:
        return _diagramMc(
          question: '중심각은 같은 호를 보는 원주각과 비교하면?',
          answer: 1,
          options: _textOptions('원주각의 두 배', [
            '원주각과 같다',
            '원주각의 절반',
            '항상 90°',
          ]),
          explanation: '중심각은 같은 호를 보는 원주각의 두 배야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      case 8:
        return _diagramMc(
          question: '지름을 보는 원주각으로 옳은 설명은?',
          answer: 1,
          options: _textOptions('직각이 된다', [
            '항상 60°이다',
            '중심각과 같다',
            '예각만 된다',
          ]),
          explanation: '지름을 보는 원주각은 90°야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
          centerAngle: 180,
          inscribedAngle: 90,
        );
      case 9:
        return _diagramMc(
          question: '외접원에서 지름을 한 변으로 하는 삼각형의 지름 맞은편 각은?',
          answer: 1,
          options: _textOptions('90°', ['45°', '60°', '180°']),
          explanation: '지름을 보는 원주각은 90°야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
          centerAngle: 180,
          inscribedAngle: 90,
        );
      case 10:
        return _diagramMc(
          question: '외심 O와 원 위의 점 P가 같은 호를 볼 때, 두 각의 이름으로 옳은 짝은?',
          answer: 1,
          options: _textOptions('O에서 보면 중심각, P에서 보면 원주각', [
            'O에서 보면 원주각, P에서 보면 중심각',
            '둘 다 중심각',
            '둘 다 원주각',
          ]),
          explanation: '중심에서 보면 중심각, 원 위의 점에서 보면 원주각이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
      default:
        return _diagramMc(
          question: '외심을 배운 뒤에 같은 원 위의 각을 이어서 보는 까닭은?',
          answer: 1,
          options: _textOptions('외접원 위에서 중심각과 원주각을 구분하려고', [
            '내심의 반지름을 구하려고',
            '피타고라스 정리로 빗변을 구하려고',
            '평행선을 찾으려고',
          ]),
          explanation: '외접원 위의 각을 중심각과 원주각으로 이어서 보는 단원이야.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['inscribed'],
        );
    }
  }

  /// M-GEO-27 내심 정의 — 4개 핵심 유형
  MathProblem _incenterDefProblem() {
    final type = _takeType(5);
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick(const [
            '내심은 어떤 세 직선의 교점이야?',
            '삼각형의 내심 I를 만드는 직선으로 옳은 것은?',
            '다음 중 내심의 정의로 알맞은 것은?',
          ]),
          answer: 1,
          options: _textOptions('세 각의 이등분선', [
            '세 변의 수직이등분선',
            '세 중선',
            '세 높이',
            '한 중선과 높이',
          ]),
          explanation:
              '내심은 세 각의 이등분선이 만나는 점이야. 수직이등분선의 교점은 외심, 중선의 교점은 무게중심이야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['bisectors', 't0'],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick(const [
            '내심 I를 중심으로 하는 원이 접하는 것은?',
            '내접원이 만나는 것은?',
            '내심을 중심으로 그린 원은 어디에 닿아?',
          ]),
          answer: 1,
          options: _textOptions('세 변', ['세 꼭짓점', '외접원', '한 변만', '중선']),
          explanation: '내접원은 세 변에 한 점씩 접해. 꼭짓점을 지나는 원은 외접원이야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['incircle', 't1'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '외심과 달리 내심의 위치 특징으로 옳은 것은?',
            '둔각삼각형에서 내심의 위치로 옳은 것은?',
            '예각·직각·둔각에 관계없이 내심이 있는 곳은?',
          ]),
          answer: 1,
          options: _textOptions('항상 삼각형 내부', [
            '둔각이면 외부',
            '직각이면 빗변 중점',
            '항상 꼭짓점',
            '항상 변 위',
          ]),
          explanation:
              '각의 이등분선은 삼각형 안에서 만나므로 내심은 항상 내부야. 둔각일 때 밖으로 나가는 것은 외심이야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['def', 't2'],
        );
      case 4:
        return _diagramMcShuffled(
          question:
              '내심 I에서 AB, AC에 내린 수선의 발을 D, E라 하자. '
              'AI는 공통이고 ∠IAD = ∠IAE, ∠ADI = ∠AEI = 90°야. '
              '△AID ≡ △AIE이고 ID = IE야. 이때 쓴 합동 조건은?',
          answer: 1,
          options: _textOptions('RHA', ['RHS', 'SAS', 'SSS']),
          explanation: '빗변 AI와 한 예각이 같은 직각삼각형이니까 RHA 합동이야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['bisectors', 't4'],
        );
      default:
        return _diagramMcShuffled(
          question: _pick(const [
            '내심을 작도할 때 최소로 필요한 각의 이등분선 개수는?',
            '내심을 구할 때 실제로 그려야 하는 이등분선은 몇 개야?',
            '각의 이등분선 몇 개의 교점이 내심이야?',
          ]),
          answer: 1,
          options: _textOptions('2개', ['반드시 3개', '1개', '수직이등분선 2개', '중선 2개']),
          explanation: '두 각의 이등분선 교점이 곧 내심이야. 셋째 이등분선은 그 점을 자동으로 지나.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['bisectors', 't3'],
        );
    }
  }

  /// M-GEO-28 내심 거리. 반지름을 그대로 묻는 문항은 10문항 중 1개.
  MathProblem _incenterDistanceProblem() {
    const typeCount = 10;
    final type = _takeType(typeCount);
    final row = _poolRow();
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick(const [
            '내심에서 세 변까지의 거리는?',
            '내심 I에서 각 변에 내린 수선의 길이의 관계는?',
            '내접원 중심에서 세 접점까지 거리로 옳은 것은?',
          ]),
          answer: 1,
          options: _textOptions('서로 같다', [
            '모두 다르다',
            '꼭짓점까지 거리와 같다',
            '가장 긴 변까지가 가장 멀다',
            '외심 거리와 같다',
          ]),
          explanation:
              '내심에서 각 변에 내린 수선의 길이는 내접원 반지름 r로 모두 같아. 꼭짓점까지의 거리는 일반적으로 달라.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't0'],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick(const [
            '내심에서 변에 내린 수선이 만나는 점은?',
            '내접원의 반지름이 변과 만나는 점은?',
            'I에서 변에 수직으로 내린 발의 이름으로 옳은 것은?',
          ]),
          answer: 1,
          options: _textOptions('내접원의 접점', ['변의 중점', '외심', '꼭짓점', '무게중심']),
          explanation:
              '반지름은 접점에서 접선(변)에 수직이야. 그 발이 곧 접점이며, 변의 중점이라고 단정할 수는 없어.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't1'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            'OA=OB=OC가 항상 성립하는 점은? (O를 그 점이라 할 때)',
            '세 꼭짓점까지 거리가 같은 점은?',
            '꼭짓점 등거리가 아니라 변까지 등거리인 점과 구분할 때, 꼭짓점 등거리인 점은?',
          ]),
          answer: 1,
          options: _textOptions('외심', ['내심', '무게중심', '수심', '임의의 내부 점']),
          explanation: '꼭짓점까지 등거리는 외심이야. 내심은 변까지 등거리야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't2'],
        );
      case 3:
        return _diagramMcShuffled(
          question: '내심에서 꼭짓점까지의 거리는 내접원 반지름과 항상 같을까?',
          answer: 1,
          options: _textOptions('항상 같지는 않다', [
            '항상 같다',
            '외심일 때만 같다',
            '둔각일 때만 같다',
          ]),
          explanation: '내심에서 같은 것은 변까지 거리야. 꼭짓점까지 거리는 보통 반지름과 달라.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't3'],
        );
      case 4:
        // 둘레는 정삼각형일 때 가장 짧아(약 10.4r). 그보다 짧은 둘레는 삼각형이 없어서 뺐다.
        const rows = [(1, 12), (2, 24), (2, 30), (3, 36), (4, 42), (3, 40), (2, 32), (4, 50)];
        final item = rows[row % rows.length];
        final area = item.$1 * item.$2 ~/ 2;
        return _diagramMcShuffled(
          question: '내접원의 반지름이 ${item.$1}이고 둘레가 ${item.$2}인 삼각형의 넓이는?',
          answer: 1,
          options: _fourTexts('$area', ['${area * 2}', '${area ~/ 2}', '${area + item.$1}']),
          explanation:
              '내심과 세 꼭짓점을 이으면 높이가 r인 삼각형 세 개로 나뉘어. '
              'S = (1/2)×r×(a+b+c) = (1/2)×${item.$1}×${item.$2} = ${_iya(area)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't4'],
        );
      case 5:
        const rows = [
          (13, 14, 15, 84, 4, 2, 6, 8),
          (6, 8, 10, 24, 2, 1, 3, 4),
          (5, 12, 13, 30, 2, 1, 3, 5),
          (9, 12, 15, 54, 3, 2, 5, 6),
          (8, 15, 17, 60, 3, 2, 4, 6),
          (7, 15, 20, 42, 2, 1, 4, 6),
          (12, 16, 20, 96, 4, 3, 6, 8),
          (7, 24, 25, 84, 3, 2, 4, 6),
        ];
        final item = rows[row % rows.length];
        return _diagramMcShuffled(
          question:
              '세 변이 ${item.$1}, ${item.$2}, ${item.$3}이고 넓이가 ${item.$4}인 삼각형의 내접원 반지름은?',
          answer: 1,
          options: _fourTexts('${item.$5}', ['${item.$6}', '${item.$7}', '${item.$8}']),
          explanation:
              '${item.$4} = (1/2)×r×${item.$1 + item.$2 + item.$3}이니까 '
              'r = ${item.$4} ÷ ${(item.$1 + item.$2 + item.$3) ~/ 2} = ${_iya(item.$5)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't5'],
        );
      case 6:
        const rows = [
          (6, 8, 10, 2, 4, 3, 1),
          (5, 12, 13, 2, 4, 3, 1),
          (9, 12, 15, 3, 6, 4, 2),
          (8, 15, 17, 3, 6, 4, 1),
          (7, 24, 25, 3, 6, 4, 2),
          (12, 16, 20, 4, 8, 5, 2),
          (9, 40, 41, 4, 8, 5, 2),
          (20, 21, 29, 6, 12, 5, 4),
        ];
        final item = rows[row % rows.length];
        return _diagramMcShuffled(
          question:
              '직각을 낀 두 변이 ${item.$1}, ${item.$2}이고 빗변이 ${item.$3}인 직각삼각형의 내접원 반지름은?',
          answer: 1,
          options: _fourTexts('${item.$4}', ['${item.$5}', '${item.$6}', '${item.$7}']),
          explanation:
              '넓이로 풀면 ${(item.$1 * item.$2) ~/ 2} = (1/2)×r×${item.$1 + item.$2 + item.$3} → r = ${item.$4}. '
              'r = (a+b−c)÷2 = (${item.$1}+${item.$2}−${item.$3})÷2 = ${item.$4}도 같아.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't6'],
        );
      case 7:
        const rows = [
          (4, 3, 5),
          (5, 4, 6),
          (6, 2, 5),
          (3, 5, 4),
          (6, 5, 4),
          (5, 3, 6),
          (7, 2, 4),
          (4, 6, 3),
        ];
        final item = rows[row % rows.length];
        final ab = item.$1 + item.$2;
        final bc = item.$2 + item.$3;
        final ca = item.$3 + item.$1;
        return _diagramMcShuffled(
          question:
              '△ABC의 내접원이 AB, BC, CA와 만나는 점을 각각 D, E, F라 하자. '
              'AB = $ab, BC = $bc, CA = $ca일 때 AD의 길이는?',
          answer: 1,
          options: _fourTexts('${item.$1}', ['${item.$2}', '${item.$3}', '$bc']),
          explanation:
              '한 점에서 그은 두 접선의 길이는 같아. AD = AF = x, BD = BE = y, CE = CF = z라면 '
              'x+y = $ab, y+z = $bc, z+x = ${_iya(ca)}. '
              '세 식을 더하면 x+y+z = ${(ab + bc + ca) ~/ 2}이니까 x = ${_iya(item.$1)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['tangents', 't7'],
        );
      case 8:
        const rows = [
          (3, 5, 4),
          (2, 5, 4),
          (4, 5, 6),
          (3, 6, 5),
          (2, 6, 5),
          (4, 4, 5),
          (3, 3, 5),
          (6, 4, 5),
        ];
        final item = rows[row % rows.length];
        final sum = item.$1 + item.$2 + item.$3;
        final peri = sum * 2;
        return _diagramMcShuffled(
          question: '내접원의 접점에서 AD = ${item.$1}, BE = ${item.$2}, CF = ${item.$3}일 때 △ABC의 둘레는?',
          answer: 1,
          options: _fourTexts('$peri', ['$sum', '${sum * 3}', '${sum + item.$1}']),
          explanation:
              '접선 길이가 같으니까 둘레는 2×(${item.$1}+${item.$2}+${item.$3}) = ${_iya(peri)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['tangents', 't8'],
        );
      default:
        final r = 3 + (row % 8);
        return _diagramMcShuffled(
          question: '내접원의 반지름이 $r일 때, 내심에서 변까지 거리는?',
          answer: 1,
          options: _numberOptions(r),
          explanation: '정의상 내심에서 변까지 거리는 반지름 r이므로 ${_iya(r)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance', 't9'],
          markedSides: ['$r', '', ''],
        );
    }
  }

  /// M-GEO-29 ∠AIB = 90° + C/2. 평행선 유형을 함께 순환한다.
  MathProblem _incenterAngleCalcProblem() {
    const typeCount = 7;
    final type = _takeType(typeCount);
    final row = _poolRow();
    final c = 20 + 2 * _random.nextInt(30);
    final rest = 180 - c;
    final aSpan = ((rest - 40) ~/ 2).clamp(1, 40);
    final a = 20 + 2 * _random.nextInt(aSpan);
    final b = rest - a;
    final aib = 90 + c ~/ 2;
    final bic = 90 + a ~/ 2;
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick([
            '∠A=${a}°, ∠B=${b}°인 삼각형에서 내심 I에 대해 ∠AIB는?',
            '△ABC에서 ∠A=${a}°, ∠B=${b}°야. 내심 I에 대한 ∠AIB의 크기는?',
            '∠A=${a}°, ∠B=${b}°일 때 ∠AIB는? (I는 내심)',
          ]),
          answer: 1,
          options: _isoDegreeOptions(aib, [90 - c ~/ 2, 180 - c, c, a + b]),
          explanation:
              '∠C=${c}°야. ∠AIB=90°+∠C/2=90+${c ~/ 2}=$aib°야. 검산: $a+$b+$c=180.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['angle', 't0'],
          markedAngles: ['$a°', '$b°', '', ''],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick([
            '△ABC의 내심 I에 대해 ∠A=${a}°일 때 ∠BIC는?',
            '∠A=${a}°인 삼각형에서 내심 I에 대한 ∠BIC의 크기는?',
            '내심 I, ∠A=${a}°일 때 ∠BIC는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(bic, [90 - a ~/ 2, a, 180 - a, aib]),
          explanation:
              '∠BIC=90°+∠A/2=90+${a ~/ 2}=$bic°야. 가운데 글자 A의 맞은편 각을 반으로 나누어 90°에 더해.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['angle', 't1'],
          markedAngles: ['$a°', '', '', ''],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick([
            '∠AIB = ${aib}°일 때 ∠C의 크기는? (I는 내심)',
            '내심 I에 대해 ∠AIB=${aib}°야. ∠C는?',
            '△AIB에서 ∠AIB=${aib}°일 때 남은 각 ∠C는?',
          ]),
          answer: 1,
          options: _isoDegreeOptions(c, [aib, aib - 90, 180 - aib, c ~/ 2]),
          explanation: '∠AIB=90°+∠C/2이므로 ∠C/2=${aib}−90=${c ~/ 2}°, ∠C=$c°야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['angle', 't2'],
          markedAngles: ['', '', '', '$aib°'],
        );
      case 4:
        const sides = [(10, 12, 10), (8, 10, 8), (6, 10, 8), (12, 16, 14), (8, 12, 10), (10, 14, 12), (7, 9, 8), (9, 15, 12)];
        final side = sides[row % sides.length];
        final ade = side.$1 + side.$2;
        return _diagramMcShuffled(
          question:
              '내심 I를 지나고 BC에 평행한 직선이 AB, AC와 만나는 점을 D, E라 하자. '
              'AB = ${side.$1}, AC = ${side.$2}, BC = ${side.$3}일 때 △ADE의 둘레는?',
          answer: 1,
          options: _fourTexts(
            '$ade',
            ['${ade + side.$3}', '${ade ~/ 2}', '${side.$1 + side.$3}'],
          ),
          explanation:
              'BI가 ∠B를 이등분하고 DE ∥ BC라서 ∠DIB = ∠IBC = ∠DBI야. '
              '그래서 DI = DB이고, 같은 방법으로 EI = EC야. '
              '둘레는 AD+DB+AE+EC = AB+AC = ${_iya(ade)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['parallel', 't4'],
        );
      case 5:
        const parts = [(4, 5), (3, 6), (5, 6), (4, 7), (6, 7), (3, 8), (5, 8), (4, 9)];
        final part = parts[row % parts.length];
        final de = part.$1 + part.$2;
        return _diagramMcShuffled(
          question: '내심을 지나 BC에 평행한 선분 DE에서 DB = ${part.$1}, EC = ${part.$2}일 때 DE의 길이는?',
          answer: 1,
          options: _fourTexts('$de', ['${part.$1 * part.$2}', '${(part.$1 - part.$2).abs()}', '${de + 1}']),
          explanation: 'DE = DI + IE = DB + EC = ${part.$1} + ${part.$2} = ${_iya(de)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['parallel', 't5'],
        );
      case 6:
        const splits = [(25, 30), (20, 28), (18, 24), (24, 32), (15, 28), (16, 22), (28, 24), (20, 32)];
        final split = splits[row % splits.length];
        final sum = split.$1 + split.$2;
        final vertex = 180 - 2 * sum;
        return _diagramMcShuffled(
          question: '내심 I에서 ∠IBC = ${split.$1}°, ∠ICB = ${split.$2}°일 때 ∠A의 크기는?',
          answer: 1,
          options: _fourTexts('$vertex°', ['$sum°', '${180 - sum}°', '${2 * sum}°']),
          explanation:
              '∠B = ${2 * split.$1}°, ∠C = ${2 * split.$2}°니까 ∠A = 180° − ${2 * sum}° = $vertex°야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['angle', 't6'],
        );
      default:
        return _diagramMcShuffled(
          question: _pick(const [
            '내심 I에 대해 ∠AIB를 구하는 표준 식은?',
            '△AIB에서 ∠AIB를 각 C로 나타낸 식은?',
            '다음 중 내심 I에 대한 ∠AIB로 옳은 것은?',
          ]),
          answer: 1,
          options: _textOptions('90° + ∠C/2', [
            '90° − ∠C/2',
            '180° − ∠C',
            '∠A + ∠B',
            '2∠C',
          ]),
          explanation:
              '△AIB에서 ∠IAB=∠A/2, ∠IBA=∠B/2이므로 ∠AIB=180°−(A+B)/2=90°+∠C/2야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['angle', 't3'],
        );
    }
  }

  static const _pythagTriples = <(int, int, int)>[
    (3, 4, 5),
    (5, 12, 13),
    (6, 8, 10),
    (7, 24, 25),
    (8, 15, 17),
    (9, 12, 15),
    (9, 40, 41),
    (20, 21, 29),
  ];

  /// M-GEO-34 피타고라스 길이 — 6개 핵심 유형
  /// (빗변 / 직각변 / 공식 / 빗변 뜻 / 직각변→외접원 반지름 / 외접원 넓이)
  MathProblem _pythagoreanLengthProblem() {
    final type = _takeType(6);
    final tr = _pythagTriples[_random.nextInt(_pythagTriples.length)];
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick([
            '직각삼각형의 두 직각변이 ${tr.$1}, ${_iya(tr.$2)}. 빗변은?',
            '직각을 낀 두 변이 ${tr.$1}, ${tr.$2}일 때 빗변의 길이는?',
            '직각변 ${tr.$1}, ${tr.$2}인 직각삼각형에서 가장 긴 변은?',
          ]),
          answer: 1,
          options: _numberOptions(tr.$3),
          explanation:
              '${tr.$1}²+${tr.$2}²=${tr.$1 * tr.$1}+${tr.$2 * tr.$2}=${tr.$3 * tr.$3}=${tr.$3}²이므로 빗변은 ${_iya(tr.$3)}.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't0'],
          markedSides: ['${tr.$1}', '${tr.$2}', ''],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick([
            '직각삼각형의 빗변이 ${tr.$3}, 한 직각변이 ${_iya(tr.$1)}. 다른 직각변은?',
            '빗변 ${tr.$3}, 직각변 ${tr.$1}일 때 남은 직각변은?',
            '빗변이 ${tr.$3}인 직각삼각형에서 한 직각변이 ${tr.$1}이면 다른 직각변은?',
          ]),
          answer: 1,
          options: _numberOptions(tr.$2),
          explanation:
              '${tr.$3}²−${tr.$1}²=${tr.$3 * tr.$3}−${tr.$1 * tr.$1}=${tr.$2 * tr.$2}이므로 다른 직각변은 ${_iya(tr.$2)}.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't1'],
          markedSides: ['${tr.$1}', '', '${tr.$3}'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '직각삼각형에서 피타고라스 공식으로 옳은 것은? (c는 빗변)',
            '직각을 낀 두 변 a, b와 빗변 c의 관계로 옳은 것은?',
            '다음 중 피타고라스 정리로 바른 것은?',
          ]),
          answer: 1,
          options: _textOptions('a²+b²=c²', [
            'a+b=c',
            'a²+b=c²',
            'a²+c²=b²',
            '2a+2b=c',
          ]),
          explanation: '직각을 낀 두 변의 제곱의 합이 빗변의 제곱과 같아. c는 항상 빗변이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't2'],
        );
      case 3:
        return _diagramMcShuffled(
          question: _pick(const [
            '직각삼각형에서 빗변은 어느 변이야?',
            '직각삼각형의 빗변을 바르게 말한 것은?',
            '다음 중 빗변의 뜻으로 옳은 것은?',
          ]),
          answer: 1,
          options: _textOptions('직각의 맞은편, 가장 긴 변', [
            '직각을 낀 두 변 중 하나',
            '가장 짧은 변',
            '밑변과 같은 말',
            '중선',
          ]),
          explanation: '빗변은 직각의 맞은편 변이고 세 변 중 가장 길어.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't3'],
        );
      case 5:
        const areas = <(int, int, int, int)>[
          (6, 8, 10, 25),
          (12, 16, 20, 100),
          (10, 24, 26, 169),
          (18, 24, 30, 225),
          (16, 30, 34, 289),
          (14, 48, 50, 625),
        ];
        final item = areas[_poolRow() % areas.length];
        final legA = item.$1;
        final legB = item.$2;
        final hyp = item.$3;
        final area = item.$4;
        return _diagramMcShuffled(
          question: '직각변이 $legA, $legB인 직각삼각형의 외접원 넓이는?',
          answer: 1,
          options: _fourTexts('${area}π', [
            '${hyp * hyp}π',
            '${hyp}π',
            '${area * 2}π',
          ]),
          explanation:
              '직각변이 $legA, $legB이면 빗변은 ${_iya(hyp)}. 외접원 반지름은 ${_iya(hyp ~/ 2)}. '
              '넓이는 ${area}π야. ${hyp * hyp}π는 지름을 반지름으로 쓴 값이고, '
              '${hyp}π는 빗변에 π만 붙인 값이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't5'],
          markedSides: ['$legA', '$legB', ''],
        );
      default:
        final rStr = tr.$3 % 2 == 0 ? '${tr.$3 ~/ 2}' : '${tr.$3}/2';
        return _diagramMcShuffled(
          question: _pick([
            '직각변이 ${tr.$1}, ${tr.$2}인 직각삼각형의 외접원 반지름은?',
            '직각을 낀 두 변이 ${tr.$1}, ${tr.$2}일 때 외접원 반지름 R은?',
            '직각변 ${tr.$1}, ${tr.$2}인 직각삼각형에서 외심까지 꼭짓점 거리는?',
          ]),
          answer: 1,
          options: _textOptions(rStr, [
            '${tr.$1}',
            '${tr.$2}',
            '${tr.$3}',
            '${tr.$1 + tr.$2}',
          ]),
          explanation:
              '빗변=${tr.$3} (피타고라스 ${tr.$1}²+${tr.$2}²=${tr.$3}²). '
              '직각삼각형의 외심은 빗변의 중점이므로 R=빗변/2=$rStr.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't4'],
          markedSides: ['${tr.$1}', '${tr.$2}', ''],
        );
    }
  }

  /// M-GEO-30 무게중심 (중선 2:1) — 4개 핵심 유형
  MathProblem _centroidProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        final full = 3 * (2 + _random.nextInt(8));
        final gToVertex = full * 2 ~/ 3;
        return _diagramMcShuffled(
          question: _pick([
            '중선의 길이가 $full일 때, 꼭짓점에서 무게중심 G까지의 거리는?',
            '중선 AM=${_iya(full)}. 꼭짓점 A에서 무게중심 G까지는?',
            '중선 전체가 $full일 때 AG의 길이는? (G는 무게중심, M은 중점)',
          ]),
          answer: 1,
          options: _numberOptions(gToVertex),
          explanation:
              '무게중심은 중선을 꼭짓점 쪽 2, 중점 쪽 1로 나눠. $full×2/3=${_iya(gToVertex)}. 검산: $gToVertex+${full ~/ 3}=$full.',
          kind: GeometryDiagramKind.centroidMedian,
          labels: const ['A', 't0'],
        );
      case 1:
        final gToMid = 2 + _random.nextInt(8);
        final full = 3 * gToMid;
        return _diagramMcShuffled(
          question: _pick([
            'G에서 대변 중점까지 거리가 $gToMid일 때 중선 전체 길이는?',
            '무게중심 G에서 중점 M까지가 ${_iya(gToMid)}. 중선 AM은?',
            'GM=$gToMid일 때 중선 AM의 길이는?',
          ]),
          answer: 1,
          options: _numberOptions(full),
          explanation:
              'G→중점은 전체의 1/3이므로 전체=3×$gToMid=${_iya(full)}. 꼭짓점→G는 ${_iya(2 * gToMid)}.',
          kind: GeometryDiagramKind.centroidMedian,
          labels: const ['A', 't1'],
          markedSides: ['', '$gToMid'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '삼각형의 무게중심에 대한 설명으로 옳은 것은?',
            '무게중심 G의 정의로 알맞은 것은?',
            '다음 중 무게중심을 바르게 말한 것은?',
          ]),
          answer: 1,
          options: _textOptions('세 중선의 교점이며 중선을 2:1로 나눈다', [
            '세 수직이등분선의 교점이다',
            '세 각이등분선의 교점이다',
            '항상 빗변의 중점이다',
            '내접원의 중심이다',
          ]),
          explanation:
              '외심은 수직이등분선, 내심은 각의 이등분선, 무게중심은 중선의 교점이야. 각 중선을 꼭짓점 쪽 2 : 중점 쪽 1로 나눠.',
          kind: GeometryDiagramKind.centroidMedian,
          labels: const ['A', 't2'],
        );
      default:
        final vertexToG = 4 + 2 * _random.nextInt(8);
        final gToMid = vertexToG ~/ 2;
        return _diagramMcShuffled(
          question: _pick([
            '꼭짓점에서 무게중심 G까지가 $vertexToG일 때, G에서 대변 중점까지는?',
            'AG=${_iya(vertexToG)}. GM의 길이는? (M은 중점, G는 무게중심)',
            '꼭짓점→G=$vertexToG일 때 G→중점은?',
          ]),
          answer: 1,
          options: _numberOptions(gToMid),
          explanation:
              '꼭짓점→G : G→중점 = 2:1이므로 G→중점은 $vertexToG÷2=${_iya(gToMid)}. 중선 전체는 ${_iya(vertexToG + gToMid)}.',
          kind: GeometryDiagramKind.centroidMedian,
          labels: const ['A', 't3'],
          markedSides: ['$vertexToG', '?'],
        );
    }
  }

  /// M-GEO-31 중점연결정리 — 4개 핵심 유형
  MathProblem _midsegmentProblem() {
    final type = _takeType(4);
    final base = 4 + 2 * _random.nextInt(12);
    final mid = base ~/ 2;
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick(const [
            '△ABC에서 AB, AC의 중점을 각각 D, E라 할 때, DE와 BC의 관계로 옳은 것은?',
            '두 변의 중점을 이은 선분과 남은 한 변의 관계로 옳은 것은?',
            '중점연결 선분 DE에 대해 항상 성립하는 것은?',
          ]),
          answer: 1,
          options: _textOptions('DE ∥ BC 이고 DE = BC/2', [
            'DE ⊥ BC',
            'DE = BC',
            'DE = 2·BC',
            'DE는 중선이다',
          ]),
          explanation:
              '중점연결정리: 두 중점을 이은 선분은 셋째 변에 평행하고 길이는 절반이야. 중선은 꼭짓점에서 중점으로 가므로 DE는 중선이 아니야.',
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: const ['midseg', 't0'],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick([
            '중점연결 선분의 길이가 $mid일 때, 평행한 셋째 변의 길이는?',
            'DE=$mid이고 D, E가 중점일 때 BC의 길이는?',
            'AB, AC의 중점을 이은 선분이 $mid일 때 BC는?',
          ]),
          answer: 1,
          options: _numberOptions(base),
          explanation:
              '중점연결은 평행한 변의 절반이므로 셋째 변=2×$mid=${_iya(base)}. 무게중심의 3배와 섞지 않아.',
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: const ['midseg', 't1'],
          markedSides: ['$mid', '?'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick([
            'BC=$base인 △ABC에서 AB, AC 중점 연결 선분 DE의 길이는?',
            '셋째 변이 $base일 때 중점연결 선분의 길이는?',
            'BC=$base, D와 E가 AB, AC의 중점일 때 DE는?',
          ]),
          answer: 1,
          options: _numberOptions(mid),
          explanation: 'DE=BC/2=$base/2=${_iya(mid)}.',
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: const ['midseg', 't2'],
          markedSides: ['?', '$base'],
        );
      default:
        return _diagramMcShuffled(
          question: _pick(const [
            '△ABC에서 AB, AC의 중점 D, E를 이은 DE에 대한 설명으로 옳은 것은?',
            '중점연결 선분과 중선을 구분한 것으로 옳은 것은?',
            '다음 중 DE(중점연결)에 대해 바른 것은?',
          ]),
          answer: 1,
          options: _textOptions('DE는 중선이 아니고 셋째 변의 절반이다', [
            'DE는 꼭짓점 A에서 출발하는 중선이다',
            'DE는 중선을 2:1로 나눈다',
            'DE의 길이는 BC와 같다',
            'DE는 항상 BC에 수직이다',
          ]),
          explanation:
              '중선은 꼭짓점과 대변 중점을 이어. DE는 중점끼리 잇는 중점연결이므로 중선이 아니고, 길이는 셋째 변의 절반이야.',
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: const ['midseg', 't3'],
        );
    }
  }

  /// M-GEO-32 삼각형 넓이 — 4개 핵심 유형
  MathProblem _triangleAreaProblem() {
    final type = _takeType(4);
    final base = 4 + 2 * _random.nextInt(8);
    final height = 3 + _random.nextInt(10);
    final area = base * height ~/ 2;
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick([
            '밑변 $base, 높이 $height인 삼각형의 넓이는?',
            '밑변이 $base이고 높이가 $height일 때 넓이는?',
            '밑 $base, 높이 $height인 삼각형에서 S는?',
          ]),
          answer: 1,
          options: _numberOptions(area),
          explanation:
              'S=(밑×높이)÷2=($base×$height)÷2=${_iya(area)}. 검산: 2×$area=$base×$height.',
          kind: GeometryDiagramKind.elementaryTriangleArea,
          labels: const ['area', 't0'],
          markedSides: ['$base', '$height'],
          showHeightLine: true,
        );
      case 1:
        final aa = 4 + 2 * _random.nextInt(6);
        final bb = 3 + _random.nextInt(8);
        final ra = aa * bb ~/ 2;
        return _diagramMcShuffled(
          question: _pick([
            '직각을 낀 두 변이 $aa, $bb인 직각삼각형의 넓이는?',
            '직각변 $aa, $bb인 직각삼각형에서 넓이는?',
            '직각을 낀 변이 $aa, $bb일 때 S는?',
          ]),
          answer: 1,
          options: _numberOptions(ra),
          explanation:
              '직각을 낀 두 변이 서로 수직이므로 S=$aa×$bb÷2=${_iya(ra)}. 빗변은 넓이 곱에 쓰지 않아.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['right', 't1'],
          markedSides: ['$aa', '$bb', ''],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick([
            '넓이가 $area, 밑변이 $base일 때 높이는?',
            'S=$area이고 밑변이 $base인 삼각형의 높이는?',
            '넓이 $area, 밑 $base일 때 높이는?',
          ]),
          answer: 1,
          options: _numberOptions(height),
          explanation: '높이=2S÷밑=2×$area÷$base=${_iya(height)}.',
          kind: GeometryDiagramKind.elementaryTriangleArea,
          labels: const ['area', 't2'],
          markedSides: ['$base', '?'],
          showHeightLine: true,
        );
      default:
        return _diagramMcShuffled(
          question: _pick(const [
            '삼각형 넓이 공식으로 옳은 것은?',
            '밑변과 높이로 넓이를 구하는 식으로 바른 것은?',
            '다음 중 삼각형 넓이 공식은?',
          ]),
          answer: 1,
          options: _textOptions('(밑변×높이)÷2', [
            '밑변×높이',
            '(밑변+높이)÷2',
            '밑변²×높이',
            '3×밑변×높이',
          ]),
          explanation: '넓이는 (밑변×높이)÷2야. 높이는 밑변에 수직인 선분이야.',
          kind: GeometryDiagramKind.elementaryTriangleArea,
          labels: const ['area', 't3'],
          showHeightLine: true,
        );
    }
  }

  /// M-GEO-57 전개도
  MathProblem _netOfSolidProblem() {
    final t = _random.nextInt(4);
    switch (t) {
      case 0:
        final claims =
            <({String correct, List<String> wrongs, String explanation})>[
              (
                correct: '정사각형 여섯 장으로 접었을 때 겹치거나 구멍이 없어야 한다',
                wrongs: [
                  '반드시 여섯 장이 한 줄로만 이어져 있어야 정육면체가 된다',
                  '정삼각형 여섯 장이면 접어서 정육면체 상자가 되어야 한다',
                  '면이 일곱 장이어도 접으면 정육면체 상자가 되어야 한다',
                  '정사각형 다섯 장으로 접어도 구멍이 없으면 정육면체가 된다',
                ],
                explanation:
                    '정육면체는 정사각형 여섯 장이야. 접었을 때 면이 겹치거나 구멍이 나면 전개도가 아니야.',
              ),
              (
                correct: '합동인 정사각형 여섯 장으로 닫힌 상자가 되어야 한다',
                wrongs: [
                  '마주 보는 두 면은 전개도에서 항상 한 변으로 붙는다',
                  '직사각형 여섯 장이면 접어 정육면체 상자가 되어야 한다',
                  '원 여섯 장으로 접으면 모서리 없는 정육면체가 된다',
                  '합동인 정삼각형 여섯 장으로 닫힌 상자가 되어야 한다',
                ],
                explanation:
                    '여섯 면은 합동인 정사각형이고, 접으면 닫힌 상자가 되어야 해.',
              ),
              (
                correct: '십자 모양만 정육면체 전개도가 되는 것은 아니다',
                wrongs: [
                  '여섯 장이 두 줄로만 놓여야 접어 상자가 된다',
                  '정사각형 여섯 장이고 접으면 항상 구가 되어야 한다',
                  '구멍이 남아도 여섯 장이면 정육면체 전개도가 된다',
                  '접으면 면이 겹쳐도 여섯 장이면 전개도가 된다',
                ],
                explanation:
                    '십자 모양만 전개도가 되는 것은 아니야. 접어 겹치거나 구멍이 없으면 돼.',
              ),
              (
                correct: '한 자리에 면이 두 장 겹치거나 구멍이 남으면 안 된다',
                wrongs: [
                  '삼각형 두 장과 정사각형 네 장이면 정육면체가 된다',
                  '반드시 열십자 모양으로만 놓아야 정육면체 전개도가 된다',
                  '원 여섯 장과 정사각형 한 장이면 정육면체 전개도가 된다',
                  '면이 다섯 장이어도 구멍이 없으면 정육면체 전개도가 된다',
                ],
                explanation:
                    '같은 자리를 두 장이 덮거나 구멍이 남으면 정육면체 전개도가 아니야.',
              ),
            ];
        final claim = claims[_random.nextInt(claims.length)];
        return _diagramMc(
          question: '정육면체 전개도에 대한 설명으로 옳은 것은?',
          answer: 1,
          options: _textOptions(claim.correct, claim.wrongs),
          explanation: claim.explanation,
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['cube'],
        );
      case 1:
        final a = 2 + _random.nextInt(4);
        final faces = 6 * a * a;
        return _diagramMc(
          question: '한 모서리가 $a인 정육면체 전개도의 겉넓이는?',
          answer: 1,
          options: _numberOptions(faces),
          explanation: '면 6개 × a² = 6×$a²=$faces.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['cube'],
          markedSides: ['$a'],
        );
      case 2:
        final r = 2 + _random.nextInt(4);
        final h = 3 + _random.nextInt(5);
        return _diagramMc(
          question:
              '밑면 반지름 $r, 높이 $h인 원기둥 전개도에서 '
              '옆면 직사각형의 가로 길이는?',
          answer: 1,
          options: _textOptions('${2 * r}π', [
            '${r}π',
            '${r * r}π',
            '${2 * r}',
          ]),
          explanation: '옆면을 말아 밑면을 한 바퀴 감으므로 가로는 밑면의 둘레 2πr=${2 * r}π야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['cylinder'],
          markedSides: ['$r', '$h'],
        );
      default:
        return _diagramMc(
          question: '삼각기둥 전개도에 반드시 포함되는 것은?',
          answer: 1,
          options: _textOptions('합동인 삼각형 밑면 2개와 직사각형 옆면들', [
            '원 2개만',
            '정육면체 전개와 동일',
            '삼각형 1개만',
            '구의 전개도',
          ]),
          explanation: '삼각기둥은 삼각형 밑면 2개와 직사각형 옆면 3개로 이루어져 있어.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['triNet'],
        );
    }
  }

  MathProblem _regularPolyhedronProblem() {
    const solids = <({String name, String face, int faces, int edges, int vertices, int around})>[
      (name: '정사면체', face: '정삼각형', faces: 4, edges: 6, vertices: 4, around: 3),
      (name: '정육면체', face: '정사각형', faces: 6, edges: 12, vertices: 8, around: 3),
      (name: '정팔면체', face: '정삼각형', faces: 8, edges: 12, vertices: 6, around: 4),
      (name: '정십이면체', face: '정오각형', faces: 12, edges: 30, vertices: 20, around: 3),
      (name: '정이십면체', face: '정삼각형', faces: 20, edges: 30, vertices: 12, around: 5),
    ];
    final solid = solids[_random.nextInt(solids.length)];
    final type = _random.nextInt(6);
    if (type == 0) {
      return _diagramMc(
        question: '면이 ${solid.face}이고 면의 수가 ${solid.faces}개인 정다면체의 이름은?',
        answer: 1,
        options: _textOptions(solid.name, solids.map((s) => s.name).where((n) => n != solid.name).take(3).toList()),
        explanation: '${solid.face}으로 된 면 ${solid.faces}개를 가진 정다면체는 ${solid.name}야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['regularPolyhedron'],
      );
    }
    if (type == 1) {
      return _diagramMc(
        question: '${solid.name}의 면·모서리·꼭짓점 수는?',
        answer: 1,
        options: _textOptions('${solid.faces}·${solid.edges}·${solid.vertices}', [
          '${solid.edges}·${solid.faces}·${solid.vertices}',
          '${solid.vertices}·${solid.edges}·${solid.faces}',
          '${solid.faces}·${solid.vertices}·${solid.edges}',
        ]),
        explanation: '${solid.name}은 면 ${solid.faces}개, 모서리 ${solid.edges}개, 꼭짓점 ${solid.vertices}개야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['regularPolyhedron'],
      );
    }
    if (type == 2) {
      return _diagramMc(
        question: '${solid.name}의 한 꼭짓점에 모이는 면은 몇 개일까?',
        answer: 1,
        options: _numberOptions(solid.around, unit: '개'),
        explanation: '${solid.name}의 한 꼭짓점에는 정다각형 면 ${solid.around}개가 모여.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['regularPolyhedron'],
      );
    }
    if (type == 3) {
      return _diagramMc(
        question: '정다면체가 다섯 종류뿐인 이유로 가장 알맞은 것은?',
        answer: 1,
        options: _textOptions('한 꼭짓점에 모인 면의 각의 합이 360°보다 작아야 해서', [
          '모든 면이 원이라서',
          '모서리 수가 항상 꼭짓점 수보다 작아서',
          '면을 원하는 만큼 붙일 수 있어서',
        ]),
        explanation: '한 꼭짓점에서 면이 모이는 각의 합이 360°보다 작아야 입체가 닫혀. 가능한 조합이 다섯 가지야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['regularPolyhedron'],
      );
    }
    if (type == 4) {
      return _diagramMc(
        question: '다음 중 정다면체에 대한 설명으로 옳지 않은 것은?',
        answer: 1,
        options: _textOptions('면이 정육각형인 정다면체가 있어', [
          '정팔면체의 면은 정삼각형이야',
          '정육면체의 면은 정사각형이야',
          '정십이면체의 면은 정오각형이야',
        ]),
        explanation: '정육각형만으로는 한 꼭짓점의 각 합이 360°가 되어 평평해지므로 정다면체가 되지 않아.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['regularPolyhedron'],
      );
    }
    return _diagramMc(
      question: '${solid.edges}개의 모서리와 ${solid.vertices}개의 꼭짓점을 가진 정다면체는?',
      answer: 1,
      options: _textOptions(solid.name, solids.map((s) => s.name).where((n) => n != solid.name).take(3).toList()),
      explanation: '표에서 모서리 ${solid.edges}개와 꼭짓점 ${solid.vertices}개가 만나는 정다면체는 ${solid.name}야.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['regularPolyhedron'],
    );
  }

  MathProblem _solidOfRevolutionProblem() {
    final type = _random.nextInt(10);
    final cases = <({String question, String answer, List<String> wrongs, String explanation, String label})>[
      (question: '직각삼각형을 한 직각변을 회전축으로 돌리면 생기는 입체는?', answer: '원뿔', wrongs: ['원기둥', '구', '원뿔대'], explanation: '직각삼각형이 한 직각변을 중심으로 돌면 원뿔이 돼.', label: 'cone'),
      (question: '직사각형을 한 변을 회전축으로 돌리면 생기는 입체는?', answer: '원기둥', wrongs: ['원뿔', '구', '정다면체'], explanation: '직사각형의 모든 점이 축 주위를 돌아 원기둥이 돼.', label: 'cylinder'),
      (question: '반원을 지름을 회전축으로 돌리면 생기는 입체는?', answer: '구', wrongs: ['원기둥', '원뿔', '원뿔대'], explanation: '반원의 곡선이 한 바퀴 돌아 구의 겉면을 만들고, 내부가 채워져 구가 돼.', label: 'sphere'),
      (question: '사다리꼴을 한 변과 평행한 축으로 돌리면 생길 수 있는 입체는?', answer: '원뿔대', wrongs: ['구', '정육면체', '삼각기둥'], explanation: '사다리꼴의 두 평행한 변이 서로 다른 원의 반지름이 되어 원뿔대가 돼.', label: 'frustum'),
      (question: '회전축에 수직인 평면으로 자른 회전체의 단면은 보통 어떤 모양일까?', answer: '원', wrongs: ['삼각형', '직사각형', '오각형'], explanation: '축에서 같은 거리에 있는 점들이 원을 이루므로 수직 단면은 원이야.', label: 'crossSection'),
      (question: '원기둥을 회전축을 포함하는 평면으로 자른 단면은?', answer: '직사각형', wrongs: ['원', '이등변삼각형', '사다리꼴'], explanation: '축을 포함하면 양쪽 모선과 두 밑변의 지름이 보여 직사각형이 돼.', label: 'axialSection'),
      (question: '반원을 회전축에 수직인 지름을 축으로 돌리면?', answer: '구', wrongs: ['원기둥', '원뿔', '원뿔대'], explanation: '반원의 모든 점이 축에서 같은 거리의 원을 만들며 돌아서 구가 돼.', label: 'sphere'),
      (question: '직각삼각형의 빗변을 회전축으로 돌리면 생길 수 있는 입체는?', answer: '두 원뿔이 붙은 모양', wrongs: ['원기둥', '구', '정육면체'], explanation: '빗변을 축으로 돌리면 양쪽에서 모인 원뿔 모양이 생겨.', label: 'doubleCone'),
      (question: '원기둥의 밑면과 평행한 평면으로 자른 단면은?', answer: '원', wrongs: ['삼각형', '직사각형', '사다리꼴'], explanation: '밑면과 평행하게 자르면 밑면과 같은 모양인 원이 나와.', label: 'parallelSection'),
      (question: '원뿔의 밑면과 평행한 평면으로 자른 단면은?', answer: '원', wrongs: ['삼각형', '직사각형', '오각형'], explanation: '원뿔을 밑면과 평행하게 자르면 크기가 다른 원이 나와.', label: 'coneParallelSection'),
      (question: '반원을 회전축에 수직인 지름을 축으로 돌리면?', answer: '구', wrongs: ['원기둥', '원뿔', '원뿔대'], explanation: '반원의 모든 점이 축에서 같은 거리의 원을 만들며 돌아서 구가 돼.', label: 'sphere'),
      (question: '직각삼각형의 빗변을 회전축으로 돌리면 생길 수 있는 입체는?', answer: '두 원뿔이 붙은 모양', wrongs: ['원기둥', '구', '정육면체'], explanation: '빗변을 축으로 돌리면 양쪽에서 모인 원뿔 모양이 생겨.', label: 'doubleCone'),
      (question: '원기둥의 밑면과 평행한 평면으로 자른 단면은?', answer: '원', wrongs: ['삼각형', '직사각형', '사다리꼴'], explanation: '밑면과 평행하게 자르면 밑면과 같은 모양인 원이 나와.', label: 'parallelSection'),
      (question: '원뿔의 밑면과 평행한 평면으로 자른 단면은?', answer: '원', wrongs: ['삼각형', '직사각형', '오각형'], explanation: '원뿔을 밑면과 평행하게 자르면 크기가 다른 원이 나와.', label: 'coneParallelSection'),
    ];
    final item = cases[type];
    return _diagramMc(
      question: item.question,
      answer: 1,
      options: _textOptions(item.answer, item.wrongs),
      explanation: item.explanation,
      kind: GeometryDiagramKind.middleSolid,
      labels: [item.label],
    );
  }

  MathProblem _sectorProblem({int? modeOverride}) {
    // 같은 고정 문항만 순환하면 20문제를 요청해도 질문이 8개에서 끝났어.
    // 중심각과 반지름을 조합해 원·부채꼴의 정방향·역방향 계산 유형을
    // 생성하면 문제 수를 늘려도 같은 문항이 반복되지 않아.
    const arcCases = <({int radius, int angle, int arc})>[
      (radius: 6, angle: 60, arc: 2),
      (radius: 6, angle: 120, arc: 4),
      (radius: 4, angle: 90, arc: 2),
      (radius: 8, angle: 90, arc: 4),
      (radius: 10, angle: 90, arc: 5),
      (radius: 12, angle: 120, arc: 8),
      (radius: 6, angle: 90, arc: 3),
      (radius: 12, angle: 60, arc: 4),
      (radius: 4, angle: 180, arc: 4),
    ];
    final mode = modeOverride ?? _random.nextInt(10);
    final data = arcCases[_random.nextInt(arcCases.length)];
    final r = data.radius;
    final theta = data.angle;
    final arc = data.arc;
    // arcCases는 모두 부채꼴 넓이가 정수가 되도록 골랐어.
    // 실수 반올림으로 답을 만들지 않고 정확한 값을 표에 직접 둬.
    final area = switch ((r, theta)) {
      (6, 60) => 6,
      (6, 120) => 12,
      (4, 90) => 4,
      (8, 90) => 16,
      (10, 90) => 25,
      (12, 120) => 48,
      (6, 90) => 9,
      (12, 60) => 24,
      (4, 180) => 8,
      _ => throw StateError('지원하지 않는 원·부채꼴 수치 조합이야: r=$r, θ=$theta'),
    };

    String piTerm(int coefficient) => coefficient == 1
        ? 'π'
        : '${coefficient}π';

    MathProblem circle({
      required String question,
      required String answer,
      required List<String> wrongs,
      required String explanation,
      required List<String> markedSides,
    }) => _diagramMc(
          question: question,
          answer: 1,
          options: _textOptions(answer, wrongs),
          explanation: explanation,
          kind: GeometryDiagramKind.elementaryCircle,
          labels: const ['circle'],
          markedSides: markedSides,
        );

    MathProblem sector({
      required int radius,
      required String question,
      required String answer,
      required List<String> wrongs,
      required String explanation,
      required String mark,
    }) => _diagramMc(
          question: question,
          answer: 1,
          options: _textOptions(answer, wrongs),
          explanation: explanation,
          kind: GeometryDiagramKind.elementaryCircle,
          labels: const ['sector'],
          markedSides: [radius.toString(), '', mark],
        );

    switch (mode) {
      case 0:
        final radius = 3 + _random.nextInt(10);
        final circumference = radius * 2;
        return circle(
          question: '반지름이 ${radius}cm인 원의 둘레는? (원주율은 π로 나타내.)',
          answer: '${circumference}πcm',
          wrongs: ['${radius}πcm', '${radius * radius}πcm', '${circumference}cm'],
          explanation: '원의 둘레 = 2πr = 2π×$radius = ${circumference}πcm야.',
          markedSides: ['$radius cm', '', '둘레'],
        );
      case 1:
        final diameter = 6 + 2 * _random.nextInt(10);
        return circle(
          question: '지름이 ${diameter}cm인 원의 둘레는? (원주율은 π로 나타내.)',
          answer: '${diameter}πcm',
          wrongs: [
            '${diameter ~/ 2}πcm',
            '${diameter * 2}πcm',
            '${diameter * diameter}πcm',
          ],
          explanation: '원의 둘레 = πd = π×$diameter = ${diameter}πcm야.',
          markedSides: ['${diameter ~/ 2}cm', '$diameter cm', '둘레'],
        );
      case 2:
        final radius = 2 + _random.nextInt(9);
        final coefficient = radius * radius;
        return circle(
          question: '반지름이 ${radius}cm인 원의 넓이는? (원주율은 π로 나타내.)',
          answer: '${coefficient}πcm²',
          wrongs: [
            '${radius}πcm²',
            '${coefficient + 1}πcm²',
            '${coefficient * 3}πcm²',
          ],
          explanation: '원의 넓이 = πr² = π×$radius² = ${coefficient}πcm²야.',
          markedSides: ['$radius cm', '', '넓이'],
        );
      case 3:
        final perimeter = '(${2 * r}+${piTerm(arc)})cm';
        return sector(
          radius: r,
          question: '반지름이 ${r}cm, 중심각이 ${theta}°인 부채꼴의 둘레는?',
          answer: perimeter,
          wrongs: [
            '(${2 * r}+${piTerm(arc + 1)})cm',
            '(${2 * r - 2}+${piTerm(arc)})cm',
            '(${2 * r}+${piTerm(max(1, arc - 1))})cm',
          ],
          explanation:
              '호의 길이는 2πr×${theta}/360=${piTerm(arc)}cm야. '
              '반지름 두 개와 호를 더하면 ${perimeter}야.',
          mark: '둘레',
        );
      case 4:
        return sector(
          radius: r,
          question: '반지름이 ${r}cm, 중심각이 ${theta}°인 부채꼴의 넓이는?',
          answer: '${area}πcm²',
          wrongs: [
            '${r * r}πcm²',
            '${area * 2}πcm²',
            '${area + 1}πcm²',
          ],
          explanation:
              '부채꼴 넓이는 πr²×${theta}/360이야. π×${r * r}×${theta}/360=${area}πcm²야.',
          mark: '넓이',
        );
      case 5:
        final arcData = arcCases.where((item) => item.angle != 180).toList()
          ..shuffle(_random);
        final item = arcData.first;
        return sector(
          radius: item.radius,
          question: '반지름이 ${item.radius}cm, 중심각이 ${item.angle}°인 부채꼴의 호의 길이는?',
          answer: '${item.arc}πcm',
          wrongs: [
            '${item.radius}πcm',
            '${2 * item.radius}πcm',
            '${item.angle}πcm',
          ],
          explanation:
              '호의 길이 = 2πr×θ/360 = 2π×${item.radius}×${item.angle}/360 = ${item.arc}πcm야.',
          mark: '호의 길이',
        );
      case 6:
        final radius = 3 + _random.nextInt(10);
        final circumference = radius * 2;
        return circle(
          question: '원의 둘레가 ${circumference}πcm일 때, 반지름은?',
          answer: '${radius}cm',
          wrongs: ['${circumference}cm', '${radius * 4}cm', '${radius * radius}cm'],
          explanation: '2πr = ${circumference}π이므로 양변을 2π로 나누면 r = ${radius}cm야.',
          markedSides: ['?', '', '둘레 ${circumference}πcm'],
        );
      case 7:
        final radius = 2 + _random.nextInt(9);
        final coefficient = radius * radius;
        return circle(
          question: '원의 넓이가 ${coefficient}πcm²일 때, 반지름은?',
          answer: '${radius}cm',
          wrongs: ['${coefficient}cm', '${radius * 2}cm', '${radius + 1}cm'],
          explanation: 'πr² = ${coefficient}π이므로 r²=$coefficient, r=${radius}cm야.',
          markedSides: ['?', '', '넓이 ${coefficient}πcm²'],
        );
      case 8:
        final reverseCases = arcCases.where((item) => item.angle != 180).toList()
          ..shuffle(_random);
        final item = reverseCases.first;
        return sector(
          radius: item.radius,
          question: '반지름이 ${item.radius}cm이고 호의 길이가 ${item.arc}πcm인 부채꼴의 중심각은?',
          answer: '${item.angle}°',
          wrongs: ['${item.angle ~/ 2}°', '${360 - item.angle}°', '180°'],
          explanation:
              '${item.arc}π = 2π×${item.radius}×θ/360이므로 θ=${item.angle}°야.',
          mark: '호의 길이 ${item.arc}πcm',
        );
      default:
        final diameter = 4 + 2 * _random.nextInt(9);
        final coefficient = diameter * diameter ~/ 4;
        return circle(
          question: '지름이 ${diameter}cm인 원의 넓이는? (원주율은 π로 나타내.)',
          answer: '${coefficient}πcm²',
          wrongs: [
            '${diameter}πcm²',
            '${diameter * diameter}πcm²',
            '${diameter ~/ 2}πcm²',
          ],
          explanation: '반지름은 ${diameter ~/ 2}cm이므로 넓이 = π×${diameter ~/ 2}² = ${coefficient}πcm²야.',
          markedSides: ['${diameter ~/ 2}cm', '$diameter cm', '넓이'],
        );
    }
  }

  MathProblem _polygonDiagonalProblem() {
    final n = 4 + _random.nextInt(12);
    final d = n * (n - 3) ~/ 2;
    final t = _random.nextInt(5);
    if (t == 1) {
      final oneVertex = n - 3;
      return _diagramMc(
        question: '${n}각형의 한 꼭짓점에서 그을 수 있는 대각선은 몇 개일까?',
        answer: 1,
        options: _numberOptions(oneVertex),
        explanation: '자기 자신과 양옆 꼭짓점은 연결하지 않으므로 $n−3=$oneVertex개야.',
        kind: GeometryDiagramKind.middleQuadrilateral,
        labels: ['polygon', '$n'],
      );
    }
    if (t == 2) {
      final triangles = n - 2;
      return _diagramMc(
        question: '${n}각형을 한 꼭짓점에서 대각선으로 나누면 삼각형은 몇 개일까?',
        answer: 1,
        options: _numberOptions(triangles),
        explanation: '한 꼭짓점에서 나누면 삼각형이 $n−2=$triangles개 생겨.',
        kind: GeometryDiagramKind.middleQuadrilateral,
        labels: ['polygon', '$n'],
      );
    }
    if (t == 3) {
      final reverseN = [5, 7, 8, 10][_random.nextInt(4)];
      final reverseD = reverseN * (reverseN - 3) ~/ 2;
      return _diagramMc(
        question: '대각선의 총개수가 $reverseD개인 다각형은 몇 각형일까?',
        answer: 1,
        options: _numberOptions(reverseN, unit: '각형'),
        explanation: 'n(n−3)/2=${_eul(reverseD)} 만족하는 n을 찾으면 n=${_iya(reverseN)}.',
        kind: GeometryDiagramKind.middleQuadrilateral,
        labels: ['polygon', '$reverseN'],
      );
    }
    if (t == 4) {
      return _diagramMc(
        question: '대각선의 총개수가 꼭짓점 수와 같은 다각형은?',
        answer: 1,
        options: _textOptions('오각형', ['삼각형', '사각형', '육각형']),
        explanation: 'n(n−3)/2=n을 풀면 n=5이므로 오각형이야.',
        kind: GeometryDiagramKind.middleQuadrilateral,
        labels: const ['polygon', 'pentagon'],
      );
    }
    return _diagramMc(
      question: '${n}각형의 대각선의 총개수는?',
      answer: 1,
      options: _numberOptions(d),
      explanation:
          '대각선의 총개수는 n(n−3)/2야. $n×($n−3)/2=${_ro(d)} 계산해.',
      kind: GeometryDiagramKind.middleQuadrilateral,
      labels: ['polygon', '$n'],
    );
  }

  MathProblem _polyhedronStructureProblem() {
    final n = 3 + _random.nextInt(6);
    final type = _random.nextInt(6);
    final prismFaces = n + 2;
    final prismEdges = 3 * n;
    final prismVertices = 2 * n;
    if (type == 0) {
      return _diagramMc(
        question: '밑면이 ${n}각형인 각기둥의 면의 수는?',
        answer: 1,
        options: _numberOptions(prismFaces, unit: '개'),
        explanation: '각기둥은 밑면 2개와 옆면 $n개라서 면은 n+2=$prismFaces개야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['prism'],
      );
    }
    if (type == 1) {
      return _diagramMc(
        question: '밑면이 ${n}각형인 각기둥의 모서리 수는?',
        answer: 1,
        options: _numberOptions(prismEdges, unit: '개'),
        explanation: '아래·위 밑면에 각각 n개, 옆으로 잇는 모서리 n개라서 3n=$prismEdges개야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['prism'],
      );
    }
    if (type == 2) {
      return _diagramMc(
        question: '밑면이 ${n}각형인 각기둥의 꼭짓점 수는?',
        answer: 1,
        options: _numberOptions(prismVertices, unit: '개'),
        explanation: '아래 밑면에 n개, 위 밑면에 n개가 있으므로 2n=$prismVertices개야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['prism'],
      );
    }
    if (type == 3) {
      final pyramidFaces = n + 1;
      final pyramidEdges = 2 * n;
      final pyramidVertices = n + 1;
      return _diagramMc(
        question: '밑면이 ${n}각형인 각뿔의 면·모서리·꼭짓점 수는?',
        answer: 1,
        options: _textOptions(
          '$pyramidFaces·$pyramidEdges·$pyramidVertices',
          [
            '$pyramidEdges·$pyramidFaces·$pyramidVertices',
            '$pyramidVertices·$pyramidEdges·$pyramidFaces',
            '$pyramidFaces·$pyramidVertices·$pyramidEdges',
          ],
        ),
        explanation: '각뿔은 밑면 1개와 옆면 n개, 밑면 모서리 n개와 옆 모서리 n개, 꼭짓점 n+1개야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['pyramid'],
      );
    }
    if (type == 4) {
      return _diagramMc(
        question: '밑면이 서로 평행하고 옆면이 사다리꼴인 입체도형은?',
        answer: 1,
        options: _textOptions('각뿔대', ['각기둥', '각뿔', '회전체']),
        explanation: '각뿔을 밑면과 평행하게 잘라 낸 모양이 각뿔대야. 옆면은 사다리꼴이 돼.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['frustum'],
      );
    }
    final name = switch (n) {
      3 => '삼각기둥',
      4 => '사각기둥',
      5 => '오각기둥',
      6 => '육각기둥',
      7 => '칠각기둥',
      _ => '팔각기둥',
    };
    return _diagramMc(
      question: '면 ${prismFaces}개, 모서리 ${prismEdges}개, 꼭짓점 ${prismVertices}개인 각기둥은?',
      answer: 1,
      options: _textOptions(name, ['각뿔', '각뿔대', '원기둥']),
      explanation: '각기둥의 면·모서리·꼭짓점 수로 밑면의 변 수를 거꾸로 찾으면 $n이라서 $name이야.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['prism'],
    );
  }

  MathProblem _sectorPropertyProblem() {
    // 호와 넓이의 π 계수가 모두 정확한 조합만 사용해. 소수 계수를
    // round()로 버리면 정답이 달라지므로, 가능한 값을 미리 검증해 둬.
    const sectorCases = <({int radius, int theta, int arc, int area})>[
      (radius: 4, theta: 90, arc: 2, area: 4),
      (radius: 4, theta: 180, arc: 4, area: 8),
      (radius: 6, theta: 60, arc: 2, area: 6),
      (radius: 6, theta: 90, arc: 3, area: 9),
      (radius: 6, theta: 120, arc: 4, area: 12),
      (radius: 6, theta: 180, arc: 6, area: 18),
      (radius: 8, theta: 90, arc: 4, area: 16),
      (radius: 8, theta: 180, arc: 8, area: 32),
    ];
    final data = sectorCases[_random.nextInt(sectorCases.length)];
    final radius = data.radius;
    final theta = data.theta;
    final arc = data.arc;
    final area = data.area;
    final type = _random.nextInt(6);
    if (type == 0) {
      return _diagramMc(
        question: '중심각이 2배가 되면 같은 원에서 부채꼴의 호와 넓이는 어떻게 될까?',
        answer: 1,
        options: _textOptions('둘 다 2배가 돼', ['호만 2배가 돼', '넓이만 2배가 돼', '둘 다 변하지 않아']),
        explanation: '같은 원에서는 호와 넓이가 중심각의 비와 같아. 중심각이 2배면 둘 다 2배야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['sectorProperty'],
      );
    }
    if (type == 1) {
      return _diagramMc(
        question: '반지름 $radius인 부채꼴의 호의 길이가 ${arc}πcm일 때 중심각은?',
        answer: 1,
        options: _numberOptions(theta, unit: '°'),
        explanation: '호의 길이 ${arc}π=2π×$radius×θ/360이므로 중심각은 $theta°야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['sectorProperty'],
        markedSides: ['$radius', '${arc}π'],
      );
    }
    if (type == 2) {
      return _diagramMc(
        question: '반지름 ${radius}cm, 중심각 ${theta}°인 부채꼴의 넓이는?',
        answer: 1,
        options: _textOptions('${area}πcm²', [
          '${radius * radius}πcm²',
          '${area * 2}πcm²',
        '${area * 3}πcm²',
        ]),
        explanation: '부채꼴 넓이는 πr²×θ/360이야. ${radius * radius}×$theta/360=$area이므로 ${area}πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['sectorProperty'],
        markedSides: ['$radius', '$theta°'],
      );
    }
    if (type == 3) {
      return _diagramMc(
        question: '부채꼴의 넓이가 ${area}πcm²이고 반지름이 ${radius}cm일 때 중심각은?',
        answer: 1,
        options: _numberOptions(theta, unit: '°'),
        explanation: '${area}π=π×${radius * radius}×θ/360이므로 θ=$theta°야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['sectorProperty'],
        markedSides: ['$radius', '${area}π'],
      );
    }
    if (type == 4) {
      return _diagramMc(
        question: '다음 중 중심각에 정비례하지 않는 것은?',
        answer: 1,
        options: _textOptions('현의 길이', ['같은 원의 호의 길이', '같은 원의 부채꼴 넓이', '중심각이 정해진 부채꼴의 넓이']),
        explanation: '호와 부채꼴 넓이는 중심각에 정비례하지만 현의 길이는 그렇게 정비례하지 않아.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['sectorProperty'],
      );
    }
    final slant = 5;
    final triangleArea = radius * 5;
    return _diagramMc(
      question: '반지름 ${radius}cm, 호의 길이 ${slant * 2}πcm인 부채꼴을 삼각형처럼 모으면 넓이는?',
      answer: 1,
      options: _textOptions('${triangleArea}πcm²', [
        '${triangleArea * 2}πcm²',
        '${radius * radius}πcm²',
        '${slant}πcm²',
      ]),
      explanation: '부채꼴을 잘게 잘라 모으면 밑변은 호, 높이는 반지름이야. 1/2×${slant * 2}π×$radius=${triangleArea}π야.',
      kind: GeometryDiagramKind.elementaryCircle,
      labels: const ['sectorProperty'],
      markedSides: ['$radius', '${slant * 2}π'],
    );
  }

  MathProblem _shadedCircleProblem() {
    final type = _random.nextInt(10);
    if (type == 0) {
      return _diagramMc(
        question: '현과 호로 둘러싸인 색칠한 부분의 이름은?',
        answer: 1,
        options: _textOptions('활꼴', ['부채꼴', '원주', '할선']),
        explanation: '현과 그 현이 마주 보는 호가 둘러싼 영역을 활꼴이라고 해.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['segment'],
      );
    }
    if (type == 1) {
      return _diagramMc(
        question: '반지름 4cm인 반원의 넓이는?',
        answer: 1,
        options: _textOptions('8πcm²', ['16πcm²', '4πcm²', '8cm²']),
        explanation: '원 넓이 16π의 절반이므로 반원 넓이는 8πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['semicircle'],
        markedSides: const ['4'],
      );
    }
    if (type == 2) {
      return _diagramMc(
        question: '한 변이 4cm인 정사각형 안에 반지름 4cm인 사분원 2개의 넓이를 더하면?',
        answer: 1,
        options: _textOptions('8πcm²', ['4πcm²', '16πcm²', '8cm²']),
        explanation: '사분원 2개는 원의 절반이야. 반지름 4인 원 넓이 16π의 절반이라 8πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['leaf'],
        markedSides: const ['4'],
      );
    }
    if (type == 3) {
      return _diagramMc(
        question: '반지름 6cm인 원에서 중심각 120°인 부채꼴을 색칠했다. 색칠한 넓이는?',
        answer: 1,
        options: _textOptions('12πcm²', ['18πcm²', '36πcm²', '6πcm²']),
        explanation: '120°는 원의 1/3이야. π×6²×1/3=12πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['shadedSector'],
        markedSides: const ['6', '120°'],
      );
    }
    if (type == 4) {
      return _diagramMc(
        question: '반지름 4cm인 반원의 둘레는?',
        answer: 1,
        options: _textOptions('(8+4π)cm', ['(4+8π)cm', '8πcm', '16cm']),
        explanation: '반원 둘레는 지름이 8cm인 선분과 반원호 길이 4πcm도 더해 (8+4π)cm야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['semicirclePerimeter'],
        markedSides: const ['4'],
      );
    }
    if (type == 5) {
      final radius = [2, 4, 6][_random.nextInt(3)];
      final coefficient = radius * radius ~/ 2;
      return _diagramMc(
        question: '반지름 ${radius}cm인 반원의 넓이는?',
        answer: 1,
        options: _textOptions('${coefficient}πcm²', ['${radius * radius}πcm²', '${radius}πcm²', '${coefficient}cm²']),
        explanation: '원의 넓이 π×${radius}²의 절반이라 ${coefficient}πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['semicircle'],
        markedSides: ['$radius'],
      );
    }
    if (type == 6) {
      final radius = [3, 6, 9][_random.nextInt(3)];
      final coefficient = radius * radius ~/ 3;
      return _diagramMc(
        question: '반지름 ${radius}cm인 원에서 중심각 120°인 부채꼴의 넓이는?',
        answer: 1,
        options: _textOptions('${coefficient}πcm²', ['${radius * radius}πcm²', '${coefficient * 2}πcm²', '${radius}πcm²']),
        explanation: '120°는 원의 1/3이라서 π×${radius}²÷3=${coefficient}πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['shadedSector'],
        markedSides: ['$radius', '120°'],
      );
    }
    if (type == 7) {
      final side = [4, 6, 8][_random.nextInt(3)];
      final radius = side == 4 ? 2 : side == 6 ? 3 : 4;
      final coefficient = side == 4 ? '2' : side == 6 ? '9/2' : '8';
      final doubleCoefficient = side == 4 ? '4' : side == 6 ? '9' : '16';
      return _diagramMc(
        question: '한 변이 ${side}cm인 정사각형에서 반지름 ${radius}cm인 반원을 잘라 냈다. 남은 넓이는?',
        answer: 1,
        options: _textOptions('(${side * side}−${coefficient}π)cm²', ['(${side * side}−${doubleCoefficient}π)cm²', '${coefficient}πcm²', '${side * side}πcm²']),
        explanation: '정사각형 넓이 ${side * side}에서 반원 넓이 ${coefficient}π를 빼면 돼.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['shadedDifference'],
        markedSides: ['$side', '$radius'],
      );
    }
    if (type == 8) {
      final radius = [4, 6, 8][_random.nextInt(3)];
      final coefficient = radius * radius;
      return _diagramMc(
        question: '반지름 ${radius}cm인 원의 넓이 중 1/4을 색칠했다. 색칠한 넓이는?',
        answer: 1,
        options: _textOptions('${coefficient ~/ 4}πcm²', ['${coefficient}πcm²', '${coefficient ~/ 2}πcm²', '${radius}πcm²']),
        explanation: '1/4을 색칠했으므로 π×${radius}²÷4=${coefficient ~/ 4}πcm²야.',
        kind: GeometryDiagramKind.elementaryCircle,
        labels: const ['shadedSector'],
        markedSides: ['$radius', '90°'],
      );
    }
    final side = [6, 8, 10][_random.nextInt(3)];
    final radius = side == 6 ? 3 : side == 8 ? 4 : 5;
    final coefficient = side == 6 ? '9/2' : side == 8 ? '8' : '25/2';
    final doubleCoefficient = side == 6 ? '9' : side == 8 ? '16' : '25';
    return _diagramMc(
      question: '한 변이 ${side}cm인 정사각형에서 반지름 ${radius}cm인 반원을 잘라 냈다. 남은 넓이는?',
      answer: 1,
      options: _textOptions('(${side * side}−${coefficient}π)cm²', ['(${side * side}−${doubleCoefficient}π)cm²', '${coefficient}πcm²', '${side * side}πcm²']),
      explanation: '정사각형 넓이 ${side * side}에서 반원 넓이 ${coefficient}π를 빼면 돼.',
      kind: GeometryDiagramKind.elementaryCircle,
      labels: const ['shadedDifference'],
      markedSides: ['$side', '$radius'],
    );
  }

  /// M-GEO-71 원뿔 전개도·원뿔대. 전개도와 원뿔대의 핵심 관계를 묻는다.
  MathProblem _coneNetFrustumProblem() {
    final type = _random.nextInt(6);
    final radius = [3, 4, 6][_random.nextInt(3)];
    final slant = radius * 2;
    if (type == 0) {
      final angle = 360 * radius ~/ slant;
      return _diagramMc(
        question: '원뿔의 밑면 반지름이 ${radius}cm, 모선이 ${slant}cm일 때 전개도 부채꼴의 중심각은?',
        answer: 1,
        options: _numberOptions(angle, unit: '°'),
        explanation: '전개도 부채꼴의 호가 밑면의 둘레와 같아서 중심각은 360×$radius÷$slant=${angle}°야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['coneNet'],
        markedSides: ['$radius', '$slant'],
      );
    }
    if (type == 1) {
      final lateral = radius * slant;
      return _diagramMc(
        question: '반지름 ${radius}cm, 모선 ${slant}cm인 원뿔의 옆넓이는 몇 π일까?',
        answer: 1,
        options: _numberOptions(lateral),
        explanation: '원뿔의 옆넓이는 πrℓ이야. ${radius}×${slant}=${lateral}이므로 ${lateral}π야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['coneNet'],
        markedSides: ['$radius', '$slant'],
      );
    }
    if (type == 2) {
      final total = radius * (radius + slant);
      return _diagramMc(
        question: '반지름 ${radius}cm, 모선 ${slant}cm인 원뿔의 겉넓이는 몇 π일까?',
        answer: 1,
        options: _numberOptions(total),
        explanation: '겉넓이는 밑넓이와 옆넓이의 합이야. πr²+πrℓ=π×$radius×(${radius}+${slant})=${total}π야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['coneNet'],
        markedSides: ['$radius', '$slant'],
      );
    }
    if (type == 3) {
      final big = [6, 8, 10][_random.nextInt(3)];
      final small = big ~/ 2;
      // (R²+Rr+r²)h/3이 항상 정수가 되도록 높이를 3의 배수로 고른다.
      final height = 3 + 3 * _random.nextInt(3);
      final coefficient = (big * big + big * small + small * small) * height ~/ 3;
      return _diagramMc(
        question: '밑면 반지름이 ${big}cm인 원과 ${small}cm인 원으로 이루어지고 높이가 ${height}cm인 원뿔대의 부피는 몇 π일까?',
        answer: 1,
        options: _numberOptions(coefficient),
        explanation: '원뿔대 부피는 (1⁄3)π(R²+Rr+r²)h야. 계산하면 ${coefficient}π가 돼.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['frustum'],
        markedSides: ['$big', '$small', '$height'],
      );
    }
    if (type == 4) {
      return _diagramMc(
        question: '원뿔을 밑면과 평행하게 잘라서 만든 입체도형은?',
        answer: 1,
        options: _textOptions('원뿔대', ['각뿔대', '원기둥', '구']),
        explanation: '원뿔을 밑면과 평행한 평면으로 잘라 내면 두 원형 밑면을 가진 원뿔대가 돼.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['frustum'],
      );
    }
    final circumference = 2 * radius;
    return _diagramMc(
      question: '원뿔 전개도에서 부채꼴의 호의 길이는 밑면 원의 무엇과 같을까?',
      answer: 1,
      options: _textOptions('둘레 ${circumference}πcm', [
        '넓이 ${radius * radius}πcm²',
        '지름 ${radius * 2}cm',
        '모선 ${slant}cm',
      ]),
      explanation: '전개도에서 옆면의 호를 말아 밑면을 만들기 때문에 호의 길이는 밑면 원의 둘레와 같아.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['coneNet'],
      markedSides: ['$radius', '$slant'],
    );
  }

  /// M-GEO-72 구와 원기둥. 구의 넓이·부피와 원기둥과의 관계를 연습한다.
  MathProblem _sphereCylinderProblem() {
    final type = _random.nextInt(6);
    // 반구 부피 2πr³/3이 정수가 되도록 반지름은 3의 배수만 사용한다.
    final radius = [3, 6, 9][_random.nextInt(3)];
    if (type == 0) {
      final coefficient = 3 * radius * radius;
      return _diagramMc(
        question: '반지름 ${radius}cm인 반구의 겉넓이는 몇 π일까? (밑면도 포함해)',
        answer: 1,
        options: _numberOptions(coefficient),
        explanation: '반구의 겉넓이는 곡면 2πr²과 밑면 πr²의 합이라 3πr²이야. 답은 ${coefficient}π야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['hemisphere'],
        markedSides: ['$radius'],
      );
    }
    if (type == 1) {
      final coefficient = 2 * radius * radius * radius ~/ 3;
      return _diagramMc(
        question: '반지름 ${radius}cm인 반구의 부피는 몇 π일까?',
        answer: 1,
        options: _numberOptions(coefficient),
        explanation: '구의 부피가 (4⁄3)πr³이므로 반구는 (2⁄3)πr³이야. 답은 ${coefficient}π야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['hemisphere'],
        markedSides: ['$radius'],
      );
    }
    if (type == 2) {
      return _diagramMc(
        question: '반지름과 높이가 같은 원기둥, 구, 원뿔의 부피 관계로 옳은 것은?',
        answer: 1,
        options: _textOptions('원뿔 : 구 : 원기둥 = 1 : 2 : 3', [
          '1 : 1 : 1',
          '1 : 3 : 2',
          '2 : 3 : 1',
        ]),
        explanation: '높이가 지름인 원기둥을 기준으로 보면 원뿔은 1, 구는 2, 원기둥은 3의 비가 돼.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['sphereCylinder'],
      );
    }
    if (type == 3) {
      final height = 2 * radius;
      return _diagramMc(
        question: '반지름 ${radius}cm인 구를 꼭 감싸는 원기둥의 높이는?',
        answer: 1,
        options: _numberOptions(height, unit: 'cm'),
        explanation: '구의 지름이 원기둥의 높이와 같으므로 높이는 2×$radius=${height}cm야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['sphereCylinder'],
        markedSides: ['$radius', '$height'],
      );
    }
    if (type == 4) {
      final height = 2 * radius;
      final coefficient = radius * radius * height;
      return _diagramMc(
        question: '반지름 ${radius}cm, 높이 ${height}cm인 원기둥의 부피는 몇 π일까?',
        answer: 1,
        options: _numberOptions(coefficient),
        explanation: '원기둥의 부피는 πr²h야. ${radius * radius}×$height=${coefficient}이므로 ${coefficient}π야.',
        kind: GeometryDiagramKind.middleSolid,
        labels: const ['cylinder'],
        markedSides: ['$radius', '$height'],
      );
    }
    final surface = 4 * radius * radius;
    return _diagramMc(
      question: '반지름 ${radius}cm인 구의 겉넓이는 몇 π일까?',
      answer: 1,
      options: _numberOptions(surface),
      explanation: '구의 겉넓이는 4πr²이야. 4×${radius * radius}=$surface라서 ${surface}π야.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['sphere'],
      markedSides: ['$radius'],
    );
  }

  /// 제곱근이 남는 빗변. 피타고라스 수(자연수 세 변)는 넣지 않는다.
  static const _pythagHypRoots =
      <({int a, int b, String answer, List<String> wrongs})>[
        (a: 1, b: 2, answer: '√5', wrongs: ['5', '√10', '√2', '√4']),
        (a: 1, b: 3, answer: '√10', wrongs: ['10', '√13', '√5', '2√10']),
        (a: 1, b: 4, answer: '√17', wrongs: ['17', '√15', '√13', '4']),
        (a: 2, b: 3, answer: '√13', wrongs: ['13', '5', '√5', '√10']),
        (a: 2, b: 4, answer: '2√5', wrongs: ['√20', '4√5', '√5', '6']),
        (a: 2, b: 5, answer: '√29', wrongs: ['29', '7', '√25', '√34']),
        (a: 2, b: 6, answer: '2√10', wrongs: ['√40', '4√10', '√10', '8']),
        (a: 3, b: 5, answer: '√34', wrongs: ['34', '8', '√25', '2√34']),
        (a: 3, b: 6, answer: '3√5', wrongs: ['√45', '9√5', '√15', '15']),
        (a: 4, b: 5, answer: '√41', wrongs: ['41', '9', '√40', '√45']),
        (a: 4, b: 6, answer: '2√13', wrongs: ['√52', '4√13', '√13', '10']),
        (a: 4, b: 8, answer: '4√5', wrongs: ['√80', '2√5', '8√5', '12']),
        (a: 5, b: 6, answer: '√61', wrongs: ['61', '11', '√60', '√65']),
        (a: 5, b: 10, answer: '5√5', wrongs: ['√125', '10√5', '√25', '15']),
      ];

  /// 빗변과 한 직각변을 알 때 남은 직각변. 결과도 제곱근이다.
  static const _pythagLegRoots =
      <({int c, int a, String answer, List<String> wrongs})>[
        (c: 5, a: 1, answer: '2√6', wrongs: ['√24', '4√6', '√6', '6']),
        (c: 5, a: 2, answer: '√21', wrongs: ['21', '3', '√25', '√20']),
        (c: 6, a: 2, answer: '4√2', wrongs: ['√32', '2√2', '8√2', '8']),
        (c: 6, a: 4, answer: '2√5', wrongs: ['√20', '4√5', '√5', '4']),
        (c: 7, a: 1, answer: '4√3', wrongs: ['√48', '2√3', '√3', '12']),
        (c: 7, a: 2, answer: '3√5', wrongs: ['√45', '9√5', '√5', '5']),
        (c: 7, a: 4, answer: '√33', wrongs: ['33', '5', '√32', '√36']),
        (c: 8, a: 2, answer: '2√15', wrongs: ['√60', '4√15', '√15', '6']),
        (c: 8, a: 4, answer: '4√3', wrongs: ['√48', '2√3', '8√3', '6']),
        (c: 9, a: 3, answer: '6√2', wrongs: ['√72', '3√2', '2√6', '8']),
        (c: 10, a: 2, answer: '4√6', wrongs: ['√96', '2√6', '8√6', '8']),
        (c: 10, a: 4, answer: '2√21', wrongs: ['√84', '4√21', '√21', '8']),
      ];

  /// 제곱인수를 밖으로 낸 꼴만 정답이다. √20과 2√5는 값이 같아도
  /// 간단히 하지 않은 √20은 고르지 않는다.
  String _pythagRootLengthExplanation({
    required String head,
    required int raw,
    required String answer,
    required String lengthName,
  }) {
    final bare = '√$raw';
    if (answer == bare) {
      return '$head$raw에는 제곱인 인수가 없으므로 $lengthName은 ${_iya(answer)}.';
    }
    return '$head$bare에서 제곱인 인수를 밖으로 내면 $lengthName은 ${_iya(answer)}. '
        '$bare만 쓰면 아직 간단히 하지 않은 거야.';
  }

  /// M-GEO-67 피타고라스2. 길이가 자연수로 떨어지지 않아 제곱근으로 남는다.
  MathProblem _pythagoreanRootProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        final item = _pythagHypRoots[_random.nextInt(_pythagHypRoots.length)];
        final sum = item.a * item.a + item.b * item.b;
        return _diagramMcShuffled(
          question: _pick([
            '직각변이 ${item.a}, ${item.b}인 직각삼각형의 빗변을 간단히 나타내면?',
            '직각을 낀 두 변이 ${item.a}, ${item.b}일 때 빗변을 간단히 하면?',
            '두 직각변이 ${item.a}, ${item.b}일 때 가장 긴 변을 간단히 나타내면?',
          ]),
          answer: 1,
          options: _textOptions(item.answer, item.wrongs),
          explanation: _pythagRootLengthExplanation(
            head:
                '${item.a}²+${item.b}²=${item.a * item.a}+${item.b * item.b}=$sum${_batchimIya(sum)}. ',
            raw: sum,
            answer: item.answer,
            lengthName: '빗변',
          ),
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't0'],
          markedSides: ['${item.a}', '${item.b}', ''],
        );
      case 1:
        final item = _pythagLegRoots[_random.nextInt(_pythagLegRoots.length)];
        final diff = item.c * item.c - item.a * item.a;
        return _diagramMcShuffled(
          question: _pick([
            '빗변이 ${item.c}, 한 직각변이 ${item.a}일 때 다른 직각변을 간단히 나타내면?',
            '빗변 ${item.c}, 직각변 ${item.a}이면 남은 직각변을 간단히 하면?',
            '빗변 ${item.c}인 직각삼각형에서 한 직각변이 ${item.a}이면 다른 직각변을 간단히 나타내면?',
          ]),
          answer: 1,
          options: _textOptions(item.answer, item.wrongs),
          explanation: _pythagRootLengthExplanation(
            head:
                '${item.c}²−${item.a}²=${item.c * item.c}−${item.a * item.a}=$diff${_batchimIya(diff)}. ',
            raw: diff,
            answer: item.answer,
            lengthName: '다른 직각변',
          ),
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't1'],
          markedSides: ['${item.a}', '', '${item.c}'],
        );
      case 2:
        final simplifiable = [
          for (final item in _pythagHypRoots)
            if (!item.answer.startsWith('√')) item,
        ];
        final item = simplifiable[_random.nextInt(simplifiable.length)];
        final raw = item.a * item.a + item.b * item.b;
        return _diagramMcShuffled(
          question: _pick([
            '직각변이 ${item.a}, ${item.b}일 때 빗변 √${_eul(raw)} 간단히 하면?',
            '두 직각변 ${item.a}, ${item.b}의 빗변 √${_eul(raw)} 가장 간단히 쓰면?',
            '√$raw${_batchimEun(raw)} 직각변 ${item.a}, ${item.b}의 빗변이야. 간단히 하면?',
          ]),
          answer: 1,
          options: _textOptions(item.answer, item.wrongs),
          explanation: _pythagRootLengthExplanation(
            head: '${item.a}²+${item.b}²=$raw이니까 빗변은 √$raw${_batchimIya(raw)}. ',
            raw: raw,
            answer: item.answer,
            lengthName: '빗변',
          ),
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't2'],
          markedSides: ['${item.a}', '${item.b}', ''],
        );
      default:
        final item = _pythagHypRoots[_random.nextInt(_pythagHypRoots.length)];
        final sum = item.a * item.a + item.b * item.b;
        return _diagramMcShuffled(
          question: _pick([
            '${item.a}²+${item.b}²=$sum일 때 빗변을 간단히 나타내면?',
            '직각변의 제곱의 합이 $sum일 때 빗변을 간단히 하면? (${item.a}²+${item.b}²)',
            'a=${item.a}, b=${item.b}, a²+b²=$sum일 때 빗변 c를 간단히 나타내면?',
          ]),
          answer: 1,
          options: _textOptions(item.answer, item.wrongs),
          explanation: _pythagRootLengthExplanation(
            head: '빗변은 제곱의 합 $sum의 제곱근이야. ',
            raw: sum,
            answer: item.answer,
            lengthName: '빗변',
          ),
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth', 't3'],
          markedSides: ['${item.a}', '${item.b}', ''],
        );
    }
  }

  /// M-GEO-35 피타고라스 역
  /// M-GEO-35 피타고라스 역 — 4개 핵심 유형
  MathProblem _pythagoreanConverseProblem() {
    final type = _takeType(5);
    final tr = _pythagTriples[_random.nextInt(_pythagTriples.length)];
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick([
            '세 변의 길이가 ${tr.$1}, ${tr.$2}, ${tr.$3}인 삼각형은 직각삼각형이야?',
            '변 ${tr.$1}, ${tr.$2}, ${tr.$3}인 삼각형은 직각삼각형일까?',
            '세 변이 ${tr.$1}, ${tr.$2}, ${tr.$3}일 때 직각삼각형인가?',
          ]),
          answer: 1,
          options: _textOptions('예', ['아니오', '판단 불가', '이등변이다', '항상 둔각이다']),
          explanation:
              '${tr.$1}²+${tr.$2}²=${tr.$1 * tr.$1}+${tr.$2 * tr.$2}=${tr.$3 * tr.$3}=${tr.$3}²이므로 가장 긴 변의 대각이 직각이야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['scalene', 't0'],
          markedSides: ['${tr.$1}', '${tr.$3}', '${tr.$2}'],
        );
      case 1:
        final bad = tr.$3 + 1 + _random.nextInt(3);
        return _diagramMcShuffled(
          question: _pick([
            '세 변 ${tr.$1}, ${tr.$2}, $bad인 삼각형은 직각삼각형인가?',
            '변 ${tr.$1}, ${tr.$2}, $bad이면 직각삼각형일까?',
            '세 변이 ${tr.$1}, ${tr.$2}, $bad일 때 직각삼각형이라고 할 수 있는가?',
          ]),
          answer: 1,
          options: _textOptions('아니오', ['예', '항상 예', '이등변이면 예', '판단 불가']),
          explanation:
              '${tr.$1}²+${tr.$2}²=${tr.$3 * tr.$3}이고 $bad²=${bad * bad}이므로 같지 않아 직각이 아니야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['scalene', 't1'],
          markedSides: ['${tr.$1}', '$bad', '${tr.$2}'],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '피타고라스 정리의 역으로 알 수 있는 것은?',
            'a²+b²=c²가 성립할 때 옳은 것은? (c가 가장 긴 변)',
            '피타고라스 역의 뜻으로 바른 것은?',
          ]),
          answer: 1,
          options: _textOptions('a²+b²=c²이면 c의 대각이 직각', [
            '항상 예각삼각형이다',
            '항상 정삼각형이다',
            '넓이가 ab이다',
            '외심이 내부에 있다',
          ]),
          explanation: '가장 긴 변 c에 대해 a²+b²=c²이면 c의 대각이 90°야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['scalene', 't2'],
        );
      case 3:
        return _diagramMcShuffled(
          question: _pick([
            '변 ${tr.$1}, ${tr.$2}, ${tr.$3}일 때 직각이 있는 곳은?',
            '세 변 ${tr.$1}, ${tr.$2}, ${tr.$3}인 삼각형에서 직각은 어느 각인가?',
            'a=${tr.$1}, b=${tr.$2}, c=${tr.$3}일 때 직각은?',
          ]),
          answer: 1,
          options: _textOptions('가장 긴 변의 대각', [
            '가장 짧은 변의 대각',
            '세 각 모두',
            '없다',
            '밑각 두 개',
          ]),
          explanation:
              '${tr.$1}²+${tr.$2}²=${tr.$3}²이므로 직각은 가장 긴 변 ${tr.$3}의 대각이야.',
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: const ['scalene', 't3'],
          markedSides: ['${tr.$1}', '${tr.$3}', '${tr.$2}'],
        );
      default:
        return _pythagoreanLinearExpressionProblem();
    }
  }

  /// M-GEO-35 피타고라스 역 — 일차식 변의 길이 유형.
  ///
  /// 3²+4²=5²인 계수 구조를 사용해 제곱했을 때 x²항이 소거되도록
  /// 구성합니다. 임의의 일차식을 허용하지 않고, 실제 해에서 세 변이
  /// 피타고라스 수가 되도록 만들어 일차방정식으로 풀 수 있게 합니다.
  MathProblem _pythagoreanLinearExpressionProblem() {
    if (_random.nextBool()) return _pythagoreanLinearConstantProblem();
    const triples = <(int, int, int)>[
      (5, 12, 13),
      (8, 15, 17),
      (7, 24, 25),
    ];
    final triple = triples[_random.nextInt(triples.length)];
    final solution = 1 + _random.nextInt(4);
    final a = triple.$1 - 3 * solution;
    final b = triple.$2 - 4 * solution;
    final c = triple.$3 - 5 * solution;
    final sideA = _linearExpr(3, a);
    final sideB = _linearExpr(4, b);
    final hypotenuse = _linearExpr(5, c);
    final xCoefficient = 6 * a + 8 * b - 10 * c;
    final constant = a * a + b * b - c * c;
    final distractors = <int>{
      solution + 1,
      solution + 2,
      solution - 1,
      -solution,
    }..remove(solution);
    var next = solution + 3;
    while (distractors.length < 3) {
      if (next != solution) distractors.add(next);
      next++;
    }

    return _diagramMcShuffled(
      question:
          '직각삼각형의 세 변의 길이가 $sideA, $sideB, $hypotenuse일 때,\n'
          '피타고라스 정리의 역을 이용해 x의 값을 구해.',
      answer: 1,
      options: _textOptions('$solution', [
        for (final value in distractors) _signedNum(value),
      ]),
      explanation:
          '가장 긴 변을 기준으로 제곱의 관계를 확인해.\n'
          '($sideA)² + ($sideB)² = ($hypotenuse)²\n'
          'x²항은 3² + 4² − 5² = 0이므로 사라져.\n'
          '${_linearExpr(xCoefficient, constant)} = 0\n'
          '따라서 x = ${_iya(solution)}.\n'
          'x를 대입하면 세 변은 ${triple.$1}, ${triple.$2}, ${_iga(triple.$3)} 되어 '
          '5-12-13과 같은 피타고라스 관계를 만족해.',
      kind: GeometryDiagramKind.elementaryRightTriangle,
      labels: const ['pythLinear', 't4'],
      markedSides: [sideA, sideB, hypotenuse],
    );
  }

  /// 피타고라스 역의 일차식-상수-일차식 유형.
  ///
  /// (x+a)² + m² = (x+b)² 구조에서는 양변의 x²항이 소거됩니다.
  MathProblem _pythagoreanLinearConstantProblem() {
    const triples = <(int, int, int)>[
      (3, 4, 5),
      (5, 12, 13),
      (8, 15, 17),
    ];
    final triple = triples[_random.nextInt(triples.length)];
    final solution = 1 + _random.nextInt(4);
    final a = triple.$1 - solution;
    final b = triple.$3 - solution;
    final sideA = _linearExpr(1, a);
    final constantSide = '${triple.$2}';
    final hypotenuse = _linearExpr(1, b);
    final xCoefficient = 2 * a - 2 * b;
    final constant = a * a + triple.$2 * triple.$2 - b * b;
    final distractors = <int>{
      solution + 1,
      solution + 2,
      solution - 1,
      -solution,
    }..remove(solution);
    var next = solution + 3;
    while (distractors.length < 3) {
      if (next != solution) distractors.add(next);
      next++;
    }

    return _diagramMcShuffled(
      question:
          '직각삼각형의 세 변의 길이가 $sideA, $constantSide, $hypotenuse일 때,\n'
          '피타고라스 정리의 역을 이용해 x의 값을 구해.',
      answer: 1,
      options: _textOptions('$solution', [
        for (final value in distractors) _signedNum(value),
      ]),
      explanation:
          '가장 긴 변을 기준으로 제곱의 관계를 확인해.\n'
          '($sideA)² + $constantSide² = ($hypotenuse)²\n'
          '양변에 있는 x²항이 소거되어 일차방정식이 돼.\n'
          '${_linearExpr(xCoefficient, constant)} = 0\n'
          '따라서 x = ${_iya(solution)}.\n'
          'x를 대입하면 세 변은 ${triple.$1}, ${triple.$2}, ${_iga(triple.$3)} 돼.',
      kind: GeometryDiagramKind.elementaryRightTriangle,
      labels: const ['pythLinear', 't4'],
      markedSides: [sideA, constantSide, hypotenuse],
    );
  }

  /// M-GEO-36 특수 직각삼각형 — 4개 핵심 유형
  MathProblem _specialRightTriangleProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        final leg = 2 + _random.nextInt(8);
        return _diagramMcShuffled(
          question: _pick([
            '45°-45°-90° 직각삼각형에서 직각변이 $leg일 때 빗변은?',
            '이등변 직각삼각형의 직각변이 $leg일 때 빗변은?',
            '두 예각이 모두 45°이고 직각변이 $leg이면 빗변은?',
          ]),
          answer: 1,
          options: _textOptions('$leg√2', [
            '$leg',
            '${leg * 2}',
            '$leg√3',
            '${leg * 3}',
          ]),
          explanation: '45-45-90의 비는 1:1:√2이므로 빗변은 $leg√2야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['special45', 't0'],
          markedSides: ['$leg', '$leg', ''],
          markedAngles: ['45°', '45°'],
        );
      case 1:
        final short = 2 + _random.nextInt(7);
        return _diagramMcShuffled(
          question: _pick([
            '30°-60°-90° 직각삼각형에서 30° 대변(짧은 변)이 $short일 때 빗변은?',
            '30-60-90에서 짧은 변이 $short이면 빗변은?',
            '30°의 대변이 $short일 때 빗변의 길이는?',
          ]),
          answer: 1,
          options: _numberOptions(short * 2),
          explanation: '30-60-90의 비는 1:√3:2이므로 빗변은 짧은 변의 2배인 ${_iya(short * 2)}.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['special30', 't1'],
          markedSides: ['$short', '', ''],
          markedAngles: ['60°', '30°'],
        );
      case 2:
        final short = 2 + _random.nextInt(6);
        return _diagramMcShuffled(
          question: _pick([
            '30°-60°-90°에서 짧은 변이 $short일 때 60° 대변(긴 직각변)은?',
            '30-60-90에서 30° 대변이 $short이면 60° 대변은?',
            '짧은 변이 $short인 30-60-90 삼각형에서 긴 직각변은?',
          ]),
          answer: 1,
          options: _textOptions('$short√3', [
            '$short',
            '${short * 2}',
            '$short√2',
            '${short * 3}',
          ]),
          explanation: '60° 대변은 짧은 변의 √3배이므로 $short√3이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['special30', 't2'],
          markedSides: ['$short', '', ''],
          markedAngles: ['60°', '30°'],
        );
      default:
        return _diagramMcShuffled(
          question: _pick(const [
            '30°-60°-90° 삼각형의 변의 비로 옳은 것은?',
            '짧은 변 : 긴 직각변 : 빗변으로 바른 30-60-90의 비는?',
            '30-60-90 직각삼각형의 변의 비는?',
          ]),
          answer: 1,
          options: _textOptions('1 : √3 : 2', [
            '1 : 1 : √2',
            '3 : 4 : 5',
            '1 : 2 : √3',
            '2 : 3 : 4',
          ]),
          explanation: '짧은 변(30° 대변) : 긴 직각변(60° 대변) : 빗변 = 1 : √3 : 2야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['special30', 't3'],
          markedAngles: ['60°', '30°'],
        );
    }
  }

  /// M-GEO-37 삼각비 대응 (정의·변 구별) — 4개 핵심 유형
  MathProblem _trigRatioIdentifyProblem() {
    final type = _takeType(4);
    switch (type) {
      case 0:
        return _diagramMcShuffled(
          question: _pick(const [
            '직각삼각형에서 sin A는 어떤 비야?',
            'sin A의 정의로 옳은 것은?',
            '예각 A에 대한 sin A는?',
          ]),
          answer: 1,
          options: _textOptions('대변/빗변', [
            '인접변/빗변',
            '대변/인접변',
            '빗변/대변',
            '인접변/대변',
          ]),
          explanation: 'sin A = (A의 대변)/(빗변)이야. 인접변을 분자에 두면 cos야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['trig', 't0'],
          markedAngles: ['A', ''],
        );
      case 1:
        return _diagramMcShuffled(
          question: _pick(const [
            '직각삼각형에서 cos A는 어떤 비야?',
            'cos A의 정의로 옳은 것은?',
            '예각 A에 대한 cos A는?',
          ]),
          answer: 1,
          options: _textOptions('인접변/빗변', [
            '대변/빗변',
            '대변/인접변',
            '빗변/인접변',
            '빗변/대변',
          ]),
          explanation: 'cos A = (A의 인접변)/(빗변)이야. 대변을 분자에 두면 sin이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['trig', 't1'],
          markedAngles: ['A', ''],
        );
      case 2:
        return _diagramMcShuffled(
          question: _pick(const [
            '직각삼각형에서 tan A는 어떤 비야?',
            'tan A의 정의로 옳은 것은?',
            '예각 A에 대한 tan A는?',
          ]),
          answer: 1,
          options: _textOptions('대변/인접변', [
            '대변/빗변',
            '인접변/빗변',
            '빗변/대변',
            '인접변/대변',
          ]),
          explanation: 'tan A = (A의 대변)/(A의 인접변)이야. 빗변은 분모에 없어.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['trig', 't2'],
          markedAngles: ['A', ''],
        );
      default:
        final triples = <(int, int, int)>[(3, 4, 5), (5, 12, 13), (8, 15, 17)];
        final tr = triples[_random.nextInt(triples.length)];
        return _diagramMcShuffled(
          question: _pick([
            'sin A = ${tr.$1}/${tr.$3}일 때 cos A의 양수 값은?',
            '직각삼각형에서 sin A=${tr.$1}/${tr.$3}이면 cos A는?',
            'sin A=${tr.$1}/${tr.$3}일 때 cos A는?',
          ]),
          answer: 1,
          options: _textOptions('${tr.$2}/${tr.$3}', [
            '${tr.$1}/${tr.$3}',
            '${tr.$1}/${tr.$2}',
            '${tr.$3}/${tr.$1}',
            '${tr.$3}/${tr.$2}',
          ]),
          explanation:
              '대변이 ${tr.$1}, 빗변이 ${tr.$3}이므로 인접변은 피타고라스로 ${_iya(tr.$2)}. 그래서 cos A=${tr.$2}/${tr.$3}.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['trig', 't3'],
          markedSides: ['${tr.$1}', '', '${tr.$3}'],
          markedAngles: ['A', ''],
        );
    }
  }

  /// M-GEO-38 삼각비 길이 계산
  MathProblem _trigLengthProblem() {
    final t = _random.nextInt(5);
    switch (t) {
      case 0:
        final scale = 1 + _random.nextInt(5);
        final adj = 4 * scale;
        final opp = 3 * scale;
        return _diagramMc(
          question: 'tan A=3/4이고 인접변이 $adj이면 대변은?',
          answer: 1,
          options: _numberOptions(opp),
          explanation: '대변/인접=3/4 → 대변=$adj×3/4=$opp.',
          kind: GeometryDiagramKind.rightTriangleCongruence,
        );
      case 1:
        final scale = 1 + _random.nextInt(4);
        final hyp = 5 * scale;
        final opp = 3 * scale;
        return _diagramMc(
          question: 'sin A=3/5이고 빗변이 $hyp이면 대변은?',
          answer: 1,
          options: _numberOptions(opp),
          explanation: '대변 = sin A × 빗변 = 3/5×$hyp=$opp.',
          kind: GeometryDiagramKind.rightTriangleCongruence,
        );
      case 2:
        final scale = 1 + _random.nextInt(4);
        final hyp = 5 * scale;
        final adj = 4 * scale;
        return _diagramMc(
          question: 'cos A=4/5이고 빗변이 $hyp이면 인접변은?',
          answer: 1,
          options: _numberOptions(adj),
          explanation: '인접변 = cos A × 빗변 = 4/5×$hyp=$adj.',
          kind: GeometryDiagramKind.rightTriangleCongruence,
        );
      case 3:
        final scale = 1 + _random.nextInt(5);
        final opp = 3 * scale;
        final hyp = 5 * scale;
        return _diagramMc(
          question: 'sin A=3/5이고 대변이 $opp이면 빗변은?',
          answer: 1,
          options: _numberOptions(hyp),
          explanation: '빗변 = 대변/sin A = $opp/(3/5)=$hyp.',
          kind: GeometryDiagramKind.rightTriangleCongruence,
        );
      default:
        return _diagramMc(
          question: 'tan A=5/12, 인접변=24일 때 대변은?',
          answer: 1,
          options: _numberOptions(10),
          explanation: '대변=24×5/12=10. (5-12-13 계열)',
          kind: GeometryDiagramKind.rightTriangleCongruence,
        );
    }
  }

  /// M-GEO-39 닮음의 뜻과 삼각형의 닮음 조건.
  /// 개념이해와 연산을 번갈아 뽑고, 숫자는 _poolRow로 고른다.
  MathProblem _similarityConditionProblem() {
    final t = _takeType(11);
    final row = _poolRow();
    switch (t) {
      case 0:
        return _simItem(
          question: '닮은 두 삼각형에서 대응각의 크기에 대한 설명으로 옳은 것은?',
          correct: '대응각의 크기는 서로 같다',
          wrongs: const [
            '대응각의 크기의 비는 닮음비와 같다',
            '대응각의 크기의 비는 닮음비의 제곱과 같다',
            '대응각은 닮음에서는 알 수 없다',
          ],
          explanation:
              '사진을 키워도 각은 그대로야. 대응각의 크기는 서로 같고, 닮음비만큼 늘어나는 것은 길이야. '
              '각의 비를 닮음비와 같다고 보면 길이와 각을 같은 양으로 착각한 거야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 1:
        return _similaritySasItem(row);
      case 2:
        return _simItem(
          question: '△ABC ∽ △DEF일 때 ∠B에 대응하는 각은?',
          correct: '∠E',
          wrongs: const ['∠D', '∠F', '∠C'],
          explanation:
              '닮음 기호는 꼭짓점을 대응하는 순서대로 적어. A-D, B-E, C-F라서 ∠B에 대응하는 각은 ∠E야. '
              '∠D는 첫 글자만 본 것이고, ∠F는 ∠C 쪽이야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 3:
        return _similaritySssItem(row);
      case 4:
        return _simItem(
          question: '삼각형의 닮음 조건이 아닌 것은?',
          correct: '두 쌍의 대응변의 길이의 비가 같고 끼인각이 아닌 한 각이 같다',
          wrongs: const [
            '세 쌍의 대응변의 길이의 비가 같다',
            '두 쌍의 대응변의 길이의 비와 그 끼인각의 크기가 각각 같다',
            '두 쌍의 대응각의 크기가 각각 같다',
          ],
          explanation:
              '끼인각이 아닌 각을 끼우면 SAS 닮음이 아니야. 삼각형의 닮음 조건은 SSS 닮음, SAS 닮음, AA 닮음 세 가지야. '
              'RHS는 직각삼각형이 합동인지 볼 때 쓰는 조건이야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 5:
        return _similarityAaAngleItem(row);
      case 6:
        return _simItem(
          question: '직각이등변삼각형 두 개에 대한 설명으로 옳은 것은?',
          correct: '항상 닮음이다',
          wrongs: const [
            '항상 합동이다',
            '직각만 같아서 닮음이라고 할 수 없다',
            '변의 길이의 비가 같아야만 닮음이다',
          ],
          explanation:
              '직각이등변삼각형은 90°와 45°, 45°가 정해져. 두 각이 같으니 AA 닮음이야. '
              '변의 길이까지 같다는 말은 없으니까 합동은 아니야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 7:
        return _similarityOverlapItem(row);
      case 8:
        return _simItem(
          question: '이등변삼각형 두 개에 대한 설명으로 옳은 것은?',
          correct: '꼭지각이 다르면 닮음이 아니다',
          wrongs: const [
            '이등변삼각형은 항상 닮음이다',
            '밑각이 있으면 항상 AA 닮음이다',
            '두 변이 같으면 SSS 닮음이다',
          ],
          explanation:
              '이등변삼각형이라도 꼭지각이 다르면 밑각도 달라져. 각이 다르면 AA 닮음이 아니야. '
              '두 변이 같다는 것만으로는 세 변의 비가 정해지지 않아.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 9:
        return _similarityAltitudeItem(row);
      default:
        return _simItem(
          question: '두 각이 각각 같은 두 삼각형에 대해 옳은 것은?',
          correct: 'AA 닮음이야. 합동이라고는 할 수 없다',
          wrongs: const ['항상 합동이다', '닮음도 합동도 아니다', '넓이가 같다'],
          explanation:
              '두 각이 같으면 나머지 한 각도 180°에서 빼서 같아지니까 모양이 같아. 이게 AA 닮음이야. '
              '크기까지 같다는 보장은 없으니까 합동이라고는 할 수 없어. '
              '합동인 두 도형은 닮음비가 1:1인 닮은 도형이야. 그래서 합동은 닮음의 특별한 경우야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
    }
  }

  MathProblem _similaritySasItem(int row) {
    // (6, 9, 8, 12)는 6:9 = 8:12 = 2:3이라 SAS 닮음이다.
    // 닮음이 아닌 줄은 6:9와 8:15가 다른 (6, 8, 9, 15)로 둔다.
    const rows = <(int, int, int, int)>[
      (6, 8, 9, 12),
      (4, 6, 6, 9),
      (5, 7, 10, 14),
      (3, 5, 6, 10),
      (8, 10, 12, 15),
      (6, 8, 9, 15),
    ];
    final item = rows[row % rows.length];
    final ab = item.$1;
    final ac = item.$2;
    final de = item.$3;
    final df = item.$4;
    const angle = 50;
    final similar = ab * df == ac * de;
    final correct = similar ? 'SAS 닮음' : '닮음 아님';
    return _simItem(
      question:
          'AB = $ab, AC = $ac, ∠A = $angle°인 △ABC와 '
          'DE = $de, DF = $df, ∠D = $angle°인 △DEF의 관계는?',
      correct: correct,
      wrongs: similar
          ? const ['SAS 합동', 'RHS', '닮음 아님']
          : const ['SAS 닮음', 'SAS 합동', 'RHS'],
      explanation: similar
          ? 'AB:DE = $ab:$de = ${_colonRatio(ab, de)}이고 '
              'AC:DF = $ac:$df = ${_iya(_colonRatio(ac, df))}. '
              '끼인각이 둘 다 $angle°로 같아. 그래서 SAS 닮음이야. '
              'SAS 합동은 길이 자체가 같을 때고, RHS는 직각삼각형이 합동인지 볼 때 쓰는 조건이야.'
          : 'AB:DE = $ab:$de = ${_colonRatio(ab, de)}이고 '
              'AC:DF = $ac:$df = ${_colonRatio(ac, df)}라 비가 달라. '
              '끼인각이 같아도 변의 비가 다르면 SAS 닮음이 아니야. '
              'RHS는 직각삼각형이 합동인지 볼 때 쓰는 조건이야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similaritySssItem(int row) {
    const rows = <(int, int, int, int, int, int)>[
      (4, 6, 8, 6, 9, 12),
      (3, 4, 5, 6, 8, 10),
      (5, 6, 7, 10, 12, 14),
      (2, 3, 4, 5, 7, 10),
      (6, 8, 10, 9, 12, 15),
      (4, 5, 6, 8, 10, 12),
    ];
    final item = rows[row % rows.length];
    final a = item.$1;
    final b = item.$2;
    final c = item.$3;
    final d = item.$4;
    final e = item.$5;
    final f = item.$6;
    final similar = a * e == b * d && b * f == c * e && a * f == c * d;
    final correct = similar ? 'SSS 닮음' : '닮음 아님';
    return _simItem(
      question:
          '세 변이 $a, $b, $c인 삼각형과 세 변이 $d, $e, $f인 삼각형의 관계는?',
      correct: correct,
      wrongs: similar
          ? const ['SSS 합동', 'AA 닮음', '닮음 아님']
          : const ['SSS 닮음', 'SSS 합동', 'AA 닮음'],
      explanation: similar
          ? '대응변의 비는 ${_iya(_colonRatio(a, d))}. 세 쌍이 모두 같아. SSS 닮음이야. '
              '세 변의 길이가 각각 같아야 SSS 합동이고, 각만 보면 AA 닮음이야.'
          : '$a:$d, $b:$e, ${_iga('$c:$f')} 한 비로 모이지 않아. SSS 닮음이 아니야. '
              '길이가 같다고 보면 합동으로 착각한 거야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityAaAngleItem(int row) {
    const pairs = <(int, int)>[
      (40, 60),
      (55, 70),
      (35, 85),
      (50, 65),
      (45, 75),
      (30, 80),
    ];
    final pair = pairs[row % pairs.length];
    final a = pair.$1;
    final e = pair.$2;
    final answer = 180 - a - e;
    return _simItem(
      question: '△ABC ∽ △DEF이고 ∠A = $a°, ∠E = $e°일 때 ∠F의 크기는?',
      correct: '$answer°',
      wrongs: [
        '${180 - a}°',
        '${180 - e}°',
        '$a°',
        '$e°',
        '${a + e}°',
      ],
      explanation:
          '∠E는 ∠B와 대응하는 각이라 ∠B = $e°야. '
          '∠F는 180°에서 $a°와 $e°를 빼서 $answer°야. '
          '한 각만 빼면 나머지 대응각을 빠뜨린 거야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityOverlapItem(int row) {
    const rows = <(int, int, int)>[
      (4, 6, 8),
      (3, 4, 6),
      (2, 3, 4),
      (3, 6, 9),
      (4, 6, 12),
      (5, 6, 10),
    ];
    final item = rows[row % rows.length];
    final ad = item.$1;
    final ae = item.$2;
    final ac = item.$3;
    final ab = ae * ac ~/ ad;
    final reversed = ac == 0 ? 0 : ae * ad ~/ ac;
    return _simItem(
      question:
          '△ABC에서 D는 AB 위, E는 AC 위이고 ∠ADE = ∠C야. '
          'AD = $ad, AE = $ae, AC = $ac일 때 AB의 길이는?',
      correct: '$ab',
      wrongs: ['$reversed', '$ac', '$ae', '$ad', '${ad + ae}', '${ac + ad}'],
      explanation:
          '∠ADE = ∠C이고 ∠A는 공통이라 △ADE ∽ △ACB (AA)야. '
          'AD:AC = AE:AB이니까 $ad:$ac = $ae:AB, '
          'AB = $ae×$ac÷$ad = ${_iya(ab)}. '
          '대응을 거꾸로 잡으면 AE×AD÷AC가 나와.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityAltitudeItem(int row) {
    const rows = <(int, int)>[
      (4, 9),
      (1, 4),
      (2, 8),
      (3, 12),
      (9, 16),
      (4, 16),
    ];
    final item = rows[row % rows.length];
    final bh = item.$1;
    final ch = item.$2;
    final product = bh * ch;
    final ah = sqrt(product).round();
    return _simItem(
      question:
          '∠A = 90°인 직각삼각형 ABC에서 AH ⊥ BC이고 BH = $bh, CH = $ch일 때 AH의 길이는?',
      correct: '$ah',
      wrongs: [
        '$product',
        '${bh + ch}',
        '$bh',
        '$ch',
        '${(bh + ch) ~/ 2}',
        '${product ~/ 2}',
      ],
      explanation:
          '∠B가 공통이고 직각이 하나씩 있어서 △HBA ∽ △ABC (AA), 같은 방법으로 △HAC ∽ △ABC야. '
          '그래서 △HBA ∽ △HAC이고 BH : AH = AH : CH야. '
          '그래서 AH² = BH×CH = $bh×$ch = $product이고 AH = ${_iya(ah)}. '
          '(BH+CH)÷2는 평균이고, BH×CH는 제곱근을 빼먹은 값이야.',
      kind: GeometryDiagramKind.elementaryRightTriangle,
      showHeightLine: true,
      markedSides: ['$bh', '$ch', ''],
    );
  }

  /// M-GEO-40 닮음비와 길이·둘레·그림자·축척.
  MathProblem _similarityLengthProblem() {
    final t = _takeType(8);
    final row = _poolRow();
    switch (t) {
      case 0:
        return _simItem(
          question: '닮음비가 2:3일 때 둘레의 비에 대한 설명으로 옳은 것은?',
          correct: '둘레의 비도 2:3이다',
          wrongs: const [
            '둘레의 비는 4:9이다',
            '둘레의 비는 8:27이다',
            '둘레의 비는 알 수 없다',
          ],
          explanation:
              '둘레는 변의 길이를 더한 것이라 길이의 비를 그대로 따라. 닮음비 2:3이면 둘레의 비도 2:3이야. '
              '4:9는 넓이의 비라서 둘레에 제곱을 쓴 거야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 1:
        return _similaritySideItem(row, reverse: false);
      case 2:
        return _similaritySideItem(row, reverse: true);
      case 3:
        return _similarityPerimeterItem(row);
      case 4:
        return _similarityAreaRatioTalk(row);
      case 5:
        return _similarityOtherSideItem(row);
      case 6:
        return _similarityShadowItem(row);
      default:
        return _similarityScaleItem(row);
    }
  }

  MathProblem _similaritySideItem(int row, {required bool reverse}) {
    const ratios = <(int, int)>[
      (2, 3),
      (2, 5),
      (3, 4),
      (3, 5),
      (4, 5),
      (1, 2),
    ];
    final pair = ratios[row % ratios.length];
    final a = pair.$1;
    final b = pair.$2;
    final m = 2 + ((row ~/ ratios.length) % 5);
    final small = a * m;
    final large = b * m;
    final height = (row ~/ 30) % 2 == 1;
    final topic = height ? '높이가' : '변이';
    if (reverse) {
      return _simItem(
        question:
            '두 삼각형의 닮음비가 $a : $b일 때, 큰 쪽 대응변이 $large이면 작은 쪽 변은?',
        correct: '$small',
        wrongs: [
          '$large',
          '${large + (b - a)}',
          '${large * b}',
          if (a != 0 && (large * b) % a == 0) '${large * b ~/ a}',
          '${large - a}',
        ],
        explanation:
            '대응변의 길이의 비가 닮음비와 같으니까 $a : $b = x : ${_iya(large)}. '
            '그래서 x = $large × $a ÷ $b = ${_iya(small)}. '
            '비를 뒤집거나 차만 더하면 작은 쪽이 아니야.',
        kind: GeometryDiagramKind.triangleCongruence,
      );
    }
    return _simItem(
      question:
          '두 삼각형의 닮음비가 $a : $b일 때, 작은 쪽의 $topic $small이면 대응하는 큰 쪽은?',
      correct: '$large',
      wrongs: [
        '$small',
        '${small + (b - a)}',
        '${small + b}',
        if ((small * a) % b == 0) '${small * a ~/ b}',
        '${small * b}',
      ],
      explanation:
          '대응변의 길이의 비가 닮음비와 같으니까 $a : $b = $small : x야. '
          '그래서 x = $small × $b ÷ $a = ${_iya(large)}. '
          '비를 뒤집거나 작은 쪽 값에 비의 차만 더하면 대응 길이가 아니야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityPerimeterItem(int row) {
    const ratios = <(int, int)>[
      (2, 3),
      (2, 5),
      (3, 4),
      (3, 5),
      (4, 5),
      (1, 2),
    ];
    final pair = ratios[row % ratios.length];
    final a = pair.$1;
    final b = pair.$2;
    final m = 3 + ((row ~/ ratios.length) % 6);
    final small = a * m;
    final large = b * m;
    final squareDenom = a * a;
    final squareNum = small * b * b;
    final squared = squareDenom != 0 && squareNum % squareDenom == 0
        ? squareNum ~/ squareDenom
        : null;
    final showSquared = squared != null && squared != large;
    return _simItem(
      question:
          '닮음비가 $a : $b이고 작은 삼각형의 둘레가 $small이면 큰 삼각형의 둘레는?',
      correct: '$large',
      wrongs: [
        if (showSquared) '$squared',
        '$small',
        '${small * b}',
        '${small + (b - a)}',
        '${large + a}',
        '${large + b}',
      ],
      explanation:
          '둘레도 길이라서 닮음비를 한 번만 써. $a : $b = $small : x, '
          'x = $small × $b ÷ $a = ${_iya(large)}. '
          '${showSquared ? '${_eun(squared)} 넓이의 비처럼 제곱한 값이야.' : '제곱은 둘레가 아니라 넓이에 쓰는 계산이야.'}',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityAreaRatioTalk(int row) {
    const ks = [2, 3, 4, 5, 6];
    final k = ks[row % ks.length];
    return _simItem(
      question: '닮음비가 1 : $k일 때 넓이의 비는?',
      correct: '1 : ${k * k}',
      wrongs: ['1 : $k', '$k : 1', '1 : ${k * k * k}'],
      explanation:
          '닮음비가 1 : k이면 밑변도 높이도 k배가 되니까 넓이는 k × k배야. '
          '그래서 넓이의 비는 1 : ${_iya(k * k)}. ${_eun(k)} 길이의 비이고, '
          '1 : ${_eun(k * k * k)} 부피의 비야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityOtherSideItem(int row) {
    const rows = <(int, int, int)>[
      (6, 9, 8),
      (4, 10, 6),
      (8, 12, 10),
      (6, 8, 9),
      (10, 15, 12),
      (9, 12, 15),
    ];
    final item = rows[row % rows.length];
    final ab = item.$1;
    final de = item.$2;
    final bc = item.$3;
    final ef = bc * de ~/ ab;
    return _simItem(
      question: '△ABC ∽ △DEF이고 AB = $ab, DE = $de, BC = $bc일 때 EF의 길이는?',
      correct: '$ef',
      wrongs: ['$de', '$bc', '$ab', '${bc + de - ab}', '${de * bc}'],
      explanation:
          '닮음비는 AB:DE = $ab:$de = ${_iya(_colonRatio(ab, de))}. '
          'BC:EF도 같으니까 EF = $bc × $de ÷ $ab = ${_iya(ef)}.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityShadowItem(int row) {
    const rows = <(String, String, String, int, List<String>)>[
      ('1.6', '2', '10', 8, ['10m', '2m', '16m']),
      ('1.5', '2', '12', 9, ['12m', '2m', '18m']),
      ('1.8', '3', '15', 9, ['15m', '3m', '18m']),
      ('1.2', '1.5', '10', 8, ['10m', '1.5m', '12m']),
      ('1.5', '1', '6', 9, ['6m', '1m', '3m']),
      ('1.6', '0.8', '5', 10, ['5m', '0.8m', '8m']),
    ];
    final item = rows[row % rows.length];
    final height = item.$1;
    final shadow = item.$2;
    final treeShadow = item.$3;
    final tree = item.$4;
    return _simItem(
      question:
          '키 ${height}m인 사람의 그림자가 ${shadow}m일 때, '
          '같은 시각 그림자가 ${treeShadow}m인 나무의 높이는?',
      correct: '${tree}m',
      wrongs: item.$5,
      explanation:
          '같은 시각의 키와 그림자는 닮음이야. '
          '$height : $shadow = x : $treeShadow이니까 '
          'x = $height × $treeShadow ÷ $shadow = ${tree}m야. '
          '그림자 길이를 그대로 고르면 높이가 아니야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityScaleItem(int row) {
    const rows = <(int, int, int)>[
      (25000, 8, 2),
      (50000, 6, 3),
      (20000, 15, 3),
      (10000, 30, 3),
      (50000, 4, 2),
      (25000, 12, 3),
    ];
    final item = rows[row % rows.length];
    final scale = item.$1;
    final cm = item.$2;
    final km = item.$3;
    return _simItem(
      question: '축척이 1:$scale인 지도에서 ${cm}cm 길이는 실제로 몇 km일까?',
      correct: '${km}km',
      wrongs: ['${cm}km', '${km * 2}km', '${km + cm}km', '1km'],
      explanation:
          '지도에서 1cm 길이는 실제 ${scale}cm야. ${cm}cm 길이는 ${cm}×$scale = ${cm * scale}cm이고, '
          '100000cm이면 1km이니까 ${km}km야. '
          '${cm}km인 값은 단위를 그대로 km로 읽은 실수야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  List<MathProblem> _generateBasicElements(int count) {
    final rng = Random(_seed('M-GEO-01') + _random.nextInt(9999));
    final out = <MathProblem>[];
    final used = <String>{};
    var round = 0;
    while (out.length < count && round < count * 40) {
      final problem = switch (round % 4) {
        0 => _basicElementPropertyMc(round),
        1 => _basicElementDiagramMc(round),
        2 => _basicElementSymbolMc(rng, round),
        _ => _basicElementOx(round),
      };
      round++;
      if (!used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem _basicElementPropertyMc(int round) {
    const entries = <List<String>>[
      ['위치만 나타내며 크기가 없는 것은?', '점', '점은 위치만 나타내며 크기가 없어.'],
      ['길이는 있지만 폭과 두께가 없는 것은?', '선', '선은 길이는 있지만 폭과 두께가 없어.'],
      ['가로와 세로 방향으로 펼쳐지며 두께가 없는 것은?', '평면', '평면은 가로와 세로 방향으로 펼쳐지며 두께가 없어.'],
      ['도형에서 한 위치를 나타내는 기본 요소는?', '점', '한 위치를 나타내는 기본 요소는 점이야.'],
      ['한 방향으로 이어진 길이를 생각할 수 있는 기본 요소는?', '선', '선은 길이 방향으로 이어지지만 폭과 두께는 없어.'],
      ['모든 방향으로 끝없이 펼쳐진 평평한 기본 요소는?', '평면', '평면은 그 안의 모든 방향으로 끝없이 펼쳐져.'],
    ];
    final entry = entries[(round ~/ 4) % entries.length];
    const options = ['점', '선', '평면', '각'];
    return _mc4(
      entry[0],
      options.indexOf(entry[1]) + 1,
      entry[2],
      options,
      extras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLinePlane,
        labels: ['elements', entry[1]],
      ),
    );
  }

  MathProblem _basicElementDiagramMc(int round) {
    const modes = ['point', 'line', 'plane'];
    const names = ['점', '선', '평면'];
    const symbols = [
      ['A', 'B', 'C', 'D'],
      ['l', 'm', 'n', 'p'],
      ['P', 'Q', 'R', 'S'],
    ];
    final variant = round ~/ 4;
    final target = variant % modes.length;
    final symbol = symbols[target][(variant ~/ modes.length) % 4];
    const options = ['점', '선', '평면', '각'];
    final correct = names[target];
    return _mc4(
      '위 그림에서 기호 ${_labelIga(symbol)} 붙은 도형의 기본 요소는?',
      options.indexOf(correct) + 1,
      '그림의 ${_labelEun(symbol)} ${_labelEul(_basicElementReading(modes[target], symbol))} 나타내.',
      options,
      extras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLinePlane,
        labels: [modes[target], symbol],
      ),
    );
  }

  MathProblem _basicElementSymbolMc(Random rng, int round) {
    const correctPairs = [
      'A — 점 A',
      'l — 직선 l',
      'P — 평면 P',
      'B — 점 B',
      'm — 직선 m',
      'Q — 평면 Q',
    ];
    final correct = correctPairs[(round ~/ 4) % correctPairs.length];
    final wrong = <String>[
      'A — 직선 A',
      'l — 점 l',
      'P — 직선 P',
      'm — 평면 m',
      'Q — 점 Q',
    ]..shuffle(rng);
    final options = <String>[
      correct,
      ...wrong.where((e) => e != correct).take(3),
    ];
    options.shuffle(rng);
    return _mc4(
      '다음 중 기호와 읽는 방법이 바르게 연결된 것은?',
      options.indexOf(correct) + 1,
      '점은 보통 대문자, 직선은 소문자, 평면은 대문자로 이름 붙여 읽어. 정답: “$correct”.',
      options,
      extras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLinePlane,
        labels: ['elements'],
      ),
    );
  }

  MathProblem _basicElementOx(int round) {
    const entries = <List<String>>[
      ['수학에서 점은 위치만 나타내며 크기가 없다.', 'O', '점은 위치만 나타내고 크기는 생각하지 않아.'],
      ['수학에서 선은 굵기와 두께를 가진다.', 'X', '선은 길이는 있지만 폭과 두께는 없어.'],
      [
        '평면은 두께 없이 모든 방향으로 끝없이 펼쳐진다.',
        'O',
        '평면은 두께가 없고 그 안의 모든 방향으로 끝없이 펼쳐져.',
      ],
      [
        '종이에 그린 점의 크기가 곧 수학적 점의 크기야.',
        'X',
        '종이에 그린 점은 크기 없는 수학적 점을 눈에 보이게 표현한 거야.',
      ],
      ['평행사변형 모양의 테두리가 평면의 실제 끝이야.', 'X', '평행사변형은 끝없이 펼쳐진 평면의 일부를 나타낸 그림이야.'],
      ['직선 l에서 l은 직선의 이름으로 사용할 수 있다.', 'O', '직선은 알파벳 소문자로 이름 붙일 수 있어.'],
      ['점 A에서 A는 점의 이름을 나타낸다.', 'O', '점은 보통 알파벳 대문자로 이름 붙여.'],
      ['평면 P는 그림 속 평행사변형 안에만 존재한다.', 'X', '그림은 평면의 일부만 나타내며 실제 평면은 끝없이 펼쳐져.'],
    ];
    final entry = entries[(round ~/ 4) % entries.length];
    return MathProblem(
      question: '다음 설명이 옳으면 O, 틀리면 X를 골라.\n${entry[0]}',
      answer: entry[1],
      explanation: entry[2],
      isOxQuiz: true,
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLinePlane,
        labels: ['elements'],
      ),
    );
  }

  String _basicElementReading(String mode, String symbol) => switch (mode) {
    'point' => '점 $symbol',
    'line' => '직선 $symbol',
    _ => '평면 $symbol',
  };

  List<MathProblem> _generateLineTypes(int count) {
    final rng = Random(_seed('M-GEO-02') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 40) {
      final problem = switch (round % 4) {
        0 => _focusedLineTypeSymbolMc(rng, round),
        1 => _focusedLineTypeSameFigureMc(round),
        2 => _focusedLineTypePropertyMc(round),
        _ => _focusedLineTypeRayStart(round),
      };
      round++;
      final mode = problem.geometryExtras?.labels.join('|') ?? '';
      if (!used.add('${problem.question}|$mode')) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem _focusedLineTypeSymbolMc(Random rng, int round) {
    const pairs = ['AB', 'CD', 'EF', 'PQ', 'RS', 'XY'];
    const modes = ['segment', 'ray', 'line'];
    final variant = round ~/ 4;
    final pair = pairs[(variant ~/ modes.length) % pairs.length];
    final target = variant % modes.length;
    final first = pair[0];
    final second = pair[1];
    final lineMode = modes[target];
    final correctName = switch (lineMode) {
      'segment' => '선분 SEG{$pair}',
      'ray' => '반직선 RAY{$pair}',
      _ => '직선 LINE{$pair}',
    };
    final distractorPool = <String>[
      '선분 SEG{$pair}',
      '반직선 RAY{$pair}',
      '직선 LINE{$pair}',
      '반직선 RAY{$second$first}',
      '선분 SEG{$second$first}',
    ];
    final wrong =
        distractorPool
            .where((name) => name != correctName)
            .where(
              (name) =>
                  !(lineMode == 'segment' && name == '선분 SEG{$second$first}'),
            )
            .toList()
          ..shuffle(rng);
    final options = <String>[correctName, ...wrong.take(3)]..shuffle(rng);

    return _mc4(
      '위 그림에서 $first, $second로 이름 붙인 도형은?',
      options.indexOf(correctName) + 1,
      switch (lineMode) {
        'segment' => '선분 SEG{$pair}: 두 점 사이만 이어지고 양 끝점이 있어.',
        'ray' => '반직선 RAY{$pair}: $first에서 시작해 ${_labelEul(second)} 지나 한쪽으로 끝없이 뻗어.',
        _ => '직선 LINE{$pair}: $first, ${_labelEul(second)} 지나 양쪽으로 끝없이 뻗어.',
      },
      options,
      extras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.lineSegment,
        labels: [lineMode, first, second],
      ),
    );
  }

  MathProblem _focusedLineTypeSameFigureMc(int round) {
    const pairs = ['AB', 'CD', 'EF', 'PQ', 'RS', 'XY'];
    final pair = pairs[(round ~/ 4) % pairs.length];
    final reverse = '${pair[1]}${pair[0]}';
    return _mc4(
      '다음 중 같은 도형인 것을 골라. ($pair 사용)',
      2,
      '선분 SEG{$pair}와 SEG{$reverse}는 양 끝점이 같으므로 같은 선분이야. 반직선은 첫 글자인 시작점이 달라지면 다른 도형이야.',
      [
        '반직선 RAY{$pair}와 RAY{$reverse}',
        '선분 SEG{$pair}와 SEG{$reverse}',
        '반직선 RAY{$pair}와 직선 LINE{$pair}',
        '선분 SEG{$pair}와 직선 LINE{$pair}',
      ],
    );
  }

  MathProblem _focusedLineTypePropertyMc(int round) {
    const entries = <List<String>>[
      ['전체 길이를 정할 수 있는 도형은?', '선분', '두 끝점이 있는 선분만 전체 길이를 정할 수 있어.'],
      ['끝점이 없고 양쪽으로 끝없이 뻗는 도형은?', '직선', '직선은 끝점 없이 양쪽으로 끝없이 뻗어.'],
      ['시작점이 하나이고 한쪽으로 끝없이 뻗는 도형은?', '반직선', '반직선은 시작점 하나와 진행 방향 하나를 가져.'],
      ['화살표가 없고 양쪽에 끝점이 있는 도형은?', '선분', '선분은 양쪽 끝점 사이의 유한한 부분이야.'],
      [
        '양쪽 끝에 화살표가 있는 그림이 나타내는 도형은?',
        '직선',
        '양쪽 화살표는 두 방향으로 끝없이 이어지는 직선을 뜻해.',
      ],
      ['이름의 첫 글자가 시작점을 나타내는 도형은?', '반직선', '반직선 RAY{AB}에서는 첫 글자 A가 시작점이야.'],
    ];
    final entry = entries[(round ~/ 4) % entries.length];
    const options = ['선분', '반직선', '직선', '평면'];
    final mode = switch (entry[1]) {
      '선분' => 'segment',
      '반직선' => 'ray',
      _ => 'line',
    };
    return _mc4(
      entry[0],
      options.indexOf(entry[1]) + 1,
      entry[2],
      options,
      extras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.lineSegment,
        labels: [mode],
      ),
    );
  }

  MathProblem _focusedLineTypeRayStart(int round) {
    const pairs = ['AB', 'BA', 'CD', 'DC', 'PQ', 'QP', 'XY', 'YX'];
    final pair = pairs[(round ~/ 4) % pairs.length];
    final answer = pair[0];
    return MathProblem(
      question: '반직선 RAY{$pair}의 시작점은?',
      answer: answer,
      explanation: '반직선의 첫 번째 글자가 시작점이야. RAY{$pair}는 점 $answer에서 시작해.',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.lineSegment,
        labels: ['ray', pair[0], pair[1]],
      ),
    );
  }

  MathProblem _mc4(
    String question,
    int answer,
    String explanation,
    List<String> options, {
    GeometryDiagramExtras? extras,
  }) {
    final opts = [...options];
    if (opts.length < 5) {
      final correct = (answer >= 1 && answer <= opts.length) ? opts[answer - 1] : opts.first;
      for (final extra in _textOptionPad(correct, opts)) {
        if (opts.length >= 5) break;
        opts.add(extra);
      }
    }
    final stem = StringBuffer()
      ..writeln(question)
      ..writeln('(답: 번호 1~5)\n');
    for (var i = 0; i < opts.length; i++) {
      stem.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$answer',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      geometryExtras: extras,
    );
  }

  List<MathProblem> _generateDistance(int count) {
    final rng = Random(_seed('M-GEO-03') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 80) {
      round++;
      final problem = switch (round % 4) {
        0 => _distanceEqualSegments(rng),
        1 => _distanceCollinear(rng),
        2 => _distanceRatio(rng),
        _ => _distanceMidpoint(rng),
      };
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  /// AB = px+q, CD = rx+s, AB=CD → (p−r)x = s−q.
  /// p=r 이면 항등식(또는 모순)이므로 반드시 p≠r.
  MathProblem? _distanceEqualSegments(Random rng) {
    final x = 2 + rng.nextInt(8);
    // 서로 다른 1차 계수 (항등식 배제)
    final p = 2 + rng.nextInt(5); // 2..6
    var r = 1 + rng.nextInt(5); // 1..5
    if (r == p) r = p == 1 ? 2 : p - 1;
    final q = 1 + rng.nextInt(8);
    // s = p*x + q - r*x  → 양변 길이 일치, 양의 상수항 위주
    final s = p * x + q - r * x;
    if (s < -12 || s > 24) return null;

    final len = p * x + q;
    if (len <= 0 || len > 40) return null;
    // 상수만 다른 동일 계수 식은 위에서 이미 배제됨
    if (p == r) return null;

    final expr1 = _linearExpr(p, q);
    final expr2 = _linearExpr(r, s);
    // 식이 문자열로도 동일하면 항등식 취급 (예: 3x+2 와 3x+2)
    if (expr1 == expr2) return null;

    final leftCoef = p - r;
    final rightConst = s - q;
    // 검증: leftCoef * x == rightConst
    if (leftCoef * x != rightConst) return null;

    final question =
        '그림에서 선분 AB의 길이는 $expr1, 선분 CD의 길이는 ${expr2.endsWith('x') ? '${expr2}야' : _iya(expr2)}.\n'
        'AB = CD일 때 x의 값은?';
    // 같은 줄이 두 번 나오지 않게, 바로 앞 줄과 같으면 건너뛴다.
    final lines = <String>['$expr1 = $expr2'];
    void addLine(String line) {
      if (lines.last != line) lines.add(line);
    }

    addLine(_eqLine(p, q, r, s));
    if (q >= 0 && s >= 0) {
      addLine(
        '${_linearExpr(p, 0)} − ${_linearExpr(r, 0)} = '
        '${_signedNum(s)} − ${_signedNum(q)}',
      );
    }
    addLine(_moveTermsLine(p, r, q, s));
    addLine('x = $x');
    return MathProblem(
      question: question,
      answer: '$x',
      explanation: lines.join('\n'),
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.segmentDistance,
        labels: const ['twoSegments'],
        markedAngles: [expr1, expr2],
      ),
    );
  }

  /// 일직선 A-B-C: AB + BC = AC.
  /// BC = px+q, AC = rx+s → AB + (px+q) = rx+s.
  /// p=r 이면 항등식 배제.
  MathProblem? _distanceCollinear(Random rng) {
    final x = 2 + rng.nextInt(7);
    final ab = 2 + rng.nextInt(6);
    final p = 1 + rng.nextInt(4); // 1..4
    var r = 2 + rng.nextInt(5); // 2..6
    if (r == p) r = p + 1 + rng.nextInt(2);
    final q = 1 + rng.nextInt(6);
    // ab + p*x + q = r*x + s  →  s = ab + p*x + q - r*x
    final s = ab + p * x + q - r * x;
    if (s < -10 || s > 22) return null;

    final bcLen = p * x + q;
    final acLen = r * x + s;
    if (bcLen <= 0 || acLen <= 0) return null;
    if (ab + bcLen != acLen) return null;
    if (p == r) return null;

    final bc = _linearExpr(p, q);
    final ac = _linearExpr(r, s);
    if (bc == ac && ab == 0) return null;

    final question =
        '그림처럼 일직선 위에 점 A, B, C가 순서대로 있어.\n'
        'AB = $ab, BC = $bc, AC = $ac\n'
        'AB + BC = AC일 때 x의 값은?';
    // 같은 줄이 연달아 나오지 않게(예: r−p=1이면 'x = 7'이 두 번) 걸러.
    final explLines = <String>['$ab + ($bc) = $ac'];
    void addExplLine(String line) {
      if (explLines.last != line) explLines.add(line);
    }

    addExplLine('$ab + ${_linearExpr(p, q)} = ${_linearExpr(r, s)}');
    addExplLine(
      '${ab + q} + ${p == 1 ? 'x' : '${p}x'} = '
      '${_linearExpr(r, s)}',
    );
    addExplLine('${_linearExpr(r - p, 0)} = ${_signedNum(ab + q - s)}');
    addExplLine('x = $x');
    final expl = explLines.join('\n');
    // 계수 검증
    if ((r - p) * x != (ab + q - s)) return null;

    return MathProblem(
      question: question,
      answer: '$x',
      explanation: expl,
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.segmentDistance,
        labels: const ['collinear'],
        markedAngles: ['$ab', bc, ac],
      ),
    );
  }

  /// AB : BC = m : n → n·AB = m·BC.
  /// 예전 구현은 AB=m x+q, BC=n x+s 로 두면 x 계수가 항상 상쇄되어 항등식.
  /// → 서로 다른 기울기로 유일해를 만들도록 재구성.
  MathProblem? _distanceRatio(Random rng) {
    final x = 2 + rng.nextInt(6);
    // 비는 기약비로만 낸다 (3:3, 4:2 같은 비는 1:1, 2:1로 줄여 써야 하므로).
    var m = 1 + rng.nextInt(4); // 1..4
    var n = 1 + rng.nextInt(4);
    for (var guard = 0; m.gcd(n) != 1 && guard < 20; guard++) {
      m = 1 + rng.nextInt(4);
      n = 1 + rng.nextInt(4);
    }
    if (m.gcd(n) != 1) {
      final g = m.gcd(n);
      m ~/= g;
      n ~/= g;
    }

    // 먼저 전체 길이를 같은 칸으로 나누는 기본 문제를 충분히 연습한다.
    if (rng.nextBool()) {
      final unit = 2 + rng.nextInt(7);
      final am = m * unit;
      final mb = n * unit;
      final ab = am + mb;
      final askAm = rng.nextBool();
      final answer = askAm ? am : mb;
      final asked = askAm ? 'AM' : 'MB';
      return MathProblem(
        question:
            '점 M이 선분 AB 위에 있고 AM : MB = $m : $n, AB = ${_iya(ab)}.\n'
            '$asked의 길이는?',
        answer: '$answer',
        explanation:
            '전체 비는 $m+$n=${m + n}이므로 한 칸의 길이는 '
            '$ab ÷ ${m + n} = ${_iya(unit)}.\n'
            'AM=$m×$unit=$am, MB=$n×$unit=$mb이므로 $asked=${_iya(answer)}.\n'
            '검산: AM+MB=$am+$mb=$ab',
        geometryExtras: GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: ['ratioInternal', '$m', '$n'],
          markedAngles: ['$am', '$mb', '$ab'],
        ),
      );
    }
    // AB = a x + b, BC = c x + d
    final a = 1 + rng.nextInt(4);
    var c = 1 + rng.nextInt(4);
    // n*a ≠ m*c 이어야 x 유일
    var tries = 0;
    while (n * a == m * c && tries < 8) {
      c = 1 + rng.nextInt(5);
      tries++;
    }
    if (n * a == m * c) return null;

    final b = 1 + rng.nextInt(6);
    // n*(a x + b) = m*(c x + d)  →  d = (n*(a x + b) - m*c*x) / m
    final numer = n * (a * x + b) - m * c * x;
    if (numer % m != 0) return null;
    final d = numer ~/ m;
    if (d < -8 || d > 20) return null;

    final abLen = a * x + b;
    final bcLen = c * x + d;
    if (abLen <= 0 || bcLen <= 0) return null;
    if (n * abLen != m * bcLen) return null;

    final ab = _linearExpr(a, b);
    final bc = _linearExpr(c, d);
    if (ab == bc && m == n) return null; // 동일식 1:1 항등

    final question =
        '그림처럼 일직선 위에 점 A, B, C가 순서대로 있어.\n'
        'AB = $ab, BC = $bc, AB : BC = $m : $n\n'
        '위 조건을 만족할 때 x의 값은?';
    final explLines = <String>[
      'AB : BC = $m : $n 이므로 $n · AB = $m · BC',
      '$n($ab) = $m($bc)',
    ];
    void addExplLine(String line) {
      if (explLines.last != line) explLines.add(line);
    }

    addExplLine(
      '${_linearExpr(n * a, n * b)} = ${_linearExpr(m * c, m * d)}',
    );
    addExplLine(
      '${_linearExpr(n * a - m * c, 0)} = ${_signedNum(m * d - n * b)}',
    );
    addExplLine('x = $x');
    final expl = explLines.join('\n');
    if ((n * a - m * c) * x != (m * d - n * b)) return null;

    return MathProblem(
      question: question,
      answer: '$x',
      explanation: expl,
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.segmentDistance,
        labels: ['ratio', '$m', '$n'],
        markedAngles: [ab, bc],
      ),
    );
  }

  MathProblem? _distanceMidpoint(Random rng) {
    final kind = rng.nextInt(3);
    if (kind == 0) {
      final ab = 8 + 2 * rng.nextInt(12);
      final am = ab ~/ 2;
      return MathProblem(
        question: '점 M이 선분 AB의 중점이고 AB = $ab일 때 AM의 길이는?',
        answer: '$am',
        explanation:
            '중점은 선분을 같은 길이로 둘로 나눠.\n'
            'AM = MB = AB ÷ 2 = $ab ÷ 2 = $am',
        geometryExtras: GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: const ['midpoint'],
          markedAngles: ['$am', '$am', '$ab'],
        ),
      );
    }
    if (kind == 1) {
      final am = 3 + rng.nextInt(12);
      final ab = 2 * am;
      return MathProblem(
        question: '점 M이 선분 AB의 중점이고 AM = $am일 때 AB의 길이는?',
        answer: '$ab',
        explanation:
            '중점이므로 AM = MB = ${_iya(am)}.\n'
            'AB = AM + MB = $am + $am = $ab',
        geometryExtras: GeometryDiagramExtras(
          kind: GeometryDiagramKind.segmentDistance,
          labels: const ['midpoint'],
          markedAngles: ['$am', '$am', '$ab'],
        ),
      );
    }

    final x = 2 + rng.nextInt(7);
    final p = 2 + rng.nextInt(3);
    final r = 1 + rng.nextInt(p - 1);
    final q = 1 + rng.nextInt(5);
    final s = (p - r) * x + q;
    final am = _linearExpr(p, q);
    final mb = _linearExpr(r, s);
    return MathProblem(
      question: '점 M이 선분 AB의 중점이고 AM = $am, MB = $mb일 때 x의 값은?',
      answer: '$x',
      explanation:
          'M이 중점이므로 AM = MB야.\n'
          '$am = $mb\n'
          '${_moveTermsLine(p, r, q, s)}'
          '${_moveTermsLine(p, r, q, s) == 'x = $x' ? '' : '\nx = $x'}',
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.segmentDistance,
        labels: const ['midpoint'],
        markedAngles: [am, mb],
      ),
    );
  }

  /// px+q = rx+s 형태의 한 줄 설명
  String _eqLine(int p, int q, int r, int s) =>
      '${_linearExpr(p, q)} = ${_linearExpr(r, s)}';

  /// 마지막 풀이 줄. 계수가 1이면 'x = 6'이 두 번 나오지 않게 한 줄만 둬.
  String _solveTail(int coef, int rhs, int x) {
    final line = '${_linearExpr(coef, 0)} = ${_signedNum(rhs)}';
    return line == 'x = $x' ? line : '$line\nx = $x';
  }

  /// x항을 한쪽으로 모은 줄: (p−r)x = s−q
  String _moveTermsLine(int p, int r, int q, int s) {
    final coef = p - r;
    final rhs = s - q;
    return '${_linearExpr(coef, 0)} = ${_signedNum(rhs)}';
  }

  /// ax+b = cx+d 형태 등각 방정식용 계수.
  /// a=c 이면 항등식(또는 모순) → 반드시 a≠c, 실제 각 크기는 (0,180).
  ({int a, int b, int c, int d, int deg})? _uniqueEqualAngleCoeffs(
    Random rng,
    int x,
  ) {
    final a = 2 + rng.nextInt(4); // 2..5
    var c = 1 + rng.nextInt(4); // 1..4
    if (c == a) c = a == 1 ? 2 : a - 1;
    final b = 5 + rng.nextInt(30);
    final d = a * x + b - c * x;
    final deg = a * x + b;
    if (a == c) return null;
    if (deg <= 5 || deg >= 175) return null;
    if (d < -40 || d > 90) return null;
    // 유일해 검증
    if ((a - c) * x != (d - b)) return null;
    return (a: a, b: b, c: c, d: d, deg: deg);
  }

  /// 두 각의 합 = 180° 형태. 각 계수는 양수이므로 항상 유일해.
  /// 다만 각 크기가 (0,180)이어야 함.
  ({int a, int b, int c, int d, int deg1, int deg2})? _uniqueLinearPairCoeffs(
    Random rng,
    int x,
  ) {
    final a = 1 + rng.nextInt(4);
    final c = 1 + rng.nextInt(4);
    final b = 10 + rng.nextInt(50);
    final d = 180 - a * x - b - c * x;
    final deg1 = a * x + b;
    final deg2 = c * x + d;
    if (deg1 <= 5 || deg1 >= 175) return null;
    if (deg2 <= 5 || deg2 >= 175) return null;
    if (deg1 + deg2 != 180) return null;
    return (a: a, b: b, c: c, d: d, deg1: deg1, deg2: deg2);
  }

  MathProblem? _verticalAnglePair(Random rng) {
    final x = 3 + rng.nextInt(8);
    final coeffs = _uniqueEqualAngleCoeffs(rng, x);
    if (coeffs == null) return null;
    final a = coeffs.a;
    final b = coeffs.b;
    final c = coeffs.c;
    final d = coeffs.d;
    final deg = coeffs.deg;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    if (e1 == e2) return null; // 동일 식 항등 배제

    final question =
        '두 직선 l, m이 점 P에서 만난다.\n'
        '그림에서 맞꼭지각으로 표시된 두 각의 크기가\n'
        '각각 $e1, $e2 일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '맞꼭지각은 크기가 같아.\n'
          '그림의 표시된 두 각: $e1 = $e2\n'
          '${_linearExpr(a, b)} = ${_linearExpr(c, d)}\n'
          '${_solveTail(a - c, d - b, x)}',
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.verticalAngles,
        labels: const ['l', 'm', 'P'],
        markedAngles: [e1, e2],
        markedSides: ['deg=$deg'],
      ),
    );
  }

  MathProblem? _linearPair(Random rng) {
    final x = 3 + rng.nextInt(8);
    final coeffs = _uniqueLinearPairCoeffs(rng, x);
    if (coeffs == null) return null;
    final a = coeffs.a;
    final b = coeffs.b;
    final c = coeffs.c;
    final d = coeffs.d;
    final deg1 = coeffs.deg1;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question =
        '두 직선 l, m이 점 P에서 만난다.\n'
        '한 직선 위에 놓인 인접한 두 각(평각)이\n'
        '그림처럼 표시되어 있고 크기가 각각\n'
        '$e1, $e2 일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '한 직선 위의 인접한 두 각의 합은 180°야.\n'
          '그림의 두 각: $e1 + $e2 = 180°\n'
          '${_linearExpr(a, b)} + ${_linearExpr(c, d)} = 180\n'
          '${a + c}x + ${b + d} = 180\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.linearPairAngles,
        labels: const ['l', 'm', 'P'],
        markedAngles: [e1, e2],
        markedSides: ['deg=$deg1'],
      ),
    );
  }

  List<MathProblem> _generateParallelAngles(
    int count, {
    required bool triangleMode,
  }) {
    final rng = Random(_seed('M-GEO-11') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 100) {
      round++;
      final problem = switch (round % 4) {
        0 => _correspondingAngles(rng, triangleMode),
        1 => _alternateInteriorAngles(rng, triangleMode),
        2 => _consecutiveInteriorAngles(rng, triangleMode),
        _ => _parallelJudgmentMc(rng),
      };
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem _parallelJudgmentMc(Random rng) {
    final variant = rng.nextInt(4);
    final first = 35 + rng.nextInt(111);
    late final String type;
    late final int second;
    late final bool parallel;
    switch (variant) {
      case 0:
        type = 'corresponding';
        second = first;
        parallel = true;
      case 1:
        type = 'alternate';
        second = first;
        parallel = true;
      case 2:
        type = 'consecutive';
        second = 180 - first;
        parallel = true;
      default:
        type = 'corresponding';
        second = first == 145 ? first - 10 : first + 10;
        parallel = false;
    }
    final typeKo = switch (type) {
      'alternate' => '엇각',
      'consecutive' => '동측내각',
      _ => '동위각',
    };
    final condition = type == 'consecutive'
        ? '$first°+$second°=180°'
        : '$first°와 $second°';
    return _mc4(
      '오른쪽 그림의 $typeKo $condition를 이용하여 두 직선 l, m의 관계를 판단하면?',
      parallel ? 1 : 2,
      parallel
          ? type == 'consecutive'
                ? '동측내각의 합이 180°이므로 l ∥ m이야.'
                : '$typeKo의 크기가 같으므로 l ∥ m이야.'
          : '동위각의 크기가 다르므로 l과 m은 평행하지 않아.',
      ['l ∥ m', 'l과 m은 평행이 아니다', 'l ⊥ m', 'l과 m은 일치한다'],
      extras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.anglePositions,
        labels: [type],
        markedAngles: ['$first°', '$second°'],
      ),
    );
  }

  GeometryDiagramExtras _parallelAngleExtras({
    required bool triangleMode,
    required String angleType,
    required int coef1,
    required int const1,
    required int coef2,
    required int const2,
  }) {
    return GeometryDiagramExtras(
      kind: triangleMode
          ? GeometryDiagramKind.parallelTriangleAngles
          : GeometryDiagramKind.parallelAngles,
      labels: [angleType],
      markedAngles: [
        _angleDiagramLabel(coef1, const1),
        _angleDiagramLabel(coef2, const2),
      ],
    );
  }

  String _angleDiagramLabel(int coef, int constant) {
    final core = _linearExpr(coef, constant);
    return '$core°';
  }

  MathProblem? _correspondingAngles(Random rng, bool triangleMode) {
    final x = 4 + rng.nextInt(8);
    final coeffs = _uniqueEqualAngleCoeffs(rng, x);
    if (coeffs == null) return null;
    final a = coeffs.a;
    final b = coeffs.b;
    final c = coeffs.c;
    final d = coeffs.d;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    if (e1 == e2) return null;
    // 짧은 문장 — 왼쪽 패널 줄바꿈 (가로 슬라이드 방지)
    final question = triangleMode
        ? '표시된 동위각이 $e1, $e2일 때 x의 값은?'
        : 'l ∥ m이고 동위각이 $e1, $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '동위각은 크기가 같아.\n'
          '$e1 = $e2\n'
          '${_linearExpr(a, b)} = ${_linearExpr(c, d)}\n'
          '${_solveTail(a - c, d - b, x)}',
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: _parallelAngleExtras(
        triangleMode: triangleMode,
        angleType: 'corresponding',
        coef1: a,
        const1: b,
        coef2: c,
        const2: d,
      ),
    );
  }

  MathProblem? _alternateInteriorAngles(Random rng, bool triangleMode) {
    final x = 4 + rng.nextInt(8);
    final coeffs = _uniqueEqualAngleCoeffs(rng, x);
    if (coeffs == null) return null;
    final a = coeffs.a;
    final b = coeffs.b;
    final c = coeffs.c;
    final d = coeffs.d;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    if (e1 == e2) return null;
    final question = triangleMode
        ? '표시된 엇각이 $e1, $e2일 때 x의 값은?'
        : 'l ∥ m이고 엇각이 $e1, $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '엇각은 크기가 같아.\n'
          '$e1 = $e2\n'
          '${_linearExpr(a, b)} = ${_linearExpr(c, d)}\n'
          '${_solveTail(a - c, d - b, x)}',
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: _parallelAngleExtras(
        triangleMode: triangleMode,
        angleType: 'alternate',
        coef1: a,
        const1: b,
        coef2: c,
        const2: d,
      ),
    );
  }

  MathProblem? _consecutiveInteriorAngles(Random rng, bool triangleMode) {
    final x = 4 + rng.nextInt(8);
    final coeffs = _uniqueLinearPairCoeffs(rng, x);
    if (coeffs == null) return null;
    final a = coeffs.a;
    final b = coeffs.b;
    final c = coeffs.c;
    final d = coeffs.d;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question = triangleMode
        ? '표시된 동측내각이 $e1, $e2일 때 x의 값은?'
        : 'l ∥ m이고 동측내각이 $e1, $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '동측내각의 합 = 180°.\n'
          '$e1 + $e2 = 180°\n'
          '${_linearExpr(a, b)} + ${_linearExpr(c, d)} = 180\n'
          '${_solveTail(a + c, 180 - b - d, x)}',
      symbols: const ['x'],
      answerPrefix: 'x=',
      geometryExtras: _parallelAngleExtras(
        triangleMode: triangleMode,
        angleType: 'consecutive',
        coef1: a,
        const1: b,
        coef2: c,
        const2: d,
      ),
    );
  }

  String _linearExpr(int coef, int constant) {
    final xPart = switch (coef) {
      1 => 'x',
      -1 => '−x',
      _ => coef < 0 ? '−${coef.abs()}x' : '${coef}x',
    };
    if (constant == 0) return xPart;
    if (constant > 0) return '$xPart + $constant';
    return '$xPart − ${constant.abs()}';
  }

  String _angleExpr(int coef, int constant) {
    final core = _linearExpr(coef, constant);
    return '($core)°';
  }

  List<MathProblem> _generateAngleTypes(int count) {
    final rng = Random(_seed('M-GEO-04') + _random.nextInt(9999));
    const names = ['ABC', 'PQR', 'XYZ', 'DEF'];
    const degrees = [35, 90, 127, 180, 45, 110];
    final out = <MathProblem>[];
    for (var round = 0; round < count; round++) {
      final name = names[round % names.length];
      final a = name[0];
      final v = name[1];
      final b = name[2];
      switch (round % 4) {
        case 0:
          out.add(
            _mc4(
              '그림에서 각을 기호로 바르게 나타낸 것은?',
              1,
              '각은 세 글자로 쓰고 가운데 글자가 꼭짓점이야. ${_labelGwa('∠$name')} ${_labelEun('∠$b$v$a')} 같은 각이야.',
              ['∠$name', '∠$v$a$b', '∠$a$b$v', '∠$a$b'],
              extras: GeometryDiagramExtras(
                kind: GeometryDiagramKind.basicAngle,
                labels: ['acute', '55', a, v, b],
                markedAngles: ['∠$name'],
              ),
            ),
          );
        case 1:
          out.add(
            _mc4(
              '그림의 ${_labelEul('∠$name')} 이루는 두 변은?',
              2,
              '∠$name의 두 변은 꼭짓점 $v에서 시작하는 반직선 RAY{$v$a}, RAY{$v$b}야.',
              [
                '선분 ${_labelGwa('$a$b')} 선분 $a$v',
                '반직선 RAY{$v$a}와 반직선 RAY{$v$b}',
                '직선 $v$a와 직선 $a$b',
                '반직선 RAY{$a$v}와 반직선 RAY{$b$v}',
              ],
              extras: GeometryDiagramExtras(
                kind: GeometryDiagramKind.basicAngle,
                labels: ['acute', '55', a, v, b],
                markedAngles: ['∠$name'],
              ),
            ),
          );
        case 2:
          final degree = degrees[round % degrees.length];
          final kind = degree < 90
              ? '예각'
              : degree == 90
              ? '직각'
              : degree < 180
              ? '둔각'
              : '평각';
          final mode = degree < 90
              ? 'acute'
              : degree == 90
              ? 'right'
              : degree < 180
              ? 'obtuse'
              : 'straight';
          final answer = const {'예각': 1, '직각': 2, '둔각': 3, '평각': 4}[kind]!;
          out.add(
            _mc4(
              '그림의 $degree°인 각은 어떤 각이야?',
              answer,
              '$degree°는 90°와 180°를 기준으로 분류하면 ${_iya(kind)}.',
              ['예각', '직각', '둔각', '평각'],
              extras: GeometryDiagramExtras(
                kind: GeometryDiagramKind.basicAngle,
                labels: [mode, '$degree', a, v, b],
                markedAngles: ['$degree°'],
              ),
            ),
          );
        default:
          final straight = (round ~/ 4).isEven;
          final degree = straight ? 180 : 90;
          final mode = straight ? 'straight' : 'right';
          out.add(
            MathProblem(
              question: straight
                  ? '두 반직선이 서로 반대 방향으로 놓여 일직선을 이뤄. 각의 크기는? (단위: 도, 숫자만)'
                  : '그림에서 작은 네모로 표시한 직각의 크기는? (단위: 도, 숫자만)',
              answer: '$degree',
              explanation: straight ? '평각의 크기는 180°야.' : '직각의 크기는 90°야.',
              geometryExtras: GeometryDiagramExtras(
                kind: GeometryDiagramKind.basicAngle,
                labels: [mode, '$degree', a, v, b],
                markedAngles: ['$degree°'],
              ),
            ),
          );
      }
    }
    out.shuffle(rng);
    return out;
  }

  List<MathProblem> _generateAnglePositions(int count) {
    final rng = Random(_seed('M-GEO-05') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 80) {
      round++;
      final problem = switch (round % 4) {
        0 => _anglePositionNameMc(rng),
        1 => _verticalNumeric(rng),
        2 => _adjacentNumeric(rng),
        _ => (round ~/ 4).isEven ? _verticalAnglePair(rng) : _linearPair(rng),
      };
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem _verticalNumeric(Random rng) {
    final a = 20 + rng.nextInt(70);
    return MathProblem(
      question: '한 각이 $a°일 때 그 맞꼭지각의 크기는? (숫자만)',
      answer: '$a',
      explanation: '맞꼭지각은 크기가 같으므로 $a°야.',
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.verticalAngles,
        labels: ['l', 'm', 'P'],
      ),
    );
  }

  MathProblem _adjacentNumeric(Random rng) {
    final a = 50 + rng.nextInt(80);
    final b = 180 - a;
    return MathProblem(
      question: '한 직선을 이루는 인접한 두 각 중 한 각이 $a°일 때 다른 각의 크기는? (숫자만)',
      answer: '$b',
      explanation: '한 직선을 이루는 인접한 두 각의 합은 180°이므로 180 − $a = ${_iya(b)}.',
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.linearPairAngles,
        labels: ['l', 'm', 'P'],
      ),
    );
  }

  MathProblem _anglePositionNameMc(Random rng) {
    final items = <MathProblem>[
      _mc4(
        '두 직선이 만날 때 서로 마주 보는 각을 무엇이라 해?',
        1,
        '마주 보는 두 각을 맞꼭지각이라고 하고 크기는 항상 같아.',
        ['맞꼭지각', '동위각', '엇각', '동측내각'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.verticalAngles,
        ),
      ),
      _mc4(
        '두 직선을 횡단선이 가로지를 때 그림처럼 두 교점의 같은 자리에 있는 각은?',
        2,
        '평행 여부와 관계없이 두 교점에서 같은 방향·같은 자리의 각을 동위각이라고 해.',
        ['맞꼭지각', '동위각', '엇각', '평각'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.anglePositions,
          labels: ['corresponding'],
        ),
      ),
      _mc4(
        '두 직선 사이에서 횡단선의 양쪽에 그림처럼 엇갈려 있는 각은?',
        3,
        '두 직선 사이에서 횡단선을 기준으로 엇갈린 위치의 각을 엇각이라고 해.',
        ['맞꼭지각', '동위각', '엇각', '직각'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.anglePositions,
          labels: ['alternate'],
        ),
      ),
      _mc4(
        '한 직선을 이루는 인접한 두 각의 합은?',
        4,
        '한 직선을 이루는 인접한 두 각의 합은 평각 180°야.',
        ['90°', '같음', '360°', '180°'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.linearPairAngles,
        ),
      ),
    ];
    return items[rng.nextInt(items.length)];
  }

  /// 수선 길이와, 그보다 긴 두 선분, 그 합을 보기로 두고 거리만 고르게 한다.
  MathProblem _distanceAmongLengths({
    required String question,
    required int shortest,
    required int slantA,
    required int slantB,
    required int summed,
    required String explanation,
    required GeometryDiagramExtras extras,
    required int answerSlot,
  }) {
    final options = List<String>.filled(4, '');
    options[answerSlot] = '${shortest}cm';
    final wrongs = ['${slantA}cm', '${slantB}cm', '${summed}cm'];
    var wrongIndex = 0;
    for (var i = 0; i < options.length; i++) {
      if (i == answerSlot) continue;
      options[i] = wrongs[wrongIndex];
      wrongIndex++;
    }
    return _mc4(question, answerSlot + 1, explanation, options, extras: extras);
  }

  List<MathProblem> _generatePerpendicularDistance(int count) {
    final rng = Random(_seed('M-GEO-06') + _random.nextInt(9999));
    return _cycleFrom(_perpendicularPool(rng), count, rng);
  }

  List<MathProblem> _perpendicularPool(Random rng) {
    final nums = <MathProblem>[];
    for (final h in [4, 5, 6, 7, 8, 9, 10, 12]) {
      final slantA = h + 3;
      final slantB = h + 6;
      final summed = h + slantA;
      nums.add(
        _distanceAmongLengths(
          question:
              '점 P에서 직선 l 위의 점 H, A, B를 이었어. PH ⊥ l, PH = ${h}cm, PA = ${slantA}cm, PB = ${slantB}cm일 때 점 P와 직선 l 사이의 거리는?',
          shortest: h,
          slantA: slantA,
          slantB: slantB,
          summed: summed,
          explanation:
              '점과 직선 사이의 거리는 수선 PH의 길이 ${h}cm야. PA = ${slantA}cm, PB = ${slantB}cm인 선분은 수직이 아니라 거리가 아니고, 길이를 더한 ${summed}cm도 거리가 아니야.',
          extras: GeometryDiagramExtras(
            kind: GeometryDiagramKind.perpendicularFoot,
            labels: const ['foot', 'P', 'H', 'l'],
            markedSides: ['${h}cm', '${slantA}cm', '${slantB}cm'],
          ),
          answerSlot: h % 4,
        ),
      );
      nums.add(
        _distanceAmongLengths(
          question:
              'l ∥ m 이고, l 위의 점 P에서 m 위의 점 H, A, B를 이었어. PH ⊥ m, PH = ${h}cm, PA = ${slantA}cm, PB = ${slantB}cm일 때 두 직선 사이의 거리는?',
          shortest: h,
          slantA: slantA,
          slantB: slantB,
          summed: summed,
          explanation:
              '평행한 두 직선 사이의 거리는 공통수선 PH의 길이 ${h}cm야. PA = ${slantA}cm, PB = ${slantB}cm인 선분은 두 직선을 잇지만 최단 거리가 아니고, 길이를 더한 ${summed}cm도 거리가 아니야.',
          extras: GeometryDiagramExtras(
            kind: GeometryDiagramKind.perpendicularFoot,
            labels: const ['parallelDistance', 'P', 'H', 'l', 'm'],
            markedSides: ['${h}cm', '${slantA}cm', '${slantB}cm'],
          ),
          answerSlot: (h + 1) % 4,
        ),
      );
    }
    final mcs = <MathProblem>[
      _mc4('교각이 90°인 두 직선 l, m의 관계는?', 1, '교각이 90°이므로 l ⊥ m 야.', [
        '수직',
        '평행',
        '일치',
        '꼬인 위치',
      ]),
      MathProblem(
        question: '점 P에서 직선 l에 내린 수선이 l과 H에서 만날 때 수선의 발은?',
        answer: 'H',
        explanation: '수선과 직선이 만나는 점 H가 수선의 발이야.',
        geometryExtras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.perpendicularFoot,
          labels: ['foot', 'P', 'H', 'l'],
        ),
      ),
      _mc4(
        '점 P에서 직선 l 위의 A, B, H에 선분을 그었고 PH ⊥ l 일 때 가장 짧은 것은?',
        3,
        '직선까지의 최단거리는 수선이야.',
        ['PA', 'PB', 'PH', 'AB'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.perpendicularFoot,
          labels: ['shortest', 'P', 'H', 'l'],
        ),
      ),
      _mc4('수선의 발을 바르게 설명한 것은?', 2, '수선의 발은 점에서 직선에 내린 수선이 그 직선과 만나는 점이야.', [
        '두 직선이 그냥 만나는 모든 교점',
        '수선이 직선과 90°로 만나는 점',
        '선분의 중점',
        '두 평면의 교선',
      ]),
    ];
    return [...mcs, ...nums]..shuffle(rng);
  }

  List<MathProblem> _generatePlaneLinePosition(int count) {
    final rng = Random(_seed('M-GEO-07') + _random.nextInt(9999));
    return _cycleFrom(_planeLinePool(), count, rng);
  }

  List<MathProblem> _planeLinePool() {
    const pointDiagram = GeometryDiagramExtras(
      kind: GeometryDiagramKind.lineThroughPoint,
      labels: ['pointOnLine', 'A', 'B', 'l'],
    );
    const intersectDiagram = GeometryDiagramExtras(
      kind: GeometryDiagramKind.planeLinesIntersect,
      labels: ['α', 'l', 'm', 'P'],
    );
    return [
      _mc4(
        '그림에서 점 A와 직선 l의 관계를 바르게 말한 것은?',
        1,
        '점 A가 직선 위에 있으므로 직선 l이 점 A를 지난다고 표현해.',
        ['직선 l이 점 A를 지난다', '점 A와 직선 l은 평행하다', '꼬인 위치이다', '점 A는 수선의 발이다'],
        extras: pointDiagram,
      ),
      const MathProblem(
        question: '그림에서 직선 l 위에 있는 점의 이름을 써.',
        answer: 'A',
        explanation: '점 A는 직선 l 위에 있고 점 B는 직선 l 위에 있지 않아.',
        geometryExtras: pointDiagram,
      ),
      _mc4(
        '그림처럼 서로 다른 두 직선이 한 점 P에서 만날 때 P를 무엇이라 해?',
        1,
        '두 직선이 만나는 공통점 P를 교점이라고 해.',
        ['교점', '교선', '중점', '수선의 발'],
        extras: intersectDiagram,
      ),
      const MathProblem(
        question: '그림에서 두 직선 l, m의 교점 이름을 써.',
        answer: 'P',
        explanation: '두 직선 l과 m이 만나는 점에 P라고 표시되어 있으므로 교점은 P야.',
        geometryExtras: intersectDiagram,
      ),
      _withGeometry(
        _mc4(
          '한 평면에서 서로 다른 두 직선이 만나지 않을 때 관계는?',
          1,
          '같은 평면에서 만나지 않는 서로 다른 두 직선은 평행이야.',
          ['평행', '꼬인 위치', '일치', '수직'],
        ),
        GeometryDiagramKind.parallelAngles,
        labels: const ['coplanarParallel'],
      ),
      _mc4(
        '두 직선이 서로 다른 두 점 A, B를 모두 지날 때 두 직선의 관계는?',
        1,
        '서로 다른 두 점을 지나는 직선은 하나뿐이므로 두 직선은 일치해.',
        ['일치', '평행', '꼬인 위치', '한 점에서만 만남'],
      ),
      _mc4(
        '평면 위의 서로 다른 두 직선의 위치 관계만 바르게 묶은 것은?',
        3,
        '평면 위의 서로 다른 두 직선은 한 점에서 만나거나 평행해. 꼬인 위치는 없어.',
        ['만남 / 꼬인 위치', '평행 / 꼬인 위치', '한 점에서 만남 / 평행', '일치 / 꼬인 위치'],
      ),
      _mc4(
        '평면에서 만나지 않는 서로 다른 두 직선을 꼬인 위치라고 해도 돼?',
        2,
        '꼬인 위치는 같은 평면에 놓이지 않는 공간의 두 직선에서만 나타나.',
        ['예', '아니오', '수직일 때만', '일치할 때만'],
      ),
    ];
  }

  List<MathProblem> _generateSkewLines(int count) {
    final rng = Random(_seed('M-GEO-08') + _random.nextInt(9999));
    return _cycleFrom(_skewPool(), count, rng);
  }

  List<MathProblem> _skewPool() {
    return [
      _withGeometry(
        _mc4(
          '사면체 ABCD에서 모서리 AB와 CD의 위치 관계는?',
          3,
          '두 모서리는 공통 꼭짓점이 없고 평행하지 않으며 한 평면에 함께 놓이지 않으므로 꼬인 위치야.',
          ['평행', '한 점에서 만남', '꼬인 위치', '일치'],
        ),
        GeometryDiagramKind.tetrahedron,
        labels: const ['AB', 'CD'],
      ),
      _withGeometry(
        _mc4(
          '그림의 직육면체에서 모서리 AB와 AD의 관계는?',
          2,
          '두 모서리는 꼭짓점 A를 공유하므로 A에서 만나.',
          ['평행', '한 점에서 만남', '꼬인 위치', '일치'],
        ),
        GeometryDiagramKind.rectangularPrism,
        labels: const ['pair:AB,AD'],
      ),
      _withGeometry(
        _mc4(
          '그림의 직육면체에서 모서리 AB와 CD의 관계는?',
          1,
          'AB와 CD는 같은 면 위에서 만나지 않고 방향이 같으므로 평행이야.',
          ['평행', '한 점에서 만남', '꼬인 위치', '일치'],
        ),
        GeometryDiagramKind.rectangularPrism,
        labels: const ['pair:AB,CD'],
      ),
      _withGeometry(
        _mc4(
          '그림의 직육면체에서 모서리 AB와 CG의 관계는?',
          3,
          'AB와 CG는 공통점이 없고 평행하지 않으며 한 평면에 함께 놓이지 않으므로 꼬인 위치야.',
          ['평행', '한 점에서 만남', '꼬인 위치', '일치'],
        ),
        GeometryDiagramKind.rectangularPrism,
        labels: const ['pair:AB,CG'],
      ),
      _withGeometry(
        const MathProblem(
          question: '직육면체에서 한 모서리 AB와 꼬인 위치인 모서리는 모두 몇 개야? (숫자만)',
          answer: '4',
          explanation:
              'AB와 만나는 4개와 평행한 3개를 제외하면 FG, EH, CG, DH의 4개가 AB와 꼬인 위치야.',
        ),
        GeometryDiagramKind.rectangularPrism,
        labels: const ['pair:AB,CG'],
      ),
      _mc4(
        '입체 그림에서 두 모서리가 화면상 교차해 보이지만 공통 꼭짓점이 없을 때 가장 알맞은 판단은?',
        2,
        '입체의 평면 그림에서는 선이 겹쳐 보일 수 있으므로 공통점·평행·같은 평면 여부를 추가로 확인해야 해.',
        ['반드시 만난다', '그림만으로 만난다고 단정할 수 없다', '반드시 평행하다', '반드시 일치한다'],
      ),
      _mc4(
        '꼬인 위치의 뜻으로 알맞은 것은?',
        4,
        '꼬인 위치는 만나지 않고, 평행하지 않고, 한 평면에 함께 놓이지 않는 두 직선의 관계야.',
        [
          '만나지 않고 평행한 두 직선',
          '한 점에서 만나는 두 직선',
          '완전히 겹치는 두 직선',
          '만나지도 평행하지도 않고 한 평면에 함께 놓이지 않는 두 직선',
        ],
      ),
    ];
  }

  List<MathProblem> _generateLinePlane(int count) {
    final rng = Random(_seed('M-GEO-09') + _random.nextInt(9999));
    return _cycleFrom(_linePlanePool(), count, rng);
  }

  List<MathProblem> _linePlanePool() {
    const included = GeometryDiagramExtras(
      kind: GeometryDiagramKind.linePlaneIntersection,
      labels: ['included'],
    );
    const intersect = GeometryDiagramExtras(
      kind: GeometryDiagramKind.linePlaneIntersection,
      labels: ['intersect'],
    );
    const parallel = GeometryDiagramExtras(
      kind: GeometryDiagramKind.linePlaneIntersection,
      labels: ['parallel'],
    );
    const perpendicular = GeometryDiagramExtras(
      kind: GeometryDiagramKind.linePlaneIntersection,
      labels: ['perpendicular'],
    );
    return [
      _mc4(
        '그림의 직육면체에서 모서리 AB와 면 ABCD의 관계는?',
        1,
        '모서리 AB 전체가 면 ABCD 위에 있으므로 포함돼.',
        ['포함', '한 점에서 만남', '평행', '수직'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['face:ABCD', 'pair:AB'],
        ),
      ),
      _mc4(
        '그림처럼 직선 l 전체가 평면 α 위에 놓일 때 관계는?',
        1,
        '직선 위의 모든 점이 평면 위에 있으므로 포함이야.',
        ['포함', '한 점에서 만남', '평행', '꼬인 위치'],
        extras: included,
      ),
      _mc4(
        '모서리 AE가 면 EFGH와 E에서만 만날 때 관계는?',
        2,
        '공통점이 E 하나이므로 한 점에서 만나.',
        ['포함', '한 점에서 만남', '평행', '일치'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['AE', 'EFGH'],
        ),
      ),
      _mc4(
        '그림에서 직선 l과 평면 α의 교점은 어느 점이야?',
        3,
        '직선 l과 평면 α가 만나는 공통점은 P야. A, B, C, D는 평면을 나타낸 평행사변형의 꼭짓점이고, Q와 R은 직선 위의 다른 점이야.',
        ['A', 'Q', 'P', 'R'],
        extras: intersect,
      ),
      _mc4(
        '직선 l과 평면 α가 공통점을 전혀 갖지 않을 때 관계는?',
        3,
        '공통점이 없으므로 직선 l과 평면 α는 평행해.',
        ['포함', '한 점에서 만남', '평행', '수직'],
        extras: parallel,
      ),
      _mc4(
        '오른쪽 그림의 직선 l과 평면 α의 관계는?',
        2,
        '직선 l은 평면 α와 만나지 않고 나란히 놓여 있으므로 평행이야.',
        ['포함', '평행', '수직', '일치'],
        extras: parallel,
      ),
      _mc4(
        '직선 l이 평면 α와 H에서 수직으로 만날 때 H는 뭐야?',
        2,
        '수직인 직선과 평면이 만나는 점 H는 수선의 발이야.',
        ['교선', '수선의 발', '중점', '동위각'],
        extras: perpendicular,
      ),
      _mc4(
        '직선 l이 평면 α에 수직임을 바르게 설명한 것은?',
        4,
        '교점 H를 지나며 평면 α 위에 있는 모든 직선과 l이 수직이어야 해.',
        [
          'l이 α 위에 포함된다',
          'l과 α의 공통점이 없다',
          'l이 α 위 한 직선과만 수직이다',
          'l이 교점 H를 지나는 α 위 모든 직선과 수직이다',
        ],
        extras: perpendicular,
      ),
    ];
  }

  List<MathProblem> _generateTwoPlanes(int count) {
    final rng = Random(_seed('M-GEO-10') + _random.nextInt(9999));
    return _cycleFrom(_twoPlanesPool(), count, rng);
  }

  List<MathProblem> _twoPlanesPool() {
    const intersect = GeometryDiagramExtras(
      kind: GeometryDiagramKind.planeIntersection,
      labels: ['intersect'],
    );
    const parallel = GeometryDiagramExtras(
      kind: GeometryDiagramKind.planeIntersection,
      labels: ['parallel'],
    );
    const perpendicular = GeometryDiagramExtras(
      kind: GeometryDiagramKind.planeIntersection,
      labels: ['perpendicular'],
    );
    return [
      _mc4(
        '그림의 직육면체에서 면 ABCD와 면 ABFE의 교선은?',
        1,
        '두 면에 공통으로 포함된 모서리 AB가 교선이야.',
        ['AB', 'CD', 'AE', 'BF'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['face:ABCD', 'face:ABFE', 'pair:AB'],
        ),
      ),
      _mc4(
        '두 평면 α, β가 그림처럼 한 직선 l에서 만날 때 l을 무엇이라 해?',
        2,
        '두 평면이 만나 생기는 공통 직선을 교선이라고 해.',
        ['교점', '교선', '수선의 발', '중점'],
        extras: intersect,
      ),
      _mc4(
        '직육면체의 서로 마주 보는 윗면과 아랫면의 관계는?',
        1,
        '두 면은 공통점이 없고 일정한 간격을 유지하므로 평행해.',
        ['평행', '수직', '일치', '꼬인 위치'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['face:ABCD', 'face:EFGH'],
        ),
      ),
      _mc4('오른쪽 그림의 두 평면 α, β의 관계는?', 1, '두 평면은 공통점이 없이 떨어져 있으므로 평행해.', [
        '평행',
        '수직',
        '일치',
        '한 점에서 만남',
      ], extras: parallel),
      _mc4(
        '직육면체에서 바닥면 ABCD와 앞면 ABFE의 관계는?',
        2,
        '두 면은 모서리 AB를 따라 직각으로 만나므로 수직이야.',
        ['평행', '수직', '일치', '꼬인 위치'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['face:ABCD', 'face:ABFE', 'pair:AB'],
        ),
      ),
      _mc4(
        '오른쪽 그림처럼 교선을 따라 90°로 만나는 두 평면의 관계는?',
        2,
        '두 평면이 이루는 각이 90°이므로 서로 수직이야.',
        ['평행', '수직', '일치', '포함'],
        extras: perpendicular,
      ),
      _mc4(
        '두 평면의 모든 점이 완전히 같을 때 관계는?',
        3,
        '두 평면 전체가 겹치므로 일치해.',
        ['평행', '수직', '일치', '한 점에서 만남'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
          labels: ['coincident'],
        ),
      ),
      _mc4(
        '평행한 두 평면 사이의 거리를 재는 방향은?',
        1,
        '두 평면에 공통으로 수직인 가장 짧은 선분의 길이를 사용해.',
        ['수직 방향', '아무 비스듬한 방향', '교선 방향', '평행한 방향'],
        extras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.planeIntersection,
          labels: ['distance'],
        ),
      ),
    ];
  }

  List<MathProblem> _generateBasicConstruction(int count) {
    final rng = Random(_seed('M-GEO-12') + _random.nextInt(9999));
    return _cycleFrom(_constructionPool(), count, rng);
  }

  List<MathProblem> _constructionPool() {
    const tools = GeometryDiagramExtras(
      kind: GeometryDiagramKind.basicConstruction,
      labels: ['tools'],
    );
    const segment = GeometryDiagramExtras(
      kind: GeometryDiagramKind.basicConstruction,
      labels: ['segmentCopy'],
    );
    const angle = GeometryDiagramExtras(
      kind: GeometryDiagramKind.basicConstruction,
      labels: ['angleCopy'],
    );
    const parallel = GeometryDiagramExtras(
      kind: GeometryDiagramKind.basicConstruction,
      labels: ['parallelCopy'],
    );
    return [
      _mc4('작도에서 사용하는 도구로 알맞은 것은?', 2, '작도는 눈금 없는 자와 컴퍼스를 사용해.', [
        '각도기와 눈금자',
        '눈금 없는 자와 컴퍼스',
        '삼각자와 계산기',
        '컴퍼스만',
      ], extras: tools),
      _mc4('작도에서 눈금 없는 자의 역할은?', 2, '눈금 없는 자는 길이를 재지 않고 두 점을 잇거나 직선을 그어.', [
        '길이를 숫자로 잰다',
        '두 점을 잇거나 직선을 긋는다',
        '각의 크기를 잰다',
        '원을 그린다',
      ], extras: tools),
      _mc4(
        '선분 AB와 같은 길이의 PQ를 만들 때 컴퍼스 폭은 무엇과 같게 해?',
        1,
        '컴퍼스의 두 끝을 A와 B에 맞춰 AB의 길이를 그대로 옮길어.',
        ['AB', 'AP', 'BQ', '각 A의 크기'],
        extras: segment,
      ),
      _mc4(
        '컴퍼스를 AB만큼 벌린 다음 단계로 알맞은 것은?',
        3,
        '폭을 유지한 채 P를 중심으로 원호를 그어 새 반직선과 만나는 Q를 만들어.',
        ['폭을 임의로 바꾼다', '각도기로 각을 잰다', 'P를 중심으로 원호를 그린다', '눈금자로 AB를 읽는다'],
        extras: segment,
      ),
      _mc4(
        '같은 크기의 각을 작도할 때 반드시 함께 옮겨야 하는 것은?',
        4,
        '같은 반지름의 원호와 원호 위 두 교점 사이 거리를 모두 옮겨야 해.',
        ['꼭짓점 이름만', '각도기의 눈금', '한 변의 길이만', '원호 반지름과 두 교점 사이 거리'],
        extras: angle,
      ),
      _mc4(
        '오른쪽 그림에서 두 각의 크기가 같아지는 이유는?',
        2,
        '같은 반지름과 같은 현을 사용했으므로 두 각의 크기가 같아.',
        ['꼭짓점 이름이 같아서', '같은 반지름과 같은 현을 옮겨서', '눈금자로 재어서', '두 변이 평행해서'],
        extras: angle,
      ),
      _mc4(
        '점 P를 지나고 직선 l과 평행한 직선을 작도할 때 이용하는 성질은?',
        3,
        '같은 동위각 또는 엇각을 만들면 평행 판정에 의해 두 직선이 평행해.',
        ['맞꼭지각만 같다', '선분 길이가 같다', '동위각 또는 엇각이 같다', '모든 각의 합이 360°'],
        extras: parallel,
      ),
      _mc4(
        '평행선 작도에서 먼저 그어야 할 보조선으로 알맞은 것은?',
        1,
        '주어진 직선 l과 점 P를 연결해 각을 옮길 기준이 되는 횡단선을 먼저 그어.',
        ['직선 l과 점 P를 지나는 횡단선', 'l과 수직인 선만', '원의 지름', '선분의 수직이등분선'],
        extras: parallel,
      ),
    ];
  }

  List<MathProblem> _generateBisectorConstruction(int count) {
    final rng = Random(_seed('M-GEO-13') + _random.nextInt(9999));
    const perpendicular = GeometryDiagramExtras(
      kind: GeometryDiagramKind.bisectorConstruction,
      labels: ['perpendicularBisector'],
    );
    const angle = GeometryDiagramExtras(
      kind: GeometryDiagramKind.bisectorConstruction,
      labels: ['angleBisector'],
    );
    final pool = <MathProblem>[
      _mc4('선분 AB의 수직이등분선이 반드시 지나는 점은?', 1, '수직이등분선은 선분 AB의 중점 M을 지나.', [
        'AB의 중점',
        '점 A만',
        '점 B만',
        '아무 점이나',
      ], extras: perpendicular),
      _mc4('수직이등분선과 원래 선분 AB가 이루는 각은?', 3, '수직이등분선은 AB와 수직이므로 90°를 이뤄.', [
        '45°',
        '60°',
        '90°',
        '180°',
      ], extras: perpendicular),
      _mc4(
        '수직이등분선을 작도할 때 첫 두 원호의 중심은?',
        1,
        '선분의 양 끝점 A와 B를 중심으로 같은 반지름의 원호를 그려.',
        ['A와 B', '중점 M만', '교점 P만', '아무 두 점'],
        extras: perpendicular,
      ),
      _mc4(
        '두 원호가 두 점 P, Q에서 만나기 위한 반지름 조건은?',
        4,
        '두 반지름은 서로 같고 AB 길이의 절반보다 커야 두 교점이 생길어.',
        [
          '서로 달라야 한다',
          'AB의 절반보다 작아야 한다',
          '항상 AB와 같아야 한다',
          '서로 같고 AB의 절반보다 커야 한다',
        ],
        extras: perpendicular,
      ),
      _mc4(
        '각의 이등분선 작도에서 첫 원호의 중심은?',
        1,
        '먼저 각의 꼭짓점 B를 중심으로 원호를 그어 두 변 위의 A, C를 만들어.',
        ['각의 꼭짓점 B', '점 A만', '점 C만', '수선의 발'],
        extras: angle,
      ),
      _mc4(
        '점 A, C를 중심으로 같은 반지름의 원호를 그어 P를 만든 다음 할 일은?',
        2,
        '꼭짓점 B와 원호의 교점 P를 이으면 각의 이등분선이 돼.',
        ['A와 C만 다시 잇는다', 'B와 P를 잇는다', '각도기로 각을 잰다', 'AC의 중점을 찾는다'],
        extras: angle,
      ),
      MathProblem(
        question: '∠ABC = 74°이고 BP가 이등분선일 때 ∠ABP는? (숫자만)',
        answer: '37',
        explanation: '각의 이등분선은 원래 각을 같은 크기의 두 각으로 나누므로 74÷2=37°야.',
        geometryExtras: angle,
      ),
      MathProblem(
        question: '∠ABC = 96°이고 BP가 이등분선일 때 ∠PBC는? (숫자만)',
        answer: '48',
        explanation: '96÷2=48이므로 ∠PBC=48°야.',
        geometryExtras: angle,
      ),
    ];
    for (final value in [28, 40, 52, 66, 80]) {
      pool.add(
        MathProblem(
          question: '∠ABC = $value°이고 BP가 이등분선일 때 ∠ABP는? (숫자만)',
          answer: '${value ~/ 2}',
          explanation: '$value÷2=${value ~/ 2}이므로 ∠ABP=${value ~/ 2}°야.',
          geometryExtras: angle,
        ),
      );
    }
    return _cycleFrom(pool, count, rng);
  }

  List<MathProblem> _generateTriangleConstruction(int count) {
    final rng = Random(_seed('M-GEO-14') + _random.nextInt(9999));
    final pool = <MathProblem>[
      _diagramMc(
        question: '삼각형 ABC에서 ∠A의 대변은?',
        answer: 3,
        explanation: '∠A와 맞닿지 않은 맞은편 변은 BC야.',
        options: const ['AB', 'AC', 'BC', '점 A'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['opposite'],
      ),
      _diagramMc(
        question: '삼각형 ABC에서 변 BC의 대각은?',
        answer: 1,
        explanation: '변 BC의 맞은편 꼭짓점은 A이므로 대각은 ∠A야.',
        options: const ['∠A', '∠B', '∠C', '∠B+∠C'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['opposite'],
      ),
      _diagramMc(
        question: '세 변이 4cm, 5cm, 8cm일 때 삼각형을 만들 수 있는가?',
        answer: 1,
        explanation: '가장 긴 변의 길이는 8cm이고 4+5=9cm보다 작으므로 두 원호가 만나 삼각형을 만들 수 있어.',
        options: const ['만들 수 있다', '만들 수 없다', '직각삼각형만 된다', '두 개만 만들 수 있다'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['sss'],
        markedSides: const ['4', '5', '8'],
      ),
      _diagramMc(
        question: '세 변이 3cm, 4cm, 8cm일 때 삼각형을 만들 수 있는가?',
        answer: 2,
        explanation: '가장 긴 변의 길이는 8cm이고 3+4=7cm보다 크므로 두 원호가 만나지 않아.',
        options: const ['만들 수 있다', '만들 수 없다', '정삼각형이 된다', '항상 두 개가 된다'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['sssImpossible'],
        markedSides: const ['3', '4', '8'],
      ),
      _diagramMc(
        question: '길이가 각각 5cm, 7cm인 두 변과 60°로 삼각형 하나를 정하려면 60°는 어떤 각이어야 하는가?',
        answer: 1,
        explanation: '두 변과 그 사이의 끼인각이 주어져야 삼각형 하나가 정해져.',
        options: const ['두 변의 끼인각', '아무 예각', '한 변의 대각', '외각'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['sas'],
        markedSides: const ['5', '7'],
        markedAngles: const ['60°'],
      ),
      _diagramMc(
        question: '다음 중 SAS 작도 순서로 알맞은 것은?',
        answer: 2,
        explanation: '끼인각을 그리고 두 반직선 위에 주어진 두 변의 길이를 각각 옮길어.',
        options: const [
          '세 각을 먼저 그린다',
          '끼인각을 그리고 두 변 길이를 옮긴다',
          '두 원만 그린다',
          '한 변의 수직이등분선만 그린다',
        ],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['sas'],
      ),
      _diagramMc(
        question: '한 변과 그 양 끝각이 주어졌을 때 세 번째 꼭짓점은 어떻게 정하는가?',
        answer: 3,
        explanation: '주어진 변의 양 끝에서 각을 옮겨 그린 두 반직선의 교점이 세 번째 꼭짓점이야.',
        options: const ['변의 중점', '수직이등분선 위 아무 점', '두 반직선의 교점', '원의 중심'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['asa'],
      ),
      _diagramMc(
        question: '다음 중 삼각형 하나를 정할 수 없는 조건은?',
        answer: 4,
        explanation: '세 각만 알면 크기가 다른 삼각형을 여러 개 만들 수 있어.',
        options: const ['세 변', '두 변과 끼인각', '한 변과 양 끝각', '세 각'],
        kind: GeometryDiagramKind.triangleConstruction,
        labels: const ['asa'],
      ),
    ];
    return _cycleFrom(pool, count, rng);
  }

  List<MathProblem> _cycleFrom(List<MathProblem> pool, int count, Random rng) {
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count) {
      out.add(shuffled[i % shuffled.length]);
      i++;
    }
    return out;
  }

  /// 합동 도형 — labels[0]=SSS|SAS|ASA|RHS|RHA|AA|SSA|AAA
  /// markedSides: [AB,BC,CA,DE,EF,FD]  markedAngles: [∠A,∠B,∠C,∠D,∠E,∠F]
  GeometryDiagramExtras _congruenceExtras({
    required String pattern,
    List<String> sides = const [],
    List<String> angles = const [],
    GeometryDiagramKind kind = GeometryDiagramKind.triangleCongruence,
    int? highlightOption,
  }) {
    return GeometryDiagramExtras(
      kind: kind,
      labels: [pattern],
      markedSides: sides,
      markedAngles: angles,
      highlightOption: highlightOption,
    );
  }

  MathProblem _congruenceMc(
    String question,
    int answer,
    String explanation,
    List<String> options, {
    String pattern = 'SAS',
    List<String> sides = const [],
    List<String> angles = const [],
  }) {
    final opts = _ensureFiveOptions(options, answer);
    final stem = StringBuffer()..writeln(question);
    for (var i = 0; i < opts.length; i++) {
      stem.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$answer',
      explanation: explanation.trim().replaceAll('**', ''),
      geometryExtras: _congruenceExtras(
        pattern: pattern,
        sides: sides,
        angles: angles,
      ),
    );
  }

  MathProblem _congruenceDiagramMc({
    required String question,
    required int answer,
    required String explanation,
    required List<String> options,
    required String pattern,
    List<String> sides = const [],
    List<String> angles = const [],
    GeometryDiagramKind kind = GeometryDiagramKind.triangleCongruence,
  }) {
    final opts = _ensureFiveOptions(options, answer);
    final stem = StringBuffer()..writeln('그림과 같이 두 삼각형이 주어졌을 때,\n$question');
    for (var i = 0; i < opts.length; i++) {
      stem.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$answer',
      explanation: explanation.trim(),
      geometryExtras: _congruenceExtras(
        pattern: pattern,
        sides: sides,
        angles: angles,
        kind: kind,
      ),
    );
  }

  MathProblem _diagramMc({
    required String question,
    required int answer,
    required String explanation,
    required List<String> options,
    required GeometryDiagramKind kind,
    int? centerAngle,
    int? inscribedAngle,
    String? congruencePattern,
    List<String> congruenceSides = const [],
    List<String> congruenceAngles = const [],
    List<String> labels = const [],
    List<String> markedSides = const [],
    List<String> markedAngles = const [],
    bool showHeightLine = false,
  }) {
    // 사각형·원·입체 도형의 일부 문항은 기존 보기 생성기가 정답을
    // 첫 번째 자리에 두고 있었어. 문제를 여러 번 풀어도 정답이 늘 1번에
    // 나타나지 않도록 이 도형 유형에서는 보기와 정답 번호를 함께 섞어.
    // 삼각형 계열은 이미 _diagramMcShuffled를 사용하는 문항이 있으므로
    // 여기서 전체 유형을 무조건 섞으면 이중 섞기가 될 수 있어 대상 유형만
    // 제한해 둬.
    final shouldShuffle = switch (kind) {
      GeometryDiagramKind.middleQuadrilateral ||
      GeometryDiagramKind.middleCircleProperty ||
      GeometryDiagramKind.middleSolid ||
      GeometryDiagramKind.elementaryCircle => true,
      _ => false,
    };
    final padded = _ensureFiveOptions(options, answer);
    final indexedOptions = shouldShuffle
        ? (<({String text, int original})>[
            for (var i = 0; i < padded.length; i++)
              (text: padded[i], original: i + 1),
          ]..shuffle(_random))
        : null;
    final orderedOptions = indexedOptions == null
        ? padded
        : [for (final item in indexedOptions) item.text];
    final effectiveAnswer = indexedOptions == null
        ? answer
        : indexedOptions.indexWhere((item) => item.original == answer) + 1;
    final stem = StringBuffer()..writeln(question);
    for (var i = 0; i < orderedOptions.length; i++) {
      stem.writeln('${i + 1}. ${orderedOptions[i]}');
    }
    final isCongruence =
        kind == GeometryDiagramKind.triangleCongruence ||
        kind == GeometryDiagramKind.rightTriangleCongruence;
    final defaultLabels = switch (kind) {
      GeometryDiagramKind.middleQuadrilateral ||
      GeometryDiagramKind.middleCircleProperty ||
      GeometryDiagramKind.middleSolid ||
      GeometryDiagramKind.incenter ||
      GeometryDiagramKind.circumcenterProof => labels,
      _ => labels.isNotEmpty ? labels : const ['A', 'B', 'C', 'P'],
    };
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$effectiveAnswer',
      explanation: explanation.trim(),
      geometryExtras: isCongruence && congruencePattern != null
          ? _congruenceExtras(
              pattern: congruencePattern,
              sides: congruenceSides,
              angles: congruenceAngles,
              kind: kind,
              highlightOption: effectiveAnswer,
            )
          : GeometryDiagramExtras(
              kind: kind,
              labels: defaultLabels,
              markedSides: markedSides,
              markedAngles: markedAngles,
              centerAngle: centerAngle,
              inscribedAngle: inscribedAngle,
              highlightOption: effectiveAnswer,
              showHeightLine: showHeightLine,
            ),
    );
  }

  MathProblem _diagramMcShuffled({
    required String question,
    required int answer,
    required String explanation,
    required List<String> options,
    required GeometryDiagramKind kind,
    int? centerAngle,
    int? inscribedAngle,
    String? congruencePattern,
    List<String> congruenceSides = const [],
    List<String> congruenceAngles = const [],
    List<String> labels = const [],
    List<String> markedSides = const [],
    List<String> markedAngles = const [],
    bool showHeightLine = false,
  }) {
    final padded = _ensureFiveOptions(options, answer);
    final indexed = <({String text, int original})>[
      for (var i = 0; i < padded.length; i++)
        (text: padded[i], original: i + 1),
    ]..shuffle(_random);
    final shuffledAnswer =
        indexed.indexWhere((item) => item.original == answer) + 1;
    return _diagramMc(
      question: question,
      answer: shuffledAnswer,
      explanation: explanation,
      options: [for (final item in indexed) item.text],
      kind: kind,
      centerAngle: centerAngle,
      inscribedAngle: inscribedAngle,
      congruencePattern: congruencePattern,
      congruenceSides: congruenceSides,
      congruenceAngles: congruenceAngles,
      labels: labels,
      markedSides: markedSides,
      markedAngles: markedAngles,
      showHeightLine: showHeightLine,
    );
  }

  List<MathProblem> _cyclePool(
    int count,
    String seedId,
    List<MathProblem> pool,
  ) {
    final rng = Random(_seed(seedId) + _random.nextInt(9999));
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    return [for (var i = 0; i < count; i++) shuffled[i % shuffled.length]];
  }

  List<MathProblem> _generatePythagorean(int count, bool reverse) {
    final triples = [
      (3, 4, 5),
      (5, 12, 13),
      (6, 8, 10),
      (8, 15, 17),
      (7, 24, 25),
    ];
    final rng = Random(
      _seed(reverse ? 'M-GEO-16' : 'M-GEO-15') + _random.nextInt(9999),
    );
    return [
      for (var i = 0; i < count; i++)
        () {
          final t = triples[rng.nextInt(triples.length)];
          final (a, b, c) = t;
          if (reverse) {
            return _diagramMc(
              question: '세 변의 길이가 $a, $b, $c인 삼각형은 직각삼각형인가?',
              answer: 1,
              options: const ['예', '아니오', '판단 불가', '이등변삼각형'],
              explanation:
                  '$a²+$b²=${a * a + b * b}, $c²=${c * c}. 같으므로 직각삼각형이야.',
              kind: GeometryDiagramKind.rightTriangleCongruence,
            );
          }
          return _diagramMc(
            question: '직각삼각형의 두 직각변이 $a, $b일 때 빗변은?',
            answer: 3,
            options: ['$a', '$b', '$c', '${a + b}'],
            explanation: '빗변²=$a²+$b²=${c * c}이므로 빗변은 $c.',
            kind: GeometryDiagramKind.rightTriangleCongruence,
          );
        }(),
    ];
  }

  List<MathProblem> _generateTrig(int count, bool mixed) {
    return _cyclePool(count, mixed ? 'M-GEO-18' : 'M-GEO-17', [
      _diagramMc(
        question: '직각삼각형에서 sin A는 무엇의 비인가?',
        answer: 2,
        options: const ['인접변/빗변', '대변/빗변', '대변/인접변', '빗변/대변'],
        explanation: 'sin A = 대변 / 빗변.',
        kind: GeometryDiagramKind.rightTriangleCongruence,
      ),
      _diagramMc(
        question: '직각삼각형에서 cos A는 무엇의 비인가?',
        answer: 1,
        options: const ['인접변/빗변', '대변/빗변', '대변/인접변', '빗변/인접변'],
        explanation: 'cos A = 인접변 / 빗변.',
        kind: GeometryDiagramKind.rightTriangleCongruence,
      ),
      _diagramMc(
        question: mixed ? 'tan A=3/4이고 인접변이 8이면 대변은?' : 'tan A는 무엇의 비인가?',
        answer: mixed ? 3 : 3,
        options: mixed
            ? const ['4', '5', '6', '8']
            : const ['인접변/빗변', '대변/빗변', '대변/인접변', '빗변/대변'],
        explanation: mixed
            ? 'tan A=대변/인접변=3/4. 대변/8=3/4이므로 대변=6.'
            : 'tan A = 대변 / 인접변.',
        kind: GeometryDiagramKind.rightTriangleCongruence,
      ),
    ]);
  }

  List<MathProblem> _congruencePool() {
    return [
      _congruenceMc(
        'ΔABC에서 AB = 6cm, AC = 8cm, ∠A = 50°이야.\n'
            '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        2,
        '''
【정답: 2번 — SAS 합동】
SAS 합동조건: 두 변의 길이와 그 **끼인각**이 각각 같아야 해.
ΔABC에서 ∠A는 AB와 AC 사이에 끼인각이야.

2번 ΔDEF: DE=6, DF=8, ∠D=50°
→ DE↔AB, DF↔AC, ∠D(AB·AC에 대응하는 끼인각)↔∠A
→ SAS로 합동 ✓

1번: ∠E=50°이지만 ∠E는 DE·EF 사이의 각으로, AB·AC의 끼인각이 아니야.
3번: 변의 길이는 같지만 ∠G=50°가 GH·GI의 끼인각이 아니야.
4번: ∠J=50°이지만 JK·JL의 끼인각이 아니므로 SAS가 성립하지 않아.
''',
        [
          'ΔDEF: DE=6, EF=8, ∠E=50°',
          'ΔDEF: DE=6, DF=8, ∠D=50°',
          'ΔGHI: GH=6, GI=8, ∠H=50°',
          'ΔJKL: JK=6, JL=8, ∠K=50°',
        ],
        pattern: 'SAS',
        sides: const ['6', '', '8'],
        angles: const ['50°', '', ''],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 5cm, BC = 7cm, ∠B = 40°이야.\n'
            '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        1,
        '''
【정답: 1번 — SAS 합동】
∠B는 AB와 BC 사이에 끼인각이야.
SAS: AB·BC 두 변 + 끼인각 ∠B가 같으면 합동.

1번 ΔDEF: DE=5, EF=7, ∠E=40°
→ DE↔AB, EF↔BC, ∠E(끼인각)↔∠B ✓

2번: ∠F=40°는 EF·FD 사이의 각(끼인각)이지만, FD↔AC 대응이 맞지 않아
    주어진 AB·BC·∠B 조건과 SAS로 연결되지 않아.
3번: GH=5, HI=7, ∠G=40° — ∠G는 GH·GI 사이의 각으로,
    주어진 AB·BC의 끼인각 ∠B(40°)와 위치가 달라.
    두 변과 끼인각이 아닌 각(SSA)만 같으면 삼각형이 **2가지**가 되어 합동이 아니야.
4번: 변 길이만 같고 각이 달라.
''',
        [
          'ΔDEF: DE=5, EF=7, ∠E=40°',
          'ΔDEF: DE=5, EF=7, ∠F=40°',
          'ΔGHI: GH=5, HI=7, ∠G=40°',
          'ΔJKL: JK=5, KL=7, ∠L=40°',
        ],
        pattern: 'SAS',
        sides: const ['5', '7', ''],
        angles: const ['', '40°', ''],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 7cm, AC = 10cm, ∠B = 30°이야.\n'
            '다음 중 ΔABC와 **반드시 합동이라고 할 수 없는** 이유를 가장 잘 설명한 것은?',
        3,
        '''
【정답: 3번 — SSA(끼인각 아님)】
주어진 두 변 AB, AC는 꼭짓점 A에서 만나.
그런데 ∠B는 B에서 AB·BC 사이의 각으로, **AB와 AC 사이의 끼인각이 아니야.**

두 변(7, 10)과 끼이지 않은 한 각(∠B)만 같다고 해서
합동이라고 단정할 수 없어.
같은 조건을 만족하는 삼각형이 **2가지** 그려질 수 있어(SSA),
ΔABC와 크기·모양이 다른 삼각형도 존재할 수 있어.

3번이 이 이유를 정확히 설명해.
1·2번: SAS처럼 잘못 적용한 설명이야.
4번: SSS는 세 변이 모두 같을 때만 성립해.
''',
        [
          'AB=7, AC=10, ∠B=30°이면 SAS로 합동이다',
          '∠B=30°이면 두 삼각형의 모양이 같다',
          'AB·AC 두 변과 ∠B(끼인각 아님)만 같으면 삼각형이 2가지라 합동이 아니다',
          '세 변의 길이가 같으면 SSS로 합동이다',
        ],
        pattern: 'SSA',
        sides: const ['7', '', '10'],
        angles: const ['', '30°', ''],
      ),
      _congruenceMc(
        'ΔPQR에서 PQ = 8cm, QR = 6cm, ∠Q = 55°이야.\n'
            '다음 중 ΔPQR와 합동인 삼각형은?',
        4,
        '''
【정답: 4번 — SAS 합동】
∠Q는 PQ와 QR 사이에 끼인각이야.

4번 ΔSTU: ST=8, TU=6, ∠T=55°
→ ST↔PQ, TU↔QR, ∠T(끼인각)↔∠Q → SAS ✓

1번: ∠R=55° — QR·PR 사이의 각으로 PQ·QR의 끼인각 ∠Q와 달라.
2번: RS=8, ST=6이지만 ∠S=55°는 RS·ST의 끼인각이 아니야(RS↔PQ 대응 불일치).
3번: ∠U=55°는 TU·US 사이 각으로, 주어진 두 변 PQ·QR의 끼인각 조건과 맞지 않아.
''',
        [
          'ΔRST: RS=6, ST=8, ∠R=55°',
          'ΔRST: RS=8, ST=6, ∠S=55°',
          'ΔSTU: ST=8, TU=6, ∠U=55°',
          'ΔSTU: ST=8, TU=6, ∠T=55°',
        ],
        pattern: 'SAS',
        sides: const ['8', '6', ''],
        angles: const ['', '55°', ''],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 5cm, BC = 6cm, CA = 7cm야.\n'
            '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        2,
        '''
【정답: 2번 — SSS 합동】
SSS 합동조건: **세 변의 길이**가 각각 같으면 두 삼각형은 합동이야.

2번 ΔDEF: DE=5, EF=6, FD=7 → AB↔DE, BC↔EF, CA↔FD ✓

1번: 두 변만 같고 CA=8로 세 번째 변이 달라.
3번: ∠만 추가 — SAS가 아닌 SSS 문제이야.
4번: JL=8로 CA=7과 세 번째 변이 달라 SSS가 성립하지 않아.
''',
        [
          'ΔDEF: DE=5, EF=6, ∠D=60°',
          'ΔDEF: DE=5, EF=6, FD=7',
          'ΔGHI: GH=5, HI=6, ∠G=60°',
          'ΔJKL: JK=5, KL=6, JL=8',
        ],
        pattern: 'SSS',
        sides: const ['5', '6', '7'],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 9cm, AC = 6cm, ∠A = 45°이야.\n'
            '다음 중 합동조건을 **올바르게** 적용한 것은?',
        1,
        '''
【정답: 1번 — SAS (끼인각 확인)】
∠A는 AB와 AC 사이의 **끼인각**이야.
AB·AC 두 변 + 끼인각 ∠A가 같으면 SAS로 합동이야.

1번: DE=9, DF=6, ∠D=45° → DE↔AB, DF↔AC, ∠D(끼인각)↔∠A → SAS ✓

2번: ∠E=45°는 DE·EF 사이의 각으로, AB·AC의 끼인각 ∠A와 달라.
3번: ∠B=45°는 AB·BC 사이의 각이며, AB·AC의 끼인각 ∠A가 아닙니다(SSA 오류).
4번: SSS는 세 변 DE, EF, FD가 모두 대응해야 하는데 EF=6만으로는 부족해.
''',
        [
          'DE=9, DF=6, ∠D=45°이면 ΔABC와 SAS로 합동',
          'DE=9, EF=6, ∠E=45°이면 ΔABC와 SAS로 합동',
          'DE=9, DF=6, ∠B=45°이면 ΔABC와 SAS로 합동',
          'DE=9, EF=6, FD=6이면 ΔABC와 SSS로 합동',
        ],
        pattern: 'SAS',
        sides: const ['9', '', '6'],
        angles: const ['45°', '', ''],
      ),
      _congruenceMc(
        'ΔABC에서 ∠A = 60°, ∠B = 50°, AB = 7cm야.\n'
            '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        3,
        '''
【정답: 3번 — ASA 합동】
ASA 합동조건: **한 변**과 그 양 끝의 **두 각**이 각각 같으면 합동.

ΔABC: AB=7, ∠A=60°, ∠B=50° (AB 양 끝 각)

3번 ΔGHI: GH=7, ∠G=60°, ∠H=50°
→ AB↔GH, ∠A↔∠G, ∠B↔∠H → ASA ✓

1·2번: SAS처럼 보이지만 ∠C=70° 등 대응 각이 맞지 않아.
4번: ∠K=40°로 ∠B=50°와 달라.
''',
        [
          'ΔDEF: DE=7, ∠D=60°, EF=7',
          'ΔDEF: DE=7, ∠E=50°, ∠F=60°',
          'ΔGHI: GH=7, ∠G=60°, ∠H=50°',
          'ΔJKL: JK=7, ∠J=60°, ∠K=40°',
        ],
        pattern: 'ASA',
        sides: const ['7', '', ''],
        angles: const ['60°', '50°', ''],
      ),
      _congruenceMc(
        '다음 중 두 삼각형이 **반드시 합동이라고 할 수 없는** 경우는?',
        2,
        '''
【정답: 2번 — SSA(끼인각 아님)】
AB=DE, AC=DF, ∠B=∠D 조건에서:
- 두 변 AB, AC는 A에서 만나고, ∠B는 B에서 AB·BC 사이의 각이야.
- ∠B는 **AB와 AC 사이의 끼인각이 아니야.**

두 변과 끼이지 않은 한 각만 같을 때(SSA),
같은 조건을 만족하는 삼각형이 **2가지** 그려질 수 있어
반드시 합동이라고 할 수 없어.

1번: SSS — 세 변이 모두 같으면 합동 ✓
3번: ASA — 한 변과 양 끝 각이 같으면 합동 ✓
4번: SAS — ∠B는 AB·BC 사이의 **끼인각**이므로 합동 ✓
''',
        [
          'AB=DE, BC=EF, CA=FD (세 변 equal)',
          'AB=DE, AC=DF, ∠B=∠D (두 변 + ∠B는 AB·AC의 끼인각 아님)',
          'AB=DE, ∠A=∠D, ∠B=∠E (한 변 AB·DE + 양 끝 각)',
          'AB=DE, BC=EF, ∠B=∠E (∠B는 AB·BC 사이의 끼인각)',
        ],
        pattern: 'SSA',
        sides: const ['7', '', '10'],
        angles: const ['', '30°', ''],
      ),
      _congruenceMc(
        '다음 중 SAS 합동조건을 **잘못** 적용한 것은?',
        2,
        '''
【정답: 2번】
SAS: 두 변 + **그 끼인각**이 같아야 해.

2번: PQ=4, QR=5, ∠P=50°에서 ∠P는 PQ·PR 사이의 각이야.
    QR=5와 ∠P=50°는 PQ·QR 사이의 끼인각 ∠Q와 무관해.
    PQ·QR의 끼인각은 ∠Q이므로, ∠P=50°로 SAS를 적용할 수 없어.

1번: AB=3, AC=4, ∠A=60° — ∠A는 AB·AC의 끼인각 → SAS ✓
3번: DE=6, EF=8, ∠E=70° — ∠E는 DE·EF의 끼인각 → SAS ✓
4번: GH=5, HI=7, ∠H=45° — ∠H는 GH·HI의 끼인각 → SAS ✓
''',
        [
          'AB=3, AC=4, ∠A=60° → ΔABC와 ΔDEF 합동',
          'PQ=4, QR=5, ∠P=50° → ΔPQR와 ΔSTU 합동',
          'DE=6, EF=8, ∠E=70° → ΔDEF와 ΔGHI 합동',
          'GH=5, HI=7, ∠H=45° → ΔGHI와 ΔJKL 합동',
        ],
        pattern: 'SAS',
        sides: const ['4', '5', ''],
        angles: const ['50°', '', ''],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 8cm, AC = 8cm, ∠A = 70° (이등변삼각형)이야.\n'
            '다음 중 ΔABC와 합동인 삼각형은?',
        1,
        '''
【정답: 1번 — SAS 합동】
AB=AC=8, ∠A=70°(끼인각) → SAS로 합동.

1번 ΔDEF: DE=8, DF=8, ∠D=70°
→ AB↔DE, AC↔DF, ∠A(끼인각)↔∠D ✓

2번: ∠E=70°는 DE·EF 사이의 각 — AB·AC의 끼인각 ∠A와 달라.
3번: GH=8, HI=8이지만 ∠F=70°는 EF·FD 사이의 각으로 대응이 맞지 않아.
4번: ∠L=70°는 KL·LJ 사이의 각으로, JK·KL(AB·AC)의 **끼인각이 아니야**.
''',
        [
          'ΔDEF: DE=8, DF=8, ∠D=70°',
          'ΔDEF: DE=8, EF=8, ∠E=70°',
          'ΔGHI: GH=8, HI=8, ∠F=70°',
          'ΔJKL: JK=8, KL=8, ∠L=70°',
        ],
        pattern: 'SAS',
        sides: const ['8', '', '8'],
        angles: const ['70°', '', ''],
      ),
    ];
  }

  String _gonName(int n, {bool regular = false}) {
    const ones = ['', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구'];
    final body = switch (n) {
      3 => '삼',
      4 => '사',
      5 => '오',
      6 => '육',
      7 => '칠',
      8 => '팔',
      9 => '구',
      10 => '십',
      20 => '이십',
      >= 11 && <= 19 => '십${ones[n - 10]}',
      _ => '$n',
    };
    return regular ? '정$body각형' : '$body각형';
  }

  List<String> _fourTexts(String correct, List<String> wrongs) {
    final pool = <String>[];
    for (final wrong in wrongs) {
      if (wrong != correct && !pool.contains(wrong)) pool.add(wrong);
    }
    while (pool.length < 3) {
      pool.add('다른 값 ${pool.length + 1}');
    }
    return _textOptions(correct, pool);
  }

  /// M-GEO-73 정다각형의 한 내각·한 외각
  MathProblem _regularPolygonAngleProblem() {
    final t = _takeType(3);
    switch (t) {
      case 0:
        const ns = [5, 6, 8, 9, 10, 12];
        final n = ns[_random.nextInt(ns.length)];
        final interior = 180 * (n - 2) ~/ n;
        final exterior = 360 ~/ n;
        final sum = 180 * (n - 2);
        final neighbor = n == 12 ? 10 : n + 1;
        final neighborInterior = neighbor == 7
            ? 900
            : 180 * (neighbor - 2) ~/ neighbor;
        return _diagramMc(
          question: '변이 $n개인 정다각형의 한 내각의 크기는?',
          answer: 1,
          options: _fourTexts('$interior°', [
            '$exterior°',
            '$neighborInterior°',
            '$sum°',
          ]),
          explanation:
              '한 내각은 180°×($n−2)÷$n = $interior°야. $exterior°는 한 외각이야.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['polygon', '6'],
        );
      case 1:
        const ns = [5, 6, 8, 9, 10, 12, 15, 18, 20];
        final n = ns[_random.nextInt(ns.length)];
        final exterior = 360 ~/ n;
        final wrongNs = <int>[];
        for (final other in ns) {
          if (other != n) wrongNs.add(other);
        }
        wrongNs.shuffle(_random);
        return _diagramMc(
          question: '한 외각이 $exterior°인 정다각형은?',
          answer: 1,
          options: _fourTexts(_gonName(n, regular: true), [
            for (final other in wrongNs.take(3)) _gonName(other, regular: true),
          ]),
          explanation: '한 외각의 합은 360°야. 360÷$exterior = $n이니까 ${_gonName(n, regular: true)}이야.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['polygon', '6'],
        );
      default:
        final n = 5 + _random.nextInt(8);
        final sum = 180 * (n - 2);
        return _diagramMc(
          question: '내각의 합이 $sum°인 다각형은?',
          answer: 1,
          options: _fourTexts(_gonName(n), [
            _gonName(n - 1),
            _gonName(n + 1),
            _gonName(n + 2),
          ]),
          explanation: '내각의 합 180°×(n−2) = $sum°이면 n−2 = ${n - 2}, n = ${_iya(n)}.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['polygon', '6'],
        );
    }
  }

  /// M-GEO-74 닮은 도형의 넓이의 비·부피의 비. 그림자 문항은 40에 둔다.
  MathProblem _similarityRatioProblem() {
    final t = _takeType(7);
    final row = _poolRow();
    switch (t) {
      case 0:
        return _simItem(
          question: '닮음비가 2:3인 두 구의 겉넓이의 비는?',
          correct: '4:9',
          wrongs: const ['2:3', '8:27', '3:2'],
          explanation:
              '겉넓이도 넓이라서 닮음비를 제곱해. 2:3의 제곱은 4:9야. '
              '2:3은 길이의 비이고, 8:27은 부피의 비야. 3:2는 비를 뒤집은 거야.',
          kind: GeometryDiagramKind.middleSolid,
          labels: const ['sphere'],
        );
      case 1:
        return _similarityRatioFromAreaItem(row);
      case 2:
        return _similarityLargeAreaItem(row);
      case 3:
        return _similarityLengthFromAreaItem(row);
      case 4:
        return _similarityCylinderVolumeItem(row);
      case 5:
        return _similaritySurfaceFromVolumeItem(row);
      default:
        return _similarityConeWaterItem(row);
    }
  }

  MathProblem _similarityRatioFromAreaItem(int row) {
    const rows = <(int, int, String, String, String)>[
      (4, 9, '2:3', '8:27', '3:2'),
      (9, 16, '3:4', '27:64', '4:3'),
      (1, 4, '1:2', '1:8', '2:1'),
      (16, 25, '4:5', '64:125', '5:4'),
      (4, 25, '2:5', '8:125', '5:2'),
      (9, 25, '3:5', '27:125', '5:3'),
      (1, 9, '1:3', '1:27', '3:1'),
      (25, 36, '5:6', '125:216', '6:5'),
    ];
    final item = rows[row % rows.length];
    return _simItem(
      question: '넓이의 비가 ${item.$1}:${item.$2}일 때 닮음비는?',
      correct: item.$3,
      wrongs: ['${item.$1}:${item.$2}', item.$4, item.$5],
      explanation:
          '넓이의 비는 닮음비의 제곱이야. ${_eun('${item.$1}:${item.$2}')} ${item.$3}의 제곱이니까 '
          '닮음비는 ${_iya(item.$3)}. ${_eul('${item.$1}:${item.$2}')} 그대로 두면 넓이의 비고, '
          '${_eun(item.$4)} 부피의 비야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityLargeAreaItem(int row) {
    const rows = <(int, int, int)>[
      (2, 3, 20),
      (2, 3, 12),
      (1, 3, 5),
      (3, 4, 18),
      (2, 5, 8),
      (3, 5, 27),
      (1, 2, 7),
      (4, 5, 32),
    ];
    final item = rows[row % rows.length];
    final a = item.$1;
    final b = item.$2;
    final s = item.$3;
    final large = s * b * b ~/ (a * a);
    final lengthMistake = s * b ~/ a;
    final cubeDenom = a * a * a;
    final cubeNum = s * b * b * b;
    final cubed = cubeNum % cubeDenom == 0 ? cubeNum ~/ cubeDenom : null;
    return _simItem(
      question:
          '닮음비가 $a:$b인 두 삼각형에서 작은 삼각형의 넓이가 $s일 때 큰 삼각형의 넓이는?',
      correct: '$large',
      wrongs: [
        '$lengthMistake',
        '${s * b}',
        '$s',
        if (cubed != null) '$cubed',
        '${s * a}',
        '${large + a}',
      ],
      explanation:
          '넓이비는 닮음비의 제곱이야. $s×$b²÷$a² = ${_iya(large)}. '
          '×$b÷$a만 하면 ${_iga(lengthMistake)} 나오는데, 이 값은 길이의 비를 넓이에 그대로 쓴 값이야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _similarityLengthFromAreaItem(int row) {
    const rows = <(int, int, int, int, List<String>)>[
      (4, 9, 6, 9, ['6', '4', '24']),
      (9, 16, 12, 16, ['12', '9', '48']),
      (1, 4, 5, 10, ['5', '20', '4']),
      (16, 25, 8, 10, ['8', '5', '40']),
      (4, 25, 10, 25, ['10', '4', '50']),
      (9, 25, 6, 10, ['6', '15', '9']),
    ];
    final item = rows[row % rows.length];
    final p = item.$1;
    final q = item.$2;
    final small = item.$3;
    final large = item.$4;
    return _simItem(
      question:
          '넓이의 비가 $p:$q이고 작은 변의 길이가 $small일 때 큰 변의 길이는?',
      correct: '$large',
      wrongs: item.$5,
      explanation:
          '넓이의 비 $p:$q에서 닮음비는 제곱근인 ${_iya(_colonRatio(_sqrtInt(p), _sqrtInt(q)))}. '
          '큰 변은 $small × ${_sqrtInt(q)} ÷ ${_sqrtInt(p)} = ${_iya(large)}. '
          '넓이의 비를 길이에 그대로 쓰면 나누어떨어지지 않거나 다른 값이 나와.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  int _sqrtInt(int n) {
    final root = sqrt(n).round();
    return root * root == n ? root : 0;
  }

  MathProblem _similarityCylinderVolumeItem(int row) {
    const ks = [2, 3];
    final k = ks[row % ks.length];
    final v = 2 + ((row ~/ ks.length) % 6);
    final large = v * k * k * k;
    return _simItem(
      question:
          '닮은 두 원기둥의 닮음비가 1:$k이고 작은 원기둥의 부피가 ${v}π일 때 큰 원기둥의 부피는?',
      correct: '${large}π',
      wrongs: ['${v * k}π', '${v * k * k}π', '${v * (k + 1)}π'],
      explanation:
          '부피의 비는 닮음비의 세제곱이야. ${v}π × $k³ = ${large}π야. '
          '${v * k}π는 길이의 비를, ${v * k * k}π는 넓이의 비를 부피에 쓴 값이야.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['cylinder'],
    );
  }

  MathProblem _similaritySurfaceFromVolumeItem(int row) {
    const rows = <(int, int, String, String, String)>[
      (8, 27, '4:9', '2:3', '9:4'),
      (1, 8, '1:4', '1:2', '4:1'),
      (27, 64, '9:16', '3:4', '16:9'),
      (1, 27, '1:9', '1:3', '9:1'),
      (64, 125, '16:25', '4:5', '25:16'),
      (27, 125, '9:25', '3:5', '25:9'),
    ];
    final item = rows[row % rows.length];
    return _simItem(
      question: '부피의 비가 ${item.$1}:${item.$2}인 닮은 두 입체의 겉넓이의 비는?',
      correct: item.$3,
      wrongs: ['${item.$1}:${item.$2}', item.$4, item.$5],
      explanation:
          '부피의 비 ${item.$1}:${item.$2}에서 닮음비는 ${_iya(item.$4)}. '
          '겉넓이는 넓이니까 그 비를 제곱하면 ${_iya(item.$3)}. '
          '부피의 비를 그대로 쓰거나, 길이의 비에서 멈추면 겉넓이가 아니야.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['sphere'],
    );
  }

  MathProblem _similarityConeWaterItem(int row) {
    const rows = <(int, int, int, int)>[
      (12, 6, 64, 8),
      (12, 4, 54, 2),
      (12, 8, 54, 16),
      (12, 6, 40, 5),
      (12, 9, 128, 54),
      (16, 4, 64, 1),
    ];
    final item = rows[row % rows.length];
    final full = item.$1;
    final water = item.$2;
    final volume = item.$3;
    final answer = item.$4;
    final linear = volume * water ~/ full;
    final squared = volume * water * water ~/ (full * full);
    return _simItem(
      question:
          '높이 $full인 원뿔 그릇에 물을 높이 $water까지 채웠어. '
          '그릇의 부피가 ${volume}π일 때 물의 부피는?',
      correct: '${answer}π',
      wrongs: ['${linear}π', '${squared}π', '${volume}π'],
      explanation:
          '물도 원뿔이라 닮음비는 ${_iya('$water:$full')}. 부피는 그 세제곱배라서 '
          '${volume}π × ($water÷$full)³ = ${answer}π야. '
          '${linear}π는 높이의 비를 한 번만 곱한 값이고, '
          '${squared}π는 제곱만 한 값이야.',
      kind: GeometryDiagramKind.middleSolid,
      labels: const ['cone'],
    );
  }

  /// M-GEO-75 평행선과 선분의 비, 중점연결정리.
  MathProblem _parallelSegmentRatioProblem() {
    final t = _takeType(10);
    final row = _poolRow();
    switch (t) {
      case 0:
        return _simItem(
          question: '△ABC에서 DE ∥ BC일 때 옳지 않은 것은?',
          correct: 'AD : DB = DE : BC',
          wrongs: const [
            'AD : AB = AE : AC',
            'AD : AB = DE : BC',
            'AD : DB = AE : EC',
          ],
          explanation:
              'DE : BC는 부분과 부분의 비 AD : DB가 아니라, 부분과 전체의 비 AD : AB와 같아. '
              'AD : DB = AE : EC는 성립해. DE : BC를 AD : DB와 같다고 보면 가장 흔한 착각이야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      case 1:
        return _parallelEcItem(row);
      case 2:
        return _parallelDeItem(row);
      case 3:
        return _parallelThreeLinesItem(row);
      case 4:
        return _parallelTrapezoidItem(row);
      case 5:
        return _midpointLengthItem(row);
      case 6:
        return _midpointTrianglePerimeterItem(row);
      case 7:
        return _midpointQuadPerimeterItem(row);
      case 8:
        return _simItem(
          question: '세 변의 중점을 이은 삼각형의 넓이는?',
          correct: '원래 넓이의 (1/4)이다',
          wrongs: const [
            '원래 넓이의 (1/2)이다',
            '원래 넓이의 (1/3)이다',
            '원래 넓이와 같다',
          ],
          explanation:
              '중점을 이으면 닮음비가 1:2야. 넓이는 그 제곱이라 원래의 (1/4)야. '
              '(1/2)는 둘레의 비를 넓이에 쓴 값이야.',
          kind: GeometryDiagramKind.triangleCongruence,
        );
      default:
        return _simItem(
          question: '사각형 네 변의 중점을 이으면 어떤 사각형이 될까?',
          correct: '항상 평행사변형이다',
          wrongs: const [
            '항상 직사각형이다',
            '항상 마름모이다',
            '평행사변형이 아닐 수도 있다',
          ],
          explanation:
              '네 변의 중점을 이으면 바리뇽 평행사변형이 돼. 각이 직각이거나 네 변이 같다는 말은 없어. '
              '그래서 직사각형이나 마름모라고 단정하지 않아.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['polygon', '4'],
        );
    }
  }

  MathProblem _parallelEcItem(int row) {
    const rows = <(int, int, int, int)>[
      (4, 6, 6, 9),
      (3, 6, 4, 8),
      (6, 4, 9, 6),
      (2, 5, 4, 10),
      (5, 3, 10, 6),
      (6, 9, 4, 6),
    ];
    final item = rows[row % rows.length];
    final ad = item.$1;
    final db = item.$2;
    final ae = item.$3;
    final ec = item.$4;
    return _simItem(
      question: '△ABC에서 DE ∥ BC이고 AD = $ad, DB = $db, AE = $ae일 때 EC는?',
      correct: '$ec',
      wrongs: ['$ad', '$ae', '$db', '${ad + db}', '${ae + db}', '${ad * db}'],
      explanation:
          'DE ∥ BC이면 AD:DB = AE:EC야. $ad:$db = $ae:EC이니까 '
          'EC = $ae×$db÷$ad = ${_iya(ec)}.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _parallelDeItem(int row) {
    const rows = <(int, int, int, int)>[
      (3, 9, 12, 4),
      (4, 10, 15, 6),
      (2, 6, 9, 3),
      (5, 8, 16, 10),
      (6, 9, 12, 8),
      (4, 12, 18, 6),
    ];
    final item = rows[row % rows.length];
    final ad = item.$1;
    final ab = item.$2;
    final bc = item.$3;
    final de = item.$4;
    final db = ab - ad;
    final mis = db != 0 && (bc * ad) % db == 0 ? bc * ad ~/ db : null;
    return _simItem(
      question: '△ABC에서 DE ∥ BC이고 AD = $ad, AB = $ab, BC = $bc일 때 DE는?',
      correct: '$de',
      wrongs: [
        if (mis != null) '$mis',
        '$ad',
        '$ab',
        '$bc',
        '${ad + bc}',
        '${de * 2}',
      ],
      explanation:
          'DE ∥ BC이면 DE:BC = AD:AB야. $bc×$ad÷$ab = ${_iya(de)}. '
          'AD:DB로 나누면 부분끼리의 비를 전체에 쓴 거야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _parallelThreeLinesItem(int row) {
    const rows = <(int, int, int, int)>[
      (4, 6, 9, 6),
      (3, 5, 10, 6),
      (6, 8, 12, 9),
      (2, 7, 14, 4),
      (5, 4, 8, 10),
      (9, 6, 4, 6),
    ];
    final item = rows[row % rows.length];
    final p = item.$1;
    final q = item.$2;
    final r = item.$3;
    final x = item.$4;
    final flipped = p != 0 && (q * r) % p == 0 ? q * r ~/ p : null;
    return _simItem(
      question: '세 평행선이 두 직선과 만나 생긴 선분이 $p, ${_gwa(q)} x, $r일 때 x는?',
      correct: '$x',
      wrongs: [
        '$p',
        '$q',
        '$r',
        '${p + q}',
        if (flipped != null) '$flipped',
        '${p * q}',
      ],
      explanation:
          '평행선 사이의 선분 비는 같아. $p:$q = x:$r이니까 '
          'x = $p×$r÷$q = ${_iya(x)}. 비를 뒤집어 $q×$r÷${_ro(p)} 계산하면 틀려.',
      kind: GeometryDiagramKind.parallelAngles,
    );
  }

  MathProblem _parallelTrapezoidItem(int row) {
    const rows = <(int, int, int, int, int)>[
      (6, 12, 1, 2, 8),
      (4, 10, 1, 1, 7),
      (5, 11, 2, 1, 9),
      (8, 16, 1, 3, 10),
      (6, 15, 2, 1, 12),
      (3, 9, 1, 2, 5),
    ];
    final item = rows[row % rows.length];
    final ad = item.$1;
    final bc = item.$2;
    final m = item.$3;
    final n = item.$4;
    final ef = item.$5;
    final avg = (ad + bc) % 2 == 0 ? (ad + bc) ~/ 2 : null;
    return _simItem(
      question:
          '사다리꼴 ABCD에서 AD ∥ BC, AD = $ad, BC = $bc, '
          'AB를 $m:${_ro(n)} 나누는 점 E를 지나 BC에 평행한 선분 EF(F는 CD 위)의 길이는?',
      correct: '$ef',
      wrongs: [
        '$ad',
        '$bc',
        '${ad + bc}',
        if (avg != null) '$avg',
        '${ad + m}',
        '${bc - n}',
      ],
      explanation:
          'E가 AB를 AE:EB = $m:${_ro(n)} 나누면 EF = ($n×AD + $m×BC)÷($m+$n)이야. '
          '($n×$ad + $m×$bc)÷${m + n} = ${_iya(ef)}. '
          '(AD+BC)÷2는 한가운데일 때만 맞는 평균이야.',
      kind: GeometryDiagramKind.middleQuadrilateral,
      labels: const ['polygon', '4'],
    );
  }

  MathProblem _midpointLengthItem(int row) {
    const lengths = [8, 10, 12, 14, 16, 18, 20, 22];
    final bc = lengths[row % lengths.length];
    final mn = bc ~/ 2;
    final quarter = bc % 4 == 0 ? bc ~/ 4 : null;
    return _simItem(
      question: '△ABC에서 M, N이 AB, AC의 중점이고 BC = $bc일 때 MN은?',
      correct: '$mn',
      wrongs: [
        '$bc',
        if (quarter != null) '$quarter',
        '${bc - 2}',
        '${bc + 2}',
        '${mn + bc}',
      ],
      explanation:
          '중점연결정리로 MN은 BC에 평행하고 길이는 절반이야. $bc÷2 = ${_iya(mn)}. '
          '${_eun(bc)} 밑변 그대로고, 4로 나누면 넓이의 비를 길이에 쓴 거야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _midpointTrianglePerimeterItem(int row) {
    const rows = <(int, int, int, int)>[
      (6, 8, 10, 12),
      (5, 7, 8, 10),
      (8, 10, 12, 15),
      (9, 10, 13, 16),
      (7, 9, 12, 14),
      (10, 12, 14, 18),
    ];
    final item = rows[row % rows.length];
    final a = item.$1;
    final b = item.$2;
    final c = item.$3;
    final peri = item.$4;
    final full = a + b + c;
    final quarter = full % 4 == 0 ? full ~/ 4 : null;
    final longest = [a, b, c].reduce(max);
    return _simItem(
      question:
          '세 변이 $a, $b, $c인 삼각형에서 각 변의 중점을 이은 삼각형의 둘레는?',
      correct: '$peri',
      wrongs: [
        '$full',
        if (quarter != null) '$quarter',
        '$longest',
        '$a',
        '$b',
        '$c',
      ],
      explanation:
          '각 중점연결 선분은 원래 변의 절반이야. 둘레도 절반이라 '
          '($a+$b+$c)÷2 = ${_iya(peri)}. ${_eun(full)} 원래 둘레고, 4로 나누면 넓이의 비야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _midpointQuadPerimeterItem(int row) {
    const rows = <(int, int)>[
      (8, 12),
      (10, 14),
      (6, 10),
      (9, 13),
      (12, 16),
      (7, 11),
    ];
    final item = rows[row % rows.length];
    final d1 = item.$1;
    final d2 = item.$2;
    final peri = d1 + d2;
    return _simItem(
      question:
          '대각선이 $d1, $d2인 사각형에서 네 변의 중점을 이은 사각형의 둘레는?',
      correct: '$peri',
      wrongs: ['$d1', '$d2', '${d1 * 2}', '${peri ~/ 2}', '${d1 + d2 + 2}'],
      explanation:
          '중점연결정리를 두 번 쓰면, 중점 사각형의 둘레는 두 대각선의 합이야. '
          '$d1+$d2 = ${_iya(peri)}. 한 대각선만 고르거나 절반으로 나누면 둘레가 아니야.',
      kind: GeometryDiagramKind.middleQuadrilateral,
      labels: const ['polygon', '4'],
    );
  }

  /// M-GEO-76 무게중심과 넓이, 이중 무게중심.
  MathProblem _centroidAreaProblem() {
    final t = _takeType(9);
    final row = _poolRow();
    switch (t) {
      case 0:
        return _simItem(
          question: '무게중심은 중선을 어떻게 나눌까?',
          correct: '꼭짓점 쪽에서 2:1이다',
          wrongs: const ['1:1로 나눈다', '1:2로 나눈다', '3:1로 나눈다'],
          explanation:
              '무게중심은 각 중선을 꼭짓점 쪽부터 2:1로 나눠. AG:GD = 2:1이야. '
              '1:1은 중점이고, 1:2는 긴 쪽을 뒤집은 거야.',
          kind: GeometryDiagramKind.centroidMedian,
        );
      case 1:
        return _simItem(
          question: '세 중선이 만나는 점의 이름은?',
          correct: '무게중심',
          wrongs: const ['외심', '내심', '수심'],
          explanation:
              '중선의 교점이 무게중심이야. 외심은 수직이등분선의 교점이고, 내심은 각의 이등분선의 교점이야. '
              '셋이 한 점이 되는 것은 정삼각형일 때야.',
          kind: GeometryDiagramKind.centroidMedian,
        );
      case 2:
        return _centroidGdItem(row);
      case 3:
        return _centroidAgItem(row);
      case 4:
        return _centroidThirdItem(row);
      case 5:
        return _centroidSixthItem(row);
      case 6:
        return _centroidQuadItem(row);
      case 7:
        return _centroidParallelItem(row);
      default:
        return _centroidDoubleItem(row);
    }
  }

  MathProblem _centroidGdItem(int row) {
    const values = [4, 6, 8, 10, 12, 14, 16, 18];
    final ag = values[row % values.length];
    final gd = ag ~/ 2;
    return _simItem(
      question: 'AD가 중선이고 AG = $ag일 때 GD는?',
      correct: '$gd',
      wrongs: ['${ag * 2}', '$ag', '${ag + gd}'],
      explanation:
          '무게중심은 중선을 꼭짓점 쪽에서 2:1로 나눠. AG:GD = 2:1이니까 GD = $ag÷2 = ${_iya(gd)}. '
          '${_eun(ag * 2)} AG를 GD로 착각해 두 배 한 값이고, ${_eun(ag)} 1:1로 본 값이야.',
      kind: GeometryDiagramKind.centroidMedian,
    );
  }

  MathProblem _centroidAgItem(int row) {
    const values = [6, 9, 12, 15, 18, 21, 24, 27];
    final ad = values[row % values.length];
    final ag = ad * 2 ~/ 3;
    final half = ad % 2 == 0 ? ad ~/ 2 : null;
    return _simItem(
      question: '중선 전체 AD = $ad일 때 AG의 길이는?',
      correct: '$ag',
      wrongs: [
        if (half != null) '$half',
        '$ad',
        '${ad ~/ 3}',
        '${ad * 2}',
      ],
      explanation:
          'AG는 중선의 (2/3)야. $ad×2÷3 = ${_iya(ag)}. '
          '${_eun(ad ~/ 3)} 중점 쪽 GD이고, 2로 나누면 중점으로 착각한 거야.',
      kind: GeometryDiagramKind.centroidMedian,
    );
  }

  MathProblem _centroidThirdItem(int row) {
    final s = 6 * (3 + (row % 8));
    final part = s ~/ 3;
    return _simItem(
      question: '△ABC의 넓이가 $s이고 G가 무게중심일 때 △GBC의 넓이는?',
      correct: '$part',
      wrongs: ['${s ~/ 2}', '${s ~/ 6}', '$s'],
      explanation:
          '세 중선은 넓이가 같은 여섯 조각을 만들어. △GBC는 그 중 두 조각이라 $s÷3 = ${_iya(part)}. '
          '${_eun(s ~/ 2)} 중선 하나로만 나눈 값이고, ${_eun(s ~/ 6)} 조각 하나야.',
      kind: GeometryDiagramKind.centroidSixAreas,
    );
  }

  MathProblem _centroidSixthItem(int row) {
    final s = 6 * (3 + (row % 8));
    final small = s ~/ 6;
    return _simItem(
      question: '△ABC의 넓이가 $s이고 G가 무게중심일 때, 중선으로 나뉜 작은 삼각형 하나의 넓이는?',
      correct: '$small',
      wrongs: ['${s ~/ 3}', '${s ~/ 2}', '$s'],
      explanation:
          '세 중선은 삼각형을 넓이가 같은 6조각으로 나눠. 한 조각은 $s÷6 = ${_iya(small)}. '
          '${_eun(s ~/ 3)} △GBC처럼 조각 둘을 합친 값이야.',
      kind: GeometryDiagramKind.centroidSixAreas,
    );
  }

  MathProblem _centroidQuadItem(int row) {
    final s = 6 * (3 + (row % 8));
    final area = s ~/ 3;
    return _simItem(
      question: '△ABC의 넓이가 $s이고 G가 무게중심, D와 E가 각각 BC와 CA의 중점일 때 사각형 GDCE의 넓이는?',
      correct: '$area',
      wrongs: ['${s ~/ 6}', '${s ~/ 2}', '${s * 2 ~/ 3}'],
      explanation:
          '사각형 GDCE는 작은 조각 두 개라 $s÷6×2 = ${_iya(area)}. '
          '${_eun(s ~/ 6)} 조각 하나고, ${_eun(s * 2 ~/ 3)} 조각 네 개야.',
      kind: GeometryDiagramKind.centroidSixAreas,
    );
  }

  MathProblem _centroidParallelItem(int row) {
    // 6의 배수만 써서 2/3, 1/2, 1/3이 모두 정수로 떨어지게 한다.
    const lengths = [12, 18, 24, 30, 36, 42, 48, 54];
    final bc = lengths[row % lengths.length];
    final ef = bc * 2 ~/ 3;
    final half = bc ~/ 2;
    return _simItem(
      question:
          '무게중심 G를 지나 BC에 평행한 직선이 AB, AC와 E, F에서 만나. '
          'BC = $bc일 때 EF는?',
      correct: '$ef',
      wrongs: ['$half', '${bc ~/ 3}', '$bc'],
      explanation:
          'AG:AD = 2:3이라 EF:BC도 2:3이야. $bc×2÷3 = ${_iya(ef)}. '
          '${_eun(half)} 중점연결정리의 절반으로 착각한 값이고, ${_eun(bc ~/ 3)} 1:3으로 본 값이야.',
      kind: GeometryDiagramKind.triangleCongruence,
    );
  }

  MathProblem _centroidDoubleItem(int row) {
    const values = [9, 18, 27, 36, 45, 54];
    final ad = values[row % values.length];
    final answer = ad * 8 ~/ 9;
    final twoThirds = ad * 2 ~/ 3;
    return _simItem(
      question:
          'G가 △ABC의 무게중심이고 G′이 △GBC의 무게중심이야. '
          '중선 AD = $ad일 때 AG′의 길이는?',
      correct: '$answer',
      wrongs: ['$twoThirds', '${ad ~/ 3}', '${ad ~/ 9}'],
      explanation:
          'GD = AD÷3 = ${_iya(ad ~/ 3)}. G′는 GD를 2:1로 나눠 G′D = AD÷9 = ${_iya(ad ~/ 9)}. '
          'AG′ = AD에서 AD÷9를 빼면 $ad×8÷9 = ${_iya(answer)}. '
          '${_eun(twoThirds)} AD에서 GD만 뺀 값이야.',
      kind: GeometryDiagramKind.centroidMedian,
    );
  }

  /// M-GEO-77 특수각의 삼각비
  MathProblem _specialTrigValueProblem() {
    final t = _takeType(6);
    switch (t) {
      case 0:
        return _diagramMc(
          question: 'sin 30° + cos 60°의 값은?',
          answer: 1,
          options: _fourTexts('1', ['(1/2)', '√3', '(√3)/2']),
          explanation: 'sin 30°와 cos 60°는 둘 다 (1/2)이야. 더하면 1이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      case 1:
        return _diagramMc(
          question: 'tan 45° × cos 45°의 값은?',
          answer: 1,
          options: _fourTexts('(√2)/2', ['1', '√2', '(1/2)']),
          explanation: 'tan 45° = 1이고 cos 45° = (√2)/2야. 곱하면 (√2)/2야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      case 2:
        return _diagramMc(
          question: 'sin 60° + cos 30°의 값은?',
          answer: 1,
          options: _fourTexts('√3', ['1', '(√3)/2', '(1/2)']),
          explanation: 'sin 60°와 cos 30°는 둘 다 (√3)/2야. 더하면 √3이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      case 3:
        return _diagramMc(
          question: 'sin 60° × cos 30°의 값은?',
          answer: 1,
          options: _fourTexts('(3/4)', ['(√3)/2', '1', '(1/2)']),
          explanation: '(√3)/2 × (√3)/2 = 3/4. 세로 분수로는 (3/4)이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      case 4:
        return _diagramMc(
          question: 'cos 60° × tan 60°의 값은?',
          answer: 1,
          options: _fourTexts('(√3)/2', ['√3', '1', '(1/2)']),
          explanation: 'cos 60° = (1/2), tan 60° = √3이야. 곱하면 (√3)/2야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      default:
        final sixty = _random.nextBool();
        final hyps = sixty ? [8, 10] : [8, 10, 12];
        final hyp = hyps[_random.nextInt(hyps.length)];
        final angle = sixty ? 60 : 30;
        final opposite = sixty ? '${hyp ~/ 2}√3' : '${hyp ~/ 2}';
        final wrongs = sixty
            ? ['${hyp ~/ 2}', '${hyp}√3', '$hyp']
            : ['${hyp ~/ 2}√3', '${hyp}√3', '$hyp'];
        return _diagramMc(
          question: '빗변이 $hyp이고 한 예각이 $angle°인 직각삼각형에서 $angle°의 대변은?',
          answer: 1,
          options: _fourTexts(opposite, wrongs),
          explanation: angle == 30
              ? '30°의 대변은 빗변의 절반이야. $hyp의 절반은 ${_iya(hyp ~/ 2)}.'
              : '60°의 대변은 빗변의 절반에 √3을 곱해. ${hyp ~/ 2}√3이야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
    }
  }

  /// M-GEO-78 삼각비의 활용
  MathProblem _trigApplicationProblem() {
    final t = _takeType(4);
    switch (t) {
      case 0:
        final d = [10, 12, 15, 16, 18, 20, 24][_random.nextInt(7)];
        return _diagramMc(
          question:
              '나무에서 ${d}m 떨어진 곳에서 나무 꼭대기를 올려다본 각이 45°야. 눈높이를 무시하면 나무의 높이는?',
          answer: 1,
          options: _fourTexts('${d}m', ['${d ~/ 2}m', '$d√2m', '$d√3m']),
          explanation: '45°에서는 높이와 거리가 같아. 높이는 ${d}m야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      case 1:
        final grounds = [6, 9, 12, 15];
        final ground = grounds[_random.nextInt(grounds.length)];
        final height = '${ground ~/ 3}√3';
        return _diagramMc(
          question:
              '나무에서 ${ground}m 떨어진 곳에서 나무 꼭대기를 올려다본 각이 30°야. 눈높이를 무시하면 나무의 높이는?',
          answer: 1,
          options: _fourTexts('${height}m', [
            '${ground}m',
            '$ground√3m',
            '${ground ~/ 3}m',
          ]),
          explanation: 'tan 30° = (√3)/3이야. 높이 = $ground×(√3)/3 = ${height}m야.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
        );
      case 2:
        const pairs = [(8, 6), (10, 8), (6, 4), (12, 8), (10, 6)];
        final pair = pairs[_random.nextInt(pairs.length)];
        final area = pair.$1 * pair.$2 ~/ 4;
        return _diagramMc(
          question: '두 변이 ${pair.$1}, ${pair.$2}이고 끼인각이 30°인 삼각형의 넓이는?',
          answer: 1,
          options: _fourTexts('$area', [
            '${pair.$1 * pair.$2 ~/ 2}',
            '${pair.$1 * pair.$2 ~/ 4}√3',
            '${pair.$1 * pair.$2}',
          ]),
          explanation:
              '넓이 = (1/2)×${pair.$1}×${pair.$2}×sin 30°야. sin 30° = (1/2)이니까 ${_iya(area)}.',
          kind: GeometryDiagramKind.elementaryTriangleArea,
        );
      default:
        const pairs = [(4, 6), (4, 4), (6, 8), (2, 4)];
        final pair = pairs[_random.nextInt(pairs.length)];
        final coef = pair.$1 * pair.$2 ~/ 4;
        final answer = '$coef√3';
        return _diagramMc(
          question: '두 변이 ${pair.$1}, ${pair.$2}이고 끼인각이 60°인 삼각형의 넓이는?',
          answer: 1,
          options: _fourTexts(answer, [
            '${pair.$1 * pair.$2 ~/ 4}',
            '${pair.$1 * pair.$2 ~/ 2}',
            '${pair.$1 * pair.$2 ~/ 2}√3',
          ]),
          explanation:
              '넓이 = (1/2)×${pair.$1}×${pair.$2}×sin 60°야. sin 60° = (√3)/2이니까 ${_iya(answer)}.',
          kind: GeometryDiagramKind.elementaryTriangleArea,
        );
    }
  }

  /// M-GEO-79 현의 길이
  MathProblem _chordLengthProblem() {
    const triples = <(int, int, int)>[
      (5, 3, 8),
      (13, 5, 24),
      (10, 6, 16),
      (15, 9, 24),
      (25, 7, 48),
      (17, 8, 30),
    ];
    final t = _takeType(3);
    final item = triples[_random.nextInt(triples.length)];
    switch (t) {
      case 0:
        final half = item.$3 ~/ 2;
        return _diagramMc(
          question:
              '반지름이 ${item.$1}인 원에서 중심과 현 AB 사이의 거리가 ${item.$2}일 때 AB는?',
          answer: 1,
          options: _fourTexts('${item.$3}', [
            '$half',
            '${item.$1}',
            '${item.$2 + half}',
          ]),
          explanation:
              '중심에서 현에 수선을 내리면 현이 이등분돼. '
              '${item.$2}²+$half²=${item.$1}²이니까 반현은 $half, 현은 ${_iya(item.$3)}.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['chord'],
          markedSides: ['${item.$1}', '${item.$2}'],
        );
      case 1:
        final half = item.$3 ~/ 2;
        return _diagramMc(
          question:
              '반지름이 ${item.$1}이고 현의 길이가 ${item.$3}일 때 중심과 현 사이의 거리는?',
          answer: 1,
          options: _fourTexts('${item.$2}', ['$half', '${item.$1}', '${item.$3}']),
          explanation:
              '반현은 ${_iya(half)}. ${item.$1}²−$half²의 제곱근이 ${item.$2}이니까 중심까지의 거리는 ${_iya(item.$2)}.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['chord'],
          markedSides: ['${item.$1}', '${item.$3}'],
        );
      default:
        final length = [6, 8, 10, 12, 14, 16][_random.nextInt(6)];
        return _diagramMc(
          question: '중심에서 거리가 같은 두 현 AB, CD가 있고 AB = $length일 때 CD는?',
          answer: 1,
          options: _fourTexts('$length', [
            '${length ~/ 2}',
            '${length * 2}',
            '알 수 없다',
          ]),
          explanation: '중심에서 거리가 같은 현은 길이가 같아. CD도 ${_iya(length)}.',
          kind: GeometryDiagramKind.middleCircleProperty,
          labels: const ['chord'],
        );
    }
  }

  /// M-GEO-80 사각형이 되는 조건, 평행선과 넓이
  MathProblem _quadConditionAreaProblem() {
    final t = _takeType(3);
    switch (t) {
      case 0:
        return _diagramMc(
          question: '평행사변형 ABCD가 직사각형이 되는 조건은?',
          answer: 1,
          options: _fourTexts('AC = BD', ['AB = BC', 'AC ⊥ BD', 'AB ∥ DC']),
          explanation: '평행사변형은 대각선이 같으면 직사각형이 돼. AB = BC와 AC ⊥ BD는 마름모 조건이야.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rectangle'],
        );
      case 1:
        return _diagramMc(
          question: '평행사변형이 마름모가 되는 조건은?',
          answer: 1,
          options: _fourTexts('AC ⊥ BD', ['AC = BD', '∠A = 90°', 'AD ∥ BC']),
          explanation: '평행사변형은 대각선이 수직이면 마름모가 돼. AC = BD는 직사각형 조건이야.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['rhombus'],
        );
      default:
        final area = [12, 16, 18, 20, 24, 30][_random.nextInt(6)];
        return _diagramMc(
          question: 'AD ∥ BC인 사다리꼴 ABCD에서 △ABC의 넓이가 $area일 때 △DBC의 넓이는?',
          answer: 1,
          options: _fourTexts('$area', ['${area ~/ 2}', '${area * 2}', '알 수 없다']),
          explanation:
              '△ABC와 △DBC는 밑변 BC를 같이 쓰고, 높이는 두 평행선 사이의 거리로 같아. 넓이도 ${_iya(area)}.',
          kind: GeometryDiagramKind.middleQuadrilateral,
          labels: const ['trapezoid'],
        );
    }
  }

  /// M-GEO-81 외심과 내심을 한 삼각형에서 같이 쓴다.
  MathProblem _circumIncenterTogetherProblem() {
    const typeCount = 7;
    final type = _takeType(typeCount);
    final row = _poolRow();
    switch (type) {
      case 0:
        const angles = [20, 28, 36, 40, 44, 48, 52, 56];
        final a = angles[row % angles.length];
        final base = (180 - a) ~/ 2;
        final ibc = base ~/ 2;
        final obc = 90 - a;
        final obi = obc - ibc;
        return _diagramMcShuffled(
          question:
              'AB = AC, ∠A = $a°인 이등변삼각형 ABC의 외심을 O, 내심을 I라 할 때 ∠OBI의 크기는?',
          answer: 1,
          options: _fourTexts('$obi°', ['$ibc°', '$obc°', '${obc + ibc}°']),
          explanation:
              '∠B = $base°야. 외심이라 ∠OBC = 90° − $a° = $obc°이고, '
              '내심이라 ∠IBC = $base° ÷ 2 = $ibc°야. '
              '두 점이 모두 대칭축 위에 있으니까 ∠OBI = $obc° − $ibc° = $obi°야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['bothCenters'],
        );
      case 1:
        const angles = [32, 36, 40, 44, 48, 50, 52, 56];
        final a = angles[row % angles.length];
        final half = a ~/ 2;
        final bic = 90 + half;
        final boc = 2 * a;
        final gap = bic - boc;
        return _diagramMcShuffled(
          question:
              '△ABC에서 ∠A = $a°이고 외심을 O, 내심을 I라 할 때 ∠BIC − ∠BOC의 값은?',
          answer: 1,
          options: _fourTexts('$gap°', ['$half°', '${bic - a}°', '0°']),
          explanation:
              '∠BIC = 90° + $half° = $bic°, ∠BOC = 2×$a° = $boc°야. 차는 $gap°야.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['angle'],
        );
      case 2:
        const triples = [(5, 12, 13), (7, 24, 25), (8, 15, 17), (9, 40, 41), (20, 21, 29), (9, 12, 15), (12, 35, 37), (28, 45, 53)];
        final item = triples[row % triples.length];
        final sum = item.$1 + item.$2;
        return _diagramMcShuffled(
          question:
              '직각을 낀 두 변이 ${item.$1}, ${item.$2}이고 빗변이 ${item.$3}인 직각삼각형의 외접원 반지름 R과 내접원 반지름 r의 합은?',
          answer: 1,
          options: _fourTexts('$sum/2', ['${sum - 2}/2', '${item.$3}', '${item.$1}']),
          explanation:
              '빗변은 ${_iya(item.$3)}. R = ${item.$3}/2이고 '
              'r = (${item.$1}+${item.$2}−${item.$3})/2 = ${(item.$1 + item.$2 - item.$3) ~/ 2}이니까 '
              'R + r = $sum/2.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth'],
        );
      case 3:
        // 실제 삼각형이 있는 (r, 넓이)만 둔다: 3·4·5, 6·8·10, 5·12·13, 9·12·15, 8·15·17, 13·14·15, 7·24·25, 12·16·20
        const rows = [(1, 6), (2, 24), (2, 30), (3, 54), (3, 60), (4, 84), (3, 84), (4, 96)];
        final item = rows[row % rows.length];
        final peri = 2 * item.$2 ~/ item.$1;
        return _diagramMcShuffled(
          question: '내접원의 반지름이 ${item.$1}이고 넓이가 ${item.$2}인 삼각형의 둘레는?',
          answer: 1,
          options: _fourTexts('$peri', ['${peri ~/ 2}', '${peri * 2}', '${peri + item.$1}']),
          explanation:
              '${item.$2} = (1/2)×${item.$1}×(둘레)이니까 둘레 = ${_iya(peri)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['distance'],
        );
      case 4:
        const triples = [(5, 12, 13, 2), (6, 8, 10, 2), (9, 12, 15, 3), (8, 15, 17, 3), (7, 24, 25, 3), (12, 16, 20, 4), (20, 21, 29, 6), (9, 40, 41, 4)];
        final item = triples[row % triples.length];
        final peri = item.$1 + item.$2 + item.$3;
        final legs = item.$1 + item.$2;
        return _diagramMcShuffled(
          question: '빗변이 ${item.$3}이고 내접원 반지름이 ${item.$4}인 직각삼각형의 둘레는?',
          answer: 1,
          options: _fourTexts('$peri', ['$legs', '${item.$3 * 2}', '${peri + 4}']),
          explanation:
              'r = (a+b−c)/2이니까 a + b = ${item.$3} + ${item.$4 * 2} = ${_iya(legs)}. '
              '둘레는 $legs + ${item.$3} = ${_iya(peri)}.',
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: const ['pyth'],
        );
      case 5:
        final item = _circumcenterBaseSplit(row);
        return _diagramMcShuffled(
          question:
              '외심 O에서 ∠OAB = ${item.$1}°, ∠OAC = ${item.$2}°일 때 ∠OBC의 크기는?',
          answer: 1,
          options: _fourTexts(
            '${item.$3}°',
            ['${item.$1 + item.$2}°', '${item.$3 * 2}°', '${(item.$1 + item.$2) * 2}°'],
          ),
          explanation:
              '세 밑각의 합이 90°니까 ∠OBC = 90° − ${item.$1}° − ${item.$2}° = ${item.$3}°야.',
          kind: GeometryDiagramKind.circumcenterProof,
        );
      default:
        const sides = [(10, 12, 10), (8, 10, 8), (6, 10, 8), (12, 16, 14), (8, 12, 10), (10, 14, 12), (7, 9, 8), (9, 15, 12)];
        final side = sides[row % sides.length];
        final ade = side.$1 + side.$2;
        return _diagramMcShuffled(
          question:
              '내심 I를 지나고 BC에 평행한 직선이 AB, AC와 만나는 점을 D, E라 하자. '
              'AB = ${side.$1}, AC = ${side.$2}, BC = ${side.$3}일 때 △ADE의 둘레는?',
          answer: 1,
          options: _fourTexts(
            '$ade',
            ['${ade + side.$3}', '${ade ~/ 2}', '${side.$1 + side.$3}'],
          ),
          explanation:
              'DE가 BC와 평행하고 내심의 이등분선을 지나면 DI = DB, EI = EC야. '
              '△ADE의 둘레는 AB+AC = ${_iya(ade)}.',
          kind: GeometryDiagramKind.incenter,
          labels: const ['parallel'],
        );
    }
  }
}
