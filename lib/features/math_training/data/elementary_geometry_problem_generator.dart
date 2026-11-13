import 'dart:math';

import 'package:morpheusmath/features/math_training/data/elementary_problem_guidelines.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_concept_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class ElementaryGeometryProblemGenerator {
  ElementaryGeometryProblemGenerator();

  List<MathProblem> generate(String levelId, int count) {
    final conceptGenerator = ElementaryGeometryConceptProblemGenerator();
    if (conceptGenerator.handlesForMiddleGeometry(levelId)) {
      return conceptGenerator.generate(levelId, count);
    }
    if (!levelId.startsWith('E-QUAD-') &&
        !levelId.startsWith('E-TRM-') &&
        !levelId.startsWith('E-CIR-') &&
        !levelId.startsWith('E-SOL-')) {
      return [];
    }

    if (levelId.startsWith('E-SOL-')) {
      return _generateSolidBatch(levelId, count).map(_withPiNote).toList();
    }

    final problems = <MathProblem>[];
    for (int i = 0; i < count; i++) {
      final problem = _generateOne(levelId, i);
      if (problem != null) problems.add(problem);
    }
    return problems.map(_withPiNote).toList();
  }

  /// 초등 원주율 문구는 문제 안에 한 번만 남긴다.
  static const _piNote = '원주율은 3.14로 계산하세요.';

  MathProblem _withPiNote(MathProblem p) {
    final usesPi = p.explanation.contains('3.14') ||
        p.explanation.contains('π') ||
        p.explanation.contains('원주율') ||
        p.explanation.contains('≈') ||
        p.question.contains('π') ||
        p.question.contains('원주율 3.14');
    final needsQuestionClean = RegExp(r'□(?:\s*[A-Za-z가-힣²³]+)*\s*=\s*\?')
            .hasMatch(p.question) ||
        p.question.contains('π') ||
        p.question.contains('≈') ||
        p.question.contains('r=') ||
        p.question.contains('h=');
    if (!usesPi && !needsQuestionClean) {
      return p;
    }
    if (p.question.contains('원주율') && !needsQuestionClean) {
      return p;
    }
    var q = p.question
        .replaceAll(RegExp(r'\s*\(π\s*[≈=]\s*3\.14\)'), '')
        .replaceAll(RegExp(r',\s*π\s*[≈=]\s*3\.14'), '')
        .replaceAll(RegExp(r'π\s*[≈=]\s*3\.14\s*,?\s*'), '')
        .replaceAll(RegExp(r'\br\s*='), '반지름 ')
        .replaceAll(RegExp(r'\bh\s*='), '높이 ')
        .replaceAll(
          RegExp(r'□(?:\s*[A-Za-z가-힣²³]+)*\s*=\s*\?'),
          '구하는 값은?',
        );
    if (usesPi && !p.question.contains('원주율') && !p.question.contains('(답: 번호')) {
      q = '$q $_piNote';
    }
    final explanation = p.explanation
        .replaceAll('π', '원주율')
        .replaceAll('≈', '=')
        .replaceAll('반올림', '계산');
    return MathProblem(
      question: q,
      answer: p.answer,
      explanation: explanation,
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
    );
  }

  MathProblem? _generateOne(String levelId, int seedOffset) {
    final r = Random(_seed(levelId) + seedOffset);
    if (levelId.startsWith('E-QUAD-')) {
      return _generateQuadrilateralMeasure(levelId, r);
    }
    if (levelId.startsWith('E-TRM-')) {
      return _generateTriangleMeasure(levelId, r);
    }
    if (levelId.startsWith('E-CIR-')) {
      return _generateCircleMeasure(levelId, r);
    }
    return null;
  }

  static const _geoWordContexts = [
    '화단',
    '운동장',
    '바닥',
    '벽지',
    '종이',
    '천',
    '땅',
    '연못',
  ];

  String _pickGeoContext(Random r) =>
      _geoWordContexts[r.nextInt(_geoWordContexts.length)];

  MathProblem? _generateQuadrilateralMeasure(String levelId, Random r) {
    return switch (levelId) {
      'E-QUAD-01' => _squarePerimeter(r, reverse: false),
      'E-QUAD-02' => _rectanglePerimeter(r, reverse: false),
      'E-QUAD-03' => _squarePerimeter(r, reverse: true),
      'E-QUAD-04' => _rectangleMissingSideFromPerimeter(r),
      'E-QUAD-05' => _squareArea(r, reverse: false),
      'E-QUAD-06' => _rectangleArea(r, reverse: false),
      'E-QUAD-07' => _rectangleArea(r, reverse: true),
      'E-QUAD-08' => _parallelogramPerimeter(r),
      'E-QUAD-09' => _parallelogramArea(r),
      'E-QUAD-10' => _trapezoidArea(r),
      'E-QUAD-11' => _quadWordForward(r),
      'E-QUAD-12' => _quadWordReverse(r),
      _ => null,
    };
  }

  MathProblem? _generateTriangleMeasure(String levelId, Random r) {
    return switch (levelId) {
      'E-TRM-01' => _trianglePerimeterThreeSides(r),
      'E-TRM-02' => _equilateralPerimeter(r, reverse: false),
      'E-TRM-03' => _triangleMissingSide(r),
      'E-TRM-04' => _isoscelesPerimeter(r),
      'E-TRM-05' => _triangleAreaBasic(r, reverse: false, ask: null),
      'E-TRM-06' => _triangleAreaBasic(r, reverse: true, ask: 'base'),
      'E-TRM-07' => _triangleAreaBasic(r, reverse: true, ask: 'height'),
      'E-TRM-08' => _rightTriangleArea(r),
      'E-TRM-09' => _triWordForward(r),
      'E-TRM-10' => _triWordReverse(r),
      _ => null,
    };
  }
  MathProblem? _generateCircleMeasure(String levelId, Random r) {
    return switch (levelId) {
      'E-CIR-01' => _circlePerimeterFromRadius(r, reverse: false),
      'E-CIR-02' => _circlePerimeterFromDiameter(r, reverse: false),
      'E-CIR-03' => _circlePerimeterFromRadius(r, reverse: true),
      'E-CIR-04' => _circlePerimeterFromDiameter(r, reverse: true),
      'E-CIR-05' => _circleAreaFromRadius(r, reverse: false),
      'E-CIR-06' => _circleAreaFromDiameter(r, reverse: false),
      'E-CIR-07' => _circleAreaFromRadius(r, reverse: true),
      'E-CIR-08' => _circleAreaFromDiameter(r, reverse: true),
      'E-CIR-09' => _circleWordForward(r),
      'E-CIR-10' => _circleWordReverse(r),
      _ => null,
    };
  }

  static const _pi = 3.14;

  /// 초등 원 단원에서는 원주율 3 또는 3.14를 사용합니다.
  /// 3.14는 소수 계산을 객관식으로, 3은 자연수 계산을 주관식으로 냅니다.
  double _pickCirclePi(Random r) => r.nextBool() ? 3.0 : _pi;

  String _circlePiText(double pi) => pi == 3.0 ? '3' : '3.14';

  String _circleValue(num value, double pi) => formatDecimal(value.toDouble(), 2)
      .replaceFirst(RegExp(r'\.0+$'), '')
      .replaceFirst(RegExp(r'(\.\d*?[1-9])0+$'), r'$1');

  MathProblem _circleAnswer({
    required double pi,
    required String question,
    required String answer,
    required List<String> options,
    required String explanation,
    GeometryDiagramExtras? geometryExtras,
  }) {
    final stem = '$question (원주율 ${_circlePiText(pi)})';
    if (pi == 3.14) {
      final distinct = <String>[];
      for (final option in options) {
        if (!distinct.contains(option)) distinct.add(option);
      }
      // 원주율 3에서 우연히 같은 값이 되는 오개념 보기까지 제거한다.
      for (var n = 1; distinct.length < 4; n++) {
        final fallback = pi == 3.14
            ? _circleValue((answer.hashCode.abs() % 17) + n, pi)
            : '${n + 1}';
        if (!distinct.contains(fallback) && fallback != answer) {
          distinct.add(fallback);
        }
      }
      return _mc(
        question: stem,
        answer: answer,
        options: distinct,
        explanation: explanation,
        multipleChoiceGridLayout: true,
        geometryExtras: geometryExtras,
      );
    }
    return _shortAnswer(
      question: stem,
      answer: answer,
      explanation: explanation,
      geometryExtras: geometryExtras,
    );
  }

  MathProblem _circlePerimeterFromRadius(Random r, {required bool reverse}) {
    final radius = 3 + r.nextInt(5);
    final pi = _pickCirclePi(r);
    final circumference = _circleValue(2 * pi * radius, pi);
    if (reverse) {
      final style = ElementaryProblemGuidelines.pickStyle(r);
      final q = switch (style % 4) {
        0 => '둘레가 ${circumference}cm인 원의 반지름은?',
        1 => '원 둘레 ${circumference}cm일 때 반지름은?',
        2 => '테두리 길이가 ${circumference}cm인 원의 반지름은?',
        _ => '원 둘레가 ${circumference}cm일 때 반지름(cm)은?',
      };
      return _circleAnswer(
        pi: pi,
        question: q,
        answer: '$radius',
        options: ['$radius', '${radius - 1}', '${radius + 1}', '${radius * 2}'],
        explanation:
            '반지름 = 둘레 ÷ (2×원주율) = $circumference ÷ '
            '(2×${_circlePiText(pi)}) = $radius cm',
        geometryExtras: _circleDiagram(radius: radius, unknownRadius: true),
      );
    }

    return _circleAnswer(
      pi: pi,
      question: '반지름이 ${radius}cm인 원의 둘레는? (단위: cm)',
      answer: circumference,
      options: [
        circumference,
        _circleValue(pi * radius, pi), // 지름을 곱하지 않은 경우
        _circleValue(2.0 * radius, pi), // 원주율을 빠뜨린 경우
        _circleValue(pi * radius * radius, pi), // 넓이 공식과 혼동한 경우
      ],
      explanation:
          '원의 둘레 = 2 × ${_circlePiText(pi)} × $radius = $circumference cm',
      geometryExtras: _circleDiagram(radius: radius),
    );
  }

  MathProblem _circlePerimeterFromDiameter(Random r, {required bool reverse}) {
    final radius = 3 + r.nextInt(5);
    final pi = _pickCirclePi(r);
    final diameter = radius * 2;
    final circumference = _circleValue(2 * pi * radius, pi);
    if (reverse) {
      return _circleAnswer(
        pi: pi,
        question: '둘레가 ${circumference}cm인 원의 지름은?',
        answer: '$diameter',
        options: ['$diameter', '$radius', '${diameter + 2}', '${diameter - 2}'],
        explanation: '지름 = 반지름 × 2 = $radius × 2 = $diameter cm',
        geometryExtras: _circleDiagram(diameter: diameter, unknownDiameter: true),
      );
    }
    return _circleAnswer(
      pi: pi,
      question: '지름 ${diameter}cm인 원의 둘레는? (단위: cm)',
      answer: circumference,
      options: [
        circumference,
        _circleValue(2 * pi * diameter, pi),
        _circleValue(2.0 * diameter, pi),
        _circleValue(pi * radius * radius, pi),
      ],
      explanation:
          '반지름 = 지름 ÷ 2 = $radius cm\n'
          '둘레 = 2 × ${_circlePiText(pi)} × $radius = $circumference cm',
      geometryExtras: _circleDiagram(diameter: diameter),
    );
  }
  MathProblem _circleAreaFromRadius(Random r, {required bool reverse}) {
    final radius = 3 + r.nextInt(5);
    final pi = _pickCirclePi(r);
    final area = _circleValue(pi * radius * radius, pi);
    if (reverse) {
      return _circleAnswer(
        pi: pi,
        question: '넓이가 ${area}cm²인 원의 반지름은?',
        answer: '$radius',
        options: ['$radius', '${radius - 1}', '${radius + 1}', '${radius * 2}'],
        explanation:
            '반지름² = 넓이 ÷ 원주율 = $area ÷ '
            '${_circlePiText(pi)} → 반지름 = $radius cm',
        geometryExtras: _circleDiagram(radius: radius, unknownRadius: true),
      );
    }
    return _circleAnswer(
      pi: pi,
      question: '반지름 ${radius}cm인 원의 넓이는? (단위: cm²)',
      answer: '$area',
      options: [
        area,
        _circleValue(pi * radius, pi),
        _circleValue(2 * pi * radius, pi),
        _circleValue(2.0 * radius * radius, pi),
      ],
      explanation:
          '원의 넓이 = ${_circlePiText(pi)} × $radius² = $area cm²',
      geometryExtras: _circleDiagram(radius: radius),
    );
  }

  MathProblem _circleAreaFromDiameter(Random r, {required bool reverse}) {
    final radius = 3 + r.nextInt(10);
    final pi = _pickCirclePi(r);
    final diameter = radius * 2;
    final area = _circleValue(pi * radius * radius, pi);
    if (reverse) {
      return _circleAnswer(
        pi: pi,
        question: '넓이가 ${area}cm²인 원의 지름은?',
        answer: '$diameter',
        options: ['$diameter', '$radius', '${diameter + 2}', '${diameter - 2}'],
        explanation: '반지름 = $radius cm → 지름 = $diameter cm',
        geometryExtras: _circleDiagram(diameter: diameter, unknownDiameter: true),
      );
    }
    return _circleAnswer(
      pi: pi,
      question: '지름 ${diameter}cm인 원의 넓이는? (단위: cm²)',
      answer: area,
      options: [
        area,
        _circleValue(pi * diameter, pi),
        _circleValue(2.0 * radius * radius, pi),
        _circleValue(2 * pi * radius, pi),
      ],
      explanation:
          '반지름 = $diameter ÷ 2 = $radius cm\n'
          '넓이 = ${_circlePiText(pi)} × $radius² = $area cm²',
      geometryExtras: _circleDiagram(diameter: diameter),
    );
  }

  static const _circleWordContexts = [
    '원형 화단',
    '원형 운동장',
    '연못',
    '정원',
    '놀이터',
    '원형 테이블',
  ];

  String _pickCircleContext(Random r) =>
      _circleWordContexts[r.nextInt(_circleWordContexts.length)];

  MathProblem _circleWordForward(Random r) {
    final ctx = _pickCircleContext(r);
    final pi = _pickCirclePi(r);
    final radius = 3 + r.nextInt(5);
    if (r.nextBool()) {
      final circumference = _circleValue(2 * pi * radius, pi);
      return _circleAnswer(
        pi: pi,
        question: '반지름 ${radius}cm인 $ctx의 둘레(테두리)는? (단위: cm)',
        answer: circumference,
        options: [
          circumference,
          _circleValue(pi * radius, pi),
          _circleValue(2.0 * radius, pi),
          _circleValue(pi * radius * radius, pi),
        ],
        explanation:
            '둘레 = 2 × ${_circlePiText(pi)} × $radius = $circumference cm',
        geometryExtras: _circleDiagram(radius: radius),
      );
    }
    final area = _circleValue(pi * radius * radius, pi);
    return _circleAnswer(
      pi: pi,
      question: '반지름 ${radius}cm인 $ctx의 넓이는? (단위: cm²)',
      answer: area,
      options: [
        area,
        _circleValue(pi * radius, pi),
        _circleValue(2 * pi * radius, pi),
        _circleValue(2.0 * radius * radius, pi),
      ],
      explanation:
          '넓이 = ${_circlePiText(pi)} × $radius² = $area cm²',
      geometryExtras: _circleDiagram(radius: radius),
    );
  }

  MathProblem _circleWordReverse(Random r) {
    final ctx = _pickCircleContext(r);
    final pi = _pickCirclePi(r);
    final radius = 3 + r.nextInt(5);
    if (r.nextBool()) {
      final circumference = _circleValue(2 * pi * radius, pi);
      return _circleAnswer(
        pi: pi,
        question: '둘레가 ${circumference}cm인 $ctx의 반지름은?',
        answer: '$radius',
        options: ['$radius', '${radius - 1}', '${radius + 1}', '${radius * 2}'],
        explanation:
            '반지름 = 둘레 ÷ (2×원주율) = $circumference ÷ '
            '(2×${_circlePiText(pi)}) = $radius cm',
        geometryExtras: _circleDiagram(radius: radius, unknownRadius: true),
      );
    }
    final area = _circleValue(pi * radius * radius, pi);
    return _circleAnswer(
      pi: pi,
      question: '넓이가 ${area}cm²인 $ctx의 반지름은?',
      answer: '$radius',
      options: ['$radius', '${radius - 1}', '${radius + 1}', '${radius * 2}'],
      explanation:
          '반지름² = 넓이 ÷ 원주율 = $area ÷ '
          '${_circlePiText(pi)} → 반지름 = $radius cm',
      geometryExtras: _circleDiagram(radius: radius, unknownRadius: true),
    );
  }

  // === E-SOL: 겉넓이·입체 (부피 → 겉넓이 → 역산 → 문장제) ===

  List<MathProblem> _generateSolidBatch(String levelId, int count) {
    final problems = <MathProblem>[];
    for (var i = 0; i < count; i++) {
      final problem = _generateSolidMeasure(levelId, Random(_seed(levelId) + i));
      if (problem != null) problems.add(problem);
    }
    return problems;
  }

  MathProblem? _generateSolidMeasure(String levelId, Random r) {
    return switch (levelId) {
      'E-SOL-01' => _rectPrismVolume(r),
      'E-SOL-02' => _cubeVolume(r, reverse: false),
      'E-SOL-03' => _volumeSurfaceConceptElementary(r),
      'E-SOL-04' => _cylinderVolume(r),
      'E-SOL-05' => _volumeMissingDimension(r),
      'E-SOL-06' => _cubeSurfaceArea(r, reverse: false),
      'E-SOL-07' => _rectPrismSurfaceArea(r),
      'E-SOL-08' => _cylinderSurfaceArea(r),
      'E-SOL-09' => _surfaceAreaMissingSide(r),
      'E-SOL-10' => _elementaryWordVolume(r),
      'E-SOL-11' => _elementaryWordSurfaceArea(r),
      'E-SOL-12' => _elementaryWordMixed(r),
      _ => null,
    };
  }

  static const _cylinderPairs = <(int, int)>[
    (3, 5),
    (3, 6),
    (4, 5),
    (4, 6),
    (4, 7),
    (5, 6),
    (5, 8),
  ];

  (int, int) _pickCylinderDims(Random r) =>
      _cylinderPairs[r.nextInt(_cylinderPairs.length)];

  MathProblem _solidNumeric({
    required String question,
    required Object answer,
    required String explanation,
    GeometryDiagramExtras? geometryExtras,
  }) =>
      _shortAnswer(
        question: question,
        answer: '$answer',
        explanation: explanation,
        geometryExtras: geometryExtras,
      );

  /// 직육면체 그림: markedSides = [가로, 세로, 높이] 라벨
  GeometryDiagramExtras _rectPrismDiagram(int l, int w, int h) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rectangularPrism,
        markedSides: ['${l}cm', '${w}cm', '${h}cm'],
        labels: const ['dims'],
      );

  MathProblem _rectPrismVolume(Random r) {
    final l = 5 + r.nextInt(6);
    final w = 4 + r.nextInt(5);
    final h = 3 + r.nextInt(5);
    final vol = l * w * h;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 10) {
      0 => '그림과 같은 직육면체의 부피는? (단위: cm³)',
      1 => '□ = ?   그림 직육면체의 부피(cm³)',
      2 => '그림 직육면체 상자에 들어가는 부피는? (cm³)',
      3 => '그림의 직육면체 부피를 구하세요. (cm³)',
      4 => '가로·세로·높이가 그림과 같을 때 부피(cm³)는?',
      5 => '□ cm³ = ?   그림 직육면체의 부피',
      6 => '그림 직육면체 안에 채울 수 있는 부피(cm³)는?',
      7 => '그림과 같은 직육면체의 부피(cm³)를 구하세요.',
      8 => '그림 직육면체 → 부피는? (cm³)',
      _ => '직육면체 부피를 구하세요. (그림 참고, cm³)',
    };
    return _solidNumeric(
      question: q,
      answer: vol,
      explanation: '직육면체 부피 = $l × $w × $h = $vol cm³',
      geometryExtras: _rectPrismDiagram(l, w, h),
    );
  }

  MathProblem _cubeVolume(Random r, {required bool reverse}) {
    final side = 4 + r.nextInt(5);
    final vol = side * side * side;
    if (reverse) {
      final style = ElementaryProblemGuidelines.pickStyle(r);
      final q = switch (style % 5) {
        0 => '부피가 ${vol}cm³인 정육면체의 한 변의 길이는?',
        1 => '□ cm = ?   정육면체 부피 ${vol}cm³ → 한 변',
        2 => '부피 ${vol}cm³인 정육면체, 한 변은?',
        3 => '모든 변이 같은 정육면체의 부피가 ${vol}cm³일 때 한 변은?',
        _ => '정육면체 부피 ${vol}cm³ → 빠진 한 변(cm)?',
      };
      return _solidNumeric(
        question: q,
        answer: side,
        explanation: '정육면체 부피 = 한 변³ → $vol = □³, □ = $side cm',
      );
    }
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 10) {
      0 => '한 변의 길이가 ${side}cm인 정육면체의 부피는?',
      1 => '□ = ?   정육면체 한 변 ${side}cm 의 부피',
      2 => '모든 변이 ${side}cm인 정육면체의 부피는?',
      3 => '정육면체 부피: 한 변 ${side}cm',
      4 => '한 변 ${side}cm 정육면체에 들어가는 부피(cm³)는?',
      5 => '□ cm³ = ?   정육면체 변 ${side}cm',
      6 => '변의 길이가 ${side}cm인 큐브의 부피는?',
      7 => '정육면체(한 변 ${side}cm)의 부피를 구하세요.',
      8 => '모든 모서리가 ${side}cm인 정육면체 부피는?',
      _ => '한 변 ${side}cm → 정육면체 부피(cm³)?',
    };
    return _solidNumeric(
      question: q,
      answer: vol,
      explanation: '정육면체 부피 = $side × $side × $side = $vol cm³',
    );
  }

  MathProblem _volumeSurfaceConceptElementary(Random r) {
    final choices = [
      _mc(question: '직육면체의 부피를 구할 때 곱하는 길이는 몇 개인가?', answer: '3개', options: const ['2개', '3개', '4개', '5개'], explanation: '가로·세로·높이 세 길이를 곱해.'),
      _mc(question: '직육면체의 겉넓이에 대한 설명으로 맞는 것은?', answer: '여섯 면의 넓이를 모두 더한다', options: const ['한 면만 더한다', '여섯 면의 넓이를 모두 더한다', '세 모서리를 더한다', '부피를 더한다'], explanation: '겉넓이는 여섯 면의 넓이를 모두 더한 값이야.'),
      _mc(question: '정육면체의 겉넓이를 구하려면 한 면의 넓이에 무엇을 곱할까?', answer: '6', options: const ['4', '6', '8', '12'], explanation: '정육면체는 같은 면 6개로 이루어져 있어.'),
      _mc(question: '부피의 단위로 알맞은 것은?', answer: 'cm³', options: const ['cm', 'cm²', 'cm³', 'cm⁴'], explanation: '부피는 길이를 세 번 곱하므로 cm³를 써.'),
    ];
    return choices[r.nextInt(choices.length)];
  }

  MathProblem _elementaryWordVolume(Random r) => r.nextBool()
      ? _rectPrismVolume(r)
      : _cubeVolume(r, reverse: false);

  MathProblem _elementaryWordSurfaceArea(Random r) => r.nextBool()
      ? _rectPrismSurfaceArea(r)
      : _cubeSurfaceArea(r, reverse: false);

  MathProblem _elementaryWordMixed(Random r) => r.nextBool()
      ? _rectPrismVolume(r)
      : _rectPrismSurfaceArea(r);

  String _cylinderVolumeValue(int radius, int height) =>
      _exactDecimal(_pi * radius * radius * height);

  String _cylinderSurfaceValue(int radius, int height) {
    return _exactDecimal(2 * _pi * radius * radius + 2 * _pi * radius * height);
  }

  String _exactDecimal(double value) => formatDecimal(value, 2)
      .replaceFirst(RegExp(r'\.0+$'), '')
      .replaceFirst(RegExp(r'(\.\d*?[1-9])0+$'), r'$1');

  MathProblem _cylinderVolume(Random r) {
    final (radius, h) = _pickCylinderDims(r);
    final vol = _cylinderVolumeValue(radius, h);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 10) {
      0 => '반지름 ${radius}cm, 높이 ${h}cm인 원기둥의 부피는? (π ≈ 3.14)',
      1 => '□ = ?   원기둥 r=${radius}cm, h=${h}cm 부피',
      2 => '반지름 ${radius}cm, 높이 ${h}cm 원기둥의 부피(cm³)는?',
      3 => '원기둥 부피: 반지름 ${radius}cm, 높이 ${h}cm (π≈3.14)',
      4 => '□ cm³ = ?   원기둥 r ${radius}, h ${h}',
      5 => '밑면 반지름 ${radius}cm, 높이 ${h}cm인 원기둥 부피는?',
      6 => '높이 ${h}cm, 반지름 ${radius}cm 원기둥에 담기는 부피는?',
      7 => '원기둥( r=${radius}, h=${h} cm)의 부피를 구하세요.',
      8 => '반지름 ${radius}cm 원기둥, 높이 ${h}cm → 부피?',
      _ => 'π≈3.14, 반지름 ${radius}cm, 높이 ${h}cm 원기둥 부피(cm³)?',
    };
    return _solidNumeric(
      question: q,
      answer: vol,
      explanation: '원기둥 부피 ≈ 3.14 × $radius² × $h = $vol cm³',
    );
  }

  MathProblem _volumeMissingDimension(Random r) {
    // 원기둥 역산은 중1 미리보기(E-SOL-04)에서만 다룬다.
    final kind = r.nextInt(2);
    if (kind == 0) {
      return _cubeVolume(r, reverse: true);
    }
    if (kind == 1) {
      final l = 5 + r.nextInt(5);
      final w = 4 + r.nextInt(4);
      final h = 3 + r.nextInt(5);
      final vol = l * w * h;
      final missing = r.nextInt(3);
      final (answer, label, knownA, knownB, knownLabelA, knownLabelB) =
          switch (missing) {
        0 => (h, '높이', l, w, '가로', '세로'),
        1 => (l, '가로', w, h, '세로', '높이'),
        _ => (w, '세로', l, h, '가로', '높이'),
      };
      final style = ElementaryProblemGuidelines.pickStyle(r);
      final q = switch (style % 5) {
        0 =>
          '부피가 ${vol}cm³인 직육면체에서 $knownLabelA ${knownA}cm, $knownLabelB ${knownB}cm일 때 $label는?',
        1 => '□ = ?   직육면체 부피 ${vol}cm³, $knownA cm·$knownB cm → $label',
        2 => '부피 ${vol}cm³ 직육면체의 빠진 $label(cm)?',
        3 => '부피 ${vol}cm³, $knownLabelA ${knownA}cm, $knownLabelB ${knownB}cm → $label는?',
        _ => '□ cm = ?   부피 ${vol}cm³, $knownA×$knownB×□',
      };
      return _solidNumeric(
        question: q,
        answer: answer,
        explanation:
            '부피 = 가로×세로×높이 → $label = $vol ÷ ($knownA×$knownB) = $answer cm',
      );
    }
    final (radius, h) = _pickCylinderDims(r);
    final vol = _cylinderVolumeValue(radius, h);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 5) {
      0 =>
        '부피가 ${vol}cm³, 반지름이 ${radius}cm인 원기둥의 높이는? (π ≈ 3.14)',
      1 => '□ cm = ?   원기둥 부피 ${vol}cm³, r=${radius}cm → 높이',
      2 => '부피 ${vol}cm³, 반지름 ${radius}cm 원기둥의 높이는?',
      3 => '원기둥 부피 ${vol}cm³, r=${radius}cm일 때 높이(cm)?',
      _ => '□ = ?   π≈3.14, 부피 ${vol}cm³, 반지름 ${radius}cm → 높이',
    };
    return _solidNumeric(
      question: q,
      answer: h,
      explanation:
          '높이 = 부피 ÷ (원주율×반지름²) ≈ '
          '$vol ÷ (3.14×$radius²) = $h cm',
    );
  }

  MathProblem _cubeSurfaceArea(Random r, {required bool reverse}) {
    final side = 4 + r.nextInt(5);
    final face = side * side;
    final sa = 6 * face;
    if (reverse) {
      return _solidNumeric(
        question: '겉넓이가 ${sa}cm²인 정육면체의 한 변의 길이는?',
        answer: side,
        explanation: '한 면 넓이 = $sa ÷ 6 = $face → 한 변 = $side cm',
      );
    }
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 10) {
      0 => '한 변의 길이가 ${side}cm인 정육면체의 겉넓이는?',
      1 => '□ = ?   정육면체 한 변 ${side}cm 의 겉넓이',
      2 => '모든 변이 ${side}cm인 정육면체의 겉넓이(cm²)는?',
      3 => '정육면체 겉넓이: 한 변 ${side}cm',
      4 => '한 변 ${side}cm 정육면체를 전부 칠할 때 넓이(겉넓이)는?',
      5 => '□ cm² = ?   정육면체 변 ${side}cm → 겉넓이',
      6 => '변 ${side}cm 큐브의 겉넓이를 구하세요.',
      7 => '정육면체(한 변 ${side}cm) 겉면 넓이의 합은?',
      8 => '한 변 ${side}cm → 정육면체 겉넓이(cm²)?',
      _ => '정육면체 겉넓이를 구하세요. (한 변 ${side}cm)',
    };
    return _solidNumeric(
      question: q,
      answer: sa,
      explanation: '겉넓이 = 한 면($side×$side) × 6 = $sa cm²',
    );
  }

  MathProblem _rectPrismSurfaceArea(Random r) {
    final l = 6 + r.nextInt(5);
    final w = 4 + r.nextInt(4);
    final h = 3 + r.nextInt(4);
    final sa = 2 * (l * w + l * h + w * h);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 10) {
      0 => '그림과 같은 직육면체의 겉넓이는? (단위: cm²)',
      1 => '□ = ?   그림 직육면체의 겉넓이(cm²)',
      2 => '그림 직육면체 겉면 넓이의 합은? (cm²)',
      3 => '그림의 직육면체 겉넓이를 구하세요. (cm²)',
      4 => '가로·세로·높이가 그림과 같을 때 겉넓이(cm²)는?',
      5 => '□ cm² = ?   그림 직육면체의 겉넓이',
      6 => '그림 직육면체를 전부 칠할 때 넓이(겉넓이)는?',
      7 => '그림과 같은 직육면체의 겉넓이(cm²)를 구하세요.',
      8 => '그림 직육면체 → 겉넓이는? (cm²)',
      _ => '직육면체 겉넓이를 구하세요. (그림 참고, cm²)',
    };
    return _solidNumeric(
      question: q,
      answer: sa,
      explanation: '겉넓이 = 2×($l×$w + $l×$h + $w×$h) = $sa cm²',
      geometryExtras: _rectPrismDiagram(l, w, h),
    );
  }

  MathProblem _cylinderSurfaceArea(Random r) {
    final (radius, h) = _pickCylinderDims(r);
    final sa = _cylinderSurfaceValue(radius, h);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 10) {
      0 =>
        '반지름 ${radius}cm, 높이 ${h}cm인 원기둥의 겉넓이(전체)는? (π ≈ 3.14)',
      1 => '□ = ?   원기둥 r=${radius}cm, h=${h}cm 겉넓이',
      2 => '반지름 ${radius}cm, 높이 ${h}cm 원기둥 겉넓이(cm²)는?',
      3 => '원기둥 겉넓이(전체): r=${radius}cm, h=${h}cm (π≈3.14)',
      4 => '□ cm² = ?   원기둥 r ${radius}, h ${h}',
      5 => '밑면 반지름 ${radius}cm, 높이 ${h}cm 원기둥의 겉넓이는?',
      6 => '높이 ${h}cm, 반지름 ${radius}cm 원기둥 겉면 넓이의 합은?',
      7 => '원기둥( r=${radius}, h=${h} cm) 겉넓이를 구하세요.',
      8 => '반지름 ${radius}cm 원기둥, 높이 ${h}cm → 겉넓이?',
      _ => 'π≈3.14, 반지름 ${radius}cm, 높이 ${h}cm 원기둥 겉넓이(cm²)?',
    };
    return _solidNumeric(
      question: q,
      answer: sa,
      explanation:
          '겉넓이 ≈ 2×원주율×반지름² + '
          '2×원주율×반지름×높이 = '
          '${_cylinderSurfaceValue(radius, h)} cm²',
    );
  }

  MathProblem _surfaceAreaMissingSide(Random r) {
    final kind = r.nextInt(3);
    if (kind == 0) {
      final side = 4 + r.nextInt(5);
      final sa = 6 * side * side;
      final style = ElementaryProblemGuidelines.pickStyle(r);
      final q = switch (style % 5) {
        0 => '겉넓이가 ${sa}cm²인 정육면체의 한 변의 길이는?',
        1 => '□ cm = ?   정육면체 겉넓이 ${sa}cm² → 한 변',
        2 => '겉넓이 ${sa}cm²인 정육면체, 한 변은?',
        3 => '모든 면이 같은 정육면체 겉넓이 ${sa}cm²일 때 한 변은?',
        _ => '정육면체 겉넓이 ${sa}cm² → 빠진 한 변(cm)?',
      };
      return _solidNumeric(
        question: q,
        answer: side,
        explanation: '한 면 넓이 = $sa ÷ 6 = ${side * side} → 한 변 = $side cm',
      );
    }
    if (kind == 1) {
      final side = 4 + r.nextInt(5);
      final face = side * side;
      final style = ElementaryProblemGuidelines.pickStyle(r);
      final q = switch (style % 5) {
        0 => '한 면의 넓이가 ${face}cm²인 정육면체의 한 변의 길이는?',
        1 => '□ cm = ?   정육면체 한 면 ${face}cm² → 한 변',
        2 => '정육면체 한 면 넓이 ${face}cm²일 때 한 변은?',
        3 => '모든 면이 ${face}cm²인 정육면체의 한 변은?',
        _ => '한 면 ${face}cm² 정육면체 → 한 변(cm)?',
      };
      return _solidNumeric(
        question: q,
        answer: side,
        explanation: '한 면 = 한 변² → $face = □², □ = $side cm',
      );
    }
    final l = 5 + r.nextInt(4);
    final w = 4 + r.nextInt(3);
    final h = 3 + r.nextInt(4);
    final sa = 2 * (l * w + l * h + w * h);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 5) {
      0 =>
        '겉넓이가 ${sa}cm²인 직육면체에서 가로 ${l}cm, 세로 ${w}cm일 때 높이는?',
      1 => '□ cm = ?   직육면체 겉넓이 ${sa}cm², ${l}×${w}×□',
      2 => '겉넓이 ${sa}cm², 가로 ${l}cm, 세로 ${w}cm → 높이(cm)?',
      3 => '직육면체 겉넓이 ${sa}cm², 밑면 ${l}×${w}cm일 때 높이는?',
      _ => '겉넓이 ${sa}cm², ${l}cm×${w}cm×□ → □는?',
    };
    return _solidNumeric(
      question: q,
      answer: h,
      explanation:
          '겉넓이 = 2×(lw+lh+wh) → $h = (${sa ~/ 2} − $l×$w) ÷ ($l+$w) = $h cm',
    );
  }

  MathProblem _squarePerimeter(Random r, {required bool reverse}) {
    final side = 4 + r.nextInt(9);
    final p = 4 * side;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    if (reverse) {
      final q = switch (style % 5) {
        0 => '둘레가 ${p}cm인 정사각형의 한 변의 길이는?',
        1 => '□ = ?   정사각형 둘레 ${p}cm → 한 변',
        2 => '정사각형 테두리가 ${p}cm일 때 한 변은?',
        3 => '둘레 ${p}cm인 정사각형, 한 변의 길이는?',
        _ => '정사각형 둘레가 ${p}cm이면 한 변은 몇 cm?',
      };
      return _shortAnswer(
        question: q,
        answer: '$side',
        explanation: '정사각형 둘레 = 한 변 × 4 → 한 변 = $p ÷ 4 = $side',
        geometryExtras: _squareDiagram(side, unknown: true),
      );
    }
    final q = switch (style % 5) {
      0 => '한 변의 길이가 ${side}cm인 정사각형의 둘레는?',
      1 => '□ = ?   정사각형 한 변 ${side}cm 의 둘레',
      2 => '정사각형(한 변 ${side}cm)의 둘레는?',
      3 => '변 ${side}cm인 정사각형 테두리 길이는?',
      _ => '정사각형 둘레: 한 변 ${side}cm',
    };
    return _shortAnswer(
      question: q,
      answer: '$p',
      explanation: '정사각형 둘레 = $side × 4 = $p',
      geometryExtras: _squareDiagram(side),
    );
  }

  MathProblem _rectanglePerimeter(Random r, {required bool reverse}) {
    final w = 5 + r.nextInt(8);
    final h = 4 + r.nextInt(7);
    final p = 2 * (w + h);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 4) {
      0 => '가로 ${w}cm, 세로 ${h}cm인 직사각형의 둘레는?',
      1 => '□ = ?   직사각형 ${w}cm × ${h}cm 둘레',
      2 => '직사각형(가로 ${w}cm, 세로 ${h}cm) 테두리 길이는?',
      _ => '가로 ${w}cm 세로 ${h}cm 직사각형의 둘레',
    };
    return _shortAnswer(
      question: q,
      answer: '$p',
      explanation: '직사각형 둘레 = (가로 + 세로) × 2 = ($w + $h) × 2 = $p',
      geometryExtras: _rectangleDiagram(w, h),
    );
  }

  MathProblem _rectangleMissingSideFromPerimeter(Random r) {
    final w = 6 + r.nextInt(7);
    final h = 4 + r.nextInt(6);
    final p = 2 * (w + h);
    final askWidth = r.nextBool();
    final answer = askWidth ? w : h;
    final known = askWidth ? h : w;
    final label = askWidth ? '가로' : '세로';
    return _shortAnswer(
      question: '둘레가 ${p}cm인 직사각형에서 ${askWidth ? '세로' : '가로'}가 ${known}cm일 때 $label는?',
      answer: '$answer',
      explanation: '둘레 $p = 2×(가로+세로) → 가로+세로 = ${p ~/ 2}, $label = $answer',
      geometryExtras: _rectangleDiagram(
        w,
        h,
        unknownWidth: askWidth,
        unknownHeight: !askWidth,
      ),
    );
  }

  MathProblem _squareArea(Random r, {required bool reverse}) {
    final side = 4 + r.nextInt(9);
    final area = side * side;
    if (reverse) {
      return _shortAnswer(
        question: '넓이가 ${area}cm²인 정사각형의 한 변의 길이는?',
        answer: '$side',
        explanation: '정사각형 넓이 = 한 변 × 한 변 → $area = □×□, □ = $side',
        geometryExtras: _squareDiagram(side, unknown: true),
      );
    }
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 4) {
      0 => '한 변 ${side}cm인 정사각형의 넓이는?',
      1 => '□ = ?   정사각형(한 변 ${side}cm) 넓이',
      2 => '변 ${side}cm 정사각형의 넓이(cm²)는?',
      _ => '정사각형 넓이: 한 변 ${side}cm',
    };
    return _shortAnswer(
      question: q,
      answer: '$area',
      explanation: '정사각형 넓이 = $side × $side = $area',
      geometryExtras: _squareDiagram(side),
    );
  }

  MathProblem _rectangleArea(Random r, {required bool reverse}) {
    final w = 6 + r.nextInt(9);
    final h = 5 + r.nextInt(7);
    final area = w * h;
    if (reverse) {
      final askW = r.nextBool();
      final ans = askW ? w : h;
      final known = askW ? h : w;
      return _shortAnswer(
        question: '넓이가 ${area}cm²인 직사각형에서 ${askW ? '세로' : '가로'}가 ${known}cm일 때 ${askW ? '가로' : '세로'}는?',
        answer: '$ans',
        explanation: '넓이 = 가로×세로 → $area = ${askW ? '가로' : '세로'} × $known',
        geometryExtras: _rectangleDiagram(
          w,
          h,
          unknownWidth: askW,
          unknownHeight: !askW,
        ),
      );
    }
    return _shortAnswer(
      question: '가로 ${w}cm, 세로 ${h}cm인 직사각형의 넓이는?',
      answer: '$area',
      explanation: '직사각형 넓이 = $w × $h = $area',
      geometryExtras: _rectangleDiagram(w, h),
    );
  }

  MathProblem _parallelogramPerimeter(Random r) {
    final a = 6 + r.nextInt(6);
    final b = 8 + r.nextInt(5);
    final p = 2 * (a + b);
    return _shortAnswer(
      question: '한 쌍의 변이 ${a}cm, ${b}cm인 평행사변형의 둘레는?',
      answer: '$p',
      explanation: '평행사변형 둘레 = ($a + $b) × 2 = $p',
      geometryExtras: _parallelogramPerimeterDiagram(a, b),
    );
  }

  MathProblem _parallelogramArea(Random r) {
    final base = 7 + r.nextInt(7);
    final height = 4 + r.nextInt(6);
    final area = base * height;
    return _shortAnswer(
      question: '밑변 ${base}cm, 높이 ${height}cm인 평행사변형의 넓이는?',
      answer: '$area',
      explanation: '평행사변형 넓이 = 밑변 × 높이 = $area',
      geometryExtras: _parallelogramAreaDiagram(base, height),
    );
  }

  MathProblem _trapezoidArea(Random r) {
    final top = 4 + r.nextInt(5);
    // (윗변+아랫변)×높이가 짝수가 되도록 같은 홀짝으로 뽑아 정수 답을 만든다.
    final bottom = top.isEven ? 8 + r.nextInt(3) * 2 : 9 + r.nextInt(3) * 2;
    final h = 4 + r.nextInt(5);
    final sum = top + bottom;
    final area = '${(sum * h) ~/ 2}';
    return _shortAnswer(
      question: '윗변 ${top}cm, 아랫변 ${bottom}cm, 높이 ${h}cm인 사다리꼴의 넓이는?',
      answer: area,
      explanation:
          '사다리꼴 넓이 = (윗변+아랫변)×높이÷2 = ($top+$bottom)×$h÷2 = $area',
      geometryExtras: _trapezoidDiagram(top, bottom, h),
    );
  }

  MathProblem _quadWordForward(Random r) {
    final ctx = _pickGeoContext(r);
    final style = ElementaryProblemGuidelines.pickStyle(r);
    if (style < 5) {
      final w = 6 + r.nextInt(8);
      final h = 5 + r.nextInt(6);
      final area = w * h;
      return _shortAnswer(
        question: '가로 ${w}cm, 세로 ${h}cm인 $ctx 직사각형의 넓이는?',
        answer: '$area',
        explanation: '넓이 = 가로 × 세로 = $w × $h = $area cm²',
        geometryExtras: _rectangleDiagram(w, h),
      );
    }
    final side = 5 + r.nextInt(7);
    final p = 4 * side;
    return _shortAnswer(
      question: '한 변이 ${side}cm인 정사각형 $ctx의 둘레(테두리)는?',
      answer: '$p',
      explanation: '정사각형 둘레 = $side × 4 = $p cm',
      geometryExtras: _squareDiagram(side),
    );
  }

  MathProblem _quadWordReverse(Random r) {
    final ctx = _pickGeoContext(r);
    if (r.nextBool()) {
      final side = 5 + r.nextInt(8);
      final area = side * side;
      return _shortAnswer(
        question: '넓이가 ${area}cm²인 정사각형 $ctx의 한 변의 길이는?',
        answer: '$side',
        explanation: '정사각형 넓이 $area → 한 변 = √$area = $side cm',
        geometryExtras: _squareDiagram(side, unknown: true),
      );
    }
    final w = 7 + r.nextInt(5);
    final h = 4 + r.nextInt(5);
    final p = 2 * (w + h);
    return _shortAnswer(
      question: '둘레가 ${p}cm인 $ctx 직사각형에서 세로가 ${h}cm일 때 가로는?',
      answer: '$w',
      explanation: '가로+세로 = ${p ~/ 2} → 가로 = ${p ~/ 2} − $h = $w',
      geometryExtras: _rectangleDiagram(w, h, unknownWidth: true),
    );
  }

  MathProblem _trianglePerimeterThreeSides(Random r) {
    var a = 5 + r.nextInt(6);
    var b = 6 + r.nextInt(6);
    var c = 7 + r.nextInt(5);
    var tries = 0;
    while (!_validTriangle(a, b, c) && tries++ < 20) {
      a = 5 + r.nextInt(6);
      b = 6 + r.nextInt(6);
      c = 7 + r.nextInt(5);
    }
    final p = a + b + c;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 4) {
      0 => '세 변이 ${a}cm, ${b}cm, ${c}cm인 삼각형의 둘레는?',
      1 => '□ = ?   삼각형 변 ${a}, ${b}, ${c}cm 의 둘레',
      2 => '변의 길이 $a, $b, $c cm 삼각형 둘레는?',
      _ => '삼각형 둘레 (세 변 ${a}, ${b}, ${c}cm)',
    };
    return _shortAnswer(
      question: q,
      answer: '$p',
      explanation: '둘레 = $a + $b + $c = $p',
      geometryExtras: _trianglePerimeterDiagram(a, b, c),
    );
  }

  MathProblem _equilateralPerimeter(Random r, {required bool reverse}) {
    final side = 4 + r.nextInt(17);
    final p = 3 * side;
    if (reverse) {
      return _shortAnswer(
        question: '둘레가 ${p}cm인 정삼각형의 한 변의 길이는?',
        answer: '$side',
        explanation: '정삼각형 둘레 = 한 변 × 3 → $p ÷ 3 = $side',
        geometryExtras: _equilateralDiagram(side, unknown: true),
      );
    }
    return _shortAnswer(
      question: '한 변이 ${side}cm인 정삼각형의 둘레는?',
      answer: '$p',
      explanation: '정삼각형 둘레 = $side × 3 = $p',
      geometryExtras: _equilateralDiagram(side),
    );
  }

  MathProblem _triangleMissingSide(Random r) {
    final known1 = 6 + r.nextInt(5);
    final known2 = 5 + r.nextInt(5);
    var missing = 4 + r.nextInt(6);
    var tries = 0;
    while (!_validTriangle(known1, known2, missing) && tries++ < 20) {
      missing = 4 + r.nextInt(6);
    }
    if (!_validTriangle(known1, known2, missing)) {
      missing = (known1 - known2).abs() + 1;
    }
    final p = known1 + known2 + missing;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style % 4) {
      0 =>
        '둘레가 ${p}cm인 삼각형에서 두 변이 ${known1}cm, ${known2}cm일 때 나머지 한 변은?',
      1 => '□ = ?   삼각형 둘레 ${p}cm, 두 변 ${known1}cm·${known2}cm',
      2 => '삼각형 둘레 ${p}cm, 변 ${known1}cm와 ${known2}cm → 빠진 변은?',
      _ => '둘레 ${p}cm 삼각형, ${known1}+${known2}+□ = $p 일 때 □는?',
    };
    return _shortAnswer(
      question: q,
      answer: '$missing',
      explanation: '둘레 $p − $known1 − $known2 = $missing',
      geometryExtras: _trianglePerimeterDiagram(
        known1,
        known2,
        missing,
        missingIndex: 2,
      ),
    );
  }

  MathProblem _isoscelesPerimeter(Random r) {
    final leg = 5 + r.nextInt(6);
    final base = 2 + r.nextInt(2 * leg - 2);
    final safeBase = base >= 2 * leg ? 2 * leg - 1 : base;
    final p = 2 * leg + safeBase;
    return _shortAnswer(
      question: '두 변이 ${leg}cm, 밑변이 ${safeBase}cm인 이등변삼각형의 둘레는?',
      answer: '$p',
      explanation: '이등변삼각형 둘레 = $leg + $leg + $base = $p',
      geometryExtras: _isoscelesDiagram(leg, safeBase),
    );
  }

  MathProblem _triangleAreaBasic(
    Random r, {
    required bool reverse,
    required String? ask,
  }) {
    final base = 8 + r.nextInt(4) * 2;
    final height = 5 + r.nextInt(7);
    final area = '${(base * height) ~/ 2}';
    if (reverse && ask == 'base') {
      return _shortAnswer(
        question: '넓이가 ${area}cm², 높이가 ${height}cm인 삼각형의 밑변은?',
        answer: '$base',
        explanation: '넓이 = 밑변×높이÷2 → $base = $area × 2 ÷ $height',
        geometryExtras: _triangleAreaDiagram(base, height, unknownBase: true),
      );
    }
    if (reverse && ask == 'height') {
      return _shortAnswer(
        question: '넓이가 ${area}cm², 밑변이 ${base}cm인 삼각형의 높이는?',
        answer: '$height',
        explanation: '높이 = 넓이 × 2 ÷ 밑변 = $area × 2 ÷ $base = $height',
        geometryExtras: _triangleAreaDiagram(base, height, unknownHeight: true),
      );
    }
    return _shortAnswer(
      question: '밑변 ${base}cm, 높이 ${height}cm인 삼각형의 넓이는?',
      answer: area,
      explanation: '삼각형 넓이 = $base × $height ÷ 2 = $area',
      geometryExtras: _triangleAreaDiagram(base, height),
    );
  }

  MathProblem _rightTriangleArea(Random r) {
    // 직각변 하나를 짝수로 고정해 답을 정수로 만들고, 조합을 넓혀
    // 30문항 연습에서도 같은 조건이 반복되지 않게 한다.
    final leg1 = 4 + r.nextInt(6) * 2;
    final leg2 = 3 + r.nextInt(10);
    final area = '${(leg1 * leg2) ~/ 2}';
    return _shortAnswer(
      question: '직각을 낀 두 변이 ${leg1}cm, ${leg2}cm인 직각삼각형의 넓이는?',
      answer: area,
      explanation: '직각삼각형 넓이 = (직각을 낀 두 변의 곱) ÷ 2 = $area',
      geometryExtras: _rightTriangleDiagram(leg1, leg2),
    );
  }

  MathProblem _triWordForward(Random r) {
    final ctx = _pickGeoContext(r);
    if (r.nextBool()) {
      final base = 8 + r.nextInt(4) * 2;
      final height = 4 + r.nextInt(6);
      final area = '${(base * height) ~/ 2}';
      return _shortAnswer(
        question: '밑변 ${base}cm, 높이 ${height}cm인 $ctx 삼각형 모양의 넓이는?',
        answer: area,
        explanation: '넓이 = $base × $height ÷ 2 = $area cm²',
        geometryExtras: _triangleAreaDiagram(base, height),
      );
    }
    final a = 5 + r.nextInt(5);
    final b = 6 + r.nextInt(5);
    var c = 7 + r.nextInt(4);
    var tries = 0;
    while (!_validTriangle(a, b, c) && tries++ < 20) {
      c = 6 + r.nextInt(5);
    }
    final p = a + b + c;
    return _shortAnswer(
      question: '세 변의 길이가 ${a}cm, ${b}cm, ${c}cm인 $ctx 삼각형 울타리 길이(둘레)는?',
      answer: '$p',
      explanation: '둘레 = $a + $b + $c = $p cm',
      geometryExtras: _trianglePerimeterDiagram(a, b, c),
    );
  }

  bool _validTriangle(int a, int b, int c) {
    final sides = [a, b, c]..sort();
    return sides[0] + sides[1] > sides[2];
  }

  MathProblem _triWordReverse(Random r) {
    final ctx = _pickGeoContext(r);
    if (r.nextBool()) {
      final base = 6 + r.nextInt(4) * 2;
      final height = 5 + r.nextInt(6);
      final area = '${(base * height) ~/ 2}';
      return _shortAnswer(
        question: '넓이가 ${area}cm²인 $ctx 삼각형에서 높이가 ${height}cm일 때 밑변은?',
        answer: '$base',
        explanation: '밑변 = $area × 2 ÷ $height = $base cm',
        geometryExtras: _triangleAreaDiagram(base, height, unknownBase: true),
      );
    }
    final side = 5 + r.nextInt(6);
    final p = 3 * side;
    return _shortAnswer(
      question: '둘레가 ${p}cm인 정삼각형 $ctx 한 변의 길이는?',
      answer: '$side',
      explanation: '정삼각형 한 변 = $p ÷ 3 = $side cm',
      geometryExtras: _equilateralDiagram(side, unknown: true),
    );
  }

  String _cm(int v) => '${v}cm';

  GeometryDiagramExtras _squareDiagram(int side, {bool unknown = false}) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementarySquare,
        markedSides: [unknown ? '?' : _cm(side)],
      );

  GeometryDiagramExtras _rectangleDiagram(
    int w,
    int h, {
    bool unknownWidth = false,
    bool unknownHeight = false,
  }) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryRectangle,
        markedSides: [
          unknownWidth ? '?' : _cm(w),
          unknownHeight ? '?' : _cm(h),
        ],
      );

  GeometryDiagramExtras _parallelogramPerimeterDiagram(int a, int b) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryParallelogram,
        markedSides: [_cm(a), _cm(b)],
      );

  GeometryDiagramExtras _parallelogramAreaDiagram(int base, int height) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryParallelogram,
        markedSides: [_cm(base), '', _cm(height)],
        showHeightLine: true,
      );

  GeometryDiagramExtras _trapezoidDiagram(int top, int bottom, int height) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTrapezoid,
        markedSides: [_cm(top), _cm(bottom), _cm(height)],
        showHeightLine: true,
      );

  GeometryDiagramExtras _trianglePerimeterDiagram(
    int a,
    int b,
    int c, {
    int? missingIndex,
  }) {
    final labels = [_cm(a), _cm(b), _cm(c)];
    if (missingIndex != null) labels[missingIndex] = '?';
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.elementaryTrianglePerimeter,
      markedSides: labels,
    );
  }

  GeometryDiagramExtras _equilateralDiagram(int side, {bool unknown = false}) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryEquilateralTriangle,
        markedSides: [unknown ? '?' : _cm(side)],
      );

  GeometryDiagramExtras _isoscelesDiagram(int leg, int base) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryIsoscelesTriangle,
        markedSides: [_cm(leg), _cm(leg), _cm(base)],
      );

  GeometryDiagramExtras _triangleAreaDiagram(
    int base,
    int height, {
    bool unknownBase = false,
    bool unknownHeight = false,
  }) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTriangleArea,
        markedSides: [
          unknownBase ? '?' : _cm(base),
          unknownHeight ? '?' : _cm(height),
        ],
        showHeightLine: true,
      );

  GeometryDiagramExtras _rightTriangleDiagram(int leg1, int leg2) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryRightTriangle,
        markedSides: [_cm(leg1), _cm(leg2)],
      );

  GeometryDiagramExtras _circleDiagram({
    int? radius,
    int? diameter,
    bool unknownRadius = false,
    bool unknownDiameter = false,
  }) {
    if (diameter != null || unknownDiameter) {
      return GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryCircle,
        markedSides: [
          '',
          unknownDiameter ? '지름 ?' : '지름 ${_cm(diameter!)}',
        ],
      );
    }
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.elementaryCircle,
      markedSides: [unknownRadius ? '?' : 'r ${_cm(radius!)}'],
    );
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

  MathProblem _shortAnswer({
    required String question,
    required String answer,
    required String explanation,
    GeometryDiagramExtras? geometryExtras,
  }) =>
      MathProblem(
        question: question,
        answer: answer,
        explanation: explanation,
        horizontalLayout: false,
        geometryExtras: geometryExtras,
      );

  MathProblem _mc({
    required String question,
    required String answer,
    required List<String> options,
    required String explanation,
    GeometryDiagramExtras? geometryExtras,
    bool multipleChoiceGridLayout = false,
  }) {
    final correct = answer.trim();
    final opts = List<String>.from(options);
    final rng = Random(question.hashCode ^ correct.hashCode);
    opts.shuffle(rng);
    var ansIdx = opts.indexOf(correct) + 1;
    if (ansIdx < 1) {
      opts[0] = correct;
      ansIdx = 1;
    }
    final buffer = StringBuffer(question)
      ..writeln()
      ..writeln('(답: 번호만 1~${opts.length})');
    for (var i = 0; i < opts.length; i++) {
      buffer.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buffer.toString().trimRight(),
      answer: '$ansIdx',
      explanation: '정답: $correct\n$explanation',
      horizontalLayout: false,
      geometryExtras: geometryExtras,
      multipleChoiceGridLayout: multipleChoiceGridLayout,
    );
  }
}
